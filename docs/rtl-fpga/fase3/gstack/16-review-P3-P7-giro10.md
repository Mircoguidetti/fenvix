# gstack `review`, P3-P7 (correzione dopo il giro 9), giro 10 (22/12/2026)

Bersaglio: `git diff 132005c5 3e7b5e67 -- lab/rtl-fpga/fase3 docs/rtl-fpga/fase3/P3-P7-core-rtl.md` (commit
`fe20f8a4` e `3e7b5e67`, ramo `claude/agenti`): una riga nuova in `lab/rtl-fpga/fase3/banco/test_guasti_rtl.py`
(r. 161, il guasto "host: avvio letto come VCPL solo a motore fermo") e il testo di
`docs/rtl-fpga/fase3/P3-P7-core-rtl.md` (r. 61, 104, 129, 176, 179-184). I due rapporti del giro 9 li ho letti, non
sono il bersaglio.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (MISURATO, questa macchina, Verilator della macchina, 4 core, 22/12; un altro revisore girava in
  parallelo; copie, programmi e log in `/tmp/gstack-p8-giro10/`, mai `banco/costruito/` del repo):**
  - lettura del diff riga per riga, contro il RTL (`fnx_macchina.sv` r. 53-89 e 125-148), contro
    `prova_porta_della_macchina` di `test_n1.py` (r. 237-365) e `prepara`/`prove`/`main` di `test_guasti_rtl.py`,
    contro i due rapporti del giro 9;
  - nel tratto `132005c5..3e7b5e67` cambiano solo `test_guasti_rtl.py` (1 riga) e i documenti: niente RTL, niente
    `test_n1.py`, `banco.cpp`, `rtl.py`, modello, `n4-memoria`, `docs/rtl-fpga/contratti` (`git diff --stat`); dopo
    `3e7b5e67` fino a HEAD niente cambia in `lab/rtl-fpga`; i file del repo sono uguali al commit (`diff` vuoto);
  - copia del commit (`git archive 3e7b5e67` di `lab/rtl-fpga` e `docs/rtl-fpga` in `repo/`), e una seconda copia
    uguale tranne che senza la riga 365 di `test_n1.py` (`senza365/`, `diff` = solo quella riga);
  - il guasto nuovo con `test_guasti_rtl.py --solo 'avvio letto come VCPL solo a motore fermo'` su tutte e due le
    copie (prove intere: 40 programmi 3 × 3, i 4 larghi, tutte le 10 prove di `test_n1.py`);
  - due sonde piccole (`prog/sonda.py`, catture QA 001 e 002 in `/tmp/gstack-p8-giro10/qa/`): `avvio` letto a motore
    fermo, in preparazione e in corsa, sul RTL del commit e con il guasto;
  - i numeri del documento contro i log dell'autore (`/tmp/giro9/guasti_*.log`, `/tmp/giro9/n1.log`,
    `/tmp/giro10/guasto_nuovo.log`), con un programma Python (voci di `GUASTI`, nomi nei log, tempi, `RuntimeError`).
