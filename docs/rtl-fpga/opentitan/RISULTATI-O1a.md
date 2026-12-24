# O1a: Verilator su OpenTitan, misurato (24/12/2026)

**Cosa vendiamo e a chi:** simulazione RTL più veloce, per chi sviluppa chip. Qui si misura solo il concorrente gratis, Verilator, su un chip vero e intero. Il nostro motore non è misurato.

## In breve
**Sì: OpenTitan intero gira in Verilator 5.054 e i due programmi del piano finiscono con PASS.**
- **Velocità migliore misurata:** circa **24.600 cicli al secondo**, con 4 thread e compilazione su un profilo, sul più nuovo dei tre server provati; 10.700 sul più vecchio (9.600-9.800 sui programmi interi). Senza profilo, le opzioni di OpenTitan vanno circa la metà delle nostre (misurato sugli altri due server).
- **Costo:** 0 €.
- **Per noi:** 5,5 volte Verilator su questo chip vuol dire circa **135.000 cicli al secondo** sul server più nuovo (4 thread su 2 core; con più core non è misurato), non i 3.500 scritti nel piano, che servono solo contro le ore pubblicate di VCS. **Superato il 24/12 sera:** il 5,5× è la condizione del motore su lr10 con 8 FPGA. La soglia di OpenTitan dipende da quante FPGA servono: `PIANO.md` §6.

## Cosa ha verificato / cosa NON ha verificato
- **MISURATO qui:** cicli, secondi ed esito di ogni corsa (`lab/rtl-fpga/opentitan/results/`), con `measure.sh`. I secondi sono presi due volte, dal programma di OpenTitan e da fuori: uguali a 0,2 s. I rapporti sono calcolati da `compare.py` e rifatti in `compare.awk`: stessi numeri.
- **Controllo che la versione veloce faccia lo stesso lavoro:** sul programma OTP intero la versione "opentitan", quella veloce e quella con profilo stampano lo stesso testo (stesso md5) e finiscono con PASS, in 3.955.437, 3.955.438 e 3.955.438 cicli. Il ciclo di differenza nasce nel banco, non nel chip: `sw_test_status_if.sv` scrive `sw_test_done` con un'assegnazione immediata, e `chip_sim_tb.sv` lo legge sullo stesso fronte in un altro processo, quindi il simulatore può accorgersi della fine un fronte dopo. Nei primi 500.000 cicli dell'altro programma il testo è uguale in tutte le versioni.
- **NON verificato:** la velocità del nostro motore su questo chip; Verilator con più di 4 thread o su una CPU da ufficio; VCS sulla nostra macchina; quanto pesano il banco UVM e la copertura nelle ore pubblicate.

## Risultati
**Container:** Intel Xeon a 2,60 GHz (Ice Lake), 4 CPU virtuali, 16 GB. Primi 500.000 cicli di `csrng_edn_concurrency_test`.

| Versione | Thread | Corse | Cicli al secondo, mediana (min-max) |
| --- | --- | --- | --- |
| opentitan: opzioni di OpenTitan (onde compilate ma spente, registro delle istruzioni scritto su disco, g++ `-Os`) | 4 | 1 | 4.296 |
| veloce con g++ 13 | 1 | 1 | 3.698 |
| veloce: senza onde, RVFI e controlli, `-O3 --x-assign fast --x-initial fast --no-assert`, clang 18 `-O3 -march=native` | 1 | 4 | 5.868 (4.558-6.010) |
| veloce | 2 | 4 | 6.946 (6.849-9.141) |
| veloce | 4 | 6 | 8.452 (7.289-10.060) |
| veloce, thread bilanciati su un profilo | 4 | 2 | 8.403 (7.987-8.818) |
| **veloce, thread e C++ compilati su un profilo** | 4 | 5 | **10.684 (8.547-11.765)** |

Le righe esatte dei comandi sono in `build_sim.sh`. **Perché "opentitan" va la metà:** traccia delle istruzioni (212 MB scritti nella corsa OTP), compilatore, livello di ottimizzazione e controlli. Questi ultimi la 5.054 li accende da sola, mentre la 4.210 di OpenTitan li teneva spenti: con la loro versione la differenza può essere minore. Quanto pesa ogni cosa non è misurato.

**Programmi interi, una corsa ciascuno, tutti PASS:**

