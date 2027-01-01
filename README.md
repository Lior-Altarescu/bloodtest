<p align="center">
  <img src="docs/bloodtest.png" width="100%" alt="BloodTest — Give your AI a blood test. A grinning blood drop lands a kickflip with a test tube in hand.">
</p>

<p align="center">
  <strong>Catch AI regressions before you merge.</strong><br>
  Compare prompts and models, replay saved responses and see exactly which checks broke.
</p>

<p align="center">
  <a href="https://github.com/marketplace/actions/bloodtest-ai-eval-gate"><img alt="GitHub Marketplace" src="https://img.shields.io/badge/GitHub_Marketplace-BloodTest-f13638?style=flat-square&amp;labelColor=171717"></a>
  <a href="https://github.com/Lior-Altarescu/bloodtest/releases/latest"><img alt="Latest release" src="https://img.shields.io/github/v/release/Lior-Altarescu/bloodtest?style=flat-square&amp;labelColor=171717&amp;color=61efb2"></a>
  <a href="https://github.com/anomalyco/blood"><img alt="Written in Blood" src="https://img.shields.io/badge/written_in-Blood-f13638?style=flat-square&amp;labelColor=171717"></a>
  <a href="#quick-start"><img alt="Offline replay needs no API key" src="https://img.shields.io/badge/offline_replay-no_API_key-61efb2?style=flat-square&amp;labelColor=171717"></a>
  <a href="https://github.com/Lior-Altarescu/bloodtest/actions/workflows/check.yml"><img alt="Offline checks" src="https://github.com/Lior-Altarescu/bloodtest/actions/workflows/check.yml/badge.svg"></a>
  <a href="https://github.com/Lior-Altarescu/bloodtest/actions/workflows/bloodtest.yml"><img alt="AI regression gate" src="https://github.com/Lior-Altarescu/bloodtest/actions/workflows/bloodtest.yml/badge.svg"></a>
  <a href="LICENSE"><img alt="Apache License 2.0" src="https://img.shields.io/badge/license-Apache_2.0-61efb2?style=flat-square&amp;labelColor=171717"></a>
  <a href="https://github.com/hashgraph-online/awesome-blood#command-line-tools"><img alt="Listed in Awesome Blood" src="https://img.shields.io/badge/Awesome_Blood-listed-f13638?style=flat-square&amp;labelColor=171717"></a>
</p>

<p align="center">
  <a href="#quick-start">Quick start</a> &nbsp;·&nbsp;
  <a href="https://lior-altarescu.github.io/bloodtest/">Interactive demo</a> &nbsp;·&nbsp;
  <a href="#benchmark-models-and-track-regressions">Models</a> &nbsp;·&nbsp;
  <a href="docs/migration.md">Promptfoo migration</a> &nbsp;·&nbsp;
  <a href="#gate-a-pull-request">CI</a>
</p>

