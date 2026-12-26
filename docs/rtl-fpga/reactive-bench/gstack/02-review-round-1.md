# gstack `review` completa su `reactive-bench` (26/12/2026)

**Verdetto: NON pulito.** 0 critici, 2 alti, 5 medi, 8 bassi, tutti provati e tutti aperti (non ho corretto niente).

- **Letto:** HEAD `9be93474`, base `origin/claude/agenti` = `87cb8e8f` (copia locale, non riscaricata). Tutto il diff, 20 file.
- **Skill:** gstack `review`, solo lettura. Regola 3 della skill: un numero pubblicato sbagliato è `CRITICAL`. Il rilievo 1 è passato da `gstack-review-precision gate --read-only` come `[CRITICAL] 9/10, blocking`; con i voti di `CLAUDE.md` lo segno ALTO, perché la conclusione resta la stessa. In tutti e due i casi blocca.
- **Non fatto:** avvio della skill (telemetria, benvenuto, sincronizzazione), `git fetch`, registro `gstack-review-log` (va aperto prima di leggere il diff, e può accodare una sincronizzazione), lettore trasversale e voce esterna (li fa chi mi ha chiamato).
- **Gate edits:** nessuno. `gstack-gate-diff` elenca 5 voci, tutte `[skip ci]` nei messaggi dei commit, volute.

## Alti

### 1. ALTO. Quattro piloti contati come dipendenti non guardano il chip: "almeno 128" è sbagliato, sono 124
- **Dove:** `lab/rtl-fpga/reactive-bench/drivers.csv:94, 96, 100, 102` (`GmiiSource`, `MiiSource`, `RgmiiSource`, `XgmiiSource`); `docs/rtl-fpga/reactive-bench/RISULTATI.md:6, 7, 25`.
- **Citazione:** riga di prova di `GmiiSource`: `self.mii_mode = bool(int(self.mii_select.value))`; di `XgmiiSource`: `if self.enable is None or int(self.enable.value):`.
- **Prova:** `enable` e `mii_select` sono **ingressi** del chip, scritti dal banco.
  - Ho cercato con `ast` in tutti i cloni ogni creazione delle quattro classi. Quelle che passano `enable` o `mii_select` sono 14: 10 in corundum, 4 nelle prove di cocotbext-eth. Tutte le altre non li passano.
  - corundum: `eth_mac_1g.v:121` `input wire rx_clk_enable`, `:123` `input wire rx_mii_select`; `axis_gmii_rx.v:68-69` `input`; `phy_gmii_clk_en` è `input` in tutti e 7 i `fpga_core.v`.
  - Li scrive il test: `test_eth_mac_1g.py:93` `dut.rx_clk_enable.setimmediatevalue(1)`; `test_xgmii.py:85` `self.dut.xgmii_clk_en.value = val`; lo stesso in `test_gmii.py:88, 117`, `test_mii.py:86`, `test_rgmii.py:85, 113`.
  - Regola del piano: A = 0 se "gli ingressi non dipendono dalle uscite del chip".
- **Numeri rifatti** con `check.awk` su una copia corretta:

| | Scritto | Giusto |
| --- | --- | --- |
| cocotb, dipendono | 75 su 118 (64%) | **71 (60%)** |
| insieme | 128 su 199 (64%) | **124 (62%)** |
| solo il passo / anche il contenuto | 72 / 56 | **70 / 54** |
| "sì" | 73 | **69** |
| bastano | 102 su 128 (80%) | **98 su 124 (79%)** |
| conto severo | 74 su 128 (58%) | **70 su 124 (56%)** |

- **Cade anche "almeno".** Il foglio lo ricava dal fatto che nelle riletture lo scarto andava sempre in un verso. Nessuno di questi quattro era fra i 48 estratti. In più la regola "nel dubbio, per A il più alto" spinge il totale in su, non in giù.
- **Stesso tipo, da decidere:** `AxiStreamSink` (riga 88). Il suo `tready` dipende dal chip solo se si mette un limite alla coda; di serie è −1 e nei cloni nessuno lo mette (`eth_mac.py:149` scrive `queue_occupancy_limit`, un nome che la classe non legge). `push_device_driver`, che fa lo stesso, ha A = 0.
- **Rimedio:** portare i quattro a `0;-;non serve`, rifare i totali, togliere "almeno" o provarlo. Per ogni A ≥ 1 controllare che il segnale della riga di prova sia un'uscita del chip.

