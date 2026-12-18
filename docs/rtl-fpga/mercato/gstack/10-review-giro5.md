# Revisione gstack `review` (full review, `--all-specialists`), GIRO 5: mercato di Fenvix (18/12/2026)

## Intestazione

- **Skill:** gstack `review` (`~/.claude/skills/gstack/review/SKILL.md`), modo **full review** con `--all-specialists`.
- **Repo:** `/home/user/fenvix`, ramo `claude/agenti`, HEAD `b249430`. File rivisti: gli 85 file non tracciati
  (`git ls-files --others --exclude-standard`: `docs/rtl-fpga/mercato/` e `lab/rtl-fpga/mercato/`, compresa
  `guscio-slang/`). Nessuna pull request.
- **PR type (checklist):** `mixed` (Python e awk = application; `.sh` = scripts/tooling; CSV e Markdown = dati e
  documenti). Passate tutte le categorie della checklist; quelle senza oggetto qui sotto.
- **Revisore:** un'istanza di Claude, senza utente presente. Punti di approvazione della skill: presa la raccomandazione,
  **deciso da Claude, da rivedere** (nessun piano in `docs/designs/`: audit sul testo della richiesta in testa a
  `MERCATO.md`; learnings fra progetti: domanda non fatta; Fix-First: nessuna modifica, revisione in sola lettura come
  chiesto; gate findings: nessuno). Unico file scritto nel repo: questo. Copie di lavoro solo in `/tmp/rev10`,
  `/tmp/rev10_uvm`; `/home/claude/uvmprova2` solo letta.
