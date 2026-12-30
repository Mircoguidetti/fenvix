#!/bin/bash
# Una parte della corsa sulle raccolte, su una macchina GitHub Actions (PIANO.md sezioni 5.4 e 6).
# Uso: bash corri.sh PARTE PARTI    Cosa correre: github/corsa.txt, righe "elenco modo", "a-caso modo QUANTI SEME" o "casi modo GRUPPO".
set -euo pipefail
QUI=$(cd "$(dirname "$0")" && pwd); RADICE=$(cd "$QUI/.." && pwd); RTL=$(cd "$RADICE/.." && pwd)
export DEST=${DEST:-$HOME/strumenti} RACC_LAVORO=${RACC_LAVORO:-$HOME/lavoro}
mkdir -p "$RACC_LAVORO"
grep -m1 'model name' /proc/cpuinfo; nproc; free -g | sed -n 2p; g++ --version | head -1; python3 --version
t0=$(date +%s)
bash "$RTL/installa.sh" > "$RACC_LAVORO/installa.log" 2>&1 || tail -3 "$RACC_LAVORO/installa.log"
source "$DEST/ambiente.sh"
verilator --version | grep -F "5.054"            # se manca si ferma qui
circt-verilog --version | grep -F "1.165.0"
bash "$RADICE/front/solver_install.sh"              # without it the judge would try less: the run stops here
echo "TEMPO strumenti $(( $(date +%s) - t0 )) s"
icarus() {   # Icarus 12, only unpacked: nothing is installed
  export ICARUS="$RACC_LAVORO/icarus"
  [[ -d "$ICARUS/usr" ]] || (mkdir -p "$RACC_LAVORO" && cd "$RACC_LAVORO" && apt-get download iverilog && dpkg-deb -x iverilog_12*.deb "$ICARUS")
}

