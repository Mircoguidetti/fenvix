# Secondo modo per profilo.py: stessi conti, letti con awk dai log di cachegrind di due lunghezze.
# Uso: awk -v C1=10000 -v C2=20000 -f profilo.awk DIR_C1/*.log DIR_C2/*.log   (i log di DIR_C1 prima di quelli di DIR_C2)
function val(s) { gsub(",", "", s); return s + 0 }
FNR == 1 { f = FILENAME; sub(/.*\//, "", f); sub(/\.log$/, "", f); k = (f in visto) ? 2 : 1; visto[f] = 1 }
/I *refs:/ { ir[k, f] = val($4) }
/D1  misses:/ { d1[k, f] = val($4) }
/LL misses:/ { ll[k, f] = val($4) }
function per(x, v) {
  if (x == "ir") return (ir[2, v] - ir[1, v]) / (C2 - C1)
  if (x == "d1") return (d1[2, v] - d1[1, v]) / (C2 - C1)
  return (ll[2, v] - ll[1, v]) / (C2 - C1)
}
END {
  split("uvm17 uvm20", U, " "); split("ir d1 ll", K, " "); split("istruzioni,miss L1d,miss L2", NOME, ",")
  for (q = 1; q <= 2; q++) for (j = 1; j <= 3; j++) {
    u = U[q]; x = K[j]
    a = per(x, "rtl-" u) - per(x, "rtl-base"); b = per(x, "gus-" u) - per(x, "gus-base")
    printf "%s %s del banco per ciclo: %.1f con il chip in Verilator, %.1f dietro il guscio", u, NOME[j], a, b
    if (x == "ir") printf " (%+.2f%%)", 100 * (b - a) / a
    printf "\n"
  }
}
