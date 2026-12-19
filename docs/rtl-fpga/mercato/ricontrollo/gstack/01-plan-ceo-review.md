# plan-ceo-review sul ricontrollo del mercato (giro 1, 19/12/2026)

- **Skill:** gstack `plan-ceo-review` (gstack 1.111.7.0, `/root/.claude/skills/gstack/plan-ceo-review/SKILL.md`),
  letta per intero con `sections/preamble.md`, `sections/manifest.json`, `sections/checklist.md` e
  `sections/review-sections.md` (1.933 righe).
- **Modo:** HOLD SCOPE. Profondità: solo strategia e correttezza dei numeri. Deciso dal chiamante; deciso da Claude,
  da rivedere: nessuna domanda all'utente (le domande della skill hanno preso la raccomandazione).
- **Bersaglio:** `docs/rtl-fpga/mercato/ricontrollo/RICONTROLLO.md` (commit 6835746, ramo `claude/agenti`).
- **Non lanciati, per vincolo del chiamante:** preambolo con `gstack-skill-start`, telemetria, `gstack-review-log`,
  `gstack-decision-log`, `gstack-learnings-log`, Codex, voce esterna, `git fetch`. Lanciati solo strumenti di lettura:
  `gstack-plan-reality rows --phase ceo` e `gstack-decision-search` (uscita vuota).
- Nessun file del repo modificato tranne questo.

## Esito

**PULITO: 0 CRITICO, 0 ALTO, 1 MEDIO, 6 BASSO.**

La conclusione del ricontrollo ("la conclusione di `MERCATO.md` regge, il Piano B UVM serve") è giustificata.
Ho rifatto tutti i conti e sono uguali. Ho rifatto 3 conti del costo in un modo mio. Ho confrontato i log della prova
UVM rifatta con quelli del repo. Ho riletto 7 fonti. Il punto debole è il "numero nuovo" (36 aziende C1 senza
emulatore): è contato bene, ma il documento ne trae più di quanto dice (rilievo 1).

## Cosa ho letto e rifatto

| Controllo | Comando o fonte | Risultato |
|---|---|---|
| 5 comandi del ricontrollo | da `lab/rtl-fpga/mercato`: `python3 -I ricontrollo/terzo_modo.py`, `python3 -I ricontrollo/estrapola.py`, `awk -F';' -f ricontrollo/estrapola.awk dati/gruppi-per-azienda.csv`, `awk -F';' -f ricontrollo/c1_emulatore.awk dati/gruppi-per-azienda.csv`, `python3 -I ricontrollo/campione.py`, uscite in una cartella temporanea e `diff` | 4 uguali byte per byte. `c1_emulatore` ha gli stessi 3 numeri (1, 45, 36), ma le righe escono in un altro ordine: il `for (k in n)` di awk non fissa l'ordine |
| `terzo_modo.py --senza-sponsor` | `diff` con `uscita_terzo_modo_senza_sponsor.txt` | uguale |
| Terzo modo, azienda per azienda | `terzo_modo.py --per-azienda` contro le colonne azienda/zona/gruppo di `dati/gruppi-per-azienda.csv` (senza contare maiuscole e minuscole: "cina"/"Cina") | 280 su 280 uguali |
| 11 comandi di `MERCATO.md` §9 | rifatti in una cartella temporanea, `cmp` con i file del repo | 12 file su 12 uguali (`aziende-tutte.csv`, `prove.csv`, `gruppi-per-azienda.csv` e 9 uscite) |
| Costo §6, terzo modo mio (a mano in python) | 3×2,856 + 2×0,25×108,22 − 15,84; 15,84/2,856; (15,84+23+27,055)/(2,856+27,055); S_c con T_VER 107,875 µs, G 20,6, q1 3,2, banco 50%, viaggio 10 µs | 46,84; 5,55; 2,203; 1,58 e 2,43; 5,22: tutti uguali a `calcoli/uscita_costo.txt` |
| "70 D1 cercate su GitHub", "594 ricerche", "56 annunci" | python su `dati/github-org*.csv`, `github-codice*.csv`, `strumenti-annunci-nuovi.csv` | 70, 594, 56: giusti |
| Prova UVM rifatta | log in `/home/claude/uvmprova/*.log` (ore 08:01-08:02 del 19/12) contro `uvm/log/*.txt` | "Exiting due to 29 / 26 / 3 error(s)" uguali; `%Error` 33/27/4/30 uguali; esempio Antmicro `UVM_ERROR : 0` in tutti e due; Verilator 5.054 (`--version`); `git ls-remote --tags`: v5.054 è l'ultima |
| Fonti, GitHub (curl verso raw.githubusercontent.com) | Morphing Machines `VerilatorSimulator.scala`, Tachyum `README.md`, FuriosaAI `README.md`, AMD `docker/Dockerfile` | HTTP 200; 11, 3, 1 e 9 righe con "verilator", come in `fonti-verificate.csv`. FuriosaAI: "Executable pilots (Verilator + VCS + Questa)" |
| Fonti, web | verilator.org `contributors.html`; Efficient Computer (builtinsf 8531560); Neuchips (freehire) | sponsor: Fractile, Intel, Marvell, Tenstorrent e Western Digital ci sono tutti. Efficient Computer: "Own UVM-based methodology", "familiarity with FPGA prototyping flows" (R1 è giusto). Neuchips: Hsinchu, Taiwan, 6/11/2026, "Familiarity with SystemVerilog and UVM" |

