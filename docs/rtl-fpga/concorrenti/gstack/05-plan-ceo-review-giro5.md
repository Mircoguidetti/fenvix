# gstack plan-ceo-review, giro 5: VERIFIRE.md dopo le correzioni del giro 4

- Avvio: **17/12/2026 10:28:24 UTC**. Skill: `plan-ceo-review` di gstack 1.112.1.0 (`~/.claude/skills/gstack`, non
  modificata). Letti per intero SKILL.md, `sections/preamble.md` e `sections/review-sections.md` (1.933 righe).
- Modalità: **HOLD SCOPE** (decisa dalla richiesta). Profondità: solo strategia e fatti (è uno studio, non codice).
- Oggetto: le correzioni del giro 4 in `/tmp/diff-giro4.patch` rispetto al commit `88125b6` (`VERIFIRE.md`,
  `calcoli/conti_verifire.py`, `gstack/revisore-esterno.md`), controllate contro i rilievi di
  `gstack/04-plan-ceo-review-giro4.md` e `gstack/revisore-esterno.md` (giro 4), contro le fonti e contro il resto del
  documento.
- Vincoli rispettati: nessun file esistente modificato (scritto solo questo rapporto), niente commit o push, nessuna
  domanda (le scelte sono "deciso da Claude, da rivedere"), 0 € spesi. Alla domanda della skill sulla telemetria non ho
  risposto (vincolo del compito): resta in sospeso per la prossima esecuzione.

## Risultato in breve

**0 CRITICO, 0 ALTO, 0 MEDIO, 3 BASSO.** Tutte le 8 correzioni del giro 4 (4 di gstack e 4 del revisore) sono fedeli
alla fonte. Nessuna cambia un numero o una conclusione. Il .py dà le stesse 10 uscite dell'awk (rieseguiti oggi).
I 3 BASSO riguardano la forma del documento e non toccano la risposta né il messaggio di vendita. Il rilievo 1 è stato
introdotto da una correzione; i rilievi 2 e 3 nascono dalla frase nuova su Verilator, che non è stata collegata al
resto del documento.

| # | Voto | Rilievo (con prova) | Correzione proposta |
| --- | --- | --- | --- |
| 1 | BASSO | **La tabella della sez. 8 è spezzata.** La riga del giro 4 (VERIFIRE.md riga 177) sta *dopo* la frase "I verdetti del revisore esterno di ogni giro sono salvati in `gstack/revisore-esterno.md`." (riga 176), non dopo la riga del giro 3 (174). In Markdown (GFM), una riga con `\|` dopo un paragrafo non fa parte della tabella sopra: si vede come testo con le barre. Prova: diff `@@ -170,3 +174,4 @@`, la riga è aggiunta in fondo al file | Spostare la riga 177 subito dopo la riga 174, prima della frase di riga 176 |
| 2 | BASSO | **"non un simulatore" stride con la frase nuova.** Le righe 68-69 (nuove) dicono che sotto VeriFire c'è un ambiente di simulazione costruito su Verilator, dove si rigiocano i test falliti. Subito dopo, le righe 71-72 dicono "non un emulatore alla Palladium/Veloce e non un simulatore". Il blog dice "The simulation framework underpinning VeriFire is built upon Verilator" (blog AWS 06/11/2024, riletto oggi). Chi legge non sa se VeriFire ha o non ha un simulatore | Righe 71-72: "...non un emulatore alla Palladium/Veloce; la simulazione (Verilator) serve solo a rigiocare i test falliti, non a far girare i test normali" |
| 3 | BASSO | **La frase di riga 81 non è stata collegata al nuovo conto.** Il rilievo 3 del giro 4 chiedeva anche di "citare il conto dei 1,5 giorni come conferma" nella riga dei 300 Hz-1 kHz. La riga 81 dice ancora soltanto: "la frase non chiarisce se si riferisce all'ambiente Verilator o a entrambi (letto qui come Verilator, STIMATO)". Invece la riga 69 ricava dallo stesso blog che Verilator va a circa 1 kHz (125 milioni / 125.000 s = 1.000 Hz). Non c'è contraddizione, ma è lo stesso tipo di errore della lezione `correzione-in-una-sezione-sola`. In più, a riga 69 "cioè circa 1 kHz" è un nostro conto ma non ha l'etichetta "(conto)" | Riga 81, alla fine: "; lo stesso blog dà 125 milioni di cicli = 125.000 s in Verilator, cioè 1 kHz (conto): conferma questa lettura". Riga 69: "cioè circa 1 kHz (conto)" |

