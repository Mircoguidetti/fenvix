# Revisore esterno sul piano, giro 2 (25/12/2026)

Un altro Claude nuovo, solo con i file e la domanda. **0 critici, 1 alto, 1 medio, 3 bassi: non pulito.** I rilievi del giro 1 sono risolti, tranne quello sulle letture anticipate.

| Voto | Rilievo | Prova | Che cosa ho fatto |
| --- | --- | --- | --- |
| ALTO | "ciclo garantito" non conta lo scambio con l'host: un banco reattivo vuole due scambi per ciclo | 2 FPGA, ciclo 300, X 250: 306 cicli con ingressi fermi, 312 a flusso, **800** con il banco reattivo | §3.10: due numeri nel rapporto; M2 prova anche l'host reattivo |
| MEDIO | `derived.cones` in `derivati` è rifiutato con `isa` = 4 o 5, e senza `loadable` nessun deposito in memoria è permesso | errore del contratto, "too many values to unpack" | coni solo nella prova; limite scritto nel rapporto |
| BASSO | X da 0 non è permesso | `modello_v4.py` r. 126 | da 1 |
| BASSO | 1.700-2.666 sono gli X dei calendari, non lo scambio visto sull'RTL | `quota-scambio/RISULTATI.md` | 1.890 e 2.847 |
| BASSO | `fronte.prepara` non toglie lo stato morto | `compile_lane.py` r. 58-64 | `morti.togli` prima |
