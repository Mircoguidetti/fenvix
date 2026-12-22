# Banco UVM con N agenti: revisione gstack `review`, giro 5 (22/12/2026)

**Bersaglio:** le correzioni dopo il giro 4, `git diff 8dfd70e7 47e76e88 -- lab/rtl-fpga/g0-u0/agenti` (9 file,
+300 −79). L'ho letto insieme ai file interi di `lab/rtl-fpga/g0-u0/agenti/`: `RISULTATI.md`, `alterna_agenti.sh`,
`misura_agenti.sh`, `analisi_alterna.py`, `analisi_alterna.awk` e i dati in `risultati/`. Ho letto anche i rapporti dei
giri prima, da `17-review-agenti-giro1.md` a `24-revisore-esterno-agenti-giro4.md`.

**Domande:**
1. Le correzioni risolvono i rilievi del giro 4 (`23-review-agenti-giro4.md` e `24-revisore-esterno-agenti-giro4.md`)?
2. Le corse alternate con l'ordine bilanciato (`alterna_agenti.sh`, `risultati/misure_alterna2.csv`) e le analisi
   aggiornate (`analisi_alterna.py`, `analisi_alterna.awk`) sono fatte bene? La relazione dice solo quello che
   dimostrano?
3. Ogni numero nuovo è vero (rifatto dai CSV) e ha l'etichetta giusta?
4. Ci sono errori nuovi?

## Esito: PULITO

**0 CRITICO, 0 ALTO, 1 MEDIO, 3 BASSO** (scala del progetto).

- **MEDIO 1** (`RISULTATI.md` r. 79-80 e 226-227): "usare il modo 1 è un po' prudente (2-6% sulla velocità)" e "la
  velocità con il modo 3 è più alta del 2-6%" non sono dimostrati. Con 8 agenti il modo 3 costa meno del modo 1 in 5
  ripetizioni su 10 e di più nelle altre 5, con tutte e due le versioni di UVM. Il 2-6% viene dal rapporto delle
  mediane. Con la mediana dei rapporti (0,988 e 0,991) la differenza fa 0,6-0,8%. Con il bootstrap l'intervallo al 95%
  va da −4% a +9% e da −4% a +13%. È lo stesso tipo di frase ("più prudente") che il giro 3 aveva già tolto.
- **BASSO 1** (`RISULTATI.md` r. 65-66): "sulla seconda con 8 agenti la quota è già 36,9-38,8%" tiene fisso il tempo
  di Verilator, ma non lo dice. Se Verilator rallenta come rtl-base (1,46 volte), la quota è 28,6-30,3%, cioè la
  stessa della prima CPU (28,4-30,0%). Il MEDIO 1 esterno del giro 4 chiedeva la condizione anche per le quote.
- **BASSO 2** (`alterna_agenti.sh` r. 6): "circa 2,3 min per ripetizione con 8 copie, 0,7 con 1" è sbagliato. Le corse
  vere fanno 3,0 minuti con 8 copie e 0,87 con 1, sia con la somma del CSV sia con l'orologio.
- **BASSO 3** (`analisi_alterna.awk` r. 27, `analisi_alterna.py` r. 26): se tutte le ripetizioni di un N sono tolte,
  awk stampa lo stesso una riga di numeri falsi: B 0,00, rapporto `-nan`, velocità 3,00. Python invece toglie quell'N
  senza scrivere niente per quell'N. Con i dati di oggi (120 corse valide su 120) non cambia nessun numero.

**I rilievi del giro 4 sono risolti tutti** (tabella sotto). Il MEDIO 1 esterno è risolto per le velocità; per la
quota ne resta un pezzo, che è il BASSO 1.

Ho rifatto ogni numero nuovo con un terzo conto mio, e tornano tutti:
- la tabella intera;
- 43-58%, 6,5-6,8 µs per agente, 1,46 e 1,15 volte, 2,16-2,22× e 2,29×;
- 0,65 h, 2-6%, 36,9-38,8%.

