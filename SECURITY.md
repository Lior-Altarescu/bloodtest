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
