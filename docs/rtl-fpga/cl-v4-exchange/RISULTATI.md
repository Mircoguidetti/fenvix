# E2, risultati: lo scambio fra FPGA nel circuito v4, e le memorie dei core nelle URAM (24/12/2026)

**Sì, tutti e due i pezzi funzionano in simulazione.** Lo scambio vero è al posto dell'anello di prova, e programma e dati di ogni core stanno in due URAM. I 271 programmi passano dal circuito intero, 0 sbagliati.
**Quanto si guadagna (STIMATO):** circa 7,5 Block RAM per core, cioè 480 con 64 core, in cambio di una URAM in più per core. La sintesi vera del 24/12 usava 12,5 Block RAM e 1 URAM per core (RIPORTATO); adesso Yosys ne conta 5 e 2.
**Velocità (STIMATO):** il percorso più lungo resta quello di oggi, al più l'1 % in più.
**Che cosa manca:** Vivado. Se il circuito tiene il clock lo dice solo la prossima sintesi, che si paga e non è in questo lavoro.

Codice: `lab/rtl-fpga/cl-v4-exchange/` (in inglese). Piano: `PIANO.md`. Costo: 0 €. Nessun server acceso, nessun file degli altri cambiato.
Le scelte sono "decise da Claude, da rivedere".

Parole: **CL** è la parte nostra dentro la FPGA di AWS; **ponte** è il pezzo della CL che porta le richieste del programma host ai core; **lotto** è un pacco di dati fra due FPGA; **URAM** e **Block RAM** sono le memorie della FPGA, grandi e piccole; **guasto** è un errore messo apposta per vedere se le prove lo trovano; **regola 7** è l'ordine per accendere e spegnere lo scambio (`scambio-pcim/SCAMBIO.md` §4); **`rst`** è l'azzeramento dei core; **`fermo`** è il segnale con cui una FPGA dice che il suo scambio è spento e vuoto.

## Cosa ha verificato / cosa NON ha verificato
- **MISURATO in simulazione (Verilator 5.054):** i programmi, il ponte, la regola 7, i guasti, il confronto fra core nuovo e core di oggi. Gli esiti sono in `results/tests.txt` e `results/faults.txt`.
- **MISURATO con Yosys, STIMATO per Vivado:** Block RAM, URAM e percorso più lungo (`results/space.txt`). Il ritardo di uscita della URAM AMD non lo pubblica: si usano 2,0 ns, il massimo possibile con i 500 MHz che dichiara (DS923, tabella 34).
- **NON verificabile gratis:** il clock vero, che cosa fa Vivado con queste memorie, la shell vera di AWS e i tempi veri fra le FPGA.
- **La lettura ufficiale della sintesi non c'è ancora:** `SINTESI-V4-24-12.md` ha solo numeri RIPORTATI. Dicono "si tiene il core v4", quindi il pezzo 2 si è fatto. Se il file intero dicesse strada B, il pezzo 1 servirebbe uguale.
- **Il programma host vero non c'è (H1):** qui i comandi li dà un banco di prova, dalle porte della shell.