### 2. ALTO. "Quasi tutte le differenze erano la stessa domanda" è falso, ed è il motivo per cui non si è riletto
- **Dove:** `RISULTATI.md:42` "Quasi tutte le differenze erano la stessa domanda, quella dei 28 qui sopra"; `PIANO.md:59` "Una terza rilettura uguale non servirebbe, perché quasi tutte le differenze sono la stessa domanda".
- **Prova,** dai motivi scritti in `rereads/reread-2.csv`. "Il test legge e sceglie l'operazione dopo" spiega `tl_host_driver`, `aou_axi_mgr_driver`, `OcahAxiLiteMasterDriver` e, contando largo, `ibex_icache_core_driver`: **4 differenze su 9 per A, 4 su 7 per C**. Le altre parlano d'altro:
  - `kmac_app_device_driver`: il valore di `req_last` decide `req_ready`;
  - `AHBLiteBFM`: legge `htrans` e `hwrite`;
  - `PcieIfSource`: le risposte copiano tag e indirizzo;
  - `pv_write_driver`, `kv_write_driver`: la sequenza aspetta un'altra interfaccia.
- Tolte quelle quattro restano A 5 su 24 (21%) e C 3 su 24 (12%): **ancora sopra il 10%** del piano. Contro i voti finali `sample.py compare rereads/reread-2.csv` dà A 6 (25%) e C 6 (25%); senza i tre con `reads_back`, 3 e 3 (12%).
- Il foglio non dice che **i voti finali non sono mai passati da una rilettura alla cieca**. Il rilievo 1 mostra che serviva.
- **Rimedio:** scrivere "circa metà", dire che i voti finali non sono stati riletti, e fare un controllo nuovo di tipo diverso: un estratto fra i 128 "dipende", con la domanda "il segnale letto è un'uscita del chip?".

## Medi

### 3. MEDIO. Il limite di "3,3×" per le strade 3 e 4 è sbagliato
- **Dove:** `RISULTATI.md` §4 "**Il limite delle strade 3 e 4:** due viaggi da 1.919 cicli fanno 3.838. Senza un solo calcolo sono già 3,3×"; in breve, punto 4.
- **Prova:** la strada 3 accorcia proprio un viaggio. Il limite è 3.838 − 533 = 3.305 cicli, cioè **3,79×** (3,53× con 288). E `speed.csv` ha già un caso sopra il "limite": `D levers;1919;bell -533 outputs -1000 0 us;250.0;3588.0;3.49`.
- "4× non si raggiunge" resta vero (3,79 < 4), ma di poco, non di molto.
- **Rimedio:** "3,3× con il campanello, al massimo 3,5-3,8× senza".

### 4. MEDIO. Il tempo dei banchi è scritto MISURATO, ma non su lr10 né sulla stessa macchina
- **Dove:** `RISULTATI.md` §3, "Tutto STIMATO, tranne Verilator e il tempo dei banchi" e colonna "(MISURATO)".
- **Prova:** `uvm-packets/RISULTATI.md`: "il costo del banco su lr10: è misurato sul 5×5 e portato su lr10 come stima". 17,1 e 56,9 sono del 5×5 con 22 agenti. 2,29 non è misurato: è 1,29 × 1,77 (`uvm-attach` §5). 36 è di PicoRV32 (`cocotb-k0`). I 19,96 kHz sono di un server AWS.
- `grep -E "5×5|macchin|PicoRV" RISULTATI.md` non trova niente. La revisione del piano (`gstack/01`, rilievo 1) chiedeva di "scrivere che le macchine sono diverse".
- **Rimedio:** "misurato su chip più piccoli e altre macchine, portato su lr10 come stima", con chip e agenti.

### 5. MEDIO. "La velocità onesta da dire oggi" usa un clock mai ottenuto
- **Dove:** `RISULTATI.md` §5, "la velocità onesta da dire oggi è 1,4-1,8× con UVM, 2,4× se il banco non costasse niente".
- **Prova:** sono i numeri a 250 MHz. `multi-fpga/RISULTATI.md`: "250 MHz è un'ipotesi", e anche 229,9 viene da 64 core a 14 stadi. A 229,9 MHz `speed.csv` dà 1,35-1,71 e 2,25.
- **Rimedio:** "1,4-1,7× e 2,2× a 229,9 MHz, STIMATO; 1,4-1,8× e 2,4× se si arriva a 250".

