#!/bin/bash
# Prova della frequenza della corsia (19/12/2026), copiata da vivado-licenza/sulla_macchina.sh e adattata: gira sulla
# macchina AWS come user-data (root). Tetto: si spegne (e quindi si
# cancella, InstanceInitiatedShutdownBehavior=terminate) al più 100 min dopo l'avvio. Scrive righe "FNX|..." sulla
# console seriale, che raccogli.sh legge con get-console-output.
TETTO_MIN=100
export HOME=${HOME:-/root}   # cloud-init non imposta HOME: Vivado e la licenza possono cercarlo
shutdown -h +$TETTO_MIN "prova corsia-registri: tetto"
# secondo freno, indipendente da shutdown: spegnimento forzato allo scadere del tetto
nohup bash -c "sleep ${FNX_FRENO_S:-$((TETTO_MIN*60))}; poweroff -f" >/dev/null 2>&1 &   # FNX_FRENO_S solo per test_locale.sh
T0=$(date +%s)
CON=${FNX_CON:-/dev/ttyS0}; [ -w $CON ] || CON=/dev/console
D=${FNX_DIR:-/root/fnx}; mkdir -p $D; LOG=$D/macchina.log
dice() { echo "FNX|$*" | tee -a $LOG >> $CON; }
dice "INIZIO|$(date -u +%FT%TZ)|$(curl -sf -m 2 http://169.254.169.254/latest/meta-data/instance-type 2>/dev/null || echo ?)"
cd $D && echo "__CARICO__" | base64 -d | tar xz || { dice "ERRORE|carico"; }
(cd $D && sha256sum *.v *.tcl) | while read -r h f; do dice "sha256|$f|${h:0:16}"; done
# Vivado: cerca settings64.sh (non si modifica niente dell'immagine)
S=${FNX_SETTINGS:-}; [ -n "$S" ] || S=$(ls -d /tools/Xilinx/*/Vivado/settings64.sh /tools/Xilinx/Vivado/*/settings64.sh /opt/Xilinx/*/Vivado/settings64.sh \
      /opt/Xilinx/Vivado/*/settings64.sh /opt/xilinx/*/Vivado/settings64.sh /opt/Xilinx/Vivado/settings64.sh 2>/dev/null | tail -1)
[ -n "$S" ] || S=$(find / -xdev -maxdepth 6 -name settings64.sh -path '*Vivado*' 2>/dev/null | sort | tail -1)
dice "vivado_settings|${S:-NON_TROVATO}"
# ambiente della licenza (solo nomi e percorsi, niente contenuto dei file)
bash -lc 'env' 2>/dev/null | grep -E '^(XILINX[A-Z0-9_]*|LM_LICENSE_FILE|[A-Z0-9_]*LICENSE[A-Z0-9_]*)=' | sed 's/^/FNX|env|/' | tee -a $LOG >> $CON
for f in $(bash -lc 'echo $XILINXD_LICENSE_FILE' 2>/dev/null | tr ':' ' '); do dice "licenza_file|$f|$(ls -ld $f 2>&1 | tr -s ' ')"; done
systemctl list-units --all --no-pager 2>/dev/null | grep -i -E 'lic|xilinx|lmgr|flex' | sed 's/^/FNX|servizio|/' | tee -a $LOG >> $CON
corsa() { # $1 nome della corsa, $2 periodo in ns, $3 parametri "S=8 A=8 NCOP=4 LF=2"
  local top=$1 per=$2 gen=$3; local o=$D/$top
  dice "corsa_inizio|$top|$per|$gen|$(( ($(date +%s)-T0)/60 ))min"
  # exec: timeout ferma Vivado stesso e non solo bash; < /dev/null: Vivado non legge l'elenco delle corse del ciclo
  ( cd $D && timeout -k 2m 30m bash -lc "source '$S' >/dev/null 2>&1; exec vivado -mode batch -nojournal -log $o.vivado.log -source prova.tcl -tclargs involucro_corsia $o $per '$gen' involucro_corsia.v corsia.v" > $o.out 2>&1 < /dev/null )
  dice "corsa_uscita|$top|codice=$?|$(( ($(date +%s)-T0)/60 ))min"
  grep -h -E "Got license|valid license|license was not|Common 17-34[0-9]|Common 17-69|^FNX\|" $o.vivado.log $o.out 2>/dev/null | sort -u | head -60 | sed 's/^FNX|/FNX|v|/; t; s/^/FNX|log|/' | tee -a $LOG >> $CON
  grep -h -E "^(ERROR|CRITICAL WARNING)" $o.vivado.log 2>/dev/null | head -15 | sed 's/^/FNX|errore|/' | tee -a $LOG >> $CON
  # se Vivado non è uscito con 0, le ultime righe della sua uscita (per capire il perché senza il disco)
  [ "$(grep -c "corsa_uscita|$top|codice=0|" $LOG)" -gt 0 ] || tail -n 15 $o.out 2>/dev/null | cut -c1-200 | sed 's/^/FNX|uscita|/' | tee -a $LOG >> $CON
  # riga dei totali della tabella "Design Timing Summary": WNS TNS ... WHS THS ... WPWS TPWS ...
  awk '/Design Timing Summary/{f=1} f&&/^ *-?[0-9]+\.[0-9]+ +-?[0-9]/{print "FNX|totali_tempi|'$top'|WNS=" $1 "|WHS=" $5 "|WPWS=" $9; exit}' $o/tempi.rpt 2>/dev/null | tee -a $LOG >> $CON
  grep -E "^\| +(CLB LUTs|CLB Registers|LUT as Memory|Block RAM Tile|URAM)" $o/util_finale.rpt 2>/dev/null | tr -s ' ' | sed 's/^/FNX|util|'$top'|/' | tee -a $LOG >> $CON
  grep -E "^Min Period|RAMB" $o/impulso.rpt 2>/dev/null | head -4 | tr -s ' ' | sed 's/^/FNX|impulso|'$top'|/' | tee -a $LOG >> $CON
}
if [ -n "$S" ]; then
  # in ordine di importanza; una corsa parte solo se restano almeno 35 min prima del tetto
  while read -r nome per gen; do
    if [ $(( ($(date +%s)-T0)/60 )) -le $((TETTO_MIN-35)) ]; then corsa $nome $per "$gen"; else dice "salto|$nome|tempo"; fi
  done <<'C'
g8_n4_l2_p4.0 4.000 S=8 A=8 NCOP=4 LF=2
g8_n4_l4_p4.0 4.000 S=8 A=8 NCOP=4 LF=4
g4_n4_l2_p4.0 4.000 S=4 A=4 NCOP=4 LF=2
g8_n4_l2_p3.2 3.200 S=8 A=8 NCOP=4 LF=2
C
fi
dice "FINE|$(( ($(date +%s)-T0)/60 ))min"
# resta accesa fino al tetto (shutdown -h +100 e poweroff -f già programmati): raccogli.sh la termina prima