## 1. Le prove di chiusura
| # | Prova | Esito |
| --- | --- | --- |
| 1 | i 271 programmi "core v4 vero" dalla CL intera, da 1 a 4 FPGA, passando solo dalle porte della shell | **271 giusti, 0 sbagliati**, 13,8 milioni di cicli, 31.026 lotti con l'host. Altri 29 non si compilano per queste misure: è così anche nella prova di partenza |
| 1 | misure (`DP`, `CN`, `NLOT`...) cambiabili dal top, con i valori di oggi se non dette | sì: provate con due gruppi di misure diverse, e rilette dai registri quando non si dice niente |
| 2 | `prove4.py` intero con il core nuovo, contro il modello | **2.022 programmi, 0 sbagliati**, più 20 fatti apposta (240 coppie di quarti, vedi sotto) |
| 2 | gli stessi programmi con core nuovo e core di oggi affiancati: registri e uscite a ogni ciclo, memorie una riga per ciclo | gli stessi 2.042, **0 differenze** |
| 2 | gli stessi programmi con una memoria che dà a caso la parola letta mentre la si scrive | gli stessi 2.042, **0 sbagliati** |
| 3 | le prove del ponte di oggi sul ponte nuovo | tutte passate |
| 3 | registro nuovo 0x30 e bit 4 di 0x08, 24 semi da 10 milioni di cicli | 0 errori |
| 3 | `prove_cl4.py`, gruppo per gruppo | tabella nel §2 |
| 4 | scambio pieno, spegnimento, `rst` dei core, sessione nuova | 32 casi giusti: dopo il `rst` non arriva nessun lotto vecchio. **Senza `rst` 16 casi su 16 falliscono**, e perché arriva davvero roba vecchia |
| 4 | scambio pieno, e poi l'host ricomincia a leggere | 32 casi giusti: ogni riga fermata arriva, ed è quella giusta |
| 5 | guasti, uno alla volta | **174 su 174 a posto:** 170 visti, e 4 che non cambiano niente (il perché è scritto accanto a ognuno). Le stesse prove passano sul circuito senza guasti |
| 6 | il top con le porte di AWS | 0 avvisi dai nostri file; Yosys non trova segnali comandati due volte |
| 6 | Block RAM e URAM per core | **5 e 2**, cioè il massimo ammesso. Il core di oggi (21 e 0) e il core nuovo senza la richiesta di URAM (13 e 1) sono oltre, come devono |
| 7 | elenco dei cambi da riportare | §3 |
| 8 | revisioni | §4 |

Con Yosys il percorso più lungo del core nuovo è 0,92-0,94 volte quello di oggi, quello della CL 1,00-1,01.

**Un limite della prova dei 2.022 programmi:** da sola non arriva al caso difficile, cioè leggere una parola mentre se ne scrive un'altra della stessa riga (nessuna volta in 1.528 casi, contati dal primo revisore). Per questo c'è un programma fatto apposta, con tutte le 12 coppie possibili. Se la memoria dà a caso la riga intera, 20 programmi su 20 sbagliano: la prova quindi vede il problema.

## 2. Che cosa resta delle prove di `prove_cl4.py`
| Gruppo | Adesso | Nella CL nuova |
| --- | --- | --- |
| `specchio` | resta | `mirror`: 24 programmi, 2 FPGA che si scambiano gli stessi lotti con lo scambio vero |
| `fermata` | resta | `stop`: 24 programmi |
| `incroci` | cambia | `crowded`: 12 programmi. Il freno dell'anello non c'è più: cambiano i tempi di partenza |
| `comandi` | cambia | `commands`: 6 programmi, più 2 con core senza memoria. Cadono le righe sui registri dell'anello; il reset passa da 0x30 |
| `grande` | resta | `large`: 8 × 8 core, le misure della sintesi, 2 programmi |
| `porta` | resta | `port`: porta dell'host a caso, 4 semi da 5 milioni di cicli |
| `fila` | cambia | la fila piena è adesso lo scambio pieno: `full` e `held`, 32 casi ciascuno |
| `anello` | **cade** | provava l'anello da solo, e l'anello non c'è più |

## 3. I cambi da riportare: **fatti il 24/12/2026**
Fatti tutti, tranne la mappa del programma host (`fnx_cl_mappa.h`), che è del lavoro H1. Come, e con quali prove: `docs/rtl-fpga/cl-v4-merge/RISULTATI.md`. La cartella `cl-v4-exchange/rtl/`, nominata qui sotto e nel resto di questo documento, adesso è `cl-v4-exchange/frozen/e2/`: è una copia ferma, il circuito sta nelle cartelle vere. Sotto resta la lista com'era.

Le sostituzioni esatte erano in `make_rtl.py` (elenchi `CORE`, `BRIDGE`, `TOP`) al commit b1b6b9a1. I revisori hanno applicato questa lista in una copia del repository e hanno trovato le trappole segnate in grassetto.

