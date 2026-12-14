#!/bin/sh
# Secondo modo, con awk. Caso A: Manticore contro il miglior Verilator (1 thread o MT, tre macchine) e contro MT su EPYC.
# Caso B: Manticore contro il miglior core a 1 thread, con i 12 core dell'host F2 tolti dal prezzo.
D=$1
grep -v '^#' $D/velocita.csv | awk -F, '
$1=="manticore" && $3 ~ /^verilator/ { if ($5>best[$2]) best[$2]=$5 }
$1=="manticore" && $3=="verilator_1t" { if ($5>st[$2]) st[$2]=$5 }
$1=="manticore" && $3=="verilator_mt" && $4=="epyc" {mt[$2]=$5}
$1=="manticore" && $3=="spaziale"     {s[$2]=$5}
$1=="wafersim"  && $3=="verilator_1t" {wb[$2]=$5}
$1=="wafersim"  && $3=="spaziale"     {ws[$2]=$5}
END {
  netto=1.98-12*(0.714/8)
  for (d in s) { n++; LB+=log(s[d]/best[d]); LM+=log(s[d]/mt[d])
    printf "A %s rapporto_miglior %.2f\n", d, s[d]/best[d]
    printf "B %s rapporto_1core %.2f  costo_FPGA/CPU %.2f\n", d, s[d]/st[d], (netto/(0.714/8))*(st[d]/s[d]) }
  printf "A manticore media geometrica contro il migliore %.2f, contro MT EPYC %.2f, su %d\n", exp(LB/n), exp(LM/n), n
  for (d in ws) { W+=log(ws[d]/wb[d]); m++ }
  printf "wafersim media geometrica %.2f su %d\n", exp(W/m), m
}' | sort
