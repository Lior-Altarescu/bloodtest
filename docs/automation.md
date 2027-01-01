# CI and dependency maintenance

## Pull requests

The example checks out the Action source in its own directory and copies the synthetic consumer fixtures to the workspace. It reads the PR base recordings from a separate sparse checkout for a no-key `diff` preview. The optional `base-recordings` input emits a numeric `reusable` output. All current cases still run. See [cost estimation limits](efficiency.md).

The example [workflow](../.github/workflows/bloodtest.yml) checks the committed sentiment recordings and looks for an earlier successful push run on the PR's exact base commit. Only a compatible results.json from that run is eligible. When the artifact is unavailable or predates dataset identifiers, the workflow reports the fallback and still applies the within-suite gate. Set the repository variable BLOODTEST_REQUIRE_BASELINE to true after a new main run to make missing artifacts fatal. Retention is 14 days.

Use `bloodtest ci SUITE --replay DIR --baseline previous/results.json --out NEW` locally. Dataset, case order, grading policy, mode, variant positions and candidate prompt labels must correspond. A prompt template or model can change while the underlying cases stay the same. Added, removed or reordered cases require a reviewed baseline refresh. Each candidate must satisfy both the within-suite regression limit and the historical limit. The job summary includes fixes and losses.

The optional comment job is disabled by default. BLOODTEST_PR_COMMENTS=true enables a single status comment with a link to the Actions report for same-repository PRs. Only the isolated comment job has pull-request write permission. It never checks out or runs PR code. Keep secrets out of PR evals. Use a reviewed action commit for external consumers.

## Daily security checks

All scheduled times are UTC on the default branch. GitHub may delay scheduled runs.

| Time | Check | Result |
|---|---|---|
| 05:31 | [Offline checks](../.github/workflows/check.yml) | Gitleaks scans Git history with redaction. Zizmor checks workflows, the composite Action and Dependabot configuration, including published Action advisories. Medium and high severity findings fail the job. The suite is rebuilt and tested. |
| 06:11 | [Dependabot](../.github/dependabot.yml) | Check GitHub Actions every day. Group routine version PRs after a seven-day cooldown. Security updates are enabled separately in repository settings. |
| 07:17 | [Dependency alignment](../.github/workflows/alignment.yml) | Check the official SDK and experimental libraries. Produce tested patches for review. |

Review failures under Actions and vulnerability alerts under Security. Pin each scanner by version and SHA-256. When rotating a scanner, verify the official release digest before changing both values. The scheduled jobs use a read-only repository token. The checks do not cover every Blood vulnerability. GitHub's Actions analyzer targets workflow configuration, and the SDK update test verifies compatibility.

## Alignment

[Dependency alignment](../.github/workflows/alignment.yml) runs daily at 07:17 UTC on the default branch or manually. It resolves the latest stable Blood release and verifies the Linux SDK download against its GitHub asset digest. The workspace toolchain and sdk.sha256 supply one installation pin to the CI build and the reusable action.

- Stable updates the compiler and official .Blood packages together. A compiler migration runs when the toolchain changes.
- Preview also tries the same current upstream development commit for the two experimental Git packages. Those packages can depend on unreleased standard library APIs. A failed preview compatibility step emits a warning and skips the patch. A stable failure fails the workflow.
- Each candidate must fetch dependencies, verify the lockfile, compile, lint, test and replay the example. A passing track uploads alignment.patch. Inspect the diff, apply one track with git apply and submit a reviewed change. An empty patch indicates no change. No automatic merge or repository write token is needed.
- Dependabot checks GitHub Actions daily. The workflow reports the latest Promptfoo tag as an interoperability reminder. Promptfoo is not a runtime dependency. Review its export format and refresh synthetic fixtures when behavior changes.

GitHub only schedules workflows from the default branch. Release binaries are currently Linux x86-64 Actions artifacts. The installer selects a successful main push of check.yml and verifies the exact archive hash and GitHub build attestation against the workflow path, main ref and source commit on GitHub-hosted runners. Missing provenance stops installation. The isolated signing job only runs on protected main pushes after offline, identity, secret and workflow checks. It never publishes a release. Before cutting a release, verify the downloaded archive again with the same checks in [install.sh](../install.sh) against the intended commit.
