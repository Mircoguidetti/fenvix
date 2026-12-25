# G4: il guscio contro Verilator sui 3 chip della fase 1, con P0 e P1 (25/12/2026)

Definizione: `PIANO-v4.md`, fase 5, righe G4, P0 e P1. Codice: `lab/rtl-fpga/g4/`.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato (MISURATO):** sui 3 chip il guscio dà le stesse uscite del chip in Verilator 5.054 a ogni ciclo; P0 e P1 passano su tutti e tre.
- **NON verificato:** il guscio in un simulatore diverso da Verilator (serve P2/P3: slang legge il testo, non lo esegue); i due Rocket divisi su più FPGA (PicoRV32 su 2 sì, `prova_pico.sh`); un banco UVM sui Rocket (è U5); il reset asincrono fra due fronti (è N5); il confronto di `genera.py` a ingressi a caso sui Rocket (`--senza-confronto`: per loro la prova è un solo programma, corso due volte, più il traffico a caso sulle porte; su PicoRV32 invece è fatto); quello che la prova dei Rocket non può vedere (limite 6); gli `assert` del chip, che nel guscio non ci sono (limite 7).

## Risultato
| Chip | Cicli | Uscite confrontate | Diverse | Programma di prova |
|---|---|---|---|---|
| PicoRV32 | 621.533 | tutte a ogni fronte; le 5 `mem_la_*`, che sono logica, anche 2 unità dopo e a metà ciclo; impronte di tutta la corsa (`g1-g2/prova_pico.sh`) | 0 | giusto; passa anche il banco UVM |
| Rocket piccolo (32 bit, `FnxTinyProvaConfig`) | 21.540 | tutte, 2 impronte per ciclo in un file: prima del fronte, e a metà ciclo mentre gli ingressi si capovolgono | 0 righe | giusto 2 volte (con un secondo reset in mezzo) |
| Rocket grande (64 bit, `FnxDefaultProvaConfig`) | 24.215 | come sopra | 0 righe | giusto 2 volte |

Le corse sono in `lab/rtl-fpga/g4/risultati/` (`piccolo.txt`, `grande.txt`, `pico.txt`).

Errori messi apposta nei due Rocket, tutti trovati:
| Errore | Rocket piccolo, cicli diversi | Rocket grande, cicli diversi |
|---|---|---|
| guscio in ritardo di un ciclo | 21.291, il programma non finisce | 24.065, il programma non finisce |
| un bit di un indirizzo, sbagliato nel solo ciclo 3000 | 2 righe, quelle di quel ciclo | 2 righe, quelle di quel ciclo |
| il chip non legge mai dalle periferiche | 21.034 | 23.310 |
| `mem_r_valid` letto una volta per ciclo invece che sempre | non c'è la porta | 23.816, solo nella seconda impronta |

| Controllo | PicoRV32 | Rocket piccolo | Rocket grande |
|---|---|---|---|
| P0, slang 9.1.0: errori / funzioni di sistema sconosciute | 0 / 0 | 0 / 0 | 0 / 0 |
| P1, nomi di Verilator nella libreria | nessuno | nessuno | nessuno |

P1 è stato provato prima su due librerie: quella con il solo `svdpi.h` passa, quella che chiama `Verilated::time()` è fermata. La libreria del guscio non chiede nemmeno una funzione DPI al simulatore.