**Il circuito**
| Dove | Che cosa |
| --- | --- |
| `core-v4/rtl/fnx4_core.sv` | elenco `CORE`: le due memorie nelle URAM. Tempi e comportamento uguali. `mem_q` resta, ma è un filo e non più un registro |
| `core-v4-shell/rtl/fnx4_per_cl.sv` | il file nuovo, senza anello |
| `core-v4-shell/rtl/fnx4_cl.sv` | elenco `BRIDGE`, messo dentro `fai_ponte.py`: quel file lo scrive lui, e il primo che lo rilancia cancellerebbe i cambi |
| top `fase3/f2/fnx_cl_f2.sv` | elenco `TOP`, in una **copia per la v4**: quello di oggi serve ancora alla CL della fase 3 |
| `core-v4-shell/sorgenti.txt` | via `fnx4_anello.sv`, dentro `fnxs_crc.svh` (senza, `lint_f2.sh`, `stima_yosys.py` e `prova_rapporti.py` si fermano) e i 6 file dello scambio: `fnxs_send`, `fnxs_receive`, `fnxs_exchange`, `exchange_skid`, `exchange_ocl_tap`, `exchange_shell` |

**I comandi AWS**
| Dove | Che cosa |
| --- | --- |
| `aws/fai_aws.py`, riga 18 (`F2`) | **la più importante: deve puntare alla copia v4 del top.** Il nome è scritto lì a mano. Se resta quello di oggi, la sintesi pagata parte con il top vecchio, senza lo scambio: Verilator lo accetta con soli avvisi. Nello stesso cambio va un controllo che si ferma se il top non contiene `exchange_shell` |
| `aws/fai_aws.py`, il resto | le cartelle dello scambio in `CARTELLE`; `u_anello` diventa `u_exchange` (righe 141, 198, 234). Poi si rifanno i file |
| `aws/rapporti.tcl` | i registri nuovi `mem_riga`, `mem_quarto`, `mem_oltre`: senza, finiscono in "altro". Via il pezzo `anello`. Per avere `u_exchange` a parte non basta una riga nella tabella: `pezzo` (riga 91) e `per_pezzi` (riga 166) guardano solo dentro `u_fnx` |
| `aws/rapporti.tcl`, classe della memoria | **da decidere prima di rilanciare.** Oggi la memoria sta fra i pezzi "uguali nel core di oggi", e con la URAM non è più vero: una URAM lenta non peserebbe sulla regola. La cosa più chiara è un pezzo suo, con il suo numero scritto a parte |
| `aws/prova_rapporti.py` | gli stessi nomi, e non chiedere più `anello` |
| **rapporto della prossima sintesi** | contare le URAM **per core** (devono essere 2) e guardare quale porta legge e quale scrive. Nella sintesi del 24/12 una delle due memorie era già in URAM (RIPORTATO) e non si sa quale |

**Prove e strumenti**
| Dove | Che cosa |
| --- | --- |
| `cl-v4-exchange/make_rtl.py`, `sources.txt` | **nello stesso commit dei cambi:** le sostituzioni non trovano più il testo di prima, e tutte le prove di qui si fermano. `sources.txt` deve puntare ai file veri, con le impronte rifatte, e `GENERATED` si svuota. **La cartella `cl-v4-exchange/rtl/` si toglie**, e i programmi che la leggono per nome passano ai file veri: `bench/core_alone.py`, `bench/bridge.py`, `run_faults.py`, `cl_files` in `make_rtl.py`. Se resta, quelle prove controllano la copia vecchia e dicono "tutto giusto" anche con un errore nel circuito vero. Il confronto con il core di oggi (`pair`, `space.py`) vuole una copia ferma del core di prima |
| `prove_cl4.py`, `guasti_cl4.py`, `banco/cl4.py` | si sostituiscono con le prove di qui |
| `prove_ponte.py`, `banco/macchina_finta.sv`, `banco/banco_porta.cpp` | porte e misure nuove: i cambi giusti sono già in `bench/bridge.py`. Con `--guasti` si ferma sul guasto "errori: si spengono tutti": in `prove_ponte.py` il suo nome va in `RISCRITTI` e il testo nuovo, con `w_d[4:0]`, in `NUOVI`. `test_guasti_cl.py` non si tocca: serve anche alla fase 3 |
| `core-v4/guasti4.py`, riga 164 | il guasto "memoria: 6 bit di indirizzo" cerca un testo che non c'è più, e ferma tutta la lista. Va riscritto sulle righe da 64 bit |
| `stima_yosys.py`, `tempi_yosys.py` | devono conoscere le URAM, come fa `space.py`: oggi il primo si ferma davanti a una URAM. Via il pezzo `anello` |
| `lint_f2.sh` | la cartella `scambio-pcim/rtl` fra quelle da includere (senza, si ferma); il top alla riga 14 diventa la copia v4; via `fnx_cl_f2` dal filtro, che nasconde gli avvisi del top |

