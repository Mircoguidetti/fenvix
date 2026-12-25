# Esito: NON PULITO. 0 critici, 2 alti, 0 medi, 2 bassi

Revisione gstack `review`, giro 12, di `f2-exchange-prep` (25/12/2026). "Full review" con `--all-specialists`. Base `81d57f47`, codice al commit `9265ca10`; le correzioni nuove sono la differenza da `d09388dc`.
Nei comandi AWS non ho trovato errori, e la FPGA giusta non è mai stata fermata. I due alti sono nella ripetizione: l'elenco dei bit "mai mossi" è sbagliato, e un contatore tagliato a 8 bit passa tutti i 21 programmi.

## Cosa ha verificato / cosa NON ha verificato
**Letto:** tutti i comandi di `aws/`, l'AWS finto e le sue prove; `host/` intero; `bench/`; `programs.py`, `circuit_faults.py`, `moved.py`, `record_replay.py`, `not_shown.txt`; parte di `not_moved.txt` e di `platform_test.c`; il workflow; `PIANO.md`, `RISULTATI.md`, `README.md`, `SCAMBIO.md`; del circuito `fnx4_passo`, `fnx4_raccolta`, `fnx4_consegna`, parte di `fnx4_macchina`, `fnxs_send`, `fnxs_receive`, `fnxs_exchange`.

**Eseguito da me, su copie in `/tmp/f2x/r12-gstack`:**

| Prova | Esito |
| --- | --- |
| `run_tests.py --quick lint platform peers` | tutto passato |
| `test_aws.py`, tutte le 25 prove (senza `--sweep`) | 25 su 25 |
| `replay_tests.py`: `matrix early 0 2`, `matrix stop 0 2`, `broken 1 4 0`, `broken stop 2 0` | passano |
| `circuit_faults.py --sizes` | passa; la tabella di `RISULTATI.md` §7 torna, tranne la riga del rilievo 2 |
| `moved.py`, tutti i 21 programmi uno alla volta, con il conteggio corretto | rilievo 1 |
| un difetto mio sui 21 programmi, e una corsa più lunga | rilievo 2 |
| conteggi: 301 difetti (179 + 107 + 15), 114 nostri, 18 modi, 25 prove AWS, 21 programmi, 9.483 bit, 2.908 e 4.011 | come nei documenti (ma i tre conteggi di bit descrivono un elenco sbagliato: rilievo 1) |
| costo, nei due modi | 45,36 EUR per 20 ore, 50,84 EUR al tetto: sotto 68 |

**NON verificato:**
- la prova larga intera dei 301 difetti (gira su GitHub) e i segnaposto `@@`;
- i motivi scritti in `not_shown.txt`: letti, non provati;
- le prove `far`, `long`, gli `--sweep` e `run_faults.py`: non eseguiti;
- la prova sulle pagine grandi vere: gira solo su GitHub, qui ho controllato solo che si compili;
- niente su AWS vero e niente su una FPGA vera.

**Passaggi della skill:** gli specialisti e i casi limite li ho fatti io, uno dopo l'altro: non sono pareri indipendenti. Codex non è installato (`CODEX_MODE: not_installed`). I rapporti dei giri prima li ho aperti solo dopo aver provato i miei due alti.

## Rilievi

### 1. ALTO: l'elenco dei bit mai mossi è sbagliato, e con lui i numeri dei documenti
**Dove:** `tests/moved.py:31`; `bench/replay_bench.cpp:51`; `tests/not_moved.txt`; `RISULTATI.md:141` ("lo elenca il simulatore, bit per bit… muovono 71.291 bit su 80.774"); `PIANO.md:74`; `README.md:46`.
Ci sono due errori separati.

