# Sintesi di prova, giro 24: gstack `plan-eng-review` e `review` completa (23/12/2026)

**Esito: PULITO tutte e due** (`plan-eng-review` 0/0/1/1, `review` 0/0/1/4; in tutto 1 MEDIO e 4 BASSI). Una istanza di Claude nuova, solo su `git diff 090ad7c9 627f5299`. Questo file riassume il suo rapporto: voti e prove sono i suoi.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: il diff intero; 8 guasti messi apposta nei casi ridotti di `test_collect.py`, nessuno preso; sei situazioni a mano. Nessuna macchina sbagliata guardata o spenta.
- NON verificato: AWS, CloudShell e Vivado veri; le 720 situazioni intere; sezioni lunghe delle skill lette in parte.

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| M1 | "ALTRA CORSA" è a schermo ma non nel file da scaricare: con quello il programma decide | è anche nel file, con una prova |
| B1 | `test_collect.py` accetta sempre l'ora limite e non guarda il file | ora esatta al minuto e contenuto del file |
| B2 | l'elenco finto non è mai vuoto | situazione aggiunta: 756 in tutto |
| B3 | se `tetto.sh` non si scarica, finisce senza comando | ridà il comando |
| B4 | console non letta: "non ancora finita, fra 90 minuti" | dice che non lo sa e di rifarlo fra 10 minuti |
