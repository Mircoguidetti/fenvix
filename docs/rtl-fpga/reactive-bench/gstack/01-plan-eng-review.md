# gstack `plan-eng-review` su `../PIANO.md` (26/12/2026)

**Verdetto: NON pulito. 0 critici, 3 alti, 5 medi, 1 basso.** Lo studio risponde alla domanda di `CONTROLLO-26-12.md` §4 e le tre domande sono quelle giuste. Prima di classificare vanno però corretti i tre alti: due cambiano quali piloti si contano e con che voto, uno cambia il risultato della velocità.

**Skill:** gstack 1.115.0.0, commit `759ed4243758be37786b2d61ba9630a17188f624`, sessione non interattiva.
**Seguite:** ambito, poi architettura, qualità, prove e velocità, con la regola "niente rilievo senza prova".
**Non fatte:** avvio e telemetria, ricerca web, registri di gstack (si scrive solo questo file), voce esterna (Codex non è installato). I rimedi sono la mia raccomandazione: **deciso da Claude, da rivedere**.
I banchi pubblici sono stati solo letti, mai eseguiti.

## Alti

**1. ALTO. §5: il tempo del banco UVM è quello sbagliato.**
- Piano: "si aggiunge, da tutte e due le parti, quello MISURATO nel repository (UVM in `../uvm-attach/`...)".
- Quel numero è di UVM **con i pacchetti**: con 22 agenti 1,29 µs per ciclo (2,29 corretto), con una fermata ogni **1.020 cicli** (`uvm-attach/RISULTATI.md` §5). Qui si studia il banco che risponde a ogni ciclo, attaccato ai segnali. Il suo costo è in `../uvm-packets/RISULTATI.md` §4: 56,9 µs, 17,1 se corretto (22 agenti).
- Conto, rifatto in Python e awk: Verilator 1/19,96 kHz = 50,1 µs; motore 5.041 cicli a 250 MHz = 20,16 µs; velocità = (50,1 + banco) / (20,16 + banco).

| Banco | µs per ciclo | Velocità |
| --- | --- | --- |
| nessuno | 0 | 2,48 |
| UVM con i pacchetti (quello del piano) | 1,29 / 2,29 | 2,40 / 2,33 |
| UVM ai segnali, corretto | 17,1 | **1,80** |
| cocotb, K0 | 36,3 | 1,53 |
| UVM ai segnali, di oggi | 56,9 | **1,39** |

- **Rimedio:** per UVM che risponde a ogni ciclo usare 17,1 e 56,9 da `uvm-packets` §4. Tenere 1,29 / 2,29 solo per il caso "risposta nella FPGA", e scrivere che le macchine sono diverse.

**2. ALTO. §3: non è detto se si vota la classe sola o la classe con chi le dà i dati.** Lo stesso pilota prende due voti diversi.
- Esempio: `ibex_mem_intf_response_driver.sv`. Nella classe si aspetta `request` e si scrivono i dati ricevuti dalla sequenza: da sola è A = 1.
- Ma quei dati li calcola `ibex_mem_intf_response_seq_lib.sv` dall'indirizzo che esce dal chip: `p_sequencer.addr_ph_port.get(item)`, poi `req.data = read(aligned_addr, ...)`. Con la sequenza è A = 2 e C = "sì, con memoria".
- "Nel dubbio il peggiore" non basta: chi legge solo la classe non vede nessun dubbio. E il §4 chiede una riga di prova sola, "file, classe".
- **Rimedio:** si vota il pilota **con la sequenza di serie che lo alimenta** e, se A = 2 viene da lì, la riga di prova è quella della sequenza. Se la sequenza non c'è nel repository, scriverlo.

