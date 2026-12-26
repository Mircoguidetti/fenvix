# Revisione esterna indipendente, giro 2: RISULTATI.md dei banchi che rispondono a ogni ciclo

Ho letto RISULTATI.md, PIANO.md, tutto `lab/rtl-fpga/reactive-bench/`, l'incarico (CONTROLLO-26-12.md §4), le fonti citate e il codice nei cloni. Niente è stato modificato. Il codice dei cloni è stato solo letto.

**Verdetto: pulito.** Zero rilievi CRITICI o ALTI provati. Restano 6 MEDI e 2 BASSI.

## Rilievi

### M1. MEDIO: in cima un "non si raggiunge" che vale solo per la stima alta dello scambio
RISULTATI.md, "In breve" 4: "Anche con un chip che non calcola niente, i due viaggi si fermano a 3,8 volte: finché risponde il computer a ogni ciclo, 4× e 5,5× non si raggiungono." Lo stesso in §4, "Il limite delle strade 3 e 4".

**Prova.** La stima dello scambio nel repository è un intervallo, 1.636-1.919 cicli (`docs/rtl-fpga/speed-ideas/IDEE.md`, righe 28, 38 e 98: 1.919 è "il suo estremo alto"; `road_numbers.csv`: `transport_eight` 1226 + `inside_low` 410 = 1.636). Con la stessa formula del foglio, 250 MHz, banco non contato:

| Scambio | Due viaggi | senza campanello (−288) | senza campanello (−533) |
| --- | --- | --- | --- |
| 1.919 (usato) | 3,26× | 3,53× | 3,79× |
| 1.636 | 3,83× | **4,20×** | **4,57×** |

Quindi il tetto a 3,8× e "4× non si raggiunge" non sono un limite assoluto. Il 5,5× invece resta fuori anche così. Per lr10 con i calcoli dentro il 4× resta lontano: 5.121 − 2×283 − 533 = 4.022 cicli, 3,1×.

**Rimedio minimo:** scrivere "con lo scambio previsto di 1.919 cicli" in cima e in §4, e aggiungere il valore con 1.636.

### M2. MEDIO: la tabella di §3 dice "valore di mezzo", ma le righe "Nella FPGA" usano i programmi migliori
L'intestazione dice "i 30 programmi con lo scambio previsto, valore di mezzo". 5.121 è una mediana. 2.064 e 2.228 no: `speed.py` li chiama `BEST`, "the best programs saved so far", e `multi-fpga/RISULTATI.md` §1 dice "il programma più corto fra gli stessi 3 semi".

**Prova,** dalle 30 righe con scambio 1.919 di `run2-86c3a8fd2.txt`:

| | Programmi | Mediana | Usato nel foglio | A 250 MHz con la mediana | Nel foglio |
| --- | --- | --- | --- | --- | --- |
| con corsia | 18 | 2.164 | 2.064 | 4,8-5,2× | 5,0-5,4× |
| senza corsia | 12 | 2.400 | 2.228 | 4,4-4,7× | 4,7-5,0× |
| senza corsia, −15% | 12 | 2.400 | 2.228 | **3,9-4,2×** | 4,2-4,5× |

Il confronto in cima (2,4× contro 4,7-5,4×) mette quindi una mediana contro un migliore. L'effetto sul 2,4× è piccolo: gli stessi due programmi hanno 5.041 e 5.077 cicli reattivi, cioè 2,5×. La tabella "una risposta ogni n" usa una terza base, 2.188,5, mediana di programmi con e senza corsia mescolati.

**Rimedio minimo:** scrivere che 2.064 e 2.228 sono i programmi migliori, e dare accanto i numeri con la mediana, o usare la stessa base in tutte le righe.

### M3. MEDIO: mancano due avvertenze delle fonti che reggono i numeri in cima
- **La corsia non ha un circuito.** `multi-fpga/RISULTATI.md`: "Il circuito della corsia però non esiste ancora"; i limiti del caricatore con la corsia sono STIMATI. Il 5,4× in cima, e il 5,0-5,4× in grassetto, vengono dal programma con la corsia. RISULTATI.md nomina la corsia solo nelle due righe della tabella, senza dirlo.
- **229,9 MHz è di un altro circuito.** Viene da una sintesi con 64 core a 14 stadi; i cicli sono di 306-324 core a 5 stadi, mai sintetizzati con Vivado (stessa fonte, "NON verificato: il clock"). Il foglio lo chiama solo "il più alto visto" e in §5 ne fa "la stima da dire oggi".
- L'elenco STIMATO non nomina lo scambio di 1.919 cicli, da cui dipendono tutti i 5.121.

