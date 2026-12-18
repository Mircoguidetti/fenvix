# 19 — plan-eng-review sul progetto N5, giro 4 (`PROGETTO-n5.md` dopo le correzioni del giro 3)

- **Skill:** gstack `plan-eng-review` (commit gstack `c2a5f2a`, letta da `/tmp/gstack/plan-eng-review/`: `SKILL.md`,
  `sections/preamble.md`, `sections/review-sections.md` letta tutta (1.788 righe), `sections/checklist.md`,
  `manifest.json`). Fatta a mano da un'istanza di Claude (revisore), 18/12/2026. Gli script `gstack-*` non ci sono
  (`~/.claude/skills/gstack` non esiste): dove la skill li chiama ho scritto "script assente" e ho fatto il passo a mano.
- **Bersaglio (fisso):** `docs/rtl-fpga/n5-clock/PROGETTO-n5.md`, sha256 `22138395…5c156d73b`, commit `60beee2`
  (HEAD `4b92590`, ramo `claude/agenti`); correzioni del giro 3 = `git diff 9d2a25d HEAD -- PROGETTO-n5.md`.
- **Contesto letto:** rapporti 17 e 18 (tutti); `contratti/FNX-IR.md` (§1-§2, note, §5, limiti); `fase1/banco/`
  (`confronto.py` tutto, `verilator.py` tutto); `PROVA-DIVISORE.md` non riletto oltre a quanto citano 17 e 18.
- **Prove:** solo in `/tmp/er19/d9/` (chip nuovo `n.v`, scritto da me, diverso dai chip dei giri 3: `c.v`, `c3.v`,
  `n5c.v`). Strumenti: `source /home/claude/strumenti/ambiente.sh` (Verilator 5.054). Copie compilate con le opzioni del
  banco (`--vpi --public-flat-rw`; copia 0 `--x-initial 0 --x-assign 0`, randReset 0; copia 1 `--x-initial unique
  --x-assign 1`, randReset 1), più una copia senza opzioni (`objc`) per un controllo.
- Nessun file del repo è cambiato tranne questo rapporto. Niente commit.
- Ai punti di approvazione ho scelto la raccomandazione: ogni scelta è segnata **"deciso dal revisore, da rivedere"**.

## Esito in breve

**NON PULITO: 0 critici, 1 alto provato, 1 medio, 2 bassi.**