Inoltre:
- le due analisi rifanno i quattro file salvati;
- il CSV è uguale a quello in `agw/alt2`;
- le 120 corse hanno 621.533 cicli e l'impronta giusta;
- l'ordine bilanciato c'è davvero in tutte le 20 ripetizioni;
- `alterna_agenti.sh` funziona: l'ho provato con 2 ripetizioni e 1 copia.

## Come ho seguito la skill

Ho seguito a mano `/root/.claude/skills/gstack/review/SKILL.md` in modalità full con `--all-specialists`. Ho letto
questi file:
- `sections/preamble.md` e `sections/full-workflow.md`, passi 3-5.8. La revisione è in sola lettura, quindi
  niente Fix-First.
- `sections/plan-completion.md`. Nessun piano è legato al ramo, quindi l'intento viene dai rilievi del giro 4.
- `sections/review-army.md`, `sections/edge-case-audit.md`, le liste degli specialisti in `specialists/`.
- `../qa/sections/scope.md` e `exploratory.md`. La superficie è "funzionale": script a riga di comando e analisi.

Come checklist ho usato quella attiva stampata da `gstack-review-precision select`.

**Binari di gstack lanciati.** Li ho lanciati in un clone, `/tmp/rev25/repo`. Il ramo `base` è su `8dfd70e7`. Il ramo
`bersaglio` è `base` più `lab/rtl-fpga/g0-u0/agenti` preso da `47e76e88`. `git diff base --stat` dà 9 file,
+300 −79, uguale al bersaglio.
- `gstack-skill-start`: `SKILL_START_PROTO: 1`, `SESSION_KIND: interactive`, `TELEMETRY: off`. Ha chiesto della
  telemetria: non l'ho seguito, perché non faccio domande all'utente e non cambio impostazioni.
- `gstack-contributor-mode detect`: off (`CONTRIBUTOR_SOURCE_UNAVAILABLE`).
- `gstack-review-log --start review` e `--start edge-case-audit`, poi `--finish` per tutti e due con `issues_found`.
  L'edge-case ha `source: in-host`.
- `gstack-review-precision select --all-specialists --markers`:
  - `REVIEW_MODE: multi-agent`, `DIFF_LINES: 379`;
  - checklist attiva di 9 voci;
  - riga degli specialisti: "Dispatching 10 specialists: security, data-migration, api-contract, design, performance,
    state-machines, testing, maintainability, simplification, cross-cutting."
- `gstack-gate-diff base`: `listed=0 eligible=0 inspected=0 unread=0 tagged={} unmatched=9`.
- `gstack-banned-terms`: `none`.
- `gstack-approval-classes`: non ha controllato niente (`APPROVAL_SOURCE_UNAVAILABLE`, nel clone non c'è `origin/base`).
  Il diff non tocca nessun file `.gstack/`.
- `gstack-codex-probe preflight`: `CODEX_MODE: not_installed`. Per la regola del progetto, la voce esterna del passo
  4.8 è un'altra istanza di Claude, e la lancia chi mi ha lanciato.
- `gstack-learnings-search`: nessuna voce.
- `gstack-review-precision gate`: lanciato, perché nella scala di gstack il BASSO 3 è CRITICAL (sotto).
- `gstack-skill-end`: `outcome=success`.

**Cose fatte a mano:**
- **Sotto-agenti:** in questa sessione non ho lo strumento Agent. I 10 specialisti e l'audit dei casi limite li ho
  fatti io, uno dopo l'altro (tabella in fondo).
- **QA (passo 4.7):** prove a riga di comando:
  - ho rifatto le due analisi sui due CSV;
  - ho fatto un terzo conto mio, con test del segno e bootstrap (`/tmp/rev25/calc/c1.py`);
  - ho dato alle analisi tre CSV rotti: una corsa ERRORE, una riga mancante, tutte le corse di un N rotte;
  - ho lanciato `alterna_agenti.sh` con 2 ripetizioni e 1 copia (12 corse).

**Dove ho lavorato:**
- Ho lavorato solo in `/tmp/rev25`: clone, conti in `calc/`, corse in `alt/`. Lascio tutto lì per chi rivede.
- `/home/claude/agw` l'ho solo letto. Ne ho lanciato gli eseguibili attraverso collegamenti miei in `/tmp/rev25/alt/n1`.
- Ho lanciato un solo programma pesante alla volta: 12 corse brevi, 2 minuti in tutto, alle 05:08. Prima della corsa il
  carico era 0,01.
- I miei tempi non entrano in nessun rilievo. Servono solo a provare che lo script funziona.
- Gli strumenti di gstack scrivono il loro registro in `/root/.gstack/projects/claude-fenvix/`.
- Nel repo ho scritto solo questo file, senza commit né push.

## Rilievi

### MEDIO 1. "Usare il modo 1 è un po' prudente (2-6%)" non è dimostrato: con 8 agenti il modo 3 costa meno in 5 ripetizioni su 10

**Dove:**
- `agenti/RISULTATI.md` r. 79-80: "contro 1,69-1,73× e 1,54-1,57× con il modo 1: usare il modo 1 è un po' prudente
  (2-6% sulla velocità)".
- Le r. 226-227: "il numero giusto è quello del modo 1, che è un po' prudente (la velocità con il modo 3 è più alta
  del 2-6% con 8 agenti)".

