# T1-A - CONTROLLO di T1_ritenzione_sens.py (giro 3, rilievo M1). Uso: awk -f T1_ritenzione_sens.awk
# Stesso modello di T1_ritenzione.awk con in piu' phi (costo vero della HBM tenuta rispetto al conto 1:1) e la HBM
# libera (H100 60 GB; B200 160 GB [T2030 riga 192]); qui il calcolo e' fatto TURNO PER TURNO con un ciclo, nel
# Python in forma chiusa. NON e' un modello indipendente: il controllo indipendente vero e' la misura di RD002
# (pareggio HBM/RAM t1 = 0,17-1,13 s su tre GPU [RG003 righe 1577-1630]), stampata nel Python.
# Ingressi e ipotesi: come T1_ritenzione.awk; pause anche 1,1 e 2,03 s (MORI, riportate da RD002 [RG003 riga 154]);
# BW anche 57,5 GB/s [RG003 riga 1433]; phi 1,7 = 0,030/0,0176 [RG003 righe 1417-1426].
function quota(caso, P, BW, HBM, phi, D, O, v, w,    Pn, base, furba, ctx, t, pre, dec, kv, tieni, alt) {
  Pn = (caso == "ricalcolo") ? P : 10000
  base = SYS / Pn; furba = SYS / Pn; ctx = SYS
  for (t = 1; t <= T; t++) {
    pre = D / Pn; ctx += D
    dec = ctx * KVT * (O / v) / HBM
    base += pre + dec; furba += pre + dec
    ctx += O
    if (t == T) break
    kv = ctx * KVT
    tieni = phi * kv * w / HBM
    if (caso == "ricalcolo") alt = ctx / P
    else if (caso == "blocca") alt = kv / BW
    else alt = kv * (kv / BW) / HBM / 2
    base += alt; furba += (tieni < alt ? tieni : alt)
  }
  return 1 - furba / base
}
function giro(caso, P, BW, HBM, phi, nw, W,    a, b, e, f, s) {
  smin = 1; smax = -1
  for (a = 1; a <= 2; a++) for (b = 1; b <= 2; b++) for (e = 1; e <= 2; e++) for (f = 1; f <= nw; f++) {
    s = quota(caso, P, BW, HBM, phi, Dv[a], Ov[b], Vv[e], W[f])
    if (s < smin) smin = s; if (s > smax) smax = s
  }
}
BEGIN {
  KVT = 125000; SYS = 32000; T = 20
  split("1000 5000", Dv, " "); split("300 1000", Ov, " "); split("71 176", Vv, " ")
  nt = split("1.1 2.03 2 10 30", Wt, " "); nr = split("2 10 30", Wr, " ")
  split("0.25 0.5 1 1.7", PHI, " "); split("60e9 160e9", HB, " "); split("H100 B200", NOMEG, " ")
  split("ricalcolo ricalcolo blocca blocca blocca sovrapposta sovrapposta sovrapposta", CC, " ")
  split("5000 20000 0 0 0 0 0 0", CP, " "); split("0 0 4e9 35e9 57.5e9 4e9 35e9 57.5e9", CB, " ")
  print "== Quota s (min - max): pause 1,1-30 s | pause 2-30 s =="
  for (h = 1; h <= 2; h++) for (p = 1; p <= 4; p++) {
    printf "  -- %s (%d GB per la KV), phi = %s\n", NOMEG[h], HB[h]/1e9, PHI[p]
    for (c = 1; c <= 8; c++) {
      giro(CC[c], CP[c], CB[c], HB[h], PHI[p], nt, Wt); a1 = smin; a2 = smax
      giro(CC[c], CP[c], CB[c], HB[h], PHI[p], nr, Wr); b1 = smin; b2 = smax
      lab = (CC[c] == "ricalcolo") ? sprintf("senza offload, P=%d", CP[c]) : sprintf("offload, %s, BW=%.1f", CC[c], CB[c]/1e9)
      printf "     %-38s s = %5.1f%% - %5.1f%% | %5.1f%% - %5.1f%%\n", lab, 100*a1, 100*a2, 100*b1, 100*b2
    }
  }
}
