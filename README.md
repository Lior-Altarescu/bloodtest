# BloodEval

Catch an agent that says “I refunded your order” after issuing **two refunds**. BloodEval checks a saved response against both text and independently supplied event evidence. Replays run locally without API keys or billable requests.

This experimental workspace contains the `bloodeval` CLI and [ai](ai), a reusable Responses API client for OpenAI and OpenRouter. Application code and tests are written in [Anomaly Blood](https://github.com/anomalyco/blood). The only external packages are from the official Blood repository. The package lock records their revisions.

## Build and try the CLI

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

The single-case CLI writes JSON scores to stdout and errors to stderr. Exit **0** means the candidate passed, **1** means it failed, and **2** means the case could not be evaluated. A regression is specifically a passing baseline followed by a failing candidate. An already failing candidate still fails CI.

## Compare a YAML suite

After building, try the [eight-case support suite](fixtures/support.yaml). The responses, provider labels and ledger events in the demo are synthetic. No keys or network calls are needed.

```sh
./bloodeval validate fixtures/support.yaml
./bloodeval list fixtures/support.yaml
./bloodeval run fixtures/support.yaml --case cancel
./bloodeval run fixtures/support.yaml --html report.html --include-text
```

The full suite deliberately returns **1** after writing the report. Passes fall from 7/8 to 6/8. A duplicate refund and a missed delivery date are regressions, while the cancellation response improves. Open the HTML locally. Select **Needs attention** to isolate failures, then expand a case to compare the evidence. The report is a single file with no JavaScript, remote fonts, scripts or other network dependencies.

![Customer support run with the duplicate refund expanded](docs/comparison.png)

### Write a suite

Save this beside `good.json` and `duplicate.json` in the fixtures directory.

```yaml
name: Refund checks
cases:
  - id: refund-123
    title: Refund issued once
    input: Refund order 123
    contains: refunded
    baseline: good.json
    candidate: duplicate.json
    evidence:
      source: ledger
      action: refund_committed
      order: "123"
      count: 1
```

- Each case needs a unique ID, exact input, nonempty case-sensitive substring, and two recording paths. Title and evidence are optional. When evidence is present, provide all four fields. Quote order IDs and use an unsigned integer for count.
- Paths resolve relative to the suite directory. Use forward slashes without parent segments. Run suites from trusted sources only. Relative path checks do not isolate symlinks. Reports are written relative to the working directory and replace an existing destination.
- Use one YAML document, plain mappings and lists, with 1–1,000 cases. Duplicate keys and unknown fields are invalid. Validation checks the definition only. Running loads both recordings, continues through errors and reports each affected case.
- `--case ID` selects an exact ID. Unknown IDs exit 2. `--json` writes machine-readable results to stdout and can be combined with `--html report.html`. Save messages go to stderr.
- Output excludes prompts and answers by default. Titles, IDs, provider and model names remain visible. **--include-text** adds raw answers to both JSON and HTML when requested, up to 16 MiB combined. Use it only with data safe to disclose.
- The terminal, JSON and HTML all compare pass/fail outcomes. An answer change alone is not a regression. The suite exits 2 for any error, otherwise 1 for any failed candidate and 0 when all candidates pass. Pass rates divide by all selected cases.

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