**Prova.** Conto mio sulle 10 ripetizioni di `risultati/misure_alterna2.csv` (`/tmp/rev25/calc/c1.py`). Il rapporto
è B modo 3 / B modo 1 di ogni ripetizione.

| 8 agenti | rapporto per ripetizione (1-10) | sotto 1 | mediana dei rapporti | rapporto delle mediane | velocità modo 3 / modo 1, RT 0, con le mediane | stessa, bootstrap al 95% |
| --- | --- | --- | --- | --- | --- | --- |
| UVM 2017 | 0,765 1,059 0,950 1,009 0,898 1,165 0,957 1,109 0,967 1,078 | 5 su 10 | 0,988 | 0,957 | 1,028 | da 0,962 a 1,094 |
| UVM 2020 | 0,823 1,041 0,935 0,727 1,022 1,012 0,793 1,084 1,232 0,970 | 5 su 10 | 0,991 | 0,915 | 1,059 | da 0,963 a 1,128 |

**Cosa dice la tabella:**
- **Il test del segno.** 5 ripetizioni su 10 sono sotto 1 e 5 sopra, con tutte e due le versioni. Il test del segno
  dà p = 1: nessuna direzione.
- **Il 2-6% viene da quale numero si sceglie.** Viene dal rapporto delle mediane: si fa la mediana di B modo 1 e di B
  modo 3, ognuna da sola, e poi si divide. Con la mediana dei rapporti (0,988 e 0,991), la stessa formula dà
  (T_NOI + B1) / (T_NOI + 0,988 × B1) = 1,008 con UVM 2017 e 1,006 con UVM 2020. Quindi 0,6-0,8%, non 2-6%.
- **Il bootstrap.** Ho rifatto 20.000 volte la scelta a caso delle 10 ripetizioni (coppie modo 1 / modo 3 tenute
  insieme). L'intervallo va da −4% a +9% con UVM 2017 e da −4% a +13% con UVM 2020: contiene 1 e anche valori sotto 1.
- **Il rumore è più grande del 2-6%.** Con UVM 2017 e 8 agenti le ripetizioni dispari (ordine diretto) danno
  0,765-0,967 e le pari (ordine inverso) 1,009-1,165. I due gruppi non si toccano: con 5 contro 5 capita per caso solo
  con probabilità 2/252 = 0,8%. Il revisore gstack del giro 4, in un'altra sessione, aveva trovato l'effetto opposto:
  0,892 con l'ordine inverso e 1,021 con quello diretto. Quindi l'effetto dell'ordine vale circa ±10% e cambia segno
  da una sessione all'altra. L'ordine bilanciato lo toglie dalla mediana, ma la frase "più alta del 2-6%" sta dentro
  questo rumore.
- **Lo stesso numero cambia da una misura all'altra.** Con UVM 2020 e 8 agenti, sulla stessa CPU:

  | Misura | Rapporto |
  | --- | --- |
  | giro 3, ordine fisso | 1,16 |
  | revisore gstack del giro 4, bilanciato | 0,99 |
  | giro 4, bilanciato | 0,915 |

