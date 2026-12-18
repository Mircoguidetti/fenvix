# Revisione gstack `review` (full review, tutti gli specialisti) — programmi, dati e misure del mercato (18/12/2026)

## Intestazione

- **Skill:** gstack `review` (`~/.claude/skills/gstack/review/SKILL.md`), modo **full review** con `--all-specialists`.
- **Versione gstack:** `1.111.7.0` (`cat ~/.claude/skills/gstack/VERSION`), commit `c2a5f2ad6`
  (`git -C ~/.claude/skills/gstack log -1 --format=%h`).
- **Repo:** `/home/user/fenvix`, ramo `claude/agenti`, HEAD `b249430`. I file rivisti sono nuovi e non tracciati
  (`git status`: `?? docs/rtl-fpga/mercato/`, `?? lab/rtl-fpga/mercato/`): il "diff" sono tutti i file elencati
  nel compito. Non c'è una pull request.
- **Tipo (checklist, "PR type"):** `mixed` (programmi Python e awk = application; `.sh` = scripts/tooling; Markdown e
  CSV = dati e documenti). Quindi tutte le categorie della checklist sono state passate.
- **Revisore:** un'istanza di Claude, senza utente presente. Ai punti di approvazione della skill ho preso la
  raccomandazione: **deciso da Claude, da rivedere** (scelta del piano: nessun file `docs/designs/`, quindi audit del
  piano sulle fonti di riserva, cioè la richiesta scritta in testa a `MERCATO.md`; domanda sulle "learnings" fra
  progetti: non fatta, perché lo script scrive in `~/.gstack`; Fix-First: nessuna modifica, revisione in sola lettura
  come chiesto dal compito).

### Cosa ho letto (per intero)

- Skill: `SKILL.md`; `sections/preamble.md`, `full-workflow.md`, `plan-completion.md`, `review-army.md`,
  `edge-case-audit.md`, `shared-code-reuse.md` (più `manifest.json`); `checklist.md`; tutti i 12 file di
  `specialists/` (api-contract, cross-cutting, data-migration, maintainability, performance, reliability, security,
  simplification, state-machines, targeted, testing-reliability, testing).
- Lavoro rivisto: `calcoli/*.py` (7), `calcoli/*.awk` (3), `calcoli/uscita_*.txt` (7); `dati/*.csv` (16) e
  `dati/github-controllo.md`; `uvm/` (prepara.sh, esegui.sh, prova1.sh, elenco_file.py, RISULTATI-UVM.md, log/ 13
  file, diag1-diff/ 8 file); `fonti/` (7 file); `docs/rtl-fpga/mercato/MERCATO.md`. Per i numeri citati da MERCATO ho
  letto anche i punti relativi di `studi/prezzi/PREZZI.md`, `docs/rtl-fpga/aziende-ai/ANALISI.md`,
  `docs/rtl-fpga/testbench-clienti/STIMA.md`, `docs/rtl-fpga/PIANO-v4.md`, `docs/rtl-fpga/aziende-ai-revisione/`
  (REVISIONE.md e i tre `emulatore-*.csv`).

### Cosa ho rifatto girare (tutto in una copia sotto `/tmp/rev02`, niente scritto nel repo)

