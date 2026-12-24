# Revisione gstack `review`, giro 5, del codice di `f2-exchange-prep` (24/12/2026)

**Esito: PULITO.** 0 critici, 0 alti, 0 medi, 2 bassi. Il controllo nuovo sui crediti (commit `e1b13790`) funziona: ho provato a farlo sbagliare in centinaia di modi e non ci sono riuscito.

Skill: gstack `review` 1.111.7.0, "full review" con `--all-specialists`. Base `81d57f47`, codice al commit `903bbf84`.

## Cosa ha verificato / cosa NON ha verificato
**Letto:** tutto `host/`, i comandi `aws/`, l'AWS finto, `test_aws.py`, `run_tests.py`, `run_faults.py`, `tests/replay_tests.py`, `bench/replay_bench.cpp`, gran parte di `tests/platform_test.c` e di `tests/record_replay.py`, il README, il workflow, `PIANO.md`, `RISULTATI.md` (senza i segni `@@...@@`), i due rapporti del giro 4, l'incarico, `SCAMBIO.md` §2-5, `fnxs_host.h`. Il commit `e1b13790` riga per riga.

**Eseguito da me, in cartelle mie sotto `/tmp`:**

| Prova | Esito |
| --- | --- |
| `run_tests.py --quick lint platform replay` | tutto passato, 447 s; 14 casi della piattaforma; core che ignora i crediti visto 8 volte su 8 |
| `run_tests.py --quick peers` | tutto passato, 88 s |
| `run_faults.py 83 87-90` (i difetti del commit nuovo) | 5 visti su 5 |
| `test_aws.py collect_does_not_know launch_and_collect` | 2 su 2 |
| esperimenti miei sui crediti (sotto) | nessun errore |
| la riga del workflow che decide se lanciare le prove AWS, con le risposte vere di GitHub | rilievo 1 |

**NON verificato:**
- le altre 19 prove AWS, lo `sweep` e i difetti 1-82, 84-86 e 91: non li ho rifatti. I file di `aws/` non sono cambiati dal giro 4 (`git diff a4a3c18c HEAD` non ne contiene), e la corsa GitHub 51615159680 ha tutte le sue 11 parti riuscite, difetti 37-82 compresi;
- le prove lunghe (`long`, `credits 3 3`, `1 4`, `5 6`): giravano ancora in un altro lavoro;
- la corsa GitHub 51624199646 di questo commit: le pagine grandi erano ancora in coda;
- `bench/peers_bench.cpp` e `tests/huge_pages*`: eseguiti o compilati, non riletti riga per riga;
- niente su AWS vero e niente su una FPGA vera.

**Passaggi della skill:** la skill vuole un agente per ogni specialista; li ho fatti io, uno dopo l'altro, e anche la prova dei casi limite. Non sono quindi pareri indipendenti fra loro. Codex non è installato: manca la seconda opinione della skill, e il revisore esterno è un lavoro a parte. Non ho salvato il registro della skill, non ho lanciato la ricerca "slop" e non ho aggiornato gstack, che propone una versione nuova.

## Il controllo nuovo sui crediti
L'ho attaccato da tutte e due le parti: una FPGA guasta che passa, e una giusta che viene fermata.

| Esperimento | Guasta vista | Giusta mai fermata |
| --- | --- | --- |
| FPGA giocattolo che ignora i crediti **verso un solo destinatario**, o ne prende **una copia sola in più**. 2, 3, 5 e 8 FPGA, anelli da 512 e 2.048 righe, con e senza attesa degli altri | 376 su 376 | 40 su 40, 70 giri ognuna |
| Orologio che ogni tanto salta di 2 ms, finte lente a caso, `replay_many` chiamato un giro alla volta | 40 su 40 | 40 su 40, 42 giri ognuna |
| **Core vero** in Verilator, cambiato perché usi una copia in più (`occupati[lv] <= q_max`): programmi `dense` 22 con 2 FPGA e 3 con 3 FPGA, ogni FPGA a turno, da 1 a 2.000 cicli fra due passi | 20 su 20, sempre al primo giro | — |
| Le forme che nel giro 4 davano il falso allarme (100 lotti da una riga e 5 da 255 con 512 righe; 150 e 8 con 2.048; 40 e 2 con 512), più una mia (64 e 40 con 512) | 4 su 4 | 4 su 4 |

Anche la coda dei crediti basta: tiene 1.024 posti, e il core v4 ha al più 64 lotti e un `q_max` di 3 bit, cioè al più 448 crediti trattenuti.

## I rilievi del giro 4 sono risolti?