## Controllo delle correzioni del giro 4

| Correzione | Esito | Prova (letta oggi) |
| --- | --- | --- |
| G4-R1 commento "80%" nel .py (riga 9) | **giusta** | il commento ora dice "("80%" solo nei metadati della pagina)", come la riga 83 del documento. `grep "80%"` su tutta la cartella (esclusi i rapporti gstack): restano solo queste due righe, coerenti tra loro |
| G4-R2 frase sui 125 MHz nell'esempio FPU (riga 79) | **giusta** | blog 2024: "This result is compared against a reference value that has been computed by VeriFire Engine itself on the FPGA", e nello stesso punto si parla di 125 MHz. Nessuna frequenza separata per la FPU |
| G4-R3 Verilator sotto VeriFire (righe 68-69) | **giusta sulla fonte**, ma non collegata al resto del documento (rilievi 2 e 3) | blog 2024: "The simulation framework underpinning VeriFire is built upon Verilator"; "replicate failing test cases from the FPGA in a simulation environment"; "will simulate 125 million cycles of the DUT and take 125,000 seconds" "(about 1.5 days)". Conto: 125.000 s / 86.400 = 1,45 giorni; 125e6 / 125.000 = 1.000 Hz |
| G4-R4 "secondo modo" dei conti (righe 7-10) | **giusta** | `gstack/03-...giro3.md` righe 93-96: i controlli 72,51/5, 27.800 × 4.496,40 e Aldec sono stati fatti al giro 3. `PIANO-v4.md` riga 366 "5 sintesi, 72,51 €"; `costi_v4.py` riga 40 "5 sintesi x 16 h". Aldec ora è descritto come "stessa formula (controlla solo la trascrizione)": esatto |
| Rev-G4-1 125 MHz nell'esempio FPU | giusta | come G4-R2 |
| Rev-G4-2 NeuroBlade su F2, AstraZeneca su F1 (riga 101) | **giusta** | comunicato AWS F2: AstraZeneca "used thousands of F1 instances"; la frase su NeuroBlade finisce con "when run on F2 instances". Nessun altro cliente nominato |
| Rev-G4-3 schede Aldec "in ufficio" = STIMATO (riga 132) | **giusta** | comunicato Aldec 02/06/2021: "Aldec's HES pre-silicon prototyping boards, third party boards or platforms users developed in-house"; non dice dove stanno le schede ("office", "lab", "local" non compaiono); F1 non è nominata; prezzo "$2,359.50 per month", "up to four" FPGA |
| Rev-G4-4 etichetta Aldec nel .py (riga 14) | **giusta** | il .py ora dice DICHIARATO, come la riga 132 del documento (è il comunicato del venditore stesso) |

Altri controlli:
- Le uscite di `conti_verifire.py` e `conti_verifire.awk` sono uguali (10 righe, cambia solo la formattazione delle
  migliaia). Il diff del .py tocca solo commenti.
- La riga 4 della tabella in sez. 8 è fedele ai due rapporti del giro 4 (4 BASSO di gstack, 4 BASSO del revisore).
- In `revisore-esterno.md` c'erano già, da prima, l'intestazione "## Giro 4: vedi sotto" e poi "## Giro 4 (circa
  10:21-10:24 UTC)": è un doppione di intestazione, solo estetico, quindi non lo conto come rilievo.

---

## Passi della skill

### Audit di sistema
- Ramo `claude/agenti`, HEAD `88125b6`. Albero modificato: i 3 file del diff, più il rapporto del giro 4 non ancora in
  commit. Nessuno stash. `git fetch origin claude/agenti`: nessun commit nuovo su `concorrenti/` dopo `88125b6`.
