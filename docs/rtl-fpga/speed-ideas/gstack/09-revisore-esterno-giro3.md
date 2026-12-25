# Revisore esterno, giro 3 (25/12/2026)

Un'altra istanza di Claude, nuova, con solo i file e la domanda. Sola lettura. Ha rifatto `make_results.sh` in una copia (uguale byte per byte), ha ricalcolato con un suo `jq` tutti i periodi come "il più lungo fra calcolo e ultimo dato + stadi + scambio", tutte le celle delle tabelle e le citazioni.

**Esito: PULITO. 0 critici, 0 alti, 1 medio, 4 bassi.**

| # | Voto | Rilievo (con la sua prova) | Che cosa ho fatto |
| --- | --- | --- | --- |
| M1 | MEDIO | "Ogni FPGA finisce a ultimo dato + 5 + 1.919" è falso per `ops-L5-split2`: la FPGA 1 ha l'ultimo dato al 113 e il ciclo 2.679 è il suo calcolo | come M2 di `07-review-giro3.md` |
| L2 | BASSO | "due FPGA partono 188-248 cicli dopo" vale solo per la FPGA 7 | corretto |
| L3 | BASSO | "30-50 minuti" contro 27-55 dei rapporti | corretto |
| L4 | BASSO | "−9,3 % misurato su quattro divisioni": misurato sulle due con tre tentativi; con un tentativo −8,6 % | etichetta corretta, tutti e due i numeri scritti |
| L5 | BASSO | In due righe della tabella il "calcolo" è più lungo del "ciclo" (2.680 e 2.679; 2.266 e 2.265) | spiegato sopra la tabella: i calendari fatti con lo scambio non sono gli stessi |
