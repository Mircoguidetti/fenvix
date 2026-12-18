# Revisione gstack `review` (full review, `--all-specialists`), GIRO 4: mercato di Fenvix (18/12/2026)

## Intestazione

- **Skill:** gstack `review` (`~/.claude/skills/gstack/review/SKILL.md`), modo **full review** con `--all-specialists`.
- **Repo:** `/home/user/fenvix`, ramo `claude/agenti`, HEAD `b249430`. File rivisti: gli 82 file non tracciati
  (`git status --short -uall`: `docs/rtl-fpga/mercato/` e `lab/rtl-fpga/mercato/`, compresa `guscio-slang/`).
  Nessuna pull request.
- **PR type (checklist):** `mixed` (Python e awk = application; `.sh` = scripts/tooling; CSV e Markdown = dati e
  documenti). Passate tutte le categorie della checklist.
- **Revisore:** un'istanza di Claude, senza utente presente. Punti di approvazione della skill: presa la raccomandazione,
  **deciso da Claude, da rivedere** (nessun piano in `docs/designs/`: audit sul testo della richiesta in testa a
  `MERCATO.md`; learnings fra progetti: domanda non fatta; Fix-First: nessuna modifica, revisione in sola lettura come
  chiesto; gate findings: nessuno). Unico file scritto nel repo: questo.