**Rimedio minimo:** tre righe in "Cosa NON ha verificato", e "con la corsia, che non ha ancora un circuito" accanto al 5,4×.

### M4. MEDIO: la colonna reads_back ha almeno 7 voti sbagliati su 67, e cambia un numero pubblicato (33, 63, 51%)
Regola di PIANO.md: `yes` "quando il pilota riporta al test un valore letto dal chip".

**Segnati `yes`, ma non riportano niente (5):**
- `pull_host_driver` (OpenTitan, `push_pull_driver_lib.sv`): `drive_item` legge solo `ack`; `d_data` non è mai letto dal pilota, e `item_done(req)` restituisce la richiesta com'era. `d_data` lo legge il monitor.
- `kmac_app_host_driver` (OpenTitan): legge solo `req_ready`, poi `item_done()` vuoto. La sequenza non legge risposte.
- `generic_driver` (core-v-verif): legge solo `req_ready`, poi `item_done()` vuoto; `spy_and_drive_rsp` è un avviso da riscrivere.
- `ECC_in_driver` (Caliptra): i valori letti finiscono in variabili locali (`privkey`, `R`, `S`, `verify_r`), i confronti sono nei commenti, e la struttura di risposta non viene riempita.
- `AHBLiteManagerBFM` (VeeR, `lib_ahb_to_axi4`): `read()` non ha `return` e non legge `hrdata`; chi la chiama scrive `await self.bfm.read(it.addr, 1)` e basta.

**Segnati `-`, ma riportano (2):**
- `ExternalFlagDriver` (VeeR): `ans.clr = self.signals["clr"].value`, poi `item_done(rsp=ans)`.
- `SmcResetDriver` (Tenstorrent): `_sample(item)` scrive cinque uscite del chip nell'item, e una sequenza le usa (`smc_ref_reset_cycles_test_seq.py` riga 120, `s1.rst_primary_ref_clk_n == 1`).

**Conto:** 33 − 5 + 2 = **30**; 96 − 30 = 66 su 123 = **54%**, non 51%. La conclusione non cambia. Le tre riletture alla cieca non misurano questa colonna, e il foglio non lo dice.

**Rimedio minimo:** correggere i 7 voti, rifare 33/63/51%, e scrivere che reads_back non è mai stato riletto alla cieca (oppure rileggere tutti i 67 "sì").

### M5. MEDIO: lo stesso criterio non è applicato ai piloti con A = 0, e il foglio non lo dice
`reads_back` è ammesso solo con C = `sì` (lo impone `check.py`). Ma almeno 8 dei 74 piloti contati come non dipendenti riportano al test un valore letto dal chip:

| Pilota | Prova |
| --- | --- |
| `jtag_driver` (OpenTitan) | `rsp.dout`, `item_done(rsp)`; `jtag_riscv_driver` lo usa per decidere se riprovare |
| `ocah_jtag_master_driver` | commento: "the issuing sequence reads observed TDO directly after finish_item()" |
| `OcahJtagMasterDriver` | `shift_dr` restituisce i bit letti; `SepJtagDmi` ci decide sopra |
| `DtpJtagDriver` | `item.result = await self.jtag.read(...)` |
| `OcahSpiMasterBfm` | `read_status1()` restituisce il registro di stato |
| `RegisterBfm` (VeeR) | `return data`, poi `it.data = await self.bfm.read(it.addr)` |
| `SepIcResetTdr` | `_shift` restituisce i bit usciti |
| `AxiStreamSink` | raccoglie i dati ricevuti e li dà al test |

Per questi "basta mandare i valori in anticipo" (PIANO.md §3, `non serve`) è falso se il test sceglie dopo. Contandoli come gli altri 33, chi può dipendere arriva a 131 su 197 (66%). "Circa 6 su 10" regge; la parte da chiedere al cliente è incompleta.

**Rimedio minimo:** segnare reads_back anche con A = 0, oppure una riga: "altri 8 non guardano il chip sui fili, ma riportano al test un valore letto".

