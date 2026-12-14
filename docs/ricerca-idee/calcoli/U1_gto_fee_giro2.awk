# Secondo modo (aritmetica diversa) per U1_gto_fee_giro2.py. Stessi dati: U1_gto_fee_sim.csv, U1022, U5006,
# U5007, U5008, RI006. Qui: tariffa sommata mese per mese (kWcontract + kWmax, 12 mesi) invece di 70,32;
# batteria equivalente = costo TOTALE della batteria dell'hub (bp kW x 2 h x prezzo), rate di 10 anni + O&M
# sommate anno per anno, diviso i kW liberati dell'hub (invece del rapporto per kW).
# Uso: awk -F, -f U1_gto_fee_giro2.awk U1_gto_fee_sim.csv
NR > 1 && $1 == "2016 N=8" { phi[++n] = $2; coord[n] = $4; lib[n] = $5; rn[n] = $6 }
END {
  kwa = 0; for (m = 1; m <= 12; m++) kwa += 2.29 + 3.57          # EUR/kW/anno, mese per mese
  S = 7.9 * 200
  split("60 90 120", kv, " ")
  for (i = 1; i <= 3; i++) printf "KV Flex %d EUR/kW/anno = %.2f x bolletta\n", kv[i], kv[i] / kwa
  for (j = 1; j <= 3; j++) {
    bp = phi[j] * rn[j] * S; kwl = lib[j] * S
    split("312.5 420 500", pr, " ")
    out = ""
    for (k = 1; k <= 3; k++) {
      inv = bp * 2 * pr[k]; tot = 0
      for (y = 1; y <= 10; y++) tot += inv / 10 + inv * 0.025     # rata + O&M, 10 anni
      v[k] = tot / 10 / kwl
      out = out sprintf(" %.0f", v[k])
    }
    tar = S * coord[j]
    printf "phi %.2f: batteria equivalente EUR/kW/anno%s; tariffa B %.0f EUR/hub, fee x500 %.2f M, x250 %.2f M, x0,62 x250 %.2f M\n", phi[j], out, tar, tar*0.25*500/1e6, tar*0.25*250/1e6, tar*0.25*250*0.62/1e6
    printf "         crescita %.1f kW -> fee x500 %.2f-%.2f M, x250 %.2f-%.2f M\n", kwl, kwl*v[1]*0.25*500/1e6, kwl*v[3]*0.25*500/1e6, kwl*v[1]*0.25*250/1e6, kwl*v[3]*0.25*250/1e6
  }
  for (p = 3; p <= 20; p += (p < 5 ? 2 : 5)) printf "A formula phi %d%%: %.0f EUR/hub\n", p, S * 0.856 * p / 100 * kwa
  printf "10,8/1,06 = %.1f ; 28/0,60 = %.1f\n", 10.8/1.06, 28/0.60
}
