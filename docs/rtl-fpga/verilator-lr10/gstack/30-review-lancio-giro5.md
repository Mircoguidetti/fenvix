# Review gstack: le correzioni al lancio dopo i file 27 e 28 (giro 5, 25/12/2026)

**Zero critici, zero alti, 1 medio, 1 basso.** Il difetto dei file 27 e 28 è chiuso: ogni risposta non chiara di AWS lascia il blocco. Resta un caso più raro, che si chiude con una parola nel comando.

Skill: gstack `review` completa, con la lista `cross-cutting` (l'unica lista di specialisti di questa versione), fatta tutta da me. Saltati, come chiesto: altri modelli, telemetria, commit, GitHub. Qui **non** c'è il revisore esterno.

## Cosa ho verificato / cosa NON ho verificato
| Domanda | Prova (copie in `/tmp/rev30`, AWS finto) | Esito |
| --- | --- | --- |
| Prove intere | `test_fake_aws.py` | passa, gruppi 25, 15, 1 = i 41 scritti |
| Risposte non chiare: 429, 500, 502, 503, 504 e 9 nomi (`InternalError`, `Throttling`, `Unknown`...) | 14 lanci e 14 rilanci | sempre `unknown.txt`, poi FERMO, una sola richiesta di accensione |
| I rifiuti della lista | 18 nomi | non resta niente e il nuovo lancio parte |
| Le prove vedono i guasti? | 10 modifiche apposta a `launch.sh` | 8 viste, fra cui blocco scritto tardi, `Internal*` preso per rifiuto e `unknown.txt` che resta dopo il nome. Una non cambia niente (i numeri letti come nomi: non sono in lista). Una non vista: punto 2 |
| §6 e `lr10-all-cores.txt` | confronto con `expected.txt` | giusti: ciclo 491.403, 9.360 letture, 3.584 scritture, due impronte |
| §6 e `3x3-all-cores.txt` | corse contate, rapporti e mediane rifatti | giusti: 26 + 20 = 46, tutte `ok`; -7,9% e -4,9%, 143,13 kHz |
| "9 guasti nella tappa" (§6) | contati in `test_bench.sh` (letto) | giusto: 9 guasti, più 3 casi di tempo corto e 2 difetti messi apposta |
| Costo | `cost.py` | 12,91 e 22,39 €: giusti |
| Tabella dei giri di `PIANO-97-CORE.md` | confronto con i file 21-28 | voti ed esiti giusti |

**NON verificato:** AWS vero e quanto spesso succede il punto 1; la versione di `aws` in CloudShell (provata la 1.42.0); `test_bench.sh` e `test_machine.sh`, letti ma non rilanciati.

## Problemi provati
**1. MEDIO: un "rifiuto chiaro" può arrivare dopo una risposta non chiara, e il blocco si cancella** (`launch.sh` riga 106 e lista dei rifiuti). `aws` riprova da solo e mostra solo l'ultima risposta. Provato con `aws` vero contro un server locale, che risponde prima 503 e poi `RequestLimitExceeded`:
```
standard requests 3 ... An error occurred (RequestLimitExceeded) ... (reached max retries: 2)
```
Il 503 non si vede più. Se la macchina si era accesa con la prima richiesta (AWS finto):
```
primo lancio: codice 1, macchina accesa, allarme no, comando di raccolta no
rilancio con la macchina accesa:     si ferma (vede l'etichetta), accensioni 1
rilancio quando si è cancellata:     codice 0, accensioni 2, nessun FERMO
```
Perché non è alto: servono due guasti di fila; i due freni dentro la macchina restano; le istruzioni vietano di rilanciare.
Rimedio: `AWS_MAX_ATTEMPTS=1` davanti ad `aws ec2 run-instances`, solo per l'accensione vera. Così la risposta che si legge è l'unica. Provato: una richiesta sola, si legge `503`, e `test_fake_aws.py` passa. Non togliere solo `RequestLimitExceeded`: resterebbe il problema per gli altri nomi.

**2. BASSO: nessuna prova usa `Unsupported`** (zona che non ha quella macchina). Tolto dalla lista con `UnsupportedOperation`, le prove passano: `all cases hold, groups [25, 15, 1]`, codice 0. Il codice di oggi è giusto (passa alla zona seguente). Se si rompesse, si fermerebbe senza spendere. Rimedio: un caso nelle prove.

`Pre-Landing Review: 2 issues (0 critical, 2 informational)`. Gate edits: none: nessuna prova tolta o allentata, solo aggiunte.

PULITO
