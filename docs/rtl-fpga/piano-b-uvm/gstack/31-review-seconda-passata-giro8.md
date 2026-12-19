# Review gstack, seconda passata, giro 8: correzioni del giro 7 (`git diff 8c52fb6 404ab2a`)

Data: 19/12/2026. Ramo `claude/agenti`, HEAD `404ab2a` (`30-review-seconda-passata-giro7.md` è un rapporto: letto per
sapere cosa andava corretto, non giudicato). Skill: gstack `review`, modalità "full review" con `--all-specialists`
(`/root/.claude/skills/gstack/review/SKILL.md` e sezioni). Revisore: istanza di Claude lanciata con i file e la domanda.
**Skill INCOMPLETE:** in questa istanza non c'è lo strumento Agent, quindi i 10 specialisti e l'edge-case audit li ho
applicati io uno per uno, non come istanze separate. Nessun commit, push o PR; nessun file del repo toccato tranne
questo. API di ricerca codice di GitHub e `calcoli/github_codice.py` non usati.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (comandi; copia di `404ab2a` fatta con `git archive` in `/tmp/rev31.6VZ1/`, uscite in
  `/tmp/rev31out.R5rS/`, file finti in `/tmp/rev31casi.S4gj/`, prove e mutanti in `/tmp/rev31s.9B3d/`):**
  - da `lab/rtl-fpga/mercato`, `python3 -I ricontrollo/confronta_github.py` e `awk -F';' -f
    ricontrollo/confronta_github.awk` (mawk 1.3.4 e nawk) su `dati/github-codice.csv` contro
    `ricontrollo/github-codice-19-12.csv` e su `dati/github-codice-2.csv` contro `ricontrollo/github-codice-2-19-12.csv`:
    uscita 0, le 4 uscite sono **uguali byte per byte** (`cmp`) a quelle salvate; i file della copia sono uguali a quelli
    della cartella di lavoro. Numeri: totale cambiato 5 e 2, repo cambiati 0 e 0, file cambiati 2 e 0, tutto il resto 0;
  - `prova_confronta_github.py` rilanciata: "casi 400, diversi 0", uguale (`cmp`) a `uscita_prova_confronta_github.txt`;
    con seme 2, 3, 4 e 1500 casi ciascuno, con mawk e con nawk: **0 diversi** in tutti e 6 i giri;
  - la prova confronta 14 voci (righe lette ×2, doppie ×2, solo vecchie/nuove, fallite vecchia/nuova/una sola, da 0 a
    >0, da >0 a 0, totale cambiato, repo cambiati, file cambiati), nello stesso ordine nei due lati; se un programma si
    ferma la prova si ferma (non passa in silenzio). Non confronta "chiavi vecchie / nuove / in comune" (l'awk non la
    stampa: B2) e non confronta quali ricerche, solo quante;
  - forza della prova, con 7 mutanti dell'awk: chiave doppia contata due volte → 304/400 diversi; file vecchio vuoto come
    prima → 10/400; senza `continue` dopo "fallita in una sola" → 41/400; file controllati anche se i repo cambiano →
    85/400; vuoto non contato come fallita → 243/400; **totale confrontato con `x != y` → 0/400; chiave = solo azienda →
    0/400** (B3);
  - un generatore più largo scritto da me (`/tmp/rev31s.9B3d/prova3.py`: azienda, org e parola che cambiano, totali
    `0 00 3 03 +3 5 7 -1 vuoto -2`, file in due org, file vecchio vuoto ogni 29 casi): **0 diversi** su 800 casi (mawk) e
    500 (nawk); prende il mutante "chiave = solo azienda" (270/300);
  - casi limite a mano (tabella sotto): fuori dai dati veri i due modi danno numeri diversi in 5 casi (B4); nei 4 CSV veri
    0 `\r`, 0 virgolette, 0 righe vuote, intestazione `azienda;org;parola;risultati;file` in tutti, colonna `risultati`
    sempre `0` o un intero senza zeri davanti (minimo 0);
  - testo: RICONTROLLO §3-ter r. 134-137 vero (elenco delle voci uguale alle due uscite; 400 casi); TEMPO 1e vero contro
    §8 e i rapporti (`01` r. 33, `02` r. 62-63, `03` r. 41, `04` r. 67-68; revisori esterni giri 4 e 7 r. 42 e 69, 4
    revisori esterni che l'hanno rifatta = giri 1-3 e 8); §8 r. 304: vedi B1; ultima sezione di
    `piano-b-uvm/gstack/revisore-esterno.md`: "PULITO 0/0/0/3" del 30, "400 coppie, 0 diversi", §8 e TEMPO 1e veri;
    "confrontava il totale come testo": falso (B5);
  - diff senza chiavi o token (`grep`).
- **NON verificato:** il rapporto del revisore esterno del giro 7 ("PULITO 0/0/0/2"): non è nel repo, quindi non so quali
  fossero i suoi 2 bassi.

### Casi limite provati (vecchio → nuovo; mawk = nawk in tutti i casi)

| # | Caso | `confronta_github.py` | `confronta_github.awk` | Stessi numeri? |
|---|---|---|---|---|
| 1 | totale `05` → `5` | totale cambiato 0 | totale cambiato 0 | sì |
| 2 | **stesso file come vecchio e nuovo** (2 righe) | righe 2/2, doppie 0, solo vecchie 0 | **righe 4/0, doppie vecchie 2, solo vecchie 2** | **no (B4)** |
| 3 | **CRLF solo nel vecchio** | file cambiati 0 | **stessi repo, file cambiati 1** | **no (B4)** |
| 4 | **colonne `file;risultati` scambiate nel nuovo** | tutto 0 | **da >0 a 0: 1** | **no (B4)** |
| 5 | `5` → `-2` | niente | niente | sì, ma **nessuno dei due lo segnala** (nota 2) |
| 6 | **file `10 \| 1e1` → `1e1 \| 10`** | repo cambiati 0 | **repo cambiati 1** | **no (B4)** |
| 7 | **`"o/p:x"` fra virgolette → `o/p:x`** | repo cambiati 0 | **repo cambiati 1** | **no (B4)** |
| 8 | riga vuota nel vecchio | ignorata | contata come riga fallita | no, ma dentro il limite scritto ("almeno 4 campi") |
| 9 | vecchio di 0 byte (B2 del 30) | | | sì (prova, mutante preso) |
| 10 | chiave doppia nel vecchio (B1 del 30) | | | sì (prova, mutante preso) |

## Esito

**PULITO: 0 CRITICO, 0 ALTO, 0 MEDIO, 5 BASSO.** Le correzioni del giro 7 sono giuste sui dati veri e sui casi che il 30
chiedeva: le 4 uscite rifatte sono uguali a quelle salvate, la prova dà 0 diversi su 400 casi e su altri 10.300 (semi e
generatore diversi, mawk e nawk), chiave doppia nel vecchio e file vecchio vuoto ora danno gli stessi numeri. Non sono
complete in quattro punti di testo o di prova, e in un caso il registro dice una cosa falsa. Nessun numero dei documenti
cambia.

## Rilievi (con prova)

### B1 — BASSO — RICONTROLLO.md r. 304: "gli altri giri non la nominano" non è vero per i revisori esterni dei giri 6 e 10

Prova: `grep -n -i uvm docs/rtl-fpga/mercato/ricontrollo/gstack/*.md` e lettura delle sezioni: in `revisore-esterno.md`
la sezione "Giro 6" (r. 57) dice a r. 63-64 "B2 §8 diceva che ogni giro aveva rifatto la prova UVM (corretto)", e la
sezione "Giro 10" (r. 99) dice a r. 104 "B1 §8 non contava la prova UVM rifatta al giro 8. Corretto." I giri 6 e 10 non
sono fra quelli nominati in §8 (rifatta: esterni 1-3 e 8; confrontata: gstack 1-2, esterni 4 e 7), ma i loro revisori
esterni la nominano (non l'hanno rifatta né confrontata: l'hanno nominata per correggere §8). Gli altri (gstack `09`-`12`,
`17`-`20`, esterni dei giri 5 e 9) non la nominano: in `09` "prova UVM del 17/12" è una fonte di Velaura, non la prova.
Nessun numero cambia.
Correzione: "gli altri giri non l'hanno né rifatta né confrontata (i revisori esterni dei giri 6 e 10 l'hanno nominata
solo per correggere §8)".

