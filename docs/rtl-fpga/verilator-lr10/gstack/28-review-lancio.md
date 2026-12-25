# Review gstack: le correzioni al lancio dopo i file 25 e 26 (25/12/2026)

**Zero critici, zero alti, 1 medio, 1 basso.** Il blocco ora si scrive prima dell'accensione e regge nei casi dei file 25 e 26. Resta scoperto un tipo di risposta di AWS.

Skill: gstack `review` completa, con la lista `cross-cutting` (l'unica lista di specialisti di questa versione), fatta tutta da me. Saltati, come chiesto: altri modelli, telemetria, commit, GitHub. Qui **non** c'è il revisore esterno.

## Cosa ho verificato / cosa NON ho verificato
| Domanda | Prova (copie in `/tmp/rev28`, AWS finto) | Esito |
| --- | --- | --- |
| Prove intere | `test_fake_aws.py` | passa, gruppi 24, 15, 1 |
| Risposta persa, `Unavailable`, nome illeggibile: poi rilancio con la macchina accesa e con la macchina sparita | 3 guasti, 2 rilanci ciascuno | sempre FERMO, una sola accensione |
| Pagina chiusa davvero (`launch.sh` ucciso durante l'accensione) | codice -9, `unknown.txt` resta | FERMO al rilancio |
| `\| FNX_ANCORA=si bash` vale per un lancio solo? | due lanci nella stessa pagina | sì: prima CORSA PARTITA, poi FERMO |
| Testi: `COME-SI-LANCIA.md`, `PIANO-97-CORE.md` §5 | confrontati con `launch.sh` e `collect.sh` | giusti, tranne la frase del punto 1 |

**NON verificato:** AWS vero; quanto spesso AWS dà la risposta del punto 1; la versione di `aws` che c'è in CloudShell (ho provato la libreria botocore 1.35.90).

## Problemi provati
**1. MEDIO: un errore 500, 502, 503 o 504 senza spiegazione è preso per un rifiuto chiaro, e il blocco si cancella** (`launch.sh` riga 110). Quando la risposta è vuota o è una pagina HTML, botocore scrive il numero al posto del nome. Provato con un server locale:
```
503 '<html>…' -> An error occurred (503) when calling the RunInstances operation (reached max retries: 2): Service Unavailable
500 ''        -> An error occurred (500) when calling the RunInstances operation (reached max retries: 2): Internal Server Error
```
La riga 110 tiene `unknown.txt` solo per `Internal…`, `Unavailable` e `ServiceUnavailable`. Con l'AWS finto (macchina accesa, poi `503`):
```
code 1, macchina accesa, allarme no, unknown.txt no, ultima riga "ERRORE:  An error occurred (503)"
rilancio con la macchina accesa:   si ferma (vede l'etichetta), accensioni 1
rilancio quando si è cancellata:   code 0, accensioni 2, nessun FERMO
```
In quel caso è falsa anche la frase di `COME-SI-LANCIA.md` "o non ha acceso niente, o ha già spento da solo la macchina, o scrive che cosa fare". Non è alto: è raro, i due freni dentro la macchina restano, con la macchina accesa il rilancio si ferma e le istruzioni vietano di rilanciare.
Rimedio: aggiungere `*"An error occurred (5"*` ai casi non chiari della riga 110, e un caso `503` alle prove. Provato in una copia: `unknown.txt` resta e il rilancio dà FERMO.

**2. BASSO: la prova `page-closed` non chiude la pagina** (`test_fake_aws.py` riga 45). `kill -KILL $PPID` uccide solo la parte di `launch.sh` che aspetta `aws`; `launch.sh` continua e scrive ERRORE (codice 1, non -9). Quindi la prova non vede il difetto per cui è nata. Ho rimesso il difetto in una copia (`unknown.txt` scritto solo dopo la risposta):
```
test_fake_aws.py con il difetto:  "all cases hold, groups [24, 15, 1]", codice 0
uccidendo davvero launch.sh:      codice -9, unknown.txt no, rilancio: code 0, accensioni 2
```
Il codice di adesso è giusto: con la stessa uccisione vera dà FERMO. Rimedio: nella prova uccidere `launch.sh` stesso e pretendere il codice -9.

`Pre-Landing Review: 2 issues (0 critical, 2 informational)`. Gate edits: none: nessuna prova tolta o allentata.

PULITO
