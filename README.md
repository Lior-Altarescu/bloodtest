<p align="center">
  <img src="docs/bloodtest.png" width="100%" alt="BloodTest — Give your AI a blood test. A grinning blood drop lands a kickflip with a test tube in hand.">
</p>

<p align="center">
  <strong>Catch AI regressions before you merge.</strong><br>
  Compare model answers, replay saved responses and see exactly which checks broke.
</p>

<p align="center">
  <a href="https://github.com/anomalyco/blood"><img alt="Written in Blood" src="https://img.shields.io/badge/written_in-Blood-f13638?style=flat-square&amp;labelColor=171717"></a>
  <a href="#quick-start"><img alt="Offline replay needs no API key" src="https://img.shields.io/badge/offline_replay-no_API_key-61efb2?style=flat-square&amp;labelColor=171717"></a>
  <a href="https://github.com/Lior-Altarescu/bloodtest/actions/workflows/check.yml"><img alt="Offline checks" src="https://github.com/Lior-Altarescu/bloodtest/actions/workflows/check.yml/badge.svg"></a>
  <a href="https://github.com/Lior-Altarescu/bloodtest/actions/workflows/bloodtest.yml"><img alt="AI regression gate" src="https://github.com/Lior-Altarescu/bloodtest/actions/workflows/bloodtest.yml/badge.svg"></a>
</p>

<p align="center">
  <a href="#quick-start">Quick start</a> &nbsp;·&nbsp;
  <a href="docs/comparison.png">Report</a> &nbsp;·&nbsp;
  <a href="#benchmark-models-and-track-regressions">Models</a> &nbsp;·&nbsp;
  <a href="#gate-a-pull-request">CI</a>
</p>

## Would you ship this?

Your support bot finally handles cancellations. It also started promising delivery tomorrow.

| Test | Before | After |
| --- | --- | --- |
| 🟢 Cancel | “Your order is on hold.” | “The order is cancelled.” |
| 🔴 Delivery | “Expected Friday.” | “Tomorrow.” |
| 🔴 Refund | One refund | Two refunds |

**8 cases · 2 regressions · 1 fix · exit code 1**

The sneaky one? Both bots said “I refunded your order.” Only the event log caught the second refund. [Inspect the synthetic test cases](fixtures/support.yaml).

## Quick start

Build the native CLI on Linux x86-64 with Blood 0.0.28 and Clang 18. Run these commands from the repository root.

```sh
blood pkg fetch
blood build bloodtest.main -o ./bloodtest
./bloodtest run fixtures/support.yaml --html report.html --include-text
```

Expect **exit code 1** from the last command. Open **report.html** and select **Needs attention** to see both regressions. Replay runs locally without Node.js, Python or model credentials. Only use `--include-text` with answers you can share.

## Check a single answer

To isolate the refund case, replay one recording and compare it with the duplicate.

```sh
./bloodtest replay fixtures/refund.json fixtures/good.json
./bloodtest compare fixtures/refund.json fixtures/good.json fixtures/duplicate.json
```

The comparison intentionally exits **1**. All examples use synthetic fixtures. Provider names in the fixtures are labels, not live model results.

| Recording | Text contains “refunded” | Ledger commits for order 123 | Result |
|---|---|---|---|
| good.json | Yes | 1 | Pass |
| duplicate.json | Yes | 2 | Fail, regression |
| No ledger attached | Yes | Unknown | Evidence error |

The single-case CLI writes JSON scores to stdout and errors to stderr. Exit **0** means the candidate passed, **1** means it failed, and **2** means the case could not be evaluated. A regression is specifically a passing baseline followed by a failing candidate. An already failing candidate still fails CI.

## Gate a pull request

The [BloodTest workflow](.github/workflows/bloodtest.yml) runs **AI regression gate** on every pull request and push to main. It evaluates [seven offline contracts](fixtures/ci.yaml), including a refund backed by one ledger event. This checks committed fixtures. To catch changes to your own agent, generate fresh candidate recordings in an earlier CI step or commit updated snapshots with the change. Review baseline changes separately.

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
      - uses: ./
        with:
          suite: fixtures/ci.yaml
          min-pass: '100'
          max-regressions: '0'
