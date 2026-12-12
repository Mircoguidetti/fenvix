#!/bin/bash
# Secondo modo indipendente (awk) per i conti di analyze_pulizia.py e analyze_ricalcolo.py.
# Stesse definizioni: memoria nelle attese = media di memory.usage nelle righe "wait" (e "soon") di mem.tsv
#                                          + media della colonna zram_used_mb delle righe "squeeze" di squeeze.tsv;
# lavoro = somma (inizio attesa - inizio lavoro) sui turni di phases.log; cpu = cpu.txt.
# MB qui sono MiB (gli script dividono per 1048576).
# Uso: bash lab/exp0-agenti/script/verifica_awk.sh   (dalla radice del repo)
D=$(cd "$(dirname "$0")/.." && pwd)
one() {  # $1 = cartella risultati, $2... = gruppi
  R=$1; shift
  for g in "$@"; do for i in 1 2 3; do r=$R/$g$i; [ -d "$r" ] || continue
    ram=$(awk 'NR>1 && ($5=="wait"||$5=="soon"){s+=$2;n++} END{print s/n}' $r/mem.tsv)
    z=$(awk '$1=="squeeze"{s+=$8;n++} END{print (n?s/n:0)}' $r/squeeze.tsv 2>/dev/null); [ -z "$z" ] && z=0
    w=$(awk '$2=="work"{s=$1} $2=="wait"{t+=$1-s} END{print t}' $r/phases.log)
    c=$( [ -f $r/cpu.txt ] && awk '{print $2}' $r/cpu.txt || echo 0)
    echo "$g $ram $z $w $c"
  done; done | awk '{m[$1]+=$2+$3; w[$1]+=$4; c[$1]+=$5; n[$1]++} END{for(k in m) printf "%-8s memoria %6.1f MB  lavoro %6.0f ms  cpu %6.1f s  prove=%d\n",k,m[k]/n[k],w[k]/n[k],c[k]/n[k]/1000,n[k]}' | sort
}
echo "== esperimento 0 (10-11 dicembre)"; one $D/risultati base sq
echo "== pulizia"; one $D/risultati_pulizia n_sq n_clf n_clm
echo "== ricalcolo v1"; one $D/risultati_ricalcolo r_base r_sq r_rc
echo "== ricalcolo v2"; one $D/risultati_ricalcolo r2_base r2_sq r2_rc