- **NON verificato:** non ho rifatto i 111 guasti di prima (circa un'ora in 3 processi): per loro ho letto i log
  dell'autore; il commit non cambia niente di quello che usano (sopra), quindi vale il risultato del giro 9. Non
  rifatti `test_caso.py`, `test_dirette.py`, i chip veri: non toccati dal commit. Sintesi e FPGA vera: nessuno può
  oggi.

## Skill e revisore

- Skill: gstack `review` (`~/.claude/skills/gstack/review/SKILL.md` **v1.0.0**, preambolo `45dd687aefbf`), modalità
  "full review" con `--all-specialists`, letta ed eseguita per intero: SKILL.md, preambolo, `plan-completion.md`,
  `full-workflow.md`, `checklist.md`, `references/blocker-gate.md`, `secondary-flows.md`, `specialist-dispatch.md`,
  `review-army.md`, `edge-case-audit.md`, `shared-code-reuse.md`, le liste degli specialisti (`testing`,
  `state-machines`, `cross-cutting`, `maintainability`, `simplification`, `security`, `api-contract`,
  `data-migration`, `performance`, `design-checklist.md`), QA `exploratory.md`, `scope.md`, `system-functional.md`.
- Chi: un'istanza di Claude (Opus 5.5) che ha ricevuto i file e le domande. Nessun file del repo cambiato tranne
  questo rapporto; niente commit né push.
- **Specialisti non lanciati come agenti separati:** in questa sessione non c'è lo strumento Agent. Lo strumento della
  skill dice "Dispatching 10 specialists: security, data-migration, api-contract, design, performance, state-machines,
  testing, maintainability, simplification, cross-cutting." (`gstack-review-precision select --all-specialists`); li
  ho fatti io, uno per uno, nello stesso filo (tabella "Come è girata la skill"). Anche la verifica dei casi limite
  (Step 4.8) è nello stesso filo. Codex non è installato (`CODEX_MODE: not_installed`): la seconda voce della skill
  manca; il revisore esterno lo lancia chi mi ha lanciato.

## Esito

**PULITO: 0 CRITICO, 0 ALTO, 0 MEDIO, 0 BASSO** provati.

La correzione chiude il rilievo del giro 9: il guasto nuovo è proprio quello che i due revisori del giro 9 chiedevano
(`y3`/`z1`, stessa riga di Verilog), lo prende la riga 365 di `test_n1.py` e **nessun'altra**: tolta solo quella
riga, tutte le prove passano con il guasto dentro (NON PRESO). Numeri e frasi cambiati sono veri.

## Domanda 1: la correzione chiude il rilievo del giro 9? Sì

| Rilievo del giro 9 (gstack BASSO 1, esterno BASSO 1) | Correzione | Prova |
| --- | --- | --- |
| la riga nuova `test_n1.py` r. 365 (`avvio` letto 0 a motore fermo) non aveva un guasto nella lista: "avvio letto come VCPL" lo prende già r. 307 in corsa | `test_guasti_rtl.py` r. 161: `'host: avvio letto come VCPL solo a motore fermo': (M, "default: q_reg <= '0;", "4'd1: q_reg <= occupato ? 64'b0 : {32'b0, vcpl};\n      default: q_reg <= '0;")` | è lettera per lettera il `y3` del gstack del giro 9 e lo `z1` dell'esterno (`15-review-P3-P7-giro9.md`, `revisore-esterno-P3-P7-giro9.md`, "Come si sistema"); preso (domanda 2) |
| il testo diceva "3 guasti nuovi" per "qualsiasi valore" e "letto 0" | `P3-P7` r. 176: "2 guasti nuovi (...) per la scrittura; per "letto 0 a motore fermo" il guasto "avvio letto come VCPL solo a motore fermo" (aggiunto dopo il giro 9: "avvio letto come VCPL" lo prendeva già la lettura in corsa)" | vero (domanda 3) |

Se qualcuno togliesse la r. 365, ora la lista lo vedrebbe: 111/112 invece di 112/112 (prova sotto).

## Domanda 2: il guasto nuovo prova quello che il documento dice? Sì

1. **Lo prende la riga che il documento indica.** Sulla copia del commit:

   ```text
   log/nuovo_commit.log:
   senza guasti: tutte le prove passano
   preso     host: avvio letto come VCPL solo a motore fermo  (AssertionError: ('avvio letto a motore fermo', 0))
   test_guasti_rtl: 1 guasti, 1 presi, 0 non presi [] (540 s)
   ```

   Il messaggio è quello di `test_n1.py` r. 365 (`assert m.leggi_host(0, A_AVVIO) == 0, ('avvio letto a motore
   fermo', d)`), al primo valore (`d` = 0). Uguale al log dell'autore `/tmp/giro10/guasto_nuovo.log` (lì 295 s; da me
   540 s perché giravano 4 processi su 4 core).