Cosa regge (provato oggi):
- **D9, confronto stretto con la copia 0 a ogni tick:** sul chip `n.v` (due clock, salita e discesa, reset attivo basso
  su tre registri di due domini, reset attivo alto, registro con valore iniziale e reset attivo basso, registro senza
  reset, memoria scritta in un dominio e letta nell'altro), 11 calendari (anche con primo tick attivo 1 e 2) × 3 semi ×
  4 lunghezze del reset iniziale: **0 fermate false su 132 corse**. Il modello è scritto in due modi (calendario diretto
  come D8; tabella su H con `fnx_tick` come D3): uguali in tutte le 132 corse.
- **I guasti messi apposta si vedono** (tabella sotto): fronte perso al primo tick attivo, reset senza fronte, `e`
  aggiornato male (finestra del reset, anche con primo tick attivo ≠ 0), registro del revisore esterno del giro 3,
  guasto dopo 40 tick attivi, fase sbagliata. Ogni corsa "non vista" è un guasto che su quegli ingressi non cambia
  niente (controllato caso per caso). Il rilievo ALTO del giro 3 (rapporto 18) è chiuso davvero.
- **D10, impulso di reset fra due tick attivi:** in Verilator resetta (54 corse su 66 con differenze), e la regola di
  D10 lo ferma. Questa parte della correzione è giusta.

Cosa non regge (ALTO, nuovo, introdotto dalla correzione del giro 3):
- **A1:** la regola nuova di D10 permette a un reset di cambiare **solo** nell'`eval` di un fronte. Ma se un reset si
  **attiva** nella stessa `eval` di un fronte, Verilator e il modello danno risultati diversi (**66 corse su 66**), e la
  regola passa. Al contrario la forma del banco D9 (reset cambiato in un'`eval` senza fronte, poi il fronte) dà 0
  differenze e la regola la ferma (66 su 66). La regola accetta la forma sbagliata e ferma quella giusta.

## Cosa ho verificato / cosa NON ho verificato

**Verificato (programma, oggi, `/tmp/er19/d9/`):** le 132 corse senza guasti e le 6 × 132 con guasti (`matrice.sh`);
il caso del revisore esterno del giro 3 (valore iniziale + reset attivo basso, nessun reset vero, `q` tenuto) sul chip
nuovo; 9 forme di guidare Verilator × 66 corse per D10 (`matrice10.sh`); il caso minimo di A1 a mano, con le opzioni
del banco e senza opzioni (stesso risultato).

**NON verificato:**
- Il banco D9 vero, Interprete2, `abbassa.py`, il guscio: non esistono. Le prove usano un banco a mano che segue il
  testo di D9 e un modello a mano che segue D3, D6, D8.
- `dpretet/async_fifo` e il "chip nostro" di T6 contro il confronto stretto: non esistono ancora nel flusso. La frase
  del piano "sui chip di prova di N5 ... 90 corse" vale per il chip del revisore del giro 3 (e ora per `n.v`), non per i
  chip di T6 (vedi consiglio C2).
- Valori `'x` del Verilog che CIRCT risolve in modo diverso da `--x-assign 0`: non provati oggi (il giro 3 ne ha
  provato uno: nessuna differenza). Con il confronto stretto un caso così darebbe una fermata (direzione prudente),
  coperta dal piano B di D9.
- Che la domanda a Mirco su D12 sia stata fatta (PROGETTO r. 137): non c'è traccia nel repo; non l'ho verificato.
- Ricerca sul web: non fatta (Aside e Codex assenti); nessun rilievo dipende dal web.

## Passi della skill fatti (in ordine)

| Passo della skill | Fatto | Note |
|---|---|---|
| Scope gate | Sì | bersaglio nominato dal chiamante (eccezione 2): niente menu |
| Preamble `gstack-skill-start` | Script assente | modo degradato: sessione lanciata da un altro agente; niente telemetria |
| Shared preamble `e9d45b034bd7` | Letto | |
| Brain Context | Script assente | nessun digest |
| Aside / ricerca web | Aside assente (`which aside`: niente) | "Search unavailable — proceeding with in-distribution knowledge only." |
| Design Doc Check | Script assente | "No design doc found" |
| Prerequisite Skill Offer (`/office-hours`) | Saltato | sessione lanciata da un agente (la skill lo salta) |
| Review record e write policy | Sì | file del rapporto = questo file (chiesto dal chiamante) |
| Prior Learnings | Script assente | domanda cross-project: B (solo progetto), deciso dal revisore, da rivedere; non salvata. Applicati a mano i learnings proposti nel rapporto 17: `verilator-primo-eval-opzioni` (la semantica di A1 invece **non** dipende dalle opzioni: provato), `p1-finestra-tick0` (chiuso dal confronto stretto) |
| Retrospective learning (`git log`) | Sì | 4 commit sul piano (`eb8d595`, `304562b`, `9d2a25d`, `60beee2`), nessun revert. Area che si ripete: tick 0 nel banco (giri 1-3, ora chiusa) e regola del guscio (giro 3, ancora aperta) |
| Confidence Calibration + Pre-emit gate | Sì | ogni rilievo con riga citata e prova |
| Scope Challenge A (reality rows a mano) | Sì | `gstack-plan-reality` script assente |
| Scope Challenge B (complessità) | Sì | scatta (≥ 8 file, ≥ 2 classi nuove) |
| Scope Challenge C | Sì | |
| Sezioni 1-4 | Sì | |
| Outside Voice | Non disponibile | `gstack-config` assente; Codex non installato (`which codex`: niente); nessuno strumento Agent/Plan in questa sessione |
| TODOS.md | Sì | il file non esiste; proposte non salvate |
| Approval readiness, Required outputs, rapporto finale | Sì | |
| Review Log, dashboard, `gstack-review-read` | Script assente | campi scritti sotto come **non salvati** (Report-back) |
| Learning hooks | Script assente | proposti sotto, non salvati |
| EXIT PLAN MODE GATE | Controlli 1-4 sul file; 5 non soddisfatto (script assente) | non in plan mode: niente ExitPlanMode |

## Scope Challenge

### A. Valutazione

**Cosa esiste già:** convertitore v0, interprete v0, banco `confronta()` con P1, compilatore della fase 2. Nessun codice
N5 nel repo oltre `lab/rtl-fpga/n5-clock/prova-divisore`.

**Minimo che serve:** D9 ora è giusto. Serve solo riscrivere la regola dei reset di D10 (A1) e dire che i fronti di un
tick stanno in una sola `eval` (M1). Nessun cambio di architettura.

**Complessità (STIMATO dal testo, come nel giro 3):** circa 11 file nuovi o cambiati, 4 classi nuove. Il cancello B scatta.

**Search check:** nessun modello nuovo di architettura. [Layer 1]. **TODOS:** `TODOS.md` non esiste.
**Distribuzione:** nessun artefatto da pubblicare.

**Reality rows (a mano, script assente).** Premesse nuove o cambiate del giro 3 (7 premesse, unverified=1):

| Premessa del piano | Stato | Prova |
|---|---|---|
| D9: con il confronto stretto con la copia 0 a ogni tick nessuna fermata falsa (r. 109-111) | VERO sul chip `n.v` | 132 corse, 0 fermate |
| D9: i guasti di T4 (primo tick attivo, reset senza fronte con fasi ≥ 1, `e` sbagliato, registro del giro 3) si vedono (r. 115-117) | VERO | tabella dei guasti |
| D9: copia 1 = "bit che dipendono da X" (r. 112-113) | FALSO in parte | B1: anche nomi senza X, per i fronti falsi |
| D10: "un reset asincrono cambi solo in un `eval` in cui c'è anche un fronte" basta (r. 123-125) | FALSO | A1: 66/66 corse diverse con la regola che passa |
| D10: valori dell'`eval` del fronte = "stesso ordine del modello (ingressi del tick, poi fronti)" (r. 126-127) | FALSO per l'attivazione di un reset | A1, caso minimo: `acc` 0x01 contro 0x2C |
| D10: un impulso di reset fra due fronti in Verilator resetta (r. 125) | VERO | forma `impulso`: 54/66 con differenze |
| 4 aziende IA su 13 con più clock | RIPORTATO | `aziende-ai/ANALISI.md` r. 469; non verificabile da qui |

```
REALITY: premise-table finding 7 premesse, 2 false (D10), 1 falsa in parte (D9 copia 1), 1 riportata (unverified=1) docs/rtl-fpga/n5-clock/PROGETTO-n5.md:123
REALITY: already-done pass nessun codice N5 nel repo oltre prova-divisore; git log 60beee2 lab/rtl-fpga/n5-clock/
REALITY: surface-check pass confronta() chiama fronte() su vl0 e vl1 separati: per lo stretto sulla copia 0 serve un involucro, non lo stesso oggetto due volte lab/rtl-fpga/fase1/banco/confronto.py:160
REALITY: binding-decisions pass D12 ora dice che serve il sì di Mirco (r. 136-138); che la domanda sia stata fatta non è verificabile dal repo docs/rtl-fpga/n5-clock/PROGETTO-n5.md:136
REALITY: numbers pass totale 9,5-12,25 g non cambiato dal giro 3 (già rifatto in due modi) docs/rtl-fpga/n5-clock/PROGETTO-n5.md:157
REALITY: deferred-asks finding il rimedio del rapporto 18 (rilievo 2) chiedeva "un reset cambia al più una volta fra due tick attivi"; il piano ha scritto "solo nell'eval del fronte", più stretto e sbagliato docs/rtl-fpga/n5-clock/gstack/18-revisore-esterno-progetto-giro3.md:73
REALITY: pr-count pass nessuna PR prevista docs/rtl-fpga/n5-clock/PROGETTO-n5.md:4
```
`PLAN_REALITY`: script assente; controllo a mano: 7/7 righe del livello 1 presenti.

### B. Complessità (cancello scattato)

- Tagli proposti: nessuno (nessun danno concreto che li giustifichi).
- Domanda di struttura (`plan-eng-review-structure`): A) **Original arrangement** (Fnx2, Convertitore2, Interprete2,
  abbassa, calendario, banco: 6 moduli, 4 classi) — B) Smaller arrangement (calendario dentro abbassa: 5 moduli).
  Raccomandazione A: il calendario ha 4 chiamanti (D3 r. 60-61). Pending remedies non decisi qui: R1-R4.
