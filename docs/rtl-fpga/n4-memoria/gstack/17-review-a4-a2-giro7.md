# Revisione gstack, giro 7: correzioni del giro 6 su A4 e A2 (N4), 18/12/2026

Skill: gstack `review` completa, modalità "full review" con `--all-specialists` (`/root/.claude/skills/gstack/review/SKILL.md`
e i file che richiama: `sections/preamble.md`, `sections/plan-completion.md`, `sections/full-workflow.md`,
`checklist.md`, `references/blocker-gate.md`, `references/secondary-flows.md`, `references/specialist-dispatch.md`,
`sections/review-army.md`, `specialists/*.md`, `sections/edge-case-audit.md`, `sections/shared-code-reuse.md`,
`../qa/sections/exploratory.md`, `../qa/sections/scope.md`).
Revisore: un'istanza di Claude lanciata come revisore gstack. Non è il revisore esterno (sottoskill non usata, come
chiesto).

Da rivedere: commit `91e09dc` (`git diff 69b65b8..91e09dc`), che corregge i due rilievi BASSO del giro 6
(`gstack/16-review-a4-a2-giro6.md` e `gstack/revisore-esterno-a4-a2-giro6.md`) e salva quei due rapporti. Domande:
i due BASSO sono corretti bene? Le righe nuove sono vere (DS923 tab. 2, 21 e 33; HDK di AWS F2 `build_all.tcl`
r. 144)?

Non ho modificato file del repo: ho scritto solo questo file. Le fonti le ho scaricate in `/tmp/rev7-gstack/`.

## Esito: PULITO

Rilievi provati: **CRITICO 0, ALTO 0, MEDIO 0, BASSO 0.** In termini gstack: `Pre-Landing Review: No issues found.`
(revisione segnata INCOMPLETA nel registro gstack solo perché gli specialisti non sono partiti come sottoagenti: vedi
Step 4.5).

I due BASSO del giro 6 sono corretti bene e le righe nuove sono vere: le ho controllate sulle fonti (controlli 1-4).

## Passi della skill e cosa ho fatto

