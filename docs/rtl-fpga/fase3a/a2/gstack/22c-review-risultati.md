# 22c: gstack `review` (full review, `--all-specialists`) sulla correzione del giro 8 di RISULTATI-A2.md (22/12/2026)

Revisore indipendente (un'altra istanza di Claude). Diff: `git diff 2e95c389 702b2a08 --`
`docs/rtl-fpga/fase3a/a2/RISULTATI-A2.md` (1 riga, 1 cifra: `+3,4 %` → `+3,5 %`, r. 104). HEAD = 702b2a08, ramo
`claude/agenti`. Ho letto `21b` e `21c` per sapere cosa andava corretto. Non ho letto gli altri file `gstack/` con
numero 20 o più (`20-*`, `22b`, non tracciato).

**Esito: PULITO.** Rilievi: CRITICO 0, ALTO 0, MEDIO 0, BASSO 0.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (comandi eseguiti su questa macchina; nessun file temporaneo serviva):**
  - il numero cambiato: rumore d'ordine di oggi a k 80 = massimo su minimo dei VCPL di a0, a1, a2 della divisione (a),
    in 3 modi indipendenti: (1) Python in float, (2) Python in `Decimal`, (3) awk sul file
    `lab/rtl-fpga/fase3a/risultati/a2-ingresso-verdetto.txt`; più la fonte grezza
    `risultati/a2-misura/oggi-k80-a-{a0,a1,a2}.txt` (riga `vcpl`), che dà gli stessi 6084, 6294, 6123;
  - gli altri 3 numeri della stessa parentesi (A2 k 80, A2 k 96, oggi k 96), con gli stessi 3 modi;
  - il modo di arrotondare: tutti e 4 a una cifra decimale con arrotondamento normale (nessuno è un caso a metà);
  - che il diff cambia un solo carattere (`git diff --word-diff-regex=.`: `-4` `+5`), senza spazi sbagliati
    (`git diff --check`: rc 0) e senza segreti (grep key/token/secret/password/chiave privata: niente);
  - che nei documenti `docs/rtl-fpga` (fuori da `a2/gstack/`) non resta il vecchio `+3,4 %` per questo rumore
    (`git grep`): le altre citazioni (r. 168 e 185, "6.084-6.294") tornano con i dati;
  - che il file dei dati non è cambiato fra 2e95c389 e 702b2a08 (`git diff --stat` vuoto; ultimo commit 2996a840);
  - strumenti della skill: `gstack-skill-start`, `gstack-review-log --start` (review ed edge-case-audit) e `--finish`,
    `gstack-review-precision select --all-specialists --markers`, `gstack-gate-diff 2e95c389`,
    `gstack-banned-terms check` (none), `gstack-codex-probe preflight` (`CODEX_MODE: not_installed`),
    `gstack-outside-voice runners` (nessuno disponibile), `gstack-learnings-search`, `gstack-specialist-stats`,
    `gstack-review-bots fetch` (skip: gh non autenticato).
- **NON verificato:**
  - le misure in sé (le compilazioni che danno i VCPL) e il resto di RISULTATI-A2.md fuori dalla parentesi;
  - gli altri file del commit 702b2a08 (P9, `CL.md`, banco, host): fuori dalla domanda. Gli strumenti della skill
    li vedono perché lavorano su tutto `2e95c389..702b2a08`;
  - `gstack-approval-classes check`: non ha controllato niente (cerca `origin/2e95c389`, che non esiste; nel repo
    non c'è `.gstack/approval-classes.json`);
  - specialisti e audit dei casi limite come sotto-agenti: in questa sessione non c'è lo strumento Agent. Li ho
    applicati io (sotto); il revisore esterno della skill (Codex) non è installato.

## Il conto

Dati (`a2-ingresso-verdetto.txt`, divisione `a`, colonna VCPL):

| circuito, k | a0 | a1 | a2 | max / min | % | scritto |
| --- | --- | --- | --- | --- | --- | --- |
| A2, 80 | 5266 | 4980 | 5763 | 5763 / 4980 = 1,157229 | 15,7229 → 15,7 | +15,7 % |
| A2, 96 | 4605 | 5040 | 4450 | 5040 / 4450 = 1,132584 | 13,2584 → 13,3 | +13,3 % |
| oggi, 80 | 6084 | 6294 | 6123 | 6294 / 6084 = 1,034517 | **3,4517 → 3,5** | **+3,5 %** |
| oggi, 96 | 5135 | 5846 | 5888 | 5888 / 5135 = 1,146641 | 14,6641 → 14,7 | +14,7 % |

Comandi e risultati:

```
$ python3 -c "...max(v)/min(v)*100-100; round(r,1); Decimal..."
('A2', 80) 5763 4980 15.722891566265048 15.7 15.7228915662650602409638554
('oggi', 96) 5888 5135 14.664070107108088 14.7 14.6640701071080817916260954
('A2', 96) 5040 4450 13.258426966292134 13.3 13.2584269662921348314606742
('oggi', 80) 6294 6084 3.451676528599606 3.5 3.4516765285996055226824458
$ awk '$3=="a"{...max/min...}' risultati/a2-ingresso-verdetto.txt
oggi_80 max=6294 min=6084 3.4517   A2_80 max=5763 min=4980 15.7229
oggi_96 max=5888 min=5135 14.6641  A2_96 max=5040 min=4450 13.2584
$ grep -m1 vcpl risultati/a2-misura/oggi-k80-a-{a0,a1,a2}.txt
a0 vcpl 6084 / a1 vcpl 6294 / a2 vcpl 6123
```

Stesso modo di arrotondare per tutti e 4: con il troncamento A2 k 96 e oggi k 96 sarebbero 13,2 e 14,6, non 13,3 e
14,7 come scritto; quindi il testo arrotonda, e 3,4517 arrotondato è 3,5. Il vecchio 3,4 era l'unico troncato
(lo stesso rilievo BASSO di `21b`), ora è corretto.

## Come è andata la skill

- **Skill:** gstack (router) → `review`, completa: `review/SKILL.md`, `sections/preamble.md`, `plan-completion.md`,
  `checklist.md`, `references/blocker-gate.md`, `secondary-flows.md`, `specialist-dispatch.md`,
  `greptile-triage.md`, `full-workflow.md`, `review-army.md` e i 10 file degli specialisti, `edge-case-audit.md`,
  `shared-code-reuse.md`, QA `sections/scope.md` ed `exploratory.md`.
  - Aggiornamento di gstack, telemetria, domanda sulle "learnings fra progetti": saltati, sono impostazioni
    dell'account e io sono un sotto-agente senza utente (deciso da Claude, da rivedere).
- **Passo 1.5 (scopo):** nessun piano legato al ramo (`Plan completion audit: not run`). Intento dal commit
  ("arrotondamento 3,5 %") e da `21b` (r. 103 "+3,4 %" → "+3,5 %"). `Scope Check: CLEAN`; Diff read: full
  (1 file, 1 hunk); Undeclared behavior changes: none.
- **Tipo di diff (checklist):** `PR type: docs-only` (per la parte chiesta). Gate Integrity: `GATE_SUMMARY: listed=4
  eligible=1 inspected=1 unread=0` — l'unico hunk letto è in `lab/rtl-fpga/fase3/banco/test_cl.py`, fuori dalla
  domanda; nel file chiesto nessun gate. Shell Injection, Completeness Gaps, Distribution & CI/CD, Repo Conventions:
  niente. `Not applicable (PR type: docs-only): SQL & Data Safety, Race Conditions, LLM Output Trust Boundary, Enum
  Completeness, Async/Sync, Column/Field, LLM Prompt, Time Window, Timing Tests, Keyboard Loops, Type Coercion,
  View/Frontend`.
- **Specialisti (Review Army):** `select --all-specialists` ha dato "Dispatching 10 specialists: security,
  data-migration, api-contract, design, performance, state-machines, testing, maintainability, simplification,
  cross-cutting" (calcolato su tutto il commit, 762 righe). Senza lo strumento Agent li ho applicati io sulla riga
  chiesta: tutti `NO FINDINGS` (niente codice, autenticazione, schema, API, interfaccia, macchine a stati, test).
  Testing: nessuna prova automatica confronta il testo con i dati; non è un difetto del diff. Quality score 10,0.
- **QA esplorativa (4.7):** non applicabile come prova di comportamento (diff solo di testo, nessun comportamento);
  al suo posto il ricalcolo sopra, che è la prova della domanda.
- **Audit dei casi limite (4.8):** in linea. `EDGE-CASE AUDIT (inline): NO FINDINGS` — nessun caso a metà
  nell'arrotondamento, nessun altro punto del documento che usi il vecchio 3,4, la conclusione "s3 regge 1 su 4
  (1,03 contro 0,99)" non cambia (21b l'aveva già fatta con 1,03452).
- **Revisore esterno della skill:** `CODEX_MODE: not_installed`; `gstack-outside-voice runners` non ha runner
  disponibili. Copertura esterna della skill mancante; il revisore indipendente di questo giro sono io.
- **Shared-code (5.0):** nessuna proposta (niente codice).
- Registri: `gstack-review-log` review `clean`, edge-case-audit `clean` (`outside_status: unavailable`).

```
Pre-Landing Review: No issues found.
Gate edits: none detected nel file chiesto (sul commit intero: 4 listed, 1 read, 0 findings; hunk in test_cl.py fuori
domanda; patterns: RH-1,RH-3,RH-4,RH-12,RH-13,RH-14,RH-15,RH-16; unlisted idioms: c,cpp)
```

## Rilievi

- **Confermati:** il numero cambiato è giusto (6294 / 6084 = 1,034517 → +3,5 %); gli altri 3 della parentesi
  (+15,7 %, +13,3 %, +14,7 %) sono arrotondati allo stesso modo e tornano con i dati.
- **Corretti:** nessuno da fare in questo giro (il BASSO di `21b` è stato corretto da 702b2a08).
- **Aperti:** nessuno.

## Esito

**PULITO**: zero CRITICO, zero ALTO, zero MEDIO, zero BASSO provati.
