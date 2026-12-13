#!/usr/bin/awk -f
# O3 (giro 10), secondo modo: stesso conteggio di O3_cve_rami.py, ma dai file .dyad
# (coppie "versione vulnerabile:commit:versione corretta:commit") invece che dai JSON.
# Uso: awk -f O3_cve_rami.awk O3_cve_date.txt <vulns>/cve/published/*/*.dyad
# Regole:
#   corretta nel ramo B  = una riga con versione corretta "B.x"
#   aperta nel ramo B    = nessuna riga corretta in B, e una riga con versione vulnerabile di mainline <= B
#                          e versione corretta di mainline > B  (come nel modo 1)
#   in più (solo qui)    = righe "B.y:...:0:0": difetto entrato con un backport stable e mai corretto in B
function mmk(v,   p, n) {            # chiave numerica ordinabile del "major.minor" (2.6.x vecchio schema)
  sub(/-.*/, "", v); n = split(v, p, ".")
  if (p[1] == 2) return 2 * 1000000 + p[2] * 1000 + p[3]
  return p[1] * 1000000 + p[2] * 1000
}
function ismain(v,   n, p) { sub(/-.*/, "", v); n = split(v, p, "."); return (p[1] == 2) ? (n == 3) : (n == 2) }
function flush(   i, b) {
  if (cur == "") return
  if (cur in date && date[cur] >= "2025-12-01" && date[cur] <= "2026-11-30") {
    tot++
    for (i = 1; i <= nb; i++) {
      b = R[i]
      if (fx[b] != "") { fix[b]++; nsub[b]++; sublist[b, nsub[b]] = fx[b] }
      else if (minmain != "" && mainfix != "" && minmain <= mmk(b) && mmk(b) < mainfix) open[b]++
      if (fx[b] == "" && st0[b]) stab0[b]++
    }
  }
  for (i = 1; i <= nb; i++) { fx[R[i]] = ""; st0[R[i]] = 0 }
  minmain = ""; mainfix = ""
}
BEGIN {
  nb = split("5.10 5.15 6.1 6.6 6.12 6.18", R, " ")
  nbsp = split("6.12:49 6.18:54 6.6:52 6.6:129 6.18:37 6.18:63 6.1:172 6.6:89 6.12:69 6.1:55", BS, " ")
}
FNR == NR { date[$1] = $2; next }
FNR == 1 { flush(); f = FILENAME; sub(/.*\//, "", f); sub(/\.dyad$/, "", f); cur = f }
/^#/ { next }
{
  n = split($0, c, ":"); v = c[1]; fv = c[3]
  if (fv == "0") {                                   # mai corretto in quel ramo stable
    split(v, q, "."); br = q[1] "." q[2]
    for (i = 1; i <= nb; i++) if (R[i] == br) st0[br] = 1
    next
  }
  split(fv, q, "."); br = q[1] "." q[2]
  if (!ismain(fv)) { for (i = 1; i <= nb; i++) if (R[i] == br) fx[br] = q[3] }
  else { k = mmk(fv); if (mainfix == "" || k < mainfix) mainfix = k }
  if (v != "0" && ismain(v)) { k = mmk(v); if (minmain == "" || k < minmain) minmain = k }
  if (v == "0") { if (minmain == "" || 0 < minmain) minmain = 0 }
}
END {
  flush()
  print "Finestra 2025-12-01 .. 2026-11-30: CVE del kernel con file .dyad = " tot
  print "ramo | corrette | aperte (mainline) | toccate | in più: entrate da backport stable e mai corrette"
  for (i = 1; i <= nb; i++) { b = R[i]; printf "%-5s | %5d | %5d | %5d | %5d\n", b, fix[b], open[b], fix[b] + open[b], stab0[b] }
  print ""
  split("6.1:194 6.6:164 6.12:121 6.18:67", U, " "); for (j in U) { split(U[j], z, ":"); ult[z[1]] = z[2] }
  for (j = 1; j <= nbsp; j++) { split(BS[j], z, ":"); printf "rilasci stable mancanti %s: %d\n", BS[j], ult[z[1]] - z[2] }
  print "BSP (ramo:sottolivello) | corrette dopo il sottolivello | + aperte | totale"
  for (j = 1; j <= nbsp; j++) {
    split(BS[j], z, ":"); b = z[1]; s = z[2] + 0; d = 0
    for (k = 1; k <= nsub[b]; k++) if (sublist[b, k] + 0 > s) d++
    t = d + open[b]; printf "%s | %d | %d | %d | filtro 10-30%%: %d-%d; senza correzione stable: %d-%d\n", BS[j], d, open[b], t, int(t*0.10+0.5), int(t*0.30+0.5), int(open[b]*0.10+0.5), int(open[b]*0.30+0.5)
  }
}
