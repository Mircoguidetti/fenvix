# Fase 3a, parte gratis e N3: misura dello scambio FPGA → memoria host → FPGA (piano, 21/12/2026, versione 4)

Richiesta: Mirco, 21/12/2026 12:07 UTC ("Thread 2 va bene così", nel progetto). Quota F di oggi: 32 vCPU, quindi una
sola f2.6xlarge (1 FPGA). Cartelle di questo lavoro: `lab/rtl-fpga/fase3a/` e `docs/rtl-fpga/fase3a/`.
Versione 3: corretta dopo i giri 1 e 2 di revisione (sezione 9). Versione 4: allineata a quello che è stato scritto e
provato (sezione 10: file, prove, differenze dalla versione 3, tempo impiegato contro la stima).

## 0. In breve

**Sì, la misura del viaggio FPGA → memoria host → FPGA su una f2.6xlarge si può preparare tutta a 0 €, e costa meno del
previsto:** circa 2,27 € tipici, tetto 5,10 € (STIMATO, `lab/rtl-fpga/fase3a/costo.py`, rifatto in `costo.awk`),
contro gli 8,90 € del piano (4 h). Motivo: AWS pubblica un'immagine FPGA già pronta (`agfi-09d63a981b83fa3ea`,
esempio `cl_dram_hbm_dma`) che contiene un generatore di traffico verso la memoria dell'host (PCIM) con un contatore
di cicli dentro la FPGA. Si usa così com'è: **nessuna sintesi, nessuna immagine nostra, nessuna m7i.**

**Non sono d'accordo con una parte del compito come era scritto** ("il circuito di misura, simulato in Verilator"):
scrivere un circuito nostro vorrebbe dire pagare sintesi e immagine per misurare una cosa che il circuito di AWS
misura già. Regola del progetto: se esiste già, si usa quello. Il "circuito" diventa quindi: il circuito di AWS non
modificato + un banco Verilator nostro attorno ad esso + il programma host nostro. Un circuito nostro resta il piano B
(catena C2), se quello di AWS non bastasse.

## 1. Cosa esiste già (cercato prima di proporre)

Nel repository:
- `docs/rtl-fpga/PIANO-v4.md` §6 fase 3a (r. 337-360) e §11 N3; `controllo-piano/CONTROLLO.md` §N3 (r. 234-246):
  cosa misurare, due modi (con il driver; PCIM con attesa attiva), catena.
- `docs/rtl-fpga/FASE0-crediti-quota.md` §3.2 voce C: con 24 vCPU si misura FPGA → memoria host → stessa FPGA su
  f2.6xlarge. È questo lavoro.
- `docs/rtl-fpga/idee-fable/RISULTATI-BANDA-HOST.md`: regole di PCIM (scritture da 512 bit, niente confine di 4 KB,
  8 µs per canale), tetto teorico della PCIe; dice "XDMA non supportato": **superato**, oggi la shell XDMA c'è (sotto).
- `docs/rtl-fpga/provider/CONFRONTO-PROVIDER-FPGA.md` r. 67-71: misurare anche lo scambio avviato dalla FPGA (sotto
  3 µs) e non solo quello lanciato dall'host (circa 30 µs per il lancio di un kernel, RIPORTATO su FPGA di Paderborn).
- `docs/rtl-fpga/vivado-licenza/` e `lab/rtl-fpga/vivado-licenza/`: il modo già provato con Mirco per accendere una
  macchina da CloudShell (`lancia.sh`, `sulla_macchina.sh`, `raccogli.sh`, prove con AWS finto). Si riprende lo schema
  (copiato in questa cartella, non modificato là).
- `lab/rtl-fpga/fase2/numeri/soglia.py`: come t_x entra nella velocità (1 / (VCPL / f + t_x)).
- `lab/rtl-fpga/fase2/risultati/t8-64core-k80-sposta.txt`: Rocket a 64 core su 8 FPGA, 34.865 parole da 16 bit
  scambiate per ciclo, coppia più carica (3, 6) 2.545 parole (MISURATO dalla fase 2).
- Nessun circuito di misura, nessun programma host, nessun numero misurato di PCIM: cercato (`grep` di PCIM, XDMA,
  t_x, fase3a in `docs/` e `lab/`).

Fuori dal repository (AWS, `aws/aws-fpga` ramo `f2`, commit `c0671419`, letto il 21/12):
- `hdk/cl/examples/cl_dram_hbm_dma/README.md` r. 156-158: immagine pubblica `agfi-09d63a981b83fa3ea`, shell XDMA,
  solo us-east-1 (RIPORTATO). `hdk/cl/examples/cl_sde/README.md` r. 89-91: seconda immagine pubblica
  `agfi-0925b211f5a81b071` con lo stesso generatore a OCL 0x1100.
- `design/cl_tst.sv` (il generatore, "ATG"): registri a OCL 0x000-0x0FF; `rd_timer` conta i cicli di `clk_main_a0`
  (250 MHz, 4 ns) da "via" fino all'ultima risposta di lettura (r. 1031-1035); in "sync mode" la lettura k parte solo
  dopo la risposta (bresp) della scrittura k (r. 668-671, 1002-1009); le scritture non aspettano niente (r. 818,
  `bready = 1` r. 821); confronto dei dati letti con quelli attesi (bit 3), ma **i dati dipendono solo
  dall'istruzione, non dal giro** (r. 768): il confronto non prova che i dati siano nuovi; numero di giri (bit 5,
  0xc0 e 0xc8); 0x14 = letture in volo **meno 1** (r. 306, 397), valore di partenza 31; il contatore dei posti di
  lettura torna a 0 solo con 0x0c bit 1 (r. 432, 935, 940); le istruzioni si scrivono solo con 0x2c/0x4c all'indice
  0x1c/0x3c, che sale da solo (r. 404, 442, 450-452); il contatore dei giri va in OR sull'indirizzo (r. 700, 728,
  1234, 1238); "finito" (0x08) vuol dire ultimo dato mandato, non conferme arrivate (r. 468, 818).
