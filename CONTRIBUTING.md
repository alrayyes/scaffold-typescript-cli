# Contributing

This file is for whoever changes this template. The [README](README.md) is
for whoever stamps a project out of it.

## Getting set up

- **[bun](https://bun.sh) 1.3 or newer.** Runtime, test runner, package
  manager for the linter, and the [lefthook](https://lefthook.dev) that
  runs the git hooks — bun is the only thing to install.
- **[Vale](https://vale.sh)** needs nothing installed: `scripts/vale.sh` runs
  it under docker from a
  [container image](https://github.com/alrayyes/vale) that carries both style
  packages. `docker/vale/Dockerfile` is the one place the image is pinned, and
  Dependabot bumps it there.

  `ltex-cli-plus` needs nothing installed: the hook runs its pinned image with
  docker.

- **[gitleaks](https://github.com/gitleaks/gitleaks)** needs nothing installed:
  the pre-commit and pre-push hooks scan for secrets with its pinned image, the
  one CI runs, under docker. A hit is a leaked credential: rotate it first.

One command installs the linter, the git hooks, and their dependencies:

```sh
bun install
```

An uninstalled hook silently does nothing, which is worse than not having
one, so the `prepare` script runs `lefthook install` for you. You find out
at the pipeline otherwise, not at the commit.

## Everyday commands

Every one of these is what a hook or CI runs — see `lefthook.yml` and
`.github/workflows/*.yml` for exactly which.

```sh
bun run start               # bun run index.ts
bun test
bun test --coverage         # bun writes the table to stderr, not stdout

bun run lint                # biome check ., the check-only form
bun run format               # biome check --write ., the fixer
bun run knip                 # unused files, exports and dependencies
bun run knip:production      # code only tests reach, report only

bun run format:check        # biome format, add --write to fix
bun run lint:md
bun run lint:prose          # vale
bun run lint:mechanics      # ltex-cli-plus, every document

hadolint Dockerfile
docker build -t scaffold-typescript-cli:local .
```

The pre-push hook runs the grammar and spelling check only on the Markdown in
your push, and on all of it when `.ltex.json` or `scripts/lint-mechanics.sh`
changed, so a push with no prose never starts the JVM. CI and a bare
`bun run lint:mechanics` check every document.

## How it fits together

One entry script, `index.ts`, run directly with `bun run index.ts` — no
build step, no framework, no `ts-node`/`tsx`. `index.test.ts` sits next to
it and uses `bun:test`.

`config.ts`, `init.ts` and `firstRun.ts` are `rules/cli.md`'s cross-language
CLI baseline, not scaffold-specific: `config.ts` layers commander's flags
over the environment over the config file over built-in defaults, `init.ts`
writes the starter config file, and `firstRun.ts` is the TTY-gated nudge
toward `init` on a genuinely unconfigured run — see its own doc comment for
why it checks a TTY before ever prompting. `--verbose` is the one setting
this template ships, purely so the precedence has something real to
demonstrate. A real project stamped from this template grows its own
settings on `Config` and keeps the same layering rather than inventing a
second configuration path.

## Dead code

[Knip](https://knip.dev) runs twice. `bun run knip` fails on an unused file,
export or dependency, in the pre-push hook and in CI. `bun run knip:production`
leaves the tests out, so it also lists code that only a test reaches. It runs
in CI only and never fails on a finding. Read a finding before you delete
anything: an export a test imports may still be used inside its own file.

The findings that were there when the check arrived are listed in
`.knip-suppressions.production.json`. Don't add to it. In `knip.json`, a
trailing `!` marks what counts as production.

## Dependency overrides

`overrides` in `package.json` forces patched versions of transitive packages
that `bun audit` flagged. `katex` is the odd one: `micromark-extension-math`
asks for `^0.16.0`, and the advisory is only fixed from 0.18.2, so no version
satisfies both. It works because markdownlint only uses the parser.

Drop an override once every dependent's range allows a patched version. Run
`bun why <package>` to see them, remove the override, then run `bun install`
and `bun audit`.

## Commit messages

[Conventional Commits](https://www.conventionalcommits.org/):
`type(scope): description`, types `feat`/`fix`/`docs`/`style`/`refactor`/
`perf`/`test`/`build`/`ci`/`chore`/`revert`. Subject under 50 characters,
lowercase, no trailing full stop. commitlint enforces the shape at
commit-msg and again in CI; the length and case rules are tighter than what
it checks, so hold to them anyway.

## Branching, review, and release

Every change goes through a pull request — nothing is pushed straight to
`main`, including the bootstrapping that built this repo. Branch protection
is on (`Settings → Branches → main`): a pull request is required, though no
approval count is enforced mechanically, so PR-only discipline still comes
down to whoever's committing rather than the platform alone.

The pull request **title** has to be a valid Conventional Commit too —
`pr-title.yml` checks it. commitlint only ever reads commit objects, and a
squash merge defaults its commit message to the pull request title, so this
is the only check standing between a badly titled pull request and a bad
message on `main`.

Once a pull request's checks are green, squash-merge it and delete the
branch. [release-please](https://github.com/googleapis/release-please)
reads the Conventional Commits on `main` and keeps a release pull request
open with the next version and changelog entry; merging that one tags the
release and publishes the Docker image to `ghcr.io`. Nobody picks a version
by hand.
