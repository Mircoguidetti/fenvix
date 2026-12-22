# Fase 3, P9: integrazione con la shell F2 (CL, DMA, caricamento delle istruzioni), parte gratis (22/12/2026)

Richiesta: il lavoro "Integrazione con la shell F2: CL, DMA, caricamento delle istruzioni" di `PIANO-v4.md` fase 3
(r. 372, 3 g STIMATI), solo la parte gratis: codice e prove in Verilator, e il contratto `CL.md` a partire da
`CL-bozza.md`. Fuori: simulazione con il kit AWS e sintesi (si pagano; Mirco non ha dato il sì). Il codice DMA della
3a (`lab/rtl-fpga/fase3a/`) si legge e si copia, non si modifica (ci lavora A2). `ISA.md` non si tocca. Scrivo solo in
`lab/rtl-fpga/fase3/` e `docs/rtl-fpga/fase3/` (e `docs/rtl-fpga/contratti/CL.md`, di cui la fase 3 è padrona:
`PIANO-v4.md` r. 139).

Etichette: MISURATO, STIMATO, RIPORTATO, DICHIARATO (come in `PROGETTO-fase3.md`).

## Cosa ha verificato / cosa NON ha verificato

- Aggiornamento dopo il lavoro (22/12): i tempi del ponte di §3.1 (8 cicli per battuta, 2,06 µs per 4 KB, circa
  2,0 ms per Vcycle per gli XSEND) sono superati dalle misure in Verilator: 8,2 cicli per battuta in scrittura e
  10,1 in lettura (2,6 µs per 4 KB), XSEND circa 2,1 ms (`CL.md` §3 e §6, `P9-shell-F2-risultati.md`). Gli scarti
  dal piano sono in `P9-shell-F2-risultati.md`.
- Questo è un piano: nessun numero misurato. I fatti sulla shell vengono da `hdk/docs/AWS_Shell_Interface_Specification.md`,
  `How_To_Detect_Shell_Timeout.md` e `AWS_Shell_ERRATA.md`
  di aws/aws-fpga al commit `c0671419` (lo stesso della 3a, `fase3a/banco/prendi_aws.sh`): RIPORTATO.
- NON verificato: che sull'OCL una lettura arrivi alla CL dopo la scrittura che la precede (la lettura indiretta,
  0x1C poi 0x20, e il numero degli XSEND a ogni Vcycle ci contano); la CL risponde a una richiesta alla volta e
  serve prima la scrittura se arrivano insieme, ma l'ordine della shell non si vede gratis.
- NON verificato (cercato nelle fonti AWS e sul web, non si trova): quale tempo massimo vale davvero per XDMA (5 s o
  8 µs); se `pwrite`/`pread` del driver XDMA tornano solo dopo l'ultima risposta B / l'ultima battuta, e quindi che
  fra due chiamate non ci sia coda; come il driver spezza una chiamata in burst.
- NON verificato (e non si può gratis): che la shell vera mandi le transazioni come le manda il banco (tempi, ordine
  fra OCL e PCIS, come la CPU spezza le scritture di BAR4). Lo prova la simulazione con il kit AWS (passo dopo, a
  pagamento) e poi la FPGA.

## 1. Cosa esiste già (cercato nel repo)

| Cosa | File | Come lo uso |
| --- | --- | --- |
| Core RTL v2 con la porta dell'host (N1), provato | `lab/rtl-fpga/fase3/rtl/fnx_macchina.sv`, `fnx_core.sv`; `P3-P7-core-rtl.md` (10 giri puliti) | la CL lo mette dentro così com'è |
| Banco Verilator core + modello, ciclo per ciclo | `lab/rtl-fpga/fase3/banco/banco.cpp`, `rtl.py`, `genera.py`, `test_*.py` | copio `banco.cpp` in `banco_cl.cpp`: cambia solo come l'host arriva alla porta |
| Contratto della porta | `docs/rtl-fpga/fase3/CL-bozza.md` | base di `CL.md` |
| Livello piattaforma dell'host provato sulla F2 vera (OCL con `fpga_pci_poke/peek`, BAR4 con `fpga_pci_write_burst`, XDMA con `pwrite/pread` su `/dev/xdma0_h2c_0`) | `lab/rtl-fpga/fase3a/misura/piattaforma.h`, `piattaforma_vera.c` (corsa del 21/12: OCL, BAR4 e XDMA usati, `RISULTATI.md` M6, M7; RIPORTATO) | copia in `fase3/host/`, non modificata nelle parti provate |
| Piattaforma finta (shell in C++ attorno a un RTL in Verilator) | `lab/rtl-fpga/fase3a/banco/piattaforma_finta.cpp` | esempio per la mia finta: la sua guida OCL (impulso, poi attesa della risposta) |
| Interfaccia vera della shell | aws-fpga `c0671419`: `cl_ports.vh`, `CL_TEMPLATE.sv`, `AWS_Shell_Interface_Specification.md` | porte e regole della CL; il top F2 segue `CL_TEMPLATE.sv` |
| Scambio avviato dalla FPGA (PCIM) | voce N3 della 3a (`PIANO-v4.md` r. 737), thread A2 | **non** in questo lavoro |

