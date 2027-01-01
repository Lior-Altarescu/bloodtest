#!/usr/bin/env bash
set -euo pipefail
be=${1:?absolute CLI path}
src=$PWD/fixtures/parity
d=$(mktemp -d)
cd "$d"
expect() {
  local want=$1 code=0
  shift
  "$be" "$@" >stdout 2>stderr || code=$?
  test "$code" = "$want"
}
for t in returns privacy json; do
  expect 0 init "$t" --template "$t"
  expect 2 init "$t" --template "$t"
  expect 0 ci "$t/suite.yaml" --replay "$t/answers" --out "out-$t" --privacy strict
  jq -e '[.models[].passed] == [0,1]' "out-$t/results.json"
done
expect 2 init unknown --template typo
test ! -e unknown
expect 2 ci json/suite.yaml --replay json/answers --privacy strict --baseline private@example.invalid --out missing
grep -q 'Cannot read the baseline' stderr
if grep -Fq 'private@example.invalid' stderr; then exit 1; fi
expect 2 ci json/suite.yaml --replay json/answers --privacy strict --baseline out-json/gate.json --out malformed
grep -q 'Invalid baseline' stderr
expect 2 ci json/suite.yaml --replay json/answers --privacy strict --baseline out-privacy/results.json --out mismatch
grep -q 'Baseline differs' stderr
sed 's/^  - echo$/  - openai:responses:demo/' "$src/promptfooconfig.yaml" > source.yaml
expect 0 migrate source.yaml --out suite.yaml
expect 0 import-results suite.yaml "$src/answers.jsonl" --out answers
expect 1 ci suite.yaml --replay answers --out report --privacy strict
jq -e '[.models[0].trials[].status] == ["pass","fail","pass","fail","pass","fail","pass","fail","pass","fail"]' report/results.json
grep -q 'requires 10 of 10' report/summary.md
grep -q 'requires 10 of 10' report/report.html
