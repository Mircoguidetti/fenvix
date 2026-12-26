# Esito: PULITO — critici 0, alti 0, medi 1, bassi 2

Revisore esterno del giro 15. Copia in `/tmp/f2x/r15/ext`, commit `04081b1e`, confronto con `3c715969`. Prove mie in `/tmp/f2x/r15/ext-work`.

## Cosa ha verificato / cosa NON ha verificato
**Verificato, eseguendo:**

| Prova | Esito |
| --- | --- |
| `test_aws.py` machine_archive, machine_too_much, machine_brakes | 3 su 3 |
| `run_faults.py` 59, 73, 93 (il 73 è quello cambiato nel diff) | 3 visti su 3 |
| `pack` e `finish` veri, in scala 1/60 (un minuto = 1 s, limite S3 = 5 GB / 60), corsa che finisce al minuto 1247 di 1330 | 20 e 60 GB di testo: salvati, con l'elenco dei file esclusi. 90 GB: rilievo 1 |
| `stuck.py --check` | `ok: 8 cuts, the widths, the lists`, 3 min 8 s |
| ogni scrittura a zero che `stuck.py` adesso salta (`zeros.py`) | sono 19 registri e tutti hanno anche una scrittura per posto (`x[…]`), tenuta a 0. `passo[].v` e `g_first`, che hanno solo zeri, restano nell'elenco. Nessun registro sparisce |
| conteggi | 566 voci, 559 registri, 4 non tenuti; 24 programmi; 305 difetti; 27 prove `matrix`, tutte diverse |
| le 4 righe aggiunte a `not_shown.txt`: nel circuito, e nelle scritture dell'host dei 24 programmi (`vals.py`) | nessun registro dei core riceve un valore con il bit 16 o più alto; ogni partenza è dal Vcycle 0. I motivi scritti sono giusti |
| gli stessi 4 difetti nel circuito, programmi `early` e `code` (`--replayed`) | mai fermati, 0 su 4 ogni volta |
| passo `look` del workflow con un `gh` finto, 11 casi | `aws/`, `host/`, `bench/`, `circuit_faults.py`, `stuck.py`, `not_shown.txt` fanno partire i lavori giusti; se GitHub non risponde partono tutti. Vedi rilievo 3 |
| `run_tests.py --quick lint` | tutto a posto; costo massimo 50,84 € come nel documento |

**Verificato leggendo:** tutto il diff, `on_machine.sh`, `save_dcp.sh`, `launch.sh`, `collect.sh`, `limits.sh`, `stuck.py`, `circuit_faults.py`. Macchine insieme: `huge-pages` e `changed` (2), poi `aws`, `held`, `circuit` uno dopo l'altro con al massimo 4: la frase del commento è vera. La macchina non resta accesa oltre il tetto: i due spegnimenti sono messi prima di tutto e il diff non li tocca. Durante la copia di ogni ora il controllo della corsa si ferma al massimo circa 9 minuti (6 + 3): sta nel margine di 15.

**NON verificato:**
- i 4 difetti nuovi di `not_shown.txt` con gli altri 22 programmi e con tutte le FPGA simulate: è la prova larga, che viene dopo;
- `not_seen.txt`, i segni `@@…@@`, gli `--sweep`, gli altri 111 difetti di `run_faults.py`, il gruppo `replay`;
- il workflow su GitHub: provata solo la logica del passo `look`. Che la richiesta con l'inizio vuoto (lancio a mano) dia errore, e quindi faccia partire tutto, non sono riuscito a provarlo: da qui l'accesso è rifiutato;
- la velocità di `tar` su una f2.6xlarge: i numeri sono di questa macchina, carica (27-29 MB/s sul testo).

## Rilievi

### 1. MEDIO: se il primo archivio non finisce in metà del tempo che resta, non si salva niente, neanche i file piccoli
**Dove:** `lab/rtl-fpga/f2-exchange-prep/aws/on_machine.sh:23-30, 51, 58`.

Quando `tar` di tutta la cartella scade, `pack` esce con errore prima di scegliere i file da lasciare fuori. Ogni nuovo tentativo rifà la stessa cosa con metà del tempo di prima, quindi non può riuscire. Il commento alla riga 23 ("so that another try … still fit") promette un tentativo che dopo un tempo scaduto è inutile.

