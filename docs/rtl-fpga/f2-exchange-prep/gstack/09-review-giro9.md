# Esito: NON PULITO. 0 critici, 1 alto, 0 medi, 2 bassi

Revisione gstack `review`, giro 9, del codice di `f2-exchange-prep` (25/12/2026). "Full review" con `--all-specialists`. Base `81d57f47`, codice al commit `4bdcb24b`; le correzioni nuove sono la differenza da `bb16bfb3`.
I sette rilievi del giro 8 sono corretti. L'alto del revisore esterno però è corretto a metà: i lotti lunghi della prova arrivano a 10 righe, quelli dei circuiti grandi a 20. Una FPGA che sbaglia dalla riga 17 in poi passa ancora tutto. La FPGA giusta non è mai stata fermata nell'uso descritto.

## Cosa ha verificato / cosa NON ha verificato
**Letto:** tutta la differenza `bb16bfb3..4bdcb24b` nelle due cartelle e nel workflow; `replay.{c,h}`, `collect.sh`, `storage.sh`, `mixed_platform.c`, `record_replay.py`, `circuit_faults.py`, `replay_tests.py`, `replay_bench.cpp`; le parti toccate di `platform_test.c`, `run_tests.py`, `run_faults.py` e `test_aws.py`; accensione e spegnimento in `fnxs_host.h`; `fnx4_consegna.sv` e `fnx4_raccolta.sv`, quasi interi; `SCAMBIO.md` §4-5, `README.md`, `PIANO.md`, `RISULTATI.md`.

**Eseguito da me, in `/tmp/f2x/r9-gstack`:**

| Prova | Esito |
| --- | --- |
| `run_tests.py --quick lint platform peers` | tutto passato, 60 s |
| `test_aws.py folder_too_small results_are_not_lost` | 2 su 2 |
| `run_faults.py 97-98 107-110` (i 6 difetti nuovi) | 6 visti su 6 |
| circuito **giusto**, computer con pause a caso fino a 30 ms simulati: `long`, `early`, `dense 32 3`, `dense 22 2`, ogni FPGA a turno, 18-20 giri | 20 prove, mai fermato |
| le rotture dei lotti lunghi e dei contatori corti, con `long` ed `early` | tutte viste (tabella sotto) |
| due rotture mie, con il numero di riga a 4 bit | **rilievo 1** |
| spento e riacceso dopo un giro sbagliato, senza riaprire la ripetizione | rilievo 2 |
| `collect.sh` con `FNX_FOLDER`, `FNX_PRESI`, `FNX_RISCARICA` combinati, e con un errore di AWS sulla cancellazione del segno | giusto in tutti i casi |
| conteggi: 111 difetti, 25 prove AWS, 11 programmi, difetti `aws` nel workflow (37-82, 93-100) | giusti |

**NON verificato:**
- la prova larga dei 207 con il sesto programma: la corsa 51691781175 su GitHub era ancora in corso. I segnaposto `@@` vanno riempiti con quel risultato;
- il gruppo `replay` intero, le prove `long` da molti giri, lo `sweep`, le altre 23 prove AWS, gli altri 105 difetti;
- `launch.sh`, `make_afi.sh`, `delete_afi.sh`, `save_dcp.sh`: non riletti, non sono cambiati;
- niente su AWS vero e niente su una FPGA vera.

**Passaggi della skill:** specialisti e casi limite li ho fatti io, uno dopo l'altro: non sono pareri indipendenti. Codex non è installato. Non ho scritto il registro della skill e non ho aggiornato gstack, che lo proponeva. Le correzioni sono solo consigliate (deciso da Claude, da rivedere).

## I rilievi del giro 8 sono risolti?

