# Contratto `CL.md` v1: la CL della fase 3 per la shell F2 (core ↔ host), 22/12/2026

Padrone: la fase 3 (`PIANO-v4.md` r. 139). Nasce da `docs/rtl-fpga/fase3/CL-bozza.md` (porta dell'host, P6) e dal
piano P9 (`docs/rtl-fpga/fase3/P9-shell-F2-piano.md`). Il codice che lo segue: `lab/rtl-fpga/fase3/rtl/fnx_cl.sv`
(la CL), `fnx_macchina.sv` e `fnx_core.sv` (il core e la sua porta), `lab/rtl-fpga/fase3/f2/fnx_cl_f2.sv` (il top
per la shell), `lab/rtl-fpga/fase3/host/fnx_host.c` (l'host). Il testo per l'ISA (regola N1) non sta qui: resta in
`CL-bozza.md`, per il padrone dell'ISA.

Etichette: MISURATO, STIMATO, RIPORTATO, DICHIARATO.

## Cosa ha verificato / cosa NON ha verificato

- Verificato (MISURATO, Verilator 5.054, 22/12) con la CL intera, l'host vero (`fnx_host.c`) e una shell finta che fa
  la shell nel caso peggiore (`lab/rtl-fpga/fase3/banco/piattaforma_cl.cpp`), riga per riga nella tabella qui sotto
  (prove di `test_cl.py`, guasti di `test_guasti_cl.py` presi; numeri in `docs/rtl-fpga/fase3/P9-shell-F2-risultati.md`).
  La porta dell'host del core (§1, regole 1-5) è quella provata in P3-P7 (`CL-bozza.md`, `test_n1.py`, 112 guasti),
  che non cambia; qui passa dalla CL in tutte le prove a caso e nei chip veri.

  | Riga o regola | Prova | Guasto preso |
  | --- | --- | --- |
  | 0x00, 0x04 | `prova_registri_ocl`, `prova_mappa` | "posto sconosciuto letto come identità", "versione letta come identità" |
  | 0x08 (i 4 bit; spenti solo i bit scritti a 1) | `prova_corsie`, `prova_finestra`, `prova_burst_forzati`, `prova_avvio_ocl_durante_pcis`, `prova_canali` | "bit 0 mai acceso", "finestra di 512 GiB", "AxSIZE non guardato", "burst non guardato in lettura", "avvio … non bloccato", "errori: si spengono tutti" |
  | 0x0C | `prova_registri_ocl`, `prova_corsie`, `prova_reset` | "contatore: la corsia 0 non conta", "contatore non azzerato dal reset" |
  | 0x10-0x24 (accesso indiretto) | `prova_registri_ocl`, `prova_reset`, tutte le prove (l'host li usa) | "dato indiretto con le due parti scambiate", "lettura indiretta con la parte bassa in alto", "indirizzo indiretto non azzerato dal reset", "risposta prima del dato della porta", "host: lettura indiretta solo la parte bassa" |
  | 0x40 + 4k | `prova_registri_ocl` (k 0-15) | "registri della macchina 8-15 come 0-7" |
  | §3 finestra, corsie, burst, ID, `rlast`, arbitro | `prova_corsie`, `prova_finestra`, `prova_lunghezze`, `prova_burst_forzati`, `prova_arbitro`, `prova_canali` | 18 guasti del ponte PCIS e dell'arbitro (9 delle scritture, 4 delle letture, 1 dell'arbitro, 4 dei canali: corsie, righe, `bvalid`, `bid`, `rid`, `rlast`, `awready`/`arready`/`wready` fuori tempo, ponte lento) |
  | §3 "se arrivano insieme, prima la scrittura" | `prova_canali` (caso 2) | "arready senza guardare awvalid" |
  | regola 6 (8 KB) | `prova_tempi` | "host: scritture/letture XDMA non spezzate a 8 KB", "ponte lento" |
  | regola 7 (un DMA per spazio) | `prova_finestra` (un DMA oltre il registro 2.047 riscrive il registro 0) | nessuno: l'host fa un DMA per spazio per come è scritto (`fnxh_carica_core`) |
  | regola 8 (niente DMA e BAR4 insieme, aspettare ogni DMA) | è una regola d'uso che viene dai tempi (regola 6) e dalla regola 10; la finta fa una chiamata alla volta | nessuno |
  | regola 9 (BAR4, contatore, tempo massimo) | `prova_corsie` (corsia scartata: ECL; scrittura persa nella shell: ETEMPO in 200 µs; a motore in corsa: EMACCHINA; a motore fermo con gli errori della macchina o della CL accesi da prima: EMACCHINA, ECL), `prova_bar4` | "attesa del contatore senza tempo massimo né errori", "BAR4 senza tempo massimo", "BAR4 senza gli errori della macchina", "BAR4 guarda lo stato al posto degli errori della macchina", "BAR4 senza gli errori della CL dopo l'attesa" |
  | regola 10 (`avvio`; solo `avvio` è rifiutato: non le scritture nei core, né quelle negli altri registri della macchina, né le letture) | `prova_avvio_pcis`, `prova_avvio_ocl_durante_pcis`, `prova_canali` (casi 5-8: AW nello stesso ciclo, in attesa del dato, nelle corsie, in attesa di `bready`; con 0x44 e con l'`avvio` indiretto) | "avvio dall'OCL non bloccato", "… con l'AW preso nello stesso ciclo", "… bloccato solo durante le corsie", "avvio indiretto non bloccato", "avvio indiretto non bloccato con l'AW preso nello stesso ciclo", "bit 31 non guardato", "bit bassi non guardati", "guardato solo il bit 0", "rifiutati tutti i registri della macchina" (diretto e indiretto), "lettura diretta di avvio rifiutata", "rifiutata anche la lettura" |
  | regola 11 (`fnxh_vcycle`) | `prova_in_corsa`, `prova_avvio_ocl_durante_pcis`, `prova_tempi_host` | "fnxh_aspetta guarda solo lo stato", "fnxh_aspetta senza tempo massimo", "errori della CL non guardati dopo il Vcycle" |
  | §5 top | `lint_f2.sh` | "rready dell'OCL scollegato", "una porta della CL che non c'è" |
- NON verificato (e non si può gratis): che la shell vera mandi le transazioni come la finta (tempi, ordine fra OCL e
  PCIS, come la CPU spezza le scritture di BAR4, come il driver XDMA spezza una chiamata); quale tempo massimo vale per
  XDMA (le fonti AWS dicono 5 s e 8 µs: il contratto vale per 8 µs); che `pwrite`/`pread` del driver tornino solo a
  trasferimento finito; che sull'OCL una lettura arrivi dopo la scrittura che la precede. Lo prova la simulazione con
  il kit AWS (a pagamento) e poi la FPGA.
- NON verificato: che la CL stia nella VU47P e a 250 MHz (serve la sintesi, a pagamento). `host/piattaforma_vera.c`
  (copiata dalla 3a e cambiata per più FPGA in un processo) compila con l'SDK di AWS ma non è corsa sulla F2.

## 1. La porta dell'host del core (una per FPGA)

Una richiesta per ciclo: `h_req`, `h_we`, `h_addr[31:0]`, `h_wd[63:0]`; risposta al ciclo dopo: `h_ack`,
`h_rd[63:0]`. Nei posti segnati "—" una scrittura non fa niente (a motore fermo senza errore; a motore non fermo vale
la regola 1).

| `h_addr` | Spazio | Lettura | Scrittura |
| --- | --- | --- | --- |
| bit 31 = 0, [30:20] core (y · NX + x), [19:18] = 0 | registri, [10:0] numero | {C, V} (17 bit) | {C, V}: 0-1.791 con la porta della pipeline, 1.792-2.047 con quella della rete |
| [19:18] = 1 | memoria locale, [14:0] indirizzo (< W) | 16 bit | 16 bit |
| [19:18] = 2 | programma, [11:0] parola | 64 bit | 64 bit |
| [19:18] = 3, [17:0] = 0-31 | tabella delle funzioni | 16 bit | 16 bit |
| [19:18] = 3, 32 | lunghezza del programma (parole) | sì | sì |
| [19:18] = 3, 33 | XSEND dell'ultimo Vcycle (numero) | sì | — |
| [19:18] = 3, 4.096 + i | voce i del buffer degli XSEND: {casella[15:0], valore[15:0]}, in ordine di emissione | sì | — |
| bit 31 = 1, [3:0] = 0 | VCPL | sì | sì |
| 1 | avvio di un Vcycle (con qualsiasi valore scritto) | 0 | sì |
| 2 | stato: 0 fermo, 1 preparazione, 2 corsa | sì | — |
| 3 | errori della macchina (bit 0 comando a motore in corsa, 1 scontro su un collegamento x, 2 su un collegamento y, 3 due arrivi nello stesso core, 4 coda del programma vuota) | sì | i bit scritti a 1 si spengono |
| 4, 5 | ciclo nel Vcycle (in preparazione e a motore fermo: l'ultimo del Vcycle prima, cioè il suo VCPL − 1, o 0 se quel VCPL era 0; 0 dopo il reset), Vcycle fatti | sì | — |
| 6-15 | nessun registro | 0 | — |

## 2. I registri OCL (BAR0, AXI-Lite a 32 bit)

Accessi da 32 bit allineati. Risposta sempre OKAY: la shell non porta gli errori AXI all'host (spec AWS r. 318,
RIPORTATO); gli errori si leggono a 0x08.

| Offset | Registro |
| --- | --- |
| 0x00 | identità `0x464E5833` ("FNX3"), solo lettura |
| 0x04 | versione della CL (1), solo lettura |
| 0x08 | errori della CL (scrivendo 1 un bit si spegne, gli altri restano): bit 0 corsia PCIS con byte enable parziale (scartata), bit 1 indirizzo PCIS fuori dalla finestra, bit 2 `avvio` dall'OCL con una scrittura PCIS non finita (rifiutato), bit 3 burst non INCR o `AxSIZE` ≠ 6 (scritture scartate, letture 0). **Solo nella CL della v4:** bit 4 una richiesta persa in un reset dei soli core (0x30). Nella CL della v4 i bit 2 e 4 contano anche le scritture PCIS già prese dalla porta e ferme nella coda fra i due clock, prima del ponte |
| 0x0C | parole scritte dal PCIS (contatore a 32 bit, solo lettura; 0 dopo il reset) |
| 0x10 | indirizzo indiretto (`h_addr`) |
| 0x14 | dato indiretto da scrivere, parte bassa (bit 31-0) |
| 0x18 | dato indiretto da scrivere, parte alta (bit 63-32) |
| 0x1C | comando: scrivendo 1 si scrive il dato all'indirizzo; scrivendo 0 si legge |
| 0x20 | dato letto, parte bassa (bit 31-0) |
| 0x24 | dato letto, parte alta (bit 63-32) |
| 0x30 | **solo nella CL della v4** (in quella della fase 3 legge 0): reset dei soli core. Bit 0 = 1 tiene ferma nel reset la macchina con i core; il ponte e lo scambio fra le FPGA vanno avanti. L'host scrive 1 e lo rilegge, scrive 0 e lo rilegge, con lo scambio spento e tutte le FPGA ferme. Svuota anche le code fra i due clock |
| 0x34 | **solo nella CL della v4**, sola lettura: il clock dei core, che è diverso da quello delle porte (vedi sotto). Bit 0 = 1 il lato dei core è acceso; bit 1 = 1 il suo clock si è perso; bit 31-16 la frequenza con cui è costruito, in decimi di MHz (2000 = 200 MHz). Risponde sempre, anche con i core fermi |
| 0x40 + 4k (k 0-15) | registro k della macchina (`h_addr` = 0x8000_0000 + k), parte bassa, con un solo accesso |
| 0x200-0x3FF | **solo nella CL della v4:** i registri dello scambio fra le FPGA, che non passano dal ponte (`docs/rtl-fpga/scambio-pcim/SCAMBIO.md`) |
| altro | legge 0, una scrittura non fa niente |

Gli offset stanno in un solo posto per lingua: `localparam` in `fnx_cl.sv`, `#define` in
`lab/rtl-fpga/fase3/host/fnx_cl_mappa.h`; `test_cl.py` (`prova_mappa`) li confronta fra loro e con questa tabella.

**I due clock della CL della v4** (E3, `docs/rtl-fpga/cl-v4-clock/`). Le porte di AWS e lo scambio fra le FPGA vanno a 250 MHz; il ponte e i core alla frequenza scelta quando si costruisce il circuito. In mezzo ci sono delle code: per l'host non cambia niente, tranne questo.
1. **Prima di usare la macchina** si legge 0x34 finché il bit 0 è 1 (di solito 0,1 ms, al più 0,4; dopo 1 ms il clock non c'è), e si controlla la frequenza.
2. **Dopo ogni DMA** (letture e scritture dalla finestra PCIS) si legge 0x34. Se il bit 1 è 1 il clock dei core si è perso e i risultati si buttano: le letture della finestra PCIS danno tutti 1, le scritture non arrivano, e il DMA dice lo stesso che è andato tutto bene, perché la shell non passa l'errore all'host. I registri del ponte leggono `0xBAADC1DF`; 0x34 e i registri dello scambio rispondono come sempre. Come si riparte: `lab/rtl-fpga/cl-v4-clock/README.md`.
3. **Eccezione, che 0x34 non fa vedere:** se il clock si ferma ma il suo generatore dice ancora di essere agganciato, il bit 0 resta 1 e le letture non rispondono. L'host deve quindi avere un tempo massimo su ogni lettura; la shell di AWS chiude da sola quelle rimaste aperte troppo a lungo.

La CL della v4 è `lab/rtl-fpga/core-v4-shell/rtl/` (ponte `fnx4_cl.sv`). Nella sua macchina la zona 6 di `h_addr` legge 0: era dell'anello di prova, che non c'è più. I nomi di 0x30, di 0x34 e del bit 4 non sono ancora
in `fnx_cl_mappa.h`: li aggiunge il lavoro sul programma host.

## 3. La finestra PCIS (BAR4 e XDMA, AXI4 a 512 bit)

- Indirizzo del bus `[34:3]` = `h_addr`: una parola da 64 bit della porta è una corsia da 8 byte di una battuta
  (32 GiB dei 128 di BAR4). L'host fa `byte = h_addr × 8`.
- Una transazione alla volta (indirizzo, poi tutti i dati); se arrivano insieme, prima la scrittura.
- Scritture: per ogni battuta, le corsie con `wstrb` 0xFF si scrivono, quelle a 0x00 si saltano, quelle parziali si
  scartano e accendono il bit 0. Ogni corsia scritta conta 1 in 0x0C.
- Letture: le corsie che la battuta copre, una parola per ciclo.
- Sopra i 32 GiB: niente scrittura, lettura 0, bit 1. Burst non INCR o `AxSIZE` ≠ 6: niente scritture, letture 0,
  bit 3.
- Arbitro della porta: l'OCL prima del PCIS, una richiesta per ciclo, la risposta torna a chi l'ha chiesta.
- Velocità (MISURATO in Verilator con la finta, chiamate da 4 e 8 KB, `lab/rtl-fpga/fase3/banco/misura_4k.py`): in scrittura circa
  8,2 cicli per battuta (4 KB in 527 cicli, 2,1 µs a 250 MHz), in lettura circa 10,1 (4 KB in 648 cicli, 2,6 µs:
  le 8 corsie, poi un ciclo per passare alla risposta e uno per darla). La transazione più lunga dal suo invio,
  dentro una chiamata da 8 KB: 1.314 cicli (5,3 µs), sotto i 2.000.

## 4. Regole per l'host

Le regole 1-5 sono quelle della porta (`CL-bozza.md`, provate in P3-P7); le 6-11 sono della shell (P9).

1. Un comando su un core (bit 31 = 0) vale solo a motore fermo (stato 0). A motore non fermo (preparazione o corsa)
   una scrittura non fa niente e una lettura dà un valore senza senso; tutte e due accendono il bit 0 degli errori
   della macchina. Lo stesso per una scrittura nei registri della macchina (anche `avvio`). Una lettura dei registri
   della macchina vale sempre (serve ad aspettare la fine del Vcycle).
2. Fra due Vcycle l'host fa, nell'ordine: legge per nome i registri RTL, le memorie RTL e le uscite (ISA §6: a fine
   Vcycle, dai posti padroni, prima dello scambio); legge i buffer degli XSEND e consegna le caselle (ISA §5, C = 0);
   scrive gli ingressi (ISA §6, C = 0); scrive 1 in `avvio`.
3. Caricamento: programma, lunghezza, tabella, valori iniziali di tutti i registri (C = 0), memoria a 0
   (poi le immagini, sotto), VCPL. Il
   core non azzera niente da solo, tranne il numero degli XSEND, che riparte da 0 a ogni Vcycle.
   Se il programma ha immagini (`ISA.md` §8.1) l'host scrive poi le loro parole nella memoria, che nel resto vale 0.
4. Fotografia: l'host legge tutti i registri {C, V} e la memoria di ogni core a motore fermo; il ripristino li scrive
   con la stessa porta. La corsa dopo un ripristino è uguale a quella dopo la fotografia.
5. Un core costruito senza memoria locale (O8) legge 0 e non scrive: un programma con `LLD`/`LST` su quel core non si
   carica (lo rifiuta il caricatore).
6. **Ogni chiamata XDMA al più 8 KB** (`fnxh_scrivi_blocco` e `fnxh_leggi_blocco` la spezzano): con 8-10 cicli
   per battuta (§3) una chiamata più grande porta le ultime transazioni oltre gli 8 µs dal loro invio (la shell finta segna
   tutte le transazioni di una chiamata come inviate subito: 16 KB la fanno sbagliare, 8 KB no, `prova_tempi`).
7. **Un DMA per spazio e per core**: fra due spazi ci sono buchi dove gli indirizzi si ripetono, un DMA che li
   attraversa scrive nel posto sbagliato (dopo il registro 2.047 si riscrive il registro 0, `prova_finestra`).
8. L'host aspetta la fine di ogni DMA prima del passo dopo, e non usa BAR4 mentre va un DMA (tutti e due passano dalla
   stessa finestra e la CL fa una transazione alla volta: insieme allungano i tempi verso gli 8 µs).
9. Dopo scritture con BAR4 (postate: l'host non vede la risposta) l'host aspetta che 0x0C salga del numero delle
   parole scritte, **con un tempo massimo**, e guarda 0x08: una corsia scartata non si conta e senza tempo massimo
   l'attesa non finirebbe. Poi guarda gli errori della macchina: 0x0C conta le corsie che la CL passa alla porta,
   anche quelle che la macchina butta a motore non fermo (regola 1) (`fnxh_scrivi_bar4`: ECL, ETEMPO, EMACCHINA).
10. `avvio` via PCIS solo **nell'ultima corsia** di una transazione: le corsie dopo, nella stessa transazione,
    trovano il motore non fermo e valgono la regola 1. `avvio` dall'OCL con una scrittura PCIS accettata e non finita,
    o il cui indirizzo la CL prende nello stesso ciclo, non parte e accende il bit 2: l'host aspetta la fine dei DMA
    (regola 8) prima di `avvio`. Una scrittura PCIS che arriva dopo un `avvio` partito trova il motore non fermo
    (regola 1).
11. Dopo ogni Vcycle l'host guarda che lo stato sia 0 e che "Vcycle fatti" sia salito di 1 (un `avvio` rifiutato si
    vede così), poi gli errori della macchina e della CL (`fnxh_vcycle`). Legge lo stato prima di "Vcycle fatti":
    al contrario un Vcycle che finisce fra le due letture sembra rifiutato (errore trovato da `prova_in_corsa`).

## 5. Il top per la shell

`fnx_cl_f2.sv` si fa con `lab/rtl-fpga/fase3/f2/fai_top.py` da `CL_TEMPLATE.sv` di aws/aws-fpga, commit `c0671419`
(sha256 dei file presi in `prendi_aws_cl.sh`), senza cambiare il file di AWS: OCL e PCIS vanno a `fnx_cl`, tutto il
resto (PCIM, SDA, DDR, interrupt, JTAG, HBM) resta come nel template. Il reset della CL è `rst_main_n` passato per 2
flop. `lint_f2.sh` lo rifà, controlla che sia uguale a quello del repo e lo passa a `verilator --lint-only`.

## 6. Limiti noti e piani B

- La CL è il collo per i trasferimenti lunghi: circa 1,9 GB/s in scrittura e 1,6 GB/s in lettura (STIMATO dai cicli
  per battuta misurati in Verilator, §3, a 250 MHz) contro i 7,45 GB/s
  di XDMA a 1 MiB (STIMATO da 140,7 µs MISURATI nella 3a, `fase3a/RISULTATI.md` M7). Il caricamento si fa una volta
  per prova: va bene.
- Leggere i buffer degli XSEND di 64 core costa circa 2,1 ms per Vcycle con al più 1.024 voci per core (STIMATO: il
  conto di P9 §3.1, con 2,6 µs di CL per 4 KB in lettura invece di 2,06). Piano B: una seconda finestra di raccolta nella CL che dà in fila numero e voci di tutti i core, senza
  toccare il core; piano C: lo scambio avviato dalla FPGA (PCIM, voce N3 della 3a).