2. **Non lo prendeva già un'altra riga.** Sulla copia senza la r. 365 (unica differenza):

   ```text
   log/nuovo_senza365.log:
   senza guasti: tutte le prove passano
   NON PRESO host: avvio letto come VCPL solo a motore fermo
   test_guasti_rtl: 1 guasti, 0 presi, 1 non presi ['host: avvio letto come VCPL solo a motore fermo'] (566 s)
   ```

   Quindi nessuna delle altre prove (40 programmi a caso, i 4 larghi, le altre 9 prove di `test_n1.py` e il resto di
   `prova_porta_della_macchina`, compresi i giri `casi` in preparazione e in corsa di r. 296-307) lo vede: solo la
   r. 365.
3. **Il guasto agisce dove dice, e solo lì** (sonde, catture QA 001 e 002, VCPL 26):

   ```text
   001 commit: {'avvio_fermo': 0,  'avvio_prep_q1': 0, 'err_q1': 0, 'avvio_corsa_q8': 0, 'err_q8': 0, 'avvio_fermo_dopo': 0}
   002 guasto: {'avvio_fermo': 26, 'avvio_prep_q1': 0, 'err_q1': 0, 'avvio_corsa_q8': 0, 'err_q8': 0, 'avvio_fermo_dopo': 26}
   ```

   Con il guasto la lettura in preparazione e in corsa resta 0 (è `occupato ? 64'b0 : ...`, `occupato = stato !=
   FERMO`, `fnx_macchina.sv` r. 55): per questo i `casi` di r. 296-307 non lo vedono e il vecchio guasto "avvio letto
   come VCPL" sì. Il guasto si applica una sola volta (`prepara` si ferma se la riga sostituita compare un numero di
   volte diverso da 1; qui ha compilato e girato).

## Domanda 3: le frasi e i numeri cambiati sono veri? Sì

