# plan-ceo-review sul ricontrollo del mercato (giro 3, 19/12/2026)

- **Skill:** gstack `plan-ceo-review` 1.111.7.0 (`/root/.claude/skills/gstack/plan-ceo-review/SKILL.md`), letta per
  intero con `sections/preamble.md` e `sections/review-sections.md` (1.933 righe). Istanza nuova e separata.
- **Modo:** HOLD SCOPE, profondità "solo strategia e correttezza dei numeri". Deciso dal chiamante; deciso da Claude, da
  rivedere. Le domande della skill (modo, design doc, learnings, TODO) hanno preso la raccomandazione: deciso da
  Claude, da rivedere.
- **Bersaglio:** `docs/rtl-fpga/mercato/ricontrollo/RICONTROLLO.md` dopo le correzioni del giro 2 (commit 54a2e4d,
  HEAD, ramo `claude/agenti`), e quello che lo stesso commit tocca in `MERCATO.md` §10-bis e in
  `lab/rtl-fpga/mercato/ricontrollo/` (`git diff 8304d44 54a2e4d`).
- **Non lanciati, per vincolo del chiamante:** `gstack-skill-start`, telemetria, `gstack-*-log`, Codex, `git fetch`,
  commit e push. Lanciati solo strumenti di lettura: `gstack-plan-reality rows --phase ceo`, `gstack-decision-search
  --scope branch --recent 50` (uscita vuota).
- Nessun file del repo modificato tranne questo. Le uscite dei conti rifatti sono in `/tmp/g3/` (fuori dal repo).

## Esito

**PULITO: 0 CRITICO, 0 ALTO, 0 MEDIO, 2 BASSO.**

Tutti i conti rifatti escono uguali alle uscite salvate. Le correzioni del giro 2 sono giuste: ognuno dei rilievi dei
tre revisori del giro 2 è corretto nel testo o nei programmi, e la soglia, il campione D1 e il "34 su 36" ora dicono
quello che i dati reggono. Restano due piccole imprecisioni di numero, una delle quali entrata con la correzione del
giro 2 in `MERCATO.md` §10-bis (rilievo 1). Nessuna cambia un gruppo, la soglia o la conclusione.

## Conti rifatti (da `lab/rtl-fpga/mercato`, uscite in `/tmp/g3/`, `diff` con i file salvati)

| Comando | Risultato |
|---|---|
| `python3 -I ricontrollo/terzo_modo.py` | uscita 0; uguale a `uscita_terzo_modo.txt` (A 7, B 12, C1 82, C2 17, D1 156, D2 6; fuori 4/12/81/15/99/6; 10 "1" senza la parola) |
| `python3 -I ricontrollo/terzo_modo.py --senza-sponsor` | uscita 0; uguale a `uscita_terzo_modo_senza_sponsor.txt` |
| `python3 -I ricontrollo/estrapola.py` | uscita 0; uguale a `uscita_estrapola.txt` (29,4; 149,0; `2x - y > 49`, minimo 25; `x - y > 65`, minimo 66; 13,6%) |
| `awk -F';' -f ricontrollo/estrapola.awk dati/gruppi-per-azienda.csv` | uscita 0; uguale a `uscita_estrapola_awk.txt` |
| `python3 -I ricontrollo/costo_terzo.py` | uscita 0; uguale a `uscita_costo_terzo.txt` (46.84, 5.55, 2.203, 1.58, 2.43, 5.22, 11.46: 7 righe) |
| `grep -F` dei 7 numeri nei file del repo | i 6 numeri in `calcoli/uscita_costo.txt` e `_awk.txt`; 2.203 in `calcoli/uscita_piccoli.txt` riga 8 e `_awk.txt` riga 7 |
| `python3 -I ricontrollo/intervalli.py` e la riga awk del commento | uscita 0; uguale a `uscita_intervalli.txt` (73,5%); awk `73.5` |
| `python3 -I ricontrollo/conta_d1_github.py` | uscita 0; uguale a `uscita_conta_d1_github.txt` (70; 7 con risultati) |
| `python3 -I ricontrollo/campione.py`; `awk -f ricontrollo/c1_emulatore.awk ... \| sort` | uguali a `uscita_campione.txt` e `uscita_c1_emulatore.txt` (fuori 45 con, 36 senza) |
| `git diff 8304d44 54a2e4d --stat -- dati calcoli` | vuoto: gli ingressi e i conti di `MERCATO.md` §9 non sono cambiati dal giro 2 (lì rifatti byte per byte) |

