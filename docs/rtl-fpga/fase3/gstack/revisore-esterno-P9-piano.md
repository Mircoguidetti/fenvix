# Revisore esterno, P9 (piano della CL per la shell F2), giro 1 (22/12/2026)

File rivisto: `docs/rtl-fpga/fase3/P9-shell-F2-piano.md`. Domanda: il piano funziona sulla shell vera come la descrive
la spec? I fatti citati sono veri? Le prove previste dimostrano quello che il piano dice? Mancano rischi o prove
importanti? Ho ricevuto solo i file e la domanda. Lavoro mio in `/tmp/rev-est-p9-piano/`.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato, leggendo le fonti** (aws-fpga al commit `c0671419010779e0ebcc136987ba2c8fd167b063`, controllato con
  `git log -1`): ogni riga della spec citata dal piano (r. 124, 128, 167, 177, 199, 205, 210, 212-227, 232-243,
  299-302, 339-350, 355); le porte in `cl_ports.vh`; `CL_TEMPLATE.sv`. Ho letto anche tre documenti dello stesso
  commit che il piano non cita: `How_To_Detect_Shell_Timeout.md`, `AWS_Shell_ERRATA.md`, `Clock_Recipes_User_Guide.md`,
  e il modello della shell `hdk/common/verif/models/sh_bfm/sh_bfm.sv` (preso con `git show`).
- **Verificato, con comandi eseguiti:**
  - lint di `CL_TEMPLATE.sv` con `cl_ports.vh` e lo stub di `sh_ddr` del repo AWS, in Verilator 5.054: passa (rc 0;
    con `-Wall` solo 3 avvisi UNDRIVEN dentro lo stub);
  - i conti di banda e di tempo di caricamento: `/tmp/rev-est-p9-piano/conti.py`;
  - codice dell'host della 3a (`piattaforma.h`, `piattaforma_vera.c`), `prendi_aws.sh`, i numeri M6 e M7 di
    `fase3a/RISULTATI.md`, la decodifica degli indirizzi in `fnx_macchina.sv` e `fnx_core.sv`, e le righe di
    `PIANO-v4.md` citate (r. 139, 372, 737).
- **NON verificato (non si può qui):** come si comporta la shell vera (quale dei due tempi massimi vale per l'XDMA,
  l'ordine fra letture e scritture sull'OCL, cosa fa `cl_sh_dma_wr_full`). Nessuna simulazione con il kit AWS, nessuna
  sintesi, nessuna FPGA. Non ho scritto né provato codice della CL: il piano non ne ha ancora.

## Esito

**NON PULITO.** Rilievi provati: **CRITICO 0, ALTO 1, MEDIO 1, BASSO 5.**

