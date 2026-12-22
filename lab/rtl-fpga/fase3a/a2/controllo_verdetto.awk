# A2: secondo conto del verdetto, scritto da capo e non copiato da a2/verdetto.py (regola in
# docs/rtl-fpga/fase3a/a2/PIANO-A2.md sez. 3). Rifà margini, campi e confronti; non rifà il numero "per caso".
# Uso: awk -f a2/controllo_verdetto.awk risultati/a2-ingresso-verdetto.txt
# Obiettivo 27.810 Hz scritto qui a mano (RIPORTATO da fase2/numeri/dati.txt, come in verdetto.py).
BEGIN { per = 1e6 / 27810
  split("oggi a a0,oggi a a1,oggi a a2,oggi b s2,oggi b s3,A2 a a0,A2 a a1,A2 a a2,A2 b s1,A2 b s2,A2 b s3", L, ",")
  for (j in L) for (kk = 80; kk <= 96; kk += 16) { split(L[j], x, " "); attesa[x[1] SUBSEP kk SUBSEP x[2] SUBSEP x[3]] = 1 } }
/^#/ { next }
fermo { exit 2 }
NF != 7 { print "FERMO: riga senza 7 campi: " $0; fermo = 1; exit 2 }
{ id = $1 SUBSEP $2 SUBSEP $3 SUBSEP $4
  if (!(id in attesa) || (id in vista)) { print "FERMO: riga sconosciuta o doppia: " $0; fermo = 1; exit 2 }
  vista[id] = 1; nv++
  num = "^[0-9]+([.][0-9]+)?([eE][-+]?[0-9]+)?$"
  if ($5 !~ /^[1-9][0-9]*$/ || $6 !~ num || $7 !~ num || $6 + 0 < 1000 || $7 + 0 < $6 + 0 || $7 + 0 > 35000) {
    print "FERMO: VCPL o t_x non validi (t_x in ns, sotto il ciclo): " $0; fermo = 1; exit 2 } }
NF == 7 {
  m_p = 250 * (per - $7 / 1000) / $5; m_l = 250 * (per - $6 / 1000) / $5
  g = $1 SUBSEP $2 SUBSEP $3; n[g]++
  if (!(g in pmin) || m_p < pmin[g]) pmin[g] = m_p; if (!(g in pmax) || m_p > pmax[g]) pmax[g] = m_p
  if (!(g in lmin) || m_l < lmin[g]) lmin[g] = m_l; if (!(g in lmax) || m_l > lmax[g]) lmax[g] = m_l
  if ($1 == "oggi" && $3 == "a" && $4 == "a0") { a0p[$2] = m_p; a0l[$2] = m_l }
}
function cmp(amin, amax, omin, omax) { return amin > omax ? "meglio" : (amax < omin ? "peggio" : "uguale") }
END {
  if (fermo) exit 2
  if (nv != 22) { print "FERMO: righe " nv " invece di 22"; exit 2 }
  tiene = 1
  for (ki = 1; ki <= 2; ki++) {
    k = (ki == 1) ? 80 : 96
    ga = "oggi" SUBSEP k SUBSEP "a"; gb = "oggi" SUBSEP k SUBSEP "b"
    # oggi (b) = a0 più i semi 2 e 3
    bpmin = (a0p[k] < pmin[gb]) ? a0p[k] : pmin[gb]; bpmax = (a0p[k] > pmax[gb]) ? a0p[k] : pmax[gb]
    blmin = (a0l[k] < lmin[gb]) ? a0l[k] : lmin[gb]; blmax = (a0l[k] > lmax[gb]) ? a0l[k] : lmax[gb]
    if (n[ga] != 3 || n[gb] != 2) { print "MANCA: righe di oggi a k " k; exit 2 }
    if (pmin[ga] > bpmin || (pmin[ga] == bpmin && pmax[ga] >= bpmax)) { d = "a"; op1 = pmin[ga]; op2 = pmax[ga]; ol1 = lmin[ga]; ol2 = lmax[ga] }
    else { d = "b"; op1 = bpmin; op2 = bpmax; ol1 = blmin; ol2 = blmax }
    printf "k %d: oggi (%s) pesante %.4f-%.4f leggero %.4f-%.4f\n", k, d, op1, op2, ol1, ol2
    passa = 0
    for (di = 1; di <= 2; di++) {
      dd = (di == 1) ? "a" : "b"; g = "A2" SUBSEP k SUBSEP dd
      if (n[g] != 3) { print "MANCA: righe di A2 " dd " a k " k; exit 2 }
      cp = cmp(pmin[g], pmax[g], op1, op2); cl = cmp(lmin[g], lmax[g], ol1, ol2)
      printf "  A2 (%s): pesante %.4f-%.4f %s; leggero %.4f-%.4f %s\n", dd, pmin[g], pmax[g], cp, lmin[g], lmax[g], cl
      if (cp == "meglio" && cl != "peggio") passa = 1
    }
    printf "  A2 a k %d: %s\n", k, passa ? "passa" : "non passa"
    if (!passa) tiene = 0
  }
  print tiene ? "CONTROLLO: A2 tiene" : "CONTROLLO: piano B"
}
