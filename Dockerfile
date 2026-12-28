# No build step: this tool runs its TypeScript directly, the same way
# `bun run index.ts` does outside a container — so, unlike a compiled
# language's Dockerfile, there's no toolchain stage to discard, only
# devDependencies (biome, lefthook, semantic-release, ...) this stage never
# installs in the first place.
FROM oven/bun:1.5.0-alpine@sha256:7e147893b5d516a55e86dddb9e2613c9ff255533f43d88ae870f5fc86e897645

WORKDIR /app

COPY package.json bun.lock ./
# --ignore-scripts: the "prepare" script runs `lefthook install`, a
# devDependency this --production install never brings in — there's no git
# repo in this image for a git hook to attach to anyway.
RUN bun install --frozen-lockfile --production --ignore-scripts

COPY index.ts config.ts init.ts firstRun.ts ./

# The base image already ships a non-root `bun` user; this is explicit
# rather than load-bearing, the same reasoning as scaffold-go-cli's Dockerfile.
USER bun

# No CMD: `docker run <image> <args>` reaches the CLI's own subcommands
# directly, the same shape as running the script itself.
ENTRYPOINT ["bun", "run", "index.ts"]