- **Scope record:** feature answers: nessun taglio; structure: A (deciso dal revisore, da rivedere); accepted scope:
  piano com'è; pending remedies: R1-R4 (decise sotto).

### C. Rilievi della Scope Challenge

Premesse false: D10 (A1, M1); falsa in parte: D9 copia 1 (B1). Esito: **scope accepted as-is** (MODE: FULL_REVIEW).

## Controllo di D9 (confronto stretto con la copia 0 a ogni tick)

Banco a mano `/tmp/er19/d9/banco.py`, che segue il testo di D9: primo `eval` con tutto a 0; a ogni tick attivo prima
un'`eval` con gli ingressi nuovi e i clock del tick prima (uscite lette qui), poi un'`eval` con i livelli del tick
(stato letto qui); ai tick non attivi solo l'`eval` dei livelli; confronto stretto con la copia 0 di uscite e di tutto
lo stato a ogni tick attivo; copia 1 solo per l'informazione, dal secondo tick attivo. Reset attivo basso tenuto a 0
per `lungo0` tick attivi dall'avvio (0, 1, 5, 16), poi impulsi a caso ai tick attivi; reset attivo alto a caso.

| Guasto messo apposta nel modello | Visti (fermate) | Non visti: perché (controllato) |
|---|---|---|
| nessuno | **0 / 132** (nessuna fermata falsa) | — |
| fronte perso al primo tick attivo | 126 / 132 | 6: primo tick attivo con solo `cb` e `ld = 0` (semi 1-3: nessun registro cambia); con i semi 4-9 si vede in 5 su 6 |
| reset senza fronte (`e_ora = R`) | 99 / 132 | 33 = tutte le corse con `lungo0 = 0` (il reset non è mai attivo senza fronte: guasto senza effetto) |
| `e` aggiornato con `R` invece di `e_ora` | 66 / 132 | 66 = `lungo0` 0 e 1 (serve il reset attivo per almeno 2 tick attivi dall'avvio); con `lungo0` 5 e 16 visto **sempre**, anche con primo tick attivo 1 o 2 |
| `q` sbagliato dal tick attivo 3 (registro del revisore del giro 3) | 132 / 132 | — |
| registro sbagliato dal tick attivo 40 | 132 / 132 | — |
| fase sbagliata di un clock | 120 / 132 | 12 = calendario 2@0 2@0 (con periodo 2 non c'è un'altra fase ammessa) |

Caso esatto del revisore esterno del giro 3 (valore iniziale 0x12, reset attivo basso, nessun reset vero, `q` tenuto:
`NORST=1 LD0=1`): senza guasto 0 fermate; con il guasto "FERMO al tick 7 (attivo n. 3) q: modello 0x0 copia0 0x12". Nel
giro 3 lo stesso guasto non si vedeva per 597 cicli. **Il rilievo ALTO del rapporto 18 è chiuso.**

## Rilievi con voto e prova

Formato della skill: `[GRAVITÀ] (confidenza) file:riga — descrizione`. Voto del progetto: CRITICO/ALTO/MEDIO/BASSO.

### A1 — ALTO — D10: la regola "reset solo nell'`eval` di un fronte" accetta la forma che sbaglia e ferma quella giusta

`[CRITICAL] (confidenza: 9/10) docs/rtl-fpga/n5-clock/PROGETTO-n5.md:123-127 — "che un reset asincrono cambi solo in un
`eval` in cui c'è anche un fronte di un tick attivo; altrimenti si ferma con un errore (...) Gli ingressi del tick sono
i valori nell'`eval` in cui cambia il clock (...) ed è lo stesso ordine del modello (ingressi del tick, poi fronti)"`.

Nel modello (D3 r. 56-57, D6 r. 84-85, D8) un reset attivo vale **prima** dei fronti: le letture sono `mux(R, V, q)` (o
`mux(e_ora, V, q)`), quindi un registro di un altro dominio che legge un registro con reset vede già V. In Verilator,
se il reset si attiva **nella stessa `eval`** del fronte, i due blocchi partono nella stessa `eval` e il registro che
legge vede il valore **vecchio** (assegnamenti non bloccanti). Se invece il reset si attiva in un'`eval` senza fronte
e il fronte arriva dopo (la forma del banco D9), Verilator resetta subito e al fronte tutti leggono V, come il modello.

Caso minimo (MISURATO, chip `n.v`: `acc <= acc ^ d ^ rb` su `posedge ca`; `rb` con reset attivo basso a 0x3C su
`negedge cb`; prima `ra` = 0x10, `rb` = 0x11, `acc` = 0x10; poi `rst_n` 1→0 e `d` = 0):

| Forma | `rb` | `acc` | Modello D6 |
|---|---|---|---|
| `rst_n = 0; ca = cb = 1; eval()` (stessa `eval`, ammessa da D10) | 0x3C | **0x01** (= 0x10 ^ 0x11) | 0x2C (= 0x10 ^ 0x3C) |
| `rst_n = 0; eval(); ca = cb = 1; eval()` (forma D9, fermata da D10) | 0x3C | 0x2C | 0x2C |

Stesso risultato compilando senza le opzioni del banco (copia `objc`): la cosa non dipende da `--public-flat-rw`.

Prova larga (MISURATA, `/tmp/er19/d9/matrice10.sh`, 11 calendari × 3 semi × `lungo0` 0 e 5 = 66 corse per forma; regola
di D10 scritta alla lettera nel programma):

| Forma di guidare Verilator | Corse con differenze dal modello | La regola D10 si ferma | Differenze con la regola che passa |
|---|---|---|---|
| `d9`: ingressi in un'`eval` senza fronte, poi i clock (forma del banco D9) | 0 / 66 | **66 / 66** | 0 |
| `prima`: ingressi messi con un fronte non usato del tick prima | 0 / 66 | 66 / 66 | 0 |
| `stesso`: ingressi e reset nella stessa `eval` dei clock (l'unica che D10 ammette) | **66 / 66** | 0 / 66 | **66** |
| `stesso` senza cambi di reset dopo l'avvio (`NORST=1`) | 0 / 66 | 0 / 66 | 0 |
| `stesso_misto`: attivazioni dei reset in un'`eval` senza fronte, rilasci e dati con i clock | 0 / 66 | 66 / 66 | 0 |
| `impulso`: impulsi di `rst_n` fra due tick attivi | 54 / 66 | 66 / 66 | 0 |

Quindi: (1) l'errore viene solo dall'**attivazione** di un reset nell'`eval` di un fronte (`stesso` contro `NORST` e
`stesso_misto`); (2) la regola di D10 lascia passare proprio quella, con un risultato sbagliato in silenzio; (3) la
regola ferma la forma del banco D9, cioè il banco dove `tick_da_fronti()` deve essere "provata" (r. 128-129) non può
provarla senza fermarsi a ogni cambio di reset; (4) la frase "è lo stesso ordine del modello" è falsa per i reset.

Il rapporto 18 (rilievo 2, r. 73-75) aveva proposto una regola diversa ("si ferma se un reset cambia più di una volta
fra due tick attivi o cambia in un'`eval` che non è seguita da un tick attivo"): il piano l'ha resa più stretta nel verso
sbagliato. Il caso G1 del rapporto 18 era un **rilascio** del reset con il fronte, che infatti va bene (`stesso_misto`).

Perché ALTO e non CRITICO: il guscio non esiste e N5 non lo spedisce; ma la regola va scritta nel contratto in N5 (r.
127-128) e oggi permette un risultato sbagliato senza messaggio (contro D5: "messaggio, mai risultato sbagliato"), e la
forma "metto il reset, alzo il clock, una `eval`" è comune nei `main` C++ di Verilator. Rimedio (R1) sotto.

### M1 — MEDIO — D10 non dice che tutti i clock di un tick cambiano nella stessa `eval`

`[INFORMATIONAL] (confidenza: 8/10) docs/rtl-fpga/n5-clock/PROGETTO-n5.md:122-124 — "controlla che i clock arrivino col
calendario di `--clock`"`; `:177-178` (Rischi 1) — "in Verilator i due clock cambiano nella stessa `eval`".

Il piano dà per scontato che due fronti dello stesso tick arrivino nella stessa `eval` (Rischi 1), ma D10 non lo
controlla: "col calendario" si può fare guardando la sequenza dei livelli di ogni clock, e allora un banco che alza
`ca`, chiama `eval`, poi alza `cb` e chiama di nuovo `eval` passa. In Verilator la seconda `eval` vede i registri già
aggiornati dalla prima, il modello no.

Prova (MISURATA, stesso programma, forma `diviso_stesso` con `NORST=1`: ingressi con il primo clock, poi `cb` in una
seconda `eval` quando i due clock cambiano nello stesso tick): **48 corse su 66 con differenze**, e la regola D10 alla
lettera (solo la parte dei reset) passa in 36 di quelle 48. Esempio: "tick 14 (attivo n. 14) rm: modello 0x0 verilator
0xc4" (2@0 2@0). Le 18 corse senza differenze sono calendari dove i due clock non cambiano mai nello stesso tick.

Perché MEDIO: dipende da come si scrive il controllo "col calendario" (se il guscio confronta ogni `eval` con l'insieme
dei fronti del tick, si ferma); il guscio non esiste. Rimedio (R2) sotto.

### B1 — BASSO — D9: la copia 1 non elenca solo "bit che dipendono da X"

`docs/rtl-fpga/n5-clock/PROGETTO-n5.md:112-113 — "il banco stampa i nomi in cui la copia 1 è diversa dalla copia 0 (bit
che dipendono da X), contati dal secondo tick attivo"`.

Prova (MISURATA, caso del giro 3 sul chip `n.v`, `NORST=1 LD0=1`): l'elenco della copia 1 contiene `q`, `ra`, `rb`,
`o1`, `o3`. `q` ha valore iniziale 0x12 e nessun X: è diverso solo per il reset falso della copia 1 al primo `eval`
(porte da 1 a 0: copia 1 dà `ra` = 0xA5, `rb` = 0x3C, `q` = 0xED subito, riga `R` della copia 1). Chi legge l'elenco
crede che quelle uscite dipendano da valori non inizializzati. Solo informazione: nessun risultato sbagliato.
Rimedio (R3): "nomi diversi nella copia 1 (bit che dipendono da X **o dai fronti falsi della copia 1 al primo `eval`**)".
Lo stesso vale per il piano B (maschera P1 "solo sui nomi senza reset asincrono"): un registro senza reset che legge un
registro con reset (qui `acc` legge `rb`) e le uscite (`o1`, `o3`) prendono la differenza del reset falso; il limite
scritto del piano B va detto così.

### B2 — BASSO — testo vecchio rimasto in D9 e in T4

`docs/rtl-fpga/n5-clock/PROGETTO-n5.md:119-120 — "Guasti messi apposta al tick 0 (fronte perso, reset senza fronte, fase
sbagliata) per provare che il banco li vede"`; `:149` (T4) — "con i guasti al tick 0 e il tick 0 solo sulla copia 0".

Dopo il giro 3 D9 dice "stretto con la copia 0 a ogni tick" e dà un elenco nuovo dei guasti (r. 115-117, "primo tick
attivo"). La frase vecchia di r. 119-120 ripete un elenco diverso con "tick 0", e T4 descrive ancora la regola del giro
2 ("tick 0 solo sulla copia 0"), quella che il rapporto 18 ha mostrato cieca per 597 cicli. Chi scrive il banco da T4
può rifare la regola vecchia. Rimedio (R4): un solo elenco dei guasti (quello nuovo più "fase sbagliata"), e in T4
"confronto stretto con la copia 0 a ogni tick, copia 1 solo informazione".

## Rilievi del giro 3 ricontrollati

| Rilievo del giro 3 | Correzione nel piano | Regge? | Prova di oggi |
|---|---|---|---|
| 18-1 ALTO: con il tick 0 tutto stretto `mai_stretti` vuoto, guasto di 597 cicli non visto | stretto con la copia 0 a ogni tick, copia 1 informazione (r. 109-114) | **Sì** | caso del giro 3 su `n.v`: visto al tick attivo 3; 132 corse senza guasti, 0 fermate |
| 17-M1: "tick 0" contro "primo tick attivo" | ora tutto stretto: la parola non conta più per vedere i guasti | **Sì** (resta testo vecchio, B2) | `reset_subito` ed `e_da_R` visti anche con primo tick attivo 1 e 2 |
| 17-M2: la maschera P1 nasconde la finestra del reset | niente maschera | **Sì** | `e_da_R` visto in 66/66 corse con `lungo0` ≥ 5 |
| 18-2 MEDIO: guscio, valori dell'`eval` del fronte e impulsi | D10 riscritto (r. 122-129) | **No**: impulsi sì, ma la regola dei reset è sbagliata | A1 (66/66), M1 (48/66) |
| 17-B1: frase su `--public-flat-rw` | r. 41-43 | **Sì** | lettura |
| 17-B2: D12 senza il sì di Mirco | r. 136-138 | **Sì** (testo); domanda non verificabile dal repo | lettura |

## Decision ledger

Tutte le risposte = raccomandazione, **deciso dal revisore, da rivedere** (autorizzato dal chiamante). Sono correzioni
di testo e di prove dentro un piano già concordato, a costo 0 €.

### R1: regola dei reset del guscio (A1)
Finding: A1, ALTO, 9/10, PROGETTO-n5.md:123-127, revisore.
Plan baseline: "un reset asincrono cambia solo in un `eval` con un fronte di un tick attivo; ingressi = valori dell'`eval` del fronte" (correzione del giro 3).
Runtime evidence: `matrice10.sh`: `stesso` 66/66 diverse con la regola che passa; `d9`, `prima`, `stesso_misto` 0/66 diverse con la regola che si ferma; caso minimo `acc` 0x01 contro 0x2C.
Comparison grid:

| Scelta | Oggi | A | B |
|---|---|---|---|
| Reset che si **attiva** nell'`eval` di un fronte usato | ammesso (sbaglia) | fermata con errore | ammesso |
| Reset che cambia in un'`eval` senza fronte usato (forma D9, `prima`) | fermata | ammesso, al più un cambio fra due `eval` di tick attivi | fermata |
| Reset che si **rilascia** nell'`eval` di un fronte | ammesso | ammesso (conta come un cambio) | ammesso |
| Impulso fra due tick attivi | fermata | fermata (due cambi) | fermata |
| Prova nel banco D9 | — | forme `d9`, `prima`, `stesso_misto` passano con 0 differenze; `stesso` (attivazione) e `impulso` si fermano | nessuna |
| R2 (fronti in una `eval`) | in sospeso | in sospeso | in sospeso |
| Lavoro | — | testo + 5 casi nel banco, meno di 0,25 g dentro T10 (STIMATO) | 0 |

Question D1: La regola di D10 accetta l'attivazione di un reset insieme al fronte (risultato sbagliato, 66/66) e ferma la forma del banco D9 (giusta, 0/66). Raccomandazione: A perché è la regola che le misure danno giusta in tutte e 6 le forme provate e rende `tick_da_fronti()` provabile nel banco D9. ✅ nessun risultato sbagliato nelle forme provate, accetta i banchi comuni ❌ un'attivazione del reset sul fronte si ferma (copertura persa, con messaggio).
Header: Regola reset del guscio
Options:
A) Regola misurata (recommended) — attivazione con un fronte usato: errore; altrimenti al più un cambio fra due `eval` di tick attivi; cinque forme provate nel banco D9.
B) Lasciare — l'attivazione insieme al fronte dà un risultato diverso da Verilator senza messaggio.
State: approved
Actual answer: A, deciso dal revisore, da rivedere
Accepted scope: colonna A (testo di D10 e del contratto; casi `d9`, `prima`, `stesso_misto`, `stesso`, `impulso` nel banco D9 come prove di `tick_da_fronti()`).
History: —

### R2: tutti i fronti di un tick in una sola `eval` (M1)
Finding: M1, MEDIO, 8/10, PROGETTO-n5.md:122-124 e 177-178, revisore. Runtime evidence: `diviso_stesso` 48/66 diverse, regola dei reset che passa in 36.
Comparison grid: | Scelta | oggi: "col calendario" (non detto per `eval`) | A: il guscio confronta ogni `eval` con l'insieme dei fronti del tick dal calendario; un'`eval` con solo una parte dei clock del tick → errore; forma `diviso` fra i guasti del banco | B: lasciare | R1: A (fissato) |
Question D2: Raccomandazione A perché costa una frase e un caso di prova e chiude un risultato sbagliato possibile. Header: Fronti in una eval. Options: A) Una sola eval per tick (recommended) — meno di 0,1 g. B) Lasciare — dipende da come si scrive il controllo.
State: approved. Actual answer: A, deciso dal revisore, da rivedere. Accepted scope: colonna A. History: —

