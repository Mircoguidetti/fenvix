# Banco UVM con N agenti: revisione gstack `review`, giro 8 (22/12/2026)

**Bersaglio:** la correzione del giro 7, `git diff aac19990 aed4d5ff -- lab/rtl-fpga/g0-u0/agenti`. Sono 3 file, +15
−6: `RISULTATI.md`, `analisi_alterna.awk` e `risultati/analisi_alterna2_awk.txt`. L'ho letta insieme ai file interi
`analisi_alterna.awk` e `analisi_alterna.py`, ai file in `risultati/` e a `RISULTATI.md`. Ho letto anche i rilievi del
giro 7: `29-review-agenti-giro7.md` e `30-revisore-esterno-agenti-giro7.md`.

**Domande:**
1. La correzione risolve i rilievi del giro 7?
2. Il generatore nuovo in awk è corretto (numeri esatti, valori nell'intervallo giusto, ricampionamento senza errori
   di indice)?
3. I file salvati si rifanno, e i numeri citati nella relazione tornano con i file?
4. Ci sono errori nuovi?

## Esito: PULITO

**0 CRITICO, 0 ALTO, 0 MEDIO, 1 BASSO** (scala del progetto).

- **BASSO 1** (`analisi_alterna.awk` r. 25, 26 e 32): i numeri del bootstrap dipendono anche dall'ordine in cui
  `for (k in r)` visita le ripetizioni. Quell'ordine lo decide l'interprete awk: POSIX non lo fissa. Con mawk, l'awk di
  questa macchina, il file si rifà sempre uguale. Con un altro awk però la cifra può cambiare. Prova: con l'ordine
  1, 2, …, 10 lo stesso Park-Miller con seme 1 dà −3,8% al posto di −4,2%.

**Risposte in breve:**
1. Sì. Il MEDIO (gstack) e il BASSO (esterno) del giro 7 sono risolti.
2. Sì. Il generatore è il Park-Miller "minimal standard". Il valore numero 10.000 è 1043618065, uguale al valore di
   controllo pubblicato, e mawk fa i conti esatti. Il valore da caso() sta fra 0 e 1 (1 escluso) e l'indice resta
   fra 1 e nq.
3. Sì. Cinque corse danno lo stesso md5 del file salvato (`6f8c3db1…`). Anche il file del giro 3 si rifà uguale
   (`30d40b11…`). Un conto mio in Python dà gli stessi otto intervalli dei due file. I numeri citati nella relazione
   sono quelli del file.
4. Solo il BASSO 1, che riguarda l'uso con un altro awk.

## Come ho seguito la skill

Ho seguito a mano `/root/.claude/skills/gstack/review/SKILL.md` in modalità full con `--all-specialists`. Ho letto
questi file:
- `sections/preamble.md`, `sections/plan-completion.md`, `sections/full-workflow.md`, `sections/review-army.md`,
  `sections/edge-case-audit.md` e `sections/shared-code-reuse.md`;
- le liste degli specialisti `testing.md`, `reliability.md`, `cross-cutting.md`, `maintainability.md` e
  `simplification.md`, e la checklist attiva stampata da `gstack-review-precision select`;
- `../qa/sections/exploratory.md`, `scope.md` e `system-functional.md`, e
  `../qa/templates/functional-report-template.md`. La superficie è "funzionale": script di analisi a riga di comando.

La revisione è in sola lettura: niente Fix-First, nessuna modifica ai file rivisti.

**Binari di gstack lanciati.** Li ho lanciati in un clone, `/tmp/rev31/repo`. Il ramo `base` è su `aac19990`. Il ramo
`bersaglio` è `base` più `lab/rtl-fpga/g0-u0/agenti` preso da `aed4d5ff`. `git diff base --stat` dà 3 file, +15 −6,
come il bersaglio. `git diff aed4d5ff -- agenti` è vuoto.
- `gstack-skill-start`:
  - stampa `SKILL_START_PROTO: 1`, `SESSION_KIND: interactive` e `TELEMETRY: off`;
  - ha chiesto della telemetria. Non ho risposto: da sotto-agente non posso fare domande a Mirco, e rispondere
    manderebbe dati fuori. La telemetria resta spenta.
