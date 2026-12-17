# Secondo modo: tempo totale uguale  T = comp + C/f  ->  C = (comp_n - comp_v) * f_v * f_n / (f_n - f_v)
BEGIN { split("2202 2711.4", cn, " "); split("9270 9270 12520 12520", fv, " "); split("27800 13900 37560 18780", fn, " ")
  for (i=1;i<=2;i++) for (j=1;j<=4;j++) { C=(cn[i]-377.45)*fv[j]*fn[j]/(fn[j]-fv[j])
    printf "comp %s s, Verilator %d Hz, noi %d Hz: %.1f Mcicli, %.0f min Verilator\n", cn[i], fv[j], fn[j], C/1e6, C/fv[j]/60 } }
