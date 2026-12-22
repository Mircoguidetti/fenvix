# Revisore esterno, P9 (piano della CL per la shell F2), giro 3 (22/12/2026)

File rivisto: `docs/rtl-fpga/fase3/P9-shell-F2-piano.md` al commit `f36bb2ea` (ramo `claude/agenti`; il piano è
cambiato l'ultima volta in `950b5fef`, il merge `f36bb2ea` tocca solo `isa-v4/`). Domanda: i rilievi del giro 2 sono
chiusi? Il piano funziona sulla shell vera come la descrivono le fonti? Fatti e numeri sono veri? Le prove previste
dimostrano quello che il piano dice? Ho ricevuto solo i file e la domanda. Lavoro mio in `/tmp/rev-est-p9-piano3/`
(`conti.py`, `lint/`).

## Cosa ha verificato / cosa NON ha verificato

- **Verificato, leggendo le fonti** (aws-fpga, `git log -1` = `c0671419010779e0ebcc136987ba2c8fd167b063`): spec
  `AWS_Shell_Interface_Specification.md` r. 124, 128, 167, 177, 199, 205, 210, 212-227, 232-243, 299-302, 318,
  339-356; `How_To_Detect_Shell_Timeout.md` r. 1-18; `AWS_Shell_ERRATA.md` r. 1-28; `cl_ports.vh` r. 174-250.
  Nel repo: il diff `cb49956b..950b5fef` del piano; i due rapporti del giro 2; `fnx_macchina.sv` (tutto);
  `fnx_core.sv` r. 31, 63-65, 95, 260-321; `CL-bozza.md` (tutto); `fase3a/misura/piattaforma.h` e
  `piattaforma_vera.c` r. 1-100; `fase3a/banco/piattaforma_finta.cpp` (righe con `cfg_*`, `memcpy`, `pf_dma`);
  `fase3a/RISULTATI.md` r. 45-56 (M1-M8); `PIANO-v4.md` r. 139, 372, 737; `banco.cpp` (posizione di `corri_rtl`,
  `confronta_traccia`, `confronta_stato`).
- **Verificato, con comandi eseguiti:**
  - lint del template con i 5 file presi con `git show HEAD:...` dal commit fissato:
    `verilator --lint-only -I. --top-module CL_TEMPLATE CL_TEMPLATE.sv sh_ddr.stub.sv` (Verilator 5.054) → **rc 0**;
    sha256 uguali a quelli del giro 2 (`CL_TEMPLATE.sv` 5c92c178…2556, `CL_TEMPLATE_defines.vh` c9cafbad…f237,
    `cl_id_defines.vh` b7f88a8a…e6e1, `cl_ports.vh` d400554f…c025, `sh_ddr.stub.sv` 2d3e9db8…fcfd6);
  - `python3 -I /tmp/rev-est-p9-piano3/conti.py`: tempo di ogni transazione dall'invio (simulazione a eventi con al
    più 32 in volo e formula chiusa, che danno gli stessi numeri), anche con burst più corti di 4 KB; costo degli
    XSEND per Vcycle (per chiamata e con costi fissi + banda); caricamento (1.473 chiamate, 44,7 ms, in due modi).
- **NON verificato (non si può qui):** come si comporta la shell vera (quale tempo massimo vale per XDMA; quando
  torna `pwrite`; in che burst il driver spezza una chiamata; l'ordine fra scrittura e lettura sull'OCL). Nessuna
  simulazione con il kit AWS, nessuna sintesi, nessuna FPGA. Il codice di P9 non esiste ancora: nessuna prova del
  piano è stata eseguita.

## Esito

**PULITO.** Rilievi provati: **CRITICO 0, ALTO 0, MEDIO 1, BASSO 3.** Il medio e i bassi vanno corretti o scritti con
il motivo, e la correzione ripassa da un revisore nuovo.

| # | Voto | Rilievo in una riga |
| --- | --- | --- |
| M1 | MEDIO | La correzione di G1/M1 del giro 2 è fatta in §3.1 ma non in §3.4: la sezione che descrive la finta dice ancora "entro 8 µs da quando la finta alza AxVALID", con "valid tardi" a caso; le due sezioni si contraddicono proprio sul controllo da correggere. |
| B1 | BASSO | Costo degli XSEND per Vcycle sottostimato: manca il tempo della CL di ogni chiamata (che il conto del caricamento invece mette): 2,0 ms (non circa 1,8) con 1.024 voci, 7,8 ms (non circa 6,8) con 4.096. |
| B2 | BASSO | Le due prove dei tempi ("16 KB segnalata", guasto "ponte a una parola ogni 2 cicli") scattano solo se la finta usa burst lunghi; §3.4 permette burst "fino a 64 battute" e con burst da 64 B, per il limite di 32 in volo, non scattano (352 e 608 cicli). |
| B3 | BASSO | §3.4 descrive BAR4 nella finta solo come "scritture da 64 byte", ma §4 prova "letture BAR4" e l'host le fa con `pf_bar4_leggi32` (aperto 3 del giro 2, non chiuso). |

