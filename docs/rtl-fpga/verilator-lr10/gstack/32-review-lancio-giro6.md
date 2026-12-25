# Review gstack: le correzioni al lancio dopo i file 29 e 30 (giro 6, 25/12/2026)

**Voti: 0 critici, 0 alti, 0 medi, 1 basso.** Il MEDIO dei file 29 e 30 è chiuso: `aws` fa una richiesta sola, quindi un rifiuto non può più nascondere un'accensione.

Skill: gstack `review` completa, con `cross-cutting` (l'unica lista di specialisti di questa versione), fatta tutta da me. Saltati, come chiesto: altri modelli, telemetria, commit, GitHub. Il revisore esterno **non** è qui; il file 31 non l'ho letto.

## Cosa ho verificato / cosa NON ho verificato
| Domanda | Prova (copie in `/tmp/rev32`, nessuna chiamata ad AWS) | Esito |
| --- | --- | --- |
| Prova intera | `python3 aws/test_fake_aws.py` | passa, gruppi 25, 15, 1, in 41 s |
| `AWS_MAX_ATTEMPTS=1` vale con il comando `aws` vero? | `launch.sh` intero; solo l'accensione passa da `aws` 1.42.0 verso un server su questo computer | sì: 15 lanci, sempre **1** richiesta |
| Vince sulle impostazioni dell'utente? | `~/.aws/config` con `max_attempts=5` e modo `standard`, `adaptive`, `legacy` (6 dei 15 lanci) | sì, sempre 1 richiesta |
| 500, 503, 504, collegamento caduto, `RequestLimitExceeded` | stesso server, con un rifiuto chiaro o un sì pronto come seconda risposta | resta `unknown.txt`, codice 1, avviso; la seconda risposta non viene mai chiesta |
| Rifiuti chiari e lancio buono | `VcpuLimitExceeded`, `InvalidParameterValue`, risposta buona | i rifiuti non lasciano niente; il lancio buono lascia solo `machine.txt` |
| Le prove nuove vedono i guasti? | 15 modifiche apposta a `launch.sh` | 10 viste, fra cui: un tentativo solo tolto o portato a 3, `RequestLimitExceeded` rimesso in lista, `Unsupported` tolto. 5 non viste: sotto |

**NON verificato:** AWS vero; la versione 2 di `aws` in CloudShell (qui c'è solo la 1.42.0); `collect.sh` letto solo in parte, `test_bench.sh` e `test_machine.sh` non rilanciati (fuori dal compito).

## Problema provato
**BASSO: cinque nomi della lista dei rifiuti non hanno ancora un caso nelle prove** (`launch.sh` riga 113). Tolti uno alla volta `VolumeLimitExceeded`, `AuthFailure`, `Blocked`, `InvalidInput`, `UnsupportedOperation`, la prova passa lo stesso:
```
('no_VolLim', 0, ['fake AWS: all cases hold, groups [25, 15, 1]'])     (uguale per gli altri quattro)
```
Il codice di oggi è giusto. Se uno di questi nomi sparisse, il lancio si bloccherebbe senza spendere: scomodo, ma dalla parte sicura. Rimedio: aggiungere i cinque nomi all'elenco `refused-` di `test_fake_aws.py`. Si può anche lasciare così, scrivendo il motivo.

`Pre-Landing Review: 1 issue (0 critical, 1 informational)`. Gate edits: none: nessuna prova tolta o allentata, solo aggiunte.

PULITO
