# REGOLA UNICA GPU proprie (giro 3, rilievi M2, B3, B4) - SECONDO MODO di T1_T2_regola_unica.py. Uso: awk -f T1_T2_regola_unica.awk
# - T1-B: INDIPENDENTE. Invece della formula ceil(M x u / 0,60), simula minuto per minuto per 30 giorni M = 10, 12, 15
#   modelli accesi a raffiche (catena di Markov, raffica media 10 minuti, IPOTESI, come T1_indipendente.awk) e conta le
#   GPU che bastano nel 99% dei minuti. GPU nuove evitate = (M - 10) - max(0, servono - 10); libere = max(0, 10 - servono).
# - T1-A e T2-A: CONTROLLO, stesso modello (capacita' x (1+k)), percorso nel tempo: 36 mesi, domanda che cresce g
#   all'anno composta mese per mese, GPU nuove aggiunte quando la domanda supera la capacita' (intere), GPU intere
#   spegnibili ogni mese. Media per anno. T1-A su un parco di 100 H100, poi per GPU.
# Prezzi: B200 per token 1,17/6,3 - 1,17/4,2 $ per ora-H100 [T2021, T4007]; RTX PRO 6000 0,68 [T2020 riga 57] - H100 1,17;
# energia TETTO 350 W x 9,52 c - 700 W x 14,27 c [T5005 riga 376, T5006]; RAM 16 GB per modello a 3066,99/64 $/GB, 3 anni [T4001].
function rnd() { seme = (seme * 16807) % 2147483647; return seme / 2147483647 }
function percorso(N, k, g, util,    m, dom, x0, x1, ev, off) {
  dom = N; ev = 0; off = 0
  for (m = 1; m <= 36; m++) {
    dom = dom * (1 + g)^(1/12)
    x0 = dom - N; if (x0 < 0) x0 = 0; x0 = int(x0 + 0.999)                  # GPU nuove senza di noi
    x1 = dom - N * (1 + k); if (x1 < 0) x1 = 0; x1 = int(x1 / (1 + k) + 0.999) * (1 + k)   # con noi (in GPU di oggi equivalenti)
    if (x1 > x0) x1 = x0
    ev += (x0 - x1) * 730 * util
    sp = N - dom / (1 + k); if (sp < 0) sp = 0; off += int(sp) * 730           # GPU intere spente nel mese
  }
  EV = ev / 3; OFF = off / 3 / 8760                                           # ore-H100 evitate/anno; GPU spente in media
}
BEGIN {
  seme = 42; q = 0.25
  ELO = 0.350 * 8760 * 0.0952; EHI = 0.700 * 8760 * 0.1427
  BLO = 1.17 / 6.3; BHI = 1.17 / 4.2
  print "== T1-A (controllo, percorso 36 mesi, parco di 100 H100, valori per GPU) =="
  split("0.10 0.25 0.50", Sv, " "); split("0 0.20 0.50", Gv, " ")
  for (i = 1; i <= 3; i++) for (j = 1; j <= 3; j++) {
    s = Sv[i]; k = s / (1 - s); percorso(100, k, Gv[j], 1)
    lo = (EV * BLO + OFF * ELO) / 100; hi = (EV * BHI + OFF * EHI) / 100
    printf "  s=%.2f g=%.2f: capacita' evitata %5.0f-%5.0f $/GPU, GPU spente %.2f per GPU -> %5.0f-%5.0f $/anno, a noi %4.0f-%4.0f\n", s, Gv[j], EV*BLO/100, EV*BHI/100, OFF/100, lo, hi, lo*q, hi*q
  }
  print "== T1-B (INDIPENDENTE: simulazione minuto per minuto, 30 giorni) =="
  N0 = 10; MIN = 30 * 24 * 60; L = 10
  split("0.05 0.20 0.50", Uv, " "); split("10 12 15", Mv, " ")
  for (i = 1; i <= 3; i++) for (j = 1; j <= 3; j++) {
    u = Uv[i]; M = Mv[j]; poff = 1 / L; pon = u / (1 - u) / L
    delete st; delete cnt
    for (m = 1; m <= M; m++) st[m] = (rnd() < u)
    for (t = 1; t <= MIN; t++) {
      att = 0
      for (m = 1; m <= M; m++) { if (st[m]) { if (rnd() < poff) st[m] = 0 } else { if (rnd() < pon) st[m] = 1 }; att += st[m] }
      cnt[att]++
    }
    cum = 0; need = 0
    for (x = 0; x <= M; x++) { cum += cnt[x]; if (cum >= 0.99 * MIN) { need = x; break } }
    if (need < 1) need = 1
    nuove = need - N0; if (nuove < 0) nuove = 0
    evit = (M - N0) - nuove; lib = N0 - need; if (lib < 0) lib = 0
    ram = M * 16 * (3066.99 / 64) / 3
    clo = evit * 0.68 * 8760 - ram; chi = evit * 1.17 * 8760 - ram
    printf "  u=%.2f M=%2d: servono %2d GPU, evitate %d, libere %d | solo capacita' %7.0f - %7.0f (a noi %6.0f - %6.0f) | con energia (tetto) %7.0f - %7.0f, a noi %6.0f - %6.0f\n", u, M, need, evit, lib, clo, chi, clo*q, chi*q, clo+lib*ELO, chi+lib*EHI, (clo+lib*ELO)*q, (chi+lib*EHI)*q
  }
  print "== T2-A (controllo, percorso 36 mesi, 128 H100, util 80%) =="
  split("0.10 0.25 0.64", Kv, " ")
  for (i = 1; i <= 3; i++) for (j = 1; j <= 3; j++) {
    percorso(128, Kv[i], Gv[j], 0.80)
    printf "  k=%.2f g=%.2f: capacita' evitata %7.0f-%7.0f $ (a noi %6.0f-%6.0f); H100 spente in media %5.1f -> totale %7.0f-%7.0f, a noi %6.0f-%6.0f\n", Kv[i], Gv[j], EV*BLO, EV*BHI, EV*BLO*q, EV*BHI*q, OFF, EV*BLO+OFF*ELO, EV*BHI+OFF*EHI, (EV*BLO+OFF*ELO)*q, (EV*BHI+OFF*EHI)*q
  }
}