| Comando (§9 di MERCATO.md) | Esito |
|---|---|
| `python3 -I calcoli/elenco_aziende.py` | identico byte per byte a `dati/aziende-tutte.csv` (`cmp`) |
| `python3 -I calcoli/prove.py` | identico a `dati/prove.csv` |
| `python3 -I calcoli/gruppi.py --per-azienda ...` | identico a `uscita_gruppi.txt` e `dati/gruppi-per-azienda.csv` |
| `python3 -I calcoli/gruppi.py --senza-sponsor` | identico a `uscita_gruppi_senza_sponsor.txt` |
| `awk ... gruppi.awk` (SENZA_SPONSOR=0 e =1) | identico a `uscita_gruppi_awk.txt`; con =1 dà gli stessi numeri di `--senza-sponsor` |
| `python3 -I calcoli/velocita.py` / `awk ... velocita.awk` | identici alle uscite salvate |
| `python3 -I calcoli/costo.py` / `awk -f calcoli/costo.awk` | identici alle uscite salvate (mawk 1.3.4) |
| `elenco_file.py ot lowrisc:dv:uart_sim sim tool_verilator` (sulla copia `/home/claude/uvmprova2`, sola lettura) | lista identica a `uart.f`; nessun core mancante; con `tool_vcs` la lista è la stessa |
| `prova1.sh` con UVM 1.2 e `-UVERILATOR` (nuova cartella `/tmp/rev02_uvm`) | 3 errori, gli stessi di `log/obj_12b.txt` |
| diag1 (patch degli 8 diff) + `prova1.sh` con uvm-verilator | 33 righe `%Error`, stesso `CFG_T` in `alert_agent.sv:35`, 1 "Internal Error" (come `log/obj_v1.txt`) |
| riassunti dei log di `/home/claude/uvmprova2` contro `uvm/log/` | obj_core, obj_12a, obj_12b, obj_v1: stesse righe a meno del prefisso del percorso; controllo Antmicro: UVM_ERROR 0, UVM_FATAL 0, uscita 0 |
| grep su OpenTitan 77efd231 | 127 file e 7 `uvm_config_db#(CFG_T)` come scritto; `tool: vcs` riga 15; `` `ifndef VERILATOR`` in `clk_rst_if.sv:20`; `m_uvm_get_type_name_func` presente in UVM 1.2, assente in uvm-core |

Il secondo modo è davvero indipendente: `gruppi.awk` rifà la fusione delle prove e le regole dei gruppi da zero
leggendo `prove.csv`; `velocita.awk` legge le colonne grezze (indici controllati: GEM `$5/$7`, `$5/$8`; ESSENT
`$5/$4`); `costo.awk` non usa la formula chiusa ma la bisezione su un test di T ore (stesso modello economico, altra
strada di calcolo: è il modo indipendente che il compito chiede, non un secondo modello).

### Controlli sulle fonti (WebFetch o file grezzi)

- `dati/strumenti-annunci-nuovi.csv`, **10 righe**: Velaura, Neurophos, Delos Data, Morse Micro, GreenWave, Celero,
  Niobium, Nordic, Western Digital, NVIDIA. **Tutte corrispondono** (ogni 1 ha la sua frase nella pagina; dove la
  citazione del CSV non mostra UVM, la pagina lo nomina: es. Velaura "Experience with SystemVerilog, UVM, C and C++",
  Neurophos "scalable UVM-based testbenches", Celero "UVM or SystemVerilog assertions").
- `dati/github-esito.csv`, **5 righe** (lette su raw.githubusercontent.com, perché WebFetch su github.com era al
  limite del servizio e `gh api` non è abilitato in questa sessione): Tachyum `tb/README.md` ("f_mul_add Verilator
  testbench", "tested with 5.020"), FuriosaAI README ("Executable pilots (Verilator + VCS + Questa)"), Axelera
  README ("Supported Tools ... verilator"), Morphing Machines `VerilatorSimulator.scala`, Loongson
  `verify/verilator/src/verilator_main.cpp`. **Tutte corrispondono.**
- `dati/velocita-commerciale-verilator.csv`: **18 righe su 18** uguali alla tabella II di GEM (DAC 2025); frasi
  "multi-threaded version is unstable" e "NVDLA only simulates correctly with an old 3.912 version" confermate.
- `dati/tempi-commerciale-verilator.csv`: **9 righe ESSENT su 9** uguali alla tabella III (DAC 2020); thread non
  detti nell'articolo, come scritto. **Riga BSG non verificata da me**: la pagina della PR 797 non si è letta (limite
  del servizio di lettura, due tentativi; API di GitHub non abilitata).
- Antmicro (blog del 28/10/2025): letto; vedi rilievo B2.

### Specialisti passati

Questa istanza non ha uno strumento per lanciare sotto-agenti, quindi **ogni specialista è stato passato in linea,
uno per uno**, sui file del compito (la skill prevede un sotto-agente per specialista; scritto qui come scarto di
copertura): testing, testing-reliability, maintainability, security, performance, data-migration, api-contract,
reliability, simplification, state-machines, targeted (money/gate/auth/secret), cross-cutting; design non applicabile
(nessuna interfaccia). Edge-case audit (Step 4.8): **in linea**, rubrica "defensive-security and chaos engineer".
Esito per specialista:

| Specialista | Esito |
|---|---|
| testing / testing-reliability | nessun test automatico; il controllo è il secondo modo (awk), che c'è e torna. Rilievo B4 (prove.py continua se manca un file di prove) |
| maintainability | rilievi B1 (conteggi e date nei dati/documenti), B3 (log UVM non prodotti dagli script salvati) |
| security / targeted | NO FINDINGS: nessuna chiave o token (grep su `ghp_`, `github_pat_`, `AKIA`, `sk-`, chiavi private); nessuna spesa; script di rete con tetto ai tentativi (6 e 5) |
| performance | NO FINDINGS (programmi da secondi; github_codice.py ha pause fisse per il limite dell'API) |
| data-migration / api-contract / state-machines | NO FINDINGS (non applicabili: nessuno schema, API o macchina a stati) |
| reliability | rilievi M1, M3, B5 |
| simplification | NO FINDINGS (alias inutile `microsoftmaiaaisie` in prove.py: innocuo, non segnalato) |
| cross-cutting | rilievo M2 (calcoli fuori dai programmi) |

### Cosa NON ho fatto

- Non ho lanciato `github_codice.py` né `github_org.py` (rete per un'ora, come chiesto).
- Non ho lanciato gli script di gstack che scrivono fuori dal repo: `gstack-skill-start`, `gstack-review-log`,
  `gstack-review-precision`, `gstack-gate-diff`, `gstack-learnings-search/log`, `gstack-specialist-stats`,
  `gstack-state-matrix outfile`, telemetria e `gstack-skill-end`. Quindi niente registro in `~/.gstack`.
- Gate scan: non lanciato (scrive un artefatto). A mano: nei file non c'è nessun test, soglia di CI o regola
  allentata. `Gate edits: UNAVAILABLE — helper non lanciato (scrive fuori dal repo); a mano: nessun cancello nei file`.
- Codex: `CODEX_MODE: not_installed` (`command -v codex` → assente). Il revisore esterno lo lancia chi ha chiesto
  questa revisione, non questa istanza.
- Non ho rifatto `prepara.sh` (scarica da GitHub): ho usato la copia `/home/claude/uvmprova2` in sola lettura e una
  cartella nuova sotto `/tmp`.
- Riga BSG di `tempi-commerciale-verilator.csv`: non verificata (vedi sopra).

## Rilievi per voto

| Voto | Numero | Rilievi |
|---|---|---|
| CRITICO | 0 | — |
| ALTO | 0 | — |
| MEDIO | 3 | M1, M2, M3 |
| BASSO | 6 | B1, B2, B3, B4, B5, B6 |

(Nella scala di gstack tutti sono `INFORMATIONAL`: nessuno rompe un programma o cambia un numero che esce dai
programmi; M1 e M3 sono frasi del documento che i dati non reggono.)

## Rilievi

### M1 — MEDIO — "160 non hanno dati": il gruppo D comprende 6 aziende con fonte letta

- **Dove:** `MERCATO.md` riga 35-36 ("**160 non hanno dati (gruppo D: 48% fuori dalla Cina, 87% in Cina)**"),
  riga 238 ("il 48% fuori dalla Cina è senza dati"), riga 265 ("Gruppo D (160 aziende) | stesse ricerche ... sulle
  aziende D1").
- **Prova:** per definizione (riga 102 e `gruppi.py` riga 13) D2 = "fonte letta, nessuno di questi strumenti
  nominato". `calcoli/uscita_gruppi.txt`: `D1;99;55;154`, `D2;6;0;6`. Le aziende **senza dati** sono 154 (lo dice
  la stessa MERCATO a riga 24), non 160; fuori dalla Cina 99/217 = 45,6% (`python3 -c "print(round(99/217*100,1))"`
  → `45.6`), non 48%.
- **Correzione proposta:** "154 senza nessuna fonte (D1) e 6 con fonte ma senza questi strumenti (D2)"; "il 46%
  fuori dalla Cina è senza dati"; riga 265 "Gruppo D1 (154 aziende)". In alternativa far stampare a `gruppi.py` anche
  il peso di D1 da solo e citarlo.

### M2 — MEDIO — conti del giudizio CEO fatti a mano, senza programma né secondo modo

- **Dove:** `MERCATO.md` riga 48-49 e 239-240 (19 × 44.620 = 0,85 M$; a 3 macchine 2,5 M$; 38 × 133.860 ≈ 5 M$);
  riga 232 (N5: "5,8-7,2 volte").
- **Prova:** nessuno dei programmi di `calcoli/` calcola questi numeri (`grep -rn "44620\|133860\|377" calcoli/` →
  nessun risultato). La regola del progetto (CLAUDE.md, "Calcoli e mercato"): "Ogni calcolo: ... fatto da un
  programma salvato con i dati, rifatto in un secondo modo indipendente". I numeri sono giusti:
  `python3 -c "print(19*44620, 19*133860, 38*133860, round(2202/377,2), round(2711/377,2))"` →
  `847780 2543340 5086680 5.84 7.19`.
- **Correzione proposta:** aggiungere a `costo.py` (e a `costo.awk`) la riga dell'incasso (19 e 38 aziende × 44.620
  e 133.860, con i due valori presi da PREZZI.md §4.2) e il rapporto delle compilazioni; citare l'uscita.

### M3 — MEDIO — "gruppo B ha l'emulatore" e "NVIDIA ... con emulatori propri": i dati non lo dicono

- **Dove:** `MERCATO.md` riga 186 ("Gruppo B ha anche l'emulatore, 21,6-50,4 volte più veloce"), riga 231 (N4:
  "Hanno già un emulatore ... | B, C2"), riga 240-241 ("6 delle 12 in B sono giganti (NVIDIA, ...) con emulatori
  propri").
- **Prova:** `dati/gruppi-per-azienda.csv`: `Nvidia;USA;fuori;s;1;0;1;1;0;1;B` e
  `Tachyum;n;fuori;s;1;0;0;0;0;1;B` (colonna `emulatore` = 0, `fpga` = 1). In `prove.csv` NVIDIA ha
  `emulatore;0` (annuncio del 09/12/2026) e `fpga;1` (comunicato Cadence Protium 2019, che è prototipazione su FPGA);
  Tachyum `emulatore;0`, `fpga;1` (prototipo FPGA, Tom's Hardware). Il gruppo B per definizione (riga 100) è
  "Verilator e anche un emulatore **o FPGA**"; anche C2 comprende aziende con solo FPGA o solo cocotb.
- **Correzione proposta:** "10 delle 12 in B nominano un emulatore; NVIDIA e Tachyum solo prototipi FPGA"; in N4
  scrivere "emulatore o prototipi FPGA" e togliere C2 dove non c'è emulatore; per "giganti con emulatori propri"
  citare una fonte per NVIDIA o togliere NVIDIA dalla frase.

### B1 — BASSO — conteggi e campi descrittivi che non tornano con i file

- **Dove e prova:**
  - `MERCATO.md` riga 73: "61 con classe P/A/F/N". In `prove.csv` le aziende con prove del 17/12 sono 67
    (`awk -F';' '$4 ~ /^revisione/{print $1}' dati/prove.csv | sort -u | wc -l` → `67`): le 6 righe "big tech" di
    `emulatore-usa-canada.csv` (classe A) sono contate da `prove.py` tramite gli alias.
  - `MERCATO.md` riga 76: sponsor e comunicati "7": sono 7 righe ma 6 aziende (Marvell ha due righe).
  - `dati/github-controllo.md` riga 5: "596 ricerche"; le righe sono 420 + 174 = 594
    (`wc -l` meno l'intestazione di `github-codice.csv` e `github-codice-2.csv`).
  - `calcoli/elenco_aziende.py` riga 2: "le 18 aziende in più"; l'uscita ne ha 17 (8 + 9 per `origine`).
  - `dati/strumenti-annunci-nuovi.csv` riga 37 (MaxLinear): campo `data` = "annuncio 2026-3001" (è il numero
    dell'annuncio nell'indirizzo, non una data).
- **Correzione proposta:** 67 (o "61 più le 6 big tech"), "6 aziende (7 righe)", 594, 17, data "senza data".

### B2 — BASSO — fonte Antmicro citata come "UVM 2017/2020"

- **Dove:** `MERCATO.md` riga 163 ("Antmicro, 28/10/2025: UVM 2017/2020 su esempi piccoli, RIPORTATO");
  `uvm/RISULTATI-UVM.md` riga 24 ("Verilator compila UVM 2017/2020 senza patch").
- **Prova:** https://antmicro.com/blog/2025/10/support-for-upstream-uvm-2017-in-verilator/ (28/10/2025): "Verilator
  can now elaborate upstream UVM 2017-1.0 - no patches or workarounds required"; UVM 2020 è fra i lavori futuri
  ("adding support for more testbenches and, eventually, UVM 2020"). Che l'esempio compili con UVM 2020.3.1 è una
  misura vostra (`log/obj_ex_run.txt`, Verilator 5.054), non della fonte.
- **Correzione proposta:** "Antmicro, 28/10/2025: UVM 2017 senza patch, UVM 2020 in programma (RIPORTATO); con
  Verilator 5.054 l'esempio compila anche con UVM 2020.3.1 (MISURATO)".

### B3 — BASSO — i log UVM salvati non sono quelli che scrive `esegui.sh`

- **Dove:** `uvm/esegui.sh` riga 6 (`riassunto` con `uniq -c`) e `uvm/log/`.
- **Prova:** i file salvati non hanno la colonna dei conteggi e hanno percorsi relativi (`ot/hw/...`); rifacendo il
  riassunto di `esegui.sh` sui log di `/home/claude/uvmprova2` la prima riga è `      1 uscita 1 secondi 0` e i
  percorsi sono assoluti (`/home/claude/uvmprova2/ot/...`). Il contenuto coincide a meno del percorso (controllato
  con `md5sum` per obj_core, obj_12a, obj_12b, obj_v1). `log/obj_12c..g.txt`, `log/obj_ex.txt` e `log/diag1_req.txt`
  non li produce nessuno script salvato; e `log/obj_12g.txt` non si rifà con i diff attuali: in
  `/home/claude/uvmprova2/obj_12g.log` (UVM 1.2 con `diag1`) gli errori sono 2, su `` `uvm_type_name_decl`` non
  definita, non quelli su `CFG_T` del file salvato. I numeri citati (29, 26, 3, 33) restano giusti.
  Lanciare il comando di §9 sovrascrive `uvm/log/` con un formato diverso.
