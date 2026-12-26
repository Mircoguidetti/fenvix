# Revisione esterna indipendente, giro 3: le correzioni dopo il giro 2 (26/12/2026)

**Verdetto: pulito.** Zero CRITICI, zero ALTI, 1 MEDIO, 4 BASSI. Le conclusioni del foglio restano in piedi.

Letti: `git diff f7fa7f2f HEAD`, RISULTATI.md intero, PIANO.md, i programmi, i rapporti 05 e 06, il codice degli otto piloti nuovi e dei quattro scartati nei cloni. Nessun codice dei cloni è stato eseguito. Niente è stato modificato nel repository.

## Rilievi

### 1. MEDIO: `aou_fdi_layer` è votato 0, ma per la regola scritta del piano è almeno 1
- **Dove:** `drivers.csv:82` (A = 0, `non serve`); da lì "130 su 205 (63%)", "UVM 60 su 89", "sette dipendono".
- **Regola** (PIANO.md §4): "Se la classe che scrive i segnali è cieca, ma quella che le passa le operazioni nello stesso banco aspetta un'uscita del chip, A è almeno 1. Vale anche per il test di base". Nel dubbio il voto più alto (§3).
- **Prova,** in `vendor/tenstorrent/aou/dv/upstream/hw/ip/aou/dv/`:
  - `uvm/env/aou_base_test_seq.svh:127-135`, `link_up()`: `wait_link(cfg.link_timeout / 4); if (!link_ok) begin ... env.fdi_layer.pulse_sw(LSM_SW_ACTIVATE, 2);`
  - `:77-78`, `link_is_up()`: `env.brg_vif.mon_cb.fdi_link_up === 1'b1 && ...`
  - `tb/tb_top.sv:603`: `.O_FDI_LINK_UP (fdi_brg.fdi_link_up)`, un'uscita del chip.
  - Non è un test particolare (il motivo per cui `SepIcResetTdr` resta a 0): `link_up()` è nella sequenza di base, e la chiamano molte sequenze (`grep -rl "link_up();" uvm`: 41 file).
- **Limite della prova:** con la configurazione di serie (`clk_req_hold_bringup = 1`) il collegamento sale da solo e l'impulso di solito non parte. La decisione però dipende dall'uscita.
- **Effetto,** con voto 1, `dopo`, `sì`: UVM 61 su 89 (69%), insieme 131 su 205 (64%), solo il passo 33 e 71, "sì" 33 e 70, fili 104 su 131 (79%). "Circa 6 su 10" non cambia.
- **Rimedio:** cambiare il voto, con `aou_base_test_seq.svh:78` come riga di prova, e rifare i totali; oppure scrivere nel piano perché qui la regola non vale.

### 2. BASSO: `reads_back` manca in due piloti
- **`aou_t1_reset_agent`** (`drivers.csv:81`, `-`), aggiunto adesso. `wait_core_reset()` legge `core_rst_n` del chip (`tb_top.sv:130`: `u_dut.u_aou_core_top.w_DFTED_sw_resetn`) e lo lascia in `core_reset_seen`; la sequenza lo legge: `aou_base_test_seq.svh:1046-1047`, `env.rst.wait_core_reset(...); if (!env.rst.core_reset_seen)`. È lo stesso caso di `SmcResetDriver`, segnato `yes` in questa correzione.
- **`DtpXtrigBfm`** (`drivers.csv:193`, A = 0, `-`). `sample_signal()` e `measure_mask_width()` restituiscono al test uscite del chip: `dtp_xtrig_base_test_seq.py:724` `ack_before = self.xtrig.sample_signal("xtrig_ctp_ack_out_dout")`; `dtp_ctm_route_test_seq.py:153-165` usa `pulse.width`. `tb_top.sv:1309` collega `xtrig_ctp_req_out_dout_o`, uscita del chip.
- **Effetto:** 32 invece di 31, e "altri 8 piloti" diventa almeno 9. 130 − 27 − 32 = 71, ancora 55%. Con anche il rilievo 1: 104 − 32 = 72 su 131, 55%.
- **Rimedio:** due `yes` e i conteggi.

### 3. BASSO: la frase nuova sui test non è vera, e il rilievo 4 del rapporto 05 resta aperto
- **Dove:** RISULTATI.md §1, "Anche i piloti scritti nelle cartelle dei test sono fuori, per regola".
- **Controesempi:** `IrqBfm` è **contato** e sta in `verification/top/test_pyuvm/test_irq/irq_utils.py`; `ClkenDriver` è **contato** e sta in `verification/block/pic/test_clken.py`. `DataSource` e `DataSink` di corundum sono **scartati** ("in a test") e stanno in `fpga/lib/axi/tb/axi_vfifo_raw/test_axi_vfifo_raw.py`, che non è tra i casi del piano §2 (`tests/`, `seq_lib/`, `TB`, `BaseTest`, `Test*`).
- Il rapporto 05 chiedeva di scrivere nel piano la regola usata davvero, con l'eccezione, o di togliere `ClkenDriver`. Nessuna delle due cose c'è. Quindi in §6 "Ogni rilievo provato è stato corretto" non è esatto.
- **Effetto:** pochi piloti, la percentuale non si muove.
- **Rimedio:** una riga nel piano con la regola usata e le eccezioni, e la frase di §1 uguale.

