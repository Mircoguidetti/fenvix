#!/bin/sh
# Secondo modo, indipendente: stessi conti in awk sugli stessi CSV.
D=$(dirname "$0")
awk -F, 'BEGIN{L=32.2e6*8/1e6; printf "istruzioni lr10: %.1f MB\n",L}
NR>1 && $1=="chip" { if ($7!="") m=$7; else if ($3!="") m=($3*36/1024+$4*288/1024)/8; else m=($5+$6)/8
  n=L/m; if (n>int(n)) n=int(n)+1; printf "%s | %.1f MB | %d FPGA per lr10 | banda %.2f\n",$2,m,n,$9/460 }
NR>1 && $1=="istanza" { printf "%s | %.4f $/FPGA-ora\n",$2,$11/$10 }' "$D/fpga_dati.csv"
awk -F, 'NR==2{a=$2} NR>2{s+=$2} END{printf "passaggio a HACC: attesa %d g + lavoro %d g = %d g\n",a,s,a+s}' "$D/passaggio.csv"
awk 'BEGIN{printf "costo f2.48xlarge 4 h con IVA: %.2f EUR\n",4*15.84/1.0855*1.22}'