- **Correzione proposta:** rigenerare `log/` con `esegui.sh` (o far scrivere a `esegui.sh` lo stesso formato) e
  scrivere in `RISULTATI-UVM.md` che `obj_12c..g` sono registri dei passi intermedi, non rifacibili con gli script.

### B4 — BASSO — `prove.py` va avanti se manca un file di prove

- **Dove:** `calcoli/prove.py` righe 68-70.
- **Prova:** in `/tmp/rev02`, spostato `dati/github-esito.csv`: `python3 -I calcoli/prove.py` stampa
  `# manca github-esito.csv`, esce con `0` e scrive 746 righe invece di 773; i gruppi che ne seguono sarebbero
  sbagliati senza errore.
- **Correzione proposta:** `sys.exit(...)` come per i nomi sconosciuti (il programma già "si ferma" in quel caso).

### B5 — BASSO — Snyder e ESSENT trattati in modo diverso per i thread

- **Dove:** `calcoli/costo.py` righe 13-14 e 39; `MERCATO.md` tabella §4 riga 140 (Snyder nella colonna "1 thread",
  "numero di thread non detto").
- **Prova:** per ESSENT (thread non detti) `costo.py` usa 0,124 = 0,284 / 2,296 (portato a 8 thread con GEM); per
  Snyder (thread non detti, messo nella colonna 1 thread) usa 0,233-0,417 senza la stessa correzione. Con la stessa
  regola Snyder sarebbe 0,101-0,182. L'effetto è prudente (S_c più basso per noi), ma la regola non è scritta.
