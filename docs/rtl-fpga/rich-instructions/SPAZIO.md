# I core con l'istruzione nuova ci stanno nella FPGA? (26/12/2026)

**Cosa vendiamo e a chi** (`../PIANO-v4.md`): ore di simulazione RTL più veloci di Verilator, dentro la CI, a startup di chip. Qui non ci sono numeri di mercato. Spesa: 0 €, nessuna sintesi.

**Esito: sì, con la corsia veloce (306 core) ci stanno, ma le Block RAM non hanno margine.** LUT 86,6% e 86,9% nei due modi di contare, Block RAM 90,0% come oggi, URAM 77,5%. Senza corsia (324 core) manca un soffio: con le cassette nelle LUT si arriva al 90,1-91,1% di LUT, appena sopra la soglia del 90%, e si sa come rientrare. È una STIMA di Yosys, non di Vivado: l'ultima parola è della sintesi vera, a pagamento, che non è stata fatta.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato:** i pezzi e i gruppi interi piccoli (4, 9, 16, 25 core) sono stati davvero passati in Yosys, con il circuito della corsia del ramo `claude/project-thread-xdbvsr` (9280f70f) e con il core e la corsia nuovi di `circuit.write_machine`. I due modi di contare vanno d'accordo entro l'1,2% (la soglia è il 5%), e la retta ridà i gruppi da 4 e 16 core entro il 4,2%. Quei circuiti sono gli stessi che in Verilator danno i valori del modello (`MODELLO-E-COMPILATORE.md`).
- **NON verificato:** la macchina intera da 306 core, che Yosys non riesce a fare in questa memoria: i numeri sono somme e rette. Vivado può contare in un altro modo. Il collocamento e i fili non sono in questo conto.

## La regola, scritta prima dei numeri
**Ci stanno** se almeno una forma che i comandi di sintesi di oggi sanno già chiedere (cassetta in Block RAM o nelle LUT, coda da 256) resta entro il 90% di LUT, Block RAM e URAM, contata nei due modi di `../lane-circuit/` e `../cl-v4-merge/`: la somma dei pezzi, e la retta che passa per macchine intere piccole. Il 90% è la soglia che si usa già. Decide il caso con la corsia, 306 core, perché il suo circuito c'è; quello senza, 324 core, si scrive accanto.

**Che cosa so già, e lo scrivo perché pesa:** il ramo della corsia oggi conta 83,7-83,9% di LUT e 90,0% di Block RAM con la cassetta in Block RAM e la coda da 512, 87,0-88,2% e 80,7% con la cassetta nelle LUT e la coda da 256. Il passo nuovo costa circa 5 punti di LUT. Quindi la seconda forma passerà probabilmente il 90%; la cassetta in Block RAM con la coda da 256 non è mai stata contata con la corsia.

## I numeri
Percentuali di quello che la shell lascia libero: 1.034.432 LUT, 1.644 Block RAM, 800 URAM (`results/space.txt`).

| Macchina | LUT, primo modo | LUT, secondo modo | Block RAM | URAM | Entro il 90%? |
| --- | --- | --- | --- | --- | --- |
| **306 core e corsia, cassetta in Block RAM, coda da 256** | **86,6%** | **86,9%** | **90,0%** (1.479 su 1.644) | 77,5% | **sì** |
| 306 core e corsia, cassetta nelle LUT, coda da 256 | 93,9% | 94,7% | 80,7% | 77,5% | no, LUT |
| 324 core, cassetta in Block RAM, coda da 256 | 82,6% | 82,1% | 94,9% | 81,0% | no, Block RAM |
| 324 core, cassetta nelle LUT, coda da 256 | 91,1% | 90,1% | 85,0% | 81,0% | no, LUT: per 1 punto o meno |
| *oggi*, 306 core e corsia, cassetta in Block RAM, coda da 512 (`../lane-circuit/`) | 83,9% | 83,7% | 90,0% | 77,5% | sì |

- **La coda da 256 è necessaria.** Un core nuovo con la coda da 512 ha 134 LUT in più (2.247 contro 2.113, `results/queue.txt`): per 306 core sono 41.000 LUT, 4,0 punti, e si arriva al 90,6-90,8%. Le Block RAM non cambiano. Il compilatore usa già il limite di 256, e lr10 ci sta.
- **Le Block RAM sono al limite, come oggi:** 1.479, e il 90% è 1.479,6. Le istruzioni nuove non ne aggiungono nessuna, ma chiunque ne aggiunga una passa la soglia. La via d'uscita è già scritta nel circuito: mettere nelle LUT la cassetta di pochi core. Ogni core così libera mezza Block RAM e costa 245 LUT: con 20 core si torna all'89,4% di Block RAM e si aggiungono 0,5 punti di LUT. CALCOLO; il parametro oggi vale per tutti i core insieme, andrebbe reso diverso per core.
- **Un margine in più in arrivo:** il nodo nuovo di `../clock-250/` toglie 104 LUT per core, circa 3 punti. Qui non è contato, perché non è ancora nella macchina.

- **I 324 core senza corsia, come farli rientrare** (CALCOLO). Un core con la cassetta nelle LUT costa 272 LUT in più e libera mezza Block RAM. Con la cassetta nelle LUT in 170 core su 324, e in Block RAM negli altri, si sta all'86,6-87,0% di LUT e all'89,7% di Block RAM. Oppure, con tutte le cassette nelle LUT, il nodo nuovo di `../clock-250/` (−33.700 LUT, 3,3 punti) porta all'86,8-87,8%. Nessuna delle due strade è ancora costruita.

## Conclusione
Per la regola scritta prima, **ci stanno**: una forma che i comandi di oggi sanno già chiedere resta entro il 90% nei due modi. Si passa al modello e al compilatore. Prima del circuito vero resta la sintesi, a pagamento: serve il sì di Mirco.

## Come si rifà
`python lab/rtl-fpga/rich-instructions/space.py REPO --save results/space.txt` (circa un'ora e mezza con 2 processi; REPO: una copia del repository con il circuito della corsia, che viene solo letto) e `space.py REPO --queue --save results/queue.txt` (mezzo minuto).

## Revisioni
In `RISULTATI.md` §8.
