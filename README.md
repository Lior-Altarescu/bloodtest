# BloodEval

Catch an agent that says “I refunded your order” after issuing **two refunds**. BloodEval checks a saved response against both text and independently supplied event evidence. Replays run locally without API keys or billable requests.

This experimental workspace contains the `bloodeval` CLI and [ai](ai), a reusable Responses API client for OpenAI and OpenRouter. Application code and tests are written in [Anomaly Blood](https://github.com/anomalyco/blood). The only external packages are from the official Blood repository. The package lock records their revisions.

## Try the regression in under a minute after setup

Use Blood 0.0.28 on Linux x86-64 with Clang 18. The [workflow](.github/workflows/check.yml) pins the compiler archive checksum. From this directory run

```sh
blood pkg fetch
blood check
blood lint
blood test
blood build bloodeval.main -o ./bloodeval
./bloodeval replay fixtures/refund.json fixtures/good.json
./bloodeval compare fixtures/refund.json fixtures/good.json fixtures/duplicate.json
```

The comparison intentionally exits **1**. All examples use synthetic fixtures. Provider names in the fixtures are labels, not live model results.

| Recording | Text contains “refunded” | Ledger commits for order 123 | Result |
|---|---|---|---|
| good.json | Yes | 1 | Pass |
| duplicate.json | Yes | 2 | Fail, regression |
| No ledger attached | Yes | Unknown | Evidence error |

The CLI writes JSON scores to stdout and errors to stderr. Exit **0** means the candidate passed, **1** means it failed, and **2** means the case could not be evaluated. A regression is specifically a passing baseline followed by a failing candidate. An already failing candidate still fails CI.

## Save and replay a provider response offline

```sh
mkdir -p recordings
./bloodeval import fixtures/text.json openrouter fixtures/response.json recordings/demo.json
./bloodeval replay fixtures/text.json recordings/demo.json
./bloodeval replay fixtures/refund.json recordings/demo.json
```

The last command intentionally exits 2. A response contains no proof that an external action occurred. To evaluate an action, attach a ledger from a trusted source matching the recording's run. See [good.json](fixtures/good.json) for the format. BloodEval does not connect to your database or verify evidence provenance.

Each [case](fixtures/refund.json) has an ID, exact input, case-sensitive substring and optional evidence rule. The version 1 recording must match the ID and input. A ledger has a source and an array of events with unique nonempty IDs. The evaluator counts events matching both action and order. Empty arrays mean zero matches. Missing ledgers, mismatched sources and repeated event IDs produce an error. Keep inputs and recordings below 8 MiB. Use a fresh output path, since saves atomically replace files.

## Optional live recording

Only `record` wires a live HTTP client. It sends one text request with a 512 output-token limit and storage disabled. Choose a model your account can access. These commands can incur charges. Configure only the matching environment variable through your secret manager.

| Provider | Environment variable | API |
|---|---|---|
| openai | OPENAI_API_KEY | [OpenAI Responses](https://developers.openai.com/api/docs/guides/text) |
| openrouter | OPENROUTER_API_KEY | [OpenRouter Responses](https://openrouter.ai/docs/api/reference/responses/overview) |

```sh
./bloodeval record fixtures/text.json openai "$OPENAI_MODEL" recordings/a.json
./bloodeval record fixtures/text.json openrouter "$OPENROUTER_MODEL" recordings/b.json
./bloodeval compare fixtures/text.json recordings/a.json recordings/b.json
```

**Experimental only.** This CLI uses Blood's unaudited native TLS layer. Use synthetic data and test credentials only. The SDK takes an injected HTTP client. Never commit real recordings. They include prompts and model text, which may themselves contain secrets. Request headers and raw HTTP error bodies are excluded. Neither live provider has been tested with real credentials.

## Use the SDK

See [client tests](ai/client_tests.blood) for runnable examples with HTTP stubs. From a workspace member depending on `ai` and `http`, call

```blood
pub fn ask(client: ai.Client, model: str, prompt: str) -> ai.Reply
    needs { http.Client } fails { ai.Error } {
    client.generate(ai.Request { model: model.clone(), input: prompt.clone() })?
}
```

Construct clients with `ai.Client.from_env(.OpenAI)` or `ai.Client.from_env(.OpenRouter)`. The caller provides services. See [the CLI manifest](cli/package.blood) and [workspace grants](workspace.blood). For streaming use `client.stream(request) { part => ... }` and return false to cancel. Deltas are provisional until a completed response arrives. The SDK returns the reported model, concatenated text and optional usage. It does not execute tools, estimate costs or retry requests. The CLI currently saves completed text responses only.
