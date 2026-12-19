# plan-ceo-review sul ricontrollo del mercato (giro 6, 19/12/2026)

- **Skill:** gstack `plan-ceo-review` 1.111.7.0 (`/root/.claude/skills/gstack/plan-ceo-review/SKILL.md`, non
  modificata), letta per intero con `sections/preamble.md`, `sections/review-sections.md` (1.933 righe) e
  `sections/checklist.md`. Istanza nuova e separata.
- **Modo:** HOLD SCOPE, profondità "strategia e correttezza dei numeri". Deciso dal chiamante; deciso da Claude, da
  rivedere. Le altre domande della skill (design doc, learnings, TODO, voce esterna, prossimo passo) hanno preso la
  raccomandazione: deciso da Claude, da rivedere.
- **Bersaglio:** le correzioni del giro 5 (commit 483ed91, HEAD, ramo `claude/agenti`, albero pulito):
  `git diff bcdaa54 483ed91 -- docs/rtl-fpga/mercato docs/rtl-fpga/piano-b-uvm lab/rtl-fpga/mercato`, cioè
  `ricontrollo/RICONTROLLO.md` (§3, §7, §8 nuovi), la nota nuova di `MERCATO.md` §2 (righe 121-123),
  `ricontrollo/fonti-verificate.csv` (nuovo) e `piano-b-uvm/STIMA.md`. Domande: il testo dice solo quello che i dati
  reggono? I numeri nuovi (B 11 e C1 82 senza FuriosaAI, 8 su 16) sono giusti?
