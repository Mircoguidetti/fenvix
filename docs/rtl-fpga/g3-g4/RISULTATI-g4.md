# G4: il guscio contro Verilator sui 3 chip della fase 1, con P0 e P1 (25/12/2026)

Definizione: `PIANO-v4.md`, fase 5, righe G4, P0 e P1. Codice: `lab/rtl-fpga/g4/`.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato (MISURATO):** sui 3 chip il guscio dà le stesse uscite del chip in Verilator 5.054 a ogni ciclo; P0 e P1 passano su tutti e tre.
- **NON verificato:** il guscio in un simulatore diverso da Verilator (serve P2/P3: slang legge il testo, non lo esegue); i due Rocket divisi su più FPGA (PicoRV32 su 2 sì, `prova_pico.sh`); un banco UVM sui Rocket (è U5); il reset asincrono fra due fronti (è N5).

## Risultato
| Chip | Cicli | Uscite confrontate | Diverse | Programma di prova |
|---|---|---|---|---|
| PicoRV32 | 621.533 | tutte, con l'impronta di tutta la corsa: a ogni fronte, 2 unità dopo e a metà ciclo (`g1-g2/prova_pico.sh`) | 0 | giusto; passa anche il banco UVM |
| Rocket piccolo (32 bit, `FnxTinyProvaConfig`) | 21.527 | tutte, 2 impronte per ciclo in un file | 0 righe | giusto 2 volte (con un secondo reset in mezzo) |
| Rocket grande (64 bit, `FnxDefaultProvaConfig`) | 24.300 | come sopra | 0 righe | giusto 2 volte |

Errori messi apposta nei due Rocket: il guscio in ritardo di un ciclo è trovato (21.336 e 23.970 cicli diversi, il programma non finisce); un bit solo di un indirizzo, sbagliato nel solo ciclo 3000, è trovato e cambia solo le due righe di quel ciclo.

| Controllo | PicoRV32 | Rocket piccolo | Rocket grande |
|---|---|---|---|
| P0, slang 9.1.0: errori / funzioni di sistema sconosciute | 0 / 0 | 0 / 0 | 0 / 0 |
| P1, nomi di Verilator nella libreria | nessuno | nessuno | nessuno |

P1 è stato provato prima su due librerie: quella con il solo `svdpi.h` passa, quella che chiama `Verilated::time()` è fermata. La libreria del guscio non chiede nemmeno una funzione DPI al simulatore.

## Come
- **Porte dei Rocket:** il modulo della fase 1 ha le memorie dentro e come uscita una costante, quindi dalle porte non si vede niente. `FnxRocketPorte.scala` è un modulo nuovo con le stesse configurazioni e con i bus sulle porte: memoria (solo il grande), periferiche e porta d'ingresso. Il banco (`tb_rocket.sv`) ha le memorie AXI con attese a caso, legge e scrive il chip dalla porta d'ingresso, cambia le interruzioni e dà un secondo reset.
- **Uscite:** nei due Rocket tutte le uscite sono logica dopo i registri, cioè G3. La parte calcolata nel guscio è 111 operazioni su 10.346 nel piccolo e 1.139 su 28.422 nel grande.
- Nessuna uscita dei Rocket dipende dai `ready` dello stesso ciclo (il banco li capovolge a metà ciclo: 0 cicli con un'uscita diversa, nel chip e nel guscio). Quel caso è coperto da PicoRV32 e dai casi fissi di G3.

## Limiti trovati
1. **Rocket dal solo Verilog non si converte su questa macchina.** Il convertitore stampa tutto il circuito prima di ogni passaggio (`converti.py`, `--mlir-print-ir-before-all`) e supera i 14 GB già sul piccolo. È lo stesso difetto già scritto nel piano per la UART di OpenTitan. Qui il FNX-IR viene dal FIRRTL, come in fase 1 (15 e 22 secondi), e `genera.py` riceve FNX-IR e Verilog. **Un cliente dà Verilog:** la correzione del convertitore serve prima di un chip vero di questa misura; è un file di un altro lavoro.
2. **Reset asincrono:** Rocket ha 2 moduli con `posedge reset`; `genera.py` si ferma (N5). Il guscio è fatto dallo stesso Verilog con quei 2 blocchi letti al fronte (`chip_sync.sv`). Il confronto è con il chip originale: con questo banco i due danno le stesse righe a ogni ciclo.
3. **Indice del banco dei registri di Rocket** (5 bit su 31 parole): il convertitore avvisa che può uscire (H6). In fase 1 era già accettato. Con `--fnx` `genera.py` non riceve il rapporto del convertitore, quindi qui l'avviso si legge in `src.log`, non nel guscio.
4. **P0 e le macro:** su PicoRV32 P0 aveva trovato 22 errori: i confronti fra le macro del chip e quelle del banco usano stringhe con tre virgolette (IEEE 1800-2023), che altri simulatori possono rifiutare. Ora con `+define+FNX_OTHER_SIMULATOR` quei confronti non ci sono: con un altro simulatore **una macro del chip cambiata dal banco non viene scoperta**. Una macro che il banco definisce e che il chip controlla con `ifdef` ferma ancora. In Verilator non cambia niente. Deciso da Claude, da rivedere in P2.
5. **`genera.py` è lento:** 3 minuti su PicoRV32, 6,5 sul Rocket piccolo e 15 sul grande (gli ultimi due con altri lavori sulla macchina), quasi tutti nella scelta di `k` del compilatore.

## Rifare
```
bash lab/rtl-fpga/installa.sh; bash lab/rtl-fpga/installa-rocket.sh     # Maven può rispondere 429: rilanciare
bash lab/rtl-fpga/g4/prova_g4.sh /tmp/piccolo small
bash lab/rtl-fpga/g4/prova_g4.sh /tmp/grande big
bash lab/rtl-fpga/g1-g2/prova_pico.sh /tmp/pico
/home/claude/venv-slang/bin/python -I lab/rtl-fpga/g4/prova_slang.py picorv32 /tmp/pico/gen/guscio_picorv32.sv
bash lab/rtl-fpga/g4/prova_simboli.sh /tmp/p1 /tmp/pico/gen
```