esito=0
while read -r elenco modo quanti seme; do
  [[ -z "$elenco" || "$elenco" == \#* ]] && continue
  if [[ "$elenco" == a-caso ]]; then
    python3 -I "$RADICE/casi/a-caso/corri.py" "$modo" "$quanti" "$seme" "$1/$2" 4 || esito=1; continue
  fi
  # the new translator (front/): "known", "fuzz COUNT SEED [GENERATOR]", "public LIST", "sample PLACES FROM-TO SEED", "regress", "mutants COUNT SEED", "graph COUNT SEED" and "bounds COUNT SEED" (COUNT for each part), "other known", "other COUNT SEED GENERATOR" (COUNT for each part), "variants", "typed KIND SEED COUNT" (COUNT for each part), "standard KIND SEED FILES" (FILES of 100 circuits for each part and kind), "scale", "past COUNT SEED" (COUNT in all, as for fuzz);
  # "plain off", "plain on" (the usual one) or "plain all": the lines after it are not, or are, also compared with a model that has no public variables (check.PLAIN), and with one made with -O0 too (check.WITHOUT)
  if [[ "$elenco" == plain ]]; then if [[ "$modo" == on ]]; then unset FRONT_PLAIN; elif [[ "$modo" == all ]]; then export FRONT_PLAIN=all; else export FRONT_PLAIN=0; fi; continue; fi
  if [[ "$elenco" == wide ]]; then if [[ "$modo" == off ]]; then unset FRONT_WIDE; else export FRONT_WIDE="$modo"; fi; continue; fi   # "wide 4": the lines after it keep the pieces of each vector from 4 bits up apart until somebody reads it (execute.WIDE); "wide off"
  if [[ "$elenco" == known ]]; then icarus || unset ICARUS; python3 -I "$RADICE/front/known.py" "$1/$2" 4 || esito=1; continue; fi
  if [[ "$elenco" == fuzz ]]; then icarus || unset ICARUS; python3 -I "$RADICE/front/fuzz.py" "$modo" "$quanti" "$1/$2" 4 $seme || esito=1; continue; fi
  if [[ "$elenco" == lanes ]]; then python3 -I "$RADICE/front/test_lanes.py" "$modo" "$(( quanti + $1 * modo ))" "${seme:-lanes}" || esito=1; continue; fi
  if [[ "$elenco" == bounds ]]; then python3 -I "$RADICE/front/test_bounds.py" "$modo" "$(( quanti + $1 * modo ))" || esito=1; continue; fi
  if [[ "$elenco" == graph ]]; then python3 -I "$RADICE/front/test_graph.py" "$modo" "$(( quanti + $1 * modo ))" || esito=1; continue; fi
  if [[ "$elenco" == rules ]]; then python3 -I "$RADICE/front/test_proof.py" "$modo" "$(( quanti + $1 * 1000000 ))" || esito=1; continue; fi   # "rules SECONDS SEED": how the proof writes the two sides
  if [[ "$elenco" == log || "$elenco" == values ]]; then python3 -I "$RADICE/front/test_$elenco.py" "$modo" "$(( quanti + $1 * 1000000 ))" || esito=1; continue; fi   # "log SECONDS SEED" and "values SECONDS SEED": what a process has written so far, against plain lists and numbers
  if [[ "$elenco" == regress ]]; then python3 -I "$RADICE/front/regress.py" "$1/$2" 4 || esito=1; continue; fi
  if [[ "$elenco" == past ]]; then python3 -I "$RADICE/front/past_end.py" "$modo" "$quanti" "$1/$2" 4 || esito=1; continue; fi
  if [[ "$elenco" == blind || "$elenco" == starts ]]; then python3 -I "$RADICE/front/$elenco.py" "$1/$2" 4 || esito=1; continue; fi
  if [[ "$elenco" == scale && "$modo" == grid ]]; then set -- "$1" "$2" $seme; python3 -I "$RADICE/front/scale.py" grid "$(( quanti + $1 * $3 ))" "$3" "$4" 2 || esito=1; continue; fi   # "scale grid FIRST COUNT SIDE" (COUNT for each part): grids written in many ways, at three sizes
  if [[ "$elenco" == scale ]]; then python3 -I "$RADICE/front/scale.py" "$1/$2" 2 || esito=1; continue; fi
  if [[ "$elenco" == unseen ]]; then python3 -I "$RADICE/front/unseen.py" "$modo" "$quanti" "$1/$2" 4 || esito=1; continue; fi   # "unseen COUNT SEED"
  if [[ "$elenco" == misread ]]; then python3 -I "$RADICE/front/misread.py" "$modo" "$quanti" $seme "$1/$2" 4 || esito=1; continue; fi   # "misread COUNT SEED" or "misread memory COUNT SEED"
  if [[ "$elenco" == mutants ]]; then python3 -I "$RADICE/front/mutants.py" "$modo" "$quanti" "$1/$2" 4 || esito=1; continue; fi
  if [[ "$elenco" == variants ]]; then python3 -I "$RADICE/front/variants.py" "$1/$2" 4 ${modo:+"$modo" "$quanti" "$seme"} || esito=1; continue; fi   # "variants" or "variants memory COUNT SEED"
  if [[ "$elenco" == standard ]]; then python3 -I "$RADICE/front/standard_check.py" "$modo" "$(( quanti + $1 * seme ))" "$(( quanti + $1 * seme + seme - 1 ))" || esito=1; continue; fi
  if [[ "$elenco" == table ]]; then python3 -I "$RADICE/front/table.py" "$1/$2" 4 $([[ "$modo" == copies ]] && echo -copies) || esito=1; continue; fi   # "table copies": the lines with a number, in two copies of a module
  if [[ "$elenco" == value ]]; then [[ "$modo" == constants ]] && export EXTRA=1 || unset EXTRA; J=4 python3 -I "$RADICE/front/by_value/$modo.py" "$(( quanti + $1 * seme ))" "$(( quanti + $1 * seme + seme ))" || esito=1; continue; fi
  if [[ "$elenco" == typed ]]; then python3 -I "$RADICE/front/typed_check.py" "$modo" "$(( quanti + $1 * seme ))" "$(( quanti + $1 * seme + seme - 1 ))" || esito=1; continue; fi
  if [[ "$elenco" == other ]]; then   # "other known" or "other COUNT SEED GENERATOR" (COUNT for each part): against Icarus 12, that is only unpacked, not installed
    icarus || { esito=1; continue; }
    if [[ "$modo" == known ]]; then python3 -I "$RADICE/front/other_simulator.py" known "$1/$2" 4 || esito=1
    else python3 -I "$RADICE/front/other_simulator.py" fuzz "$seme" "$(( quanti + $1 * modo ))" "$(( quanti + $1 * modo + modo ))" 4 || esito=1; fi
    continue
  fi
  if [[ "$elenco" == sample ]]; then python3 -I "$RADICE/front/sample.py" "$modo" "$quanti" "$seme" "$RACC_LAVORO/raccolte" "$1/$2" 4 || esito=1; continue; fi
  if [[ "$elenco" == public ]]; then
    python3 -I "$RADICE/raccolte/scarica.py" "$QUI/$modo" "$RACC_LAVORO/raccolte"
    python3 -I "$RADICE/front/public.py" "$QUI/$modo" "$RACC_LAVORO/raccolte" "$1/$2" 4 || esito=1; continue
  fi
  if [[ "$elenco" == casi ]]; then
    python3 -I "$RADICE/casi/rifai.py" "$modo" "$quanti" "$1/$2" 4 || esito=1; continue
  fi
  t0=$(date +%s)
  python3 -I "$RADICE/raccolte/scarica.py" "$QUI/$elenco" "$RACC_LAVORO/raccolte"
  echo "TEMPO raccolte $(( $(date +%s) - t0 )) s"
  python3 -I "$RADICE/raccolte/elenco.py" "$QUI/$elenco" "$RACC_LAVORO/raccolte" "$modo" "$1/$2" 4 || esito=1
done < "$QUI/corsa.txt"
exit $esito
