#!/bin/bash
# Scrive risultato_fuzz_giro13.txt da tre corse di fuzz_n5.py da 2000 casi con la grammatica del giro 13 (quella del
# giro 12 più identificatori con escape uguali al nome in un attributo, con `always_ff`, e dichiarazioni date da una
# macro, le forme della revisione del giro 12): seme 1 con il convertitore di oggi (H1), seme 1 con il converti.py
# del commit 1d63612f (H1V, FNX_CONVERTI; convertitore del giro 12) e seme 2 con il convertitore di oggi (H2); e da
# tre corse di fuzz_nomi.py da 1000 casi (prova mirata sulla ricerca del nome: N1, N1V, N2, stessi convertitori).
# (seme 2 di fuzz_nomi.py fatto in due parti: casi 0-399 con 1 processo e 400-999 con 2, stessa cartella.)
# Dal giro 14 fuzz_nomi.py ha forme in più e rigenera altri casi: per rifare questo file usare fuzz_nomi.py e
# fuzz_n5.py del commit 87351feb (git show 87351feb:lab/rtl-fpga/n5-clock/fuzz/fuzz_nomi.py).
# I risultati dei giri 8-12 restano in risultato_fuzz.txt e risultato_fuzz_giro9/10/11/12.txt.
# Uso: bash risultato_giro13.sh H1 H1V H2 N1 N1V N2   (cartelle con esiti.jsonl; vanno bene i file xz di esiti/ decompressi)
set -eu
cd "$(dirname "$0")"
H1=$1; H1V=$2; H2=$3; N1=$4; N1V=$5; N2=$6
conta() {
  python3 -I - "$@" <<'PY'
import collections, json, sys
c = collections.Counter(json.loads(l)["esito"] for f in sys.argv[1:] for l in open(f) if l.strip())
print(f"{sum(c.values())} casi: " + ", ".join(f"{k} {c[k]}" for k in
      ("accettato_DIVERSO", "accettato_uguale", "fermato", "errore")))
PY
}
{
echo "Prova a caso N5 (fuzz_n5.py), 21/12/2026, grammatica del giro 13 (giro 12 + identificatori con escape uguali al nome di un attributo, dichiarazioni date da una macro)."
echo "Verilator così com'è; confronto ciclo per ciclo nei modi v2 e v0, 200 tick attivi per modo, seme del banco 1."
echo "Comando: python3 -I fuzz_n5.py 2000 SEME 3 DIR e python3 -I fuzz_nomi.py 1000 SEME 3 DIR (FNX_CONVERTI=... per un altro converti.py)."
echo "Esiti salvati in esiti/ (xz). Questo file lo scrive risultato_giro13.sh."
echo
echo "== seme 1, convertitore di oggi (esiti/seme1_giro13.jsonl.xz)"
conta "$H1/esiti.jsonl"
python3 -I analisi.py 1 "$H1/esiti.jsonl"
echo
echo "== seme 1, converti.py del commit 1d63612f (giro 12, prima del ripiego), stessi casi"
echo "   (esiti/seme1_giro13_1d63612f.jsonl.xz)"
conta "$H1V/esiti.jsonl"
python3 -I analisi.py 1 "$H1V/esiti.jsonl"
echo "-- confronta.py: A = 1d63612f, B = oggi"
python3 -I confronta.py "$H1V/esiti.jsonl" "$H1/esiti.jsonl"
echo
echo "== seme 2, convertitore di oggi (esiti/seme2_giro13.jsonl.xz)"
conta "$H2/esiti.jsonl"
python3 -I analisi.py 2 "$H2/esiti.jsonl"
echo
echo "== totale convertitore di oggi (semi 1 e 2)"
conta "$H1/esiti.jsonl" "$H2/esiti.jsonl"
echo
echo "== prova mirata sulla ricerca del nome (fuzz_nomi.py, 1000 casi per corsa; forme per esito)"
for x in "seme 1, convertitore di oggi (esiti/nomi_seme1_giro13.jsonl.xz):$N1:1" \
         "seme 1, converti.py del commit 1d63612f (esiti/nomi_seme1_giro13_1d63612f.jsonl.xz):$N1V:1" \
         "seme 2, convertitore di oggi (esiti/nomi_seme2_giro13.jsonl.xz):$N2:2"; do
  IFS=: read -r nome dir seme <<< "$x"
  echo "-- $nome"
  conta "$dir/esiti.jsonl"
  python3 -I - "$seme" "$dir/esiti.jsonl" <<'PY'
import collections, json, random, sys
sys.path.insert(0, ".")
import fuzz_nomi
seme = int(sys.argv[1])
c = collections.Counter()
for riga in open(sys.argv[2]):
    if not riga.strip():
        continue
    d = json.loads(riga)
    testo, _ = fuzz_nomi.genera_nomi(random.Random(seme * 1000003 + d["caso"]))
    for forma in set(testo.split("\n")[0].split()[2:]):
        c[(forma, d["esito"])] += 1
esiti = ("accettato_DIVERSO", "accettato_uguale", "fermato", "errore")
print("forma | " + " | ".join(esiti))
for forma in fuzz_nomi.FORME:
    print(f"{forma} | " + " | ".join(str(c[(forma, e)]) for e in esiti))
PY
done
echo "-- confronta.py: A = 1d63612f, B = oggi (seme 1)"
python3 -I confronta.py "$N1V/esiti.jsonl" "$N1/esiti.jsonl"
} > risultato_fuzz_giro13.txt
