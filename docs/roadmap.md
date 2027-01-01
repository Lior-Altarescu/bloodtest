# Which evaluations can we trust?

The offline sentiment example passes two of four cases with Direct and all four with Structured. One failure is a format error and the other misreads sarcasm. These are synthetic replies, so they demonstrate grading behavior without ranking real models.

## In development for 0.5

[Selective refresh, reliability gates, capture and cost reporting](efficiency.md) are covered by synthetic tests. Shared declarative Promptfoo assertions now migrate. See the [Marketplace checklist](marketplace.md) for the independent consumer test and distribution steps.

## Next tests, in priority order

1. **Migration fidelity.** On the Paperclip sample, 40 of 91 checks were supported. Only four of 29 cases used supported checks throughout. Compare both runners against identical answers and expected verdicts. Report unsupported transforms and JavaScript separately from failed answers. Never execute imported code.
2. **Repeated trials.** Compare the new per-case pass fractions against a reviewed historical baseline. Distinguish model changes from random variation and test multiple sample sizes.
3. **Provider reliability.** Exercise timeouts, rate limits, malformed envelopes and partial streams with deterministic fixtures. Run opt-in smoke checks for each live endpoint with a small budget and synthetic data before claiming live compatibility.
4. **Consumer CI.** Verify the action from a second repository with a missing baseline, a genuine regression and an untrusted fork. Check that raw answers and credentials stay out of logs and downloadable default reports.
