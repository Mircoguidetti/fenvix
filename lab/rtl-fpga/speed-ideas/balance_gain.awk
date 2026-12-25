# Second way for balance_gain.py, written apart. Usage: awk -F, -v pairs="1.068:1.028 1.068:1.000" -f balance_gain.awk lane_numbers.csv
NR > 1 { n++; s += $2; r = $3 * 315 / $2; if (n == 1 || r < lo) lo = r; if (r > hi) hi = r; if ($3 > top) { top = $3; load = $2 / 315 }; if ($2 > full) full = $2 }
END {
  m = s / n; e = (1 - 1933 / top) / (1 - 552618 / 420 / load)
  printf "today %d; fullest FPGA %d = mean x %.3f; cycles per instruction per core %.3f-%.3f; elasticity %.2f\n", top, full, full / m, lo, hi, e
  k = split(pairs, P, " ")
  for (i = 1; i <= k; i++) { split(P[i], q, ":"); c = q[2] / q[1] - 1
    printf "fullest from mean x %.3f to %.3f|load %+.1f %%|cycle %.0f to %.0f (%+.1f to %+.1f %%)|2272 becomes %.0f to %.0f\n", q[1], q[2], 100 * c, top + top * e * c, top + top * c, 100 * e * c, 100 * c, 2272 + 2272 * e * c, 2272 + 2272 * c }
}
