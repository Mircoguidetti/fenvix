# Piano: l'innesto dello scambio PCIM, la parte che non dipende dalla sintesi (23/12/2026)

Lavoro: `/mnt/project-files/lavori-lanciabili/sera-23-12/LAVORI-LANCIABILI-23-12-SERA.md`, punto 3. Contratto da rispettare: `docs/rtl-fpga/scambio-pcim/SCAMBIO.md`. Elenco di partenza: `RISULTATI-scambio.md` §6, punti 3, 4, 5 e 6.
Codice, in inglese: `lab/rtl-fpga/exchange-shell/`. Costo: 0 €. Le scelte sono "decise da Claude, da rivedere". Etichette: MISURATO, STIMATO, DICHIARATO, RIPORTATO.

**Che cosa si fa:** i due pezzi che servono uguali con la v4 e con la strada B. (a) Il programma host che trova le FPGA, le spegne, prepara la memoria e le collega. (b) Un modulo che avvolge `fnxs_scambio` e ha le porte della shell di AWS.
**Che cosa non si fa:** collegare il modulo al core e alla CL, il bit di `rst` dei core (§6 punto 2), niente AWS, niente spese. Non si toccano `fase3/`, `core-v4-shell/`, `scambio-pcim/`, `CL.md`.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato (lettura, 23/12):** SDK di AWS al commit c0671419 (`fpga_dma_mem.c`, `fpga_pci.c`, `fpga_mgmt.h`), spec della shell r. 204-304, ERRATA, `cl_pcim_mstr.sv`, `cl_ports.vh` r. 62-107; `fnxs_host.h`, `fnxs_scambio.sv`, i ponti OCL di `fase3/rtl/fnx_cl.sv` e `core-v4-shell/rtl/fnx4_cl.sv`.
- **Cercato se esiste già** (`git grep` di `fpga_dma_mem_map`, `hugetlbfs`, `setpci`, `register_slice`, `cl_sh_pcim` in `lab/` e `docs/`, `git log`): solo `fase3a/misura/piattaforma_vera.c` e `fase3/host/`, con una pagina grande senza file. Niente da riusare così com'è.
- **NON verificabile qui:** la shell vera, il clock, l'ordine fra scritture e letture dell'OCL nella shell. Serve la F2, che è una spesa.

## 1. Tre fatti trovati leggendo l'SDK, che cambiano il disegno
1. `fpga_dma_mem_map` **scrive 4 byte a zero all'inizio del file** (`fpga_dma_mem.c`, `map_page`). In un file che c'era già lì c'è l'inizio di un anello: se una FPGA è ancora accesa, la memoria cambia sotto i suoi occhi. Quindi le FPGA si spengono **prima** di aprire i file, come vuole la regola 8.
2. Dà l'indirizzo fisico **della sola prima pagina**, e senza permessi dà 0 senza dire errore. Quindi: un file per lettore, da una pagina di 2 MiB; `A` al più 11 (con A = 12 la zona è 4 MiB, due pagine non vicine); indirizzo 0 o non allineato a 2 MiB = errore nostro.
3. Mappa sempre dall'inizio del file: niente file unico con dentro tutte le zone.

## 2. Parte host: `host/exchange_platform.{h,c}` (C11)
`xs_open` fa tutto in un ordine solo, così chi la usa non può sbagliarlo:

