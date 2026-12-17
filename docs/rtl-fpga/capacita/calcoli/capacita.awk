# Secondo modo di capacita.py, scritto a parte con formule chiuse (awk, nessun codice in comune). Tutto da dati.txt.
# Uso: awk -f capacita.awk dati.txt
# Differenze di metodo rispetto a capacita.py:
#  - costo delle 8 FPGA = F x FPGA piu carica / operazioni del chip (senza passare dalla somma delle FPGA);
#  - porte per operazione = porte x (x86 per operazione) / x86;
#  - tetto del programma = P x operazioni / (parole_max x k), invece di P / (istruzioni per operazione x sbilanciamento);
#  - quota ripetuta s = 1 - uncore / chip, con uncore = (64 x r1 - r64) / 63;
#  - core lr10 = operazioni / (operazioni lr10 / core lr10) scritto come operazioni x core lr10 / operazioni lr10.
/^#/ || NF == 0 { next }
$1 == "corsa" { ops[$2] = $3; F[$2] = $4; k[$2] = $5; ok[$2] = $6; pm[$2] = $7; ist[$2] = $8; n++; nomi[n] = $2; next }
$1 == "usata" { nu++; uist[nu] = $3; ureg[nu] = $4; umem[nu] = $5; ubit[nu] = $6; next }
$1 == "casi_core" { nc = NF - 1; for (i = 2; i <= NF; i++) cc[i-1] = $i; next }
$1 == "casi_g" { ng = NF - 1; for (i = 2; i <= NF; i++) gg[i-1] = $i; next }
{ v[$1] = $2 }
function fl(x) { return int(x) }
END {
  Fn = v["fpga"]
  f8 = Fn * v["r64_fpga_max"] / v["r64_dopo_c0"]
  printf "costo 8 FPGA %.4f (somma/chip %.4f, max/media %.4f)\n", f8, v["r64_somma_fpga"]/v["r64_dopo_c0"], Fn*v["r64_fpga_max"]/v["r64_somma_fpga"]
  up = v["uram_prudenti"]; ut = v["uram_tutte"]
  brt = fl(v["bram36_tutte"] / v["manticore_bram"]); brp = fl(v["bram36_tutte"] * up / ut / v["manticore_bram"])
  printf "core 2+1: %d / %d; 1+1: %d / %d; BRAM %d / %d; LUT %d; DSP %d\n", fl(up/3), fl(ut/3), fl(up/2), fl(ut/2), brp, brt, fl(v["lut_tutte"]/v["manticore_lut"]), fl(v["dsp_tutte"]/v["manticore_dsp"])
  gmin = 1e9; gmax = 0
  split("lr10 lr2", P, " "); split("x86_per_op_64core x86_per_op_grande", R, " ")
  for (i = 1; i <= 2; i++) for (j = 1; j <= 2; j++) {
    g = v[P[i] "_porte"] * v[R[j]] / v[P[i] "_x86"]
    printf "porte/op %s %s %.2f\n", P[i], R[j], g
    if (g < gmin) gmin = g; if (g > gmax) gmax = g
  }
  ga = v["lr2_porte"]/v["r1_dopo_c0"]
  printf "conto diretto lr2: %.2f; x86 lr2 / x86 grande %.2f; volte l'intervallo %.2f-%.2f; lr10 %.0f operazioni\n", ga, v["lr2_x86"]/(v["r1_dopo_c0"]*v["x86_per_op_grande"]), ga/gmax, ga/gmin, v["lr10_porte"]/ga
  for (i = 1; i <= n; i++) {
    x = nomi[i]; carico[x] = ops[x] / (F[x] * k[x])
    printf "carico %s %.0f %s", x, carico[x], ok[x]
    # tetto: P / (istruzioni/ops x parole_max x k / istruzioni) = P x ops / (parole_max x k)
    if (ist[x] > 0) { tetto[x] = v["p_max"] * ops[x] / (pm[x] * k[x]); printf " tetto %.0f (ist/op %.3f, max/media %.3f)", tetto[x], ist[x]/ops[x], pm[x]*k[x]/ist[x] }
    printf "\n"
  }
  pc = v["r64_dopo_c0"] / 64
  # tetto a 8 FPGA dal 64 core: parole del core piu pieno per operazione del chip per core
  t8 = v["p_max"] / (v["r64_parole_core_max"] * (F["r64"] * k["r64"]) / ops["r64"])
  printf "tetto 8 FPGA dal 64 core %.0f\n", t8
  nmin = 1e9; nmax = 0
  split("numeri_ist_min numeri_ist_max numeri_parole_min numeri_parole_max", Q, " ")
  for (i = 1; i <= 4; i++) { t = v["numeri_carico"] / (v[Q[i]] / v["p_max"]); if (t < nmin) nmin = t; if (t > nmax) nmax = t }
  printf "tetti NUMERI %.0f-%.0f\n", nmin, nmax
  printf "core in piu: %.0f dopo C0, %.0f prima; registri %.2f KiB\n", (v["r64_dopo_c0"]-v["r1_dopo_c0"])/63, (v["r64_prima_c0"]-v["r1_prima_c0"])/63, v["registri"]*17/8192
  printf "lr10 operazioni %.0f-%.0f\n", v["lr10_x86"]/v["x86_per_op_grande"], v["lr10_x86"]/v["x86_per_op_64core"]
  ulr = v["lr10_x86"] / v["x86_per_op_grande"]; ulr2 = v["lr10_x86"] / v["x86_per_op_64core"]
  printf "per core: nostri %.0f; lr10 %.0f-%.0f (%.2f-%.2f volte)\n", pc, ulr/v["lr10_core"], ulr2/v["lr10_core"], ulr/v["lr10_core"]/pc, ulr2/v["lr10_core"]/pc
  # righe a 8 FPGA gia in operazioni del chip (niente costo): provato, limite, tetto da 8 FPGA
  for (j = 1; j <= nc; j++) {
    C = cc[j]
    printf "8 FPGA diretto C %d: provato %.0f, limite %.0f (%.1f-%.1f M porte, %.0f core), tetto8 %.0f (%.1f-%.1f M porte, %.0f core, %.0f-%.0f lr10)\n", C, Fn*C*carico["r64"], Fn*C*carico["r64_no"], Fn*C*carico["r64_no"]*gmin/1e6, Fn*C*carico["r64_no"]*gmax/1e6, Fn*C*carico["r64_no"]/pc, Fn*C*t8, Fn*C*t8*gmin/1e6, Fn*C*t8*gmax/1e6, Fn*C*t8/pc, Fn*C*t8*v["lr10_core"]/(v["lr10_x86"]/v["x86_per_op_64core"]), Fn*C*t8*v["lr10_core"]/(v["lr10_x86"]/v["x86_per_op_grande"])
  }
  split("gem_serie gem_piccolo rocket128 Tgem_serie Trocket128", L, " ")
  bmin1 = 1e18; bmax1 = 0; bmin8 = 1e18; bmax8 = 0; tmax8 = 0
  for (i = 1; i <= 5; i++) for (j = 1; j <= nc; j++) {
    C = cc[j]; nm = L[i]
    cr = (substr(nm, 1, 1) == "T") ? tetto[substr(nm, 2)] : carico[nm]
    o1 = C * cr; o8 = Fn * C * cr / f8
    printf "cap %s C %d: 1 FPGA %.0f (%.2f-%.2f M porte, %.0f core); 8 FPGA %.0f (%.1f-%.1f M porte, %.0f core, %.0f-%.0f core lr10)\n", nm, C, o1, o1*gmin/1e6, o1*gmax/1e6, o1/pc, o8, o8*gmin/1e6, o8*gmax/1e6, o8/pc, o8*v["lr10_core"]/ulr2, o8*v["lr10_core"]/ulr
    if (C != 398) {
      if (i <= 3) { if (o1 < bmin1) bmin1 = o1; if (o1 > bmax1) bmax1 = o1; if (o8 < bmin8) bmin8 = o8; if (o8 > bmax8) bmax8 = o8 }
      if (o8 > tmax8) tmax8 = o8
    }
  }
  r64 = v["r64_dopo_c0"]
  printf "provato: %.1f-%.1f M porte, %.0f-%.0f core lr10\n", r64*gmin/1e6, r64*gmax/1e6, r64*v["lr10_core"]/ulr2, r64*v["lr10_core"]/ulr
  printf "livello B: 1 FPGA %.2f-%.2f M ops, %.1f-%.1f M porte, %.0f-%.0f core; 8 FPGA %.2f-%.2f M ops, %.1f-%.1f M porte, %.0f-%.0f core, %.0f-%.0f lr10\n", bmin1/1e6, bmax1/1e6, bmin1*gmin/1e6, bmax1*gmax/1e6, bmin1/pc, bmax1/pc, bmin8/1e6, bmax8/1e6, bmin8*gmin/1e6, bmax8*gmax/1e6, bmin8/pc, bmax8/pc, bmin8*v["lr10_core"]/ulr2, bmax8*v["lr10_core"]/ulr
  printf "tetto max %.2f M ops, %.1f M porte\n", tmax8/1e6, tmax8*gmax/1e6
  for (j = 1; j <= nc; j++) if (cc[j] != 398) printf "lr10 serve a %d core: %.0f-%.0f (operazioni del chip per core, 8 FPGA), %.0f-%.0f (con il costo, per i carichi a 1 FPGA)\n", cc[j], ulr/(Fn*cc[j]), ulr2/(Fn*cc[j]), ulr*f8/(Fn*cc[j]), ulr2*f8/(Fn*cc[j])
  # memoria di programma
  kp = v["p_max"] * v["bit_istruzione"] / 8192; kr = v["registri"] * 17 / 8192
  printf "programma su memoria core: %.3f (1 URAM dati), %.3f (2)\n", kp/(kp+v["kib_uram"]+kr), kp/(kp+2*v["kib_uram"]+kr)
  printf "MiB programma: %.1f su %.1f; %.1f su %.1f\n", Fn*fl(up/3)*kp/1024, Fn*up*v["kib_uram"]/1024, Fn*fl(ut/3)*kp/1024, Fn*ut*v["kib_uram"]/1024
  s = 1 - (64 * v["r1_dopo_c0"] - r64) / (63 * r64)
  sb = 1 - (64 * v["r1_prima_c0"] - v["r64_prima_c0"]) / (63 * v["r64_prima_c0"])
  printf "quota ripetuta %.4f (prima di C0 %.4f); uncore %.0f\n", s, sb, (64 * v["r1_dopo_c0"] - r64) / 63
  for (d = 2; d >= 1; d--) for (i = 1; i <= ng; i++) {
    u = d + 1 - s + s / gg[i]
    a = fl(up / u); b = fl(ut / u); if (a > brp) a = brp; if (b > brt) b = brt
    if (i == 1) { a0 = a; b0 = b }
    printf "dati %d G %d: %d / %d core, %+.0f%% / %+.0f%%\n", d, gg[i], a, b, (a/a0-1)*100, (b/b0-1)*100
  }
  # memoria usata dal 64 core (righe "usata"): percentuali calcolate per core medio invece che per FPGA
  kc = v["r64_k"]; pmn = 1e9; pmx = 0; fmn = 1e9; fmx = 0; dmn = 1e9; dmx = 0; bmx = 0; mmx = 0
  for (i = 1; i <= nu; i++) {
    pcore = uist[i] * v["bit_istruzione"]; dcore = ubit[i] / kc; rcore = ureg[i] * 17   # uist = parole medie per core
    mb = uist[i] * kc * v["bit_istruzione"] / 1e6; if (i == 1 || mb < mbmn) mbmn = mb; if (mb > mbmx) mbmx = mb
    md = ubit[i] / 1e6; if (i == 1 || md < mdmn) mdmn = md; if (md > mdmx) mdmx = md
    mr = kc * ureg[i] * 17 / 1e6; if (i == 1 || mr < mrmn) mrmn = mr; if (mr > mrmx) mrmx = mr
    q = pcore / (pcore + dcore + rcore); if (q < pmn) pmn = q; if (q > pmx) pmx = q
    q = uist[i] / v["p_max"]; if (q < fmn) fmn = q; if (q > fmx) fmx = q
    q = dcore / (2 * v["kib_uram"] * 8192); if (q < dmn) dmn = q; if (q > dmx) dmx = q
    if (ubit[i] > bmx) bmx = ubit[i]; if (umem[i] > mmx) mmx = umem[i]
  }
  printf "memoria usata per FPGA: programma %.1f-%.1f Mbit, memorie %.2f-%.2f Mbit, registri al piu %.1f-%.1f Mbit\n", mbmn, mbmx, mdmn, mdmx, mrmn, mrmx
  printf "memoria usata: programma/usata %.0f-%.0f%%, programma/URAM %.1f-%.1f%%, dati/URAM dati %.2f-%.2f%%\n", pmn*100, pmx*100, fmn*100, fmx*100, dmn*100, dmx*100
  dl = int((bmx + v["kib_uram"]*8192 - 1) / (v["kib_uram"]*8192)); dh = 2 * mmx
  a1 = up - dh; if (a1 > brp) a1 = brp; a2 = up - dl; if (a2 > brp) a2 = brp
  b1 = ut - dh; if (b1 > brt) b1 = brt; b2 = ut - dl; if (b2 > brt) b2 = brt
  printf "memoria dati diversa per core: URAM di dati %d-%d; core %d-%d (800), %d-%d (960); guadagno %+.0f%% / %+.0f%%\n", dl, dh, a1, a2, b1, b2, (a1/fl(up/3)-1)*100, (b1/fl(ut/3)-1)*100
  # 1 FPGA con il tetto del programma e riga provata a 1 FPGA
  u1 = 1e18; u2 = 0
  for (j = 1; j <= nc; j++) if (cc[j] != 398) { x1 = cc[j]*tetto["gem_serie"]; x2 = cc[j]*tetto["rocket128"]; if (x1 < u1) u1 = x1; if (x2 < u1) u1 = x2; if (x1 > u2) u2 = x1; if (x2 > u2) u2 = x2 }
  printf "1 FPGA tetto: %.2f-%.2f M ops, %.1f-%.1f M porte, %.0f-%.0f core\n", u1/1e6, u2/1e6, u1*gmin/1e6, u2*gmax/1e6, u1/pc, u2/pc
  printf "provato 1 FPGA: %d operazioni su %d core\n", ops["gem_serie"], k["gem_serie"]
  for (j = 1; j <= nc; j++) printf "gemmini16 copie a %d core: %d\n", cc[j], fl(cc[j]/k["gem_serie"])
  printf "gemmini16 porte %.2f-%.2f M, solo Gemmini %.2f-%.2f M, rapporto con rocket128 %.2f\n", ops["gem_serie"]*gmin/1e6, ops["gem_serie"]*gmax/1e6, v["gemmini_serie_ops_gemmini"]*gmin/1e6, v["gemmini_serie_ops_gemmini"]*gmax/1e6, v["gemmini_serie_ops_gemmini"]/ops["rocket128"]
  cg = 0; for (j = 1; j <= nc; j++) if (cc[j] != 398 && cc[j] > cg) cg = cc[j]
  cmin = bmin8 * gmin; cmax = Fn * cg * t8 * gmax
  printf "SoC 1 mld: %.0f-%.0f volte; 2 mld: %.0f-%.0f; ZeBu5: %.0f-%.0f\n", v["soc_porte_min"]/cmax, v["soc_porte_min"]/cmin, v["soc_porte_max"]/cmax, v["soc_porte_max"]/cmin, v["zebu5_porte"]/cmax, v["zebu5_porte"]/cmin
}
