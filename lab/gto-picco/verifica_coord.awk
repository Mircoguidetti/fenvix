# Controllo indipendente (awk, senza Python) della prova di coordinamento.
# Legge il CSV KIT 2017 originale, somma le aziende del gruppo e ricalcola:
#  (A) spostamento "conosce il futuro" con un ALGORITMO DIVERSO: condizione di Hall sugli intervalli
#      (per ogni intervallo [a,b] del giorno: carico flessibile che deve finire dentro [a,b] <= spazio
#      libero sotto la soglia in [a,b]); Python usa invece l'assegnazione in ordine di tempo.
#  (B) batteria "conosce il futuro" con un ALGORITMO DIVERSO: calcolo all'indietro dell'energia minima
#      necessaria; Python simula in avanti.
#  (C) versione "solo il passato": riscritta da zero (stesse regole del README).
# Uso: mawk -v membri="LG 01|LG 05" -v spost="0.10:2,0.20:4" -v batt="0.5,1" \
#           -v onl="s:0.10:2:0.8,b:0.5:0.8" -f verifica_coord.awk LoadProfile_30IPs_2017.csv
BEGIN { FS = ";"; DT = 0.25; ETA = 0.9; ITER = 40
        nm = split(membri, MM, "|"); for (i = 1; i <= nm; i++) want[MM[i]] = 1 }
{ sub(/\r$/, "") }
FNR == 1 { next }
FNR == 2 { for (i = 2; i <= NF; i++) if ($i in want) { col[++nc] = i }
           if (nc != nm) { print "colonne non trovate" > "/dev/stderr"; exit 1 }
           next }
{
  vuota = 1; for (i = 2; i <= NF; i++) if ($i != "") { vuota = 0; break }
  if (vuota) next
  s = 0; for (k = 1; k <= nc; k++) s += $(col[k])
  split($1, dt, " "); split(dt[1], dd, ".")
  # il time stamp e' la fine del quarto d'ora: 00:00:00 appartiene al giorno (e mese) prima
  if (dt[2] == "00:00:00") { m = mese_prec; g = giorno_prec }
  else { if (dt[1] != data_prec) { ng++; data_prec = dt[1] }; m = dd[2] + 0; g = ng - 1 }
  T++; S[T] = s; MES[T] = m; GIO[T] = g; mese_prec = m; giorno_prec = g
}
END {
  nd = GIO[T] + 1
  for (t = 1; t <= T; t++) {
    d = GIO[t]; if (!(d in ini)) ini[d] = t; fin[d] = t
    if (S[t] > dmax[d] || !(d in dmax)) dmax[d] = S[t]
    if (S[t] > nat_a) nat_a = S[t]
    if (S[t] > natm[MES[t]]) natm[MES[t]] = S[t]
    mese_gio[d] = MES[t]
  }
  for (mm in natm) nat_m += natm[mm]
  printf "naturale %.4f %.4f", nat_a, nat_m
  # (A) spostamento, condizione di Hall
  ns = split(spost, SP, ",")
  for (j = 1; j <= ns; j++) {
    split(SP[j], pp, ":"); f = pp[1] + 0; W = int(pp[2] / DT)
    delete bestm; pa = 0
    for (d = 0; d < nd; d++) {
      mm = mese_gio[d]
      if ((mm in bestm) && dmax[d] <= bestm[mm]) continue   # il giorno non puo' alzare il massimo del mese
      p = picco_hall(d, f, W)
      if (!(mm in bestm) || p > bestm[mm]) bestm[mm] = p
      if (p > pa) pa = p
    }
    pm = 0; for (mm in bestm) pm += bestm[mm]
    printf " | spost %s %.4f %.4f", SP[j], pa, pm
  }
  # (B) batteria, energia necessaria calcolata all'indietro
  nb = split(batt, BB, ",")
  for (j = 1; j <= nb; j++) {
    E = BB[j] * nat_a; Pw = E
    lo = nat_a - Pw; if (lo < 0) lo = 0; hi = nat_a
    for (it = 0; it < ITER; it++) { P = (lo + hi) / 2; if (batt_ok(P, E, Pw)) hi = P; else lo = P }
    printf " | batt %s %.4f", BB[j], hi
  }
  # (C) solo il passato
  for (d = 0; d < nd; d++) {
    if (d == 0) { prev[d] = -1; continue }
    a0 = d - 28; if (a0 < 0) a0 = 0; mx = dmax[a0]
    for (k = a0 + 1; k < d; k++) if (dmax[k] > mx) mx = dmax[k]
    prev[d] = mx
  }
  no = split(onl, OO, ",")
  for (j = 1; j <= no; j++) { online(OO[j]); printf " | online %s %.4f %.4f", OO[j], on_a, on_m }
  printf "\n"
}

