# E3, revisione giro 3: skill gstack `review`, completa, con tutti gli specialisti (25/12/2026)

Guardato 3f973bcb..HEAD (9d51b3f5), solo `lab/rtl-fpga/cl-v4-clock/`, `docs/rtl-fpga/cl-v4-clock/` e il workflow. Prove fatte in copie sotto `/tmp/rev05a`.

**Esito: non pulito. 0 critici, 1 alto, 1 medio, 5 bassi.**

- **L'alto è nel banco di prova, non nel circuito.** La prova 4 (`shell reset`) fallisce sempre su alcuni semi: la corsa completa 51708785134 è già fallita per questo su una macchina, e altre falliranno.
- Il medio e i bassi sono quasi tutti in `INNESTO.md`: la lista per l'ultimo passo ha dei buchi.
- Il resto tiene: generatore, ponte e top dai file veri, prove del ponte adattate, controllo dei vincoli, numeri di `RISULTATI.md`.

## Cosa ha verificato / cosa NON ha verificato
**MISURATO qui:**
- `lint`, `wires` (21 guasti su 21), `connections` (205, 7.071 bit), `constraints` (46), `headers`: passano in forma intera. `fifo`, `crossing`, `start`, `same`, `reset`: passano in forma `--quick`. `bridge` senza errori l'ho lanciato solo nella copia innestata; la forma lunga di tutte queste risulta passata su GitHub;
- `shell reset` e `clock lost`: 40 semi l'uno, a 250 MHz e a caso; `shell reset` con i semi 0, 5, ... 35 a tutte e cinque le frequenze; 7 altri programmi a caso;
- 24 guasti della loro lista (0, 1, 2, 12, 20, 22, 23, 24, 26, 27, 33, 34, 66, 118-123, 125-129): tutti visti;
- 10 errori miei: 2 nel ponte, `RETRY` a 14, 7 nel controllo dei vincoli;
- `space.py` rifatto: numeri uguali. Tempi e DMA rifatti a 200 MHz e per E2, con i 22 programmi: uguali;
- il circuito di `INNESTO.md` §1 applicato davvero in una copia: `fai_ponte.py --controlla` passa, e ponte e top escono uguali a quelli provati, commenti a parte.

**Verificato leggendo:** i file comuni nominati in `INNESTO.md`, `CL.md`, `PIANO-sintesi-v4.md` §4, gli script e i vincoli del kit AWS (c0671419), lo stato e un registro della corsa su GitHub (sola lettura).

**NON verificato:**
- Vivado vero e il MMCM vero: qui non ci sono;
- i 271 programmi interi, le forme lunghe e gli altri guasti: sono nella corsa su GitHub, non finita;
- i tempi in più a 250, 225 e 187,5 MHz: confrontati con `results/crossing_cost.txt`, non rifatti. Il circuito da allora è cambiato solo nei commenti;
- la parte AWS dell'innesto: non è ancora codice, come il documento dichiara.

## I rilievi dei giri prima
| Rilievo | Risolto? | Come l'ho controllato |
| --- | --- | --- |
| 04 n. 1, guasto 27 (era 26) non visto | **Sì** | visto al ciclo 284.518 in forma `--quick` |
| 04 n. 2, porta PCIM scollegata | **Sì** | le porte vengono dal modulo; guasto 127 visto |
| 04 n. 3, i vincoli prendono celle non registri | **Non corretto, con il motivo scritto** | dichiarato in `RISULTATI.md` §4; senza Vivado non si può provare né smentire |
| 04 n. 4 e 04b basso 1, README su 0x30 | **Sì** | ora dice di rileggere 0x30, e che 0x34 e lo scambio non aspettano |
| 04 n. 5, file della tappa prima | **Sì** | tolta la riga `file delete`, la prova nuova fallisce |
| 04 n. 6, clock perso in partenza | **Sì** | da 3 a 14 casi per milione di cicli, 0 errori; se non capita mai la prova si ferma |
| 04 n. 7, coda dei crediti piccola | **Sì** | guasto 128 visto |
| 04b medio 1, `RETRY` | **Sì** | guasto 24 (10) visto, e anche il mio con 14. **Però la prova che lo vede è quella del rilievo 1 qui sotto** |
| 04b medio 2, fili fissi del MMCM | **Sì** | due guasti nuovi, visti |
| 04b medio 3, che fare con il clock perso | **Sì** | README, `RISULTATI.md` §3, piano |
| 04b basso 2, tempi di partenza | **Sì** | "100 us, up to 400" |
| 04b basso 3, passaggio spento | **Sì** | `off` provato in tre casi; vedi il rilievo 6 |
| 04b basso 4, `mmcm_cascade.xdc` | **Sì** | nel piano e in `INNESTO.md` |

