# Il circuito della corsia (lavoro C7): risultati (26/12/2026)

Piano e regole scritte prima: `PIANO.md`. Costo: 0 €. Etichette: MISURATO (corsa nostra), STIMATO (conto o Yosys, non Vivado).
**Cosa vendiamo e a chi:** ore di simulazione RTL più veloci di Verilator, dentro la CI, a startup di chip.

## In breve
**Il circuito della corsia c'è e funziona.** lr10 intero gira sul circuito vero, in Verilator: 8 FPGA da 306 core con la corsia, stessi valori del chip.
- **Valori:** dopo 12 cicli di lr10, 172.243 registri e 9.773 memorie uguali al chip; 49 milioni di effetti uguali al modello, ognuno al ciclo giusto (MISURATO).
- **Velocità sul circuito:** **2.152 cicli** della scheda per ogni ciclo di lr10, esattamente quelli promessi dal compilatore, senza una pausa dopo il primo (MISURATO in simulazione). A 250 MHz sono **5,8 volte Verilator**; per 5,5 volte servono 236 MHz (STIMATO: il clock e il viaggio di 2.032 cicli fra le FPGA sono ipotesi). Vale per un chip che lavora da solo, come lr10; con un banco che risponde a ogni ciclo sono circa 2 volte (§6).
- **Posto:** 306 core e la corsia ci stanno in una FPGA, sotto il 90% di tutto (STIMATO, due strade, tutte e due con Yosys).
- **Clock:** nessun pezzo nuovo è più lento del core (STIMATO). Il più lento è un pezzo che c'era già, il nodo della rete, quando le colonne sono 18: quello nuovo è già scritto nel lavoro sui 250 MHz e **va messo prima della sintesi**.
- **Con la corsia spenta non cambia niente** di quello che c'era, tranne una correzione voluta.

**Che cosa non dice:** il clock vero e il posto vero. Li dice solo la sintesi con Vivado, che costa e vuole un sì di Mirco.

## 1. lr10 intero sul circuito
`lab/rtl-fpga/lane-circuit/lr10_chip.py`, programma del compilatore vero (`../multi-fpga/`), 18 × 17 core a 5 stadi, viaggio fra le FPGA di 2.032 cicli.

| Corsa (`results/lr10-chip.txt`) | Esito, MISURATO |
| --- | --- |
| 4 cicli di lr10, ingressi nuovi a ogni ciclo | uscite, registri e memorie uguali al chip dopo 1 e dopo 4 |
| 12 cicli, gli ultimi 11 a ingressi fermi | registri e memorie uguali al chip dopo 1 e dopo 12 (le uscite: con il chip solo nel primo, poi con il modello); ogni ciclo in più costa 2.152 cicli della scheda, 0 pause dopo il primo |
| scambio più lungo fra le FPGA | 2.240 cicli; il programma ne tollera 2.600 |
| memoria e tempo della prova | 6,3 GB, 26 minuti |

**Che cosa ha fatto lr10 nella prova.** Registri di partenza a caso, memorie a zero, segnali di reset fermi al loro valore di lavoro: nessun programma di lr10 caricato. Dopo 12 cicli sono cambiati 47.758 registri (il 28%) e 2.100 memorie non sono più a zero (`activity.py`, `results/lr10-activity.txt`). I 12.634 registri e memorie che il compilatore toglie, perché non arrivano a nessuna uscita, non sono confrontati.

**Velocità** (`speed.py`):
- Il programma provato è `words-1`, seme 3, fatto per uno scambio di 2.600 cicli. Con un altro seme e uno scambio di 2.700 il compilatore arriva a 2.142. A 2.046 ci arriva solo se lo scambio sta entro 1.992 cicli, meno dei 2.240 visti qui.
- Con ingressi nuovi a ogni ciclo, spediti dall'host con lo stesso viaggio di 2.032 cicli, ci sono pause: una corsa di 3 cicli ne costa 9.569, partenza compresa (3.190 l'uno, 3,9 volte a 250 MHz). Il costo a regime, con ingressi sempre nuovi, non è misurato.
- Il viaggio fra le FPGA nel banco è un ritardo fisso, con lo stesso clock per tutte. Fra 8 FPGA vere non è mai stato misurato.
- A 229,9 MHz, visti con Vivado su 64 core (8 × 8) a 14 stadi, sarebbero 5,35 volte.