- Nessun TODOS.md. Nessun design doc (`gstack-design-doc-find`: nessun risultato). Non ho offerto `/office-hours`: la
  sessione è stata lanciata per un compito preciso, senza domande (deciso da Claude, da rivedere).
- Retrospettiva: è il quarto giro di fila in cui le correzioni portano piccoli errori nuovi (giro 2: sez. 6; giro 3:
  date; giro 4: il .py; giro 5: tabella spezzata e frase nuova non collegata). Lezioni applicate:
  **Prior learning applied: correzione-in-una-sezione-sola (confidence 8/10, from 2026-12-17)** → rilievo 3, e grep di
  "80%", "NeuroBlade" e "in ufficio" su tutta la cartella.
  **Prior learning applied: correzioni-fonte-dettagli-non-riletti (confidence 7/10, from 2026-12-17)** → riletti sulla
  fonte tutti i dettagli nuovi (125.000 s, 1,5 giorni, F1/F2, schede Aldec).
  **Prior learning applied: correzione-revisore-piu-larga-della-fonte (confidence 7/10, from 2026-12-17)** → la riga 79
  ora resta dentro la fonte.
  **Prior learning applied: tetto-47khz-superato (confidence 8/10, from 2026-12-17)** → il .py e la riga 108 usano
  ancora 27,8 kHz come obiettivo e 47 kHz solo come confronto: va bene.
- UI: nessuna. Taste Calibration: si fa solo nei modi di espansione, quindi saltata.
- Ricerca: Aside non installato (`NEEDS_ASIDE`). Non ho fatto ricerche nuove sul mercato, perché il compito è
  controllare delle correzioni. Ho riletto le tre fonti toccate dal diff con WebFetch: blog AWS 06/11/2024, comunicato
  AWS F2 (copia salvata del 14/12/2026) e comunicato Aldec.
  - Livello 1: prototipazione FPGA con sintesi (VeriFire, FireSim, Aldec). Livello 2: niente di nuovo rispetto al giro
    4. Livello 3: senza sintesi, il cliente VeriFire torna a Verilator (circa 1 kHz). È proprio la velocità che
    vogliamo battere, e la frase nuova lo rende esplicito.
- Contesto "brain": vuoto. Decisioni precedenti (`gstack-decision-search`): giri 1-3 in HOLD SCOPE, nessun contrasto.

### Registro delle decisioni

| ID e responsabile | Contratto e prova | Attuale | Proposto | Stato | Approvazione e ambito |
| --- | --- | --- | --- | --- | --- |
| MODE (skill) | richiesta: "modalità HOLD SCOPE" | HOLD SCOPE | - | approvato | istruzione del compito, solo questa revisione |
| G5-R1 (sessione madre) | VERIFIRE righe 174-177 | riga del giro 4 dopo il paragrafo | spostarla dopo la riga 174 | in attesa | deciso da Claude, da rivedere: correggere (solo testo, gratis, si annulla) |
| G5-R2 (sessione madre) | righe 68-72 vs blog 2024 | "non un simulatore" | frase in tabella | in attesa | come sopra |
| G5-R3 (sessione madre) | righe 69 e 81 vs blog 2024 | riga 81 senza conferma, "1 kHz" senza etichetta | frasi in tabella | in attesa | come sopra |

Approval readiness: PASS. MODE viene dall'istruzione del compito. Per G5-R1..R3 la raccomandazione è "correggere"
(deciso da Claude, da rivedere): nessuna rientra nei casi di "Autorizzazione" di CLAUDE.md, e questa revisione non
tocca i file.

### 0A. Premessa
La domanda vera: le correzioni del giro 4 sono fedeli e lasciano il documento coerente? Sì sulla fedeltà. Sulla
coerenza restano 3 piccoli punti. Se non si fa niente, il rischio è basso: una tabella che si legge male e una frase
che sembra in contrasto.

