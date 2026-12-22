# Revisore esterno, P9 codice (CL per la shell F2), giro 1 — 22/12/2026

Revisore: un'altra istanza di Claude, con solo i file e la domanda. Repo al commit `19028906` (ramo `claude/agenti`),
copiato con `git archive` in `/tmp/esterno-p9-giro1/repo`; librerie in `FNXR_CARTELLA=/tmp/esterno-p9-giro1/costruito`.
Nessun file del repo cambiato tranne questo rapporto.

## Cosa ha verificato / cosa NON ha verificato

- Verificato (eseguito, Verilator 5.054):
  - `python test_cl.py --caso 0` nella copia: 16 prove dirette su 16 passate (38 s).
  - `bash f2/lint_f2.sh` nella copia: "lint F2: passato (0 avvisi ...)".
  - 4 guasti nuovi (non in `test_guasti_cl.py`) su `fnx_cl.sv`, con le 16 prove dirette: nessuno preso; il primo
    anche con 2 programmi a caso: non preso (script `/tmp/esterno-p9-giro1/mut/muta.py`).
  - Un banco mio, scritto da zero, con un maestro AXI che ha i canali indipendenti
    (`/tmp/esterno-p9-giro1/axi/axi_tb.cpp`, `fnx_cl` con NX = NY = 1, L = 6, W = 64): dato prima dell'indirizzo,
    AW e AR nello stesso ciclo, due scritture e due letture in volo con `bready`/`rready` bassi per 300 cicli,
    `avvio` dall'OCL a 0-3 cicli da un AW del PCIS, durata di un burst da 4 KB.
  - `fnxh_scrivi_bar4` a motore in corsa (`/tmp/esterno-p9-giro1/mut/bar4_in_corsa.py`).
  - Lettura del codice di `fnx_cl.sv`, `fnx_cl_f2.sv`/`fai_top.py`, `fnx_host.c`, `piattaforma_vera.c`,
    `piattaforma_cl.cpp`, `banco_cl.cpp`, `test_cl.py`, `test_guasti_cl.py`, `prova_v2.py --cl`, contro `CL.md` e
    la spec AWS (`AWS_Shell_Interface_Specification.md`, `AWS_Shell_ERRATA.md`, `How_To_Detect_Shell_Timeout.md`,
    `cl_ports.vh` al commit `c0671419`).