- **Non lanciati, per vincolo del chiamante:** `gstack-skill-start`, telemetria, `gstack-*-log`, Codex, `git fetch`,
  commit e push. Lanciati solo programmi in sola lettura: `gstack-plan-reality rows --phase ceo`,
  `gstack-decision-search` (nessuna decisione salvata). Rete: `curl` verso raw.githubusercontent.com, `gh search code`,
  una ricerca web (solo il nome dell'azienda e del lavoro) e WebFetch delle due pagine di furiosa.ai.
- Nessun file del repo cambiato tranne questo e `12-review-giro6.md`. Prove in `/tmp/g6/` (fuori dal repo): copia dei
  dati in `/tmp/g6/copia/`, pagine scaricate in `/tmp/g6/fonti/`.

## Esito

**PULITO: 0 CRITICO, 0 ALTO, 3 MEDIO, 3 BASSO.**

I numeri nuovi sono giusti: senza il "sì" di FuriosaAI, B fuori dalla Cina è 11 e C1 fuori dalla Cina 82, rifatto in
tre modi su una copia dei dati (sotto); 8 su 16 torna. La pagina GitHub di FuriosaAI dice davvero che sono esempi. La
conclusione non cambia, anzi si rafforza. Quello che non regge è **come** FuriosaAI è trattata: per la regola del repo
gli esempi "non contano", ma il testo la tiene come "prova debole" (rilievo 1). Da qui vengono anche i rilievi 2 e 3:
il riassunto di `MERCATO.md` dice ancora "7 su 16", e il file delle fonti citato da §3 dice ancora "confermato".

## Conti rifatti

| Controllo | Come | Risultato |
|---|---|---|
| La copia dei dati riproduce il repo | `/tmp/g6/copia`, `python3 -I calcoli/prove.py` e `calcoli/gruppi.py` | `prove.csv` e `uscita_gruppi.txt` uguali byte per byte (`cmp`) |
| Senza il "sì" di FuriosaAI | nella copia, `dati/github-esito.csv` riga 3: verilator da 1 a 0; rifatti `prove.py`, `gruppi.py`, `gruppi.awk`, `ricontrollo/terzo_modo.py` | tutti e tre: **B fuori 11, C1 fuori 82** (C1 totale 83), Verilator nominato fuori 15 |
| Senza FuriosaAI e senza sponsor | `terzo_modo.py --senza-sponsor` sulla copia | B 10, C1 fuori 83 |
| Le 36 C1 senza emulatore né FPGA | `terzo_modo.py` sulla copia | 36 uguale; con emulatore o FPGA da 45 a 46 (FuriosaAI ha ZeBu e Palladium) |
| Soglie di §4 | `estrapola.py` e `estrapola.awk` sulla copia (uscite uguali) | da 25 e 66 a **27 e 68**: "va nella stessa direzione della conclusione" è giusto |
| 8 su 16 | elenco delle 16 aziende di A e B fuori dalla Cina con le loro prove di Verilator (awk su `gruppi-per-azienda.csv` e `prove.csv`) | 7 deboli di `MERCATO.md` §2 (Intel, Google, Microsoft, AMD, NVIDIA, Marvell, Western Digital) + FuriosaAI = 8; tutte diverse |
| Il file di FuriosaAI | `README.md`, `examples/README.md`, `NOTICE.md` di `furiosa-ai/cocotbext-fcov` (raw.githubusercontent.com) | "Executable pilots (Verilator + VCS + Questa)"; gli esempi sono "a small cocotb testbench"; 3 DUT su 6 "cocotb upstream (CC0)", `NOTICE.md`: "reproduced verbatim" |
| Altre prove di FuriosaAI su GitHub | `gh search code verilator --owner furiosa-ai` | 32 risultati: 30 in `cocotbext-fcov`, 2 in `dvcon2024-functional-coverage-closure-with-python` (anche questo esempi: "examples of using the cocotbext-fcov package", `matrix_multiplier` di cocotb). Nessuna prova sul RTL del chip: "nessuna altra prova" regge anche su GitHub |
| Annunci di furiosa.ai | `curl` rifiutato dalla rete (HTTP 403); letti con lo strumento WebFetch: la pagina "senior" (`...-4005781201`) e quella trovata con una ricerca web (`furiosa.ai/career/hardware-design-verification-engineer-4005782201`, copia del 17/12 23:54 UTC) | "senior": "SystemVerilog/UVM-based methodologies", "Python-based verification environment such as cocotb", squadra "Emulation"; l'altra: "SystemVerilog/UVM based methodologies", squadra "Emulation". Nessuna nomina Verilator: **giusto** |
| Enfabrica | `ubuntu_pkgs.bzl` e `BUILD.bazel` del monorepo | riga 406 `"@verilator//:verilator-4.202.tar.gz"`; nel BUILD riga 17 `# TODO(tao): Fix verilator test target` e riga 21 commentata: come scritto |
| Orologio della macchina | `date -u` e l'intestazione `date` di raw.githubusercontent.com | uguali (08:38:40): l'orologio oggi va giusto; il dubbio tolto da `STIMA.md` non ha più motivo |

## Rilievi

### 1. MEDIO: per la regola del repo l'esempio di FuriosaAI "non conta"; il testo lo tiene come "prova debole" e dice che nessuna imprecisione cambia un gruppo

Cosa dice:
- `RICONTROLLO.md` riga 57: "per la regola di `MERCATO.md` §2 sono esempi, non il RTL del chip"; riga 59: "FuriosaAI va
  quindi fra le prove deboli".
- `RICONTROLLO.md` righe 17-19 ("In breve"): "le prove 'Verilator sì' di A e B ... dicono quello che dice il repo ... Ho
  trovato due piccole imprecisioni che non cambiano nessun gruppo (punto 6)"; riga 117: "## 6. Imprecisioni trovate
  (nessuna cambia un gruppo)". FuriosaAI non è in §6.

Prova:
- La regola: `MERCATO.md` riga 102, "copie di codice altrui, esempi, strumenti di stile e menzioni nei documenti non
  contano"; `dati/github-controllo.md` righe 9-11, "conta un 'sì' solo se ... l'azienda usa lo strumento per il suo RTL.
  Non contano: copie di codice altrui".
- I precedenti: `github-controllo.md` riga 34, ByteDance: "uvm: solo un esempio dimostrativo ... non il loro RTL (tolto
  al giro 1 della revisione)"; riga 42, Ainekko: "un esempio di Dockerfile in un documento; non è il loro banco" → "no".
