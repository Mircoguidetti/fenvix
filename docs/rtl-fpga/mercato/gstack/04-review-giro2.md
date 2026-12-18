# Revisione gstack `review` (full review, `--all-specialists`), GIRO 2: mercato di Fenvix (18/12/2026)

## Intestazione

- **Skill:** gstack `review` (`~/.claude/skills/gstack/review/SKILL.md`), modo **full review** con `--all-specialists`.
  Versione gstack `1.111.7.0`, commit `c2a5f2ad6`.
- **Repo:** `/home/user/fenvix`, ramo `claude/agenti`, HEAD `b249430`. File rivisti: non tracciati
  (`git status --short`: `?? docs/rtl-fpga/mercato/`, `?? lab/rtl-fpga/mercato/`). Nessuna pull request.
- **Tipo (checklist, "PR type"):** `mixed` (Python e awk = application; `.sh` = scripts/tooling; CSV e Markdown = dati e
  documenti): passate tutte le categorie della checklist.
- **Revisore:** un'istanza di Claude, senza utente presente. Punti di approvazione della skill: presa la raccomandazione,
  **deciso da Claude, da rivedere** (nessun piano in `docs/designs/`: audit sul testo della richiesta in testa a
  `MERCATO.md`; learnings fra progetti: domanda non fatta, lo script scrive in `~/.gstack`; Fix-First: nessuna modifica,
  revisione in sola lettura come chiesto dal compito; unico file scritto: questo).
- **Revisore esterno:** non lanciato da questa istanza. Codex: `command -v codex` → assente (`CODEX_MODE: not_installed`).
  Il revisore esterno indipendente lo lancia a parte un'altra istanza (regola di `CLAUDE.md`).

### Cosa ho letto

- Skill, per intero: `SKILL.md`, `sections/preamble.md`, `manifest.json`, `full-workflow.md`, `plan-completion.md`,
  `review-army.md`, `edge-case-audit.md`, `shared-code-reuse.md`, `checklist.md`, `gate-integrity.md`, i 12 file di
  `specialists/`.
- Lavoro rivisto: `docs/rtl-fpga/mercato/MERCATO.md`, `gstack/01-plan-ceo-review.md`, `gstack/02-review.md`; tutti i
  programmi di `lab/rtl-fpga/mercato/calcoli/`, le uscite `uscita_*.txt`, i dati di `dati/` (in particolare
  `prove.csv`, `gruppi-per-azienda.csv`, `github-esito.csv`, `github-controllo.md`, `strumenti-*.csv`,
  `velocita-*.csv`, `tempi-*.csv`), `fonti/velocita-fonti.txt` e `fonti/trendforce-top10-2025.txt`, `uvm/` (script,
  `RISULTATI-UVM.md`, `log/`, `diag1-diff/`).
- Contesto: `CLAUDE.md`, `docs/rtl-fpga/PIANO-v4.md` (righe 16, 85-102, 440-470), `studi/prezzi/PREZZI.md` (§3.3, §4,
  righe 38-50, 207-238, 265, 312-316), `lab/rtl-fpga/dati/parendi_tab3.csv`, `docs/rtl-fpga/testbench-clienti/STIMA.md`
  §2 e `lab/rtl-fpga/testbench-clienti/velocita.py`, `docs/rtl-fpga/n5-clock/RISULTATI-n5.md`,
  `docs/rtl-fpga/aziende-ai/ANALISI.md`, `docs/rtl-fpga/aziende-ai-revisione/REVISIONE.md`.

### Cosa ho rifatto girare (copia in `/tmp/rev04`, niente scritto nel repo)

