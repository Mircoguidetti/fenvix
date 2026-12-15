#!/bin/sh
# Secondo modo, indipendente da parallelo.py:
# 1) cammino piu' lungo con rilassamento ripetuto (Bellman-Ford), senza ricorsione;
# 2) con K sessioni: simulazione a passi di 0,1 giorni (non a eventi come parallelo.py);
#    a ogni passo si avviano i lavori pronti in ordine di cammino restante (calcolato anche lui per rilassamento).
# Uso: sh parallelo_awk.sh lavori.csv
for SCEN in SEQ ZERO TUTTO; do
awk -F, -v S="$SCEN" 'NR>1 { n++; id[n]=$1; g[$1]=$3; dep[$1]=$4; fase[$1]=$2 }
END {
  if (S=="SEQ") { split("1 2 3a 3 4 5 6",ord," "); prev=""
    for (o=1;o<=7;o++) for (k=1;k<=n;k++) if (fase[id[k]]==ord[o]) { dep[id[k]]=prev; prev=id[k] } }
  if (S!="SEQ") dep["F4_SOC"]=dep["F4_SOC"] ";F3_REV"
  if (S=="ZERO") dep["A3_PREP"]=dep["A3_PREP"] ";F2_MARGINE"
  for (k=1;k<=n;k++) fine[id[k]]=g[id[k]]
  do { c=0
    for (k=1;k<=n;k++) { i=id[k]; m=split(dep[i],d,";"); b=0
      for (j=1;j<=m;j++) if (d[j]!="" && fine[d[j]]>b) b=fine[d[j]]
      if (b+g[i]>fine[i]+1e-9) { fine[i]=b+g[i]; c=1 } }
  } while (c)
  mx=0; for (k=1;k<=n;k++) { i=id[k]; if (fine[i]>mx) mx=fine[i]; if (fine[i]>ff[fase[i]]) ff[fase[i]]=fine[i] }
  # picco di lavori insieme (partenza al piu presto), campionato ogni 0,1 g
  pk=0; for (t=0;t<mx;t+=0.1) { a=0; for (k=1;k<=n;k++) { i=id[k]; if (fine[i]-g[i]<=t+1e-9 && t<fine[i]-1e-9) a++ } if (a>pk) pk=a }
  printf "%s: %.1f g; fine fasi 1=%.1f 2=%.1f 3a=%.1f 3=%.1f 4=%.1f 5=%.1f 6=%.1f; picco %d\n", S, mx, ff["1"], ff["2"], ff["3a"], ff["3"], ff["4"], ff["5"], ff["6"], pk
  if (S=="SEQ") exit
  # cammino restante per rilassamento
  for (k=1;k<=n;k++) r[id[k]]=g[id[k]]
  do { c=0
    for (k=1;k<=n;k++) { i=id[k]; m=split(dep[i],d,";")
      for (j=1;j<=m;j++) if (d[j]!="" && r[i]+g[d[j]]>r[d[j]]+1e-9) { r[d[j]]=r[i]+g[d[j]]; c=1 } }
  } while (c)
  for (K=2;K<=3;K++) {
    delete fatto; delete resta; delete avviato; nf=0; t=0
    while (nf<n) {
      att=0; for (k=1;k<=n;k++) { i=id[k]; if (avviato[i] && !fatto[i]) att++ }
      while (att<K) { best=""
        for (k=1;k<=n;k++) { i=id[k]; if (avviato[i]) continue; ok=1; m=split(dep[i],d,";")
          for (j=1;j<=m;j++) if (d[j]!="" && !fatto[d[j]]) ok=0
          if (ok && (best=="" || r[i]>r[best])) best=i }
        if (best=="") break; avviato[best]=1; resta[best]=g[best]; att++ }
      t+=0.1
      for (k=1;k<=n;k++) { i=id[k]; if (avviato[i] && !fatto[i]) { resta[i]-=0.1; if (resta[i]<1e-6) { fatto[i]=1; nf++ } } }
    }
    printf "   K=%d sessioni: %.1f g\n", K, t }
}' "$1"
done
