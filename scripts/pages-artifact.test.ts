import { expect, test } from "bun:test";
import { readFileSync } from "node:fs";

const workflow = readFileSync(new URL("../.github/workflows/ci.yml", import.meta.url), "utf8");

const attempt = "github-pages-${{ github.run_attempt }}";

// A rerun keeps the earlier attempt's artifact, and deploy-pages fails when two
// share a name.
test("the Pages artifact is named per run attempt", () => {
  expect(workflow).toMatch(
    /upload-pages-artifact@[\s\S]*?\n +name: github-pages-\${{ github\.run_attempt }}\n/,
  );
  expect(workflow).toContain(`artifact_name: ${attempt}\n`);
});
