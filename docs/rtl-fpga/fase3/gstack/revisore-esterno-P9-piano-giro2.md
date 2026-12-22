# Revisore esterno, P9 (piano della CL per la shell F2), giro 2 (22/12/2026)

File rivisto: `docs/rtl-fpga/fase3/P9-shell-F2-piano.md` al commit `cb49956b` (ramo `claude/agenti`). Domanda: i
rilievi del giro 1 sono chiusi? Il piano funziona sulla shell vera come la descrivono le fonti? Fatti e numeri sono
veri? Le prove previste dimostrano quello che il piano dice? Ho ricevuto solo i file e la domanda. Lavoro mio in
`/tmp/rev-est-p9-piano2/` (`conti.py`, `lint/`).

## Cosa ha verificato / cosa NON ha verificato

- **Verificato, leggendo le fonti** (aws-fpga, `git log -1` = `c0671419010779e0ebcc136987ba2c8fd167b063`): ogni riga
  della spec citata dal piano (r. 124, 128, 167, 177, 199, 205, 210, 212-227, 232-243, 318, 339-350, 355);
  `How_To_Detect_Shell_Timeout.md` r. 1-18; `AWS_Shell_ERRATA.md` r. 5-16; le porte PCIS e OCL di `cl_ports.vh`
  (r. 49-53, 174-250); gli `include` di `CL_TEMPLATE.sv` (r. 29-33).
- **Verificato, con comandi eseguiti:**
  - lint del template: `verilator --lint-only --top-module CL_TEMPLATE -I. CL_TEMPLATE.sv sh_ddr.stub.sv`
    (Verilator 5.054, stub preso con `git show HEAD:hdk/common/shell_stable/design/sh_ddr/sh_ddr.stub.sv`) → **rc 0**.
    sha256 dei 5 file in `/tmp/rev-est-p9-piano2/lint/` (per lo script `prendi_aws_cl.sh` che il piano prevede):
    `CL_TEMPLATE.sv` 5c92c178…2556, `CL_TEMPLATE_defines.vh` c9cafbad…f237, `cl_id_defines.vh` b7f88a8a…e6e1,
    `cl_ports.vh` d400554f…c025, `sh_ddr.stub.sv` 2d3e9db8…fcfd6;
  - tutti i conti del piano (tempi dei burst, caricamento, XSEND) in `/tmp/rev-est-p9-piano2/conti.py`, ciascuno in
    due modi;
  - il codice: `fnx_macchina.sv` (registri 0-5 della macchina, `avvio`, regola 1, letture senza effetti),
    `fnx_core.sv` (spazi, `PB`, `XD` = 4.096, letture senza effetti), `piattaforma.h` r. 19-35,
    `piattaforma_vera.c` r. 20-84, `fase3a/RISULTATI.md` r. 55-56 (M6, M7), `PIANO-v4.md` r. 139, 372, 737,
    `CL-bozza.md` (tabella e regole 1-5), i due rapporti del giro 1.
- **NON verificato (non si può qui):** come si comporta la shell vera (quale tempo massimo vale per l'XDMA, quando il
  driver XDMA fa tornare `pwrite`, l'ordine fra scrittura e lettura sull'OCL). Nessuna simulazione con il kit AWS,
  nessuna sintesi, nessuna FPGA, nessun codice della CL (il piano non ne ha ancora).

## Esito

**PULITO.** Rilievi provati: **CRITICO 0, ALTO 0, MEDIO 1, BASSO 3.** I medi e i bassi vanno corretti o scritti con il
motivo, e la correzione ripassa da un revisore nuovo.

