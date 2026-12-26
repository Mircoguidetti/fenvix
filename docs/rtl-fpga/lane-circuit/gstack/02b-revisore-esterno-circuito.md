# Revisore esterno sul circuito (26/12/2026)

Un altro Claude, solo con i file e la domanda: "il circuito fa quello che dice il contratto, e con la corsia spenta non cambia niente?". Ha lavorato su una copia, sul commit `1f10248dd`.
**Esito: 0 critici, 0 alti, 1 medio, 3 bassi.** Nel circuito nessun errore.

| Voto | Che cosa | Prova sua | Che cosa ho fatto |
| --- | --- | --- | --- |
| MEDIO | nessuna prova vede un core che legge il numero della corsia con pochi bit: la macchina più grande delle prove ha 50 core. Con 306 core e 8 bit il core 50 sembrerebbe la corsia | guasto messo apposta, non visto | due banchi nuovi, `core_tb.sv` (numeri fino a 2.047) e `crossings_tb.sv` (incroci fino a 2.047 core); 5 guasti nuovi, visti |
| BASSO | il piano dice che la raccolta non cambia; una correzione c'è anche con `LANE` = 0 | rete di Yosys | scritto nel piano §3.3 e chiusa la nota in `PROGETTO-core-v4.md` |
| BASSO | le prove degli errori doppi usano una sola coppia di posti | guasto non visto | tutte le 28 coppie e le 8 porte; 2 guasti nuovi, visti |
| BASSO | nessuna prova costruisce una corsia con meno di 4.096 parole di programma | provata da lui con 256: giusta | una delle forme ha 1.024 parole |

**Dubbi suoi, non provati:** con Sc oltre 4 Vivado potrebbe mettere i registri in più in una LUT, e allora non accorciano i fili; e un vettore scritto da due processi, che lo standard non ammette. Corretti tutti e due (`fnx5_crossing.sv`): non costa niente.
**Un suo guasto in più**, le teste spente troppo presto, è ora nell'elenco: lo vede un programma a caso.

**Non guardati da lui:** le corse lunghe intere, `compiled5.py`, `cl5.py`, `lr10_chip.py`, i conti di clock e spazio, niente in Vivado.
