# Revisore esterno del codice, giro 1

Codice letto: commit d5fa05db, senza conoscere le conclusioni di nessuno. Esito: **non pulito**: 1 critico, 0 alti, 3 medi, 2 bassi.
Questo foglio è il riassunto del rapporto, non il testo intero: l'originale stava nella conversazione e non è stato salvato in tempo.

| Voto | Rilievo | Che cosa è stato fatto (d0ff7d85) |
|---|---|---|
| CRITICO | Lo stesso trovato da gstack (foglio 04): tempo fermo in un banco C++, valore sbagliato senza messaggio | Corretto e provato |
| MEDIO | Un banco C++ che dà gli ingressi nello stesso `eval` del fronte viene fermato, anche quando il chip darebbe un valore solo | Lasciato come limite: il messaggio ora dice come scrivere il banco |
| MEDIO | Al tempo 0, un fronte e un ingresso cambiati in due `initial` diversi fermano il banco | Lasciato come limite: l'ordine dei due `initial` non è fissato dalla norma |
| MEDIO | Un ingresso cambiato con `=` al fronte fermava il banco anche se nessun registro di quel fronte lo legge | Corretto: conta solo chi legge l'ingresso |
| BASSO | `fuzz_multi.py` poteva finire con esito buono anche con pochi chip provati | Corretto nella prova |
| BASSO | Testo di un messaggio | Corretto |
