# Revisione gstack `review` (full review, `--all-specialists`), GIRO 3: mercato di Fenvix (18/12/2026)

## Intestazione

- **Skill:** gstack `review` (`~/.claude/skills/gstack/review/SKILL.md`), modo **full review** con `--all-specialists`.
  Versione gstack `1.111.7.0`, commit `c2a5f2ad6`.
- **Repo:** `/home/user/fenvix`, ramo `claude/agenti`, HEAD `b249430`. File rivisti: i 75 file non tracciati
  (`git status --short`: `?? docs/rtl-fpga/mercato/`, `?? lab/rtl-fpga/mercato/`; 6.027 righe). Nessuna pull request.
- **PR type (checklist):** `mixed` (Python e awk = application; `.sh` = scripts/tooling; CSV e Markdown = dati e
  documenti): passate tutte le categorie della checklist.
- **Revisore:** un'istanza di Claude, senza utente presente. Punti di approvazione della skill: presa la raccomandazione,
  **deciso da Claude, da rivedere** (nessun piano in `docs/designs/`: audit sul testo della richiesta in testa a
  `MERCATO.md`; learnings fra progetti: domanda non fatta; Fix-First: nessuna modifica, revisione in sola lettura come
  chiesto; gate findings: nessuno). Unico file scritto nel repo: questo.
