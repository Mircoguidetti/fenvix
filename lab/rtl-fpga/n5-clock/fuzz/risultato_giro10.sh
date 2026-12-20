#!/bin/bash
# Scrive risultato_fuzz_giro10.txt da tre corse di fuzz_n5.py da 2000 casi con la grammatica del giro 10 (quella del
# giro 9 più le forme della rilettura del giro 9: funzione void con argomento output, interface, always_ff, sei forme di
# memoria, memoria nel sotto-modulo): seme 1 con il convertitore di oggi (H1), seme 1 con il converti.py del commit
# 01063dc8 (H1V, FNX_CONVERTI; convertitore del giro 9, prima del cambio di metodo) e seme 2 con il convertitore di oggi
# (H2). I risultati dei giri 8 e 9 restano in risultato_fuzz.txt e risultato_fuzz_giro9.txt (grammatiche più piccole).
# H1PRE (facoltativo): seme 1 con il convertitore del giro 10 prima della correzione del conteggio dei registri per
# elemento nei sotto-moduli, che questa prova ha trovato (caso 875).
# Uso: bash risultato_giro10.sh H1 H1V H2 [H1PRE]   (cartelle con esiti.jsonl; vanno bene i file xz di esiti/ decompressi)
# analisi.py rigenera il testo dei casi con fuzz_n5.py: per rifare questo file servono fuzz_n5.py e analisi.py del
# commit 67a7938c (git archive 67a7938c lab/rtl-fpga/n5-clock/fuzz), non quelli di oggi (grammatica diversa).
set -eu
cd "$(dirname "$0")"
H1=$1; H1V=$2; H2=$3; H1PRE=${4:-}
conta() {
  python3 -I - "$@" <<'PY'
import collections, json, sys
c = collections.Counter(json.loads(l)["esito"] for f in sys.argv[1:] for l in open(f) if l.strip())
print(f"{sum(c.values())} casi: " + ", ".join(f"{k} {c[k]}" for k in
      ("accettato_DIVERSO", "accettato_uguale", "fermato", "errore")))
PY
}
{
echo "Prova a caso N5 (fuzz_n5.py), 20/12/2026, grammatica del giro 10 (giro 9 + funzione void con output, interface, always_ff, 6 forme di memoria)."
echo "Verilator così com'è; confronto ciclo per ciclo nei modi v2 e v0, 200 tick attivi per modo, seme del banco 1."
echo "Comando: python3 -I fuzz_n5.py 2000 SEME 4 DIR (FNX_CONVERTI=... per un altro converti.py)."
echo "Esiti salvati in esiti/ (xz). Questo file lo scrive risultato_giro10.sh."
echo
echo "== seme 1, convertitore di oggi (esiti/seme1_giro10.jsonl.xz)"
conta "$H1/esiti.jsonl"
python3 -I analisi.py 1 "$H1/esiti.jsonl"
echo
echo "== seme 1, converti.py del commit 01063dc8 (giro 9, prima del cambio di metodo), stessi casi"
echo "   (esiti/seme1_giro10_01063dc8.jsonl.xz)"
conta "$H1V/esiti.jsonl"
python3 -I analisi.py 1 "$H1V/esiti.jsonl"
echo "-- confronta.py: A = 01063dc8, B = oggi"
python3 -I confronta.py "$H1V/esiti.jsonl" "$H1/esiti.jsonl"
echo
echo "== seme 2, convertitore di oggi (esiti/seme2_giro10.jsonl.xz)"
conta "$H2/esiti.jsonl"
python3 -I analisi.py 2 "$H2/esiti.jsonl"
echo
echo "== totale convertitore di oggi (semi 1 e 2)"
conta "$H1/esiti.jsonl" "$H2/esiti.jsonl"
if [ -n "$H1PRE" ]; then
  echo
  echo "== seme 1, convertitore del giro 10 prima della correzione dei sotto-moduli (esiti/seme1_giro10_prima_della_correzione.jsonl.xz)"
  conta "$H1PRE/esiti.jsonl"
  echo "-- confronta.py: A = prima della correzione, B = oggi"
  python3 -I confronta.py "$H1PRE/esiti.jsonl" "$H1/esiti.jsonl"
  python3 -I - "$H1PRE/esiti.jsonl" "$H1/esiti.jsonl" <<'PY2'
import json, sys
a = {json.loads(l)["caso"]: json.loads(l) for l in open(sys.argv[1]) if l.strip()}
b = {json.loads(l)["caso"]: json.loads(l) for l in open(sys.argv[2]) if l.strip()}
cambiati = sorted(k for k in b if a[k]["esito"] != b[k]["esito"])
print(f"casi con esito cambiato: {len(cambiati)}")
for k in cambiati:
    print(f"  caso {k}: {a[k]['esito']} -> {b[k]['esito']}; prima: {a[k]['msg'][:160]}")
PY2
fi
} > risultato_fuzz_giro10.txt
