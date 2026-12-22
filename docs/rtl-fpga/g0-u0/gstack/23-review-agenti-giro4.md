# Banco UVM con N agenti: revisione gstack `review`, giro 4 (22/12/2026)

**Bersaglio:** le correzioni dopo il giro 3, `git diff 699edbd7 8dfd70e7 -- lab/rtl-fpga/g0-u0/agenti` (8 file, +237 −23).
L'ho letto insieme ai file interi di `lab/rtl-fpga/g0-u0/agenti/`: la relazione `RISULTATI.md`, `rifai_agenti.sh`,
`misura_agenti.sh`, `analisi_alterna.py`, `analisi_alterna.awk` e i dati in `risultati/`. Ho letto anche i rapporti dei
giri prima, da `17-review-agenti-giro1.md` a `22-revisore-esterno-agenti-giro3.md`.

**Domande:**
1. Le correzioni risolvono i rilievi del giro 3 (`21-review-agenti-giro3.md` e `22-revisore-esterno-agenti-giro3.md`)?
2. Le nuove corse alternate (`risultati/misure_alterna.csv`, `analisi_alterna.py`, `analisi_alterna.awk`) sono fatte
   e analizzate bene? La relazione dice solo quello che dimostrano?
3. Ogni numero nuovo è vero (rifatto dai CSV) e ha l'etichetta giusta?
4. `rifai_agenti.sh` è corretto?
5. Ci sono errori nuovi?

## Esito: PULITO

**0 CRITICO, 0 ALTO, 1 MEDIO, 4 BASSO** (scala del progetto).

- **MEDIO 1** (`RISULTATI.md` r. 69-75, 195-215, 296-299): le corse alternate hanno sempre lo stesso ordine dentro
  ogni ripetizione, e il rapporto modo 3 / modo 1 dipende da quell'ordine. Ho rifatto 10 ripetizioni con 8 copie,
  alternando due ordini. Con UVM 2020 il rapporto è 0,91 con l'ordine invertito e 1,15 con quello della relazione, e
  i due gruppi di 5 non si toccano. Quindi "in più o in meno secondo la versione di UVM" e il 1,59× del modo 3 con
  UVM 2020 vengono dall'ordine delle corse, non da UVM. La conclusione principale invece regge, ed esce anche più
  forte: con l'ordine bilanciato il rapporto è 0,94 e 0,99.
- **BASSO 1** (`RISULTATI.md` r. 212 e 297-298): "rapporto delle mediane 0,93-1,20" è sbagliato come nome. Quei
  numeri sono la mediana dei rapporti di ogni ripetizione. Il rapporto delle mediane fa 0,96-1,16.
- **BASSO 2** (`RISULTATI.md` r. 32-34, 38-43, 60-62, 155): alcuni numeri valgono solo per la prima CPU e non lo
  dicono: 4,5 µs per agente, 11-16 e 43-46 µs, la tabella in cima, la quota del 20% con circa 4 agenti e del 50% con
  21-22, la cache "di questa macchina". Sulla seconda CPU fa 5,1-5,8 µs per agente e una quota del 35,5-35,7% con
  8 agenti. Anche la cache è diversa: L1d 32 KiB e L2 1 MiB.
- **BASSO 3** (`RISULTATI.md` r. 237): "circa 0,5 h di macchina (60 corse alternate)". Le corse fanno 1.163 s di CSV,
  cioè 0,32 h. Con l'orologio vanno dalle 03:18:03 alle 03:37:27, cioè 19,4 minuti.
- **BASSO 4** (`analisi_alterna.awk` r. 7 e 13): se una corsa non è valida, la versione awk legge 0 al suo posto e
  stampa mediane sbagliate senza avvisare. La versione Python invece si ferma con `KeyError`. Con i dati di oggi
  (60 corse valide su 60) non cambia nessun numero.

**I rilievi del giro 3 sono risolti tutti** (tabella sotto). Ho rifatto ogni numero nuovo dai CSV e tornano tutti.
Le due analisi rifanno i file salvati. Il CSV è uguale a quello in `agw/alt`. Le 60 corse hanno 621.533 cicli e
l'impronta giusta. `rifai_agenti.sh` è corretto, l'ho provato con 5 scelte di N.

## Come ho seguito la skill

Ho seguito a mano `/root/.claude/skills/gstack/review/SKILL.md` in modalità full con `--all-specialists`. Ho letto
questi file:
- `sections/preamble.md` e `sections/full-workflow.md`, passi 3-5.8. La revisione è in sola lettura, quindi
  niente Fix-First.
