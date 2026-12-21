#!/bin/bash
# Scrive risultato_fuzz_giro9.txt da tre corse di fuzz_n5.py da 2000 casi con la grammatica del giro 9 (anche
# sotto-moduli con nomi di registro uguali, tipi packed, variabili scritte solo con =, memorie): seme 1 con il
# convertitore di oggi (H1), seme 1 con il converti.py del commit 32209875 (H1V, FNX_CONVERTI; prima delle correzioni
# della rilettura del giro 8) e seme 2 con il convertitore di oggi (H2). I risultati del giro 8 restano in
# risultato_fuzz.txt (grammatica e generatore del commit 32209875).
# Uso: bash risultato_giro9.sh H1 H1V H2   (cartelle con esiti.jsonl; vanno bene i file xz di esiti/ decompressi)
# analisi.py rigenera il testo dei casi con fuzz_n5.py: per rifare questo file servono fuzz_n5.py e analisi.py del
# commit 01063dc8 (git archive 01063dc8 lab/rtl-fpga/n5-clock/fuzz), non quelli di oggi (grammatica diversa).
set -eu
cd "$(dirname "$0")"
H1=$1; H1V=$2; H2=$3
conta() {
  python3 -I - "$@" <<'PY'
import collections, json, sys
c = collections.Counter(json.loads(l)["esito"] for f in sys.argv[1:] for l in open(f) if l.strip())
print(f"{sum(c.values())} casi: " + ", ".join(f"{k} {c[k]}" for k in
      ("accettato_DIVERSO", "accettato_uguale", "fermato", "errore")))
PY
}
{
echo "Prova a caso N5 (fuzz_n5.py), 20/12/2026, grammatica del giro 9 (sotto-moduli, packed, variabili con =, memorie)."
echo "Verilator così com'è; confronto ciclo per ciclo nei modi v2 e v0, 200 tick attivi per modo, seme del banco 1."
echo "Comando: python3 -I fuzz_n5.py 2000 SEME 4 DIR (FNX_CONVERTI=... per un altro converti.py)."
echo "Esiti salvati in esiti/ (xz). Questo file lo scrive risultato_giro9.sh."
echo
echo "== seme 1, convertitore di oggi (esiti/seme1_giro9.jsonl.xz)"
conta "$H1/esiti.jsonl"
python3 -I analisi.py 1 "$H1/esiti.jsonl"
echo
echo "== seme 1, converti.py del commit 32209875 (prima delle correzioni della rilettura), stessi casi"
echo "   (esiti/seme1_giro9_32209875.jsonl.xz)"
conta "$H1V/esiti.jsonl"
python3 -I analisi.py 1 "$H1V/esiti.jsonl"
echo "-- confronta.py: A = 32209875, B = oggi"
python3 -I confronta.py "$H1V/esiti.jsonl" "$H1/esiti.jsonl"
echo
echo "== seme 2, convertitore di oggi (esiti/seme2_giro9.jsonl.xz)"
conta "$H2/esiti.jsonl"
python3 -I analisi.py 2 "$H2/esiti.jsonl"
echo
echo "== totale convertitore di oggi (semi 1 e 2)"
conta "$H1/esiti.jsonl" "$H2/esiti.jsonl"
} > risultato_fuzz_giro9.txt
