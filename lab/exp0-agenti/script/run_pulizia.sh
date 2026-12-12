#!/bin/bash
# Misura della "pulizia" (12 dicembre 2026): 3 prove per tipo, alternate.
#   n_sq  = solo compressione (hook caricato ma mai usato)
#   n_clf = pulizia completa (full GC) dei programmi Node che hanno lavorato, poi compressione
#   n_clm = pulizia leggera (solo oggetti giovani), poi compressione
# Stessi parametri dell'esperimento 0: 20 turni, attese 5-20 s, seme 7.
H=$(cd "$(dirname "$0")" && pwd); LAB=$(dirname "$H")
mkdir -p "$LAB/runs"   # run.sh writes here; the saved results were then copied to risultati_*/
for i in 1 2 3; do
  for m in n_sq n_clf n_clm; do
    case $m in
      n_sq)  C=0; T=full ;;
      n_clf) C=1; T=full ;;
      n_clm) C=1; T=minor ;;
    esac
    mkdir -p "$LAB/runs/$m$i"
    GC_HOOK_LOG="$LAB/runs/$m$i/gchook.log" GC_HOOK_TYPE=$T CLEAN=$C CLEAN_MIN_TICKS=30 CLEANHOOK=1 MODE=squeeze \
      "$H/run.sh" $m$i 20 5 20 > "$LAB/runs/$m$i.done" 2>&1
    echo "$(date +%s) finita $m$i"
  done
done
