# Il circuito della corsia (lavoro C7): risultati (26/12/2026)

Piano e regole scritte prima: `PIANO.md`. Costo: 0 €. Etichette: MISURATO (corsa nostra), STIMATO (conto o Yosys, non Vivado).
**Cosa vendiamo e a chi:** ore di simulazione RTL più veloci di Verilator, dentro la CI, a startup di chip.

## In breve
**Il circuito della corsia c'è e funziona.** lr10 intero gira sul circuito vero, in Verilator: 8 FPGA da 306 core con la corsia, stessi valori del chip.
- **Valori:** dopo 12 cicli di lr10, 172.243 registri e 9.773 memorie uguali al chip; 49 milioni di effetti uguali al modello, ognuno al ciclo giusto (MISURATO).
- **Velocità sul circuito:** **2.152 cicli** della scheda per ogni ciclo di lr10, esattamente quelli promessi dal compilatore, senza una pausa dopo il primo (MISURATO in simulazione). A 250 MHz sono **5,8 volte Verilator**; per 5,5 volte servono 236 MHz; ai 229,9 MHz visti finora con un'altra forma sono 5,35 (STIMATO: il clock è un'ipotesi).
- **Posto:** 306 core e la corsia ci stanno in una FPGA, sotto il 90% di tutto (STIMATO, due conti indipendenti).
- **Clock:** la corsia non è il pezzo più lento, lo è ancora il core (STIMATO).
- **Con la corsia spenta non cambia niente** di quello che c'era, tranne una correzione voluta.

**Che cosa non dice:** il clock vero e il posto vero. Li dice solo la sintesi con Vivado, che costa e vuole un sì di Mirco.

## 1. lr10 intero sul circuito
`lab/rtl-fpga/lane-circuit/lr10_chip.py`, programma del compilatore vero (`../multi-fpga/`), 18 × 17 core a 5 stadi, viaggio fra le FPGA di 2.032 cicli.

| Corsa (`results/lr10-chip.txt`) | Esito, MISURATO |
| --- | --- |
| 4 cicli di lr10, ingressi nuovi a ogni ciclo | uscite, registri e memorie uguali al chip dopo 1 e dopo 4 |
| 12 cicli, gli ultimi 11 a ingressi fermi (come lavora lr10) | uguali al chip; ogni ciclo in più costa 2.152 cicli della scheda, 0 pause dopo il primo |
| scambio più lungo fra le FPGA | 2.240 cicli; il programma ne tollera 2.600 |
| memoria e tempo della prova | 6,3 GB, 26 minuti |

Il conto delle volte è in `speed.py`. Il programma provato non è il più corto che abbiamo: con altri semi il compilatore arriva a 2.046 cicli (`../multi-fpga/RISULTATI.md`).
Con ingressi nuovi a ogni ciclo, spediti dall'host con lo stesso viaggio di 2.032 cicli, le pause ci sono. lr10 non ne ha bisogno: il suo programma sta nella memoria del chip.

Ogni ciclo di ogni FPGA è confrontato con il modello; uscite, registri e memorie con l'interprete del chip, che del programma non sa niente. Registri di partenza a caso.
- Il chip e il programma non sono nel repository, perché quel Verilog non ha licenza: la prova gira nel container, non su GitHub.
- Gli zeri delle memorie locali non passano dalla porta dell'host (10 milioni di scritture per FPGA); tutto il resto sì.
- **Un primo tentativo dava un registro diverso.** Era la prova: metteva i registri di partenza senza le copie nelle cassette delle altre FPGA, che il contratto chiede (ISA §6.3). Rifatta con il deposito del contratto. Il circuito non è cambiato.