## 2. Fatti della shell che decidono il progetto (RIPORTATO, spec AWS sopra)

- Tutto su `clk_main_a0` a 250 MHz; `rst_main_n` attivo basso, sincrono (r. 199, 210).
- OCL: AXI-Lite a 32 bit su BAR0 dell'AppPF (64 MiB). Un accesso più largo di 32 bit la shell lo spezza in accessi
  da 32 bit (r. 124, 355).
- PCIS: AXI4 a 512 bit, su BAR4 dell'AppPF (128 GiB) e sul DMA (XDMA); solo burst INCR; l'ID dice da dove viene
  (0x20 PCIe, 0x00-0x03 canali XDMA) (r. 128, 167, 177, 212-227).
- Tempo massimo per transazione: la spec dice 8 µs per BAR4 e 5 s per XDMA (r. 232-235), ma
  `How_To_Detect_Shell_Timeout.md` r. 3 dice 8 µs per ogni transazione del DMA_PCIS e `AWS_Shell_ERRATA.md` r. 15 che
  anche quelle del DMA vanno finite entro il tempo massimo. Le fonti non sono d'accordo: **il progetto vale per il caso
  peggiore, 8 µs anche per XDMA** (rilievo A1 del giro 1). Il tempo parte quando la shell **invia** la transazione, prima di una
  coda da 16 fra la shell e la CL (l'AxVALID che la CL vede può arrivare dopo); fino a 32 transazioni in volo per tipo (r. 237). Dopo un timeout la shell va ricaricata (r. 243).
- Sul PCIS arrivano solo `AxSIZE` = 6, battute da 64 byte (`AWS_Shell_ERRATA.md` r. 16).
- Le scritture possono avere byte enable parziali (un accesso da 8 byte non allineato dà `wstrb` 0x1fe, r. 339-350).

## 3. Cosa costruisco

**3.1 `rtl/fnx_cl.sv`: la CL senza la shell.** Porte: `clk`, `rst_n`, OCL (AXI-Lite slave), PCIS (AXI4 slave 512
bit). Dentro: `fnx_macchina` così com'è, e tre pezzi:

- **Ponte OCL** (registri a 32 bit, offset in byte):

  | Offset | Registro |
  | --- | --- |
  | 0x00 | identità `0x464E5833` ("FNX3"), solo lettura |
  | 0x04 | versione della CL (1), solo lettura |
  | 0x08 | errori della CL (si spengono scrivendo 1): bit 0 parola PCIS con byte enable parziale (scartata), bit 1 indirizzo PCIS fuori dalla finestra, bit 2 `avvio` dall'OCL con una scrittura PCIS non finita, bit 3 burst non INCR o `AxSIZE` ≠ 6 (scritture scartate, letture 0) |
  | 0x0C | parole PCIS scritte (contatore a 32 bit, solo lettura): l'host lo usa per sapere che le scritture di BAR4 sono arrivate |
  | 0x10 | indirizzo indiretto (`h_addr`) |
  | 0x14, 0x18 | dato indiretto da scrivere, parte bassa e alta |
  | 0x1C | comando: scrivendo 1 si scrive il dato all'indirizzo; scrivendo 0 si legge |
  | 0x20, 0x24 | dato letto, parte bassa e alta |
  | 0x40 + 4k (k 0-15) | registro k della macchina (`h_addr` = 0x8000_0000 + k), parte bassa: VCPL, `avvio`, stato, errori, ciclo, Vcycle fatti con un solo accesso OCL |
  | altro | legge 0, una scrittura non fa niente |

  Risposta sempre OKAY (la shell non porta gli errori AXI all'host, r. 318: gli errori si leggono a 0x08).
  Gli offset stanno in un solo posto per lingua: `localparam` in `fnx_cl.sv`, `#define` in `host/fnx_cl_mappa.h`
  (usato da `fnx_host.c` e dalla finta); una prova li confronta fra loro e con la tabella di `CL.md` (T7 del giro 1).
- **Ponte PCIS**: la finestra è `indirizzo[34:3]` = `h_addr` (32 GiB dei 128 di BAR4): una parola da 64 bit della
  porta è una corsia da 8 byte del bus. Così, per ogni core, ogni spazio (programma, registri, memoria, tabella) è
  contiguo e un DMA lo carica; fra uno spazio e l'altro ci sono buchi dove gli indirizzi si ripetono (`fnx_core.sv`
  guarda solo i bit bassi), quindi **un DMA per spazio e per core**, mai uno che li attraversa. Una transazione alla volta (AW o AR, poi tutti i dati); per ogni battuta le corsie con `wstrb` = 0xFF si
  scrivono, quelle a 0 si saltano, quelle parziali si scartano con il bit 0. Letture: le corsie che la battuta copre
  (tutte e 8 con `arsize` = 6), una parola per ciclo. Indirizzo sopra 32 GiB: niente scrittura, lettura 0, bit 1.
- **Arbitro della porta**: OCL prima del PCIS, una richiesta per ciclo, la risposta torna a chi l'ha chiesta.
- `avvio` dall'OCL (0x44, o il comando indiretto con `h_addr` 0x8000_0001) con una scrittura PCIS accettata e non
  finita: non parte, bit 2. Niente attese sull'OCL (un'attesa lunga farebbe scattare il timeout della shell).
  `avvio` via PCIS parte quando arriva la sua corsia (le corsie prima sono già scritte: il ponte va in ordine); le
  corsie dopo, nella stessa transazione, trovano il motore non fermo e valgono la regola 1: `avvio` via PCIS va
  messo nell'ultima corsia di una transazione (scritto in `CL.md`, provato).
