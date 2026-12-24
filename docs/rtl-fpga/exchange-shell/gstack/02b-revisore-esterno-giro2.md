# Revisore esterno, giro 2: `PIANO.md` dell'innesto dello scambio (23/12/2026)

Domanda: il piano è corretto, completo e costruibile com'è scritto, rispetto a `SCAMBIO.md` e al punto 3 di `LAVORI-LANCIABILI-23-12-SERA.md`?
Repository al commit 86e3ac6a, SDK di AWS al commit c0671419, Verilator 5.054. Prove in `/home/claude/tmp-review-ext2`, fuori dal repository.

**Verdetto: PULITO. 0 critici, 0 alti, 0 medi, 4 bassi.**

Indipendenza: non ho aperto i rapporti in `gstack/`. Una ricerca con `grep` in tutto il repository mi ha però mostrato una riga di `01-plan-eng-review-giro1.md` (r. 13, sull'uso di GitHub Actions). Ho letto anche la tabella del §8 del piano, che riassume il giro 1.

## Punti confermati, con la prova

| Affermazione del piano | Prova |
| --- | --- |
| §1.1: `fpga_dma_mem_map` azzera i primi 4 byte del file | eseguito il vero `fpga_dma_mem.c` su un file normale che iniziava con "ABCDEFGH": dopo contiene `00000000 EFGH` |
| §1.2: senza permessi dà indirizzo 0 e nessun errore | eseguito come utente 65534: `ret 0 phys 0x0`; da root `ret 0`, indirizzo vero. Con il limite di memoria bloccata a 64 KiB dà invece errore 24: è un errore pulito, va bene lo stesso |
| §1.2: A al più 11 | `fnxs_zona(a)` = 16 × 64 × 2^A: 2 MiB con A = 11, 4 MiB con A = 12 |
| §2 passo 2: i sette stati, e "tutti 1" = errore | `fpga_common.h` r. 221-237; spec della shell r. 219 e 239 |
| §2 passo 2: uno slot che non c'è si distingue da uno malato | SDK vero su un finto `/sys/bus/pci`: slot che non c'è = errore 20, slot con la gestione presente e la parte applicativa sparita = errore 25. Il finto ha `0000:00:00.0` senza BAR |
| §3: 104 registri fino a 0x39C, poi 0 fino a 0x3FC; 0x200-0x3FF libero | `fnxs_scambio.sv` (`c_part` falso da 104 in su); `fnx_cl.sv` risponde 0 lì (`default: o_rdata <= '0`); la mappa di `CL.md` finisce a 0x7F |
| §3: segnali fissi, nomi e larghezze | confrontati con `cl_ports.vh` r. 62-107; ERRATA; commento r. 278 di `cl_dram_hbm_dma.sv`. Nei documenti e negli esempi `wuser` e `wid` del PCIM non sono spiegati |
| §3: il modulo si può costruire | bozza attuale: `verilator --lint-only -Wall`, 0 avvisi |
| §4 prova 0b: serve aspettare `h_ack`, e il resto regge | rifatta in una mia copia con `HR` = 1 e `DT` = 2: **271 programmi, 0 sbagliati, 648 s con un processo**; "senza `rst`" preso 8 volte su 8 |
| §4 prova 4: attraverso il modulo cambia solo il caso 25 | costruito il banco intorno alla bozza, registri dall'OCL e `niente` guardato prima del registro AXI: **42 casi diretti su 43 passano senza toccarli, fallisce solo il 25** (5.005 cicli contro il limite di 5.002). Famiglie a caso: 117 corse (96 con `POS0` = 0, 21 al giro della posizione), 0 sbagliate |
| §4 prova 6: il registro costa poco | un giro del Rocket: 788-829 cicli, media 802, contro 791-819, media 804. Banda 0,667 contro 0,672 righe per ciclo |
| Bus master spento dopo il caricamento | `fase3a/risultati/corsa-21-12.txt` r. 10-11 |
| Copertura del punto 3 del compito | (a) tre funzioni, file con `fpga_dma_mem_map`, bus master, `fnxs_spegni` su tutte; (b) registro AXI, segnali fissi, 104 registri; prima le 271 prove, poi `HR`/`DT`. C'è tutto. `setpci` è sostituito dalla scrittura nel file `config`, con il motivo |

Due avvisi per chi scrive le copie dei banchi. Non sono difetti del piano; a me sono costati un giro ciascuno. Con `--x-initial unique` gli ingressi nuovi (`awvalid`, `wvalid`, `arvalid`) e `h_req`/`h_we` con `HR` = 1 partono a caso: vanno messi a 0 prima del `rst`. Il controllo di `niente` tocca anche `memoria.h`, non solo `banco.cpp`.

## Rilievi

### B1. BASSO: con scritture continue il rubinetto non fa passare mai una lettura. La CL di oggi sì
§3: "le scritture prima delle letture, e una lettura aspetta se è già arrivata anche solo metà di una scrittura". Vale anche per le scritture arrivate **dopo** la lettura, quindi l'attesa non ha un limite.
**Prova** (`starve/`): `fnx_cl` vera di 2 × 2 core, una scrittura sempre in attesa, una lettura di 0x00.

| | Scritture a 0x10 | Scritture a 0x208 |
| --- | --- | --- |
| `fnx_cl` da sola | risposta dopo 3 cicli | risposta dopo 3 cicli |
| con `exchange_ocl_tap` davanti | **nessuna risposta in 1.000.000 di cicli**, 166.667 scritture passate | **nessuna risposta in 1.000.000 di cicli**, 250.000 passate |

**Perché basso:** serve un secondo filo del programma host che scriva sull'OCL senza pause per oltre 8 µs (circa 330 scritture). Un filo solo non può: la sua lettura lo ferma. Non ho provato che un processore vero riesca a tenere quel ritmo.
**Rimedio:** una lettura aspetta solo le scritture arrivate prima di lei o nello stesso ciclo; dopo ogni scrittura finita, se c'è una lettura già in attesa, passa lei. Aggiungere questo caso alla prova 2. In alternativa scriverlo nel §7.

### B2. BASSO: manca che cosa fare dopo una ricarica dell'AFI
`RISULTATI-scambio.md` §6 punto 6 dice "All'avvio, **e dopo ogni ricarica dell'AFI**". Il piano parla solo dell'avvio; la ricarica compare solo nel §7, come cura. Dopo un caricamento il bus master può essere spento (`corsa-21-12.txt` r. 10: `BusMaster-`), e l'SDK può togliere e rimettere il dispositivo PCI (`fpga_mgmt.c` r. 637-649). Chi ricaricasse e richiamasse solo `fnxs_accendi` avrebbe SLVERR su ogni accesso (spec r. 293). Non è silenzioso: si accendono gli errori 1 e 2.
**Rimedio:** una riga nel §2: dopo una ricarica si fa `xs_close` e poi `xs_open`. E un caso nella prova 7.

### B3. BASSO: se si chiedono più FPGA di quelle trovate, il passo 3 non spegne niente e dà l'errore sbagliato
`fnxs_host.h`, prima riga di `fnxs_spegni`: `if (h->tutte < h->n || h->tutte > 8) return -1;`, **prima** di scrivere il registro 2. Esempio: n = 8, trovate 7 con il modulo. Nessuna viene spenta, e −1 vuol dire anche "una non si ferma: si ricarica l'AFI". Il piano non dice che cosa fa `xs_open` in questo caso. La memoria non corre rischi, perché ci si ferma prima del passo 4.
**Rimedio:** dopo il passo 2, se le trovate sono meno di n, errore suo con i due numeri. Va nella prova 7.

### B4. BASSO: non è scritto dove va `ring-host`, e un file già presente non cambia processore
§2 passo 5: ogni file va "nella memoria del processore della FPGA che lo **legge**". `ring-host` lo legge l'host, non una FPGA: la regola non dà una risposta. Inoltre i file non si cancellano mai (§2), e `set_mempolicy` vale solo per le pagine nuove. Quindi un file finito una volta sul processore lontano ci resta a ogni avvio; il piano lo segnala in un campo, ma non dice come rimediare. Conta solo per la velocità.
**Rimedio:** scrivere che `ring-host` va sul processore dove gira il programma host. Scrivere anche che, per spostare un file, lo si cancella a mano con tutte le FPGA spente.

## Non verificato
- **Prova 8** (pagine grandi vere): qui sono 0 (`HugePages_Total: 0`) e non ho toccato `/proc/sys`. Ho provato `fpga_dma_mem.c` solo su file normali.
- **Uso di GitHub Actions:** la regola "DOVE GIRA IL LAVORO" citata nel piano non è in `CLAUDE.md` né altrove nel repository, fuori dai documenti di questo lavoro. Il piano dice che sta nelle istruzioni del progetto, che io non vedo. `CLAUDE.md` da solo chiederebbe un sì.
- **Il sì di Mirco alla partenza:** il compito lo chiede, e dice che il coordinatore ha fatto partire il lavoro alle 21:43. Il piano non ne parla.
- **Prova 0** con il core com'è (271 programmi, 78 s): non rifatta. Ho rifatto la 0b, che è più severa.
- Famiglie a caso della prova 4 solo in parte (117 corse su 1.090). Prove 2, 3, 5, 7 e 9 non esistono ancora.
- Niente sulla F2 vera.

## Conti

| Critici | Alti | Medi | Bassi |
| --- | --- | --- | --- |
| 0 | 0 | 0 | 4 |

**PULITO.**
