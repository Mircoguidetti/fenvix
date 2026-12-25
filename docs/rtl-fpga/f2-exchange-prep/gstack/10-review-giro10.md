# Esito: NON PULITO. 0 critici, 2 alti, 2 medi, 1 basso

Revisione gstack `review`, giro 10, del codice di `f2-exchange-prep` (25/12/2026). "Full review" con `--all-specialists`. Base `81d57f47`, codice al commit `df7d2181`; le correzioni nuove sono la differenza da `4bdcb24b`.
I sei rilievi del giro 9 sono risolti, e la FPGA giusta non è mai stata fermata. Il problema è in `tests/not_shown.txt`: alcuni motivi sono falsi. Otto difetti sono dichiarati "troppo grandi per questi circuiti", "solo a metà corsa", "solo più lenti" o "colpa di altri", e invece programmi permessi, sugli stessi circuiti, li fanno vedere o fanno sbagliare i valori.

## Cosa ha verificato / cosa NON ha verificato
**Letto:** tutta la differenza da `4bdcb24b`; `replay.c` intero; `not_shown.txt`, voce per voce, contro il circuito (`fnx4_passo.sv`, `fnx4_raccolta.sv`, `fnx4_consegna.sv`) e contro gli esiti già scritti delle due liste (`core-v4/risultati/guasti.txt`, `scambio-pcim/results/faults.txt`); `ISA-v4.md` §5; il caricatore `carica4.py`; `RISULTATI.md`; di `PIANO.md` e `README.md` le parti cambiate.

**Eseguito da me, in `/tmp/f2x/r10-gstack`:**

| Prova | Esito |
| --- | --- |
| `run_tests.py --quick lint platform peers` | tutto passato, 129 s |
| `circuit_faults.py --sizes` | passa; le misure della tabella di `RISULTATI.md` §7 sono giuste |
| `replay_tests.py matrix many 0 8` e `matrix long 0 2` | passano |
| circuito **giusto**, computer con pause a caso fino a 30 ms simulati: `long` e `many`, ogni FPGA a turno, 18 giri | 20 prove, mai fermato |
| circuito **giusto** con i miei 6 programmi | 24 prove, mai fermato |
| i 9 difetti nuovi (`ours, …`), ognuno con il programma fatto per lui | 9 visti su 9 |
| `run_faults.py 107-109`, `test_aws.py --sweep again` | 3 visti su 3; 24 errori di AWS, 0 falliti |
| 9 difetti di `not_shown.txt` con programmi miei | rilievi 1-5 |
| "fermata: resta per dopo" e "primo passo a 8 bit" con gli 8 programmi registrati | "harmless" con tutti e 8: è vero che oggi non si vedono |
| conteggi: 216 e 9 difetti, 112 nostri, 12 programmi, 25 prove AWS, 179 e 137 delle liste | giusti |

**NON verificato:**
- la prova larga intera dei 216 difetti (gira su GitHub): i segnaposto `@@` vanno riempiti con quella;
- gli altri 89 motivi di `not_shown.txt`: letti, non provati con un programma;
- "raccolta: una copia sola" non l'ho fatta sbagliare io: cito l'esito scritto nella sua lista;
- il gruppo `replay` intero, le prove `long` da molti giri, gli altri `--sweep`, gli altri 109 difetti nostri;
- `launch.sh`, `make_afi.sh`, `storage.sh`, `collect.sh`: non riletti, non sono cambiati;
- niente su AWS vero e niente su una FPGA vera.

**Passaggi della skill:** specialisti e casi limite li ho fatti io, uno dopo l'altro: non sono pareri indipendenti. Codex non è installato. Non ho scritto il registro della skill e non ho aggiornato gstack, che lo proponeva. Le correzioni sono solo consigliate (deciso da Claude, da rivedere).

## I rilievi del giro 9 sono risolti?

| Rilievo | Stato | Prova eseguita |
| --- | --- | --- |
| 09-1 e 09b-2 (ALTO), numero di riga a 4 bit | risolto, anche a 5 bit | consegna e raccolta, 4 e 5 bit: visti 4 su 4 ognuno con `long` |
| 09b-1 (ALTO), programma da 8 FPGA di un solo Vcycle | risolto | stati dal lotto 8 non aspettati: 2 su 16, crediti dal lotto 8: 10 su 16 (`dense 14 8`); dal lotto 32: 16 su 16 tutti e due (`many`) |
| 09b-M1 (MEDIO), CRC su 8 bit | risolto | visto 16 su 16 con `dense 14 8` |
| 09-2 (BASSO), spento e riacceso dopo un giro sbagliato | risolto | difetto 109 visto; `platform` passa |
| 09-3 (BASSO), errore di AWS sulla chiamata nuova | risolto | `--sweep again`: 24 errori, 0 falliti |

