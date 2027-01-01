# CI and dependency maintenance

## Pull requests

The example checks out the Action source in its own directory and copies the synthetic consumer fixtures to the workspace. It reads the PR base recordings from a separate sparse checkout for a no-key `diff` preview. The optional `base-recordings` input emits a numeric `reusable` output. All current cases still run. See [cost estimation limits](efficiency.md).

The example [workflow](../.github/workflows/bloodtest.yml) checks the committed sentiment recordings and looks for an earlier successful push run on the PR's exact base commit. Only a compatible results.json from that run is eligible. When the artifact is unavailable or predates dataset identifiers, the workflow reports the fallback and still applies the within-suite gate. Set the repository variable BLOODTEST_REQUIRE_BASELINE to true after a new main run to make missing artifacts fatal. Retention is 14 days.

Use `bloodtest ci SUITE --replay DIR --baseline previous/results.json --out NEW` locally. Dataset, case order, grading policy, mode, variant positions and candidate prompt labels must correspond. A prompt template or model can change while the underlying cases stay the same. Added, removed or reordered cases require a reviewed baseline refresh. Each candidate must satisfy both the within-suite regression limit and the historical limit. The job summary includes fixes and losses.

The optional comment job is disabled by default. BLOODTEST_PR_COMMENTS=true enables a single status comment with a link to the Actions report for same-repository PRs. Only the isolated comment job has pull-request write permission. It never checks out or runs PR code. Keep secrets out of PR evals. Use a reviewed action commit for external consumers.

## Alignment

[Dependency alignment](../.github/workflows/alignment.yml) runs Mondays at 07:17 UTC on the default branch or manually. It resolves the latest stable Blood release and verifies the Linux SDK download against its GitHub asset digest. The workspace toolchain and sdk.sha256 supply one installation pin to the CI build and the reusable action.

- Stable updates the compiler and official .Blood packages together. A compiler migration runs when the toolchain changes.
- Preview also tries the same current upstream development commit for the two experimental Git packages. Those packages can depend on unreleased standard library APIs. A failed preview leaves stable intact.
- Each candidate must fetch dependencies, verify the lockfile, compile, lint, test and replay the example. A passing track uploads alignment.patch. Inspect the diff, apply one track with git apply and submit a reviewed change. An empty patch indicates no change. No automatic merge or repository write token is needed.
- Dependabot checks GitHub Actions weekly. The workflow reports the latest Promptfoo tag as an interoperability reminder. Promptfoo is not a runtime dependency. Review its export format and refresh synthetic fixtures when behavior changes.

GitHub only schedules workflows from the default branch. Release binaries are currently Linux x86-64 Actions artifacts. The installer uses the latest successful main push of check.yml and checks the bundled hash. That hash checks file integrity, not publisher identity. Review the repository and workflow before installing.