| Passo | Cosa | Perché |
| --- | --- | --- |
| 1 | lucchetto `flock` su `/run/fnx-exchange.lock` | due programmi host insieme: il secondo spegnerebbe le FPGA del primo. Se il programma cade il lucchetto si libera da solo. Percorso del lucchetto, cartella dei file e cartella di sysfs sono campi di `xs_config`, con questi valori di partenza: le prove ne usano altri |
| 2 | elenco delle FPGA della macchina con `fpga_pci_get_all_slot_specs`; per ognuna: stato dell'immagine (`fpga_mgmt_describe_local_image`), BAR0, registro di identità dello scambio | **Un errore dell'elenco, o dello stato di una FPGA dell'elenco, ferma tutto;** uno slot fuori dall'elenco non c'è. Chiedere lo stato di uno slot vuoto non basta: l'SDK dà 20 o 25 sia per uno slot vuoto sia per una FPGA che c'è e non si legge (misurato nel giro 2). Se chi chiama dice quante FPGA ha la macchina, un numero diverso è un errore: una FPGA sparita del tutto dal bus PCI non è nemmeno nell'elenco. Poi: caricata (`LOADED`) e risponde "FNXS": è della lista. Pulita (`CLEARED`): non c'è. Caricata con altra identità: non ha il modulo, si salta. **Tutti 1, o uno qualunque degli altri cinque stati (`BUSY`, `NOT_PROGRAMMED`, `CACHING_AFI`, `LOADING_RL`, `LOAD_FAILED`): errore** con lo slot e lo stato, perché non si può dire che sia ferma. Trovate meno di quelle chieste: errore suo, con i due numeri |
| 3 | `fnxs_spegni` su **tutte** quelle della lista | regola 8 |
| 4 | file `ring-<slot>` e `ring-host` in una cartella hugetlbfs, solo per chi serve; controllo che sia davvero hugetlbfs con pagine da 2 MiB; `fpga_dma_mem_map` | i file restano al loro posto se il programma cade |
| 5 | ogni file nella memoria del processore della FPGA che lo **legge** (`set_mempolicy` preferita, `numa_node` da sysfs); dove è finito davvero si scrive in un campo | contratto §3. Preferita e non obbligata: con pagine finite su quel nodo si va sull'altro, più lento ma giusto. `numa_node` uguale a −1 vuol dire che non si sa: nessuna preferenza (torna quella del programma), si va avanti e lo si scrive nel campo. `ring-host` lo legge l'host: va sul processore dove gira il programma in quel momento. Un file che c'era già non si sposta: per spostarlo si cancella a mano, con tutte le FPGA spente |
| 6 | bus master: bit 2 del registro 4 della configurazione PCI, scritto dal file `config` di sysfs, riletto. Il bit 1 (memoria) si accende nello stesso modo **prima** della prima lettura del passo 2, perché senza quello BAR0 non risponde | è quello che fa `setpci`, senza un programma in più. Si accende solo il bit che serve: `4.w=6` cancellava gli altri |

Poi chi chiama fa `rst` dei core, `fnxs_accendi`, caricamento (regola 7 punto 6: sono del programma host, non di questo pezzo). `xs_close` spegne tutte; se una non si ferma lo dice; stacca; **i file non li cancella mai**. **Per ricaricare un'AFI: `xs_close` prima del caricamento, anche se dice −1, e `xs_open` dopo.** Il caricamento può spegnere il bus master e togliere per un momento il dispositivo PCI: il BAR0 mappato prima non vale più, e toccarlo può far cadere il programma.
Le tre funzioni di `fnxs_piattaforma`: `leggi` e `scrivi` = `fpga_pci_peek`/`poke` a 0x200 + 4 × registro, sullo slot giusto; una lettura fallita vale `0xFFFFFFFF`, che `fnxs_host.h` già tratta come "non ferma". `aspetta_us` aspetta **almeno** quel tempo. Dopo ogni scrittura del registro 2 si fa una lettura a vuoto: se la shell facesse passare una lettura davanti a una scrittura, lo stato letto dopo è comunque quello nuovo quasi sempre (non è una garanzia: §7).

Le FPGA scambio le numera nell'ordine degli slot; quelle usate sono le prime n della lista.

`host/prepare_machine.sh`: riserva le pagine grandi per ogni nodo e monta hugetlbfs. Lo lancia chi accende la macchina, come la 3a.

