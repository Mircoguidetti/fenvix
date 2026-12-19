# Revisione gstack `review` (modalità full, tutti gli specialisti), giro 9, del ricontrollo di mercato

Data: 19/12/2026. Istanza nuova (la stessa che ha fatto `17-plan-ceo-review-giro9.md`). Skill: gstack `review`
1.111.7.0 (`/root/.claude/skills/gstack/review`, non modificata). Letti: `SKILL.md`, `checklist.md`,
`references/blocker-gate.md`, `references/secondary-flows.md`, `references/specialist-dispatch.md`,
`sections/preamble.md` (comune), `sections/plan-completion.md`, `sections/full-workflow.md`, `sections/review-army.md`,
`sections/edge-case-audit.md` (la parte Codex fino ai titoli: Codex non c'è), `sections/shared-code-reuse.md`, i file
di `specialists/`, e di QA `sections/exploratory.md` e `sections/scope.md` (Step 4).

Bersaglio: commit e083c4d contro la base 65913c7. `git diff 65913c7 e083c4d` ha 17 file perché il commit ha come padre
il merge 50df4e1, che porta il lavoro "prova licenza Vivado" (12 file in `lab/rtl-fpga/vivado-licenza/` e
`docs/rtl-fpga/vivado-licenza/PIANO.md`, rivisto nei suoi giri). Il commit e083c4d da solo (`git show --stat`) ha 5
file, +522 −12: `MERCATO.md` (+15 −12), `RICONTROLLO.md` (+13 −3), `gstack/15-…giro8.md`, `gstack/16-…giro8.md`,
`gstack/revisore-esterno.md` (+10). Ho rivisto questi 5; i file Vivado sono fuori dal compito (scritto nello Scope
Check). Nessun programma e nessun dato del mercato cambiato (`git diff 65913c7 e083c4d --stat -- lab/rtl-fpga/mercato`:
vuoto); per richiesta del chiamante ho rifatto comunque tutti i conti.

Vincoli rispettati: cambiato solo questo file (e `17-…`). Non lanciati telemetria, `gstack-skill-start`,
`gstack-*-log` (anche `--start`/`--finish`), Codex, `git commit/push/fetch`. Lanciati in sola lettura nel clone locale
`/tmp/g9/clone` fermo a e083c4d: `gstack-review-precision select --all-specialists --markers`, `gstack-gate-diff`
(scrive solo il suo elenco in `/root/.gstack/projects/user-fenvix/gate-diff/`, fuori dal repo), `gstack-banned-terms`,
`gstack-state-matrix detect`, `gstack-diff-scope`. Prove in `/tmp/g9/` (copia `git archive e083c4d` in `/tmp/g9/repo`,
uscite in `/tmp/g9/out`).

## Scelte della skill (deciso da Claude, da rivedere)

- Base: 65913c7 (data dal chiamante); niente `git fetch`. Base coverage: locale.
- Fix-First: solo rapporto, nessuna correzione (il compito lo vieta).
- Codex: `command -v codex` → assente (`CODEX_MODE: not_installed`), e vietato. **Copertura esterna mancante**.
- Specialisti: `gstack-review-precision select --all-specialists` → "Dispatching 10 specialists: security,
  data-migration, api-contract, design, performance, state-machines, testing, maintainability, simplification,
  cross-cutting." (`REVIEW_MODE: multi-agent`, DIFF_LINES 1028 contando i file Vivado del merge). Questa istanza non ha
  lo strumento per lanciare sotto-agenti: li ho eseguiti io, uno dopo l'altro, sul diff del commit; anche l'audit dei
  casi limite è in linea. Per la skill la revisione è quindi `completed:false`.
- Piano (Step 1.5): "Plan completion audit: not run (no plan is bound to this branch and no docs/designs/ file
  matches)". Intento preso dal messaggio del commit e083c4d e dai rilievi del giro 8 (`15-…`, `16-…`,
  `revisore-esterno.md` giro 8).
- QA (Step 4.7): superficie "functional" = i programmi di conto; smoke = i comandi di §9 e di `ricontrollo/` su una
  copia, confrontati con `cmp` (non con `gstack-qa-evidence`, che scrive registri). Nessun browser.
- Gravità come ai giri 1-8: CRITICO/ALTO = cambia un gruppo, un numero che regge la conclusione o la conclusione, senza
  che il testo lo dica; MEDIO = numero o affermazione sbagliata, o parti dei documenti in contraddizione; BASSO =
  tracciabilità, riproducibilità o parole. Nel metro di gstack sono tutti INFORMATIONAL: nessun difetto di codice.

PR type: docs-only (per il commit e083c4d: solo Markdown sotto `docs/`; con il merge sarebbe "mixed").