### 6. MEDIO. "I pacchetti bastano quasi sempre" non segue dai dati
- **Dove:** `RISULTATI.md:7`.
- **Prova:** §2 dello stesso foglio dà un intervallo 58-80% (56-79% dopo il rilievo 1), e le due riletture alla cieca erano diverse su questo voto per il 33% e il 29%. Il riassunto mostra solo l'80%.
- **Rimedio:** "Spesso: fra il 56% e il 79% dei casi", nel riassunto.

### 7. MEDIO. Non ogni voto ha una riga che lo prova
- **Dove:** `RISULTATI.md` "con la riga di codice che prova ogni voto".
- **Prova:** in 7 piloti con A ≥ 1 la riga è un'intestazione o un'attesa senza segnale: `AXI4Master` `await ReadOnly()` (quella giusta è `amba.py:228`), `OcahAxiMasterDriver` `await edge`, `OcahAxiSlaveDriver` e `OcahAxiLiteSlaveDriver` (`class ...`), `AxiRam` e `AxiLiteRam` (`async def _read(...)`), `I3cController` (`async def wait_for_ibi_event`). `check.py` controlla solo che la riga esista.
- **Rimedio:** mettere la riga che legge il segnale.

## Bassi

8. **BASSO.** `RISULTATI.md` §3, due celle arrotondate male: "UVM di oggi, 229,9 MHz: **1,3×**" è 1,3514, quindi 1,4; "**4,7**-5,0×" con la corsia è 4,6495, quindi 4,6.
9. **BASSO.** §3 "allora si era presa una cifra tonda, 5.050". Non è un arrotondamento, è un'altra scelta: i programmi scelti da `multi-fpga` §1 hanno `cycles_reactive` 5.041 (corsia) e 5.077 (senza), cioè 2,48 e 2,47×. Qui si usa la mediana di tutti i 30, comprese le divisioni scartate. Così la tabella confronta la mediana ("nel computer") con il programma migliore ("nella FPGA").
10. **BASSO.** §3 "programma migliore con corsia (2.064 cicli)". Nello stesso file c'è 2.046 (`words-1` seme 4), e `speed.csv` lo ha come `A cycles;1919;lowest`. Rimedio: "il migliore dei primi 3 semi".
11. **BASSO.** "nessun banco che risponde a ogni ciclo ha mai girato sul motore". Nel modello sì: `cocotb-k0` (banco cocotb che risponde alla memoria a ogni ciclo, 621.533 cicli sul modello C++ del motore) e `multi-fpga/tests.py:194-200` ("a test bench that answers to the outputs"). Rimedio: "sulla FPGA, né con lr10".
12. **BASSO.** "MISURATO: la lettura senza campanello, 288 cicli". Misurata è la durata di una lettura; il risparmio è un modello (`speed-ideas/IDEE.md:93`: "Misurata è la durata di una lettura; il risparmio è un modello, ed è un massimo").
13. **BASSO.** In breve, punto 3: "4,7-5,4 volte" senza dire che è il caso buono. Con il 15% citato in §3 viene 4,2-4,8×.
14. **BASSO.** "Per 6 i pacchetti non bastano": altri 3 piloti hanno C = `no` con A = 0 (`tmr_cutoff` `Driver`, `SepDrbgScoreboard`, `SepPairInject`) e il foglio non li nomina. In tutto sono 9.
15. **BASSO.** `PIANO.md`, prima rilettura: "su B per 5 (21%)". Il comando del README, con i voti salvati, dà 3 (12%): 5 è senza unire `lento` a `dopo`. La seconda rilettura (5) è contata unendoli; senza, sarebbe 6.

## Che cosa torna
- `check.py`: 1.203 classi, 199 + 1.004, 0 errori (24,5 s). `check.awk`: stessi totali.
- `speed.py` e `speed.awk`: tutti e due uguali a `speed.csv`. Le due estrazioni si rifanno uguali con i semi scritti.
- 552 funzioni, 163 di cocotb; 16 repository su 17 (anche dopo il rilievo 1: a cocotbext-eth resta `EthMacTx`); 25 `stesso`; 28 `reads_back`; 20 fermate e la loro descrizione; 5 su 48; 7 piloti cambiati.
- Tutte le altre celle di §3 e §4, la tabella "una risposta ogni N", 3.131 e 2.277 cicli, i tetti 3,9 / 2,4 / 1,9.
- **Voti riletti sul codice:** una cinquantina, scelti fra i più dubbi, alcuni solo in parte. A parte il rilievo 1 non ho altri voti sbagliati provati. Gli altri 150 circa non li ho riletti; dei motivi degli scarti ho letto l'elenco, senza ricontrollarli sul codice.