- **Revisore esterno:** non lanciato da questa istanza (lo lancia a parte un'altra istanza, regola di `CLAUDE.md`).
  Codex: `command -v codex` → assente (`CODEX_MODE: not_installed`).

### Cosa ho letto

- Skill, per intero: `SKILL.md`, `sections/preamble.md`, `full-workflow.md`, `plan-completion.md`, `review-army.md`,
  `edge-case-audit.md`, `shared-code-reuse.md`, `checklist.md`, `gate-integrity.md`, i 12 file di `specialists/`.
- Lavoro rivisto: `MERCATO.md`, `STIMA-LAVORO.md`, `gstack/01-04` e `revisore-esterno.md`; tutti i programmi di
  `lab/rtl-fpga/mercato/calcoli/` e le loro uscite; `dati/` (in particolare `aziende-tutte.csv`, `prove.csv`,
  `gruppi-per-azienda.csv`, `strumenti-*.csv`, `github-*.csv`, `velocita-*.csv`, `tempi-*.csv`); `fonti/`
  (`velocita-fonti.txt`, `trendforce-top10-2025.txt`); `uvm/` (script, `RISULTATI-UVM.md`, `log/`, `diag1-diff/`).
- Contesto: `CLAUDE.md`, `PIANO-v4.md` (righe 16, 85-120, 440-500), `studi/prezzi/PREZZI.md` (righe 37-50, 79-116,
  207-238, 265, 312-316), `testbench-clienti/STIMA.md` (§1-§2, U8), `testbench-clienti/velocita.py`,
  `lab/rtl-fpga/dati/parendi_tab3.csv`, `aziende-ai/ANALISI.md`, `aziende-ai-revisione/REVISIONE.md` e i suoi
  `dati/emulatore-*.csv`.

### Cosa ho rifatto girare (copia in `/tmp/rev06`, niente scritto nel repo)

| Comando di §9 | Esito |
|---|---|
| `elenco_aziende.py` | identico byte per byte a `dati/aziende-tutte.csv` (`cmp`) |
| `prove.py` | identico a `dati/prove.csv` |
| `gruppi.py --per-azienda` | identico a `uscita_gruppi.txt` e a `dati/gruppi-per-azienda.csv` |
| `gruppi.py --senza-sponsor` | identico a `uscita_gruppi_senza_sponsor.txt` |
| `gruppi.awk` (SENZA_SPONSOR=0) | identico a `uscita_gruppi_awk.txt` |
| `velocita.py` / `velocita.awk` | identici alle uscite salvate |
| `costo.py` / `costo.awk` (mawk 1.3.4) | identici alle uscite salvate |
| `piccoli.py` / `piccoli.awk` | identici alle uscite salvate (45,6% stampato dai due) |
| `esegui.sh` (`LOG=/tmp/rev06_uvmlog`, su una copia di `/home/claude/uvmprova2` in `/tmp/rev06_uvm` con i percorsi di `uart_abs.f` riscritti; `uvmprova2` solo letta) | `obj_ex_run`, `obj_core`, `obj_12a`, `obj_12b`, `obj_v1`: **identici** a `uvm/log/` dopo aver tolto percorso e secondi (`diff`); errori 29, 26, 3, 33; esempio Antmicro `UVM_ERROR 0`, `UVM_FATAL 0`, uscita 0. Tempo 1 min 31 s |

Non lanciati (come chiesto): `github_org.py`, `github_codice.py`, `prepara.sh`.

**Numeri di MERCATO.md contro le uscite** (controllati uno per uno): 280 = 169 + 17 + 94; 217/63; tabella gruppi;
tabella strumenti; pesi di D 48,4 / 90,5 / 57,9% e 45,6%; elenchi A e B; effetto `--senza-sponsor` (WD → C1, Marvell
→ C2); 89 UVM fuori Cina, 10 in A o B; 98 righe e 67 aziende del 17/12; 56 annunci; 7 righe e 6 aziende di "altre
fonti"; 594 ricerche (420 + 174), 198 coppie org, 175 aziende, 16 "sì"; GEM 1,09-24,3 (3,20), 0,54-7,10 (1,44),
V8/V1 1,57-4,16 (2,30); ESSENT 0,095-0,92 (0,28); BSG 39,6; tabella A-B; tabella C (S_c 5,22-11,46, 1,30-1,88, 35-152,
1,20-1,66, 4,6-17,3 e tutti i prezzi); 9,1-15,8; pareggi 1,58 e 2,43; L* 1,29-2,95, 3,30-7,36, 8,32-12,13,
20,53-29,87; 0,85 / 2,5 / 5,1 M$; 5,84-7,19. **Tutti coincidono.** "S ≥ 2,2" e "16,86" sono RIPORTATI da
`PREZZI.md` (righe 238, 314), dove ci sono. Unica differenza fra i due modi: 227,54 (py) contro 227,53 (awk) in una
cella di Snyder che il documento non cita (arrotondamento della bisezione).

## Rilievi del giro 2: corretti davvero?

| Rilievo del giro 2 | Esito | Prova |
|---|---|---|
| R2/N1 modello S_c con banco UVM a tempo fisso | **corretto** | `costo.py` righe 59-66 e `costo.awk` righe 104-112: (T_VER×G/q1 + b)/(T_NOI + b + RT), b = s/(1−s)×T_VER, come `velocita.py` righe 22-23 e 31-33; numeri uguali al programma di controllo del giro 2 (5,22 / 11,46; 98,66 / 268,23); sensibilità b/q1 sui due lati stampata (9,14 / 15,83) |
| R1 Piano B di `PIANO-v4.md` citato | **corretto** | `sed -n 498,500p PIANO-v4.md`: "Piano B (UVM): se Verilator non regge i banchi UVM (G0, U0 o U5)..."; citato in In breve 3-4, §5, N2, §7 e `RISULTATI-UVM.md` righe 105-111 |
| R3/N2 L* limitato al prezzo medio | **corretto** | MERCATO righe 241-245: "Al prezzo medio ... stanno sotto L*"; "A prezzo 0, con DSim ... ci guadagnerebbe (L* 1,29)": uguale a `uscita_costo.txt` |
| N3 3 fabless e 1 sponsor nuovi | **corretto** | riga 65-68; `aziende-tutte.csv`: Realtek, OmniVision, Novatek, Western Digital `nuovo`; NVIDIA, AMD, Qualcomm, Broadcom, Marvell, MediaTek, Fractile, Tenstorrent, Intel `censimento-169` |
| N4 citazione GEM in `velocita-fonti.txt` | **corretto** | riga 2: "is unstable and crashes during some simulations" |
| N5 §4 per il calendario; indirizzo Altair | **corretto** | MERCATO riga 11 (§4; `PIANO-v4.md` righe 85 e 102); riga 303 e `velocita-fonti.txt` riga 12 con https://community.altair.com/discussion/66837/ |
| N6 45,6% da un programma | **corretto** | `uscita_piccoli.txt` e `_awk.txt`: "99 su 217 = 45.6%"; MERCATO riga 128 cita il file |
| N6 `prove.py` "92 aziende" | **corretto** | docstring riga 5: "98 righe, di cui 92 aziende cercate negli annunci" |
| N6 `obj_ex.txt` e `diag1_req.txt` | **corretto, con un errore nuovo piccolo** | `RISULTATI-UVM.md` righe 93-95; `diag1_req.txt` ha i 5 file giusti (uguali ai 5 diff con `REQ_T`); per `obj_ex.txt` vedi B3 |
| CEO giro 2: "S misurata" | **corretto** | riga 157: "traguardo o stima, non ancora misurata su FPGA" |

## Specialisti applicati

Nessuno strumento per lanciare sotto-agenti in questa istanza (e il compito chiede di non lanciarne): **ogni
specialista è passato in linea**, uno per uno (scarto di copertura dichiarato). Edge-case audit (Step 4.8) in linea con
la rubrica "defensive-security and chaos engineer". Gate scan (`gstack-gate-diff`), `gstack-review-log`,
`gstack-review-precision`, `gstack-specialist-stats`, learnings, telemetria: **non lanciati** (scrivono fuori dal repo;
i file sono non tracciati, quindi fuori dal `git diff` che il gate scan legge).
`Gate edits: UNAVAILABLE — helper non lanciato; letto a mano: nei file non ci sono test, CI, soglie o regole di lint.`

`Dispatching 0 specialists` come sotto-agenti; in linea:

| Specialista | Adattamento | Esito |
|---|---|---|
| testing / testing-reliability | il "test" è il secondo modo e il confronto con le uscite salvate | 12 uscite identiche; il secondo modo di `costo` rifà gli stessi modelli (non può vedere M1, che è un errore di modello) |
| maintainability | conteggi e descrizioni contro i file | B1, B3 |
| reliability | correttezza dei modelli e dei dati | M1, B2 |
| cross-cutting | §6 (modello del costo) contro §7 e In breve 4 (Piano B) | M1 |
| security | grep di segreti (`ghp_`, `github_pat_`, `AKIA`, `sk-`, chiavi private, `Authorization:`, `token=`, `xox`) e file `.env` | NO FINDINGS |
| targeted (money/gate/auth/secret) | spese, cancelli, segreti | NO FINDINGS (0 €; script di rete con tentativi limitati, non rilanciati) |
| performance | tempi | NO FINDINGS (secondi; UVM 91 s) |
| data-migration / api-contract / state-machines / design | niente schemi, API, macchine a stati, interfacce | non applicabili, NO FINDINGS |
| simplification (consiglio) | struttura in più | NO FINDINGS |

**EDGE-CASE AUDIT (inline):** fonte mancante → `prove.py` esce con errore; nome sconosciuto → si ferma; `prove.py`
riga 95 `cl in 'PA'` sarebbe vero anche per una classe vuota, ma nei 98 righe nessuna classe è vuota
(`P 9, A 42, N 14, F 2, X 31`): non raggiungibile oggi, non è un rilievo. Ricerche GitHub: nessuna riga con
`total_count` negativo né candidato vuoto (`github-org-candidati.csv`, 280 aziende). Nessun rilievo oltre M1 e B1-B3.

**Fonti:** una a campione in questo giro (annuncio GreenWave Radios, WebFetch): nomina UVM, VCS e QuestaSim ed
emulazione, come la riga di `strumenti-annunci-nuovi.csv`. Il PDF di GEM non è raggiungibile da questa macchina
(proxy 403): non riletto in questo giro.

## Rilievi nuovi

| Voto | Numero | Rilievi |
|---|---|---|
| CRITICO | 0 | — |
| ALTO | 0 | — |
| MEDIO | 1 | M1 |
| BASSO | 3 | B1, B2, B3 |

### M1 — MEDIO — Il conto della licenza del gruppo C vale per la strada Verilator, ma il documento manda il gruppo C sul Piano B, dove la licenza resta accesa

- **Dove:** `calcoli/costo.py` righe 27-32 e 40-41 (`v_c = sc*(CORE + l) + ...`, L* = (F2 + P)/S_c − core) e
  `costo.awk` riga 89; MERCATO §6 righe 220-230 (colonna "L = 2,40 $/h") e 241-245 (L*); N7 riga 276.
- **Prova:** il documento dice che il gruppo C ci arriva "solo con il Piano B" (riga 44-45), che con il Piano B "il
  gruppo C tiene il suo banco UVM e la sua licenza" (riga 56) e "il suo simulatore e la sua licenza" (riga 294-295).
  Con il Piano B il simulatore a pagamento gira per tutta l'ora di f2 (fa girare il banco e il guscio): per ogni ora di
  f2 il cliente risparmia S_c ore di core e licenza ma ne usa ancora 1 di licenza. Risparmio = S_c×(core + L) − L, non
  S_c×(core + L). Programma (`/tmp/rev06/script/pianob.py`, G 20,6, w 0,25, L* a w = 0):

  | q1, banco | S_c | L* (P 0, P 23) di `costo.py` | L* con il Piano B | prezzo max con L = 2,40: documento → Piano B |
  |---|---|---|---|---|
  | GEM media, 50% | 5,22 | 2,95 / 7,36 | 3,65 / 9,10 | 111,18 → 108,78 |
  | GEM media, 20% | 11,46 | 1,29 / 3,30 | 1,42 / 3,61 | 295,74 → 293,34 |
  | GEM peggiore, 50% | 1,30 | 12,13 / 29,87 | 53,01 / 130,55 | −4,59 → −6,99 |
  | GEM peggiore, 20% | 1,88 | 8,32 / 20,53 | 17,73 / 43,75 | 12,76 → 10,36 |

  Formula Piano B: L* = (F2 + P − S_c×core)/(S_c − 1); prezzo max = colonna del documento − L.
- **Effetto:** le conclusioni restano (al prezzo medio i riferimenti pubblici stanno sotto L*, anzi più di prima; a
  prezzo 0 con DSim e banco al 20% il cliente ci guadagna ancora: 1,42 < 2,40), ma le cifre di L* stampate (in
  particolare "GEM peggiore 8,32-12,13 e 20,53-29,87") valgono solo per la strada Verilator, che per banchi come
  OpenTitan il documento stesso dice non basta.
- **Correzione proposta:** in `costo.py` e `costo.awk` stampare anche il caso Piano B (licenza accesa durante l'ora di
  f2) e scrivere in §6 a quale strada vale ogni riga; oppure dichiarare che la colonna L e L* sono solo per la strada
  Verilator.

### B1 — BASSO — "I numeri di GEM, i meno favorevoli a noi (S_c 5,2-11,5)": nella stessa tabella GEM peggiore dà 1,30-1,88

- **Dove:** MERCATO righe 235-236; In breve 3 righe 48-49 ("con i numeri di GEM andremmo 5,2-11,5 volte").
- **Prova:** `uscita_costo.txt`, G 20,6: "GEM peggiore 24.259" → S_c 1,30 e 1,88 (tabella di §6, riga 227). I numeri
  5,2-11,5 sono la media geometrica di GEM, non i meno favorevoli. La frase dopo (righe 236-238) nomina il caso
  peggiore, quindi §6 nel complesso lo dice; In breve 3 no.
- **Correzione proposta:** "con la media di GEM (5,2-11,5); nel caso peggiore di GEM 1,3-1,9, intorno al pareggio" in
  In breve 3 e §6.

### B2 — BASSO — Riga "Prototipi su FPGA 17 / 116" contata per difetto e con una regola applicata in due modi

- **Dove:** MERCATO §2 tabella, riga 98; `prove.py` righe 51-52 e 95 (classe P o A → `fpga` 0);
  `dati/strumenti-annunci-nuovi.csv` righe di Mobileye e Neurophos.
- **Prova:** (1) nei file del 17/12 queste aziende di classe P o A nominano prototipi FPGA, ma `prove.py` le mette a
  `fpga` 0: Etched "ZeBu Server 5 (16 unita) + HAPS" (P), Tenstorrent "Palladium/Veloce/ZeBu/HAPS", Openchip
  "HAPS/Protium/ProFPGA", Rivos "Protium/HAPS", Ventana "Protium/HAPS", Google TPU "HAPS/ZeBu/Veloce/Palladium" (A);
  in `gruppi-per-azienda.csv` tutte e sei hanno `fpga` 0. (2) Stessa frase, valore diverso: Mobileye "Palladium,
  ZeBu, or Haps" → `fpga` 0; Neurophos "(e.g., Palladium, ZeBu, or HAPS)" → `fpga` 1.
  Quindi fuori dalla Cina le aziende che nominano prototipi FPGA sono almeno 24, non 17.
- **Effetto:** nessuno sui gruppi (tutte hanno già `emulatore` 1, e i gruppi usano emulatore o FPGA). Cambia solo la
  riga della tabella di §2.
- **Correzione proposta:** in `prove.py` mettere `fpga` 1 quando la colonna `quale_emulatore` nomina HAPS, Protium,
  ProFPGA, Prodigy o FPGA; Mobileye `fpga` 1; oppure scrivere in §2 che la riga FPGA è un minimo.

### B3 — BASSO — `RISULTATI-UVM.md` riga 94: "solo avvisi WIDTHTRUNC"

- **Dove:** `uvm/RISULTATI-UVM.md` riga 94 (aggiunta dalla correzione N6 del giro 2).
- **Prova:** `grep -o "%Warning-[A-Z]*" log/obj_ex.txt | sort | uniq -c` → 16 `WIDTHEXPAND`, 16 `WIDTHTRUNC`;
  `grep -c "%Error"` → 0.
- **Correzione proposta:** "solo avvisi di larghezza (WIDTHTRUNC e WIDTHEXPAND), nessun errore".

## Scope Check (Step 1.5) e audit del piano

```
Scope Check: CLEAN
Intent: richiesta di Mirco del 18/12 (MERCATO.md righe 3-11): censimento, strumenti, gruppi, velocità, prova UVM, costo, giudizio
Plan: nessun file docs/designs/ (fonte di riserva: richiesta in MERCATO.md e STIMA-LAVORO.md)
Delivered: punti 1-7 presenti; correzioni dei giri 1 e 2 applicate
Diff read: full (lab/rtl-fpga/mercato + docs/rtl-fpga/mercato)
Undeclared behavior changes: none
```
§10 e §11 di MERCATO.md sono ancora "da completare" (lo dicono loro).

## Esito

**PULITO** — 0 CRITICO, 0 ALTO provati. 1 MEDIO (M1) e 3 BASSO (B1-B3) provati: da correggere o da scrivere con il
motivo, e le correzioni ripassano da un revisore nuovo. Nessuno cambia il verso delle conclusioni del documento.

`Pre-Landing Review: 4 issues (0 critical, 4 informational)` — copertura mancante dichiarata: specialisti in linea
(nessun sotto-agente), Codex non installato, script gstack che scrivono fuori dal repo non lanciati (gate scan
`UNAVAILABLE`), ricerche GitHub e `prepara.sh` non rifatti (rete), PDF di GEM non raggiungibile, revisore esterno
lanciato a parte.
