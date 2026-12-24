# Revisore esterno sul piano, giro 1 (24/12/2026)

Un'altra istanza di Claude (Codex non è installato). Ha ricevuto solo i file e la domanda. Questo è un riassunto, non il testo del revisore.

**Esito: PULITO.** 0 critici, 0 alti, 3 medi, 5 bassi.

| Voto | Rilievo | Che cosa si è fatto |
| --- | --- | --- |
| MEDIO 1 | di suo il compilatore toglie lo stato che non arriva a nessuna uscita (lr10: da 184.767 a 172.138 registri): R3 non confronterebbe tutto lo stato | il 3x3 si compila con `--tieni-stato-morto`; per lr10 si scrive quanto stato è tolto (piano §2.3) |
| MEDIO 2 | R2 guardava solo il ciclo di fine | `compare.py --original` confronta tutti i segnali dei bus a ogni ciclo; si contano letture e scritture della memoria |
| MEDIO 3 | R5 non aveva una condizione per passare | corsa intera, oppure almeno 3 finestre da almeno 200 cicli con l'ultima fino a 451.524, oppure la prova resta aperta |
| BASSO 1 | gli indici delle memorie sono al contrario dopo circt-verilog | scritto nel piano §5; il confronto usa `Mappa` |
| BASSO 2 | serve un modo per confrontare una corsa non finita | `compare.py --partial N` |
| BASSO 3 | c'è una seconda copia di `plusarg_reader` | sostituita anche quella in `harness.py` |
| BASSO 4 | manca la corsa originale sul 3x3 | fatta: 3.525 cicli `mt-mm_2`, 4.688 `mt-mm_4` |
| BASSO 5 | mancano le scelte del compilatore | scritte nel piano §2.3 |

Nota sul metodo: il revisore ha detto di aver messo per sbaglio in un comando `cat` anche la cartella `gstack/`, che non doveva guardare, senza vederne il contenuto. Il revisore finale è un'altra istanza e riparte da zero.
