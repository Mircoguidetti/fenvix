# Revisione gstack `review` (modalità full, tutti gli specialisti), giro 10, del ricontrollo di mercato

Data: 19/12/2026. Istanza nuova (la stessa che ha fatto `19-plan-ceo-review-giro10.md`). Skill: gstack `review`
1.111.7.0 (`/root/.claude/skills/gstack/review`, non modificata). Letti: `SKILL.md`, `checklist.md`,
`references/blocker-gate.md`, `references/secondary-flows.md`, `references/specialist-dispatch.md`,
`sections/preamble.md` (comune), `sections/plan-completion.md`, `sections/review-army.md`, `sections/edge-case-audit.md`
(la parte Claude; la parte Codex fino ai titoli: Codex non c'è), le parti di `sections/full-workflow.md` sui passi 3-5.8,
e le liste di `specialists/` (maintainability e cross-cutting per intero).

Bersaglio: `git diff e083c4d HEAD -- docs/rtl-fpga/mercato lab/rtl-fpga/mercato` (HEAD 2f1fdf1). Tutto viene dal commit
6300eef: `MERCATO.md` (+9 −7), `RICONTROLLO.md` (+15 −5), `gstack/17-…giro9.md` (+260), `gstack/18-…giro9.md` (+177),
`gstack/revisore-esterno.md` (+9). Il ramo contiene anche merge di altri thread (ISA v2, n4-memoria, Vivado: 4.744
righe in tutto con `git diff e083c4d HEAD`): fuori dal compito, non letti. Nessun programma e nessun dato del mercato
cambiato; per richiesta del chiamante ho rifatto comunque tutti i conti e ho cercato nei due documenti **interi** le
frasi che contraddicono quelle nuove.

Vincoli rispettati: scritti solo questo file e `19-…`. Non lanciati telemetria, `gstack-skill-start`, `gstack-*-log`
(anche `--start`/`--finish`), Codex, `git commit/push/fetch`. Lanciati in sola lettura nel clone locale `/tmp/g10/clone`
fermo a 2f1fdf1: `gstack-review-precision select --all-specialists --markers`, `gstack-gate-diff` (scrive solo il suo
elenco in `/root/.gstack/projects/user-fenvix/gate-diff/`, fuori dal repo), `gstack-banned-terms check`,
`gstack-state-matrix detect`, `gstack-diff-scope`, `gstack-review-read`. Prove in `/tmp/g10/` (copia `git archive HEAD`
in `/tmp/g10/repo`, uscite in `/tmp/g10/out`, conti di controllo `/tmp/g10/conti.py` → `/tmp/g10/out/conti.txt`).

## Scelte della skill (deciso da Claude, da rivedere)

- Base: e083c4d (data dal chiamante); niente `git fetch`. Base coverage: locale.
- Fix-First: solo rapporto, nessuna correzione (il compito lo vieta).
- Codex: `command -v codex` → assente (`CODEX_MODE: not_installed`), e vietato. **Copertura esterna mancante**.
- Specialisti: `gstack-review-precision select --all-specialists` sulle 5 righe di file del mercato (503 righe) →
  "Dispatching 10 specialists: security, data-migration, api-contract, design, performance, state-machines, testing,
  maintainability, simplification, cross-cutting." (`REVIEW_MODE: multi-agent`). Questa istanza non ha lo strumento
  Agent: li ho eseguiti io, uno dopo l'altro; anche l'audit dei casi limite è in linea. Per la skill la revisione è
  quindi `completed:false`.
- Piano (Step 1.5): "Plan completion audit: not run (no plan is bound to this branch and no docs/designs/ file
  matches)". Intento preso dal messaggio del commit 6300eef e dai rilievi del giro 9 (`17-…`, `18-…`,
  `revisore-esterno.md` giro 9).
- QA (Step 4.7): superficie "functional" = i programmi di conto; smoke = i comandi di §9 e di `ricontrollo/` su una
  copia, confrontati con `cmp`. Nessun browser.
- Gravità come ai giri 1-9: CRITICO/ALTO = cambia un gruppo, un numero che regge la conclusione o la conclusione, senza
  che il testo lo dica; MEDIO = numero o affermazione sbagliata nel testo principale, o parti dei documenti in
  contraddizione su un punto che conta; BASSO = tracciabilità, riproducibilità, storia o parole. Nel metro di gstack sono
  tutti INFORMATIONAL: nessun difetto di codice.

