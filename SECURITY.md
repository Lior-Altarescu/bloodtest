# Security

[Daily scans and dependency update policy](docs/automation.md#daily-security-checks) · [Report a vulnerability privately](https://github.com/Lior-Altarescu/bloodtest/security/advisories/new)

Only enable `BLOODTEST_LOOPBACK_ONLY=1` for an operator-controlled local chat server. The numeric address, port and path are checked before a live call. HTTP on loopback is unencrypted. Use synthetic data and remove cloud credentials from the environment.

BloodTest is experimental. Use synthetic prompts and test credentials. Blood's TLS stack is unaudited. Live runs can incur charges. Only submit trusted suites and recordings. A recording digest detects stale inputs and does not authenticate the author.

- Keep provider secrets out of untrusted PR jobs. The included action works offline.
- Treat paths and datasets as trusted input. File references can traverse symlinks.
- Treat `--reuse` directories as private trusted data. Never use PR-supplied recordings to decide which live calls to skip. Changed or missing files can incur charges. Keep credentials out of fork jobs.
- For `capture`, supply synthetic replacement inputs and expectations. Command arguments can be logged. Review generated files before sharing them.
- Raw live captures, imported answers and --include-text exports can contain sensitive data. Case IDs, labels and model names remain visible in ordinary reports.
- Custom grading code is never executed by the migration command. Do not enable unsupported checks by deleting them without reviewing changes in coverage.

For suspected vulnerabilities, [report privately on GitHub](https://github.com/Lior-Altarescu/bloodtest/security/advisories/new) or contact the repository owner privately. Include the affected revision and a minimal sanitized example. Do not post credentials, proprietary data or raw customer conversations in public issues.

## Before sharing reports

The offline Action runs with `--privacy strict`. Use it locally for shared artifacts too. It rejects `--include-text`, hides free-form diagnostics and uses stable pseudonyms for labels. Pseudonyms can be correlated or guessed. Counts, times, provider categories and fingerprints can reveal information.

Default CLI screening suppresses whole fields matching common email, phone, credential and identifier patterns. Add up to eight `--redact REGEX` rules of at most 512 bytes each. Screening can miss names, unusual formats and encoded data. Review all exports. Never put real secrets in arguments or patterns.

The Linux CLI restricts new file permissions before creating workers. New ordinary files are owner-only and new directories exclude group and other users. Existing permissions and old history stay unchanged. Set `umask 077` before shell redirects. Keep recordings, imported data, generated suites and history in a trusted private location. Never upload entire run directories. Use synthetic examples in the public site. The demo input manifest must match the reviewed fixture set.

## Commit privacy

Enable [email privacy](https://github.com/settings/emails) and select your GitHub noreply identity for web merges and local commits. Check existing hooks before opting into `git config --local core.hooksPath .githooks`. The included hook checks author and committer before commit. CI checks new commit identities after push and never prints addresses. A failed check cannot retract a public push. Inspect trailers, commit messages and files separately.