- `sections/plan-completion.md`. Nessun piano è legato al ramo, quindi l'intento viene dai rilievi del giro 3.
- `sections/review-army.md`, `sections/edge-case-audit.md`, le liste degli specialisti in `specialists/`.
- `../qa/sections/exploratory.md` e `scope.md`. La superficie è "funzionale": script a riga di comando e analisi.

Come checklist ho usato quella attiva stampata da `gstack-review-precision select`.

**Binari di gstack lanciati.** Li ho lanciati in un clone, `/tmp/rev23/repo`. Il ramo `base` è su `699edbd7`. Il ramo
`bersaglio` è `base` più `lab/rtl-fpga/g0-u0/agenti` preso da `8dfd70e7`. `git diff base --stat` dà 8 file,
+237 −23, uguale al bersaglio.
- `gstack-skill-start`: `SKILL_START_PROTO: 1`, `SESSION_KIND: interactive`, `TELEMETRY: off`. Ha chiesto della
  telemetria: non l'ho seguito, perché non faccio domande all'utente e non cambio impostazioni.
- `gstack-contributor-mode detect`: off (`CONTRIBUTOR_SOURCE_UNAVAILABLE`).
- `gstack-review-log --start review` e `--start edge-case-audit`, poi `--finish` per tutti e due. Tutti e due danno
  `issues_found`. L'edge-case ha anche `source: in-host`.
- `gstack-review-precision select --all-specialists --markers`: `REVIEW_MODE: multi-agent`, `DIFF_LINES: 260`,
  checklist attiva di 9 voci. Riga degli specialisti: "Dispatching 10 specialists: security, data-migration,
  api-contract, design, performance, state-machines, testing, maintainability, simplification, cross-cutting."
- `gstack-gate-diff base`: `listed=0 eligible=0 inspected=0 unread=0 tagged={} unmatched=8`.
- `gstack-banned-terms`: `none`.
- `gstack-codex-probe preflight`: `CODEX_MODE: not_installed`. Per la regola del progetto, la voce esterna del passo
  4.8 è un'altra istanza di Claude, e la lancia chi mi ha lanciato.
- `gstack-learnings-search`: nessuna voce.
- `gstack-specialist-stats`: nessuno specialista escluso.
- `gstack-review-precision gate`: lanciato, perché nella scala di gstack il BASSO 4 è CRITICAL (sotto).
- `gstack-skill-end`: `outcome=success`.

**Cose fatte a mano:**
- **Sotto-agenti:** in questa sessione non ho lo strumento Agent. I 10 specialisti e l'audit dei casi limite li ho fatti
  io, uno dopo l'altro (tabella in fondo).
- **QA (passo 4.7):** prove a riga di comando:
  - ho rifatto le due analisi;
  - ho fatto un terzo conto mio in Python sui due CSV;
  - ho dato alle analisi un CSV con una corsa rotta;
  - ho provato il ciclo `M3`/`GUS8` di `rifai_agenti.sh` con `set -euo pipefail` e 5 scelte di N;
  - ho fatto 60 corse nuove con 8 copie e due ordini alternati (MEDIO 1).

**Dove ho lavorato:**
- Ho lavorato solo in `/tmp/rev23`: clone, conti in `calc/`, corse in `inv/` e `dir/`, script `corse.sh` e
  `corse2.sh`. Lascio tutto lì per chi rivede.
- `/home/claude/agw` l'ho solo letto, e ne ho lanciato gli eseguibili attraverso collegamenti miei in `/tmp/rev23/inv/n8`
  e `/tmp/rev23/dir/n8`.
- Ho lanciato un solo programma pesante alla volta. Durante le mie corse il carico era 1,0 su 4 core (`uptime`), cioè
  solo le mie.
- Gli strumenti di gstack scrivono il loro registro in `/root/.gstack/projects/claude-fenvix/`.
- Nel repo ho scritto solo questo file, senza commit né push.

## Rilievi

### MEDIO 1. Le corse alternate hanno un ordine fisso, e il rapporto modo 3 / modo 1 cambia con l'ordine

**Dove:**
- `agenti/RISULTATI.md` r. 69-75: "come nel modo 1, entro il ±20% ... 0,93 e 1,11 con 8 agenti ... 8 agenti sulla
  seconda CPU danno 1,59-1,80× ... la tabella con il modo 1 vale entro circa il 10% anche per il modo 3, in più o in
  meno secondo la versione di UVM".
- La tabella alle r. 204-209 e la conclusione alle r. 211-215.
- Il comando per rifare la misura (r. 199-202) e la correzione del giro 3 (r. 296-299).

