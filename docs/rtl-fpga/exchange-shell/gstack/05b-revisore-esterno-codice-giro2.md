# Revisore esterno, codice, giro 2: l'innesto dello scambio PCIM (commit 34a23030)

**0 critici / 0 alti / 0 medi / 2 bassi. PULITO.**

Non ho trovato errori provati nel codice (modulo e parte host). I due rilievi bassi riguardano una citazione nei risultati e un controllo mancante in una prova.
"Pronto per la F2" vale con i limiti già scritti in `RISULTATI.md`: niente è mai girato su una shell vera, e il modulo non è stato sintetizzato.

## Cosa ha verificato / cosa NON ha verificato
**Verificato eseguendo** (cartella di lavoro `/home/claude/tmp-review-code2-e`, banchi miei in `own/`):
- `run_tests.py --quick --processes 1 lint skid tap cl host`: tutto passa, 66 s. `bench --quick`: 207 corse, 0 sbagliate, 269 s.
- `run_tests.py duration` completa: tutte le righe della tabella "Quanto costa il registro in mezzo" tornano identiche (791-819 → 788-829; 644-661 → 649-663; 1.384-1.426 → 1.397-1.576; 1.159-1.203 → 1.168-1.226; banda 16.660 → 16.785).
- **Rubinetto OCL, esplorazione completa degli stati** (`own/bfs.cpp`): ogni stato raggiungibile, con ogni combinazione di ingressi ammessa da AXI-Lite e indirizzo e dato sfasati al più di una scrittura. 2.743 stati, 97.784 passaggi, nessuna violazione: VALID che cade, risposta senza richiesta, accesso doppio o perso, lettura che supera una scrittura già presentata, scrittura successiva che supera la lettura, blocco. Da ogni stato tutto finisce in al più 17 cicli. Due guasti messi apposta vengono visti.
- **Parte host con le librerie vere di AWS** (`own/real.c`: `fpga_pci.c`, `fpga_pci_sysfs.c`, `fpga_dma_mem.c`, apertura e chiusura vere dei BAR di `fpga_mgmt`; finti solo il dialogo con la mailbox, i registri, hugetlbfs e l'indirizzo fisico), con ASan e UBSan: 60 aperture e chiusure con 8 FPGA, 0 errori, mappature 111 → 111, descrittori 6 → 6.
- **Politica di memoria sul kernel vero** (`own/pol.c`): 8 politiche di partenza diverse, tutte rimesse com'erano, anche dopo un nodo sconosciuto.
- Numeri: FPGA che non si ferma 7,03 s (scritto "circa 7"); 512 MiB riservati diventano 529 MB occupati; 86 + 1.090 = 1.176 corse; 300 − 29 = 271 programmi; 11 sostituzioni al banco; 104 registri fino a 0x39C.
- 9 guasti miei, non presenti in `run_faults.py`: 8 visti, 1 no (rilievo B2).
- Registro di GitHub delle prove 51461558342 e 51468622720.

**Verificato leggendo:** tutti i file indicati, tranne quanto scritto sotto; contratto; SDK (`fpga_dma_mem.c`, `fpga_pci.c`, `fpga_pci_sysfs.c`, parte di `fpga_mgmt.c`, Makefile: `libfpga_mgmt` contiene anche `fpga_dma`); spec della shell r. 195-356 ed ERRATA. Gli indirizzi 0x200-0x3FF non sono usati né da `fnx_cl.sv` né da `fnx4_cl.sv`.

**NON verificato:** shell vera, clock e sintesi (serve la F2 e Vivado); due nodi NUMA veri; i 271 programmi con i core veri e l'elenco completo dei guasti (girano a parte, per consegna non li ho rifatti); il tempo di lavoro scritto in `RISULTATI.md` §5.

**Indipendenza:** i rapporti in `gstack/` non li ho aperti. Una mia ricerca del numero 529 ha però mostrato una riga di `04` e una di `04b`, sulla memoria fissata in RAM: quel numero l'ho rimisurato da solo.

## Rilievi

### B1 (BASSO): la prova sulle pagine grandi citata nei risultati è di una versione precedente del codice host
- **Dove:** `docs/rtl-fpga/exchange-shell/RISULTATI.md`, tabella del §2, riga "Pagine grandi vere (GitHub, prova 51461558342)".
- **Prova:** `gh run list --workflow exchange-shell.yml`: la 51461558342 è del commit `28f613c0`. `git diff --stat 28f613c0 34a23030`: da allora `host/exchange_platform.c` è cambiato (40 righe toccate, la politica di memoria), e anche `exchange_platform.h` e `tests/fake_sdk.c`.
- **Conseguenza:** il numero citato non prova il codice di oggi. Il fatto resta vero: la prova 51468622720, sul commit `34a23030`, passa con 9 guasti visti su 9, stesso kernel 7.0 e un nodo.
- **Rimedio:** citare 51468622720.

### B2 (BASSO): la prova dell'host dice "niente resta aperto", ma non guarda i descrittori dei file degli anelli
- **Dove:** `lab/rtl-fpga/exchange-shell/tests/host_test.c:21-27` (`check_released`). Il commento dice "nothing left open, nothing left mapped"; la funzione guarda solo i campi della struttura (`ring_fd[i] == -1`), che `release` azzera comunque.
- **Prova:** tolto `if (m->ring_fd[i] >= 0) close(m->ring_fd[i]);` da `exchange_platform.c:204`, il gruppo `host` passa tutto ("every test passes").
- **Conseguenza:** nessuna oggi: il codice chiude i file (misurato: descrittori 6 → 6 dopo 60 giri). Se un domani la chiusura sparisse, un programma che apre e chiude tante volte finirebbe i descrittori e nessuna prova lo direbbe.
- **Rimedio:** contare le voci di `/proc/self/fd` prima e dopo, per esempio nel caso `handles`, e aggiungere questo guasto a `run_faults.py`.