### 0B. Cosa esiste già
Il documento riusa le stesse fonti del giro 4 (piani, NUMERI, CONCORRENTI-16-12, memo del 14/12, `costi_v4.py`). Il
diff non aggiunge fonti interne.

### Righe di realtà

REALITY: premise-table pass 8 correzioni e 12 affermazioni ricontrollate su fonte o file oggi, unverified=0 docs/rtl-fpga/concorrenti/VERIFIRE.md:7-10,68-69,79,101,132
REALITY: already-done pass nessun commit nuovo su concorrenti/ in origin/claude/agenti dopo 88125b6 docs/rtl-fpga/concorrenti/VERIFIRE.md:1
REALITY: surface-check pass il diff non aggiunge comandi; firebolt/OpenOCD/GDB invariati (DICHIARATO) docs/rtl-fpga/concorrenti/VERIFIRE.md:65-66
REALITY: binding-decisions pass giri 1-4 in HOLD SCOPE, nessun contrasto docs/rtl-fpga/concorrenti/VERIFIRE.md:170-177
REALITY: numbers finding 10 conti uguali tra .py e awk; 125.000 s = 1,45 giorni e 1.000 Hz rifatti a mano; "1 kHz" a riga 69 senza etichetta "(conto)" (rilievo 3) docs/rtl-fpga/concorrenti/VERIFIRE.md:69
REALITY: deferred-asks pass nessuna issue collegata docs/rtl-fpga/concorrenti/VERIFIRE.md:3
REALITY: pr-count pass nessuna PR, nessun ship-policy (default: una PR per onda) docs/rtl-fpga/concorrenti/VERIFIRE.md:1
PLAN_REALITY: phase=ceo rows=7/7 missing=none unverified=0 verdict=complete (controllato a mano: `gstack-plan-reality check` non lanciato, perché il rapporto viene scritto alla fine)

### 0C. Stato ideale
```
  OGGI (giro 4)                     DOPO IL GIRO 5                       TRA 12 MESI
  fatti fedeli, 3 punti di     -->  fatti fedeli e documento       -->  confronto misurato "modifica RTL ->
  forma/coerenza                    coerente (3 BASSO corretti)         test" noi contro sintesi su F2
```

### 0D. Alternative
A) lasciare com'è; B) correggere i 3 BASSO, solo testo; C) allargare (Oboe, GEM). **Raccomandata B** (deciso da
Claude, da rivedere): è il diff più piccolo che risolve tutto, mentre C è fuori da HOLD SCOPE. Le opzioni sono di tipo
diverso, quindi niente punteggio di completezza.

### 0E. Modo
Mode: HOLD SCOPE; approved decisions: none. La scelta è esplicita nel compito: va riletto un diff di correzioni, e HOLD
tiene fermo il perimetro e cerca errori, mentre SELECTIVE proporrebbe aggiunte che nessuno ha chiesto. No new approach
decision was needed (oltre a 0D sopra).

### 0G. Analisi HOLD SCOPE
1. Complessità: 3 file toccati, sotto le soglie.
2. Cambi minimi: spostare 1 riga e modificare 3 frasi in VERIFIRE.md.
3. Invarianti: le etichette (MISURATO/DICHIARATO/RIPORTATO/STIMATO, "conto"). Il rilievo 3 serve a rispettarle.

### 0I. Interrogazione nel tempo
```
  ORA 1:    leggere la tabella dei rilievi
  ORA 2-3:  ambiguità: la riga del giro 5 va aggiunta alla tabella nello stesso punto (prima del paragrafo)
  ORA 4-5:  sorpresa: nessuna; il .py non cambia
  ORA 6+:   grep di "Verilator" e "simulatore" su tutto il file dopo la correzione
```
Sforzo: una persona ~10 min; Claude ~3 min più il revisore esterno (STIMATO).

## Sezioni di revisione

Ambito attuale: HOLD SCOPE. Righe G5-R1..R3 in attesa. Nessuna aggiunta accettata, rinviata o respinta.