function picco_hall(d, f, W,    n, a, b, i, lo, hi, P, it, CB, CF, Bmax, s, mean) {
  n = fin[d] - ini[d] + 1
  CB[0] = 0; CF[0] = 0; Bmax = 0; s = 0
  for (i = 0; i < n; i++) {
    CB[i + 1] = CB[i] + (1 - f) * S[ini[d] + i]; CF[i + 1] = CF[i] + f * S[ini[d] + i]
    if ((1 - f) * S[ini[d] + i] > Bmax) Bmax = (1 - f) * S[ini[d] + i]
    s += S[ini[d] + i]
  }
  mean = s / n; lo = (Bmax > mean) ? Bmax : mean; hi = dmax[d]; if (lo > hi) lo = hi
  for (it = 0; it < ITER; it++) {
    P = (lo + hi) / 2
    if (hall_ok(n, W, P, CB, CF)) hi = P; else lo = P
  }
  return hi
}

function hall_ok(n, W, P, CB, CF,    a, b, t1, t2, dom, cap) {
  for (a = 0; a < n; a++) {
    if (P * 1 - (CB[a + 1] - CB[a]) < -1e-9) return 0       # il carico fisso da solo supera la soglia
    t1 = (a == 0) ? 0 : a + W
    for (b = a; b < n; b++) {
      t2 = (b == n - 1) ? n - 1 : b - W
      if (t2 < t1) continue
      dom = CF[t2 + 1] - CF[t1]
      cap = P * (b - a + 1) - (CB[b + 1] - CB[a])
      if (dom > cap + 1e-9) return 0
    }
  }
  return 1
}

function batt_ok(P, E, Pw,    t, R, x) {
  R = 0
  for (t = T; t >= 1; t--) {
    x = S[t] - P
    if (x > 0) { if (x > Pw * (1 + 1e-9)) return 0; R = R + x * DT }
    else { R = R - ((-x < Pw) ? -x : Pw) * ETA * DT; if (R < 0) R = 0 }
    if (R > E * (1 + 1e-9)) return 0
  }
  return 1
}

function online(spec,    sp, tipo, f, W, q, E, Pw, soc, t, Tt, pach, mese, i, k, forz, L, x, spazio, y, take, a, dis, ch, Q, am) {
  split(spec, sp, ":"); tipo = sp[1]
  if (tipo == "s") { f = sp[2] + 0; W = int(sp[3] / DT); q = sp[4] + 0 }
  else { E = (sp[2] + 0) * nat_a; Pw = E; soc = E; q = sp[3] + 0 }
  on_a = 0; mese = -1
  for (k = 0; k < 64; k++) Q[k] = 0          # Q[k]: carico ritardato con scadenza fra k passi
  for (t = 1; t <= T; t++) {
    if (MES[t] != mese) { mese = MES[t]; pach = 0 }
    Tt = (prev[GIO[t]] < 0) ? 1e30 : q * prev[GIO[t]]
    if (pach > Tt) Tt = pach
    if (tipo == "s") {
      ult = (t == T || GIO[t + 1] != GIO[t])
      forz = 0
      if (ult) { for (k = 0; k < W; k++) { forz += Q[k]; Q[k] = 0 } }
      else { forz = Q[0]; Q[0] = 0 }
      L = S[t] + forz
      x = 0
      if (fin[GIO[t]] - t >= W && L > Tt) { x = L - Tt; if (x > f * S[t]) x = f * S[t] }
      spazio = Tt - L; if (spazio < 0) spazio = 0
      y = 0
      for (k = 0; k < W && spazio > 0; k++) {
        take = (Q[k] < spazio) ? Q[k] : spazio
        Q[k] -= take; spazio -= take; y += take
      }
      a = L - x + y
      for (k = 0; k < W - 1; k++) Q[k] = Q[k + 1]
      Q[W - 1] = x
    } else {
      dis = 0; ch = 0
      if (S[t] > Tt) { dis = S[t] - Tt; if (dis > Pw) dis = Pw; if (dis > soc / DT) dis = soc / DT }
      else if (S[t] < Tt) { ch = Tt - S[t]; if (ch > Pw) ch = Pw; if (ch > (E - soc) / (ETA * DT)) ch = (E - soc) / (ETA * DT); if (ch < 0) ch = 0 }
      soc = soc - dis * DT + ch * ETA * DT
      a = S[t] - dis + ch
    }
    if (a > pach) pach = a
    if (a > on_a) on_a = a
    if (!(mese in am) || a > am[mese]) am[mese] = a
  }
  on_m = 0; for (k in am) on_m += am[k]
}