| Passo della skill | Cosa ho fatto |
| --- | --- |
| Preamble | `gstack-skill-start`: `SKILL_START_PROTO: 1`, `SESSION_KIND: interactive`, `TELEMETRY: off`. Il blocco di consenso per la telemetria chiede `AskUserQuestion`, che qui non c'è (sono un revisore lanciato da un'altra istanza): non chiesto, rinviato (il segno `.telemetry-prompted` non è stato creato, quindi resta per la prossima corsa). |
| Step 0-1 (base e diff) | Base = `69b65b8` (un solo commit da rivedere, nessuna PR). HEAD = `91e09dc`, `git status` pulito. `gstack-contributor-mode detect`: `off` (nessuna PR). `gstack-review-log --start review` e `--start edge-case-audit` eseguiti. Diff: 4 file, 253 righe, tutti Markdown in `docs/`. `git diff --check`: nessun errore di spazi. |
| Step 1.5 (scopo e piano) | Nessun piano legato (nessuna PR, nessun `docs/designs/`, nessun `TODOS.md`): `Plan completion audit: not run (no plan is bound to this branch and no docs/designs/ file matches).` Fonte dell'intento: messaggio del commit e i due rapporti del giro 6. Scope Check sotto. |
| Step 2 (checklist) | `gstack-review-precision select --all-specialists --markers`: `PR_TYPE: docs-only`. Categorie attive: gate-integrity, approval-classes, shell-injection, forced-critical-sideways, completeness-gaps, distribution-ci, repo-conventions, calibration. `Not applicable (PR type: docs-only): SQL & Data Safety, Race Conditions, LLM Output Trust Boundary, Enum & Value Completeness, Async/Sync Mixing, Column/Field Name Safety, Time Window Safety, Type Coercion at Boundaries, View/Frontend`. |
| Step 2.5 (commenti dei bot) | Nessuna PR, nessun commento. |
| Step 3.4 (coda versioni) | Non applicabile: il repo non ha `VERSION` né PR. |
| Step 3.5 (scansioni) | `gstack-gate-diff 69b65b8`: `GATE_SUMMARY: listed=0 eligible=0 inspected=0 unread=0`. `gstack-banned-terms`: `none` (nessuna lista). `gstack-approval-classes`: `APPROVAL_SOURCE_UNAVAILABLE` (base solo locale); il diff non tocca dati né impostazioni. Slop scan: non c'è `bun run slop:diff` per questo repo. |
| Step 3.6 (contesto) | Learnings: nessuno (`gstack-learnings-search` vuoto; `cross_project_learnings` non impostato, la domanda richiede `AskUserQuestion`: non fatta). Aside: `NEEDS_ASIDE: Linux`; ricerca fatta con WebFetch (DS923) e `curl` (HDK di AWS). |
| Step 4 (passata critica) | Fatta, con i controlli 1-7 sotto. Letti `qa/sections/exploratory.md` e `scope.md`: il diff è solo documentazione, quindi la QA esplorativa (Step 4.7) non si applica a un programma; le "prove" sono le fonti rilette (controlli 1-4). |
| Step 4.5 (specialisti) | La selezione dice `Dispatching 10 specialists: security, data-migration, api-contract, design, performance, state-machines, testing, maintainability, simplification, cross-cutting.` In questa istanza non c'è lo strumento Agent: non posso lanciare sottoagenti. Ho applicato le 10 liste io, in sequenza (tabella sotto). È una copertura ridotta rispetto a 10 letture indipendenti: per questo il registro gstack ha `completed:false`. |
| Step 4.8 (casi limite) | `CODEX_MODE: not_installed`. Audit dei casi limite fatto in linea (sotto), non da un sottoagente (stesso motivo). |
| Step 5 (correzioni) | Revisione in sola lettura, come chiesto: nessuna correzione. Step 5.0: `gstack-review-read` non ha rilievi saltati dall'utente; l'unico rilievo aperto (giro 6, `N4-MEMORIA.md:69`) è chiuso da questo commit (controllo 1). Codice condiviso: non applicabile (solo Markdown). |
| Step 5.8 (registro) | `gstack-review-log --finish` con `status:clean`, 0 rilievi, `completed:false` (specialisti in linea); `edge-case-audit` con `source:in-host`, `completed:true`. |

## Controlli (con comandi e risultati)

1. **BASSO 1 del giro 6 (gstack), corretto.** `N4-MEMORIA.md` r. 28-32 (sezione in cima, STIMATO) ora dice "i core
   per FPGA della variante a frequenza doppia e il suo tetto di 368 MHz per il core (metà dei 737 MHz dei BRAM in
   NO_CHANGE del grado -2, RIPORTATO da AMD DS923 tab. 33; grado -2 della FPGA di F2 RIPORTATO dall'HDK di AWS;
   dettagli e fonti in `RISULTATI-A4-A2.md`)". È quello che chiedeva la proposta del giro 6 (r. 28-30, STIMATO, fonti
   DS923 tab. 33 e HDK). Il numero torna: 737 / 2 = 368,5, "368" per difetto. Etichette giuste: il tetto è una stima
   (lo schema letture/scritture non è sintetizzato) fatta con due dati riportati.