### 4. BASSO: 2.064 e 2.228 non sono "i programmi migliori"
- **Dove:** RISULTATI.md §3, "Con i programmi migliori, quelli che si userebbero davvero (2.064 cicli con corsia, 2.228 senza)"; anche `speed.py`, `BEST ... # the best programs saved so far`.
- **Prova,** dalle 30 righe con scambio 1.919 di `run2-86c3a8fd2.txt`: `words-1 4 lane 18x17` fa **2046**, `words-1 3 none 22x15` fa **2217**. Il 2.046 era già nel rilievo 2 del rapporto 05.
- **Effetto:** con corsia 5,0-5,4× non cambia; senza corsia 4,7-5,1× invece di 4,7-5,0×. Con il 15%: 4,5-4,8× invece di 4,4-4,8×, e 4,2-4,5× uguale.
- **Rimedio:** scrivere "il più corto dei primi 3 semi, con 306 e 324 core", o usare 2.046 e 2.217.

### 5. BASSO: "306-324 core di questi programmi" è sbagliato per 6 programmi su 30
- **Dove:** RISULTATI.md, STIMATO, frase aggiunta adesso.
- **Prova:** nelle 30 righe ci sono 18 programmi `lane 18x17` (306), 6 `none 18x18` (324) e **6 `none 22x15` (330)**. Lo dice anche `multi-fpga/RISULTATI.md` §1: "Con 330 core invece di 324". La mediana 2.400 dei 12 senza corsia li comprende.
- **Rimedio:** "306-330 core".

## I rilievi del giro 2
| Rilievo | Esito |
| --- | --- |
| 05-1 e 06-M4, `reads_back` | corretto: i cinque tolti e i tre aggiunti tornano sul codice; `sample.py compare` ora guarda la colonna |
| 05-2 e 06-M2, valore di mezzo | corretto: 2.164 (18) e 2.400 (12) sono le mediane. Resta la parola "migliori" (rilievo 4) |
| 05-3 e 06-B2, righe di prova | corretto: sei righe cambiate, tutte pertinenti; le altre coperte da "la riga da cui parte" |
| 05-4, regola dei test | **non corretto** (rilievo 3) |
| 05-5 e 06-B1, MISURATO e STIMATO | corretto in `speed.py` e nel foglio |
| 06-M1, tetto con 1.636 | corretto: 3,8×, 4,2-4,6×, 2,9-3,1×, 890 cicli tornano |
| 06-M3, corsia, 229,9 MHz, 1.919 | corretto, con il numero di core sbagliato (rilievo 5) |
| 06-M5, `reads_back` con A = 0 | corretto per gli otto nominati; ne manca almeno uno (rilievo 2) |
| 06-M6, piloti UVM fuori elenco | corretto: i quattro nominati ci sono, più altri quattro |

## Gli otto piloti nuovi e i quattro scartati
| Pilota | Voto | Esito sul codice |
| --- | --- | --- |
| `memory_response_model` | 2, dopo, con memoria | giusto: legge l'indirizzo e risponde da `m_memory` |
| `axi2mem` | 2, dopo, con memoria | giusto insieme alla memoria che usa |
| `ocah_axi_slave_driver` | 2, dopo, con memoria | giusto, uguale al gemello cocotb |
| `ocah_jtag_slave_driver` | 2, stesso, con memoria | giusto, uguale al gemello cocotb |
| `aou_axi_sub_driver` | 2, dopo, con memoria | giusto: risponde da `cfg.mem` |
| `ucie_fdi_tx_responder` | 1, dopo, sì | giusto: guarda `lp_valid`, `lp_irdy`, `lp_stallack` |
| `aou_t1_reset_agent` | 1, dopo, sì | A, B e C giusti (aspetta `apb_quiet`, preso dal ponte dentro il chip); `reads_back` no (rilievo 2) |
| `aou_fdi_layer` | 0 | sbagliato per la regola scritta (rilievo 1) |

Scartati, tutti giusti: `tvip_axi_master_sub_driver` è la base delle due parti del pilota già contato; `aou_t1_axi4pc_ctl` e `aou_fdi_chk_adapter` scrivono solo a un controllore del banco; `aou_l3_unit_link` sta in `uvm/tests/` e muove un controllore.
Con due ricerche più larghe nei repository UVM (altri nomi di interfaccia, chiamate a funzioni dell'interfaccia, altre classi base) non ho trovato altri componenti UVM da contare.

## Che cosa torna
- **Programmi del README, una volta ognuno:** `check.py` 1.215 classi, 205 + 1.010, 0 errori (22 s); `check.awk` stessi totali; `speed.py` e `speed.awk` identici a `speed.csv`; `sample.py compare` sulle tre riletture dà 3/2/8, 2/4/7, 1/2/4, e 3 differenze su `reads_back`.
- **Conteggi rifatti da `drivers.csv` com'è:** 60/89, 70/116, 130/205; 70 e 60; 69/34/21/6; 26 nello stesso ciclo; 16 delle 21 fermate; 31 e 8; 72 (55%), 103 (79%); 109 piloti in tre repository (44, 39, 26); 16 repository su 16; 508 e 163 funzioni.
- **Velocità rifatta a parte, senza arrotondare prima:** tutte le celle di §3 e §4 tornano, compresi i casi al limite (2,4458 → 2,4; 2,2492 → 2,2; 4,4457 → 4,4; 2,4506 → 2,5).

**Verdetto: pulito** (0 critici, 0 alti, 1 medio, 4 bassi).
