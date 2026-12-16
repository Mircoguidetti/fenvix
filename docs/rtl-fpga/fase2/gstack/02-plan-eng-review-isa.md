# gstack plan-eng-review: contratto ISA v1 (`contratti/ISA.md`, `contratti/isa.csv`)

- Skill: gstack `plan-eng-review` 1.111.7.0, 16/12/2026 (sessione `409-1797387620-08fe0927`), scritto **prima** del
  codice del modello di riferimento. Bersaglio fisso: la bozza `docs/rtl-fpga/contratti/ISA.md` e `isa.csv`
  (scelta C, percorso nominato). Aggiornamento di gstack disponibile (1.112.0.0): non fatto, gli strumenti esterni non
  si toccano.
- Già deciso (PROGETTO-fase2 T1, rapporto 01, giri 1-7 PULITI dal 3): core come Manticore (16 bit con riporto, 2.048
  registri, latenza L, `LUT` a 4 ingressi, memoria locale parametro, 4.096 istruzioni), `SEND`/`XSEND`, tabella unica
  `isa.csv`, modello Python di riferimento più modello C++.
- Contesto gstack: brain non raggiungibile (nessuna cache); nessun design doc né piano CEO per il ramo (il progetto è
  PROGETTO-fase2.md: offerta di `/office-hours` saltata, *deciso da Claude, da rivedere*); ricerca nei learnings solo
  di progetto (nessun learning; impostazione `cross_project_learnings` lasciata vuota, non è una scelta per questo
  passo); Aside non c'è; nessun TODOS.md; `git log` sui contratti: solo FNX-IR, nessun revert.
- Approvazioni dentro la skill: Mirco ha chiesto di non ricevere domande tecniche; ogni scelta qui sotto è la
  raccomandazione, **deciso da Claude, da rivedere** (regola di CLAUDE.md), nessuna rientra nei casi 1-5.

## Step 0: Scope Challenge

- **Cosa c'è già:** semantiche FNX-IR in `fase1/fnxir/ops.py` (riferimento del compilatore, non del modello);
  lettore `fnx.py`; nessun codice ISA esistente. Il modello di riferimento non riusa niente della fase 1: esegue
  istruzioni, non FNX-IR (così resta indipendente dal compilatore).
- **Minimo:** contratto + tabella + `isa.py` (codifica) + `modello_rif.py` + prove. Il modello C++ viene dopo (T4).
- **Complessità:** file proposti 6 (ISA.md, isa.csv, isa.py, modello_rif.py, test_isa.py, test_modello.py), classi
  nuove 1-2 (Programma, Macchina). Sotto la soglia (8 file / 2 servizi): domande di B saltate.
