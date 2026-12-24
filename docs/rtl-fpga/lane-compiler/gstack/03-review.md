Esito: PULITO. 0 / 0 / 1 / 7

# gstack review completa, giro 1 del codice, su `lab/rtl-fpga/lane-compiler/` (23/12/2026)

Voti: critici / alti / medi / bassi. Skill `review` con tutti gli specialisti, applicati da me uno dopo l'altro (compito: nessun altro agente). Gli script di gstack non sono installati: niente telemetria, niente registro, niente `gstack-gate-diff`.
Non è un repository git: ho letto i file interi, non un diff. Prove mie in `/tmp/rv1a/`. MISURATO = programma eseguito; LETTO = solo file e riga.

**Risposta alla domanda.** Non ho trovato nessun modo di far scrivere un programma che calcola una cosa diversa dal chip, né di far dire "giusto" a un programma con valori sbagliati.
Il rilievo medio riguarda la prova P4, non il compilatore.

## Cosa ho verificato
- **Letti:** tutto il codice, il piano, le revisioni 01, 01b, 02, 02b, CORSIA-v4, ISA-v4 §1-§5, e le parti del codice riusato che contano (`registri4`, `controlla4`, `modello_v4`, `modello_v5`, `carica4`, `legalizza`, `calendario`, `dividi4`, `confronto`).
- **I due medi di `02`: risolti, nel testo e nel codice.**
  - `scegli`: piano §2 e §3.6 gli danno il piano intero; `compile_lane.py` r. 69 butta solo il giudizio sulla corsia. MISURATO (`e1.py`, PicoRV32 8 × 8, seme 1): 252 `SEND` e 89 copie dalla corsia, **0** registri mancanti (erano 338).
  - Ordine delle memorie: piano §3.9 (b); `verify_program.py` controlla ordine delle `LST`, `LLD` prima delle `LST`, nomi mancanti. MISURATO (`e2.py`): prima `LST` spostata dopo la seconda, il contratto accetta, `check()` rifiuta. `LLD` dopo `LST` e nome tolto: errore giusto (`e1.py`).
- **Programmi rovinati da me** (non con `proofs.spoil`): bit a caso in parole e documento (`fuzz.py`), operandi, registri, cicli e codici scambiati (`bigfuzz.py`). MISURATO: 282 programmi, 15.000 guasti, 1.456 accettati.
  Di questi, 1.453 eseguiti per 40 Vcycle contro l'interprete del FNX-IR, registri di uscita compresi: **0 sbagliati**. Gli altri 3 hanno solo `F` = 2, che il compilatore non scrive mai: non eseguiti.