### Sezione 1: Architettura (del ragionamento)
```
  fonti (blog AWS 2024, comunicato F2, comunicato Aldec) --> fatti con etichetta (sez. 3, 5)
        |                                                          |
  calcoli/ (.py + .awk, commenti corretti) ------------------> sez. 3 (Verilator ~1 kHz, nuovo)
                                                                   |
                                     sez. 3 "non un simulatore" <--+--> sez. 3 tabella velocità riga 81
                                       (stride: R2)                        (non collegata: R3)
```
Rilievi: 2 (R2, R3). Per tornare indietro basta git: si annulla in minuti.

### Sezione 2: Mappa errori e rimedi (a livello di capacità)
```
  CAPACITÀ             | COSA PUÒ ANDARE STORTO              | CLASSE
  ---------------------|-------------------------------------|--------------------
  forma del documento  | riga di tabella fuori tabella       | TabellaSpezzata (R1)
  coerenza             | frase nuova contro frase vecchia    | Contrasto (R2)
  coerenza             | correzione applicata a metà         | CorrezioneParziale (R3)
  citazione fonti      | frase oltre la fonte                | FonteSbagliata (0 casi oggi)

  CLASSE             | GESTITO? | RIMEDIO                         | CHI LEGGE VEDE
  -------------------|----------|---------------------------------|-------------------
  TabellaSpezzata    | S        | spostare la riga (R1)           | tabella intera
  Contrasto          | S        | frase precisata (R2)            | metodo chiaro
  CorrezioneParziale | S        | conferma a riga 81 (R3)         | lettura coerente
  FonteSbagliata     | S        | rilettura sulla fonte ogni giro | -
```
Nessun buco silenzioso.

### Sezione 3: Sicurezza
Il diff non aggiunge nomi di persone né dati non pubblici. Nessun rilievo.

### Sezione 4: Flussi di dati e casi limite
```
  FONTE -> LETTURA -> ETICHETTA -> CONTO -> DOCUMENTO
                         |          |          |
                         |          |          +-- riga aggiunta in fondo al file, fuori tabella (R1)
                         |          +-- "1 kHz" ricavato ma senza "(conto)" (R3)
                         +-- fatto nuovo non incrociato con le frasi vicine (R2)
```
Caso limite: aggiungere righe "in coda" a una tabella che non è l'ultima cosa del file (R1). Nessuna interazione
utente.

### Sezione 5: Qualità
.py: cambiano solo commenti, e le etichette ora coincidono con il documento. Nessun rilievo sul codice.

### Sezione 6: Prove
```
  COSA            | PROVA ESISTENTE                     | MANCA
  ----------------|-------------------------------------|------------------------------
  10 conti        | .py e .awk, stesse uscite (oggi)    | -
  frasi corrette  | rilettura sulla fonte (questo giro) | -
  coerenza        | grep delle frasi toccate            | incrocio con frasi vicine (R2, R3)
```
Asserzione: "uscita_py == uscita_awk a meno della formattazione". `no_claim`: non dimostra che gli ingressi siano giusti
sulla fonte; quello lo dimostra la rilettura.

### Sezione 7: Prestazioni
Non si applica come codice. Nessun numero di velocità cambiato. Nessun rilievo.

### Sezione 8: Osservabilità
La sez. 8 del documento registra i giri, ma la riga del giro 4 è fuori tabella (R1).

### Sezione 9: Rilascio
Prima del prossimo commit vanno fatte le correzioni G5 e una rilettura da parte di un revisore nuovo. Per tornare
indietro basta `git revert`.

### Sezione 10: Futuro
Reversibilità 5/5. Debito: 3 BASSO.

### Sezione 11: Design
SKIPPED (no UI scope).

## Voce esterna

Preflight: `CODEX_MODE: not_installed`. Per il ripiego nativo servono lo strumento Agent e il tipo Plan, che in questa
sessione non ci sono, quindi non ho lanciato niente.
**Outside voice unavailable: codex non installato; strumento Agent / tipo Plan non offerto in questa sessione. Fix:
revisore esterno lanciato dalla sessione madre. (OUTSIDE_VOICE_UNAVAILABLE)** Manca la copertura esterna: questo giro
non conta come revisione pulita esterna.