- **Ricerca:** Aside assente; ricerca web non necessaria per scelte già RIPORTATE da Manticore nel progetto.
- **Completezza:** prove di ogni istruzione, di ogni regola stretta e di ogni campo della codifica (sotto).
- **Distribuzione:** nessun artefatto da pubblicare; niente CI (le Actions costano minuti dell'account: caso 1).
- Risultato: **scope accepted as-is**.

### Reality rows
| Riga | Esito | Prova |
|---|---|---|
| premise-table | pass, unverified=0 | Manticore: PROGETTO-fase2.md righe 28-33 (RIPORTATO); 65 bit per `LUT` con codice da 5 bit: 5 + 5 × 11 + 5 = 65 (conto); 16.384 parole × 2 byte = 32 KiB; conteggi delle operazioni: `awk` sui `.fnx` (ISA.md "Cosa ha verificato") |
| already-done | pass | `git log -- docs/rtl-fpga/contratti/`: solo FNX-IR; nessun `isa` nel repo |
| surface-check | pass | nessun comando esterno nuovo (solo Python 3) |
| binding-decisions | pass | `gstack-decision-search`: nessuna decisione di ramo; decisioni vincolanti = PROGETTO-fase2 T1-T4 rispettate |
| numbers | pass | ogni numero in ISA.md con etichetta; 1,5 milioni di operazioni del Rocket a 64 core = `letture-anticipate.txt` (1.517.711) |
| deferred-asks | pass | nessuna issue collegata |
| pr-count | pass | nessuna PR (lavoro sul ramo, PR chiede il sì di Mirco) |

REALITY: premise-table pass unverified=0, premesse con ricevuta docs/rtl-fpga/fase2/PROGETTO-fase2.md:28
REALITY: already-done pass nessun codice ISA nel repo docs/rtl-fpga/contratti/FNX-IR.md:1
REALITY: surface-check pass nessun comando esterno nuovo docs/rtl-fpga/contratti/ISA.md:7
REALITY: binding-decisions pass T1-T4 del progetto rispettate docs/rtl-fpga/fase2/PROGETTO-fase2.md:41
REALITY: numbers pass ogni numero con etichetta e fonte docs/rtl-fpga/contratti/ISA.md:16
REALITY: deferred-asks pass nessuna issue collegata docs/rtl-fpga/fase2/PROGETTO-fase2.md:1
REALITY: pr-count pass nessuna PR, solo il ramo claude/agenti docs/rtl-fpga/REGISTRO-GSTACK.md:1

## 1. Architecture review

Due forme (design-twice):
- **A (scelta):** codifica binaria da 64 bit già in v1, con `isa.csv` come unica fonte di codice, campi e intervalli;
  assemblatore e decodificatore generati dalla tabella; il modello esegue le parole decodificate.
- **B:** programmi come liste di tuple in JSON, codifica rimandata alla fase 3.
- Profondità: A nasconde dietro `isa.py` (due funzioni, `codifica`/`decodifica`) tutti i tetti dei campi; con B i
  tetti (11 bit per registro, 15 bit per `#base`) si scoprirebbero solo in fase 3. A costa circa 1 ora in più.
- Bandiere rosse: *lista sincronizzata a mano* evitata (una tabella, il C++ si genera da lei, T4); *informazione in
  due posti*: i tempi della rete stanno nel compilatore (T3 passo 6) e nel modello, **di proposito** (due versioni
  indipendenti: se non coincidono, il modello si ferma con "lettura prima dell'arrivo"); nessuna altra bandiera.

Rilievi:
- [INFORMATIONAL] (confidence: 9/10) ISA.md §2 punto 2 (bozza) — "emette la sua istruzione `i` al ciclo `i`" e
  "`NOP n` occupa n cicli" si contraddicono. Correzione di testo (nessuna scelta): emissione al ciclo dopo la fine
  della precedente.
- [INFORMATIONAL] (confidence: 8/10) ISA.md §2 punto 3 (bozza) — "entro il ciclo VCPL" non diceva se compreso né come
  conta l'invio. Correzione di testo: t + L ≤ VCPL, t + L + h + 1 ≤ VCPL.
- [CRITICAL] (confidence: 8/10) ISA.md §4 (bozza) — "Il core che riceve non deve scrivere lo stesso registro nello
  stesso ciclo" non dice niente di due arrivi nello stesso core: con due collegamenti in ingresso (x e y) possono
  arrivare due messaggi insieme, e la FPGA avrebbe bisogno di due porte di scrittura dalla rete. D1.
- [CRITICAL] (confidence: 8/10) ISA.md §2 punto 5 (bozza) — "leggere un registro con una scrittura in volo" non
  copriva l'invio: il registro di arrivo si poteva leggere mentre il messaggio era in viaggio. D2.
- [INFORMATIONAL] (confidence: 8/10) ISA.md §6 (bozza) — niente diceva cosa valgono i bit sopra la larghezza
  nell'ultima parola: il confronto con l'interprete potrebbe passare o fallire a caso. D3.

## 2. Code quality review
- [INFORMATIONAL] (confidence: 8/10) ISA.md §2 punto 5 — le costanti fuori intervallo (`#k` > 15, `#w` = 0, ...) non
  erano un errore scritto. Correzione: errore dell'assemblatore e del decodificatore.
- [INFORMATIONAL] (confidence: 7/10) ISA.md §2 — `LLD` fuori misura è un errore, ma FNX-IR dà 0: la regola del
  compilatore (riportare l'indirizzo e scegliere 0 con `MUX`) va scritta nel contratto. Scritta.
- [INFORMATIONAL] (confidence: 7/10) ISA.md §2 — la regola `LLD`/`LST` per indirizzo non è controllabile dal
  compilatore, che non conosce gli indirizzi: scritto che il compilatore evita la finestra per tutta la memoria RTL.

## 3. Test review

Framework: nessuno dichiarato in CLAUDE.md; la fase 1 usa programmi `test_*.py` eseguiti con `python3` (stesso modo).

```
CODE PATHS (proposti)                                   
[+] motore/isa.py                                       
  ├── leggi_tabella()          [GAP] campi sovrapposti, codici doppi, bit fuori 0-63 → errore
  ├── codifica(istr)           [GAP] ogni istruzione, valori casuali e ai limiti; fuori intervallo → errore
  └── decodifica(parola)       [GAP] andata e ritorno; bit fuori dai campi, codici 25-29 → errore; LUT 30/31
[+] motore/modello_rif.py                               
  ├── semantica di ogni istruzione   [GAP] contro formule scritte nel test, valori ai bordi (0, 0x7FFF, 0x8000, 0xFFFF)
  ├── catene larghe ADD/ADDC, SUB/SUBB+GETC, MUL/MULH a 64 bit [GAP] contro interi Python
  ├── tempi: L, NOP n, VCPL     [GAP] lettura a t+L−1 → errore, a t+L → nuovo; programma lungo, effetto oltre VCPL → errore
  ├── rete: arrivo t+L+h, giro del toro, collisione, due arrivi, lettura prima dell'arrivo [GAP]
  ├── memoria: LST con p=0, finestra LLD/LST, fuori misura [GAP]
  ├── XSEND: consegna fra FPGA, casella vuota o doppia [GAP]
  └── mappa dei nomi: parole, bit sopra w → errore, padrone/copie [GAP]
COVERAGE: 0/15 (codice non ancora scritto)  |  GAPS: 15, tutti nel piano delle prove
```

Prove richieste (ognuna con la sua carta del valore):
- `motore/test/test_isa.py` — Value: protects=codifica senza sovrapposizioni e con i tetti di §7; fails_when=un campo
  cambia posto o larghezza; why_new=nessun codice ISA; seam=none; no_claim=che il core vero decodifichi uguale.
- `motore/test/test_modello.py` — Value: protects=semantica e regole strette di §2-§6; fails_when=una regola si rompe
  (latenza, riporto, rete, memoria, scambio, nomi); why_new=nessun modello; seam=none; no_claim=la velocità.
- **Prova delle prove** (regola "nessuna prova senza un errore che prenderebbe"): un elenco di guasti messi apposta
  nel modello (riporto sbagliato, latenza L − 1, salti della rete senza giro, `LST` con p ignorato, scambio non
  consegnato, maschera dei bit sopra w tolta): ognuno deve far fallire almeno una prova.
Piano delle prove salvato anche in `~/.gstack/projects/Mircoguidetti-fenvix/root-claude-agenti-eng-review-test-plan-20261216-022608.md`.

## 4. Performance review
- [INFORMATIONAL] (confidence: 8/10) ISA.md §8 (bozza) — un solo JSON con le istruzioni in esadecimale: sul Rocket a
  64 core circa 1,5 milioni di operazioni FNX-IR (MISURATO) diventano milioni di istruzioni (STIMATO), decine di MB di
  testo e milioni di stringhe Python in memoria. D4.
- Modello Python: una istruzione per core per ciclo in Python puro; per M-GEN (Rocket piccolo) va bene, per i chip
  grandi c'è il modello C++ (T4). Scala STIMATA, non misurata: si misura con il codice.

## Outside voice (revisore esterno di CLAUDE.md, giro 1)
Codex non installato (`CODEX_MODE: not_installed`): riserva nativa, agente `Plan` in background con timer di 5 minuti;
il rapporto è arrivato prima del timer (timer fermato). Ha ricevuto solo i file e la domanda.
- ALTO, provato con un controesempio (contatore calcolato in FPGA 0 e usato in FPGA 1): §6 voleva tutti i posti
  uguali a fine Vcycle prima dello scambio, ma le copie si riempiono solo con lo scambio → il modello si fermerebbe su
  ogni corsa con F > 1. Accettato: posto padrone letto prima dello scambio, copie controllate dopo (D5).
- MEDIO, provato (L = 14, `SEND` a sé stesso al ciclo 0 e `ADD` allo stesso registro al ciclo 1): due valori diversi
  visibili dal ciclo 15 senza una regola su chi vince. Accettato: al più un effetto in volo per registro (D2 allargata).
- BASSO, provato: R e W sono detti parametri ma la codifica li limita. Accettato: tetti scritti in §1.
- Esito: NON PULITO (1 ALTO). Le correzioni vanno a un revisore nuovo (giro 2).

## Decision ledger
Tutte: **deciso da Claude, da rivedere** (raccomandazione della skill; Mirco ha chiesto di non ricevere domande
tecniche). Nessuna rientra nei casi 1-5 di "Autorizzazione".

| ID | Scelta | Opzioni | Scelta fatta | Motivo |
|---|---|---|---|---|
| D1 | arrivi dalla rete per core e ciclo | A) al più 1; B) 2 (uno per collegamento) | A | una porta di scrittura dalla rete; da rivedere in fase 3 con il circuito |
| D2 | effetti in volo sullo stesso registro | A) al più 1 (anche `SEND`), lettura in volo vietata; B) regola di precedenza | A | niente ordine da definire fra pipeline e rete; più semplice per tre esecutori (Python, C++, FPGA) |
| D3 | bit sopra la larghezza | A) sempre 0, controllato; B) qualsiasi, mascherati alla lettura | A | prende le maschere dimenticate dal compilatore; `SEQ` e confronti larghi restano esatti |
| D4 | file del programma | A) JSON + binario little-endian; B) solo JSON | A | milioni di istruzioni; il binario è quello che la fase 3 carica |
| D5 | registri usati in più FPGA | A) padrone + copie controllate dopo lo scambio; B) controllo prima dello scambio | A | rilievo ALTO del revisore esterno, B è sbagliata |

