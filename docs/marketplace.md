# BloodTest AI Eval Gate · Marketplace release plan

A GitHub Marketplace listing makes the existing [composite Action](../action.yml) discoverable. Teams reference the Action in their own workflow. The first release targets offline evaluation on Ubuntu 24.04 x86-64 with no provider credentials. Building from source still downloads the pinned Blood SDK and dependencies. The listing does not host a model or provide a paid service.

## Proposed listing

- **Title** — BloodTest AI Eval Gate
- **Primary category** — Testing
- **Secondary category** — Continuous integration, if offered
- **Proposed first tag** — v0.5.0

> Check AI answers on every pull request. Replay synthetic or reviewed responses, detect regressions against a baseline and preview which requests would need fresh answers. Get a job summary, HTML comparison, JSON and JUnit results without handing API keys to pull requests.

The repository and executable stay named BloodTest. The shorter name matches an [existing account](https://github.com/BloodTest). GitHub checks the final Action name in the [release form](https://github.com/Lior-Altarescu/bloodtest/releases/new).

## Release gates

Review the [candidate release notes](release-0.5.0.md), [paired measurements](benchmark.md) and [security schedule](automation.md#daily-security-checks). The package smoke check runs inside a fresh local Git repository. An external GitHub consumer and a fork PR remain separate checks.

1. **Merge a verified revision.** Require tests, secret scanning and the AI gate. Keep the checkout and uploads SHA-pinned. Test the composite Action from a separate path with consumer fixtures. Verify failure paths for changed answers and missing data. Check that exported artifacts omit raw text.
2. **Exercise an external consumer.** Pin the reviewed SHA in a second repository. Use the [example workflow](../README.md#gate-a-pull-request) with the consumer's own suite and fixtures. Exercise a fork PR, a missing baseline, a real regression and a clean pass. Verify the job summary, all five artifacts and the absence of provider secrets. Record build time separately from eval time.
3. **Prepare the final commit.** Remove the development suffix, refresh documentation and run the clean build again. Download the Linux archive from that exact commit, check SHA256SUMS and smoke-test the extracted CLI. Include the Apache license and runtime notices. Record the exact SHA and known limitations in the release notes. Avoid moving a published version tag.
4. **Owner publication.** Follow [GitHub's Marketplace instructions](https://docs.github.com/en/actions/how-tos/create-and-publish-actions/publish-in-github-marketplace). Confirm the Developer Agreement and two-factor authentication, select Marketplace publication and categories, resolve metadata warnings, tag the verified commit, attach the matching archive and checksums and publish.
5. **Post-release verification.** Verify the public listing and installation instructions in a signed-out session. Test the published SHA from a fresh consumer. Link the verified listing from Pages and README. For a broken release, document the affected version, recommend pinning the last good SHA and ship a corrective patch.

## What to benchmark before claiming an advantage

| Reference | Lesson | Acceptance test |
|---|---|---|
| [Promptfoo caching](https://www.promptfoo.dev/docs/configuration/caching/) | Disk caching and distinct repeat slots already exist. | Compare cold, warm and one-edit runs with normal caches in both tools. Also measure forced fresh execution. |
| [Promptfoo assertions](https://www.promptfoo.dev/docs/configuration/expected-outputs/) | Shared checks can change the outcome of every case. | Run the same outputs through each grader. Block unsupported JavaScript and report coverage separately from pass rate. |
| [DeepEval](https://deepeval.com/changelog/changelog-2024) | Cached evaluations and grading costs need separate accounting. | Break out generation, grading and embedding usage. Mark missing prices unknown. |
| [Inspect AI](https://inspect.aisi.org.uk/metrics.html) | Repeated trials need an explicit reduction rule. | Compare per-case rates with identical trial inputs and keep errors separate from failed answers. |

Use public synthetic data and a local metered fixture first. Pin each tool version, model revision, prompt bytes, response corpus, sample count, parallelism and retry policy. Record wall-clock median and p95, request counts by role, tokens, cache hits and verdict agreement. Include setup time in a separate cold-CI comparison. Publish raw measurements and rejected cases. Only compare actual charges after a separately authorized equal-workload run. Equal token usage on identical provider terms should cost the same.

## Known boundaries

The new Action input `base-recordings` is an optional directory. The `reusable` output counts matching generations. Preview never skips CI checks. A `baseline` is a prior results file for regression comparison and serves a different purpose. No Marketplace release or paid benchmark is implied by this plan.