| Rilievo | Stato | Prova eseguita |
| --- | --- | --- |
| 08b-1 (ALTO), lotti di una riga sola | **a metà** | con `long`, "consegna: riga 0 sempre", "raccolta: riga 0 sempre" e "riga in arrivo a 3 bit" sono viste 4 volte su 4. Oltre le 16 righe no: rilievo 1 |
| 08-1 (MEDIO), risultati "protetti" ma cancellabili | risolto | con `FNX_FOLDER` e `FNX_RISCARICA` il segno sparisce, `storage.sh delete` si ferma |
| 08-2 (BASSO), `FNX_PRESI` vince su `FNX_RISCARICA` | risolto | stessa finestra: il file viene riscaricato |
| 08-3 (BASSO), spento e riacceso | risolto dopo giri finiti bene; resta un caso | difetto 108 visto; rilievo 2 |
| 08b-2 (BASSO), ordine dei lotti | risolto | difetto 107 visto |
| 08b-3 (BASSO), frase troppo larga sugli anelli | risolto | difetto 109 visto, frase di `RISULTATI.md` §5 giusta |
| 08b-4 (BASSO), registro 4 della vera | risolto | difetto 110 visto |

Anche i contatori corti adesso si vedono: "N a 6 bit" 4 su 4 con `early`; con `long` "periodo a 12 bit" 4 su 4, "agenda a 10 bit" e "raccolta: quando a 12 bit" 2 su 4.

## Rilievi

### 1. ALTO: il lotto più lungo registrato ha 10 righe, i circuiti grandi arrivano a 20. Una FPGA che tiene 4 bit del numero di riga passa tutte e 6 le registrazioni
**Dove:** `tests/record_replay.py:187` (`N=300`) e `tests/circuit_faults.py:50` (chiede almeno 9 righe).
`PROGETTO-scambio.md` r. 21: sul Rocket a 64 core "252-625 parole per coppia, cioè 8-20 righe, MISURATO". Con 10 righe il numero di riga va da 0 a 9 e sta in 4 bit. Dalla riga 16 ne servono 5, e nessun programma ci arriva.

**Prova.** Due rotture gemelle di "riga in arrivo a 3 bit", che è già nella lista dei 207, con un bit in più. `my.py`, 18 giri, ogni FPGA, due velocità, arbitro zitto:

| Rottura | `long` (10 righe) | Gli altri 5 programmi | Stesso schema, 640 voci (20 righe) |
| --- | --- | --- | --- |
| consegna, `HB'(i_riga[3:0])` (`fnx4_consegna.sv:228`) | **0 su 4** | **0 su 36** | 4 su 4: "word 0: 0x13d4, the recording has 0x07d4" |
| raccolta, `p_riga = {4'b0, pu[25:22]}` (`fnx4_raccolta.sv:61`) | **0 su 4** | non provata: hanno lotti di una riga sola | 4 su 4: "word 0: 0x0fea, the recording has 0x03ea" |

La prima, con **tutte** le FPGA simulate (`whole.py`):
```
N 300 wrong 0 of 6
N 640 wrong 6 of 6 Difference: different state, FPGA 0 core 0, address 0x2: machine 22031, model 43008
```
Con il circuito giusto e 640 voci: 0 errori su 6, e la ripetizione non lo ferma mai (4 prove su 4).

**Perché è alto:** è lo stesso buco del giro 8, spostato di un bit. `circuit_faults.py` queste due non le ha in lista e le chiamerebbe innocue, quindi non finirebbero nemmeno nell'elenco `@@HARMLESS@@`. Il limite non è scritto: `RISULTATI.md` riporta le "8-20 righe" e le "10 righe" della prova, ma non dice che le righe da 11 a 20 restano scoperte.
**Correzione:**
1. portare `long_lots` ad almeno 640 voci. I registri vanno rinumerati: con la forma di oggi i valori iniziali si sovrappongono e il programma viene rifiutato. In `my.py` c'è una versione che funziona sulla stessa macchina e con lo stesso periodo, ma senza l'ingresso e l'uscita lunghi, che vanno tenuti;
2. in `circuit_faults.py` chiedere almeno 17 righe, non 9;
3. mettere le due rotture a 4 bit fra quelle provate;
4. scrivere nei limiti la lunghezza massima provata (il contratto ne ammette 255).