| # | Voto | Rilievo in una riga |
| --- | --- | --- |
| A1 | ALTO | Il piano dà per certo "5 s per l'XDMA", ma un altro documento AWS dello stesso commit dice 8 µs per tutto il DMA_PCIS; con la CL del piano (8 cicli per battuta, una transazione alla volta) bastano 4 burst XDMA da 4 KB in coda per superare 8 µs. Nessun rischio, nessuna prova lo copre. |
| M1 | MEDIO | "XDMA dà 1,99 GB/s a 64 KB: la CL non è il collo" è falso: M7 a 1 MiB dà 7,45 GB/s. La CL (2 GB/s) è il collo, e il caricamento stimato "circa 6 ms" è circa la metà del conto con i numeri di M7 (12,6 ms). |
| B1 | BASSO | "La shell non porta gli errori AXI all'host, r. 299-302": quelle righe parlano dei timeout di PCIM; la frase giusta è a r. 318. |
| B2 | BASSO | "`sh_ddr` non è nel repo pubblico in chiaro: da controllare": c'è `sh_ddr.stub.sv` in chiaro, e con lui il template passa il lint. Non serve un modulo vuoto scritto a mano. |
| B3 | BASSO | Il lint "con i file di AWS presi da `prendi_aws.sh`": lo script non prende `cl_ports.vh`, né lo stub, né gli include del template. |
| B4 | BASSO | 3.1 dice che programma, registri e memoria di un core "sono contigui e un solo DMA li carica"; non è vero (fra uno spazio e l'altro ci sono buchi, e nei buchi gli indirizzi si ripetono), e 3.3 dice "un DMA per spazio". |
| B5 | BASSO | Il blocco di `avvio` con una scrittura PCIS a metà (bit 2) copre "OCL 0x44 o PCIS", non la terza strada che il piano stesso apre: il comando indiretto 0x10/0x1C con `h_addr` = 0x8000_0001. |

## Rilievi, con la prova

### A1 (ALTO): il tempo massimo dell'XDMA non è sicuro, e la CL del piano sta dalla parte sbagliata di 4 volte

**Cosa dice il piano.** r. 39: "Tempo massimo per transazione: 8 µs per BAR4, 5 s per XDMA". r. 116: la regola per
l'host vale "per i 8 µs" solo per BAR4. r. 92-93: il controllo dei tempi nella shell finta è "entro 8 µs (2.000 cicli)
per BAR4". Tabella dei rischi (r. 130-137): nessuna riga sul tempo massimo dell'XDMA.

**Cosa dicono le fonti AWS, allo stesso commit:**
- `AWS_Shell_Interface_Specification.md` r. 234: "XDMA (DMA transactions) : 5 seconds" (quello che cita il piano).
- `How_To_Detect_Shell_Timeout.md` r. 1 e 3, titolo "AXI Slave Timeouts (DMA_PCIS)": "The Shell provides a timeout
  mechanism which terminates any outstanding AXI transactions after 8 uS."
- Stesso file, r. 15: "DMA accesses to DDR will accumulate which can lead to timeouts if the transactions are not
  completed fast enough. This is especially true for CL designs operating at 125MHz or below."
- `AWS_Shell_ERRATA.md` r. 15: "DMA transactions from the Shell to CL must complete within the timeout period"
  (senza dire quale).
- Spec r. 237: ogni transazione ha il suo contatore, che parte quando la transazione è "issued", prima dell'AxREADY
  della CL; fra il blocco del timeout e la CL c'è una FIFO da 16; fino a 32 in volo per tipo.

**Il conto con la CL del piano.** Il ponte PCIS scrive "una parola per ciclo" (r. 66-68, 73) e fa "una transazione alla
volta". Un burst XDMA da 4 KB sono 64 battute × 8 parole = 512 cicli più l'indirizzo e la risposta, circa 515 cicli =
**2,06 µs**. Se l'XDMA mette in coda burst uno dopo l'altro (lo fa: in M7 a 1 MiB porta 7,45 GB/s, più di 3 volte i
2 GB/s che la CL accetta, quindi la coda si forma), il quarto burst finisce a 4 × 2,06 = **8,24 µs** dal suo invio,
il sedicesimo a circa 33 µs. Con 8 µs la shell chiude le transazioni, butta i dati scritti e, dopo il primo timeout,
"the AFI/Shell must be re-loaded" (spec r. 243). La CL del piano accetta l'equivalente di una CL a piena larghezza a
31,25 MHz (2 GB/s / 64 B), molto sotto i 125 MHz di cui avverte r. 15.

**Cosa è provato e cosa no.** Provato: le due fonti AWS non dicono la stessa cosa; il piano ne riporta una come fatto
(RIPORTATO) senza dire che l'altra esiste; con l'altra la strada principale del caricamento (XDMA) si rompe, con i numeri
sopra. Non provato: quale delle due vale sulla shell vera (lo dice solo la FPGA o la simulazione AWS; il modello
`sh_bfm.sv` non ha timeout: `grep -i timeout` non trova niente).

**Cosa serve nel piano (dal meno caro):** una riga di rischio con questa contraddizione; nella shell finta, burst XDMA
in coda (fino a 16 + 32 inviati) e il tempo di ogni transazione misurato dall'invio, non dall'AxVALID visto dalla CL;
una risposta di progetto se vale 8 µs. Possibili: alzare `cl_sh_dma_wr_full` / `cl_sh_dma_rd_full` (`cl_ports.vh`
r. 49-52: "asserted when the CL is running out of resources", per gli ID 0x00-0x03; non documentato altrove, da
provare), oppure un ponte che prende una battuta intera per ciclo in un buffer, oppure trasferimenti XDMA piccoli
uno alla volta. Il passo a pagamento (kit AWS o FPGA) dovrebbe misurarlo come prima cosa: un DMA da 1 MiB e il
contatore `dma-pcis-timeout-count` di `fpga-describe-local-image -M` (How_To r. 39-61).

### M1 (MEDIO): la CL è il collo, e il tempo di caricamento è circa il doppio

**Cosa dice il piano** (r. 73-75): "XDMA dà 1,99 GB/s a 64 KB (RIPORTATO, 3a M7): la CL non è il collo. Il
caricamento di 64 core [...] 11,5 MB dura circa 6 ms (STIMATO)."

**Prova** (`fase3a/RISULTATI.md` r. 56, conto in `/tmp/rev-est-p9-piano/conti.py`):
- M7 h2c: 64 KB in 32,9 µs = 1,99 GB/s; **1 MiB in 140,7 µs = 7,45 GB/s** (c2h 6,96 GB/s). Una chiamata da 64 B
  costa 26,4 µs: il numero a 64 KB è quasi tutto costo fisso della chiamata, non il limite dell'XDMA.
- Alla grandezza della memoria di un core (16.384 parole × 8 B = 128 KiB), interpolando fra 64 KB e 1 MiB: circa
  40 µs, 3,27 GB/s. Più dei 2 GB/s della CL: qui **la CL è il collo**.
- Caricamento: 64 × (4.096 + 2.048 + 16.384) parole × 8 B = 11,53 MB; a 2 GB/s 5,77 ms (il numero del piano). Ma 3.3
  dice "un DMA per spazio e per core": 4 chiamate per core (programma, registri, memoria, tabella con lunghezza) + VCPL
  = 257 chiamate × 26,4 µs = 6,8 ms di costo fisso. Totale **circa 12,6 ms**, non 6.

Peso: il caricamento si fa una volta e non è nel ciclo; la frase però porta a una conclusione sbagliata (che non serva
un ponte più largo), e si lega ad A1.

### B1 (BASSO): riga sbagliata

Piano r. 63: "la shell non porta gli errori AXI all'host, r. 299-302". Spec r. 299-302 = "Timeout. Each channel must
complete in 8 us [...]" della parte PCIM. La frase giusta è spec r. 318: "The shell does not propagate the AXI-4
error responses to the PCIe bus [...] reported through the Management PF". Il fatto è vero, la riga no.

### B2 (BASSO): lo stub di `sh_ddr` c'è, in chiaro

Piano r. 80: "un modulo vuoto al posto di `sh_ddr` (non è nel repo pubblico in chiaro: da controllare)". Controllato:
`git ls-tree` al commit mostra `hdk/common/shell_stable/design/sh_ddr/sh_ddr.stub.sv` (121 righe, in chiaro, solo le
porte) e `synth/sh_ddr.sv` (cifrato: `pragma protect`, quindi la seconda metà della frase è vera). Comando:

```
verilator --lint-only --top-module CL_TEMPLATE -I. CL_TEMPLATE.sv sh_ddr.stub.sv   → rc 0
```

(file copiati in `/tmp/rev-est-p9-piano/lint/`). Usare lo stub di AWS invece di un modulo scritto a mano toglie il
rischio di porte sbagliate.

### B3 (BASSO): `prendi_aws.sh` non prende i file del lint

Piano r. 79: "con i file di AWS presi da `prendi_aws.sh`". `prendi_aws.sh` r. 11 aggiunge al checkout solo
`hdk/cl/examples/cl_dram_hbm_dma/design` e `hdk/common/lib`, e controlla lo sha256 di 4 file (`cl_tst.sv`,
`flop_fifo.sv`, `bram_2rw.sv`, `bram_1w1r.sv`). Mancano `hdk/common/shell_stable/design/interfaces/cl_ports.vh`,
`hdk/cl/examples/CL_TEMPLATE/design/*` (`cl_id_defines.vh`, `CL_TEMPLATE_defines.vh`) e lo stub di B2. La copia dello
script va allargata, con i loro sha256.

### B4 (BASSO): gli spazi di un core non sono contigui

Piano r. 64-65: "per ogni core programma, registri e memoria sono contigui e un solo DMA li carica". Con la finestra
`indirizzo[34:3]` = `h_addr` e la tabella di `CL-bozza.md` r. 48-51, in un core i registri sono alle parole 0-2.047,
la memoria da 2^18, il programma da 2^19: fra uno e l'altro ci sono buchi di circa 260.000 parole. E nei buchi gli
indirizzi si ripetono: `fnx_core.sv` r. 267 scrive il registro `h_off[10:0]` (la parola 2.048 dello spazio 0 riscrive
il registro 0), r. 95 il programma con `h_off[PB-1:0]`. Un DMA unico su tutto il core rovinerebbe i registri. Il piano
a r. 85 dice la cosa giusta ("un DMA per spazio e per core"): va tolta la frase di r. 64-65, o detta "ogni spazio è
contiguo".

### B5 (BASSO): una strada di `avvio` senza il blocco del bit 2

Piano r. 70: "`avvio` (OCL 0x44 o PCIS) con una scrittura PCIS accettata e non finita: non parte, bit 2". Ma la tabella
OCL (r. 56-58) permette anche il comando indiretto: `h_addr` = 0x8000_0001 a 0x10, poi 1 a 0x1C, che arriva alla porta
come una scrittura di `avvio` (`fnx_macchina.sv` r. 58: `avvio` = qualsiasi scrittura a `h_addr[31]` = 1, `[3:0]` = 1).
Il blocco va scritto per ogni scrittura di `avvio` che arriva alla porta, da qualsiasi strada, e provato anche per
quella indiretta (oggi le prove dirette dicono solo "via OCL e via PCIS").

## Confermati (veri, controllati sulla fonte)

- `clk_main_a0` 250 MHz, tutte le interfacce sincrone a lui (spec r. 199); `rst_main_n` attivo basso e sincrono
  (r. 210). Il core usa `rst` attivo alto (`fnx_macchina.sv` r. 28): la CL deve invertirlo, cosa normale.
- OCL su BAR0, 64 MiB (r. 124); accessi oltre 32 bit spezzati in pezzi da 32 (r. 355-356, esempi r. 360-397).
- PCIS 512 bit, BAR4 da 128 GiB e XDMA sullo stesso bus (r. 128, 167, 214-217); solo INCR (r. 177); ID 0x20 / 0x00-0x03
  (r. 221-227); porte in `cl_ports.vh` r. 174-219 (16 bit di ID, 64 bit di indirizzo, `awburst` presente come porta
  anche se r. 184 dice il contrario: il bit 3 si può fare).
- 8 µs per BAR4, contatore per transazione, FIFO da 16, 32 in volo, shell da ricaricare dopo un timeout (r. 232-243).
- `wstrb` 0x1fe per 8 byte non allineati (r. 339-350); con le corsie da 8 byte del piano tutte e due le corsie sono
  parziali e vengono scartate con il bit 0: comportamento coerente.
- Rispondere sempre OKAY sull'OCL ha senso: le risposte di errore non arrivano all'host e finiscono solo nei contatori
  della shell (r. 318).
- "Niente attese sull'OCL": vero anche se la spec non lo scrive, perché la shell conta `ocl-slave-timeout`
  (`How_To_Detect_Shell_Timeout.md` r. 39, 62-63).
- Finestra `indirizzo[34:3]`: 2^32 parole × 8 B = 32 GiB, dentro i 128 GiB di BAR4; nessun burst passa i 4 KB, quindi
  nessun burst esce a metà dalla finestra.
- 2 GB/s = 8 B × 250 MHz; 11,5 MB; 8 µs = 2.000 cicli: conti giusti.
- Burst XDMA fino a 64 battute: 4 KB / 64 B = 64, vero.
- Ricetta di clock più lenta per `clk_main_a0`: oggi non c'è (spec r. 205; `Clock_Recipes_User_Guide.md` r. 18 e 83;
  la tabella r. 27-30 tiene `clk_main_a0` a 250 in A0, A1, A2). Per il piano C c'è già una strada pronta di AWS,
  `AWS_CLK_GEN` (r. 60 e 89 della guida; tabella r. 28-30: `clk_extra_a2` a 187,5 MHz con A0, 125 MHz con A2), sempre con il passaggio fra
  due clock.