## Che cosa della skill è stato fatto
- Letti `SKILL.md`, `sections/` (preambolo, review-army, edge-case-audit), `gate-integrity.md` e l'unico specialista di questa versione, `specialists/cross-cutting.md`. Passata dello specialista fatta da me.
- `gstack-gate-diff 3f973bcb`: 44 pezzi in tutto il ramo, unione compresa. Nei file di E3 nessuna prova tolta o allentata. `Gate edits: none`.
- `gstack-review-precision gate`: non lanciato, zero critici.
- Non fatti, per incarico: altri agenti, telemetria, registro personale, correzioni.

## Rilievi

### 1. ALTO: la prova 4 (`shell reset`) fallisce sempre su cinque casi della lista ufficiale
**Dove:** `bench/clock_cores.py:134-135` (`break_it`, caso 3).
**Prova, qui:** `run_tests.py --mhz 250,225,200,187.5,random 'shell reset:0' ... 'shell reset:35'`
```
WRONG 250 MHz, shell reset 10: cycle 37552: FPGA 0: write with the modules stopped
WRONG 187.5 MHz, shell reset 30: cycle 49384: FPGA 0: write with the modules stopped
WRONG random MHz, shell reset 5: cycle 42852: 0x34 reads 131072002 after the reset of the shell
WRONG random MHz, shell reset 10: cycle 33059: FPGA 0: read with the modules stopped
WRONG random MHz, shell reset 20: cycle 29243: FPGA 1: read with the modules stopped
```
**Prova, su GitHub:** corsa 51708785134, `--mhz 250 --part 0/2`: `WRONG 250 MHz, shell reset 10 ... cycle 37552`, `NOT PASSED`. È lo stesso ciclo. Le macchine a 187,5 e a caso non hanno ancora finito: mi aspetto gli altri quattro, perché i semi sono fissi.

Le cause sono due:
- **Quattro casi su cinque: l'arbitro si spegne troppo presto.** `mem.on = false` ("da qui nessuno usi il bus") sta prima dei 0-5 cicli che passano fra la perdita del clock e il reset. In quei cicli lo scambio lavora ancora, e fa bene. In una copia ho spostato la riga dopo quei cicli: i quattro casi passano, e il seme 5 resta.
- **Il seme 5 a caso: reset di 1 ciclo, clock perso nello stesso istante.** Il circuito vede la perdita circa 3-4 cicli dopo (i registri di `u_locked`, dal codice), a reset già finito. Quindi va in LOST e ci resta fino al reset dopo: 0x34 dice "perso". L'host è avvisato e niente si blocca, ma il banco aspetta che riparta.

**È nuovo?** L'errore c'era già a 3f973bcb, su altri semi (250 MHz: 21 e 34; 187,5: 6 e 11). Questo giro ha cambiato quali semi lo prendono.
**Danno:** la prova 4 non si può chiudere e la corsa completa finisce "NOT PASSED". Fallisce a voce alta.
**Correzione:** spostare `mem.on = false` dopo i cicli prima del reset. Per il seme 5, accettare "perso" quando la perdita cade in quei pochi cicli prima della fine del reset, e poi rifare il reset. Va anche precisata la frase di `RISULTATI.md:77` "ora ci riprova ogni 262 µs": in quella finestra non riprova. Poi si rilancia tutto `shell reset`, 40 semi per 5 frequenze.

### 2. MEDIO: seguendo la lista di `INNESTO.md` §4 una prova di E2 fallisce
**Dove:** `INNESTO.md` §4.
**Prova:** applicato il §1 in una copia, poi `cl-v4-exchange/run_tests.py --quick reset`:
```
WRONG register 0x30 and bit 4 of 0x08: ERROR at cycle 4616: bit 4 is on for no reason
```
- **Manca un file:** `cl-v4-exchange/bench/reset_bench.cpp`. L'ingresso nuovo del ponte resta a un valore a caso. `bridge_tests.py` lo sa e lo mette a 0, la lista no.
- **C'è un file di troppo:** `banco/macchina_finta.sv` "con l'ingresso nuovo del ponte". Quel file è il modulo `fnx_macchina`, sotto il ponte: l'ingresso non lo riceve. `bridge_tests.py` lo copia senza cambi.
- **Il contratto è a metà:** la lista dice che cambia il bit 2 di 0x08. Cambia anche il **bit 4**: `fnx4_cl.sv:335` usa lo stesso segnale `p_scrittura_in_corso`, ed è quello che si è acceso qui sopra. Il piano (§3) lo dice.