- Le 7 prove deboli di `MERCATO.md` §2 sono di un altro tipo: codice dell'azienda per un RTL vero (di un altro gruppo) o
  la pagina degli sponsor, che è una fonte ammessa (tabella di §2). FuriosaAI invece cade proprio nella lista "non
  contano" (esempi, e 3 DUT su 6 copiati da cocotb).
- Ho cercato di difendere la scelta del testo: la libreria è di FuriosaAI e i suoi ingegneri di verifica fanno girare gli
  esempi su Verilator; `examples/README.md` nomina un ambiente interno per VCS/Questa. Ma la regola chiede l'uso "per il
  suo RTL", e qui il RTL è un adder, un flip-flop e un moltiplicatore di cocotb. La difesa non regge.
- Quindi, con la regola applicata come per ByteDance e Ainekko, FuriosaAI passa da B a C1: B fuori dalla Cina 11, C1 82
  (conti sopra). È un cambio di gruppo, e "In breve" e §6 dicono il contrario.

Perché MEDIO e non ALTO: i numeri giusti (B 11, C1 82) sono già scritti in tutti e due i file, la conclusione non cambia
(si rafforza: soglie 27 e 68 invece di 25 e 66). È sbagliato come sono presentati, non i numeri.

Correzione proposta (deciso da Claude, da rivedere): applicare la regola. In `dati/github-esito.csv` riga 3 verilator 0
(cocotb resta: la libreria cocotb è loro), rifare i programmi di `MERCATO.md` §9 e del ricontrollo, aggiornare i numeri
(B 11, C1 82 fuori dalla Cina e 83 in tutto, Verilator 15 su 118, soglie 27 e 68), e mettere FuriosaAI in §6 come R3
"cambia un gruppo". Se invece si vuole tenerla come "debole", scrivere perché la regola non vale qui, e togliere da "In
breve" e da §6 "nessuna cambia un gruppo".

### 2. MEDIO: il riassunto di `MERCATO.md` dice ancora "7 delle 16"; la nota nuova dice 8

Cosa dice:
- `MERCATO.md` righe 121-123 (nota nuova in §2): "le prove deboli fuori dalla Cina sono 8 su 16".
- `MERCATO.md` righe 45-46 ("In breve", punto 1): "per 7 delle 16 fuori dalla Cina la prova è debole".
- `MERCATO.md` riga 128 (subito sotto la nota): "Attenzione: per 7 delle 16 aziende ...".
- `MERCATO.md` riga 160, "Quanto cambia con le fonti deboli": parla solo della pagina degli sponsor.
- `MERCATO.md` righe 414-420 (§10-bis, il rimando al ricontrollo): non nomina FuriosaAI.

Prova: chi legge "In breve" (la risposta a Mirco) trova 7 deboli e B 12 senza riserve; la correzione è solo in una nota
di §2. Al giro 4 lo stesso tipo di problema ("§10-bis diceva ancora 'fonti di A, B ... rilette'") è stato segnato MEDIO
(`07-plan-ceo-review-giro4.md`, M1, e `revisore-esterno.md` giro 4, M1).

Correzione proposta: con il rilievo 1 applicato, aggiornare "In breve" (B 11, C1 83 in tutto), la tabella di §3 e
§10-bis; senza, almeno "In breve" punto 1 ("per 8 delle 16 ... la prova è debole ... o esempi") e una riga in §10-bis.

### 3. MEDIO: il file delle fonti citato da §3 dice ancora "confermato" per FuriosaAI; le righe nuove sono in un file nuovo, senza intestazione

