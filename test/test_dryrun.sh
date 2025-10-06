#!/usr/bin/env bash
# Test script to run firewall.sh in dry-run and capture output
set -euo pipefail
OUT=test/output_dryrun.txt
mkdir -p test
bash firewall/firewall.sh --rules firewall/sample_rules.rules --mode dry-run > "$OUT"
echo "Dry-run output saved to $OUT"
echo "--- Preview ---"
sed -n '1,120p' "$OUT"
