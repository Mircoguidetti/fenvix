# Confronto D4, giro 24: gstack `review` completa, `--all-specialists` (23/12/2026)

**Esito: PULITO.** 0 CRITICI, 0 ALTI, 0 MEDI, 3 BASSI. Istanza di Claude separata, specialisti fatti uno per uno, su `dccc06f1`. Questo file riassume il suo rapporto: voti e prove sono i suoi.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: 7 guasti messi apposta, tutti presi; `dati.txt`; RTL con 99 core; `xrcv.py prova` 120 su 120; contratto 4.1 letto tutto: regole non cambiate.
- NON verificato: 48 compilazioni, 2 e 3 copie sull'RTL, giorni, prezzi.

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| B1 | awk e python diversi agli estremi (50 MHz, VCPL 20.000, distanza 200): la ricerca dell'awk si ferma a 1.000 µs | 5.000 µs, e il caso è in `prova_casi.sh` |
| B2 | sopra 256 posti il programma si ferma con un errore che non si capisce | messaggio chiaro |
| B3 | come `98` M1 | come `98` M1 |