Ogni ciclo di ogni FPGA è confrontato con il modello; uscite, registri e memorie con l'interprete del chip, che del programma non sa niente. 
- Il chip e il programma non sono nel repository, perché quel Verilog non ha licenza: la prova gira nel container, non su GitHub.
- Gli zeri delle memorie locali non passano dalla porta dell'host (10 milioni di scritture per FPGA); tutto il resto sì.
- **Un primo tentativo dava un registro diverso.** Era la prova: metteva i registri di partenza senza le copie nelle cassette delle altre FPGA, che il contratto chiede (ISA §6.3). Rifatta con il deposito del contratto. Il circuito non è cambiato.

## 2. Prove
| # | Che cosa | Esito (MISURATO) |
| --- | --- | --- |
| T0 | corsia spenta | rete di Yosys identica, cella per cella, su 3 pezzi (macchina 2 × 2 e 3 × 2, ponte), tolta la correzione della raccolta; le prove che c'erano già passano tutte (sotto) |
| T1, T2, T4 | programmi a caso, fitti, host, reset, caricamenti, errori | **1.579 casi, 0 sbagliati** |
| | numeri di core e incroci fino a 2.047 core | dentro i casi qui sopra |
| T3 | programmi del compilatore vero, 1-8 FPGA | **200 programmi (171 con la corsia), 0 sbagliati**, zero pause dopo il primo ciclo |
| T5 | la CL intera, caricata e letta dal ponte | 40 programmi (29 con la corsia), 0 sbagliati |
| T6 | guasti messi apposta, uno alla volta | **119 su 119 visti**; 4 cambi senza effetto dichiarati in `faults5.py`, con il motivo. Nella prima corsa ne erano sfuggiti 9 su 111: per 7 mancavano prove, aggiunte; 2 non cambiano niente, e al loro posto ce ne sono due più forti |
| T7 | lr10 intero, 8 FPGA | uguale (§1). Il piano ne chiedeva una sola |

**Le prove che c'erano già, con la corsia spenta** (MISURATO, GitHub e container):
- Core: `prove4.py` 2.037 casi, 0 errori; `guasti4.py` 179 guasti su 179 visti.
- CL con lo scambio (`cl-v4-exchange`): tutti i gruppi passano; `run_faults.py` 207 controlli su 207 come devono.
- Due clock (`cl-v4-clock`): tutti i gruppi passano, core a 200 e a 250 MHz. I suoi guasti non sono stati rifatti: controllato solo che si applichino ancora.
- Scambio fra FPGA (`f2-exchange-prep`, con dentro il lavoro di `4odp16`), sul codice unito: `lint`, `platform`, `peers` e i 72 `replay` passano. Non rifatte: `aws`, `sweep` e le liste lunghe dei guasti (`circuit_faults.py`); dei suoi 305 guasti controllato solo che si applichino ancora.
- Sintesi piccola (`small-cl`): i comandi prendono i due file nuovi; 34 gruppi di prove dei comandi su 34, 72 programmi su 72 sul circuito, registrazioni identiche.
- `guasti4.py` su GitHub si è fermato 2 ore sull'ultimo guasto ("host: errore x muto"). Da solo quel guasto è visto in 142 secondi: si era bloccato un processo della prova, il motivo non l'ho trovato. Ora si può dividere in parti (`--parte`).
- Alla prima corsa 20 lavori su 51 erano caduti: file di prova rimasti alla versione vecchia (`gstack/03`), non il circuito. Rifatti, passano. 42 `replay` erano caduti perché il disco del container era pieno: rifatti, passano.

## 3. Posto (STIMATO con Yosys)
`space.py`, `results/space.txt`. Due strade: la somma dei pezzi, e la retta che passa per macchine intere piccole. Usano lo stesso Yosys: se Yosys sbaglia rispetto a Vivado, sbagliano insieme. Percentuali di quello che la shell di AWS lascia libero.
| 306 core e corsia | LUT, strada 1 | LUT, strada 2 | Block RAM | URAM |
| --- | --- | --- | --- | --- |
| cassette in Block RAM, coda da 512 | 83,9% | 83,7% | 90,0% (1.479 su 1.644) | 77,5% |
| cassette in LUT, coda da 256 | 87,0% | 88,2% | 80,7% | 77,5% |

