# Same tables as speed.py, computed on kHz instead of us. usage: awk -f speed.awk run2-86c3a8fd2.txt | diff - <(python speed.py)
function field(name,   key) { key = "\"" name "\": "; return substr($0, index($0, key) + length(key)) + 0 }     # the first one: `tried` has others
function put(t, e, k, c, v, x) { printf "%s;%s;%s;%s;%.1f;%.2f\n", t, e, k, c, v, x }
function khz(cycles, mhz, bench) { return 1000 / (cycles / mhz + bench) }           # cycles of the chip in a ms
function times(cycles, mhz, bench) { return khz(cycles, mhz, bench) / khz(1000 / 19.96, 1, bench) }
function sorted(a, n,   i, j, t) { for (i = 2; i <= n; i++) { t = a[i]; for (j = i - 1; j > 0 && a[j] > t; j--) a[j + 1] = a[j]; a[j + 1] = t } }
/^RESULT / { e = field("exchange"); k = ++n[e]; if (e == 1919) kind[$4, ++many[$4]] = field("cycles"); full[e, k] = field("cycles"); react[e, k] = field("cycles_reactive") }
END {
  split("250.0 229.9", mhz, " "); nb = split("0 1.29 2.29 17.1 36 56.9", us, " "); ne = split("1 2 5 10 20 100 1020", every, " ")
  split("1919 2700", trips, " "); split("cycles cycles_reactive", names, " "); split("0 17.1", two, " ")
  split("0 288 533", bell, " "); split("0 17.1 17.1", stop, " "); split("0 1.29 2.29", pack, " ")
  split("0 250 500 1000", early, " ")
  print "table;exchange;case;clock_mhz;value;speed"
  for (t = 1; t <= 2; t++) {
    e = trips[t]; m = n[e]
    for (w = 1; w <= 2; w++) {
      for (i = 1; i <= m; i++) v[i] = w == 1 ? full[e, i] : react[e, i]
      sorted(v, m); mid[w] = (v[m / 2] + v[m / 2 + 1]) / 2; if (t == 1) typical = mid[w]
      for (c = 1; c <= 2; c++) put("A " names[w], e, "lowest", mhz[c], v[1], times(v[1], mhz[c], 0))
      for (c = 1; c <= 2; c++) put("A " names[w], e, "median", mhz[c], mid[w], times(mid[w], mhz[c], 0))
      for (c = 1; c <= 2; c++) put("A " names[w], e, "highest", mhz[c], v[m], times(v[m], mhz[c], 0))
    }
    for (c = 1; c <= 2; c++) {
      for (b = 1; b <= nb; b++) put("B bench time", e, us[b] " us", mhz[c], mid[2], times(mid[2], mhz[c], us[b]))
      for (j = 1; j <= ne; j++) for (b = 1; b <= 3; b++) {
        x = ((every[j] - 1) * mid[1] + mid[2]) / every[j]
        put("C one answer every n cycles", e, "n=" every[j] " " stop[b] " us, packets " pack[b] " us", mhz[c], x, times(x, mhz[c], stop[b] / every[j] + pack[b]))
      }
      for (j = 1; j <= 3; j++) for (i = 1; i <= 4; i++) {
        x = mid[2] - bell[j] - early[i]; if (x < mid[1]) x = mid[1]
        for (b = 1; b <= 2; b++) put("D levers", e, "bell -" bell[j] " outputs -" early[i] " " two[b] " us", mhz[c], x, times(x, mhz[c], two[b]))
      }
      for (j = 1; j <= 3; j++) put("E only the two trips", e, "no logic at all, bell -" bell[j], mhz[c], e + e - bell[j], times(e + e - bell[j], mhz[c], 0))
    }
  }
  best["lane"] = 2064; best["no-lane"] = 2228; split("lane none", lanes, " "); split("lane,no-lane,median; lane,median; none", rowname, ",")
  for (j = 1; j <= 2; j++) {
    m = many[lanes[j]]; for (i = 1; i <= m; i++) v[i] = kind[lanes[j], i]
    sorted(v, m); best["median; " lanes[j]] = (v[m / 2] + v[m / 2 + 1]) / 2
  }
  for (j = 1; j <= 4; j++) for (c = 1; c <= 2; c++) for (i = 0; i <= 15; i += 15) for (b = 1; b <= 3; b++) {
    x = best[rowname[j]]; label = rowname[j]; sub(";", ",", label); put("F answer in the FPGA", "-", label " " us[b] " us, clock / " (1 + i / 100), mhz[c], x, times(x * (100 + i) / 100, mhz[c], us[b]))
  }
  for (c = 1; c <= 2; c++) for (j = 1; j <= 3; j++) {
    x = 1636 + 1636 - bell[j]; put("I exchange of 1636", 1636, "no logic at all, bell -" bell[j], mhz[c], x, times(x, mhz[c], 0))
    x = typical - 1919 - 1919 + x; put("I exchange of 1636", 1636, "lr10, bell -" bell[j], mhz[c], x, times(x, mhz[c], 0))
  }
  for (b = 2; b <= nb; b++) put("G engine that takes no time", "-", us[b] " us", "-", 0, times(0, 1, us[b]))
  for (a = 4; a <= 5.5; a += 1.5) for (b = 1; b <= nb; b++) for (c = 1; c <= 2; c++) {
    own = 1000 / (a * khz(1000 / 19.96, 1, us[b]))          # us for one cycle, bench included
    put("H cycles allowed for " a "x", "-", us[b] " us", mhz[c], (own - us[b]) * mhz[c], a)
  }
}
