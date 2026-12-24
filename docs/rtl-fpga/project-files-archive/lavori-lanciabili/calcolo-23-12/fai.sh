#!/bin/sh
# Rifa' tutti i casi con i due programmi. Uso: cd in questa cartella, poi: sh fai.sh
# strada B: prima una correzione della v4 (1 g, il minimo di 1-2) e un'altra sintesi (1 g), PIANO r. 471; compilatore 6 g meno 1 gia' fatto e scambio veloce nel
# core 5 g (r. 472); programma host 11,5 g in tutto (CONFRONTO-D4-stime r. 141) = 6,5 + 5
sed -e 's/^CMP2 .*/CMP2 5 CMP1 compilatore per la B/' -e 's/^RT1 .*/RT1 6.5 - programma host per la B/' \
    -e 's/,SV4/,SV4B/; s/ SV4 / SV4B /' \
    -e 's/^LR10 1 CMP2/SV4B 2 SV4 correzione della v4 e seconda sintesi\nVEL 5 SV4B scambio veloce dentro il core\nLR10 1 VEL,CMP2/' lavori.txt > lavori_b.txt
for s in "" _b; do sed 's/^O8 0 /O8 3 /' lavori$s.txt > lavori${s}_o8.txt; done
sed 's/^C3 2 C1 /C3 2 C2 /' lavori.txt > lavori_unthread.txt
# UVM che resta (G3-U5b, al piu' 72 h con P0 e P1) in parallelo da oggi, con 1 g per chiudere G1-G2; 36,5 g al ritmo della fase 2 (66 h = 33,5 g)
sed -e "s/^F5B 7 F4M,F5A/UVM 37.5 - UVM che resta, al ritmo lento\nF5B 7 F4M,F5A,UVM/" lavori.txt > lavori_uvm.txt
# ritmo vero di Claude: 0,09 (contratto v4: 2,5 g stimati, 5 ore e mezza, ISA-v4 r. 528). Le sintesi, le consegne in corso e il si' di Mirco restano in tempo d'orologio.
for x in "" _b; do awk '/^#/||$1~/^(CMP1|SHELL|SOGGI|SV4|SV4B|LR10|S30|F4S|SI)$/{print;next}{$2=$2*0.09;print}' lavori$x.txt > lavori${x}_ritmo.txt; done
for f in lavori*.txt; do c=${f#lavori}; python3 -I catena.py $f > risultato$c; awk -v F=$f -f catena.awk > risultato_awk$c; done
