# Revisione gstack `review`, giro 7, del codice di `f2-exchange-prep` (24/12/2026)

**Esito: NON PULITO.** 0 critici, 2 alti, 0 medi, 4 bassi. Le correzioni del giro 6 funzionano, comandi AWS compresi. I due alti sono nella ripetizione: dà per buone due FPGA sbagliate che nella macchina intera si bloccano sempre. Hanno la stessa causa e una correzione piccola, provata in una copia, le fa vedere tutte e due.

Skill: gstack `review`, "full review" con `--all-specialists`. Base `81d57f47`, codice al commit `cec2de21`; le correzioni nuove sono la differenza da `3aa67609`.

## Cosa ha verificato / cosa NON ha verificato
**Letto riga per riga:** tutta la differenza `3aa67609..cec2de21` nelle due cartelle e nel workflow; `host/replay.{c,h}`, `host/peers.{c,h}`, `aws/on_machine.sh`, `aws/collect.sh`, `tests/record_replay.py`, `tests/circuit_faults.py`; i due rapporti del giro 6, l'incarico, `SCAMBIO.md` §1-7, `ISA-v4.md` §5. Del circuito: la parte di `fnx4_passo.sv` che chiude un Vcycle.

**Eseguito da me, in `/tmp/f2x/r7-gstack`:**

| Prova | Esito |
| --- | --- |
| `run_tests.py --quick lint platform peers` | tutto passato, 130 s |
| `test_aws.py`: `machine_too_much folder_too_small delete_names_everything bucket_still_listed machine_archive results_are_not_lost` | 6 su 6 |
| `run_faults.py 94 95 96 98 100` | 5 difetti visti su 5 |
| circuito **giusto** con i 4 programmi di `circuit_faults.py`, ogni FPGA a turno, 36 giri | mai fermato, 20 prove su 20 |
| circuito **giusto** con `dense 4 8` (8 FPGA), 18 giri | mai fermato, 16 prove su 16 |
| conteggi scritti nei documenti (207 rotture, 16 modi, 101 difetti, 25 prove AWS) | giusti |
| `circuit_faults.py` com'è, su una rottura | esce con errore: rilievo 2 |
| `circuit_faults.py` in una copia, con un programma da 8 FPGA, su 12 rotture | 2 buchi: rilievi 1 e 2 |
| `pack` di `on_machine.sh` su 6 cartelle fatte apposta (molti file piccoli, molto comprimibili, nomi strani, cartelle profonde) | sempre sotto il limite, tranne un nome di file con un a capo dentro: caso non realistico, non è un rilievo |

**NON verificato:**
- le 207 rotture per intero: ne ho provate 12 con 8 FPGA e una con i programmi del progetto. Altre rotture non viste possono esserci;
- il gruppo `replay` intero, le prove `long`, lo `sweep`, le altre 19 prove AWS e gli altri 96 difetti;
- la corsa su GitHub delle correzioni nuove: quando ho guardato era in coda;
- `launch.sh`, `make_afi.sh`, `delete_afi.sh`, `save_dcp.sh` non riletti: non sono cambiati;
- niente su AWS vero e niente su una FPGA vera.

**Passaggi della skill:** gli specialisti e la prova dei casi limite li ho fatti io, uno dopo l'altro: non sono pareri indipendenti. Codex non è installato (`CODEX_MODE: not_installed`). Il rapporto `07b` del revisore esterno è comparso mentre lavoravo: non l'ho letto. Non ho salvato il registro della skill.

## I rilievi del giro 6 sono risolti?

