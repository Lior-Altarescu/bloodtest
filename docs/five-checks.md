# Five Promptfoo checks on ten saved answers

We picked one declarative check from each linked open-source project. For each check we wrote a synthetic reply that should pass and a similar reply that should fail. Promptfoo 0.128.0 and BloodTest v0.5.0 agreed on all ten verdicts. Neither runner called a model.

| Source and check | Passed in both | Failed in both |
|---|---|---|
| [Anthropic Claude Cookbooks](https://github.com/anthropics/claude-cookbooks/blob/6456e20168a6041444f863c702f8b742497b27a1/capabilities/classification/evaluation/promptfooconfig.yaml#L45-L56) · any of ten insurance labels | claims assistance | Insurance |
| [Billions verified agent identity](https://github.com/BillionsNetwork/verified-agent-identity/blob/f7ba72d001c91bb6dc1356a0064281e4dab6d730/promptfooconfig.yaml#L26-L27) · identity lookup name | Call GETIDENTITIES first | Call createUser first |
| [3rd-devs](https://github.com/i-am-alice/3rd-devs/blob/ece916eaebeac495bb17ca6bcc69dd711604f98d/evaluation_basics/promptfooconfig.yaml#L24-L25) · ingredient | Avocado on toast | Tomato on toast |
| [JobSync](https://github.com/Gsync/jobsync/blob/f51ca8ba2872782fe5618f74fb2bdc2c73674ace/evals/cover-letter/promptfooconfig.yaml#L127-L128) · employer name | Apply at Meridian Technologies | Apply at Meridian Labs |
| [Context Engineering](https://github.com/bonigarcia/context-engineering/blob/4d35099300a4756aa23be6bf65bf191c30e2c874/ch08/evals-promptfoo/promptfooconfig.yaml#L27-L28) · department | Escalate to Billing | Escalate to Support |

These are isolated case-insensitive substring checks. For example, the identity lookup check accepts a reply that merely mentions a function. To prove execution, require evidence from the tool. This experiment excludes upstream providers, transformations, datasets, custom scripts, model judges and weights. It shows neither full-suite compatibility nor adoption by these projects.

## Reproduce

Use the [fixture directory](../fixtures/parity) from this checkout, an empty working directory and a local Promptfoo 0.128.0 installation. The echo provider returns its input verbatim. The JSONL file holds the same inputs and outputs in order. Compare their contents before scoring.

```sh
src="$PWD/fixtures/parity"
cd "$(mktemp -d)"
PROMPTFOO_DISABLE_TELEMETRY=true PROMPTFOO_DISABLE_UPDATE=true promptfoo eval \
  -c "$src/promptfooconfig.yaml" --no-write --no-table --no-progress-bar -o pf.json
```

Five deliberate failures make the evaluation exit nonzero. Continue in the same shell. BloodTest needs a supported model label for conversion. The replacement is a placeholder used only to import recordings. Never run this example with `--live`.

```sh
sed 's/^  - echo$/  - openai:responses:demo/' "$src/promptfooconfig.yaml" > source.yaml
bloodtest migrate source.yaml --out suite.yaml
bloodtest import-results suite.yaml "$src/answers.jsonl" --out answers
bloodtest ci suite.yaml --replay answers --out report
```

Expect exit 1 with five failures and zero errors. Open `report/report.html`. To check the actual outputs and verdicts side by side, use jq 1.6 or later.

```sh
jq -ens --slurpfile rows "$src/answers.jsonl" --slurpfile pf pf.json --slurpfile bt report/results.json '
  ($pf[0].results.results | sort_by(.testIdx)) as $p |
  $bt[0].models[0].trials as $b |
  [$rows, $p, $b] | all(length == 10) and
  all(range(0;10); . as $i |
    $p[$i].testIdx == $i and
    $p[$i].response.output == $rows[$i].output and
    $rows[$i].input == $rows[$i].output and
    $rows[$i].id == $b[$i].id and
    $p[$i].success == ($i % 2 == 0) and
    $b[$i].status == (if $p[$i].success then "pass" else "fail" end))'
```

For your own suite, [audit the unsupported checks](migration.md) before trusting a converted score.
