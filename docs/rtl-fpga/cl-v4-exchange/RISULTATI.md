# E2, risultati: lo scambio fra FPGA nel circuito v4, e le memorie dei core nelle URAM (24/12/2026)

**Sì, tutti e due i pezzi funzionano in simulazione.** Lo scambio vero è al posto dell'anello di prova, e programma e dati di ogni core stanno in due URAM. I 271 programmi passano dal circuito intero, 0 sbagliati.
**Quanto si guadagna (STIMATO con Yosys):** ogni core passa da 21 a 5 Block RAM e prende 2 URAM. Il percorso più lungo non si allunga.
**Che cosa manca:** Vivado. Se il circuito tiene il clock lo dice solo la prossima sintesi, che si paga e non è in questo lavoro.

Codice: `lab/rtl-fpga/cl-v4-exchange/` (in inglese). Piano: `PIANO.md`. Costo: 0 €. Nessun server acceso, nessun file degli altri cambiato.
Le scelte sono "decise da Claude, da rivedere".

Parole: **CL** è la parte nostra dentro la FPGA di AWS; **ponte** è il pezzo della CL che porta le richieste del programma host ai core; **lotto** è un pacco di dati fra due FPGA; **URAM** e **Block RAM** sono le memorie della FPGA, grandi e piccole; **guasto** è un errore messo apposta per vedere se le prove lo trovano.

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
| 2 | `prove4.py` intero con il core nuovo, contro il modello | @MODEL@ |
| 2 | gli stessi programmi con core nuovo e core di oggi affiancati: registri e uscite a ogni ciclo, memorie una riga per ciclo | @PAIR@ |
| 2 | gli stessi programmi con una memoria che dà a caso la parola letta mentre la si scrive | @RANDOM@ |
| 3 | le prove del ponte di oggi sul ponte nuovo | tutte passate |
| 3 | registro nuovo 0x30 e bit 4 di 0x08, 24 semi da 10 milioni di cicli | 0 errori |
| 3 | `prove_cl4.py`, gruppo per gruppo | tabella nel §2 |
| 4 | scambio pieno, spegnimento, `rst` dei core, sessione nuova | 32 casi giusti: dopo il `rst` non arriva nessun lotto vecchio. **Senza `rst` 16 casi su 16 falliscono**, e perché arriva davvero roba vecchia |
| 4 | scambio pieno, e poi l'host ricomincia a leggere | 32 casi giusti: ogni riga fermata arriva, ed è quella giusta |
| 5 | guasti, uno alla volta | @FAULTS@ |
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

## 3. I cambi da riportare (nessuno è stato fatto)
Prima si aspetta che finiscano i thread che leggono quelle cartelle. Le sostituzioni esatte, una per una, sono in `make_rtl.py` (elenchi `CORE`, `BRIDGE`, `TOP`).