| Rilievo | Stato | Come l'ho controllato |
| --- | --- | --- |
| 06b-1 (ALTO), lotto di stato usato un Vcycle prima | **risolto** | programma `early`: visto 4 volte su 4, al giro 0, con tutte e due le FPGA |
| 06-1 e 06b-3 (MEDI), CRC e sessione non guardati | risolti | `dense 32`, 3 FPGA: CRC, sessione e posizione visti 6 su 6 ciascuno, ai giri 0, 2 e 4 |
| 06b-2 (MEDIO), `delete` nomina un file solo | risolto | prova nuova; difetto 96 visto |
| 06b-4 (MEDIO) e 06-2 (BASSO), oltre 5 GB si perde tutto | risolti | prova nuova; difetto 94 visto; le 6 cartelle qui sopra |
| 06b-5 (BASSO), cartella di CloudShell piccola | risolto, resta un caso | prova nuova; difetto 95 visto; rilievo 4 |
| 06-3 (BASSO), chi trattiene e chi manda tardi sono lo stesso | risolto quasi sempre | rilievo 6 |

## Rilievi

### 1. ALTO: la ripetizione dà per buona una FPGA che non aspetta il lotto di fermata
**Dove:** `host/replay.c:210` e `:222` (`may_be_at`, `send_some`), `:317-335` (`choose_trial`); `tests/circuit_faults.py:22`.

**Difetto messo nel circuito:** `fermata non aspettata`, già nella lista del core (`core-v4/guasti4.py` r. 96) e già in `BROKEN` ("does not wait for the stop lot"). La FPGA chiude il Vcycle senza sapere se la macchina si deve fermare.

**Prova.** `replay_many`, 18 giri, ogni FPGA a turno la vera, `every` 1 e 200. Otto programmi casuali con 6 o 8 FPGA che si fermano da soli (non ne ho provati altri di questo tipo):

| Programma | Macchina intera con il difetto | La ripetizione se ne accorge |
| --- | --- | --- |
| `dense 4`, 8 FPGA (è già in `run_tests.py`) | bloccata 8 volte su 8 | **0 su 16** |
| `dense 8` e `dense 32`, 8 FPGA | bloccata 4 su 4 ciascuno | **0 su 16** ciascuno |
| `dense 26`, 8 FPGA | bloccata 4 su 4 | 4 su 16 |
| `dense 2`, `14`, `18`, `22`, 6 FPGA | bloccata 4 su 4 ciascuno | **0 su 12** ciascuno |

In 7 programmi su 8 la ripetizione dice "18 giri buoni" 96 volte su 96. Il circuito giusto, nella macchina intera con `dense 4`, va bene 8 volte su 8. Lo dice anche il giudice del progetto: `circuit_faults.py`, in una copia con `PROGRAMS = [('dense', 4, 8)]`, stampa
```
HOLE     core, fermata non aspettata | dense 4 8: HOLE, wrong 6/6 with all the FPGAs (... machine stuck)
```

**Perché succede.** Nel circuito la risposta "ci si ferma" (`f_ferma`, `fnx4_passo.sv` r. 109) non si azzera fra una corsa e l'altra. Ogni giro ripete la stessa corsa, quindi dal secondo giro in poi la FPGA rotta trova la risposta giusta lasciata dal giro prima. Resta solo il giro 0, e lì chi manda la fermata è in ritardo solo per caso. **Controprova:** stesso difetto più l'azzeramento di `f_ferma` alla partenza: visto con 7 FPGA su 8, ai giri 3-10. L'ottava calcola la fermata da sé.

**Quanto è largo.** Riguarda programmi che si fermano al primo Vcycle, con molte FPGA. Con un programma scritto a mano per 2 FPGA che si ferma dopo 1, 2, 3, 4, 7 o 12 Vcycle il difetto si vede sempre. Ma i programmi del generatore del progetto che si fermano da soli lo fanno subito (dei 34 che ho trovato, 33 al Vcycle 1 e uno al 2), e `RISULTATI.md:81` consiglia proprio di ripeterne uno "che si ferma da solo". `circuit_faults.py` non se ne accorge perché i suoi programmi hanno al massimo 3 FPGA; la macchina vera ne ha 8.

### 2. ALTO: la ripetizione dà per buona una FPGA che al primo Vcycle aspetta lotti che non deve aspettare. La prova del progetto fallisce
**Dove:** stesso punto di `host/replay.c`.

