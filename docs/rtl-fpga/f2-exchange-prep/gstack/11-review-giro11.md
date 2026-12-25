# Esito: NON PULITO. 0 critici, 1 alto, 2 medi, 1 basso

Revisione gstack `review`, giro 11, del codice di `f2-exchange-prep` (25/12/2026). "Full review" con `--all-specialists`. Base `81d57f47`, codice al commit `d09388dc`; le correzioni nuove sono la differenza da `df7d2181`.
Nei comandi AWS non ho trovato errori, e la FPGA giusta non è mai stata fermata. L'alto è ancora una misura che manca: quattro memorie o contatori del circuito vengono usati solo in piccola parte dagli 11 programmi, e nessun documento lo dice.

## Cosa ha verificato / cosa NON ha verificato
**Letto:** tutti i comandi di `aws/`, l'AWS finto, l'elenco delle prove AWS e alcune di loro, il workflow; `host/` intero; `replay_bench.cpp`, metà di `peers_bench.cpp`; `platform_test.c`, `circuit_faults.py`, `programs.py`, `replay_tests.py`, `not_shown.txt`; quasi tutto `record_replay.py`; `SCAMBIO.md`, `PIANO.md`, `RISULTATI.md`, `README.md`; del core `fnx4_passo.sv`, `fnx4_consegna.sv`, `fnx4_raccolta.sv`; `fnxs_send.sv` e quasi tutto `fnxs_receive.sv`.

**Eseguito da me, in `/tmp/f2x/r11-gstack`:**

| Prova | Esito |
| --- | --- |
| `run_tests.py --quick lint platform peers` | tutto passato, 75 s |
| `replay_tests.py sizes` | passa; la tabella di `RISULTATI.md` §7 è giusta |
| `replay_tests.py`: `matrix` di `stop`, `steps`, `pauses`; `halfway 3 3`; `faults 3 3`; `broken early 2 18` | passano |
| circuito **giusto** con i miei due programmi (rilievo 1), le due FPGA a turno | 8 prove, mai fermato |
| 3 difetti miei e 1 della lista del core (rilievo 1) | passano |
| 6 prove AWS una alla volta | 5 passano; `limits` a volte muore da sola (rilievo 4) |
| "16 bits of the position" con le prove simulate dello scambio | visto: qui `not_shown.txt` dice il vero |
| conteggi: 219 difetti (100 + 107 + 12), 114 nostri, 18 modi, 25 prove AWS, 91 voci in `not_shown.txt` | giusti |

**NON verificato:**
- la prova larga intera dei 219 difetti (gira su GitHub) e i segnaposto `@@`;
- i motivi di `not_shown.txt`: letti, ma ne ho provato uno solo con un programma;
- le prove `far`, `long`, gli `--sweep`, `run_faults.py`, la prova sulle pagine grandi vere: non eseguiti;
- dei 79 difetti del core lasciati fuori dalla prova larga (rilievo 3) ne ho provato uno;
- niente su AWS vero e niente su una FPGA vera.

**Passaggi della skill:** gli specialisti e i casi limite li ho fatti io, uno dopo l'altro: non sono pareri indipendenti. Codex non è installato. I rapporti dei giri prima li ho guardati solo dopo aver scritto i miei rilievi: nessuno dei quattro c'era già.

## Rilievi

### 1. ALTO: quattro misure mancano, e i difetti che ci stanno dentro passano
**Dove:** `WANTED` in `tests/circuit_faults.py:26`; la tabella e la riga 140 di `RISULTATI.md` ("Oltre queste misure… Restano fuori: …").
La tabella dice quanti passi ha l'intera tabella e quanto è lungo un lotto. Non dice quanto si riempiono le memorie. Nessuna di queste quattro misure è fra quelle provate, né fra quelle dichiarate fuori:

