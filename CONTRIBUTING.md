# Contributing to BloodTest

Please start with the smallest reproducible case. Use synthetic data, document the expected outcome and include the CLI version. New provider adapters and import formats should include a successful response, an incomplete response and malformed input. CI must run offline without credentials.

Use the SDK version in workspace.blood and Clang 18 on Linux x86-64. Keep application code and tests in Blood. Update the documentation and examples when changing a public command or schema.

```sh
blood pkg fetch
blood check
blood lint
blood test
blood build bloodtest.main -o ./bloodtest
./bloodtest ci fixtures/prompts.yaml --replay fixtures/prompts --out check-results
```

Submit one focused change and explain compatibility implications. Include regression tests for false passes and avoid uploading private answers or credentials. Please review [security reporting](SECURITY.md) before disclosing sensitive information.
