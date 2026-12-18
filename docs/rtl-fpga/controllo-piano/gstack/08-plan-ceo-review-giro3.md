# plan-ceo-review, giro 3 (HOLD SCOPE): le correzioni del commit f2f2e25 (18/12/2026)

Skill gstack `plan-ceo-review` seguita a mano: `/tmp/gstack/plan-ceo-review/SKILL.md`, `sections/preamble.md`,
`sections/review-sections.md` (letto per intero, 1.937 righe), `sections/checklist.md`, `manifest.json`.
Bersaglio: correzioni del commit `f2f2e25` in `docs/rtl-fpga/controllo-piano/CONTROLLO.md`, `PIANO-v4.md` §9 e §11,
`lab/rtl-fpga/controllo-piano/` (e `minimo/`). Elenco delle correzioni: `gstack/07-correzioni-giro2.md`; rilievi in
`05-` e `06-`. "r." = riga del file di oggi (dopo f2f2e25), se non scritto altro.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (programmi rifatti girare oggi, uscite confrontate con `diff` con i file `risultato_*` salvati: 0
  differenze in tutti gli 8 casi):**
  - `python3 calendario.py` e `sh calendario_awk.sh` in `controllo-piano/` e in `minimo/` (i due programmi sono
    identici nelle due cartelle, `diff`: 0 righe). Fine: 92,5 g (alto), 89,5 g (basso).
  - `python3 somma.py` → `aggiunte_g_basso,24.00`, `aggiunte_g_alto,34.75`; `awk -f somma.awk minimo/lavori.csv
    lavori.csv` → stessi numeri.
  - `python3 conta_stati.py CONTROLLO.md` e `awk -f conta_stati.awk CONTROLLO.md` → APERTO 4, FATTO 7, FUORI 19,
    MANCA 17, PIANO 9, SUPERATO 4, totale 60.
  - Base 86,5 g: `lavori.csv` senza le righe N e senza le dipendenze da N (copia in `/tmp`, F3.6 legata a F3.5) →
    `F6.2,79.5,86.5`, uguale a `lab/rtl-fpga/piano-v4/risultato_calendario.txt` r. 54.
  - Somma della tabella §11 del piano a mano: 24 e 34,75, uguale a `somma.py`.
  - Le 17 righe MANCA puntano tutte a N0-N9 (awk sulla colonna 5 e 6): nessun rinvio a N10 rimasto; nessun "N10",
    "N1-N10", "5-7 g", "3-5,5", "35,2", "due decisioni" rimasto in CONTROLLO.md, PIANO-v4.md, `lavori.csv` (grep).
  - Citazioni nuove al commit `924dc4a`: memo-debug-v4 r. 6 ("questo memo propone, Mirco decide") giusta; r. 145
    ("vanno stimate dentro le fasi 3-5") giusta, r. 146 è vuota; `CONCORRENTI-16-12.md` r. 20 ("va stimata e
    approvata da Mirco") giusta; `RISULTATI-fase2.md` r. 14 ("non c'è il suo FNX-IR") giusta; `esecuzione-selettiva/
    RISULTATO.md` r. 255 (giro 4, "misurato" 1,0001) giusta; PIANO r. 471 (2,23 €/h) giusta; PIANO r. 478-481 giusta;
    `PROGETTO-fase2.md` r. 41 conferma il sì del 15/12 solo per la prova gratis del debug.
  - Prezzo f2.6xlarge: `lab/rtl-fpga/dati/listino-14-12/prezzi_price_list_api.csv` r. 5 = 1,98 $/h; cambio e IVA da
    `PIANO-v3.md` r. 63 (÷ 1,0855 × 1,22).
  - 6,27 kHz: `lab/rtl-fpga/dati/parendi_tab3.csv`, riga lr10, colonna `verilator_mt_ae4_khz`.
- **Verificato (fonte):** CPU di Parendi, arXiv 2403.04714 (HTML), tabella 2 "Evaluation setup": `ix3` = Intel
  Xeon 6348, 28 core per socket, 2 socket; `ae4` = AMD EPYC 9554, 64 core per socket, 2 socket (RIPORTATO, letto con
  WebFetch oggi, riassunto dallo strumento).
- **NON verificato:** le durate delle aggiunte restano STIMATE: ho controllato i conti, non le stime (non si possono
  misurare prima di fare i lavori).
- **Saltato (script gstack non installati, `~/.claude/skills/gstack/bin` non esiste):** `gstack-skill-start`,
  `gstack-slug`, `gstack-design-doc-find`, `gstack-learnings-search`, `gstack-brain-cache`, `gstack-plan-reality`,
  `gstack-ceo-mode-handoff`, `gstack-review-log`, `gstack-review-read`, `gstack-decision-log`, `gstack-tasks`,
  telemetria. Ricerca web (Aside/WebSearch) non fatta: la revisione è sui file del repo. Voce esterna: Codex non
  installato (`command -v codex`: niente); il fallback nativo (agente Plan in background con timer) non è disponibile a
  me come sotto-agente: voce esterna NON disponibile, nessun credito di "pulito" da quella parte.
- **Domande a Mirco (AskUserQuestion):** non fatte. Lavoro da revisore lanciato da un agente: modo HOLD SCOPE dato dal
  chiamante; nessuna decisione presa, nessun file cambiato tranne questo rapporto.

## Step 0

**Audit del sistema.** Ramo `claude/agenti`, nessuno stash, nessun `TODOS.md`. Ultimi commit: `f2f2e25` (giro 2),
`49cac9f` (giro 1), `151a420` (bozza). Retrospettiva: il numero 8,90/8,92 € è già stato corretto una volta nella
storia del piano (PIANO r. 621, "8,92 → 8,90 €"): ora torna indietro (rilievo M1 sotto). Nessuna UI: Sezione 11
saltata.

**0A Premessa.** Il problema vero: Mirco deve poter fidarsi del controllo del piano senza rifare i conti. Le correzioni
servono a questo solo se ogni numero esce da un programma o da una fonte del repo.

**0B Codice esistente e righe di realtà** (script `gstack-plan-reality` saltato, righe fatte a mano):

```
REALITY: premise-table   pass     premesse del giro 2 controllate; unverified=0 (CPU di Parendi lette) 05-plan-ceo-review-giro2.md:26
REALITY: already-done    pass     14 correzioni di 07- presenti nei file                                07-correzioni-giro2.md:7-22
REALITY: surface-check   pass     8 programmi rifatti, 0 differenze                                     lab/rtl-fpga/controllo-piano/risultato_*.txt
REALITY: binding-decisions finding D6 lasciata a Mirco (giusto); tolta N10 senza "deciso da Claude"    CONTROLLO.md:158
REALITY: numbers         finding  8,92 € non esce dal listino (8,90)                                   CONTROLLO.md:228
REALITY: deferred-asks   pass     nessuna issue collegata                                               -
REALITY: pr-count        n/a      nessuna PR                                                             -
PLAN_REALITY: complete (fatto a mano, script non installato)
```

**0C Stato ideale.**

```
  OGGI (f2f2e25)                       DOPO QUESTO GIRO                 IDEALE
  60 righe, N0-N9, D1-D6, numeri  ---> 1 numero da riportare (8,90) ---> ogni numero da programma o
  rifatti in due modi                  e 3 precisazioni di testo         fonte del repo, nessuna
                                                                         contraddizione col piano
```

**0D.** Nessuna scelta di approccio necessaria. **0E Modo:** HOLD SCOPE, dato dal chiamante (scelta esplicita, nessuna
domanda). Mode: HOLD SCOPE; approved decisions: none. Si controlla solo che le correzioni siano giuste, niente
aggiunte. No new approach decision was needed.

**0G HOLD SCOPE.** 16 file nel commit, ma 9 sono uscite di programmi e 3 rapporti: nessuna classe nuova. La correzione
più piccola per ogni rilievo sotto è una riga di testo; nessun codice da cambiare.

**0I Ore.** Ora 1: rimettere 8,90 € in 6 punti (sotto). Ora 2: precisare "fine" e cammino critico nel caso alto.
Ora 3: rifare `conta_stati` e calendario (non cambiano). Sforzo: Claude ~15 min.

## Rilievi

### M1 (MEDIO). 8,92 € è sbagliato: dal listino 4 h di f2.6xlarge fanno 8,90 €; la correzione ha introdotto una contraddizione col piano

- Conto: 4 h × 1,98 $/h ÷ 1,0855 × 1,22 = 8,9013 € (`python3 -c "print(4*1.98/1.0855*1.22)"` → `8.901335789958544`).
  Prezzo: `dati/listino-14-12/prezzi_price_list_api.csv` r. 5 (`f2.6xlarge,1.9800000000`); cambio e IVA:
  `PIANO-v3.md` r. 63. Il 2,23 €/h di PIANO r. 471 è 2,2253 arrotondato: 4 × 2,23 = 8,92 moltiplica l'arrotondamento.
- Il piano usa 8,90 € per le stesse 4 h di f2.6xlarge: PIANO r. 191 ("4 h, 8,90 €") e r. 521 (5b cocotb, "fino a 8,90
  €"). E PIANO r. 621 registra che un revisore esterno aveva già corretto "8,92 → 8,90 €".
- Dopo f2f2e25 il valore 8,92 € sta in 6 punti: CONTROLLO r. 44, r. 173, r. 221, r. 228 ("4 h × 2,23 €/h"), r. 362;
  PIANO r. 632 (titolo del §11). Il revisore esterno del giro 2 (`06-` r. 85-89) scriveva 8,90; il rilievo CEO M2
  (`05-` r. 88) diceva 8,92 con `4*2.23`. `07-` r. 11 ha preso 8,92 senza controllarlo sul listino (regola
  `CLAUDE.md`, Revisori: prima difendere, cercando le prove).
- La parte del rilievo che conta (N2 non è 0 €) è risolta bene. Resta solo il numero.
- Correzione: 8,90 € nei 6 punti, con il conto dal listino (non da 2,23).

### B1 (BASSO). "Fine +6 g" e "N2 sul cammino critico" mescolano la fine della fase 6 con la fine di N2 nella 5b

- La base 86,5 g è la fine di F6.2 (rifatto sopra) e il calendario del piano non ha la 5b (`05-` r. 25). Nel caso alto
  F6.2 finisce a 92,0 g (`risultato_calendario.txt`, riga F6.2), cioè +5,5; il 92,5 è la fine di N2 (riga N2,
  `85.0,92.5`), da cui nessun lavoro dipende (grep di `N2` nella colonna `dipende_da`: nessuna riga). PIANO r. 73 dice
  che la 5b "non sta [...] sul cammino critico".
- CONTROLLO r. 49-50: N2 "finisce insieme alla fase 6 o mezza giornata dopo". Nel caso basso N2 finisce a 88,0 e F6.2
  a 89,5 (`minimo/risultato_calendario.txt`): 1,5 g prima, non "insieme".
- È scritto che il caso alto dipende da N2, quindi non inganna sul totale; ma "3-6 g" in PIANO r. 636 senza la nota
  conta come ritardo del prodotto mezza giornata che non lo è. Correzione: "3-5,5 g sulla fine della fase 6; nel caso
  alto il debug della 5b finisce mezza giornata dopo"; e "nel caso basso N2 finisce 1,5 g prima della fase 6".

### B2 (BASSO). Riga 57: il 6,27 kHz è nel repo (tab. 3), non "tab. 2, non riletto"; la tolta di N10 non è segnata come decisione di Claude

- CONTROLLO r. 158: "6,27 kHz (RIPORTATO dal revisore del giro 2, Parendi tab. 2, non riletto da me)". Il numero è in
  `dati/parendi_tab3.csv`, riga `lr10,0.45,9.27,0.37,6.27,...` (colonna `verilator_mt_ae4_khz`): Parendi tab. 3. La
  tab. 2 è quella delle macchine (controllato oggi sull'articolo: Xeon 6348 2 × 28 core, EPYC 9554 2 × 64 core). Si
  può scrivere "RIPORTATO, `parendi_tab3.csv` riga lr10; macchine dalla tab. 2", senza "non riletto da me": la
  verifica si poteva fare (`CLAUDE.md`, Verifica, 13/12/2026).
- Il motivo del FUORI regge anche da solo (una misura a 4 vCPU sul 64 core non si confronta con 9,27 kHz su lr10:
  `verilator-veloce/RISULTATI.md` r. 49-51 al commit `924dc4a`), quindi la tolta di N10 non è un errore. Ma è una
  scelta fra le due correzioni proposte da `05-` r. 76-78, presa da Claude: va segnata "deciso da Claude, da
  rivedere" (`CLAUDE.md`, Lavoro autonomo).

### B3 (BASSO). D6 senza piano B per "no a N2", e "+3-6 g" non dice che dipende da D6

- N7 ha il piano B "senza il sì, solo i numeri pubblicati" (CONTROLLO r. 311-312). N2 ha piani B tecnici (r. 223-224)
  ma niente per "Mirco dice no" (per esempio: N1 resta, perché serve anche a `$display` e U3).
- Senza N2, N7 e N7f il calendario dà fine 89,0-91,0 g (calendario_awk.sh su copia di `lavori.csv` e
  `minimo/lavori.csv` senza le tre righe, in `/tmp/d6`): +2,5-4,5 invece di +3-6. Basta una frase in "In breve" r. 46
  e in PIANO r. 636.

### Rilievi del giro 2: risolti?

| Rilievo | Correzione di 07- | Risolto? | Prova |
| --- | --- | --- | --- |
| Esterno ALTO 1 (N7 da approvare) | D6, piano B | Sì | CONTROLLO r. 311-312, r. 362; PIANO r. 645 "sì di Mirco", r. 653 |
| Esterno MEDIO 2 (N2, memo r. 6) | N2 in D6 | Sì | CONTROLLO r. 228-230; memo r. 6 controllata |
| Esterno MEDIO 3, CEO M2 (0 € e 8,92) | "0 € tranne N2" | In parte | "0 €" risolto; 8,92 sbagliato: M1 |
| CEO M1 (motivo di N10) | N10 tolta, riga 57 FUORI | Sì | B2 solo per l'etichetta della fonte |
| CEO M3 (comando debug) | N2 5,5-7,5 g | Sì | tabella r. 216-221 somma 5,5-7,5; `lavori.csv` 5.5/7.5; calendario rifatto |
| CEO B1, esterno 5 (cammino critico) | testo | Sì | lista `critici:` di calendario_awk.sh: alto N1 N6b N2 N7f; basso N1 N6b N7f F6.2 (vedi B1) |
| CEO B2 (riga 3) | 1,0001 | Sì | CONTROLLO r. 84; RISULTATO.md r. 255 |
| CEO B3 (35,25 arrotondato) | due decimali | Sì | `somma.py`, `somma.awk` stampano `%.2f` |
| CEO B4 (thread ctl) | N6a dopo N4 | Sì | `lavori.csv` r. 56; `ctl,0.0,1.5`/`2.0` |
| CEO B5, esterno 8 (r. 146, r. 13) | r. 145, r. 14 | Sì | righe controllate al commit 924dc4a |
| CEO B6 (N0-N9 / N1-N10) | N0-N9 | Sì | grep N10: 0 risultati |
| Esterno 4 (riga 18) | FUORI; 17/19 | Sì | conta_stati.py e .awk: MANCA 17, FUORI 19 |
| Esterno 6 (tre decisioni) | "tre" | Sì | CONTROLLO r. 179 |
| Esterno 7 (§9 voce 9) | "stimato e collocato come N5" | Sì | PIANO r. 604 |

## Sezioni 1-11 (profondità: strategia, una decisione stretta per ogni correzione)

1. **Architettura.** Flusso: `lavori.csv` → calendario.py / calendario_awk.sh → `risultato_*` → testo. Nessuna
   dipendenza nuova; N6a ora dipende da N4. Valore dei rapporti: li usa Mirco per D1-D6. 0 rilievi nuovi.
2. **Errori e rimedi.** Strade di errore dei numeri: arrotondamento moltiplicato (M1, GAP: nessun programma per il
   costo di N2); definizione di "fine" (B1). 2 strade, 1 GAP.
3. **Sicurezza.** Nessuna superficie nuova; nessuna spesa avviata (8,90 € "da chiedere con la 5b"). Nessun rilievo.
4. **Flussi e casi limite.** Caso "Mirco dice no a D6" non tracciato (B3). 1 caso non gestito.
5. **Qualità.** Programmi uguali nelle due cartelle (copiati, non condivisi): accettabile, `diff` 0. Nessun rilievo.
6. **Prove.** Doppio modo per calendario, somma e conteggio: tutti uguali. Manca un programma per il costo di N2 (M1).
7. **Prestazioni.** Non applicabile (programmi da millisecondi). Nessun rilievo.
8. **Osservabilità.** Le uscite sono salvate e confrontabili con `diff`: va bene. Nessun rilievo.
9. **Rilascio.** Ritorno indietro: `git revert` del commit; nessun rischio. Nessun rilievo.
10. **Futuro.** Reversibilità 5/5. Debito: il numero 8,90/8,92 è cambiato due volte nella storia; un programma col
    listino lo chiuderebbe (solo proposta, non aggiunta: HOLD SCOPE).
11. **Design e UX.** SKIPPED (no UI scope).

## Registri

**Errori e rimedi (capacità):**

```
  CAPACITA'               | COSA PUO' ANDARE STORTO          | SALVAGUARDIA OGGI          | CHI VERIFICA
  ------------------------|----------------------------------|----------------------------|-------------
  costo FPGA di N2        | arrotondamento moltiplicato (M1) | nessun programma  <- GAP   | Claude, listino
  fine del calendario     | fine F6.2 vs fine N2 (B1)        | testo parziale             | Claude
  D6                      | risposta "no" non tracciata (B3) | piano B solo per N7        | Claude
```

**Modi di guasto:**

```
  CODEPATH        | GUASTO            | SALVATO? | PROVA? | COSA VEDE MIRCO     | REGISTRATO?
  ----------------|-------------------|----------|--------|---------------------|------------
  costo N2        | 8,92 invece 8,90  | N        | N      | numero diverso dal piano (visibile) | si
  fine +6         | +0,5 g in più     | parziale | si     | nota in CONTROLLO   | si
  D6 = no         | fine non ricalcolata | N     | N      | niente              | no
```

Nessuna riga con SALVATO=N, PROVA=N e "silenzioso" sul totale del piano: 0 CRITICAL GAP (il caso D6 = no non
cambia il piano finché Mirco non risponde).

**NOT in scope:** programma per il costo di N2 dal listino (proposta, non chiesta). **Cosa esiste già:** i programmi
del calendario, della somma e del conteggio, rifatti in due modi; il listino in `dati/listino-14-12/`.
**Delta dallo stato ideale:** manca solo che il costo di N2 esca dal listino. **Scope expansion:** nessuna (HOLD).
**Diagrammi:** stato ideale (0C), flusso (Sezione 1), registri sopra. **Diagrammi vecchi:** CONTROLLO.md e §11 non
hanno diagrammi ASCII: 0.

## Compiti (non scritti nei file: il revisore non cambia il piano)

- [ ] **T1 (P2, Claude ~5 min)** — 8,90 € in CONTROLLO r. 44, 173, 221, 228, 362 e PIANO r. 632, con il conto dal
  listino. Verifica: `grep -n "8,92" CONTROLLO.md PIANO-v4.md` → 0 righe (tranne la storia di PIANO r. 621).
- [ ] **T2 (P3, ~5 min)** — B1: "3-5,5 g sulla fase 6, N2 mezza giornata dopo nel caso alto"; caso basso 1,5 g prima.
- [ ] **T3 (P3, ~3 min)** — B2: fonte del 6,27 = `parendi_tab3.csv`; "deciso da Claude, da rivedere" sulla riga 57.
- [ ] **T4 (P3, ~3 min)** — B3: piano B per "no a N2"; "+2,5-4,5 g senza N2 e N7".

## Riepilogo

```
  +====================================================================+
  |            MEGA PLAN REVIEW — COMPLETION SUMMARY                   |
  +====================================================================+
  | Mode selected        | HOLD SCOPE                                  |
  | System Audit         | 8 programmi rifatti: 0 differenze           |
  | Step 0               | HOLD dal chiamante; nessuna decisione       |
  | Section 1  (Arch)    | 0 issues found                              |
  | Section 2  (Errors)  | 2 error paths mapped, 1 GAPS                |
  | Section 3  (Security)| 0 issues found, 0 High severity             |
  | Section 4  (Data/UX) | 1 edge cases mapped, 1 unhandled            |
  | Section 5  (Quality) | 0 issues found                              |
  | Section 6  (Tests)   | Diagram produced, 1 gaps                    |
  | Section 7  (Perf)    | 0 issues found                              |
  | Section 8  (Observ)  | 0 gaps found                                |
  | Section 9  (Deploy)  | 0 risks flagged                             |
  | Section 10 (Future)  | Reversibility: 5/5, debt items: 1           |
  | Section 11 (Design)  | SKIPPED (no UI scope)                       |
  +--------------------------------------------------------------------+
  | NOT in scope         | written (1 items)                           |
  | What already exists  | written                                     |
  | Dream state delta    | written                                     |
  | Error/rescue registry| 3 rows, 1 GAP (non critico)                 |
  | Failure modes        | 3 total, 0 CRITICAL GAPS                    |
  | TODOS.md updates     | 0 items proposed                            |
  | Scope proposals      | 0 proposed, 0 accepted                      |
  | CEO plan             | skipped by mode                             |
  | Outside voice        | codex: unavailable (non installato)         |
  | Lake Score           | N/A                                         |
  | Diagrams produced    | 3 (stato ideale, flusso, registri)          |
  | Stale diagrams found | 0                                           |
  | Unresolved decisions | 0 (D1-D6 sono di Mirco, non di questa revisione) |
  | Reality rows         | 7/7 rows (a mano), 0 unverified             |
  +====================================================================+
```

Rilievi: 0 CRITICO, 0 ALTO, 1 MEDIO (M1), 3 BASSO (B1-B3). Log di revisione e cruscotto: non salvati (script non
installati), campi qui sopra.

**Esito: PULITO** (zero CRITICO e zero ALTO). Da correggere comunque M1: il numero 8,90 € del listino.

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 3 (questo controllo) | ISSUES OPEN (1 MEDIO, 3 BASSO; 0 CRITICO/ALTO) | mode: HOLD_SCOPE, 0 critical gaps |
| Outside Review | codex | Independent 2nd opinion | 0 | unavailable | codex non installato; no completed external review |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 1 (`02-`, giro 1) | non rifatto su f2f2e25 | finding count not recorded |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | — | — |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | — | — |

- **OUTSIDE COVERAGE:** codex, plan-review, unavailable (CLI assente; fallback nativo non disponibile a un
  sotto-agente). Nessuna revisione esterna completata.
- **VERDICT:** nessuna revisione CLEAR in senso gstack (log non salvato); per la regola del chiamante l'esito è PULITO
  (0 CRITICO, 0 ALTO). eng review required.

NO UNRESOLVED DECISIONS