**a) Conta solo la prima FPGA di ogni programma.** `moved.py` crea la FPGA nuova prima di liberare quella vecchia. Quando la vecchia si chiude, `VerilatedCov::clear()` cancella i contatori di tutte e due. Prova con il file del repo, senza modifiche:
```
moved.py --one l-agenda 0 2     (2 FPGA, quindi 2 file di contatori)
29594018 byte   FPGA 0
      22 byte   FPGA 1          (solo l'intestazione: "# SystemC::Coverage-3")
```
**b) Conta come movimento anche l'accensione.** I registri partono da un valore a caso e il reset li porta a zero: per il contatore quel bit "si è mosso", anche se poi resta fermo per tutta la corsa.

**Prova.** In una copia ho liberato ogni FPGA prima di creare la successiva, e ho separato i conteggi dell'accensione da quelli della corsa. Poi ho rifatto i 21 programmi. Il totale è lo stesso dei documenti, 80.774 bit:

| Come si conta | Bit mai mossi | Non scritti in `not_moved.txt` |
| --- | --- | --- |
| Documenti | 9.483 | |
| Tutte le FPGA, accensione compresa | 4.404 | 0 |
| Tutte le FPGA, solo la corsa: mai su **e** giù | 24.363 | **16.106** |
| Tutte le FPGA, solo la corsa: mai cambiati, né su né giù | 6.474 | **3.235** |

Dei 9.483 bit dell'elenco, 1.226 invece si muovono durante la corsa, in una FPGA che non era contata.
Esempi di bit che non cambiano mai durante le ripetizioni:

