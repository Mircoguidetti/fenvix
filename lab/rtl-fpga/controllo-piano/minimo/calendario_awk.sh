#!/bin/sh
# Secondo modo, indipendente da calendario.py: rilassamento ripetuto (tipo Bellman-Ford) invece della visita ricorsiva,
# in avanti per le date e all'indietro per i margini.
awk -F, 'NR>1 { id[NR]=$1; th[$1]=$2; g[$1]=$3; dep[$1]=$4; n=NR }
END {
  do { ch=0
    for (k=2;k<=n;k++) { i=id[k]; s=0; m=split(dep[i],d," ")
      for (j=1;j<=m;j++) if (f[d[j]]>s) s=f[d[j]]
      if (f[i]!=s+g[i]) { f[i]=s+g[i]; st[i]=s; ch=1 } }
  } while (ch)
  for (k=2;k<=n;k++) { i=id[k]; t=th[i]
    if (!(t in a) || st[i]<a[t]) a[t]=st[i]; if (f[i]>b[t]) b[t]=f[i]; lav[t]+=g[i]
    if (f[i]>fp) fp=f[i] }
  # all indietro: fine piu tarda = minimo degli inizi piu tardi dei successori
  for (k=2;k<=n;k++) lf[id[k]]=fp
  do { ch=0
    for (k=2;k<=n;k++) { i=id[k]; m=split(dep[i],d," ")
      for (j=1;j<=m;j++) if (lf[i]-g[i] < lf[d[j]]) { lf[d[j]]=lf[i]-g[i]; ch=1 } }
  } while (ch)
  print "thread,inizio_g,fine_g,lavoro_g"
  split("0 attesa 1 si 2 3a 3 4 5 6",o," "); for (k=1;k<=10;k++) printf "%s,%.1f,%.1f,%.1f\n",o[k],a[o[k]],b[o[k]],lav[o[k]]
  printf "fine_progetto_g,%.1f,settimane,%.1f\n", fp, fp/7
  for (k=2;k<=n;k++) { i=id[k]; if (th[i]=="si"||th[i]=="attesa") printf "margine_%s_g,%.1f\n", i, lf[i]-f[i] }
  printf "margine_3a_g,%.1f\n", lf["3a.4"]-f["3a.4"]
  printf "critici:"; for (k=2;k<=n;k++) { i=id[k]; if (lf[i]-f[i]<0.001) printf " %s", i }; print ""
}' "$(dirname "$0")/lavori.csv"