- **Tempo di ogni transazione:** il ponte fa una parola per ciclo, 8 cicli per battuta: un burst da 4 KB dura circa
  2,06 µs (STIMATO). Con 32 transazioni in coda l'ultima aspetterebbe circa 66 µs, sopra gli 8 µs. Regola per
  l'host: **ogni chiamata XDMA al più 8 KB** (2 transazioni, circa 4,1 µs, STIMATO); `pwrite`/`pread` bloccano, quindi
  fra due chiamate non c'è coda (NON verificato, vedi in cima). Lo spezzare a 8 KB lo fanno `fnxh_scrivi_blocco` e
  `fnxh_leggi_blocco` (il `pf_dma` della 3a fa un solo `pwrite` di tutti i byte, `piattaforma_vera.c` r. 72-84). Per
  BAR4 l'host non lo usa mentre va un DMA. La shell finta fa come la shell nel caso peggiore: a ogni chiamata
  `pf_dma` segna come **inviate subito** tutte le sue transazioni (fino a 32 in volo, le altre appena se ne chiude
  una), le passa alla CL una dopo l'altra, e controlla che ognuna finisca entro 8 µs (2.000 cicli) dal suo invio. Così
  una chiamata da 16 KB (circa 8,24 µs per la seconda metà) o un ponte più lento la finta li prende (rilievi G1/M1
  del giro 2).

Banda: una parola per ciclo = 2 GB/s a 250 MHz (STIMATO). XDMA arriva a 7,45 GB/s a 1 MiB (STIMATO, calcolato da
1 MiB in 140,7 µs MISURATO nella 3a M7, `fase3a/RISULTATI.md` r. 56): **la CL è il collo** per i trasferimenti lunghi (rilievo R1/M1 del giro 1). Con le
chiamate da 8 KB (26,4 µs fissi ciascuna, 3a M7, più circa 4,1 µs di CL) il caricamento di 64 core con W 16.384
(programma 4.096 + registri 2.048 + memoria 16.384 parole per core, 11,5 MB; 1.408 chiamate per programma, registri e
memoria, più 64 per tabella e lunghezza e 1 per VCPL = 1.473) dura circa 44,7 ms
(STIMATO; con chiamate grandi sarebbe circa 12,5 ms, ma oltre gli 8 µs). Si fa una volta per prova: va bene.