| Programma | Versione | Cicli | Secondi | Cicli al secondo |
| --- | --- | --- | --- | --- |
| `otp_ctrl_mem_access_test` | veloce, 4 thread | 3.955.438 | 459,8 | 8.603 |
| `otp_ctrl_mem_access_test` | con profilo, 4 thread | 3.955.438 | 410,5 | 9.636 |
| `otp_ctrl_mem_access_test` | opentitan, 4 thread | 3.955.437 | 759,2 | 5.210 |
| `csrng_edn_concurrency_test` | veloce, 4 thread | 20.555.994 | 2.135,2 | 9.627 |
| `csrng_edn_concurrency_test` | con profilo, 4 thread | 20.555.994 | 2.093,7 | 9.818 |

**Quanto ballano i numeri:** la stessa versione, a macchina libera, cambia fino al 38% fra la corsa più lenta e la più veloce. Dove misurato, il tempo ceduto ad altre macchine (`host`) è al massimo lo 0,2%. Quello di altri programmi (`others`) è al massimo lo 0,3% con 4 thread nel container e lo 0,5% sulla terza macchina; con 1 e 2 thread esce negativo (fino a -2,9%), quindi lì non è affidabile. La causa non è trovata. Il profilo è preso sui primi 500.000 cicli di CSRNG, quindi in quella riga gioca in casa; sui programmi interi il guadagno è del 12% (OTP, che il profilo non ha visto) e del 2% (CSRNG), una corsa ciascuno: dentro a questo ballo.

**Seconda macchina (GitHub Actions, gratis):** Intel Xeon Platinum 8573C, 4 CPU virtuali (2 core con 2 thread), 16 GB. Stessi script; ROM, flash e OTP ricompilate e uguali (nel file OTP cambia solo la data scritta nel commento).

| Versione | Thread | Primi 500.000 cicli, 3 corse: mediana (min-max) | OTP intero | CSRNG intero |
| --- | --- | --- | --- | --- |
| opentitan | 4 | 8.347 (8.210-8.576) | – | – |
| veloce | 1 | 9.107 (8.945-9.141) | – | – |
| veloce | 2 | 13.928 (13.928-14.006) | – | – |
| veloce | 4 | 17.065 (16.949-17.065) | 17.280, PASS | 17.059, PASS |

I cicli dei due programmi interi sono gli stessi del container, all'unità. Qui le corse uguali cambiano al massimo del 4,5%.

**Terza macchina (GitHub Actions, gratis):** Intel Xeon 6973P-C, 4 CPU virtuali (2 core con 2 thread), 16 GB. GitHub assegna la CPU a caso, quindi queste righe si confrontano solo fra loro (`results/github-7.txt`).

| Versione | Thread | Primi 500.000 cicli, 3 corse: mediana (min-max) | OTP intero | CSRNG intero |
| --- | --- | --- | --- | --- |
| veloce | 4 | 21.834 (21.834-22.124) | – | – |
| **veloce, thread e C++ compilati su un profilo** | 4 | **24.631 (24.155-25.510)** | 24.691, PASS | 24.553, PASS |

Qui il profilo dà il 13% in più sui primi 500.000 cicli, gli stessi su cui è stato preso. Sui programmi interi la velocità resta la stessa, anche su OTP, che il profilo non ha visto; la versione senza profilo lì non è stata misurata. I cicli sono gli stessi delle altre macchine, e così il testo dei primi 500.000. Le corse uguali cambiano al massimo del 5,6%.

## Che cosa vuol dire per noi
1. **La soglia dura su questo chip è contro Verilator, non contro le ore pubblicate di VCS.** 5,5 volte Verilator vuol dire 135-136 kHz sulla macchina più nuova, 94-95 sulla seconda (senza profilo) e 59 su quella più vecchia (53-54 sui programmi interi). Dipende quindi molto dal computer del cliente: il confronto va fatto dichiarando la macchina. Quanto farà il nostro motore qui non è stimato: serve il numero di operazioni (O1b, O3). **Superato il 24/12 sera:** il 5,5× è la condizione del motore su lr10 con 8 FPGA. La soglia di OpenTitan dipende da quante FPGA servono: `PIANO.md` §6.
2. **La soglia di 3,5 kHz del piano (§1) non basta come segnale.** È quella per fare 5 volte le ore pubblicate di VCS, con banco al 20% e pacchetti. Verilator gratis la supera già con un thread (5,9 e 9,1 kHz, mediane). Se O3 desse, per esempio, 5 kHz, saremmo sopra quella soglia e più lenti di Verilator. O3 va quindi letto contro tutti e due i numeri.
3. **Non vuol dire che Verilator batte VCS.** Il rapporto grezzo è 58-61 volte sulla macchina più nuova, ma le corse di VCS hanno il banco UVM, la copertura, un chip con i modelli analogici, una macchina non dichiarata e, per CSRNG, una sorgente di casualità più veloce (`rng_srate_value` 15-20 contro 120). Quanto pesa ognuna di queste cose non si sa.
4. **Per Verilator OpenTitan sta fra i chip piccoli e il Rocket a 64 core, più vicino al secondo.** Con un thread fa 9,1 kHz, contro 276 del Rocket grande e 1,30 del 64 core, su un'altra macchina GitHub (`lab/rtl-fpga/verilator-veloce/RISULTATI.md`): i rapporti sono indicativi. In quella stessa prova il nostro vantaggio stimato era grande sul Rocket a 64 core e mancava sui chip piccoli. Da che parte cada OpenTitan lo dicono O1b e O3, non questa misura.