**Danno:** fallisce a voce alta, ma chi fa l'innesto cerca l'errore nel circuito.
**Correzione:** aggiungere `reset_bench.cpp` e il bit 4, togliere `macchina_finta.sv`.

### 3. BASSO: `make_rtl.py --check` non dice quali file ha cambiato K1
**Dove:** `INNESTO.md` §5 punto 1; `make_rtl.py`, `check`.
**Prova:** cambiato `core-v4/rtl/fnx4_core.sv` in una copia:
```
sources.txt: a file of another folder has changed since these tests, or the list is another one      (uscita 1)
```
Si ferma, ma non dà nessun nome.
**Correzione:** stampare le righe diverse di `sources.txt`, o indicare `cl-v4-exchange/make_rtl.py --check`, che i nomi li dà (letto nel codice).

### 4. BASSO: dopo l'innesto `make_clock.py` cambia la frequenza solo nella copia
**Dove:** `INNESTO.md` §1; `make_clock.py`, `paths`. `make_clock.py` non è mai nominato in `INNESTO.md`.
**Prova:** nella copia innestata, `make_clock.py --mhz 225`:
```
cl-v4-clock/rtl/fnxk_clock_cfg.vh:`define FNXK_MHZ10 2250
core-v4-shell/rtl/fnxk_clock_cfg.vh:`define FNXK_MHZ10 2000
```
I vincoli passano a 225 e il circuito vero resta a 200.
**Danno:** il controllo previsto prima di accendere lo vedrebbe, se viene scritto.
**Correzione:** scrivere nella lista che `make_clock.py` deve scrivere nei file veri.

### 5. BASSO: la riga sui vincoli in `INNESTO.md` §2 è imprecisa e le manca una richiesta
**Dove:** `INNESTO.md:25`: "**con questo nome**, l'unico che `synth_CL_TEMPLATE.tcl` legge".
**Prova:** lo script ne legge due per nome, righe 91-94: `cl_synth_user.xdc` e `cl_timing_user.xdc`.
L'incarico (punto 9) chiede anche che "la prova prende quei nomi dagli script veri". Nella lista non c'è.
**Correzione:** "uno dei due nomi che legge", e aggiungere che la prova li prende dallo script.

### 6. BASSO: tre righe del controllo dei vincoli si possono togliere e la prova passa lo stesso
**Dove:** `aws/check_crossings.tcl`, ramo `off` e riga "report_bus_skew says nothing"; `aws/try_constraints.py`.
**Prova:** una modifica alla volta in una copia, poi `try_constraints.py`:
| Tolto | Esito |
| --- | --- |
| nel ramo `off`, la ricerca delle celle `g_queues` | `ALL PASSED: 46 cases` |
| nel ramo `off`, la ricerca di `clk_core` | `ALL PASSED: 46 cases` |
| "report_bus_skew says nothing" | `ALL PASSED: 46 cases` |

Le altre quattro righe che ho tolto o allentato (cancellazione del file, numero dei passaggi, frequenza, `ASYNC_REG`) fanno fallire la prova.
**Danno:** nessuno oggi, il controllo è giusto.
**Correzione:** due casi con `off`, uno con le sole celle e uno con il solo clock, e un caso con il rapporto vuoto.

### 7. BASSO: in `RISULTATI.md` §2 una colonna ha il nome sbagliato
**Dove:** `RISULTATI.md`, tabella "Caricare dall'host", "la chiamata più lunga".
**Prova:** `results/crossing_cost.txt` dice "longest **request** in all the programs". Il piano (§5, prova 7) distingue la richiesta PCIS più lunga dalla chiamata da 8 KB; di questa c'è solo la media.
**Danno:** i numeri sono giusti, e la frase sotto (8 µs per una richiesta) usa il dato giusto.
**Correzione:** "la richiesta più lunga".

## Le domande dell'incarico
- **Il codice cambiato è giusto?** Sì, tranne il banco del rilievo 1. Le prove del ponte guardano davvero il nostro ponte: due errori miei messi lì sono stati visti.
- **`RISULTATI.md` è vero?** I numeri tornano con `results/*.txt`. Da correggere la colonna del rilievo 7 e la frase del rilievo 1. Alla prova 4 "IN CORSO" va aggiunto che ha già un caso fallito.
- **`INNESTO.md` è completo?** Il §1 sì, provato. I §2, §4 e §5 no: rilievi 2, 3, 4 e 5. I posti nominati esistono tutti; `macchina_finta.sv` esiste ma non va cambiato.

**Pre-Landing Review: 7 rilievi (0 critici, 1 alto, 1 medio, 5 bassi). Verdetto: non pulito.**
