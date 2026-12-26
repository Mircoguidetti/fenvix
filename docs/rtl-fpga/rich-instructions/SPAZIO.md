# I core con l'istruzione nuova ci stanno nella FPGA? (26/12/2026)

**Cosa vendiamo e a chi** (`../PIANO-v4.md`): ore di simulazione RTL più veloci di Verilator, dentro la CI, a startup di chip. Qui non ci sono numeri di mercato. Spesa: 0 €, nessuna sintesi.

## La regola, scritta prima dei numeri
**Ci stanno** se almeno una forma che i comandi di sintesi di oggi sanno già chiedere (cassetta in Block RAM o nelle LUT, coda da 256) resta entro il 90% di LUT, Block RAM e URAM, contata nei due modi di `../lane-circuit/` e `../cl-v4-merge/`: la somma dei pezzi, e la retta che passa per macchine intere piccole. Il 90% è la soglia che si usa già. Decide il caso con la corsia, 306 core, perché il suo circuito c'è; quello senza, 324 core, si scrive accanto.

**Che cosa so già, e lo scrivo perché pesa:** il ramo della corsia oggi conta 83,7-83,9% di LUT e 90,0% di Block RAM con la cassetta in Block RAM e la coda da 512, 87,0-88,2% e 80,7% con la cassetta nelle LUT e la coda da 256. Il passo nuovo costa circa 5 punti di LUT. Quindi la seconda forma passerà probabilmente il 90%; la cassetta in Block RAM con la coda da 256 non è mai stata contata con la corsia.