**Prova.**
- **L'ordine è sempre lo stesso.** Il comando della relazione (r. 199-202) e `misura_agenti.sh` (r. 13-16: ciclo
  esterno sulle ripetizioni, ciclo interno sulle varianti nell'ordine dato) fanno ogni ripetizione così: rtl-base,
  rtl-uvm17, rtl-uvm20, rip-base, rip-uvm17, rip-uvm20. Il modo 3 viene quindi sempre dopo il modo 1, e rip-uvm20 è
  sempre l'ultima corsa. I tempi dei log in `/home/claude/agw/alt/n8` lo confermano (rtl-base-1 03:18:07 ...
  rip-uvm20-1 03:20:55).
- **La mia prova.** Ho usato gli stessi eseguibili (`agw/lav/n8/obj-*`), lo stesso `multi.fnxm`, lo stesso
  `uscite.bin` e lo stesso `misura_agenti.sh`. Ho fatto 10 ripetizioni con 8 copie, una dopo l'altra, alternando due
  ordini:
  - ripetizioni dispari, ordine invertito: rip-uvm20, rip-uvm17, rip-base, rtl-uvm20, rtl-uvm17, rtl-base;
  - ripetizioni pari, l'ordine della relazione.

  Gli script sono `/tmp/rev23/corse.sh` e `corse2.sh`, i dati `/tmp/rev23/inv/misure_agenti.csv` e
  `/tmp/rev23/dir/misure_agenti.csv`. Le 60 corse finiscono tutte con OK, 621.533 cicli e l'impronta
  `00ef9d4098959b85`. Rapporto B modo 3 / B modo 1 per ripetizione (`/tmp/rev23/calc/c2.py`):

| UVM | ordine invertito (5 ripetizioni) | mediana | ordine della relazione (5 ripetizioni) | mediana |
| --- | --- | --- | --- | --- |
| 2020 | 0,853 0,837 0,976 0,907 0,910 | **0,907** | 1,151 1,245 1,222 1,004 1,019 | **1,151** |
| 2017 | 0,849 0,778 1,013 0,968 0,892 | 0,892 | 1,034 1,023 0,919 0,850 1,021 | 1,021 |

- **Cosa dice la tabella.**
  - Con UVM 2020 i due gruppi non si toccano: il più alto con l'ordine invertito è 0,976, il più basso con quello
    della relazione è 1,004. Se l'ordine non contasse, una separazione così capiterebbe con probabilità 2/252 = 0,8%
    (conto esatto dei ranghi, 5 contro 5).
  - Con l'ordine della relazione ritrovo il suo risultato: 1,15 contro 1,106 della relazione.
  - Con l'ordine invertito il modo 3 costa meno del modo 1 con tutte e due le versioni di UVM (0,89 e 0,91).
  - Con UVM 2017 l'effetto c'è nella stessa direzione, ma i gruppi si toccano.
- **Ordine bilanciato.** Se metto insieme le 10 ripetizioni, che hanno metà un ordine e metà l'altro, la mediana del
  rapporto è **0,944** con UVM 2017 e **0,990** con UVM 2020. Con la formula della relazione, la velocità del modo 3
  contro quella del modo 1 è 1,75 contro 1,67 con UVM 2017 e 1,63 contro 1,66 con UVM 2020. La differenza con UVM 2020
  è del 2%, non il 9% che dà la relazione (1,59 contro 1,75).
- Le mie corse sono tutte un po' più lente di quelle del CSV: B del modo 1 è circa 70 µs, contro 59-60. Per questo
  confronto solo i due ordini fra loro, nella stessa sessione, e non i miei valori con quelli della relazione.

