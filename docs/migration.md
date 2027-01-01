# Bring a Promptfoo suite or your own model outputs

Start with trusted files. The importer reads data and never evaluates user scripts. Relative paths remain subject to symlinks. Use a separate directory for exports that contain private text.

## Run a compatibility audit

```sh
bloodtest migrate fixtures/compat.yaml --html coverage.html
bloodtest migrate fixtures/compat.yaml --out converted.yaml
bloodtest import-results converted.yaml fixtures/compat.json --out imported
bloodtest ci converted.yaml --replay imported --out check-results
```

Open **coverage.html** to filter the original cases by supported checks and manual work. A blocked conversion exits 2 and still writes the audit for a parsed suite. No partial YAML is produced. A malformed input file can prevent the audit itself. Use a new output path each time. The report includes case descriptions and metric names, so review those before sharing.

The included export is synthetic. Inspect [the input](../fixtures/compat.yaml) and [the saved answer](../fixtures/compat.json). Change the answer, import into a fresh directory and rerun the gate to observe the effect. Models are never called by these commands.

### Compatibility matrix

| Promptfoo input | BloodTest behavior |
|---|---|
| YAML with ordered providers and prompts | Forms a prompt-first matrix of 1–8 variants. Supports explicit `openai:responses:MODEL` and `openrouter:MODEL`. Check routing and generation defaults before sending requests. |
| Text prompts and file references | Accepts plain strings and relative `file://` text or Markdown files. Templates interpolate scalar `{{name}}` variables once. No filters, code, conversation arrays or control flow. |
| Tests | Inline list, one relative YAML file, a list of YAML files or a directory wildcard ending in `/*.yaml`. File names sort lexically. IDs use test order starting at case-1. |
| Variables | Literal defaultTest.vars plus per-test overrides. Map `input` to the native input field. Additional variables go under vars. Both inherited and local text checks can use `{{word}}` in scalar or list expectations. The importer resolves them once per case before writing YAML. File references in variables and nested templates block conversion. |
| Assertions | equals, is-json without a schema, contains, not-contains, icontains, not-icontains, contains-any, contains-all, icontains-any, icontains-all, starts-with. Positive integer weights up to 10000. |
| Shared checks | Supported `defaultTest.assert` rules apply to every case before local checks, including external files. Each inherited check counts toward the 64-check limit per case. |
| [Weighted thresholds](https://www.promptfoo.dev/docs/configuration/expected-outputs/) | `defaultTest.threshold` and per-test `threshold` map to integer `min_percent`. Use 0 to 1 with at most two decimal places. For example, `0.75` becomes 75. Finer precision blocks conversion. |
| Custom code or other grading defaults | Blocked. No automatic rewriting of JavaScript, assertion-specific thresholds, external tools, webhooks, regex dialects or model rubrics. |
| Labels | Provider labels and metric names are omitted. Description becomes a case title. Inspect stable identifiers before comparing history. |
| Output export | A JSON object with results.results rows. Require testIdx, provider.id, the exact rendered string in prompt.raw and a string response.output. Match every case and variant exactly once. Ambiguous, incomplete or stale results fail. Integer latencyMs can be preserved. Original scores, costs and provider usage are discarded. |

A supported-check count describes assertion coverage only. Unsupported config features still prevent writing an output file. A successful conversion validates the resulting suite. It does not establish that two providers, prompts or graders behave identically. Test small samples with the same answers first.

The schema reference used for the importer is [Promptfoo 0.128.0](https://github.com/promptfoo/promptfoo/blob/0.128.0/src/types/index.ts). The included examples exercise a strict subset.

## Keep your current inference code

Export one JSONL line per case and variant. The variant is one-based and defaults to 1. Include the exact prompt after interpolation. For example, after converting the included suite, save this row to `answers.jsonl`.

```json
{"id":"case-1","variant":1,"input":"Respond in English to Can I return these shoes?","output":"Returns are available for 30 days.","latency_us":310000}
```

```sh
bloodtest import-results converted.yaml answers.jsonl --out replay
bloodtest ci converted.yaml --replay replay --out gate
```

An optional usage object contains integer input_tokens, output_tokens and total_tokens. A raw answer cannot supply judge, embedding or independent event evidence. Use a full recording for those checks. The importer checks completeness before creating the output directory. Suites and inputs are limited to 8 MiB per file.

## Native rules

For a weighted group, set min_percent on an inline case or at the dataset suite root. All checks are equally weighted by default. A separate legacy contains check or evidence requirement must always pass.

```yaml
name: Support replies
models:
  - provider: ollama
    model: local-model
prompts:
  - label: Short
    template: 'Reply in {{language}} to {{input}}'
cases:
  - id: return
    input: Can I send my order back?
    vars:
      language: English
    min_percent: 75
    assertions:
      - kind: icontains-any
        values: [return, refund]
        weight: 3
      - kind: ends-with
        value: '.'
        weight: 1
```

Native checks also include contains-none, not-regex, ends-with, JSON schema, cosine similarity and rubric grading. Scores use the sum of passing weights divided by total weight. The gate's minimum pass rate is a separate threshold over complete cases.

## Repeated runs and cache

- `bench SUITE --live --repeat 3 --out runs` makes three independent runs and can triple generation and grading costs. Up to 20 trials are allowed. The highest exit code wins.
- `bench SUITE --repeat 2 --replay samples --out runs --html report.html` reads samples/trial-1 and samples/trial-2. A repeated JSON export includes the matching history. The report shows latest answers only with explicit --include-text.
- `bench SUITE --cached --out runs` regrades the latest matching live recordings without a network fallback. YAML or dataset changes start a new cache key. Cache only trusted results and separate endpoints into different directories.
- Mixed history indicates a pass and failure across the same suite and mode. Errors are excluded. Changed recordings, providers and nondeterminism can all produce this pattern. It is a signal for review.

## Provider selection

| YAML provider | Required operator configuration |
|---|---|
| openai | OPENAI_API_KEY, Responses API |
| openrouter | OPENROUTER_API_KEY, Responses API |
| ollama | For a local Ollama server use the chat configuration below. The default live transport blocks private addresses. |
| gemini | GEMINI_API_KEY, [Gemini chat compatibility](https://ai.google.dev/gemini-api/docs/openai) |
| anthropic | ANTHROPIC_API_KEY, [Claude chat compatibility](https://platform.claude.com/docs/en/cli-sdks-libraries/libraries/openai-sdk) |
| chat | BLOODTEST_CHAT_URL ending in /chat/completions and optional BLOODTEST_CHAT_KEY. Use HTTPS outside loopback. The suite cannot supply the URL. |

Chat targets use one user message and require a completed text response. No streaming, tools or embedding calls on those adapters. They are covered by HTTP stubs and a loopback chat benchmark. Use synthetic data and test credentials only. The individual record and import commands retain the original Responses format.

### Explicit local chat transport

For a trusted local OpenAI-compatible test server with a `chat` model, set both environment variables below in a dedicated shell. Use synthetic prompts. Unset `BLOODTEST_CHAT_KEY` unless the server requires its own test credential.

```sh
export BLOODTEST_LOOPBACK_ONLY=1
export BLOODTEST_CHAT_URL=http://127.0.0.1:11434/v1/chat/completions
bloodtest eval local.yaml --live --out private
```

Only `eval` and `bench` can use this transport for live calls. Mixed providers, alternate paths, hostnames and non-loopback addresses are rejected. The URL is supplied by the operator. An endpoint fingerprint separates cached answers across ports. Use a fresh directory after replacing a model under the same name or changing accounts.