## Uscite richieste

### Fatti della revisione
Modo HOLD SCOPE; 3 rilievi BASSO; 3 scelte in attesa; 0 buchi critici; voce esterna non disponibile. Stato:
`issues_open`.

### Non in perimetro
- Studiare Oboe e Correva, dati nuovi su GEM: fuori da HOLD SCOPE.
- Doppione di intestazione "Giro 4" in `revisore-esterno.md`: è precedente al diff ed è solo estetico.

### Cosa esiste già
Vedi 0B.

### Distanza dallo stato ideale
Dopo i 3 BASSO, resta solo da misurare il tempo "modifica RTL → test" (sez. 6 del documento, serve il sì di Mirco).

### Registro errori e rimedi
4 righe (sez. 2), 0 buchi.

### Registro dei modi di guasto
```
  CAPACITÀ   | GUASTO                          | GESTITO? | PROVA? | CHI LEGGE VEDE       | SCRITTO?
  -----------|---------------------------------|----------|--------|----------------------|---------
  forma      | riga fuori tabella (R1)         | S        | S      | riga con barre       | S
  coerenza   | "non un simulatore" (R2)        | S        | S      | possibile dubbio     | S
  coerenza   | riga 81 non collegata (R3)      | S        | S      | STIMATO ancora aperto| S
  venditori  | numeri non misurati             | S        | N      | DICHIARATO           | S
```
**0 CRITICAL GAP.**

### Decisioni di perimetro
HOLD SCOPE: nessuna proposta di aggiunta.

### Diagrammi
Prodotti: architettura del ragionamento (sez. 1), mappa errori (sez. 2), flusso dei dati (sez. 4), stato ideale (0C).
Macchina a stati, rilascio e ritorno indietro non si applicano (solo testo).

### Controllo diagrammi vecchi
VERIFIRE.md non ha diagrammi ASCII.

## Implementation Tasks
Ricavati dai rilievi di questa revisione. Li fa la sessione madre; poi serve un revisore nuovo.

- [ ] **T1 (P2, persona: ~2 min / CC: ~1 min)** — VERIFIRE.md — riga del giro 4 dentro la tabella della sez. 8
  - Surfaced by: rilievo 1 — righe 174-177
  - Files: docs/rtl-fpga/concorrenti/VERIFIRE.md
  - Verify: le righe dei giri 1-4 sono di seguito; la frase "I verdetti del revisore..." viene dopo la tabella
- [ ] **T2 (P3, persona: ~3 min / CC: ~1 min)** — VERIFIRE.md — precisare "non un simulatore"
  - Surfaced by: rilievo 2 — righe 68-72
  - Files: docs/rtl-fpga/concorrenti/VERIFIRE.md
  - Verify: le righe 71-72 dicono che la simulazione Verilator serve solo a rigiocare i test falliti
- [ ] **T3 (P3, persona: ~3 min / CC: ~1 min)** — VERIFIRE.md — collegare la riga 81 al conto del blog
  - Surfaced by: rilievo 3 — righe 69 e 81
  - Files: docs/rtl-fpga/concorrenti/VERIFIRE.md
  - Verify: la riga 81 cita 125 milioni di cicli = 125.000 s = 1 kHz come conferma; la riga 69 ha "(conto)"