- **Revisore esterno:** non lanciato da questa istanza (lo lancia a parte un'altra istanza, regola di `CLAUDE.md`).
  Codex non installato (`CODEX_MODE: not_installed`). Telemetria, `gstack-skill-start`, `gstack-review-log`,
  `gstack-gate-diff`, `gstack-review-precision`, learnings: non lanciati (scrivono fuori dal repo; i file sono non
  tracciati, quindi fuori dal `git diff` che il gate scan legge).
  `Gate edits: UNAVAILABLE — helper non lanciato; letto a mano: nei file non ci sono test, CI, soglie o regole di lint;
  l'unico "cancello" è guscio-slang/prova.py (rilievo B3).`

### Cosa ho letto

- Skill: `SKILL.md`, `checklist.md`, `gate-integrity.md`, `sections/preamble.md`, `full-workflow.md`, `review-army.md`,
  intestazioni di `plan-completion.md`, `edge-case-audit.md`, `shared-code-reuse.md`, i 12 file di `specialists/`.
- Lavoro rivisto: `MERCATO.md` (tutto), `STIMA-LAVORO.md`, `gstack/08-review-giro4.md`, `gstack/revisore-esterno.md`
  e gli esiti di `01`-`07`; tutti i programmi di `calcoli/` e le loro uscite; `dati/` (elenco, prove, gruppi,
  strumenti, velocità e tempi); `uvm/` (`esegui.sh`, `prova1.sh`, `RISULTATI-UVM.md`, `log/`); `guscio-slang/` (tutti
  e 6 i file).
- Contesto: `CLAUDE.md`, `PIANO-v4.md` (§2, §4 riga 102, §11 righe 632-640, Piano B righe 498-499),
  `studi/prezzi/PREZZI.md` (§2.2 righe 106-115), `lab/rtl-fpga/dati/parendi_tab3.csv` (riga lr10),
  `aziende-ai-revisione/dati/emulatore-*.csv`, documentazione di Verilator 5.054 (`docs/guide/extensions.rst`).

## Comandi di §9 rifatti (copia in `/tmp/rev10`, niente scritto nel repo)

| Comando di §9 | Esito |
|---|---|
| `elenco_aziende.py`, `prove.py` | identici byte per byte a `dati/aziende-tutte.csv` e `dati/prove.csv` (`cmp`) |
| `gruppi.py --per-azienda`, `gruppi.py --senza-sponsor`, `gruppi.awk` | identici a `uscita_gruppi.txt`, `dati/gruppi-per-azienda.csv`, `uscita_gruppi_senza_sponsor.txt`, `uscita_gruppi_awk.txt` |
| `velocita.py` / `velocita.awk` | identici |
| `costo.py` / `costo.awk` (mawk 1.3.4) | identici |
| `piccoli.py` / `piccoli.awk` | identici |
| `guscio-slang/prova.py` (pyslang 9.1.0) | identico a `uscita.txt`, codice di uscita **1** |
| `esegui.sh` (`LOG=/tmp/rev10/uvmlog`, su una copia di `uvmprova2` in `/tmp/rev10_uvm` con i percorsi di `uart_abs.f` riscritti e `diag1/` rigenerata dalle patch) | `obj_ex_run`, `obj_core`, `obj_12a`, `obj_12b`, `obj_v1` **identici** a `uvm/log/` dopo aver tolto percorso e secondi; errori 29, 26, 3, 33 (`Exiting due to N error(s)`); esempio Antmicro `UVM_ERROR 0`, `UVM_FATAL 0`, uscita 0. Tempo 1 min 36 s |

Non lanciati (come chiesto): `github_org.py`, `github_codice.py`, `prepara.sh`. Rifatto anche il conteggio "127 file"
di `RISULTATI-UVM.md` riga 99 sulla copia di OpenTitan: 127.

**Numeri di MERCATO.md contro le uscite, uno per uno — tutti coincidono:** 280 = 169 + 17 + 94; 217/63; tabella
gruppi (4/3/7, 12/0/12, 81/1/82, 15/2/17, 99/57/156, 6/0/6); tabella strumenti (16/118, 8/116, 89/116, 25/116,
68/117, **34/116**; Cina 3/6, 1/4, 2/4, 0/3, 2/3, **1/3**); D 48,4 / 90,5 / 57,9% e D1 45,6%; elenchi A e B (B: Tachyum
e NVIDIA con `emulatore` 0 e `fpga` 1, controllato in `gruppi-per-azienda.csv`); `--senza-sponsor` (A 3+3, B 11, WD →
C1, Marvell → C2); 89 UVM fuori Cina, 10 in A o B; 98 righe e 67 aziende del 17/12 (P 9, A 42, N 14, F 2, X 31); 56
annunci; GEM 1,09-24,3 (3,20), 0,54-7,10 (1,44), V8/V1 1,57-4,16 (2,30), OpenPiton8 q1 12,05 e V8/V1 3,37; ESSENT
0,095-0,92 (0,28); BSG 39,6; G lr10 = 9,27/0,45 = 20,6; tabella A-B (tutte le 16 celle); S = 5,55; S = 1,40 e 2,14;
tabella C (tutte le 7 righe, S_c e prezzi con L = 0 e L = 2,40); riga del motore di fase 2 (4,62-9,82, 82,64-223,65;
1,69-2,88, 2,85-35,23; 1,07-1,42, −13,91/−4,33); OpenPiton8 con G 3,373: S_c 0,90-0,91, −18,53/−18,24; 9,1-15,8;
pareggi 1,58 e 2,43; L* Piano B (1,42-3,65, 3,61-9,10; 6,59-17,41, 16,33-42,95; 17,73-53,01, 43,75-130,55) e strada
Verilator (1,29-2,95, 3,30-7,36); L 0,27-0,45; 0,85 / 2,5 / 5,1 M$; 5,84-7,19. Conti fatti a mano nel testo
ricontrollati: 103/215 = 47,9%; 28.000/8.760 = 3,196 e 28.000/2.000 = 14 $/h; 14 > 9,10 (L* massimo GEM media a 23 $/h);
pareggio S a 23 $/h con w = 0,25: 65,895/29,911 = 2,203 (giusti, ma vedi B1).

## Correzioni del giro 4: giuste?

| Correzione | Esito | Prova |
|---|---|---|
| `guscio-slang/prova.py` conta l'avviso `unknown-sys-name` ed esce con 1 | **giusta** | righe 13-16, 20; rifatto: `solo_verilator.sv` 1 → NON STANDARD, `standard.sv` 0 → ok, `misto.sv` 1 → NON STANDARD, `uscita 1`, `rc=1`. Prove in più su file miei in `/tmp/rev10/sl`: `$c32` e `$cpure` → 2 avvisi; due `$c` sulla stessa riga → 2; `$get_initial_random_seed` (Verilator: "not defined by IEEE 1800-2023") → 1; direttive `` `systemc_header``/`` `verilog`` → 2 errori; file inesistente → `FileNotFoundError`, uscita 1. `$stacktrace` non è segnalato, ma Verilator stesso scrive "standardized in IEEE 1800-2023": non è un controesempio. Verilator 5.054 `--lint-only` accetta `solo_verilator.sv` e `misto.sv` con uscita 0 (come dice LEGGIMI). Difetto rimasto: senza file esce con 0 (B3) |
| `misto.sv` (DPI-C + `$c`) | **giusta** | 2 import DPI-C e un `$c` alla riga 5; slang lo ferma |
| `LEGGIMI.md` e MERCATO §7 punto 1, §8 ("avviso", contato da `prova.py`) | **giuste** | LEGGIMI righe 14-20; MERCATO righe 335-338, 353 |
| `velocita.py`/`.awk`: G per design | **giusta** | `velocita.py` righe 29-31, `velocita.awk` righe 48, 54; OpenPiton8 1078/315 = 3,422, 1080/316 = 3,418, 1004/306 = 3,281, media geometrica 3,373 nei due programmi |
| `costo.py`/`.awk`: OpenPiton8 con G 3,373 | **giusta e indipendente** | `costo.py` righe 101-102 (formula in µs con G); `costo.awk` righe 55-56 (frequenze, F1 = FMT/3,373, bisezione su P); stessi numeri 0,90/0,91 e −18,53/−18,24 |
| `prove.py`: regola FPGA con "fpga" | **giusta** | riga 55: `haps`, `protium`, `fpga` in `quale_emulatore` + `citazione`, solo classi P/A. Contesti letti con un programma per tutte le 15 righe P/A che contengono "fpga": nessuna negazione ("no FPGA" o simili); entrano anche i due dubbi del giro 4 (Axelera "FPGA verification platforms", Rebellions "or FPGA"): 34 = 32 + 2, come il rilievo B1 del giro 4 |
| Tabella 34/116 e 1/3, gruppi invariati | **giusta** | `uscita_gruppi.txt`: `fpga;34;1;116;3`; gruppi uguali al giro 4 |
| MERCATO: riga del piano "da 1 a 3" | **giusta** | `PIANO-v4.md` riga 36: "startup di chip (RISC-V, AI) che usano Verilator e non comprano emulatori". Segmenti in `aziende-tutte.csv`: Fractile "acceleratore datacenter", ia `s`; Morphing Machines "SoC many-core riconfigurabile", Morse Micro "IoT (Wi-Fi HaLow)", ia `n`; Western Digital, T-Head, BOSC ("istituto"), Loongson non startup. Tachyum (B solo con FPGA) ha un "FPGA emulation system" proprio (`emulatore-usa-canada.csv`): giusto lasciarla fuori. Ripetuto uguale in In breve 4 e §7 |
| MERCATO: fase 6 | **giusta** | `PIANO-v4.md` riga 102 (fase 6 fine 12/03/2027) e riga 636 ("spostano la fine della fase 6 di 3-5,5 giorni") |
| MERCATO: Vendr | **giusta nei numeri** | `PREZZI.md` riga 115: "28.000 $/anno, da 10.793 a 137.900 $, 47 acquisti", "tutti i prodotti"; limite scritto ("non per una licenza"). Conto non da programma: B1 |
| MERCATO: Cadence e Synopsys | **giusta nei numeri** | `gruppi-per-azienda.csv`: tutte e due `fuori`, `D1`; 103/215 = 47,9%. Conto a mano: B1 |
| MERCATO §10 (tabella dei giri 1-4) | **giusta** | ogni cella coincide con gli esiti di `01`-`08` e di `revisore-esterno.md` |
| MERCATO §11 | **scritta prima che i fatti accadano**: B2 | |

Nessun numero nuovo sbagliato introdotto dalle correzioni.

## Specialisti applicati

Nessun sotto-agente (il compito chiede di non lanciarne): **ogni specialista è passato in linea**, uno per uno
(copertura ridotta dichiarata). `Dispatching 0 specialists` come sotto-agenti; in linea:

| Specialista | Adattamento | Esito |
|---|---|---|
| testing / testing-reliability | il "test" è il secondo modo e il confronto con le uscite salvate; casi negativi di `prova.py` | 13 uscite identiche; `prova.py` provato su 4 file in più e su argomenti mancanti → B3 |
| maintainability | conteggi e descrizioni contro i file | B2 |
| reliability | correttezza dei modelli e dei dati (S_c, L*, regola FPGA) | NO FINDINGS (formule ricontrollate, sopra) |
| cross-cutting | regola del progetto "ogni calcolo da programma" contro i testi corretti | B1 |
| security | grep di segreti (`ghp_`, `github_pat_`, `gho_`, `ghs_`, `AKIA`, `ASIA`, `sk-`, `sk-ant-`, `xox`, chiavi private, `Authorization`, `password=`, `secret=`, `token=`), indirizzi e-mail, stringhe base64 lunghe, nomi di file `.env`/credenziali/chiavi | NO FINDINGS: le uniche righe sono le descrizioni dei grep nei rapporti `02`-`08`; nessun e-mail; nessun file sospetto |
| targeted (money/gate/auth/secret) | spese, cancelli, segreti | gate: B3 (`prova.py` passa senza file). money/auth/secret: NO FINDINGS (0 €) |
| performance | tempi | NO FINDINGS (secondi; UVM 96 s) |
| data-migration / api-contract / state-machines / design | niente schemi, API, macchine a stati, interfacce | non applicabili, NO FINDINGS |
| simplification (consiglio) | struttura in più | NO FINDINGS |

Checklist, passo 1 (CRITICAL): SQL, concorrenza, uscita di LLM, `subprocess` con `shell=True`: assenti (non
applicabili). Enum completeness: la nuova parola "fpga" nella regola è seguita fino ai consumatori (`gruppi.py` riga 35,
`gruppi.awk` riga 8: `emu` = emulatore o fpga; nessuno cambia gruppo). Gate integrity: nessun test o CI nei file.
Passo 2: completeness (B3), repo conventions (Python, awk, bash come il resto di `lab/`), distribution: non applicabile.

**EDGE-CASE AUDIT (inline):** `prova.py` senza argomenti → `uscita 0` (B3); file inesistente → eccezione, uscita 1
(fallisce chiuso); più `$c` nella stessa riga → contati tutti. `costo.py` `lstar_b` e `costo.awk` `lstarb` con S_c ≤ 1
→ "mai" negli stessi 8 casi (S_c = 1 esatto: tutti e due "mai"). Regola FPGA: nessun falso positivo da negazione.
`velocita.awk` stampa i design con `for (d in nd)`: l'ordine dipende dall'awk; con mawk 1.3.4 è quello salvato
(gawk non c'è su questa macchina, quindi non provato altrove: nota, non rilievo).

## Rilievi nuovi

| Voto | Numero | Rilievi |
|---|---|---|
| CRITICO | 0 | — |
| ALTO | 0 | — |
| MEDIO | 0 | — |
| BASSO | 3 | B1, B2, B3 |

### B1 — BASSO — Due conti aggiunti al giro 4 sono fatti a mano, non da un programma

- **Dove:** `MERCATO.md` riga 85 ("48,4% a 47,9% (103 su 215, conto a mano ...)") e riga 279 ("Diviso sulle ore
  (conto mio, STIMATO) fa 3,20 $/h su 8.760 ore e 14 $/h su 2.000 ore"). Stessa classe, già da prima: righe 49-50 e
  223 ("S ≥ 2,2").
- **Prova:** `grep -n "47\.9\|215\|28000\|8760\|Vendr\|2000" calcoli/*.py calcoli/*.awk calcoli/uscita_*` → nessuna
  riga (uscita 1). Nessun programma stampa 2,2 / 2,20 (`uscita_costo.txt` dà solo i prezzi a S fissi). Regola di
  `CLAUDE.md` ("Ogni calcolo: ... fatto da un programma salvato con i dati, rifatto in un secondo modo indipendente") e
  della domanda ("conteggi con un programma e rifatti in un secondo modo"). Precedente: N6 del giro 2 (45,6% non
  stampato), BASSO, corretto aggiungendolo a `piccoli.py`/`.awk`.
- **Effetto:** nessuno sui numeri (ricontrollati: 47,907%, 3,196, 14,0, 2,203 sono giusti).
- **Correzione proposta:** aggiungere i tre conti a `piccoli.py` e `piccoli.awk` (o a `costo.py`/`.awk` per Vendr e
  S a 23 $/h) e citare l'uscita.

### B2 — BASSO — §10, §11 e `STIMA-LAVORO.md` danno per fatto il giro 5 e un orario non ancora arrivato

- **Dove:** `MERCATO.md` righe 402-403 ("Tempo reale, da orologio: dalle 16:10 alle circa 18:45 UTC"), righe 404-405
  ("i 5 giri di revisione con istanze nuove, che hanno rifatto ogni conto"), riga 398 ("ogni correzione è stata
  riletta al giro dopo"), riga 394 (giro 5 "(vedi sotto)", e sotto non c'è nulla); `STIMA-LAVORO.md` righe 27-30
  ("è stato rivisto da capo con 5 giri").
- **Prova:** `date -u` durante questa revisione → `Fri Dec 18 18:08:10 UTC 2026`; ultimo file modificato 18:05
  (`find ... -printf '%TH:%TM'`). Le 18:45 non erano ancora arrivate e il giro 5 (questo) era in corso: le correzioni
  del giro 4 non erano ancora state rilette. "Da orologio" etichetta come misurato un orario stimato.
- **Effetto:** nessuno sui numeri del mercato; è un'etichetta sbagliata (STIMATO scritto come misurato) e una riga
  della tabella vuota.
- **Correzione proposta:** a giro finito scrivere l'ora vera di fine (da `date -u`) in §11 e in `STIMA-LAVORO.md`,
  riempire la riga 5 di §10 con gli esiti veri, e solo allora "ogni correzione è stata riletta".

### B3 — BASSO — `guscio-slang/prova.py` senza file in ingresso dice "uscita 0" (passa a vuoto)

- **Dove:** `guscio-slang/prova.py` righe 6-7 e 19-20 (`esito = 0`; ciclo su `sys.argv[1:]`; `sys.exit(esito)`).
- **Prova:** `/home/claude/venv-slang/bin/python -I prova.py ; echo rc_noargs=$?` → `uscita 0`, `rc_noargs=0`. Caso
  reale: `prova.py $(find guscio -name '*.sv')` con un percorso sbagliato o una cartella vuota passa come "pulito".
  `MERCATO.md` §7 punto 1 (righe 335-338) e §8 (riga 353) lo propongono come controllo a 0 € del guscio; la checklist
  (targeted, "gate") chiede che un risultato vuoto non valga come verde.
- **Effetto:** oggi nessuno (il guscio non esiste e il comando di §9 passa 3 file); domani un controllo automatico
  potrebbe passare senza aver letto nulla.
- **Correzione proposta:** in `prova.py` uscire con 2 e un messaggio se `sys.argv[1:]` è vuoto (2 righe).

### Note (non rilievi)

- `prova.py` compila ogni file da solo: un guscio diviso in più file (pacchetto + modulo) darebbe errori di
  dipendenza e risulterebbe "NON STANDARD". Fallisce chiuso, quindi non è un falso "pulito".
- La divisione di Vendr tratta un contratto "per tutti i prodotti" come una licenza: il testo lo dice ("non per una
  licenza") e trae la conclusione solo come possibilità ("potrebbe guadagnare").

## Scope Check (Step 1.5) e audit del piano

```
Scope Check: CLEAN
Intent: richiesta di Mirco del 18/12 (MERCATO.md righe 3-4): censimento, strumenti, gruppi, velocità, prova UVM, costo, giudizio
Plan: nessun file docs/designs/ (fonte di riserva: richiesta in MERCATO.md e STIMA-LAVORO.md)
Delivered: punti 1-7 presenti; correzioni dei giri 1-4 applicate
Diff read: full (85 file non tracciati in lab/rtl-fpga/mercato e docs/rtl-fpga/mercato)
Undeclared behavior changes: none
```

## Esito

**PULITO** — 0 CRITICO, 0 ALTO, 0 MEDIO provati; 3 BASSO provati (B1, B2, B3): da correggere o da scrivere con il
motivo, e le correzioni ripassano da un revisore nuovo. Nessuno cambia i numeri del mercato né il verso delle
conclusioni. Le correzioni del giro 4 (`prova.py` con l'avviso e `misto.sv`, G per design, OpenPiton8 con G 3,373,
regola FPGA 34/116 e 1/3, riga del piano 1-3, fase 6, Vendr, Cadence/Synopsys, §10) sono giuste e non hanno
introdotto errori nei numeri; tutte le uscite di §9 e la prova UVM si rifanno identiche. Nessun segreto nei file.

`Pre-Landing Review: 3 issues (0 critical, 3 informational)` — `Gate edits: none` (nessun test, CI o soglia nei file;
helper non lanciato). Copertura mancante dichiarata: specialisti in linea (nessun sotto-agente), Codex non installato,
script gstack che scrivono fuori dal repo non lanciati (gate scan `UNAVAILABLE`), ricerche GitHub e `prepara.sh` non
rifatti (rete), fonti web non rilette a campione in questo giro, revisore esterno lanciato a parte.