| Voce (`P3-P7-core-rtl.md`) | Documento | Mio |
| --- | --- | --- |
| r. 61 | "112 guasti" | `GUASTI` ha 112 voci, nessuna doppia (contate da Python sulla copia) |
| r. 61 | "112 presi: 111 in 3.284 + 3.344 + 3.492 s (`/tmp/giro9/`)" | log del giro 9: 37 + 37 + 37 presi, 0 non presi, 3.284, 3.344, 3.492 s; 0 presi per `RuntimeError`; i 111 nomi dei log + il nome del log del giro 10 sono esattamente le 112 voci (nessuna manca, nessuna in più) |
| r. 61 | "più quello aggiunto dopo il giro 9 in 295 s (`/tmp/giro10/`)" | `/tmp/giro10/guasto_nuovo.log`: "1 guasti, 1 presi, 0 non presi [] (295 s)"; rifatto da me: preso |
| r. 61 | i 111 di prima valgono ancora | nel tratto del bersaglio cambia solo la riga nuova di `GUASTI` (un'aggiunta al dizionario): RTL, `test_n1.py`, `banco.cpp`, `rtl.py`, modello, banco N4 e `isa.csv` uguali (`git diff --stat`) |
| r. 104 | giro 9: 0/0/0/1 e 0/0/0/1, "PULITO tutti e due; lo stesso basso" | uguale ai due rapporti del giro 9 (stesso rilievo: guasto della lista preso da r. 307) |
| r. 129 | "dopo il giro 9 (`/tmp/giro10/`: il guasto nuovo preso; il resto non cambia)" | vero: log del giro 10; `test_n1.py` non è cambiato e passa sul commit ("senza guasti: tutte le prove passano" in tutte e due le mie corse) |
| r. 176 | "2 guasti nuovi ("avvio solo con il bit 0 a 1", "avvio solo con il valore 1") per la scrittura" | vero: tutti e due presi da `('avvio con il valore', 0)` (log del giro 9) |
| r. 176 | "avvio letto come VCPL" lo prendeva già la lettura in corsa | vero: preso da `('scrittura a motore non fermo: valore', '0x80000001', 8, 40)` (log del giro 9): `q` = 8 è in corsa, r. 307 |
| r. 184 | "la riga nuova ... non era provata da nessun guasto, e il testo diceva "3 guasti nuovi"" | vero: nessun log del giro 9 ha "avvio letto a motore fermo" (lo dicono e lo mostrano tutti e due i rapporti); il testo di prima, `git show 132005c5:docs/rtl-fpga/fase3/P3-P7-core-rtl.md`, diceva "3 guasti nuovi" |
| r. 184 | "preso con `('avvio letto a motore fermo', 0)` (`/tmp/giro10/guasto_nuovo.log`, MISURATO)" | vero (log e mia corsa) |

## Rilievi (provati)

Nessuno.

## Note (non rilievi: nessuna frase falsa, nessun errore provato)

- `P3-P7` r. 176 dice "2 guasti nuovi" per la scrittura e cita "avvio letto come VCPL" solo fra parentesi: la
  correzione del giro 8 di guasti ne aveva aggiunti 3, e il terzo è ancora nella lista (r. 160). La frase è vera
  (dice quali guasti provano la riga), ma chi somma la tabella per arrivare a 112 deve contare anche quello.
- Il guasto nuovo si vede solo se VCPL non è 0 al momento della lettura: nell'ultima macchina di
  `prova_porta_della_macchina` VCPL non è 0 (il guasto è preso), quindi oggi va bene.
- Restano le note del giro 9, che il bersaglio non tocca: valori di `avvio` tutti sotto i 16 bit (z3 dell'esterno),
  programma scritto in corsa non provato (z5), cicli `while` senza limite, `RuntimeError` contato come preso (0 nei
  log).

## Come è girata la skill

| Passo | Cosa è successo |
| --- | --- |
| Preambolo | `gstack-skill-start`: `SKILL_START_PROTO: 1`, `SESSION_KIND: interactive` (ma sono un sotto-agente senza utente: dove la skill chiede, ho preso la raccomandazione per le sessioni senza utente), `TELEMETRY: off`, nessun blocco di istruzioni. |
| Step 0-1 | Ramo `claude/agenti`, HEAD `3e7b5e67`. Base = `132005c5` (dal compito, senza PR). `gstack-review-log --start review` e `--start edge-case-audit` fatti. `contributor-mode`: spento (autore non classificabile). `gstack-review-precision select` sulla base dà 5.942 righe perché il tratto contiene anche lavori di altri thread (`fase3a`, `g0-u0`): il bersaglio sono 2 file, 14 righe (`select --paths ... --all-specialists`: `PR_TYPE: mixed`). |
| Step 1.5 | Nessun piano legato al ramo e nessun file in `docs/designs/`: "Plan completion audit: not run (no plan is bound to this branch and no docs/designs/ file matches)". Fonti di riserva: i messaggi dei 2 commit e i due rapporti del giro 9. PLAN COMPLETION: 2 voci (guasto per r. 365; testo corretto), 2 DONE. Scope Check: **CLEAN**; `Diff read: full` (2 file, 5 hunk); cambi di comportamento non dichiarati: nessuno. Nessun `TODOS.md`. |
| Step 2 / 2.5 | `checklist.md` (PR type: mixed, tutte le categorie), `blocker-gate.md`, `specialist-dispatch.md`, `secondary-flows.md` letti. Nessuna PR: niente commenti di bot. |
| Step 3.5 | Gate scan: `GATE_SUMMARY: listed=1 eligible=0 inspected=0 unread=0 tagged={}`: l'unico hunk di prova aggiunge una riga, nessun controllo tolto o allentato. `banned-terms`: nessuna lista. `approval-classes`: non leggibile (base non su `origin`), nessuna classe dichiarata. `slop:diff`: non c'è. |
| Step 3.6 | 2 lezioni caricate (costo della lettura N1, modello veloce): nessuna tocca il diff. Aside non c'è (`NEEDS_ASIDE`); ricerche web non servivano (nessuna libreria o API da scegliere). |
| Step 4 | Pass 1 (dati, concorrenza, LLM, shell, valori nuovi, gate): niente; la voce nuova di `GUASTI` è letta solo da `main` (`--solo`, `--parte`) e da `prepara` (conteggio 1 della riga sostituita): nessun altro consumatore. Pass 2: niente. Le quattro verifiche prima di "pulito": valori speciali (la sostituzione vale una volta sola), effetti globali (nessuno nuovo), ordine (la riga nuova sta dopo r. 364 e prima della fine), condizioni allargate (nessuna). Sideways sweep: tutte le righe di prova che leggono `avvio` (r. 283, 296, 321, 361-365 e le scritture di r. 120, 152, 249, 327): solo r. 365 legge a motore fermo, e il guasto prova proprio lei. Codice in comune: nessuna proposta. Documenti radice: nessuno diventa vecchio. |
| Step 4.5 specialisti (nello stesso filo) | *testing*: prova del rosso per la riga (senza r. 365 NON PRESO, con r. 365 preso): NO FINDINGS. *state-machines*: `SCOPE_STATE_MACHINE=false`; stato × lettura di `avvio` (fermo, preparazione, corsa) visto con le sonde: NO FINDINGS. *security*, *api-contract*, *data-migration*: niente rete, firme, schemi: NO FINDINGS. *performance*: un guasto in più, circa 5 minuti: NO FINDINGS. *design*: `SCOPE_FRONTEND=false`, `IMPECCABLE_NOT_AVAILABLE`: non si applica. *maintainability*, *simplification*: NO FINDINGS. *cross-cutting*: NO FINDINGS. Punteggio degli specialisti: 10. |
| Step 4.7 prove | Superficie funzionale (riga di comando). `gstack-qa-evidence` in `/tmp/gstack-p8-giro10/qa/`, limite di 300 s: catture 001 (commit) e 002 (guasto), `complete`, uscita 0; `materialize`: `verdict: pass`. [checkpoint 002](exploration-002.json) in `/tmp/gstack-p8-giro10/qa/`. Le corse di `test_guasti_rtl.py` sono nei log, fuori dalle catture. |
| Step 4.8 casi limite | In linea (niente strumento Agent); `CODEX_MODE: not_installed`: copertura esterna mancante. EDGE-CASE AUDIT (inline): VCPL 0 al momento della lettura (nota), lettura in preparazione e in corsa (0, senza errori: sonde), guasto applicato più di una volta (impossibile: `prepara`), nome del guasto che contiene quello vecchio (`--solo 'avvio letto come VCPL'` sceglie tutti e due: è un filtro per testo, come dice l'uso, non un errore). `EDGE-CASE AUDIT (inline): NO FINDINGS`. |
| Step 5 | Nessuna correzione (il compito vieta di cambiare i file): solo rapporto. `gstack-review-read`: nessun salto precedente da riusare. |
| Step 5.8 | `gstack-review-log --finish` per `review` (`clean`, 0 difetti, `completed: true`, specialisti fatti nello stesso filo) e per `edge-case-audit` (`in-host`, esterno `unavailable`). |

Pre-Landing Review: No issues found.

Gate edits: none detected (1 listed, 0 read; patterns: RH-1,RH-3,RH-4,RH-12,RH-13,RH-14,RH-15,RH-16; unlisted idioms: none)

## Exploratory QA and Verification Results

Superficie funzionale (prove a riga di comando), `/tmp/gstack-p8-giro10/qa/`, `materialize`: `verdict: pass`.
Catture 001 (commit: `avvio` letto 0 a motore fermo, in preparazione, in corsa) e 002 (guasto: 26 solo a motore
fermo); [checkpoint 002](exploration-002.json). Limiti: le corse di `test_guasti_rtl.py` sul commit e sulla copia
senza r. 365 sono nei log (`/tmp/gstack-p8-giro10/log/`), fuori dalle catture.

## Divisione dei punti

- **Confermati:** il rilievo del giro 9 è chiuso (guasto nuovo = quello chiesto, preso solo dalla r. 365); 112 voci,
  111 + 1 prese nei log con i tempi del documento; tutte le frasi e i numeri cambiati; nessun controllo tolto; il RTL
  e le prove non cambiano.
- **Corretti (con la prova):** nessuno.
- **Aperti:** le note sopra; quello che è in "NON verificato" (i 111 guasti di prima non rifatti da me, prove a caso,
  dirette, chip, sintesi).

Giro 10: CRITICO 0, ALTO 0, MEDIO 0, BASSO 0. Esito: **PULITO**.