**Limite per ogni Vcycle (rilievo R5 del giro 1):** con la finestra identica i buffer degli XSEND di due core sono a
8 MiB l'uno dall'altro: leggerli costa, per core, il numero con la lettura OCL indiretta (due scritture, il cui tempo non è misurato, e
una lettura, 0,97 µs, 3a M6) e una chiamata XDMA c2h ogni 1.024 voci (26,1 µs fissi, 3a M7, più circa 4,1 µs di CL):
con 64 core e al più 1.024 voci per core circa 2,0 ms per Vcycle (STIMATO), con 4.096 voci circa 7,8 ms (rilievi
G2/B2 del giro 2, H4/B1 del giro 3). Per le prove in Verilator non conta; per la velocità vera
sì. Piano B (non in questo lavoro): una seconda finestra di raccolta nella CL che dà in fila numero e voci di tutti i
core, senza toccare il core; piano C: lo scambio avviato dalla FPGA (PCIM, voce N3 della 3a).

**3.2 `rtl/fnx_cl_f2.sv`: il top per la shell.** Modulo con `cl_ports.vh` come `CL_TEMPLATE.sv`: OCL e PCIS a
`fnx_cl`, tutte le altre uscite come nel template (PCIM, SDA, DDR spenti; id, stato, `flr_done`). Prova gratis:
`verilator --lint-only` con i file di AWS presi da uno script mio (`prendi_aws_cl.sh`, sullo stesso commit, con gli
sha256: `cl_ports.vh`, i `.vh` del template e `sh_ddr.stub.sv`, che è in chiaro; con lo stub `CL_TEMPLATE.sv` passa
il lint, provato dai revisori del giro 1). La sintesi no.

**3.3 `host/`: il programma dell'host.** `piattaforma.h` e `piattaforma_vera.c` copiati dalla 3a e cambiati solo
per avere più FPGA in un processo (ogni funzione prende il numero della FPGA: la versione della 3a ne apre una sola,
r. 19-35; rilievo R4 del giro 1): la copia cambiata non è provata sulla F2 vera (NON verificato); `fnx_host.c/.h`
sopra `piattaforma.h`: `fnxh_scrivi/leggi` (OCL indiretto), `fnxh_scrivi_blocco/leggi_blocco` (XDMA, e BAR4 come
seconda strada), `fnxh_carica` (programma, lunghezza, tabella, registri, memoria a 0, VCPL: un DMA per spazio e per
core), `fnxh_vcycle` (legge "Vcycle fatti" (0x54), scrive 1 in `avvio`, aspetta che "Vcycle fatti" salga di 1 e lo stato
sia 0, con un tempo massimo; poi legge gli errori della macchina e della CL: un `avvio` rifiutato o un comando
arrivato in un ordine diverso si vedono, rilievo R3 del giro 1), `fnxh_xsend` (il numero n con una lettura OCL
indiretta, poi solo le n voci con chiamate XDMA da al più 8 KB, cioè 1.024 voci per chiamata), `fnxh_errori`. Dopo scritture con BAR4 l'host aspetta il contatore 0x0C con un tempo massimo e guarda il bit 0
(una corsia scartata non si conta: senza tempo massimo aspetterebbe per sempre, R8). Le regole di `CL-bozza.md` (ordine fra due Vcycle) le segue il chiamante.

**3.4 `banco/piattaforma_cl.cpp`: la shell finta.** Le funzioni di `piattaforma.h` sopra `fnx_cl` in Verilator, con
due maestri scritti da zero (la finta della 3a non guida AXI: segnali `cfg_*` e `memcpy`, R9): OCL AXI-Lite
(indirizzo e dato in cicli diversi, in tutti e due gli ordini; tutti e 4 i `wstrb` a 1: la CL non guarda
`ocl_cl_wstrb` e l'host fa solo accessi da 32 bit allineati); XDMA come burst INCR da 512 bit di 4 KB (l'ultimo più
corto), che non passano i 4 KB; BAR4 come scritture da 64 byte e letture da 32 bit (una battuta, il dato nella sua
corsia). Tempi a caso con un seme, **con un tetto**: ritardi solo fra una transazione e l'altra (al più 16 cicli) e
`bready`/`rready` bassi al più 1 ciclo ogni 8 battute; così una chiamata da 8 KB resta sotto i 2.000 cicli con una CL
giusta (senza tetto, 8 cicli di ritardo per battuta la portano a 2.054, rilievo H3 del giro 3). Le prove dei tempi
(16 KB, ponte lento) usano burst da 4 KB: con burst da 64 B non scatterebbero (B2 del giro 3). Controlli di protocollo
nel banco: `bid`/`rid` uguali all'ID, numero di battute e `rlast` giusti, nessuna risposta in più, ogni transazione
finita entro 8 µs (2.000 cicli) **dal suo invio** (inizio della chiamata, o quando se ne chiude una se ce n'erano 32
in volo; come in §3.1), per BAR4 e per XDMA.