- `gstack-contributor-mode detect`: off (`CONTRIBUTOR_SOURCE_UNAVAILABLE`).
- `gstack-review-log --start review` e `--start edge-case-audit`, poi `--finish` per tutti e due. L'edge-case ha
  `source: in-host`.
- `gstack-review-precision select --all-specialists --markers`:
  - `DIFF_LINES: 21`, `PR_TYPE: application`, `SCOPE_STATE_MACHINE=false`;
  - riga degli specialisti: "Dispatching 10 specialists: security, data-migration, api-contract, design, performance,
    state-machines, testing, maintainability, simplification, cross-cutting.";
  - checklist attiva di 7 voci.
- `gstack-gate-diff`: `listed=0 eligible=0 inspected=0 unread=0 tagged={} unmatched=3`.
- `gstack-banned-terms check`: `none`.
- `gstack-approval-classes check`: non ha controllato niente (`APPROVAL_SOURCE_UNAVAILABLE`, nel clone non c'è
  `origin/base`). Il diff non tocca file `.gstack/`.
- Ricerca sul web: `aside` non c'è (`NEEDS_ASIDE`). Ho usato WebSearch e WebFetch per una sola fonte, l'ordine di
  `for in` in POSIX. La ricerca è generica, senza nomi del progetto.
- `gstack-codex-probe preflight`: `CODEX_MODE: offline` e poi `not_installed`. Per la regola del progetto la voce
  esterna è un'altra istanza di Claude, e la lancia chi mi ha lanciato.
- Altri:
  - `gstack-learnings-search`: nessuna voce;
  - `gstack-specialist-stats`: nessuno specialista escluso;
  - `gstack-review-read`: nessun rilievo saltato prima, quindi nessuna soppressione.
- `gstack-review-precision gate`: non serve, perché nella scala di gstack non ci sono CRITICAL. Il BASSO 1 è
  INFORMATIONAL: sulla macchina e con il comando scritto l'uscita è giusta.
- `gstack-qa-evidence`:
  - 4 prove in `/tmp/rev31/qa/.qa-evidence/001-004`, con i checkpoint 002-004;
  - `materialize` dà `verdict: pass`.
- `gstack-skill-end`: `outcome=success`.

**Cose fatte a mano:**
- **Sotto-agenti:** in questa sessione non ho lo strumento Agent. I 10 specialisti e l'audit dei casi limite li ho fatti
  io, uno dopo l'altro (tabella in fondo).
- **Dove ho lavorato:**
  - solo in `/tmp/rev31`;
  - nessuna corsa di misura;
  - `/home/claude/agw` non l'ho toccato;
  - nel repo ho scritto solo questo file, senza commit né push.

## Rilievi

### BASSO 1. Il bootstrap di awk dipende dall'ordine di `for (k in r)`, che POSIX non fissa

**Dove:**
- `agenti/analisi_alterna.awk`:
  - r. 32: `for (k in r) { split(k, p, ","); if (p[1] != a || (k in tolta)) continue`. Questo ciclo costruisce `s1` e
    `s3`, e da lì `X1` e `X3` (r. 39);
  - r. 42: `j = int(caso() * nq) + 1` prende la posizione j-esima di quella lista;
  - r. 25: `for (a in n)` decide l'ordine delle righe nel file. Lo stesso vale per `analisi_alterna2_awk.txt`, che ha
    N=8 prima di N=1;
  - r. 5-7: il commento dice "seme 1" e "Uso: awk ...", senza dire che il file si rifà uguale solo con mawk.