Approval readiness: PASS (D1-D5, decisioni automatiche autorizzate da CLAUDE.md, segnate da rivedere).

## NOT in scope
- Modello C++ (T4, passo dopo M-GEN); generazione del suo decodificatore da `isa.csv` (lì).
- Core vero su FPGA, frequenze, porte della rete (fase 3).
- Salti e cicli nel programma: il modello BSP statico non ne ha bisogno.

## What already exists
- `fase1/fnxir/ops.py`: semantiche FNX-IR, usate dal compilatore e dalle prove, non dal modello.
- `fase1/fnxir/interprete.py`: riferimento del confronto (T5), non cambia.

## Failure modes
| Percorso | Guasto realistico | Coperto da | Visibile? |
|---|---|---|---|
| codifica | campo fuori intervallo scritto troncato | errore dell'assemblatore + prova | sì, errore |
| tempi | compilatore usa un valore prima che arrivi | errore "lettura in volo" | sì |
| rete | due messaggi sullo stesso collegamento | errore "collisione" | sì |
| memoria | lettura dopo la scrittura dello stesso ciclo | non vedibile dal modello (semantica del compilatore) | no, ma il confronto con l'interprete a ogni ciclo lo prende (T5) |
| nomi | maschera dimenticata | errore "bit sopra w" | sì |
Nessun buco critico (ogni guasto silenzioso nel modello è preso dal confronto con l'interprete).

## Worktree parallelization strategy
Sequential implementation, no parallelization opportunity.

## Implementation Tasks
- [ ] **T1 (P1, human: ~4h / CC: ~1h)** — `motore/isa.py` — tabella, codifica, decodifica con tutti i controlli
  - Surfaced by: Architecture, forma A; Code quality, costanti fuori intervallo. Files: `lab/rtl-fpga/fase2/motore/isa.py`. Verify: `python3 motore/test/test_isa.py`
- [ ] **T2 (P1, human: ~1g / CC: ~2h)** — `motore/modello_rif.py` — semantica, tempi, rete, memoria, scambio, nomi, regole D1-D5
  - Surfaced by: Architecture D1-D3, D5; Performance D4. Files: `lab/rtl-fpga/fase2/motore/modello_rif.py`. Verify: `python3 motore/test/test_modello.py`
- [ ] **T3 (P1, human: ~4h / CC: ~1h)** — prove e prova delle prove (guasti messi apposta)
  - Surfaced by: Test review. Files: `lab/rtl-fpga/fase2/motore/test/`. Verify: ogni guasto fa fallire una prova.

## Completion summary
- Step 0: Scope Challenge — scope accepted as-is
- Reality rows: 7/7 applicable rows emitted (PLAN_REALITY sotto), 0 unverified premises
- Architecture Review: 5 issues found
- Code Quality Review: 3 issues found
- Test Review: diagram produced, 15 gaps identified
- Performance Review: 1 issues found
- NOT in scope: written
- What already exists: written
- TODOS.md updates: 0 items proposed to user
- Failure modes: 0 critical gaps flagged
- Unresolved decisions: 0 in this review
- Outside voice: Claude subagent (Plan, nativo), completed, 3 rilievi (1 ALTO, 1 MEDIO, 1 BASSO), tutti accettati
- Parallelization: 1 lane, 0 parallel / 1 sequential
- Lake Score: 5/5

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 0 | — | — |
| Outside Review | Claude subagent (Plan), native fallback | Independent 2nd opinion | 1 | unavailable (codex), in-host completed | 3 findings, all accepted |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 1 | issues_open | 24 issues (9 sezioni + 15 test gaps), 0 critical gaps |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | — | — |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | — | — |

- **OUTSIDE COVERAGE:** codex non installato; riserva nativa Claude (Plan) completata, 1 ALTO, 1 MEDIO, 1 BASSO, corretti;
  il giro 2 di un revisore nuovo rilegge le correzioni.
- **VERDICT:** Eng review con rilievi tutti risolti nel contratto; pronto per il codice dopo il giro 2 PULITO.

NO UNRESOLVED DECISIONS

### Revisore esterno, giro 2 (istanza nuova, solo file e domanda): PULITO, 0 CRITICI, 0 ALTI, 3 BASSI
Ha controllato con un suo programma la codifica (nessuna sovrapposizione, larghezze come §7), rifatto i conteggi
MISURATI e la traduzione di ogni operazione FNX-IR. Bassi corretti: intestazione e "Verificato" di ISA.md aggiornati;
PROGETTO-fase2 T1 allineato (niente `PRED` né `SLEEP`); `XSEND` verso una casella fuori da `scambi` è un errore.
Le correzioni le rilegge il revisore del passo seguente (modello di riferimento), insieme al codice.
