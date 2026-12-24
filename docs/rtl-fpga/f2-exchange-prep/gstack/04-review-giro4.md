# Revisione gstack `review`, giro 4, del codice di `f2-exchange-prep` (24/12/2026)

**Esito: PULITO.** 0 critici, 0 alti, 1 medio, 4 bassi. Il medio va corretto: il controllo nuovo sui crediti, in certi casi, ferma una FPGA che non ha sbagliato.

Skill: gstack `review` 1.111.7.0, "full review" con `--all-specialists`. Base `81d57f47`. Le correzioni guardate riga per riga sono `git diff 4ebbfb6d a4a3c18c`.

## Cosa ha verificato / cosa NON ha verificato
**Letto:** i comandi `aws/`, l'AWS finto (le parti cambiate), `test_aws.py`, `host/`, `bench/`, `tests/`, `run_tests.py`, `run_faults.py`, il README, il workflow, `PIANO.md`, `RISULTATI.md` (senza i segni `@@...@@`), i due rapporti del giro 3, l'incarico, `SCAMBIO.md` e `fnxs_host.h`.

**Eseguito da me, su una copia in `/tmp`:**
- `run_tests.py --quick lint platform replay`: tutto passato (354 s). Il core che ignora i crediti è visto 2 volte su 2;
- 6 prove AWS, tutte passate: `machine_brakes`, `collect_does_not_know`, `collect_with_two_buckets`, `not_ours`, `afi_again`, `launch_goes_wrong`;
- `--sweep delete_afi collect`: 40 errori di AWS, 0 falliti;
- 5 guasti di `run_faults.py`: 25, 74, 80, 81, 82, tutti visti;
- esperimenti miei sulla ripetizione: i rilievi 1, 2, 3 e 4.

**Guardato, non rifatto:** il registro della corsa dei guasti 1-36 e 83-87 ("41 faults seen of 41").

**NON verificato:**
- il gruppo `peers` intero: ne sono girati solo i casi che servono al guasto 25;
- le altre parti dello `sweep` (`create`, `delete`, `afi`, `launch`, `live`) e i guasti 37-73, 75-79;
- le corse su GitHub: non ho fatto richieste in rete;
- il rilievo 1 sul circuito vero in Verilator: l'ho provato con la FPGA giocattolo di `platform_test.c`;
- niente su AWS vero e niente su una FPGA vera.

**Passaggi della skill:** gli specialisti e la prova dei casi limite li ho fatti io, uno dopo l'altro, senza altri agenti: non sono pareri indipendenti fra loro. Codex non è installato, quindi manca la seconda opinione della skill; il revisore esterno è un lavoro a parte. Non ho lanciato la ricerca "slop", non ho salvato il registro della skill e non ho aggiornato gstack, che propone una versione nuova.

## I rilievi del giro 3 sono risolti?

| Rilievo | Stato | Come l'ho controllato |
| --- | --- | --- |
| 03-1, guasto 25 non visto | risolto | rilanciato: visto, alla riga aggiunta |
| 03-2 e 03b-3, processo lasciato acceso (ALTO) | risolto | `machine_brakes` passa con due processi uguali accesi apposta da me sulla stessa macchina; guasto 74 visto |
| 03-3, macchina accesa e messaggio sbagliato | risolto | `launch_goes_wrong` passa, guasto 80 visto |
| 03-4, messaggio rotto in fondo | risolto; le riletture sono riportate, vedi rilievo 4 | caso `faults` di `platform` |
| 03-5, errore del banco nell'attesa finale | risolto | caso `board_fails` |
| 03-6, `FNX_RIPROVA` bloccato fino a un'ora | risolto con un messaggio giusto | `afi_again` passa |
| 03-7, S3 muto e macchina oltre il tetto | risolto | `collect_with_two_buckets` passa |
| 03-8 e 03b-6, documenti | risolto per i punti segnalati; un numero nuovo non torna | rilievo 5 |
| 03b-1, "non ancora finita" di una corsa finita (ALTO) | risolto | `collect_does_not_know` passa, guasto 82 visto, `--sweep collect` 32 su 32 |
| 03b-2, FPGA che ignora i crediti (ALTO) | risolto: adesso è vista. Il controllo però sbaglia in un altro caso | gruppo `replay`, `credits 22 2`; rilievo 1 |
| 03b-4, deposito sbagliato | risolto | `collect_with_two_buckets` passa, guasto 81 visto |
| 03b-5, errori mai scattati | risolto | la prova adesso fallisce se l'errore non scatta; 40 su 40 scattati |
| 03b-7, campi che devono essere 0 | risolto per le finte, non per l'host | rilievo 2 |
| 03b-8, profilo IAM di altri | risolto | `not_ours` passa |

## Rilievi

### 1. MEDIO: il conto dei crediti può fermare una FPGA giusta
`host/replay.c:169-171` e `:233`

Il conto delle copie torna a zero solo quando la finta ha mandato **tutti** i crediti che deve. Un messaggio ne porta 16. Se l'anello si riempie dopo il primo messaggio, una parte dei crediti è partita e una no: la FPGA vera usa quelli arrivati, come deve, e il conto la accusa.

**Prova.** FPGA giocattolo di `platform_test.c`, senza guasti, che rispetta i crediti; 2 FPGA, 2 copie ammesse. Stesse corse con tre versioni di `replay.c`:

