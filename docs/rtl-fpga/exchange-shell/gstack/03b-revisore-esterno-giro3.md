# Revisore esterno, giro 3: `PIANO.md` dell'innesto dello scambio PCIM (23/12/2026)

Oggetto: `docs/rtl-fpga/exchange-shell/PIANO.md` (sha256 `be87b916…d6bc779`), contro `SCAMBIO.md` e il punto 3 dell'incarico. Revisore: un'altra istanza di Claude, solo file e domanda. I rapporti dei giri 1 e 2 non li ho letti. Prove mie in `/home/claude/tmp-review-ext3`.

**Esito: 0 critici / 0 alti / 1 medio / 3 bassi. NON PULITO.** Il medio è una riga del §2: `xs_close` va fatta prima della ricarica dell'AFI, non dopo.

## Cosa ho verificato / cosa NON ho verificato
- **Verificato:** lettura di piano, contratto, incarico, `fnxs_host.h`, `fnxs_scambio.sv`, ponte OCL di `fnx_cl.sv`, `banco.cpp`, `dirette.h`, `vera.cpp`, `vera.py`, `prove.py`; SDK di AWS a c0671419 (`fpga_dma_mem.c`, `fpga_pci.c`, `fpga_pci_sysfs.c`, `fpga_mgmt.c`); spec della shell r. 200-330, ERRATA, `cl_ports.vh`; sorgenti del kernel (el8, 4.18, 5.15, 6.1); un programma di prova su `fnxs_spegni`.
- **NON verificato:** la F2 vera (serve una spesa); la regola di Mirco su GitHub Actions citata nel §4 (sta nelle istruzioni del progetto, che non ho); la prova 0 rilanciata (non richiesto: ho solo controllato che la somma torni). Il codice in `lab/rtl-fpga/exchange-shell/` ha la sua revisione: qui serve solo come indizio.

## Punti confermati
1. §1.1-1.3: `map_page` scrive 4 byte a zero, legge l'indirizzo della sola prima pagina, mappa da 0. Con A = 11 una zona è 16 × 128 KiB = 2 MiB; con A = 12, 4 MiB.
2. Spegnere tutte le FPGA prima di aprire i file, bus master per ultimo: rispetta le regole 7 e 8.
3. Stati dell'immagine: sono sette (`fpga_common.h` r. 221-237); i cinque che danno errore sono quelli elencati. 20 e 25 sono `FPGA_ERR_PCI_MISSING` e `FPGA_ERR_UNRESPONSIVE` (r. 146 e 163).
4. Registri: 0x200 + 4 × 103 = 0x39C; oltre, il modulo legge 0. In `CL.md` la mappa di oggi finisce a 0x7F, e `fnx_cl` confronta l'indirizzo intero: nessuno scontro.
5. Il registro AXI non rompe `fermo`: `B` e `R` devono tornare fino al modulo, quindi da fermo i registri in mezzo sono vuoti.
6. Segnali a 0: le fonti tornano (ERRATA; `cl_dram_hbm_dma.sv` r. 278). `wuser` e `wid` compaiono solo in `cl_ports.vh` r. 75 e 79, come dice il piano.
7. `HR` = 1 e `DT` = 2 sono quelli di `fnx4_per_cl.sv` r. 21 e 57; `fnx4_macchina.sv` r. 4 dice risposta a q + 6.
8. Prova 0: 31 + 100 + 60 + 30 + 20 + 30 = 271. Durate 791-819 e 644-661: sono in `durata.txt` r. 8 e 26.
9. L'incarico è coperto: tre funzioni, file di pagine grandi, bus master, `fnxs_spegni` su tutte, registro AXI sostituto dichiarato, caso `HR`/`DT`. `sysfs` al posto di `setpci` è motivato.

## Rilievi

### M1 — MEDIO. `xs_close` dopo la ricarica dell'AFI usa un BAR che non c'è più: il programma host cade
**Dove:** §2, "Dopo ogni ricarica dell'AFI si fa `xs_close` e poi `xs_open`: il caricamento può spegnere il bus master e togliere il dispositivo PCI".

`xs_close` "spegne tutte", cioè scrive e legge i registri dal BAR0 mappato **prima** della ricarica. Il piano stesso dice che la ricarica può togliere quel dispositivo.