Cosa dice:
- `RICONTROLLO.md` riga 48: "## 3. Fonti lette di nuovo il 19/12 (`ricontrollo/fonti-verificate.csv`)"; riga 5: i
  programmi e le uscite sono in `lab/rtl-fpga/mercato/ricontrollo/`.
- `lab/rtl-fpga/mercato/ricontrollo/fonti-verificate.csv` (37 righe, intestazione a 6 colonne, non cambiato da 483ed91):
  riga 21 "verilator;FuriosaAI;...cocotbext-fcov/HEAD/README.md;README con Verilator;HTTP 200, 1 riga;confermato";
  riga 8 Enfabrica "confermato" sul file `bazel/eda/examples/verilator/BUILD.bazel`, senza il secondo file.
- Il commit 483ed91 ha creato invece `docs/rtl-fpga/mercato/ricontrollo/fonti-verificate.csv`: 2 righe, 6 campi
  ciascuna (formato giusto), ma **senza la riga di intestazione** e in un'altra cartella.

Prova: `git show --stat 483ed91` (nessun file in `lab/`), `python3 -I` con `csv.reader` sui due file (37 righe da 6
campi; 2 righe da 6 campi), `git show bcdaa54:docs/.../fonti-verificate.csv` (non esisteva). Chi segue il rimando di §3
trova "confermato", cioè il contrario del testo.

Correzione proposta: spostare le 2 righe nel file di `lab/` (dopo la riga 21) e cambiare la riga 21 in "esempi, non RTL
del chip; prova debole" (o "non conta", secondo il rilievo 1); aggiungere alla riga 8 il secondo file di Enfabrica
(`infra/dev_container/hw_dev_v3/ubuntu_pkgs.bzl`, "verilator-4.202"); cancellare il file di `docs/`.

### 4. BASSO: "C1 82" nella nota di `MERCATO.md` si confonde con il "C1, 82" di "In breve"

Cosa dice: `MERCATO.md` riga 123: "(senza FuriosaAI, B fuori dalla Cina 11 e C1 82)"; righe 46-47 e 55: "82 nominano UVM
..." e "Il gruppo grande (C1, 82 aziende)", dove 82 è il totale con la Cina.

Prova: senza FuriosaAI il totale di C1 è 83 (`gruppi.py` sulla copia: "C1;82;1;83"). Chi legge "C1 82" nella nota può
pensare che C1 non cambi. `RICONTROLLO.md` riga 60 lo dice bene ("C1 sale da 81 a 82").

Correzione proposta: "C1 fuori dalla Cina da 81 a 82 (83 in tutto)".

### 5. BASSO: la fine del ricontrollo "08:40, MISURATO" è dopo il commit; i "4-8 minuti per giro" non hanno fonte

Cosa dice: `RICONTROLLO.md` riga 170 e `STIMA.md` riga 34: "dalle 07:49 alle circa 08:40 UTC ... (MISURATO con
`date -u`)"; `RICONTROLLO.md` riga 173 e `STIMA.md` riga 36: "4-8 minuti per giro".

Prova: il commit 483ed91, che contiene il testo, è delle 08:37:14 (`git log --format=%cd`): le 08:40 non potevano
essere misurate quando il testo è stato scritto. Il giro 6 (questo) era in corso alle 08:38-08:43 (`date -u`). Gli
intervalli fra i commit di correzione sono 10,6 minuti (giro 1: 08:00:05-08:10:43) e 6,1-6,9 minuti (giri 2-5); "4-8"
non esce da nessun file (`grep -rn "4-8 minuti"`: solo questi due punti).

Effetto: piccolo (circa un'ora resta vero). Correzione proposta: "fino alle 08:37 (commit del giro 5, MISURATO con
git), più il giro 6", e "6-11 minuti fra un commit di correzione e il successivo (MISURATO con git log)".

### 6. BASSO: il secondo annuncio di FuriosaAI non ha l'indirizzo in nessun file

