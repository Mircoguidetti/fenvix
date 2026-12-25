#!/bin/bash
# G1-G2: tutte le prove da una cartella nuova. Scrive CARTELLA/risultato.txt ed esce con 1 se una prova non dà
# l'esito atteso (prova_nomi.py passa; prova_nomi.py --rotto passa solo se la versione rotta è presa su ogni chip
# con copie; prova_largo.sh, prova_largo_piu.sh, prova_segno.sh, prova_x.sh, prova_vecchio.sh, prova_casi.sh, prova_lettore.py e prova_pico.sh passano; fuzz_scope.py non trova righe diverse).
# Tempo: circa 28-47 minuti su 4 core (MISURATO il 22/12: 1932 s dopo il giro 3, 1876 s dopo il giro 5, 2073 s dopo il giro 6, 1988 s dopo il giro 7, 2209 s dopo il giro 8, 2019 s dopo il giro 9, 2461 s dopo il giro 10 con il confronto a ingressi a caso, 2335 s dopo il giro 11, 2100 s dopo il giro 12, 1738 s dopo il giro 13, 1696 s dopo il giro 14, 1708 s dopo il giro 15, 2093 s dopo il giro 16, 2791 s dopo il giro 17 con la macchina più carica, 2120 s dopo il giro 18, 2148 s dopo il giro 19, 2169 s dopo il giro 20, 2299 s dopo il giro 21, 2334 s dopo il giro 22).
# Dal 24/12 (prima del giro 31) le prove che non dipendono una dall'altra girano insieme, e prova_vecchio.sh fa girare 4
# casi alla volta: i tempi sopra sono della corsa in fila.
# Da lanciare in primo piano o con un limite di tempo di almeno un'ora: un limite di 30 minuti lo ferma in PicoRV32.
# Uso: bash rifai_g12.sh CARTELLA_NUOVA [PROVA...]   (with names, only those steps: github/run.sh runs one for each machine)
set -uo pipefail
QUI=$(cd "$(dirname "$0")" && pwd)
W=$1; shift
ONLY=" $* "; N=$(( $# > 0 ? $# : 17 ))
[ -e "$W" ] && { echo "$W esiste già: serve una cartella nuova"; exit 2; }
mkdir -p "$W"; W=$(cd "$W" && pwd)
source "${FNX_STRUMENTI:-/home/claude/strumenti}/ambiente.sh"
PY=${FNX_STRUMENTI:-/home/claude/strumenti}/venv/bin/python
R=$W/risultato.txt
e=0
passo() {   # passo NOME ESITO_ATTESO comando...
  local nome=$1 atteso=$2; shift 2
  [[ "$ONLY" == "  " || "$ONLY" == *" $nome "* ]] || return 0
  local t0; t0=$(date +%s)
  "$@" > "$W/$nome.log" 2>&1; local rc=$?
  local ok=no
  { [ "$atteso" = passa ] && [ $rc -eq 0 ]; } || { [ "$atteso" = fallisce ] && [ $rc -ne 0 ]; } && ok=si
  [ $ok = si ] || touch "$W/failed-$nome"
  echo "$nome: uscita $rc, atteso $atteso, come atteso: $ok, $(( $(date +%s) - t0 )) s" | tee -a "$R"
}
passo nomi passa "$PY" -I "$QUI/prova_nomi.py" "$W/nomi" --cicli 200 &
passo nomi-rotto passa "$PY" -I "$QUI/prova_nomi.py" "$W/nomi-rotto" --cicli 200 --rotto &
passo largo passa bash "$QUI/prova_largo.sh" "$W/largo" 5000 &
passo largo-piu passa bash "$QUI/prova_largo_piu.sh" "$W/largo-piu" 3000 &
wait
passo segno passa bash "$QUI/prova_segno.sh" "$W/segno" 5000 &
passo x passa bash "$QUI/prova_x.sh" "$W/x" 3000 &
passo pico passa bash "$QUI/prova_pico.sh" "$W/pico" &
wait
passo vecchio passa bash "$QUI/prova_vecchio.sh" "$W/vecchio" 3000
passo casi passa bash "$QUI/prova_casi.sh" "$W/casi"
passo lettore passa "$PY" -I "$QUI/prova_lettore.py"
passo cone passa "$PY" -I "$QUI/prova_cone.py" &
passo cone-rotto passa "$PY" -I "$QUI/prova_cone.py" --broken &
passo tristate passa "$PY" -I "$QUI/fuzz_tristate.py" --seeds 0:1999 &
passo tristate-no passa "$PY" -I "$QUI/fuzz_tristate.py" --no-z --seeds 0:999 &
passo comb-rotto passa bash "$QUI/prova_comb_rotto.sh" "$W/comb-rotto" &
wait
passo classi passa "$PY" -I "$QUI/prova_classi.py" --work "$W/classi"
passo scope passa python3 -I "$QUI/fuzz_scope.py" --genera "$QUI/genera.py" --work "$W/scope" --seeds 1:24 -j 4
compgen -G "$W/failed-*" > /dev/null && e=1
[ "$(grep -c 'come atteso: si' "$R")" -eq $N ] || e=1
show() { [ ! -f "$W/$2" ] || { echo "--- $1"; cat "$W/$2"; }; }
{
  show prova_nomi nomi/prova_nomi.txt
  show "prova_nomi --rotto" nomi-rotto/prova_nomi-rotto.txt
  for x in largo largo_piu segno x vecchio; do show prova_$x "${x/_/-}/prova_$x.txt"; done
  show prova_casi casi/prova_casi.txt
  show prova_lettore lettore.log
  for x in cone cone-rotto comb-rotto tristate tristate-no classi; do show "$x (G3)" $x.log; done
  show "fuzz_scope (seeds 1:24)" scope.log
  show prova_pico pico/prova_pico.txt
  echo "esito: $e"
} >> "$R"
exit $e
