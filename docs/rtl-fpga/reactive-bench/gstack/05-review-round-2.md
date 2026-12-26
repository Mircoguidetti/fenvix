# gstack `review` completa su `reactive-bench`, giro 2 (26/12/2026)

**Verdetto: pulito** (0 critici, 0 alti, 1 medio, 4 bassi; tutti provati, tutti aperti: non ho corretto niente). Il medio cambia tre numeri pubblicati, uno nel riassunto: va corretto prima di pubblicare.

- **Letto:** HEAD `f7fa7f2f`, base `origin/claude/agenti` (copia locale, non riscaricata). Tutto il diff, 25 file; in più le correzioni dopo `9be93474` riga per riga.
- **Skill:** gstack `review`, sola lettura, con la lettura trasversale (`review-army.md`, `cross-cutting.md`) fatta da me, senza altre istanze.
- **Attenzione al voto del rilievo 1.** Per la skill un numero pubblicato sbagliato è sempre `CRITICAL`: passato da `gstack-review-precision gate --read-only` esce `[CRITICAL] 9/10, blocking: yes`. Con i voti di `CLAUDE.md` lo segno MEDIO: sposta un estremo di 2 punti (51% → 53%), la conclusione resta, e nel giro 1 lo stesso errore sulla stessa colonna (28 invece di 33) era MEDIO.
- **Non fatto:** avvio della skill (telemetria, benvenuto), `git fetch`, `gstack-review-log`, servizi esterni, voce esterna (la fa chi mi ha chiamato).
- **Gate edits:** nessuno. `gstack-gate-diff` elenca solo i `[skip ci]` nei messaggi dei commit, voluti.

## Medio

### 1. MEDIO. La colonna `reads_back` è sbagliata in 8 piloti: 33, 63 e 51% diventano 31, 65 e 53%
- **Dove:** `lab/rtl-fpga/reactive-bench/drivers.csv:12, 14, 38, 60, 144` (hanno `yes`, va `-`) e `:146, 157, 194` (hanno `-`, va `yes`); `docs/rtl-fpga/reactive-bench/RISULTATI.md:7` "**I pacchetti bastano per una parte che va dal 51% al 78%**", "Per 33 di questi 96", "63 su 123 (51%)"; `:40` "I 33 da guardare con il cliente".
- **Regola** (`PIANO.md` §4): "`reads_back` = `yes` quando il pilota riporta al test un valore letto dal chip".
- **Prova, `yes` che non riportano niente:**

| Pilota | Che cosa fa il codice |
| --- | --- |
| `kmac_app_host_driver` | `get_and_drive`: `send_req(); seq_item_port.item_done();`. Nessuna risposta, il digest non viene mai letto |
| `pull_host_driver` | aspetta `ack`, poi `item_done(req)` con lo stesso `req` mandato. `d_data` lo legge solo `push_pull_monitor.sv:139` |
| `generic_driver` | aspetta `req_ready`, poi `item_done()`. La risposta la legge solo `generic_monitor.svh:145` |
| `ECC_in_driver` | restituisce `ECC_in_responder_struct`, che nel BFM non è mai riempita: le assegnazioni sono tutte commenti (`ECC_in_driver_bfm.sv:266-267`) |
| `AHBLiteManagerBFM` | `read()` non ha `return` e non legge `hrdata`; il pilota chiude con `item_done()`. `hrdata` lo legge solo `AHBLiteMonitor` |

- **Prova, `-` che riportano un valore:**

| Pilota | Che cosa fa il codice |
| --- | --- |
| `ExternalFlagDriver` | `ans.clr = self.signals["clr"].value`, poi `item_done(rsp=ans)` (`testbench.py:594, 606-607`) |
| `SmcResetDriver` | `_sample` scrive 5 uscite del chip nell'operazione; la sequenza le legge: `smc_cold_reset_test_seq.py:150` `assert s3.resolvable and s3.powergood_stable == 1` |
| `AHBLiteBFM` | manda alla sequenza "lettura" o "scrittura", preso da `ahb_hwrite`: `ahb_lite_agent.py:48` `put_response(response)`; `coordinator_seq.py:63-74` ci sceglie la risposta |

