# Revisione gstack `plan-eng-review` del piano P9 (shell F2), giro 1 (22/12/2026)

Bersaglio fisso: `docs/rtl-fpga/fase3/P9-shell-F2-piano.md` al commit `0eb40d59` (ramo `claude/agenti`), nominato da
chi ha chiesto la revisione. Revisore: Claude (istanza separata, riceve file e domande). Nessun file del repo
cambiato tranne questo; lavoro in `/tmp/gstack-p9-piano/`.

## Cosa ha verificato / cosa NON ha verificato

- Verificato riga per riga: ogni riga della spec AWS citata dal piano (`AWS_Shell_Interface_Specification.md`,
  aws-fpga `c0671419010779e0ebcc136987ba2c8fd167b063`, letto con `awk 'NR>=...'`), le porte in `cl_ports.vh`
  (r. 23-250), `CL_TEMPLATE.sv` (r. 23-293), `fnx_macchina.sv`, la decodifica dello spazio 3 in `fnx_core.sv`
  (r. 307-321), `banco.cpp` (tutto), `piattaforma.h`, `piattaforma_vera.c`, `piattaforma_finta.cpp`, `prendi_aws.sh`,
  `fase3a/RISULTATI.md` (M6, M7, conto a 8 FPGA), le righe di `PIANO-v4.md` citate (139, 372, 737).
- Eseguito: (1) `verilator --lint-only` (Verilator 5.054) di `CL_TEMPLATE.sv` con `cl_ports.vh`, i due `.vh` del
  template e `sh_ddr.stub.sv` preso con `git cat-file` dal commit fissato: rc 0 (con `-Wall` solo avvisi
  PINCONNECTEMPTY); (2) `git ls-tree` del commit per `sh_ddr`; (3) `python3 -I /tmp/gstack-p9-piano/numeri.py`
  (ricalcolo di banda, caricamento, costo delle chiamate XDMA, scambio per Vcycle; due modi).
- NON verificato (non si può qui): il comportamento della shell vera (tempi, ordine fra OCL e PCIS, come la CPU spezza
  le scritture write combining di BAR4); il codice di `fpga_pci_write_burst` (la cartella `sdk/` non è nel checkout
  sparso; la ricerca web ha trovato solo la nota AWS sul write combining, non il codice); quando `pwrite` sul driver
  XDMA torna rispetto alla risposta B della CL. Nessun codice di P9 esiste ancora: le prove proposte non sono state
  eseguite.

## Skill ed esito

- Skill: gstack `plan-eng-review` versione 1.0.0 (preambolo condiviso `45dd687aefbf`), eseguita per intero: scope
  gate (bersaglio nominato), preambolo, contesto del brain (vuoto), design doc (nessuno), offerta di `/office-hours`
  (saltata: deciso da Claude, da rivedere), learnings (2, uno applicato), storia git, Scope Challenge con le righe di
  realtà, sezioni 1-4, voce esterna, decisioni, uscite richieste.
- Voce esterna: Codex non installato (`CODEX_MODE: not_installed`); la riserva nativa della skill (agente `Plan` in
  background con timer) **non è disponibile** in questa istanza: lo strumento Agent non c'è. Esito registrato:
  `unavailable`. Per la regola del progetto il revisore esterno indipendente lo lancia il chiamante.
- **Esito: PULITO** — 0 CRITICO, 0 ALTO, 5 MEDIO, 5 BASSO (tutti provati sotto). Nessuno blocca P9; i medi vanno
  corretti nel piano prima di scrivere il codice.

| # | Voto | Rilievo in una riga |
| --- | --- | --- |
| R1 | MEDIO | "la CL non è il collo" è falso (XDMA 7,45 GB/s a 1 MiB, la CL 2 GB/s); il caricamento è ~12,5 ms, non ~6 |
| R2 | MEDIO | la regola del bit 2 blocca sempre `avvio` via PCIS (è dentro una sua scrittura non finita) |
| R3 | MEDIO | `fnxh_vcycle` che aspetta solo "stato 0" dà successo anche se `avvio` è rifiutato |
| R4 | MEDIO | `piattaforma.h` ha un solo FPGA per processo: le prove "anche 2 FPGA" non si fanno senza cambiarlo |
| R5 | MEDIO | con la finestra identica i dati di ogni Vcycle sono a 8 MiB per core: un DMA (≥ 26 µs) per core per Vcycle |
| R6 | BASSO | r. 299-302 è il PCIM, non "errori non portati all'host" (è r. 318); "va ricaricata" è r. 243 |
| R7 | BASSO | `prendi_aws.sh` non prende i file del lint; `sh_ddr.stub.sv` in chiaro esiste e il template passa il lint |
| R8 | BASSO | attesa sul contatore 0x0C senza fine se una parola parziale è scartata |
| R9 | BASSO | la finta della 3a non guida un AXI-Lite: "OCL come la guida la 3a" descrive male il codice |
| R10 | BASSO | stima: `banco_cl.cpp` non è "una copia con un solo cambio"; revisione 0,25 g contro i 2,5 g di P8 |

## Punti confermati (con la riga)