Not applicable (docs-only): SQL & Data Safety, Race Conditions, LLM Output Trust Boundary, Shell Injection, Async/Sync
Mixing, Column/Field Name Safety, LLM Prompt Issues, Time Window Safety, Timing-Dependent Tests, Keyboard-Count Test
Loops, Type Coercion, View/Frontend, Distribution & CI/CD, Approval Classes. Enum Completeness: nessun valore nuovo.
Repo Conventions: nessun file nuovo di strumenti.

## Scope Check

```
Scope Check: CLEAN
Intent: correggere i rilievi del giro 8 (MEDIO "almeno 18 / almeno 0,80-2,4 M$"; bassi Loongson, soglia del gruppo D, rimandi §2/§4, "GEM più recente" in §4, "6 giri")
Delivered: testo di MERCATO.md e RICONTROLLO.md, rapporti del giro 8, revisore-esterno.md
Plan items (da fonti di ripiego): 6 DONE nel punto corretto, 0 PARTIAL, 0 NOT DONE; il MEDIO è DONE in "In breve" e §7 ma la stessa formula resta in 3 punti fuori dal diff (rilievo 1)
Diff read: full (5 file del commit, tutti i blocchi); i 12 file Vivado del merge 50df4e1 non letti: fuori dal compito
Undeclared behavior changes: none (nessun programma o dato cambiato)
```

Gate edits: none detected (0 listed, 0 read; patterns: RH-1,RH-3,RH-4,RH-12,RH-13,RH-14,RH-15,RH-16; unlisted idioms:
none). Banned terms: none (nessun `.gstack/banned-terms.json`). Segreti: `git show e083c4d | grep -iE
"AKIA|ghp_|sk-[a-z0-9]|password|secret|token|BEGIN .*PRIVATE"`: solo le righe dei rapporti che dicono di averli cercati.

## Controlli chiesti dal chiamante

### Conti di `MERCATO.md` §9 e di `ricontrollo/` (copia del commit, da `lab/rtl-fpga/mercato`)

| Comandi | Esito |
|---|---|
| 11 comandi di conto di §9 (righe 388-398) | uscita 0; `cmp`: `aziende-tutte.csv`, `prove.csv`, `gruppi-per-azienda.csv`, `uscita_gruppi*.txt` ×3, `uscita_velocita*.txt` ×2, `uscita_costo*.txt` ×2, `uscita_piccoli*.txt` ×2: **12 su 12 uguali** |
| `c1_dettagli.py/.awk`, `c1_emulatore.awk \| sort`, `campione.py`, `conta_d1_github.py/.awk`, `costo_terzo.py`, `estrapola.py/.awk`, `intervalli.py`, `terzo_modo.py`, `--senza-sponsor` | **12 su 12 uguali** alle uscite salvate |
| `terzo_modo.py --per-azienda` contro `dati/gruppi-per-azienda.csv` | 280 su 280 nello stesso gruppo |

### Ogni frase nuova o riscritta del commit

| Frase | Dove | Controllo | Esito |
|---|---|---|---|
| "18 aziende nominano Verilator, di cui 4 senza emulatore fuori dalla Cina, e da 1 a 4 sulla riga del piano" | `MERCATO.md` 68-69 | `uscita_gruppi.txt`; righe 17-21 | giusto |
| "per 7 delle 15 fuori dalla Cina la prova è debole, §2" | 69-70 | righe 136-139 | giusto |
| "1-3 macchine a 23 $/h per 2.000 ore l'anno ... 0,80-2,4 M$" | 70-71 | `PREZZI.md` righe 49, 258-265: 2.000 h, dopo il 3% ad AWS; 23 × 2.000 × 0,97 = 44.620; 18 × 44.620 = 803.160, 18 × 133.860 = 2.409.480 | giusto |
| "ordine di grandezza, non un minimo né un massimo" | 71-72; `RICONTROLLO.md` 16-17 | prove deboli (riga 136) e prezzi più bassi (§6) | giusto qui; rimasta la formula vecchia altrove (rilievo 1) |
| "(§1, §3 e `ricontrollo/RICONTROLLO.md` §4)" | 73 | `grep -n "^## "`: §1 riga 81, §3 riga 141, `RICONTROLLO.md` §4 riga 88 | giusto |
| "sotto 2 solo se almeno 27 delle 99 D1 ... 12,7%" | 74-75 | `uscita_estrapola.txt`: "2x - y > 52 ... il minimo è x = 27 (con y = 0) ... 12.7%" | giusto |
| "GEM è il più recente fra queste tre (BSG PR 797 ... più recente)" | 194-195 | righe 183-186 | giusto |
| "minimo rispetto al gruppo D (ma 7 ... senza la pagina degli sponsor A 6 e B 10" | 335-336 | `uscita_gruppi_senza_sponsor.txt`: `A;3;3;6`, `B;10;0;10` | giusto |
| "non è un minimo: con le regressioni notturne e con la S stimata in fase 2 il prezzo ... è sotto quello medio" | 339-340 | §6 riga 238: S 2,32, w 0,25 → 26,50 > 23 | vale solo sotto S 2,2 (rilievo 2) |
| Loongson nella Entity List "dal 6/3/2023 (Federal Register 2023-04558)" | 343-344; `RICONTROLLO.md` 209-210 | govinfo.gov: voce "Loongson Technology", "For all items subject to the EAR"; DATES "This rule is effective March 2, 2023"; pubblicata il 6/3/2023 | voce giusta, data no (rilievo 3) |
| AWS Customer Agreement §11.6 | 344 | aws.amazon.com/agreement (aggiornato 29/10/2026): §11.6 "Trade Compliance", "not ... designated on any list of prohibited or restricted parties", nomina la Entity List | giusto |
| "17 aziende, 0,76-2,28 M$ con lo stesso conto" | 345; `RICONTROLLO.md` 210 | 17 × 44.620 = 758.540; 17 × 133.860 = 2.275.620 | giusto |
| Riga 8 della tabella | `RICONTROLLO.md` 151 | `15-…` 0/0/1/4, `16-…` 0/0/1/3, esterno 0/0/1/1 | giusta |
| Rilievi del giro 8 "corretti in questa versione" | `RICONTROLLO.md` 206-214 | confrontati con `15-…`, `16-…`, `revisore-esterno.md` giro 8: tutti presenti | giusti, ma il MEDIO non è corretto in ogni punto (rilievo 1) |
| "8 giri" | `RICONTROLLO.md` 224 | 8 righe in tabella | giusto |
| `revisore-esterno.md` giro 8 | righe 80-88 | coincide con la tabella e con i rilievi elencati | giusto |