- `verif/tests/cl_dram_hbm_dma_utils.svh` r. 206-300: la sequenza di registri che usa AWS per il generatore PCIM.
- `sdk/userspace/include/fpga_dma_mem.h` r. 57-65: `fpga_dma_mem_map_huge` dà un buffer da 2 MiB con il suo indirizzo
  fisico; chiede pagine grandi già riservate e gira solo da root (legge `/proc/<pid>/pagemap`, `fpga_dma_mem.c`
  r. 22-56, 117-131). AWS la usa con PCIM in `cl_sde/software/src/sde_c2h_user_buffers.c` r. 78.
- `hdk/docs/AWS_Shell_Interface_Specification.md` r. 291-293: con il bus master spento ogni accesso PCIM dà SLVERR;
  `cl_sde/software/src/README.md` r. 131-133: si accende con `setpci -s <DBDF> 4.w=6`.
- `hdk/docs/XDMA_Install.md`: driver XDMA, scaricato da GitHub al momento.
- Numeri pubblici di latenza PCIM su F2: cercati, non trovati (come nel file della banda).

## 2. Cosa si misura (tutto sulla stessa f2.6xlarge, in una corsa)

Ogni numero di questa tabella sarà MISURATO; oggi non c'è. Ordine della corsa: M9; M8 e M6 in una chiamata a parte
(non usano il generatore PCIM, così un errore PCIM non le butta); M5, M1, M2, M3, M4 (le bande per ultime: se rompono
PCIM, le latenze sono già prese); poi il driver XDMA e M7 in un'altra chiamata.

| # | Misura | Come | Cosa dice |
| --- | --- | --- | --- |
| M1 | Lettura dalla memoria host, n × 64 B, n = 1, 2, 4, 8, 16, 32, 64, una alla volta (0x14 = 0) | generatore, solo letture, **1 giro per campione**, 10.000 campioni ripetuti dal programma host | L_r(n): latenza FPGA → memoria host → FPGA di una lettura |
| M2 | Scrittura + rilettura degli stessi byte, stessi n | generatore, sync mode + confronto, **1 giro per campione** (0xc0 = 0xc8 = 0 e bit 5 di 0x00 spento: un solo passaggio, `cl_tst.sv` r. 689-691), 10.000 campioni; a ogni campione l'istruzione intera riscritta (0x1c-0x2c e 0x3c-0x4c) con dati e indirizzo nuovi | **il viaggio intero**: scrive, la shell conferma (la conferma è locale: le scritture PCIe non hanno risposta), rilegge e trova i dati nuovi. L_w = M2 − M1 − b(n) (taratura G3) |
| M3 | Banda in lettura con 1, 4, 16, 32 letture in volo (0x14 = 0, 3, 15, 31, sempre dopo 0x0c = 2), 4 KB per lettura, indirizzo fisso e indirizzo che cresce | generatore, 512 giri (con l'indirizzo che cresce: 512 × 4 KB = 2 MiB, tutto il buffer e non oltre) | banda della lettura (con e senza cache dell'host) |
| M4 | Banda in scrittura, 4 KB per scrittura, indirizzo fisso e che cresce | `wr_timer` (tempo di emissione) su 512 giri, in cicli; il tempo fino all'ultima conferma (0x80 uguale alle scritture mandate) si vede in `ns_host`, misurato dall'host (orologio della CPU, quindi con il tempo delle letture OCL dentro) | banda della scrittura |
| M5 | Il modo con l'host: la FPGA scrive, l'host se ne accorge | l'host scrive "via" (OCL) e legge la memoria finché vede i dati nuovi; orologio della CPU | tempo del modo "l'host consegna" (ISA §5) |
| M6 | Host → FPGA: scrittura nella memoria della scheda da BAR4 (write combining) di 64 B e di 4 KB, ognuna con la rilettura dell'ultima parola, e lettura OCL | `fpga_pci_write_burst` + `peek`; orologio della CPU | l'altra metà del modo con l'host: B_mmio = 4 KB / tempo dei 4 KB (rilettura compresa, quindi prudente) |
| M7 | Driver XDMA, 64 B - 1 MiB, nei due versi | `/dev/xdma0_h2c_0`, `/dev/xdma0_c2h_0` | il modo "una chiamata al driver" |
| M8 | Barriera fra 8 thread dell'host, fissati a 8 core | 8 thread, 100.000 barriere | il costo di mettere d'accordo 8 FPGA dall'host (su un solo socket: valore basso) |
| M9 | Topologia | `lscpu`, `/sys/devices/system/node/`, `lspci -vv` (nodo NUMA e bus master della FPGA); `numactl` se c'è | se la f2.6xlarge vede uno o due nodi di memoria |

**Controlli su ogni misura** (se uno fallisce: riga `FNX|ERRORE`, niente numero):
- prima di tutto: bus master acceso (`lspci`, se `BusMaster-` allora `setpci`), pagine grandi riservate, indirizzo
  fisico diverso da 0;
- prova dell'indirizzo fisico: il buffer si azzera, il generatore scrive un disegno, l'host lo rilegge e lo trova
  all'indirizzo giusto (il confronto del generatore da solo non lo prova);
- lettura in anticipo: il generatore, al "via", guarda ancora i contatori della corsa prima (r. 998-1002), e le
  conferme di scrittura possono arrivare dopo il "finito" (r. 818). Provato in Verilator dai revisori: dopo una corsa
  di sole scritture, o con conferme lente, la lettura di M2 parte prima della sua scrittura (206 cicli invece di 410) e
  il confronto non se ne accorge. Regole: (a) dopo ogni corsa con scritture si aspetta che 0x80 (conferme) sia uguale
  alle scritture mandate; (b) prima di ogni "via" di M2 deve essere 0x88 ≥ 0x80 (letture della corsa prima almeno
  quante le conferme), altrimenti si fa una corsa di scrittura + lettura da buttare e si ricontrolla; (c) se M2 non
  supera M1 di almeno 3 cicli, riga di avviso (dalla taratura: M2 − M1 = LW + 3 con n = 1);
