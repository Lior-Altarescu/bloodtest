# BloodTest vs Promptfoo · local chat benchmark

**BloodTest finished sooner with a fast local provider. Promptfoo finished sooner at 150 ms per request. Both sent the same number of requests.**

[Raw measurements](benchmark.csv) · [BloodTest source used](https://github.com/Lior-Altarescu/bloodtest/tree/7718789e203f824e8792821f24b56c934845f030) · [Promptfoo 0.128.0](https://www.npmjs.com/package/promptfoo/v/0.128.0)

## Time from CLI launch through JSON output

All times are seconds. Lower is better. Cold means an empty answer cache. Warm means the same suite with the previous answers available. Edit changes the input for 10% of cases.

| Cases | Added delay per request | Run | BloodTest | Promptfoo | Requests each |
|---:|---:|---|---:|---:|---:|
| 100 | 0 ms | Cold | 0.0576 | 4.6264 | 100 |
| 100 | 0 ms | Warm | 0.0024 | 2.0673 | 0 |
| 100 | 0 ms | Edit | 0.0121 | 2.4643 | 10 |
| 1,000 | 0 ms | Cold | 0.7091 | 31.4816 | 1,000 |
| 1,000 | 0 ms | Warm | 0.0147 | 3.8855 | 0 |
| 1,000 | 0 ms | Edit | 0.1475 | 7.3156 | 100 |
| 10,000 | 0 ms | Cold | 6.1334 | 56.0354 | 10,000 |
| 10,000 | 0 ms | Warm | 0.1364 | 12.2429 | 0 |
| 10,000 | 0 ms | Edit | 1.4224 | 20.6310 | 1,000 |
| 100 | 30 ms | Cold | 3.1695 | 5.5806 | 100 |
| 100 | 150 ms | Cold | 15.1690 | 8.6050 | 100 |

Median of three runs per cell except 10,000, which is a single observation. Promptfoo used a concurrency limit of four, raised to 32 at 10,000. BloodTest ran sequentially. An extra serial Promptfoo control at 100 cases with zero added delay took 12.95 seconds median. The provider and benchmark ran in a shared container. Some runs overlapped. Results characterize this fixture and environment only.

## Memory, accuracy and cost

- At 1,000 cold cases the median reported peak RSS was 21.34 MiB for BloodTest and 442.04 MiB for Promptfoo. At 10,000 cold cases it was 28.38 and 752.22 MiB. Linux wait4 high-water marks can include inherited launcher memory. The provider is separate.
- Each tool returned the expected verdict for all 41,100 paired evaluations, including 4,110 intentional failures. The extra 300 serial control evaluations are excluded. The fixture tests one case-sensitive substring assertion. It cannot establish general grading parity.
- Each tool sent 15,260 requests in the paired scenarios. The local server returned identical synthetic usage of 10 input and 2 output tokens per call. Both avoided 90% of requests after a 10% edit. Neither incurred API charges. Equal per-token rates would produce equal generation estimates. No conclusions about real bills, judge fees, retries or hosted inference follow from this test.

## Reproduction protocol

Linux x86-64, Node 24.24.0, four CPU quota, 6 GiB RAM, Blood SDK 0.0.30. Use a fresh directory per tool, repetition, size and delay. Install Promptfoo 0.128.0 locally. Build the native executable once. Exclude installation and compilation from CLI timings. GitHub Actions includes setup and compilation, so measure end-to-end jobs separately.

1. Use a local HTTP/1.1 OpenAI chat completions fixture on the numeric loopback address, with TCP_NODELAY. For zero-based index i send the single user message `review-i`. Return NO for multiples of ten and YES otherwise. Use model demo, finish_reason stop and the token counts above. Sleep for the indicated delay before each response. Count POSTs on the server.
2. Use a BloodTest CSV with id, input, expected columns, one chat model named demo and one contains YES assertion. Set BLOODTEST_LOOPBACK_ONLY=1 and BLOODTEST_CHAT_URL to the fixture URL ending in /v1/chat/completions. For Promptfoo use the same inputs in test variables, prompt `{{input}}`, defaultTest.assert contains YES and openai:chat:demo with apiBaseUrl pointing at the fixture's /v1. Use dummy credentials. Isolate PROMPTFOO_CACHE_PATH for each series. Disable telemetry.
3. Run the commands below, preserving each tool's cache through cold, warm and edit. For edit, replace review with changed for indices where i modulo 10 equals 1. Keep case IDs stable. Verify every returned case against its expected verdict. Reject missing rows and provider errors. The expected failure exits are 1 for BloodTest and 100 for Promptfoo.
4. Compare the separate invocation times including serialization. BloodTest writes one recording per fresh generation plus a summary. Promptfoo exports its richer result format. The two CLI workloads differ in output and cache implementation.

```sh
bloodtest eval suite.yaml --live --json --out runs > cold.json
bloodtest eval suite.yaml --cached --json --out runs > warm.json
# After changing the inputs, use the exact cold run directory.
bloodtest eval suite.yaml --live --reuse "$cold_run" --json --out runs > edited.json

# Repeat this command for each phase with the appropriate input file.
promptfoo eval -c pf.json --no-write --no-table --no-progress-bar -j 4 -o pf-result.json
```

## What to improve

1. Add bounded parallel requests with provider limits, deterministic result ordering, cancellation and retry budgets. Retest with 150 ms and higher latency.
2. Measure cold Action installation separately and evaluate verified prebuilt binaries.
3. Extend parity tests to JSON schemas, Unicode, graded answers and unsupported checks. Measure the total cost of grading and retries before recommending a cheaper model.
