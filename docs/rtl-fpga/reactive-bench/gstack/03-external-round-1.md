# Revisione esterna 1: `reactive-bench/RISULTATI.md` (26/12/2026)

**Verdetto: NON pulito.** 0 critici, 1 alto, 5 medi, 5 bassi, tutti provati.
La direzione del lavoro (portare la risposta accanto al chip) regge. Non regge la parola "almeno" sul numero principale.

## Che cosa ho rifatto e torna
- `check.py`: 1.203 classi, 199 piloti, 1.004 scartate, 0 errori. `check.awk`: stessi totali. Tornano 128/199, 72/56, 73/29/20/6, 25 "stesso", 28 `reads_back`, 74/128.
- `speed.py` e `speed.awk`: uguali a `speed.csv`. Tornano mediana 5.121 (4.646-5.570), 2,4/2,2/2,7, 1,8/1,5/1,4, i tetti 3,9/2,4/1,9, 3.838 cicli = 3,3x, 3.131 e 2.277.
- 19,96 kHz, 288, 533, 1.919/2.700, 2.064/2.228 corrispondono alle fonti.
- Le due riletture: 3/8 e 9/7 su A/C, 5 su 48 fra "dipende" e "non dipende". Tornano.
- Il compito e' coperto: piloti contati, pacchetti pilota per pilota, conto rifatto con i cicli nuovi, le tre leve.

## Rilievi

### 1. ALTO - "Almeno 128" e' falso: 4 piloti contati come dipendenti non guardano nessuna uscita del chip
`GmiiSource`, `MiiSource`, `RgmiiSource`, `XgmiiSource` (cocotbext-eth) hanno A = 2, 1, 2, 1. Le righe di prova sono `if self.enable is None or int(self.enable.value)` e `self.mii_select.value`.
**Prova.** Ho cercato con `ast` tutte le chiamate nei cloni, senza contare i link due volte:

| Classe | senza `enable`/`mii_select` | argomenti scritti dal test stesso | argomenti che arrivano dal chip |
| --- | --- | --- | --- |
| XgmiiSource | 47 | 1 | 0 |
| GmiiSource | 3 | 15 | 0 |
| MiiSource | 2 | 1 | 0 |
| RgmiiSource | 2 | 2 | 0 |

(la seconda colonna conta gli argomenti, non le chiamate.) Esempi: `test_gmii.py:57` `dut.gmii_clk_en.setimmediatevalue(1)` e r. 117 `gmii_mii_sel.value = mii_sel`; `eth_mac_1g.v:121,123` `input wire rx_clk_enable`, `input wire rx_mii_select`. Sono **ingressi** del chip, mossi dal banco. Per `PIANO.md` §3, A = 0.
**Effetto.** 124 su 199 (62%), cocotb 71 su 118 (60%), solo passo 70, contenuto 54, "si'" 69, pacchetti 98 su 124 (79%). Cade anche l'argomento "sempre nello stesso verso, da qui almeno 128": le riletture non avevano estratto nessuno di questi quattro. Gli errori vanno nei due versi.
**Rimedio minimo.** Portare i 4 a A = 0, B = -, C = `non serve`; rifare i totali; togliere "almeno" o scrivere "circa"; ricontrollare gli altri voti che si appoggiano a un segnale opzionale.