| Affermazione del piano | Fonte | Esito |
| --- | --- | --- |
| `clk_main_a0` 250 MHz, interfacce sincrone | spec r. 199 | giusto |
| `rst_main_n` attivo basso, sincrono | spec r. 210 | giusto (nota: `fnx_macchina` ha `rst` attivo alto, r. 28: serve l'inversione nella CL) |
| OCL su BAR0 64 MiB | spec r. 124 | giusto |
| accessi OCL > 32 bit spezzati in 32 bit | spec r. 355-356 | giusto |
| BAR4 128 GiB | spec r. 128 | giusto |
| DMA sullo stesso bus e spazio di BAR4 | spec r. 167 | giusto |
| solo burst INCR | spec r. 177 | giusto (nota: `awburst` è comunque una porta, `cl_ports.vh` r. 178) |
| ID 0x20 PCIe, 0x00-0x03 XDMA | spec r. 221-227 | giusto |
| 8 µs PCIS, 5 s XDMA, 32 in volo per tipo | spec r. 232-237 | giusto |
| wstrb 0x1fe per 8 byte non allineati | spec r. 339-350 | giusto |
| ricetta di clock non ancora disponibile | spec r. 205-206 | giusto |
| porte PCIS 512 bit, ID 16 bit, addr 64 bit | `cl_ports.vh` r. 174-219 | giusto |
| uscite del template (flr_done 1, id, stato, PCIM/SDA spenti, `sh_ddr`) | `CL_TEMPLATE.sv` r. 40-249 | giusto |
| piattaforma vera: OCL poke/peek, BAR4 `fpga_pci_write_burst`, XDMA `pwrite/pread` | `piattaforma_vera.c` r. 87-124 | giusto |
| M6, M7 usati sulla F2 il 21/12 | `fase3a/RISULTATI.md` r. 55-56 | giusto |
| 2 GB/s, 2.000 cicli = 8 µs, finestra 32 GiB, 11,5 MB | `numeri.py` | giusti (2,00 GB/s; 2.000; 32 GiB; 11,534 MB) |
| identità "FNX3" = 0x464E5833 | ASCII | giusto |
| core v2 con 10 giri puliti | `P3-P7-core-rtl.md` r. 96-105 | giusto |
| `PIANO-v4.md` r. 139, 372, 737 | letti | giusti |
| lint del top F2 fattibile gratis | probe: lint del template con lo stub, rc 0 | giusto (vedi R7 per i file) |

## Rilievi corretti (con la prova e come si sistema)

Formato della skill: `[CRITICAL|INFORMATIONAL] (confidence: N/10) file:riga — descrizione`, più il voto del progetto.

### R1 — MEDIO — `[INFORMATIONAL] (confidence: 9/10) docs/rtl-fpga/fase3/P9-shell-F2-piano.md:73-75`

Testo: "XDMA dà 1,99 GB/s a 64 KB (RIPORTATO, 3a M7): la CL non è il collo. Il caricamento di 64 core ... dura circa
6 ms (STIMATO)".

Prova: `fase3a/RISULTATI.md` r. 56: "64 B 26,4 µs (h2c) ... 64 KB 32,9 ... 1 MiB 140,7". 1,99 GB/s a 64 KB è il
rendimento **con** il costo fisso di 26,4 µs per chiamata; il trasporto vero è più veloce. `numeri.py`:

```
XDMA: costo fisso 26.4 us, banda 9.17 GB/s (dai punti 64 B e 1 MiB)
banda XDMA a 1 MiB, misurata: 7.45 GB/s; a 64 KB: 1.99 GB/s
memoria di un core (128 KB): con la CL 91.9 us; XDMA da solo (modello) 40.7 us
modo 1, caricamento 64 core, 4 DMA per core: 12.5 ms (256 chiamate)
modo 2 (costo fisso * chiamate + byte / 2 GB/s): 12.5 ms
```

Il piano confronta un rendimento con costo fisso (1,99) con una banda pura (2,00). Con blocchi da 64 KB in su la CL
(una parola da 8 byte per ciclo) **è** il collo; e i 6 ms contano solo i dati (5,77 ms), non le 256 chiamate da
26,4 µs (6,8 ms).

Come si sistema: scrivere "la CL a 2 GB/s è il collo per i blocchi grandi (XDMA 7,45 GB/s a 1 MiB, M7); caricamento
di 64 core circa 12,5 ms (STIMATO: 256 chiamate × 26,4 µs + 11,5 MB a 2 GB/s)". Il disegno può restare (il
caricamento si fa una volta); il numero va giusto.

### R2 — MEDIO — `[INFORMATIONAL] (confidence: 8/10) docs/rtl-fpga/fase3/P9-shell-F2-piano.md:70, 136`

Testo r. 70: "`avvio` (OCL 0x44 o PCIS) con una scrittura PCIS accettata e non finita: non parte, bit 2". Testo r. 136
(piano C di un rischio): "tutto via PCIS (anche `avvio`, che è un indirizzo della finestra)". Testo r. 66: "Una
transazione alla volta".

