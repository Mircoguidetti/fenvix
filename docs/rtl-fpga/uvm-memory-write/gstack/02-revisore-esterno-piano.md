# 02 — Revisore esterno sul piano (26/12/2026)

Un'altra istanza di Claude, nuova, con solo i file e la domanda. Riassunto del suo resoconto: il testo intero non è stato conservato.

**Esito: pulito. 0 critici, 0 alti, 1 medio, 1 basso.** I numeri vengono dai suoi prototipi, non dal codice finale.

Provato: un modello a eventi dei reset su 20.000 chip (16.062 uguali, 3.938 fermati, 0 diversi; la forma di oggi senza fermate ne sbaglia 4.489); prototipo con Verilator: `prova_forms` 43 su 46, `prova_orders` 4.800 corse con 0 differenze, `fuzz_multi` 1-24 con 22 giusti e 2 rifiutati dal traduttore, `prova_faults` 21 su 23 (gli altri due sono quelli che il foglio permette di cambiare); letture anticipate: 7.801 su 7.801 uguali con il ricalcolo, 7.202 diverse senza; la copia della memoria nel guscio scritta con `<=` e con `=`: 16.126 letture, 0 sbagliate.

| # | Voto | Rilievo | Che cosa si è fatto |
|---|---|---|---|
| 1 | MEDIO | in `prova_forms.py` cambiano 7 forme, non 4: anche `n4`, `o1`, `o3`, per la stessa causa, e sono uguali al chip | aggiornate tutte e 7 (deciso da Claude, da rivedere) |
| 2 | BASSO | come il rilievo 4 di gstack: elencare i programmi che cambiano | elenco a parte nei risultati |