## Come
- **Porte dei Rocket:** il modulo della fase 1 ha le memorie dentro e come uscita una costante, quindi dalle porte non si vede niente. `FnxRocketPorte.scala` è un modulo nuovo con le stesse configurazioni e con i bus sulle porte: memoria (solo il grande), periferiche e porta d'ingresso. Il banco (`tb_rocket.sv`) ha le memorie AXI con attese a caso, legge e scrive il chip dalla porta d'ingresso (memoria, ROM e, passando per il chip, periferiche), cambia le interruzioni e dà un secondo reset.
- **Uscite:** nei due Rocket tutte le uscite sono logica dopo i registri, cioè G3. La parte calcolata nel guscio è 111 operazioni su 10.346 nel piccolo e 1.139 su 28.422 nel grande.
- **Uscite che dipendono da ingressi dello stesso ciclo:** a metà di ogni ciclo il banco capovolge gli ingressi, un tipo alla volta (`ready`, `valid`, `id`, dati, risposte, richieste, interruzioni) e poi tutti insieme, meno clock e reset. Nel grande un'uscita cambia in 23.817 cicli su 24.215, quasi sempre per `mem_r_valid` (un ciclo solo per `mem_r_bits_id`). Nella logica delle uscite entrano anche `mem_b_valid` e `mem_b_bits_id`, ma in questa corsa, a metà ciclo, non cambiano un'uscita, nemmeno nel chip: un errore su quei due, a metà ciclo, non si vedrebbe. Nel piccolo nessuna uscita dipende da un ingresso dello stesso ciclo. Il guscio fa lo stesso del chip.
- **Traffico dalla porta d'ingresso:** letture e scritture legali di 1, 2, 4 o 8 byte e di 1-4 parole, con i tre tipi di `burst` (INCR, FIXED, WRAP), scritture anche di una parte dei byte, attributi a caso, risposte d'errore dalle periferiche e dalla memoria; nel grande legge tutti i 64 KB, così la cache riscrive in memoria righe intere.
- **Quali ingressi guarda la prova** (`prova_ingressi.py`, MISURATO): sullo stesso chip e banco si blocca un bit d'ingresso alla volta, prima a 0 e poi a 1; se le uscite non cambiano, un guscio con quel bit bloccato passerebbe. Si vedono in tutti e due i modi 223 bit su 293 nel piccolo e 273 su 375 nel grande. Gli altri sono elencati uno per uno alla fine delle corse e raccontati nel limite 6.
- **P0:** a slang si dice qual è il modulo in cima (il chip) e si dà `+define+FNX_OTHER_SIMULATOR`. Senza il modulo in cima, PicoRV32 dà 7 errori voluti: i segnaposto dei moduli interni, che esistono per fermare chi li usa. Un cliente deve fare tutte e due le cose.

