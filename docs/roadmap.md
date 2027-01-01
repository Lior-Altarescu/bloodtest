# Which evaluations can we trust?

The offline sentiment example passes two of four cases with Direct and all four with Structured. One failure is a format error and the other misreads sarcasm. These are synthetic replies, so they demonstrate grading behavior without ranking real models.

## Next tests, in priority order

1. **Migration fidelity.** On the Paperclip sample, 40 of 91 checks were supported. Only four of 29 cases used supported checks throughout. Compare both runners against identical answers and expected verdicts. Report unsupported transforms and JavaScript separately from failed answers. Never execute imported code.
2. **Repeated trials.** Replay three answers for a single case with two passes and one failure. Show the pass fraction, distinguish missing evidence from failure, and test a minimum pass-rate gate against a reviewed baseline.
3. **Provider reliability.** Exercise timeouts, rate limits, malformed envelopes and partial streams with deterministic fixtures. Run opt-in smoke checks for each live endpoint with a small budget and synthetic data before claiming live compatibility.
4. **Consumer CI.** Verify the action from a second repository with a missing baseline, a genuine regression and an untrusted fork. Check that raw answers and credentials stay out of logs and downloadable default reports.