### R3: parole sull'elenco della copia 1 e sul piano B (B1)
Question D3: Raccomandazione A. Options: A) "bit che dipendono da X o dai fronti falsi della copia 1"; limite del piano B detto con i registri senza reset e le uscite (recommended). B) lasciare.
State: approved. Actual answer: A, deciso dal revisore, da rivedere. Accepted scope: testo di D9. History: —

### R4: testo vecchio in D9 e T4 (B2)
Question D4: Raccomandazione A. Options: A) un solo elenco dei guasti e T4 con la regola nuova (recommended). B) lasciare.
State: approved. Actual answer: A, deciso dal revisore, da rivedere. Accepted scope: testo di D9 r. 119-120 e T4. History: —

Approval readiness: PASS (R1-R4, risposte: raccomandazione, deciso dal revisore, da rivedere).

## Sezione 1 — Architettura

Rilievi: A1 (regola del guscio contro l'ordine del modello), M1 (fronti in una `eval`). Dispositions: accepted (R1, R2).

**Ordine reset/fronte (misurato):**
```
modello (D3/D6/D8):   [ingressi del tick, reset vale subito: letture = V] -> [fronti: tutti leggono V]
Verilator, forma D9:  eval A: rst_n 1->0, nessun fronte -> reset subito (rb = V)
                      eval B: fronti -> acc legge rb = V              => uguale al modello (0/66)
Verilator, stessa eval: rst_n 1->0 e fronte insieme -> rb <= V e acc <= f(rb vecchio) nella stessa eval
                                                                      => diverso (66/66)
regola D10 di oggi:   ammette "stessa eval", ferma "forma D9"         (rovesciata)
regola R1:            attivazione con un fronte usato -> errore; un cambio fra due tick attivi -> ok
```

**Flusso:** invariato dal rapporto 13. **Due forme:** come nei giri 1-3 (scelta A). **8 segnali:** nessun segnale
nuovo; il segnale 2 (informazione in più posti) resta risolto da `calendario.py`, che ora serve anche a R2 (insieme
dei fronti di un tick).

## Sezione 2 — Qualità del codice

Rilievi: B1 (parole della copia 1), B2 (testo vecchio). Dispositions: accepted (R3, R4).

## Sezione 3 — Test

Framework: script Python con `__main__` (`lab/rtl-fpga/fase1/test/`). CLAUDE.md non ha una sezione "Testing".

```
CODE PATHS                                                   USER FLOWS
[+] Banco D9 (confronto stretto copia 0)                     [+] Guscio (D10) / tick_da_fronti()
  ├── [★★★ PROVATO a mano] 0 fermate false (132 corse)        ├── [GAP] attivazione del reset con il fronte -> errore (R1)
  ├── [★★★ PROVATO a mano] 6 guasti visti (tabella)           ├── [GAP] forma D9 / prima / stesso_misto -> passa (R1)
  └── [★★ PIANO] copia 1 come informazione                   ├── [★★ PIANO] impulso fra due tick attivi -> errore
[+] D6 finestra del reset                                    └── [GAP] fronti di un tick in due eval -> errore (R2)
  └── [★★★ PROVATO a mano] e_da_R visto con lungo0 >= 5
COVERAGE (proposte): 6/9 strade con un test nel piano o provato  |  GAPS: 3
```
Legend: ★★★ comportamento + bordi + errori | ★★ caso felice | ★ prova di esistenza.

**REGRESSION RULE:** D7 cambia `converti.py`: copertura già nel piano (T8), come nei giri 1-3.

**Test da aggiungere (schede):**
- Attivazione del reset nell'`eval` del fronte — Value: protects=nessun risultato diverso da Verilator dal guscio;
  fails_when=la regola ammette l'attivazione con il fronte; why_new=A1; seam=none; no_claim=guscio vero non esiste.
- Forme `d9`, `prima`, `stesso_misto` accettate con 0 differenze — Value: protects=il guscio non ferma banchi giusti;
  fails_when=la regola vuole il reset solo con il fronte; why_new=A1; seam=none; no_claim=solo chip di prova.
- Fronti di un tick in due `eval` — Value: protects=ordine dei fronti come il modello; fails_when=il controllo guarda
  ogni clock da solo; why_new=M1; seam=none; no_claim=none beyond protects.
- Nota per i guasti di T4: `reset senza fronte` ed `e` sbagliato si vedono solo con il reset attivo per almeno 2 tick
  attivi dall'avvio e un dominio senza fronte nel primo tick attivo (misurato: con `lungo0` 0-1 non si vedono).
Tests made obsolete: nessuno.

**Test Plan Artifact (non salvato in `$GSTACK_STATE_ROOT`: script assente e altri file vietati):**
```
# Test Plan
Generated by /plan-eng-review on 2026-12-18
Branch: claude/agenti
Branch-Source: git-raw
Repo: local-only (origin non letto)
## Affected Pages/Routes
- nessuna pagina: strumenti a riga di comando in lab/rtl-fpga/n5-clock/
## Key Interactions to Verify
- tick_da_fronti() sulle forme d9, prima, stesso_misto (passa), stesso con attivazione e impulso (errore), diviso (errore)
## Edge Cases
- reset attivo basso tenuto a 0 per 5 e 16 tick attivi dall'avvio, primo tick attivo 1 e 2
  Value: protects=D6 nella finestra; fails_when=e o e_ora sbagliati; why_new=giri 3-4; seam=none; no_claim=solo chip di prova
## Critical Paths
- guscio: reset attivato insieme al fronte -> errore
  Value: protects=nessun risultato sbagliato; fails_when=regola di oggi; why_new=A1; seam=none; no_claim=guscio non esiste
## Tests to Retire
- none
## Pending Decisions
- none
```
Dispositions: accepted (R1, R2).

## Sezione 4 — Prestazioni

Nessun rilievo provato. Il confronto stretto con la copia 0 è più semplice della maschera P1 (la copia 1 serve solo per
l'elenco): nessun costo nuovo nel `.fnx`. Il controllo di R1/R2 nel guscio è per `eval`, fuori dal motore.

## Outside Voice

"Running the outside voice automatically (standard step)." Preflight a mano: `gstack-config` assente → il blocco stampa
`CODEX_MODE: disabled` (per lo script mancante, non per scelta dell'utente); Codex non installato; il ripiego nativo
(agente `Plan` in background con `TaskStop`) non c'è in questa sessione.
**Outside voice unavailable: script gstack assenti, Codex non installato, agente Plan non offerto. Fix: installare
gstack e Codex, o lanciare il revisore esterno di CLAUDE.md. Continuing to planning decisions and Approval readiness.
(OUTSIDE_VOICE_UNAVAILABLE)** Cross-model tension: saltata. Questo rapporto **non** sostituisce il revisore esterno.

## Consigli senza voto (senza prova di un errore)

- **C1.** Scrivere in D9 come si fa lo stretto con la copia 0 senza cambiare `confronto.py` (D1): `confronta()` chiama
  `fronte()` su `vl0` e su `vl1` (r. 160-161), quindi passare la copia 0 due volte la fa avanzare due volte. Serve un
  involucro come `vl1` che restituisce i valori della copia 0 e intanto fa avanzare la copia 1 e ne conta le differenze.
- **C2.** "Sui chip di prova di N5 ... non dà fermate false (90 corse)" (r. 110-111): sono chip dei revisori (ora anche
  `n.v`, 132 corse); per il chip nostro e `dpretet/async_fifo` resta da provare in T6. Scriverlo così.
- **C3.** "FNX-IR e la copia 0 partono tutti e due con registri e memorie a 0" (r. 110): i registri con valore iniziale
  partono dal loro valore in tutti e due (provato: `q` = 0x12). Aggiungere "o dal valore iniziale".
- **C4.** "NON verificato" (r. 27) dice ancora "il comportamento al ciclo 0 del reset attivo basso (si misura in T5)":
  provato da quattro revisori in quattro giri (consiglio C4 dei giri 2 e 3, non fatto).
- **C5.** D10: se un banco del cliente legge le uscite dopo aver cambiato gli ingressi e prima del fronte (come fa il
  banco D9), il guscio deve dare uscite calcolate con gli ingressi nuovi senza far avanzare il motore; il piano non dice
  se il motore della fase 5 lo permette. Da guardare quando si scrive il guscio.

## NOT in scope

- Clock generati dentro il chip, reset da registro, `seq.clock_mux`: fermati (come nei giri 1-3).
- Clock con FASE ≥ PERIODO/2: fermati (D2).
- Porte di clock con abilitazione: fermate nella v1 (D12), decisione di Mirco.
- Il guscio vero: N5 scrive solo regola e funzione (D10).
- Abilitazione nel motore (ISA): solo se T7 dà un costo alto.

## What already exists

- `confronta()` e `ModelloVerilator`: riusati da fuori con un involucro per la copia 1 (C1).
- Interprete v0: terzo giudice. S8c-bis: base di D6. Compilatore della fase 2: non cambia.
- Prove di questo giro in `/tmp/er19/d9/` (non nel repo): `n.v`, `tb.cpp`, `banco.py`, `modello_comune.py`,
  `banco10.py`, `matrice.sh`, `matrice10.sh`.

## Failure modes

| Strada nuova | Guasto realistico | Test | Gestione | Utente vede |
|---|---|---|---|---|
| banco D9 | errore di D6 nella finestra o al primo tick attivo | provato a mano (6 guasti) | fermata | chiaro |
| guscio D10 | reset attivato nella stessa `eval` di un fronte (A1) | GAP | nessuna (la regola passa) | **silenzioso** → critical gap (termine gstack) finché R1 non è fatto |
| guscio D10 | due clock dello stesso tick in due `eval` (M1) | GAP | dipende da come si scrive | **silenzioso** se il controllo guarda ogni clock da solo → critical gap finché R2 non è fatto |
| guscio D10 | forma D9 / reset cambiato senza fronte | GAP | fermata (falsa) | messaggio (copertura persa) |
| copia 1 | nomi elencati come "da X" senza X (B1) | — | solo informazione | messaggio fuorviante |

Critical gaps (termine gstack: senza test, senza gestione, silenziosi): 2. Nel voto del progetto: A1 ALTO, M1 MEDIO.

## Worktree parallelization strategy

Come nei giri 1-3: Lane A: T9 (`fase1/fnxir/`). Lane B: T1 → T2 → T3 → T4 → T5 → T6 → T10. Poi T7, T8.
Conflict flag: unire A prima di T6 (Convertitore2 usa metodi di `converti.py` che T9 cambia).

## Implementation Tasks

- [ ] **T1 (P1, umano: ~1h / CC: ~10min)** — piano/contratto D10 — regola dei reset di R1 al posto di "solo con un fronte"; togliere "è lo stesso ordine del modello"
  - Surfaced by: A1 (r. 123-127)
  - Verify: `FORMA=stesso python3 /tmp/er19/d9/banco10.py 8 3 4 1 1 600 5` deve dare l'errore della regola nuova; `FORMA=d9`, `prima`, `stesso_misto` devono passare
- [ ] **T2 (P2, umano: ~30min / CC: ~5min)** — D10 — "tutti i clock di un tick nella stessa `eval`", forma `diviso` fra i guasti
  - Surfaced by: M1 (r. 122-124, 177-178)
  - Verify: `NORST=1 FORMA=diviso_stesso python3 /tmp/er19/d9/banco10.py 2 0 2 0 2 600 5` → errore del guscio
- [ ] **T3 (P3, umano: ~15min / CC: ~2min)** — D9 e T4 — parole della copia 1 e del piano B (B1); un solo elenco dei guasti, T4 con la regola nuova (B2)
  - Surfaced by: B1 (r. 112-113), B2 (r. 119-120, 149)
_No new tasks from Sezione 4._
Ipotesi dei rapporti umano/CC: testo ~10x, test ~10x. JSONL per `/autoplan`: non scritto (altri file vietati).

## TODOS.md (proposte, non salvate: il file non esiste)

- C5 (uscite prima del fronte nel guscio): What: dire nel contratto del guscio come si danno le uscite dopo un cambio
  di ingressi senza fronte; Why: il banco D9 e molti banchi leggono lì; Cons: dipende dal motore della fase 5;
  Depends on: T10. Scelta: A) aggiungere, deciso dal revisore, da rivedere.

## Unresolved decisions

Nessuna scelta senza risposta: R1-R4 decise dal revisore (raccomandazione), **da rivedere** dal thread N5 e da Mirco.

## Completion summary

- Step 0: Scope Challenge — scope accepted as-is
- Reality rows: 7/7 righe del livello 1 scritte a mano (`PLAN_REALITY`: script assente), 1 premessa non verificata
- Architecture Review: 2 issues found (A1, M1)
- Code Quality Review: 2 issues found (B1, B2)
- Test Review: diagram produced, 3 gaps identified
- Performance Review: 0 issues found
- NOT in scope: written
- What already exists: written
- TODOS.md updates: 1 item proposed (non salvato)
- Failure modes: 2 critical gaps flagged (termine gstack; nel voto del progetto: 1 alto, 1 medio)
- Unresolved decisions: 0 in this review (4 decise dal revisore, da rivedere)
- Outside voice: unavailable (script gstack assenti, Codex non installato, agente Plan non offerto)
- Parallelization: 2 lanes, 2 parallel / 1 sequential
- Lake Score: 2/2 (le risposte con punteggio hanno preso l'opzione completa)

**Review Log (NON salvato: script `gstack-review-log` assente, e il chiamante vieta altri file).**
`{"skill":"plan-eng-review","timestamp":"2026-12-18T18:00:00Z","status":"issues_open","unresolved":0,"critical_gaps":2,"issues_found":7,"mode":"FULL_REVIEW","commit":"4b92590"}`
(issues_found = 2 architettura + 2 qualità + 0 prestazioni + 3 buchi dei test). Outcome: **Report-back** per il log.

**Learnings proposti (non salvati):**
- `pitfall` `reset-attivato-con-il-fronte`: in Verilator 5.054, un reset asincrono attivato nella stessa `eval` di un
  fronte fa leggere agli altri domini il valore vecchio del registro resettato; in un'`eval` prima del fronte, il
  valore di reset (come il modello FNX-IR). Non dipende da `--public-flat-rw` (osservato, `/tmp/er19/d9`, confidenza 9).
- `pattern` `guasti-finestra-reset`: i guasti di D6 (`e_ora`, `e`) si vedono solo con il reset attivo per almeno 2
  tick attivi dall'avvio; con 0-1 tick sono guasti senza effetto (osservato, confidenza 8).

**Next steps:** `/plan-design-review` e `/plan-ceo-review` non servono. "All relevant reviews complete." Prossimo:
correggere R1-R4 nel piano (testo), far rileggere da un revisore esterno nuovo (CLAUDE.md); poi T1.

## Suppressed findings (appendice, confidenza 3-4)

- Con il confronto stretto, un `'x` che CIRCT risolve diverso da `--x-assign 0` darebbe una fermata (prudente). Non
  provato oggi; il giro 3 ne ha provato uno senza differenze. Coperto dal piano B di D9.

## Comandi delle prove (in `/tmp/er19/d9/`, ambiente `source /home/claude/strumenti/ambiente.sh`)

```
cd /tmp/er19/d9
O="--cc --build -j 4 --vpi --public-flat-rw --no-timing -Wno-fatal -Wno-lint -Wno-style --top-module n --exe tb.cpp n.v"
verilator $O --x-initial 0 --x-assign 0 --Mdir obj0 -o Vn; verilator $O --x-initial unique --x-assign 1 --Mdir obj1 -o Vn
verilator --cc --build -j 4 --no-timing -Wno-fatal -Wno-lint -Wno-style --top-module n --exe tb.cpp n.v --Mdir objc -o Vn
printf "E 0 0 0 0 0 0 0\n" | ./obj1/Vn 1        # copia 1: "P 1 1 1 1 255", poi ra=165 rb=60 q=237 (reset falso)
./matrice.sh nessuno                            # "fermate 0 su 132 corse"
./matrice.sh fronte_perso_primo reset_subito e_da_R q_dal_3 dopo40 fase_sbagliata   # 126, 99, 66, 132, 132, 120 su 132
NORST=1 LD0=1 python3 banco.py 8 3 4 1 1 600 0 q_dal_3   # "FERMO al tick 7 (attivo n. 3) q: modello 0x0 copia0 0x12"
./matrice10.sh d9 prima stesso stesso_misto impulso diviso && NORST=1 ./matrice10.sh d9 stesso diviso_stesso
# caso minimo di A1 (stessa eval contro eval separata), uguale con obj0 e objc:
printf "E 0 0 0 0 0 0 0\nE 1 1 1 0 16 0 0\nE 0 0 1 0 1 0 0\nE 1 1 0 0 0 0 0\n" | ./obj0/Vn 0              # acc=1
printf "E 0 0 0 0 0 0 0\nE 1 1 1 0 16 0 0\nE 0 0 1 0 1 0 0\nE 0 0 0 0 0 0 0\nE 1 1 0 0 0 0 0\n" | ./obj0/Vn 0   # acc=44
```

Nota: la skill vuole una copia invariata del piano all'inizio del rapporto; qui non è copiato (resta in
`PROGETTO-n5.md`, sha256 sopra) per non raddoppiare il file: deviazione dichiarata, come nei giri 1-3.

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 0 | — | — |
| Outside Review | codex (non installato), ripiego nativo non offerto | Independent 2nd opinion | 0 | unavailable | — |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 4 (non salvati nel log) | ISSUES OPEN | 7 issues, 2 critical gaps (provati: 0 critici, 1 alto, 1 medio, 2 bassi) |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | — | — |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | — | — |

- **OUTSIDE COVERAGE:** codex, plan-review, unavailable (script gstack assenti, Codex non installato, agente Plan non
  offerto); nessun rilievo esterno. Il revisore esterno di CLAUDE.md va lanciato a parte.
- **VERDICT:** nessuna review CLEAR — eng review required. Esito per il progetto: **non pulito** (1 alto provato: A1,
  regola dei reset del guscio). D9 corretto davvero. Decisioni R1-R4 prese dal revisore, da rivedere.

NO UNRESOLVED DECISIONS