## Limiti trovati
1. **Rocket dal solo Verilog non si converte su questa macchina.** Il convertitore stampa tutto il circuito prima di ogni passaggio (`converti.py`, `--mlir-print-ir-before-all`) e sul piccolo ha riempito la memoria (visti più di 14 GB, misura non salvata). MISURATO (`misura_testo_convertitore.sh`): il solo testo stampato è fra 300 e 650 MB dopo 100 secondi (2 corse, 42 e 99 stampe da circa 7 MB; dipende da quanto è occupata la macchina), e non aveva finito; il convertitore ne usa soltanto la prima. È lo stesso difetto già scritto nel piano per la UART di OpenTitan. Qui il FNX-IR viene dal FIRRTL, come in fase 1 (misure della fase 1: 15 e 22 secondi), e `genera.py` riceve FNX-IR e Verilog. **Un cliente dà Verilog:** la correzione del convertitore serve prima di un chip vero di questa misura; è un file di un altro lavoro.
2. **Reset asincrono:** Rocket ha 2 moduli con `posedge reset`; `genera.py` si ferma (N5). Il guscio è fatto dallo stesso Verilog con quei 2 blocchi letti al fronte (`chip_sync.sv`). Il confronto è con il chip originale: con questo banco i due danno le stesse righe a ogni ciclo.
3. **Indice del banco dei registri di Rocket** (5 bit su 31 parole): il convertitore avvisa che può uscire (H6). In fase 1 era già accettato. `genera.py` ora riceve il rapporto del convertitore (`--rapporto`): l'avviso è nel resoconto e in testa al guscio.
4. **P0 e le macro:** su PicoRV32 P0 aveva trovato 22 errori: i confronti fra le macro del chip e quelle del banco usano stringhe con tre virgolette (IEEE 1800-2023) e leggono dei nomi prima della riga che li dichiara, e altri simulatori possono rifiutare le due cose. Ora con `+define+FNX_OTHER_SIMULATOR` quei confronti non ci sono: con un altro simulatore **una macro del chip cambiata dal banco non viene scoperta**. Una macro che il banco definisce e che il chip controlla con `ifdef` ferma ancora. In Verilator non cambia niente. Deciso da Claude, da rivedere in P2.
5. **`genera.py` è lento:** 3 minuti su PicoRV32 (senza il confronto a ingressi a caso; circa 6 con il confronto e la versione a 2 FPGA), fra 6 e 8 sul Rocket piccolo e fra 11 e 15 sul grande (secondo gli altri lavori sulla macchina), quasi tutti nella scelta di `k` del compilatore.
6. **Quello che la prova dei Rocket non vede.** *Uscite:* 71 bit su 288 nel piccolo e 126 su 488 nel grande non cambiano mai (l'elenco in esadecimale è alla fine delle corse): campi fissi dei bus (`lock`, `qos`, parte di `burst` e `size`), bit alti di indirizzi e lunghezze, 2 bit di `id`, un bit di `resp`, e `mmio_b_ready`, `mmio_r_ready` (nel piccolo anche `front_w_ready`), sempre a 1. Di questi si sa solo che il valore fisso è lo stesso. *Ingressi* (bit per bit): 11 bit non cambiano mai un'uscita del chip, né a 0 né a 1: `front_aw_bits_lock`, `front_aw_bits_qos`, `front_ar_bits_lock`, `front_ar_bits_qos`, `front_w_bits_last`. Altri 59 nel piccolo e 91 nel grande si vedono in un modo solo. Bloccati a 0 non si vedono: i bit alti di `front_aw_bits_addr` e `front_ar_bits_addr` (il banco usa una parte sola degli indirizzi) e i 5 più bassi in lettura, i bit alti di `len` (il banco arriva a 4 parole) e di `size`, i 2 bit alti di `id` delle risposte delle periferiche, il bit 0 di `resp`, e nel grande 33 bit di `mem_r_bits_data`. Bloccati a 1 non si vedono le 2 interruzioni (il banco vede se mancano, non se restano accese) e, nel grande, un bit di `mem_b_bits_id`. Un guscio che sbagliasse solo uno di questi bit in quel modo passerebbe la prova.
7. **I controlli interni dei Rocket (`assert`) non ci sono nel guscio.** Il Verilog ne ha 75 nel piccolo e 371 nel grande; il FNX-IR nessuno. Con un banco sbagliato il chip si ferma con "Assertion failed" e il guscio va avanti: **un test che con il chip fallisce può passare con il guscio.** Trovato dal secondo giro, prima nessuno lo diceva. Ora `genera.py`, quando il FNX-IR viene da un file, conta nel Verilog quello che stampa, ferma, scrive file o chiama C o legge un file o un numero a caso (i `cover` no: senza `--coverage` o `--coverage-user` Verilator non li esegue; con quelle opzioni, un `cover` che stampa si perde senza messaggio) e si ferma lui, con l'elenco; va avanti solo con `--accetta-rapporto`, e allora l'elenco è nel resoconto e in testa al guscio (`prova_fnx.sh`). In G4 è accettato. Un chip dato solo in Verilog con un `assert` ferma già il convertitore. Far girare gli `assert` nel motore è un lavoro a parte (STIMATO nel piano, U4: 40-80 ore).

## Revisioni
| Giro | gstack (`review` completa, tutti gli specialisti) | Revisore esterno | Correzioni |
|---|---|---|---|
| 1 | NON PULITO: 0 CRITICO, 1 ALTO, 4 MEDIO, 4 BASSO (`gstack/11`) | NON PULITO: 0 CRITICO, 1 ALTO, 3 MEDIO, 3 BASSO (`gstack/12`) | ALTO, lo stesso per tutti e due: `prova_g4.sh` poteva leggere i file di una corsa vecchia se il guscio non si costruiva (le corse consegnate erano buone, rifatte da tutti e due). Ora li cancella e controlla ogni codice d'uscita. MEDI: il banco capovolge tutti gli ingressi, un tipo alla volta, e legge le periferiche; due errori apposta in più; PicoRV32 rifatto sul codice finale, P0 e P1 su quello stesso guscio; limiti scritti. BASSI: corretti |
| 2 | PULITO: 0 CRITICO, 0 ALTO, 4 MEDIO, 1 BASSO (`gstack/13`) | NON PULITO: 0 CRITICO, 1 ALTO, 1 MEDIO, 3 BASSO (`gstack/14`) | ALTO: gli `assert` persi in silenzio, limite 7. MEDI: 14 ingressi restavano fissi e il grande non scriveva mai righe di cache; il banco ora li muove, e una prova nuova (`prova_ingressi.py`) scollega un ingresso alla volta invece di fidarsi di un elenco fatto a mano; `prova_g4.sh` rifà il guscio se è cambiato qualcosa da cui viene; consegna di G1-G2 corretta. BASSI: corretti |
| 3 | NON PULITO: 0 CRITICO, 1 ALTO, 1 MEDIO, 4 BASSO (`gstack/15`) | NON PULITO: 0 CRITICO, 1 ALTO, 2 MEDIO, 3 BASSO (`gstack/16`) | ALTO, lo stesso per tutti e due e non nei Rocket: nella prova a caso di G3 (`fuzz_comb.py`) la classe `race` poteva nascondere un guscio sbagliato. I risultati di G4 sono stati confermati veri. Rifatta la classe, e aggiunta `prova_classi.py`, che mette errori apposta e controlla che nessuno si nasconda (la classe rifatta era ancora sbagliata: giro 4). MEDI e BASSI corretti: ingressi bloccati bit per bit, `burst` di tutti i tipi, più istruzioni contate da `genera.py` |
| 4 | PULITO: 0 CRITICO, 0 ALTO, 2 MEDIO, 2 BASSO (`gstack/17`) | PULITO: 0 CRITICO, 0 ALTO, 2 MEDIO, 3 BASSO (`gstack/18`) | MEDI, gli stessi per tutti e due, sempre nella classe `race`: per un errore di unità di tempo non scattava mai, e corretto quello avrebbe nascosto un guscio che aggiorna i registri con `=`. È il secondo giro sullo stesso punto, quindi metodo cambiato: **la classe non c'è più**, un caso così è `WRONG` e lo guarda una persona; `prova_classi.py` ha anche quell'errore. BASSI corretti: `$printtimescale`, un rapporto che manca o non si legge, la frase su `mem_r_bits_id`, `prova_classi.py` in `rifai_g12.sh` |
| 5 | PULITO: 0 CRITICO, 0 ALTO, 2 MEDIO, 4 BASSO (`gstack/19`) | PULITO: 0 CRITICO, 0 ALTO, 1 MEDIO, 3 BASSO (`gstack/20`) | MEDI, in due classi della prova a caso che c'erano già: `stop_run` accettava una fermata senza motivo o con righe sbagliate prima, `genera_stop` accettava un errore trovato dai controlli di `genera.py` o un errore di Python. Metodo cambiato: le due classi accettano solo i motivi scritti in un elenco, tutto il resto è un difetto da guardare; `prova_classi.py` prova tutte le classi. BASSI corretti: l'elenco delle istruzioni che `genera.py` conta viene ora dai tipi di Verilator che hanno un effetto, invece di crescere una alla volta (ne mancavano 13, nessuna nei Rocket); `classi` anche su GitHub; dove sono i comandi |

## Rifare
```
bash lab/rtl-fpga/installa.sh; bash lab/rtl-fpga/installa-rocket.sh     # Maven può rispondere 429: rilanciare
bash lab/rtl-fpga/g4/prova_g4.sh /tmp/piccolo small
bash lab/rtl-fpga/g4/prova_g4.sh /tmp/grande big
bash lab/rtl-fpga/g1-g2/prova_pico.sh /tmp/pico
/home/claude/venv-slang/bin/python -I lab/rtl-fpga/g4/prova_slang.py picorv32 /tmp/pico/gen/guscio_picorv32.sv
bash lab/rtl-fpga/g4/prova_simboli.sh /tmp/p1 /tmp/pico/gen
bash lab/rtl-fpga/g4/prova_fnx.sh /tmp/fnx
```