- `agenti/RISULTATI.md` r. 235-236 ("Park-Miller con seme fisso: da −4,2% a +9,5%") e r. 377-378 ("tre corse danno lo
  stesso file").

**Prova:**
- **L'ordine di mawk.** Ho fatto una copia della r. 36 in `/tmp/rev31/calc/ord.awk` che stampa l'ordine. Con il CSV
  del giro 4 l'ordine è "1 6 5 10 9 4 3 8 7 2" con 8 agenti e "2 9 6 3 7 4 1 8 10 5" con 1 agente (in
  `ord_misure_alterna2.txt`).
- **Il conto in Python.** `/tmp/rev31/calc/boot.py` (prova 003) usa lo stesso Park-Miller, la stessa formula
  dell'indice e i quantili 500 e 19.500 di awk, su un CSV letto con `csv.DictReader`.
  - Con l'ordine di mawk dà esattamente i numeri del file: N=8 UVM 2017 da −4,208% a +9,452%, cioè −4,2 / +9,5.
  - Con l'ordine 1..10 dà da −3,8% a +9,4%. Con UVM 2020 dà −3,7% al posto di −3,6%, con 1 agente e UVM 2017 +4,7%
    al posto di +4,6%, con 1 agente e UVM 2020 −2,9% al posto di −3,0%.
  - Il seme è fisso, ma il numero dipende anche dall'ordine.