**Cosa ne segue.**
- **Regge, ed esce più forte**, la conclusione principale: senza il modello sulla CPU il banco costa come nel modo 1
  (0,94-0,99 con l'ordine bilanciato). Il modo 2 invece costa fino a 2,25 volte. Regge anche la scelta della tabella
  del modo 1 per il prodotto.
- **Non è dimostrato:**
  - "in più o in meno secondo la versione di UVM" (r. 75);
  - il 1,59× del modo 3 con UVM 2020 (r. 73 e tabella r. 209);
  - il rapporto 1,106 come valore del modo 3 con UVM 2020.

  Una parte grande di questi numeri viene da dove cade la corsa dentro la ripetizione. Il perché (memoria, cache del
  disco o altro) non l'ho cercato.
- Non cambia nessuna decisione, per questo è MEDIO e non ALTO.

**Come si sistema:**
- Rifare le corse alternate cambiando anche l'ordine: ripetizioni dispari in un ordine e pari nell'ordine inverso,
  come ho fatto io, oppure un ordine a caso per ripetizione, scritto nel CSV.
- Scrivere il rapporto e la velocità con l'ordine bilanciato.
- Togliere "secondo la versione di UVM", oppure dimostrarlo con l'ordine bilanciato.
- Nella relazione, mettere l'ordine fra le cose che pesano sulla misura.

Il comando per rifare la misura (r. 199-202) va cambiato di conseguenza. Per esempio, due chiamate a `misura_agenti.sh`
con `PRIMA=k`, una per ripetizione, con le varianti in ordine inverso nelle ripetizioni dispari.

### BASSO 1. "Rapporto delle mediane 0,93-1,20" è la mediana dei rapporti

**Dove:** `agenti/RISULTATI.md` r. 212-213: "entro circa il ±20% (rapporto delle mediane 0,93-1,20)". Anche r. 297-298:
"rapporto 0,93-1,20 (mediane)".

**Prova.**
- Le r. 69-71 e la colonna della tabella (r. 204) dicono bene cosa sono questi numeri: "B3 / B1 per ripetizione,
  mediana". 0,927 / 1,106 / 1,201 / 1,000 sono la mediana dei 5 rapporti di ogni ripetizione (`analisi_alterna.py`,
  `q = [y / x ...]`, `statistics.median(q)`).
- Il rapporto delle mediane è un altro numero: B modo 3 mediana diviso B modo 1 mediana, dalle stesse righe di
  `analisi_alterna.txt`.
  - 8 agenti: 56,88 / 59,46 = 0,957 (UVM 2017) e 69,44 / 59,76 = 1,162 (UVM 2020).
  - 1 agente: 20,80 / 18,77 = 1,108 (UVM 2017) e 24,00 / 23,91 = 1,004 (UVM 2020).

  Quindi va da 0,96 a 1,16 (`/tmp/rev23/calc/c1.py`).

**Come si sistema:** scrivere "mediana dei rapporti per ripetizione 0,93-1,20" (o "rapporto delle mediane 0,96-1,16").
Il "±20%" resta giusto in tutti e due i modi. Una nota: 1,2009 arrotondato è 1,20, ma sta appena fuori dal ±20%.

### BASSO 2. I numeri che valgono solo per la prima CPU non lo dicono

**Dove:**
- `agenti/RISULTATI.md` r. 32-34: "cresce di circa 4,5 µs per ogni agente ... partendo da 11-16 µs ... Con 8 agenti
  il banco costa 43-46 µs".
- La tabella alle r. 38-43, senza la CPU nell'intestazione.
- Le r. 60-62: "la quota del 20% arriva con circa 4 agenti ... quella del 50% con circa 21-22".
- La r. 155: "una cache simulata come quella di un core di questa macchina (L1d 48 KiB, L2 2 MiB)".

**Prova.**
- La relazione stessa dice (r. 48-50) che la macchina ora ha un'altra CPU. Il riavvio è delle 02:53:22:
  `/tmp/.env-manager-ready`, e `/proc/uptime` dà 2.836 s alle 03:40:36.
- `risultati/lscpu-22-12.txt` dà "L1d cache: 128 KiB (4 instances)" e "L2 cache: 4 MiB (4 instances)", cioè 32 KiB e
  1 MiB per core, non 48 KiB e 2 MiB.
- Dai dati della seconda CPU (`analisi_alterna.txt`, mediane):
  - pendenza fra 1 e 8 agenti: (59,46 − 18,77) / 7 = 5,81 µs (UVM 2017) e (59,76 − 23,91) / 7 = 5,12 µs (UVM 2020),
    non 4,5;
  - B con 1 agente: 18,8-23,9 µs, non 11-16;
  - B con 8 agenti: 59-60 µs, non 43-46.
- Quota del banco, cioè B / (T_VER + B) con T_VER = 10⁶/9.270 = 107,87 µs: 35,5% e 35,6% con 8 agenti (non
  28,4-30,0%), 14,8% e 18,1% con 1 agente (non 9,5-11,8%).
- Con la retta fra 1 e 8 agenti, la quota del 20% arriva con circa 1,6-2,4 agenti e quella del 50% con circa 16-17.
  Questo è STIMATO, perché 2 e 4 agenti non sono misurati sulla seconda CPU.

Il paragrafo delle r. 48-56 dice già la cosa più importante, cioè la velocità con 8 agenti sulle due CPU. Per questo
è BASSO.