- **È già successo.** Il giro 3 aveva tolto "più prudente" proprio perché la direzione non era dimostrata
  (`RISULTATI.md` r. 316). Nel giro 4 è stato tolto "in più o in meno secondo la versione di UVM".

**Cosa regge:**
- "Lì il banco costa **come nel modo 1**" (r. 75 e 224) regge, ed è dimostrato bene: la mediana dei rapporti è
  0,99 con 8 agenti.
- Regge anche la scelta della tabella del modo 1 per il prodotto.

Non cambia nessuna decisione, per questo è MEDIO e non ALTO.

**Come si sistema:** sostituire le due frasi con "il modo 3 dà la stessa velocità del modo 1: in 5 ripetizioni su 10
costa meno e in 5 di più; con le mediane la differenza è del 2-6%, ma sta dentro il rumore (bootstrap al 95% da −4% a
+9-13%)". Togliere "prudente", e scrivere come correzione del giro 5 che la direzione non è dimostrata.

### BASSO 1. La quota "già 36,9-38,8%" sulla seconda CPU tiene fisso il tempo di Verilator senza dirlo

**Dove:** `agenti/RISULTATI.md` r. 65-66: "sulla seconda con 8 agenti la quota è già 36,9-38,8%".

**Prova.** La quota è B / (T_VER + B), con T_VER = 10⁶ / 9.270 = 107,87 µs (RIPORTATO):
- 63,04 / 170,91 = 36,9% e 68,40 / 176,28 = 38,8%. Il conto è giusto, ma tiene T_VER fisso.
- La relazione stessa dice (r. 56-58) che sulla seconda CPU rtl-base con 8 copie è 1,458 volte più lento. Con
  T_VER × 1,458 la quota fa 63,04 / 220,3 = 28,6% e 68,40 / 225,7 = 30,3% (`/tmp/rev25/calc/c1.py`, righe "quota T x
  f"). È la stessa della prima CPU (28,4-30,0%, tabella r. 44).
- Il "già" fa pensare che sulla seconda CPU il banco pesi di più, e questo non è dimostrato.
- Il revisore esterno del giro 4 (MEDIO 1) lo aveva scritto: "Lo stesso vale per il conto delle quote ... con T_VER
  fisso". La correzione ha messo la condizione sulle velocità della stessa frase (r. 67-68), ma non su questa quota.

È BASSO perché la velocità accanto ha la condizione giusta, e la decisione non cambia.

**Come si sistema:** scrivere "36,9-38,8% con il tempo di Verilator tenuto fisso; 28,6-30,3%, come sulla prima CPU, se
Verilator rallenta come rtl-base", e togliere "già".

### BASSO 2. Il commento di `alterna_agenti.sh` dà tempi sbagliati: 3,0 e 0,87 minuti per ripetizione, non 2,3 e 0,7

**Dove:** `agenti/alterna_agenti.sh` r. 6: "(circa 2,3 min per ripetizione con 8 copie, 0,7 con 1)".

**Prova.**
- **Somma della colonna `secondi` di `risultati/misure_alterna2.csv`:** 1.811,5 s con 8 copie e 519,2 s con 1, su 10
  ripetizioni. Fanno 3,02 e 0,87 minuti per ripetizione.
- **Orologio, dai log di `agw/alt2`:** con 8 copie dalle 04:22:58 alle 04:53:10, cioè 30,3 minuti in 10 ripetizioni.
  Con 1 copia dalle 04:53:11 alle 05:01:51, cioè 8,7 minuti.
- **Corse del giro 3 (`misure_alterna.csv`):** 2,92 e 0,96 minuti.
- **Mia prova, 2 ripetizioni con 1 copia:** 2 minuti e 4,5 secondi, cioè 1,04 minuti per ripetizione.

È BASSO perché è solo un commento. Il tempo del giro 4 nella relazione (0,65 h, r. 252) invece è giusto: 2.330,7 s
fanno 0,647 h.

**Come si sistema:** scrivere "circa 3 min per ripetizione con 8 copie, 0,9 con 1".

### BASSO 3. Se tutte le ripetizioni di un N sono tolte, awk stampa numeri falsi e Python toglie l'N senza avviso

**Dove:**
- `agenti/analisi_alterna.awk` r. 27: `m1 = med(s1); m3 = med(s3)`, e le r. 28-31 che stampano la riga.
- `agenti/analisi_alterna.py` r. 26: `for n in sorted({r['agenti'] for r in buone}, key=int):`.

**Prova.** Ho fatto un CSV uguale a `misure_alterna2.csv`, ma con tutte le corse con 1 agente segnate ERRORE
(`/tmp/rev25/calc/rotta3.csv`):

```
$ awk -F, -f analisi_alterna.awk rotta3.csv misure_agenti.csv
...
N=1: ripetizione 5 tolta (manca rtl-base)
N=1 uvm17: B modo 1 0.00 us, B modo 3 0.00 us, rapporto delle mediane -nan, mediana dei rapporti 0.000; velocità lr10 RT 0/2/10 modo 3: 3.00 / 2.84 / 2.35, modo 1: 3.00 ...
$ python3 -I analisi_alterna.py rotta3.csv misure_agenti.csv
60 corse valide su 120
N=8 uvm17: 10 ripetizioni; ...
```

- **awk.** Le 10 ripetizioni finiscono tutte in `tolta`, quindi `s1` e `s3` restano vuoti. `med("")` fa `split` = 0
  e ritorna `(a[0] + a[1]) / 2` = 0. Poi `m3 / m1` dà `-nan` e `v(TV, 0, 0)` dà 3,00. La riga si stampa lo stesso,
  come se fosse una misura.
- **Python.** L'N senza corse valide sparisce senza la riga ATTENZIONE, che invece c'è quando manca solo una parte
  delle ripetizioni. Resta solo il conto "60 corse valide su 120".
- **Gli altri due casi funzionano.** Con una sola corsa ERRORE (`rotta1.csv`) e con una riga mancante (`rotta2.csv`),
  tutte e due le analisi tolgono la ripetizione giusta, lo scrivono e danno gli stessi valori. Quindi la correzione
  del BASSO 4 del giro 4 funziona per il caso che quel rilievo descriveva.

Il guaio esce solo se un N intero è rotto. Con i dati di oggi (120 valide su 120) non cambia nessun numero, e in awk
gli avvisi "tolta" si vedono subito sopra. Per questo nella scala del progetto è BASSO. Nella scala di gstack,
`gstack-review-precision gate --read-only --diff-base base` lo tiene "CRITICAL (confidence: 9/10, blocking: yes)",
perché dà un'uscita sbagliata con una causa che può capitare.

**Come si sistema:**
- In awk, saltare la stampa e scrivere "N=…: nessuna ripetizione valida" quando `s1` è vuoto.
- In Python, fare il ciclo sugli N di `righe` e non di `buone`, e scrivere lo stesso avviso quando `rip` è vuoto.

## Rilievi del giro 4: esito

| Rilievo del giro 4 | Cosa c'è ora | Prova | Esito |
| --- | --- | --- | --- |
| MEDIO 1 (gstack): ordine fisso nelle corse alternate | `alterna_agenti.sh`: ordine diretto nelle dispari, inverso nelle pari. 120 corse nuove in `misure_alterna2.csv`, con la loro tabella (r. 213-218). "Secondo la versione di UVM" e l'1,59× sono tolti (`grep` trova "1,59" solo dove deve: r. 59 "da 1,69 a 1,91", nessun 1,59×). L'ordine è scritto fra le cose che pesano (r. 207-208) | ordine controllato nel CSV per tutte le 20 ripetizioni (righe in ordine di scrittura); `cmp` con `agw/alt2/misure_agenti.csv` uguale | **corretto**. La frase nuova "un po' prudente" è il MEDIO 1, nuovo |
| BASSO 1 (gstack) e BASSO 1 (esterno): "rapporto delle mediane" era la mediana dei rapporti | la tabella e le r. 75-77 e 224-225 danno tutti e due, con il nome giusto | 0,981 / 0,915 / 0,957 / 0,915 e 0,997 / 0,919 / 0,988 / 0,991 rifatti | corretto |
| BASSO 2 (gstack): numeri della prima CPU senza dirlo | r. 32 "MISURATO sulla prima CPU", r. 37 "prima CPU", r. 65 "sulla prima CPU", r. 161 "un core della prima CPU"; valori della seconda CPU alle r. 34-35 | 43-58%: 17,86/11,29 = 1,582, 20,57/14,41 = 1,427, 63,04/42,89 = 1,470, 68,40/46,26 = 1,479; per agente (63,04 − 17,86)/7 = 6,45 e (68,40 − 20,57)/7 = 6,83 | corretto |
| BASSO 3 (gstack): 0,5 h del giro 3 | r. 251: 0,32 h, 1.163 s, 03:18-03:37 | somma del CSV 1.163,1 s | corretto |
| BASSO 4 (gstack): awk leggeva 0 per una corsa non valida | awk r. 20 e 23, Python r. 27-31: la ripetizione si toglie e si scrive | `rotta1.csv` e `rotta2.csv`: tutte e due tolgono la ripetizione giusta, lo scrivono e danno gli stessi valori | corretto. Resta il caso "tutto un N rotto": BASSO 3, nuovo |
| MEDIO 1 (esterno): velocità della seconda CPU con T_VER fisso, letta come "secondo la CPU" | r. 54-60: "tenendo fisso il tempo di Verilator", "caso prudente", rtl-base 1,46 / 1,15 volte, 2,16-2,22× con T_VER cresciuto; tabella con la nota alle r. 220-221; r. 235-236 "non misurato" | 6,5065 / 4,4640 = 1,458; 0,9348 / 0,8141 = 1,148; con T_VER × 1,458: 2,225 e 2,162 (modo 1), 2,287 e 2,289 (modo 3) | corretto per le velocità. Per la quota (r. 66) no: BASSO 1 |
| BASSO 2 (esterno): anche le corse del revisore del giro 3 sono sulla seconda CPU | r. 201-204 | `/tmp/rev22/alterna.sh` delle 02:57:25 e `alt.csv` delle 03:15:06, dopo il riavvio delle 02:53 | corretto |

## Confermati (con la prova)

### Numeri nuovi rifatti dai CSV

| Frase (r.) | Prova | Esito |
| --- | --- | --- |
| Le due analisi rifanno i file | `python3 -I analisi_alterna.py risultati/misure_alterna2.csv risultati/misure_agenti.csv` e lo stesso con awk e con `misure_alterna.csv`: `diff` vuoto con tutti e quattro i file salvati | vero (il secondo argomento serve, e la relazione non scrive il comando: nota) |
| 120 corse valide, 621.533 cicli, impronta (r. 12-13, 210) | CSV: 120 righe, 120 chiavi diverse, 0 non OK; nei 120 log di `agw/alt2`: 60 volte "agenti 1, cicli 621533, impronta 25f95a66e5a3a271" e 60 volte "agenti 8, ... 00ef9d4098959b85"; ogni log ha "UVM_ERROR :    0" o "G0 base: OK" | vero |
| Ordine bilanciato (r. 209) | nel CSV, scritto nell'ordine delle corse: le 10 ripetizioni dispari hanno l'ordine diretto e le 10 pari quello inverso, per N = 1 e 8 | vero |
| Tabella (r. 215-218): mediane, da-a, rapporto delle mediane, mediana dei rapporti, dispari / pari, velocità | terzo conto mio (`c1.py`): tutti i 64 numeri tornano all'ultima cifra | vero |
| 1,69-1,73×, 1,54-1,57×, 2,27-2,34× (r. 55-56); 1,7-1,9× e 1,5-1,7× (r. 59) | velocità modo 1: 1,726 / 1,689 con RT 0 e 1,568 / 1,541 con RT 10; prima CPU 1,87-1,91 e 1,67-1,70 | vero |
| 2,29× con T_VER cresciuto (r. 220-221) | 2,287 e 2,289 | vero |
| "2-6%" (r. 80, 227) come conto | 1,774 / 1,726 = 1,028; 1,788 / 1,689 = 1,059; con RT 10 1,025 e 1,054 | vero come conto (la lettura "prudente": MEDIO 1) |
| 0,65 h, dalle 04:22 alle 05:01 (r. 252-253) | 2.330,7 s = 0,647 h; prima corsa partita alle 04:22:58, ultima finita alle 05:01:51 | vero |
| "a macchina ferma" (r. 52, 204) | fra le 04:23:30 e le 05:01 gli unici file cambiati fuori da `agw/alt2` sono `analisi_alterna.py`, `.awk` e `/tmp/rotto.csv`, cioè la sessione stessa che prova le analisi (`find -newermt`). Il rapporto del revisore gstack del giro 4 è delle 04:22:09, prima delle corse. I commit A2 delle 04:55 vengono da un'altra sessione arrivata con il merge da GitHub, e nella macchina non c'è la loro cartella di lavoro | non smentito |
| `alterna_agenti.sh` funziona | `bash alterna_agenti.sh /home/claude/agw/lav /tmp/rev25/alt 2 1`: uscita 0, 12 corse OK con l'impronta attesa, ripetizione 1 in ordine diretto e 2 in ordine inverso; l'analisi la legge ("12 corse valide su 12", "dispari / pari") | vero |

### Codice

| File | Cosa ho guardato | Esito |
| --- | --- | --- |
| `alterna_agenti.sh` | ciclo su N fuori e ripetizioni dentro, `PRIMA=$r` e `R=$r` per una ripetizione alla volta, `FNX_TRACCIA` da `LAV/n<N>/uscite.bin`, `$V` lasciato senza virgolette apposta per dividerlo in parole; provato | giusto, tranne il commento (BASSO 2) |
| `analisi_alterna.py` | `valide()` con `ATTESA.get`; `rip` solo con le 6 varianti; dispari/pari da `int(k) % 2`; `base1` dalla mediana di rtl-base della prima CPU, `mb` dalle ripetizioni tenute; `vel(T_VER * f, …)` cambia solo T_VER | giusto, tranne il BASSO 3 |
| `analisi_alterna.awk` | `FNR == 1 { file++; next }` salta le due intestazioni; `r[]` segnato per tutte le righe, `t[]` solo per quelle valide; controllo `in t` sulle 6 varianti; `break` esce solo dal ciclo `i`; `pb[]` e `sb` come in Python | giusto, tranne il BASSO 3 |

## Note (non contate come rilievi)

- **Arrotondamento:** il rapporto delle mediane con 1 agente e UVM 2020 è 0,9147, cioè 0,91 e non 0,92 (r. 76 e 224).
  La tabella scrive 0,915 e il testo lo arrotonda ancora. La differenza è di 0,001.
- **rtl-base con 1 copia:** il fattore tra le due CPU è 1,15 nei dati del giro 4 (r. 57), ma 1,42 nei dati del giro 3
  (`analisi_alterna.txt`). Con 8 copie invece è stabile (1,458 e 1,459). La relazione usa solo quello con 8 copie,
  quindi non cambia niente.
- **Il comando per rifare le analisi:** i file salvati si rifanno solo con `misure_agenti.csv` come secondo argomento.
  La relazione non scrive il comando.
- **"Come il nostro banco"** (r. 60): rtl-base è il chip con il banco semplice, non il banco UVM. Meglio scrivere
  "come rtl-base".
- **Cosa ha verificato** (r. 13-14): l'impronta delle corse alternate si controlla in `analisi_alterna.*`, non in
  `analisi_agenti.*`. Era già una nota del giro 4.
- **Storia del giro 3** (r. 315-316): c'è ancora "rapporto 0,93-1,20 (mediane)". È il racconto di allora, e la
  correzione del giro 4 lo dice.
- **Dispari / pari nei dati del giro 3:** `analisi_alterna.txt` li stampa anche per le corse con l'ordine fisso, dove
  non vogliono dire niente. La relazione non li usa.
- **`ALTRA` che non esiste e corse ripetute** (non provati, non contati):
  - `alterna_agenti.sh` non controlla `ALTRA`. `misura_agenti.sh` è fuori dal diff e gira senza `set -e`: con una
    cartella sbagliata, leggendo il codice, scriverebbe in `/misure_agenti.csv`. Non l'ho provato, per non scrivere
    fuori dalla mia cartella.
  - Se si rilancia `alterna_agenti.sh` nella stessa `ALTRA`, il CSV si allunga e le analisi tengono l'ultima corsa di
    ogni chiave.
  - Con un numero dispari di ripetizioni l'ordine non è più bilanciato. Il commento non lo dice.

## Specialisti e audit dei casi limite (fatti da me, uno dopo l'altro)

| Specialista | Cosa ho guardato | Rilievi |
| --- | --- | --- |
| security | nessun segreto nel diff (`grep` di chiavi e token: niente); nessun nuovo input esterno; `$V` senza virgolette ha solo valori fissi dello script | nessuno |
| data-migration | `misure_alterna2.csv` è nuovo; `misure_alterna.csv` e `misure_agenti.csv` non cambiano (`git diff --stat` sui CSV: solo il nuovo); `analisi_alterna*.txt` riscritti con il nuovo formato e rifatti uguali | nessuno |
| api-contract | secondo argomento facoltativo delle due analisi; uscita con campi nuovi; nessun programma legge `analisi_alterna*.txt` (`grep`) | nessuno |
| design | non c'è interfaccia grafica | n/a |
| performance | le analisi leggono 121 e 241 righe | nessuno |
| state-machines | non ci sono stati | n/a |
| testing | analisi rifatte; terzo conto; tre CSV rotti; prova di `alterna_agenti.sh` | BASSO 3 |
| maintainability (consiglio) | le impronte e le costanti sono copiate in 4 file: si capisce, perché sono conti indipendenti | nessuno |
| simplification (consiglio) | niente da togliere | nessuno |
| cross-cutting | relazione contro CSV, log, tempi dei file e rilievi del giro 4 | MEDIO 1, BASSO 1, BASSO 2 |
| audit dei casi limite (in-host) | corsa ERRORE, riga mancante, un N tutto rotto (BASSO 3); `ALTRA` che non c'è, rilancio nella stessa cartella, numero dispari di ripetizioni (note) | BASSO 3, già contato |

**Pre-Landing Review: 4 issues (1 critical, 3 informational)** nella scala di gstack.
- Il CRITICAL è il BASSO 3: `gstack-review-precision gate --read-only --diff-base base` lo tiene "CRITICAL
  (confidence: 9/10, blocking: yes)". Nella scala del progetto è BASSO, per il motivo scritto nel rilievo.
- Quindi, nella scala del progetto: 0 CRITICO, 0 ALTO, 1 MEDIO, 3 BASSO.

**Gate edits: none detected (0 listed, 0 read; patterns: RH-1,RH-3,RH-4,RH-12,RH-13,RH-14,RH-15,RH-16; unlisted
idioms: none).** Il diff non tocca test, soglie o CI, e il controllo dell'esito in `misura_agenti.sh` non cambia.

## Riepilogo dei giri

| Giro | CRITICO | ALTO | MEDIO | BASSO | Esito |
| --- | --- | --- | --- | --- | --- |
| 1 (gstack) | 0 | 1 | 2 | 2 | NON PULITO |
| 1 (revisore esterno) | 0 | 0 | 2 | 5 | PULITO |
| 2 (gstack) | 0 | 0 | 1 | 2 | PULITO |
| 2 (revisore esterno) | 0 | 1 | 0 | 3 | NON PULITO |
| 3 (gstack) | 0 | 0 | 0 | 5 | PULITO |
| 3 (revisore esterno) | 0 | 0 | 1 | 2 | PULITO |
| 4 (gstack) | 0 | 0 | 1 | 4 | PULITO |
| 4 (revisore esterno) | 0 | 0 | 1 | 2 | PULITO |
| 5 (gstack, questo) | 0 | 0 | 1 | 3 | **PULITO** |

Restano aperti il MEDIO 1 e i BASSI 1-3. Per la regola del progetto vanno corretti, oppure scritti con il motivo, e la
correzione ripassa da un revisore nuovo. Sono correzioni di testo e di codice, senza corse nuove.