## Rilievi

### 1. ALTO: "troppo grande per questi circuiti" è falso per 3 difetti su 5, e i circuiti grandi veri ci arrivano sempre
**Dove:** `not_shown.txt:109-114`, `[too big] wants more than these circuits can take`; `WANTED` in `circuit_faults.py:26`, dove i passi delle tabelle non ci sono.
Gli 8 programmi usano al più 206 passi di consegna e 212 di raccolta. `PROGETTO-core-v4.md` r. 49-52 dice, per il circuito grande misurato: consegna **da 336 a 2.666 passi**, raccolta **da 547 a 3.685**. Quindi un "primo passo a 8 bit" (al più 255) rompe ogni circuito grande.

**Prova.** Due programmi permessi, sugli stessi circuiti delle registrazioni:
- `primi`: 4 core, come sette degli otto programmi; 4 lotti da 200 valori per verso, 800 passi;
- `steps`: 6 core, come `long`; 6 lotti da 230 valori, 1.380 passi di consegna e 2.760 di raccolta.
```
seen  core, consegna: primo passo a 8 bit | primi 0 2: seen 4/4 | lot 0 for FPGA 1, Vcycle 1, word 64: 0x0f84, the recording has 0x0ad4
seen  core, consegna: 1.024 passi         | steps 0 2: seen 4/4 | lot 0 for FPGA 1, Vcycle 1, word 0: 0x0e14, the recording has 0x07d4
seen  core, raccolta: 2.048 passi         | steps 0 2: seen 4/4 | nothing moves: FPGA 1 waits for 6 of 6 lots of Vcycle 1
```
**Perché è alto:** una FPGA con uno di questi difetti passa tutte e 8 le registrazioni e sbaglia i conti sui circuiti veri. È dichiarata, ma con un motivo falso che dice di non cercarla. `RISULTATI.md` §7 dice anche che la prova delle misure "fallisce se non arrivano a quelle dei circuiti grandi": per i passi non è vero.
**Correzione:** aggiungere un programma come `steps`; in `WANTED` almeno 1.025 passi di consegna e 2.049 di raccolta; togliere le tre righe da `not_shown.txt`.

### 2. ALTO: nessuna registrazione viene fermata dal lotto di fermata dopo il secondo Vcycle. Una FPGA che dal terzo in poi non lo aspetta passa
**Dove:** `not_shown.txt:51`, `core, fermata: resta per dopo`, sotto `[halfway] acts only when the exchange or the cores are stopped with something on its way`.
Il difetto toglie `if (chiude) f_v[j[0]] <= 1'b0;` (`fnx4_passo.sv`). I posti della fermata sono due: dal terzo Vcycle il segno di due Vcycle prima vale ancora, e la FPGA chiude il Vcycle senza aspettare la parola nuova. Succede in piena corsa, non a metà.
Degli 8 programmi solo due si fermano da soli: `dense 32 3` dopo 2 Vcycle e `dense 4 8` dopo 1. Gli altri con la fermata arrivano a 30 senza che scatti.

**Prova.** `stop`: 2 FPGA, la parola di fermata vale 1 al nono Vcycle e parte tardi, come il contratto permette.
```
harmless (halfway) core, fermata: resta per dopo | gli 8 programmi registrati: harmless tutti e 8
seen               core, fermata: resta per dopo | stop 0 2: seen 4/4 | lot 0 for FPGA 1, Vcycle 9: not in the recording
```
La FPGA va oltre la fermata: su un circuito vero, dopo un errore trovato dal banco, lo stato che si legge non è quello del Vcycle giusto.
**Correzione:** aggiungere un programma così; in `WANTED` "almeno 3 Vcycle prima di una fermata che scatta"; togliere la riga.

### 3. MEDIO: altri 4 motivi falsi. "Solo più lento, i valori restano giusti" e "qualcuno sbaglia"
**Dove:** `not_shown.txt:33, 92-94`.

