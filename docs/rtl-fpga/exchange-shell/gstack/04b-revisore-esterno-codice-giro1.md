# Revisore esterno, giro 1 sul codice: l'innesto dello scambio PCIM (23/12/2026)

**0 critici / 0 alti / 0 medi / 4 bassi. PULITO.**

Oggetto: `lab/rtl-fpga/exchange-shell/`, `.github/workflows/exchange-shell.yml`, `PIANO.md` e `RISULTATI.md`, al commit 432ffbe3, contro `SCAMBIO.md` e i sorgenti di AWS al commit c0671419. Revisore: un'altra istanza di Claude, solo file e domanda.

**Risposta breve:** non ho trovato risultati sbagliati, memoria rovinata, blocchi o cadute. Il codice è pronto per la prima prova su una F2, con i limiti che i documenti già dichiarano (niente è mai girato su una F2). I 4 rilievi non cambiano nessun risultato. Uno (B4) va sistemato prima di scrivere il numero dei guasti.

## Cosa ha verificato / cosa NON ha verificato
**Verificato, rilanciando le prove (2 processi):**
- `run_tests.py --quick lint skid tap cl host`: tutto a posto, 63 s.
- `run_tests.py duration` intero: gli stessi numeri di `RISULTATI.md` §2 (791-819 → 788-829, 644-661 → 649-663, 1.384-1.426 → 1.397-1.576, 1.159-1.203 → 1.168-1.226, banda 16.660 → 16.785).
- `run_tests.py --quick cores`: 32 programmi, 0 sbagliati; il `rst` dimenticato visto 4 volte su 4.
- `run_faults.py` 5, 22, 37, 45, 72: quattro visti, il 45 no (rilievo B4).
- Il registro della prova di GitHub 51461558342: riuscita, kernel 7.0.0, un nodo, 9 guasti su 9. Da allora la parte host e la sua prova non sono cambiate (`git diff --stat 28f613c0 432ffbe3`).

**Verificato, con prove mie:** la preferenza di nodo con `numa_node` −1; il tempo per scoprire una FPGA che non si ferma (7,19 s: `RISULTATI.md` dice circa 7); lettura e rimessa a posto della politica di memoria con le chiamate vere del kernel, 7 modi su 7; l'ordine fra dati e indirizzi di scrittura sulle porte della shell; quanta memoria blocca `fpga_dma_mem_map`; la compilazione di tutti i guasti della parte host.

**Verificato, leggendo:**
- rubinetto, registro in mezzo e modulo, riga per riga; `fermo` resta giusto con i registri in mezzo, perché aspetta `B` e l'ultimo `R`;
- la parte host contro `fpga_mgmt.c`, `fpga_pci.c`, `fpga_pci_sysfs.c`, `fpga_dma_mem.c`; `libfpga_mgmt` contiene davvero `fpga_dma_mem_map` (Makefile di `fpga_mgmt`, r. 34-37);
- i registri 0x200-0x3FF: né `fnx_cl` né `fnx4_cl` li usano, e oltre 0x39C si legge 0;
- i conti dei documenti: 271 programmi, 29 saltati, 86 casi diretti, 1.090 a caso, 11 sostituzioni nel banco.

**NON verificato:**
- la F2 vera, il clock a 250 MHz e due processori veri: servono una spesa o la sintesi;
- la suite intera e il giro intero dei guasti: girano a parte. Dei guasti di `exchange_shell.sv` ho rilanciato solo il 37;
- che una pagina grande non venga mai spostata dal kernel mentre una FPGA la usa. Non ho un caso in cui succede, quindi non è un rilievo;
- la regola su GitHub Actions citata nel piano: sta nelle istruzioni del progetto, che non ho.

## Rilievi

### B1 — BASSO. Con `numa_node` −1 vale la preferenza della FPGA di prima
**Dove:** `lab/rtl-fpga/exchange-shell/host/exchange_platform.c:143`, `prefer_node`: con un nodo negativo esce senza fare niente, e la preferenza data per l'anello precedente resta attiva. `PIANO.md:28` e `exchange_platform.h:44` dicono "nessuna preferenza".

**Prova:** macchina finta della prova host, FPGA 0 sul nodo 0, FPGA 1 con `numa_node` −1. Eventi registrati:
```
prefer:1 map:0 map:1 prefer:2 map:8
wanted 0 -1 host 1; got 0 0 1
```
Fra `map:0` e `map:1` la politica non cambia: l'anello della FPGA 1 nasce con la preferenza per il nodo 0.

**Conseguenza:** solo velocità, e solo se alcune FPGA hanno il nodo e altre no. Il risultato resta giusto e il campo `node` dice dove è finita la pagina.

