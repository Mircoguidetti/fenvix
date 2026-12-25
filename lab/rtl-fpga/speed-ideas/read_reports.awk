# Third way (the second is read_reports.jq) for `read_reports.py --short`, from the log of the compiler and not from its report. Usage: awk -f read_reports.awk NAME.log
FNR == 1 { name = FILENAME; sub(/.*\//, "", name); sub(/\.log$/, "", name); print name }
/^  FPGA / {
  line = $0; gsub(/[,:;()]/, " ", line); k = split(line, w, " "); p = w[2]; seed = w[4]
  for (i = 1; i <= k; i++) { if (w[i] == "VCPL") c = w[i + 1]; if (w[i] == "XSEND") s = w[i + 1]; if (w[i] == "urgenti") u = w[i + 1]; if (w[i] == "period") per = w[i + 1] }
  if ($0 ~ /early XSENDs/) { early[p, seed] = s; if (s > late[seed]) late[seed] = s; if (per > slow[seed]) slow[seed] = per; if (seed > seeds) seeds = seed } else { if (!(p in best) || c < best[p]) best[p] = c; if (u > urgent) urgent = u }
}
/controllo del programma finito/ { t = $0; gsub(",", "", t); split(t, w, " "); print "instructions " w[7] }
/^period with an exchange/ { t = $0; gsub(/[:,]/, "", t); split(t, w, " "); print "exchange " w[6] ", period " w[8]; batches = 1 }
/^VCPL / {
  t = $0; gsub(/[\[\],()]/, " ", t); split(t, w, " "); printf "cycle %d, per FPGA:", w[2]; for (i = 5; i <= 12; i++) printf " %d", w[i]; print ""
  for (i = 0; i < 8; i++) chosen[i] = w[14 + i]
  printf "calculation alone, best seed of each FPGA:"; top = 0
  for (i = 0; i < 8; i++) { printf " %d", best[i]; if (best[i] > top) top = best[i]; v[i + 1] = best[i] }
  for (i = 1; i <= 8; i++) for (j = i + 1; j <= 8; j++) if (v[j] < v[i]) { x = v[i]; v[i] = v[j]; v[j] = x }
  printf ", slowest %d, median %g\n", top, (v[4] + v[5]) / 2
  print "most urgent instructions in one FPGA: " urgent
  if (batches) { printf "last sends of the chosen schedules:"; lo = 1e9; hi = 0
    for (i = 0; i < 8; i++) { s = early[i, chosen[i]]; printf " %d", s; if (s < lo) lo = s; if (s > hi) hi = s }
    printf ", from %d to %d\n", lo, hi
    printf "period of each seed alone:"; for (i = 1; i <= seeds; i++) printf "%s seed %d latest send %d period %d", (i > 1 ? ";" : ""), i, late[i], slow[i]; print "" }
}
