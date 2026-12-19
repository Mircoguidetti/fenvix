# Review gstack: citazioni di righe di ISA.md dopo la versione 2 (`git show 8334817`)

Data: 19/12/2026. Ramo `claude/agenti`, HEAD `8334817`. Diff da giudicare: `git diff faeebfe 8334817` (primo genitore),
cioè `docs/rtl-fpga/capacita/calcoli/dati.txt` r. 9-13 (5 righe cambiate) e `docs/rtl-fpga/contratti/ISA.md` §9,
r. 218-221 (4 righe cambiate). Tutti e due i file hanno lo stesso numero di righe di prima (ISA.md 223, dati.txt 74):
le citazioni di altri file verso queste righe non si spostano.
Skill: gstack `review`, modalità "full review" con `--all-specialists` (`/root/.claude/skills/gstack/review/SKILL.md`
e sezioni). Revisore: istanza di Claude lanciata con i file e la domanda. **Skill INCOMPLETE:** in questa istanza non
c'è lo strumento Agent, quindi i 10 specialisti e l'edge-case audit li ho applicati io uno per uno, non come istanze
separate. Nessun commit, push o PR; nessun file del repo toccato tranne questo. API di ricerca codice di GitHub non
usata. Python 3.13.18, `awk` = mawk (`readlink -f` → `/usr/bin/mawk`).

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (file estratti con `git archive 8334817` e `git show` in una cartella `mktemp -d` sotto `/tmp`; prove
  lanciate da dentro la copia; mutanti solo in un'altra cartella `mktemp -d`):**
  - **righe della v2 citate in dati.txt** (`git show 8334817:docs/rtl-fpga/contratti/ISA.md`, uguale al file di oggi):
    - r. 42: "**Registri:** R = 2.048 (parametro) per core, ognuno con un valore di 16 bit `V[r]` e un riporto di 1 bit
      `C[r]`." → giusta per `registri 2048` e "16 bit + 1 di riporto";
    - r. 46: "**Memoria locale:** W parole di 16 bit (parametro; 16.384 parole = 1 URAM da 32 KiB; ...)" → giusta per
      `kib_uram 32` e "16.384 parole da 16 bit";
    - r. 48: "**Programma:** al più P = 4.096 istruzioni da 64 bit (parametro)." → giusta per `p_max 4096` e
      `bit_istruzione 64`;
  - **righe "[v1: …]"**: `git show 4fb26d5:docs/rtl-fpga/contratti/ISA.md` (ultimo commit del file prima di `34f4103`,
    che apre la v2: `git log -- docs/rtl-fpga/contratti/ISA.md`). r. 34 = Registri R = 2.048, r. 35 = Memoria locale
    16.384 parole = 32 KiB, r. 37 = Programma P = 4.096 da 64 bit. Tutte e tre giuste;
  - **"1.792 della pipeline + 256 della rete"**: ISA.md v2 r. 43-44: parte della pipeline = registri 0 ... R − Rn − 1,
    parte della rete = R − Rn ... R − 1, con Rn = 256; con R = 2.048: 2.048 − 256 = 1.792 registri della pipeline
    (0-1.791) e 256 della rete (1.792-2.047; anche il messaggio di `34f4103` dice "rete 1792-2047"). Giusto;
  - **"v2 del 19/12"** nell'intestazione di dati.txt: `34f4103` (banco diviso) è del 19/12 08:32. Giusto;
  - **i commenti non entrano nei conti:** `python3 -I capacita.py dati.txt` e `awk -f capacita.awk dati.txt`, uscite
    **uguali (`cmp`)** a `risultato_capacita.txt` e `risultato_capacita_awk.txt` (codice d'uscita 0 per tutti e due).
    Controprova con due mutanti di dati.txt: (1) solo il testo dopo il valore cambiato ("riga 999 [v1: 1] 12345",
    "9 della pipeline") → uscite ancora uguali (`cmp`) per `.py` e `.awk`; (2) `p_max 2048` → uscite diverse (`.py` da
    riga 11, `.awk` da riga 8). Quindi i conti leggono il valore e non la fonte: le righe a cui si legano i numeri non
    cambiano niente (capacita.py r. 23-25 salta le righe con `#` e prende i campi; capacita.awk r. 9 e 14 idem);
  - **ISA.md §9, PIANO-v4.md:** oggi la riga "Regola nell'ISA: con il giro di N Vcycle ..." è la **r. 406** e dice
    "campo `isa` = 3 ... `isa` = 2 dal 19/12 è il banco dei registri diviso, ISA.md §9); lo scambio sovrapposto prende
    il numero dopo, "ISA v4" nel piano". Posizione della stessa riga nella storia (`git show <c>:docs/rtl-fpga/PIANO-v4.md
    | grep -n`): `95f13e0` (18/12, ultimo commit del file prima del 19/12) **r. 396**; poi il 19/12 `2dbad82` r. 402,
    `1b6e92e` r. 403, da `8aa7aca` a `67c75ca` r. 404, da `a096980` r. 406. A `95f13e0` r. 396 diceva "campo `isa` = 2:
    ISA.md r. 5 e r. 175 ...; nel piano "ISA v2" resta il nome dell'ISA dello scambio sovrapposto, che quando arriva
    prende il numero dopo". Quindi "r. 396 prima del 19/12, ora r. 406" e "dava `isa` = 2 ... e il numero dopo" sono
    giusti;
  - **"ISA v4" dal commit a096980:** `git show a096980` cambia PIANO-v4.md e CONTROLLO.md da "ISA v2" a "ISA v4" (anche
    la riga D4 di CONTROLLO.md: "ISA v4 prima o dopo il core della fase 3?"). "ISA v4" compare 0 volte in tutti e due i
    file a `a096980~1`, oggi 12 volte in PIANO-v4.md e 4 in CONTROLLO.md; l'unico "ISA v2" rimasto (CONTROLLO.md r. 165)
    è la nota "fino al 19/12 "ISA v2"". `a096980` è del 19/12 14:42. Giusto;
  - **altre citazioni di righe di ISA.md nel repo** (`git grep` di "ISA.md r.", "ISA.md riga", "`ISA.md` r.",
    "ISA.md:N", "ISA r.", e righe che finiscono con "ISA.md" con il numero alla riga dopo; fuori dalle cartelle
    `gstack/`, che sono rapporti datati). Controllate una per una contro la v2 di oggi e la v1 di `4fb26d5`:
    PIANO-v4.md r. 291 (v2 r. 65-67 e 153-154, v1 r. 54-56 e 135-136: giuste), PIANO-v4.md r. 406 (v2 r. 7 "ogni cambio
    alza la versione (`isa` nel JSON del programma)" e r. 194 "`isa` (= 2; ...": giuste), CONTROLLO.md r. 206 (v2 r. 57,
    v1 r. 46, "Caricamento (una volta)": giuste), luce-giro4/RISULTATO.md r. 30 (v2 r. 52, v1 r. 41, "Latenza": giuste),
    `lab/rtl-fpga/sovrapposizione/ricorrenze.py` r. 39 (v2 r. 52: giusta); N4-MEMORIA.md r. 51 e 147, PIANO-A4-A2.md
    r. 46, RISULTATI-A4-A2.md r. 64, 114, 120 e `lab/rtl-fpga/n4-memoria/a2/rf_2w4r_lvt.v` r. 1 dicono "v1" (non
    puntano alla v2); BANCO-DIVISO.md r. 105 racconta un giro passato. **Una sola resta senza "v1" e oggi punta al posto
    sbagliato:** RISULTATI-A4-A2.md r. 148 (rilievo B1);
  - diff senza chiavi o token (`grep -iE 'key|token|secret|password|ghp_|sk-'` sulle righe del diff: nessuna).
- **NON verificato:**
  - le citazioni dentro le cartelle `gstack/` (rapporti di revisione): sono datate e raccontano lo stato di quel giorno,
    non le ho trattate come citazioni da aggiornare;
  - citazioni di ISA.md per sezione (§N) senza numero di riga: fuori dalla domanda, non controllate.

## Esito

**PULITO: 0 CRITICO, 0 ALTO, 0 MEDIO, 1 BASSO.** Le citazioni nuove del commit sono giuste: in dati.txt le righe 42, 46
e 48 della v2 e 34, 35 e 37 della v1 contengono i valori citati, "1.792 + 256" è vero, e i conti danno le stesse uscite
salvate (i commenti non entrano nei conti, provato con un mutante). In ISA.md §9 "r. 396 prima del 19/12, ora r. 406",
`isa` = 3 per la regola degli ingressi e "ISA v4 dal commit a096980" sono veri. Il basso è fuori dal diff: una citazione
vecchia rimasta in un altro file.

## Rilievi (con prova)

### B1 — BASSO: `docs/rtl-fpga/n4-memoria/RISULTATI-A4-A2.md` r. 148, "`ISA.md` r. 123" senza "v1" (fuori dal diff)

- **Dove:** riga 4 della tabella dei giri (quinta cella: "...; nota sulla porta della memoria di programma e A5;
  `ISA.md` r. 123").
- **Prova:** la riga l'ha scritta `68ac0b6` (18/12, prima della v2), che nello stesso commit cambia la r. 64 da
  "(`ISA.md` §4 r. 122-123)" a "(`ISA.md` §4 r. 123)": quindi intende la r. 123 della v1, che è
  `git show 4fb26d5:docs/rtl-fpga/contratti/ISA.md | sed -n 123p` → "Un core riceve al più un messaggio per ciclo (una
  porta di scrittura dalla rete, oltre a quella della pipeline)". Oggi `sed -n 123p docs/rtl-fpga/contratti/ISA.md` →
  "`NOP #n`: un'attesa lunga occupa una sola parola di programma (il limite è 4.096 parole)": chi segue la citazione
  arriva a un'altra regola. La r. 64 dello stesso file dice già "`ISA.md` v1 §4 r. 123"; la r. 148 no.
- **Perché solo BASSO:** è una riga del registro dei giri (racconta una correzione del 18/12), nessun numero o
  conclusione dipende da lei.
- **Correzione:** "`ISA.md` r. 123" → "`ISA.md` v1 r. 123" (come la r. 64).

### Note senza voto
1. In ISA.md §9 "`PIANO-v4.md` (r. 396 prima del 19/12, ora r. 406) dava `isa` = 2": il passato "dava" va con la
   r. 396; la r. 406 di oggi dice `isa` = 3, come la frase dopo spiega. Si legge giusto; solo forma.
2. Il 19/12, prima di `a096980`, la stessa riga stava alle r. 402-404 (non 396). Il testo dice "prima del 19/12", quindi
   è giusto; chi apre una versione del 19/12 mattina la trova qualche riga più sotto.

## Registro della skill gstack (cosa è successo, passo per passo)

- Preambolo: `gstack-skill-start --skill review --model claude`: `SKILL_START_PROTO: 1`, `SESSION_KIND: interactive`,
  `SESSION_ID 417-1797705646-1ff3b99d`, `UPGRADE_AVAILABLE 1.111.7.0 1.113.1.0`, `TELEMETRY: off`. Aggiornamento e
  domanda sulla telemetria: **saltati** per istruzione del chiamante.
- Step 0-1: base fissata dal compito, `DIFF_BASE = faeebfe` (`8334817~1`), fine `8334817`. `CONTRIBUTOR_MODE: off`
  (`CONTRIBUTOR_SOURCE_UNAVAILABLE`, nessuna PR). `gstack-review-precision select --diff-base faeebfe
  --all-specialists --markers`: `REVIEW_MODE: multi-agent`, `DIFF_LINES: 18`, "Dispatching 10 specialists: security,
  data-migration, api-contract, design, performance, state-machines, testing, maintainability, simplification,
  cross-cutting", `edgeCaseAuditMode: subagent`. `gstack-diff-scope faeebfe`: solo `SCOPE_DOCS=true`.
  `gstack-gate-diff faeebfe`: `listed=0 eligible=0 inspected=0 unread=0`. `gstack-specialist-stats`: nessuno
  specialista escluso.
- Step 1.5: nessun piano legato al ramo; intenzione dal messaggio di `8334817` ("righe della v2", "PIANO-v4 r. 406, ISA
  v4"). Scope Check: **CLEAN** (solo i due file nominati).
- Step 2: checklist letta; `PR type: docs-only` (tutti e due i file sono sotto `docs/`; dati.txt però è letto da due
  programmi, per questo li ho lanciati). Pass 1 (SQL, race, LLM, shell, enum, gate): non applicabili, nessun codice cambiato.
  Pass 2: Completeness Gaps (B1, cercato in tutto il repo), Repo Conventions (note 1-2).
- Step 2.5: nessun bot di revisione (nessuna PR). Nessuna ricerca web (non serviva).
- Step 4.5 (Review Army): 10 specialisti **non lanciati come istanze separate** (manca lo strumento Agent). Applicati da
  me: testing (due programmi rilanciati, `cmp` con le uscite salvate, due mutanti di dati.txt), cross-cutting (tutte
  le citazioni di righe di ISA.md nel repo contro v1 e v2: B1), data-migration (numero di righe dei due file uguale
  prima e dopo: nessuna citazione esterna spostata), api-contract (formato di dati.txt: valore nel 2° campo, invariato),
  maintainability (note 1-2), security (nessun segreto), performance, simplification, design, state-machines: niente
  da segnalare.
- Step 4.7 (QA, superficie "functional"): le prove sopra.
- Step 4.8 (edge-case audit, in questa istanza): `CODEX_MODE: not_installed` (`codex` assente); voce esterna non
  disponibile da qui. Rubrica: quale commit è "la v1" (`4fb26d5`, ultimo prima di `34f4103`), dove stava la riga del
  piano in ogni commit del 18-19/12, se la fonte scritta in dati.txt entra nelle uscite (mutante: no). Rilievi: B1.
- Step 5: sola lettura per il compito: nessuna correzione applicata al repo.
- Step 5.8: `completed:false` (specialisti e edge-case audit non indipendenti).

Pre-Landing Review: 1 issue (0 critical, 1 informational) — INCOMPLETE (specialisti e edge-case audit non indipendenti)
- [INFORMATIONAL] (9/10) docs/rtl-fpga/n4-memoria/RISULTATI-A4-A2.md:148 - "`ISA.md` r. 123" è la r. 123 della v1; oggi
  la r. 123 è `NOP #n` → scrivere "`ISA.md` v1 r. 123".
Gate edits: none detected (listed=0, eligible=0; patterns: RH-1,RH-3,RH-4,RH-12,RH-13,RH-14,RH-15,RH-16)