## Correzioni del giro 2: giuste?

| Rilievo del giro 2 | Correzione nel commit 54a2e4d | Controllo fatto (giro 3) | Verdetto |
|---|---|---|---|
| "massimo 28,5%" sulle D1 (tutti e tre i revisori) | §4: "il campione non dà nessun limite"; riga D1 tolta da `intervalli.py` | `campione-d1.csv` letto con `csv`: 15 righe da 4 campi; 11 cercate, 16 ricerche, 1 con dati (Neuchips), 10 "nessun dato" o simili | giusta |
| soglia "solo se ... e nessuna D1 è C1" | `2x − y > 49` e `x − y > 65` | `(81 + y) / (16 + x) < 2` ⇔ `2x − y > 49`; con y ≥ 0 serve x ≥ 25 (81/41 = 1,976; 81/40 = 2,025). `81 + y < 16 + x` ⇔ `x − y > 65`, x ≥ 66 (66 ≤ 99, possibile). Python e awk uguali | giusta |
| riserva sui tassi delle D1 tolta | rimessa: "I tassi in D1 possono essere diversi ... il campione non li misura" | testo §4 righe 78-79 | giusta |
| "95%, una coda" | "limite basso di un intervallo al 95% a due code" | Clopper-Pearson con k = n = 12: limite basso a due code = 0,025^(1/12) = 0,735 | giusta |
| "per tutte e 36 un solo annuncio" | "34 delle 36 (Quadric 2, EdgeCortix annuncio + comunicato Cadence)" | fonti di `dati/prove.csv` per le 36, divise sul `\|`, senza "fondi:": 34 con una, Quadric e EdgeCortix con due, come scritto | giusta |
| "70 senza risultati" | "63 senza risultati e 7 scartati a mano", `conta_d1_github.py` | i 7 (Ainekko, ByteDance, Canaan, ESWIN, Espressif, Lightelligence, u-blox) sono tutti in `dati/github-controllo.md` righe 33-47 con "no"; le altre 63 hanno solo righe con 0 risultati (nessun campo vuoto) | giusta |
| GreenWave "poteva cambiare un gruppo" | "che ha anche VCS, quindi non cambiava gruppo" | `gruppi-per-azienda.csv`: GreenWave Radios sim_comm 1. Velaura e Celero uvm 1, sim_comm 0 ("senza altri strumenti di C1"): giusto; Morse Micro gruppo A: giusto | giusta |
| `costo_terzo.py` "9 numeri" | "7 numeri" | stampa 7 righe | giusta |
| `;` senza virgolette nei CSV | virgolette aggiunte | `campione-d1.csv`: tutti 4 campi; `fonti-verificate.csv`: 37 righe, tutte 6 campi | giusta |
| `MERCATO.md` §10-bis "tre modi" e "36 senza emulatore" | "i gruppi in tre modi"; "al massimo 36 aziende C1 non nominano un emulatore" | "tre modi" giusto; la frase sul 36 ha un errore nuovo | **in parte** (rilievo 1) |
| tabella §7, riga del giro 2 | "PULITO 0/0/2/3, 0/0/2/6, 0/0/1/4" | `03-...giro2.md` 0/0/2/3; `04-review-giro2.md` riga 173 "C 0 / A 0 / M 2 / B 6"; `revisore-esterno.md` riga 17 "0, 0, 1, 4" | giusta |

## Fonte letta (WebFetch, 19/12/2026)

- **EdgeCortix**, comunicato Cadence del 2/6/2021 (una delle due fonti di EdgeCortix fra le 36):
  "EdgeCortix uses additional Cadence solutions, including the Xcelium Logic Simulator"; Palladium e Protium solo nel
  menu del sito, non per EdgeCortix. Coerente con i dati (sim_comm 1, emulatore 0) e con "36 ... che non nominano".

## Rilievi

### 1. BASSO: `MERCATO.md` §10-bis "al massimo 36 aziende C1 non nominano un emulatore": sono 37, e il "massimo" è nel posto sbagliato

