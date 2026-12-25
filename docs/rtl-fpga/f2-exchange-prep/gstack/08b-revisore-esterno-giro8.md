NON PULITO: 0 critici, 1 alto, 0 medi, 3 bassi

# Giro 8, revisore esterno (24/12/2026, commit 6ec97d9a)

Revisore nuovo: ha ricevuto solo i file e la domanda. I rapporti in `gstack/` non li ha letti. File di prova in `/tmp/f2x/r8-ext/w/`.

## Cosa ha verificato / cosa NON ha verificato
**Verificato, eseguendo:**
- la ripetizione con il circuito **giusto**: 13 programmi (4 a circuiti con 2-3 FPGA, 6 densi con 2 FPGA, 3 densi con 4 FPGA), ogni FPGA a turno, 20 giri, tre velocità del programma host. Mai fermata per sbaglio;
- 10 rotture della lista dei 207, con il giro del programma host fino a 1.500 cicli (quello vero dura almeno 70-340 cicli, misurato qui). Nove si vedono anche con l'host lento. La decima, "apertura prima del tempo", non si è mai vista: 0 su 18 a ogni velocità. Non ho rifatto la macchina intera, quindi non dico se fa danni;
- quante voci hanno i lotti di tutti i programmi registrati, e un programma nuovo con lotti lunghi (rilievo 1);
- una FPGA finta al posto della vera, con errori scelti da me (rilievi 2, 3, 4);
- i comandi AWS: tre prove rifatte, tutte passate (`collect_does_not_know`, `folder_too_small`, `not_ours`). Altre sei lanciate insieme non sono finite in 9 minuti a macchina carica: non sono un rilievo;
- i conteggi scritti nei risultati: 25 prove AWS, 105 difetti, 207 rotture, 14 casi, 10 programmi.

**Verificato solo leggendo:** tutti i comandi in `aws/`, `peers.c`, `mixed_platform.c`, il flusso su GitHub. Nei comandi AWS non ho trovato un caso provato che perda soldi o dati, o che lasci qualcosa acceso.

**NON verificato:** l'AWS vero e la FPGA vera; le pagine grandi vere; la prova larga intera dei 207 e la prova degli errori AWS a ogni chiamata (`--sweep`), che non ho rifatto; i valori fra @@.

## 1. ALTO: nessuna registrazione ha un lotto più lungo di una riga. Una FPGA che sbaglia i lotti lunghi passa tutte e 5 le registrazioni
Una riga porta 32 voci. Il lotto più grande di ogni programma, contato con `lines.py`:

| Programmi | Voci del lotto più grande |
| --- | --- |
| i 5 della prova larga (`circuit_faults.py`) | 1, 3, 1, 4, 9 |
| i 10 della prova 2 (`run_tests.py`, `matrix`) | 2, 3, 3, 1, 3, 7, 6, 9, 9, 7 |
| 1.600 programmi degli stessi generatori | al più 12 |

Quindi **ogni lotto registrato è di una riga sola**. I programmi veri no: sul Rocket a 64 core sono "252-625 parole per coppia, cioè 8-20 righe, MISURATO" (`scambio-pcim/PROGETTO-scambio.md` r. 21).

**Prova.** Due rotture prese dalla lista dei 207, messe nel circuito vero:

| Rottura | 5 registrazioni (18 giri, ogni FPGA, due velocità) | Programma con lotti da 70 voci (3 righe): ripetizione | Lo stesso, con tutte le FPGA simulate |
| --- | --- | --- | --- |
| `core, consegna: riga 0 sempre` | **vista 0 volte su 36** | vista 4 su 4: "word 32: 0x0894, the recording has 0x0954" | sbaglia: "different state, FPGA 0 core 0" |
| `core, raccolta: riga 0 sempre` | **vista 0 volte su 36** | vista 4 su 4 | sbaglia: "different state, FPGA 0 core 0" |