**3. ALTO. §2: la definizione di pilota ne perde molti, proprio fra quelli che rispondono.**
- **tvip-axi, in elenco, può dare zero piloti.** `tvip_axi_master_write_driver` e i suoi tre simili scrivono i segnali, ma derivano da `tue_component`, non da `uvm_driver`. `tvip_axi_master_driver` deriva da `tue_driver`, che nel clone non c'è, e non scrive niente: esce come "base che non scrive niente".
- **Caliptra: 19 classi** derivano da `uvmf_driver_base`, che nel clone non c'è (`grep "class uvmf_driver_base"`: 0 righe). Nessuna delle 19 ha una scrittura `<=`: scrive il file `*_driver_bfm.sv` accanto, per esempio `mbox_sram_resp_o.rdata.data <= ...`.
- **cocotbext-axi:** `list_cocotb.py` dà **0 righe** per `AxiMaster`, `AxiSlave` e `AxiRam` (`grep -c` sull'uscita: 0). Scrivono attraverso `StreamSource`, creata da `define_stream`. `StreamSource` da sola è A = 1; `AxiSlaveRead` legge `araddr` e risponde con i dati di quell'indirizzo, cioè A = 2 "con memoria".
- **Rimedio:** pilota = il componente che il test usa, **anche se scrive attraverso un'altra classe o un'interfaccia**. Valgono anche `tue_driver` e `uvmf_driver_base`. Le classi interne non si contano da sole. Per cocotb aggiungere a mano le classi che ne creano altre che scrivono.

## Medi

**4. MEDIO. §3 B: `stesso` e `dopo` si sovrappongono.** "Prima del fronte dopo" e "al fronte dopo" descrivono la stessa risposta: si legge al fronte k, si scrive subito dopo, il chip la vede al fronte k+1.
- È il caso normale: K0 misura che "un ingresso scritto subito dopo il fronte entra nel ciclo dopo". Lo stesso per `mem_driver.sv` di dual-core-ooo-riscv, che legge al fronte di salita e scrive a quello di discesa.
- In più il §5 vale solo per una risposta al ciclo dopo: `fnx_rt.h` dice "inputs(k) is called only after outputs(k - 1)". Per una risposta che serve nello stesso ciclo k quel conto non vale, e il piano non lo dice.
- **Rimedio:** `stesso` = l'ingresso del ciclo k dipende da un'uscita dello stesso ciclo k; `dopo` = l'ingresso di k+1 dipende dalle uscite di k. Scrivere che `stesso` è fuori dal conto del §5. Dire anche l'ordine dal peggiore: `stesso`, `dopo`, `lento`.

**5. MEDIO. §2: "una classe con lo stesso nome nello stesso repository conta una volta" unisce piloti diversi.** In VeeR EL2 succede con 4 nomi:
- `TlDriver` in tre file, con 8, 25 e 9 scritture; `MemDriver` in due, 10 e 8; `Axi4LiteBFM` in due, 17 e 8; `BusDriver` in quattro.
- Non sono copie: il `TlDriver` di `dec_tl` scrive e aspetta un tempo fisso, quello di `dec_tlu_ctl` scrive i registri CSR su più fronti di clock.
- In corundum invece la regola serve: `PcieIfSource` è in 26 file con le stesse scritture.
- **Rimedio:** conta una volta solo se il **testo della classe** è uguale, non il nome.

**6. MEDIO. §1: la frase sulla scelta dei banchi non è vera.** "Sono i banchi pubblici già citati nel repository" in tre file.
- `grep -ci` sui tre file: **tvip-axi 0, corundum 0**.
- Al contrario NVDLA (in `SCELTA.md` e `github-controllo.md`) e ChiselAIA di XiangShan ("ChiselAIA test cocotb") sono citati, e anche clonati, ma nel piano non ci sono e non è detto perché.
- **Rimedio:** aggiungerli, o scrivere una riga per ogni escluso con il motivo, e dire da dove vengono tvip-axi e corundum. Farlo prima di classificare.

**7. MEDIO. §4: due controlli non possono fallire.**
- Punto 3: "un campione scelto a sorte... e poi si confronta". Mancano quanti piloti, come si sorteggia e che cosa succede se i voti sono diversi: qualunque risultato passa.
- Punto 2: "che non manchi nessun pilota della lista". Per cocotb la lista è `list_cocotb.py`, che ha già perso `AxiRam` (rilievo 3); per UVM non c'è nessun programma che la fa.
- **Rimedio:** almeno 20 piloti, o tutti se sono meno, con seme scritto prima e una parte fra gli A = 0. Se più del 10% dei voti A o C è diverso, si rileggono tutti. Un programma anche per la lista UVM, e ogni riga scartata resta scritta con il motivo.

**8. MEDIO. §5: per "uscite prima e ingressi dopo" i dati non ci sono.** Il file indicato non contiene l'ultima uscita né il primo ingresso (`grep -c "last_output\|first_input"`: 0). Se ne ricava solo la differenza: per esempio 1.197 cicli per `words-1` seme 3 con la corsia.
- Portare a zero quella differenza non è il limite: con l'ultima uscita a 200 e il primo ingresso a 1.500, la formula dà 200 + 5 + 3.838 + 1 − 1.500 = 2.544, sotto i 3.844 di "differenza zero". Il limite sicuro è `cycles`, che `compile_multi.py` mette come minimo.
- **Rimedio:** dare questa voce come "se la differenza scende di X", non come guadagno, e usare `cycles` come limite che nessuna strada supera.

## Basso

**9. BASSO. §5: formula e righe scelte.**
- La formula scritta dimentica un pezzo di `assemble`: `reactive + step - 1`. Con 324 core sono 33 cicli su circa 5.000. I valori del file lo contengono già: conta solo per chi rifà il conto a mano.
- Le 60 righe sono 30 con lo scambio a 1.919 (da 4.646 a 5.570 cicli, cioè 2,70-2,25×) e 30 a 2.700 (2,02-1,76×). Il piano non dice quale numero va in testa. **Rimedio:** la mediana e i due estremi, separati per scambio.

## Che cosa va bene
- Le regole sono scritte prima di leggere i piloti, e il §6 dice che cosa lo studio non prova.
- I cicli sono presi dai programmi veri: le righe sono davvero 60, e tutte hanno `cycles` e `cycles_reactive`.
- I commit di `repos.csv` sono gli stessi dei cloni.
- La spesa è 0 € e nessun file in uso viene cambiato.
