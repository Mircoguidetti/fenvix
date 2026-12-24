#!/bin/bash
# Second way of threshold.py: customer_cost.awk with the prices of 8 FPGAs multiplied by n / 8.      Usage: bash threshold.sh
set -euo pipefail
there=$(cd "$(dirname "$0")/../obiettivo-uvm" && pwd); inputs=$(mktemp); trap 'rm -f "$inputs"' EXIT
for n in 1 2 4 8; do
  awk -v n="$n" '$1 == "F2" || $1 == "PRICE" {$2 = $2 * n / 8} {print}' "$there/customer_inputs.txt" > "$inputs"
  awk -f "$there/customer_cost.awk" "$inputs" | grep -E '^need, 8 FPGAs, (2|4|8) h, Verilator' | sed "s/8 FPGAs/$n FPGAs/" | awk '{print}
    {r = $NF; for (b = .2; b < .6; b += .3) for (u = 0; u < 3; u += 2.5) { d = (1 - b * .75) / r - b / 4 - u * .024631 * (1 - b)
      if (d > 0) printf "    bench %d %%, trip %g us: engine alone %.2f\n", 100 * b + .5, u, (1 - b) / d; else printf "    bench %d %%, trip %g us: impossible\n", 100 * b + .5, u }}'
done