Cosa dice: `MERCATO.md` righe 415-416, scritte dal commit 54a2e4d: "numeri nuovi (fuori dalla Cina, al massimo 36
aziende C1 non nominano un emulatore)".

Prova:
- Conto su `dati/gruppi-per-azienda.csv` (python, `zona == fuori`, `gruppo == C1`): emulatore 0 → **37**; emulatore 0 e
  fpga 0 → **36**; emulatore 0 e fpga 1 → 1 (Olix: cocotb 1, uvm 1, fpga 1). Il documento tiene separati emulatore e
  prototipi FPGA (`MERCATO.md` §3, definizioni di A e B), quindi le C1 che "non nominano un emulatore" sono 37.
- `RICONTROLLO.md` §5 riga 88 dice la cosa giusta: 36 "non nominano né un emulatore né prototipi FPGA", e "È un
  massimo" vale per quante **non usano** un emulatore (Arm è fra le 36 e usa Palladium). Il numero di quelle che "non
  nominano" è misurato esatto (36 senza nessuno dei due), non un massimo.

Effetto: chi legge solo `MERCATO.md` trova un numero sbagliato di 1 e un limite attaccato alla parte misurata. Nessun
gruppo né la conclusione cambiano.
Correzione proposta: "36 aziende C1 non nominano né un emulatore né prototipi FPGA (è un massimo di quelle che non ne
usano uno: Arm usa Palladium)".

### 2. BASSO: "sarebbero 13,5 delle 99" è 13,4

Cosa dice: `RICONTROLLO.md` riga 77: "il tasso di Verilator è 13,6% (sarebbero 13,5 delle 99)".

Prova: 16 / 118 × 99 = **13,42** (python). 13,5 viene dal tasso già arrotondato (0,136 × 99 = 13,46). Lo stesso
documento, riga 73, dice "A+B passerebbe da 16 a 29,4", cioè 16 + 13,4 (`uscita_estrapola.txt` riga 2). Nessun programma
stampa 13,5.

Effetto: nessuno sul giudizio (13,4 e 13,5 sono entrambi lontani da 25 e da 66). Correzione: "13,4".

### Osservazioni (non sono rilievi)

- §4 riga 78 "chi ha una fonte pubblica è di solito più grande" non ha un conto dietro; è scritto come motivo per cui i
  tassi "possono essere diversi", non come dato, quindi non porta a una conclusione. Se si vuole tenerlo, si può
  segnare STIMATO.
- La tabella di §7 avrà bisogno della riga del giro 3 (lavoro del chiamante, non un errore).

## Parte strategica (sezioni della skill, HOLD SCOPE, solo strategia)

- **0A Premessa:** il problema vero resta "il lavoro veloce ha saltato qualcosa che ribalta il giudizio sul Piano B?".
  Dopo tre giri la risposta del documento è stabile: no, e dice dove non sa (D1, banchi delle C1).
- **0B Cosa c'è già:** il giro 2 ha aggiunto un solo programma piccolo (`conta_d1_github.py`) che legge i file già nel
  repo: giusto, nessun doppione.
- **0C Dove porta:**
  ```
  OGGI (MERCATO.md)            QUESTO RICONTROLLO               TRA 12 MESI
  gruppi su fonti pubbliche -> numeri confermati 3 volte;    -> misure sui banchi dei clienti C1
  D1 = 99 fuori dalla Cina     soglie 25 e 66 scritte;          (G, q1, licenze): §5 ultimo punto
                               D1 ancora quasi tutto ignoto
  ```
- **0D / 0E:** nessuna scelta di approccio; modo HOLD SCOPE (deciso dal chiamante, da rivedere). Nessuna nuova
  decisione di approccio è servita.
- **0G HOLD:** scopo minimo e giusto; nessuna aggiunta proposta. Le correzioni dei rilievi 1-2 sono dentro lo scopo
  (due frasi).
- **0I:** chi riprende deve sapere che le soglie (25 e 66 delle 99 D1) sono la parte che regge la conclusione, e che
  il tasso vero delle D1 non è misurato.