Etichette controllate: i conteggi dei gruppi e il "36" sono MISURATO (sono conteggi); l'estrapolazione è STIMATO; la
prova UVM è MISURATO. Le etichette sono giuste.

## Rilievi

### 1. MEDIO: il "36 C1 senza emulatore" è contato bene, ma "primo bersaglio" e "rafforza il Piano B" vanno oltre i dati

Cosa dice il documento: riga 13, "**fuori dalla Cina, le aziende C1 senza un emulatore nominato sono 36, contro 4 del
gruppo A** (MISURATO)", presentato come "un numero nuovo che rafforza il Piano B"; righe 70-72, "Le 36 sono il primo
bersaglio del Piano B: usano UVM su un simulatore a pagamento e non hanno, nelle fonti, uno strumento più veloce".

Prove:
- **Tutte e 36 hanno una sola fonte, sempre un annuncio di lavoro.** Comando: per le 36, righe `emulatore` in
  `dati/prove.csv`. Risultato: 36 aziende con 1 fonte; 26 vengono dagli annunci letti il 18/12, 10 dal lavoro del 17/12
  (anche queste sono annunci: builtin.com, refresh.cv, personio...). Che un annuncio per un ingegnere di verifica UVM
  non nomini l'emulatore non dice che l'azienda non ne ha uno. `MERCATO.md` lo dice già ("non nominato" non vuol dire
  "non usato"), ma `RICONTROLLO.md` non lo ripete proprio dove usa il numero come bersaglio.
- **Le 36 comprendono aziende che hanno un emulatore, e lo dicono fonti pubbliche:**
  - Arm: comunicato Cadence del 5/4/2021 (Palladium Z2 e Protium X2), Tran Nguyen di Arm: "With the new Cadence
    Palladium Z2 system, we have seen up to 50% improvement in performance and 2X improvement in capacity".
  - Samsung: comunicato Synopsys del 5/9/2017, "Samsung SARC has deployed the Verification Continuum platform for
    emulation, simulation, ..." e "This includes industry-leading ZeBu® emulation, VCS® simulation".
  Nelle 36 ci sono anche Qualcomm, Apple, NXP, Infineon, STMicroelectronics, Renesas e Realtek. Non le ho cercate una
  per una.
- **Il ricontrollo non ha riletto nessuno "0" sull'emulatore.** `STIMA.md` (punto 1c) chiedeva un campione "delle prove
  'no'". `fonti-verificate.csv` controlla solo gli "1" di UVM. L'unico "0" riletto per caso (FPGA di Efficient Computer,
  R1) era sbagliato.

Effetto: il conteggio è giusto per come è definito, e la conclusione "il Piano B serve" non dipende da questo numero
(dipende dalla prova UVM e da C1 81 contro A+B 16). Però il 36 è un massimo, non il numero delle aziende senza uno
strumento più veloce, e almeno 2 delle 36 non sono un "primo bersaglio".
Correzione proposta: scrivere "36 C1 senza emulatore *nominato nell'unico annuncio letto*" e "è un massimo: Arm e
Samsung, fra le 36, usano Palladium e ZeBu (fonti sopra)". Togliere "primo bersaglio" o rileggere gli "0" su un
campione delle 36.

### 2. BASSO: "9,00" del rapporto 5-9 poggia su A = 4

Riga 63: "**il gruppo raggiungibile solo con il Piano B resta 5-9 volte quello dei test Verilator**". Il 9 è
36 / 4. Basta un'azienda in più o in meno in A per cambiarlo molto. Senza la pagina degli sponsor, A fuori dalla Cina
è 3 e le C1 senza emulatore sono 37 (`uscita_terzo_modo_senza_sponsor.txt`): 37 / 3 = 12,3. Morphing Machines, in A,
ha emulatore e FPGA "n" (nessuna fonte su questo, `gruppi-per-azienda.csv`). Il 9 va scritto come instabile (A ha 4
aziende), non come estremo di un intervallo.

