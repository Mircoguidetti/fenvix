#!/bin/bash
# Misura del "ricalcolo", versione 2 (12 dicembre 2026): language server scaldato alla riaccensione, watcher riacceso senza rifare tutti i test: 3 prove per tipo, alternate.
#   r2_base = nessun prodotto
#   r2_sq   = solo compressione durante le attese
#   r2_rc   = ricalcolo: language server e test watcher spenti durante le attese e riaccesi quando il modello
#            annuncia un tool che li usa; il resto compresso come in r_sq
# Tutti con l'agente che annuncia il tool 1,5 s prima della fine dell'attesa (SOON_LEAD_MS) e risveglio anticipato.
# Stessi parametri dell'esperimento 0: 20 turni, attese 5-20 s, seme 7.
H=$(cd "$(dirname "$0")" && pwd); LAB=$(dirname "$H")
mkdir -p "$LAB/runs"   # run.sh writes here; the saved results were then copied to risultati_*/
zram_ok() { D=$(cat "$LAB/zram.dev"); swapon --show | grep -q "zram$D"; }
for i in 1 2 3; do
  for m in r2_base r2_sq r2_rc; do
    zram_ok || { echo "$(date +%s) zram mancante: fermo"; exit 1; }
    case $m in
      r2_base) E="" ;;
      r2_sq)   E="MODE=squeeze SOON_WAKE=1" ;;
      r2_rc)   E="MODE=squeeze SOON_WAKE=1 RECOMPUTE=1 WATCH_STANDALONE=1" ;;
    esac
    env $E "$H/run.sh" $m$i 20 5 20 > "$LAB/runs/$m$i.done" 2>&1
    echo "$(date +%s) finita $m$i uptime_s=$(cut -d. -f1 /proc/uptime)"
  done
done