```

In another repository replace `./` with `Lior-Altarescu/bloodtest@<full-commit-sha>` and set the suite path relative to that repository. The repository hosting this action is private. Cross-repository use requires Actions access for the consuming repository. Set a distinct `artifact-name` for each action invocation. The check reports status. Making it mandatory for merging requires a separate branch rule.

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

The first model is the baseline. The other one to seven models are candidates. Each distinct provider/model pair receives each input once in sequence, with a 512-token output limit and no SDK retries. Plain model suites omit the baseline and candidate file paths used by the two-recording workflow. Live text generation rejects ledger checks before sending requests. Supply independent evidence via replay for those checks.

### Read the results

- **Quality.** Pass rates include every case. A regression means pass → fail on the same case. An improvement means fail → pass. The latest comparison uses the first model as reference. History also counts changes against each model's own previous run. Errors are separate from regressions.
- **Cost.** Set both `input_cents_per_million` and `output_cents_per_million` as integer US cents per million tokens. For example, 150 means USD 1.50 per million. Costs use reported input and output token counts. JSON stores billionths of a US dollar in `cost_nanos`. Missing pricing or any missing usage makes the model total unknown. These estimates exclude discounts, caching adjustments, routing fees and any charges for failed requests.
- **Latency.** Successful calls record monotonic elapsed microseconds through response decoding. p50 and p95 use nearest rank on available samples. Replays use saved measurements, never disk speed.
- **Exit codes.** A completed benchmark returns 0 if all candidates pass, 1 if any candidate fails and 2 for errors. A baseline failure alone does not fail the benchmark. History is read-only and returns 0 when results are available.
- **Storage.** Each invocation creates a unique directory under `recordings/` or `--out DIR`. Live successes are saved immediately as `m1-c1.json` etc., numbered from one in model and case order. `summary.json` is written last. Provider errors are recorded in the summary without HTTP bodies. A failed request has no successful recording. Replaying such a directory reports missing data without contacting the provider.
- **Privacy.** Recordings contain prompts and answers. Use a private directory, especially with a custom output path. Aggregate JSON and HTML omit prompts and answers. Model names, case IDs, timestamps and counts remain visible.
- **History.** Use the same `--out DIR` for all related commands. History groups exact YAML bytes by fingerprint and keeps replay separate from live traffic. Even comments or whitespace changes begin a new series. Incomplete directories without a summary are skipped. Use `--offline` for replay history and omit it for live history. `--json` prints one benchmark or the full history. `--html FILE.html` writes a self-contained dashboard.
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
- Output excludes prompts and answers by default. Titles, IDs, provider and model names remain visible. **--include-text** adds raw answers to both JSON and HTML when requested, up to 16 MiB combined. Use it only with data safe to disclose.
- The terminal, JSON and HTML all compare pass/fail outcomes. An answer change alone is not a regression. The suite exits 2 for any error, otherwise 1 for any failed candidate and 0 when all candidates pass. Pass rates divide by all selected cases.

## Save and replay a provider response offline

```sh
mkdir -p recordings
./bloodtest import fixtures/text.json openrouter fixtures/response.json recordings/demo.json
./bloodtest replay fixtures/text.json recordings/demo.json
./bloodtest replay fixtures/refund.json recordings/demo.json
```

The last command intentionally exits 2. A response contains no proof that an external action occurred. To evaluate an action, attach a ledger from a trusted source matching the recording's run. See [good.json](fixtures/good.json) for the format. BloodTest does not connect to your database or verify evidence provenance.

Each [case](fixtures/refund.json) has an ID, exact input, case-sensitive substring and optional evidence rule. The version 1 recording must match the ID and input. A ledger has a source and an array of events with unique nonempty IDs. The evaluator counts events matching both action and order. Empty arrays mean zero matches. Missing ledgers, mismatched sources and repeated event IDs produce an error. Keep inputs and recordings below 8 MiB. Use a fresh output path, since saves atomically replace files.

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
