# Second way of allcores_cost.py: dollar cents per second, run by run. Usage: awk -F= -f allcores_cost.awk ../verilator-lr10/aws/limits.sh ../verilator-lr10/aws/prices.txt
!/^#/ && NF == 2 { v[$1] = $2 }
END {
  second = (v["c8a.16xlarge"] * 100 + v["DISK_GB"] * 8 / 730 + 0.5) / 3600        # cents of a dollar
  euro = 1.22 / 108.55
  printf "c8a.16xlarge: %.4f EUR per hour; ceiling %.2f EUR\n", second * 3600 * euro, second * 60 * (v["CEILING_MIN"] + v["START_MIN"]) * euro
  split("6 9.27 12", k, " "); split("5 10", q, " ")
  for (i = 1; i <= 2; i++) for (j = 1; j <= 3; j++) {
    s = 0
    for (r = 1; r <= q[i]; r++) { s += 451.524 / k[j] + 5; s += 491.403 / k[j] + 5 }
    end = v["TYPICAL_MIN"] + s / 60
    printf "%d pairs at %.2f kHz: %.1f min, %.2f EUR more; ends at minute %.0f of a typical run, %s\n", q[i], k[j], s / 60, s * second * euro, end, (end <= v["FINAL_END_MIN"] ? "fits" : "DOES NOT FIT") } }