**Come si sistema:** scrivere "prima CPU" nelle r. 32-34, nell'intestazione della tabella e nelle r. 60-62. Alla
r. 155 scrivere "come quella di un core della prima CPU". In alternativa, una riga sotto la tabella con i valori
della seconda CPU.

### BASSO 3. "Circa 0,5 h di macchina" per le 60 corse alternate: sono 0,32 h

**Dove:** `agenti/RISULTATI.md` r. 237: "Giro 3 (22/12): circa 0,3 h di lavoro e circa 0,5 h di macchina (60 corse
alternate)".

**Prova.**
- La somma della colonna `secondi` di `risultati/misure_alterna.csv` fa 1.163,1 s, cioè 0,32 h
  (`/tmp/rev23/calc/c1.py`).
- Con l'orologio, la prima corsa (`agw/alt/n8/corsa-rtl-base-1.log`, finita alle 03:18:07 dopo 4,3 s) parte alle
  03:18:03. L'ultima (`agw/alt/n1/corsa-rip-uvm20-5.log`) finisce alle 03:37:27. Fanno 19,4 minuti.
- In quel giro non c'erano costruzioni nuove: i collegamenti in `agw/alt` puntano agli eseguibili di `agw/lav`.

**Come si sistema:** scrivere "circa 0,3 h di macchina (60 corse alternate, 20 minuti)".

### BASSO 4. Con una corsa non valida, `analisi_alterna.awk` dà numeri sbagliati senza avvisare

**Dove:** `agenti/analisi_alterna.awk` r. 7 (`NR > 1 && $6 == "OK" ... { t[...] = ...; n[$1] = 1; r[$1 "," $3] = 1 }`)
e r. 13 (`b1 = t[a ",rtl-" U[q] "," p[2]] - t[a ",rtl-base," p[2]]; ...`). Anche `analisi_alterna.py` r. 16-17.

**Prova.** Ho fatto un CSV uguale a `misure_alterna.csv`, ma con la riga `8,rtl-uvm17,1,...` segnata `ERRORE`
(`/tmp/rev23/calc/rotta.csv`):

```
$ python3 -I analisi_alterna.py rotta.csv
KeyError: ('8', 'rtl-uvm17', '1')
$ awk -F, -f analisi_alterna.awk rotta.csv | grep 'N=8 uvm17'
N=8 uvm17: B modo 1 58.76 us, B modo 3 56.88 us, B3/B1 mediana 0.897; velocità lr10 RT 0/2/10 modo 3: 1.79 / 1.76 / 1.62
```

- La r. 7 salta la riga non valida, ma `r[8,1]` resta segnato dalle altre corse della ripetizione 1. Alla r. 13, il
  valore che manca si legge come 0, e B modo 1 di quella ripetizione diventa −6,99 µs. La mediana passa da 59,46 a
  58,76 e il rapporto da 0,927 a 0,897, senza nessun avviso.
- La versione Python invece si ferma.
- Le due analisi esistenti invece non hanno questo problema: `analisi_agenti.py` e `.awk` fanno le coppie solo
  quando c'è la base della stessa ripetizione (giro 3, tabella del codice).

Il guaio esce solo se una corsa non è valida. Con i dati di oggi (60 valide su 60, rifatto da me) non cambia nessun
numero. Per questo nella scala del progetto è BASSO. Nella scala di gstack, `gstack-review-precision gate` lo
tiene CRITICAL ("blocking: yes"), perché dà un'uscita sbagliata con una causa che può capitare.

**Come si sistema:** tutte e due le analisi devono tenere solo le ripetizioni che hanno tutte e sei le varianti valide,
e stampare quante ne hanno tenute per ogni N. Si fa con un controllo `(k in t)` in awk e con un filtro su `rip` in
Python.

## Rilievi del giro 3: esito

