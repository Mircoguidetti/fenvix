# Way 2 of calendar.py: no recursion, the ends are relaxed until nothing changes. Prints case, id, start, end.
# Use: awk -F, -f calendar.awk works.csv
NR > 1 { n++; id[n] = $1; d["plan", $1] = $2; d["trouble", $1] = $2 + $3; dep[$1] = $4 }
END {
  c[1] = "plan"; c[2] = "trouble"
  for (k = 1; k <= 2; k++) {
    do {
      moved = 0
      for (i = 1; i <= n; i++) {
        s = 0; m = split(dep[id[i]], q, " ")
        for (j = 1; j <= m; j++) if (e[c[k], q[j]] > s) s = e[c[k], q[j]]
        v = s + d[c[k], id[i]]
        if (v != e[c[k], id[i]]) { e[c[k], id[i]] = v; moved = 1 }
      }
    } while (moved)
    for (i = 1; i <= n; i++) printf "%s,%s,%.1f,%.1f\n", c[k], id[i], e[c[k], id[i]] - d[c[k], id[i]], e[c[k], id[i]]
  }
}
