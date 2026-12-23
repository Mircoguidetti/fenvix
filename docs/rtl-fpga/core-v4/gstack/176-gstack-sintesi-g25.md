# Sintesi di prova, giro 25: gstack `plan-eng-review` e `review` completa (23/12/2026)

**Esito: PULITO tutte e due** (`plan-eng-review` 0/0/1/1, `review` 0/0/1/3; in tutto 1 MEDIO e 4 BASSI). Una istanza di Claude nuova, solo su `git diff 627f5299 4e038253`. Questo file riassume il suo rapporto: voti e prove sono i suoi.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: il diff intero; `rapporti.tcl` vero con Vivado finto; 7 guasti messi apposta, 6 presi; 80 situazioni di raccolta; una corsa buona letta giusta.
- NON verificato: AWS, CloudShell e Vivado veri; prove intere; sezioni lunghe delle skill lette in parte.

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| M1 | circuito buono, rapporti fermati a metà e nessuna riga con i numeri: "si rilancia" | se il circuito c'è, senza la riga finale completa non si decide |
| B1 | `host=?` spiegato come prima | corretto |
| B2 | un errore in un rapporto che la regola non usa fa scartare numeri completi | quegli errori si dicono ma non si contano |
| B3 | console non letta vicino al tetto: "fra 10 minuti" | dopo l'ora limite, "subito" |
| B4 | nessuna prova sull'ultima ora già passata | aggiunta |
