# BloodTest release checklist

## Positioning

BloodTest compares prompts and models in CI. It can grade saved responses locally, flag regressions against a reviewed baseline and generate a standalone HTML report. The native CLI is written in Blood. A migration audit identifies which declarative Promptfoo checks it can preserve.

The source is public under Apache 2.0. Follow the [Marketplace release plan](marketplace.md) before publishing the first tagged Action.

## Before binary release

- Review the license choice, history, attribution, dependency licenses and binary redistribution terms. Enable a private security reporting channel.
- Verify a clean main build, downloadable CLI, CLI version, checksum and the installer from a second checkout. Use a release tag and immutable action SHA in external examples.
- Check the first base-commit comparison, artifact retention and branch rules in a consuming repository. Verify provider behavior with test credentials before advertising live support.
- Review brand and package naming. Link the project from the owner profile and project documentation after publication.

## Distribution channels

| Channel | Useful material | Prerequisite |
|---|---|---|
| GitHub repository and releases | Search topics, demo, versioned binaries and release notes | Public release approval |
| GitHub Actions Marketplace | Replay-only action, example workflow and permissions | Public repository, valid action release and Marketplace review |
| Blood community | Small reproducible CLI and an SDK compatibility report | Check the community's project-sharing policy first |
| Promptfoo users | Supported schema matrix, blocked-case counts and side-by-side results | Demonstrate parity on shared answers before making compatibility claims |
| Developer communities | A tutorial showing a prompt change that breaks a policy check | Select a community that permits project posts |

Promote the tool through useful examples. Respect repository contribution rules. Avoid unsolicited issues, automated comments and bulk PRs.

## Short announcement draft

I built BloodTest to answer a question I keep running into when changing an AI prompt. Which answers improved, which regressed and what did the change cost?

The demo runs locally with saved responses. No model keys are needed. A single native CLI builds a comparison report and can fail a GitHub Actions check when a previously passing case breaks. If you use Promptfoo, there's a read-only migration audit that tells you which checks transfer and which require manual work.

I'd love feedback from teams testing prompts in CI, especially examples where a grader passes a wrong answer.