## Specialisti (eseguiti in linea, uno per uno)

| Specialista | Esito |
|---|---|
| security | NO FINDINGS: solo indirizzi pubblici e citazioni, nessun segreto |
| data-migration | NO FINDINGS: nessun dato cambiato |
| api-contract | NO FINDINGS: nessuna interfaccia |
| design | NO FINDINGS: nessuna interfaccia grafica |
| performance | NO FINDINGS: nessun programma cambiato |
| state-machines | NO FINDINGS: `gstack-state-matrix detect` → `SCOPE_STATE_MACHINE=false` |
| testing | 1 rilievo: la frase nuova sulla S di fase 2 non torna con la tabella di §6 (rilievo 2); i conti girano e coincidono |
| maintainability (consiglio) | 1 rilievo: formula tolta dal giro 8 rimasta in §10-bis, nella storia del giro 7 e al punto 1 (rilievo 1) |
| simplification (consiglio) | NO FINDINGS: nessun codice |
| cross-cutting | 1 rilievo nuovo: data della Entity List (rilievo 3), dopo aver riletto le due fonti esterne nuove; cercato in tutti e due i documenti ogni "minimo", "almeno", "2.000", "fase 2", "Loongson", "6/3": nessun altro punto |

SPECIALIST REVIEW: 3 findings (0 critical, 3 informational) from 10 specialists (in linea). PR Quality Score: 8.5/10.
Simplification: lean already — nothing to cut.

EDGE-CASE AUDIT (inline), "defensive-security and chaos engineer": casi limite delle frasi nuove. (a) Il conto con 17
aziende è giusto solo per l'incasso; la riga "raddoppiando ... 4,8 M$" usa ancora 18 × 2: il testo dice "con lo stesso
conto" solo per 17, quindi non si contraddice. (b) "su AWS non può essere nostra cliente": le regioni AWS in Cina hanno
un contratto diverso (Sinnet, NWCD); la f2.48xlarge lì non risulta (ricerca: solo F1 in anteprima nel 2018), e la riga
di riferimento è la f2 in Virginia: regge. (c) Che Loongson sia ancora nella lista oggi: la pagina eCFR (aggiornata al
23/10/2026) si interrompe prima delle voci con la L; nessuna fonte dice che è stata tolta: non verificato, non è un
rilievo. Nessun difetto di codice. Codex: `CODEX_MODE: not_installed`; copertura esterna mancante.

## Rilievi

Pre-Landing Review: 3 issues (0 critical, 3 informational). Nel metro del progetto: **0 CRITICO, 0 ALTO, 1 MEDIO, 2
BASSO**. INCOMPLETE nel metro della skill (specialisti in linea, non come sotto-agenti; voce esterna mancante).

### 1. MEDIO (INFORMATIONAL, confidenza 8/10) `MERCATO.md:434` — "è un minimo" e "almeno 18" rimasti dopo la correzione del giro 8