**Prova (fonti):**
- L'SDK toglie e rimette il dispositivo quando cambiano i suoi numeri: `fpga_mgmt.c` r. 442-460 (pulizia) e r. 637-655 (caricamento) chiamano `fpga_pci_rescan_slot_app_pfs`, che scrive in `remove`. Lo script del progetto pulisce sempre prima di caricare (`fase3a/aws/sulla_macchina.sh`, funzione `carica`).
- `fpga_pci_attach` mappa `/sys/bus/pci/devices/…/resource0`.
- Il sistema del progetto è Rocky 8.10 (`fase3/aws/lancia.sh` r. 18). Nel kernel el8 (ramo `c8s`, `fs/kernfs/file.c`), quando il file di sysfs sparisce, `kernfs_drain_open_files` toglie la mappatura (r. 810) e l'accesso dopo finisce in `kernfs_vma_fault`: `if (!kernfs_get_active(of->kn)) return VM_FAULT_SIGBUS` (r. 351-361). In el8 non c'è `f_mapping`, che nei kernel 5.15 e 6.1 cambia questo comportamento (`grep f_mapping`: zero righe in 4.18 ed el8, presente in 5.15 e 6.1).

**Prova (comando), per i kernel dove la mappatura resta ma il BAR risponde tutti 1:** `fnxs_spegni` vero, 8 FPGA:
```
fnxs_spegni = -1, attesa chiesta 8001000 us
```
Cioè 8 secondi e "non si ferma, ricarica l'AFI" su FPGA appena ricaricate.

**Conseguenza:** è la strada della regola 9 (il bus è scaduto, si ricarica l'AFI). Sul sistema del progetto il programma host muore con SIGBUS alla prima scrittura. Non si rovinano dati: i file restano e un programma nuovo riparte. Per questo è medio e non alto.

**Le prove del piano non lo vedono:** nel banco dei core (`tests/patches.py`) l'ordine è quello del piano, ma l'SDK finto non toglie mai il BAR; in `tests/host_test.c` r. 205-207 l'ordine è già quello giusto (chiudi, ricarica, apri), cioè diverso dal piano.

**Rimedio:** scrivere "**prima** di ricaricare un'AFI si fa `xs_close`, anche se dice che una FPGA non si ferma; **dopo**, `xs_open`". È sicuro: i file restano e `xs_open` rispegne tutto prima di toccarli. Stessa riga in `exchange_platform.h`. Nella prova 7: l'SDK finto toglie davvero la mappatura alla ricarica, così l'ordine sbagliato fa fallire la prova.

### B1 — BASSO. I file si chiamano con il numero dello scambio, non con lo slot: possono restare sul processore sbagliato
**Dove:** §2 passi 4 e 5, e "Le FPGA scambio le numera nell'ordine degli slot".

**Controesempio:** 8 FPGA, slot 0-3 sul processore 0 e 4-7 sul processore 1. Prima corsa con lo slot 0 pulito (`CLEARED`, si salta) e 4 FPGA: la FPGA 3 è lo slot 4, quindi `ring-3` nasce sul processore 1. Seconda corsa con tutte caricate: la FPGA 3 è lo slot 3, processore 0, ma `ring-3` c'era già e "non si sposta". Da lì in poi quella FPGA legge dall'altro processore, contro il §3 del contratto. I risultati restano giusti e il campo del passo 5 lo dice, quindi è basso.

**Rimedio:** nome dallo slot (`ring-slot-4`), oppure una riga nei limiti (§7).

### B2 — BASSO. Manca che cosa fare quando `numa_node` vale −1
**Dove:** §2 passo 5, "`numa_node` da sysfs".

**Prova:** −1 è un valore normale di sysfs. Su questa macchina `cat /sys/bus/pci/devices/*/numa_node | sort | uniq -c` dà `13 -1`. −1 non è un processore da passare a `set_mempolicy`, e il piano non dice se è un errore o se si va avanti.

**Rimedio:** una riga: "−1 = non si sa: nessuna preferenza, si va avanti, e il campo lo dice".

### B3 — BASSO. Prova 4: "le righe cambiate sono tre" non è vero
**Dove:** §4, prova 4.

**Prova:** le sostituzioni che servono sono 11: `patches.py` ha `BENCH` 7, `MEMORY` 2, `DIRECT` 2 (contate con Python). Oltre alle tre del piano ci sono il nome del modulo, l'OCL a riposo durante il `rst`, il giro che guardava lo stato dalla porta dei registri e il controllo dei segnali a 0. Ognuna è controllata "una volta sola", quindi la prova vale; è il testo che promette meno di quello che cambia.

**Rimedio:** "tre tipi di cambio, 11 sostituzioni, elencate in `patches.py`".

## Conteggio e verdetto
| Critici | Alti | Medi | Bassi |
| --- | --- | --- | --- |
| 0 | 0 | 1 | 3 |

**NON PULITO** (pulito = zero medi, alti e critici). Corretto M1, il piano è costruibile com'è scritto.