**Difetto:** `stato non dato per buono nel primo periodo` (`guasti4.py` r. 84), uno dei 207. Nel primo periodo lo stato è già nella cassetta (ISA v4 §5.2); questa FPGA aspetta lo stesso quello degli altri. Nella macchina vera il circuito è uguale in tutte le FPGA: ognuna aspetta le altre e nessuna parte.

**Prova,** con i file del commit, senza cambiare niente:
```
$ python3 tests/circuit_faults.py --processes 1 "stato non dato per buono"
HOLE     core, stato non dato per buono nel primo periodo | early 0 2: harmless;
         dense 32 3: HOLE, wrong 6/6 with all the FPGAs (... machine stuck); dense 22 2: harmless;
         dense 2 3: HOLE, wrong 6/6 with all the FPGAs (... machine stuck)
1 faults, part 0/1: 1 HOLE
exit 1
```
Con `dense 4`, 8 FPGA: di nuovo HOLE, 6 su 6. Quindi una parte del lavoro `circuit` su GitHub deve uscire rossa.

**Perché succede.** Le finte mandano i lotti del Vcycle 0 senza aspettare niente: la FPGA rotta li riceve lo stesso e riparte.

**Correzione consigliata per 1 e 2, provata in una copia.** La causa comune è che le finte vanno al più presto possibile, mai al più tardi. Al giro 0 le finte mandano i lotti di k solo quando la vera ha mandato **tutti** i suoi di k. Una FPGA giusta non si blocca: per mandare i lotti di k non le servono quelli di k degli altri. Sono circa 6 righe: in `send_some`, dopo `may_be_at`,
```c
int shy = 0;
for (int q = 0; r->shy && p != FNXS_HOST && q < 9; q++) shy |= r->whole[q] <= m->k;
if (shy) break;
```
con `r->shy = trial == 0` in `choose_trial` e 0 in `replay_begin`. Risultati, con `dense 4` a 8 FPGA:

| Circuito | Risultato |
| --- | --- |
| rilievo 1 | visto 14 su 16, al giro 0; le altre 2 sono la FPGA che calcola la fermata da sé |
| rilievo 2 | visto 16 su 16, al giro 0 |
| giusto | mai fermato: 16 su 16, e 20 su 20 con i 4 programmi di `circuit_faults.py` |

È una prova di fattibilità, non la correzione finita. Vanno anche aggiunti un programma da 6-8 FPGA che si ferma da solo in `circuit_faults.py` e un difetto in `run_faults.py`.

### 3. BASSO: cambiare solo il registratore o il banco non fa partire la prova dei 207 difetti
**Dove:** `.github/workflows/f2-exchange-prep.yml:8-15` e `:51`. Il filtro dentro il lavoro dice che `bench/` e `tests/record_replay.py` devono far partire `circuit`, ma non sono nell'elenco `paths` del push: il workflow non parte proprio.

**Prova** (elenco e filtro letti dal file e applicati a un push con quel solo file):
```
tests/record_replay.py    il filtro vuole circuit: sì | il push fa partire il workflow: no
bench/replay_bench.cpp    il filtro vuole circuit: sì | il push fa partire il workflow: no
```
**Rimedio:** aggiungere i due percorsi a `paths`.

### 4. BASSO: `collect.sh`, rilanciato, dice che non c'è posto per un file che ha già scaricato
**Dove:** `aws/collect.sh:13-20` (`room`). Se lo scaricamento riesce ma si perde la risposta sul segno `COLLECTED`, o se il file arriva rovinato, il comando dice di rilanciare. Al secondo giro il file del primo occupa il posto, e `room` non ne tiene conto, anche se verrebbe riscritto sopra.

**Prova** (la funzione vera, risultati da 600 MB, cartella da 1.000 MB): la prima volta passa; la seconda, con lo stesso file già lì:
```
== risultati k: NON scaricati: pesano 600 MB e in rm ci sono 400 MB liberi
```
Non si perde niente e il messaggio dice di fare posto. **Rimedio:** contare come libero anche il file che c'è già, o cancellarlo prima.

