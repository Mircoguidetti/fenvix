# Revisione del codice, giro 1, skill gstack `review`

Codice letto: commit d5fa05db. Esito: **non pulito**: 0 critici, 1 alto, 0 medi, 4 bassi.
Questo foglio è il riassunto del rapporto, non il testo intero: l'originale stava nella conversazione e non è stato salvato in tempo.

Come è stata fatta: skill intera su tutte le modifiche, con `--all-specialists`. Nella copia installata c'è un solo specialista ("cross-cutting") e il revisore non poteva lanciare altre istanze: la seconda opinione è il foglio 05.

| Voto | Rilievo | Che cosa è stato fatto (d0ff7d85) |
|---|---|---|
| ALTO | Un banco C++ che chiama `eval` senza far avanzare il tempo, e dà il reset nello stesso `eval` del fronte, riceve un valore sbagliato senza messaggio | Corretto: conta anche il numero dei fronti, non solo il tempo. Prova nuova `prova_eval.py`, 20 corse giuste su 20, e un guasto messo apposta |
| BASSO | `prova_same.py`: un messaggio nuovo atteso contava come differenza | Corretto nella prova |
| BASSO | Mancava l'elenco dei semi rifiutati | Corretto nella prova |
| BASSO | Il testo di un messaggio non diceva come rimediare | Corretto |
| BASSO | `-D` di una macro che il chip definisce da solo: nessun messaggio | Corretto: si ferma. Prova in `prova_defines.sh` |

Visto anche un caso che non è di questo lavoro: con un chip a caso (`a == b ? a : c`) circt-verilog perde la scelta. Il confronto di `genera.py` lo ferma. È un errore del traduttore, da segnalare.
