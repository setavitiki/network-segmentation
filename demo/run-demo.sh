#!/usr/bin/env bash
# Run all six attack scenarios against BOTH rule sets and print one report.
#
#   ./demo/run-demo.sh            # baseline first, then final
#   ./demo/run-demo.sh baseline   # one ruleset only
#   ./demo/run-demo.sh final
#
# The lab must already be up (./lab.sh up). Each scenario sends connectivity probes that reach the
# target host on the baseline rules (attack succeeds) and are dropped on the final rules (attack
# stopped). A PASS means the hop did what that ruleset is supposed to do.
set -u
cd "$(dirname "$0")/.."
SCENARIOS=(01-stolen-vpn 02-phished-staff 03-building-vendor 04-legacy-host 05-byod 06-quarantine)
SETS=("$@"); [ ${#SETS[@]} -eq 0 ] && SETS=(baseline final)

for set_name in "${SETS[@]}"; do
  echo "=================================================================="
  echo "  RULE SET: $set_name"
  echo "=================================================================="
  ./lab.sh rules "$set_name" >/dev/null 2>&1
  sleep 1
  for s in "${SCENARIOS[@]}"; do
    bash "demo/$s.sh" "$set_name"
  done
  echo
done

echo "Done. Expected summary:"
echo "  baseline  - every attack hop ALLOWED (segmentation not yet enforced)"
echo "  final     - over-reach hops BLOCKED; only documented paths (R-19, R-40, R-59) stay open."