- **Chip veri** (`chip.py`, seme 11, 8 × 8, da stato a caso contro l'interprete): PicoRV32 con corsia e con `--no-lane`, 1.500 Vcycle ciascuno; Rocket piccolo con `--no-lane`, 60 Vcycle. Tutto uguale.
- **Prove del lavoro rifatte:** `tests.py` 17 su 17; P2, 120 circuiti da 900.000; P3, 120 da 910.000: passano. `sources.py check`: 68 file uguali.
- **Registri delle uscite:** pensavo che P2 non li guardasse. Falso: con le uscite nei registri sbagliati e il controllo spento, la macchina di riferimento si ferma lo stesso (`outreg.py`).

## Cosa NON ho verificato
- P7 e P8 non li ho lanciati io. Ho letto le uscite in `/tmp`: P7 passa su PicoRV32 (621.533 cicli) e Rocket (24.000), P8 e P6 a metà corsa passano sul Rocket. Non ho visto P8 e P6 a metà corsa sul PicoRV32.
- **P4 non è finita:** 208 cambi su 1.042 quando ho scritto (`/tmp/mut1.jsonl`), e 39 non sono presi e `EQUAL` (`mutations.py` r. 26) è vuoto. Va chiusa prima di dire che P4 passa.
- lr10, più FPGA, sintesi, circuito vero: fuori da questo passo.
- Il passaggio FNX-IR → FNX-W è codice riusato: il controllo a parte parte dal FNX-W. Lo guardano solo le prove contro l'interprete.

## Rilievi

### 1. MEDIO. P4 può dire "tutti visti" con risultati vecchi, senza eseguire niente (MISURATO)
- **Dove:** `mutations.py` r. 156-162. Con `--results FILE` un cambio già scritto non si rifà. La chiave ha file, riga e posizione, ma non l'impronta di prove, test e altri file. Se il file ha già qualcosa si salta anche la prova della copia senza cambi.
- **Prova** (`stale.py`): file di risultati con 209 righe scritte da me, "viste da una versione vecchia". `mutations.py --files verify_program.py --results ...` risponde "209 changes: seen 209, ESCAPED 0", uscita 0, in 0,09 secondi.
- **Perché conta adesso:** il comando del README usa `--results`, e dopo questa revisione prove e codice cambiano. I "visti" di prima resterebbero buoni.
- **Correzione:** in ogni riga l'impronta di tutti i file della cartella (e di `sources.txt`); con un'impronta diversa si rifà. La copia senza cambi si prova sempre.

### 2. BASSO. P4 dice "ogni condizione e segno", ma tanti operatori non li tocca; uno sfugge (MISURATO)
- **Dove:** `mutations.py` r. 3 e r. 44; piano §4, P4 ("ogni confronto, numero, segno e condizione").
- **Prova** (`e5.py`): mai cambiati in Python `*` 28, `|` 9, `&` 5, `>>` 5, `%` 4, `<<` 4, `//` 3, `^` 3 e 3 condizioni dentro le liste; in C++ 18 `!` e 4 `?`. Guasto a mano (`mut.py`): in `verify_program.py` r. 199 tolgo il primo `% NX` esterno, la distanza viene negativa: **sfugge** a `quick()`.
- **Effetto:** nessun programma sbagliato, perché K9 del contratto rifà lo stesso controllo.
- **Correzione:** aggiungere questi operatori (togliere `!`, togliere `% x`, scambiare `&` e `|`, `<<` e `>>`) e un test per `distance` con il giro del toro. Oppure scrivere nel testo che cosa non si cambia.

### 3. BASSO. P1 e P5 con `--chip` passano anche se quello che devono provare non è mai successo (MISURATO)
- **Dove:** `proofs.py` r. 727-738: lì `NEEDS` non si guarda. La r. 5 dice il contrario. In più, r. 618-619: se la ricerca col guasto si blocca, si esce senza il confronto.
- **Prova:** `p5 --chip nocarry.fnx`, un chip senza riporti: "passes", 0 legami controllati, 0 guasti visti. Anche P5 sul PicoRV32 (`/tmp/chipA.txt`) passa con "faults seen: 0".
- **Nota:** i 528 legami controllati sul PicoRV32 sono veri, ma il suo programma di P7 non ha riporti nella corsia (`carry_reads_in_the_lane` 0). La prova di C4 su un chip vero viene dal Rocket (7 letture, riporto a 1 8.804 volte).
- **Correzione:** con `--chip` stampare "guasto non provabile su questo chip" quando è 0, e non passare con 0 legami controllati. Scriverlo nei risultati di C4.

### 4. BASSO. Il controllo a parte non guarda se una memoria sta in un core che ha la memoria (MISURATO)
- **Dove:** `verify_program.py` r. 6 dice di avere le regole di `controlla4.py`, e il piano §2 lo prende come elenco. Manca "memoria in un core senza memoria". `Limiti` non la guarda: `SENZA_MEM` vale 0.
- **Prova** (`e6.py`): spostati di uno i posti di `dividi4.posti_memoria`, PicoRV32 4 × 4 con `--memories-every 4`: `cpuregs` finisce nel core 9, che non ha memoria (sono 0, 6, 8, 14), e la compilazione passa.
- **Effetto:** solo se si guasta `dividi4`. Prima di caricare lo ferma `carica4.controlla_misure` (LETTO).
- **Correzione:** dare N a `check` e confrontare i core delle memorie con la regola riscritta a parte, come `controlla4.posti_con_memoria`. Un guasto in più in P3.

### 5. BASSO. Se la scrittura fallisce restano file `.tmp`, e la cartella sbagliata si scopre alla fine (MISURATO)
- **Dove:** `compile_lane.py` r. 151-167 e 193-203. Il testo dice "all or nothing".
- **Prova:** con un limite di 1 KB per file, uscita 1 e tre file `.tmp` rimasti. Con `--out` in una cartella che non c'è, l'errore esce dopo tutta la compilazione. Un chip non UTF-8 dà un traceback e non un motivo.
- **Correzione:** `remove_old` anche quando `write_files` fallisce; controllare la cartella prima di compilare; aggiungere `UnicodeDecodeError` agli errori presi.

### 6. BASSO. Un toro oltre il limite del contratto non si rifiuta subito (MISURATO)
- **Dove:** `compile_lane.py` r. 188-192 guarda solo che i numeri siano almeno 1. K1 vuole NX · NY ≤ 2.047.
- **Prova:** contatore da 40 bit con `--torus 46x45` (2.070 core) e `60x60`: dopo 60 secondi lavorano ancora, li ho fermati io.
- **Correzione:** rifiutare all'inizio NX · NY > 2.047, con il motivo.

### 7. BASSO. `sources.txt` non ha tutti i file che le prove leggono (MISURATO)
- **Dove:** `sources.py` r. 16 dice "every file".
- **Prova** (`e4.py`, `who2.py`): `circuits.py` r. 14 importa `prove.py`, che apre `docs/rtl-fpga/contratti/isa.csv`. Non è in elenco. Il compilatore da solo non lo apre.
- **Correzione:** aggiungerlo, e fare l'elenco con `sys.addaudithook` sull'evento `open` invece che a mano.

### 8. BASSO. Le librerie costruite stanno in una cartella con nome fisso in `/tmp`, si caricano senza guardarle e non si tolgono mai (MISURATO)
- **Dove:** `schedule.py` r. 13 e 34, `fast_run.py` r. 132-140.
- **Prova:** messo un file mio con il nome atteso in una cartella di prova, il suo codice gira dentro `compile_lane.py`. In `/tmp/fnx-lane-compiler` ci sono già 3.273 file, 59 MB; ogni circuito a caso ne lascia uno.
- **Effetto:** nessuno in questo contenitore, che ha un utente solo. Su una macchina condivisa un altro utente potrebbe far girare codice suo.
- **Correzione:** cartella dell'utente con permessi 0700, rifiutata se è di un altro. Nelle prove una cartella temporanea che si cancella.

**Consigli, non contati:** `compile_chip(passes=2)` non cambia niente con una FPGA (`esporta` è vuoto, quindi un passo solo); argomenti mai usati `base` in `reference.refine` e `chains` in `tests.fake_search`.

## Piano contro codice
| Punto | Stato |
| --- | --- |
| §3 passi 0-9 | FATTO. Nel 9 manca solo la regola del rilievo 4 |
| P1, P2, P3, P6 | FATTO |
| P4 | A METÀ: cambi automatici sì (rilievi 1 e 2), corsa non finita, nessun elenco "un guasto per ogni regola del §3" |
| P5 | FATTO, con il limite del rilievo 3 |
| P7, P8 | FATTO nel codice; uscite lette, non rifatte |
| Codice e commenti in inglese | FATTO. In italiano restano i nomi e gli errori dei moduli riusati |
| Fuori dal piano | niente |

## Specialisti
| Specialista | Esito |
| --- | --- |
| api-contract | nessun rilievo sul formato (K1-K13 rifatti a ogni compilazione); riga di comando: 5 e 6 |
| cross-cutting | rilievo 5; nessun danno che non si annulla, niente rete, niente spese |
| data-migration | non applicabile: nessun dato da migrare |
| maintainability | rilievo 4 (il commento promette più del codice), 7, due argomenti mai usati |
| performance | rilievi 6 e 8 (cartella che cresce) |
| reliability | rilievi 4, 5, 6 |
| security | rilievo 8; niente `shell=True`, niente segreti; l'`exec` di `reference.py` usa solo un file del repository |
| simplification | solo consigli: `passes` |
| state-machines | non applicabile: nessuna proposta o approvazione |
| targeted | "gate": 1 e 3. Soldi, accessi, segreti: niente |
| testing | rilievi 2 e 3 |
| testing-reliability | rilievo 1; semi fissi, nessuna prova che dipende dall'orologio tranne il limite di 400 s di P4 (una copia sana ne ha usati 70) |

## Pre-Landing Review
PR type: application

Pre-Landing Review: 8 issues (0 critical, 8 informational)

- [INFORMATIONAL] (10/10) `mutations.py:156` - i risultati vecchi valgono come visti
- [INFORMATIONAL] (9/10) `mutations.py:44` - operatori mai cambiati, uno sfugge
- [INFORMATIONAL] (10/10) `proofs.py:727` - con `--chip` non si guarda `NEEDS`
- [INFORMATIONAL] (9/10) `verify_program.py:6` - manca la regola dei core con memoria
- [INFORMATIONAL] (10/10) `compile_lane.py:151` - restano i `.tmp`; cartella controllata alla fine
- [INFORMATIONAL] (9/10) `compile_lane.py:190` - nessun limite sul toro
- [INFORMATIONAL] (10/10) `sources.py:16` - manca `contratti/isa.csv`
- [INFORMATIONAL] (9/10) `schedule.py:13` - librerie in una cartella fissa di `/tmp`

**AUTO-FIXED:** niente, revisione in sola lettura.
**NEEDS INPUT:** niente di bloccante.
**Gate edits:** none: file tutti nuovi, nessun controllo esistente allentato; `gstack-gate-diff` non disponibile, letto a mano.
**Voce esterna:** non lanciata da qui (compito: nessun altro agente).
**VERDICT:** pulito, zero critici e zero alti. Correggere il medio prima di finire P4, se no i suoi risultati non valgono.