**3.5 `banco/banco_cl.cpp`: il banco con la CL.** Copia di `banco.cpp`: `scrivi`/`leggi`, `carica`, gli scambi e la
lettura completa passano da `fnx_host.c` → piattaforma finta → AXI → `fnx_cl`; `corri_rtl` e il comando in corsa
si riscrivono (oggi fanno andare il clock da soli, R10). Il
confronto ciclo per ciclo resta: la traccia si legge dai segnali interni di `fnx_macchina` (come oggi) a ogni
ciclo, chiunque faccia andare il clock. Python: `rtl.py` sceglie il banco con un parametro (il banco vecchio resta).
`confronta_traccia` e `confronta_stato` sono copiati da `banco.cpp` senza cambi (`banco.cpp` è provato e non lo
tocco); una prova controlla che il testo delle due funzioni sia uguale nei due file (scelta S2 del giro 1, fatta
così per non cambiare il banco provato).

## 4. Prove (tutte in Verilator, 0 €)

| Prova | Cosa dice |
| --- | --- |
| `test_cl.py` prove a caso | programmi di `genera.py` (anche i larghi) su 4-6 configurazioni (anche 2 FPGA), caricati con XDMA, corsi via OCL, scambi con XDMA: traccia e stato uguali al modello a ogni Vcycle |
| `test_cl.py` chip veri | PicoRV32 e Rocket piccolo con la CL: uguali al modello |
| `test_cl.py` prove dirette | ogni registro OCL; byte enable parziali, a 0, misti; indirizzo fuori finestra; `AxSIZE` ≠ 6 e burst non INCR (errore, niente scritture); burst con `awlen` 0 e 63; `avvio` via PCIS nell'ultima corsia e a metà transazione; `avvio` dall'OCL (0x44 e indiretto) con una scrittura PCIS a metà; una chiamata XDMA da 8 KB sta negli 8 µs, una da 16 KB no (la finta la segnala); scritture BAR4 e contatore 0x0C; una corsia BAR4 scartata durante l'attesa del contatore: l'host torna errore per tempo massimo (R8); un `avvio` rifiutato: `fnxh_vcycle` torna errore (R3); `fnxh_xsend` con 4.096 e 1.025 voci in un core (il secondo pezzo da 1.024; H2 del giro 3); reset nel mezzo; OCL e PCIS insieme (l'arbitro); comando a motore in corsa (regola 1) via OCL e via PCIS; letture BAR4 |
| `test_guasti_cl.py` | guasti messi apposta in `fnx_cl.sv` (corsie, contatore, arbitro, ID, `rlast`, errori, finestra, `avvio` bloccato, ponte a una parola ogni 2 cicli) e in `fnx_host.c` (chiamate XDMA non spezzate a 8 KB, `fnxh_vcycle` che guarda solo lo stato, attesa del contatore senza tempo massimo, indirizzo sbagliato nel secondo pezzo di `fnxh_xsend`): tutti presi |
| lint del top F2 | `fnx_cl_f2.sv` con `cl_ports.vh` passa `verilator --lint-only` |

Le prove del core di P3-P7 non si rifanno: il core non cambia.

## 5. `CL.md`

`docs/rtl-fpga/contratti/CL.md` v1: la porta dell'host di `CL-bozza.md` (tabella degli indirizzi e regole 1-5) più
la parte della shell (registri OCL, finestra PCIS, errori della CL, regole per l'host: aspettare la fine di ogni
DMA; chiamate XDMA al più 8 KB; dopo BAR4 aspettare il contatore 0x0C; non usare BAR4 mentre va un DMA, per gli
8 µs; `avvio` via PCIS solo nell'ultima corsia; un DMA per spazio e per core). Il testo per l'ISA (N1)
resta nella bozza: lo passa il coordinatore al thread che scrive l'ISA v4.

## 6. Stima da senior (3 g del piano, STIMATO lavoro per lavoro)

| Lavoro | Stima | Motivo |
| --- | --- | --- |
| `fnx_cl.sv` (OCL, PCIS, arbitro) | 0,75 g | due slave AXI semplici, una transazione alla volta |
| top F2 e lint | 0,25 g | copia del template |
| `fnx_host.c` e piattaforma finta | 0,75 g | la finta è la parte lunga: tempi a caso e controlli di protocollo |
| `banco_cl.cpp`, prove, guasti | 1 g | il banco è una copia, ma `corri_rtl` e il comando in corsa si riscrivono; le prove dirette sono nuove |
| `CL.md` | 0,25 g | dalla bozza |
| giri di revisione | 0,5 g + attese | P8 ha avuto 10 giri; qui il codice nuovo è meno |

Totale 3,75 g (STIMATO): 3,5 g dopo il giro 1 (R10), più un quarto di giornata per le prove e i guasti dell'host
aggiunti ai giri 2 e 3.

## 7. Rischi e piano B (dal meno caro)

| Rischio | B | C | D |
| --- | --- | --- | --- |
| La CPU spezza le scritture di BAR4 in pezzi con byte enable parziali (parole scartate, bit 0) | caricare solo con XDMA (sempre battute intere) | merge dei pezzi nella CL (lettura, unione, scrittura) solo per i core | OCL indiretto, una parola alla volta |
| Il core non regge 250 MHz (si sa solo con la sintesi) | ricetta di clock più lenta per `clk_main_a0` (la spec dice che verrà, r. 205: oggi non c'è) | MMCM nella CL e passaggio fra due clock (FIFO) fra ponti e macchina | — |
| Ordine fra OCL e PCIS diverso da quello del banco (una scrittura già inviata può stare nella coda da 16 della shell, che la CL non vede: il bit 2 vede solo quelle già accettate, spec r. 237) | l'host aspetta la fine di ogni DMA e, dopo BAR4, il contatore 0x0C; `fnxh_vcycle` controlla "Vcycle fatti" + 1 | tutto via PCIS (anche `avvio`, che è un indirizzo della finestra) | — |
| Il timeout di 8 µs (BAR4, e XDMA nel caso peggiore) | chiamate XDMA da 8 KB; l'host non mescola BAR4 e DMA | buffer delle scritture nella CL (risposta B appena la battuta è nel buffer) | ponte da più parole per ciclo verso core diversi |
| Leggere gli XSEND a ogni Vcycle costa una chiamata per core | finestra di raccolta nella CL | scambio avviato dalla FPGA (PCIM, N3 della 3a) | — |

## 8. Revisione del piano

| Giro | gstack `plan-eng-review` | Revisore esterno | Esito |
| --- | --- | --- | --- |
| 1 | 0/0/5/5 (`gstack/17-plan-eng-review-P9.md`) | 0/1/1/5 (`gstack/revisore-esterno-P9-piano.md`) | non pulito: A1 (8 µs anche per XDMA: `How_To_Detect_Shell_Timeout.md` r. 3; `AWS_Shell_ERRATA.md` r. 15 dice che anche il DMA ha un tempo massimo, senza dire quale); rilievi corretti sopra |
| 2 | 0/1/2/3 (`gstack/18-plan-eng-review-P9-giro2.md`) | 0/0/1/3 (`gstack/revisore-esterno-P9-piano-giro2.md`) | non pulito: G1 = M1 (la finta contava gli 8 µs dall'AxVALID della CL, non dall'invio), confermato; rilievi corretti sopra |
| 3 | 0/0/2/2 (`gstack/19-plan-eng-review-P9-giro3.md`) | 0/0/1/3 (`gstack/revisore-esterno-P9-piano-giro3.md`) | **PULITO tutti e due**; medi e bassi corretti sopra (§3.4 dall'invio, tetto ai ritardi, burst da 4 KB, letture BAR4, prova a 4.096 voci, costi per Vcycle, ordine sull'OCL fra i NON verificati); la correzione la rilegge il revisore del codice |
