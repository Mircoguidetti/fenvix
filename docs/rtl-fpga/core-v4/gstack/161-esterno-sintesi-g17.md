# Sintesi di prova, giro 17: revisore esterno (23/12/2026)

**Esito: PULITO** (0 CRITICI, 0 ALTI), 3 MEDI, 2 BASSI. Istanza di Claude nuova, solo file e domanda, su `f355fa1f`. Questo file riassume il suo rapporto: voti e prove sono i suoi.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: `--prova`, 10 comandi a mano, tabella e ordine uguali nei tre testi, `post_route` che non si apre con Vivado finto.
- NON verificato: Vivado e AWS veri, prove lunghe.

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| M1, M2, M3 | riga dei 20.000 arrivi, instradamento non letto e `post_route` che non si apre: il testo e `LEGGIMI.md` non davano lo stesso passo | come M1 di 160 |
| B1 | senza `rifatte` il programma usa 0 in silenzio | stampa il conto usato |
| B2 | "manca la classe": né numeri né riga mancante | è SENZA NUMERI, provato |