- **Numeri rifatti** con `check.awk` su una copia corretta: UVM 9 (non 13), cocotb 22 (non 20), insieme **31**. 96 − 31 = **65 su 123, 53%**.
- **La terza rilettura lo aveva già trovato** per `ExternalFlagDriver`: `rereads/reread-3.csv` ha `reads_back` = `yes` ("`:607 returns clr`"), `drivers.csv` è rimasto `-`. `sample.py compare` guarda solo A, B e C, quindi la differenza non si vede e il foglio non la dice.
- **Non contati, discutibili:** `Axi4LiteBFM` di `dma` (`read()` restituisce i dati, il suo pilota li butta), `AXIReadChannelBFM` (riporta solo "occupato"), `kmac_app_device_driver` e `nvm_otp_key_driver` (passano la richiesta alla sequenza da una porta).
- **Rimedio:** correggere le 8 righe, rifare i totali (31, 65, 53%), far confrontare anche `reads_back` a `sample.py compare`, e dire in §2 che quella colonna sbaglia più delle altre.

## Bassi

### 2. BASSO. "Valore di mezzo" non vale per le righe "Nella FPGA": sono programmi scelti
- **Dove:** `RISULTATI.md:55` "i 30 programmi con lo scambio previsto, valore di mezzo"; `lab/rtl-fpga/reactive-bench/speed.py:18` "the best programs saved so far".
- **Prova:** 2.064 e 2.228 sono "il programma più corto fra gli stessi 3 semi" (`multi-fpga/RISULTATI.md:31`). Il valore di mezzo dei 30 è 2.188,5 (`speed.csv`, `A cycles;1919;median`): con 1,29-2,29 µs fa **4,7-5,1×**, non 4,7-5,4×. E 2.064 non è il migliore: c'è 2.046. Il rilievo 9 del rapporto 02 lo diceva ("la tabella confronta la mediana con il programma migliore"); è stata corretta solo la parte sui 5.050 cicli. Quindi `RISULTATI.md:94` "Ogni rilievo provato è stato corretto" non è esatto.
- **Rimedio:** una riga: "le righe nella FPGA usano il più corto di 3 semi; col valore di mezzo 4,7-5,1×".

### 3. BASSO. Alcune righe di prova non nominano nessun segnale, e il piano dice di averle cambiate
- **Dove:** `PIANO.md:65` "la riga di prova di tutti gli altri che dipendono, e cambiato quelle che non nominavano un segnale"; `RISULTATI.md:13` "con la riga di codice che regge ogni voto".
- **Controesempi in `drivers.csv`:**
  - `:73` `function void note_read_beat_committed();`: un'intestazione, messa **da questa correzione** (il rilievo 7 del rapporto 02 era proprio sulle intestazioni);
  - `:172` `await First(event.wait(), ClockCycles(...))`: i segnali sono a `ocah_axi_lite_master_driver.py:394-396`;
  - `:80` `model.send(req);`, `:194` `await self._wait_state(item)`, `:168` `self.dut.interrupts.value = get_interrupt_value()`;
  - `:81` `ucie_fdi_pl_driver`, portato a A = 2: la riga 107 prova solo l'attesa, cioè A = 1.
- I voti restano giusti: è la prova che manca.
- **Rimedio:** cambiare quelle righe, o scrivere "la riga dove il pilota aspetta o risponde".