Prova (dal testo): un `avvio` che arriva da PCIS è una corsia di una scrittura PCIS già accettata, che non è finita
finché non parte la risposta B. Presa alla lettera, la regola rifiuta **ogni** `avvio` via PCIS, e il piano C non
funziona. Se invece "non finita" vuol dire "un'altra", con una transazione alla volta non ce n'è mai un'altra mentre
si scrive la corsia di `avvio`, e il controllo via PCIS non serve a niente. Con un `avvio` in mezzo a un burst, le
corsie dopo arrivano a motore non fermo e accendono il bit 0 (regola 1 di `CL-bozza.md`). Il piano non dice nemmeno
la terza strada, l'OCL indiretto (0x10 = 0x8000_0001, 0x1C = 1).

Come si sistema: scrivere la regola per le tre strade: via OCL (0x44 o indiretto) `avvio` non parte se una scrittura
PCIS è accettata e non finita; via PCIS `avvio` vale solo se è l'ultima corsia della sua transazione (altrimenti
non parte e bit 2). Una prova diretta per ciascun caso (ultima corsia, in mezzo, sola).

### R3 — MEDIO — `[INFORMATIONAL] (confidence: 9/10) docs/rtl-fpga/fase3/P9-shell-F2-piano.md:85`

Testo: "`fnxh_vcycle` (scrive 1 in `avvio`, aspetta stato 0 leggendo 0x48)".

Prova: un `avvio` rifiutato (bit 2 della CL, r. 70; bit 0 della macchina) lascia la macchina ferma:
`fnx_macchina.sv` r. 70 `FERMO: if (avvio) begin stato <= PREP; ...` e r. 58 (`avvio` vale solo `!occupato`). La
prima lettura di 0x48 dà 0 e la funzione torna "fatto" senza un Vcycle. Il banco di oggi se ne accorge perché legge
gli errori dopo ogni Vcycle (`banco.cpp` r. 365-369) e confronta col modello; un programma dell'host vero no.

Come si sistema: `fnxh_vcycle` legge "Vcycle fatti" (0x54) prima, scrive `avvio`, aspetta stato 0 **e** Vcycle fatti
+1, poi legge 0x08 e 0x4C; se manca il +1 torna errore. Una prova: `avvio` rifiutato → la funzione torna errore.

### R4 — MEDIO — `[INFORMATIONAL] (confidence: 9/10) docs/rtl-fpga/fase3/P9-shell-F2-piano.md:82, 104`

Testo r. 82: "`piattaforma.h` e `piattaforma_vera.c` copiati dalla 3a" (r. 27: "non modificata nelle parti provate");
r. 104: prove a caso "su 4-6 configurazioni (anche 2 FPGA)".

Prova: `piattaforma.h` r. 19-35: nessuna funzione prende un FPGA (`int pf_ocl_scrivi(uint32_t off, uint32_t v)`,
`int pf_dma(int verso, void *dati, size_t n, uint64_t off_scheda)`); `piattaforma_vera.c` r. 59-61: un solo `SLOT`
e maniglie globali (`static pci_bar_handle_t ocl ..., bar4 ...; static int fd_h2c`). Con 2 FPGA nello stesso banco
`fnx_host.c` non può dire a quale FPGA va un accesso.

Come si sistema: una interfaccia nuova in `fase3/host/` con l'FPGA come primo argomento (o una maniglia), e la
versione vera che apre uno slot per maniglia; le parti provate della 3a si copiano dentro senza cambiare il codice
dell'SDK. Scriverlo nel piano e nella stima.

### R5 — MEDIO — `[INFORMATIONAL] (confidence: 8/10) docs/rtl-fpga/fase3/P9-shell-F2-piano.md:64-66, 85-86`

Testo: "la finestra è `indirizzo[34:3]` = `h_addr` ... Così per ogni core programma, registri e memoria sono
contigui e un solo DMA li carica"; "`fnxh_xsend` (numero e voci del buffer con un DMA)".

Prova: il core è nei bit [30:20] di `h_addr` (`fnx_macchina.sv` r. 11), quindi due core sono a 2^20 parole = 8 MiB
uno dall'altro nella finestra; numero e voci del buffer XSEND sono alle posizioni 33 e 4.096+i dello spazio 3
(`fnx_core.sv` r. 320-321). `numeri.py`:

```
distanza fra due core nella finestra: 8 MiB
lettura dei buffer XSEND di 9 core, un DMA ciascuno: almeno 238 us per Vcycle
lettura dei buffer XSEND di 64 core, un DMA ciascuno: almeno 1690 us per Vcycle
buco fra 'numero' (33) e la voce 0 (4096): 4062 parole = 31 KB per core
```

La finestra è pensata per il caricamento (una volta) e non per il lavoro di ogni Vcycle (ingressi, uscite per nome,
buffer XSEND), che con XDMA costa una chiamata da ≥ 26,4 µs per core. `fase3a/RISULTATI.md` r. 75 conta il modo
"con l'host, via XDMA" con un trasferimento per FPGA (57,65-71,66 µs), e `PIANO-v4.md` fase 3 chiede "scambio
misurati" e, nella catena dello scambio, "un solo DMA per FPGA per ciclo". "Numero e voci con un DMA" legge in più
31 KB di posti vuoti per core. Non rompe P9 (che promette il funzionamento, e il disegno principale dello scambio è
PCIM, N3, fuori da P9), ma il contratto `CL.md` v1 fissa la finestra.

