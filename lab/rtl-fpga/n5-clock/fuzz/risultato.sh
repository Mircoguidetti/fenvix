#!/bin/bash
# Scrive risultato_fuzz.txt da quattro corse di fuzz_n5.py da 2000 casi: seme 1 con il convertitore di oggi (H1),
# seme 1 con il converti.py del commit 28663af3 (H1V, FNX_CONVERTI), seme 2 con il convertitore di oggi (H2) e seme 2
# con il converti.py del commit 3abcbe62 (H2I, stop solo con reset asincrono).
# Uso: bash risultato.sh H1 H1V H2 H2I   (cartelle con esiti.jsonl; vanno bene i file xz di esiti/ decompressi)
# analisi.py rigenera il testo dei casi con fuzz_n5.py: per rifare questo file servono fuzz_n5.py e analisi.py del
# commit 32209875 (git archive 32209875 lab/rtl-fpga/n5-clock/fuzz), non quelli di oggi (grammatica diversa).
set -eu
cd "$(dirname "$0")"
H1=$1; H1V=$2; H2=$3; H2I=$4
conta() {
  python3 -I - "$@" <<'PY'
import collections, json, sys
c = collections.Counter(json.loads(l)["esito"] for f in sys.argv[1:] for l in open(f) if l.strip())
print(f"{sum(c.values())} casi: " + ", ".join(f"{k} {c[k]}" for k in
      ("accettato_DIVERSO", "accettato_uguale", "fermato", "errore")))
PY
}
{
echo "Prova a caso N5 (fuzz_n5.py), 19/12/2026, grammatica dopo il giro 8 (anche registri senza valore iniziale che"
echo "tengono se stessi). Verilator così com'è; confronto ciclo per ciclo nei modi v2 e v0, 200 tick attivi per modo,"
echo "seme del banco 1. Comando: python3 -I fuzz_n5.py 2000 SEME 4 DIR (FNX_CONVERTI=... per un altro converti.py)."
echo "Esiti salvati in esiti/ (xz). Questo file lo scrive risultato.sh."
echo
echo "== seme 1, convertitore di oggi (esiti/seme1_oggi.jsonl.xz)"
conta "$H1/esiti.jsonl"
python3 -I analisi.py 1 "$H1/esiti.jsonl"
echo
echo "== seme 1, converti.py del commit 28663af3 (prima dello stop sul registro senza valore iniziale), stessi casi"
echo "   (esiti/seme1_giro8_prima.jsonl.xz; il caso DIVERSO è esiti/seme1_giro8_prima_caso_1196.v)"
conta "$H1V/esiti.jsonl"
python3 -I analisi.py 1 "$H1V/esiti.jsonl"
echo "-- confronta.py: A = 28663af3, B = oggi"
python3 -I confronta.py "$H1V/esiti.jsonl" "$H1/esiti.jsonl"
echo
echo "== seme 2, convertitore di oggi (esiti/seme2_oggi.jsonl.xz)"
conta "$H2/esiti.jsonl"
python3 -I analisi.py 2 "$H2/esiti.jsonl"
echo
echo "== seme 2, converti.py del commit 3abcbe62 (stop solo con reset asincrono), stessi casi"
echo "   (esiti/seme2_3abcbe62.jsonl.xz; il caso DIVERSO è esiti/seme2_3abcbe62_caso_1732.v)"
conta "$H2I/esiti.jsonl"
echo "-- confronta.py: A = 3abcbe62, B = oggi"
python3 -I confronta.py "$H2I/esiti.jsonl" "$H2/esiti.jsonl"
echo
echo "== totale convertitore di oggi (semi 1 e 2)"
conta "$H1/esiti.jsonl" "$H2/esiti.jsonl"
} > risultato_fuzz.txt
