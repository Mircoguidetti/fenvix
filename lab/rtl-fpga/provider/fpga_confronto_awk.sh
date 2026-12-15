#!/bin/sh
# Secondo modo, indipendente: stessi conti in awk sullo stesso CSV.
D=$(dirname "$0")
awk -F, 'NR>1 && $1=="chip" { if ($3!="") m=$3*36/1024+$4*288/1024; else m=$5+$6; printf "%s | %.1f Mb | %.1f MB\n",$2,m,m/8 }
NR>1 && $1=="istanza" { printf "%s | %.4f $/FPGA-ora\n",$2,$8/$7 }' "$D/fpga_dati.csv"