### 2. BASSO: dopo un giro sbagliato, spegnere e riaccendere senza riaprire la ripetizione ferma anche una FPGA giusta
**Dove:** `host/replay.c:148` (`replay_begin`) e `:258`. La correzione nuova azzera i campanelli quando cambia la sessione, ma non `in_flight`, il conto dei lotti di cui si aspetta il credito. Lo spegnimento butta quei crediti, e il conto resta alto per sempre.

**Prova** (caso `half_again`, aggiunto a una copia di `platform_test.c`: un giro con un credito perso, poi FPGA riparata, spento, riacceso, 18 giri):
```
after off and on, not opened again: 0 of 18, round 0 (run 1), replay: nothing moves: 1 credits of the real FPGA not back
after off and on, opened again: 18 of 18
```
**Perché basso:** il README si ferma al primo errore, e riaprendo la ripetizione funziona. Ma `replay.h` non dice che va riaperta, e il programma delle 20 ore è ancora da scrivere.
**Correzione:** azzerare `in_flight` insieme a `rung` quando cambia la sessione, prima del primo invio (oggi il controllo della sessione arriva dopo gli invii). Oppure scrivere in `replay.h`: "dopo `fnxs_turn_off` si riapre con `replay_open`".

### 3. BASSO: "un errore di AWS a ogni chiamata di ogni comando" non copre la chiamata nuova
**Dove:** `RISULTATI.md` r. 59 e `aws/tests/test_aws.py:752`. La prova larga lancia `collect.sh` senza `FNX_RISCARICA`: la cancellazione del segno (`DeleteObject`), aggiunta in questo giro, non viene mai chiamata.
**Prova:** in `test_aws.py` `FNX_RISCARICA` c'è solo alle righe 628, 630 e 638, dentro `folder_too_small`. L'errore l'ho provato io (`del.py`): prima e dopo l'effetto il comando dice `ERRORE`, esce con 1, e rilanciato arriva alla fine giusta. Il codice quindi va bene: manca la prova.
**Correzione:** una voce in `SWEEP` con una corsa già segnata e `FNX_RISCARICA`.

## Passaggi degli specialisti

| Passaggio | Esito |
| --- | --- |
| Prove | rilievi 1 e 3 |
| Stati e passaggi | rilievo 2; il segno `COLLECTED` è giusto in tutte le combinazioni provate |
| Contratto (`SCAMBIO.md` §4-5) | ordine delle copie e registro 4 giusti. L'errore 6 può nascere se il computer si ferma nel momento del messaggio sbagliato: è già scritto in `replay.h` e `PIANO.md` §3 |
| Dati e cancellazioni, sicurezza | nessun rilievo |
| Affidabilità, casi limite, visione d'insieme | computer lento: nessun rilievo |
| Prestazioni, manutenzione, semplicità | nessun rilievo |
| Aspetto grafico | non serve: non ci sono pagine |
| Controllo dei cancelli (`gstack-gate-diff bb16bfb3`) | nessun allentamento nelle due cartelle |

**Due scale di voti.** Per la skill ogni errore di comportamento provato è "CRITICAL": `gstack-review-precision gate` ne conferma 2 (rilievi 1 e 2). Qui valgono i voti del progetto.
Nota: con il limite "non si muove niente" da 5 ms del banco e un giro del programma fino a 2.000 cicli, anche il circuito giusto viene fermato (4 prove su 12). È il limite corto del banco, già visto al giro 8; il README ne usa 5.000.

File delle prove: `/tmp/f2x/r9-gstack` (`my.py`, `whole.py`, `whole.log`, `run4.log`, `right1.log`, `right-busy.log`, `right-busy2.log`, `rf.log`, `aws.log`, `collect.log`, `del.py`, `quick.log`).
