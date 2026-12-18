#!/bin/bash
# O7, secondo modo indipendente da memorie_verilog.py (niente gerarchia, niente parser di Python): legge i numeri
# direttamente dai file di Parendi con grep e awk.
#  1. memoria del banco di prova: parametri SIZE, BITS, LANES dell'istanza di SimRAMLoadHex e larghezza dell'indirizzo;
#  2. memorie del chip spezzate dal generatore di macro (*.top.mems.v): somma delle larghezze delle parti per ogni
#     modulo *_ext, per la profondità;
#  3. memorie scritte come array nei moduli *_combMem (code, BTB...): la più grande;
#  4. core: righe che istanziano RocketTile.
# Uso: bash memorie_verilog.sh CARTELLA_VERILOG [FILE.dump FILE.hex]   (6: memoria usata dal programma di prova)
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
echo "5. totali con la gerarchia rifatta in awk (istanze contate dal modulo di cima, memorie spezzate rimesse insieme):"
cat "$D"/*.sv "$D"/*.v | awk '
  function words(w, p) { return p * int((w + 15) / 16) }
  /^module [A-Za-z_0-9]+/ { m = $2; sub(/[(#;].*/, "", m); mods[m] = 1; next }
  { righe[++n] = m "\t" $0 }
  END {
    for (i = 1; i <= n; i++) {
      split(righe[i], z, "\t"); par = z[1]; l = z[2]
      # istanze: "Modulo nome (" oppure "Modulo #(" (parametri su più righe)
      if (match(l, /^[ \t]*[A-Za-z_0-9]+[ \t]+(#\(|[A-Za-z_0-9]+[ \t]*\()/)) {
        split(l, t, /[ \t(#]+/); c = (t[1] == "" ? t[2] : t[1])
        if (c in mods && c != par) figli[par, c]++
      }
      # array di memoria: reg [a:0] x [0:b]; oppure reg x [0:b];
      if (l ~ /^[ \t]*reg[ \t]/ && l ~ /\[0:[0-9]+\];/ && l !~ /_RAND/) {
        w = 1; if (match(l, /reg[ \t]*\[[0-9]+:0\]/)) { s = substr(l, RSTART, RLENGTH); gsub(/[^0-9:]/, "", s); split(s, q, ":"); w = q[1] + 1 }
        match(l, /\[0:[0-9]+\];/); s = substr(l, RSTART + 3, RLENGTH - 5); p = s + 1
        if (par ~ /^split_/) { larg[par] = w; prof[par] = p } else { mw[par] += words(w, p); if (words(w, p) < 64) mpic[par]++; mn[par]++ }
      }
    }
    # *_ext: una memoria logica = profondità x parole della somma delle larghezze delle parti
    for (k in figli) { split(k, z, SUBSEP); if (z[2] ~ /^split_/) { lw[z[1]] += larg[z[2]] * figli[k]; lp[z[1]] = prof[z[2]] } }
    for (e in lw) { mw[e] += words(lw[e], lp[e]); mn[e]++; if (words(lw[e], lp[e]) < 64) mpic[e]++ }
    conta("TestHarness", 1)
    # banco di prova: SimRAMLoadHex (SIZE x BITS x LANES dal passo 1, qui scritti come nel file: 16384 x 64)
    printf "   memorie %d, parole %d (%.2f URAM insieme), memorie sotto 64 parole %d; più il banco di prova SimRAMLoadHex\n", N, T, T / 16384, P
  }
  function conta(m, k,    c, z) {
    if (m ~ /^split_/) return
    N += k * mn[m]; T += k * mw[m]; P += k * mpic[m]
    for (c in figli) { split(c, z, SUBSEP); if (z[1] == m) conta(z[2], k * figli[c]) }
  }'
if [ $# -ge 3 ]; then
  echo "6. programma di prova ($2): quanta memoria del banco può toccare (lettura statica del dump)"
  awk '/<_end\+0x3f>/ { match($0, /# [0-9a-f]+ <_end/); e = substr($0, RSTART + 2, 8) }
       /csrr[ \t]+a0,mhartid/ { h = 1 } h && /li[ \t]+a1,1$/ { uno = 1 }
       uno && /bgeu[ \t]+a0,a1,/ { split($1, q, ":"); if (index($0, q[1] " <") || $NF ~ q[1]) gira = 1; uno = 0 }
       /sll[ \t]+sp,sp,0xe/ { pila = 16384 }
       END { cmd = "printf \"%d\" 0x" e; cmd | getline fine; close(cmd); tp = fine - (fine % 64)   # add tp,gp,... ; and tp,tp,-64
             printf "   _end+0x3f = 0x%s; solo l hart 0 va avanti (gli altri girano su bgeu a0,a1 verso se stessa): %s\n", e, (gira ? "sì" : "NO")
             printf "   pila dell hart 0: %d byte sopra tp = 0x%x; indirizzo più alto toccato al più 0x%x, cioè %d byte dall inizio (%s 64 KiB)\n", pila, tp, tp + pila, tp + pila - 2147483648, (tp + pila - 2147483648 <= 65536 ? "sotto" : "SOPRA") }' "$2"
  echo "   righe del file .hex: $(grep -c '' "$3"), l ultima non zero: $(awk '$0 !~ /^0+$/ {u = NR} END {print u}' "$3") (righe da 64 bit)"
fi