**Rimedio:** con un nodo negativo rimettere la politica di partenza prima di mappare, e un caso così nella prova `nodes`.

### B2 — BASSO. Con il registro in mezzo i dati di scrittura possono arrivare alla shell prima del loro indirizzo, e i documenti non lo dicono
**Dove:** `rtl/exchange_shell.sv:88` e `:92`, i registri separati di `aw` e `w`. `SCAMBIO.md:116` dice "`WVALID` si alza pochi cicli dopo `AWVALID`". `RISULTATI.md:75` elenca come differenza dal contratto solo il bit 2 del registro 3.

**Prova:** nel banco dello scambio ho aggiunto un contatore delle raffiche i cui dati sono già passati mentre la shell non ha ancora visto il loro `AWVALID`. Stessi semi, 10 corse per famiglia:

| Famiglia | Scambio da solo | Con `exchange_shell` |
| --- | --- | --- |
| `caso` | 0 | 1 |
| `ordine` | 0 | 2 |
| `spegni` | 0 | 2 |

**Conseguenza:** nessuna provata. AXI4 lo permette, e l'esempio di AWS mette anche lui un registro su tutti i canali (`cl_pcim_mstr.sv`, `PCI_AXI4_REG_SLC`). Tutte le 30 corse sono giuste. È la frase del contratto a non valere più sulle porte della shell. L'arbitro del banco non lo segnala: guarda solo che ci sia un `AWVALID` qualunque (`memoria.h:155`).

**Rimedio:** una riga in `RISULTATI.md` §4, accanto a quella sul bit 2, per chi tiene `SCAMBIO.md`.

### B3 — BASSO. `xs_open` blocca in RAM tutta la memoria del programma che la chiama, e non è scritto
**Dove:** `host/exchange_platform.c:165`, `map_ring` chiama `fpga_dma_mem_map`, che fa `mlockall(MCL_CURRENT)` (`fpga_dma_mem.c:72`). Né `exchange_platform.h`, né il piano, né i risultati lo dicono.

**Prova:** programma mio con il file vero di AWS. Riservo 512 MiB senza mai usarli, poi mappo un file da 2 MiB:
```
prima:  VmLck:       0 kB  VmRSS:    1556 kB
dopo :  VmLck:  529016 kB  VmRSS:  529024 kB
unmap:  VmLck:  526968 kB  VmRSS:  526976 kB
```

**Conseguenza:** la memoria riservata e non usata diventa occupata davvero, e lo resta anche dopo `xs_close`. Pesa solo per un programma host che riserva molto più di quello che usa. I risultati non cambiano.

**Rimedio:** una riga in `exchange_platform.h`: "chiamare `xs_open` prima di riservare molta memoria", oppure `munlockall` subito dopo le mappature (le pagine grandi non hanno bisogno di quel blocco per restare in memoria).

### B4 — BASSO. Cinque guasti su 78 non si compilano, quindi non provano niente
**Dove:** `run_faults.py:67`, `:73`, `:85`, `:86`, `:88` (guasti 45, 51, 63, 64 e 66), tutti nella parte host. La prova host compila con `-Werror` (`run_tests.py:112`), e il testo cambiato lascia un nome non usato o un `if` vuoto.

**Prova:** `run_faults.py 45` dà `UNSEEN 45 ... it does not build`. Compilati tutti i guasti della parte host con le stesse opzioni:
```
45 memory bit left off: unused parameter 'pci_dir'
51 empty slots asked for their state: unused variable 'g'
63 rings on any node: 'prefer_node' defined but not used
64 the memory policy ... changed for good: unused variable 'saved'
66 an unknown node looks like a known one: empty body in an 'if'
```
Con gli avvisi spenti, 45, 51, 63 e 64 fanno fallire la prova host, quindi le prove li vedono. Il **66 passa tutti i 20 casi**: `xs_open` mette già −1 in `node`, quindi togliere quella riga non cambia niente.

**Conseguenza:** il programma dei guasti è onesto, li conta come non visti ed esce con errore. Ma così com'è non può arrivare a 78 su 78, e il numero al posto di `@@FAULTS@@` deve dirlo.

**Rimedio:** riscrivere 45, 51, 63 e 64 in modo che si compilino (per esempio `if (0)` davanti alla chiamata). Cambiare il 66 in uno che si veda (per esempio `m->node[reader] = 0;`), oppure toglierlo con il motivo.

## Conteggio e verdetto
| Critici | Alti | Medi | Bassi |
| --- | --- | --- | --- |
| 0 | 0 | 0 | 4 |

**PULITO.**
