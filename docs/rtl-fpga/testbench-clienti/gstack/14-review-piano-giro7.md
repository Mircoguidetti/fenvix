# Review gstack, giro 7: correzioni del giro 6 (diff `b2f7122..83ef030`, solo `PIANO-v4.md`)

Skill: gstack `review` (gstack 1.111.7.0, non aggiornato: l'avviso 1.112.1.0 è stato ignorato come chiesto), modalità
"full review" con `--all-specialists`, non interattiva. Ramo `claude/agenti`, commit rivisto `83ef030`, base `b2f7122`.
Data 17/12/2026. Ai punti di scelta: raccomandazione presa, *deciso da Claude, da rivedere* (domande su telemetria e
learnings fra progetti saltate: avrebbero cambiato la configurazione di gstack, vietato).

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (rilanciato in `/tmp/giro7`):** `ISA.md` r. 3-6 e 175; `modello_rif.py` r. 59-60 (controllo che `isa`
  sia un intero uguale a 1; nota: le righe sono 59-60, non 58-59 come nel compito, ma il piano non cita quelle righe);
  i compilatori che scrivono `'isa': 1`; `costi_v4.py` rilanciato (uguale a `risultato_costi_v4.txt`: stimato 1.752,40,
  riserva 936,12, tetto 3.818,16); `costo_parte2.py` e `costo_parte2.awk` rilanciati (14,50 e 29,00 €; tetto con la
  voce 3.847,16); il resto del piano: sezione 1, tabella 3, sezione 5 (regola dei contratti), scambio sovrapposto
  (giorni 33-36), fase 3 ("corri da solo", piano B), fase 5 (C6), fase 5b, sezioni 7 e 9; ricerca di "v1.1" in tutto
  `docs/rtl-fpga` e `lab/rtl-fpga` (nessuna rimasta).
- **NON verificato:** il revisore esterno (un'altra istanza di Claude) e i 10 specialisti in agenti separati non sono
  partiti da qui: in questa sessione non c'è lo strumento Agent e il comando `claude` del container non è autenticato
  ("Claude Code isn't signed in inside this container"). Codex non è installato. Gli specialisti e l'audit dei casi
  limite li ho applicati io nello stesso passaggio: non sono indipendenti. Il revisore esterno va lanciato da chi mi ha
  chiamato.

## Step 0-1.5: base e ambito

- Base: `b2f7122` (data nel compito). `DIFF_LINES: 155` (147 sono il rapporto del giro 6; il bersaglio sono le 3 frasi
  di `PIANO-v4.md`, 8 righe). PR type: docs.
- `REVIEW_MODE: multi-agent (--all-specialists)`. `Dispatching 10 specialists: security, data-migration, api-contract,
  design, performance, state-machines, testing, maintainability, simplification, cross-cutting.` Lancio in agenti:
  **non possibile** (sopra); eseguiti in linea.
- Piano legato al ramo: nessuno (niente PR, niente `docs/designs/`). Plan completion audit: not run (no plan is bound
  to this branch and no docs/designs/ file matches). Intento preso dal messaggio del commit e dal rapporto del giro 6.

```
Scope Check: CLEAN
Intent: (1) versione ISA intera (isa = 2) al posto di "v1.1"; (2) dire nelle sezioni 1 e 7 che alcune voci a pagamento delle aggiunte del 17/12 sono fuori dal tetto 3.818,16 €
Delivered: 1 frase in sezione 1, 1 cella della tabella della fase 3, 1 frase sotto la tabella della sezione 7
Diff read: full (PIANO-v4.md, 3 hunk)
Undeclared behavior changes: none
```

## Step 3.5: scansioni

- `GATE_SUMMARY: listed=0 eligible=0 inspected=0 unread=0 tagged={} unmatched=2` → nessun file di test o CI.
- `BANNED_TERMS: none` (il repo non ha una lista).
- Contributor mode: off (nessuna PR).

## Step 4: passaggio principale

### Controlli che tornano

1. **`isa` = 2 per la regola "corri da solo" — giusto.** ISA.md r. 175: "`isa` (= 1)"; `modello_rif.py:59`
   `if type(doc.get('isa')) is not int or doc['isa'] != 1:`; i compilatori scrivono `'isa': 1`. Il numero dopo 1 è 2.
   Il cambio alza davvero la versione: ISA.md r. 5 la alza "Dal primo utilizzatore (fase 3)", e il piano dice che la
   regola la chiede chi fa la fase 3 (cella r. 395) e che sta sul cammino critico prima di F3.1 (r. 466-467): a quel
   punto la fase 3 usa già l'ISA. Sezione 5 del piano (r. 130-133): "Ogni modifica alza la versione". Coerente.
2. **`isa` = 3 per lo scambio sovrapposto — coerente con l'ordine del piano.** L'ISA v2 dello scambio sovrapposto si
   scrive nei giorni 33-36 (r. 309-313), dopo la regola (fase 3, prima di F3.1); i cambi della fase 5 ($display,
   $finish, memorie da file, giorni 44,5-52, r. 304-307) vengono dopo. Nessun altro cambio dell'ISA è messo prima del
   giorno 33 nel piano. Nessun "v1.1" resta nel repo (ricerca in `docs/rtl-fpga` e `lab/rtl-fpga`).
3. **Le tre voci fuori tetto (sezione 7) — giuste.** Piano B della parte 2: "fino a 29,00 €" = 2 sintesi
   (`risultato_costo_parte2.txt`, rifatto in Python e awk: 29,00; 3.818,16 + 29,00 = 3.847,16, come r. 403). Prove su
   FPGA della 5b: r. 495 "da chiedere con la 5b" (fino a 8,90 € su f2.6xlarge e 71,21 € su f2.48xlarge, non nella
   tabella). Ore in più di C6: r. 457 "se servono ore in più ... con il sì di Mirco". Nessuna delle tre è dentro
   `costi_v4.py` (il totale rilanciato resta 3.818,16). La frase della sezione 1 rimanda alla sezione 7 "sotto la
   tabella", dove la frase c'è.

### Rilievi

**B1 — BASSO (confidenza 9/10) `docs/rtl-fpga/PIANO-v4.md:395` — la fonte citata per "la versione è un numero intero"
non lo dice.**
La cella dice "campo `isa` = 2, ISA.md r. 5: la versione è un numero intero". Prova (`/tmp/giro7/prove_isa.txt`):

```
ISA.md r. 5:   Dal primo utilizzatore (fase 3: core vero su FPGA) ogni cambio alza la versione (`isa` nel JSON del programma) e
ISA.md r. 175: - `NOME.fnxp.json`: `isa` (= 1), parametri della macchina ...
modello_rif.py:59:  if type(doc.get('isa')) is not int or doc['isa'] != 1:
```

La r. 5 dice solo che la versione è il campo `isa`; che sia un intero lo dicono la r. 175 (`= 1`) e il modello di
riferimento (r. 59). Il numero 2 è giusto, quindi nessun costo o calendario cambia: per questo è BASSO.
Correzione proposta: "(campo `isa` = 2: ISA.md r. 5 e r. 175, `modello_rif.py` r. 59 accetta solo interi)".

**B2 — BASSO (confidenza 7/10) `docs/rtl-fpga/PIANO-v4.md:21-22` e sezione 9 — il "sì a parte" per le ore in più di
C6 non è nella sezione 9.**
La frase nuova della sezione 1 dice che ogni voce fuori tetto ha "un sì a parte", e la sezione 1 dice anche (r. 26)
che Mirco decide "solo le cose elencate nella sezione 9". Prova (`awk '/^## 9\./,/^## 10\./' PIANO-v4.md | grep -n
"C6\|ore in più\|5b\|parte 2\|riserva"`): escono solo la voce 7 ("ogni voce a pagamento della riserva") e la voce 9
("Sì alla fase 5b"). Il piano B della parte 2 è coperto dalla voce 7 (r. 403 lo dice), le prove su FPGA della 5b dalla
voce 9 ("da chiedere con la 5b", r. 495); le ore in più di C6 non sono una voce della riserva (non sono in
`costi_v4.py`) e nessuna voce della sezione 9 le nomina. Il sì è comunque scritto in fase 5 (r. 457), quindi nessuna
spesa parte senza sì: per questo è BASSO.
Correzione proposta: nella voce 7 della sezione 9 aggiungere "le ore in più di C6 (fase 5) e le prove su FPGA della
5b, sezione 7 sotto la tabella".

Note senza voto (non sono errori provati):
- `isa` = 2 vale se la regola si scrive dopo che la fase 3 usa l'ISA (ISA.md r. 3-4: prima del primo utilizzatore si
  corregge sul posto, senza alzare la versione). Con il piano com'è scritto (la chiede la fase 3) è così.
- Il piano B della 5b (simulatore commerciale del cliente, r. 497-499: "ogni passo che costa si chiede prima") non è
  nella lista della sezione 7; le licenze sono del cliente e NON VERIFICATE, il costo per noi non è dimostrato.

## Step 4.5: specialisti (in linea, non in agenti separati)

| Specialista | Esito |
| --- | --- |
| security | NO FINDINGS (solo testo, nessun segreto) |
| data-migration | NO FINDINGS (nessuno schema) |
| api-contract | B1 (la versione del contratto ISA: numero giusto, fonte citata imprecisa); nessun cambio di formato in questo diff |
| design | NO FINDINGS (nessuna interfaccia) |
| performance | NO FINDINGS |
| state-machines | NO FINDINGS (`SCOPE_STATE_MACHINE=false`) |
| testing | NO FINDINGS (programmi dei costi rilanciati, uguali) |
| maintainability | NO FINDINGS da difetto |
| simplification | Simplification: lean already — nothing to cut. |
| cross-cutting | B2 (coerenza fra sezioni 1, 7 e 9) |

SPECIALIST REVIEW: 2 findings (0 critical, 2 informational) from 10 specialists (in linea). PR Quality Score: 9/10.

## Step 4.7: QA esplorativa (smoke)

| Prova | Comando | Atteso | Esito |
| --- | --- | --- | --- |
| 001 | `python3 -I lab/rtl-fpga/piano-v4/costi_v4.py` | uguale a `risultato_costi_v4.txt` | pass |
| 002 | `python3 -I lab/rtl-fpga/testbench-clienti/costo_parte2.py` | 14,50 / 29,00; 3.832,66 / 3.847,16 | pass |
| 003 | `awk -F, -f costo_parte2.awk ../dati/listino-14-12/prezzi_price_list_api.csv` | stesse righe | pass |
| 004 | `grep -rn "v1\.1"` in `docs/rtl-fpga`, `lab/rtl-fpga` (*.md) | nessun "v1.1" per l'ISA | pass |
| 005 | `sed -n '5p;175p' ISA.md`, `sed -n 59p modello_rif.py` | r. 5 dice "intero"? | fail → B1 |

## Step 4.8: audit dei casi limite

EDGE-CASE AUDIT (inline): nessun difetto oltre a B1 e B2. Caso limite controllato: l'ordine dei numeri di versione se
lo scambio sovrapposto arrivasse prima della regola (allora la regola prenderebbe 3): con il calendario del piano
(regola prima di F3.1, ISA v2 dal giorno 33) non succede; è nelle note. L'audit in un agente separato (richiesto da
`--all-specialists`) non è partito per lo stesso motivo degli specialisti.
CODEX_MODE: not_installed — Codex not installed; outside coverage unavailable.

