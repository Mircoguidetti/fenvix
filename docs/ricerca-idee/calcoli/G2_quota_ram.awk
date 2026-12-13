# Secondo modo indipendente (awk): stessa domanda, formula scritta a parte.
BEGIN {
  n=split("Fargate,Daytona,GitHub,AgentCore", nomi, ",")
  pc[1]=40.4784/1000; pm[1]=4.446/1000
  pc[2]=0.0504; pm[2]=0.0162
  pc[3]=0.0864; pm[3]=0.0108
  pc[4]=0.1276; pm[4]=0.0169
  split("1 1 2 1", cc, " "); split("1 2 4 4", mm, " "); split("1 0.1 0.02", uu, " ")
  for (i=1;i<=n;i++) {
    printf "%s rapporto=%.1f\n", nomi[i], pc[i]/pm[i]
    for (f=1; f<=4; f++) {
      printf "   %d/%d:", cc[f], mm[f]
      for (j=1;j<=3;j++) { r = mm[f]*pm[i]; t = r + cc[f]*pc[i]*uu[j]; printf " u=%s:%.0f%%", uu[j], 100*r/t }
      printf "\n"
    }
  }
  for (k=1;k<=5;k++) if (k==1||k==2||k==5) { a=int(8*k/2); b=int(32/4); printf "k=%d cpu=%d ram=%d min=%d\n", k, a, b, (a<b?a:b) }
}
END { lo=500*0.40*0.25*0.60; hi=520*0.70*0.60*0.90; printf "forchetta RAM ferma: %.0f-%.0f M$/anno\n", lo, hi }