- NON verificato:
  - `test_guasti_cl.py` intero (troppo lungo per i limiti di questa revisione) e le prove a caso intere (28 programmi).
  - Il comportamento della shell vera (ordine, tempi, come spezza BAR4 e XDMA): non si può gratis, come dice `CL.md`.
  - `piattaforma_vera.c` e `fpga_pci_write_burst`: l'SDK di AWS non c'è in `/home/claude/ext` (c'è solo `hdk`).

## Esito

**PULITO**: 0 CRITICO, 0 ALTO, 1 MEDIO, 3 BASSI provati (C/A/M/B = 0/0/1/3).

Il codice della CL è giusto in tutti i casi AXI che ho provato, anche quelli che la shell finta non fa. Il rilievo
medio riguarda le prove, non il codice: la shell finta manda una transazione alla volta, quindi una parte del
comportamento che la shell vera usa (spec r. 237: fino a 32 transazioni in volo) non ha nessuna prova.

## Rilievi confermati (con la prova)

### M1 (MEDIO) — La shell finta non prova mai più transazioni insieme: 4 guasti veri non presi

**Cosa.** `piattaforma_cl.cpp` fa una transazione PCIS alla volta e la chiude del tutto prima della successiva:
- `scrivi_tr` alza AW con `wvalid = 0` e `arvalid = 0` (r. 235); manda il dato solo dopo che AW è preso (r. 244, 258);
  aspetta B prima di tornare (r. 270-285);
- `leggi_tr` alza AR con `awvalid = 0` (r. 298);
- `chiamata` lancia le transazioni una dopo l'altra (r. 346): le "32 in volo" sono solo un conto del tempo, sul bus
  ce n'è sempre una;
- `bready`/`rready` bassi al più 1 ciclo (r. 270, 309: `caso(1)`).

Quindi nessuna prova manda il dato prima dell'indirizzo, AW e AR nello stesso ciclo, o un secondo AW/AR mentre il
primo è ancora in corso. La spec dice che la shell vera ha fino a 32 transazioni in volo per tipo e una coda da 16
(`AWS_Shell_Interface_Specification.md` r. 237), e AXI permette il dato prima dell'indirizzo. `CL.md` §3 dice "se
arrivano insieme, prima la scrittura", e nella sezione in cima dice che "ogni riga delle due tabelle e ogni regola
qui sotto ha una prova in `test_cl.py` e almeno un guasto di `test_guasti_cl.py` che la rompe ed è preso": per questa
regola non è vero.

**Prova 1, guasti non presi** (`muta.py`, 16 prove dirette di `test_cl.py` con il guasto; tutte passano):

| Guasto in `fnx_cl.sv` | Sulla shell vera | Esito |
| --- | --- | --- |
| r. 166 `pcis_arready = ps == P_LIBERO && !rst;` (non guarda `awvalid`) | AW e AR insieme: la CL prende tutti e due gli handshake ma serve solo la scrittura, la lettura si perde, la shell va in timeout (r. 239-243: va ricaricata) | NON PRESO (anche con 2 programmi a caso: "2 programmi x 2 Vcycle uguali al modello") |
| r. 168 `wready` alto anche in `P_LIBERO` | dato prima dell'indirizzo preso e buttato | NON PRESO |
| r. 165 `awready` alto anche in `P_BRESP` | AW della scrittura dopo preso e perso | NON PRESO |
| r. 166 `arready` alto anche in `P_RVALID` | AR della lettura dopo preso e perso | NON PRESO |

Uscita:
```
NON PRESO M1 arready senza guardare awvalid (AR perso se AW e AR insieme)
NON PRESO M2 wready alto anche in P_LIBERO (dato prima di AW preso e perso)
NON PRESO M3 awready alto anche in P_BRESP (AW della transazione dopo preso e perso)
NON PRESO M4 arready alto anche in P_RVALID (AR della lettura dopo preso e perso)
```

**Prova 2, il codice di oggi va bene** (`axi_tb.cpp`, maestro con i canali indipendenti): T1 dato 30 cicli prima
dell'indirizzo, T2 AW e AR nello stesso ciclo, T3 due scritture in volo con `bready` basso 300 cicli, T4 due letture
in volo con `rready` basso 300 cicli (dato fermo mentre aspetta, ID e `rlast` giusti): tutti passati, dati giusti.

**Perché MEDIO e non ALTO.** Il codice di oggi è giusto (prova 2); manca la prova che lo tiene giusto. Una modifica
futura che rompe uno di questi casi passa tutte le prove e si vede solo sulla FPGA, con una shell da ricaricare.

**Come si sistema.** Nella finta, una modalità con i canali indipendenti (come `axi_tb.cpp`): dato prima
dell'indirizzo, AW e AR insieme, AW/AR successivi già alti mentre il primo va avanti, `bready`/`rready` bassi a
lungo; i 4 guasti sopra in `test_guasti_cl.py`. In alternativa, `CL.md` in cima dice che questi casi non sono provati.

### B1 (BASSO) — `avvio` dall'OCL non rifiutato se l'AW del PCIS è preso nel ciclo della decisione

**Cosa.** `CL.md` regola 10: "`avvio` dall'OCL con una scrittura PCIS accettata e non finita non parte e accende il
bit 2". La CL decide in `O_LIBERO` guardando `p_scrittura_in_corso` (`fnx_cl.sv` r. 248, 319), che vale solo dal
ciclo dopo l'AW. Se il PCIS prende l'AW proprio nel ciclo della decisione, la richiesta di `avvio` va alla porta il
ciclo dopo, quando la scrittura è già accettata, e passa.

**Prova** (`axi_tb.cpp`, T5; k = cicli fra l'AW dell'OCL per 0x44 e l'AW del PCIS):
```
k=0: ... AW PCIS preso al ciclo 1973; errori CL 4, errori macchina 0, Vcycle fatti 0 -> 0, ... 8 su 8   (rifiutato, giusto)
k=1: macchina fuori da FERMO dal ciclo 3031; OCL AW di 0x44 preso al ciclo 3028, AW PCIS preso al ciclo 3029;
     errori CL 0, errori macchina 1, Vcycle fatti 0 -> 1, 0x0C 8; parole PCIS nei registri 0 su 8
```
Con k = 1 l'AW è preso al ciclo 3029, la richiesta di `avvio` è al ciclo 3030 (la macchina esce da FERMO al 3031):
il Vcycle parte, il bit 2 resta spento, le 8 parole della scrittura si perdono (regola 1), ma 0x0C le conta lo stesso.
Con k ≥ 2 l'AW arriva quando `avvio` è già chiesto: lì la regola 10 non promette niente.

**Perché BASSO.** Succede solo se l'host non segue la regola 8 (che vieta proprio questo), dura un ciclo, e si vede
dopo: bit 0 degli errori della macchina, `fnxh_aspetta` torna `FNXH_EMACCHINA`.
**Come si sistema.** Contare come "in corso" anche `ps == P_LIBERO && pcis_awvalid` (r. 248), oppure scrivere in
`CL.md` regola 10 che l'AW preso nello stesso ciclo non si vede.

### B2 (BASSO) — 0x0C conta le corsie che la macchina butta: `fnxh_scrivi_bar4` dice OK

**Cosa.** `parola_scritta` (r. 287) conta ogni corsia mandata alla porta, anche quando la macchina non è ferma e la
scrittura non fa niente (regola 1). `CL.md` regola 9 usa 0x0C per sapere che le scritture BAR4 "sono arrivate" e dice
"una corsia scartata non si conta"; `fnxh_scrivi_bar4` (`fnx_host.c` r. 89-110) guarda solo 0x08, non gli errori
della macchina.

**Prova** (`bar4_in_corsa.py`):
```
fnxh_scrivi_bar4 a motore in corsa: ritorno 0 (0 = FNXH_OK); 0x0C 2146 -> 2147 ; errori CL 0 ; errori macchina 1
fnxh_aspetta: 5 (5 = FNXH_EMACCHINA); parola nel registro: 0x111
```
La parola non è scritta (0x111, il valore di prima), ma la funzione torna OK.

**Perché BASSO.** Scrivere a motore non fermo vuol già dire non seguire la regola 1, e l'errore si vede al
`fnxh_aspetta` dopo. **Come si sistema.** `fnxh_scrivi_bar4` guarda anche gli errori della macchina (0x4C), oppure
`CL.md` §3 dice "ogni corsia mandata alla porta conta 1, anche se la macchina la butta".

### B3 (BASSO) — Le letture PCIS fanno 10 cicli per battuta, non 8 come dice `CL.md`

**Cosa.** `CL.md` §3: "una parola per ciclo, 8 cicli per battuta; un burst da 4 KB circa 2,06 µs"; §6: "2 GB/s". In
lettura ogni battuta ha in più un ciclo per passare da `P_RCORSIE` a `P_RVALID` e uno per la risposta
(`fnx_cl.sv` r. 221-241).

**Prova** (`axi_tb.cpp`, T6, dall'AxVALID all'ultima risposta):
```
scrittura 4 KB: 514 cicli
lettura 4 KB: 640 cicli (64 battute)
```
640 / 64 = 10 cicli per battuta: 2,56 µs per 4 KB e 1,6 GB/s in lettura (contro 2,06 µs e 2 GB/s). La regola degli
8 KB resta giusta: 128 × 10 = 1.280 cicli più i ritardi, la finta misura 1.314 (sotto 2.000). Cambia di poco la stima
dei buffer degli XSEND (piano §3.1, letture): circa 5,1 µs di CL per chiamata invece di 4,1, cioè circa 2,06 ms per
Vcycle invece di 2,0 ms (64 × (0,97 + 26,1 + 5,1) µs).
**Come si sistema.** In `CL.md` §3 e §6 scrivere i due numeri, scrittura e lettura.

## Punti controllati e giusti (con la prova)

- **Burst, AxSIZE, ID, risposte.** Solo INCR e `AxSIZE` = 6 si servono (spec r. 177; ERRATA r. 16); gli altri si
  consumano fino a `wlast` con B, o con `arlen + 1` battute a 0, e accendono il bit 3 (prova `prova_burst_forzati`
  passata). `bid`/`rid` = ID preso con l'indirizzo, `rlast` sull'ultima battuta, BRESP/RRESP OKAY (la shell non porta
  gli errori AXI, spec r. 318). T3/T4: ID giusti con due transazioni in volo.
- **Byte enable e indirizzi non allineati.** La CL ignora `awaddr[5:0]` e usa `wstrb` corsia per corsia: giusto per
  gli esempi della spec r. 320-352 (indirizzo non allineato, strobe che partono dalla corsia giusta). Corsie parziali
  scartate col bit 0 (`prova_corsie` passata).
- **Handshake AXI.** Nessun ready dipende da un valid in modo vietato (`arready` dipende da `awvalid` di un altro
  canale: permesso); B solo dopo l'ultimo dato e l'indirizzo; R solo dopo AR; dato e `rlast` fermi mentre
  `rready` è basso (T4, controllato ciclo per ciclo).
- **Tempi.** Scrittura 4 KB 514 cicli (2,06 µs), lettura 640 (2,56 µs): una chiamata da 8 KB sta negli 8 µs anche
  in lettura; 16 KB no (`prova_tempi` passata). Con BAR4 (8 µs veri, spec r. 235): una scrittura da 64 B costa 11
  cicli (AW 1, dato 1, 8 corsie, B 1), 32 in volo ≈ 352 cicli, sotto 2.000.
- **Top per la shell.** `lint_f2.sh` passato; `fai_top.py` controlla le righe del template con `assert`; `ruser`,
  `dma_wr_full`/`rd_full` a 0; reset con 2 flop.
- **Host contro `CL.md`.** Regola 6 (`XDMA_MAX_BYTE` 8192 in `fnxh_scrivi_blocco`/`fnxh_leggi_blocco`), regola 7
  (`fnxh_carica_core` e `fnxh_xsend` fanno un DMA per spazio e per core), regola 9 (tempo massimo e 0x08 in
  `fnxh_scrivi_bar4`), regola 11 (`fnxh_aspetta` legge lo stato e poi "Vcycle fatti", che in `fnx_macchina.sv`
  r. 75 e 80 cambiano nello stesso ciclo). Giusti.

## Aperti (non provati, né in un senso né nell'altro)

- `test_guasti_cl.py` intero e le prove a caso intere: non rifatti qui.
- La CL ignora `ocl_cl_wstrb`: con accessi OCL parziali scriverebbe tutta la parola. `CL.md` §2 chiede accessi da
  32 bit allineati e l'host fa solo quelli: non è un errore, è un limite che `CL.md` dice già.
- Ordine fra OCL e PCIS e fra AW/W e AR sull'OCL della shell vera: non si vede gratis (`CL.md` lo dice già).
