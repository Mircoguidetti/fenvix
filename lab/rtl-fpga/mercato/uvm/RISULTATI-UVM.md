# Prova UVM a 0 € (punto 5): un banco UVM pubblico gira con Verilator così com'è?

Data: 18/12/2026. Macchina: questo contenitore. Costo: 0 €.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (MISURATO):** il banco UVM della UART di OpenTitan (commit `77efd231dc925f61f449cf517f8a46563731aba5`)
  **non compila** con Verilator 5.054, né con UVM 1.2 né con UVM 2020.3.1, senza toccare i suoi file.
  L'impianto della prova funziona: l'esempio UVM pubblico di Antmicro compila e gira con 0 errori UVM e lo scoreboard
  fa 10 confronti uguali (con il risolutore z3 nel PATH, come chiede il suo README; corretto il 19/12: fino ad allora la
  corsa era senza z3, `randomize()` falliva senza errori UVM (solo un avviso di Verilator), lo scoreboard non confrontava nulla e la corsa finiva
  con 141 in 11 lanci su 40 fatti 8 alla volta, 0 su 20 uno dopo l'altro; i conteggi di OpenTitan non cambiano).
- **Verificato (MISURATO), solo come diagnosi:** correggendo a mano 8 file di OpenTitan in modo equivalente, ci si ferma
  su un limite di Verilator (parametro di tipo ereditato dalla classe base usato in un metodo scritto fuori dalla classe)
  che poi produce errori interni dentro la libreria UVM. Il modello compare in 127 file di OpenTitan.
- **NON verificato:** CORE-V-VERIF (il compito dice "OpenTitan o CORE-V-VERIF": ne ho provato uno). Altre versioni di
  Verilator. Quanto lavoro servirebbe per far girare tutto il banco (non l'ho misurato: mi sono fermato al primo limite
  di Verilator, dopo circa 1 ora di diagnosi). La copia di UVM 1.2 usata viene da un mirror su GitHub (gchinna/uvm-1.2),
  non confrontata con l'originale di Accellera perché accellera.org non è raggiungibile da questa macchina.

## Risposta in breve

**No.** Un banco UVM vero e grande (OpenTitan) non compila con Verilator così com'è. Si ferma su 3 errori di sintassi
(`automatic` nei prototipi di metodo) e, superati quelli a mano, su un errore interno di Verilator. Quindi un'azienda
del gruppo C (UVM con simulatore a pagamento) **oggi non può** portare il suo banco UVM su Verilator, e quindi neanche su
di noi finché la fase 5 non porta UVM, senza riscrivere parti del banco. Questo concorda con le fonti:
- Antmicro, 28/10/2025: Verilator compila UVM 2017 senza patch, su esempi piccoli; UVM 2020 è fra i lavori futuri
  (RIPORTATO, https://antmicro.com/blog/2025/10/support-for-upstream-uvm-2017-in-verilator/).
- PlanV (Y. Wang), DVCon Europe 2025, "Advancing Open-Source Verification: Enabling Full Randomization in Verilator":
  3 banchi UVM provati in Verilator, 1 passa, 1 si ferma nella compilazione (interfacce virtuali), 1 nella corsa
  (RIPORTATO, https://dvcon-proceedings.org/wp-content/uploads/DVConEU_2025_paper_107.pdf).

## Versioni usate (tutte prese così come sono)

| Cosa | Da dove | Commit |
|---|---|---|
| Verilator 5.054 | `lab/rtl-fpga/installa.sh` | rilascio 2026-11-01 |
| OpenTitan (solo le cartelle che servono) | github.com/lowRISC/opentitan | 77efd231dc925f61f449cf517f8a46563731aba5 (18/12/2026) |
| UVM 1.2 (copia del pacchetto Accellera) | github.com/gchinna/uvm-1.2 | a3cb91138ffdf73e76cdc022905ab589247d0632 |
| UVM 2020.3.1 (Accellera ufficiale) | github.com/accellera-official/uvm-core | 78c06547a2a0a29b3dc9dcafae62b75b2ff61544 |
| UVM 2020.3.2 per Verilator | github.com/chipsalliance/uvm-verilator | 5d72b6618acfddece7f09382a032ccbc05862fdc |
| Esempio UVM di controllo | github.com/antmicro/verilator-uvm-example | e2c9b49ab9a99298190dd1fb580bd59e2c0a7dd8 |
| Pacchetti Python (solo per regtool) | pypi, `--only-binary :all:`, versioni fisse in `prepara.sh` | |

OpenTitan dichiara `tool: vcs` per questo banco (`hw/ip/uart/dv/uart_sim_cfg.hjson`, riga 15): il banco è scritto
per un simulatore a pagamento. È proprio il caso del gruppo C.

## Come rifarla

```
bash prepara.sh /home/claude/uvmprova     # scarica, genera i file RAL/CSR con regtool, costruisce uart_abs.f
bash esegui.sh  /home/claude/uvmprova     # compila tutto; riassunti in log/
```
- Con un altro Verilator (aggiunto il 19/12 per `PIANO-v4.md`, U5c parte 1): `LOG=/cartella/nuova FNX_VERILATOR_DIR=/cartella/bin bash esegui.sh ...`;
  la cartella va davanti nel PATH dopo `ambiente.sh` e la versione usata finisce in `versione.txt` dentro `LOG`; senza
  `LOG` i riassunti di Verilator 5.054 in `log/` verrebbero sovrascritti. (Il nome non è `VERILATOR_BIN`, che Verilator
  legge già come nome del suo programma.)
- `elenco_file.py` legge i file `.core` di FuseSoC di OpenTitan e dà la lista dei file nell'ordine delle dipendenze
  (FuseSoC non è installato; il risolvitore è mio, i `.core` non sono toccati). I due file che FuseSoC fa con i suoi
  "generator" (`uart_ral_pkg.sv` e `uart_csr_assert_fpv.sv`) li genera `util/regtool.py` di OpenTitan, non modificato.
- `prova1.sh` lancia Verilator con: `--binary --timing`, `+define+UVM_NO_DPI` (come l'esempio di Antmicro),
  `-Wno-fatal -Wno-lint -Wno-style`.
- Rifatta da zero in una cartella nuova (`/home/claude/uvmprova2`) il 18/12/2026: stessa lista di file (confronto con
  `diff`: uguale), stessi file generati, stessi conteggi di errori (29, 26, 3, 33) e stesso esito dell'esempio di controllo.

## Risultati (MISURATO)

| Prova | UVM | Opzioni | Esito | Riassunto |
|---|---|---|---|---|
| controllo: esempio Antmicro | 2020.3.1 | comando del suo README | compila e gira: UVM_ERROR 0, UVM_FATAL 0, 10 confronti dello scoreboard, 0 diversi (con z3, 19/12) | `log/obj_ex_run.txt` |
| OpenTitan UART così com'è | 2020.3.1 | nessuna | 29 errori | `log/obj_core.txt` |
| OpenTitan UART così com'è | 1.2 | nessuna | 26 errori | `log/obj_12a.txt` |
| OpenTitan UART così com'è | 1.2 | `-UVERILATOR` | **3 errori di sintassi** | `log/obj_12b.txt` |
| diagnosi (8 file corretti a mano) | 2020.3.2 (uvm-verilator) | `-UVERILATOR +define+UVM +define+INC_ASSERT` | 33 errori, causa unica | `log/obj_v1.txt` |

Cosa dicono gli errori:
1. **Con UVM 2020.3.1:** OpenTitan usa la macro interna `m_uvm_get_type_name_func`, che esiste in UVM 1.2 e non in UVM
   2020 (`dv_base_reg_block.sv:7`). OpenTitan è scritto per UVM 1.2; il supporto di Verilator dichiarato da Antmicro è per UVM 2017.
2. **`ifndef VERILATOR`** (`clk_rst_if.sv:20`): quando il compilatore è Verilator, il file salta l'inclusione delle macro di
   OpenTitan e di UVM (il banco UVM non è pensato per Verilator: lì OpenTitan usa Verilator solo per i test senza UVM).
   Da qui 23 errori a cascata. Togliendo la definizione `VERILATOR` dalla riga di comando (`-UVERILATOR`) restano 3 errori.
3. **I 3 errori che restano** sono di sintassi: Verilator 5.054 non accetta `automatic` nei prototipi di metodo
   (`extern function automatic ...` in `tl_seq_item.sv:190`, `pure virtual task automatic ...` in
   `sec_cm_base_if_proxy.sv:21-22`). OpenTitan fa girare questo banco con VCS (`tool: vcs`), che quindi lo accetta;
   per lo standard non è permesso: slang dà "lifetime specifier is not allowed on prototype declaration" (prova del
   18/12 su un esempio, `../guscio-slang/automatic_prototipo.sv`). Il cliente li correggerebbe in pochi minuti; gli
   errori che vengono dopo (diagnosi qui sotto) restano.

Diagnosi (NON "così com'è"; serve solo a capire quanto è lontano): le copie corrette sono in `diag1-diff/` (8 diff, stato
finale). Passi fatti a mano, in ordine; i registri intermedi `log/obj_12c.txt` ... `log/obj_12g.txt` sono riassunti
scritti a mano durante la diagnosi e **non li rifà nessuno script**: i diff sono cambiati da un passo all'altro, quindi
solo lo stato finale (`log/obj_v1.txt`) si rifà con `esegui.sh`. I riassunti di `esegui.sh` (`obj_ex_run`, `obj_core`,
`obj_12a`, `obj_12b`, `obj_v1`) sono stati rigenerati con lo script il 18/12/2026 (percorsi assoluti, con il conteggio;
`obj_ex_run` rifatto il 19/12 con z3, gli altri quattro rifatti il 19/12 sono uguali tolti percorso e secondi):
- tolto `automatic` dai prototipi → appaiono errori su macro di OpenTitan che dvsim definisce (`+define+UVM` in
  `hw/dv/tools/dvsim/common_sim_cfg.hjson`); aggiunta quella definizione;
- poi un **errore interno di Verilator** ("REFDTYPE 'REQ' not linked to type", `tl_host_seq.sv:87`): `REQ` è il tipo
  ereditato da `uvm_sequence #(REQ)`; rinominato in `REQ_T` in 5 file;
- poi il limite finale (`log/obj_v1.txt`): in `alert_agent.sv:35`, dentro `function void alert_agent::build_phase`
  (metodo scritto fuori dalla classe), `uvm_config_db#(CFG_T)` usa `CFG_T`, parametro di tipo **ereditato** dalla classe
  base `dv_reactive_agent #(.CFG_T(...))`. Verilator non lo risolve ("can't convert a PARSEREF 'CFG_T' to constant") e
  l'errore scende dentro la libreria UVM (`uvm_registry.svh`, `uvm_pool.svh`: PINNOTFOUND e "Internal Error: Extended
  class is unresolved").
- Altri due file in `log/`, scritti a mano durante la prima prova e non rifatti da uno script: `log/obj_ex.txt` sono gli
  avvisi di compilazione dell'esempio Antmicro (16 avvisi WIDTHTRUNC e 16 WIDTHEXPAND, nessun errore); `log/diag1_req.txt` è l'elenco
  dei 5 file in cui `REQ` è stato rinominato `REQ_T` nella diagnosi.
- Quanto è diffuso: 127 file di `hw/dv/sv` e `hw/ip/uart/dv` dichiarano classi che estendono le classi base
  parametriche di OpenTitan (`dv_base_*`, `cip_base_*`, `dv_reactive_*`); `uvm_config_db#(CFG_T)` compare 7 volte.
  Non è un errore isolato: è lo stile di tutto il banco. Mi sono fermato qui (limite di tempo della stima).
  Comandi del conteggio: `grep -rlE 'extends +(dv_base_|cip_base_|dv_reactive_)[a-z_]+ *#' hw/dv/sv hw/ip/uart/dv | wc -l` → 127;
  `grep -rn 'uvm_config_db *# *( *CFG_T' hw/dv/sv hw/ip/uart/dv | wc -l` → 7.

## Cosa vuol dire per il mercato

- Gruppo C (UVM con VCS, Xcelium o Questa): il banco UVM di un'azienda vera usa costrutti che Verilator 5.054 non regge.
- **Il piano della fase 5 ha già la strada per questo caso.** `docs/rtl-fpga/PIANO-v4.md` (aggiunta del 17/12, "il
  banco del cliente con il guscio") dice che il guscio "si compila con Verilator così com'è, e il banco UVM o cocotb del
  cliente gira con Verilator così com'è", e U5 prova "2-3 banchi UVM pubblici che girano in Verilator". Lo stesso piano
  aveva il 18/12 il **Piano B (UVM)** (testo del 18/12, riscritto il 19/12): "se Verilator non regge i banchi UVM (G0, U0 o U5), la stessa strada con il simulatore
  commerciale del cliente (VCS, Xcelium, Questa)", con le licenze in un servizio cloud NON VERIFICATE (`PIANO-v4.md`,
  riga 498 il 18/12; dal 19/12 il Piano B è anticipato, fase 5, paragrafo "Piano B (UVM), anticipato"; nominato anche in `docs/rtl-fpga/testbench-clienti/STIMA.md`, U8). Questa prova dice che per un banco come quello di
  OpenTitan la strada principale (Verilator) non basta: il Piano B serve, e conviene saperlo prima della fase 5.
- Altre strade, dopo il Piano B (STIMATO, in ordine di costo): (2) correzioni proposte a Verilator nel progetto
  ufficiale, usate solo quando sono in un rilascio; (3) riscrittura guidata delle parti del banco che Verilator non regge
  (lavoro del cliente: la strada meno attraente).
- Questo è un dato su **un** banco. Per dire "tutti i banchi UVM" servirebbe almeno CORE-V-VERIF; resta un punto aperto
  che si chiude con la stessa prova su CORE-V-VERIF (stessi script, altro elenco di file).