Comandi: `five.py "<nome>"`, `wide.py replay "<nome>"`, `whole.sh "<nome>" x`.
Una terza, `core, consegna: riga in arrivo a 3 bit`, si vede 4 volte su 4 con lotti da 300 voci (10 righe). Con le 5 registrazioni non l'ho provata.

**Perché conta:**
- `RISULTATI.md` §5 dice di provare la FPGA vera con "almeno le 5 registrazioni della prova larga". Una FPGA con questo difetto le passa tutte, con ogni numero, e poi sbaglia il primo programma con lotti lunghi;
- `circuit_faults.py` queste rotture le chiama `harmless` e non `HOLE`, perché anche la macchina intera gira gli stessi programmi corti. La prova finisce bene e il buco non si vede;
- il limite non è scritto da nessuna parte.

Il banco `peers` manda lotti lunghi, ma prova solo il modulo dello scambio simulato: non il core, e non la FPGA vera.

**Correzione proposta (provata):**
1. aggiungere a `PROGRAMS` e a `matrix` un programma con lotti lunghi. `wide()` in `/tmp/f2x/r8-ext/w/wide.py` lo fa in 15 righe: 2 FPGA, un lotto per verso, ogni voce sommata a un registro. Con 70 e con 300 voci il circuito giusto passa 18 giri su 18, 4 volte su 4. Meglio 300 voci, cioè le righe del Rocket;
2. una prova che fallisca se nessuna registrazione ha un lotto di almeno 9 righe;
3. rifare la prova larga, ed elencare nei risultati le rotture `harmless` in tutti i programmi, con il motivo di ognuna. Oggi quella parola copre anche "nessun programma ci arriva".

## 2. BASSO: l'ordine dei lotti non si controlla
Contratto §4 regola 1 e ISA v4 §5.1: i lotti di una coppia arrivano nell'ordine in cui sono partiti. `arrived()` in `replay.c` non lo guarda.
**Prova:** una FPGA finta che manda la copia di k + 1 prima di quella di k fa 36 giri giusti su 36, con 2.222 scambi di posto (3 FPGA; con 5 FPGA 3.542). Programma `toy`, da `mine2.c`.
**Perché basso:** ho fatto arrivare due copie scambiate al core vero simulato, e in 4 prove su 4 non ha sbagliato.
**Correzione:** in `arrived()` rifiutare un k più basso dell'ultimo visto per lo stesso lotto; oppure scriverlo nei limiti.

## 3. BASSO: una frase dei risultati è più larga del controllo
`RISULTATI.md` §5: "Se la FPGA vera scrive nei campanelli o negli anelli di altri, la ripetizione la ferma". `rings_untouched()` salta tutta la zona dove legge la FPGA vera (`p == r->real`): gli anelli in cui scrivono le finte e l'host, e quelli delle FPGA che non ci sono.
**Prova:** una FPGA finta che riscrive una riga già letta dell'anello 1 → vera, e una che scrive 4 KB nell'anello di una FPGA assente, fanno tutte e due 36 giri giusti su 36 (`toy`).
**Correzione:** controllare gli anelli delle FPGA assenti anche nella zona della vera, e dire nella frase che gli anelli verso la vera non si guardano. Se scrive su righe non ancora lette lo vede il CRC.

## 4. BASSO: il registro degli errori della FPGA vera non lo legge nessuno, e non è scritto che va letto
Contratto §4 regola 9: dopo un errore 1, 2, 3, 4 o 6 "la corsa non vale". `replay.c` legge il registro 4 solo delle finte. Per la vera si affida a `board.check`, ma `replay.h` dice solo "the machine has stopped where it should, with the right state and no errors", senza nominare il registro dello scambio. Il banco lo legge (`replay_bench.cpp`, `check`), però il programma per la FPGA vera è ancora da scrivere.
**Prova:** con il registro 4 della vera a 0x5E (errori 1, 2, 3, 4 e 6) `replay_many` dà 20 giri giusti su 20 e nessun errore (`reg4`, da `mine3.c`).
**Correzione:** una riga in `replay_many` dopo `check`: leggere il registro 4 con `host->p.read` e fermarsi se non è 0.
