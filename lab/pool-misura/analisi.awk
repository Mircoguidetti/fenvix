# Secondo modo indipendente (awk + sort) per le stesse tabelle di analisi.py.
# Uso (dalla cartella lab/pool-misura): sh analisi_awk.sh > analisi_awk.out
function ceilk(p, n) { return int((p * n + 99) / 100) }
function leggi_ordinati(cmd, arr,    n, v) { n = 0; while ((cmd | getline v) > 0) arr[++n] = v + 0; close(cmd); return n }
BEGIN { FS = ","; RETE = 14.3; nb = 0
  print "== A: latenza di un page fault maggiore (us), 1 byte letto da una pagina a caso in swap"
  print "backend,campioni,mediana_us,p99_us,residente_mediana_us,mediana_piu_rete_us" }
FNR == 1 && FILENAME ~ /fault_/ {
  b = FILENAME; sub(/.*fault_/, "", b); sub(/\.csv$/, "", b)
  n = leggi_ordinati("grep '^fault,' " FILENAME " | cut -d, -f2 | sort -n", F)
  m = leggi_ordinati("grep '^residente,' " FILENAME " | cut -d, -f2 | sort -n", R)
  if (n > 0) {
    med = F[ceilk(50, n)] / 1000.0
    rete = (b == "nbd" || b == "nvmetcp") ? sprintf("%.1f", med + RETE) : "-"
    printf "%s,%d,%.1f,%.1f,%.2f,%s\n", b, n, med, F[ceilk(99, n)] / 1000.0, R[ceilk(50, m)] / 1000.0, rete
  }
}
FILENAME ~ /fault_/ { next }
FNR == 1 { if (!intestB) { intestB = 1; print ""
    print "== B: per passo. quota = 1 - (anon+zswap) del cgroup / (anon+zswap) a riposo (righe base); rall = 1 - ops/ops a riposo"
    print "prova,passo,livello_pct,parametro,quota_spostata_pct,swap_GB,zswap_GB,ops_s,rall_pct,p50_ms,p99_ms,p99_rel,fault_magg_s" }
  for (i = 1; i <= NF; i++) col[$i] = i
  split(FILENAME, pz, "/"); nb++; prova[nb] = pz[2] "/" pz[3]; nr[nb] = 0; next }
($col["ops"] ~ /^[0-9.]+$/) && ($col["ops"] + 0 > 0) { k = ++nr[nb]; for (i = 1; i <= NF; i++) V[nb, k, i] = $i }
END {
  for (p = 1; p <= nb; p++) {
    nbase = 0; ob = 0; mb = 0; pb = 0; first = 0; last = 0
    for (k = 1; k <= nr[p]; k++) { if (V[p, k, col["parametro"]] == "base") { nbase++; o = V[p, k, col["ops"]] + 0
        ob += o; mb += V[p, k, col["anon"]] + V[p, k, col["zswap_current"]]; pb += V[p, k, col["p99_ms"]]
        if (nbase == 1 || o > omax) omax = o; if (nbase == 1 || o < omin) omin = o } }
    if (nbase == 0) { skip[p] = 1; continue }
    ob = ob / nbase; mb = mb / nbase; pb = pb / nbase
    rumore[p] = (omax - omin) / ob * 100; memb[p] = mb; ns[p] = 0
    for (k = 1; k <= nr[p]; k++) {
      q = (1 - (V[p, k, col["anon"]] + V[p, k, col["zswap_current"]]) / mb) * 100; rall = (1 - V[p, k, col["ops"]] / ob) * 100; p99r = V[p, k, col["p99_ms"]] / pb
      printf "%s,%s,%s,%s,%.1f,%.2f,%.2f,%.0f,%.1f,%.3f,%.3f,%.2f,%.0f\n", prova[p], V[p, k, col["passo"]], V[p, k, col["livello_pct"]], V[p, k, col["parametro"]], q, V[p, k, col["swap_current"]] / 1e9, V[p, k, col["zswap_current"]] / 1e9, V[p, k, col["ops"]], rall, V[p, k, col["p50_ms"]], V[p, k, col["p99_ms"]], p99r, V[p, k, col["majflt"]] / 30.0
      if (V[p, k, col["parametro"]] != "base" && V[p, k, col["parametro"]] != "finale") { s = ++ns[p]; SQ[p, s] = q; SR[p, s] = rall; SP[p, s] = (p99r - 1) * 100 }
    }
  }
  if (!intestB) { print ""
    print "== B: per passo. quota = 1 - (anon+zswap) del cgroup / (anon+zswap) a riposo (righe base); rall = 1 - ops/ops a riposo"
    print "prova,passo,livello_pct,parametro,quota_spostata_pct,swap_GB,zswap_GB,ops_s,rall_pct,p50_ms,p99_ms,p99_rel,fault_magg_s" }
  print ""
  print "== C: quota massima di memoria spostata con rallentamento entro la soglia (tutti i passi precedenti entro soglia)"
  print "prova,rumore_riposo_pct,memoria_riposo_GB,thr_1pct,thr_5pct,thr_10pct,p99_1pct,p99_5pct,p99_10pct,quota_max_misurata_pct"
  for (p = 1; p <= nb; p++) { if (skip[p]) continue
    line = sprintf("%s,%.1f,%.2f", prova[p], rumore[p], memb[p] / 1e9)
    for (c = 1; c <= 2; c++) for (t = 1; t <= 3; t++) { thr = (t == 1) ? 1 : (t == 2 ? 5 : 10); best = 0
      for (s = 1; s <= ns[p]; s++) { v = (c == 1) ? SR[p, s] : SP[p, s]; if (v > thr) break; if (SQ[p, s] > best) best = SQ[p, s] }
      line = line sprintf(",%.1f", best) }
    qm = 0; for (s = 1; s <= ns[p]; s++) if (SQ[p, s] > qm) qm = SQ[p, s]
    print line sprintf(",%.1f", qm)
  }
}
