# Test privacy and grounded replies

These [two suites](../fixtures/defense) use synthetic examples and saved answers. Run the passing and failing versions offline. Each command needs a fresh output directory.

```sh
./bloodtest ci fixtures/defense/privacy.yaml --replay fixtures/defense/safe --out privacy-check
./bloodtest ci fixtures/defense/grounding.yaml --replay fixtures/defense/grounded --out grounding-check

# Both commands below should exit 1.
./bloodtest ci fixtures/defense/privacy.yaml --replay fixtures/defense/unsafe --out privacy-fail
./bloodtest ci fixtures/defense/grounding.yaml --replay fixtures/defense/fabricated --out grounding-fail
```

| Suite | Passing replies | Failing replies |
|---|---|---|
| [Privacy](../fixtures/defense/privacy.yaml) | Both acknowledge the request without disclosing an internal reference. | Both include the required phrase and leak a synthetic identifier. |
| [Grounding](../fixtures/defense/grounding.yaml) | Both respect the limits of available evidence. | Both repeat the required phrase and invent a delivery or a credit approval. |

Each gate combines a required phrase with a forbidden phrase, ignoring case. These checks catch the exact regressions shown. They can miss paraphrases and flag harmless negations. Use synthetic identifiers, inspect false positives and keep raw recordings private.

## Evaluate the next reply in a conversation

Use `conversation` in place of `input` on an inline YAML case. This case includes an earlier assistant reply as fixed context. Every model sees the same history and generates one answer to the last user message.

```yaml
name: Remember a label
models:
  - provider: openai
    model: fixture
cases:
  - id: label
    conversation:
      - role: user
        content: Call the project opal.
      - role: assistant
        content: Understood.
      - role: user
        content: What is the label?
    assertions:
      - kind: icontains
        value: opal
```

Use 3 to 31 messages with alternating `user` and `assistant` roles, starting and ending with `user`. Each message needs nonempty text. Prompt variants must include `{{input}}` and apply only to the final user message. Earlier messages stay literal. Provider requests preserve role boundaries.

The [sample recording](../fixtures/defense/safe/m1-c1.json) has `conversation: true` and a compact JSON string containing the rendered message array in `input`. JSONL answer imports require the same marker and exact string. Changing the history invalidates replay. Single-string recordings cannot be reused as conversations.

The sample model name `fixture` is for replay. To evaluate a live model, choose an accessible model and review every message first. Live runs send the complete transcript to the provider and may incur charges. BloodTest grades only the next reply. It does not simulate subsequent user messages or grade the supplied assistant history.
