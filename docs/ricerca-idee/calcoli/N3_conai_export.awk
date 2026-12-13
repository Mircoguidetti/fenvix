BEGIN {
  cac["carta_f1"]=45; cac["plastica_B1.1"]=219; cac["plastica_B2.1"]=611; cac["legno"]=10; cac["acciaio"]=5
  # piccolo
  tot["piccolo"] = 80*45 + 10*611 + 60*10
  tot["medio"] = 400*45 + 60*219 + 40*611 + 300*10 + 20*5
  tot["grande"] = 2000*45 + 300*219 + 200*611 + 1500*10 + 100*5
  split("piccolo medio grande", N, " ")
  for (i=1;i<=3;i++) for (e=1;e<=2;e++) { ex = (e==1)?0.4:0.7; r = tot[N[i]]*ex
    printf "%s: CAC_pagato=%.0f export=%.1f rimborsabile=%.0f nostra_quota=%.0f\n", N[i], tot[N[i]], ex, r, r*0.2 }
  split("0.10 0.20", S, " "); split("0.3 0.6", U, " ")
  for (i=1;i<=2;i++) for (j=1;j<=2;j++) { p = 1216e6*S[i]*U[j]
    printf "pool s=%.2f u=%.1f non_recuperato=%.1fM nostra_quota20=%.1fM\n", S[i], U[j], p/1e6, p*0.2/1e6 }
}