- La corsia con i due incroci prende 80.700 LUT (7,8%) e 8 URAM. Gli incroci da soli sono 55.000, più dei 40.000 previsti.
- **Il margine è poco:** in una forma le Block RAM sono esattamente alla soglia, nell'altra le LUT sono a 2 punti. Una FPGA così piena rende più difficile il clock. Il nodo nuovo della rete toglie 104 LUT per core (lavoro sui 250 MHz, `../clock-250/`, per ora sul ramo `claude/project-thread-2mzare`), quindi circa 32.000, il 3%. Se non basta: incroci su misura del programma, o meno core.
- Il conto è fatto con 16.384 parole in ogni core. Il programma di lr10 ne vuole 32.768, ma in un core su 4: le URAM dovrebbero essere meno di queste, circa 468 (STIMATO a mano, non con Yosys). Nella prova del §1 la memoria grande c'è in tutti i core, e così in una FPGA non ci starebbe: per la sintesi va data la maschera `FNX4_MEM_MASK`.

## 4. Clock (STIMATO con Yosys)
`clock_yosys.py`, `results/clock-yosys.txt`. Percorso più lungo in ns, con tre valori di filo a ogni passaggio. Regola del piano: nessun pezzo nuovo più lento del core.
| Pezzo | 0,2 | 0,3 | 0,4 |
| --- | --- | --- | --- |
| core a 5 stadi, il metro | 4,72 | 5,42 | 6,12 |
| `corsia.v`, il solo percorso dei dati, già misurato con Vivado | 4,08 | 4,88 | 5,68 |
| corsia | 3,78 | 4,48 | 5,18 |
| dai core alla corsia, 306 | 2,43 | 3,23 | 4,03 |
| dalla corsia ai core, 18 × 17 | 2,13 | 2,83 | 3,53 |
| percorsi nuovi nella macchina intera, 3 × 2 | 3,78 | 4,48 | 5,53 |
| **percorsi vecchi nella macchina intera, 3 × 2**, con e senza corsia | 7,81 | 10,51 | 13,21 |
| nodo della rete di oggi, da solo, 18 colonne (`../clock-250/`) | 5,01 | 6,71 | 8,41 |
| nodo nuovo, 18 colonne (`../clock-250/`) | 1,53 | 2,03 | 2,53 |

Passa: nessun pezzo nuovo è più lento del core. Vuol dire "non peggiora il core", **non** "fa 250 MHz".
**I percorsi vecchi della macchina sono più lenti del core, e non dipendono dalla corsia.** Quelli peggiori passano dal nodo della rete, che con un numero di colonne diverso da una potenza di 2 fa una divisione in un ciclo. Con 8 colonne, la forma già passata da Vivado, il problema non c'è. Il nodo nuovo c'è già e aspetta di essere unito: senza, la sintesi a 306 core non va lanciata. Con il filo da 0,4 anche la consegna di oggi è un po' più lenta del core (6,49 contro 6,12): vanno messi tutti i pezzi nuovi di quel lavoro, non solo il nodo. I fili lunghi fra la corsia e i core lontani Yosys non li vede.

## 5. Che cosa si è trovato per strada
- **Raccolta con zero passi:** poteva partire da sola quando si carica un secondo programma senza reset. Difetto già noto dal 23/12, ora corretto, con la prova.

## 6. Limiti
- **Con un banco di prova che risponde al chip a ogni ciclo** il guadagno scende a circa 2 volte Verilator: 6.402 cicli stimati dal compilatore per questo programma (STIMATO). Succede con o senza corsia.
- Nessuna corsa di Vivado con la corsia.
- Il programma dell'host accetta ancora solo programmi senza corsia (`host-v4/src/check.c`): va esteso prima di usarla su una FPGA vera.
- La corsia si accende con `FNX4_LANE 1` in `fnx4_sizes.vh`: oggi è spenta. Gli script della sintesi piccola (`small-cl/`) non hanno ancora i suoi file.
- Programmi con memorie già piene (immagini): il caricatore della corsia li rifiuta, come quello di oggi.

## 7. Revisioni
- Piano: `gstack/01`, revisore esterno `gstack/01b`: 0 critici, 1 alto, 6 medi, 6 bassi, corretti.
- Circuito: `gstack/02`, revisore esterno `gstack/02b`: 0 critici, 0 alti, 1 medio, 3 bassi, corretti.
- Risultati: `gstack/03`, revisore esterno `gstack/03b`: nessun valore sbagliato nel circuito; su questo foglio 1 alto, 4 medi, 6 bassi, corretti. Correzioni rilette da un altro revisore, `gstack/03c`: 0 critici, 0 alti, 1 medio, 5 bassi, corretti.