## Pre-Landing Review

Pre-Landing Review: 2 issues (0 critical, 2 informational) — INCOMPLETE per gstack (specialisti e audit non in agenti
separati, nessuna voce esterna).

- [INFORMATIONAL] (confidence: 9/10) docs/rtl-fpga/PIANO-v4.md:395 — fonte "ISA.md r. 5" per "numero intero": la r. 5
  non lo dice (B1, BASSO). Fix proposto sopra; non applicato (compito: solo rapporto).
- [INFORMATIONAL] (confidence: 7/10) docs/rtl-fpga/PIANO-v4.md:21-22 — ore in più di C6 senza voce nella sezione 9
  (B2, BASSO). Fix proposto sopra; non applicato.

Gate edits: none detected (0 listed, 0 read; patterns: RH-1,RH-3,RH-4,RH-12,RH-13,RH-14,RH-15,RH-16; unlisted idioms: none)

## Esito del giro 7

- Rilievi per voto: CRITICO 0, ALTO 0, MEDIO 0, BASSO 2 (B1, B2).
- Le due correzioni del giro 6 sono giuste nella sostanza: `isa` = 2 e poi 3 tornano con ISA.md, il modello di
  riferimento e l'ordine del piano; le tre voci fuori tetto e i 29,00 € tornano con i programmi rilanciati.
- **Esito: PULITO** (zero critici e alti provati). I due bassi vanno corretti o scritti con il motivo, e la correzione
  ripassa da un revisore nuovo.
- Revisore esterno: **non lanciato da questa sessione** (niente Agent, `claude` non autenticato, niente Codex). Per la
  regola di CLAUDE.md il giro non è finito finché il chiamante non fa girare un'altra istanza di Claude con solo i file e
  la domanda.