| Comando di §9 | Esito |
|---|---|
| `elenco_aziende.py` | identico byte per byte a `dati/aziende-tutte.csv` (`cmp`) |
| `prove.py` | identico a `dati/prove.csv` |
| `gruppi.py --per-azienda` | identico a `uscita_gruppi.txt` e `dati/gruppi-per-azienda.csv` |
| `gruppi.py --senza-sponsor` | identico a `uscita_gruppi_senza_sponsor.txt` |
| `gruppi.awk` (SENZA_SPONSOR=0) | identico a `uscita_gruppi_awk.txt`; stessi numeri di `gruppi.py` |
| `velocita.py` / `velocita.awk` | identici alle uscite salvate |
| `costo.py` / `costo.awk` (mawk 1.3.4) | identici alle uscite salvate; i due modi danno gli stessi numeri |
| `piccoli.py` / `piccoli.awk` | identici alle uscite salvate; stessi numeri |
| `esegui.sh` (con `LOG=/tmp/rev04_uvmlog`, su una copia di `/home/claude/uvmprova2` in `/tmp/rev04_uvm`; `uvmprova2` solo letta) | `obj_ex_run`, `obj_core`, `obj_12a`, `obj_12b`, `obj_v1`: uguali ai file di `uvm/log/` a meno del percorso e dei secondi (`diff` dopo `sed`); errori 29, 26, 3, 33; esempio Antmicro `UVM_ERROR 0`, `UVM_FATAL 0`, uscita 0. Tempo 1 min 17 s |
| grep su OpenTitan 77efd231 (copia) | 127 file, 7 `uvm_config_db#(CFG_T)`, `tool: vcs` a riga 15, `` `ifndef VERILATOR`` in `clk_rst_if.sv:20` |

Non lanciati (come chiesto): `github_org.py`, `github_codice.py` (rete), `prepara.sh` (scarica da GitHub).

**Numeri di MERCATO.md contro le uscite:** controllati uno per uno §1-§7 (gruppi, strumenti, pesi di D, elenchi A e B,
effetto `--senza-sponsor`, velocità GEM/ESSENT/Snyder/BSG, tabella A-B per S e w, tabella C per G, q1 e L, L*,
pareggi 1,58 e 2,43, incasso 0,85 / 2,5 / 5,1 M$, compilazione 5,84-7,19). **Tutti coincidono con le uscite dei
programmi**, tranne due numeri calcolati a mano (rilievo N6). In più: 89 fuori dalla Cina con UVM, di cui 10 in A o B
(comando: `awk` su `gruppi-per-azienda.csv` → `C1 79, B 7, A 3`); 594 ricerche GitHub (420 + 174 righe), 198 coppie,
175 aziende, nessuna ricerca fallita; 16 righe in `github-esito.csv`; 56 aziende negli annunci nuovi (nessun doppio).

### Fonti controllate in questo giro

- PlanV, DVCon Europe 2025 (PDF citato): 3 banchi UVM, `uvm_test_1` passa, `uvm_test_2` si ferma in "Verilate",
  `uvm_test_cvv` si ferma in "Simulate"; autore Yilou Wang, PlanV GmbH. **Corrisponde** a MERCATO §5 e RISULTATI-UVM.
- Forum Altair, discussione 66837: "DSim Free Individual License is supported until September 1, 2026".
  **Corrisponde** a MERCATO §7 punto 3 (ma senza indirizzo nel repo: rilievo N5).

## Specialisti applicati

Nessuno strumento per lanciare sotto-agenti in questa istanza: **ogni specialista è passato in linea, uno per uno**
(scarto di copertura rispetto alla skill, dichiarato). Edge-case audit (Step 4.8) in linea con la rubrica
"defensive-security and chaos engineer". Gate scan, `gstack-review-log`, `gstack-review-precision`,
`gstack-specialist-stats`, learnings, telemetria: **non lanciati** (scrivono fuori dal repo).
`Gate edits: UNAVAILABLE — helper non lanciato (scrive fuori dal repo); letto a mano: nei file non ci sono test,
soglie di CI o regole di lint allentate.`

| Specialista | Adattamento ai file | Esito |
|---|---|---|
| testing / testing-reliability | il "test" è il secondo modo (awk) e il confronto con le uscite salvate | due modi uguali per tutti i conti; ma tutti e due usano la stessa formula S×G/q1 (rilievo N1, non lo può vedere un secondo modo che rifà lo stesso modello) |
| maintainability | conteggi e descrizioni nei documenti contro i file | rilievi N3, N4, N5, N6 |
| security | grep di segreti (`ghp_`, `github_pat_`, `AKIA`, `sk-`, chiavi private, `Authorization`, `token=`) | NO FINDINGS; pacchetti Python con versione fissa e `--only-binary :all:` in un venv della cartella di lavoro |
| targeted (money/gate/auth/secret) | spese, cancelli, segreti | NO FINDINGS: nessuna spesa; script di rete con tentativi limitati |
| performance | tempi dei programmi | NO FINDINGS (secondi; UVM 77 s) |
| data-migration / api-contract / state-machines | nessuno schema, API o macchina a stati | NO FINDINGS (non applicabili) |
| reliability | correttezza dei conti e dei modelli | rilievi N1, N2 |
| simplification | struttura in più | NO FINDINGS (consigli non bloccanti: `velocita.py` stampa ancora ESSENT "a 8 thread", che `costo.py` non usa più) |
| cross-cutting | punti fra file (STIMA.md → costo.py → MERCATO) | rilievo N1 (il modello di S in STIMA e la formula di S_c non sono coerenti) |
| design | nessuna interfaccia | non applicabile |

Edge-case audit (in linea): fonte mancante → `prove.py` ora esce con errore (provato: messaggio `ERRORE: manca dati/...`,
riga 69); nome sconosciuto → si ferma; azienda con sole prove "sponsor" in `--senza-sponsor` → D1 in tutti e due i modi;
campi con `;` fra virgolette in `prove.csv` non rompono `gruppi.awk` (le prime 4 colonne non ne hanno; uscite uguali).
EDGE-CASE AUDIT (inline): nessun rilievo oltre N1-N6.

## Rilievi del giro 1: corretti davvero?

| Rilievo | Esito | Prova |
|---|---|---|
| CEO R1 (ALTO) S_c con Verilator diversi | **corretto** nella forma chiesta (ancora a 1 thread con G di lr10, prova con G 2,296, In breve 3 / §6 / N3 riscritti) | `costo.py` righe 43-59; uscita uguale in awk. Resta un difetto nuovo nella stessa formula: N1 |
| CEO R2 "le uniche 19", "al massimo" | corretto ("almeno 19", "anche prendendole tutte", "un minimo") | MERCATO righe 33, 51, 264 |
| CEO R3 date | corretto: MERCATO righe 17-18 dichiara "senza data" o "n" | `prove.csv`: 114 `n` (file del 17/12) e 90 "copia senza data" (annunci "letti oggi", §2) |
| CEO R4 N6 superato | corretto | MERCATO riga 259 coincide con `RISULTATI-n5.md` righe 12-17 e 27-33 |
| CEO R5 / M2 conti a mano | corretto: `piccoli.py` e `piccoli.awk` | uscite uguali: 847780, 2543340, 5086680, 5,84-7,19 |
| CEO R6 / B1 98 righe, 67 aziende | corretto | MERCATO riga 77 |
| CEO R7 UVM 89 | corretto ("10 di queste sono anche nei gruppi A e B"; 25 per nome) | comando sopra |
| CEO R8 citazione GEM | **corretto solo in MERCATO**; `fonti/velocita-fonti.txt` dice ancora "unstable and crashed" | rilievo N4 |
| CEO R9 etichette | corretto | MERCATO righe 158-159, 200 |
| M1 "160 senza dati" | corretto: 156 D1 + 6 D2 = 162; 45,6% senza fonti fuori dalla Cina | `uscita_gruppi.txt` |
| M3 gruppo B ed emulatore | corretto ("Tachyum e NVIDIA solo prototipi FPGA"; N4 "o prototipi FPGA"); tutte le 17 C2 nominano emulatore o FPGA | `gruppi-per-azienda.csv`, colonne `emulatore`, `fpga` |
| B1 (resto) | corretto: 6 aziende in 7 righe; 594 in `github-controllo.md`; 17 in `elenco_aziende.py`; MaxLinear "senza data (3001 è il numero dell'annuncio)" | file citati |
| B2 Antmicro | corretto in MERCATO riga 175 e RISULTATI-UVM riga 24 | testo dei due file |
| B3 log UVM | corretto: 5 riassunti rigenerati con `esegui.sh`, `obj_12c..g` dichiarati scritti a mano | rifatto in `/tmp`: uguali (tabella sopra); resto minore in N6 |
| B4 `prove.py` senza file | corretto | `prove.py` righe 68-69 (`sys.exit`) |
| B5 Snyder ed ESSENT | corretto: tutti e due trattati come 1 thread, scritto | `costo.py` righe 13-15; MERCATO righe 144-145, 224-225 |
| B6 ByteDance e Lightelligence | corretto: tolte da `github-esito.csv`, motivo in `github-controllo.md`; C1 Cina 1 (StarFive), D1 Cina 57 | `uscita_gruppi.txt` |

## Rilievi nuovi

| Voto | Numero | Rilievi |
|---|---|---|
| CRITICO | 0 | — |
| ALTO | 0 | — |
| MEDIO | 2 | N1, N2 |
| BASSO | 4 | N3, N4, N5, N6 |

### N1 — MEDIO — S_c = S × G / q1 moltiplica per G anche il tempo del banco UVM: il "9-13,5 volte" è gonfiato fino a 1,73 volte

- **Dove:** `MERCATO.md` In breve 3 (righe 47-48, "andremmo 9-13,5 volte il simulatore a pagamento a 1 core"); §6
  righe 205-207 ("G = miglior Verilator / Verilator a 1 thread (20,6 su lr10, coerente con S...)") e tabella righe
  212-218; N3 riga 256; `calcoli/costo.py` righe 16-19 e 57 (`sc = s * g / q`); `calcoli/costo.awk` riga 24.
- **Prova:** S = 1,4-2,1 con UVM viene da `lab/rtl-fpga/testbench-clienti/velocita.py`: velocità = (T_VER + b) /
  (T_NOI + b + RT), con T_VER = 107,87 µs (Verilator multithread, **solo chip**) e il banco b = s/(1−s) × T_VER
  **tempo fisso**, uguale per Verilator e per noi (righe 14-15, 22-23, 31-33). G = 20,6 è il rapporto **del solo
  chip** (Parendi, lr10). Moltiplicare tutta S per G vuol dire supporre che il banco UVM vada 20,6 volte più piano in
  Verilator a 1 thread e 6,4 volte (G/q1) più piano nel simulatore a pagamento: nel modello da cui viene S il banco
  è fisso. Con lo stesso modello (chip a 1 thread = 20,6 × T_VER, chip del commerciale = quello / q1, banco b uguale):
  `python3 -I /tmp/rev04/script/sc.py` (copiato qui sotto) dà, con G 20,6 e GEM media:

  | Caso di STIMA | S | S_c del documento | S_c con il modello di S | prezzo massimo (w 0,25, L 0): documento → modello |
  |---|---|---|---|---|
  | banco 50%, viaggio 10 µs | 1,40 | 9,03 | **5,22** | 202,16 → **98,66** |
  | banco 20%, viaggio 2 µs | 2,08 | 13,37 | **11,11** | 319,94 → **258,65** |
  | banco 20%, viaggio 0 | 2,14 | 13,79 | **11,46** | 331,47 → **268,23** |

  Con G 2,296 (GEM media) il documento invece sottostima: 1,01-1,54 contro 1,20-1,66 (prezzo −15,58/−1,17 → −10,21/+2,12).
- **Effetto:** le conclusioni restano (con G come lr10 il gruppo C ci guadagna molto; con G basso è in pari o perde),
  ma i numeri di In breve 3, §6 e N3 sono sbagliati, e "coerente con S" è falso per la parte di banco.
- **Correzione proposta:** in `costo.py` e `costo.awk` calcolare S_c come (T_VER × G / q1 + b) / (T_NOI + b + RT) con i
  casi di STIMA (banco 20% e 50%, viaggio 0-10 µs), dichiarando l'ipotesi "banco del commerciale uguale a quello di
  Verilator" (STIMATO); riscrivere "9-13,5" (circa 5,2-11,5) e le righe della tabella.
- Programma usato (`/tmp/rev04/script/sc.py`):
  ```
  T_VER = 1e6/9270; T_NOI = 1e6/27800; G = 9.27/0.45
  F2, CORE, ING, W = 15.84, 2.856/32, 108.22, 0.25
  def prezzo(sc): return sc*CORE + (sc-1)*W*ING - F2
  for g in (G, 2.296):
    for q1 in (3.2, 24.259):
      for s in (0.2, 0.5):
        b = s/(1-s)*T_VER
        for rt in (0, 2, 10):
          S = (T_VER+b)/(T_NOI+b+rt); sc_ok = (T_VER*g/q1 + b)/(T_NOI+b+rt); sc_doc = S*g/q1
          print(g, q1, s, rt, round(S,2), round(sc_doc,2), round(prezzo(sc_doc),2), round(sc_ok,2), round(prezzo(sc_ok),2))
  ```

### N2 — MEDIO — "I due riferimenti pubblici stanno sotto: in regressione il cliente C perde" è falso a prezzo 0 e 11 con DSim

- **Dove:** `MERCATO.md` §6 righe 226-229.
- **Prova:** la frase cita L* "con G = 20,6 e GEM media 1,08-4,22 $/h ... (S 1,4-2,1, prezzo 0 e 23)". Da
  `calcoli/uscita_costo.txt`: `Lstar_P0` = **1,67** (S 1,4) e **1,08** (S 2,1). Il riferimento DSim è 2,40 $/h:
  **sopra**, non sotto. Conto diretto (w = 0, L = 2,40, guadagno = S_c × (core + L) − (F2 + P)):
  `python3 -c` → S_c 9,01: +6,59 $/h a P 0, −4,41 a P 11; S_c 13,52: **+17,81 a P 0, +6,81 a P 11**, −5,19 a P 23.
  Quindi con una licenza al livello DSim il cliente C in regressione ci guadagna a prezzi bassi; perde al prezzo medio
  23. (Con N1 corretto L* a prezzo 0 diventa 1,29-2,94: DSim resta sopra una parte dell'intervallo.)
- **Correzione proposta:** "al prezzo medio (23 $/h) i due riferimenti stanno sotto L* e il cliente C perde in
  regressione; a prezzo 0-11 $/h, con una licenza al livello DSim (2,40 $/h), ci guadagna".

### N3 — BASSO — §1: fra le 94 nuove non ci sono "nove dei dieci maggiori fabless" né "gli sponsor di Verilator"

- **Dove:** `MERCATO.md` righe 58-64 ("Nuove in questo lavoro: 94 ..., fra cui ... nove dei dieci maggiori fabless
  del 2025 ... e gli sponsor di Verilator").
- **Prova:** `grep` in `dati/aziende-tutte.csv`, colonna `origine`: NVIDIA, AMD, Qualcomm, Broadcom, Marvell, MediaTek
  sono `censimento-169`; nuove solo Realtek, OmniVision, Novatek (3 su 9). Sponsor: Fractile, Tenstorrent, Intel,
  Marvell sono `censimento-169`; nuova solo Western Digital (1 su 5). I conteggi (280, 94) non cambiano.
- **Correzione proposta:** "fra cui 3 dei dieci maggiori fabless (gli altri 6 erano già nel censimento) e Western
  Digital, sponsor di Verilator".

### N4 — BASSO — R8 del giro 1 corretto in un file solo

- **Dove:** `lab/rtl-fpga/mercato/fonti/velocita-fonti.txt` riga 2: `"unstable and crashed"`.
- **Prova:** R8 chiedeva "citare la frase esatta in tutti e due i file"; la frase di GEM è "is unstable and crashes
  during some simulations" (giusta in MERCATO riga 148).
- **Correzione proposta:** stessa frase in `velocita-fonti.txt`.

### N5 — BASSO — due rimandi sbagliati o senza indirizzo

- `MERCATO.md` riga 11: "fine prevista 12/03/2027, `PIANO-v4.md` §5". In `PIANO-v4.md` la data è a riga 16 (§1) e
  102 (§4 "Calendario"); §5 è "Organizzazione del lavoro" (`grep -n "12/03/2027"` → solo righe 16 e 102). Correzione: §4.
- `MERCATO.md` riga 284: "(RIPORTATO, forum Altair)" senza indirizzo, unico RIPORTATO senza fonte rintracciabile nel
  repo (`grep -rn Altair` su `lab/rtl-fpga/mercato` e `PREZZI.md`: nessun indirizzo). Il dato è giusto:
  https://community.altair.com/discussion/66837/ ("supported until September 1, 2026"). Correzione: aggiungere
  l'indirizzo.

### N6 — BASSO — resti di numeri e descrizioni fuori dai programmi o non aggiornati

- `MERCATO.md` riga 124: "senza nessuna fonte 99, il 45,6%": nessun programma stampa 45,6 (`gruppi.py` riga 67-68 stampa
  solo D1 + D2). Il numero è giusto (99/217 = 45,62). Regola di `CLAUDE.md`: ogni calcolo da un programma.
- `calcoli/prove.py` riga 5: "lavoro del 17/12, 92 aziende": i tre file letti hanno 98 righe (MERCATO riga 77 lo dice).
- `uvm/RISULTATI-UVM.md` righe 80-83: elenca i riassunti di `esegui.sh` e quelli scritti a mano (`obj_12c..g`), ma non
  dice da dove vengono `log/obj_ex.txt` e `log/diag1_req.txt` (`esegui.sh` non li scrive: righe 6, 13, 15-17, 27).
- Correzione: far stampare 45,6% a `gruppi.py` e `gruppi.awk` (o citarlo come conto), "98 righe" nel docstring, una
  riga su `obj_ex.txt` e `diag1_req.txt`.

## Scope Check (Step 1.5) e audit del piano

```
Scope Check: CLEAN
Intent: richiesta di Mirco del 18/12 (MERCATO.md righe 3-11): censimento, strumenti, gruppi, velocità, prova UVM, costo, giudizio
Plan: nessun file docs/designs/ (fonte di riserva: richiesta in MERCATO.md)
Delivered: punti 1-7 presenti; correzioni dei giri 1 (CEO e review) applicate
Diff read: full (lab/rtl-fpga/mercato + docs/rtl-fpga/mercato)
Undeclared behavior changes: none
```
§10 e §11 di MERCATO.md sono ancora "da completare" (lo dicono loro).

## Esito

**PULITO** — 0 CRITICO, 0 ALTO provati. 2 MEDIO (N1, N2) e 4 BASSO (N3-N6) provati: da correggere o da scrivere con il
motivo, e le correzioni ripassano da un revisore nuovo. Nessuno dei rilievi cambia il verso delle conclusioni del
documento; N1 cambia i numeri di In breve 3 (9-13,5 → circa 5,2-11,5).

`Pre-Landing Review: 6 issues (0 critical, 6 informational)` — copertura mancante dichiarata: specialisti in linea
(nessun sotto-agente), Codex non installato, script gstack che scrivono fuori dal repo non lanciati (gate scan
`UNAVAILABLE`), ricerche GitHub e `prepara.sh` non rifatti (rete), revisore esterno lanciato a parte.