## 2. Prove
| # | Che cosa | Esito (MISURATO) |
| --- | --- | --- |
| T0 | corsia spenta | rete di Yosys identica, cella per cella, su 3 pezzi (macchina 2 × 2 e 3 × 2, ponte), tolta la correzione della raccolta; prove vecchie: @VECCHIE@ |
| T1, T2, T4 | programmi a caso, fitti, host, reset, caricamenti, errori | **@P5@ casi, 0 sbagliati** |
| | numeri di core e incroci fino a 2.047 core | dentro i casi qui sopra |
| T3 | programmi del compilatore vero, 1-8 FPGA | **@C5@ programmi, 0 sbagliati**, zero pause dopo il primo ciclo |
| T5 | la CL intera, caricata e letta dal ponte | @CL5@ programmi, 0 sbagliati |
| T6 | guasti messi apposta, uno alla volta | **119 su 119 visti**; 4 cambi senza effetto dichiarati in `faults5.py`, con il motivo |
| T7 | lr10 intero, 8 FPGA | uguale (§1). Il piano ne chiedeva una sola |

## 3. Posto (STIMATO con Yosys)
`space.py`, `results/space.txt`. Due strade: la somma dei pezzi, e la retta che passa per macchine intere piccole. Percentuali di quello che la shell di AWS lascia libero.
| 306 core e corsia | LUT, strada 1 | LUT, strada 2 | Block RAM | URAM |
| --- | --- | --- | --- | --- |
| cassette in Block RAM, coda da 512 | 83,9% | 83,7% | 90,0% (1.479 su 1.644) | 77,5% |
| cassette in LUT, coda da 256 | 87,0% | 88,2% | 80,7% | 77,5% |

- La corsia con i due incroci prende 80.700 LUT (7,8%) e 8 URAM. Gli incroci da soli sono 55.000, più dei 40.000 previsti.
- **Il margine è poco:** in una forma le Block RAM sono esattamente alla soglia, nell'altra le LUT sono a 2 punti. Una FPGA così piena rende più difficile il clock. Se non basta: incroci su misura del programma, o meno core.

## 4. Clock (STIMATO con Yosys)
`clock_yosys.py`, `results/clock-yosys.txt`. Percorso più lungo in ns, con tre valori di filo a ogni passaggio. Regola del piano: nessun pezzo nuovo più lento del core.
| Pezzo | 0,2 | 0,3 | 0,4 |
| --- | --- | --- | --- |
| core a 5 stadi, il metro | 4,72 | 5,42 | 6,12 |
| `corsia.v`, il solo percorso dei dati, già misurato con Vivado | 4,08 | 4,88 | 5,68 |
| corsia | 3,78 | 4,48 | 5,18 |
| dai core alla corsia, 306 | 2,43 | 3,23 | 4,03 |
| dalla corsia ai core, 18 × 17 | 2,13 | 2,83 | 3,53 |
| percorsi nuovi nella macchina intera | 3,78 | 4,48 | 5,53 |

Passa. Vuol dire "non peggiora il core", **non** "fa 250 MHz". I fili lunghi fra la corsia e i core lontani Yosys non li vede.

## 5. Che cosa si è trovato per strada
- **Raccolta con zero passi:** poteva partire da sola quando si carica un secondo programma senza reset. Difetto già noto dal 23/12, ora corretto, con la prova.
- **Il nodo della rete con 18 colonne** ha un percorso lento: passato al lavoro sui 250 MHz.

## 6. Limiti
- Nessuna corsa di Vivado con la corsia.
- Il programma dell'host accetta ancora solo programmi senza corsia (`host-v4/src/check.c`): va esteso prima di usarla su una FPGA vera.
- La corsia si accende con `FNX4_LANE 1` in `fnx4_sizes.vh`: oggi è spenta. Gli script della sintesi piccola (`small-cl/`) non hanno ancora i suoi file.
- Programmi con memorie già piene (immagini): il caricatore della corsia li rifiuta, come quello di oggi.

## 7. Revisioni
- Piano: `gstack/01`, revisore esterno `gstack/01b`: 0 critici, 1 alto, 6 medi, 6 bassi, corretti.
- Circuito: `gstack/02`, revisore esterno `gstack/02b`: 0 critici, 0 alti, 1 medio, 3 bassi, corretti.
- Risultati: `gstack/03b`: @REV3@
