# I1, secondo modo indipendente: invece di moltiplicare, conta i NODI ora per ora.
# Cosa si conta: per ogni ora dell'anno, nodi da 32 GiB (90% usabile) servono per N
# sandbox da m GiB, prima e dopo la dedup (quota f tolta); nodi interi (arrotondati in su).
# Costo del nodo = solo la parte RAM: 32 GiB x prezzo GiB-ora. Risparmio = nodi in meno x costo.
# Uso: awk -f I1_valore_dedup.awk
function ceil(x){ return (x==int(x)) ? x : int(x)+1 }
BEGIN {
  pr[1]="Fargate"; pv[1]=0.000001235*3600
  pr[2]="Daytona"; pv[2]=0.0162
  nc=4
  cn[1]="piattaforma media"; cN[1]=2000;   cm[1]=0.5
  cn[2]="RL Sandman usati";  cN[2]=5000;   cm[2]=0.15
  cn[3]="RL Sandman 8GiB";   cN[3]=5000;   cm[3]=8.0
  cn[4]="scala DSec";        cN[4]=380000; cm[4]=0.66
  ff[1]=0.10; ff[2]=0.25; ff[3]=0.40
  for (i=1;i<=2;i++) {
    printf "== %s %.6f USD/GiB-h\n", pr[i], pv[i]
    for (c=1;c<=nc;c++) {
      printf "  %s:", cn[c]
      for (k=1;k<=3;k++) {
        tot=0
        for (h=1;h<=8760;h++) {
          prima=ceil(cN[c]*cm[c]/(32*0.9)); dopo=ceil(cN[c]*cm[c]*(1-ff[k])/(32*0.9))
          tot += (prima-dopo)*32*pv[i]*0.9
        }
        printf "  f=%d%%: risp %.0f nostra %.0f", ff[k]*100, tot, tot*0.2
      }
      printf "\n"
    }
  }
}