PR type: docs-only (sulle cartelle del compito: solo Markdown sotto `docs/`).

Not applicable (PR type: docs-only): SQL & Data Safety, Race Conditions, LLM Output Trust Boundary, Async/Sync Mixing,
Column/Field Name Safety, LLM Prompt Issues, Time Window Safety, Timing-Dependent Tests, Keyboard-Count Test Loops, Type
Coercion, View/Frontend, Approval Classes. Shell Injection: nessuno script cambiato. Enum Completeness: nessun valore
nuovo. Distribution & CI/CD: nessun file di CI. Repo Conventions: nessun file nuovo di strumenti. Completeness Gaps:
rilievi 1 e 3 (correzione fatta in un punto e non negli altri).

## Scope Check

```
Scope Check: CLEAN
Intent: correggere i rilievi del giro 9 (MEDIO "è un minimo"/"almeno 18" rimasti in 3 punti; bassi S di fase 2, data della Entity List, soglia 27 "con le classi di oggi")
Delivered: testo di MERCATO.md e RICONTROLLO.md, rapporti del giro 9, revisore-esterno.md
Plan items (da fonti di ripiego): 4 DONE nel punto chiesto, 0 PARTIAL, 0 NOT DONE; le stesse famiglie di frasi restano vecchie in punti non chiesti (rilievi 1 e 3)
Diff read: full (5 file, tutti i blocchi); i file degli altri thread nel diff del ramo non letti: fuori dal compito
Undeclared behavior changes: none (nessun programma o dato cambiato)
```

Gate edits: none in the task's folders (`gstack-gate-diff`: `GATE_SUMMARY: listed=2 ... tagged={RH-13:2}`, tutte e due
in `lab/rtl-fpga/n4-memoria/banco-diviso/`, altro thread). Banned terms: none (nessun `.gstack/banned-terms.json`).
Segreti: `git diff e083c4d HEAD -- docs/rtl-fpga/mercato lab/rtl-fpga/mercato | grep -nE
"AKIA|ghp_|sk-[A-Za-z0-9]|password|token|BEGIN (RSA|OPENSSH)|secret"`: solo le righe dei rapporti che dicono di averli
cercati.

## Controlli chiesti dal chiamante

### Conti di `MERCATO.md` §9 e di `ricontrollo/` (copia di HEAD, da `lab/rtl-fpga/mercato`)

| Comandi | Esito |
|---|---|
| 11 comandi di conto di §9 (righe 390-400) | uscita 0; `cmp`: `aziende-tutte.csv`, `prove.csv`, `gruppi-per-azienda.csv`, `uscita_gruppi*.txt` ×3, `uscita_velocita*.txt` ×2, `uscita_costo*.txt` ×2, `uscita_piccoli*.txt` ×2: **12 su 12 uguali** |
| `c1_dettagli.py/.awk`, `c1_emulatore.awk \| sort`, `campione.py`, `conta_d1_github.py/.awk`, `costo_terzo.py`, `estrapola.py/.awk`, `intervalli.py`, `terzo_modo.py`, `--senza-sponsor` | **12 su 12 uguali** alle uscite salvate |
| `terzo_modo.py --per-azienda` contro `dati/gruppi-per-azienda.csv` | 280 su 280 nello stesso gruppo |

### Ricerca nei due documenti interi (`grep -n` di "minimo", "almeno", "massimo", "0,80", "2,4", "2,2", "2,203", "27", "49", "13,4", "Loongson", "Entity", "6/3", "3%", "netto")