### M6. MEDIO: 4 piloti UVM che rispondono al chip restano fuori dagli elenchi, senza dirlo
`list_uvm.py` cerca `driver` o `drv` solo nella classe da cui si deriva. Nel repository di Tenstorrent restano fuori quattro classi che derivano da `uvm_component` e muovono gli ingressi del chip:
- `ocah_axi_slave_driver` (AXI con memoria, "Reactive AXI4/AXI4-Lite memory-backed responder driver");
- `ocah_jtag_slave_driver` (risponde su TDO);
- `aou_axi_sub_driver` (muove `awready`, `wready`, `rvalid`, `rdata`);
- `ucie_fdi_tx_responder` (muove `pl_trdy` e `pl_stallreq`).

**Prova:** nessuna delle quattro compare in `drivers.csv` o `discarded.csv`; tutte sono create da un agente (`type_id::create`). I gemelli cocotb delle prime due, `OcahAxiSlaveDriver` e `OcahJtagSlaveDriver`, sono contati, e sono `sì, con memoria`. `check.py` non può accorgersene, perché confronta solo con lo stesso elenco. Con loro: UVM 57 su 85, insieme 127 su 201 (63%). La regola scritta è rispettata, ma il foglio dice "nessuna classe trovata sia rimasta senza voto" senza dire che cosa l'elenco non trova.

**Rimedio minimo:** aggiungerle, o scrivere il limite con i quattro nomi.

### B1. BASSO: MISURATO e STIMATO in disaccordo sugli stessi cicli
`speed.py`, prime righe: "`cycles` and `cycles_reactive` are ESTIMATED by the compiler". RISULTATI.md mette 2.064 e 2.228, che sono `cycles`, sotto MISURATO, come `multi-fpga/RISULTATI.md`; PIANO.md §5 chiama STIMATO solo `cycles_reactive`. **Rimedio:** correggere il commento, e dire che sono misurati con uno scambio supposto di 1.919.

### B2. BASSO: alcune righe di prova non provano il voto
RISULTATI.md: "con la riga di codice che regge ogni voto". PIANO.md: cambiate "quelle che non nominavano un segnale". Restano, fra chi dipende: `aou_l3_msg_driver` `model.send(req);`, `soc_ifc_recovery_fifo_driver` `function void note_read_beat_committed();`, `axi_superset_driver_c` `if ( is_reactive ) begin`, `irq_request_driver` `vseq.start_irq_drop_seq();`, e `csrng_device_driver` `csrng_rsp_ack <= 1'b1;`, che è una scrittura (l'attesa è in `csrng_device_seq.sv`, `req_analysis_fifo.get(req)`). Il programma controlla che la riga esista, non che provi. **Rimedio:** cambiare le cinque righe, o scrivere "la riga da cui partire".

## Che cosa torna
- **Conteggi:** `check.py` 0 errori, 1.203 classi, 197 e 1.006; `check.awk` uguale. Rifatti a parte: 123, 68/55, 67/29/21/6, 25 `stesso`, 16 repository su 16, 103 su 197, 5 dei 21 `fermata` nello stesso ciclo, 508 e 163 funzioni.
- **I programmi fanno quello che dicono:** su una copia, una riga di prova spostata, un pilota tolto e un voto inventato vengono presi tutti e tre.
- **Riletture:** `sample.py compare` ridà i numeri della tabella; con i semi scritti e i voti di allora i tre campioni escono identici; nessun pilota è in due campioni; dopo la terza è cambiato solo `ucie_fdi_pl_driver`, come dichiarato.
- **Velocità:** `speed.py` e `speed.awk` danno `speed.csv` identico. La formula è giusta. 19,96 kHz, 17,1, 56,9, 36, 1,29, 2,29, 288 e 533 sono nelle fonti citate. Gli arrotondamenti tornano.
- **Voti A, B, C:** oltre 40 piloti riletti sul codice. Nessun errore provato secondo le regole scritte: compresi `AxiStreamSink`, `push_device_driver`, `HMAC_in_driver`, `SHA512_in_driver`, `kv_write_driver` e `soc_ifc_ctrl_driver` a 0.
- **Incarico:** conteggio, voto sui pacchetti per ogni pilota e conto con i cicli nuovi ci sono tutti.

## Verdetto
**pulito**: zero CRITICI, zero ALTI, 6 MEDI, 2 BASSI.