| Misura | Il circuito | Gli 11 programmi arrivano a |
| --- | --- | --- |
| Righe in arrivo, tutti i lotti per le copie | 1.024 | 114 (`many`) |
| Righe in partenza, tutti i lotti per le copie | 1.024 | 192 (`steps`) |
| Passi della tabella per **un lotto solo**, per ricevere | contatore a 16 bit | 230 (`steps`) |
| Parole della memoria di un core | 16.384 | 64 |

**Prova: passano.** Tre difetti miei, più "memoria: 6 bit di indirizzo", che è già nella lista del core (`guasti4.py:164`):
```
UNDECLARED r11, delivery: 7 bits of the line in its memory    | 11 programmi su 11: harmless
UNDECLARED core, memoria: 6 bit di indirizzo                  | 11 programmi su 11: harmless
UNDECLARED r11, collection: 8 bits of the line in its memory  | steps, long, stop: harmless
UNDECLARED r11, delivery: 8 bits of the steps of a lot        | steps, long, stop: harmless
```
Il secondo e il terzo dei miei li ho provati solo con 3 programmi. Negli altri 8 i numeri della tabella sono più piccoli, quindi il taglio non cambia nessun indirizzo.

**Prova: fanno danni.** Due varianti di `steps`, sullo stesso circuito e **dentro tutte le misure dichiarate** (al massimo 15 righe per lotto, 4 copie, 1.380 e 2.760 passi):
- `q4`: lo stesso programma con 4 copie invece di 2, cioè 192 righe in arrivo e 384 in partenza;
- `two`: gli stessi valori in 3 lotti da 460 invece di 6 da 230.
```
seen  r11, delivery: 7 bits of the line in its memory   | q4 0 2: seen 4/4 | lot 0 for FPGA 1, Vcycle 1, word 0: 0x0e14, the recording has 0x07d4
seen  r11, collection: 8 bits of the line in its memory | q4 0 2: seen 4/4 | lot 2 for FPGA 1, Vcycle 0, word 0: 0x2919, the recording has 0x070a
seen  r11, delivery: 8 bits of the steps of a lot       | two 0 2: seen 4/4 | lot 0 for FPGA 1, Vcycle 1, word 192: 0x086a, the recording has 0x10d4
```
Per la memoria del core il danno è già scritto nella lista (`core-v4/risultati/guasti.txt:136`): "stato diverso, FPGA 0 core 0 memoria 64".

**Perché è alto:** una FPGA con uno di questi difetti passa tutte le 11 registrazioni e poi sbaglia i conti. I circuiti grandi hanno fino a 2.666 passi per ricevere (`PROGETTO-core-v4.md:50`).
**Correzione:** un programma con più di 512 righe per verso, uno con un lotto da più di 256 passi, uno che usa la memoria oltre le 64 parole; le quattro misure in `WANTED` e nella tabella.
**Cambio di metodo:** è il quarto giro di fila (8, 9, 10, 11) che manca una misura. Conviene partire dal circuito: un elenco di ogni memoria e di ogni contatore, con la grandezza costruita e quella raggiunta. Quello che non si raggiunge va scritto fra i limiti.

### 2. MEDIO: le 11 registrazioni non si possono provare su una sola immagine FPGA
**Dove:** `RISULTATI.md:81`: "La prova con la FPGA vera va fatta con almeno le 11 registrazioni della prova larga".
Le registrazioni sono fatte per tre circuiti diversi (2×2, 3×2 e 2×3 core). Il caricatore vuole che il numero di core sia **uguale** a quello costruito (`PROGETTO-core-v4.md` §2.7), e un'immagine ne ha uno solo.