### 3. BASSO: GitHub, i file con Verilator sono 15, non 16

Riga 37: "i 16 file su GitHub esistono e nominano Verilator". `grep -c raw.githubusercontent
ricontrollo/fonti-verificate.csv` dà 15. In `dati/github-esito.csv` le righe con verilator 1 sono 15. Il 16° "sì" di
GitHub (Morse Micro) è solo cocotb (`v=n c=1`), e il Verilator di Morse Micro viene dall'annuncio ("Verilator CASIM").
Le 19 aziende sono comunque coperte tutte (15 GitHub + sponsor + Morse Micro). Correzione: "i 15 file su GitHub".

### 4. BASSO: "Tutti i conti escono uguali in tre modi" è più largo del vero

Riga 10. In tre modi sono rifatti i gruppi (`gruppi.py`, `gruppi.awk`, `terzo_modo.py`) e 5 numeri del costo (a mano,
senza un programma salvato). Velocità (`velocita.py`/`.awk`) e conti piccoli (`piccoli.py`/`.awk`) restano a due
modi: il §1 non dice niente di un terzo modo per questi. Correzione: "i gruppi in tre modi, il resto in due (uguali)".
Io ho rifatto 5 numeri del costo in un terzo modo e sono uguali.

### 5. BASSO: il campione D1 non è salvato, e mancano gli intervalli promessi

- Riga 55: "cercate di nuovo con 16 ricerche web: 1 trovata ... per le altre 13 nessun annuncio leggibile".
  `fonti-verificate.csv` ha solo la riga di Neuchips. Ricerche e risultati delle altre 14 non sono in nessun file
  (`grep -rl "Salience\|Mastiska\|HyperX"` trova solo file vecchi e `uscita_campione.txt`). La regola di `CLAUDE.md`
  chiede di scrivere ogni risultato, anche una ricerca, in un file del repo.
- `STIMA.md` chiedeva un campione dichiarato "con l'intervallo di confidenza del campione". Il documento non lo dà.
  Per "12 su 12 nominano UVM" il minimo al 95% (Clopper-Pearson, 0,025^(1/12)) è **73,5%** delle C1.
  Il testo non lo gonfia (dice "12 su 12"), ma il numero va scritto.

### 6. BASSO: l'estrapolazione non può cambiare la conclusione, per come è fatta; il conto utile è la soglia

Righe 60-64. Il documento dice bene "per costruzione": con gli stessi tassi, i rapporti non cambiano. Così però il
titolo "Quanto può cambiare la conclusione" resta senza risposta. Il conto che risponde è la soglia (mio, sui numeri
del documento; caso peggiore: ogni D1 che non usa Verilator va in C1): C1 / (A+B) = (81 + 99 − x) / (16 + x)
scende sotto 2 solo se **x ≥ 50** delle 99 D1 usano Verilator, e sotto 1 solo se x ≥ 83. Oggi il tasso è 13,6%
(16 su 118), e nel campione D1 nessuna usa Verilator. Quindi la conclusione è **più solida** di come appare. Da
aggiungere.

### 7. BASSO: il §7 rimanda a una sezione che non c'è

Riga 86: "vedi `piano-b-uvm/STIMA.md`, 'Tempo reale'". `grep -n -i "tempo reale" docs/rtl-fpga/piano-b-uvm/STIMA.md`
non trova niente (il file ha 30 righe, solo la stima). Va scritta prima di chiudere il lavoro.

### Osservazioni (non sono rilievi)

- `c1_emulatore.awk` stampa le righe in un ordine non fisso: un `diff` con `uscita_c1_emulatore.txt` fallisce anche se
  i numeri sono uguali. Basta `| sort` nel comando, se si vuole il confronto byte per byte.
- Cadence (e Synopsys) in D1 sono venditori: `MERCATO.md` §1 lo dice già, con l'effetto (48,4% → 47,9%).
- EdgeCortix (fra le 36): il comunicato Cadence del 2021 citato nel repo nomina Palladium/Protium solo nel menu del
  sito, non nel testo. La classe "N" del 17/12 è corretta.

## Parte strategica (sezioni della skill, modo HOLD SCOPE, solo strategia)

- **0A Premessa:** il problema vero è "il lavoro veloce ha saltato qualcosa che ribalta il giudizio?". Il ricontrollo
  risponde in modo diretto: rifà conti, fonti e prova. Se non si facesse, il Piano B UVM si deciderebbe su un lavoro non
  riletto, contro la regola del progetto.
- **0B Cosa c'è già:** usa bene `calcoli/` e `uvm/` del repo e aggiunge solo un terzo modo indipendente (parte dai file
  grezzi, non da `prove.csv`): è la scelta giusta.
