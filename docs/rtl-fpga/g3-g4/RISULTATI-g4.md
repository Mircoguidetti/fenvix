# G4: il guscio contro Verilator sui 3 chip della fase 1, con P0 e P1 (25/12/2026)

Definizione: `PIANO-v4.md`, fase 5, righe G4, P0 e P1. Codice: `lab/rtl-fpga/g4/`.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato (MISURATO):** sui 3 chip il guscio dà le stesse uscite del chip in Verilator 5.054 a ogni ciclo; P0 e P1 passano su tutti e tre.
- **NON verificato:** il guscio in un simulatore diverso da Verilator (serve P2/P3: slang legge il testo, non lo esegue); i due Rocket divisi su più FPGA (PicoRV32 su 2 sì, `prova_pico.sh`); un banco UVM sui Rocket (è U5); il reset asincrono fra due fronti (è N5); il confronto di `genera.py` a ingressi a caso sui Rocket (`--senza-confronto`: per loro la prova è un solo programma, corso due volte, più il traffico a caso sulle porte; su PicoRV32 invece è fatto); il valore dei bit d'uscita che nella prova non cambiano mai (limite 6).

## Risultato
| Chip | Cicli | Uscite confrontate | Diverse | Programma di prova |
|---|---|---|---|---|
| PicoRV32 | 621.533 | tutte a ogni fronte; le 5 `mem_la_*`, che sono logica, anche 2 unità dopo e a metà ciclo; impronte di tutta la corsa (`g1-g2/prova_pico.sh`) | 0 | giusto; passa anche il banco UVM |
| Rocket piccolo (32 bit, `FnxTinyProvaConfig`) | 21.532 | tutte, 2 impronte per ciclo in un file: prima del fronte, e a metà ciclo mentre gli ingressi si capovolgono | 0 righe | giusto 2 volte (con un secondo reset in mezzo) |
| Rocket grande (64 bit, `FnxDefaultProvaConfig`) | 24.122 | come sopra | 0 righe | giusto 2 volte |

Le corse sono in `lab/rtl-fpga/g4/risultati/` (`piccolo.txt`, `grande.txt`, `pico.txt`).

Errori messi apposta nei due Rocket, tutti trovati:
| Errore | Rocket piccolo, cicli diversi | Rocket grande, cicli diversi |
|---|---|---|
| guscio in ritardo di un ciclo | 21.347, il programma non finisce | 23.967, il programma non finisce |
| un bit di un indirizzo, sbagliato nel solo ciclo 3000 | 2 righe, quelle di quel ciclo | 2 righe, quelle di quel ciclo |
| il chip non legge mai dalle periferiche | 21.287 | 23.879 |
| `mem_r_valid` letto una volta per ciclo invece che sempre | non c'è la porta | 23.313, solo nella seconda impronta |

| Controllo | PicoRV32 | Rocket piccolo | Rocket grande |
|---|---|---|---|
| P0, slang 9.1.0: errori / funzioni di sistema sconosciute | 0 / 0 | 0 / 0 | 0 / 0 |
| P1, nomi di Verilator nella libreria | nessuno | nessuno | nessuno |

P1 è stato provato prima su due librerie: quella con il solo `svdpi.h` passa, quella che chiama `Verilated::time()` è fermata. La libreria del guscio non chiede nemmeno una funzione DPI al simulatore.

## Come
- **Porte dei Rocket:** il modulo della fase 1 ha le memorie dentro e come uscita una costante, quindi dalle porte non si vede niente. `FnxRocketPorte.scala` è un modulo nuovo con le stesse configurazioni e con i bus sulle porte: memoria (solo il grande), periferiche e porta d'ingresso. Il banco (`tb_rocket.sv`) ha le memorie AXI con attese a caso, legge e scrive il chip dalla porta d'ingresso (memoria, ROM e, passando per il chip, periferiche), cambia le interruzioni e dà un secondo reset.
- **Uscite:** nei due Rocket tutte le uscite sono logica dopo i registri, cioè G3. La parte calcolata nel guscio è 111 operazioni su 10.346 nel piccolo e 1.139 su 28.422 nel grande.
- **Uscite che dipendono da ingressi dello stesso ciclo:** a metà di ogni ciclo il banco capovolge gli ingressi, un tipo alla volta (`ready`, `valid`, `id`, dati, risposte, richieste, interruzioni) e poi tutti insieme, meno clock e reset. Nel grande un'uscita cambia in 23.314 cicli su 24.122, quasi sempre per `mem_r_valid` e in 7 cicli per `mem_r_bits_id`. Nella logica delle uscite entrano anche `mem_b_valid` e `mem_b_bits_id`, ma nella prova da soli non cambiano mai un'uscita, nemmeno nel chip: un errore su quei due non si vedrebbe. Nel piccolo nessuna uscita dipende da un ingresso dello stesso ciclo. Il guscio fa lo stesso del chip.
- **P0:** a slang si dice qual è il modulo in cima (il chip) e si dà `+define+FNX_OTHER_SIMULATOR`. Senza il modulo in cima, PicoRV32 dà 7 errori voluti: i segnaposto dei moduli interni, che esistono per fermare chi li usa. Un cliente deve fare tutte e due le cose.