- **Revisore esterno:** non lanciato da questa istanza (lo lancia a parte un'altra istanza, regola di `CLAUDE.md`).
  Codex non installato (`CODEX_MODE: not_installed`). Telemetria, `gstack-review-log`, `gstack-gate-diff`,
  `gstack-review-precision`, learnings: non lanciati (scrivono fuori dal repo; i file sono non tracciati, quindi fuori
  dal `git diff` che il gate scan legge).
  `Gate edits: UNAVAILABLE — helper non lanciato; letto a mano: nei file non ci sono test, CI, soglie o regole di lint.`

### Cosa ho letto

- Skill, per intero: `SKILL.md`, `checklist.md`, `gate-integrity.md`, `sections/preamble.md`, `plan-completion.md`,
  `full-workflow.md`, `review-army.md`, `edge-case-audit.md`, `shared-code-reuse.md`, i 12 file di `specialists/`.
- Lavoro rivisto: `MERCATO.md`, `STIMA-LAVORO.md`, `gstack/06-review-giro3.md` e `revisore-esterno.md`; tutti i programmi
  di `calcoli/` e le loro uscite; `dati/` (elenco, prove, gruppi, strumenti, github, velocità e tempi); `uvm/`
  (script, `RISULTATI-UVM.md`, `log/`, `diag1-diff/`); `guscio-slang/` (tutti e 5 i file).
- Contesto: `CLAUDE.md`, `PIANO-v4.md` (righe 446, 469, 490-502), `studi/prezzi/PREZZI.md` (righe 37-62, 207-238,
  265, 296-316), `testbench-clienti/STIMA.md`, `testbench-clienti/velocita.py`, `lab/rtl-fpga/dati/parendi_tab3.csv`,
  `aziende-ai/ANALISI.md`, `aziende-ai-revisione/dati/emulatore-*.csv`.

## Comandi di §9 rifatti (copia in `/tmp/rev08`, niente scritto nel repo)

| Comando di §9 | Esito |
|---|---|
| `elenco_aziende.py`, `prove.py` | identici byte per byte a `dati/aziende-tutte.csv` e `dati/prove.csv` (`cmp`) |
| `gruppi.py --per-azienda`, `gruppi.py --senza-sponsor`, `gruppi.awk` | identici a `uscita_gruppi*.txt` e a `dati/gruppi-per-azienda.csv` |
| `velocita.py` / `velocita.awk` | identici |
| `costo.py` / `costo.awk` (mawk 1.3.4) | identici |
| `piccoli.py` / `piccoli.awk` | identici |
| `guscio-slang/prova.py` (pyslang 9.1.0) | identico a `uscita.txt` |
| `esegui.sh` (`LOG=/tmp/rev08_uvmlog`, su una copia di `/home/claude/uvmprova2` in `/tmp/rev08_uvm` con i percorsi di `uart_abs.f` riscritti; `uvmprova2` solo letta) | `obj_ex_run`, `obj_core`, `obj_12a`, `obj_12b`, `obj_v1` **identici** a `uvm/log/` dopo aver tolto percorso e secondi; errori 29, 26, 3, 33; esempio Antmicro `UVM_ERROR 0`, `UVM_FATAL 0`, uscita 0. Tempo 1 min 20 s |

Non lanciati (come chiesto): `github_org.py`, `github_codice.py`, `prepara.sh`.

**Numeri di MERCATO.md contro le uscite, uno per uno — tutti coincidono:** 280 = 169 + 17 + 94; 217/63; tabella
gruppi (4/3/7, 12/0/12, 81/1/82, 15/2/17, 99/57/156, 6/0/6); tabella strumenti (16/118, 8/116, 89/116, 25/116,
68/117, 27/116; Cina 3/6, 1/4, 2/4, 0/3, 2/3, 1/3); D 48,4 / 90,5 / 57,9% e D1 45,6%; elenchi A e B;
`--senza-sponsor` (A 3+3, B 11, WD → C1, Marvell → C2); 89 UVM fuori Cina, 10 in A o B (controllato su
`gruppi-per-azienda.csv`); 98 righe e 67 aziende del 17/12 (P 9, A 42, N 14, F 2, X 31); 56 annunci; 7 righe e 6
aziende di "altre fonti"; 594 ricerche (420 + 174), 175 aziende, 16 "sì", nessuna ricerca fallita; Verilator 2 e cocotb
3 nel lavoro del 17/12; GEM 1,09-24,3 (3,20), 0,54-7,10 (1,44), V8/V1 1,57-4,16 (2,30); ESSENT 0,095-0,92 (0,28); BSG
39,6; G lr10 = 9,27/0,45 = 20,6; tabella A-B (tutte le 20 celle); S ≥ 2,20 e 23,84; tabella C (tutte le 7 righe, S_c e
prezzi con L = 0 e L = 2,40); riga del motore di fase 2 (4,62-9,82, 82,64-223,65; 1,69-2,88, 2,85-35,23; 1,07-1,42,
−13,91/−4,33); 9,1-15,8; S = 1,40 e 2,14; pareggi 1,58 e 2,43; L* Piano B (1,42-3,65, 3,61-9,10; 6,59-17,41,
16,33-42,95; 17,73-53,01, 43,75-130,55) e strada Verilator (1,29-2,95, 3,30-7,36); L 0,27-0,45; 0,85 / 2,5 / 5,1 M$;
5,84-7,19. Nessun numero vecchio rimasto (grep di 8,32, 12,13, 20,53, 29,87, 111,18, 295,74, "17 / 116", "meno
favorevoli": zero righe).

## Correzioni del giro 3: giuste?

| Correzione | Esito | Prova |
|---|---|---|
| Licenza accesa nel Piano B in `costo.py` | **giusta** | `v_b = v_c − l` (righe 76-77): V = S_c×(core+L) + (S_c−1)×w×ing − L, cioè risparmio di licenze (S_c−1)×L; `lstar_b` (righe 79-80) = (F2 + P − S_c×core)/(S_c − 1), "mai" se S_c ≤ 1. Derivazione: S_c×(core+L) − L − F2 − P = 0 → L(S_c−1) = F2 + P − S_c×core. Controllo a mano: S_c 5,22, P 0 → (15,84 − 0,466)/4,22 = 3,64 ≈ 3,65 (S_c non arrotondato) |
| Licenza accesa nel Piano B in `costo.awk` | **giusta e indipendente** | `guadb` (riga 12): costo con noi (T/S)×(F2 + P + L + w×ing), bisezione su P e su L (righe 13-23); stessi numeri di `costo.py` in tutte le 24 righe; "mai" negli stessi 4 casi |
| q1 di OpenPiton8 da `velocita.py`/`.awk` | **giusta** | 4820/315 = 15,30; 7666/316 = 24,26; 1441/306 = 4,709; media geometrica 12,046 nei due programmi; 5.479.795 porte nel CSV |
| Motore della stima di fase 2 | **giusta** | T_NOI = T_VER/1,94 e /2,32 (`costo.py` riga 98, `costo.awk` riga 53 con FN = FMT×MF); 1,94-2,32 = 18,0-21,5 kHz / 9,27 kHz (`PREZZI.md` righe 300-303) |
| Regola HAPS/Protium in `prove.py` | **giusta come scritta**, ma lascia lo stesso difetto di fondo del rilievo B2 del giro 3: vedi B1 sotto | `prove.py` righe 55-56; nessun falso positivo della ricerca `haps` (controllati i contesti di tutti i 13 casi, nessun "perhaps") |
| Mobileye `fpga` 1; tabella 27/116 e 1/3 | **giusta** | `strumenti-annunci-nuovi.csv` riga di Mobileye `fpga` 1; `uscita_gruppi.txt`: `fpga;27;1;116;3`; gruppi invariati |
| `RISULTATI-UVM.md` riga 94 | **giusta** | `grep -o "%Warning-[A-Z]*" log/obj_ex.txt \| sort \| uniq -c` → 16 WIDTHEXPAND, 16 WIDTHTRUNC; `grep -c "%Error"` → 0 |
| Testo §6 / In breve 3 / N3 riscritti | **giusti** | ogni numero coincide con `uscita_costo.txt` (sopra) |
| `guscio-slang/` | **numeri giusti, descrizione incompleta**: vedi B2 | `uscita.txt` rifatta identica; Verilator 5.054 accetta `$c` senza `-Wall` |

## Specialisti applicati

Nessun sotto-agente (il compito chiede di non lanciarne): **ogni specialista è passato in linea**, uno per uno
(copertura ridotta dichiarata). `Dispatching 0 specialists` come sotto-agenti; in linea:

| Specialista | Adattamento | Esito |
|---|---|---|
| testing / testing-reliability | il "test" è il secondo modo e il confronto con le uscite salvate | 13 uscite identiche; il secondo modo di `costo` è indipendente nella forma (per test, bisezione) |
| maintainability | conteggi e descrizioni contro i file | B2 |
| reliability | correttezza dei modelli e dei dati | B1 |
| cross-cutting | §6 (licenza, Piano B) contro In breve, §7 e `costo.*` | NO FINDINGS |
| security | grep di segreti (`ghp_`, `github_pat_`, `AKIA`, `sk-`, chiavi private, `xox`, `Authorization`) e file `.env`/credenziali | NO FINDINGS (le uniche righe sono le descrizioni delle revisioni precedenti) |
| targeted (money/gate/auth/secret) | spese, cancelli, segreti | NO FINDINGS (0 €; `github_codice.py` con 6 tentativi al massimo e pausa; nessuna ricerca fallita nei dati) |
| performance | tempi | NO FINDINGS (secondi; UVM 80 s) |
| data-migration / api-contract / state-machines / design | niente schemi, API, macchine a stati, interfacce | non applicabili, NO FINDINGS |
| simplification (consiglio) | struttura in più | NO FINDINGS |

**EDGE-CASE AUDIT (inline):** `lstar_b` con S_c ≤ 1 → "mai" (4 casi, uguali in awk); nessun campo `fonte` o
`citazione` vuoto nelle righe usate (controllo con programma su 17/12 non-X, annunci, altre fonti, GitHub); nessun valore
diverso da 0/1/n nelle colonne strumento; paese "n" per 4 aziende del censimento 169 (Tachyum, HyperX Logic, NovuMind,
GrAI Matter Labs) contate fuori dalla Cina: dato ereditato, nessun effetto sui gruppi A e B (Tachyum è in B ed è fuori
dalla Cina). Una fonte riletta (WebFetch, annuncio Morse Micro, gruppo A): nomina Verilator ("Verilator CASIM"),
cocotb e UVM, come la riga del CSV. Nessun rilievo oltre B1 e B2.

## Rilievi nuovi

| Voto | Numero | Rilievi |
|---|---|---|
| CRITICO | 0 | — |
| ALTO | 0 | — |
| MEDIO | 0 | — |
| BASSO | 2 | B1, B2 |

### B1 — BASSO — Riga "Prototipi su FPGA 27 / 116": stessa frase, valore diverso fra i file del 17/12 e gli annunci nuovi

- **Dove:** `calcoli/prove.py` righe 55-56 (fpga 1 per classe P o A solo con "haps" o "protium"); MERCATO §2 tabella
  (riga 105) e righe 107-108.
- **Prova (programma sulle righe P/A dei file del 17/12 e su `gruppi-per-azienda.csv`):**
  - Mythic (17/12, A): "Experience with emulation or FPGA prototyping for large-scale designs." → `fpga` 0;
    Velaura AI (annuncio nuovo): "Experience with emulation and FPGA prototyping at SoC level." → `fpga` 1.
  - Con `fpga` 0 pur nominando prototipi FPGA, fuori dalla Cina: Ayar Labs ("FPGA prototyping"), Mythic, Snowcap
    Compute ("Emulation, FPGA prototyping"), Graphcore ("emulation, FPGA prototyping"), EnCharge AI (colonna
    `quale_emulatore` "Siemens Veloce (+ prototipazione FPGA)"); dubbi Axelera AI ("FPGA verification platforms") e
    Rebellions ("or FPGA").
  - Quindi la riga è almeno **32 / 116** (34 con i due dubbi), non 27.
- **Effetto:** nessuno sui gruppi (tutte e sette hanno `emulatore` 1) né sulle conclusioni; cambia solo la riga della
  tabella di §2. È lo stesso tipo di difetto del B2 del giro 3, corretto solo per HAPS/Protium.
- **Correzione proposta:** in `prove.py` mettere `fpga` 1 anche quando `quale_emulatore` o `citazione` contiene
  "fpga" (classe P o A), oppure scrivere in §2 che la riga FPGA è un minimo e perché.

### B2 — BASSO — slang "segnala" `$c` solo come avviso: con il conteggio degli errori il controllo non distingue i due file

- **Dove:** `guscio-slang/LEGGIMI.md` righe 13-16; MERCATO §7 punto 1 (righe 319-321) e §8 (riga 336).
- **Prova:** `uscita.txt` righe 1 e 4: `solo_verilator.sv errori 0 ... warning: unknown system name '$c'
  [-Wunknown-sys-name]` e `standard.sv errori 0 ... warning: implicit conversion changes signedness ...
  [-Wsign-conversion]`. Rifatto con i codici: `solo_verilator.sv [('DiagCode(UnknownSystemName)', False)]`,
  `standard.sv [('DiagCode(SignConversion)', False)]` (`isError()` falso in tutti e due). Tutti e due i file hanno 0
  errori e 1 avviso: né "zero errori" né "zero avvisi" separano il file con `$c` da quello standard. LEGGIMI scrive per
  `standard.sv` "nessun errore, solo un avviso", lasciando intendere che l'altro abbia un errore.
- **Effetto:** il controllo a 0 € proposto in §7 e §8 funziona solo se si cerca proprio l'avviso
  `-Wunknown-sys-name`; scritto così, un controllo automatico sul numero di errori lo farebbe passare.
- **Correzione proposta:** in LEGGIMI e in §7 scrivere che slang lo dà come **avviso** e che il controllo deve fallire
  su `UnknownSystemName` (per esempio contando quel codice in `prova.py`, o trattando quell'avviso come errore).

### Note (non rilievi)

- §6, riga "2,30 (come GEM) / OpenPiton8": l'intervallo 0,76-0,83 è scritto dal basso all'alto (20% … 50%), al
  contrario dell'intestazione "banco 50% … 20%"; i prezzi seguono lo stesso ordine, quindi la riga è coerente.
- §10 e §11 di MERCATO.md sono ancora "da completare" (lo dicono loro).

## Scope Check (Step 1.5) e audit del piano

```
Scope Check: CLEAN
Intent: richiesta di Mirco del 18/12 (MERCATO.md righe 3-11): censimento, strumenti, gruppi, velocità, prova UVM, costo, giudizio
Plan: nessun file docs/designs/ (fonte di riserva: richiesta in MERCATO.md e STIMA-LAVORO.md)
Delivered: punti 1-7 presenti; correzioni dei giri 1-3 applicate
Diff read: full (82 file non tracciati in lab/rtl-fpga/mercato e docs/rtl-fpga/mercato)
Undeclared behavior changes: none
```

## Esito

**PULITO** — 0 CRITICO, 0 ALTO, 0 MEDIO provati; 2 BASSO provati (B1, B2): da correggere o da scrivere con il
motivo, e le correzioni ripassano da un revisore nuovo. Nessuno cambia i numeri dei gruppi né il verso delle
conclusioni. Le correzioni del giro 3 (licenza nel Piano B, q1 di OpenPiton8, motore di fase 2, Mobileye,
RISULTATI-UVM) sono giuste e non hanno introdotto errori nei numeri.

`Pre-Landing Review: 2 issues (0 critical, 2 informational)` — copertura mancante dichiarata: specialisti in linea
(nessun sotto-agente), Codex non installato, script gstack che scrivono fuori dal repo non lanciati (gate scan
`UNAVAILABLE`), ricerche GitHub e `prepara.sh` non rifatti (rete), revisore esterno lanciato a parte.
