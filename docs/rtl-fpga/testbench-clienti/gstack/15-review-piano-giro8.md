# Review gstack del piano v4, giro 8 (17/12/2026)

## Cosa ha verificato / cosa NON ha verificato
- Verificato: i quattro cambi di `git diff 83ef030 HEAD -- docs/rtl-fpga/PIANO-v4.md` (commit 03282da), riga per riga,
  contro `docs/rtl-fpga/contratti/ISA.md`, `lab/rtl-fpga/fase2/motore/modello_rif.py` e il resto del piano
  (sezioni 1, 3, 5, 5b, 7, 9). Prove eseguite, risultati in `/tmp/rev8/`.
- NON verificato: i numeri in euro del piano (non toccati da questo diff); le parti del piano fuori dai quattro cambi,
  se non per la coerenza con essi.

## Skill e modo
- Skill: gstack `review` 1.111.7.0 (`~/.claude/skills/gstack/review/SKILL.md`, letta per intero con le sezioni
  preamble, plan-completion, checklist, blocker-gate, full-workflow, review-army, edge-case-audit, shared-code-reuse,
  QA exploratory e scope). Modo "full review" con `--all-specialists`: `gstack-review-precision select
  --all-specialists` ha scelto 10 specialisti (security, data-migration, api-contract, design, performance,
  state-machines, testing, maintainability, simplification, cross-cutting).
- Aggiornamento di gstack (1.112.1.0 disponibile) e domanda sulla telemetria: saltati, per istruzione (non
  aggiornare, non cambiare configurazioni). Deciso da Claude, da rivedere.
- **Limite dichiarato:** in questa sessione non c'è lo strumento per lanciare sotto-agenti e `claude -p` risponde
  "Claude Code isn't signed in inside this container". Quindi i 10 specialisti e l'audit dei casi limite sono stati
  applicati in linea da me, leggendo le loro liste, e non da istanze separate. Codex non è installato
  (`CODEX_MODE: not_installed`): voce esterna della skill non disponibile. Il revisore esterno (altra istanza di
  Claude, regola di CLAUDE.md) non l'ho potuto lanciare da qui: va lanciato da chi mi ha chiamato.

## Passi della skill
- Base: 83ef030 (indicata dal compito). Diff del bersaglio: 1 file, 3 blocchi, 8 righe. Il diff della base comprende
  anche `gstack/14-review-piano-giro7.md` (rapporto del giro 7): fuori bersaglio, non rivisto.
- Tipo di PR: docs-only. Categorie della checklist che girano su docs-only: Gate Integrity, Shell Injection,
  Completeness Gaps, Distribution & CI/CD, Repo Conventions. Not applicable (PR type: docs-only): SQL & Data Safety,
  Race Conditions, LLM Output Trust Boundary, Enum Completeness, Async/Sync, Column Names, LLM Prompt, Time Window,
  Timing Tests, Keyboard Loops, Type Coercion, View/Frontend.
- Scope Check: CLEAN. Intento (messaggio del commit e compito): correggere i bassi del giro 7. Consegnato: i quattro
  cambi descritti. Diff read: full (1 file, 3 blocchi). Undeclared behavior changes: none. Nessun piano gstack legato
  al ramo; nessun TODOS.md.
- Gate edits: none detected (0 listed, 0 read; patterns: RH-1,RH-3,RH-4,RH-12,RH-13,RH-14,RH-15,RH-16).
- Banned terms: none. Approval classes: non controllate (base `origin/83ef030` non risolvibile dallo strumento).
- Segreti nel diff: nessuno (ricerca di key/token/secret/AKIA/password).
- Tabelle Markdown: le righe 393-396 hanno 4 barre ciascuna, la riga cambiata non rompe la tabella.