**Prova** (`bash pack.sh <on_machine.sh> 1500 text`, scala 1/60: come 90 GB di testo, fine corsa al minuto 1247):
```
adesso    4 FNX|ERRORE|archivio dei risultati non riuscito
          3 FNX|ERRORE|risultati non salvati, riprovo
          1 FNX|END|tempo massimo|non salvato             (su S3: niente)
f3597de0  1 FNX|ERRORE|risultati troppo grandi per S3|restano fuori 9 file
          1 FNX|END|tempo massimo|salvato in results/r    (41,8 MB, con i file piccoli)
```
**Conto:** al minuto 1247 restano 78 minuti prima del limite, la metà è 39. A 27 MB/s sono circa 63 GB di testo. Il disco è di 300 GB.

**Documenti falsi oltre quella misura:** `on_machine.sh:8` e `RISULTATI.md` §5 ("i file più grandi restano fuori finché il resto ci sta").

**Perché non è alto:** serve più di dieci volte la quantità del rilievo del giro 14 (6-7 GB), e un programma così ha già superato la regola dei 5 GB compressi.

**Correzione:** se il primo `tar` scade, passare subito alla scelta per dimensione semplice (`plain`) invece di uscire. Aggiungere a `test_machine_archive` un `tar` che si blocca solo senza `--exclude-from`.

### 2. BASSO: la copia di ogni ora manca anche per risultati dentro la regola dei 5 GB, e i documenti non lo dicono
**Dove:** `on_machine.sh:7, 88`; `RISULTATI.md` §2 ("Una copia parziale dei risultati va su S3 ogni ora").

**Prova** (`partial.sh`, stessa scala, con il tempo vero della riga 88):
```
60 MB di testo   (come 3,6 GB)   pack rc=0
170 MB di testo  (come 10,2 GB)  pack rc=1    compresso 47,4 MB, il limite è 83,3 (come 2,8 GB su 5)
```
Il primo `tar` ha 3 minuti: a 29 MB/s bastano per circa 5 GB di testo, 1,5 GB compressi. Oltre, le copie si fermano, e se la macchina muore si perdono tutte le ore dopo l'ultima riuscita. La riga nuova sulla console lo dice, ed è giusto. Dice però "resta quella di prima" anche quando prima non ce n'era nessuna: succede in `test_machine_archive`, dove il `tar` finto blocca ogni copia.

**Correzione:** scrivere il limite nella riga 7 e in §5. Cambiare il messaggio in "resta quella di prima, se c'è".

### 3. BASSO: una modifica al solo workflow non prova `held` e `circuit`, e il commento non lo dice
**Dove:** `.github/workflows/f2-exchange-prep.yml:3-6, 22, 59-62`.

**Prova** (passo `look`):
```
.github/workflows/f2-exchange-prep.yml => aws=no circuit=no held=no
```
Il file è fra i `paths`, quindi la corsa parte e finisce verde provando solo `huge-pages`. Se qualcuno cambia la riga che lancia `stuck.py` o `circuit_faults.py`, quella riga non viene eseguita. Il commento elenca che cosa non fa partire le prove (il circuito, `not_seen.txt`), ma non questo.

**Correzione:** aggiungerlo alla frase "run them by hand after one".

## Risposte alle domande
- **`on_machine.sh` può perdere i risultati?** Sì, solo con moltissimi dati (rilievo 1). L'alto del giro 14 (10 e 20 GB) è chiuso.
- **Può restare accesa oltre il tetto, o smettere di guardare la corsa?** Non ho trovato nessun caso.
- **`stuck.py` può lasciare fuori un registro o un bit senza dirlo, o dire "visto" quando non è vero?** Non ho trovato nessun caso nel circuito di oggi.
- **Il workflow può saltare prove o usare più macchine?** Le macchine sono quelle dichiarate. Le prove saltate senza dirlo sono solo quelle del rilievo 3.
- **Le righe nuove di `not_shown.txt` sono vere?** Sì, per quello che ho potuto provare.
- **I documenti dicono il vero?** Sì, tranne le frasi dei rilievi 1 e 2.