| Rilievo del giro 3 | Cosa c'è ora | Prova | Esito |
| --- | --- | --- | --- |
| MEDIO 1 (esterno) e BASSO 2 (gstack): "come il modo 1 o meno" e 2,02-2,08× venivano da corse di giorni diversi | "o meno", "un po' meno" e "più prudente" tolti (`grep` trova "o meno" solo nella storia del giro 2, r. 283). La prima tabella dice ora "il modo 1 è del 21/12, quindi non nelle stesse ore" (r. 181-182). Ci sono 60 corse alternate nuove, con la loro tabella (r. 204-209) | numeri rifatti dal CSV (sotto) | **corretto**. Le corse nuove hanno un ordine fisso: MEDIO 1, nuovo |
| BASSO 1 (gstack e esterno): "meno del 10%" era un numero vecchio | r. 169-170: 20,07 / 4.779,6 = 4,20 ns; × 4.230,6 = 17,8 µs; su 57,83 = il 31%, "meno di un terzo" | `python3 -I -c`: 4,199 ns, 17,76 µs, 0,307 | corretto |
| BASSO 3 (gstack) e BASSO 2 (esterno): `rifai_agenti.sh` non rifaceva le 5 ripetizioni con 8 copie | r. 48-50: `PRIMA=$((R + 1)) ... "$((R + ${GUS8:-5}))" 8 gus-base gus-uvm17 gus-uvm20`, solo se 8 è fra gli N; si salta con `GUS8=0` | provato con `set -euo pipefail`: con N "1 2 4 8" e "8" si fa, con "1 2 4" e "2 4" no; `GUS8=0` lo salta. Il CSV ha 8 corse gus con 8 copie, 3 + 5 | corretto |
| BASSO 4 (gstack) e BASSO 2 (esterno): i minuti del modo 3 | `rifai_agenti.sh` r. 10-11 e `RISULTATI.md` r. 109: 6 min di costruzione, 5 di registrazione, 12 di corse, circa 22 in tutto | 338 s, 302,6 s e 695,6 s (giro 3), cioè 22,3 minuti | corretto |
| BASSO 5 (gstack): con N senza 1 o 8 lo script si fermava nel modo 3 | r. 51-52: `M3` prende solo 1 e 8 fra gli N; `${MODO3-$M3}` | provato con 5 scelte di N con `set -euo pipefail`: con "2 4" `M3` è vuoto e lo script va avanti (uscita 0); con "1 2 4" fa solo 1; con "4 8 1" fa 8 e 1 | corretto |

## Confermati (con la prova)

### Numeri nuovi rifatti dai CSV

| Frase (r.) | Prova | Esito |
| --- | --- | --- |
| Le due analisi rifanno i file | `python3 -I analisi_alterna.py risultati/misure_alterna.csv` e `awk -F, -f analisi_alterna.awk ...`: `diff` vuoto con `analisi_alterna.txt` e `analisi_alterna_awk.txt` | vero |
| Il CSV è quello delle corse | `cmp` con `/home/claude/agw/alt/misure_agenti.csv`: uguali. Nei 60 log di `agw/alt`: 30 volte "agenti 1, cicli 621533, impronta 25f95a66e5a3a271" e 30 volte "agenti 8, ... 00ef9d4098959b85"; 40 `UVM_ERROR :    0`; 20 "G0 base: OK" | vero |
| Il modo 3 legge il file giusto | ogni corsa `rip` finisce con l'impronta attesa; con un file sbagliato il banco si ferma (giro 3) | vero |
| B modo 1 18,77 / 23,91 / 59,46 / 59,76, B modo 3 20,80 / 24,00 / 56,88 / 69,44, i "da-a" e i rapporti 1,201 / 1,000 / 0,927 / 1,106 (r. 52, 69-71, 206-209) | terzo conto mio (`/tmp/rev23/calc/c1.py`): mediane dei rapporti 1,2009 / 0,9995 / 0,9273 / 1,1062 | vero |
| Velocità della seconda CPU: 1,75 / 1,59 con il modo 1; 1,59-1,80 e 1,45-1,63 con il modo 3; 2,20-2,31 con 1 agente (r. 52-54, 73-74, tabella) | `analisi_alterna.txt`, stessa formula di `analisi_agenti.py` | vero (ma vedi MEDIO 1) |
| "1,6-1,9× (da 1,59 a 1,91×)" e "con 1 agente 2,2-2,5×" (r. 53-54) | prima CPU 1,87-1,91 e 1,67-1,70, 2,43-2,52 con 1 agente; seconda CPU 1,75 / 1,59 e 2,20 / 2,31 | vero |
| "entro circa il 10%" sulla velocità (r. 74, 214) | 1,59 / 1,75 = −9,1%; 1,80 / 1,75 = +2,9%; con 1 agente −3,5% e 0% | vero come conto (vedi MEDIO 1) |
| "fino a 2,25 volte" (r. 71, 213) | 104,09 / 46,26 = 2,250 | vero |
| "B diversi del 29-66%" fra le due CPU (r. 222) | 18,77 / 11,29 = 1,663; 23,91 / 14,41 = 1,659; 59,46 / 42,89 = 1,386; 59,76 / 46,26 = 1,292 | vero |
| La differenza fra le due CPU non è rumore della macchina | con 8 agenti il tempo intero di rtl-uvm17 è 41,55-58,04 µs per ciclo sulla prima CPU e 63,26-73,09 sulla seconda, senza sovrapposizione. Anche rtl-base e rip-base sono più lenti (mediane 4,46 → 6,52 e 2,93 → 5,30 µs). Con 1 agente e UVM 2020 i B per ripetizione si toccano (13,28-20,68 contro 16,97-26,44), ma la mediana cambia di 1,67 volte | vero |
| La macchina è ripartita con un'altra CPU (r. 48-50) | `/tmp/.env-manager-ready` delle 02:53:22, `/proc/uptime`. `lscpu` di oggi è uguale a `lscpu-22-12.txt` (Xeon 2,80 GHz, L2 4 MiB in 4, L3 33 MiB). Per la prima CPU, nel repo ci sono due righe salvate il 18 e il 19/12, con "Intel(R) Xeon(R) Processor @ 2.10GHz": `luce-giro4/lotti_grandi/risultati/parallelo-rocket64.txt` e `luce-giro5-ia/risultati/parallelo-4g16.txt`. `docs/rtl-fpga/luce-giro5-ia/RISULTATO.md` r. 84 dice "L2 2 MB per core, L3 260 MB" | vero (si potevano citare quei file) |
| La prima misura del modo 3 è sulla prima CPU (r. 181) | i log del modo 3 di `agw/lav` vanno dalle 02:35:55 (`n1/registra.log`) alle 02:52:50 (`n8/corsa-rip-uvm20-10.log`), prima del riavvio delle 02:53:22 | vero |
| "a macchina ferma" (r. 50, 197) | fra le 03:17:30 e le 03:38 l'unico file cambiato fuori da `agw/alt` è della sessione che ha fatto le corse (`find -newermt`). Le revisioni del giro 3 erano già finite (file delle 03:13 e delle 03:17) | non smentito |
| 31% (r. 169-170) | sopra | vero |
| `rifai_agenti.sh` "circa 17 min l'una" e "circa 1,4 ore" (r. 8, 109) | ripetizioni 4-8 gus con 8 copie: 5.281,8 s, cioè 17,6 minuti l'una e 1,47 ore | vero, a meno dell'arrotondamento (nota) |
| Etichette | B della seconda CPU MISURATO, velocità STIMATO, il tempo di Verilator su lr10 RIPORTATO e non misurato su nessuna delle due CPU (r. 54-56) | giuste, tranne il BASSO 1 e il BASSO 2 |

