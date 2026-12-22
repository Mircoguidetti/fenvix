#!/bin/bash
# Scrive risultato_fuzz_giro14.txt (piano C, dopo il giro 14 non pulito). Corse di fuzz_n5.py da 2000 casi con la
# grammatica del giro 13 (non cambiata): seme 1 (H1) e seme 2 (H2) con il convertitore del piano C; per il seme 1 il
# confronto è con esiti/seme1_giro13.jsonl.xz (H1V: stessi casi, convertitore del commit 87351feb, giro 13). Corse di
# fuzz_nomi.py da 1000 casi con le forme del giro 14 (quelle del giro 13 più `ifdef VERILATOR` nei due rami, macro su
# due righe e `line): N1 (seme 1, piano C), N1G (seme 1, convertitore del giro 14, commit d5f512aa), N1V (seme 1,
# converti.py del commit 87351feb con FNX_CONVERTI) e N2 (seme 2, piano C). Le corse col convertitore del giro 14
# sono quelle fatte prima della revisione; la corsa del seme 2 e la grande del giro 14 sono state fermate quando il
# giro è risultato non pulito.
# Le corse grandi del piano C (H1, H2) sono state rifatte dopo le correzioni della revisione del piano C (22/12; stessi esiti
# del piano C di prima, caso per caso); quelle mirate non hanno memorie né discesa o reset attivo basso e non cambiano.
# I risultati dei giri 8-13 restano in risultato_fuzz.txt e risultato_fuzz_giro9/10/11/12/13.txt.
# Uso: bash risultato_giro14.sh H1 H1V H2 N1 N1G N1V N2   (cartelle con esiti.jsonl; vanno bene i file xz di esiti/ decompressi)
set -eu
cd "$(dirname "$0")"
H1=$1; H1V=$2; H2=$3; N1=$4; N1G=$5; N1V=$6; N2=$7
conta() {
  python3 -I - "$@" <<'PY'
import collections, json, sys
c = collections.Counter(json.loads(l)["esito"] for f in sys.argv[1:] for l in open(f) if l.strip())
print(f"{sum(c.values())} casi: " + ", ".join(f"{k} {c[k]}" for k in
      ("accettato_DIVERSO", "accettato_uguale", "fermato", "errore")))
PY
}
{
echo 'Prova a caso N5 (fuzz_n5.py), 22/12/2026, piano C dopo il giro 14: grammatica di fuzz_n5.py del giro 13; fuzz_nomi.py con le forme del giro 13 (ifdef VERILATOR, macro su due righe, `line).'
echo "Verilator così com'è; confronto ciclo per ciclo nei modi v2 e v0, 200 tick attivi per modo, seme del banco 1."
echo "Comando: python3 -I fuzz_n5.py 2000 SEME 2 DIR e python3 -I fuzz_nomi.py 1000 SEME 2 DIR (corse del giro 14: 3 processi; FNX_CONVERTI=... per un altro converti.py)."
echo "Corse del piano C: seme 1 (n1, h1) con il converti2.py di prima della correzione del nome con il percorso dell istanza (solo fermate in più, nessuna fermata D2/D6 con un nome con /); seme 2 (n2, h2) dopo."
echo "Esiti salvati in esiti/ (xz). Questo file lo scrive risultato_giro14.sh."
echo
echo "== seme 1, convertitore del piano C (esiti/seme1_pianoC.jsonl.xz)"
conta "$H1/esiti.jsonl"
python3 -I analisi.py 1 "$H1/esiti.jsonl"
echo
echo "== seme 1, converti.py del commit 87351feb (giro 13), stessi casi (esiti/seme1_giro13.jsonl.xz, corsa del giro 13)"
conta "$H1V/esiti.jsonl"
python3 -I analisi.py 1 "$H1V/esiti.jsonl"
echo "-- confronta.py: A = 87351feb, B = piano C"
python3 -I confronta.py "$H1V/esiti.jsonl" "$H1/esiti.jsonl"
echo
echo "== seme 2, convertitore del piano C (esiti/seme2_pianoC.jsonl.xz)"
conta "$H2/esiti.jsonl"
python3 -I analisi.py 2 "$H2/esiti.jsonl"
echo
echo "== totale convertitore del piano C (semi 1 e 2)"
conta "$H1/esiti.jsonl" "$H2/esiti.jsonl"
echo
echo "== prova mirata sulla ricerca del nome (fuzz_nomi.py, 1000 casi per corsa; forme per esito)"
for x in "seme 1, convertitore del piano C (esiti/nomi_seme1_pianoC.jsonl.xz):$N1:1" \
         "seme 1, convertitore del giro 14, commit d5f512aa (esiti/nomi_seme1_giro14_d5f512aa.jsonl.xz):$N1G:1" \
         "seme 1, converti.py del commit 87351feb (esiti/nomi_seme1_giro14_87351feb.jsonl.xz):$N1V:1" \
         "seme 2, convertitore del piano C (esiti/nomi_seme2_pianoC.jsonl.xz):$N2:2"; do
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
echo "-- confronta.py: A = d5f512aa, B = piano C (seme 1)"
python3 -I confronta.py "$N1G/esiti.jsonl" "$N1/esiti.jsonl"
echo "-- confronta.py: A = 87351feb, B = piano C (seme 1)"
python3 -I confronta.py "$N1V/esiti.jsonl" "$N1/esiti.jsonl"
} > risultato_fuzz_giro14.txt