2. **DS923 (v1.19, 23/6/2021), letta con WebFetch dal link di Mouser** (`curl` diretto rifiutato dal proxy, 403):
   - tab. 33: "Block RAM (WRITE_FIRST and NO_CHANGE modes) 825 737 645 585 MHz" e "Block RAM (READ_FIRST mode) 718
     637 575 510 MHz", colonne 0,90 V -3, 0,85 V -2, 0,85 V -1, 0,72 V -2. Quindi 737 è il valore NO_CHANGE del -2 a
     0,85 V: giusto.
   - tab. 2: "VCCINT Internal supply voltage 0.825 0.850 0.876 V", "For -2LE (VCCINT = 0.72V) devices ... 0.720",
     "For -3E devices ... 0.900". Solo i -2LE vanno a 0,72 V: giusto quello che dice la riga nuova.
   - tab. 21, riga XCVU47P: "-3E (VCCINT = 0.90V)", "-2E (VCCINT = 0.85V)", "-1E (VCCINT = 0.85V)", "-2LE
     (VCCINT = 0.85V), -2LE (VCCINT = 0.72V)". Nota 1: i -2L a 0,72 V sono "-2LV" in Vivado, quelli a 0,85 V "-2L".
     Quindi "-2E: grado -2 a 0,85 V" è giusto, e "la colonna a 0,72 V vale solo per i -2LE" è giusto (i -2LE possono
     anche stare a 0,85 V, ma la riga nuova non dice il contrario).
   - "E" = temperatura: la DS923 dice "extended (E), industrial (I), and military (M) temperature ranges", con E da
     0 a 100 °C di giunzione. La riga nuova ("E = temperatura 'extended'") è giusta.
3. **HDK di AWS:** `curl -sS https://raw.githubusercontent.com/aws/aws-fpga/f2/hdk/common/shell_stable/build/scripts/build_all.tcl`
   (278 righe), `grep -n DEVICE_TYPE` → `144:set DEVICE_TYPE "xcvu47p-fsvh2892-2-e"`. La riga 144 citata in cima a
   `RISULTATI-A4-A2.md` (r. 12-13) è giusta. Nel nome della parte, `-2-e` è il -2E: un -2L sarebbe `-2L` o `-2LV`
   (nota 1 della tab. 21).
4. **BASSO 1 del giro 6 (revisore esterno), corretto.** `RISULTATI-A4-A2.md` r. 109-110: "versione E" è sparito
   (`grep -rn "versione E" docs/rtl-fpga`: nessuna riga) e c'è "-2E: grado -2 a 0,85 V, E = temperatura 'extended'
   (DS923 tab. 2 e 21; ...)". È quello che chiedeva il revisore esterno.
5. **Nessun numero cambiato:** `git diff 69b65b8..91e09dc` sui due documenti tocca solo r. 28-32 di `N4-MEMORIA.md` e
   r. 109-110 e la riga 6 della tabella "Revisione" di `RISULTATI-A4-A2.md`. 318 / 368 MHz restano uguali in tutti e
   due i documenti (`grep -rn "368 MHz\|318 MHz" docs --include=*.md`, fuori da `gstack/`: `N4-MEMORIA.md` r. 31 e 71,
   `RISULTATI-A4-A2.md` r. 112-113 e 129, tutti coerenti).
6. **Riga 6 della tabella "Revisione" (r. 146):** esiti e rilievi coincidono con i due rapporti del giro 6
   (`16-review-a4-a2-giro6.md` "CRITICO 0, ALTO 0, MEDIO 0, BASSO 1"; `revisore-esterno-a4-a2-giro6.md` "PULITO (0
   CRITICO, 0 ALTO, 0 MEDIO, 1 BASSO)"); le correzioni scritte sono quelle del diff.
7. **I due rapporti del giro 6 aggiunti nel commit:** controllate a campione le affermazioni verificabili. `git diff
   --numstat 68ac0b6..69b65b8`: 313 righe in 4 file (il rapporto dice "4 file, 313 righe": giusto). La sezione in
   cima di `N4-MEMORIA.md` al commit `69b65b8` (r. 17-35) non aveva DS923, HDK, MHz né F2 (`grep -ci`: 0, come dice il
   rapporto). Le citazioni di `contratti/ISA.md` r. 52-53, 60, 65-67, 117-119 e 123-125 corrispondono al file.
   `RISULTATI-A4-A2.md` r. 109 al commit `69b65b8` diceva "grado -2, versione E" (come cita il revisore esterno).