### 4. BASSO. La regola "fuori dai test" non è applicata in modo uguale
- **Dove:** `RISULTATI.md:30` "Anche i piloti scritti dentro i file di test sono fuori, per regola".
- **Prova:** `ClkenDriver` è contato (`drivers.csv:149`) e sta in `verification/block/pic/test_clken.py`. `DataSource` di corundum (`fpga/lib/axi/tb/axi_vfifo_raw/test_axi_vfifo_raw.py`), che legge `ready` a ogni ciclo, è scartato come "in a test". Il piano §2 mette fuori `tests/`, `seq_lib/` e le classi `TB`, `BaseTest`, `Test*`: nessuna delle due cade lì. Già detto dal rilievo 10 del rapporto 03, corretto solo a metà.
- **Effetto:** 1-4 piloti su 197, la percentuale resta 62%.
- **Rimedio:** scrivere nel piano la regola davvero usata (`tb/.../test_*`) e l'eccezione, o togliere `ClkenDriver` (196).

### 5. BASSO. `speed.py` chiama ancora STIMATI i cicli misurati
- **Dove:** `speed.py:5` "`cycles` and `cycles_reactive` are ESTIMATED by the compiler [...] the time of Verilator and of the benches is MEASURED".
- **Prova:** `multi-fpga/RISULTATI.md:8` "I cicli sono MISURATI su programmi veri e controllati", e il foglio (`RISULTATI.md:14`) ora dice lo stesso. È il rilievo 9 del rapporto 03, corretto nel foglio e non qui. Anche il tempo dei banchi non è tutto misurato: 2,29 è un conto (`RISULTATI.md`, §3).
- **Rimedio:** correggere la riga.

## I rilievi del giro 1
| Rapporto | Corretti | Restano |
| --- | --- | --- |
| 02, gstack (15) | 1-6, 8, 10-15 | 7 in parte (rilievo 3 qui); 9 in parte (rilievo 2 qui) |
| 03, esterno (11) | 1, 2, 4-8, 11 | 3: i 5 sono corretti, ma la colonna ha altri 8 errori (rilievo 1 qui); 9 (rilievo 5 qui); 10 in parte (rilievo 4 qui) |
| 04, trasversale (6) | tutti | nessuno. Provato: con un voto A vuoto e un `reads_back` falso `check.py` dà 2 errori ed esce con 1; `list_cocotb_through.py` parte con `-I` |

## Che cosa torna
- **Programmi del README, una volta ognuno:** `check.py` 1.203 classi, 197 + 1.006, 0 errori (23 s); `check.awk` stessi totali; `speed.py` e `speed.awk` uguali a `speed.csv`; `sample.py compare` sulle tre riletture dà i numeri della tabella di §2 (3/2/8, 2/4/7, 1/2/4). L'estrazione della terza si rifà uguale con il seme scritto.
- **Conteggi:** 123 su 197 (62%), 53 su 81, 70 su 116, 68 e 55, 67/29/21/6, 25 nello stesso ciclo, 16 delle 21 fermate, 103 piloti in tre repository, tutti e 16 con almeno un dipendente, 508 e 163 funzioni.
- **Velocità:** tutte le celle di §3 e §4, la tabella "una risposta ogni N", 3,3 / 3,5-3,8×, 3.131 e 2.277, i tetti 3,9 / 2,4 / 1,9. I valori di partenza corrispondono ai fogli citati: 56,9 e 17,1, 1,29 e 2,29, 36, 288 e 533, 2.064 e 2.228, 229,9, 5.050.
- **I cinque piloti portati a 0 e i quattro `*Sink` del PCIe:** giusti. Il limite a 2 c'è in tutti e quattro (`ptile_model.py:416`, `s10_model.py:334`, `us_model.py:417`, `pcie_if.py:887`).
- **Voti riguardati sul codice:** circa 45, scelti fra quelli mai riletti e quelli con C = `sì`, alcuni solo in parte. Su A, B e C nessun errore provato. Dei 33 `yes`, i master di cocotbext-axi e quelli cocotb di `ocah_axi_vip` non li ho aperti fino in fondo.
- **Lettura trasversale:** niente che non si possa annullare; nessuna chiave, e-mail o token nel diff.

**Verdetto: pulito** (0 critici, 0 alti, 1 medio, 4 bassi).
