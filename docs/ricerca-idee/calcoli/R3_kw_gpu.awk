# R3 - stesso calcolo di R3_kw_gpu.py rifatto in awk (fonti e ipotesi nel file .py)
function fl(x) { return int(x) }
BEGIN {
  fee = 0.20
  base = fl(1000/10.2)
  printf "A base server %d GPU %d\n", base, base*8
  split("0.10 0.19 0.266", G, " "); split("107 196 480", P, " "); split("2.35 3.00 3.29", R, " ")
  split("basso medio alto", N, " ")
  for (i=1;i<=3;i++) {
    v1 = 1000*G[i]*P[i]*12
    ex = fl(1000*(1+G[i])/10.2) - base
    m = R[i] - 1.90
    v2 = ex*8*m*8760*0.8
    printf "A %s modo1 %.0f (20%% %.0f) modo2 server+%d margine %.2f -> %.0f (20%% %.0f)\n", N[i], v1, v1*fee, ex, m, v2, v2*fee
  }
  split("0.25 0.375 0.5", F, " "); split("11500 11750 12000", C, " "); split("25 20 15", V, " ")
  for (i=1;i<=3;i++) {
    kw = 10000*0.4*F[i]
    v1 = kw*P[i]*0.5*12
    v2 = kw*C[i]/V[i]
    printf "B %s kW %.0f modo1 %.0f (20%% %.0f) modo2 %.0f (20%% %.0f)\n", N[i], kw, v1, v1*fee, v2, v2*fee
  }
}
END { split("0.10 0.19 0.266", G, " "); split("107 196 480", P, " ");
  for (i=1;i<=3;i++) printf "A per GPU modo1 %.0f\n", 1000*G[i]*P[i]*12/784 }
