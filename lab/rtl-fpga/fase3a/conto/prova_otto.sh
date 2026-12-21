#!/bin/bash
# Prova del conto a 8 FPGA: (1) un caso con numeri tondi fatto a mano; (2) otto.py e otto.awk danno gli stessi t_x
# sulle righe della piattaforma finta; (3) senza M3 il conto si ferma. Uso: bash conto/prova_otto.sh
set -uo pipefail
QUI=$(cd "$(dirname "$0")" && pwd); TAR=$QUI/../risultati/taratura.txt
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT; ok=1
# (1) a mano: L_r = 4 x 250 = 1000 ns; L_w = 4 x (503 - 250 - 3) = 1000 ns; B_w = 8,96 (il più lento dei due M4),
# B_r = 10: scrittura 1000 + 35840 / 8,96 = 5000 ns.
# basso = 5000 + 1000 + 1000 + 8716,25 / 10 = 7871,6 ns -> 7,87 µs
# alto = 1,5 x (5000 + 2000 + 1000 + 35840 / 10) + 404 = 1,5 x 11584 + 404 = 17780 ns -> 17,78 µs
# con l'host BAR4: B = 4096 / 1024 = 4 B/ns; M5 500 + 4000 + 8716,25 / 4 + M8 1000 = 7679,06 -> 7,68;
# alto 500 + 4000 + 8960 + 1000 + 404 = 14864 -> 14,86
cat > $T/mano.txt <<'EOF'
FNX|M1|beat=1|n=10|min=250|p50=250|p99=250|max=250|cicli
FNX|M2|beat=1|n=10|min=503|p50=503|p99=503|max=503|cicli
FNX|M3|in_volo=32|indirizzo=cresce|raffiche=512|byte=4096|cicli=1|GB/s=10.00|ns_host=1|contatore_shell=512
FNX|M3|in_volo=32|indirizzo=fisso|raffiche=512|byte=4096|cicli=1|GB/s=20.00|ns_host=1|contatore_shell=512
FNX|M4|in_volo=1|indirizzo=fisso|raffiche=512|byte=4096|cicli=1|GB/s=10.00|ns_host=1|contatore_shell=512
FNX|M4|in_volo=1|indirizzo=cresce|raffiche=512|byte=4096|cicli=1|GB/s=8.96|ns_host=1|contatore_shell=512
FNX|M5|scheda_scrive_host_vede|n=10|min=500|p50=500|p99=500|max=500|ns
FNX|M6|bar4_scrivi4K_rileggi|n=10|min=1024|p50=1024|p99=1024|max=1024|ns
FNX|M8|thread=8|cpu=24|barriere=1000|ns_per_barriera=1000
EOF
P=$(python3 $QUI/otto.py $T/mano.txt $TAR); A=$(awk -f $QUI/otto.awk $TAR $T/mano.txt)
for r in "PCIM diretto: t_x(8) fra 7.87 e 17.78 µs" "con l'host (BAR4, 4.00 GB/s): t_x(8) fra 7.68 e 14.86 µs"; do
  grep -qF "$r" <<<"$P" || { echo "MANCA (python, a mano): $r"; ok=0; }
  grep -qF "$r" <<<"$A" || { echo "MANCA (awk, a mano): $r"; ok=0; }
done
# (2) i due modi sulle righe della finta (tutte le misure, M7 compresa)
F=$(bash $QUI/../banco/costruisci.sh /tmp/fnx-3a-otto) || { echo "costruzione fallita"; exit 1; }
FNX_GIRI_BARRIERA=2000 $F --campioni 20 > $T/finta.txt
diff <(python3 $QUI/otto.py $T/finta.txt $TAR | grep -E '^(PCIM|con l)' | sed 's/ (STIMATO.*//; s/ \[.*//') \
     <(awk -f $QUI/otto.awk $TAR $T/finta.txt) > $T/diff.txt || { echo "DIVERSI python e awk:"; cat $T/diff.txt; ok=0; }
[ $(wc -l < <(awk -f $QUI/otto.awk $TAR $T/finta.txt)) = 3 ] || { echo "MANCA: tre righe (PCIM, BAR4, XDMA) sulla finta"; ok=0; }
# (3) senza M3 si ferma con 2
grep -v '^FNX|M3' $T/mano.txt > $T/senza.txt
python3 $QUI/otto.py $T/senza.txt $TAR > $T/o.txt; [ $? = 2 ] && grep -q 'MANCA: M3' $T/o.txt || { echo "ERRATO: senza M3 non si ferma (python)"; ok=0; }
awk -f $QUI/otto.awk $TAR $T/senza.txt > $T/o.txt; [ $? = 2 ] || { echo "ERRATO: senza M3 non si ferma (awk)"; ok=0; }
[ $ok = 1 ] && echo "PROVA OTTO: OK" || { echo "PROVA OTTO: FALLITA"; exit 1; }