Come si sistema: scriverlo fra i limiti del piano e nei rischi, con i numeri; piano B a costo basso: una seconda
finestra nella CL (sopra i 32 GiB c'è posto, BAR4 è 128 GiB) che mette in fila, per tutti i core, i buffer XSEND (e
poi ingressi e uscite) con il core nei bit bassi dell'indirizzo, senza toccare il core. `fnxh_xsend`: il numero di
voci è fisso per programma (il banco lo calcola, `banco.cpp` r. 260-263): leggere solo le voci, il numero come
controllo.

### R6 — BASSO — `[INFORMATIONAL] (confidence: 10/10) docs/rtl-fpga/fase3/P9-shell-F2-piano.md:39-40, 63`

Prova: spec r. 299-302 è "AXI4 Error Handling for CL outbound Transactions" (PCIM, CL che inizia). La frase giusta
("The shell does not propagate the AXI-4 error responses to the PCIe bus") è r. 318. "Dopo un timeout la shell va
ricaricata" è r. 243, fuori da 232-241. Il fatto è giusto, la riga no.

Come si sistema: r. 63 → "r. 318"; r. 39-40 → "r. 232-243".

### R7 — BASSO — `[INFORMATIONAL] (confidence: 10/10) docs/rtl-fpga/fase3/P9-shell-F2-piano.md:78-80`

Testo: "con i file di AWS presi da `prendi_aws.sh` ... e un modulo vuoto al posto di `sh_ddr` (non è nel repo
pubblico in chiaro: da controllare)".

Prova: `prendi_aws.sh` prende e controlla solo 4 file (`cl_tst.sv`, `flop_fifo.sv`, `bram_2rw.sv`, `bram_1w1r.sv`)
e aggiunge solo `cl_dram_hbm_dma/design` e `common/lib`: niente `cl_ports.vh`, `CL_TEMPLATE.sv`,
`cl_id_defines.vh`, `CL_TEMPLATE_defines.vh`. Per `sh_ddr`: `git ls-tree c0671419` mostra
`hdk/common/shell_stable/design/sh_ddr/sh_ddr.stub.sv` in chiaro (le versioni `synth/` e `sim/` sono cifrate:
`pragma protect`). Probe: `verilator --lint-only -I. --top-module CL_TEMPLATE CL_TEMPLATE.sv sh_ddr.stub.sv` → rc 0.

Come si sistema: uno script nuovo in `fase3/` (la 3a non si tocca) che prende quei 5 file allo stesso commit con gli
sha256; usare lo stub ufficiale invece di un modulo vuoto (controlla anche i nomi delle porte di `sh_ddr`).

### R8 — BASSO — `[INFORMATIONAL] (confidence: 8/10) docs/rtl-fpga/fase3/P9-shell-F2-piano.md:55, 116`

Testo: 0x0C "parole PCIS scritte ... l'host lo usa per sapere che le scritture di BAR4 sono arrivate"; regola "dopo
BAR4 aspettare il contatore 0x0C"; r. 67: le corsie parziali "si scartano con il bit 0".

Prova (dal testo): se una corsia è scartata (proprio il rischio della prima riga di §7), il contatore non arriva mai
al numero atteso e l'host aspetta per sempre, senza vedere il bit 0.

Come si sistema: il contatore conta le corsie arrivate (scritte o scartate), oppure l'attesa legge anche 0x08 e ha
un tempo massimo; una prova con una corsia parziale durante l'attesa.

### R9 — BASSO — `[INFORMATIONAL] (confidence: 10/10) docs/rtl-fpga/fase3/P9-shell-F2-piano.md:89`

Testo: "OCL come la guida la 3a (indirizzo e dato in cicli diversi, in tutti e due gli ordini)".

Prova: `piattaforma_finta.cpp` r. 125-131 non guida un AXI-Lite: mette `cfg_addr`, `cfg_wdata`, `cfg_wr` nello stesso
ciclo (interfaccia interna di `cl_tst.sv`) e aspetta `tst_cfg_ack`; BAR4 e DMA sono `memcpy` in una memoria finta
(r. 155-178). Il maestro AXI-Lite e il maestro AXI4 della finta di P9 sono codice nuovo, non copiato (la riga 28 del
piano lo dice giusto: "impulso, poi attesa della risposta").

Come si sistema: "OCL: maestro AXI-Lite nuovo, indirizzo e dato in cicli diversi, in tutti e due gli ordini (la 3a
non ne ha uno)"; contarlo nella stima.

### R10 — BASSO — `[INFORMATIONAL] (confidence: 7/10) docs/rtl-fpga/fase3/P9-shell-F2-piano.md:95-98, 126-128`

Testo: "Copia di `banco.cpp` con un solo cambio"; "giri di revisione 0,25 g + attese | come P8".