### 2. MEDIO - "Quasi tutte le differenze erano la stessa domanda": sono meta'
**Prova.** `sample.py compare rereads/reread-2.csv rereads/votes-before-reread-2.csv`: 9 differenze su A e 7 su C. Riguardano "il test sceglie l'operazione dopo" solo `tl_host_driver`, `ibex_icache_core_driver`, `aou_axi_mgr_driver`, `OcahAxiLiteMasterDriver`: 4 su 9 e 4 su 7, **8 su 16**. Le altre sono altro: `kv_write`/`pv_write` (sequenza che aspetta un'altra interfaccia), `kmac_app_device`, `PcieIfSource`, `AHBLiteBFM` (contenuto o passo). `ibex_icache_core_driver` inoltre non sta nei 28: adesso e' `fermata`. La stessa frase e' in `PIANO.md` §4, dove giustifica il non fare una terza rilettura.
**Rimedio minimo.** Scrivere "meta' delle differenze (8 su 16)" e che le altre restano un'incertezza dei voti.

### 3. MEDIO - Il "conto severo" (58%) non e' severo, e nel riassunto manca
**Prova.** `PIANO.md`: `reads_back` = `yes` "quando il pilota riporta al test un valore letto dal chip, con C = si'". Cinque piloti lo fanno e hanno `-`: `AxiStreamSink` (`axis.py`, `recv()` restituisce il frame; `test_axis.py:120` `rx_frame = await tb.sink.recv()`), `PTilePcieSink` (`interface.py:558`), `S10PcieSink` (:520), `UsPcieSink` (:403), `PcieIfSink` (`pcie_if.py:592`). Quindi 33 e non 28: 69 su 128 (54%). Con il rilievo 1: 65 su 124 (52%).
Il punto 2 di "In breve" dice "Si', i pacchetti bastano quasi sempre" e da' solo l'80%. Con il conto severo e' circa la meta'.
**Rimedio minimo.** Correggere i 5, rifare i totali, e scrivere i due numeri nel riassunto al posto di "quasi sempre".

### 4. MEDIO - Stime e trasporti scritti come MISURATO nel tempo dei banchi
La tabella di §3 e' per lr10, ha la colonna "Tempo del banco per ciclo (MISURATO)" e sopra dice "Tutto STIMATO, tranne Verilator e il tempo dei banchi". Le fonti dicono altro:
- **2,29 us non e' una misura:** e' 1,29 x 1,77, "riportati alla macchina di ieri" (`uvm-attach/RISULTATI.md` §5).
- 56,9 e 17,1 sono misurati sul **5x5 con 22 agenti** "e portato su lr10 come stima" (`uvm-packets/RISULTATI.md`).
- 36 e' un banco piccolo su **PicoRV32**; "STIMATO: la riga su lr10"; singole corse 26-49 (`cocotb-k0/RISULTATI.md`).
- "Le macchine sono tre", "il conto somma tempi di macchine diverse" (`uvm-attach`): qui non e' scritto.
**Rimedio minimo.** Colonna "misurato su un altro chip, portato su lr10 come STIMA"; 2,29 come STIMATO; una riga sulle macchine diverse.

### 5. MEDIO - "Fermarsi di rado": 4,4x e' troppo alto, e 5 dei 20 non ci rientrano
- La tabella conta 17,1 us solo quando il computer risponde, ma non il programma dei pacchetti, che c'e' a ogni ciclo e che §3 conta (1,29-2,29 us). **Prova interna:** a 100 cicli la tabella da' 5,6x, piu' di chi non si ferma mai (5,0-5,4x in §3).
- Rifatto aggiungendolo dalle due parti, 250 MHz:

| Una risposta ogni | 1 | 2 | 5 | 10 | 20 | 100 |
| --- | --- | --- | --- | --- | --- | --- |
| Scritto | 1,8 | 2,5 | 3,7 | **4,4** | - | 5,6 |
| Con 1,29 us | 1,76 | 2,45 | 3,47 | **4,11** | 4,55 | 4,99 |
| Con 2,29 us | 1,74 | 2,39 | 3,32 | **3,88** | 4,26 | 4,64 |

  A 229,9 MHz, 10 cicli: 3,66-3,85.
- "Quindi anche i 20 piloti 'si ferma' vanno bene": 5 di quei 20 hanno B = `stesso` (`uvma_cvxif_drv_c`, `RegBusDriver`, `CPUCtrlStatusDriver`, `I3cController`, `I3CTarget`). §1 dice che quelli dal computer "il motore non li puo' servire" e "non sono nel conto".
**Rimedio minimo.** Rifare la riga con il costo dei pacchetti, scrivere "15 dei 20" e "10-20 cicli".

### 6. MEDIO - "Si torna a 4,7-5,4 volte": nel riassunto il caso buono e' scritto come il risultato
§3 ammette che manca il rallentamento della logica (15%, stimato) ma non da' il numero. **Conto:** (50,1 + p) / (cicli x 1,15 / clock + p), con p = 1,29-2,29.

| | 250 MHz | 229,9 MHz |
| --- | --- | --- |
| con corsia, 2.064 | 4,45-4,77 | 4,15-4,42 |
| senza corsia, 2.228 | 4,18-4,45 | **3,90-4,13** |

Senza corsia a 229,9 MHz si puo' scendere sotto 4x. `uvm-attach` §6, che il 15% lo conta, a 5,5x con 22 agenti da' 4,06 come numero basso.
**Rimedio minimo.** In "In breve": "4,7-5,4 senza contare il rallentamento della logica, 4,2-4,8 contandolo (250 MHz)".

### 7. BASSO - 552 funzioni cocotb: sono 533
**Prova.** `list_cocotb.py` sui 10 repository cocotb di `repos.csv`: 533 `def`. Si arriva a 552 solo con le 19 di ChiselAIA, che il piano mette "Fuori". Inoltre 25 sono link a file gia' contati: 508 distinte. **Rimedio:** 533 (508 senza i link).

### 8. BASSO - "Nessun banco che risponde a ogni ciclo ha mai girato sul motore": nel modello si'
**Prova.** `cocotb-k0/RISULTATI.md`: PicoRV32 dietro il guscio, 621.533 cicli, banco che legge le uscite del ciclo k e da' gli ingressi di k + 1 (`bench.py`), con il "modello C++ del motore, non FPGA" (`PIANO.md:162`). Anche `multi-fpga/tests.py` prova un banco che risponde, su circuiti a caso. **Rimedio:** "mai sulla FPGA, e mai con lr10".

### 9. BASSO - I cicli senza banco (`cycles`) sono detti STIMATI, la fonte dice MISURATI
**Prova.** `multi-fpga/RISULTATI.md`: "I cicli sono MISURATI su programmi veri e controllati. Il clock e' STIMATO". Solo `cycles_reactive` e' una stima. **Rimedio:** separare i due.

### 10. BASSO - La regola "fuori dai test" non e' applicata allo stesso modo, e non si dice che cosa lascia fuori
**Prova.** `DataValidDriver` sta in `examples/matrix_multiplier/tests/` ed e' contato (e' l'unico di cocotb, quello del "16 su 17"). `DataSource`/`DataSink` di corundum (`test_axi_vfifo_*.py`, aspettano `ready`), `RefusalVehicle` (toglie VALID quando vede READY) e `P2pPadModel` sono scartati come "in a test". **Rimedio:** una riga che lo dica.

### 11. BASSO - tvip-axi non "conta molto"
**Prova.** 2 piloti su 199. Pesano VeeR EL2 (40), tt-oca-harness (38), OpenTitan (26): 104 su 199. **Rimedio:** citare questi tre.

## Voti riguardati sul codice
**Piloti, 40.** OpenTitan: kmac_app_device, nvm_otp_key, key_sideload, racl_error_log, jtag, uart, rng, spi_host, spi_device, rv_dm_mode, push_host, pull_host, push_device, pull_device. CVA6 uvma_interrupt; ooo-riscv clint; core-v-verif obi_memory; caliptra HMAC_in, SHA512_in. VeeR: DivDriver, DecDriver, TlDriver (dec_tlu_ctl), RegBusDriver, ExternalFlagDriver, RegisterBfm, IrqBfm. Tenstorrent: SmcResetDriver, ucie_fdi_pl, SepRingBufferDriver, SmcDftStatusDriver, DtpRemoteBitbangServer, DtpJtagDriver, DtpXtrigBfm, SepIcResetTdr, OcahUartMasterDriver, OcahSpiMasterBfm. cocotbext-eth: Gmii, Mii, Rgmii, Xgmii. Sbagliati e provati: gli ultimi 4. In piu' i 5 `reads_back` del rilievo 3. Qualche altro voto si puo' discutere, ma senza prova non lo riporto.
**Scartati, 18.** csrng_host, esc_sender, flash_phy_prim, pattgen, usb20_host, usb20_device (davvero vuoti); SepEsrcNoiseDriver, P2pPadModel, DependencyWires, ScramblerPort, AdapterPortVehicle, RefusalVehicle, ResponderDelay, OutboundLeaf, RespCtl, InterruptGeneratorMMIO, DataSource, DataSink. Nessuno viola la regola scritta; vedi rilievo 10.

## Limiti di questa revisione
Lettura del codice e conti: non ho eseguito nessun codice dei repository pubblici. Non ho riguardato gli altri 159 voti. Non ho letto `gstack/` né file locali.

**Verdetto: NON pulito** (0 critici, 1 alto, 5 medi, 5 bassi).