- **Correzione proposta:** scrivere in `costo.py` e in §6 perché Snyder non si corregge (o correggerlo e dirlo).

### B6 — BASSO — due prove GitHub contro la regola di `github-controllo.md`

- **Dove:** `dati/github-esito.csv`, righe ByteDance e Lightelligence; regola in `dati/github-controllo.md` riga 9
  ("conta un 'sì' solo se il file ... mostra che l'azienda usa lo strumento per il suo RTL").
- **Prova:** ByteDance `uvm=1` viene da `demo/DV/verif/tb/testcase/adder_base_test.sv` ("esempio UVM nella
  piattaforma di flusso IC", parole del CSV); Lightelligence `uvm=1` da uno strumento di stile per codice UVM. Per
  Google la stessa ricerca dà "uvm solo nella guida di stile" → "no". Sono le uniche prove delle due aziende
  (`gruppi-per-azienda.csv`: entrambe C1 in Cina, solo `uvm=1`). Con la regola applicata, C1 Cina passa da 3 a 1 (o 2
  se Lightelligence resta) e D1 Cina da 55 a 57.
- **Correzione proposta:** togliere ByteDance (e decidere Lightelligence scrivendo il motivo) oppure scrivere
  l'eccezione nella regola. Nessun effetto sui numeri fuori dalla Cina.

## Cose controllate e pulite (nessun rilievo)

- Tutti i numeri di MERCATO §2, §3, §4, §6 (tabelle dei gruppi, strumenti, velocità, prezzi massimi, S_c, L*)
  coincidono con le uscite dei programmi; elenchi A e B coincidono; l'effetto delle fonti deboli (Western Digital →
  C1, Marvell → C2) è confermato dal programma e dall'awk.