| Famiglia | Punti trovati | Esito |
|---|---|---|
| "minimo/almeno" | `MERCATO.md` 72, 167, 336, 340, 436; `RICONTROLLO.md` 17, 76, 103-104, 195-196, 208-211, 219-221 | coerenti: "minimo" solo "rispetto al gruppo D" (167, 336); incasso "non un minimo né un massimo" (72, 340, `RICONTROLLO.md` 17); la storia del giro 7 ora dice "allora" (195-197). 76 e 103-104 sono un limite statistico e una condizione necessaria: giusti |
| Incasso 0,80-2,4 M$ | `MERCATO.md` 71, 340, 342; `RICONTROLLO.md` 16, 135, 196, 209 | numeri giusti (`uscita_piccoli.txt`); netto del 3% e conto senza Loongson detti solo in §7 (rilievo 3) |
| S di fase 2 e soglia 2,203 | `MERCATO.md` 52-53, 238-243, 276, 341; `RICONTROLLO.md` 45, 211, 222 | coerenti con w 0,25 (osservazioni 1 e 2) |
| Loongson e Entity List | `MERCATO.md` 21, 70, 160, 345-347; `RICONTROLLO.md` 211-212, 222-223; `revisore-esterno.md` 87, 97 | "dal 2/3/2023 ... pubblicato il 6/3/2023" ovunque; govinfo.gov: "This rule is effective March 2, 2023", "Monday, March 6, 2023" |
| Soglia 27 | `MERCATO.md` 74-75; `RICONTROLLO.md` 103-107, 135, 164, 187, 214, 223 | numeri giusti nel testo; storia del giro 2 con 49 e 65 di prima di R3 (rilievo 1); parole diverse fra 75 e 107 (rilievo 2) |

### Ogni frase nuova o riscritta del commit 6300eef

| Frase | Dove | Controllo | Esito |
|---|---|---|---|
| "18 nominano Verilator" | `MERCATO.md` 43 | tabella §2 riga 118 (15 + 3) | giusto |
| "fuori dalla Cina, con le classi di oggi, ... solo se almeno 27" | 74 | `uscita_estrapola.txt` "2x - y > 52 ... x = 27"; senza sponsor 2x − y > 57, x ≥ 29 (`conti.txt`) | giusto |
| "minimo rispetto al gruppo D ... (le prove deboli ... al punto qui sotto)" | 167-168 | righe 169-171 | giusto |
| "con la parte bassa della S stimata in fase 2, sotto S 2,2 ... il conto è già al netto del 3% ad AWS" | 340-342 | tabella §6 righe 238-239; `uscita_piccoli.txt` 2.203; PREZZI.md righe 49, 258 | giusto (w 0,25) |
| "dal 2/3/2023 (... pubblicato il 6/3/2023)" | 345-346 | govinfo.gov 2023-04558 | giusto |
| §10-bis "l'incasso è un ordine di grandezza e un massimo del numero di aziende non lo abbiamo" | 436 | righe 71-73 | giusto |
| Riga 9 della tabella | `RICONTROLLO.md` 152 | `17-…` 0/0/1/2, `18-…` 0/0/1/2, esterno 0/0/0/4 | giusta |
| Storia del giro 7 "allora ... cambiato di nuovo al giro 8" | 194-198 | righe 208-211 | giusta |
| Storia del giro 8 "parte bassa della S di fase 2", "dal 2/3/2023" | 208-212 | come sopra | giusta |
| Rilievi del giro 9 | 218-224 | confrontati con `17-…`, `18-…`, `revisore-esterno.md` giro 9 | tutti presenti, più uno che non è in nessun rapporto (rilievo 4) |
| "9 giri" | 234 | 9 righe in tabella | giusto |
| `revisore-esterno.md` giro 9 | righe 90-97 | coincide con la tabella | giusto |

## Specialisti (eseguiti in linea, uno per uno)

| Specialista | Esito |
|---|---|
| security | NO FINDINGS: solo indirizzi pubblici e citazioni, nessun segreto |
| data-migration | NO FINDINGS: nessun dato cambiato |
| api-contract | NO FINDINGS: nessuna interfaccia |
| design | NO FINDINGS: nessuna interfaccia grafica |
| performance | NO FINDINGS: nessun programma cambiato |
| state-machines | NO FINDINGS: `gstack-state-matrix detect` → `SCOPE_STATE_MACHINE=false` |
| testing | 1 rilievo: le due frasi sulla soglia 27 non dicono la stessa cosa, provato con un conto (rilievo 2); i conti girano e coincidono |
| maintainability (consiglio) | 2 rilievi: storia dei giri 2-3 con "ora" e numeri di prima di R3 (rilievo 1); "In breve" senza il netto del 3% e senza Loongson (rilievo 3) |
| simplification (consiglio) | NO FINDINGS: nessun codice |
| cross-cutting | 1 rilievo nuovo: la nota del giro 9 elenca un rilievo che nessun rapporto contiene (rilievo 4), trovato confrontando l'elenco con i tre rapporti; fonti esterne rilette: giuste |

