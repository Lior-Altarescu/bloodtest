# How much would this change cost?

The sentiment example has two prompts and four reviews. Change one review and both prompts need a new answer for it. The remaining six answers still match. Regrade all eight against the latest rules.

## Try it without a key

Run from a source checkout with the new CLI on your PATH.

```sh
demo=$(mktemp -d)
cp fixtures/{prompts.yaml,reviews.csv} "$demo/"
bloodtest diff "$demo/prompts.yaml" --base fixtures/prompts
sed -i 's/It broke after one use./It broke again./' "$demo/reviews.csv"
bloodtest diff "$demo/prompts.yaml" --base fixtures/prompts --json
```

| Synthetic scenario | Reusable | Fresh generations needed | Estimated generation cost avoided |
|---|---:|---:|---:|
| Unchanged | 8/8 | 0 | $0.000324 |
| One changed input | 6/8 | 2 | $0.000253 |

In the second row 75% of generation requests are reusable. The estimate multiplies recorded tokens by the current suite rates. It excludes judge calls and cannot predict the length of new answers. Missing usage or rates produce an unknown estimate. Both previews make zero requests. These numbers are illustrative, with no billing data.

## Refresh a trusted run

```sh
bloodtest diff suite.yaml --base private/run-123
# The following command can incur charges. Check the preview first.
bloodtest eval suite.yaml --live --reuse private/run-123 --out private --html report.html
```

The base is a directory of trusted recordings, such as a reviewed checkout or a previous live run. The GitHub workflow checks out the exact PR base SHA. A Git ref alone is insufficient. Files match by position, version, case ID, rendered prompt, provider and requested model. A reordered suite may miss safe matches. Missing, unreadable, stale or malformed entries can trigger fresh requests, up to the entire matrix. Even an all-hit live run requires credentials.

Use only trusted data and the same model revision, account and settings. Aliases can drift. Force a full refresh by omitting `--reuse` when measuring current model behavior. The [explicit loopback transport](migration.md#explicit-local-chat-transport) can reuse matching endpoint fingerprints. Other custom endpoints, external evidence, judges, embeddings and repeated trials are excluded from selective reuse. Reused answers are graded again, even when the previous answer failed. The new private directory includes both fresh and copied answers. Incremental runs are separated from ordinary live history. Recorded latency includes old observations.

## Gate reliability

```sh
d=$(mktemp -d)
cp -r fixtures/round1 "$d/trial-1"
cp -r fixtures/round3 "$d/trial-2"
bloodtest eval fixtures/models.yaml --repeat 2 --replay "$d" --min-reliability 50 --out "$d/runs" --html "$d/trials.html"
```

The percentage applies to each candidate case across this invocation. In a multi-variant suite the first variant is the control. Two passes out of three clear 66% and fail 67%. Missing evidence on either side always exits 2. A threshold violation exits 1. Without the option every candidate trial must pass. The HTML report shows counts per case and full estimated generation cost per successful answer for the latest trial. Run `history --offline` with a suite and output directory to inspect earlier replay runs.

## Turn an incident into a test

```sh
bloodtest capture fixtures/prompts/m1-c2.json --input 'Classify a broken toy as JSON.' --expect sentiment --out new-case
bloodtest validate new-case/suite.yaml
```

Capture checks that the recorded answer lacks the expected literal. It writes a synthetic YAML case with the input and expectation you supplied and a placeholder model. It never exports the original input, answer, ID or provider metadata. Supply sanitized values because command arguments may enter shell history. Review the model and assertion before running. This first version only supports case-sensitive substring checks.

## Measurement notes

In the HTTP stub test in [efficiency_tests.blood](../cli/efficiency_tests.blood), a cold two-model run sent two generation requests. Changing one model sent one. Reusing the unchanged original sent zero. The changed assertion still failed on the reused answer.

For local timing, compare the previous 0.4.0-dev binary and this 0.5.0-dev build with Blood 0.0.30 on Linux x86-64. Use ten identical copies of fixtures/prompts under trial-1 through trial-10. Alternate binary order, discard five warmups per binary, use fresh output directories and compare every verdict. Measure process launch through exit, including JSON output and file writes.

```sh
bloodtest eval fixtures/prompts.yaml --replay "$trials" --repeat 10 --json --out "$fresh"
```

| Local sample, 100 runs each | Median | p95 |
|---|---:|---:|
| Previous build | 4.04 ms | 5.13 ms |
| New build | 3.89 ms | 4.73 ms |

All 80 verdicts matched per invocation. Results overlap on this small, warm-filesystem workload. This is a development measurement, with no evidence yet of a general speed advantage over other tools.