- Normalizzazione dei nomi: le 10 fusioni fra censimenti sono tutte la stessa azienda (SambaNova, Positron,
  Cerebras, Celestial AI, Enflame, Preferred Networks, Semron, Biren, Kunlunxin, Houmo); nessuna fusione sbagliata.
- Regola dei file del 17/12 ("n" → 0 se la classe non è X): coerente con REVISIONE.md ("Nessuno dei 79 nuovi
  annunci lo nomina").
- Prova UVM: "così com'è" e "diagnosi" sono separati in modo onesto (la diagnosi è dichiarata "NON così com'è"); il
  solo `-UVERILATOR` è un'opzione di riga di comando, dichiarata; la lista dei file non dipende da
  `tool_verilator`/`tool_vcs`.
- Sicurezza: nessun segreto nei file; nessuna spesa.

## Scope Check (Step 1.5) e audit del piano

```
Scope Check: CLEAN
Intent: richiesta di Mirco del 18/12 (MERCATO.md righe 3-11): censimento, strumenti, gruppi, velocità, prova UVM, costo, giudizio
Plan: nessun file docs/designs/ (fonte di riserva: richiesta in MERCATO.md)
Delivered: programmi, dati, prova UVM e documento per i punti 1-7
Diff read: full (64 file in lab/rtl-fpga/mercato + MERCATO.md)
Undeclared behavior changes: none
```
Punti 1-7 della richiesta: tutti presenti. §10 e §11 di MERCATO.md sono ancora "da completare" (lo dicono loro).

## Verdetto

**PULITO** — 0 CRITICO, 0 ALTO provati. 3 MEDIO e 6 BASSO provati, da correggere o da scrivere con il motivo; le
correzioni devono ripassare da un revisore nuovo.

`Pre-Landing Review: 9 issues (0 critical, 9 informational)` — revisione completa per le parti eseguibili qui;
copertura mancante dichiarata: specialisti passati in linea (nessun sotto-agente disponibile), Codex non installato,
script gstack con scrittura fuori dal repo non lanciati, riga BSG non verificata.