| Rilievo | Stato | Come l'ho controllato |
| --- | --- | --- |
| 04b-1, FPGA che ignora i crediti non vista (ALTO) | risolto | tabella qui sopra; `credits 22 2` con nessuno lento; difetti 83 e 87 visti |
| 04-1 (MEDIO) e 04b-2, FPGA giusta fermata | risolto | le stesse forme adesso passano; `small_full_ring` è nelle prove; difetto 88 visto |
| 04-2, testata sbagliata verso l'host | risolto scrivendo il limite | `RISULTATI.md` §5 e `PIANO.md` §3 |
| 04-3, errore vecchio nel messaggio | risolto | caso `faults` di `platform`; difetto 90 visto |
| 04-4, riletture non provate | risolto | caso `faults`; difetto 89 visto |
| 04-5 e 04b-3, numeri in `RISULTATI.md` | risolto a metà: i casi sono 14 su 14, il numero della corsa GitHub è ancora il vecchio | rilievo 2 |

## Rilievi

### 1. BASSO: con un push da più di 300 file le prove AWS si saltano in silenzio
`.github/workflows/f2-exchange-prep.yml:45`

Il passo `changed` chiede a GitHub i file cambiati e lancia le prove AWS solo se ce n'è uno di `aws/`. GitHub però ne elenca al più 300. Se quelli di `aws/` vengono dopo, il passo risponde "no": le prove non partono e la corsa resta verde.

**Prova.** Le stesse righe del workflow, su due intervalli veri di questo ramo che cambiano tutti e due 17 file di `aws/`:

| Intervallo | File cambiati (git) | File detti da GitHub | Di `aws/` | Risposta |
| --- | --- | --- | --- | --- |
| `eb6ee73d...903bbf84` | 294 | 294 | 17 | `aws=yes` |
| `0f4c7e65...903bbf84` | 413 | **300** | **0** | **`aws=no`** |

**Quanto pesa.** Serve un push che unisce molto lavoro altrui insieme a una modifica di `aws/`. I push di oggi sono più piccoli: dalla corsa 51592980797 a ora, in tutto, 141 file. Le prove si possono sempre lanciare a mano, e quelle già citate nei risultati sono girate davvero. Per questo è basso.

**Correzione, provata sugli stessi intervalli** (`aws=yes` in tutti e due, e ancora `aws=no` per `eb174138...903bbf84`, che non tocca `aws/`):
```
--jq 'if (.files | length) >= 300 then "lab/rtl-fpga/f2-exchange-prep/aws/" else .files[].filename end'
```

### 2. BASSO: `RISULTATI.md` cita ancora la corsa vecchia sulle pagine grandi
`RISULTATI.md:55`: "GitHub Actions, corsa 51592980797".

È metà del rilievo 5 del giro 4, che `PIANO.md` §7 dà per corretto ("corretti tutti"). **Prova:** quella corsa è del commit `ae7ae0f0`; dopo, `peers.c`, che la prova compila, è cambiato (`git diff --stat ae7ae0f0 eb174138 -- .../host/peers.c`: 10 righe in più).

La corsa giusta c'è già: **51615159680**, commit `eb174138`. Da lì a oggi `peers.c`, `mixed_platform.c` e `tests/huge_pages*` non sono cambiati (`git diff` vuoto). Il suo registro dice `huge pages: every check passes` e `faults: 2 seen of 2`.

**Correzione:** scrivere 51615159680.

## Da guardare prima di chiudere (non sono rilievi)
`RISULTATI.md:47` rimanda alla cartella `results/`, che adesso non esiste: la scrivono le corse ancora in lavoro. `run_faults.py` scrive `faults.txt` solo se fa tutti i difetti in una volta: se si fanno a pezzi, il file va messo insieme a mano.

## Passaggi degli specialisti

| Passaggio | Esito |
| --- | --- |
| Prove | rilievo 1. Le prove nuove cadono davvero quando si toglie la correzione (difetti 83, 87-90) |
| Manutenzione e semplicità | rilievo 2; la correzione ha tolto tre campi e una funzione, niente di morto |
| Sicurezza | nessun rilievo: workflow in sola lettura, senza segreti; il valore passa da variabili, non dentro il comando |
| Prestazioni | nessun rilievo: trattenere i crediti costa circa 1,25 ms in un giro ogni 64 |
| Dati e cancellazioni | nessun rilievo |
| Contratto con `SCAMBIO.md` | nessun rilievo |
| Stati e passaggi | nessun rilievo: chi trattiene cambia a ogni giro, anche fra una chiamata e l'altra |
| Affidabilità, casi limite, visione d'insieme | nessun rilievo oltre ai due |
| Aspetto grafico | non serve: non ci sono pagine |
| Controllo dei cancelli (`gstack-gate-diff 81d57f47`) | guardati i punti di questo lavoro: rilievo 1 |

**Due scale di voti.** Per la skill ogni prova saltata in silenzio è "CRITICAL", quindi lì il rilievo 1 blocca (`gstack-review-precision gate`: 1 critical). Qui valgono i voti del progetto: non c'è una spesa, una perdita di dati, un risultato sbagliato o una funzione promessa che non va.

## Conto

| Voto | Numero |
| --- | --- |
| CRITICO | 0 |
| ALTO | 0 |
| MEDIO | 0 |
| BASSO | 2 |

**PULITO**: zero critici e zero alti provati.