### Codice

| File | Cosa ho guardato | Esito |
| --- | --- | --- |
| `analisi_alterna.py` | validità (esito, cicli, impronta per N), coppie della stessa ripetizione, mediane, `v3 = (T_VER + m1) / (T_NOI + m3 + rt)` e `v1` con m1 da tutte e due le parti, come `analisi_agenti.py` | giusto, tranne il BASSO 4 |
| `analisi_alterna.awk` | `med()` è un ordinamento per inserzione, e `split` con " " ignora lo spazio in testa; con 5 valori prende `a[3]`. Stesse formule. L'ordine di uscita (prima 8) cambia ma i valori sono uguali | giusto, tranne il BASSO 4 |
| `rifai_agenti.sh` | `GUS8`: `${GUS8:-5}`, quindi con `GUS8=` vale 5 e con `GUS8=0` si salta (provato). `M3` con `set -e`: un `[ ] \|\| [ ] && ...` falso non ferma lo script (provato con 5 scelte di N, sempre uscita 0). L'ordine dei passi è come nei dati: giro 1, rtl 4-10, gus 4-8, modo 3 | giusto |
| Comando della r. 199-202 | `misura_agenti.sh` usa `$LAV/firmware.hex`, `$D/multi.fnxm` e `$D/obj-$v/Vtb`. La cartella `agw/alt` ha proprio questi collegamenti, e `FNX_TRACCIA` passa a `Vtb` | giusto come comando (l'ordine fisso è il MEDIO 1) |

## Note (non contate come rilievi)

- **1,201 e "entro il ±20%"** (r. 69, 212): 1,2009 è appena sopra il 20%. A due cifre fa 1,20, quindi va bene.
- **"Fra 1 e 8"** (`rifai_agenti.sh` r. 9, `RISULTATI.md` r. 303): si può leggere come "da 1 a 8", cioè anche 2 e 4.
  Il codice prende solo 1 e 8. Meglio scrivere "1 e 8, se ci sono fra gli N".
- **Cosa ha verificato** (r. 13-14): dice che l'impronta è controllata "in `analisi_agenti.py` e in
  `analisi_agenti.awk`". Per le 60 corse alternate il controllo è in `analisi_alterna.py` e `.awk` (ed è vero, 60 su
  60). Alla r. 16 c'è ancora "in due modi", ma ora i modi sono tre (già notato nel giro 3).