## Specialisti (fatti in linea, senza sottoagenti)

| Specialista | Esito |
| --- | --- |
| security | Nessun rilievo: solo Markdown. `git diff 69b65b8..91e09dc \| grep -iE "api[_-]?key\|token\|secret\|password\|BEGIN .*PRIVATE"`: una sola riga, quella del rapporto del giro 6 che cita lo stesso comando. Nessun segreto. |
| data-migration | Non applicabile (nessuno schema o dato). |
| api-contract | Il "contratto" qui è `ISA.md`: non toccato; le citazioni nei rapporti sono giuste (controllo 7). |
| design | Non applicabile (nessuna interfaccia). |
| performance | I tetti di frequenza: controlli 2-3 e 5. Nessun rilievo. |
| state-machines | `SCOPE_STATE_MACHINE=false`; nessuna macchina a stati nel diff. |
| testing | Nessun programma cambiato; le fonti sono state rilette (controlli 2-3). |
| maintainability | Nessun rilievo (vedi "Osservazioni" sotto, non contata). |
| simplification | Nessun rilievo. |
| cross-cutting | Nessun rilievo: le due righe nuove sono coerenti fra loro e con il resto (controllo 5). |

## Audit dei casi limite (in linea)

- La -2LE può stare anche a 0,85 V (tab. 21): non cambia nulla, F2 è -2E (controllo 3).
- La colonna 0,85 V della tab. 33 vale per -2E e -2I e -2LE a 0,85 V: F2 è -2E, quindi 737 e 637 MHz.
- Rete dei clock: DS923 tab. 37, "FMAX Maximum frequency of a global clock tree (BUFG) 891 775 667 725 MHz": 775 MHz
  per -2 a 0,85 V, sopra i 737 MHz del BRAM; non è un tetto più basso.
- `EDGE-CASE AUDIT (inline): NO FINDINGS`.

## Osservazioni (non contate: nessun errore provato)

- La sezione in cima di `RISULTATI-A4-A2.md` (r. 11-13) cita fra i RIPORTATO "AMD DS923 tab. 33" ma non le tab. 2 e
  21, che la riga nuova r. 110 usa per "-2E = 0,85 V". Non è un errore: nessun numero è cambiato (318 / 368 restano),
  la fonte è scritta accanto alla frase, e la sezione in cima copre già "grado -2 della VU47P di AWS F2". Si può
  aggiungere "tab. 2 e 21" alla stessa riga, se si vuole.

## Scope Check

```
Scope Check: CLEAN
Intent: correggere i due BASSO del giro 6 (fonte ed etichetta del tetto di 368 MHz in cima a N4-MEMORIA.md; "versione E" → -2E spiegato) e salvare i rapporti del giro 6
Plan: nessun piano legato (fonte: messaggio del commit 91e09dc e rapporti del giro 6)
Delivered: riga STIMATO in cima a N4-MEMORIA.md con fonti; -2E spiegato in RISULTATI-A4-A2.md r. 109-110; riga 6 della tabella "Revisione"; i due rapporti del giro 6
Plan items: 4 DONE, 0 PARTIAL, 0 NOT DONE
Diff read: full (4 file, 5 blocchi)
Undeclared behavior changes: none
```

## Rilievi (con prova)

Nessuno. CRITICO 0, ALTO 0, MEDIO 0, BASSO 0.

## Riepilogo nel formato gstack

```
PR type: docs-only
Pre-Landing Review: No issues found.
Gate edits: none detected (0 listed, 0 read; patterns: RH-1,RH-3,RH-4,RH-12,RH-13,RH-14,RH-15,RH-16; unlisted idioms: none)
EDGE-CASE AUDIT (inline): NO FINDINGS
Codex: not installed; outside coverage unavailable (il revisore esterno è un passo a parte, non fatto qui come chiesto)
Specialisti: 10 selezionati, applicati in linea (strumento Agent non disponibile in questa istanza): registro gstack completed:false per questo motivo
```
