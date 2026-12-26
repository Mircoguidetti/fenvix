# plan-ceo-review: costruire adesso il circuito della corsia? (26/12/2026)

gstack, skill `plan-ceo-review`, seguita a mano. Modo: HOLD SCOPE. La scelta è di Mirco: qui c'è solo la raccomandazione, "di Claude, da rivedere".

## 0A. Premesse
- **Il problema vero** non è scrivere la corsia: è arrivare a 5,5× con un clock che si riesce a ottenere. Oggi il massimo visto è 229,9 MHz, con 64 core a 14 stadi.
- **Se non si fa niente:** senza corsia servono almeno 245 MHz con 324 core e le Block RAM al 92-95%. Sono 15 MHz sopra il massimo visto, con cinque volte i core.
- **Con la corsia** ne servono 227 con lo scambio previsto, 236 con quello lento, e 306 core invece di 324.

## 0B. Che cosa c'è già
Contratto, interprete, compilatore per 8 FPGA e regola scritta prima (`PIANO-v4.md`): la domanda si fa a Mirco se la corsia dà almeno il 5% come mediana ed è più veloce in tutti e tre i semi. **È passata:** 14,2% sulla divisione di serie, 7,4% su quella nuova. Con lo scambio lento sulla divisione nuova no: 3,7%.
Manca il circuito: gli incroci con i core normali, il caricamento, le pause (C7).

## 0C. Le strade
| | Che cosa | Costo | A favore | Contro |
| --- | --- | --- | --- | --- |
| A | circuito della corsia adesso, poi una sola sintesi con la corsia dentro | 8 giorni, 0 € (STIMATO), poi 9-20 € con un altro sì | abbassa il clock che serve di 18 MHz; una sintesi sola | 8 giorni che non servono se il clock arriva a 246 senza corsia |
| B | prima la sintesi senza corsia, a 5 stadi | 9-20 € (STIMATO), subito | toglie prima il dubbio più grande | se il clock resta sotto 245 si fa comunque la corsia e si ripaga la sintesi |
| C | niente corsia: si cercano altri cicli nel compilatore | 0 €, giorni non stimati | nessun circuito nuovo | oggi il ciclo è quasi tutto calcolo (2.224 su 2.228): non so da dove prenderli |

## Raccomandazione: A
La corsia costa zero euro e toglie peso proprio sul dubbio più grande, il clock. La strada B ha senso solo se 246 MHz senza corsia sono probabili: non l'ho verificato, e i dati che abbiamo (229,9 con 64 core) dicono il contrario.
Durante A nessuna spesa. La sintesi resta una domanda a parte, dopo.

## Che cosa può andare male
| Che cosa | Che cosa si fa |
| --- | --- |
| il circuito della corsia è più lento del core e abbassa il clock | si vede prima con Yosys, 0 €, sulla corsia da sola e con gli incroci; se peggiora ci si ferma e si dice |
| non ci stanno 306 core con la corsia | stesso conto dello spazio già fatto per la v4, prima della sintesi |
| lo scambio vero è lento | la corsia aggiunge il 3,7% invece del 7,4%: resta sopra 5,5× a 250 MHz (5,83×), sotto a 229,9 (5,36×) |

0 critici, 0 alti.
