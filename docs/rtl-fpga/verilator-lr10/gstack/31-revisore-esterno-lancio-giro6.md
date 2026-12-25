# Revisore esterno, lancio AWS, giro 6

File letti: `launch.sh`, `test_fake_aws.py`, `collect.sh`. Prove solo su copie in `/tmp/rev31` e `/tmp/rev31cli`. Nessuna chiamata ad AWS.

## Le correzioni sono giuste?
Sì. Provato con una vera AWS CLI (1.40.0) contro un server finto su 127.0.0.1:

| Risposte del server | Tentativi | Richieste arrivate | Codice letto da launch.sh |
|---|---|---|---|
| InternalError, poi InsufficientInstanceCapacity | default | 5 | InsufficientInstanceCapacity (il primo errore è nascosto) |
| le stesse | `AWS_MAX_ATTEMPTS=1` | 1 | InternalError |
| RequestLimitExceeded, poi VcpuLimitExceeded | default | 2 | VcpuLimitExceeded |
| le stesse | `AWS_MAX_ATTEMPTS=1` | 1 | RequestLimitExceeded |

Il testo "(reached max retries: 0)" che la CLI aggiunge non disturba la lettura del codice.

## Rompono qualcosa in launch.sh?
Non ho trovato rotture. Test sulla copia non modificata: `all cases hold, groups [25, 15, 1]`.
Conseguenza voluta: dopo RequestLimitExceeded resta `unknown.txt` e il rilancio si ferma. È la scelta prudente.

## I test se ne accorgono se si torna indietro?
| Modifica sulla copia | Test |
|---|---|
| tolto `AWS_MAX_ATTEMPTS=1` | fallisce |
| messo a 2 | fallisce |
| RequestLimitExceeded rimesso tra i rifiuti chiari | fallisce |
| tolti Unsupported e UnsupportedOperation | fallisce |
| tolto InstanceLimitExceeded | fallisce |
| tolti OptInRequired e PendingVerification | fallisce |
| tolti InvalidSubnet* e InvalidAMI* | fallisce |
| tolto VolumeLimitExceeded | **passa** |
| tolti AuthFailure e Blocked | **passa** |
| tolti UnsupportedOperation e InvalidInput | **passa** |

## Rilievi provati
- CRITICO: 0. ALTO: 0. MEDIO: 0.
- BASSO 1: cinque rifiuti della lista (VolumeLimitExceeded, AuthFailure, Blocked, UnsupportedOperation, InvalidInput) non sono provati dai test: tolti dalla lista, il test resta verde (ultime tre righe sopra). Se uno sparisse, il danno sarebbe solo un falso "può essere accesa", non una spesa. Rimedio: aggiungerli all'elenco `refused-` alla riga 194 del test.

## Cosa non ho provato
La CLI usata è la versione 1. Non ho provato la versione 2, né quale versione c'è in CloudShell.

PULITO