Prova: in `banco.cpp` il banco fa andare il clock da solo e conta i cicli dalla scrittura di `avvio`
(`corri_rtl`, r. 176-217: `guardia + 1 != vcpl + NPREP`), e `br_comando_in_corsa` (r. 460-481) mette un comando a un
ciclo preciso con `tick`. Con la CL il clock lo fa andare la shell finta e `avvio` arriva dopo un tempo variabile:
queste due parti vanno riscritte (contare i cicli dai segnali interni `o_stato`, iniettare il comando dalla finta).
Per la revisione: P8 aveva 2,5 g nel piano (`PROGETTO-fase3.md` r. 80) ed è durato 10 giri, dalle 15:01 del 21/12
alle 06:59 del 22/12 (orari di git di `dd33b9a7` e `e530fe6d`).

Come si sistema: scrivere i due punti nel §3.5; alzare la revisione (per esempio 0,5 g) o scrivere che 0,25 g vale
solo con pochi giri. Con R4, R7 e R9 la stima sale di circa 0,5 g (STIMATO): 3,5 g invece di 3.

## Punti aperti (non provati, da tenere)

- Da quando la finta misura gli 8 µs: la spec dice dal momento in cui il blocco dei timeout alza AxVALID, prima di
  una coda da 16 (r. 237). Il piano (r. 92-93) non dice da quando conta; da scrivere: "dal primo AxVALID della finta".
- Se `pwrite` sul driver XDMA torna solo dopo la risposta B: decide se il bit 2 può mai accendersi con XDMA. Non
  verificabile qui (driver e scheda veri).
- Come la CPU spezza le scritture write combining di BAR4: dichiarato NON verificato dal piano (r. 16-17) e coperto
  dal rischio della prima riga di §7 (piano B: solo XDMA). Giusto così.
- Cosa fa l'OCL con `wstrb` parziale (porta `ocl_cl_wstrb`, `cl_ports.vh` r. 234): il piano non lo dice; l'host usa
  solo accessi da 32 bit allineati, quindi nessun danno provato. Una riga in `CL.md` basta.
- Il rischio "core a 250 MHz": B non esiste oggi (spec r. 205-206), C è AWS_CLK_GEN/MMCM (spec r. 201). Giusto.

## Scope Challenge

A. Cosa esiste già: tabella §1 del piano, controllata (vedi "confermati"). Minimo che porta il risultato: i 5 pezzi
del piano; nessuno è di troppo (la shell finta è necessaria: la simulazione AWS costa). Conto: file nuovi proposti
`fnx_cl.sv`, `fnx_cl_f2.sv`, `fnx_host.c/.h`, `piattaforma_cl.cpp`, `banco_cl.cpp`, `test_cl.py`,
`test_guasti_cl.py`, `CL.md`, più copie di `piattaforma.h/_vera.c` e un cambio a `rtl.py`: circa 11 file (STIMATO),
moduli nuovi 2 (`fnx_cl`, `fnx_cl_f2`). Search check: precedente nel repo e nel kit AWS (template, `cl_dram_hbm_dma`)
[Layer 1]; una ricerca web su `fpga_pci_write_burst` (nessun codice trovato, solo la nota AWS sul write combining).
TODOS.md: non esiste nel repo. Distribuzione: niente da pubblicare (codice e prove locali).

B. 8+ file e 2 moduli nuovi: domanda di struttura `plan-eng-review-structure`. Disposizione più piccola che tiene
tutto: nessuna (ogni file ha un ruolo diverso; unire `fnx_cl` e `fnx_cl_f2` toglierebbe il lint separato della CL).
Scelta: **Original arrangement** — deciso da Claude, da rivedere. Record: `feature answers: nessun taglio; structure:
A (Original arrangement, deciso da Claude); accepted scope: piano P9 com'è; pending remedies: R1-R10`.

C. Rilievi dello Scope Challenge: R4, R7, R9 (sopra). Risultato: **scope accepted as-is** (MODE FULL_REVIEW).

Righe di realtà:

```
REALITY: premise-table pass 23 affermazioni con riga (tabella "confermati" + R1-R10); unverified=3 (shell vera, write_burst, pwrite XDMA) docs/rtl-fpga/fase3/P9-shell-F2-piano.md:16
REALITY: already-done pass nessun fnx_cl.sv né CL.md su origin/claude/agenti (git log dal 22/12: solo il piano) lab/rtl-fpga/fase3/rtl/fnx_macchina.sv:1
REALITY: surface-check pass verilator --lint-only provato (rc 0); fpga_pci_* e /dev/xdma usati dalla 3a sulla F2 lab/rtl-fpga/fase3a/misura/piattaforma_vera.c:87
REALITY: binding-decisions pass decisioni del ramo lette (gstack-decision-search): nessuna in contrasto; ISA e 3a non toccati come dice il piano docs/rtl-fpga/fase3/P9-shell-F2-piano.md:5
REALITY: numbers finding 2 GB/s giusto docs/rtl-fpga/fase3/P9-shell-F2-piano.md:73; 2.000 cicli giusto docs/rtl-fpga/fase3/P9-shell-F2-piano.md:93; 32 GiB giusto docs/rtl-fpga/fase3/P9-shell-F2-piano.md:64; 11,5 MB giusto docs/rtl-fpga/fase3/P9-shell-F2-piano.md:75 (tutti [measured: /tmp/gstack-p9-piano/numeri.py]); 6 ms e "non è il collo" sbagliati (R1) lab/rtl-fpga/fase3a/RISULTATI.md:56
REALITY: deferred-asks pass nessuna issue collegata; lasciati fuori in modo scritto: simulazione AWS, sintesi, PCIM N3 docs/rtl-fpga/fase3/P9-shell-F2-piano.md:5
REALITY: pr-count pass nessuna PR: commit e push sul ramo, una sola onda docs/rtl-fpga/fase3/P9-shell-F2-piano.md:7
```