| Dove | Che cosa |
| --- | --- |
| `core-v4/rtl/fnx4_core.sv` | elenco `CORE`: le due memorie nelle URAM. Tempi e comportamento uguali. **Nel riportarlo resta `mem_q`**, che adesso è un filo e non più un registro |
| `core-v4-shell/rtl/fnx4_per_cl.sv` | il file nuovo, senza anello |
| `core-v4-shell/rtl/fnx4_cl.sv` | elenco `BRIDGE`. Quel file lo scrive `fai_ponte.py`: i cambi vanno messi lì, o il primo che lo rilancia li cancella |
| `core-v4-shell/rtl/fnx4_anello.sv`, `prove_cl4.py`, `guasti_cl4.py`, `banco/cl4.py` | l'anello esce dall'elenco dei file; le prove che lo usano si sostituiscono con quelle di qui |
| `core-v4-shell/sorgenti.txt` | via l'anello, dentro i 6 file dello scambio: `fnxs_send`, `fnxs_receive`, `fnxs_exchange`, `exchange_skid`, `exchange_ocl_tap`, `exchange_shell`. Più `fnxs_crc.svh`, che si include e non si compila da solo |
| `core-v4-shell/stima_yosys.py`, `tempi_yosys.py` | devono conoscere le URAM (come fa `space.py`): oggi il primo si ferma davanti a una URAM |
| `core-v4-shell/lint_f2.sh` | il filtro nasconde gli avvisi del top. Adesso il top ha righe nostre: si usa `lint.sh` di qui |
| `fase3/f2/fnx_cl_f2.sv` | elenco `TOP`. Lo scrive `fai_top.py`, e lo usa ancora la CL della fase 3: meglio una copia per la v4 |
| `contratti/CL.md` §2 | riga nuova **0x30**; **bit 4** nella riga 0x08; 0x200-0x3FF ai registri dello scambio; la zona 6 della macchina legge 0 |
| `fase3/host/fnx_cl_mappa.h` | `OCL_RST_CORE 0x30u` e `CLE_RST_CORE 0x10u`. **Attenzione:** `test_cl.py` (`prova_mappa`) vuole gli stessi nomi anche in `fase3/rtl/fnx_cl.sv` e in `CL.md`. O si cambia anche lei, o la v4 ha una mappa sua |
| comandi AWS (`aws/fai_aws.py`, poi si rifanno i file) | i file dello scambio in `FILE` e `CARTELLE`; il numero dei file attesi si aggiorna da solo |
| `aws/rapporti.tcl` | nel pezzo `memoria` aggiungere `mem_riga`, `mem_quarto`, `mem_oltre`. **Senza, quei registri finiscono in "altro" e la regola li conta come "solo v4"**, cioè sbaglia. Un pezzo nuovo per `u_exchange`, che oggi finirebbe nel ponte; via il pezzo `anello` |
| **rapporto della prossima sintesi** | contare le URAM **per core** (devono essere 2) e guardare quale porta legge e quale scrive. Nella sintesi del 24/12 una delle due memorie era già in URAM (RIPORTATO) e non si sa quale |

**Per il programma host (H1), il `rst` dei core si fa così:** scambio spento e `fermo` da tutte; scrivere 1 in 0x30 e rileggerlo; scrivere 0 e rileggerlo; aspettare 1 ms; azzerare gli anelli; sessione nuova; solo allora caricare. Se dopo il caricamento il bit 4 di 0x08 è acceso, una richiesta si è persa nel reset: si ricarica. Il circuito non controlla che lo scambio sia spento.

## 4. Revisioni
Un giro = skill gstack completa e un revisore esterno nuovo (altra istanza di Claude, solo file e domanda; Codex non è installato). Rilievi: critici / alti / medi / bassi. I rapporti sono in `gstack/`.

| Giro | Skill gstack | Revisore esterno |
| --- | --- | --- |
| Piano, giro 1 | `plan-eng-review`: 0 / 1 / 2 / 4, non pulito | 0 / 1 / 2 / 2, non pulito |
| Piano, giro 2 | `plan-eng-review`: 0 / 0 / 0 / 2, pulito | 0 / 0 / 1 / 1, pulito |
| Pezzo 1, giro 1 | `review`: 0 / 1 / 1 / 5, non pulito | 0 / 0 / 1 / 3, pulito |
| Pezzo 1, giro 2 | `review`: 0 / 0 / 1 / 2, pulito | 0 / 0 / 1 / 2, pulito |
| Pezzo 2, giro 1 | `review`: 0 / 0 / 1 / 1, **pulito** | 0 / 0 / 0 / 1, **pulito** |
@FINAL@

L'unico alto del codice: nessuna prova si accorgeva se la macchina ignorava il "non c'è posto" dello scambio. Il circuito era giusto, la prova no. Adesso c'è, e quei guasti si vedono.
I revisori non hanno trovato nessun errore nel circuito.

**Un errore nei programmi di prova, trovato da GitHub e non dai revisori:** la prima corsa intera del core da solo non è partita. Il numero dei programmi atteso era sbagliato (1.528 invece di 2.022) e un comando non andava con la versione di Python di GitHub. Corretto e rifatto.
