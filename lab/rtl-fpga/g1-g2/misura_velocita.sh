#!/bin/bash
# G1: tempo per ciclo del guscio generato contro il guscio a mano di G0, stesso banco (g0-u0/uvm-pico/tb_base.sv) e
# stesso firmware (621.533 cicli). Il guscio a mano si costruisce con gli script di G0 usati così come sono
# (g0-u0/guscio/prepara_pico.py e g0-u0/costruisci.sh, variante gus-base) in LAVORO/g0; il guscio generato è quello di
# prova_pico.sh (LAVORO_PICO/obj-gus-base). Corse alternate (a, b, b, a, ...: ordine bilanciato), tempo di orologio di
# tutto il programma come g0-u0/misura.sh. Niente altro deve girare sulla macchina (lo controlla chi lancia).
# Scrive LAVORO/velocita.csv e LAVORO/velocita.txt.
# Uso: bash misura_velocita.sh LAVORO LAVORO_PICO RIPETIZIONI
set -uo pipefail
QUI=$(cd "$(dirname "$0")" && pwd)
G0=$QUI/../g0-u0
mkdir -p "$1"; LAV=$(cd "$1" && pwd); PICO=$(cd "$2" && pwd); R=$3
source "${FNX_STRUMENTI:-/home/claude/strumenti}/ambiente.sh"
PY=${FNX_STRUMENTI:-/home/claude/strumenti}/venv/bin/python
if [ ! -x "$LAV/g0/obj-gus-base/Vtb" ]; then
  "$PY" -I "$G0/guscio/prepara_pico.py" "$LAV/g0" > "$LAV/prepara_g0.log" 2>&1 || { echo "prepara_pico fallito"; exit 1; }
  bash "$G0/costruisci.sh" "$LAV/g0" gus-base > "$LAV/costruisci_g0.log" 2>&1 || { echo "costruisci gus-base fallito"; exit 1; }
fi
cmp -s "$LAV/g0/firmware.hex" "$PICO/firmware.hex" || { echo "firmware diversi fra G0 e prova_pico"; exit 1; }
echo "variante,ripetizione,secondi,us_per_ciclo,esito" > "$LAV/velocita.csv"
corri() {   # corri VARIANTE RIPETIZIONE
  local cmd
  if [ "$1" = mano ]; then cmd=("$LAV/g0/obj-gus-base/Vtb" "+FIRMWARE=$LAV/g0/firmware.hex" "+FNXM=$LAV/g0/pico.fnxm")
  else cmd=("$PICO/obj-gus-base/Vtb" "+FIRMWARE=$PICO/firmware.hex"); fi
  local t0 t1
  t0=$(date +%s.%N); "${cmd[@]}" > "$LAV/corsa-$1-$2.log" 2>&1; local rc=$?; t1=$(date +%s.%N)
  local esito=ERRORE
  [ $rc -eq 0 ] && grep -q "G0 base: OK" "$LAV/corsa-$1-$2.log" && esito=OK
  local s; s=$(echo "$t1 - $t0" | bc)
  printf '%s,%s,%.3f,%.3f,%s\n' "$1" "$2" "$s" "$(echo "$s * 1000000 / 621533" | bc -l)" "$esito" >> "$LAV/velocita.csv"
}
for r in $(seq 1 "$R"); do
  if [ $((r % 2)) -eq 1 ]; then corri mano "$r"; corri generato "$r"; else corri generato "$r"; corri mano "$r"; fi
done
awk -F, 'NR > 1 { n[$1]++; s[$1] += $4; if (!($1 in mi) || $4 < mi[$1]) mi[$1] = $4; if ($4 > ma[$1]) ma[$1] = $4;
                  if ($5 != "OK") ko[$1]++ }
         END { for (v in n) printf "%s: %d corse, media %.3f us/ciclo, min %.3f, max %.3f, corse non OK %d\n",
                                  v, n[v], s[v] / n[v], mi[v], ma[v], ko[v] + 0 }' "$LAV/velocita.csv" | sort | tee "$LAV/velocita.txt"