## Differenze dal chip di `all.sv` (quello che leggerà il nostro traduttore)
| | Banco misurato qui | `all.sv` (`prepare.sh`) |
| --- | --- | --- |
| `SYNTHESIS` | non definito: ci sono il caricamento di ROM, OTP e flash e il codice di sola simulazione | definito: memorie vuote |
| Attorno al chip | `chip_sim_tb`: modelli in C di UART, SPI, USB, GPIO e debug, e la memoria finta dove il programma scrive l'esito | niente |
| Velocità della sorgente di casualità | in simulazione la sceglie `$urandom` all'avvio (con il seme fisso di Verilator, sempre lo stesso valore, ma non per forza quello di `all.sv`). Qui è fissata con `+rng_srate_value=120 +entropy_rate_value=5` | gli stessi due valori, fissi (`rng.sv`, `ast.sv`) |
| Celle di base | generate da FuseSoC, con la scelta della tecnologia | quelle generiche rinominate |
| `RV_CORE_IBEX_SIM_SRAM`, `DMIDirectTAP` | definiti: finestra per l'esito e collegamento del debug | non definiti |
| RVFI (registro delle istruzioni) | solo nella versione "opentitan" | non definito |

Uguali nei due: `AST_BYPASS_CLK`, `IBEX_CUSTOM_PMP_RESET_VALUES`, `PRIM_DEFAULT_IMPL`. Per O2 i due valori della casualità vanno passati sempre: senza, i due chip possono avere sorgenti di velocità diversa e il confronto ciclo per ciclo non torna.

## Come si rifà
1. `programs.sh` compila i due programmi con gli strumenti di OpenTitan. La rete del container non arriva ai server di Bazel, quindi lo fa GitHub Actions (`.github/workflows/opentitan.yml`, 7-10 minuti, 0 €); `images_from_log.py` prende le immagini dal registro e controlla lo sha256.
2. `build_sim.sh setup` e `build_sim.sh build` costruiscono il simulatore: da 1 a 4 minuti di Verilator e da 1 a 6 di compilazione.
3. `measure.sh` parte solo se sulla macchina non gira altro, e scrive una riga.

**Che cosa ha chiesto Verilator 5.054, oltre alle opzioni di OpenTitan:** `-std=c++17`, `--no-timing` (previsti dal piano) e `-Wno-ENUMVALUE`, per un solo errore: un collegamento del modulo di debug passa 2 bit a un tipo enumerato. Nessun file di OpenTitan è stato cambiato. La 4.210 non è servita.

## Revisione
| Giro | gstack | Revisore esterno | Dopo |
| --- | --- | --- | --- |
| 1, codice | 0 / 0 / 3 / 4 (`gstack/02`) | – | corretti tutti, provati con simulatori finti; su GitHub `measure.sh` si è poi fermato con gawk (corsa 6), corretto dopo |
| 2, risultati | 0 / 0 / 4 / 3 (`gstack/03`) | 0 / 0 / 2 / 3 (`gstack/04`) | corretti tutti |
| 3, correzioni | – | 0 / 0 / 0 / 4 **PULITO** | corretti con il testo del revisore |
| 4, terza macchina e unione | 0 / 0 / 0 / 3 (`gstack/05`) | 0 / 0 / 0 / 1 **PULITO** (`gstack/05`) | corretti tutti |
| 5, correzioni | – | 0 / 0 / 0 / 0 **PULITO** | niente da correggere |

I voti sono critici / alti / medi / bassi.