Cosa dice: `RICONTROLLO.md` righe 57-59: "gli annunci di FuriosaAI (furiosa.ai, 'Design Verification Engineer' e 'Senior
Design Verification Engineer') nominano UVM, cocotb ed emulazione, non Verilator".

Prova: `grep -rn "furiosa.ai/career"` nel repo: solo la pagina "senior" (`docs/.../fonti-verificate.csv` riga 2) e
l'annuncio di emulazione del 17/12 (`prove.csv` righe 50-55). L'annuncio "Design Verification Engineer" non ha indirizzo
né citazione; la citazione salvata della pagina "senior" nomina UVM e cocotb, non l'emulazione. Quello che il testo dice
è giusto: ho letto le due pagine (tabella "Conti rifatti"); manca solo la traccia nel file delle fonti.

Correzione proposta: aggiungere nel file delle fonti la riga del secondo annuncio
(`https://furiosa.ai/career/hardware-design-verification-engineer-4005782201`, "SystemVerilog/UVM based methodologies",
Verilator non nominato) e nella riga "senior" la squadra "Emulation".

### Osservazioni (non sono rilievi)

1. Il "sì" a cocotb e a VCS/Questa di FuriosaAI viene dallo stesso README. Non cambia il gruppo (FuriosaAI ha UVM dal
   17/12) e si può difendere: chi scrive una libreria cocotb usa cocotb, e le corse su VCS/Questa vogliono licenze vere.
   Va solo tenuto presente se si applica il rilievo 1 alla riga intera.
2. `RICONTROLLO.md` §8 dice che i 5 giri sono la revisione da capo che la regola chiede. È lo stesso modo usato in altri
   lavori del repo (`gemmini/RISULTATI-GEMMINI.md` riga 177, `capacita/CAPACITA.md` riga 301): non lo segno come
   rilievo. Che basti è una scelta di Mirco.

## Parte strategica (sezioni della skill, HOLD SCOPE)

- **0A Premessa:** il problema resta "il lavoro veloce ha saltato qualcosa che ribalta il giudizio sul Piano B?". Il
  giro 5 ha trovato una prova che non regge (FuriosaAI); la risposta resta no: senza di lei il mercato "solo Verilator"
  è ancora più piccolo.
- **0B Cosa c'è già:** i programmi (`prove.py`, `gruppi.py`/`.awk`, `terzo_modo.py`, `estrapola.py`/`.awk`) bastano per
  applicare il rilievo 1 cambiando un solo valore in `github-esito.csv`; non serve codice nuovo.
- **0C Dove porta:**
  ```
  OGGI (483ed91)                   CON I RILIEVI 1-3                  TRA 12 MESI
  B 12 nelle tabelle, nota  --->   regola applicata come per    --->  misure sui banchi dei clienti C1
  "senza FuriosaAI B 11"           ByteDance: B 11, C1 82,            (G, q1, licenze), §5 ultimo punto
  fonti: "confermato"              un solo file delle fonti
  ```
- **0D / 0E:** una scelta (rilievo 1: "non conta" o "debole con motivo"); raccomandazione "non conta", deciso da Claude,
  da rivedere. Modo HOLD SCOPE (deciso dal chiamante, da rivedere).
- **0G HOLD:** scopo minimo; nessuna aggiunta proposta. Le correzioni sono un valore in un CSV, i programmi rifatti e
  qualche frase.
- **0I:** chi riprende deve sapere che cambiando `github-esito.csv` cambiano anche le uscite salvate (`uscita_gruppi*.txt`,
  `uscita_terzo_modo*.txt`, `uscita_estrapola*.txt`, `uscita_c1_emulatore.txt`) e i numeri di §4 (27 e 68).
- **Sezioni 1-10:** è un rapporto di numeri, senza codice di prodotto, servizi, dati utente o rilasci. Architettura,
  sicurezza, prestazioni, osservabilità, rilascio: nessun rilievo (non si applicano). Programmi e formati: vedi
  `12-review-giro6.md`. Sez. 10: reversibilità 5/5 (solo documenti). Sez. 11: SALTATA (niente interfaccia).