SPECIALIST REVIEW: 4 findings (0 critical, 4 informational) from 10 specialists (in linea). PR Quality Score: 9/10.
Simplification: lean already — nothing to cut.

EDGE-CASE AUDIT (inline), "defensive-security and chaos engineer": casi limite delle frasi nuove. (a) Soglia 27 con le
classi senza sponsor: diventa 29, la frase "solo se almeno 27" resta vera (condizione necessaria). (b) S 2,2 contro
2,203: a S 2,20 il prezzo massimo è appena sotto 23 (osservazione 1). (c) w diverso da 0,25: con w 0,1 la S di fase 2 è
sotto il prezzo medio anche a 2,32 (5,07, riga 239): "sotto S 2,2" vale con il w di riferimento (osservazione 2). (d)
Loongson ancora nella lista oggi: nessuna fonte che dica che è stata tolta (ricerca del 19/12); elenco eCFR intero non
letto. (e) "raddoppiando ... 4,8 M$" usa 36 con Loongson (osservazione 4). Nessun difetto di codice. Codex:
`CODEX_MODE: not_installed`; copertura esterna mancante.

## Rilievi

Pre-Landing Review: 4 issues (0 critical, 4 informational). Nel metro del progetto: **0 CRITICO, 0 ALTO, 0 MEDIO, 4
BASSO**. INCOMPLETE nel metro della skill (specialisti in linea, non come sotto-agenti; voce esterna mancante).

### 1. BASSO (INFORMATIONAL, confidenza 9/10) `RICONTROLLO.md:164` — storia del giro 2 "ora 2x − y > 49 e x − y > 65"

- Cosa dice: righe 162-164, "Rilievi del giro 2, corretti in questa versione: ... (ora 2x − y > 49 e x − y > 65)"
  (also: `RICONTROLLO.md:171` "13,5 → 13,4").
- Prova: il testo di oggi, righe 103-104, e `uscita_estrapola.txt` dicono 2x − y > 52 e x − y > 67, e "12,6 delle 99".
  49, 65 e 13,4 sono i numeri di prima di R3 (A+B 16, C1 81: 81 − 32 = 49, 81 − 16 = 65, 99 × 16/118 = 13,42;
  `/tmp/g10/out/conti.txt`). È lo stesso tipo di frase che il giro 9 ha corretto per il giro 7.
- BASSO e non MEDIO: è solo storia; la stessa lista, al giro 6 (riga 187), dice "soglie 27 e 68". Fratelli in
  `revisore-esterno.md:21` e `:34`: registro diviso per giro, "ora" vuol dire "a quel giro"; non da correggere.
- Correzione proposta: "(allora 49 e 65; dopo R3, giro 6, 52 e 67)" e "13,5 → 13,4 (dopo R3: 12,6)".

### 2. BASSO (INFORMATIONAL, 8/10) `RICONTROLLO.md:107` — "27 è possibile, 68 è lontano dai dati di oggi"

- Prova: `MERCATO.md:75` dice di 27 "possibile, ma lontano dal 12,7%". 27/99 = 27,3% è sopra il limite alto (20,1%)
  dell'intervallo al 95% a due code di 15/118 (Clopper-Pearson); con il tasso di oggi P(27 o più su 99) = 8,05 × 10⁻⁵
  (`/tmp/g10/conti.py`). Anche 27 è lontano dai dati di oggi; la riga 107 fa pensare il contrario. La riga 74-75 è stata
  ritoccata al giro 9, la 107 no.
- BASSO: tutte e due dicono "possibile" e nessun numero è sbagliato.
- Correzione proposta: "27 è possibile ma lontano dai dati di oggi (più del doppio del 12,7%); 68 lo è molto di più".

### 3. BASSO (INFORMATIONAL, 9/10) `MERCATO.md:70-71` — incasso dell'"In breve" senza il netto del 3% e con Loongson