- **Le revisioni del giro 3.** Le corse dei revisori del giro 3 sono partite dopo il riavvio delle 02:53. I loro
  tempi più alti di quelli del CSV, che loro attribuivano all'altro programma in corsa, sono quindi anche
  della seconda CPU. Per esempio, B modo 1 con 8 agenti: 57,60 per il revisore esterno, 59,46 per la relazione. La
  relazione (r. 195-196) cita il revisore esterno senza dire che era già sulla seconda CPU. Non cambia niente, perché
  quel confronto era alternato.
- **"Circa 1,4 ore"** (r. 109): fanno 1,47 ore, cioè circa 1,5.

## Specialisti e audit dei casi limite (fatti da me, uno dopo l'altro)

| Specialista | Cosa ho guardato | Rilievi |
| --- | --- | --- |
| security | nessun segreto nel diff (CSV, `lscpu`, script); nessun nuovo input esterno | nessuno |
| data-migration | `misure_alterna.csv` è un file nuovo e `misure_agenti.csv` non cambia; il comando della r. 199-202 scrive in una cartella ALTRA a parte, così il CSV vecchio non si tocca | nessuno |
| api-contract | nuova variabile `GUS8`, default di `MODO3` cambiato (da "1 8" a quelli che ci sono fra gli N), riga d'uso aggiornata | nessuno |
| design | non c'è interfaccia grafica | n/a |
| performance | le analisi leggono 61 righe | nessuno |
| state-machines | l'ordine dei passi di `rifai_agenti.sh` rispetto ai dati | nessuno |
| testing | due analisi uguali ai file; terzo conto mio; CSV rotto; 60 corse nuove con due ordini | MEDIO 1, BASSO 4 |
| maintainability (consiglio) | `analisi_alterna.py` e `.awk` ripetono costanti e impronte di `analisi_agenti.*`: si capisce, perché sono due conti indipendenti | nessuno |
| simplification (consiglio) | niente da togliere | nessuno |
| cross-cutting | relazione contro CSV, log, `lscpu` e tempi dei file | BASSO 1, 2, 3 |
| audit dei casi limite (in-host) | corsa non valida nel CSV (BASSO 4); N senza 1 o 8; `GUS8=0` e `GUS8=`; `MODO3=`; ordine delle varianti (MEDIO 1) | MEDIO 1 e BASSO 4, già contati |

**Pre-Landing Review: 5 issues (1 critical, 4 informational)** nella scala di gstack. Il CRITICAL è il BASSO 4:
`gstack-review-precision gate --read-only --diff-base base` lo tiene "CRITICAL (confidence: 9/10, blocking: yes)".
Nella scala del progetto è BASSO, per il motivo scritto nel rilievo. Quindi, nella scala del progetto: 0 CRITICO,
0 ALTO, 1 MEDIO, 4 BASSO.

**Gate edits: none detected (0 listed, 0 read; patterns: RH-1,RH-3,RH-4,RH-12,RH-13,RH-14,RH-15,RH-16).** Il diff non
tocca test, soglie o CI, e il controllo dell'esito in `misura_agenti.sh` non cambia.

## Riepilogo dei giri

| Giro | CRITICO | ALTO | MEDIO | BASSO | Esito |
| --- | --- | --- | --- | --- | --- |
| 1 (gstack) | 0 | 1 | 2 | 2 | NON PULITO |
| 1 (revisore esterno) | 0 | 0 | 2 | 5 | PULITO |
| 2 (gstack) | 0 | 0 | 1 | 2 | PULITO |
| 2 (revisore esterno) | 0 | 1 | 0 | 3 | NON PULITO |
| 3 (gstack) | 0 | 0 | 0 | 5 | PULITO |
| 3 (revisore esterno) | 0 | 0 | 1 | 2 | PULITO |
| 4 (gstack, questo) | 0 | 0 | 1 | 4 | **PULITO** |

Restano aperti il MEDIO 1 e i BASSI 1-4. Per la regola del progetto vanno corretti, oppure scritti con il motivo, e la
correzione ripassa da un revisore nuovo. Il MEDIO 1 chiede nuove corse, circa 35 minuti con 8 copie e 10 ripetizioni,
più quelle con 1 copia.
