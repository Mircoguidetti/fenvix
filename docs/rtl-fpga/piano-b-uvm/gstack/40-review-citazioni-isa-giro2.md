# Review gstack: citazioni ISA vecchie, giro 2 (`git show cb151ca`)

Data: 19/12/2026. Ramo `claude/agenti`, HEAD `cb151ca`. Diff da giudicare: `git diff 8334817 cb151ca`, escluso
`gstack/39-review-citazioni-isa-vecchie.md` (rapporto del giro 1, usato solo come fonte). Cioè: `docs/rtl-fpga/contratti/ISA.md`
r. 221 (1 riga cambiata: "(commit a096980)" → "(commit a096980 e f70c6dd)") e la sezione nuova in fondo a
`docs/rtl-fpga/piano-b-uvm/gstack/revisore-esterno.md` (r. 377-385, 9 righe aggiunte). ISA.md ha 223 righe prima e dopo:
le citazioni di altri file verso ISA.md non si spostano.
Skill: gstack `review`, modalità "full review" con `--all-specialists` (`/root/.claude/skills/gstack/review/SKILL.md`
e sezioni). Revisore: istanza di Claude lanciata con i file e la domanda. **Skill INCOMPLETE:** in questa istanza non
c'è lo strumento Agent, quindi i 10 specialisti e l'edge-case audit li ho applicati io uno per uno, non come istanze
separate. Nessun commit, push o PR; nessun file del repo toccato tranne questo. API di ricerca codice di GitHub non
usata. Python 3.13.18.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (comandi `git` sul repo in sola lettura; file e script in cartelle `mktemp -d` sotto `/tmp`):**
  - **a096980 e f70c6dd sono i soli commit che cambiano "ISA v2" in "ISA v4" nei due file.** Uno script conta, per ogni
    commit che tocca il file (`git log --all`), le volte di "ISA v2" e "ISA v4" prima (`c~1`) e dopo (`c`), con gli a
    capo cambiati in spazi (così conta anche "ISA" a fine riga e "v2" alla riga dopo). Commit in cui i conti cambiano:
    - `PIANO-v4.md`: `7be27de`, `cf90f19`, `b2f7122`, `151a420` (solo "ISA v2" in più: 0→7→11→12→13), poi **`a096980`:
      13/0 → 1/13** (v2/v4). Nessun altro commit cambia i conti.
    - `controllo-piano/CONTROLLO.md`: `151a420` (0→4), `49cac9f` (4→8), **`a096980`: 8/0 → 2/7**, **`f70c6dd`: 2/7 →
      1/8**. Nessun altro.
    - `git show f70c6dd -- docs/rtl-fpga/controllo-piano/CONTROLLO.md`: una riga, r. 210 "v2 porta (r. 286-287)" →
      "v4 porta (r. 286-287)", seguito di "l'ISA" a fine r. 209 (`git show a096980~1:...CONTROLLO.md`, r. 209-210:
      "...come gli altri costi che l'ISA / v2 porta"). Il messaggio del commit dice "ISA v4 in CONTROLLO r. 210".
      `f70c6dd` non tocca `PIANO-v4.md`. Un `git log -G'ISA v[24]'` non trova `f70c6dd`, perché la frase è spezzata a
      capo: per questo serviva il conto con gli a capo tolti.
    - Oggi (`cb151ca`): PIANO-v4.md 1 "ISA v2" e 13 "ISA v4"; CONTROLLO.md 1 e 8. I due "ISA v2" rimasti sono note
      sul nome vecchio: PIANO-v4.md r. 293 "**ISA v4** (fino al 19/12 "ISA v2")" e CONTROLLO.md r. 165 "(fino al 19/12
      "ISA v2": ...)".
    - Quindi la frase di ISA.md r. 221, "dal 19/12 i due file chiamano "ISA v4" (commit a096980 e f70c6dd)", è
      **vera**; e "f70c6dd, che ha finito il cambio di nome in CONTROLLO" (revisore-esterno.md r. 383) è **vera**.
      `a096980` e `f70c6dd` sono del 19/12 (14:42 e 14:58 UTC).
  - **Sezione nuova di revisore-esterno.md, frase per frase:**
    - "commit 8334817": `git show 8334817 --stat` → cambia `capacita/calcoli/dati.txt` (5 righe) e `contratti/ISA.md`
      (4 righe). Giusto.
    - "con il sì di Mirco delle 18:39 UTC": nel thread del lavoro c'è il messaggio di Mirco "Si" delle **18:39:32 UTC**
      del 19/12, girato dal coordinatore alle 18:39:37 come sì ad "aggiornare le due citazioni vecchie
      (capacita/calcoli/dati.txt righe 10-13 e ISA.md §9)". Il commit `8334817` è delle 18:40:17, dopo il sì. Giusto.
    - "`capacita/calcoli/dati.txt` r. 10-13 citano ora le righe della v2 di ISA.md (42, 46, 48) con quelle della v1 fra
      quadre": dati.txt r. 10 e 11 "riga 48 [v1: 37]", r. 12 "riga 42 [v1: 34]", r. 13 "riga 46 [v1: 35]". ISA.md
      di oggi: r. 42 "**Registri:** R = 2.048 ... 16 bit `V[r]` e un riporto di 1 bit", r. 46 "**Memoria locale:** ...
      16.384 parole = 1 URAM da 32 KiB", r. 48 "**Programma:** al più P = 4.096 istruzioni da 64 bit". La v1
      (`git show 4fb26d5:docs/rtl-fpga/contratti/ISA.md`): r. 34, 35, 37 con gli stessi testi. Giusto (la r. 9, pure
      cambiata, è l'intestazione, non una citazione).
    - "ISA.md §9 cita PIANO-v4 r. 406 (era 396) e "ISA v4"": ISA.md r. 218 "(r. 396 prima del 19/12, ora r. 406)", r. 221
      "ISA v4". La riga "Regola nell'ISA: con il giro di N Vcycle ..." è oggi la r. 406 di PIANO-v4.md (`grep -n`) e la
      r. 396 in `95f13e0` (18/12 08:54, ultimo commit del file prima del 19/12: `git log --before`). Giusto.
    - "Conti di capacità uguali (`cmp`)": `git archive cb151ca docs/rtl-fpga/capacita/calcoli` in una cartella `mktemp
      -d`; `python3 -I capacita.py dati.txt` e `awk -f capacita.awk dati.txt` (codice d'uscita 0 tutti e due), uscite
      **uguali (`cmp`)** a `risultato_capacita.txt` e `risultato_capacita_awk.txt`. Giusto.
    - "gstack `review` full (`39-...`): **PULITO** 0/0/0/1 (INCOMPLETE come prima)": il 39 dice "PULITO: 0 CRITICO, 0
      ALTO, 0 MEDIO, 1 BASSO" e "Skill INCOMPLETE". Giusto.
    - "Corretto: §9 cita anche f70c6dd": `git show cb151ca -- docs/rtl-fpga/contratti/ISA.md` fa proprio questo. Giusto
      (e vero nel merito, vedi sopra).
    - "Scritto con il motivo, non corretto: `n4-memoria/RISULTATI-A4-A2.md` r. 148 dice "ISA.md r. 123" senza "v1" (la
      r. 123 di oggi è un'altra regola)": r. 148 finisce con "`ISA.md` r. 123 |"; oggi ISA.md r. 123 = "`NOP #n`: un'attesa
      lunga occupa una sola parola di programma ...", nella v1 (`4fb26d5`) r. 123 = "Un core riceve al più un messaggio
      per ciclo ...". Giusto, e coincide con il rilievo B1 del 39.
    - "è un registro dei giri del lavoro N4, nessun numero dipende da lì": r. 148 è la riga del giro 4 della tabella dei
      giri, colonna delle correzioni. Giusto.
    - "non era fra le citazioni approvate": il sì delle 18:39 copre solo dati.txt r. 10-13 e ISA.md §9 (domanda
      dell'agente delle 17:26 UTC e messaggio del coordinatore). Giusto.
  - diff senza chiavi o token (`grep -iE 'api[_-]?key|token|secret|password|ghp_|sk-[a-z0-9]'` sulle righe aggiunte:
    l'unica riga trovata è nel 39 e descrive la stessa ricerca).
- **NON verificato:**
  - "Revisore esterno: **PULITO** (0/0/0/1)": il rapporto del revisore esterno di questo giro non è salvato nel repo
    (come per i giri 12-15 della seconda passata) e non è nel thread; non l'ho potuto leggere. È coerente con il resto:
    il basso che "Corretto: §9 cita anche f70c6dd" risolve non è nel 39, quindi viene da lì.
  - "proposto a Mirco": al momento di questa revisione, nel thread non c'è ancora un messaggio a Mirco con la proposta
    (l'ultimo è lo stato delle 18:40:19, con "○ Push e risultato a Mirco" ancora da fare). Vedi nota 1.

## Esito

**PULITO: 0 CRITICO, 0 ALTO, 0 MEDIO, 0 BASSO.** La frase di ISA.md §9 è vera: `a096980` e `f70c6dd` sono gli unici
commit che cambiano "ISA v2" in "ISA v4" in PIANO-v4.md e CONTROLLO.md (conto commit per commit, a capo compresi), e
`f70c6dd` è quello che ha finito CONTROLLO (r. 210). Le frasi della sezione nuova di revisore-esterno.md corrispondono a
`git show 8334817`, al 39, ai file (ISA.md r. 42, 46, 48; RISULTATI-A4-A2.md r. 148) e alle uscite salvate dei conti.

## Rilievi (con prova)

Nessuno.

### Note senza voto
1. "proposto a Mirco" (revisore-esterno.md r. 385) è al passato, ma la proposta non è ancora nel thread: il messaggio
   finale a Mirco deve contenerla (RISULTATI-A4-A2.md r. 148: "`ISA.md` r. 123" → "`ISA.md` v1 r. 123"), altrimenti la
   frase diventa falsa.
2. Fuori dal diff, sul 39 (usato come fonte): dice "l'unico "ISA v2" rimasto (CONTROLLO.md r. 165)", ma ne resta uno
   anche in PIANO-v4.md r. 293, pure lui una nota sul nome vecchio; e "oggi 12 volte in PIANO-v4.md" sono 12 righe (13
   volte contando una riga che ne ha due). Non cambia nessuna conclusione: il 39 è un rapporto datato e non si corregge.

## Registro della skill gstack (cosa è successo, passo per passo)

- Preambolo: `gstack-skill-start --skill review --model claude`: `SKILL_START_PROTO: 1`, `SESSION_KIND: interactive`,
  `SESSION_ID 417-1797706018-1b937d50`, `UPGRADE_AVAILABLE 1.111.7.0 1.113.1.0`, `TELEMETRY: off`. Aggiornamento e
  telemetria: **saltati** per istruzione del chiamante.
- Step 0-1: base fissata dal compito, `DIFF_BASE = 8334817`, fine `cb151ca`. `CONTRIBUTOR_MODE: off`
  (`CONTRIBUTOR_SOURCE_UNAVAILABLE`, nessuna PR). `gstack-review-precision select --diff-base 8334817 --all-specialists
  --markers`: `REVIEW_MODE: multi-agent`, `DIFF_LINES: 140` (129 sono del 39, escluso dal compito), "Dispatching 10
  specialists: security, data-migration, api-contract, design, performance, state-machines, testing, maintainability,
  simplification, cross-cutting", `edgeCaseAuditMode: subagent`. `gstack-diff-scope 8334817`: solo `SCOPE_DOCS=true`.
  `gstack-gate-diff 8334817`: `listed=0 eligible=0 inspected=0 unread=0`. `gstack-banned-terms`: nessuna lista.
- Step 1.5: nessun piano legato al ramo; intenzione dal messaggio di `cb151ca` ("ISA.md §9: cita anche f70c6dd; registro
  del giro"). Scope Check: **CLEAN** (solo i file nominati).
- Step 2: checklist letta; `PR type: docs-only`. Pass 1 (SQL, race, LLM, shell, enum, gate): non applicabili, nessun
  codice cambiato. Pass 2: Completeness Gaps (tutti i commit che toccano i due file, non solo quelli trovati da
  `git log -G`), Repo Conventions (stile del registro come nei giri 12-15: va bene).
- Step 2.5: nessun bot di revisione (nessuna PR). Nessuna ricerca web (non serviva).
- Step 4.5 (Review Army): 10 specialisti **non lanciati come istanze separate** (manca lo strumento Agent). Applicati da
  me: testing (conti rilanciati, `cmp` con le uscite salvate), cross-cutting (conto "ISA v2"/"ISA v4" in ogni commit dei
  due file, a capo compresi), data-migration (ISA.md 223 righe prima e dopo: nessuna citazione esterna spostata),
  maintainability (note 1-2), security (nessun segreto), api-contract, performance, simplification, design,
  state-machines: niente da segnalare.
- Step 4.7 (QA, superficie "functional"): le prove sopra.
- Step 4.8 (edge-case audit, in questa istanza): `codex` assente (`CODEX_MODE: not_installed`); voce esterna non
  disponibile da qui. Rubrica: commit che cambiano il nome con la frase spezzata a capo (`f70c6dd`, che `git log -G`
  non vede), commit su altri rami (`--all`), "ISA v2" rimasti oggi (solo note), ora del sì contro ora del commit.
  Rilievi: nessuno.
- Step 5: sola lettura per il compito: nessuna correzione applicata al repo.
- Step 5.8: `completed:false` (specialisti e edge-case audit non indipendenti); registro `gstack-review-log` non
  scritto (l'unico file da scrivere era questo).

Pre-Landing Review: No issues found. — INCOMPLETE (specialisti e edge-case audit non indipendenti)
Gate edits: none detected (listed=0, eligible=0; patterns: RH-1,RH-3,RH-4,RH-12,RH-13,RH-14,RH-15,RH-16)