- **Sezioni 1-10:** è un rapporto di numeri, senza codice di prodotto, servizi, dati utente o rilasci. Architettura,
  sicurezza, prestazioni, osservabilità, rilascio: nessun rilievo (non si applicano). Errori dei programmi:
  `conta_d1_github.py` legge con `csv` e si ferma con errore se manca una colonna; nessun errore muto trovato. Prove
  (sez. 6): ogni conto nuovo o cambiato ha il secondo modo (`estrapola.py`/`.awk`, `intervalli.py`/riga awk) o un
  controllo a mano rifatto qui (`conta_d1_github.py` contro `github-controllo.md`). Sez. 10: reversibilità 5/5 (solo
  documenti). Sez. 11: SALTATA (niente interfaccia).
- **Mappa dei guasti (a livello di capacità):**

| Capacità | Cosa può andare storto | Salvato? | Chi lo vede |
|---|---|---|---|
| Gruppi A-D | errore in `prove.py` | sì: terzo modo dai file grezzi | `diff` |
| Soglia D1 | condizione sbagliata | sì: ora disuguaglianze esatte, python e awk | `uscita_estrapola*.txt` |
| Campione D1 | "nessun dato" contato come "no" | sì: tolto il limite | testo §4 |
| Riassunto in `MERCATO.md` | numero non uguale a `RICONTROLLO.md` | no | rilievo 1 |
| C1 senza emulatore | "0" da annunci | sì, scritto come massimo in §5 | testo |

- **Righe di realtà:**
  - REALITY: premise-table finding 27 affermazioni controllate (tabella delle correzioni e conti sopra), 25 giuste, 2 da correggere (rilievi 1-2), unverified=0 docs/rtl-fpga/mercato/MERCATO.md:415
  - REALITY: already-done n/a `git fetch` vietato dal chiamante; HEAD locale 54a2e4d contiene le correzioni docs/rtl-fpga/mercato/ricontrollo/RICONTROLLO.md:1
  - REALITY: surface-check pass i comandi del ricontrollo girano con uscita 0 e danno i file del repo lab/rtl-fpga/mercato/ricontrollo/conta_d1_github.py:4
  - REALITY: binding-decisions pass `gstack-decision-search` vuoto; regole di `CLAUDE.md` (secondo modo, etichette, niente oltre i dati) rispettate docs/rtl-fpga/mercato/ricontrollo/RICONTROLLO.md:75
  - REALITY: numbers finding ogni numero rifatto dai dati e uguale, tranne 13,5 (è 13,4) e 36 (sono 37 senza emulatore) docs/rtl-fpga/mercato/ricontrollo/RICONTROLLO.md:77
  - REALITY: deferred-asks pass nessuna issue collegata; tutti i rilievi del giro 2 corretti docs/rtl-fpga/mercato/ricontrollo/RICONTROLLO.md:123
  - REALITY: pr-count n/a nessuna pull request (lavoro su `claude/agenti`) docs/rtl-fpga/mercato/ricontrollo/RICONTROLLO.md:1
  - `gstack-plan-reality check` non lanciato (la riga already-done non si può fare senza fetch).

## Voce esterna

Non lanciata da questa istanza: Codex vietato dal chiamante, e la riserva della skill (agente `Plan` in background con
`TaskStop`) non è fra i miei strumenti. Il revisore esterno nuovo lo lancia il chiamante (regola di `CLAUDE.md`).
OUTSIDE_VOICE_UNAVAILABLE.

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 3 | CLEAR (PULITO: 0 C, 0 A, 0 M, 2 B) | mode: HOLD_SCOPE, 0 critical gaps |
| Outside Review | non lanciato (vincolo del chiamante: niente Codex; riserva nativa non disponibile) | Independent 2nd opinion | 0 | unavailable | no completed external review |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 0 | — | — |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | — | — |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | — | — |

- **OUTSIDE COVERAGE:** codex, plan-review, non lanciato per vincolo del chiamante; nessuna revisione esterna
  completata da questa istanza.
- **Registro:** `gstack-review-log` non lanciato (vincolo del chiamante): questa riga non è salvata (not persisted).
- **VERDICT:** CEO CLEARED (PULITO, 0 critici e 0 alti); eng review required (il chiamante usa `review` sui programmi).

NO UNRESOLVED DECISIONS