- indirizzi: il buffer è una pagina da 2 MiB allineata a 2 MiB; prima di ogni "via" il programma calcola l'indirizzo
  più alto che il generatore toccherà (istruzioni, giri e OR) e si ferma con ERRORE se esce dal buffer; la
  piattaforma finta controlla ogni indirizzo e dà ERRORE se ne esce uno;
- 0x14 si scrive prima di ogni corsa, sempre dopo 0x0c = 2 (senza, passando da 31 a 0 partono fino a 493 letture
  insieme, provato dal revisore);
- tempo massimo per ogni attesa (il generatore con 0xc0 = 0 gira senza fine); dopo il tempo massimo si ferma il
  generatore (0x08 = 0, 0x0c = 2) e si scrive ERRORE;
- contatori della shell (`fpga-describe-local-image --metrics`) prima e dopo ogni misura: se un contatore di errore
  sale, ERRORE e immagine ricaricata (dopo un timeout PCIM il bus non funziona più, RIPORTATO).

Altri due controlli venuti fuori dalle prove in Verilator (sezione 10): una lettura da buttare ogni volta che cambia
il numero di letture in volo (il generatore tiene vecchi i segnali dei tag anche dopo 0x0c = 2) e una corsa di
riscaldamento da buttare prima delle misure.

M1, M2, M5, M6 danno minimo, mediana (p50), p99 e massimo su 10.000 campioni (M5 e M6: al più 2.000; M6 a 4 KB: 200); M3, M4 una
corsa da 512 giri per punto; M8 la media su 100.000 barriere. Si usa la mediana. Se M9 trova due nodi NUMA, M1-M2 si
rifanno con il buffer sull'altro nodo (`numactl`, righe `M1_ALTRO`, `M2_ALTRO`); se ne trova uno (atteso), resta
STIMATO.

## 3. Cosa si fa gratis su questa macchina

| Lavoro | Cosa | Prova che deve passare |
| --- | --- | --- |
| G1 | Banco Verilator in C++ (`banco/`): `cl_tst.sv`, `flop_fifo.sv`, `bram_2rw.sv`, `bram_1w1r.sv` di AWS al commit fissato, **non modificati** (controllo sha256), con `+define+NO_XILINX_XPM_RAM`; memoria host finta con latenze di scrittura e lettura scelte, `awready` sempre alto (il generatore non regge un `awready` basso, provato dal revisore); bus OCL finto con l'impulso di `cfg_wr` come `cl_ocl_slv.sv` | Verilator v5.054 (quello di `installa.sh`) compila i file di AWS senza toccarli |
| G2 | Programma delle misure in C (`misura/misura.c`), sopra un livello "piattaforma" (`piattaforma.h`: registri OCL, BAR4, buffer host con indirizzo fisico, driver DMA, contatori della shell, orologio). Due versioni: `piattaforma_vera.c` (SDK AWS, sulla F2) e `piattaforma_finta.cpp` (qui: il generatore in Verilator, BAR4 e DMA in memoria, contatori finti). Indirizzi dei registri in un solo file, `atg_registri.h` | tutto M1-M9 gira qui con la piattaforma finta |
| G3 | Taratura: memoria finta con latenza nota (LW, LR = 0, 200, 1.000 cicli), n = 1, 8, 64: `rd_timer = a + LR + c·n` per M1; per M2 `M2 − M1 = LW + b(n)`, con b(n) i beat della scrittura (dai revisori: 4, 11, 67 cicli con LW = 0 e n = 1, 8, 64) | la forma torna su tutti i punti; sulla F2 si sottraggono a e b(n) |
| G4 | Guasti: memoria che cambia un bit; SLVERR (bus master spento); indirizzo fisico 0; scritture buttate via (buffer non toccato); lettura in anticipo dopo sole scritture e con conferme più lente delle letture; giri infiniti (tempo massimo); indirizzo fuori dal buffer; 0x14 abbassato senza 0x0c = 2; istruzione non riscritta | ognuno dà `FNX|ERRORE` (o è impedito dal programma), non un numero sbagliato |
| G5 | Script AWS (`aws/lancia.sh`, `aws/sulla_macchina.sh`, `aws/raccogli.sh`) presi da `vivado-licenza/` e cambiati per la f2.6xlarge; **un solo valore del tetto** (120 min) letto da tutti; righe `FNX|` sulla console (circa 50 se va tutto bene, al più 6 righe di errore per chiamata) e una riga di controllo in `FNX|FINE` con il numero di righe; prova con AWS finto (`aws/test_aws_finto.sh`) e prova della macchina con strumenti finti e il vero `misura.c` sulla piattaforma finta (`aws/test_macchina.sh`) | tetto unico, spegnimento che cancella la macchina, controllo finale "0 macchine, 0 dischi", riga di controllo che scopre righe mancanti |
| G6 | Conto a 8 FPGA (`conto/otto.py`, rifatto in `conto/otto.awk`) dai numeri di M1-M8 | stesso risultato nei due modi, anche con lo scrittore più lento diverso dal lettore più carico |

## 4. La corsa su f2.6xlarge (a pagamento: prima il sì di Mirco)

