#!/bin/bash
# Copiato da vivado-licenza/test_locale.sh e adattato alla prova della corsia. Prova su questa macchina (gratis) di lancia.sh (solo la parte che prepara lo user-data) e di sulla_macchina.sh, con
# un Vivado finto che scrive log e report nel formato di Vivado. Non tocca AWS. Uso: bash test_locale.sh
set -euo pipefail
QUI=$(cd "$(dirname "$0")" && pwd); RADICE=$(cd "$QUI/../../../../.." && pwd)
T=$(mktemp -d); mkdir -p $T/bin $T/fnx
for c in shutdown poweroff; do printf '#!/bin/sh\necho "STUB %s $*" >> %s/stub.log\n' $c $T > $T/bin/$c; chmod +x $T/bin/$c; done
mkdir -p $T/vbin
cat > $T/vbin/vivado <<'EOS'
#!/bin/bash
# Vivado finto (un programma, così sulla_macchina.sh può usare exec): argomenti come in sulla_macchina.sh
  cat > /dev/null   # legge l'ingresso come potrebbe fare Vivado: se fosse l'elenco delle corse, le altre salterebbero
  log=; while [ $# -gt 0 ]; do case $1 in -log) log=$2; shift;; -tclargs) shift; break;; esac; shift; done
  top=$1 out=$2 per=$3 gen=$4; mkdir -p $out
  if [ -n "${FNX_FINTO_ERRORE:-}" ]; then
    echo "ERROR: [Common 17-345] A valid license was not found for feature 'Synthesis' and/or device 'xcvu47p'." > $log
    echo "uscita finta di vivado in errore"; exit 1; fi
  echo "INFO: [Common 17-349] Got license for feature 'Synthesis' and/or device 'xcvu47p'" > $log
  echo "FNX|args|$top|$per|$gen|${*:5}" >> $log; echo "FNX|setup|$top|periodo_ns=$per|wns_ns=-0.100" >> $log
  printf '| Design Timing Summary\n| ---------------------\n\n    WNS(ns)      TNS(ns)  TNS Failing Endpoints  TNS Total Endpoints      WHS(ns)      THS(ns)  THS Failing Endpoints  THS Total Endpoints     WPWS(ns)     TPWS(ns)  TPWS Failing Endpoints  TPWS Total Endpoints\n    -------      -------  ---------------------  -------------------      -------      -------  ---------------------  -------------------     --------     --------  ----------------------  --------------------\n     -0.100       -1.234                     10                  300        0.030        0.000                      0                  300       -0.031       -0.248                       8                   181\n' > $out/tempi.rpt
  printf '| CLB LUTs*               |  172 |     0 |          0 |   1303680 |  0.01 |\n| Block RAM Tile          |    4 |     0 |          0 |      2016 |  0.20 |\n' > $out/util_finale.rpt
  echo "Min Period  n/a  RAMB18E2/CLKARDCLK  1.569  1.600  0.031" > $out/impulso.rpt
EOS
chmod +x $T/vbin/vivado
echo "export PATH=$T/vbin:\$PATH" > $T/settings64.sh
ferma_freno() { # ferma il secondo freno di sulla_macchina.sh lanciato dal test (bash -c e il suo sleep)
  for p in $(pgrep -f "sleep 6000; poweroff -f"); do pkill -P $p; kill $p; done 2>/dev/null || true; }
# 1. lancia.sh prepara lo user-data dai file del repository
OUT=$(FNX_SHA=locale FNX_LOCALE=$RADICE FNX_SOLO_USERDATA=1 FNX_CARTELLA=$T bash $QUI/lancia.sh)
echo "$OUT" | tail -2; UD=$(echo "$OUT" | sed -n 's/^solo user-data: //p')
grep -q __CARICO__ $UD && { echo "FALLITO: segnaposto rimasto"; exit 1; }
# 2. lo user-data gira con il Vivado finto
touch $T/console.txt
FNX_CON=$T/console.txt FNX_DIR=$T/fnx FNX_SETTINGS=$T/settings64.sh PATH=$T/bin:$PATH bash $UD
cat $T/console.txt | cut -c1-160
cat $T/stub.log
# 3. controlli
ok=1; for r in 'FNX|INIZIO' 'FNX|sha256|corsia.v|' 'FNX|sha256|involucro_corsia.v|' 'FNX|vivado_settings|'$T \
  'corsa_uscita|g8_n4_l2_p4.0|codice=0' 'corsa_uscita|g8_n4_l4_p4.0|codice=0' 'corsa_uscita|g4_n4_l2_p4.0|codice=0' \
  'corsa_uscita|g8_n4_l2_p3.2|codice=0' 'v|args|involucro_corsia|4.000|S=8 A=8 NCOP=4 LF=4|involucro_corsia.v corsia.v' \
  'v|args|involucro_corsia|4.000|S=4 A=4 NCOP=4 LF=2|' 'v|args|involucro_corsia|3.200|S=8 A=8 NCOP=4 LF=2|' \
  "Got license for feature 'Synthesis'" 'totali_tempi|g8_n4_l2_p4.0|WNS=-0.100|WHS=0.030|WPWS=-0.031' \
  'util|g8_n4_l2_p4.0|| CLB LUTs' 'impulso|g8_n4_l2_p3.2|Min Period' 'FNX|FINE'; do
  grep -qF "$r" $T/console.txt || { echo "MANCA: $r"; ok=0; }; done
# il secondo freno del caso 1 è vivo e dorme esattamente 6000 s (100 min)
pgrep -f "^bash -c sleep 6000; poweroff -f$" >/dev/null || { echo "MANCA: secondo freno a 6000 s"; ok=0; }
ferma_freno
grep -q 'FNX|uscita|' $T/console.txt && { echo "ERRATO: righe FNX|uscita con codice=0"; ok=0; }
grep -q 'STUB shutdown -h +100' $T/stub.log || { echo "MANCA: tetto 100"; ok=0; }
grep -q 'STUB shutdown -c' $T/stub.log && { echo "ERRATO: il tetto viene annullato"; ok=0; }
[ $(ls $T/fnx/*.v | wc -l) = 2 ] || { echo "MANCA: 2 file .v estratti"; ok=0; }
# 4. secondo caso: licenza rifiutata (Vivado finto esce con 1 e l'errore di Vivado)
rm -rf $T/fnx; : > $T/console.txt
FNX_FINTO_ERRORE=1 FNX_CON=$T/console.txt FNX_DIR=$T/fnx FNX_SETTINGS=$T/settings64.sh PATH=$T/bin:$PATH bash $UD
ferma_freno
for r in 'corsa_uscita|g8_n4_l2_p4.0|codice=1' "FNX|errore|ERROR: [Common 17-345] A valid license was not found" \
  "FNX|log|ERROR: [Common 17-345]" 'FNX|uscita|uscita finta di vivado in errore' 'FNX|FINE'; do grep -qF "$r" $T/console.txt || { echo "MANCA (caso 2): $r"; ok=0; }; done
grep -q 'totali_tempi' $T/console.txt && { echo "ERRATO (caso 2): tempi senza corsa"; ok=0; }
# 5. il secondo freno chiama davvero poweroff -f allo scadere (qui dopo 1 s)
rm -rf $T/fnx; : > $T/stub.log; : > $T/console.txt
FNX_FRENO_S=1 FNX_CON=$T/console.txt FNX_DIR=$T/fnx FNX_SETTINGS=$T/settings64.sh PATH=$T/bin:$PATH bash $UD
for i in 1 2 3 4 5; do grep -q 'STUB poweroff -f' $T/stub.log && break; sleep 1; done
grep -q 'STUB poweroff -f' $T/stub.log || { echo "MANCA: secondo freno (poweroff -f)"; ok=0; }
[ $ok = 1 ] && echo "TEST LOCALE: OK" || { echo "TEST LOCALE: FALLITO"; exit 1; }
rm -rf $T