## Rilievi, con la prova

### M1 (MEDIO): §3.4 contraddice §3.1 sul controllo degli 8 µs

**Testo del piano.**
- §3.1 r. 91-95 (nuovo): "La shell finta fa come la shell nel caso peggiore: a ogni chiamata `pf_dma` segna come
  **inviate subito** tutte le sue transazioni (fino a 32 in volo, ...), le passa alla CL una dopo l'altra, e controlla
  che ognuna finisca entro 8 µs (2.000 cicli) dal suo invio."
- §3.4 r. 131-134 (non cambiato dal giro 2): "Tempi a caso (valid tardi, `bready`/`rready` bassi per alcuni cicli)
  ... ogni transazione finita entro 8 µs (2.000 cicli) **da quando la finta alza AxVALID**, per BAR4 e per XDMA."

**Prova.** È la frase che il rilievo M1 del giro 2 (rapporto esterno, "Cosa dice il piano", r. 119-121 di allora) e
G1 (rapporto gstack, r. 120-121 di allora) indicavano come l'errore; `git diff cb49956b 950b5fef` sul piano non tocca
r. 131-134. Con il controllo di §3.4 (dall'AxVALID della finta, una transazione alla volta), `conti.py`: una chiamata
da 16 KB misura al più circa 1.030 cicli per transazione (passa), dall'invio 2.060 cicli = 8,24 µs (sfora); un ponte
a una parola ogni 2 cicli con 8 KB: 1.027 contro 2.054 cicli. §3.4 è la sezione da cui si scrive
`piattaforma_cl.cpp`.

**Perché MEDIO e non ALTO.** Le prove nuove di §4 ("una da 16 KB no (la finta la segnala)", guasto "ponte a una
parola ogni 2 cicli") cadrebbero con il controllo di §3.4, quindi l'errore non resta nascosto: costa un rifacimento,
non un risultato falso.

**Come si sistema.** In §3.4 la stessa frase di §3.1: "dal suo invio (inizio della chiamata, al più 32 in volo)";
il "valid tardi" a caso vale sul segnale verso la CL, il tempo conta dall'invio. Per BAR4: invio = quando
`pf_bar4_scrivi` mette la scrittura in coda.

### B1 (BASSO): costo degli XSEND per Vcycle senza il tempo della CL

Piano r. 105-107: "una lettura OCL del numero (0,97 µs, 3a M6) e una chiamata XDMA ogni 1.024 voci (almeno 26,4 µs):
con 64 core e al più 1.024 voci per core circa 1,8 ms per Vcycle (STIMATO), con 4.096 voci circa 6,8 ms".

Prova (`conti.py`, due modi, stessi numeri):

```
xsend n=1024: 1 chiamate, per core 31.19 us, 64 core 2.00 ms; senza CL e con 26.4: 1.75 ms
xsend n=4096: 4 chiamate, per core 121.85 us, 64 core 7.80 ms; senza CL e con 26.4: 6.82 ms
```

Il piano conta solo i costi fissi (64 × (0,97 + 26,4) = 1,75 ms; 64 × 4 × 26,4 = 6,76 ms). Ma ogni chiamata da 8 KB
passa anche dal ponte a 2 GB/s, circa 4,1 µs, come il piano stesso mette nel conto del caricamento (r. 99: "26,4 µs
fissi ciascuna, ... più circa 4,1 µs di CL"). In più: le letture sono c2h, 26,1 µs (`RISULTATI.md` r. 56), non 26,4;
e la "lettura OCL del numero" è indiretta (0x10, 0x1C, poi 0x20: due scritture e una lettura), mentre 0,97 µs è il
tempo di una sola lettura (M6). Scarto 10-14 %; la conclusione (per Verilator non conta, il piano B è la finestra di
raccolta) non cambia. Come si sistema: "da circa 1,8 a 2,0 ms con al più 1.024 voci, circa 7,8 ms con 4.096", con il
tempo della CL nel conto.

### B2 (BASSO): le prove dei tempi dipendono dalla lunghezza dei burst della finta

Piano §3.4 r. 130-131: "XDMA come burst INCR da 512 bit, che non passano i 4 KB, fino a 64 battute"; §3.1 r. 92:
"fino a 32 in volo, le altre appena se ne chiude una"; §4: "una da 16 KB no (la finta la segnala)"; guasto "ponte a
una parola ogni 2 cicli ... tutti presi".

Prova (`conti.py`, simulazione e formula `min(nb, 32) × (8·battute + 3)` uguali):

```
16 KB in burst da 64 B,  8 cicli/battuta: peggiore 352 cicli  -> NON segnala
16 KB in burst da 512 B, 8 cicli/battuta: peggiore 2144 cicli -> segnala
8 KB in burst da 64 B, 16 cicli/battuta:  peggiore 608 cicli  -> NON segnala
8 KB in burst da 256 B, 16 cicli/battuta: peggiore 2144 cicli -> segnala
```

Con burst corti, la 33a transazione parte solo quando se ne chiude una, quindi il suo tempo dall'invio è breve: il
controllo non scatta. Lo stesso vale per la shell vera (la regola degli 8 KB è giusta per il caso peggiore, burst da
4 KB), ma le due prove del piano sono vere solo se la finta in quelle prove usa burst da 64 battute. Come si sistema:
scrivere che la prova dei 16 KB e il guasto del ponte lento usano burst da 4 KB (il caso peggiore); i burst a caso
restano nelle prove a caso.

### B3 (BASSO): BAR4 in lettura manca nella descrizione della finta

Piano §3.4 r. 131: "BAR4 come scritture da 64 byte". §4 prove dirette (fine riga): "letture BAR4"; §3.3 r. 120-121:
`fnxh_leggi_blocco` ha "BAR4 come seconda strada"; `fase3a/misura/piattaforma.h` r. 26: `pf_bar4_leggi32`
(4 byte, `fpga_pci_peek` su BAR4, `piattaforma_vera.c` r. 59-63). La finta deve quindi fare anche letture BAR4 da 4 B
(sul PCIS: `arlen` 0, `arsize` 6, ERRATA r. 16), ma §3.4 non lo dice. Era l'aperto 3 del giro 2. Come si sistema:
"BAR4 come scritture da 64 byte e letture da 4 byte (`arsize` 6)".

## Rilievi del giro 2: chiusi o no

| Rilievo | Stato | Prova |
| --- | --- | --- |
| gstack G1 = esterno M1 (8 µs dall'invio) | **chiuso in §2, §3.1 e §4; non in §3.4** → M1 sopra | §2 r. 46-47 e §3.1 r. 91-95 contano dall'invio; prove nuove (16 KB segnalata, guasto ponte lento, guasto "host che non spezza"); `fnxh_*_blocco` spezzano a 8 KB (r. 89-90). `conti.py`: 8 KB → 1.030 cicli, 16 KB → 2.060, ponte lento 8 KB → 2.054: la finta come in §3.1 li separa |
| gstack G2 = esterno B2 (`fnxh_xsend`) | **chiuso nel disegno** (numero via OCL indiretto, solo le n voci, 1.024 voci per chiamata, r. 124-125); numeri un po' bassi → B1 sopra | `CL-bozza.md` r. 53-54; 1.024 × 8 B = 8 KB |
| gstack G3 = esterno B3 (prove di R3 e R8) | **chiuso** | §4: "corsia BAR4 scartata durante l'attesa del contatore: l'host torna errore per tempo massimo", "`avvio` rifiutato: `fnxh_vcycle` torna errore"; guasti in `fnx_host.c` ("solo lo stato", "attesa senza tempo massimo", "chiamate non spezzate") |
| gstack G4 (S2, T7) | **chiuso** | §3.1 r. 72-73: offset in `localparam` e `#define`, prova che li confronta fra loro e con `CL.md`. §3.5 r. 141-143: S2 fatta in un altro modo (copia + prova che il testo delle due funzioni è uguale), con il motivo scritto (non toccare `banco.cpp` provato): dà la stessa garanzia |
| gstack G5 (fonti e intestazione) | **chiuso** | r. 14-19: `How_To` ed ERRATA in cima; NON verificati: tempo XDMA, `pwrite` dopo l'ultima B, spezzare in burst; r. 98: 7,45 GB/s "STIMATO, calcolato da" 140,7 µs (1.048.576 / 140,7e-6 = 7,45e9); §8 r. 192: gli 8 µs da `How_To` r. 3, ERRATA r. 15 senza numero |
| gstack G6 (bit 2 e la coda) | **chiuso** | §7: "il bit 2 vede solo quelle già accettate, spec r. 237"; rimedio: aspettare la fine del DMA, contatore 0x0C, "Vcycle fatti" + 1 |
| esterno B1 (1.473 chiamate) | **chiuso** | r. 100-102; `conti.py`: 1.408 + 65 = 1.473, 11,53 MB, 44,7 ms in due modi |
| aperto 3 (BAR4 in lettura nella finta) | prova aggiunta in §4, descrizione in §3.4 no → B3 | — |
| aperto 5 (riga doppia in §4) | **chiuso** | "`avvio` dall'OCL (0x44 e indiretto) con una scrittura PCIS a metà" compare una volta |
| aperti 1, 2, 4 (ordine OCL, ritorno di `pwrite`, `ocl_cl_wstrb`) | aperti (sotto) | — |

## Confermati (veri, controllati sulla fonte o con un comando)

- Fatti della shell in §2: 250 MHz e interfacce sincrone (r. 199); `rst_main_n` attivo basso sincrono (r. 210); BAR0
  64 MiB per l'OCL (r. 124), accessi oltre 32 bit spezzati (r. 355-356); PCIS 512 bit, BAR4 128 GiB, XDMA sullo stesso
  bus e spazio (r. 128, 167, 214-217); solo INCR (r. 177); ID 0x20 e 0x00-0x03 (r. 222-227); 5 s / 8 µs (r. 234-235)
  contro `How_To` r. 3 (8 µs per DMA_PCIS) ed ERRATA r. 15 (senza numero); "issued" dal blocco dei timeout prima della
  coda da 16, 32 in volo per tipo (r. 237); ricaricare dopo un timeout (r. 243); solo `AxSIZE` = 6 (ERRATA r. 16);
  `wstrb` 0x1fe (r. 350); errori AXI non portati all'host (r. 318); clock più lento "in a future release" (r. 205).
- Porte di `cl_ports.vh`: PCIS con `awsize`/`arsize`, `awburst`, ID a 16 bit, dati 512 bit, `wstrb` 64 bit
  (r. 174-219); OCL a 32 bit con `ocl_cl_wstrb` (r. 228-248).
- Core: porta pipelinata (richiesta al ciclo q, risposta a q+1, nessun segnale di occupato: `fnx_macchina.sv`
  r. 9, 131-132), quindi una parola per ciclo è possibile; registri 0x40 + 4k (r. 14-16, 136-141); `avvio` e regola 1
  (r. 56-58, 86-87); "Vcycle fatti" sale quando lo stato torna fermo (r. 75, 80); core in `h_addr[30:20]` → 8 MiB
  fra due core; buffer XSEND `XD` = 4.096 (`fnx_core.sv` r. 31), voci a 4.096 + i (r. 321).
- Conti: burst 4 KB 515 cicli = 2,06 µs; 2 burst 4,12 µs; 32 in coda 65,9 µs; 16 KB 8,24 µs; ponte lento 8 KB
  8,22 µs; 1.473 chiamate e 44,7 ms; 11,53 MB; 12,5 ms con chiamate grandi (giro 2, confermato).
- Host della 3a: `pf_dma` fa `pwrite`/`pread` in un ciclo fino a `n` byte, senza spezzare (`piattaforma_vera.c`
  r. 72-84); maniglie globali e un `SLOT` (r. 19-35); la finta della 3a guida `cfg_*` e fa `memcpy`
  (`piattaforma_finta.cpp` r. 125-129, 159, 175).
- Lint del template con i 5 file: rc 0. Righe di `PIANO-v4.md` 139, 372, 737 giuste. Voti del §8 (giro 1 0/0/5/5 e
  0/1/1/5; giro 2 0/1/2/3 e 0/0/1/3) uguali ai rapporti. Stima 0,75 + 0,25 + 0,75 + 1 + 0,25 + 0,5 = 3,5 g.

## Aperti (non provati, da tenere)

1. **Ordine scrittura → lettura sull'OCL** per la lettura indiretta (0x1C = 0, poi 0x20). Ora conta di più, perché
   `fnxh_xsend` legge il numero così a ogni Vcycle. Se la shell mandasse l'AR prima della risposta B, l'host
   leggerebbe il dato vecchio senza saperlo. Non provato che succeda (la spec non lo dice). Rimedio gratis: un numero
   di sequenza riletto con il dato.
2. **Quando torna `pwrite`/`pread` del driver XDMA** rispetto all'ultima risposta: scritto NON verificato in cima;
   l'argomento di margine (26 µs fissi per chiamata contro circa 4,1 µs di CL) regge.
3. **`ocl_cl_wstrb` parziale** (`cl_ports.vh` r. 234): il piano non dice cosa fa la CL; l'host usa solo accessi
   allineati da 32 bit.
4. **Come il driver spezza una chiamata in burst**: decide se il caso dei burst da 4 KB è quello vero; vedi B2 per le
   prove.