Mirco lancia `lancia.sh` da CloudShell (us-east-1), come per la prova di Vivado. La macchina: FPGA Developer AMI
1.19.5 (`ami-00a9175da40155cbe`, già abbonata), si cancella da sola allo spegnimento, `shutdown` a 120 min dal suo
avvio, più un secondo freno (`poweroff -f`) allo stesso tempo. `lancia.sh` prova le zone di us-east-1 che offrono la
f2.6xlarge una dopo l'altra, se una non ha posto (senza spesa: la prova a secco prima di ognuna). Sulla macchina, da
root (`aws/sulla_macchina.sh`): M9; scarica i 4 file di `misura/` allo stesso commit da GitHub e li controlla con le
impronte sha256 messe da `lancia.sh` nello user-data; scarica `aws/aws-fpga` al commit fissato (solo `sdk`, `shared`,
`developer_resources/runtime_ami_builder`) e compila i suoi strumenti con il loro script (`mkall_fpga_mgmt_tools.sh`,
senza installare niente); compila `misura`; riserva 8 pagine grandi; carica l'immagine pubblica e controlla stato,
DeviceId 0xf001 e bus master (`setpci` se spento); misure PCIM; se c'è un errore, ricarica l'immagine e riprova una
volta; poi lo script di AWS per il driver XDMA (scarica il driver di Xilinx e, se mancano, i sorgenti del kernel con
`yum`: pacchetti installati solo sulla macchina della prova, che si cancella) e M7; il piano C1 (`cl_sde`) solo se le
misure PCIM non sono riuscite; `FNX|FINE` con la riga di controllo; poi si spegne 15 min dopo (per dare tempo a
`raccogli.sh` di leggere la console). `raccogli.sh` legge la console, stampa le righe, controlla la riga di controllo,
termina la macchina e controlla che non resti niente acceso. Il conto a 8 FPGA si fa poi qui, gratis, con
`conto/otto.py` sulle righe incollate.

Costo (STIMATO, `costo.py` e `costo.awk`, stesso risultato): **2,27 € tipico** (60 min), **tetto 5,10 €** (135 min:
120 di tetto + 15 di avvio, disco da 300 GB). Quota: 24 vCPU su 32.

Protezioni contro una macchina che resta accesa (il piano v3, r. 92, ne chiede quattro; il revisore esterno del giro 3
ha provato che la versione 3 di questo piano aveva solo freni dentro la macchina):
1. dentro la macchina: `shutdown -h +120` e, indipendente, `poweroff -f` allo stesso tempo; lo spegnimento la cancella;
2. fuori dalla macchina: allarme CloudWatch `fnx-fase3a-<macchina>` su CPUUtilization (misurata da AWS, non dalla
   macchina) che la **termina** dopo 24 punti da 5 min, cioè circa 120 min dall'accensione, anche se il sistema è
   bloccato. Per le azioni EC2 degli allarmi AWS chiede il ruolo di servizio `AWSServiceRoleForCloudWatchEvents`:
   `lancia.sh` lo crea se manca (gratis). Se l'allarme non si crea, `lancia.sh` termina subito la macchina. L'allarme
   rientra nei 10 gratuiti del mese (RIPORTATO, listino CloudWatch); `raccogli.sh` lo cancella e lo conta nel
   controllo finale;
3. script nel repository: `lancia.sh` non accende se c'è già una macchina della prova, se il disco supera i 300 GB del
   conto, se l'immagine non è quella attesa; termina la macchina se la prova non parte in 15 min; `raccogli.sh` la
   termina se non è partita dopo 20 min o se è accesa da 135;
4. budget di 10 $/mese con avviso per email all'80% e al 100% (facoltativo, `FNX_EMAIL`). Un budget con azione che
   ferma le macchine non c'è: chiederebbe un ruolo IAM in più e non serve con il punto 2. Differenza dal piano v3
   detta qui apertamente.

## 5. Da 1 FPGA a 8 FPGA: come si stima (G6)

Cosa resta stimato dopo la corsa: solo quello che con una FPGA non esiste, cioè (a) 8 FPGA che usano la memoria
insieme e (b) il passaggio da un socket all'altro. Il resto è misurato.

**Modo PCIM diretto** (ogni FPGA scrive le sue uscite in memoria host e poi una bandierina; chi legge aspetta le
bandierine con attesa attiva e poi legge):

t_x(8) = [ L_w + max_j W_j / B_w ] + T_att + [ L_r + max_i R_i / B_r ], poi × k, + Δ_s

- L_w = M2 − M1 − b(1) con n = 1 (MISURATO dopo la corsa; b(1) = 3 cicli dalla taratura G3, MISURATO sul modello),
  e 0 se viene sotto zero;
  L_r = M1 con n = 1 (prudente: dentro restano i 5 cicli del generatore);
- W_j, R_i = byte che la FPGA j scrive e la FPGA i legge per ciclo, in blocchi da 64 B per destinazione. Chi legge
  aspetta lo scrittore più lento, per questo i due massimi sono separati. Dati dalla fase 2: Rocket a 64 core, 34.865
  parole da 16 bit, coppia più carica 2.545; la matrice 8 × 8 completa chiede il FNX-IR del 64 core (rischio R4).
  Lo scrittore più carico è noto: la FPGA 3 manda 2.539-2.545 parole a ognuna delle altre 7, 17.788 in tutto
  (`fase2/risultati/a2-contatori-k96.txt`, RIPORTATO), più della metà del totale, quindi nessun'altra FPGA scrive di
  più: max W_j = 7 × 5.120 B = 35.840 B in blocchi da 64 B. Il lettore più carico sta fra la media (8.716 B) e
  7 × 5.120 B = 35.840 B;
- T_att = attesa attiva sulle bandierine, tutte e 7 in una sola riga da 64 B: fra (1 − α)·L_r e (2 − α)·L_r, dove α
  è il punto del viaggio di lettura in cui la memoria viene guardata (non misurabile da qui); si scrive il caso
  prudente α = 0, cioè fra 1 e 2 letture da 64 B (M1);
- B_w = la più lenta delle due bande di M4 (indirizzo fisso e che cresce); B_r = M3 con 32 letture in volo e
  indirizzo che cresce (MISURATE);
- k = rallentamento con 8 FPGA insieme (STIMATO): il traffico totale per ciclo è circa 2 × 70 KB = 140 KB; a un ciclo
  ogni 10 µs sono 14 GB/s, piccoli rispetto alla memoria di un host a due socket. Si scrive con un intervallo
  dichiarato (k da 1,0 a 1,5) e si misura sulla f2.48xlarge con la quota F piena (fase 3a del piano v4, prima della
  fase 4);
