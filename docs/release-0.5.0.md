# BloodTest AI Eval Gate v0.5.0

Compare AI answers on pull requests using reviewed recordings. The GitHub Action runs offline after setup and needs no model credentials. Inspect the job summary or download HTML, JUnit and JSON results.

## What's included

- Preview reusable requests against base recordings and regrade every answer.
- Run repeated trials with per-case reliability thresholds and separate evidence errors.
- Import shared declarative Promptfoo assertions and capture sanitized regression cases.
- Benchmark up to 10,000 CSV or JSONL case-variant pairs within the 8 MiB file limit.
- Test a local chat model with an explicit loopback-only transport.
- Run daily dependency and workflow checks with read-only permissions.

## Try the Linux archive

Download the Linux x86-64 archive and SHA256SUMS from the same release, then run in a fresh directory.

```sh
sha256sum --check SHA256SUMS
tar -xzf bloodtest-linux-x86_64.tar.gz
./bloodtest --version
./bloodtest init example
./bloodtest eval example/suite.yaml --replay example/answers --html report.html
```

## Limitations

The Action builds from source on Ubuntu 24.04 x86-64. Setup needs network access to pinned dependencies. The Blood toolchain is pre-alpha and its TLS stack is unaudited. Use trusted suites, synthetic examples and test credentials. Provider calls can incur charges. Cost estimates exclude grading. The local chat benchmark shows equal provider request counts to Promptfoo and a latency disadvantage for slower responses. Live provider billing and full Promptfoo compatibility have not been established.
