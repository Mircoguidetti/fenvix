# Revisore esterno, giro 4 sulle correzioni e sul limite per ogni FPGA: 26/12/2026

Un'altra istanza di Claude, nuova: solo i file e la domanda. **Esito: "non pulito", 0 critici, 2 alti, 2 medi, 1 basso.** Nessun programma sbagliato, e i numeri della prova su lr10 rifatti da lui sono giusti.

| Voto | Rilievo | Che cosa ho fatto |
| --- | --- | --- |
| ALTO | un chip che prima si compilava è rifiutato: se si riempie la coda delle parole che partono (oltre 512), il ciclo non si allungava | il ciclo cresce di un sedicesimo finché basta; il suo chip ora fa 2.296 cicli ed è uguale all'interprete; caso 14 di `rules` e un guasto |
| ALTO | `github/table.py` conta anche i semi 4-6 nella regola della corsia, accetta un lavoro a metà e non applica la regola 2 | riscritta: semi 1-3 per la scelta e per la corsia, 4-6 per la conferma, tutti i tori o niente; caso 15 di `rules` e 4 guasti |
| MEDIO | un guasto di `faults.py` non esisteva più nel codice | riscritto; controllati tutti: ogni testo c'è una volta sola |
| MEDIO | `computation` nel rapporto poteva superare `cycles` di qualche ciclo | è il più corto fra i due; caso 16 di `rules` e un guasto |
| BASSO | la tabella ignorava i risultati senza l'ora davanti | li legge; se una riga non si legge è un errore |

Suoi sospetti: la scelta e la conferma potevano usare due compilatori diversi (la tabella ora scrive il compilatore di ogni riga e avverte); il limite per ogni FPGA non aveva un tetto di tentativi (quel passo non c'è più, `../PIANO.md` §3.4).
