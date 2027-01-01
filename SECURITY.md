# Security

BloodTest is experimental. Use synthetic prompts and test credentials. Blood's TLS stack is unaudited. Live runs can incur charges. Only submit trusted suites and recordings. A recording digest detects stale inputs and does not authenticate the author.

- Keep provider secrets out of untrusted PR jobs. The included action works offline.
- Treat paths and datasets as trusted input. File references can traverse symlinks.
- Raw live captures, imported answers and --include-text exports can contain sensitive data. Case IDs, labels and model names remain visible in ordinary reports.
- Custom grading code is never executed by the migration command. Do not enable unsupported checks by deleting them without reviewing changes in coverage.

For suspected vulnerabilities, [report privately on GitHub](https://github.com/Lior-Altarescu/bloodtest/security/advisories/new) or contact the repository owner privately. Include the affected revision and a minimal sanitized example. Do not post credentials, proprietary data or raw customer conversations in public issues.