## 1. Architettura

```
 host (fnx_host.c) ──piattaforma (OCL poke/peek, XDMA pwrite/pread, BAR4 burst)──┐
                                                                                 │
   shell F2 ── OCL AXI-Lite 32b (BAR0) ─────► [ponte OCL: reg 0x00-0x24, 0x40+4k]─┐
           └─ PCIS AXI4 512b (BAR4+XDMA) ──► [ponte PCIS: 1 transazione, 8 corsie]┤
                                                                                  ▼
                                               [arbitro: OCL prima, 1 rich./ciclo, tag risposta]
                                                                                  ▼
                                               fnx_macchina (porta h_req/h_ack, risposta a q+1)
```

- Confini: giusti; il core non cambia (bene: 10 giri puliti restano validi).
- Guasto realistico per strada: OCL → `avvio` rifiutato non visto (R3); PCIS → corsia parziale e attesa senza fine
  (R8); scambio → costo per core per Vcycle (R5); più FPGA → interfaccia a uno slot (R4).
- Due forme (design-twice): forma A del piano, finestra identica `indirizzo[34:3] = h_addr`; forma B, finestra
  identica più una finestra di raccolta sopra i 32 GiB con il core nei bit bassi per i dati di ogni Vcycle (stessa
  `fnx_cl`, una tabella di indirizzi in più, nessun cambio al core). B nasconde dietro la stessa interfaccia anche il
  costo per Vcycle; scelta: A per P9 con B scritto come piano (R5) — deciso da Claude, da rivedere.
- Bandierine rosse: "lista sincronizzata a mano" — la mappa dei registri OCL vivrà in `fnx_cl.sv`, `fnx_host.c`,
  `piattaforma_cl.cpp` e `CL.md`: generare le costanti da un solo file (o una prova che confronti) — parte di T7.
  Nessun'altra bandierina.
- Sicurezza: nessun dato esce; niente segreti. Nessun rilievo.

Dispositions: R2, R3, R5 accettati (auto, deciso da Claude, da rivedere).

## 2. Qualità

- Errori non gestiti: R3 (successo falso), R8 (attesa infinita), R2 (regola ambigua). Il resto della mappa degli
  errori (bit 0-3 di 0x08) è completo per i casi elencati.
- Debito: la copia di `banco.cpp` in `banco_cl.cpp` duplica ~500 righe (R10). Condividere: due chiamanti veri
  (`banco.cpp`, il futuro `banco_cl.cpp`), stesso confronto (traccia e stato); estrarre solo `confronta_traccia` e
  `confronta_stato` in un file comune risparmia circa 150-200 righe (STIMATO) e un difetto corretto in uno non resta
  nell'altro. Raccomandazione: estrarre quelle due funzioni (deciso da Claude, da rivedere); il resto resta copia.

Dispositions: R10 accettato; estrazione dei confronti accettata (auto).

## 3. Prove

Framework: nessuna sezione Testing in `CLAUDE.md`; il progetto usa script Python con Verilator (`test_*.py`).

```
PERCORSI DEL CODICE (proposti)                       FLUSSI DELL'HOST
[+] fnx_cl.sv                                        [+] carica → Vcycle → scambi → lettura completa
  ├── ponte OCL: ogni registro       [★★ prova dir.]   ├── [★★★ PROPOSTA] prove a caso + chip (test_cl.py)
  │   ├── AW/W in due ordini         [★★ prova dir.]   ├── [GAP] 2 FPGA: manca l'interfaccia (R4)
  │   └── wstrb OCL parziale         [GAP] aperto       └── [GAP] avvio rifiutato → errore (R3)
  ├── ponte PCIS                                      [+] errori visibili all'host
  │   ├── corsie FF/00/parziali      [★★★ prova dir. + guasto]  ├── [★★ PROPOSTA] bit 0-3 di 0x08
  │   ├── awlen 0 e 63, narrow       [★★ prova dir.]            └── [GAP] attesa 0x0C con parola scartata (R8)
  │   ├── fuori finestra             [★★ prova dir. + guasto]
  │   └── avvio via PCIS (ultima / in mezzo) [GAP] (R2)
  ├── arbitro OCL+PCIS               [★★ prova dir. + guasto]
  └── reset nel mezzo                [★★ prova dir.]
[+] fnx_cl_f2.sv                     [★ lint] (stub sh_ddr, R7)
[+] piattaforma_cl.cpp: 8 µs BAR4    [GAP] da quando si conta (aperto)

COPERTURA proposta: 12/17 percorsi (71%) | GAP: 5 (R2, R3, R4, R8, inizio degli 8 µs)
```