**Prova:** il controllo vero del caricatore (`controlla_misure`), con i registri di ogni circuito:
```
2x2 core, L 4     loads 8 of 11 | long: il core costruito ha NX = 2, il programma è fatto per 3
3x2 core, L 4     loads 2 of 11
2x3 core, L 4     loads 1 of 11
12x8 core, L 14   loads 0 of 11 | early: il core costruito ha L = 14, il programma è fatto per 4
```
L'ultimo è il circuito `GRANDE` delle prove del core. Servono quindi tre immagini, cioè tre sintesi a pagamento, oppure le registrazioni rifatte per il circuito vero. `RISULTATI.md` parla di rifarle solo "se si cambia core (strada B)".
Non è alto perché il caricatore rifiuta e lo dice: nessun valore sbagliato passa in silenzio.
**Correzione:** scrivere che le 11 registrazioni si rifanno per la forma del circuito costruito e che `sizes` deve ripassare con quella forma; oppure fare tutti i programmi per una forma sola.

### 3. MEDIO: "i 207 delle liste" sono 207 su 316, e uno di quelli lasciati fuori passa
**Dove:** `RISULTATI.md:57` e `:144`, `PIANO.md:73`.
Le due liste hanno 179 e 137 difetti, in tutto 316. La prova larga ne prende 100 e 107. Restano fuori 79 difetti del core (`fnx4_core`, `fnx4_alu`, `fnx4_macchina`) e 30 della parte che gira sul computer. Lo dice solo il commento in cima a `circuit_faults.py`. Il paragrafo di riga 144 cita "179 su 179" e "137 su 137" e fa pensare che siano stati provati tutti.
I 30 del computer non sono circuito, e lasciarli fuori è giusto. I 79 del core sono dentro la FPGA vera.
**Prova:** il conteggio dalle due liste, e "memoria: 6 bit di indirizzo", che è uno dei 79: senza il filtro dei file la prova larga risponde `UNDECLARED` su 11 programmi (rilievo 1), cioè fallirebbe.
**Correzione:** far girare anche i 79, o scrivere nei documenti che non sono mai stati provati e perché.

### 4. BASSO: `test_aws.py <un nome>` a volte si ferma con un errore suo
**Dove:** `aws/tests/test_aws.py:821`. Il ciclo scorre `globals()` mentre la prima prova è già partita. `test_limits` apre un file senza chiuderlo, Python aggiunge `__warningregistry__` alle variabili del modulo, e il ciclo muore.
**Prova:** `test_aws.py limits`, 40 volte: 23 finiscono con `RuntimeError: dictionary changed size during iteration`. Con la lista intera, come la lancia `run_tests.py`: 0 su 40. È un falso allarme, non un errore nascosto.
**Correzione:** `list(globals().items())`.

## Modifiche alle prove che fermano gli errori (gate)
`gstack-gate-diff` da `df7d2181`: 18 pezzi guardati su 18. Nessuna soglia abbassata: `WANTED` sale (257 Vcycle, 1.025 e 2.049 passi) e i giri passano da 18 a 24. Da `not_shown.txt` sono usciti i motivi falsi del giro 10.

## Passaggi degli specialisti
| Passaggio | Esito |
| --- | --- |
| Prove, affidabilità delle prove | rilievi 1, 3 e 4 |
| Contratto (`SCAMBIO.md`), stati | rilievo 2; accensione, spegnimento e uccisione a metà: niente |
| Sicurezza | permessi del ruolo in sola scrittura, provati; nessun segreto nella differenza letta; niente |
| Affidabilità dei comandi AWS | freni, allarme, raccolta e cancellazione: niente di provato |
| Prestazioni, semplicità, manutenzione, codice ripetuto | niente di serio |
| Migrazione dati, grafica | non c'entrano |
| Casi limite e sguardo d'insieme | rilievi 1 e 2 |

**Piano contro lavoro fatto:** i tre pezzi promessi ci sono, e niente fuori dal compito. Il programma che lancia le 20 ore manca, ed è dichiarato.
**Controlli della skill senza risposta:** `gstack-approval-classes` non trova `origin/main` in questa copia. L'elenco delle parole vietate non esiste nel repo.
**Decisioni:** non ho corretto niente; le correzioni sono consigliate (deciso da Claude, da rivedere).
