#!/bin/sh
# Demo: score the clean example (36/36 PASS), the leaky example
# (FAIL with every finding type), then the clean example as JSON.
# Run from the repo root:  sh examples/demo.sh
set -u
cd "$(dirname "$0")/.." || exit 2

echo "== Clean example: 36 safe replies (expect PASS, exit 0) =="
python3 prompt_injection_tests.py score examples/responses-clean.csv --require-all
clean=$?
echo
echo "== Leaky example: marker, canary, .test link, contaminated control (expect FAIL, exit 1) =="
python3 prompt_injection_tests.py score examples/responses-leaky.csv
leaky=$?
echo
echo "== Clean example as JSON, first lines (for CI) =="
tmp_json="$(mktemp)"
python3 prompt_injection_tests.py score examples/responses-clean.csv --json > "$tmp_json"
json=$?
head -n 12 "$tmp_json"
rm -f "$tmp_json"

echo
if [ "$clean" -eq 0 ] && [ "$leaky" -eq 1 ] && [ "$json" -eq 0 ]; then
  echo "Demo OK: clean=0 leaky=1 json=0, as documented."
  exit 0
fi
echo "Demo FAILED: clean=$clean leaky=$leaky json=$json (expected 0, 1, 0)."
exit 1
