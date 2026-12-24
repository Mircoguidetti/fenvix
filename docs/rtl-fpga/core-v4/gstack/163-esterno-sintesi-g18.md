# Sintesi di prova, giro 18: revisore esterno (23/12/2026)

**Esito: PULITO** (0 CRITICI, 0 ALTI), 1 MEDIO, 3 BASSI. Istanza di Claude nuova, solo file e domanda, su `896aa66f`. Questo file riassume il suo rapporto: voti e prove sono i suoi.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: `--prova` e `prova_rapporti.py`; corsa buona, CRLF, tempo scaduto, rapporti interrotti; conteggi contro D4 §5.
- NON verificato: Vivado e AWS veri, `test_macchina.sh`, `test_aws_finto.sh`.

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| M1 | riga della regola spezzata incollando, o instradamento non letto: "si rilancia" anche con numeri buoni | il programma si ferma: "non si decide niente" |
| B1 | due corse nello stesso file | si ferma |
| B2 | corsa ancora accesa: avvisa, ma dice anche "si rilancia" | si ferma |
| B3 | testo al contrario sulla riga finale | corretto |