- **Mappa dei guasti (a livello di capacità):**

| Capacità | Cosa può andare storto | Salvato? | Chi lo vede |
|---|---|---|---|
| Regola "esempi non contano" | applicata in modo diverso fra aziende | no | rilievo 1 |
| Riassunto di `MERCATO.md` | non segue le note | no | rilievo 2 |
| File delle fonti | due file con lo stesso nome, quello citato non aggiornato | no | rilievo 3 |
| Numeri senza FuriosaAI | errore di conto | sì: tre programmi sulla copia, uguali | tabella "Conti rifatti" |

- **Righe di realtà:**
  - REALITY: premise-table finding 14 affermazioni controllate (tabella "Conti rifatti" e rilievi), 8 giuste, 6 da correggere (rilievi 1-6), unverified=0 (annunci di furiosa.ai letti con WebFetch dopo il 403 di curl) docs/rtl-fpga/mercato/ricontrollo/RICONTROLLO.md:59
  - REALITY: already-done n/a `git fetch` vietato dal chiamante; HEAD locale 483ed91, nessun commit dopo docs/rtl-fpga/mercato/ricontrollo/RICONTROLLO.md:164
  - REALITY: surface-check pass i comandi d'uso di `prove.py`, `gruppi.py`, `gruppi.awk`, `terzo_modo.py`, `estrapola.py`/`.awk` girano sulla copia con uscita 0 lab/rtl-fpga/mercato/calcoli/gruppi.awk:2
  - REALITY: binding-decisions finding nessuna decisione salvata (`gstack-decision-search`); la regola "esempi non contano" del repo non è applicata a FuriosaAI (rilievo 1) docs/rtl-fpga/mercato/MERCATO.md:102
  - REALITY: numbers finding B 11, C1 82, 15, 8 su 16, 36, 46, 27, 68 rifatti dai dati; "C1 82" ambiguo, "08:40" e "4-8 minuti" senza misura (rilievi 4-5) docs/rtl-fpga/mercato/MERCATO.md:123
  - REALITY: deferred-asks pass nessuna issue collegata; i 3 rilievi del giro 5 sono nel testo docs/rtl-fpga/mercato/ricontrollo/RICONTROLLO.md:164
  - REALITY: pr-count n/a nessuna pull request (lavoro su `claude/agenti`) docs/rtl-fpga/mercato/ricontrollo/RICONTROLLO.md:1
  - `gstack-plan-reality check` non lanciato (la riga already-done non si può fare senza fetch).

## Voce esterna

Non lanciata da questa istanza: Codex vietato dal chiamante, e la riserva della skill (agente `Plan` in background con
`TaskStop`) non è fra i miei strumenti. Il revisore esterno nuovo lo lancia il chiamante. OUTSIDE_VOICE_UNAVAILABLE.

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 6 | CLEAR (PULITO: 0 C, 0 A, 3 M, 3 B) | mode: HOLD_SCOPE, 0 critical gaps |
| Outside Review | non lanciato (vincolo del chiamante: niente Codex; riserva nativa non disponibile) | Independent 2nd opinion | 0 | unavailable | no completed external review |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 0 | — | — |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | — | — |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | — | — |

- **OUTSIDE COVERAGE:** codex, plan-review, non lanciato per vincolo del chiamante; nessuna revisione esterna completata
  da questa istanza.
- **Registro:** `gstack-review-log` non lanciato (vincolo del chiamante): questa riga non è salvata (not persisted).
- **VERDICT:** CEO CLEARED (PULITO, 0 critici e 0 alti; 3 medi da correggere); eng review required (il chiamante usa
  `review` sui file, `12-review-giro6.md`).

NO UNRESOLVED DECISIONS