| # | Voto | Rilievo in una riga |
| --- | --- | --- |
| M1 | MEDIO | Il controllo degli 8 µs nella shell finta, l'unica prova gratis della correzione di A1, non è definito come la shell vera conta il tempo e nessun guasto mostra che scatta: un ponte a una parola ogni 2 cicli sfora sulla shell vera (8,2 µs) e può passare nella finta (4,1 µs). |
| B1 | BASSO | Caricamento: "1.408 chiamate, circa 43 ms" non conta tabella con lunghezza (64 chiamate) e VCPL (1): sono 1.473 chiamate, circa 44,7 ms. |
| B2 | BASSO | `fnxh_xsend` legge "numero e voci con un DMA": dal posto 33 al 4.096 + n sono almeno 32,5 KB, cioè almeno 4 chiamate da 8 KB per core (6,8 ms con 64 core), non "una chiamata per core, circa 1,7 ms" come dice il limite per Vcycle. |
| B3 | BASSO | La correzione di R8 (attesa del contatore 0x0C con tempo massimo) non ha la sua prova nella tabella del §4: manca il caso "corsia scartata durante l'attesa → la funzione torna errore". |

## Rilievi, con la prova

### M1 (MEDIO): il controllo degli 8 µs non dimostra la correzione di A1

**Cosa dice il piano.** §2 r. 42: "Il tempo parte quando la shell alza AxVALID, prima di una coda da 16". §3.4
r. 119-121: "Tempi a caso (valid tardi, ...)", "ogni transazione finita entro 8 µs (2.000 cicli) da quando la finta
alza AxVALID, per BAR4 e per XDMA". §4 r. 135: "tempo di ogni transazione sotto 8 µs con chiamate XDMA da 8 KB".
§4 r. 136, guasti: "corsie, contatore, arbitro, ID, `rlast`, errori, finestra, `avvio` bloccato" (nessun guasto sui
tempi).

**Cosa dice la fonte.** Spec r. 237: "A transaction is considered "issued" when the AxVALID is asserted for the
transaction by the Timeout Detection block. AxREADY does not have to be asserted [...] there is a 16 deep clock
crossing FIFO between the Timeout Detection block and the CL logic." Il tempo parte quando la transazione entra nella
coda della shell, non quando la CL vede il suo AxVALID. La finta del piano guida direttamente le porte della CL e non
dice né di avere una coda né di emettere le transazioni di una chiamata tutte insieme; anzi, con "valid tardi" a caso
il suo AxVALID può alzarsi dopo l'emissione vera.

**Controesempio con i numeri** (`conti.py`, ultima riga). Un ponte che fa una parola ogni 2 cicli invece di una (lo
sbaglio facile: la porta risponde al ciclo dopo, `fnx_macchina.sv` r. 9 e 131-146, e un ponte non in pipeline fa
richiesta-risposta-richiesta): 16 cicli per battuta, un burst da 4 KB = 64 × 16 + 3 = 1.027 cicli.
- Shell vera, chiamata da 8 KB: l'XDMA emette i due burst insieme; il secondo finisce a 2 × 1.027 = 2.054 cicli =
  **8,22 µs** dall'emissione, sopra gli 8 µs (2.000 cicli) del caso peggiore che il piano stesso sceglie (§2 r. 41-42).
- Finta, se alza l'AWVALID del secondo burst solo dopo la fine del primo (il testo lo permette): misura 1.027 cicli =
  **4,11 µs** → passa.

Senza un guasto sui tempi, non c'è nessuna prova che il controllo prenda questo caso. È la stessa cosa che il giro 1
chiedeva (rapporto esterno, A1, "Cosa serve nel piano": "il tempo di ogni transazione misurato dall'invio, non
dall'AxVALID visto dalla CL"; rapporto gstack, punti aperti: "da scrivere: dal primo AxVALID della finta"): il testo
nuovo non lo dice.

**Perché MEDIO e non ALTO.** Il conto del piano (2 burst, circa 4,1 µs, margine 2×) è giusto per il ponte come è
descritto (una parola per ciclo), e lo confermo (`conti.py`: 4,12 µs). L'errore è nella prova, non nel disegno.

**Come si sistema (gratis).** Nella finta, per l'XDMA: un tempo di emissione per ogni transazione di una chiamata,
preso all'inizio della chiamata (tutte emesse insieme, come una coda), e il controllo degli 8 µs da lì; il "valid
tardi" a caso solo sull'emissione, non dopo. Un guasto in `test_guasti_cl.py`: "ponte a una parola ogni 2 cicli" (in
scrittura e in lettura), che deve far scattare il controllo con chiamate da 8 KB (2.054 cicli > 2.000).

