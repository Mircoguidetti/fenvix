# Second way of the 37 comparisons of compare.py, written from scratch: prints the same lines, up to ESITO (without the names of those outside).
#   awk -f compare.awk ../fase3a/risultati/barriera-sviluppo-21-12.txt ../fase3a/risultati/corsa-21-12.txt <new lines>
function put(k, v, a, b) { if (!inside_call) return; bk[++nb] = k; bv[nb] = v; ba[nb] = a; bb[nb] = b }
function get(s, name,    x) { if (!match(s, "[|]" name "=[0-9.]+")) return ""; x = substr(s, RSTART, RLENGTH); sub(/.*=/, "", x); return x + 0 }
function near(x) { return int(x + 0.5) }
FNR == 1 { file++; inside_call = 0 }
!/FNX[|]/ { next }
{ s = substr($0, index($0, "FNX|")); sub(/[ \r]*$/, "", s); split(s, c, "|"); tag = c[2] }
file == 1 { if (s ~ /tipo=pthread[|]thread=4/) { v = get(s, "ns_per_barriera"); if (!dl || v < dl) dl = v; if (v > dh) dh = v }; next }
tag == "INIZIO_MISURA" { inside_call = s ~ /[|]base=0x0([|]|$)/; nb = 0; next }
tag == "FINE_MISURA" {
  if (inside_call && c[3] == "errori=0") for (i = 1; i <= nb; i++) {
    if (file == 2) { if (!(bk[i] in old)) name[++n] = bk[i]; old[bk[i]] = bv[i]; least[bk[i]] = ba[i]; p99[bk[i]] = bb[i] } else new[bk[i]] = bv[i]
  }
  inside_call = 0; next
}
tag ~ /^M[1256]$/ && s ~ /[|]p50=/ { put(tag " " c[3], get(s, "p50"), get(s, "min"), get(s, "p99")) }
tag ~ /^M[34]$/ { put(tag " " c[3] " " c[4], get(s, "cicli")) }
tag == "M8" { put("M8 pthread_barrier", get(s, "ns_per_barriera")) }
tag == "M7" { for (i = 4; i <= length(c); i++) { split(c[i], x, "_p50_ns="); if (x[2] != "") put("M7 " c[3] " " x[1], x[2] + 0) } }
END {
  h = "M5 scheda_scrive_host_vede"; down = least[h] / old[h]; up = p99[h] / old[h]
  for (i = 1; i <= n; i++) if (name[i] ~ /fisso$/) { t = name[i]; sub(/fisso$/, "cresce", t); r = old[name[i]] / old[t]; if (r < 1) r = 1 / r; if (r - 1 > two) two = r - 1 }
  for (i = 1; i <= n; i++) {
    k = name[i]; v = old[k]; lo = v * down; hi = v * up
    if (k ~ /^M[34]/) { lo = v - v * two; hi = v + v * two }
    else if (k ~ /^M8/) { lo = v - v * (dh - dl) / dl; hi = v + v * (dh - dl) / dl }
    else if (k !~ /^M7/) { if (least[k] > lo) lo = least[k]; if (p99[k] < hi) hi = p99[k] }
    lo = near(lo); hi = near(hi)
    if (!(k in new)) { miss++; w = "manca"; e = "MANCA" } else { w = near(new[k]); if (new[k] >= lo && new[k] <= hi) { in_++; e = "ok" } else { out++; e = "DIVERSO" } }
    printf "%s|%d|%d|%d|%s|%s\n", k, near(v), lo, hi, w, e
  }
  printf "ESITO: %s. Dentro %d, fuori %d, mancanti %d\n", miss ? "INCOMPLETO: " n - miss " su " n : out ? "DIVERSI" : "SI RIPETONO", in_, out, miss
}
