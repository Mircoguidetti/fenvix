# Revisione gstack `review`, giro 3, del codice di `f2-exchange-prep` (24/12/2026)

**Esito: PULITO.** 0 critici, 0 alti, 4 medi, 4 bassi. I medi vanno corretti: due riguardano le prove (una non vede più un guasto, una fallisce per un avanzo di un'altra corsa), uno il messaggio di una macchina rimasta accesa, uno la fine della ripetizione.

Skill: gstack `review` 1.111.7.0, "full review" con `--all-specialists`. Base `81d57f47`, codice al commit `4ebbfb6d`; correzioni guardate con `git diff cdb05d60 HEAD -- lab/rtl-fpga/f2-exchange-prep`.

## Cosa ha verificato / cosa NON ha verificato
**Letto per intero:** i comandi `aws/`, `cost.py` e `cost.awk`, `host/`, `bench/`, `tests/`, `run_tests.py`, `run_faults.py`, il README, il workflow, `PIANO.md`, `RISULTATI.md` (senza i segni `@@...@@`), i due rapporti del giro 2, `SCAMBIO.md`.

**Eseguito da me, su una copia in `/tmp`:**
- `run_tests.py --quick`: `lint`, `platform` (12 casi), `replay` (4 programmi) e `peers`, tutto passato. Il gruppo `peers` l'ho lanciato con la riga di prova in più del rilievo 1;
- 18 delle 19 prove AWS passano; `test_machine_brakes` no (rilievo 2);
- 20 guasti di `run_faults.py`: 5, 8, 9, 12, 20, 22, 23, 25, 35, 36, 67-73, 75, 76, 77. Visti 19, **non visto il 25** (rilievo 1);
- due circuiti rotti apposta, al posto di quello vero, per la ripetizione;
- tre gruppi di esperimenti miei: comandi AWS con risposte perse, ripetizione con un messaggio rotto in fondo, errore del banco nell'attesa finale.

**Guardato, non rifatto:** la corsa GitHub 51592980797 (riuscita, "2 seen of 2").

**NON verificato:**
- gli altri 57 guasti. Il 74 non l'ho lanciato perché lascia un processo acceso (rilievo 2);
- il gruppo `sweep`, le registrazioni lunghe e quelle con 4-8 FPGA;
- niente su AWS vero e niente su una FPGA vera.

**Passaggi della skill:** gli specialisti li ho fatti io, uno dopo l'altro, senza altri agenti. Quindi non sono pareri indipendenti fra loro. Codex non è installato: manca la seconda opinione della skill; il revisore esterno è un lavoro a parte e il suo rapporto non l'ho letto. La ricerca automatica "slop" della skill non l'ho lanciata.

## I rilievi del giro 2 sono risolti?

| Rilievo | Stato | Come l'ho controllato |
| --- | --- | --- |
| 02-1 e 02b-2, avviso di `tar` (ALTO) | risolto | `test_machine_archive` passa; guasto 73 visto |
| 02-2, ordine alla chiusura (ALTO) | risolto | guasto 8 visto dalla prova dell'ordine |
| 02-3 e 02b-1, `collect.sh` spegne una corsa sana (CRITICO) | risolto | `collect_leaves_a_live_run` passa; guasti 67 e 68 visti |
| 02-4, `FNX_RIPROVA` dopo una cancellazione | risolto, resta un caso | `test_afi_again` passa, guasto 77 visto; rilievo 6 |
| 02-5 e 02b-3, macchina senza allarme e senza avviso | risolto se si perde la risposta, resta un caso | `launch_goes_wrong` passa, guasti 75 e 76 visti; rilievo 3 |
| 02-6, sette guasti che non provano quello che dicono | risolti 5, 9, 12, 20, 22, 23; **non il 25** | rilievo 1 |
| 02-7, due depositi | risolto, resta un caso | guasto 69 visto; rilievo 7 |
| 02-8 e 02b-8, "rimaste: 1" | risolto | letto il codice nuovo; `test_whole_life` passa |
| 02-9, esempio del README | risolto | l'esempio ora controlla l'esito |
| 02b-4, risultati interi presi per parziali | risolto | `results_are_not_lost` passa, guasto 70 visto |
| 02b-5, deposito non nostro | risolto | `test_not_ours` passa, guasti 71 e 72 visti |
| 02b-6, posti dichiarati letti e mai scritti | risolto | circuito rotto, campanello con 9 posti in più: 0 giri giusti su 5, "has errors 0x20 in register 4", per ogni FPGA |
| 02b-7, lotto di troppo alla fine | risolto se il lotto è scritto bene | rilievo 4 se è scritto male |

## Rilievi

### 1. MEDIO: il guasto 25 non è più visto da nessuna prova
`bench/peers_bench.cpp:336-338`, `run_faults.py:48`. `RISULTATI.md:59` dice "77 difetti, 77 visti".

Prova, lanciata due volte sul codice di adesso:

```
$ python3 run_faults.py 25
UNSEEN  25 peers.c, peers: the head never told when nothing is sent  <- every test passes
```

Perché: il commit `4ebbfb6d` ha messo prima di questo controllo il blocco dei 40 crediti. Mandare i crediti dice già fin dove si è letto, quindi il controllo dopo trova sempre il numero giusto.

Correzione, provata: prima della riga `for (int i = 0; i < 9; i++) peers_flush(s, 0);` aggiungere

```
peers_flush(s, 0); EXPECT(peers_send(s, 2, 0, 8, 8, 8, 1, d) == 1 && peers_receive(s, 0, 2, &l) == 1);
```

Con questa riga il codice buono passa ("ALL PASSED") e con il guasto 25 la prova fallisce ("FAIL refusals ... (line 339)").

### 2. MEDIO: `run_faults.py` lascia un processo acceso, e dopo la prova dei freni fallisce sempre
`aws/tests/test_aws.py:470-471`, `run_faults.py:99`.

Il guasto 74 toglie la riga che chiude i processi scappati. Il ciclo `while :; do date >> ...; sleep 0.0123; done` resta quindi acceso per sempre. `test_machine_brakes` cerca quel comando in tutta la macchina con `pgrep`, e trova l'avanzo di un'altra corsa.

Prova: sulla macchina c'è il processo 513, acceso alle 13:38 durante la corsa dei guasti, prima del mio lavoro. Con il codice buono:

```
FAILED test_machine_brakes: AssertionError: a process of the payload is still there
1 tests, 1 failed
```

La stessa riga è nel registro della prova completa delle 14:09 ("19 tests, 1 failed"), mentre `RISULTATI.md` riga 5 della tabella dice "19 prove, 0 fallite". In una copia ho cercato solo i processi nati da questa prova (quelli con la sua cartella in `/proc/<n>/environ`): passa, con il processo 513 ancora acceso. Quindi il codice dei freni è giusto; è la prova che guarda troppo largo. Anche due prove lanciate insieme si possono disturbare.

Correzione: cercare solo i processi di questa prova e chiuderli alla fine, anche quando fallisce. Il processo 513 va chiuso da chi l'ha acceso: io non l'ho toccato.

### 3. MEDIO: macchina accesa senza allarme, e il messaggio dice che non è cambiato niente
`aws/launch.sh:81-82` e `aws/launch.sh:91` (`ours` usa `must`), `aws/common.sh:31`.

Prova con AWS finto: tutte le risposte dell'accensione perse, e poi nessuna risposta neanche alla lista delle macchine. Uscita 1 e questo messaggio:

```
ERRORE: AWS non ha risposto a: aws ec2 describe-instances ...
Non è stato cambiato altro: si può rilanciare lo stesso comando.
```

Stato vero in quel momento: 1 macchina `running`, 0 allarmi. `collect.sh` non è nominato. L'avviso giusto ("LA MACCHINA POTREBBE ESSERE ACCESA LO STESSO") è già scritto poche righe sotto, ma non ci si arriva. I freni dentro la macchina restano, con il tetto di 50,84 €: per questo non è alto.

Correzione: in quel ciclo usare `ask`, trattare la mancata risposta come "non lo so" e finire sempre con l'avviso.

### 4. MEDIO: un messaggio rotto dopo la fine dell'ultimo giro non si vede
`host/replay.c:272-275`.

Prova: in una copia di `platform_test` la FPGA giocattolo manda un lotto di troppo con il CRC sbagliato.

```
rounds right 1 of 1, error ''; rereads of the fakes: 333 0
```

La finta ha riletto 333 volte un messaggio che non torna, e l'esito resta "tutto giusto". Un lotto di troppo scritto bene invece si vede. Inoltre le riletture (registro 22), che `SCAMBIO.md` §7 vuole scritte accanto al risultato, non sono riportate da `replay.h`, dal README, da `PIANO.md` o da `RISULTATI.md`.

Correzione: alla fine pretendere che ogni finta abbia letto fino all'ultimo campanello ricevuto, e riportare il numero di riletture.

### 5. BASSO: un errore del banco durante l'attesa finale viene perso, o blocca il programma
`host/replay.c:274`, `bench/replay_bench.cpp:161` (`now_us` dà `~0` quando c'è un errore).

Prova, con un errore messo alla k-esima lettura dell'orologio dopo il controllo:
- k=3: "rounds 1 of 1", senza errore;
- k=1: ancora in corso dopo 40 secondi, fermato da me.

Correzione: se `now_us` fallisce, finire con un errore.

### 6. BASSO: `FNX_RIPROVA=si` può restare bloccato fino a un'ora
`aws/make_afi.sh:48-50`.

Prova: cancellata la seconda immagine fallita, due lanci nella stessa ora con `FNX_RIPROVA=si` danno tutti e due "l'immagine ... non esiste più (cancellata). Per rifarla dallo stesso file: export FNX_RIPROVA=si, e rilancia", cosa già fatta. Vale se AWS tratta il codice della richiesta come l'AWS finto; su AWS vero non è verificato. Non costa niente.

Correzione: nel messaggio dire di riprovare dopo un'ora, oppure mettere nel codice della richiesta un valore nuovo, salvato, a ogni tentativo.

### 7. BASSO: `collect.sh` non termina una macchina oltre il tetto se S3 non risponde alla lista
`aws/collect.sh:47`. Il commento all'inizio di `main` dice che un problema del deposito non deve lasciare accesa una macchina.

Prova: macchina accesa da 2.000 minuti e lista di S3 che fallisce. Uscita 1, "AWS non ha risposto a: aws s3api list-objects-v2", macchina ancora `running`.

Correzione: non fermarsi lì; se la lista manca, andare avanti con il controllo del tetto.

### 8. BASSO: due punti dei documenti non seguono il codice
- `PIANO.md:37` dice che il codice della richiesta usa il "numero del tentativo". Il codice usa i nomi delle immagini fallite e l'ora.
- `RISULTATI.md:52` dice "12 programmi". In `run_tests.py:30-32` le registrazioni `matrix` sono 10; `faults`, `halfway` e `long` riusano `3 3` e `5 6`.

## Passaggi degli specialisti

| Passaggio | Esito |
| --- | --- |
| Prove | rilievi 1 e 2 |
| Manutenzione e semplicità | rilievo 8 |
| Sicurezza | nessun rilievo: il ruolo può solo scrivere, il deposito è privato, il workflow ha solo lettura, nessun segreto nei file |
| Prestazioni | nessun rilievo |
| Dati e cancellazioni | nessun rilievo: depositi e risultati non scaricati sono protetti |
| Contratto con `SCAMBIO.md` | rilievo 4 |
| Stati e passaggi | rilievi 3, 6, 7 |
| Casi limite | rilievi 4 e 5 |
| Aspetto grafico | non serve: non ci sono pagine |
| Controllo dei cancelli (`gstack-gate-diff 81d57f47`) | 13 punti guardati su 13, nessun rilievo in più |

## Conto

| Voto | Numero |
| --- | --- |
| CRITICO | 0 |
| ALTO | 0 |
| MEDIO | 4 |
| BASSO | 4 |

**PULITO**: zero critici e zero alti provati.