**Registri e programma host**
| Dove | Che cosa |
| --- | --- |
| `contratti/CL.md` §2 | riga nuova **0x30**; **bit 4** nella riga 0x08; 0x200-0x3FF ai registri dello scambio; la zona 6 della macchina legge 0 |
| `fase3/host/fnx_cl_mappa.h` | `OCL_RST_CORE 0x30u` e `CLE_RST_CORE 0x10u`. **Attenzione:** `test_cl.py` (`prova_mappa`) vuole gli stessi nomi anche in `fase3/rtl/fnx_cl.sv` e in `CL.md`. O si cambia anche lei, o la v4 ha una mappa sua |

**Il `rst` dei core, per il programma host (H1):**
1. scambio spento, e `fermo` da tutte le FPGA;
2. **su ogni FPGA:** scrivere 1 in 0x30 e rileggerlo, scrivere 0 e rileggerlo;
3. **su ogni FPGA:** leggere 0x08 e segnarsi che cosa dice, scrivere 0x1F e rileggere 0. Il bit 4 acceso qui può voler dire che un reset, questo o uno di prima, ha buttato una richiesta. Gli errori non si spengono mai da soli, nemmeno ricaricando;
4. aspettare 1 ms, azzerare gli anelli, sessione nuova, accendere;
5. caricare da capo. Alla fine 0x08 deve essere 0: se non lo è, si riparte dal punto 1.

Il circuito non controlla che lo scambio sia spento.

## 4. Revisioni
Un giro = skill gstack completa e un revisore esterno nuovo (altra istanza di Claude, solo file e domanda; Codex non è installato). Rilievi: critici / alti / medi / bassi. I rapporti sono in `gstack/`.

| Giro | Skill gstack | Revisore esterno |
| --- | --- | --- |
| Piano, giro 1 | `plan-eng-review`: 0 / 1 / 2 / 4, non pulito | 0 / 1 / 2 / 2, non pulito |
| Piano, giro 2 | `plan-eng-review`: 0 / 0 / 0 / 2, pulito | 0 / 0 / 1 / 1, pulito |
| Pezzo 1, giro 1 | `review`: 0 / 1 / 1 / 5, non pulito | 0 / 0 / 1 / 3, pulito |
| Pezzo 1, giro 2 | `review`: 0 / 0 / 1 / 2, pulito | 0 / 0 / 1 / 2, pulito |
| Pezzo 2, giro 1 | `review`: 0 / 0 / 1 / 1, **pulito** | 0 / 0 / 0 / 1, **pulito** |
| Risultati, giro 1 | `review`: 0 / 0 / 5 / 3, pulito | 0 / 1 / 5 / 2, **non pulito** |
| Risultati, giro 2 | `review`: 0 / 0 / 2 / 1, **pulito** | 0 / 0 / 1 / 3, **pulito** |
| Ultime correzioni | | 0 / 0 / 0 / 3, **pulito** |

Gli ultimi 3 bassi erano parole da chiarire: corretti con il testo proposto dal revisore, che nessuno ha riletto dopo.

**L'alto dei risultati:** la lista del §3 non diceva che il top è scritto a mano nei comandi AWS. Seguendola, si pagava una sintesi senza lo scambio. Corretto.
**L'alto del codice:** nessuna prova si accorgeva se la macchina ignorava il "non c'è posto" dello scambio. Il circuito era giusto, la prova no. Adesso c'è, e quei guasti si vedono.
I revisori non hanno trovato nessun errore nel circuito.

**Metodo cambiato:** per quattro volte un revisore ha trovato un guasto contato come "visto" anche se il circuito non era partito. Adesso vale solo se la prova dice che cosa il circuito ha sbagliato. In più ogni gruppo di guasti rifà le stesse prove sul circuito senza guasti, che devono passare.

**Un errore nei programmi di prova, trovato da GitHub e non dai revisori:** la prima corsa intera del core da solo non è partita. Il numero dei programmi atteso era sbagliato (1.528 invece di 2.022) e un comando non andava con la versione di Python di GitHub. Corretto e rifatto.
