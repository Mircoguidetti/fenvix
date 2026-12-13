BEGIN {
  gwp = 1387; qc = gwp/1000*(16.15+3.0); printf "componente quota R448A: %.2f EUR/kg\n", qc
  split("300 600 907", C, " "); split("0.10 0.15", L, " "); split("0.28 0.40", R, " ")
  P[1] = sprintf("%.2f", qc) + 0; P[2] = 50.0
  for (i=1;i<=3;i++) for (j=1;j<=2;j++) for (k=1;k<=2;k++) for (m=1;m<=2;m++) {
    kg = C[i]*L[j]*R[k]; e = kg*P[m]
    printf "carica=%d perdita=%.2f rid=%.2f prezzo=%.2f kg_salvati=%.1f risparmio=%.0f nostra_quota=%.0f\n", C[i], L[j], R[k], P[m], kg, e, e*0.25
  }
  kg = 600*0.12*0.34; printf "catena 300 negozi caso medio: kg/negozio=%.2f risparmio_tot=%.0f nostra_quota=%.0f\n", kg, 300*kg*40, 300*kg*40*0.25
}
