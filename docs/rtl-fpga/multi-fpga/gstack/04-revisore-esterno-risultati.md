# Revisore esterno, giro 6, sui risultati e sulle ultime correzioni del codice: 26/12/2026

Un'altra istanza di Claude, nuova: solo i file e la domanda. **Esito: "non pulito", 0 critici, 1 alto, 6 medi, 4 bassi.** Tutti nel foglio `RISULTATI.md`. Nel codice nuovo (`86c3a8fd2..564d93965`) nessun errore.

| Voto | Rilievo | Che cosa ho fatto |
| --- | --- | --- |
| ALTO | i cicli valgono per il core a 5 stadi, i 229,9 MHz vengono da una sintesi a 14 stadi: il foglio non lo diceva, e una sintesi lanciata con i comandi di oggi proverebbe il core sbagliato | in cima, nel "NON verificato" e nel §5; in cima anche i numeri a 229,9 MHz |
| MEDIO | "prima di questo lavoro 4,3× e 4,8×" è falso: la stima migliore era già 5,28× e 5,61× | corretto con la fonte |
| MEDIO | "sulla divisione nuova la corsia aggiunge meno" non regge seme per seme | frasi tolte: solo i numeri per seme e la mediana |
| MEDIO | "garantito" senza la condizione sul trasporto (2.032 cicli, STIMATO) | scritta |
| MEDIO | limiti noti non scritti: Block RAM al 92-95%, parola che ferma il motore, due cicli in volo, 12.634 registri tolti | scritti |
| MEDIO | con la corsia il migliore di 6 semi, senza il migliore di 2 | tabella rifatta sugli stessi 3 semi |
| MEDIO | non diceva che il secondo giro è stato deciso dopo aver visto il primo | scritto |
| BASSO | 246 MHz invece di 245 | corretto |
| BASSO | 2.069 contro 2.064 per lo stesso seme; 3.055 è il caso più alto | corretti |
| BASSO | mancava l'esito delle regole con 2.700 | aggiunto |
| BASSO | i limiti del caricatore con la corsia sono STIMATI | scritto |

Ha rifatto con un programma suo, dai dati grezzi, tutti i cicli, le mediane e le "volte" dei §1 e §2: uguali. Ha provato la ricerca del ciclo più corto su 200.000 casi e 524 casi di `tests.py` con semi suoi: 0 sbagliati. Dei 3 lavori ancora in corso dice che non possono cambiare né la tabella del §1, né la scelta di `words-1`, né la regola 2.

## Giro 7, sul foglio corretto e con gli ultimi numeri: 26/12/2026
Un'altra istanza nuova. **Esito: "pulito", 0 critici, 0 alti, 4 medi, 4 bassi.** Tutti i numeri rifatti da lui dai dati grezzi: uguali, tranne un arrotondamento.

| Voto | Rilievo | Che cosa ho fatto |
| --- | --- | --- |
| MEDIO | il motivo del dubbio sul clock era sbagliato: gli stadi tolti sono vuoti, e Yosys su un core solo non peggiora | corretto con la fonte; il dubbio resta sulla FPGA piena |
| MEDIO | mancava l'ordine: prima la decisione sulla corsia, poi la sintesi, o la si paga due volte | §5 riscritto |
| MEDIO | in cima non diceva che la corsia non ha un circuito, né il 5,4× con lo scambio lento a 229,9 MHz | scritto |
| MEDIO | il numero con un banco che risponde a ogni ciclo (2,5×) c'era nei dati e non nel foglio | scritto |
| BASSO | 246 e non 245 MHz per 2.236 cicli; 306 core è una stima fra 302 e 307; i programmi da 100 cicli non sono quelli della tabella; anche con 330 core un seme va male | corretti |
