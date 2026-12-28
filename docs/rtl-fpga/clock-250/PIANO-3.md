# Istruzioni più ricche nel circuito vero, poi il percorso `lv` (28/12/2026)

## Cosa ha verificato / cosa NON ha verificato
- **MISURATO prima, in altri fogli:** il ciclo di lr10 scende da 2.064 a 1.856 (`../rich-instructions/RISULTATI.md`); i bit delle istruzioni sono uguali nel modello e in una bozza del circuito, su 284 programmi (`MODELLO-E-COMPILATORE.md`).
- **NON provato:** quella bozza sul core diviso di `RISULTATI.md` punto 4. Le righe del passo sono le stesse, il posto è un altro. È lo scopo di questo piano.
- **STIMATO con Yosys:** ns e spazio. Il clock vero lo dice solo una sintesi, a pagamento: qui non parte.

**Perché.** Con 1.856 cicli per il 5,5× bastano circa 204 MHz invece di 227 (CALCOLO, 109,8 kHz × cicli). **Vale se lo scambio fra le FPGA dura 1.919 cicli:** sul circuito se ne sono visti 2.240, e con il programma che li sopporta lr10 oggi fa 2.152 cicli, cioè 236 MHz (`../lane-circuit/RISULTATI.md`). Il guadagno vero è quello contro 2.152, e non è mai stato misurato: è la prova 5. I core a 64 core si fermavano a 229,9 MHz (sintesi del 24/12): il margine passa da quasi niente a circa un decimo.

## 1. La porta: lo spazio, prima di tutto il resto
Core e corsia con il passo, più il nodo nuovo, contati insieme per la prima volta (`lab/rtl-fpga/clock-250/space_step.py`, i due modi e i pezzi di `rich-instructions/space.py`).
**Regola, scritta prima dei numeri interi:** si va avanti se almeno una forma che i comandi sanno già chiedere, con 306 core e la corsia e le memorie di lr10, sta entro il 90% di LUT, Block RAM e URAM in tutti e due i modi. Se no ci si ferma e si dice.
*Già visto quando la regola è stata scritta:* il core da solo con la cassetta nelle LUT, 2.343 LUT (2.283 senza memoria), e la corsia, 27.211. Il 90% è la soglia di sempre, non è stato scelto adesso.

## 2. Il passo nel core e nella corsia
| Dove | Che cosa |
| --- | --- |
| `core-v4/rtl/fnx4_core.sv`, solo con `SPLIT` (5 stadi o più) | parola di programma di 72 bit, una riga di URAM; il passo fra `rd` e `v`, nel ciclo in cui si leggono i registri; porta dell'host di 64 bit: prima i bit 71:64, con il bit 17 dell'indirizzo, poi i bit 63:0 |
| `lane-circuit/rtl/fnx5_lane.sv` | il passo in t+2, il calcolo in t+3, lo stadio che oggi è vuoto; `LF` resta 4 e deve essere almeno 4 |

- **Un programma di oggi non cambia di un ciclo né di un valore.** Se l'host non scrive i bit alti, sono 0.
- **Con 3 e 4 stadi il core resta quello di prima**, cella per cella (`same_core.py`). La bozza non lo garantisce: la parola è di 72 bit anche nella coda e nella testa, e i registri `high` e `q_high` ci sono anche lì. Un core così ignora il passo: contratto, modello e compilatore ora chiedono almeno 5 stadi (prima 4).
- **Un caricamento rotto a metà non sporca quello dopo, se in mezzo c'è un reset** (l'host carica sempre dopo un reset: `host-v4/src/backend.c`). Senza reset i bit alti lasciati a metà vanno nella prossima parola scritta in quel core. I bit alti aspettano la metà bassa in un registro del core, che il reset non tocca. Durante il reset la macchina manda a ogni core una lettura, che lo azzera (`fnx4_macchina.sv`).
- **Prima gli strumenti:** `space.py` e `rich_circuits.py` prendevano il circuito da `circuit.write_machine`, che qui si ferma perché le righe sono cambiate. Ora prende i file veri.
- **Non si tocca** il programma host in C: un programma con `isa` = 6 lì resta rifiutato.