| Anello, lotti dalla vera, lotti verso la vera | Codice di adesso | Senza il conto | Con la correzione qui sotto |
| --- | --- | --- | --- |
| 512 righe (`a` = 9), 100 da 1 riga, 5 da 255 righe | **0 giri su 3** | 3 su 3 | 3 su 3 |
| 2.048 righe (`a` = 11), 150 da 1 riga, 8 da 255 righe | **0 giri su 3** | 3 su 3 | 3 su 3 |

```
round 0 (run 1), replay: lot 0 for FPGA 0, Vcycle 2: 3 copies without a credit, 2 allowed
```

**Quanto pesa.** Il core v4 tiene al più 64 lotti per verso (`fnx4_macchina.sv:36`). Ho provato una griglia di forme da 16 a 64 lotti: con l'anello da 512 righe il falso allarme esce in 12 casi, a partire da 24 lotti verso la stessa finta; con quello di serie, da 2.048, in nessuno. I programmi registrati hanno al più 4 lotti per coppia, quindi le prove di adesso non ne soffrono. È medio per questo; ma se capitasse, fermerebbe una corsa pagata dando la colpa alla FPGA.

**Correzione, provata:** togliere `held`, `held_at` e `flushes`, e quando arriva un lotto contare quante volte il suo numero è ancora nella coda dei crediti da ridare di quel partecipante (`give` da `give_r` a `give_w`; per l'host `give_back` da `rr` a `rw`). Se sono già `copies`, è un errore. Con questa versione passano tutte le forme della griglia e i casi `every_shape`, `smaller_rings` e `faults`, compresa la FPGA che ignora i crediti. Aggiungere una di queste forme alle prove.

### 2. BASSO: una testata sbagliata mandata all'host non si vede
`host/replay.c:238-242`; `PIANO.md:61` dice che `replay` "si ferma e lo dice".

Il controllo guarda solo le FPGA finte. **Prova:** la stessa testata sbagliata (soli crediti, ma con un numero di lotto):
```
verso la FPGA 1: 0 rounds right of 1, '... got a header that is not 0 where it should be (contract, 2)'
verso l'host:    1 rounds right of 1, ''
```
La FPGA vera fa le testate tutte allo stesso modo, quindi di solito si vede da una finta.
**Correzione:** scrivere il limite in `PIANO.md`, perché `fnxs_host.h` non si cambia; oppure guardare in `replay.c` la testata appena letta nell'anello dell'host.

### 3. BASSO: un errore vecchio resta nel messaggio della chiamata dopo
`host/replay.c:302-319`

`replay_many` non pulisce `error` quando comincia. **Prova:** dopo un errore, una seconda chiamata in cui fallisce il caricamento dice:
```
round 0 (run 1), load: round 3 (run 4), replay: nothing moves
```
Il motivo scritto è quello di prima. L'esito resta giusto: la corsa risulta fallita.
**Correzione:** `r->error[0] = 0;` all'inizio di `replay_many`.

### 4. BASSO: nessuna prova guarda il numero delle riletture
`host/replay.c:265-269`

È il numero che `SCAMBIO.md` §7 vuole accanto al risultato. **Prova:** con `replay_rereads` cambiata perché dia sempre 0, i 13 casi di `platform` passano tutti. Le prove con Verilator lo stampano e basta (`tests/replay_tests.py:51` e `:59`).
**Correzione:** nel caso `faults`, dopo un CRC sbagliato e poi aggiustato, pretendere che sia maggiore di 0, e aggiungere il guasto a `run_faults.py`.

### 5. BASSO: `RISULTATI.md` non segue le prove di adesso
- `RISULTATI.md:54` dice "12 casi su 12"; la prova ne ha **13** (`board_fails` è nuovo): `ok the platform with one listed FPGA and 1-7 fakes on the fake SDK, 13 cases`.
- `RISULTATI.md:55` cita la corsa GitHub 51592980797. È già nel rapporto del giro 3, quindi è di prima di `a4a3c18c`, che ha cambiato `peers.c`, uno dei file compilati in quella prova. Va messo il numero della corsa nuova.

## Passaggi degli specialisti

| Passaggio | Esito |
| --- | --- |
| Prove | rilievo 4 |
| Manutenzione e semplicità | rilievo 5; la correzione del rilievo 1 toglie anche tre campi |
| Sicurezza | nessun rilievo: ruolo che può solo scrivere, deposito privato, workflow in sola lettura e senza segreti |
| Prestazioni | nessun rilievo |
| Dati e cancellazioni | nessun rilievo: adesso anche il profilo IAM si controlla prima di cancellarlo |
| Contratto con `SCAMBIO.md` | rilievi 1 e 2 |
| Stati e passaggi | nessun rilievo sui comandi AWS |
| Affidabilità e casi limite | rilievi 1 e 3 |
| Aspetto grafico | non serve: non ci sono pagine |
| Controllo dei cancelli (`gstack-gate-diff 81d57f47`) | 5 punti di questo lavoro guardati, nessun rilievo |

**Due scale di voti.** Per la skill ogni difetto di comportamento provato è "CRITICAL", quindi lì il rilievo 1 blocca (`gstack-review-precision gate`: 1 critical). Qui valgono i voti del progetto: CRITICO è una spesa senza controllo, una perdita di dati o un risultato sbagliato che passa per giusto; ALTO è una funzione promessa che non va. Il rilievo 1 è l'opposto, un risultato giusto che passa per sbagliato, e solo in una forma di programma che oggi non c'è.

## Conto

| Voto | Numero |
| --- | --- |
| CRITICO | 0 |
| ALTO | 0 |
| MEDIO | 1 |
| BASSO | 4 |

**PULITO**: zero critici e zero alti provati. Le correzioni di questi rilievi vanno rilette da un revisore nuovo.