### B2 — BASSO — `confronta_github.awk` r. 1 e `confronta_github.py` r. 5: "stesse voci" non è ancora vero

Prova: il .py stampa `chiavi vecchie 420, nuove 420, in comune 420; solo vecchie 0, solo nuove 0` (r. 24); l'awk stampa
solo `solo vecchie 0, solo nuove 0; fallite: ...` (`grep -n "chiavi vecchie"` sull'awk: niente). Il B3 del 30 lo aveva
nominato ("né 'chiavi in comune', che il .py stampa: le voci non sono le stesse"); il giro 7 ha aggiunto "fallite nella
vecchia" ma non questa voce, e la prova non la confronta. Sui dati veri le chiavi sono 420/420/420 e 174/174/174
(senza doppie e senza chiavi da una parte sola): nessun numero cambia.
Correzione: far stampare all'awk `chiavi vecchie n[1], nuove n[2], in comune n[1] - solo[1]` e aggiungerle alla prova,
oppure scrivere "stesse voci, tranne il numero delle chiavi".

### B3 — BASSO — `prova_confronta_github.py` r. 20-24: la prova non mette alla prova la chiave né il confronto dei totali

Prova: il generatore scrive sempre `{k};o;v;...` (org e parola fisse) e totali solo `0 3 5 7 -1 vuoto`. Mutanti
dell'awk in `/tmp/rev31s.9B3d/`: con `k = $1` (chiave = solo azienda, `m7.awk`) la prova dà **"casi 400, diversi 0"**,
ma sui dati veri quel mutante dà "totale cambiato 0" invece di 5; con `if (x != y)` al posto di `x + 0 != y + 0`
(`m3.awk`) dà ancora 0 diversi. La prova quindi non prova due delle definizioni che RICONTROLLO r. 137 e la riga del
registro le attribuiscono ("con le stesse definizioni: su 400 coppie ... danno gli stessi numeri"). I programmi veri sono
giusti su questi punti: le 4 uscite vere coincidono (più org per azienda, per esempio Google (TPU) con `google` e
`chipsalliance`), e il mio generatore largo dà 0 diversi su 1.300 casi e prende `m7` in 270 casi su 300.
Correzione: nel generatore, org e parola a caso (per esempio `random.choice('op')`, `random.choice('vw')`) e totali
anche `00`, `03`, `+3`, `-2`; rifare l'uscita salvata.

### B4 — BASSO — `confronta_github.awk` r. 6 e `confronta_github.py` r. 10: i limiti scritti non bastano per "stesse definizioni"

Prova: tabella sopra, casi 2, 3, 4, 6, 7, con mawk e nawk: i due modi danno numeri diversi quando (2) si passa lo stesso
file due volte (`FILENAME == ARGV[1]` vale per tutti e due: righe 4/0 contro 2/2); (3) un file ha `\r\n` (il .py li
toglie, l'awk li tiene nell'ultimo campo: "file cambiati 1" contro 0); (4) le colonne sono in un altro ordine (il .py
legge per nome, l'awk per posizione: "da >0 a 0: 1" contro 0); (6) nomi di file che sembrano numeri (`10` e `1e1`:
l'ordinamento dell'awk li confronta come numeri uguali, l'ordine resta quello d'ingresso: "repo cambiati 1" contro 0);
(7) un campo fra virgolette (il .py le toglie, l'awk no). Nessuno di questi è nei limiti scritti (r. 6 dell'awk: spazi,
almeno 4 campi; r. 10 del .py: 5 campi, totale numerico). Nei 4 CSV veri: 0 `\r`, 0 virgolette, stessa intestazione,
nomi sempre `org/repo:percorso`: nessun numero cambia.
Correzione: aggiungere ai limiti dell'awk "file diversi, fine riga `\n`, niente virgolette, colonne nell'ordine
dell'intestazione `azienda;org;parola;risultati;file`" (i nomi `org/repo:...` non sembrano mai numeri), oppure gestirli.

### B5 — BASSO — `piano-b-uvm/gstack/revisore-esterno.md` r. 289-290: "l'awk ... confrontava il totale come testo" è falso

Prova: l'awk di `8c52fb6` (`git show 8c52fb6:lab/rtl-fpga/mercato/ricontrollo/confronta_github.awk`) su vecchio
`A;o;v;05;o/p:x` e nuovo `A;o;v;5;o/p:x`, con mawk e con nawk: **"totale cambiato 0"**; con `+5` contro `5`: 0. I valori
letti dai campi che sembrano numeri si confrontano come numeri anche con `!=` (lo conferma il mutante `m3`, 0 diversi):
`echo 'x;05' | mawk -F';' '{a[1]=$2} END{print (a[1]!="5"), (a[1]!=5)}'` → `1 0`, cioè testo solo contro una costante
di testo. La nota 4 del 30 ("'05' e '5' sarebbero diversi solo nell'awk") era un'ipotesi non provata, e il registro la
riporta come uno dei bassi corretti. Nessun numero cambia.
Correzione: togliere "confrontava il totale come testo" dal registro (o scrivere "il 30 pensava che confrontasse il
totale come testo: provato, no").

### Note senza voto (nessuna cambia un numero sui dati veri)
1. La prova confronta quante ricerche cadono in ogni voce, non quali: due programmi con gli stessi conteggi ma ricerche
   diverse passerebbero. Sui dati veri le righe di dettaglio dei due modi nominano le stesse 7 + 2 ricerche.
2. Un totale negativo diverso da `-1` (caso 5, `5 → -2`) non è fallito, non è 0 e non è >0: nessuno dei due modi lo
   segnala. Nei CSV veri il minimo è 0.
3. Fuori dal diff, rimasta dal 30 (nota 5): TEMPO 1h "6-12 minuti l'uno" e RICONTROLLO §8 r. 299 "6-11 minuti".

## Registro della skill gstack (cosa è successo, passo per passo)

- Preambolo: `SKILL_START_PROTO: 1`, `SESSION_KIND: interactive`, `SESSION_ID 415-1797697416-5e3f08c7`. Aggiornamento
  di gstack e telemetria **saltati** per istruzione del chiamante.
- Step 0-1: base fissata dal compito, `DIFF_BASE = 8c52fb6`, fine `404ab2a`. `CONTRIBUTOR_MODE: off`
  (`CONTRIBUTOR_SOURCE_UNAVAILABLE`, nessuna PR). `gstack-review-precision select --all-specialists`: `DIFF_LINES: 287`,
  `REVIEW_MODE: multi-agent`, `edgeCaseAuditMode: subagent`. `gstack-gate-diff`: `listed=0 eligible=0 inspected=0
  unread=0`.
- Step 1.5: nessun piano legato al ramo; intenzione dal messaggio di `404ab2a` ("awk del confronto GitHub con le stesse
  voci del .py, prova su 400 casi finti") e da B1-B3 e note del 30. Scope Check: **CLEAN**; B1 e B2 del 30 chiusi, B3
  chiuso in parte (manca "chiavi in comune": B2 qui), note 1-4 affrontate (nota 4 su un'ipotesi falsa: B5), nota 5 no.
- Step 2: checklist letta; `PR type: mixed` (docs + Python + awk + uscite). Pass 1: SQL, race, LLM, enum, approval: non
  applicabili; Shell Injection: `subprocess.run` con lista, senza shell; Gate Integrity: niente da leggere. Pass 2:
  Completeness Gaps (B2, B3), Type Coercion at Boundaries (B5, caso 6), Column/Field Name Safety (B4 caso 4).
- Step 2.5: nessun bot di revisione (nessuna PR). Nessuna ricerca web (non serviva).
- Step 4.5 (Review Army): "Dispatching 10 specialists: security, data-migration, api-contract, design, performance,
  state-machines, testing, maintainability, simplification, cross-cutting." **Non lanciati come istanze separate**
  (manca lo strumento Agent). Applicati da me: testing (7 mutanti, 4 semi, generatore largo: B3), cross-cutting (testo
  contro rapporti e registri: B1, B5, nota 3), api-contract (voci stampate dai due modi: B2), data-migration (4 CSV veri
  controllati per `\r`, virgolette, intestazione, valori: B4 senza effetto), security (nessun segreto; `subprocess`
  senza shell), maintainability, simplification, design, performance, state-machines: niente da segnalare.
- Step 4.7 (QA esplorativa, superficie "functional"): 4 uscite vere con mawk e nawk, prova del repo con 4 semi, 8 casi a
  mano, generatore largo.
- Step 4.8 (edge-case audit, in questa istanza): `CODEX_MODE: not_installed`; voce esterna non disponibile da qui.
  Rubrica: stesso file due volte, CRLF, virgolette, colonne in altro ordine, nomi numerici, totali non canonici e
  negativi, righe vuote, file vuoto, chiavi doppie. Rilievi: B4, B5, note 1-2.
- Step 5: sola lettura per il compito: nessuna correzione applicata.
- Step 5.8: `completed:false` (specialisti non indipendenti); edge-case `in-host`.

Pre-Landing Review: 5 issues (0 critical, 5 informational) — INCOMPLETE (specialisti e edge-case audit non indipendenti)
[INFORMATIONAL] (confidence: 9/10) docs/rtl-fpga/mercato/ricontrollo/RICONTROLLO.md:304 — "gli altri giri non la nominano": i revisori esterni dei giri 6 e 10 la nominano (revisore-esterno.md r. 63-64, 104)
[INFORMATIONAL] (confidence: 10/10) lab/rtl-fpga/mercato/ricontrollo/confronta_github.awk:1 — "stesse voci": manca "chiavi vecchie / nuove / in comune" del .py
[INFORMATIONAL] (confidence: 10/10) lab/rtl-fpga/mercato/ricontrollo/prova_confronta_github.py:22 — org e parola fisse, totali canonici: mutanti "chiave = azienda" e "x != y" passano con 0 diversi
[INFORMATIONAL] (confidence: 9/10) lab/rtl-fpga/mercato/ricontrollo/confronta_github.awk:6 — limiti incompleti: stesso file, CRLF, colonne in altro ordine, virgolette, nomi numerici danno numeri diversi
[INFORMATIONAL] (confidence: 10/10) docs/rtl-fpga/piano-b-uvm/gstack/revisore-esterno.md:289 — "confrontava il totale come testo": l'awk vecchio dà 05 = 5 con mawk e nawk
Gate edits: none detected (0 listed, 0 read; patterns: RH-1,RH-3,RH-4,RH-12,RH-13,RH-14,RH-15,RH-16; unlisted idioms: none)