Prove da aggiungere (schede di valore nel Test Plan): `test_cl.py` prove dirette "avvio via PCIS ultima corsia / in
mezzo / via OCL indiretto" (R2); "avvio rifiutato → `fnxh_vcycle` torna errore" (R3); "2 FPGA con l'interfaccia a
maniglie" (R4); "corsia parziale durante l'attesa di 0x0C" (R8); guasti nuovi in `test_guasti_cl.py`: "bit 2 conta
anche la transazione dell'avvio", "`fnxh_vcycle` senza controllo di Vcycle fatti". Regressione: il core non cambia;
le prove di P3-P7 restano valide e il banco vecchio resta (r. 98, 110): nessun contratto da rifare.

Test Plan salvato: `/root/.gstack/projects/Mircoguidetti-fenvix/root-claude-agenti-eng-review-test-plan-20261222-071455.md`.

Prior learning applied: [n1-lettura-costo-per-k] (confidence 9/10, from 2026-12-21) — la lettura completa via CL
passa da XDMA a 2 GB/s con chiamate da 26,4 µs: il suo costo nelle prove dei chip va rifatto con k (vedi R1, R5).

## 4. Prestazioni

R1 e R5 (sopra, con i numeri). Simulazione: caricamento via AXI finto di 9 core ≈ 9 × 22.528 = 202.752 cicli
(STIMATO), come oggi con la porta diretta: nessun rilievo.

## Voce esterna

Outside voice unavailable: Codex non installato e agente `Plan` non offerto (lo strumento Agent manca in questa
istanza). Fix: installare Codex o lanciare il revisore esterno dal chiamante. Continuing to planning decisions and
Approval readiness. (OUTSIDE_VOICE_UNAVAILABLE)

## Fuori dallo scopo (NOT in scope)

- Simulazione con il kit AWS e sintesi: si pagano (r. 5).
- PCIM (N3): thread A2 (r. 30).
- Finestra di raccolta per i dati di ogni Vcycle (R5, forma B): solo scritta come piano B, non costruita in P9.

## Cosa esiste già

Tabella §1 del piano, confermata riga per riga; in più `sh_ddr.stub.sv` (R7) e il maestro AXI-Lite che **non**
esiste nella 3a (R9).

## Modi di guasto

| Strada | Guasto realistico | Prova / errore | Silenzioso? |
| --- | --- | --- | --- |
| OCL `avvio` | rifiutato (bit 2 / bit 0) | R3: oggi nessuna | sì → **gap critico** finché R3 non entra nel piano |
| PCIS scrittura | corsia parziale | bit 0 + prova diretta | no (ma attesa senza fine, R8) |
| PCIS lento | timeout 8 µs | controllo della finta | no (contatore della shell) |
| 2 FPGA | accesso all'FPGA sbagliato | R4: oggi impossibile da scrivere | — |

Gap critici: 1 (R3, chiuso dalla correzione accettata).

## Parallelizzazione

| Passo | Moduli | Dipende da |
| --- | --- | --- |
| CL e top | `lab/rtl-fpga/fase3/rtl/` | — |
| host e piattaforma | `lab/rtl-fpga/fase3/host/` | mappa dei registri |
| finta e banco | `lab/rtl-fpga/fase3/banco/` | CL, host |
| contratto | `docs/rtl-fpga/contratti/` | CL |

Lane A: CL e top → contratto. Lane B: host (con la mappa fissata). Poi finta e banco. Un solo lavoratore: in fila.

## Decision ledger

Tutte le scelte qui sotto: domanda D-numerata, raccomandazione A, **deciso da Claude, da rivedere** (istanza lanciata
senza domande). Nessuna rientra nei casi 1-5 di "Autorizzazione" di `CLAUDE.md` (niente spese, niente fuori dal repo).

| ID | Rilievo | Domanda | Opzioni | Stato | Risposta | Scopo accettato |
| --- | --- | --- | --- | --- | --- | --- |
| R1 | MEDIO, conf. 9, :73 | D1 correggere banda e stima? | A) correggere testo e numero (recommended); B) lasciare | approved | A, deciso da Claude | testo §3.1 e numero ~12,5 ms |
| R2 | MEDIO, conf. 8, :70 | D2 regola di `avvio` per strada? | A) regola per OCL, OCL indiretto e PCIS (ultima corsia) + 3 prove (recommended); B) togliere `avvio` via PCIS | approved | A, deciso da Claude | regola + prove + guasto |
| R3 | MEDIO, conf. 9, :85 | D3 `fnxh_vcycle` controlla Vcycle fatti? | A) sì + prova (recommended); B) solo stato 0 | approved | A, deciso da Claude | funzione + prova + guasto |
| R4 | MEDIO, conf. 9, :82 | D4 interfaccia con l'FPGA? | A) maniglia per FPGA (recommended); B) togliere le prove a 2 FPGA | approved | A, deciso da Claude | interfaccia nuova in `fase3/host/` |
| R5 | MEDIO, conf. 8, :64 | D5 costo per Vcycle? | A) scriverlo con i numeri + piano B finestra di raccolta (recommended); B) costruirla subito; C) niente | approved | A, deciso da Claude | testo e rischio, nessun codice |
| R6 | BASSO, conf. 10, :63 | correzione di fatto | — | approved | correzione di righe | r. 318, r. 232-243 |
| R7 | BASSO, conf. 10, :78 | D6 file del lint? | A) script nuovo + stub (recommended); B) modulo vuoto | approved | A, deciso da Claude | script e stub |
| R8 | BASSO, conf. 8, :55 | D7 attesa 0x0C? | A) contare le corsie arrivate o tempo massimo + prova (recommended); B) lasciare | approved | A, deciso da Claude | regola + prova |
| R9 | BASSO, conf. 10, :89 | correzione di fatto | — | approved | correzione del testo | frase di §3.4 |
| R10 | BASSO, conf. 7, :95 | D8 stima e banco? | A) scrivere i due punti e +0,5 g (recommended); B) lasciare 3 g | approved | A, deciso da Claude | §3.5 e §6 |
| S1 | struttura | D0 `plan-eng-review-structure` | Original / Smaller | approved | Original, deciso da Claude | — |
| S2 | qualità | D9 estrarre i confronti? | A) estrarre `confronta_traccia/stato` (recommended); B) copia intera | approved | A, deciso da Claude | file comune per i due banchi |