| Registro | Fermi davvero | Scritti nell'elenco |
| --- | --- | --- |
| `fnx4_passo.sv n_corsa` (Vcycle della corsa) | 9-31 | nessuno |
| `fnx4_passo.sv j` (numero del Vcycle) | 9-31 | nessuno |
| `fnxs_exchange.sv session` | 1-15 | nessuno |
| `fnxs_exchange.sv cadence` (vale sempre 48) | 0-15 | solo 4-5, cioè i bit a 1 |
| `fnxs_send.sv tail[0]` (posizione nell'anello) | 16-23 | nessuno |

**Perché è alto:** l'elenco è il limite dichiarato di tutta la ripetizione. Chi lo legge crede mossi più di 3.000 bit che non lo sono. La prova su GitHub dice "every one is in not_moved.txt" anche così.
**Correzione:** in `moved.py` liberare la FPGA (`del p`) alla fine di ogni giro del ciclo; in `replay_bench.cpp` chiamare `VerilatedCov::zero()` subito dopo il reset; rifare `not_moved.txt` e i numeri di `RISULTATI.md`. Conviene anche una prova che fallisca se un file di contatori è vuoto.

### 2. ALTO: un contatore dei Vcycle tagliato a 8 bit passa tutti i 21 programmi
**Dove:** `tests/programs.py:176`; `WANTED` in `tests/circuit_faults.py:27` ("257, a counter of 8 bits is not enough"); `RISULTATI.md:138` ("Vcycle di una corsa registrata, **anche** con la fermata decisa dal programma: 300").
Una corsa finisce in due modi: con la parola di fermata, o quando `n_corsa + 1 == n_vcycle` (`fnx4_passo.sv:109`). L'unica corsa lunga, `stop`, ne chiede 320 ma si ferma a 300 con la sua parola. Fra quelle che finiscono con il numero, la più lunga è `early`, con 70. La misura "257" quindi non prova il contatore che dovrebbe provare.
Il difetto è un taglio semplice. I bit 0-8 di `n_corsa` si muovono e non sono in `not_moved.txt`, e nessun gruppo di `not_shown.txt` lo copre: "core, N a 16 bit" vuole più di 65.536 Vcycle, qui ne bastano 257.

**Prova: passa.** `n_corsa <= {24'd0, 8'(n_corsa + 1)}` in `fnx4_passo.sv:182`:
```
UNDECLARED rev12, 8 bits of the Vcycles of the run | 21 programmi su 21: harmless | 2979 s
```
**Prova: fa danni.** Lo stesso programma `early`, con 300 Vcycle invece di 70:
```
circuito giusto, tutte le FPGA simulate:   right, 300 Vcycles, ended by its number N
contatore a 8 bit, tutte simulate:         WRONG: machine stuck
circuito giusto, ripetizione:              3 giri su 3 con la FPGA 0, 3 su 3 con la FPGA 1
contatore a 8 bit, ripetizione:            0 su 3 e 0 su 3 ("Vcycle 300: not in the recording", "the machine does not stop")
```
**Perché è alto:** una FPGA così passa tutte le registrazioni e poi non si ferma più in ogni corsa di più di 256 Vcycle che finisce con il numero.
**Correzione:** portare `early` a 300 Vcycle (la ripetizione lo vede subito, come sopra), e in `WANTED` separare le due misure: Vcycle di una corsa che finisce con il numero, e di una che finisce con la fermata.

### 3. BASSO: `circuit_faults.py` con un nome sbagliato dice che va tutto bene
**Dove:** `tests/circuit_faults.py`, `main()`.
**Prova:** `circuit_faults.py nothing-has-this-name` stampa `0 faults, part 0/1: ; missed by some program: 0` ed esce con codice 0. Chi sbaglia a scrivere un nome crede di aver provato un difetto. Su GitHub non succede, perché lì si lanciano le parti e non i nomi.
**Correzione:** uscire con un errore se non c'è nessun difetto con quel nome.

### 4. BASSO: `not_moved.txt` spiega un segno che non usa
**Dove:** `tests/not_moved.txt:2` e `TOP` in `moved.py`: "`[*]`: the same for every place of an array".
**Prova:** `grep -c '\[\*\]' tests/not_moved.txt` dà 1, cioè solo la riga che lo spiega. `moved.py` non lo scrive mai.
**Correzione:** togliere la spiegazione.

## Controllo del compito e del piano
**Scope Check: pulito.** I tre pezzi promessi ci sono: comandi AWS, freni di spesa, finte FPGA. Niente fuori dal compito.
**Piano:** la prova 8 di `PIANO.md` (l'elenco dei bit) è fatta ma non mantiene quello che promette: rilievo 1. Il programma che lancia le 20 ore manca, ed è dichiarato.

## Modifiche alle prove che fermano gli errori
**Gate edits:** nessuna soglia abbassata. Ho riletto le righe tolte dalle ultime correzioni: `WANTED` sale (periodo da 4.097 a 65.535) e i difetti passano da 219 a 301. `gstack-gate-diff` ha letto solo 24 pezzi su 77, perché da quella base ci sono anche altri lavori del ramo.

## Passaggi degli specialisti
Dispatching 10 specialists: security, data-migration, api-contract, design, performance, state-machines, testing, maintainability, simplification, cross-cutting (fatti da me, in fila).

| Passaggio | Esito |
| --- | --- |
| Prove | rilievi 1, 2 e 3 |
| Sicurezza, soldi | ruolo che può solo scrivere, provato; allarme, tetto e spegnimento: niente |
| Contratto (`SCAMBIO.md`) | niente |
| Stati (macchina, corsa, immagine, deposito) | niente nei comandi; rilievo 2 per la fine della corsa |
| Prestazioni, semplicità | niente di serio |
| Manutenzione | rilievo 4 |
| Migrazione dati, grafica | non c'entrano: niente basi di dati, niente pagine |
| Casi limite e sguardo d'insieme | rilievi 1 e 2 |

**Prova esplorativa:** 5 comandi registrati, 3 come promesso; gli altri 2 sono i rilievi 1a e 3. Note in `/tmp/f2x/r12-gstack/qa/` (`exploration-002.json` … `exploration-005.json`), fuori dal repo.
**Pre-Landing Review: 2 issues (2 critical, 0 informational).** È il risultato di `gstack-review-precision gate`, che ha confermato i due alti. La skill ha solo due voti e chiama "critical" ogni difetto provato. Con i voti del progetto sono ALTI: nessuno dei due spende soldi o perde dati.

**Controlli della skill senza risposta:** `gstack-approval-classes` non trova `origin/main` in questa copia; l'elenco delle parole vietate non esiste nel repo.
**Decisioni:** non ho corretto niente. Le correzioni sono consigliate (deciso da Claude, da rivedere).
