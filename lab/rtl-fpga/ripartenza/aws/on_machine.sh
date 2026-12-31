#!/bin/bash
# Runs on the m7i.4xlarge (root), started by the user data of run.sh, which has already set the two brakes at CAP_MIN and checked this file.
# base.tcl once (fixed part + original piece), then rifai.tcl three times: the changed piece alone, from zero, with the clock running.
# Prints FNX|... lines on the console, which run.sh reads. At the end it stays on for HOLD_MIN (never past the cap): run.sh terminates it before.
D=${FNX_DIR:-/root/fnx}; mkdir -p "$D"; cd "$D" || exit 1
exec >> "$D/on_machine.log" 2>&1
set -u
export HOME=${HOME:-/root}                                                    # cloud-init does not set it; Vivado wants it
T0=${FNX_T0:-$(date +%s)}; LOG=$D/lines.log; : > "$LOG"; HOLD_MIN=120
CON=${FNX_CON:-/dev/ttyS0}; [ -w "$CON" ] || CON=/dev/console
MIN_S=${FNX_MIN_S:-60}

say() { echo "FNX|$*" | tr -d '\r' | cut -c1-300 | tee -a "$LOG" >> "$CON"; }
minutes() { echo $((($(date +%s) - T0) / 60)); }
end() {
  [ $(($(date +%s) + HOLD_MIN * 60)) -ge $((T0 + CAP_MIN * 60)) ] || shutdown -h +"$HOLD_MIN" "ripartenza: done"   # never later than the cap
  say "END|$(minutes)min|$1|rows=$(($(grep -c '^FNX|' "$LOG") + 1))|errors=$(grep -c '^FNX|ERRORE' "$LOG")"
  exit 0
}
copy() { head -n "$2" | tr -s ' \t' ' ' | while IFS= read -r l; do say "$1|$l"; done; }           # copy <label> <most lines>, from stdin
vivado_run() { # vivado_run <minutes> <label> <script> [args]: its FNX lines go out while it works; RC, SEC
  local m=$1 n=$2 s0 p; shift 2
  s0=$(date +%s); : > "$n.out"
  timeout -k 30 "$(awk -v m="$m" -v s="$MIN_S" 'BEGIN{print m * s}')" bash -lc 'source "$0" >/dev/null 2>&1; exec vivado -mode batch -nojournal -log "$1.vivado.log" -source "$2" ${3:+-tclargs "${@:3}"}' "$S" "$n" "$@" > "$n.out" 2>&1 &
  p=$!
  tail -n +1 -s 1 --pid=$p -f "$n.out" | grep -a --line-buffered '^FNX|' | while IFS= read -r l; do say "${l#FNX|}"; done
  wait $p; RC=$?; SEC=$(($(date +%s) - s0))
  say "uscita|$n|codice=$RC$([ $RC != 124 ] && [ $RC != 137 ] || echo ' (tempo massimo finito)')|secondi=$SEC|minuto $(minutes)"
  grep -ahE '^ERROR' "$n.out" | tail -n 8 | copy "errore|$n" 8
  grep -ahE '^CRITICAL WARNING' "$n.out" | cut -c1-200 | sort -u | copy "avviso|$n" 4
  [ $RC = 0 ] || tail -n 12 "$n.out" | grep -av '^FNX|' | cut -c1-200 | copy "coda|$n" 12
}
slack() { awk '/Design Timing Summary/{f=1} f&&/^ *-?[0-9]+\.[0-9]+ +-?[0-9]/{print $1; exit}' "$1" 2>/dev/null; }

say "START|$(date -u +%FT%TZ)|$(curl -sf -m 2 http://169.254.169.254/latest/meta-data/instance-type 2>/dev/null || echo '?')|commit=${FNX_SHA:0:12}|$(nproc) cpu|$(awk '/^MemTotal/{print int($2/1048576)}' /proc/meminfo) GB"
IFS=';' read -ra PRINTS <<<"${FNX_PRINTS:-}"; K=0
for c in "${PRINTS[@]}"; do
  read -r h f <<<"$c"; [ -n "${f:-}" ] || continue
  o=$(basename "$f"); curl -fsSL --retry 3 -m 90 "https://raw.githubusercontent.com/Mircoguidetti/fenvix/$FNX_SHA/$f" -o "$o"
  [ "$(sha256sum "$o" 2>/dev/null | cut -c1-64)" = "$h" ] || { say "ERRORE|file $f mancante o diverso dal commit"; end file; }
  K=$((K + 1))
done
[ $K -gt 0 ] || { say "ERRORE|nessun file da scaricare"; end file; }
. ./limits.sh
S=${FNX_SETTINGS:-$(ls -d /opt/Xilinx/*/Vivado/settings64.sh /opt/Xilinx/Vivado/*/settings64.sh /tools/Xilinx/*/Vivado/settings64.sh 2>/dev/null | tail -1)}
[ -n "$S" ] || { say "ERRORE|Vivado non trovato"; end vivado; }
say "pronto|$K file|$S"

vivado_run "$BASE_MIN" base base.tcl
[ $RC = 0 ] && [ -s guscio.dcp ] || { say "ERRORE|preparazione non riuscita: i rifacimenti non partono"; end base; }
grep -E '^\| +(CLB LUTs|CLB Registers|LUT as Logic) ' uso.txt | copy uso 4
say "ritardo|base|margine su 100 ns=$(slack base.tempi.txt)"

for r in "b_fretta 1" "b_normale 0" "b_fretta2 1"; do
  read -r n q <<<"$r"
  rm -f "$n.bit"
  vivado_run "$REDO_MIN" "$n" rifai.tcl pezzo_b.v "$n" "$q"
  [ $RC = 0 ] || say "ERRORE|$n non riuscito"
  [ -r "$n.route.txt" ] && grep '# of' "$n.route.txt" | copy "fili|$n" 10
  w=$(slack "$n.tempi.txt")
  [ -z "$w" ] || say "ritardo|$n|margine su 100 ns=$w|percorso piu' lento circa $(awk -v w="$w" 'BEGIN{print 100-w}') ns"
  g=no; bad="non vale"; grep -q "^FNX|collegato|$n|1$" "$LOG" && bad="fili collegati, manca il file per la scheda: vale il TEMPO fino a controlli"
  grep -q "^FNX|collegato|$n|1$" "$LOG" && [ -s "$n.bit" ] && [ $RC = 0 ] && g=si
  say "RISULTATO|$n|completo=$g|secondi=$SEC|$([ $g = si ] && { [ $SEC -le 900 ] && echo 'SOTTO 15 MINUTI' || echo 'SOPRA 15 MINUTI'; } || echo "$bad")|file per la scheda: $(stat -c %s "$n.bit" 2>/dev/null || echo 0) byte"
done
end done