Approval readiness: PASS (R1-R10, S1, S2: risposte "deciso da Claude, da rivedere" sopra).

## Implementation Tasks

- [ ] **T1 (P2, human: ~30min / CC: ~5min)** — piano — correggere banda e stima di caricamento (R1). Files: `P9-shell-F2-piano.md`. Verify: `numeri.py`.
- [ ] **T2 (P1, human: ~2h / CC: ~15min)** — `fnx_cl.sv` — regola di `avvio` per strada e prove (R2). Files: `fnx_cl.sv`, `test_cl.py`, `test_guasti_cl.py`. Verify: `python test_cl.py`.
- [ ] **T3 (P1, human: ~1h / CC: ~10min)** — `fnx_host.c` — `fnxh_vcycle` con Vcycle fatti (R3). Verify: prova "avvio rifiutato".
- [ ] **T4 (P1, human: ~2h / CC: ~15min)** — `host/` — interfaccia con maniglia per FPGA (R4). Verify: prove a 2 FPGA.
- [ ] **T5 (P2, human: ~30min / CC: ~5min)** — piano e `CL.md` — costo per Vcycle e piano B (R5).
- [ ] **T6 (P3, human: ~15min / CC: ~2min)** — piano — righe della spec (R6).
- [ ] **T7 (P2, human: ~1h / CC: ~10min)** — `fase3/` — script dei file AWS + stub, costanti dei registri da un solo file (R7). Verify: lint rc 0.
- [ ] **T8 (P2, human: ~1h / CC: ~10min)** — `fnx_cl.sv`/`CL.md` — contatore 0x0C (R8). Verify: prova con corsia parziale.
- [ ] **T9 (P3, human: ~15min / CC: ~2min)** — piano — frase sulla finta della 3a (R9).
- [ ] **T10 (P3, human: ~30min / CC: ~5min)** — piano — §3.5 e stima (R10).

## Completion summary

- Step 0: Scope Challenge — scope accepted as-is
- Reality rows: 7/7 applicable rows emitted (`PLAN_REALITY: phase=eng rows=7/7 missing=none unverified=3 verdict=complete`), 3 unverified premises
- Architecture Review: 3 issues found (R2, R3, R5)
- Code Quality Review: 1 issue found (R10) + 1 scelta (estrazione)
- Test Review: diagram produced, 5 gaps identified
- Performance Review: 1 issue found (R1)
- NOT in scope: written
- What already exists: written
- TODOS.md updates: None (il file non esiste)
- Failure modes: 1 critical gap flagged (R3, coperto da T3)
- Unresolved decisions: 0 in this review (tutte decise da Claude, da rivedere)
- Outside voice: codex, unavailable (non installato; agente Plan non offerto)
- Parallelization: 2 lanes, 2 parallel / 2 sequential
- Lake Score: 8/8

Nota sull'ordine (deciso da Claude, da rivedere): la skill vuole la copia del piano subito dopo l'intestazione; qui
il piano non si copia perché resta invariato al commit `0eb40d59` (`git show 0eb40d59:docs/rtl-fpga/fase3/P9-shell-F2-piano.md`),
così in cima restano le sezioni chieste da chi ha chiesto la revisione.

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 0 | — | — |
| Outside Review | codex (`codex-plan-review`), riserva nativa | Independent 2nd opinion | 2 | unavailable | nessuna voce esterna completata |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 4 | issues_open | 5 issues (4 sezioni: R1, R2, R3, R5, R10) + 5 dallo Scope Challenge, 1 critical gap (coperto da T3) |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | — | — |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | — | — |

- **OUTSIDE COVERAGE:** codex, plan-review, unavailable (non installato; agente Plan non offerto); il revisore
  esterno indipendente lo lancia il chiamante (regola del progetto).
- **VERDICT:** nessuna revisione CLEAR in senso gstack (rilievi aperti da correggere nel piano); per la regola del
  progetto l'esito è PULITO (0 CRITICO, 0 ALTO). eng review required

NO UNRESOLVED DECISIONS
