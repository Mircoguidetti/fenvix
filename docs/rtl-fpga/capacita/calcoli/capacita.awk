# Secondo modo di capacita.py, scritto a parte con formule chiuse (awk, nessun codice in comune).
# Uso: awk -f capacita.awk dati.txt
# Differenze di metodo: costo delle 8 FPGA = 8 x FPGA piu carica / operazioni del chip (stessa grandezza di
# costo x sbilanciamento, senza passare dalla somma); porte per operazione = porte x (x86 per operazione) / x86;
# tetto del programma = P x k / parole_max x operazioni / istruzioni ... riscritto come P x ops x k / (ist x pmax / k) / k.
/^#/ || NF == 0 { next }
$1 == "corsa" { ops[$2] = $3; F[$2] = $4; k[$2] = $5; ok[$2] = $6; pm[$2] = $7; ist[$2] = $8; n++; nomi[n] = $2; next }
{ v[$1] = $2 }
END {
  f8 = v["fpga"] * v["r64_fpga_max"] / v["r64_dopo_c0"]
  printf "costo 8 FPGA %.4f\n", f8
  printf "core: %d %d %d %d; BRAM %d / %d\n", int(800/3), int(960/3), int(800/2), int(960/2), int(v["bram36_tutte"]/4), int(v["bram36_tutte"]*800/960/4)
  # porte per operazione
  gmin = 1e9; gmax = 0
  split("lr10 lr2", P, " "); split("x86_per_op_64core x86_per_op_grande", R, " ")
  for (i = 1; i <= 2; i++) for (j = 1; j <= 2; j++) {
    g = v[P[i] "_porte"] * v[R[j]] / v[P[i] "_x86"]
    printf "porte/op %s %s %.2f\n", P[i], R[j], g
    if (g < gmin) gmin = g; if (g > gmax) gmax = g
  }
  for (i = 1; i <= n; i++) {
    x = nomi[i]; car = ops[x] / (F[x] * k[x])
    printf "carico %s %.0f %s", x, car, ok[x]
    if (ist[x] > 0) { t = v["p_max"] * ops[x] / ist[x] * (ist[x] / k[x]) / pm[x]; printf " tetto %.0f", t; tetto[x] = t }
    printf "\n"; carico[x] = car
  }
  pc = v["r64_dopo_c0"] / 64
  split("r64 gem_serie gem_piccolo rocket128", L, " ")
  for (i = 1; i <= 4; i++) for (C = 266; C <= 320; C += 54) {
    o8 = 8 * C * carico[L[i]] / f8
    printf "cap %s C %d ops8 %.0f porte %.1f-%.1f M core %.0f\n", L[i], C, o8, o8*gmin/1e6, o8*gmax/1e6, o8/pc
  }
  for (C = 266; C <= 320; C += 54) {
    printf "cap tetto gem_serie C %d ops8 %.0f\n", C, 8*C*tetto["gem_serie"]/f8
    printf "cap tetto rocket128 C %d ops8 %.0f\n", C, 8*C*tetto["rocket128"]/f8
  }
  # memoria di programma
  s = 1 - (64 * v["r1_dopo_c0"] - v["r64_dopo_c0"]) / (63 * v["r64_dopo_c0"])
  printf "quota ripetuta %.4f\n", s
  printf "programma su memoria core: %.3f (1 URAM dati), %.3f (2)\n", 32/(32+32+2048*17/8192), 32/(32+64+2048*17/8192)
  split("1 2 4 8 64", G, " ")
  for (d = 2; d >= 1; d--) for (i = 1; i <= 5; i++) {
    u = d + 1 - s + s / G[i]
    a = 800 / u; b = 960 / u
    if (d == 1) { if (a > 420) a = 420; if (b > 504) b = 504 }
    printf "dati %d G %d: %d / %d core\n", d, G[i], int(a), int(b)
  }
  # rapporti con i chip interi: capacita minima (Gemmini 16x16, 266) e massima (tetto Rocket, 320)
  cmin = 8*266*carico["gem_serie"]/f8*gmin; cmax = 8*320*tetto["rocket128"]/f8*gmax
  printf "SoC 1 mld: %.0f-%.0f volte; 2 mld: %.0f-%.0f; ZeBu5: %.0f-%.0f\n", 1e9/cmax, 1e9/cmin, 2e9/cmax, 2e9/cmin, 3.8e9/cmax, 3.8e9/cmin
  printf "gemmini16 copie 266: %d, porte %.2f-%.2f M\n", int(266/88), ops["gem_serie"]*gmin/1e6, ops["gem_serie"]*gmax/1e6
}