Scartate: *copiare `circuit.write_machine` nel circuito*, perché calcola in t+2 su un core che non è più quello; *un parametro per accendere il passo*, perché raddoppia le forme da provare e la parola è comunque di 72 bit nella URAM.

## 3. Il percorso `lv` di `fnx4_passo.sv`
Oggi, nello stesso ciclo: voce dell'agenda, scelta fra 64 lotti, decisione, indirizzo nuovo, lettura dell'agenda. È 4,53 / 5,73 / 6,93 ns nel circuito intero, il più lento rimasto.
Idea: tenere già pronta la voce dopo, e tenere in un registro per ogni lotto le due risposte che servono ("c'è una copia", "c'è posto"). La decisione allora sceglie solo fra due registri. **Nessun ciclo cambia:** il passo nuovo e quello di prima si mettono uno accanto all'altro e si confrontano a ogni ciclo.
È un commit a parte: se non riesce, il punto 2 resta.

## 4. Prove, e quando va bene
| | Prova | Va bene se |
| --- | --- | --- |
| 1 | `core_beside.py`: core nuovo e di prima, programmi di oggi, 5, 6, 7 e 14 stadi | 0 differenze, guasti visti |
| 2 | `same_core.py`: 3 e 4 stadi | stesse reti |
| 3 | `rich_circuits.py` sui file veri: programmi con il passo, core e corsia, contro il modello | 0 differenze, tutte le forme del passo capitate |
| 4 | gli stessi con un guasto alla volta nel passo, core, corsia e porta dell'host; prima si riscrivono i guasti che cercano righe cambiate | tutti visti, nessuno tolto |
| 4b | bit alti: scritti, riletti, lasciati a metà e poi reset, metà bassa da sola | la parola è quella giusta; guasti visti |
| 5 | lr10 compilato con le istruzioni nuove e **uno scambio di 2.600**, come quello di oggi, sul circuito in Verilator | stessi valori del chip, 0 pause dopo il primo ciclo a ingressi fermi; cicli confrontati con 2.152 |
| 6 | `space_step.py`; `paths.py` e la corsia da sola | §1; core entro 3,80 / 4,50 / 5,20 ns, corsia entro 3,80 / 4,50 / 5,55 (i limiti di `PIANO-2.md`) |
| 7 | passo nuovo e di prima fianco a fianco, guasti compresi: agende da 0, 1, 2, 3 e 256 voci, Q da 1 a 4, più voci di fila sullo stesso lotto, corse rotte dal reset, ripartenze; percorso | 0 differenze; `lv` non è più il primo, e il circuito intero scende sotto 5,73 a 0,3 ns |
| 8 | le liste: `fault_texts.py`, `make_rtl.py`, `rapporti.tcl`, LUT in `fai_aws.py`; poi le righe corte di `after-graft.txt` che guardano i file cambiati, e le 32 lunghe | tutto passa. Le 12 di `stuck.py` danno sempre errore quando il circuito cambia: la lista si rifà con `--merge ... --write` |

Ordine: 1-2, 3-4, 6 per il core; poi 7; poi 5 e 8 una volta sola, a circuito fermo. **Le 32 righe lunghe durano da 2 a più di 5 ore l'una: con 4 macchine sono da 16 a 40 ore.** Partono per ultime. **Macchine GitHub: al più 4**, con un file mio (`.github/workflows/clock-step.yml`), zero dopo le 23 se il core non ha finito. I log si salvano appena una corsa finisce.

## 5. Che cosa non si fa
Nessuna sintesi, nessuna spesa. Niente su `claude/agenti` finché l'altro account non ha chiuso i 106 guasti. Niente sul caricatore dell'host.
