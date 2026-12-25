# `review` di gstack intera, giro 5 (25/12/2026)

Skill gstack 1.114.1.0 (149f572), seguita da un'altra istanza di Claude su tutto il lavoro a b365d3d7, risultati compresi; specialista "cross-cutting" compreso. Gli script di gstack non sono stati eseguiti. Riassunto. **Esito: PULITO, 0 critici, 0 alti, 3 medi, 6 bassi.** Corretti tutti.

| Voto | Rilievo | Correzione |
| --- | --- | --- |
| MEDIO | il testo dice che negli stati a caso le memorie sono a caso; partono da zero (provato: 0 memorie su 780 diverse da zero all'inizio) | scritto, anche fra i limiti |
| MEDIO | "0,06 istruzioni utili per ciclo" con 128 ripetizioni non è misurato ed è sbagliato: dai costi per ripetizione del 3x3 viene 0,09-0,10 (e 0,21-0,22 con 512). La taglia scelta non cambia | corretto qui, in `PIANO.md` e in `choose_size.sh`, segnato STIMATO |
| MEDIO | la differenza di velocità è a nostro favore e il testo non lo diceva | scritto, con l'effetto sul 5,5× |
| BASSO | la prima riga tratta 4 thread come 1, contro la regola del §6 del piano sul rumore | separati |
| BASSO | divisione e radice girano una volta ogni 8 ripetizioni, non a ogni ripetizione | corretto |
| BASSO | sul 3x3 mancavano i log delle istruzioni utili e del risultato sbagliato apposta | rifatti e salvati in `results/3x3-size.txt` |
| BASSO | dei 43 guasti visti dal programma nuovo solo 36 sono nelle uscite, l'unica cosa che lr10 confronta; un bit cambiato a metà corsa non si vede | scritti tutti e due |
| BASSO | i registri che cambiano si contano dal ciclo 0, reset compreso | scritto |
| BASSO | giri 3 e 4 senza gstack e senza spiegazione | scritto: li copre questo giro |

Ha riscaricato i log di GitHub e li ha trovati uguali a quelli salvati, ha ricalcolato tutti i numeri delle tabelle e rifatto i programmi: stesse impronte. Il voto MEDIO al numero sbagliato, che per gstack sarebbe bloccante, è "deciso da Claude, da rivedere": è corretto in ogni caso.
