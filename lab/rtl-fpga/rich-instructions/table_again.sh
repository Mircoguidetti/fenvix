#!/bin/bash
# The numbers of table.py a second time, without its code: the cycles of today by hand from ../multi-fpga/github/results/run2-86c3a8fd2.txt,
# the rest with grep and awk.    bash table_again.sh results/longest-path.txt LOG...
paths=$1; shift
grep -hE '^RESULT (joined|rich|rich-cores) \S+ [0-9]+ \{' "$@" | sed -E 's/.*RESULT (\S+) (\S+) ([0-9]+) .*"cycles": ([0-9]+), "longer.*/\2 \1 \3 \4/' | sort -u | awk -F'|' -v paths="$paths" '
  BEGIN {
    today["18x17 1"] = 2065; today["18x17 2"] = 2080; today["18x17 3"] = 2064; today["18x18 1"] = 2414; today["18x18 2"] = 2228; today["18x18 3"] = 2239
    while ((getline line < paths) > 0) {
      if (split(line, p, / *\| */) < 7 || (p[1] != "core" && p[1] != "lane")) continue
      split(p[4], ns, " / "); k = p[1] " " p[2]
      if (!(k in first)) first[k] = ns[2]
      if (!(k in best) || ns[2] < best[k]) best[k] = ns[2]
    }
  }
  function larger(a, b) { return a + 0 > b + 0 ? a : b }
  { split($0, x, " "); k = x[1] " " x[2]; n[k]++; took[k, x[3]] = x[4]; less[k, x[3]] = 100 * (today[x[1] " " x[3]] - x[4]) / today[x[1] " " x[3]] }
  function middle(a, b, c) { return a + b + c - larger(a, larger(b, c)) + larger(-a, larger(-b, -c)) }
  END {
    j = "18x17 joined"
    for (k in n) if (k ~ /^18x17 rich/ && n[j] == 3 && n[k] == 3) {
      for (i = 1; i <= 3; i++) y[i] = 100 * (took[j, i] - took[k, i]) / took[j, i]
      printf "%s against joined: %.1f %.1f %.1f, median %.1f\n", k, y[1], y[2], y[3], middle(y[1], y[2], y[3])
    }
    for (k in n) {
      if (n[k] != 3 || !((k, 1) in less) || !((k, 2) in less) || !((k, 3) in less)) { print k ": not the three seeds, once each"; continue }
      a = less[k, 1]; b = less[k, 2]; c = less[k, 3]
      m = middle(a, b, c)
      if (k ~ /joined/) { printf "%s: %.1f %.1f %.1f, median %.1f\n", k, a, b, c, m; continue }
      new = best["core field step"]; sheet = first["core today"]; strict = best["core today"]
      if (k ~ /^18x17/) { new = larger(new, k ~ /cores$/ ? first["lane today"] : best["lane field step"]); sheet = larger(sheet, first["lane today"]); strict = larger(strict, best["lane today"]) }
      printf "%s: %.1f %.1f %.1f, median %.1f; clock lost %.1f or %.1f; left %.1f or %.1f\n", k, a, b, c, m, l = larger(0, 100 * (1 - sheet / new)), s = larger(0, 100 * (1 - strict / new)), m - l, m - s
    }
  }' | sort