- **0C Dove porta:** oggi c'è un mercato contato su fonti pubbliche, con D al 48%. Con il ricontrollo i numeri sono
  confermati. Fra 12 mesi servono le misure che decidono il gruppo C (G e q1 sui chip dei clienti, licenze): restano
  aperte, come scrive il §5.
- **0D/0E:** nessuna scelta di approccio da fare; modo HOLD SCOPE (deciso dal chiamante).
- **0G (HOLD):** lo scopo è giusto e minimo; l'unica cosa che manca nello scopo dichiarato (`STIMA.md` 1c) è il
  controllo degli "0" (rilievo 1).
- **0I:** chi riprende il lavoro deve sapere che il 36 è un massimo (rilievo 1) e che il gruppo D non è stato ridotto.
- **Sezioni 1-10:** il documento non introduce codice di prodotto, servizi, dati utente o rilasci. Architettura,
  sicurezza, prestazioni, osservabilità e rilascio: nessun rilievo (non si applicano a un rapporto di numeri). I
  programmi nuovi (`terzo_modo.py`, `estrapola.py/.awk`, `c1_emulatore.awk`, `campione.py`) leggono CSV locali. Si
  fermano con un messaggio se un nome non si trova o se una classe è sconosciuta (`sys.exit`): nessun errore muto.
  Sezione 6 (prove): il secondo modo c'è per ogni conto nuovo; l'ordine non fisso di `c1_emulatore.awk` è
  l'osservazione sopra. Sezione 10: tutto è reversibile (5/5), solo documenti. Sezione 11: SALTATA (niente interfaccia).
- **Mappa dei guasti (a livello di capacità):**

| Capacità | Cosa può andare storto | Salvato? | Chi lo vede |
|---|---|---|---|
| Gruppi A-D | errore in `prove.py` | sì, il terzo modo parte dai file grezzi | `diff` (280 su 280 uguali) |
| C1 senza emulatore | "0" da un solo annuncio | no | non visibile nel testo: rilievo 1 |
| Campione D1 | ricerche non salvate | no | rilievo 5 |
| Prova UVM | ambiente diverso | sì, rifatta da zero, log confrontati | log in `/home/claude/uvmprova` (fuori dal repo) |

- **Righe di realtà:**
  - REALITY: premise-table finding 7 affermazioni controllate, 2 corrette (16→15, "tre modi"), 1 interpretazione oltre i dati (36), unverified=0 docs/rtl-fpga/mercato/ricontrollo/RICONTROLLO.md:13
  - REALITY: already-done n/a `git fetch` vietato dal chiamante; `git log` locale: ultimo commit 6835746 è il ricontrollo stesso docs/rtl-fpga/mercato/ricontrollo/RICONTROLLO.md:1
  - REALITY: surface-check pass i 5 comandi dichiarati girano con uscita 0 e danno le uscite del repo lab/rtl-fpga/mercato/ricontrollo/terzo_modo.py:5
  - REALITY: binding-decisions pass `gstack-decision-search` vuoto; regole di `CLAUDE.md` (etichette, secondo modo) rispettate tranne il file delle ricerche D1 docs/rtl-fpga/mercato/ricontrollo/RICONTROLLO.md:55
  - REALITY: numbers pass ogni numero rifatto dai dati grezzi, uguale docs/rtl-fpga/mercato/ricontrollo/RICONTROLLO.md:21
  - REALITY: deferred-asks finding STIMA.md 1c ("prove 'no'") e l'intervallo di confidenza non fatti docs/rtl-fpga/piano-b-uvm/STIMA.md:14
  - REALITY: pr-count n/a nessuna pull request (lavoro su `claude/agenti`) docs/rtl-fpga/mercato/ricontrollo/RICONTROLLO.md:1
  - `gstack-plan-reality check` non lanciato (scrive solo a schermo, ma la riga already-done non si può fare senza fetch).

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 1 | CLEAR (0 C, 0 A, 1 M, 6 B) | mode: HOLD_SCOPE, 0 critical gaps |
| Outside Review | non lanciato (vincolo del chiamante: niente Codex; il revisore esterno lo lancia il chiamante) | Independent 2nd opinion | 0 | unavailable | no completed external review |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 0 | — | — |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | — | — |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | — | — |

- **OUTSIDE COVERAGE:** codex, plan-review, non lanciato per vincolo del chiamante; nessuna revisione esterna completata da questa istanza.
- **Registro:** `gstack-review-log` non lanciato (vincolo del chiamante): questa riga non è salvata (not persisted).
- **VERDICT:** CEO CLEARED (PULITO, 0 critici e 0 alti); eng review required (il chiamante usa `review` sui programmi).

NO UNRESOLVED DECISIONS