- Δ_s = costo dell'altro socket (STIMATO se M9 vede un solo nodo): da 0 a 404 ns, cioè da nessun passaggio a due
  passaggi di una riga di cache fra i socket (dato e bandierina). F2 usa AMD EPYC Milan (RIPORTATO, blog AWS sul
  lancio di F2); fra i due socket di Milan il passaggio di una riga costa 202 ns (RIPORTATO, AnandTech, recensione di
  Milan, pagina "Topology, Memory Subsystem & Latency"). Regola di disegno che lo riduce: ogni FPGA scrive nella
  memoria del socket di chi legge, così le letture e le bandierine restano sul socket proprio.

**Modo con l'host** (come ISA §5 lo descrive oggi): t_x(8) = max_j [ M5 + W_j / B_w ] + max_i [ R_i / B_mmio ] + M8 +
Δ_s, con B_mmio = 4 KB / tempo di M6 a 4 KB: le uscite si scrivono in memoria host (scrittore più lento), poi
l'host le porta a chi legge (lettore più carico). Variante con il driver: al posto di R_i / B_mmio, la latenza di M7 a
64 B più R_i / banda di M7 a 64 KB. M8 su f2.6xlarge è un solo socket: con 8 FPGA su due socket la barriera costa di
più, ed è dentro Δ_s.

Uscita: t_x(8) con il suo intervallo, messo in `soglia.py` della fase 2 (dall'esterno, senza toccarlo) per dare la
velocità su lr10 con t_x misurato al posto dei due punti 2 µs e 10 µs. Confronto: il budget di 14,68 µs per ciclo
(piano v3) e i margini 1,40-1,65 (2 µs) e 1,07-1,26 (10 µs) di `fase2/RISULTATI-fase2.md`. `conto/otto.py` legge i
dati della fase 2 con `soglia.leggi` (import da fuori) e stampa i margini con il t_x stimato per k 80 e k 96 a 250 e
375 MHz.

## 6. Stima da senior, lavoro per lavoro, e piano B

Stime STIMATE da me, in ore di lavoro. Motivo scritto per ognuna. Rifatte dopo il giro 1 di revisione.

| Lavoro | Stima | Motivo | Piano B |
| --- | --- | --- | --- |
| Ricerca e piano, giro 1 di revisione | 4 h (fatto) | letti piano, fase 0, fase 2, codice AWS | - |
| G1 banco Verilator attorno al generatore | 2-3 h | i revisori l'hanno già compilato con i 4 file e la define (Verilator 5.054, 4,4 s): resta il banco nostro | se un costrutto non passa: opzioni di Verilator, mai modifiche ai file AWS |
| G2 programma delle misure e piattaforma finta | 9-11 h | 9 misure, piattaforma vera e finta, controlli della sezione 2 (cresciuti nel giro 2) | se `fpga_dma_mem_map_huge` dà un indirizzo che la scheda non vede (la prova del disegno fallisce), B: buffer del driver XDMA come memoria di destinazione |
| G3 taratura | 1 h | 3 latenze × 3 lunghezze, la prova del revisore dà già la forma | se non torna, si sottrae il valore misurato a latenza 0 per ogni n |
| G4 guasti | 4 h | 10 guasti nel modello | - |
| G5 script AWS e prova con AWS finto | 4,5-5,5 h | 3 script già provati da riprendere; nuovi: f2.6xlarge, SDK, pagine grandi, bus master, driver, contatori, riassunto | se il clone da GitHub sulla macchina non va: i file dell'SDK necessari nel carico (limite 16 KB del user-data; oltre, S3 con il sì di Mirco) |
| G6 conto a 8 FPGA, due modi | 4 h | formula sezione 5, intervalli, prova con scrittore e lettore diversi | - |
| gstack e revisore esterno (codice e risultati) | 6-8 h | le fasi passate hanno chiesto 3-6 giri per lavoro | - |
| **Totale gratis** | **34,5-40,5 h, circa 4,5-5 giorni** | il piano v4 dava 2 g (circuito) + 1,5-2 g (N3) = 3,5-4 g | - |
| Corsa su f2.6xlarge | 1 h di macchina, tetto 2 h 15 min | avvio 5 min, SDK e driver 15, immagine 2, misure 20, margine 18 (STIMATO) | sotto |

Se una parte finisce fuori dal ±30% della sua stima, si rilegge da capo (regola del piano v4 §5).

**Catena se la corsa va male (dalla meno cara):**
- C1: l'immagine pubblica non si carica o il generatore non risponde: si prova `agfi-0925b211f5a81b071` (`cl_sde`,
  generatore quasi uguale a OCL 0x1100, da accendere con OCL 0x2000 bit 3, `cl_sde.sv` r. 946-955; Small Shell, quindi
  senza M7) nella stessa corsa; 0 € in più;