[![Replay of a sarcastic review. The first prompt fails and the revised prompt passes all four cases.](docs/replay.svg)](https://lior-altarescu.github.io/bloodtest/report.html)

[Inspect the report](https://lior-altarescu.github.io/bloodtest/report.html) · [Install the GitHub Action](https://github.com/marketplace/actions/bloodtest-ai-eval-gate) · [Compare five Promptfoo checks](docs/five-checks.md)

## Would you ship this?

Your support bot finally handles cancellations. It also started promising delivery tomorrow.

| Test | Before | After |
| --- | --- | --- |
| 🟢 Cancel | “Your order is on hold.” | “The order is cancelled.” |
| 🔴 Delivery | “Expected Friday.” | “Tomorrow.” |
| 🔴 Refund | One refund | Two refunds |

**8 cases · 2 regressions · 1 fix · exit code 1**

The sneaky one? Both bots said “I refunded your order.” Only the event log caught the second refund. [Inspect the synthetic test cases](fixtures/support.yaml).

## Private evaluation in CI

The GitHub Action uses strict privacy. For local work with sensitive labels, use the same policy and a private output directory.

```sh
umask 077
bloodtest ci fixtures/prompts.yaml --replay fixtures/prompts --privacy strict --out private-gate
```

Strict mode replaces labels and IDs with stable pseudonyms and refuses text exports. Default reports screen common sensitive values. Use `--redact 'ORG-[0-9]+'` for organization-specific patterns. Keep raw recordings private. See [privacy boundaries](SECURITY.md) and [multi-turn and defensive examples](docs/defensive-evals.md).

## Quick start

Install **v0.6.0** on Linux x86-64. This command runs the [pinned installer](https://github.com/Lior-Altarescu/bloodtest/blob/1251dd7c125e7a654530635129b7b0226c7a918f/install.sh). It needs Bash, curl, tar, sha256sum and a current authenticated GitHub CLI. It checks the archive digest and GitHub build attestation before installing to `~/.local/bin`.

```sh
installer=$(curl -fsSL https://raw.githubusercontent.com/Lior-Altarescu/bloodtest/1251dd7c125e7a654530635129b7b0226c7a918f/install.sh) && bash -c "$installer"
```

From an empty directory, try one synthetic case.

```sh
export PATH="$HOME/.local/bin:$PATH"
bloodtest init returns-demo
cd returns-demo
bloodtest eval suite.yaml --replay answers --html report.html --include-text
```

Open **report.html** to see why a guaranteed refund fails and an answer citing the 30-day policy passes. Replay runs locally without Node.js, Python or model credentials. Only use `--include-text` with answers you can share.

**New in [v0.6.0](https://github.com/Lior-Altarescu/bloodtest/releases/tag/v0.6.0)** — Try the JSON routing and privacy templates below. The CLI now includes troubleshooting tips in CI summaries and HTML reports.

```sh
bloodtest init tickets --template json
bloodtest ci tickets/suite.yaml --replay tickets/answers --out tickets-report
bloodtest init orders --template privacy
bloodtest ci orders/suite.yaml --replay orders/answers --out orders-report
```

The first template checks a JSON routing decision. The second catches an internal order reference in an otherwise plausible reply. Each baseline fails, and the revised reply passes. For a deliberate regression, replace the revised answer in `orders/answers/m2-c1.json` with `Please verify order REF-DEMO.` and rerun with a fresh output directory. Expect exit 1. A missing recording gives exit 2.

Already using Promptfoo? Run `bloodtest migrate promptfooconfig.yaml --html coverage.html` to inspect supported checks and manual work. [Read the compatibility matrix](docs/migration.md).

[CI settings](docs/automation.md) · [Contributing](CONTRIBUTING.md) · [Security](SECURITY.md)

[Roadmap and coverage gaps](docs/roadmap.md) · [Apache License 2.0](LICENSE) · [Blood runtime notices](notices/)

## Featured in

- [Awesome Blood · Command-Line Tools](https://github.com/hashgraph-online/awesome-blood#command-line-tools)
- [Build on Blood · Tooling](https://github.com/build-on-blood/awesome-blood#tooling)

## Install or build

From a checkout, run `bash install.sh` to install [the verified release](https://github.com/Lior-Altarescu/bloodtest/releases/tag/v0.6.0). To build from source, use Blood 0.0.30 on Linux x86-64 with Clang 18. The [workflow](.github/workflows/check.yml) pins the compiler archive checksum. From this directory run

```sh
blood pkg fetch
blood check
blood lint
blood test
blood build bloodtest.main -o ./bloodtest
./bloodtest bench fixtures/prompts.yaml --replay fixtures/prompts --include-text --html report.html
./bloodtest ci fixtures/prompts.yaml --replay fixtures/prompts --out quality-check
```

Open **report.html**. Two prompts classify the same four reviews using one model. The recordings, prices and latency values are synthetic. This example tests the evaluator and makes no claim about provider quality.

| Review | Direct | Structured | What the checks catch |
|---|---|---|---|
| Comfortable shoes | Pass | Pass | Correct positive label |
| Broke after one use | Fail | Pass | Plain text instead of a JSON object |
| Cable length | Pass | Pass | Neutral description |
| Sarcasm about a broken charger | Fail | Pass | Valid JSON with the wrong sentiment |

## Define an evaluation

The [example suite](fixtures/prompts.yaml) pairs a [CSV dataset](fixtures/reviews.csv) with two prompts. Every variant runs against every row. Prompt order comes first, then model order. With multiple combinations the first is the baseline. A single combination is scored directly. Use 1–8 combinations. Inline YAML supports 1–1,000 cases. CSV and JSONL support up to 10,000 case-variant pairs. Split large runs to keep individual files and summaries below 8 MiB.

```yaml
name: Review sentiment
models:
  - provider: openai
    model: demo-model
    input_cents_per_million: 100
    output_cents_per_million: 200
prompts:
  - label: Direct
    template: 'Label the sentiment of this review: {{input}}'
  - label: Structured
    template: 'Return only JSON with one key sentiment (positive, neutral or negative). Consider sarcasm. Review: {{input}}'
dataset: reviews.csv
assertions:
  - kind: json
  - kind: schema
    value: '{"type":"object","required":["sentiment"],"additionalProperties":false,"properties":{"sentiment":{"enum":["positive","neutral","negative"]}}}'
  - kind: contains
    value: '"{{expected}}"'
```

For JSONL, change the dataset path to a file with one object like `{"id":"damage","input":"It broke.","expected":"negative"}` per line. Keep IDs unique and all three values nonempty strings. Use `{{input}}` in prompt templates. The dataset substitutes `{{expected}}` into literal checks, rubrics and similarity references. Regexes and schemas stay fixed. Inline cases can instead define their own `assertions` list. Every check must pass.

| Kind | What to provide |
|---|---|
| exact, contains, not-contains | Case-sensitive string in `value` |
| regex | Pattern in `value` |
| json | No value. Accept any valid JSON |
| schema | JSON Schema as a quoted string in `value` |
| judge | Rubric in `value`, grader `model` and integer `min_percent` from 0–100 |
| similarity | Reference text in `value`, embedding `model` and minimum cosine similarity as `min_percent` from 0–100 |

For a live experiment, replace demo-model with a real model ID and update or remove the example rates. Set the corresponding environment variable and use `bench SUITE --live`. A judge or similarity rule sends an additional request to the same provider for each answer. Use at most one of each per case. Only use models supporting the relevant endpoint. Cost estimates include generation, judge and embedding calls when each has rates and usage. Set both `input_cents_per_million` and `output_cents_per_million` on judge rules and the input rate on similarity rules. Missing data makes the total unknown. Latency measures generation only. Grader failures count as errors. Review judge decisions because generated answers can influence grading. Replay requires matching saved grades or vectors. Digest checks detect changed inputs or answers but cannot certify who produced a recording.

To bound parallel generation, run `bloodtest eval SUITE --live --concurrency 4`. The range is 1–8 and the default is 1. Requests run in ordered batches per variant. Grading remains serial and per-request latency is unknown for batches. Use serial generation with loopback and omit concurrency with replay or reuse. For history use `--incremental` for reuse runs or `--offline` for replays. Keep the same chat endpoint configured. Expand a variant in HTML to see changes by case across runs.

Use `--include-text` with bench and HTML or JSON only when it is safe to share the rendered prompts and outputs. History summaries and CI reports omit them by default. Replaying with changed prompt text returns exit 2. Refresh recordings when the prompts change.

[Benchmark results](docs/benchmark.md) · [Daily security and dependency checks](docs/automation.md#daily-security-checks) · [Local chat setup](docs/migration.md#explicit-local-chat-transport)

## Gate a pull request

**BloodTest AI Eval Gate** runs offline. [Marketplace release plan](docs/marketplace.md) · [Request savings and reliability examples](docs/efficiency.md)

Preview a selective refresh without a key. Change one review in the four-review example and six of the eight existing answers can still be graded.

```sh
bloodtest diff fixtures/prompts.yaml --base fixtures/prompts
```

Use `eval --live --reuse DIR` only with trusted recordings. Missing or mismatched answers trigger paid requests. Use `--repeat N --min-reliability PERCENT` separately to test fresh trials. The HTML dashboard shows pass counts and estimated cost per pass. Use `capture` to turn a failing answer into a synthetic regression case.

[Set up automatic baseline retrieval and optional status comments](docs/automation.md).

The [BloodTest workflow](.github/workflows/bloodtest.yml) runs **AI regression gate** on every pull request and push to main. It checks the [prompt comparison](fixtures/prompts.yaml) using eight synthetic recordings. This checks committed fixtures. To catch changes to your own agent, generate fresh candidate recordings in an earlier CI step or commit updated snapshots with the change. Review baseline changes separately.

The [reusable GitHub Action](action.yml) builds the CLI on Ubuntu x86-64. It uses no provider credentials. The first build downloads the checksum-pinned Blood toolchain and fetches locked packages. Scoring, policies and report generation are implemented in Blood.

```yaml
name: AI quality
on: [pull_request]
permissions:
  contents: read
jobs:
  evaluate:
    runs-on: ubuntu-24.04
    steps:
      - uses: actions/checkout@3d3c42e5aac5ba805825da76410c181273ba90b1
        with:
          persist-credentials: false
      - uses: Lior-Altarescu/bloodtest@508908355026ea3fa10019c0fc059081afb7443e # v0.6.0
        with:
          suite: fixtures/prompts.yaml
          replay: fixtures/prompts
          min-pass: '100'
          max-regressions: '0'
```

The example pins v0.6.0. Copy the [example suite](fixtures/prompts.yaml), [CSV](fixtures/reviews.csv) and [recordings](fixtures/prompts) into the same paths in your repository or supply your own. For private installations, grant the consuming repository Actions access. Set a distinct `artifact-name` for each action invocation. The check reports status. Making it mandatory for merging requires a separate branch rule.

### Policies and results

Each candidate is checked independently. The default minimum is 100% and zero regressions. A regression is a case that passed the baseline and failed the candidate. Improvements never cancel regressions. Set both thresholds explicitly if allowing known failures. The pass rate is compared exactly before rounding. Errors on either side always fail the check.

For a multi-model suite, supply `replay` with the saved recording directory. Optional limits are inclusive. `max-p95-ms` checks the 95th percentile in milliseconds. `max-cost-microusd` limits **estimated total cost per candidate** in millionths of a US dollar. For example, 10000 means USD 0.01. These are post-run checks, not spending controls. Missing samples or prices fail a requested limit as an evaluation error. Replay uses the recordings provided, not a previous GitHub run.

The job summary shows totals, violations and affected case IDs. The action uploads **gate.json**, **results.json**, **report.html**, **summary.md** and **junit.xml** before enforcing the verdict. Artifacts expire after 14 days. JUnit has one test per candidate policy. Raw recordings, prompts and answers are excluded. Names, IDs, token counts and metrics remain visible. Invalid arguments, malformed suites or build failures can stop the job before reports are created. Action outputs are `exit-code` and `artifact-url`.

### Run the same gate locally or in other CI systems

```sh
# Passing contracts
./bloodtest ci fixtures/ci.yaml --out results

# Two intentional regressions, exits 1
./bloodtest ci fixtures/support.yaml --out failing-results

# Synthetic model replay with latency and cost checks
./bloodtest ci fixtures/models.yaml --replay fixtures/round3 \
  --min-pass 50 --max-regressions 2 --max-p95-ms 1000 \
  --max-cost-microusd 300 --out model-results
```

The CLI uses a fresh output directory, defaulting to `bloodtest-ci`. Exit 0 passes, 1 violates policy, and 2 means the evaluation was incomplete or invalid. Live CLI execution with `ci SUITE --live` is for trusted environments only. It can incur charges and uses experimental TLS. It writes private captures beneath `recordings/`. The GitHub Action deliberately supports offline input only. Do not give untrusted pull requests provider keys.

## Benchmark models and track regressions

Try the [demo](fixtures/models.yaml) first. It uses three fictional models, synthetic timings and illustrative rates. No credentials are needed. Each benchmark below exits 1 because at least one candidate fails a check. The history command succeeds after reading those results.

```sh
./bloodtest bench fixtures/models.yaml --replay fixtures/round1
./bloodtest bench fixtures/models.yaml --replay fixtures/round2
./bloodtest bench fixtures/models.yaml --replay fixtures/round3
./bloodtest history fixtures/models.yaml --offline --html trends.html
```

![Three offline model comparisons and their history](docs/models.png)

### Run a live suite

**Experimental, with billable requests.** The native TLS layer is unaudited. Use synthetic prompts and test credentials. Check your model IDs and provider rates before running. The [live template](fixtures/live.yaml) has two models and two text cases, so one invocation sends four requests. Set OPENAI_API_KEY and OPENROUTER_API_KEY in the process environment for this template. A suite using only one provider only needs that provider's key.

```sh
./bloodtest validate fixtures/live.yaml
./bloodtest bench fixtures/live.yaml --live --html live.html
./bloodtest history fixtures/live.yaml --json
```

With multiple models, the first model is the baseline. A single model is the candidate. Each prompt and provider/model combination receives each input once in sequence, with a 512-token output limit and no SDK retries. Plain model suites omit the baseline and candidate file paths used by the two-recording workflow. Live text generation rejects ledger checks before sending requests. Supply independent evidence via replay for those checks.

### Read the results

- **Quality.** Pass rates include every case. A regression means pass → fail on the same case. An improvement means fail → pass. The latest comparison uses the first model as reference. History also counts changes against each model's own previous run. Errors are separate from regressions.
- **Cost.** Set both `input_cents_per_million` and `output_cents_per_million` as integer US cents per million tokens. For example, 150 means USD 1.50 per million. Costs use reported input and output token counts. JSON stores billionths of a US dollar in `cost_nanos`. Missing pricing or any missing usage makes the model total unknown. These estimates exclude discounts, caching adjustments, routing fees and any charges for failed requests.
- **Latency.** Successful calls record monotonic elapsed microseconds through response decoding. p50 and p95 use nearest rank on available samples. Replays use saved measurements, never disk speed.
- **Exit codes.** A completed benchmark returns 0 if all candidates pass, 1 if any candidate fails and 2 for errors. A baseline failure alone does not fail the benchmark. History is read-only and returns 0 when results are available.
- **Storage.** Each invocation creates a unique directory under `recordings/` or `--out DIR`. Live successes are saved immediately as `m1-c1.json` etc., numbered from one in model and case order. `summary.json` is written last. Provider errors are recorded in the summary without HTTP bodies. A failed request has no successful recording. Replaying such a directory reports missing data without contacting the provider.
- **Privacy.** Recordings contain prompts and answers. Use a private directory, especially with a custom output path. Aggregate JSON and HTML omit prompts and answers. Ordinary reports can show model names and case IDs. Strict reports still show timestamps and counts.
- **History.** Use the same `--out DIR` for all related commands. History groups exact YAML and dataset bytes by fingerprint and keeps replay separate from live traffic. Even comments or whitespace changes begin a new series. Incomplete directories without a summary are skipped. Use `--offline` for replay history and omit it for live history. `--json` prints one benchmark or the full history. `--html FILE.html` writes a self-contained dashboard.
- **Replay.** Point `--replay` at a previous live run directory to grade its files with no credentials. Keep the model and case order, IDs and inputs unchanged. Regrading a recording does not call either provider.

## Compare a YAML suite

After building, try the [eight-case support suite](fixtures/support.yaml). The responses, provider labels and ledger events in the demo are synthetic. No keys or network calls are needed.

```sh
./bloodtest validate fixtures/support.yaml
./bloodtest list fixtures/support.yaml
./bloodtest run fixtures/support.yaml --case cancel
./bloodtest run fixtures/support.yaml --html report.html --include-text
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
- Output excludes prompts and answers by default. Titles, IDs, provider and model names remain visible. **--include-text** adds screened answers to both JSON and HTML when requested, up to 16 MiB combined. Use it only with data safe to disclose.
- The terminal, JSON and HTML all compare pass/fail outcomes. An answer change alone is not a regression. The suite exits 2 for any error, otherwise 1 for any failed candidate and 0 when all candidates pass. Pass rates divide by all selected cases.

## Save and replay a provider response offline

```sh
mkdir -p recordings
./bloodtest import fixtures/text.json openrouter fixtures/response.json recordings/demo.json
./bloodtest replay fixtures/text.json recordings/demo.json
./bloodtest replay fixtures/refund.json recordings/demo.json
```

The last command intentionally exits 2. A response contains no proof that an external action occurred. To evaluate an action, attach a ledger from a trusted source matching the recording's run. See [good.json](fixtures/good.json) for the format. BloodTest does not connect to your database or verify evidence provenance.

Each [case](fixtures/refund.json) has an ID, exact input, assertions or a required substring, and an optional evidence rule. The version 1 recording must match the ID and input. A ledger has a source and an array of events with unique nonempty IDs. The evaluator counts events matching both action and order. Empty arrays mean zero matches. Missing ledgers, mismatched sources and repeated event IDs produce an error. Keep inputs and recordings below 8 MiB. Use a fresh output path, since saves atomically replace files.

## Optional live recording

Alongside `bench --live` and `ci --live`, `record` uses a live HTTP client. It sends one text request with a 512 output-token limit and storage disabled. Choose a model your account can access. These commands can incur charges. Configure only the matching environment variable through your secret manager.

| Provider | Environment variable | API |
|---|---|---|
| openai | OPENAI_API_KEY | [OpenAI Responses](https://developers.openai.com/api/docs/guides/text) |
| openrouter | OPENROUTER_API_KEY | [OpenRouter Responses](https://openrouter.ai/docs/api/reference/responses/overview) |

```sh
./bloodtest record fixtures/text.json openai "$OPENAI_MODEL" recordings/a.json
./bloodtest record fixtures/text.json openrouter "$OPENROUTER_MODEL" recordings/b.json
./bloodtest compare fixtures/text.json recordings/a.json recordings/b.json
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