## Controllo delle quattro frasi
1. **Riga 395, riferimento per la versione intera.** Il testo ora dice: `isa` = 2, "ISA.md r. 5 e r. 175, e
   `modello_rif.py` r. 59 accetta solo interi". Prova:
   - ISA.md r. 5: "ogni cambio alza la versione (`isa` nel JSON del programma)". Giusto.
   - ISA.md r. 175: "`NOME.fnxp.json`: `isa` (= 1), ...". Giusto (prima il piano citava una riga sbagliata).
   - `modello_rif.py` r. 59: `if type(doc.get('isa')) is not int or doc['isa'] != 1:`. Prova in
     `/tmp/rev8/probe-isa.txt`: 2, 2.0, '2', True e 3 sono tutti rifiutati con ErroreModello; 1 passa il controllo
     della versione. Il controllo è anche coperto dalle prove: `test/test_modello.py` r. 391 (`isa` = 2 rifiutato),
     `test/test_guasti.py` r. 95 (guasto "isa booleano accettato"); `python3 test/test_modello.py`: 27 prove passate
     (`/tmp/rev8/test-modello.txt`). La frase è giusta.
2. **Tolto `isa` = 3 per lo scambio sovrapposto.** Ora "prende il numero dopo". Nessun altro punto del repo (docs e lab,
   esclusi i rapporti gstack) scrive `isa` = 3 o `isa = 3`. Giusto e coerente con la riga 398 ("da stimare con l'ISA
   v2").
3. **Sezione 7, elenco sotto la tabella.** Aggiunte "nel piano B della 5b, le licenze del simulatore commerciale (non
   stimate)". Prova: sezione 5b (righe 497-499) dice che con il simulatore commerciale "le licenze in un servizio cloud
   sono NON VERIFICATE e ogni passo che costa si chiede prima a Mirco"; la 5b è un'aggiunta del 17/12 (titolo r. 479).
   Le altre tre voci dell'elenco esistono: piano B della parte 2 (r. 403, "14,50-29 €", quindi "fino a 29,00 €"),
   prove su FPGA della 5b (tabella UVM, "0-4 h ... da chiedere con la 5b"), ore in più di C6 (r. 457). Giusto.
4. **Sezione 9 voce 7.** Aggiunte "le voci a pagamento delle aggiunte del 17/12 fuori dal tetto (sezione 7, sotto la
   tabella)". Il rimando porta all'elenco del punto 3; la sezione 1 (r. 21-22) rimanda allo stesso posto. Giusto.

## Specialisti (in linea, vedi limite sopra)
- security, data-migration, api-contract, performance, state-machines, design: nessun soggetto nel diff (testo di
  piano, nessun codice, schema, rotta o interfaccia). NO FINDINGS.
- testing: nessun codice cambiato; il controllo citato nel piano è coperto dalle prove esistenti (punto 1). NO FINDINGS.
- maintainability: i rimandi a numeri di riga (r. 5, r. 175, r. 59) si spostano se quei file cambiano. È lo stile
  già usato nel piano; oggi sono giusti. Nota, non un errore.
- simplification: niente da togliere. Simplification: lean already — nothing to cut.
- cross-cutting: la riga 403 (sezione 3) dice "Restano fuori dal tetto ... anche le prove su FPGA della fase 5b e le ore
  in più di C6" senza le licenze del piano B della 5b. La frase usa "anche" e non si presenta come elenco completo;
  l'elenco completo è quello della sezione 7, a cui rimandano le sezioni 1 e 9. Nota, non un errore provato.

## EDGE-CASE AUDIT (inline): NO FINDINGS
Casi guardati: un lettore che segue il rimando di r. 395 trova davvero le frasi citate (sì, punto 1); un valore `isa`
non intero passerebbe il modello (no, prova); una voce a pagamento delle aggiunte del 17/12 resta senza un sì a parte
(no: sezione 7 le elenca, sezione 9 voce 7 le copre, la parte 2 del piano B è anche voce della riserva).

## QA esplorativa
Diff non di comportamento (solo testo del piano): QA di prodotto non applicabile. Prove funzionali sui fatti citati:
2 (sonda sul controllo di `isa`, prove di `test_modello.py`), entrambe passate.

## Rilievi
Pre-Landing Review: No issues found.
- CRITICO: 0. ALTO: 0. MEDIO: 0. BASSO: 0.
- Note senza prova di errore (non contano): rimandi a numeri di riga che possono spostarsi; elenco "anche" della r. 403
  più corto di quello della sezione 7.

## Esito
**PULITO** (zero errori critici o alti provati, nessun medio o basso provato). Record salvati con `gstack-review-log`
(review: clean, completed; edge-case-audit: clean, in-host, outside_status unavailable).
Resta da fare da chi mi ha chiamato: il revisore esterno indipendente (altra istanza di Claude), che da qui non ho
potuto lanciare.