- Codice dell'host della 3a: OCL con `fpga_pci_poke/peek`, BAR4 con `fpga_pci_write_burst` + `sfence`, XDMA con
  `pwrite/pread` su `/dev/xdma%d_h2c_0` / `c2h_0` (`piattaforma_vera.c` r. 27-33, 47-84). Nota per `fnxh_*_blocco`:
  `pf_bar4_scrivi` accetta al più 4.096 B e multipli di 4 (r. 51-53), `pf_bar4_leggi32` legge 4 B per volta: la strada
  BAR4 per blocchi grandi va fatta a pezzi.
- `PIANO-v4.md` r. 139 (CL.md della fase 3), r. 372 (il lavoro, 3 g), r. 737 (N3, PCIM): citazioni giuste.

## Aperti (non provati, da guardare)

1. **Ordine fra scrittura e lettura sull'OCL.** In AXI i canali di lettura e di scrittura non hanno ordine fra loro; la
   spec non dice se la shell aspetta la risposta B prima di mandare la lettura che segue. Due punti del piano ci
   contano: scrivere 0 a 0x1C e poi leggere 0x20; scrivere `avvio` (0x44) e poi aspettare stato 0 a 0x48 (se la lettura
   passasse prima, l'host vedrebbe subito "fermo"). Rimedio gratis: in `fnxh_vcycle` aspettare che "Vcycle fatti"
   (0x54) cresca di 1 invece di stato 0; per il dato indiretto un numero di sequenza in 0x1C. L'esempio di AWS
   `cl_ocl_slv.sv` r. 147-152 dà la precedenza alla scrittura quando arrivano insieme: vale la pena fare lo stesso.
2. **Letture e scritture strette.** `AWS_Shell_ERRATA.md` r. 16: "DMA-PCIS AXI4 interfaces do not support AxSIZE
   other than 3'b110", e `sh_bfm.sv` r. 661, 744 mette sempre 6. La prova diretta "narrow (`arsize` < 6)" non fa male,
   ma il caso non dovrebbe arrivare; più utile segnalare `AxSIZE` ≠ 6 come errore della CL.
3. **Bit 2 e la coda della shell.** Il bit 2 vede solo una scrittura PCIS già accettata dalla CL; per spec r. 237 una
   scrittura può essere già inviata e ferma nella FIFO della shell, invisibile alla CL. Il piano lo copre con il
   contatore 0x0C e con "aspettare la fine di ogni DMA", ma a r. 136 il bit 2 è dato come una delle due cose che
   "rendono visibile" l'ordine: lo fa solo il contatore.
4. **`avvio` dentro un DMA.** Se un DMA scrive più registri della macchina insieme (VCPL, `avvio`, ...), `avvio` parte
   a metà e le scritture dopo accendono il bit 0. Il piano non lo fa (VCPL a parte), ma `CL.md` dovrebbe dirlo.