- Cosa dice: §10-bis, riga 434: "il mercato dei soli test Verilator che si vede oggi è piccolo, ma è un minimo: un
  massimo non lo abbiamo" (also: `RICONTROLLO.md:194-195` "ora ... dicono '... almeno 18 aziende e almeno 0,80-2,4 M$
  ...'"; `MERCATO.md:43` "almeno 18 usano Verilator").
- Prova: la correzione del giro 8 dice il contrario: `RICONTROLLO.md` righe 206-209 ("'almeno 18 aziende' e 'almeno
  0,80-2,4 M$' non sono un minimo ... ora: 'ordine di grandezza, non un minimo né un massimo'"), `MERCATO.md` righe 71-72
  e `RICONTROLLO.md` righe 16-17. `git blame` nel clone: la riga 434 è del commit 65913c7 (giro 7), non toccata da
  e083c4d. Le righe 194-195 dicono che "In breve" punto 4, §7 e "In breve" di `RICONTROLLO.md` "ora dicono" "almeno 18 ...
  almeno 0,80-2,4 M$": nessuno dei tre lo dice più (`grep -n "almeno 0,80"` sui due file: solo la riga 195; le righe
  206-207, che lo smentiscono, lo spezzano a capo). La riga 43 dice "usano" al presente anche per Marvell e Western Digital, la cui sola prova
  è la pagina degli sponsor passati (`RICONTROLLO.md` riga 61, `MERCATO.md` riga 46).
- Effetto: nessun numero cambia; il documento si contraddice sul punto che il giro 8 ha corretto.
- Correzione proposta: §10-bis "è piccolo; un massimo non lo abbiamo"; storia del giro 7 "allora dicevano ... (cambiato
  al giro 8)"; riga 43 "18 nominano Verilator".

### 2. BASSO (INFORMATIONAL, 9/10) `MERCATO.md:339` — "con la S stimata in fase 2 il prezzo ... è sotto quello medio"

- Prova: tabella di §6, riga 238: S 2,32 (fase 2, alto), w 0,25 → 26,50 $/h, sopra 23. Righe 52-53 e 241-242 dello
  stesso documento: il prezzo medio regge da S 2,203 (`uscita_piccoli.txt`). Vale per S 1,94-2,2, non per S 2,2-2,32.
- BASSO e non MEDIO: la frase sostiene "non è un minimo", che resta vera con le sole regressioni (w = 0) e con la parte
  bassa della fase 2; nessun numero cambia.
- Correzione proposta: "con la S stimata in fase 2 può essere sotto (sotto S 2,2, §6)".

### 3. BASSO (INFORMATIONAL, 9/10) `MERCATO.md:343` — Entity List "dal 6/3/2023": in vigore dal 2/3/2023

- Prova: Federal Register 2023-04558 (govinfo.gov, Vol. 88 n. 43, 6/3/2023, pp. 13673-13686), DATES: "This rule is
  effective March 2, 2023". Il 6/3 è la pubblicazione. Stesso testo in `RICONTROLLO.md:209-210`.
- Correzione proposta: "dal 2/3/2023 (regola pubblicata il 6/3/2023)".

### Osservazioni (non sono rilievi)

1. `MERCATO.md` riga 75 chiama 27 "possibile, ma lontano dal 12,7%"; `RICONTROLLO.md` riga 107 riserva "lontano" a 68.
   Nessun numero sbagliato (27/99 = 27,3%); le parole non sono le stesse.
2. Il tipo di errore del rilievo 1 è tornato in quattro giri di fila (6, 7, 8, 9). Un controllo automatico (cercare nei
   due documenti le formule tolte nei giri) lo coglierebbe; è un lavoro nuovo, non chiesto.

## Esito

**PULITO** sul metro richiesto (0 CRITICO, 0 ALTO). Conteggio **C 0 / A 0 / M 1 / B 2**.

Dati e programmi giusti (24 uscite su 24 uguali byte per byte, 280 aziende nello stesso gruppo in tre modi). I numeri
nuovi del giro 8 tornano (0,76-2,28 M$, 44.620 da 2.000 ore dopo il 3% ad AWS, soglia 27, 12,7%, A 6 e B 10) e le due
fonti esterne nuove dicono quello che il testo dice, tranne la data. Restano: la formula vecchia in tre punti fuori dal
diff (rilievo 1), una frase troppo larga sulla S di fase 2 (rilievo 2), la data della Entity List (rilievo 3).

Step 5.8: `gstack-review-log` non lanciato (vincolo del chiamante): not persisted. Record che sarebbe stato scritto:
status `issues_found`, issues_found 3, critical 0, informational 3, quality_score 8.5, completed false (specialisti in
linea, voce esterna mancante), converged true (nessuna modifica), cycles 0, commit e083c4d. Learnings: non registrati
(vincolo).