- Cosa dice: "Loongson non può comprare su AWS, vedi §7). Se tutte e 18 comprassero 1-3 macchine a 23 $/h per 2.000 ore
  l'anno, l'incasso sarebbe 0,80-2,4 M$" (also: `RICONTROLLO.md:16-17` "se tutte comprassero al prezzo medio, 0,80-2,4
  M$").
- Prova: 18 × 23 × 2.000 = 828.000 $; 803.160 $ (`uscita_piccoli.txt`) è dopo il 3% ad AWS (PREZZI.md riga 49), detto
  dal giro 9 solo in §7 (riga 342). Il punto 4 dice che Loongson non può comprare e poi conta tutte e 18; §7 (riga 347)
  dà 17 aziende e 0,76-2,28 M$.
- BASSO: differenza del 3-6%, dentro "ordine di grandezza", e la frase è un'ipotesi ("se").
- Correzione proposta: "... l'incasso, dopo il 3% ad AWS, sarebbe 0,80-2,4 M$ l'anno (0,76-2,28 senza Loongson, §7)";
  la stessa aggiunta in `RICONTROLLO.md` 16.

### 4. BASSO (INFORMATIONAL, 9/10) `RICONTROLLO.md:224` — "il conto dell'incasso è al netto del 3% ad AWS (ora detto)" fra i rilievi del giro 9

- Prova: `grep -n "3%\|netto\|0,97"` su `17-plan-ceo-review-giro9.md`, `18-review-giro9.md`, `revisore-esterno.md`: il 3% è
  solo nelle tabelle dei conti con esito "giusto" (17 riga 42, 18 riga 82); i rilievi del giro 9 sono 17: 1-3, 18: 1-3,
  esterno: B1-B4, e nessuno è questo. L'elenco "Rilievi del giro 9" contiene quindi una correzione che nessuno ha
  chiesto.
- Correzione proposta: "Aggiunto anche, senza rilievo: il conto dell'incasso è al netto del 3% ad AWS".

### Osservazioni (non sono rilievi)

1. `MERCATO.md:243` "serve S ≥ 2,2 (2,203)": a S 2,20 il prezzo è appena sotto 23; arrotondamento dichiarato.
2. "sotto S 2,2" (`MERCATO.md:341`, `RICONTROLLO.md:222`) vale con w 0,25, il riferimento del documento (riga 230).
3. `RICONTROLLO.md:221` dice che "minimo" resta solo in §3; resta anche in §7 riga 336, che già diceva "rispetto al
   gruppo D". Incompleto, non sbagliato.
4. "raddoppiando ... circa 4,8 M$" (`MERCATO.md:342`) usa 2 × 18 con Loongson (con 17: 4,55); già giudicato coerente al
   giro 9.
5. Il tipo di errore dei rilievi 1 e 3 è tornato in cinque giri di fila (6-10). Un controllo automatico (cercare nei due
   documenti i numeri e le formule cambiati nei giri) lo coglierebbe; è un lavoro nuovo, non chiesto.

## Esito

**PULITO** sul metro richiesto (0 CRITICO, 0 ALTO). Conteggio **C 0 / A 0 / M 0 / B 4**.

Dati e programmi giusti (24 uscite su 24 uguali byte per byte, 280 aziende nello stesso gruppo in tre modi). Le quattro
correzioni del giro 9 sono fatte e giuste; le fonti esterne (Federal Register 2023-04558, contratto AWS §11.6) dicono
quello che il testo dice. Restano quattro bassi: storia dei giri 2-3 con i numeri di prima di R3 (rilievo 1), parole
diverse sulla soglia 27 (rilievo 2), "In breve" senza netto del 3% e senza il conto a 17 (rilievo 3), un rilievo del
giro 9 senza fonte (rilievo 4).

Step 5.8: `gstack-review-log` non lanciato (vincolo del chiamante): not persisted. Record che sarebbe stato scritto:
status `issues_found`, issues_found 4, critical 0, informational 4, quality_score 9, completed false (specialisti in
linea, voce esterna mancante), converged true (nessuna modifica), cycles 0, commit 2f1fdf1. Learnings: non registrati
(vincolo).