Elenchi precedenti: nessuno nel JSONL (il giro 4 non l'ha scritto). Il JSONL dei compiti non è stato scritto
(vincolo: nessun file oltre al rapporto): l'elenco qui sopra è **not persisted** come JSONL.

### Completion Summary
```
  +====================================================================+
  |            MEGA PLAN REVIEW — COMPLETION SUMMARY                   |
  +====================================================================+
  | Mode selected        | HOLD SCOPE                                  |
  | System Audit         | HEAD 88125b6 + diff giro 4, no TODOS.md     |
  | Step 0               | HOLD SCOPE; 0D: B correggere (Claude, rev.) |
  | Section 1  (Arch)    | 2 issues found (R2, R3)                     |
  | Section 2  (Errors)  | 4 error paths mapped, 0 GAPS                |
  | Section 3  (Security)| 0 issues found, 0 High severity             |
  | Section 4  (Data/UX) | 3 edge cases mapped, 0 unhandled            |
  | Section 5  (Quality) | 0 issues found                              |
  | Section 6  (Tests)   | Diagram produced, 0 gaps nuovi oltre R2-R3  |
  | Section 7  (Perf)    | 0 issues found                              |
  | Section 8  (Observ)  | 1 gap found (R1)                            |
  | Section 9  (Deploy)  | 1 risk flagged (correzioni prima del commit)|
  | Section 10 (Future)  | Reversibility: 5/5, debt items: 3           |
  | Section 11 (Design)  | SKIPPED (no UI scope)                       |
  +--------------------------------------------------------------------+
  | NOT in scope         | written (2 items)                           |
  | What already exists  | written                                     |
  | Dream state delta    | written                                     |
  | Error/rescue registry| 4 rows, 0 CRITICAL GAPS                     |
  | Failure modes        | 4 total, 0 CRITICAL GAPS                    |
  | TODOS.md updates     | 0 items proposed                            |
  | Scope proposals      | 0 proposed, 0 accepted (HOLD)               |
  | CEO plan             | skipped by mode                             |
  | Outside voice        | codex: unavailable (no Agent/Plan)          |
  | Lake Score           | N/A (nessuna domanda con punteggio)         |
  | Diagrams produced    | 4 (architettura, errori, flusso, ideale)    |
  | Stale diagrams found | 0                                           |
  | Unresolved decisions | 3 (G5-R1..R3, in attesa di correzione)      |
  | Reality rows         | 7/7 rows (PLAN_REALITY), 0 unverified       |
  +====================================================================+
```

### Unresolved Decisions
Nessuna domanda fatta (vincolo del compito). Le 3 correzioni sono raccomandate e "decise da Claude, da rivedere".

### Registri non scritti
Review Log, decision log e learnings log **not persisted**: sarebbero aggiunte a file già esistenti in `~/.gstack`, e il
vincolo è non modificare file esistenti. Campi del Review Log: `{"skill":"plan-ceo-review","status":"issues_open",
"unresolved":3,"critical_gaps":0,"mode":"HOLD_SCOPE","scope_proposed":0,"scope_accepted":0,"scope_deferred":0,
"commit":"88125b6"}`. Lezione proposta (non salvata): "riga aggiunta in coda al file invece che in coda alla tabella:
dopo ogni aggiunta a una tabella, controllare che non ci sia testo tra le righe". `gstack-review-read` lanciato:
nessuna voce di revisione utile nel registro. Telemetria: nessuna (TELEMETRY off, consenso non dato).

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 5 | ISSUES OPEN | mode: HOLD_SCOPE, 0 critical gaps; 0 CRITICO, 0 ALTO, 0 MEDIO, 3 BASSO (not persisted nel registro) |
| Outside Review | codex (plan-review, automatico) | Independent 2nd opinion | 5 | unavailable | codex non installato; Agent/Plan non offerto: no completed external review |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 0 | — | — |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | — | — |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | — | — |

- **OUTSIDE COVERAGE:** codex, plan-review, non disponibile in tutti e 5 i giri. Il revisore esterno richiesto da
  CLAUDE.md lo lancia la sessione madre.
- **CROSS-MODEL:** non applicabile (nessuna revisione esterna completata).
- **VERDICT:** nessuna revisione CLEAR. Le 8 correzioni del giro 4 sono fedeli alla fonte; restano 3 BASSO di forma e
  coerenza. eng review required (non pertinente a uno studio di concorrenti: la cito solo per la regola del cruscotto).

**UNRESOLVED DECISIONS:**
- G5-R1: riga del giro 4 fuori dalla tabella della sez. 8 (VERIFIRE.md righe 176-177)
- G5-R2: "non un simulatore" (righe 71-72) contro la frase nuova su Verilator (righe 68-69)
- G5-R3: riga 81 non collegata al conto 125 milioni di cicli = 1 kHz; "1 kHz" a riga 69 senza "(conto)"
