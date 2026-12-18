#!/bin/bash
# O7, secondo modo indipendente da memorie_verilog.py (niente gerarchia, niente parser di Python): legge i numeri
# direttamente dai file di Parendi con grep e awk.
#  1. memoria del banco di prova: parametri SIZE, BITS, LANES dell'istanza di SimRAMLoadHex e larghezza dell'indirizzo;
#  2. memorie del chip spezzate dal generatore di macro (*.top.mems.v): somma delle larghezze delle parti per ogni
#     modulo *_ext, per la profondità;
#  3. memorie scritte come array nei moduli *_combMem (code, BTB...): la più grande;
#  4. core: righe che istanziano RocketTile.
# Uso: bash memorie_verilog.sh CARTELLA_VERILOG
set -euo pipefail
D=$1
echo "# $D"
echo "1. banco di prova:"
awk '/SimRAMLoadHex #\(/{f=1} f&&/\.SIZE/{gsub(/[^0-9]/,"");s=$0} f&&/\.BITS/{gsub(/[^0-9]/,"");b=$0} f&&/\.LANES/{gsub(/[^0-9]/,"");l=$0}
     f&&/\.addr/{match($0,/\[[0-9]+:[0-9]+\]/);a=substr($0,RSTART,RLENGTH);f=0}
     END{bit=s*b*l; printf "   SIZE %d x %d bit x %d corsie = %d bit = %d KiB, parole da 16 bit %d = %.2f URAM; indirizzo %s\n", s,b,l,bit,bit/8192,s*int((b*l+15)/16),s*int((b*l+15)/16)/16384,a}' "$D"/SimTLRAM.sv
echo "2. memorie *_ext (parti sommate), le 5 più grandi in parole da 16 bit:"
awk '/^module [a-z_0-9]+_ext\(/{m=$2; sub(/\(/,"",m)} /^module split_/{m=""}
     /^  split_[a-z_0-9]+_ext mem_/{ n[m]++; c[m]=$1 }
     END{for(k in n) print k, c[k], n[k]}' "$D"/*.top.mems.v > /tmp/n4_ext.txt
awk '/^module split_[a-z_0-9]+_ext\(/{m=$2; sub(/\(/,"",m)} /^  reg \[[0-9]+:0\] ram \[0:[0-9]+\];/{ if(m!=""){ split($2,a,/[\[:]/); split($4,b,/[\[:\]]/); w[m]=a[2]+1; p[m]=b[3]+1 } m="" }
     END{for(k in w) print k, w[k], p[k]}' "$D"/*.top.mems.v > /tmp/n4_split.txt
awk 'FNR==NR{w[$1]=$2; p[$1]=$3; next} { W=w[$2]*$3; P=p[$2]; printf "%d %d %d %s\n", P*int((W+15)/16), W, P, $1 }' /tmp/n4_split.txt /tmp/n4_ext.txt | sort -rn | head -5 | sed 's/^/   parole larghezza profondità modulo: /'
echo "3. array nei moduli *_combMem e simili, il più grande (parole da 16 bit):"
cat "$D"/*.sv | awk '/^[ \t]*reg \[[0-9]+:0\] [A-Za-z_0-9]+ ?\[0:[0-9]+\];/ && $0 !~ /_RAND/ {match($0,/\[[0-9]+:0\]/); w=substr($0,RSTART+1,RLENGTH-4)+1; match($0,/\[0:[0-9]+\]/); p=substr($0,RSTART+3,RLENGTH-4)+1; x=p*int((w+15)/16); if(x>m){m=x; l=$0}} END{printf "   %d parole: %s\n", m, l}'
echo "4. istanze di TilePRCIDomain (un core Rocket ciascuna): $(cat "$D"/*.sv | grep -cE '^[[:space:]]*TilePRCIDomain tile_prci_domain(_[0-9]+)? \(')"