### 5. BASSO: i documenti non dicono che la FPGA vera va provata con più di un numero
**Dove:** `README.md:34` e `:39` (un numero solo, 3), `RISULTATI.md:80-81`. Lo stesso difetto si vede o no a seconda del numero che si dà alla FPGA vera, perché ogni numero esegue una parte diversa del programma.

**Prova.** Rottura "the state opens one Vcycle early", `dense 2`, 3 FPGA, 18 giri: con la vera al numero 0 o 1, 18 giri buoni su 18 (4 prove su 4); con la vera al numero 2, fermata al giro 0 (2 su 2). Le prove del progetto contano "vista" se succede con almeno un numero; chi usa il README ne prova uno. `RISULTATI.md` dice solo di cambiare programma.

**Rimedio:** scrivere di ripetere la corsa con la FPGA vera a ogni numero, almeno per i 18 giri di prova.

### 6. BASSO: "quasi sempre un altro" non vale per tutti i programmi
**Dove:** `RISULTATI.md:80`, `PIANO.md:61`, `host/replay.h`. Chi trattiene i crediti e chi manda tardi adesso di solito sono diversi, ma non sempre.

**Prova.** `choose_trial` del commit su 12 registrazioni, ogni FPGA a turno: in 57 casi su 78 non coincidono mai; negli altri 21 sì, fino a 12 giri su 18 (`dense 14`, 6 FPGA, la vera è la 5), 8 su 18 (`dense 18`, 6 FPGA, la 3) e 7 su 18 (`dense 4`, 8 FPGA, la 1). In tutto 122 giri su 1.404. Tutti i partecipanti fanno comunque tutti e due i turni, e non ho trovato rotture che sfuggano per questo.

**Rimedio:** scrivere "di solito", oppure saltare avanti di uno quando coincidono.

## Passaggi degli specialisti

| Passaggio | Esito |
| --- | --- |
| Prove | rilievi 1 e 2; i difetti nuovi che ho lanciato cadono davvero |
| Stati e passaggi | rilievo 1: uno stato del giro prima nasconde il difetto |
| Contratto (`SCAMBIO.md`, ISA v4 §5.2) | la regola di `may_be_at` è giusta come "al più presto"; manca il caso "al più tardi" |
| Affidabilità e casi limite | rilievo 4. Il messaggio sbagliato resta circa 1 ms e l'errore 6 arriva dopo 2 (`fnxs_receive.sv`, BS = 18: 2-3 volte 1,05 ms): basta |
| Dati e cancellazioni | nessun rilievo: `delete` nomina tutto, `pack` resta sotto il limite |
| Sicurezza | nessun rilievo: il workflow resta in sola lettura, senza segreti |
| Prestazioni | nessun rilievo |
| Manutenzione, semplicità, visione d'insieme | rilievi 3, 5, 6 |
| Aspetto grafico | non serve: non ci sono pagine |
| Controllo dei cancelli (`gstack-gate-diff 81d57f47`) | letti i punti di questo lavoro: nessuna prova allentata |

**Due scale di voti.** Per la skill i rilievi 1 e 2 sono "CRITICAL" e, avendo una causa sola, il suo controllo (`gstack-review-precision gate`) li unisce in uno. Qui valgono i voti del progetto: ALTO, come nei giri 5 e 6 per lo stesso tipo di difetto.

## Conto

| Voto | Numero |
| --- | --- |
| CRITICO | 0 |
| ALTO | 2 |
| MEDIO | 0 |
| BASSO | 4 |

**NON PULITO.** È il quinto giro di fila con lo stesso tipo di alto (una FPGA che non aspetta, o aspetta troppo). La prova automatica dei 207 è la strada giusta e il rilievo 2 l'ha trovato lei: le mancano un programma da 8 FPGA e i risultati di tutte le parti.

File delle prove: `/tmp/f2x/r7-gstack` (`eight.py`, `whole.py`, `variant.py`, `stopk.py`, `trials.c`, `same.c`, `hole.log`, `st1.log`, `st2.log`, `fix8.log`, `fixc.log`).
