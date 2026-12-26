# I core con l'istruzione nuova ci stanno nella FPGA? (26/12/2026)

**Cosa vendiamo e a chi** (`../PIANO-v4.md`): ore di simulazione RTL più veloci di Verilator, dentro la CI, a startup di chip. Qui non ci sono numeri di mercato. Spesa: 0 €, nessuna sintesi.

**Esito: sì, ci stanno, con la corsia veloce (306 core) e senza (324 core).** Con le memorie che vuole lr10 (32.768 parole in un core su 4): 306 core e corsia 84,5-84,8% di LUT e 90,0% di Block RAM; 324 core 88,3-89,4% di LUT e 85,0% di Block RAM. Con una memoria in ogni core, il caso peggiore: 306 core e corsia 86,6-86,9% di LUT, ci stanno; 324 core 90,1-91,1%, un punto sopra la soglia. **Con la corsia le Block RAM non hanno margine, come oggi.** È una STIMA di Yosys, non di Vivado: l'ultima parola è della sintesi vera, a pagamento, che non è stata fatta.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato:** i pezzi e i gruppi interi piccoli (4, 9, 16, 25 core) sono stati davvero passati in Yosys, con il circuito della corsia del ramo `claude/project-thread-xdbvsr` (9280f70f) e con il core e la corsia nuovi di `circuit.write_machine`. I due modi di contare vanno d'accordo entro l'1,2% (la soglia è il 5%), e la retta ridà i gruppi da 4 e 16 core entro il 4,2%. Quei circuiti sono gli stessi che in Verilator danno i valori del modello (`MODELLO-E-COMPILATORE.md`).
- **NON verificato:** i gruppi di core con le memorie di lr10: lì sono stati passati in Yosys solo i core da soli, e la differenza è sommata ai conti con una memoria in ogni core. La macchina intera da 306 core non si riesce a fare in Yosys con questa memoria: i numeri sono somme e rette. Vivado può contare in un altro modo. Il collocamento e i fili non sono in questo conto.

## La regola, scritta prima dei numeri
**Ci stanno** se almeno una forma che i comandi di sintesi di oggi sanno già chiedere (cassetta in Block RAM o nelle LUT, coda da 256) resta entro il 90% di LUT, Block RAM e URAM, contata nei due modi di `../lane-circuit/` e `../cl-v4-merge/`: la somma dei pezzi, e la retta che passa per macchine intere piccole. Il 90% è la soglia che si usa già. Decide il caso con la corsia, 306 core, perché il suo circuito c'è; quello senza, 324 core, si scrive accanto.

**Che cosa so già, e lo scrivo perché pesa:** il ramo della corsia oggi conta 83,7-83,9% di LUT e 90,0% di Block RAM con la cassetta in Block RAM e la coda da 512, 87,0-88,2% e 80,7% con la cassetta nelle LUT e la coda da 256. Il passo nuovo costa circa 5 punti di LUT. Quindi la seconda forma passerà probabilmente il 90%; la cassetta in Block RAM con la coda da 256 non è mai stata contata con la corsia.

## I numeri
Percentuali di quello che la shell lascia libero: 1.034.432 LUT, 1.644 Block RAM, 800 URAM. In ogni casella i due modi di contare. Coda da 256.

| Macchina | LUT, memoria in ogni core | LUT, memorie di lr10 | Block RAM | URAM, i due casi | Entro il 90%? |
| --- | --- | --- | --- | --- | --- |
| **306 core e corsia, cassetta in Block RAM** | **86,6 / 86,9%** | **84,5 / 84,8%** | **90,0%** (1.479) | 77,5 / 58,2% | **sì, sempre** |
| 306 core e corsia, cassetta nelle LUT | 93,9 / 94,7% | 92,0 / 92,8% | 80,7% | 77,5 / 58,2% | no, LUT |
| 324 core, cassetta in Block RAM | 82,6 / 82,1% | 81,1 / 80,7% | 94,9% | 81,0 / 60,8% | no, Block RAM |
| **324 core, cassetta nelle LUT** | 91,1 / 90,1% | **89,4 / 88,3%** | 85,0% | 81,0 / 60,8% | **sì con le memorie di lr10**, no con una in ogni core |
| *oggi*, 306 core e corsia, cassetta in Block RAM, coda da 512 (`../lane-circuit/`) | 83,9 / 83,7% | non contato | 90,0% | 77,5% | sì |

La prima colonna viene da `results/space.txt`: 16.384 parole in ogni core, come in `../lane-circuit/`. La seconda da `results/space-lr10.txt`: 32.768 parole in un core su 4 (76 su 306, 81 su 324), niente memoria negli altri. È la configurazione di lr10, e alla sintesi va data la maschera `FNX4_MEM_MASK`.

- **La coda da 256 si tiene.** Con 512 posti servono 4,0 punti di LUT in più. Con la corsia e le memorie di lr10 ci starebbe ancora (88,5-88,8%); con una memoria in ogni core no (90,6-90,8%); senza corsia no in nessun caso. Con 256 ci stanno tutti e due i casi della corsia, e i programmi di lr10 non ne chiedono di più. Le Block RAM non cambiano.
- **Le Block RAM con la corsia sono al limite, come oggi:** 1.479, e il 90% è 1.479,6. Le istruzioni nuove non ne aggiungono nessuna, ma chiunque ne aggiunga una passa la soglia. Una via d'uscita (CALCOLO): mettere nelle LUT la cassetta di pochi core. Ogni core così libera mezza Block RAM e costa 245 LUT: con 20 core si torna all'89,4% di Block RAM, con 0,5 punti di LUT in più. Oggi il parametro vale per tutti i core insieme: andrebbe reso diverso per core.
- **Un margine in più in arrivo:** il nodo nuovo di `../clock-250/` toglie 104 LUT per core, circa 3 punti. Qui non è contato, perché non è ancora nella macchina. Con quello i 324 core ci starebbero anche con una memoria in ogni core (86,8-87,8%, CALCOLO).

## Conclusione
Per la regola scritta prima, **ci stanno**: con la corsia una forma che i comandi di oggi sanno già chiedere resta entro il 90% nei due modi, con tutte e due le memorie. Si passa al modello e al compilatore. Prima del circuito vero resta la sintesi, a pagamento: serve il sì di Mirco.

## Come si rifà
`python lab/rtl-fpga/rich-instructions/space.py REPO --save results/space.txt` (circa un'ora e mezza con 2 processi; REPO: questo repository, dal 26/12 sera con il circuito della corsia, che viene solo letto) poi `space.py REPO --lr10 results/space.txt --save results/space-lr10.txt` (3 minuti).

## Revisioni
In `RISULTATI.md` §8. La colonna con le memorie di lr10 l'ha chiesta il revisore esterno: la prima versione di questo foglio contava solo una memoria in ogni core, non lo diceva, e concludeva che i 324 core non ci stavano per un punto. I suoi numeri, fatti con programmi suoi, sono uguali a questi.