### B1 (BASSO): il conto delle chiamate del caricamento salta tabella e VCPL

Piano §3.1 r. 88-90: "(programma 4.096 + registri 2.048 + memoria 16.384 parole per core, 11,5 MB, 1.408 chiamate) dura
circa 43 ms". 1.408 = 64 × (4 + 2 + 16): solo programma, registri, memoria. Ma `fnxh_carica` (§3.3 r. 108) carica anche
"lunghezza, tabella" (spazio 3, posti 0-32, un pezzo contiguo: una chiamata per core) e VCPL (una chiamata).
`conti.py`: 1.408 + 64 + 1 = **1.473 chiamate**; modo 1 (1.408 × (26,4 + 4,12) µs + 65 × 26,5 µs) = **44,7 ms**;
modo 2 (1.473 × 26,4 µs + byte / 2 GB/s) = **44,7 ms**. Il piano dice 43 ms: circa 4 % in meno. La conclusione ("si fa
una volta per prova: va bene") non cambia; il numero va corretto.

### B2 (BASSO): leggere numero e voci degli XSEND insieme costa almeno 4 chiamate per core

Piano §3.3 r. 111-112: "`fnxh_xsend` (numero e voci del buffer con un DMA)"; §3.1 r. 92-94: "leggerli costa una
chiamata XDMA per core (almeno 26,4 µs, circa 1,7 ms con 64 core)"; regola §3.1 r. 82 e §5: "ogni chiamata XDMA al
più 8 KB".

Prova: il numero è al posto 33 dello spazio 3, la voce i al posto 4.096 + i (`CL-bozza.md` r. 53-54; `fnx_core.sv`
r. 320-321). Un trasferimento unico dal posto 33 alla voce n−1 è (4.096 + n − 33) × 8 B. `conti.py`:

```
xsend n=0:    32504 B, 4 chiamate da 8 KB, 106 us per core, 6.76 ms per 64 core
xsend n=1024: 40696 B, 5 chiamate da 8 KB, 132 us per core, 8.45 ms per 64 core
xsend n=4096: 65272 B, 8 chiamate da 8 KB, 211 us per core, 13.52 ms per 64 core
solo voci n<=1024: 1 chiamata, 64 core: 1.69 ms
```

Con la regola degli 8 KB introdotta in questo giro, la funzione come è scritta costa almeno 4 volte il limite che il
piano dà (1,7 ms vale solo leggendo le voci, n ≤ 1.024, senza il numero). Non tocca le prove in Verilator. Come si
sistema: il numero con l'OCL indiretto (o come controllo, perché è fisso per programma, rilievo R5 del giro 1), le
voci con chiamate da 8 KB; e nel limite per Vcycle: "una chiamata per core se n ≤ 1.024, altrimenti ⌈8n / 8.192⌉".

### B3 (BASSO): la correzione di R8 non ha la sua prova

Piano §3.3 r. 112-113: "Dopo scritture con BAR4 l'host aspetta il contatore 0x0C con un tempo massimo e guarda il
bit 0 (una corsia scartata non si conta: senza tempo massimo aspetterebbe per sempre, R8)". Il rapporto gstack del
giro 1 (R8, "Come si sistema") chiede anche "una prova con una corsia parziale durante l'attesa". La tabella del §4
r. 135 ha "byte enable parziali, a 0, misti" (il ponte) e "scritture BAR4 e contatore 0x0C" (il caso buono), ma non il
caso che la correzione serve a coprire: BAR4 con una corsia parziale → l'attesa in `fnx_host.c` finisce per il tempo
massimo e torna errore con il bit 0. Lo stesso vale per R3 (`avvio` rifiutato → `fnxh_vcycle` torna errore): la
tabella ha i casi del ponte (`avvio` con una scrittura PCIS a metà, bit 2), ma non dice che si controlla il valore di
ritorno di `fnxh_vcycle`. Come si sistema: due righe nelle prove dirette, sulle funzioni dell'host.

## Rilievi del giro 1: corretti o no

| Rilievo | Stato | Prova |
| --- | --- | --- |
| esterno A1 (ALTO), 8 µs per l'XDMA | **corretto nel disegno** (r. 39-43: fonti in contraddizione scritte, caso peggiore 8 µs; r. 80-84: chiamate da 8 KB, conto giusto; §7 riga 4) | spec r. 234-237, How_To r. 1-3, ERRATA r. 15 riletti; `conti.py`: 2,06 µs per burst, 4,12 µs per chiamata, 65,9 µs per 32 in coda. La prova nella finta resta debole: M1 sopra |
| esterno M1 = gstack R1, CL collo e caricamento | corretto (r. 86-90) | 1 MiB / 140,7 µs = 7,45 GB/s (`RISULTATI.md` r. 56); 12,6 ms con chiamate grandi; il nuovo conto da 43 ms ha lo scarto di B1 |
| esterno B1 = gstack R6, righe | corretto (r. 43 "r. 243", r. 67 "r. 318") | spec r. 243 e r. 318 lette |
| esterno B2, B3 = gstack R7, stub e script | corretto (r. 100-102: `prendi_aws_cl.sh` nuovo, `sh_ddr.stub.sv`) | lint rifatto: rc 0; i 5 file che servono sono quelli elencati (`include` di `CL_TEMPLATE.sv` r. 29-33) |
| esterno B4, spazi non contigui | corretto (r. 69-71: "ogni spazio è contiguo", "un DMA per spazio e per core") | `fnx_core.sv` r. 95, 267 |
| esterno B5, terza strada di `avvio` | corretto (r. 75; prova "`avvio` indiretto con una scrittura PCIS a metà", r. 135) | `fnx_macchina.sv` r. 58 |
| gstack R2, `avvio` via PCIS | corretto (r. 77-79: parte alla sua corsia, le corsie dopo cadono nella regola 1; "ultima corsia" in `CL.md`; prove nell'ultima corsia e a metà) | regola 1 in `CL-bozza.md` r. 63-66 e `fnx_macchina.sv` r. 57: le corsie dopo non scrivono e accendono il bit 0, quindi l'errore si vede |
| gstack R3, `fnxh_vcycle` | corretto (r. 109-111: legge 0x54 prima e aspetta +1 e stato 0) | 0x54 = registro 5 = "Vcycle fatti" (`fnx_macchina.sv` r. 140). Manca la prova sul valore di ritorno: B3 |
| gstack R4, più FPGA | corretto (r. 104-106, scritto NON verificato sulla F2) | `piattaforma.h` r. 19-35, `piattaforma_vera.c` r. 20-21: maniglie globali, un `SLOT` |
| gstack R5, costo per Vcycle | corretto (r. 92-96) | 64 × 26,4 µs = 1,69 ms; ma la funzione del piano legge di più: B2 |
| gstack R8, attesa di 0x0C | corretto nel testo (r. 112-113) | manca la prova: B3 |
| gstack R9, finta della 3a | corretto (r. 116: "due maestri scritti da zero") | — |
| gstack R10, stima | corretto (r. 123-125, §6: 3,5 g) | 0,75 + 0,25 + 0,75 + 1 + 0,25 + 0,5 = 3,5 |

## Confermati (veri, controllati sulla fonte o con un comando)

- `clk_main_a0` 250 MHz, interfacce sincrone (spec r. 199); `rst_main_n` attivo basso e sincrono (r. 210).
- OCL su BAR0, 64 MiB (r. 124); accessi oltre 32 bit spezzati (r. 355). PCIS 512 bit, BAR4 128 GiB, XDMA sullo
  stesso bus e nello stesso spazio di indirizzi (r. 128, 167, 214-217); solo INCR (r. 177; ERRATA r. 12); ID 0x20 e
  0x00-0x03 (r. 222-227); solo `AxSIZE` = 6 (ERRATA r. 16).
- Tempi massimi: 5 s / 8 µs nella spec (r. 234-235), 8 µs per tutto il DMA_PCIS in How_To r. 1-3, ERRATA r. 15 senza
  numero: la contraddizione è scritta giusta e il piano sceglie il caso peggiore. Tempo dall'emissione, coda da 16,
  32 in volo per tipo (r. 237); ricaricare dopo un timeout (r. 243).
- `wstrb` 0x1fe per 8 byte non allineati (r. 339-350); errori AXI non portati all'host (r. 318): risposta sempre OKAY
  e errori in 0x08 hanno senso.
- Registri OCL 0x40 + 4k = registro k della macchina: VCPL 0x40, `avvio` 0x44, stato 0x48, errori 0x4C, ciclo 0x50,
  Vcycle fatti 0x54 (`fnx_macchina.sv` r. 14-16, 58, 136-141). Le letture della porta non hanno effetti
  (`fnx_macchina.sv` r. 131-146, `fnx_core.sv` r. 317-329): leggere tutte e 8 le corsie di una battuta non fa danni.
- Finestra `indirizzo[34:3]` = 32 GiB dentro 128; due core a 2^20 parole = 8 MiB; `avvio` via PCIS all'indirizzo
  0x4_0000_0008 (dentro la finestra).
- Conti (`conti.py`): 2 GB/s; 8 µs = 2.000 cicli; burst 4 KB 2,06 µs; 2 burst 4,12 µs; 32 in coda 65,9 µs;
  11,53 MB; 12,6 ms con chiamate grandi; 64 × 26,4 µs = 1,69 ms; lettura OCL 0,97 µs (M6, `RISULTATI.md` r. 55).
- Host della 3a: OCL con `fpga_pci_poke/peek`, BAR4 con `fpga_pci_write_burst` + `sfence`, XDMA con `pwrite/pread`
  su `/dev/xdma%d_h2c_0` / `c2h_0` aperti senza `O_NONBLOCK`, in un ciclo fino alla fine (`piattaforma_vera.c`
  r. 32-33, 47-84). Anche se il driver facesse tornare `pwrite` prima della risposta B, i 26,4 µs fissi di ogni
  chiamata (M7) sono più di 6 volte i 4,1 µs di una chiamata da 8 KB: fra due chiamate non si forma una coda.
- Lint del top: con `cl_ports.vh`, i due `.vh` del template e `sh_ddr.stub.sv` il template passa (rc 0).
- Righe di `PIANO-v4.md` (139, 372, 737) e voti del giro 1 nella tabella del §8 (0/0/5/5 e 0/1/1/5): giusti.

## Aperti (non provati, da tenere)

1. **Ordine scrittura → lettura sull'OCL** (aperto 1 del giro 1). Per `avvio` lo risolve la correzione di R3
   (Vcycle fatti + 1). Per la lettura indiretta (0x1C = 0, poi 0x20) no: se la shell mandasse l'AR prima della
   risposta B, l'host leggerebbe il dato vecchio. In PCIe una lettura non passa una scrittura postata, ma la spec non
   dice cosa fa il ponte AXI-Lite della shell. Rimedio gratis possibile: un numero di sequenza letto con il dato, o
   la CL che a parità dà la precedenza alla scrittura (come `cl_ocl_slv.sv` dell'esempio AWS, citato al giro 1).
2. **Quando torna `pwrite` dell'XDMA** rispetto alla risposta B: decide se il bit 2 può accendersi nell'uso normale.
   Non verificabile qui.
3. **BAR4 in lettura nella finta.** §3.4 descrive BAR4 solo come "scritture da 64 byte", ma `fnxh_leggi_blocco` ha
   BAR4 come seconda strada e `piattaforma.h` ha `pf_bar4_leggi32`: la finta dovrà farlo anche in lettura (4 B,
   `arsize` 6).
4. **`ocl_cl_wstrb` parziale** (`cl_ports.vh` r. 234): il piano non dice cosa fa la CL; l'host usa solo accessi da
   32 bit allineati.
5. Piccolo: nella tabella del §4 r. 135 "`avvio` con una scrittura PCIS a metà" compare due volte.