- **Fonte: POSIX non fissa l'ordine.** Il manuale POSIX di awk dice che `for (variable in array)` "shall iterate,
  assigning each index of array to variable in an unspecified order"
  ([awk(1p)](https://man7.org/linux/man-pages/man1/awk.1p.html)).
- **Fonte: gli interpreti danno ordini diversi.** Il manuale di gawk mostra un esempio in cui gawk e mawk visitano un
  array in un ordine e BWK awk in un altro
  ([Scanning an Array](https://www.gnu.org/s/gawk/manual/html_node/Scanning-an-Array.html)).
- **Limite della prova.** Sulla macchina c'è solo mawk (`/usr/bin/awk`, `nawk` → mawk). Non ho potuto lanciare
  gawk e mostrare il file diverso. La prova è la dipendenza dall'ordine, con i numeri qui sopra, più la fonte.

**Perché BASSO:**
- con il comando scritto e l'awk della macchina il file si rifà uguale: è quello che chiedeva il giro 7;
- l'unico effetto è l'ultima cifra dell'intervallo awk (al massimo 0,4 punti);
- la frase "da circa −4% a +13%" resta vera.

**Come si sistema:** in `analisi_alterna.awk` costruire `s1`, `s3`, `sq`, `sd`, `sp` e `sb` con le ripetizioni in
ordine numerico, non con `for (k in r)`. Per esempio:
- in `file == 1` salvare il massimo di `$3` in `MAXR[$1]`;
- alla r. 32 scorrere `for (rr = 1; rr <= MAXR[a]; rr++) { k = a "," rr; if (!(k in r) || (k in tolta)) continue; ... }`;
- per le righe, fare lo stesso con N in un ordine fisso (per esempio 8 e poi 1, come oggi).

Poi rifare `analisi_alterna*_awk.txt` e copiare alla r. 236 i numeri nuovi: con l'ordine 1..10 sono −3,8 / +9,4 e
−3,7 / +12,8. L'alternativa è scrivere nel commento della r. 5 e alla r. 236 che il file si rifà uguale con mawk.

## Rilievi del giro 7: esito

| Rilievo del giro 7 | Cosa c'è ora | Prova | Esito |
| --- | --- | --- | --- |
| MEDIO 1 (gstack, `29-*`): il bootstrap di awk cambia a ogni corsa, `srand(1)` non fissa niente in mawk 1.3.4; il file salvato non si rifà; la relazione dice +9,5 e il file +9,4 | r. 14 `function caso() { SEME = (16807 * SEME) % 2147483647; return (SEME - 1) / 2147483646 }`; r. 41 `SEME = 1`; r. 42 `caso()` al posto di `rand()`; r. 5-6 commento corretto; file rifatto; r. 236 con −4,2 / +9,5 | 5 corse su `misure_alterna2.csv`: md5 sempre `6f8c3db15b67`, uguale al file salvato (`cmp` senza differenze, prova 001); 3 corse su `misure_alterna.csv`: `30d40b11564c`, uguale al file del giro 3 (prova 002); `grep` del file: "al 95% da -4.2% a +9.5%" e "da -3.6% a +12.8%", come alla r. 236 | **corretto** |
| BASSO 1 (esterno, `30-*`): lo stesso rilievo, con anche la r. 216 ("che danno gli stessi valori") e le r. 368-369 ("i file … sono rifatti") | come sopra | come sopra; alla r. 216 la frase introduce la tabella, e B, rapporti, "sotto 1", guadagni e velocità sono uguali nei due file (li ho confrontati riga per riga); gli intervalli diversi sono scritti a parte alle r. 234-236 | **corretto** (nota sulla r. 216 sotto) |
| Prima suggerita dal giro 7: "tre corse danno lo stesso md5 (`6f8c3db1…`)" e "da −4,2% a +9,5% e da −3,6% a +12,8%" | l'indice usa `(SEME − 1) / 2147483646` al posto di `SEME / 2147483647` | stesso md5 di quello previsto dal giro 7 | uguale |

## Il generatore nuovo (domanda 2)

| Cosa | Prova | Esito |
| --- | --- | --- |
| È il Park-Miller "minimal standard" | in mawk, da seme 1, il valore numero 10.000 è `1043618065`, come in Python e come il valore di controllo dell'articolo di Park e Miller (1988); il primo valore è 16807 | giusto |
| Conti esatti in mawk | il prodotto più grande è 16807 × (2^31 − 2) ≈ 3,6·10^13 < 2^53; da SEME = 2147483646 mawk dà 2147466840, come Python | esatto |
| Il valore sta fra 0 e 1 | SEME va da 1 a 2^31 − 2 (il modulo è primo e il seme non è 0, quindi lo 0 non esce mai). Allora (SEME − 1) / (2^31 − 2) va da 0 a 0,99999999953. In 4 milioni di estrazioni: minimo 0,0000004, massimo 0,99999995 | giusto, 1 non esce mai |
| L'indice sta fra 1 e nq | int(0,99999999953 × 10) = 9, quindi j ≤ 10; in 4 milioni di estrazioni con nq = 10, j > 10 succede 0 volte. Il controllo `if (j > nq) j = nq` non scatta mai: è una sicurezza in più, non un errore | giusto |
| Seme rimesso per ogni riga | `SEME = 1` alla r. 41, dentro il ciclo su N e su UVM: ogni riga usa la stessa serie, come Python con `random.Random(1)` | giusto, e uguale per ogni riga |
| Quantili | `ordina(G, 1, 20000)`, poi `G[500]` e `G[19500]`; il conto mio con `sorted()` e gli indici 499 e 19.499 (da 0) dà gli stessi numeri | giusto |
| Casi limite (prova 004) | una ripetizione: intervallo degenere (+18,6 / +18,6); una corsa ERRORE: ripetizione tolta, 9 ripetizioni; uscita 0; due corse uguali | giusto |

## Numeri della relazione contro i file

| Dove | Numero | File o conto | Esito |
| --- | --- | --- | --- |
| r. 236 | awk: da −4,2% a +9,5% e da −3,6% a +12,8% | `analisi_alterna2_awk.txt` righe 1-2; conto Python −4,208 / +9,452 e −3,554 / +12,834 | vero |
| r. 234-235 | Python: −3,8 / +9,4, −3,8 / +12,8, −3,8 / +4,6, −3,0 / +5,3 | `analisi_alterna2.txt` rifatto uguale (`diff` vuoto) | vero |
| r. 84 | "da circa −4% a +13%" | Python e awk insieme: da −4,2 a +12,8 | vero |
| r. 297 | riga 7 della tabella dei giri | `29-*`: 0 / 0 / 1 / 0 PULITO; `30-*`: 0 / 0 / 0 / 1 PULITO | vero |
| r. 376-379 | correzioni del giro 7: MEDIO gstack e BASSO esterno, "tre corse danno lo stesso file", −4,2 al posto di −4,1 | stessi voti dei rapporti 29 e 30; 5 corse uguali; word-diff del file: `-4.1%`→`-4.2%`, `+9.4%`→`+9.5%`, `+5.3%`→`+5.0%` | vero |
| altri memo | un "−4,1%" di awk citato fuori dalla relazione | `grep -rn` nei `.md` (tolti i rapporti gstack): nessuno | niente da aggiornare |

Nella riga N=1 UVM 2020 del file awk il limite alto passa da +5,3% a +5,0%. Le correzioni non lo dicono, ma la
relazione cita per 1 agente solo i numeri di Python (+5,3%), che sono giusti. Non è un errore.

## Note (non contate come rilievi)

- **r. 216, "che danno gli stessi valori".** È vero per i valori della tabella che segue (B, rapporti, velocità). Non è
  vero per gli intervalli (Python −3,8 / +9,4, awk −4,2 / +9,5), che però sono scritti, diversi, alle r. 234-236. Il
  commento di awk alla r. 6 dice "vicini … non uguali". Si potrebbe scrivere "gli stessi valori nella tabella".
- **Precisione di awk:** `s1 = s1 " " b1` passa i valori in stringa con `CONVFMT` (6 cifre). Il mio conto in Python
  con tutte le cifre dà comunque gli stessi intervalli alla prima cifra dopo la virgola. È così da prima di questo
  diff.
- **Fuori dal bersaglio:** `lab/exp5-densita/densita.awk` r. 6 usa ancora `srand(7)` con `rand()`. Era già nel
  rapporto del giro 7 ed è un altro lavoro.

## Specialisti e audit dei casi limite (fatti da me, uno dopo l'altro)

| Specialista | Cosa ho guardato | Rilievi |
| --- | --- | --- |
| security | `git diff base`, `grep -iE "api[_-]?key\|token\|secret\|password\|PRIVATE\|BEGIN .*KEY"`: niente; nessun input nuovo, nessun comando di shell | nessuno |
| data-migration | i CSV non cambiano (`git diff base -- risultati/*.csv` vuoto); nel file awk cambiano solo tre numeri | nessuno |
| api-contract | stessi argomenti, stessa forma della riga d'uscita, uscita 0 | nessuno |
| design | non c'è interfaccia grafica | n/a |
| performance | una corsa awk 0,9-1,8 s (prove 001-002) | nessuno |
| state-machines | `SCOPE_STATE_MACHINE=false`; l'unico stato è `SEME`, rimesso a 1 per ogni riga | nessuno |
| testing | 5 + 3 corse con `cmp`; conto indipendente; 4 CSV rotti | nessuno in più |
| maintainability (consiglio) | il commento della r. 5-6 è aggiornato; il controllo `j > nq` non scatta mai, ma per la regola dello specialista un controllo di bordo non si toglie | nessuno |
| simplification (consiglio) | `caso()` è una riga e serve, perché `srand` di mawk non fissa | nessuno |
| cross-cutting (con `reliability.md`, "deterministic ordering and reproducibility across platforms") | ordine di `for in` fra interpreti | BASSO 1 |
| audit dei casi limite (in-host) | nq = 1, una ripetizione tolta, un N tutto rotto, SEME vicino al modulo, quantili con valori tutti uguali | nessuno in più |

**Pre-Landing Review: 1 issues (0 critical, 1 informational)** nella scala di gstack. Nella scala del progetto è 1
BASSO.

**Gate edits: none detected (0 listed, 0 read; patterns: RH-1,RH-3,RH-4,RH-12,RH-13,RH-14,RH-15,RH-16; unlisted
idioms: none).** Il diff non tocca test, soglie o CI.

**EDGE-CASE AUDIT (inline): NO FINDINGS** in più del BASSO 1.

## Exploratory QA and Verification Results

| Campo | Valore |
| --- | --- |
| Data / ramo / revisione | 22/12/2026, clone `/tmp/rev31/repo`, ramo `bersaglio` (uguale ad `aed4d5ff` per `agenti/`) |
| Chi / permessi / profondità | `/review` in sola lettura; scrive solo in `/tmp/rev31`; smoke più le prove richieste |
| Superficie | funzionale (script di analisi a riga di comando) |
| Strumenti | mawk 1.3.4 20240123, Python 3 (`-I`), bun 1.4.4 per `gstack-qa-evidence` |
| Prove | 4, circa 6,6 s in tutto; finite, nessun blocco |

| Contratto | Prova | Atteso → visto | Esito |
| --- | --- | --- | --- |
| il file del giro 4 si rifà | 001: awk su `misure_alterna2.csv`, `cmp` con il file salvato | uguale → `UGUALE_alterna2_awk` | pass |
| il file del giro 3 si rifà | 002: lo stesso su `misure_alterna.csv` | uguale → `UGUALE_alterna_awk` | pass |
| i numeri vengono dal generatore scritto | 003: `python3 -I boot.py` | stessi limiti → stessi 8 intervalli; con l'ordine 1..n cambiano (BASSO 1) | pass |
| nessun errore di indice | 004: CSV con 1 ripetizione e con una corsa ERRORE | uscita 0 → uscita 0, intervalli definiti | pass |

Checkpoint: [checkpoint 002](/tmp/rev31/qa/exploration-002.json),
[checkpoint 003](/tmp/rev31/qa/exploration-003.json), [checkpoint 004](/tmp/rev31/qa/exploration-004.json).
`materialize` dà `verdict: pass`.

**Limiti:** gawk e BWK awk non sono installati, quindi l'ordine di `for in` di altri interpreti non l'ho visto
direttamente (BASSO 1, con la fonte). Ho lasciato in `/tmp/rev31` il clone e i file delle prove.

## Riepilogo dei giri

| Giro | gstack `review` | Revisore esterno |
| --- | --- | --- |
| 1 | NON PULITO: 0 CRITICO, 1 ALTO, 2 MEDIO, 2 BASSO (`17-*`) | PULITO: 0 CRITICO, 0 ALTO, 2 MEDIO, 5 BASSO (`18-*`) |
| 2 | PULITO: 0 CRITICO, 0 ALTO, 1 MEDIO, 2 BASSO (`19-*`) | NON PULITO: 0 CRITICO, 1 ALTO, 0 MEDIO, 3 BASSO (`20-*`) |
| 3 | PULITO: 0 CRITICO, 0 ALTO, 0 MEDIO, 5 BASSO (`21-*`) | PULITO: 0 CRITICO, 0 ALTO, 1 MEDIO, 2 BASSO (`22-*`) |
| 4 | PULITO: 0 CRITICO, 0 ALTO, 1 MEDIO, 4 BASSO (`23-*`) | PULITO: 0 CRITICO, 0 ALTO, 1 MEDIO, 2 BASSO (`24-*`) |
| 5 | PULITO: 0 CRITICO, 0 ALTO, 1 MEDIO, 3 BASSO (`25-*`) | PULITO: 0 CRITICO, 0 ALTO, 1 MEDIO, 2 BASSO (`26-*`) |
| 6 | PULITO: 0 CRITICO, 0 ALTO, 0 MEDIO, 2 BASSO (`27-*`) | PULITO: 0 CRITICO, 0 ALTO, 1 MEDIO, 1 BASSO (`28-*`) |
| 7 | PULITO: 0 CRITICO, 0 ALTO, 1 MEDIO, 0 BASSO (`29-*`) | PULITO: 0 CRITICO, 0 ALTO, 0 MEDIO, 1 BASSO (`30-*`) |
| 8 (questo, gstack, commit `aed4d5ff`) | **PULITO: 0 CRITICO, 0 ALTO, 0 MEDIO, 1 BASSO** (`31-*`) | (lo lancia chi mi ha lanciato) |

Resta il BASSO 1. Per la regola del progetto va corretto, oppure scritto con il motivo, e la correzione ripassa da un
revisore nuovo.