| Difetto | Motivo scritto | Che cosa succede |
| --- | --- | --- |
| pausa di un ciclo solo; pausa: il conto non si carica | valori giusti, cambiano i tempi | ISA §5.3 chiede almeno `hmax` cicli, se no due messaggi fra i core possono toccarsi. Programma `pause` (2 x 3 core): macchina intera sbagliata **2 volte su 6** con tutti e due i difetti, `error set in machine 0` |
| raccolta: una copia sola | valori giusti | la sua lista dice il contrario (`guasti.txt`): `lotto 0 del Vcycle 0, parola 81: RTL 257, modello 0` |
| consegna: lotto senza posti | il core, un altro o il bus sbaglia | un ingresso che nessun core legge è permesso (ISA §8). Programma `unread`: `seen 2/4`, `lot 2 for the host, Vcycle 0, word 0: 0x7dc9, the recording has 0x0004` |

Le pause corte oggi non si possono vedere: i programmi che mandano valori fra i core hanno solo 2 x 2 core. Con `pause` e il primo dei due difetti la ripetizione non se ne accorge (0 su 4) e la macchina intera sì: `circuit_faults.py` risponde **HOLE**.
**Perché medio:** servono casi più rari dei primi due, e i difetti sono elencati.
**Correzione:** motivi giusti; aggiungere `unread`; per le pause scrivere nei limiti che servono almeno 2 x 3 core e ingressi che arrivano a pochi cicli l'uno dall'altro.

### 4. MEDIO: un periodo più corto di un ciclo è chiamato "coincidenza", ma basta un circuito con il cammino più lungo che riempie il periodo
**Dove:** `not_shown.txt:106`, `core, fine del periodo un ciclo prima`, sotto `[a coincidence]`.
Serve un registro scritto all'ultimo ciclo permesso (V − L) e letto al ciclo 0. È il caso del cammino più lungo di un circuito quando è lui a decidere il periodo, e allora succede a ogni Vcycle.
**Prova.** `tight`, un contatore così: `seen 2/4`, `lot 0 for FPGA 1, Vcycle 1, word 0: 0x0001, the recording has 0x0002`. Il circuito giusto passa 4 su 4.
**Perché medio:** la frase "in questi programmi non succede" è vera; manca il programma.
**Correzione:** aggiungere quel contatore a uno dei programmi scritti a mano e togliere la riga.

### 5. BASSO: la parola della fermata tenuta nella macchina non la guarda nessuno
**Dove:** `not_shown.txt:52`, `core, parola della fermata non tenuta`, sotto `[halfway]`; `check()` in `bench/replay_bench.cpp`.
Il difetto agisce a ogni Vcycle: la lista del core lo prende al Vcycle 1 con "parola della fermata sbagliata nel registro". Con `stop` resta "harmless" perché né la ripetizione né la macchina intera leggono quel registro. L'host ha già la parola giusta dal lotto, quindi il danno è piccolo.
**Correzione:** confrontare il registro in `check()`, oppure scrivere come motivo "registro che la ripetizione non legge".

## Passaggi degli specialisti

| Passaggio | Esito |
| --- | --- |
| Prove | rilievi 1, 2, 3, 4, 5 |
| Stati e passaggi | `replay_begin` azzera campanelli e lotti in viaggio insieme, prima del primo invio: giusto |
| Contratto (ISA §5, `SCAMBIO.md`) | il bit sbagliato gira fra CRC e ultima riga come scritto |
| Affidabilità, casi limite, visione d'insieme | computer lento: nessun rilievo |
| Dati e cancellazioni, sicurezza | nessun rilievo; nessun segreto nella differenza |
| Prestazioni, manutenzione, semplicità | nessun rilievo |
| Aspetto grafico | non serve: non ci sono pagine |
| Controllo dei cancelli (`gstack-gate-diff 4bdcb24b`) | un cancello allentato per sbaglio: i motivi falsi dei rilievi 1-3 fanno passare la prova larga |

**Due scale di voti.** Per la skill ogni errore di comportamento provato è "CRITICAL": `gstack-review-precision gate` conferma i tre che gli ho dato (rilievi 1, 2, 3). Qui valgono i voti del progetto. I rilievi 1 e 2 riguardano difetti **dichiarati**: li tengo alti perché il motivo dichiarato è falso e il difetto è realistico.

File delle prove: `/tmp/f2x/r10-gstack` (programmi `r10_*` in `w/lab/rtl-fpga/f2-exchange-prep/tests/record_replay.py`, da lanciare con `R10="stop,0,2"` davanti a `circuit_faults.py`; `wh.py`, `right.py`, `seeds.py`, `eight.log`, `run1.log`, `run2.log`, `ours1-3.log`, `busy.log`).