## Limiti trovati
1. **Rocket dal solo Verilog non si converte su questa macchina.** Il convertitore stampa tutto il circuito prima di ogni passaggio (`converti.py`, `--mlir-print-ir-before-all`) e sul piccolo ha riempito la memoria (visti più di 14 GB, misura non salvata). MISURATO (`misura_testo_convertitore.sh`): il solo testo stampato è fra 300 e 650 MB dopo 100 secondi (2 corse, 42 e 99 stampe da circa 7 MB; dipende da quanto è occupata la macchina), e non aveva finito; il convertitore ne usa soltanto la prima. È lo stesso difetto già scritto nel piano per la UART di OpenTitan. Qui il FNX-IR viene dal FIRRTL, come in fase 1 (15 e 22 secondi), e `genera.py` riceve FNX-IR e Verilog. **Un cliente dà Verilog:** la correzione del convertitore serve prima di un chip vero di questa misura; è un file di un altro lavoro.
2. **Reset asincrono:** Rocket ha 2 moduli con `posedge reset`; `genera.py` si ferma (N5). Il guscio è fatto dallo stesso Verilog con quei 2 blocchi letti al fronte (`chip_sync.sv`). Il confronto è con il chip originale: con questo banco i due danno le stesse righe a ogni ciclo.
3. **Indice del banco dei registri di Rocket** (5 bit su 31 parole): il convertitore avvisa che può uscire (H6). In fase 1 era già accettato. Con `--fnx` `genera.py` non riceve il rapporto del convertitore, quindi qui l'avviso si legge in `src.log`, non nel guscio.
4. **P0 e le macro:** su PicoRV32 P0 aveva trovato 22 errori: i confronti fra le macro del chip e quelle del banco usano stringhe con tre virgolette (IEEE 1800-2023) e leggono dei nomi prima della riga che li dichiara, e altri simulatori possono rifiutare le due cose. Ora con `+define+FNX_OTHER_SIMULATOR` quei confronti non ci sono: con un altro simulatore **una macro del chip cambiata dal banco non viene scoperta**. Una macro che il banco definisce e che il chip controlla con `ifdef` ferma ancora. In Verilator non cambia niente. Deciso da Claude, da rivedere in P2.
5. **`genera.py` è lento:** 3 minuti su PicoRV32, 6,5 sul Rocket piccolo e 15 sul grande (gli ultimi due con altri lavori sulla macchina), quasi tutti nella scelta di `k` del compilatore.
6. **Bit che non cambiano mai nella prova:** 95 bit d'uscita su 288 nel piccolo e 167 su 488 nel grande (l'elenco esce alla fine di `prova_g4.sh`). Sono quasi tutti campi fissi dei bus (`lock`, `cache`, `qos`, `burst`, `resp`), bit alti degli indirizzi e delle lunghezze, e 4 segnali sempre pronti (`mmio_b_ready`, `mmio_r_ready`, `front_aw_ready`, `front_w_ready`). Di questi la prova dice solo che il valore fisso è lo stesso.

## Revisioni
| Giro | gstack (`review` completa, tutti gli specialisti) | Revisore esterno | Correzioni |
|---|---|---|---|
| 1 | NON PULITO: 0 CRITICO, 1 ALTO, 4 MEDIO, 4 BASSO (`gstack/11`) | NON PULITO: 0 CRITICO, 1 ALTO, 3 MEDIO, 3 BASSO (`gstack/12`) | ALTO, lo stesso per tutti e due: `prova_g4.sh` poteva leggere i file di una corsa vecchia se il guscio non si costruiva (le corse consegnate erano buone, rifatte da tutti e due). Ora li cancella e controlla ogni codice d'uscita. MEDI: il banco capovolge tutti gli ingressi, un tipo alla volta, e legge le periferiche; due errori apposta in più; PicoRV32 rifatto sul codice finale, P0 e P1 su quello stesso guscio; limiti scritti. BASSI: corretti |

## Rifare
```
bash lab/rtl-fpga/installa.sh; bash lab/rtl-fpga/installa-rocket.sh     # Maven può rispondere 429: rilanciare
bash lab/rtl-fpga/g4/prova_g4.sh /tmp/piccolo small
bash lab/rtl-fpga/g4/prova_g4.sh /tmp/grande big
bash lab/rtl-fpga/g1-g2/prova_pico.sh /tmp/pico
/home/claude/venv-slang/bin/python -I lab/rtl-fpga/g4/prova_slang.py picorv32 /tmp/pico/gen/guscio_picorv32.sv
bash lab/rtl-fpga/g4/prova_simboli.sh /tmp/p1 /tmp/pico/gen
```