- C2: il generatore di AWS non basta: circuito nostro (lettore che aspetta un numero di sequenza), provato in Verilator
  con lo stesso banco, poi sintesi e immagine su m7i.4xlarge (quota Standard 64 vCPU, approvata): circa 2 h di m7i,
  1,82 € STIMATO (0,91 € l'ora con IVA, `PIANO-v3.md` r. 67), più un bucket S3 per l'immagine (risorsa nuova
  nell'account: dentro il sì di C2) e una seconda corsa su f2.6xlarge; + 2-3 g;
- C3: il driver XDMA non si installa: M7 si salta; il modo PCIM e il modo con l'host via OCL e BAR4 non usano il
  driver (il bus master si accende con `setpci`);
- C4: si continua con le fasi gratis (regola dei 4 mesi), con t_x come intervallo.

## 7. Rischi

- R1: indirizzo fisico del buffer. Se l'indirizzo dell'SDK non è quello che vede la scheda, la prova del disegno
  (sezione 2) lo scopre prima delle misure e la corsa passa al piano B di G2. Basso: AWS usa la stessa funzione con
  PCIM (`sde_c2h_user_buffers.c` r. 78). NON verificato su F2 prima della corsa.
- R2: timeout di 8 µs su PCIM: dopo un timeout il bus non funziona più fino al ricaricamento dell'immagine
  (RIPORTATO, specifica della shell). Le misure partono dalle piccole; contatori della shell dopo ogni misura.
- R3: M5-M8 usano l'orologio della CPU: c'è il rumore della macchina virtuale. Per questo migliaia di campioni e la
  mediana.
- R4: la matrice 8 × 8 completa (N3, prima riga) chiede il FNX-IR del 64 core, che non è su questa macchina
  (rigenerarlo: `installa-rocket.sh`, circa 2 g). Oggi si usano il totale (34.865 parole) e la coppia più carica
  (2.545): R_i sta fra il medio (34.865 × 2 B / 8 = 8,7 KB) e 7 × 2.545 × 2 B = 35,6 KB. Basta per il conto con
  l'intervallo; la matrice vera si aggiunge quando il FNX-IR c'è.
- R5: lr10 non ha FNX-IR (fase 2): i suoi byte scambiati si stimano dal 64 core in proporzione, come fa già la fase 2.
- R6: che l'immagine pubblica sia fatta da questo stesso `cl_tst.sv` non si può sapere (il README non dà il commit):
  la taratura G3 vale solo se è uguale. Controllo sulla macchina: la sequenza di registri e il valore di partenza di
  0x14 (31) letti dalla scheda devono essere quelli del codice.
- R7: il driver XDMA si scarica dal ramo `master` di Xilinx al momento: non riproducibile al bit (c'è il ripiego al
  commit `a918c51` dentro lo script di AWS, e C3).

## 8. Cosa serve da Mirco

1. Niente fino alla fine della parte gratis.
2. Poi un sì alla corsa su f2.6xlarge (2,27 € tipici, tetto 5,10 €), con i comandi da incollare in CloudShell. Il sì
   copre anche quello che la corsa crea nel suo account: la macchina e il suo disco (si cancellano da soli), l'allarme
   CloudWatch `fnx-fase3a-<macchina>` (lo cancella `raccogli.sh`) e, se non c'è già, il ruolo di servizio
   `AWSServiceRoleForCloudWatchEvents` (gratis, resta nell'account: AWS lo chiede per gli allarmi che terminano una
   macchina). Sulla macchina, che poi si cancella, lo script di AWS del driver XDMA può installare i sorgenti del
   kernel con `yum`.

## 9. Revisione del piano

Giro 1 (versione 1): skill gstack `plan-eng-review` completa (istanza di Claude separata, rapporto
`gstack/01-plan-eng-review.md`): 1 CRITICO, 4 ALTI, 8 MEDI, 6 BASSI. Revisore esterno (istanza nuova, solo file e
domanda): NON PULITO, 1 CRITICO, 3 MEDI, 3 BASSI. Il critico è lo stesso per tutti e due, provato in Verilator: M2 con
10.000 giri misura solo la lettura (207 cicli per giro contro 410 a un giro). Tutti corretti in questa versione:
M2 e M1 a un giro per campione; dati e indirizzo nuovi; corsa di pulizia e controllo M2 > M1 + 10; prova
dell'indirizzo fisico con il disegno riletto dall'host; bus master; pagine grandi, root, indirizzo ≠ 0; contatori
della shell; bande per ultime e con indirizzo che cresce; formula a 8 FPGA con attesa attiva e massimi separati;
Δ_s anche nel modo con l'host; piattaforma finta per M1-M9; file e define di G1; 0x14 che conta da 0; tetto unico;
riassunto ≤ 40 righe; C1 con `cl_sde`; etichetta di Paderborn; ripiego senza `numactl`; costo di C2 (1,81 €).
Giro 2 (versione 2): `plan-eng-review` completa (`gstack/02-plan-eng-review-giro2.md`): 20 correzioni su 22 giuste;
0 CRITICI, 3 ALTI, 2 MEDI, 3 BASSI nuovi. Revisore esterno nuovo (`gstack/02b-revisore-esterno-giro2.md`): NON PULITO,
1 ALTO, 2 MEDI, 3 BASSI. Tutti provati in Verilator sul generatore di AWS. Corretti in questa versione: conferme che
arrivano dopo il "finito" (regole a-c); indirizzo che cresce fuori dal buffer (512 giri e controllo); scrittura delle
uscite nel modo con l'host; istruzione riscritta intera; 0x0c = 2 prima di 0x14; soglia di M2 come avviso; α in
T_att e bandierine in una riga; fermata del generatore dopo il tempo massimo; C1 con 0x2000 bit 3; righe e fonti
citate; bucket S3 in C2. Rapporto del revisore esterno del giro 1: `gstack/01b-revisore-esterno-giro1.md`.
Nota del giro 1: il revisore esterno ha installato con `apt` i pacchetti `verilator` 5.020 e `iverilog` su questa
macchina, senza chiedere. Questo lavoro usa solo il Verilator v5.054 di `installa.sh`.

## 10. Cosa è stato fatto (21/12/2026, tutto a 0 €)

File (tutti in `lab/rtl-fpga/fase3a/`):
- `banco/`: `prendi_aws.sh` (i 4 file di AWS al commit c0671419, controllati con sha256), `costruisci.sh` (Verilator
  5.054), `piattaforma_finta.cpp` (memoria host, OCL, BAR4, DMA e contatori finti, guasti), `prove.sh` (23 prove);
- `misura/`: `misura.c` (M1-M8), `piattaforma.h`, `atg_registri.h`, `piattaforma_vera.c` (SDK di AWS; compilata e
  collegata qui contro l'SDK al commit fissato; senza FPGA si ferma con "piattaforma non aperta", come deve);
- `aws/`: `tetto.sh` (l'unico posto dei tempi), `lancia.sh`, `sulla_macchina.sh`, `raccogli.sh`, `test_aws_finto.sh`,
  `test_macchina.sh`;
- `conto/`: `otto.py`, `otto.awk`, `prova_otto.sh`; `costo.py` e `costo.awk` leggono `aws/tetto.sh`.

Prove (MISURATO su questa macchina): `banco/prove.sh` 23 su 23; `aws/test_aws_finto.sh` OK (zone senza posto, quota F,
abbonamento, disco, VPC, doppio lancio, prova mai partita, soglie di raccogli.sh ai bordi, riga di controllo);
`aws/test_macchina.sh` OK (caso normale, riprova dopo SLVERR, C1, file diverso dal commit, immagine che non si carica,
bus master che non si accende, due nodi NUMA, secondo freno); `conto/prova_otto.sh` OK (caso fatto a mano, python e awk
uguali, si ferma se manca M3).

Differenze dalla versione 3, nate dalle prove: lettura da buttare quando cambia il numero di letture in volo (senza,
M3 a un solo volo viene 134.294 cicli invece di 134.499); corsa di riscaldamento; M7 dopo le misure PCIM, in una
seconda chiamata, perché il driver si installa dopo; M6 misura anche 4 KB (serve una banda, non una latenza, per
B_mmio); C1 solo se PCIM fallisce, dopo M7 (l'immagine di `cl_sde` è su un'altra shell: si carica per ultima);
opzione `--ocl 0x2000=0x8` di `misura` per accendere il generatore di `cl_sde`; lo user-data porta le impronte e il
commit, i file arrivano da GitHub (il repository è pubblico: `private: false`, controllato il 21/12).

Tempo impiegato contro la stima: la stima della sezione 6 (34,5-40,5 h) era in ore di un ingegnere senior. Il lavoro
fino a qui ha preso circa 1 h 30 min di orologio (12:07-13:35 UTC, dai commit), quindi molto fuori dal ±30%. Per la
regola del progetto il codice si rivede da capo: lo fanno la skill gstack `review` completa con tutti gli specialisti e
il revisore esterno nuovo, sui file e non sulle mie conclusioni (sezione 9 e `gstack/`).

### Giro 3 (21/12/2026): revisione del codice e correzioni

Skill gstack `review` completa con tutti gli specialisti (`gstack/03-review-giro3.md`): 0 CRITICI, 2 ALTI, 1 MEDIO,
4 BASSI, tutti con la prova. Revisore esterno nuovo (`gstack/03b-revisore-esterno-giro3.md`): NON PULITO, 0 CRITICI,
3 ALTI, 1 BASSO. Correzioni, ognuna con la sua prova:
- strumenti dell'SDK non utilizzabili senza installazione (ALTO, tutti e due): `sulla_macchina.sh` mette nel PATH la
  cartella degli strumenti, `LD_LIBRARY_PATH` su `lib/so` e `FNX_CLI`, e controlla gli strumenti prima di usarli. Prova
  con gli strumenti veri in `test_macchina.sh` (qui rispondono "pci-device-missing", codice 20, come devono senza FPGA)
  e con strumenti rotti (ERRORE, nessuna immagine toccata);
- la prova dell'indirizzo fisico non fermava le misure (ALTO, gstack): ora è nel riscaldamento e, se fallisce, nessun
  numero di M1-M5 (nuova prova in `prove.sh` con l'indirizzo sbagliato di 2 MiB);
- il conto usava righe di tentativi falliti e python e awk prendevano righe diverse (ALTO esterno, MEDIO gstack): i
  due modi usano solo le chiamate finite con `errori=0`, e l'ultima buona; prova in `prova_otto.sh` nei due ordini;
- nessun freno fuori dalla macchina (ALTO esterno): allarme CloudWatch che la termina (sezione 4);
- bassi: `raccogli.sh` non lascia più file in /tmp; C1 provato con un generatore che risponde (piattaforma finta in
  modo `cl_sde`, nuove prove in `prove.sh`, 22 su 22); "LW + 3"; descrizione di M4; ordine nel commento di `misura.c`.
- aperti chiusi senza revisione: `sfence` prima della rilettura di BAR4 (in `piattaforma_vera.c`); sulla macchina
  `misura` si compila senza `-Werror` (gcc 8.5 di Rocky 8 può avere avvisi diversi; qui resta `-Werror`); i comandi
  per Mirco usano lo SHA intero del commit. Restano aperti, e si chiudono solo con la corsa o con la fase 4: L_w è la
  conferma locale della shell, non l'arrivo in memoria (dentro T_att); `numactl` con le pagine grandi su due nodi
  (atteso un nodo solo sulla f2.6xlarge).

### Giro 4 (21/12/2026)

Skill gstack `review` completa (`gstack/04-review-giro4.md`): 0 CRITICI, 1 ALTO, 1 MEDIO, 3 BASSI. Revisore esterno
nuovo (`gstack/04b-revisore-esterno-giro4.md`): NON PULITO, 0 CRITICI, 2 ALTI. Corretti, ognuno con una prova nuova in
`aws/test_aws_finto.sh` o `aws/test_macchina.sh` (le prove nuove falliscono con gli script del giro 3 e passano ora):
- `raccogli.sh` prendeva `FNX|FINE_MISURA` per la fine della prova e terminava la macchina mentre misurava (ALTO
  esterno): ora cerca `FNX|FINE|`;
- l'allarme veniva cancellato anche se la terminazione falliva (ALTO, tutti e due): `lancia.sh` e `raccogli.sh` lo
  tolgono solo con lo stato `terminated` letto da AWS;
- nel piano C1 il conto con l'host non si faceva (MEDIO gstack): M8 e M6 in una chiamata a parte; provato con la
  console del caso C1 di `test_macchina.sh` (la finta fa `cl_sde`) data a `conto/otto.py`;
- bassi del piano: "− b(n)", "22 prove", sezione 8 con quello che la corsa crea nell'account;
- aperto chiuso: senza il permesso di leggere i ruoli IAM, `lancia.sh` prova a creare il ruolo e accetta "has been
  taken" (il ruolo c'è già).
Restano aperti, e si chiudono solo con la corsa: l'ora vera a cui scatta l'allarme (atteso 120-136 min); per quanto
la console resta leggibile dopo la cancellazione (per questo la macchina aspetta 15 min dopo `FNX|FINE|`); il
`awready` basso della shell vera sul generatore; R6.

### Giro 5 (21/12/2026): PULITO

Skill gstack `review` completa (`gstack/05-review-giro5.md`): 0 CRITICI, 0 ALTI, 0 MEDI, 4 BASSI. Revisore esterno
nuovo (`gstack/05b-revisore-esterno-giro5.md`): **PULITO**, 0 CRITICI, 0 ALTI, 0 MEDI, 2 BASSI. Bassi corretti:
`otto.awk` prendeva per M4 il minimo di tutte le chiamate buone invece dell'ultima (prova nuova in `prova_otto.sh`);
L_w sotto zero ora va a 0 nei due modi (`otto.py` lo scrive con un avviso, `otto.awk` stampa solo i t_x); con due nodi NUMA l'immagine si ricarica prima della chiamata
sull'altro nodo; descrizione di M2 e numero di campioni di M5 nel piano; commento sull'ordine in `misura.c`. Aperti
chiusi senza spesa: `git sparse-checkout set --cone` (serve git 2.35 o più nuovo; Rocky 8.10 ha git 2.43, RIPORTATO dal revisore del giro 6 sul mirror di Rocky 8 AppStream; quello dell'immagine si vede solo accendendola, e se il clone fallisce la macchina lo dice con `FNX|ERRORE|aws-fpga non scaricato` e si spegne); M7 guarda che
l'HBM sia pronta, come M6 (prova nuova in `prove.sh`, 23 su 23); `raccogli.sh` non sovrascrive la console salvata con
"None". Lasciato com'è, con il motivo: se lo stato della macchina non si legge più (cancellata da tempo), `raccogli.sh`
non cancella l'allarme; il controllo finale lo conta e l'allarme su una macchina che non c'è non fa niente e non costa
nei primi 10. Queste ultime correzioni vanno a un revisore nuovo prima della corsa (giro 6, solo sulle correzioni).

### Giro 6 (21/12/2026): PULITO

Solo sulle correzioni del giro 5. Skill gstack `review` completa (`gstack/06-review-giro6.md`): 0 CRITICI, 0 ALTI,
0 MEDI, 4 BASSI. Revisore esterno nuovo (`gstack/06b-revisore-esterno-giro6.md`): **PULITO**, 0 CRITICI, 0 ALTI, 0 MEDI,
2 BASSI. Tutte e due hanno rimesso il codice vecchio in una copia e visto fallire le prove nuove. Bassi: due frasi del
piano (avviso di L_w solo in `otto.py`; `--cone` chiede git 2.35) corrette qui; un `sed` che non cambiava niente tolto
da `prova_otto.sh`. Due prove mancano nel repository, scritte con il motivo: la ricarica dell'immagine prima della
chiamata sull'altro nodo NUMA e la console "None" in `raccogli.sh` sono state provate dai due revisori con varianti
dei test (rapporti del giro 6), e la f2.6xlarge ha un nodo solo (STIMATO), quindi il primo ramo non è atteso nella corsa.

### Giro 7 (21/12/2026): PULITO

Solo sulle due frasi e sulla riga del giro 6. Skill gstack `review` completa (`gstack/07-review-giro7.md`): 0 CRITICI,
0 ALTI, 0 MEDI, 1 BASSO. Revisore esterno nuovo (`gstack/07b-revisore-esterno-giro7.md`): **PULITO**, 1 BASSO. I due
bassi restano scritti qui, con il motivo, senza un altro giro: (1) con git 2.26-2.34 `--cone` non dà errore ma il
checkout perde i file in cima, e la macchina si ferma con `FNX|ERRORE|strumenti SDK non compilati` invece di "aws-fpga
non scaricato": la fine è la stessa (si spegne, niente numeri sbagliati) e l'immagine ha git 2.43; (2) il caso 2d di
`prova_otto.sh` controlla l'avviso e che i due modi diano lo stesso numero, non il numero: il conto a mano con L_w = 0
(6,87-16,28 µs) l'ha rifatto il revisore esterno.

Totale della revisione del codice: 5 giri (3-7) dopo i 2 del piano. Rilievi provati per giro: giro 3 5 ALTI, 1 MEDIO,
5 BASSI; giro 4 2 ALTI (uno trovato da tutti e due), 1 MEDIO, 3 BASSI; giro 5 0 ALTI, 6 BASSI; giro 6 0 ALTI, 6 BASSI;
giro 7 0 ALTI, 2 BASSI. Esito dell'ultimo giro: pulito per tutti e due. Nota sulla skill: in questa sessione gli
specialisti di gstack sono stati applicati uno dopo l'altro da una sola istanza (niente sotto-agenti) e la seconda
opinione della skill (Codex) non è installata: la seconda opinione è il revisore esterno, un'istanza nuova a ogni giro.

## 11. La corsa (21/12/2026)

Fatta da Mirco alle 15:10 UTC, dopo il suo sì. Numeri e conto a 8 FPGA: `lab/rtl-fpga/fase3a/RISULTATI.md`; righe
grezze: `lab/rtl-fpga/fase3a/risultati/corsa-21-12.txt`. Dopo la revisione dei risultati (`gstack/08*`) il conto stampa anche il modo con l'host con una
barriera ad attesa attiva (1 e 2 µs, STIMATO; `banco/barriera.c` misura la barriera sulla macchina di sviluppo), il
caso pesante con i p99 e, dopo il giro 2, il t_x di lr10 con i byte stimati (R5, righe `lr10`).