## 3. Il modulo: `rtl/exchange_shell.sv`
```
shell OCL ──► exchange_ocl_tap ──┬─ 0x200-0x3FF ─► registri di fnxs_scambio
                                 └─ il resto ────► OCL della CL di oggi (fnx_cl), senza cambiarla
core ◄──────► fnxs_scambio ──► exchange_skid × 5 canali ──► cl_sh_pcim_* / sh_cl_pcim_*, segnali fissi a 0
```
- **Il rubinetto dell'OCL sta davanti alla CL,** così `fnx_cl.sv` e `fnx4_cl.sv` non cambiano di una riga e il pezzo vale con tutte e due le strade. Una transazione alla volta: **quando una lettura viene presa (`ARREADY`) aspetta le scritture che si sono già presentate, quel ciclo compreso, anche se ne è arrivata solo metà** (al più due), e quelle che si presentano dopo aspettano lei. Una lettura tenuta ferma dietro un'altra lettura non è ancora presa. Così un fiume di scritture non la ferma. Quello che è per la CL passa uguale, risposta compresa.
- **Registri:** 0x200 + 4 × `c_addr`, 104 registri fino a 0x39C; da 0x3A0 a 0x3FC legge 0. Una scrittura con `WSTRB` non pieno non fa niente. È una **proposta**: la conferma chi tiene `CL.md`.
- **Registro AXI in mezzo:** un nostro modulo di due posti per canale, con tutte le uscite e tutti i `ready` da registro, una riga per ciclo. AWS usa `axi_register_slice`, un pezzo Xilinx che qui non c'è (`fase3a/banco/prove.sh` r. 35). Con il nostro, quello che si simula è quello che si sintetizza. Se al clock serve quello di Xilinx si cambia un file solo.
- **Segnali fissi a 0:** `awuser`, `aruser`, `wuser`, `wid`, `awcache`, `awlock`, `awprot`, `awqos` e gli stessi di `ar`. Fonti: la ERRATA per lock, memoria, protezione e QoS; il commento di AWS in `cl_dram_hbm_dma.sv` r. 278 per `awuser` e `aruser`. Per `wuser` e `wid` AWS non scrive niente (cercato nei documenti e negli esempi al commit c0671419): 0 è una scelta nostra.
- **Bit 2 del registro 3 (`niente`):** dietro il registro AXI vuol dire "dato al registro", non più "alzato sulla shell". Il contratto non ci si appoggia (il trasporto vuoto lo dicono i crediti). Si scrive nei risultati, con la riga di `SCAMBIO.md` (§5, registro 3) che il suo padrone dovrà aggiornare.

## 4. Prove

| # | Prova | Cosa prende | Dove |
| --- | --- | --- | --- |
| 0 | le 271 prove "core v4 vero" dello scambio, com'è, con il core di oggi (commit 86e3ac6a). `FNXS_CARTELLA` fuori dal repository | il core cambiato dopo la chiusura dello scambio | qui. **Fatta: 271 programmi, 0 sbagliati, 78 s (MISURATO, 23/12)** |
| 0b | **le stesse 271 con il core configurato come nella CL: `HR` = 1 e `DT` = 2** (`fnx4_per_cl.sv` r. 21 e 57), senza ancora il modulo nuovo. Con `HR` = 1 la porta dell'host risponde 6 cicli dopo, e il banco com'è si ferma: copia del banco che aspetta `h_ack`, tiene `h_req` a 0 dalla partenza e non guarda `o_stato` prima che l'avvio sia arrivato | la configurazione vera, che il banco dello scambio non prova mai | qui, circa 5 min |
| 1 | `verilator --lint-only -Wall`; top con `cl_ports.vh` di AWS e `fnx_cl` della fase 3 | porte e larghezze | qui, 1 min |
| 2 | rubinetto OCL: padrone AXI-Lite a caso (dato prima dell'indirizzo e viceversa, attese a caso) e una CL finta con ritardi a caso; bordi 0x1FC, 0x200, 0x3FC, 0x400; e la `fnx_cl` vera di 2 × 2 core dietro tutto `exchange_shell` | scritture perse o doppie, risposte scambiate, letture che passano davanti, letture che non passano mai con scritture continue | qui, 2 min |
| 3 | registro AXI: ordine, niente perso, una riga per ciclo, fermo finché `ready` non arriva | | qui, 1 min |
| 4 | **il banco dello scambio attraverso il modulo:** le famiglie a caso e i 43 casi diretti di `scambio-pcim/banco`, con i registri passati dall'OCL. Il banco si copia al momento e si cambiano poche righe, ognuna deve esserci una volta sola: il file di là non si tocca. I cambi sono di tre tipi, 11 sostituzioni in tutto (`tests/patches.py`): i registri passano dall'OCL; `acceso` e `fermo` si guardano a ogni ciclo con una sonda, e `niente` **si controlla ancora**, ma sulle porte prima del registro AXI, dove il contratto lo definisce; il caso 25 (registro 23) ammette i cicli in più di una lettura dall'OCL, misurati | tutto quello che il modulo potrebbe rompere, con l'arbitro del bus sulle porte della shell | qui, circa 15 min |
| 5 | **core v4 veri con `HR` = 1 e `DT` = 2, il modulo e il programma host vero sopra un SDK finto** (i 271 programmi). Ogni processo ha il suo lucchetto e la sua cartella; l'host che cade chiude i descrittori senza passare da `xs_close` | la catena intera: C, OCL, scambio, core | qui, circa 10 min |
| 6 | durata con il registro in mezzo, accanto a 791-819 e 644-661 | quanto costano i cicli in più | qui, 1 min |
| 7 | host da solo, SDK finto: ogni riga della tabella del §2, ogni errore, programma ucciso in mezzo e fatto ripartire, due programmi insieme, FPGA non usata rimasta accesa, ordine spegni → file, FPGA chieste più di quelle trovate, ricarica dell'AFI. Lo slot vuoto si prova con il **vero** `fpga_pci_sysfs.c` su una cartella finta, non con quello che immaginiamo noi; con ASan e UBSan, e compilato con i file veri dell'SDK | | qui, 1 min |
| 8 | **pagine grandi vere**, SDK vero (`fpga_dma_mem.c` com'è): il file resta dopo un `kill -9`, con gli stessi dati e lo stesso indirizzo fisico; hugetlbfs riconosciuto; pagine finite = errore pulito; senza permessi = errore. La macchina la prepara `prepare_machine.sh`, e i suoi guasti e quelli del controllo di hugetlbfs si provano lì | l'unica parte di (a) che un finto non può provare | **GitHub Actions**, 3 min |
| 9 | un guasto alla volta in ogni file nostro: almeno una prova se ne accorge | prove che non provano niente | qui, 15-30 min; quelli della prova 8 su GitHub |

### Dove girano (regola di Mirco del 23/12)
- **Prove 0-7 e 9: contenitore di Claude.** Gli strumenti sono già qui; su GitHub si aggiungono circa 5 minuti di installazione per macchina, più di quello che si risparmia. Memoria sotto 2 GB per processo (MISURATO dello scambio), su 15. Risultati in cicli e in passa / non passa: uguali ovunque con Verilator 5.054.
- **Prova 8: GitHub Actions,** macchina standard gratuita (il repository è pubblico). Qui non si può: le pagine grandi sono 0 e per riservarle si scrive in `/proc/sys`, che `CLAUDE.md` vieta senza un sì. GitHub lo permette la regola di Mirco del 23/12 "DOVE GIRA IL LAVORO" (istruzioni del progetto, non in `CLAUDE.md`): "Quando il piano sceglie GitHub, questa regola prevale su CLAUDE.md dove vieta i push che fanno partire Actions". Un file solo, `.github/workflows/exchange-shell.yml`, che parte solo per `lab/rtl-fpga/exchange-shell/host/` e la sua prova; risultati dalle righe stampate. Non misura tempi.

## 5. Stima e piano B

| Parte | g | Motivo | Piano B |
| --- | --- | --- | --- |
| modulo (rubinetto, registro, unione) | 0,25 | tre file corti; la parte difficile è già in `fnxs_scambio` | `axi_register_slice` di Xilinx; porta dei registri dentro la CL |
| host | 0,25 | circa 300 righe di C | un file da 1 GiB con una pagina da 1 GiB, se servisse A sopra 11 |
| prove e guasti | 0,35 | il banco grosso c'è già | |
| gstack e revisore | 0,15 | | |
| **Totale** | **1** | 1 dei 2 giorni dell'innesto | se il PCIM non va sulla F2, l'host sposta i lotti (`PROGETTO-scambio.md` §6) e questi pezzi si buttano |

## 6. Che cosa resta per dopo la sintesi
Collegare `exchange_shell` alle porte del core scelto, mettere il bit di `rst` dei core, dare la mappa dei registri a `CL.md`, sintetizzare. Nei risultati ci sarà l'elenco esatto dei fili.

## 7. Limiti dichiarati
- Tutto con SDK finto o Verilator, tranne la prova 8. Sulla F2 vera niente.
- Se la shell facesse arrivare al modulo una lettura prima di una scrittura spedita prima, `fnxs_accendi` potrebbe dire −1 su una FPGA sana: si riprova, non si perde niente.
- Il kernel può spostare una pagina grande a mano (`migrate_pages`, memoria tolta a caldo); da solo non lo fa. È la stessa ipotesi di ogni programma che dà indirizzi fisici a una scheda.
- Se la CL di dietro non risponde sull'OCL, anche i registri dello scambio aspettano: è un guasto della CL, e la cura è la stessa (ricaricare l'AFI).

- Una FPGA sparita del tutto dal bus PCI non si vede dal programma: per questo si può dire quante devono essercene.

## 8. Revisione
Un giro = skill gstack e un revisore esterno nuovo (altra istanza di Claude, solo file e domanda; Codex non è installato). Rapporti in `gstack/`.

| Giro | Skill | Revisore esterno | Dopo |
| --- | --- | --- | --- |
| 1 | `plan-eng-review`: 0 / 1 / 1 / 3 NON PULITO (`gstack/01`) | 0 / 0 / 1 / 4 PULITO (`gstack/01b`) | corretti tutti (6 diversi): prova 0b con `HR` e `DT` della CL, le tre righe del banco che cambiano scritte una per una, cartella dei file costruiti, i sette stati dell'immagine, fonti dei segnali a 0, bit di memoria prima della prima lettura |
| 2 | `plan-eng-review`: 0 / 0 / 1 / 3 NON PULITO (`gstack/02`) | 0 / 0 / 0 / 4 PULITO (`gstack/02b`) | corretti tutti: elenco delle FPGA prima dello stato, `h_req` a 0 nel banco, percorsi come campi, `prepare_machine.sh` nella prova 8, lettura che non resta mai ferma, ricarica dell'AFI, FPGA chieste e non trovate, posto di `ring-host` |
| 3 | `plan-eng-review`: 0 / 0 / 0 / 1 PULITO (`gstack/03`) | 0 / 0 / 1 / 3 NON PULITO (`gstack/03b`) | corretti tutti: ricarica dell'AFI nell'ordine giusto (nel finto il BAR0 di prima adesso non vale più, così l'ordine sbagliato fa fallire la prova), file con il nome dello slot, `numa_node` −1, numero dei cambi al banco. La rilettura di queste correzioni è nel giro sul codice, che ha come bersaglio anche il piano |
| 4: codice, piano e risultati | `review` completa con tutti gli specialisti: 0 / 0 / 1 / 6 NON PULITO (`gstack/04`) | 0 / 0 / 0 / 4 PULITO (`gstack/04b`) | corretti tutti (8 diversi): la CL della fase 3 adesso sta dietro tutto `exchange_shell` e non solo dietro il rubinetto, con 5 guasti nuovi sui suoi fili; nodo sconosciuto = preferenza del programma, con la sua prova; 5 guasti che non si compilavano riscritti e 1 nuovo; un tempo massimo per ogni caso dell'host; file di lucchetto nella cartella della prova; tre righe in più nei documenti |
| 5: codice, piano e risultati | `review` completa con tutti gli specialisti: 0 / 0 / 0 / 6 PULITO (`gstack/05`) | 0 / 0 / 0 / 2 PULITO (`gstack/05b`) | puliti tutti e due, solo bassi: corretti tutti (6 diversi) e rifatte le prove automatiche. Riguardano solo prove, commenti e documenti: il modulo e la parte host non sono cambiati. La prova della CL adesso prende le risposte quando vuole e controlla `WSTRB`; quella dell'host conta i file aperti nel sistema; 7 guasti in più |
