# Fase 3, P9 (CL per la shell F2): `review` gstack del codice, giro 2 (22/12/2026)

Bersaglio: le correzioni dopo il giro 1, `git diff 9134ab45 fab4a470 -- lab/rtl-fpga/fase3
docs/rtl-fpga/contratti/CL.md docs/rtl-fpga/fase3/P9-shell-F2-risultati.md docs/rtl-fpga/fase3/P9-shell-F2-piano.md`
(14 file, +464 −43). HEAD `4d1a4c41` è un merge che non tocca questi file (`git diff --stat fab4a470 HEAD -- ...`
vuoto). Rilievi del giro 1: `20-review-P9-codice-giro1.md` (0/0/3/7) e `revisore-esterno-P9-codice-giro1.md`
(0/0/1/3). Lavoro mio solo in `/tmp/gstack-p9-giro2/` (copie `repo/` e `repo2/` fatte con `git archive fab4a470`,
librerie in `FNXR_CARTELLA=/tmp/gstack-p9-giro2/costruito`). Nel repo ho scritto solo questo file.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato leggendo**: tutto il diff; `fnx_cl.sv` intero (dopo la correzione), `fnx_host.c` e `fnx_host.h` interi,
  `piattaforma_cl.cpp` intero (finta normale e il maestro nuovo `motore`/`finta_canali`), `test_guasti_cl.py` intero, le
  parti cambiate di `test_cl.py`, `banco_cl.cpp` (uso di `fnxh_errori`), `prova_v2.py --cl` (come conta i cicli); i log
  dell'autore `/tmp/p9/log/`, `log2/`, `log3/`, `log4/` (solo letti).
- **Verificato con comandi** (Verilator 5.054, `source /home/claude/strumenti/ambiente.sh`, tutti eseguiti qui):
  - `python test_cl.py --caso 0` → **18 su 18** prove dirette passate (40 s);
  - `bash f2/lint_f2.sh` → "lint F2: passato (0 avvisi ...)", rc 0, top del repo con lo stesso sha256 di prima,
    nessuna cartella `mktemp` lasciata in `/tmp`; con una riga aggiunta a mano al top: rc 1 e la riga **resta**
    nel file (B7 chiuso);
  - `misura_4k.py` → 527 / 648 / 1.049 / 1.301 cicli (8,23 / 10,12 / 8,20 / 10,16 per battuta): uguali a `CL.md` §3;
  - 15 guasti di `test_guasti_cl.py` (tutti quelli nuovi o cambiati del giro 2, più due vecchi vicini), con le 18
    prove dirette: **15 presi** (`/tmp/gstack-p9-giro2/suite.log`);
  - 6 guasti miei (`/tmp/gstack-p9-giro2/miei/miei.py`, lanciati con `lancia.py`): 4 presi, **2 non presi** (B1, B2
    sotto);
  - `prova_mappa` su una copia di `CL.md` con le righe 0x20 e 0x24 scambiate → fallisce (B5 chiuso);
  - due corse corte di PicoRV32 con la CL (`prova_v2.py ... --rtl --cl --cicli 3000` e `--cicli 9000`, letture
    complete solo all'inizio e alla fine) per controllare il "circa 1.280 cicli della CL per Vcycle" del file dei
    risultati: (19.744.361 − 12.065.458) / 6.000 = **1.279,8** cicli per Vcycle (giusto).
- **NON verificato**: i 34 guasti di `GUASTI` che non ho rilanciato (li prendo dai log dell'autore `/tmp/p9/log3/`,
  51 su 51) e le prove a caso con 28 programmi (`log3/cl.log`); i guasti li ho lanciati con le sole prove dirette (e
  i miei con 1 programma a caso), non con 4 programmi come l'autore; PicoRV32 intero e Rocket con il codice corretto
  (nel file dei risultati "IN CORSA", `log4/` ancora a metà); `piattaforma_vera.c` e la shell vera (serve la F2).

## Skill e revisore

- Skill: gstack `review` v1.0.0 (`/root/.claude/skills/gstack/review/SKILL.md`, preambolo `45dd687aefbf`), modalità
  "full review" con `--all-specialists`. File letti per intero: `SKILL.md`, `sections/preamble.md`,
  `sections/full-workflow.md`, `sections/plan-completion.md`, `sections/review-army.md`, `sections/edge-case-audit.md`,
  `sections/shared-code-reuse.md`, `checklist.md`, `references/blocker-gate.md`, `references/secondary-flows.md`,
  `references/specialist-dispatch.md`, i file dei 12 specialisti, `qa/sections/exploratory.md`, `qa/sections/scope.md`,
  `qa/sections/system-functional.md`.
- Helper eseguiti: `gstack-skill-start` (SESSION_ID `407-1797931818-cf874507`), `gstack-contributor-mode detect`
  (off), `gstack-review-log --start review` e `--start edge-case-audit` (e i due `--finish`),
  `gstack-review-precision select --all-specialists --markers` (REVIEW_MODE multi-agent, 10 specialisti),
  `gstack-gate-diff 9134ab45`, `gstack-banned-terms` (nessuna lista), `gstack-approval-classes` (non leggibile: nessuna
  base `origin/...`), `gstack-state-matrix detect` (false), `gstack-diff-scope`, `gstack-specialist-stats`,
  `gstack-learnings-search` (2 voci, nessuna su questo diff), `gstack-review-read` (nessuno "skipped" da riusare),
  `gstack-next-version` (versioni nulle: saltato), `gstack-qa-deadline` e `gstack-qa-evidence` (5 prove in
  `/tmp/gstack-p9-giro2/qa/`).
- **Specialisti**: in questa sessione non c'è lo strumento Agent. I 10 specialisti scelti dal selettore li ho fatti io,
  uno per uno, con la loro checklist; lo stesso per l'edge-case audit (con `--all-specialists` sarebbe un subagente).
  Non sono contesti freschi: è una riduzione di indipendenza, scritta qui.
- **Voce esterna della skill** (Codex): `codex` non è installato (`CODEX_MODE: not_installed`, "outside coverage
  unavailable"). Per la regola di CLAUDE.md il revisore esterno è un'altra istanza di Claude lanciata a parte dal
  chiamante, con solo i file e la domanda: questo rapporto non lo sostituisce.
- Ricerca web: Aside non c'è (`NEEDS_ASIDE`); non serviva (nessuna API esterna da scegliere).
- Decisioni ai punti di approvazione (**deciso da Claude, da rivedere**): (1) base del diff `9134ab45` limitata ai
  percorsi del bersaglio (il merge-base con `main` porta 9.743 righe di altri lavori); (2) piano legato = la tabella
  "Rilievi del giro 1 e cosa è cambiato" di `P9-shell-F2-risultati.md`; (3) solo lettura: nessuna correzione
  applicata (Fix-First si ferma al rapporto); (4) nessun rilievo di Gate Integrity, quindi nessuna domanda sui gate;
  (5) apprendimenti cross-project già attivi (`cross_project_learnings: true`), nessuna domanda.

## Esito

**PULITO** — rilievi provati: **CRITICO 0, ALTO 0, MEDIO 0, BASSO 3** (C/A/M/B = 0/0/0/3).

1. Tutti i 14 rilievi del giro 1 (10 della `review`, 4 dell'esterno; 3 sono gli stessi visti da tutti e due) e il consiglio sono chiusi dalle loro correzioni:
   per ognuno c'è sotto la prova (prova passata, guasto preso, comando). Per l'esterno B2 il codice è corretto, ma la
   sua prova non distingue gli errori della macchina dal suo stato: è il rilievo nuovo B1.
2. Le correzioni non hanno rotto niente che ho visto: 18 prove dirette passate, lint pulito, 15 guasti nuovi o cambiati
   presi. Ho trovato 2 buchi nuovi e piccoli nelle prove di due correzioni (B1, B2: un guasto mio non preso per
   ognuno) e un conto sbagliato in `CL.md` (B3). Il codice di CL, host e finta è giusto in tutto quello che ho provato.
3. I numeri di `CL.md` e di `P9-shell-F2-risultati.md` sono veri (tabella "Numeri" sotto), tranne il "20 guasti" (B3).

`Pre-Landing Review: 3 issues (0 critical, 3 informational)`
`Gate edits: 13 listed, 9 read, 0 findings` (nel bersaglio 5 pezzi senza etichetta, in `test_cl.py` e
`test_guasti_cl.py`: due prove rese più strette, `prova_mappa` e `assert r == ECL`; due prove nuove nell'elenco; il
guasto "arbitro: risposta al PCIS anche se non servito" tolto insieme al filo `r_pcis`, giustificato dalla prova di
equivalenza del rilievo M1 del giro 1; il testo di un guasto adattato al codice nuovo. Gli altri 4 pezzi, 4 `RH-13`,
sono fuori dal bersaglio.)

| # | Voto | Rilievo in una riga |
| --- | --- | --- |
| B1 | BASSO | La prova di "BAR4 a motore in corsa → EMACCHINA" non distingue gli errori della macchina dal suo stato: con `fnxh_scrivi_bar4` che legge lo stato invece degli errori tutte le prove passano |
| B2 | BASSO | Regola 10 "o il cui indirizzo la CL prende nello stesso ciclo" è provata solo per l'`avvio` a 0x44: per la strada indiretta (0x1C) un guasto che toglie solo lì il caso nuovo non è preso |
| B3 | BASSO | `CL.md` r. 26 dice "20 guasti del ponte PCIS e dell'arbitro": nel file sono 18 (9 + 4 + 1 + 4) |

## Rilievi, con la prova

### B1 — BASSO — `[INFORMATIONAL] (confidence: 9/10) lab/rtl-fpga/fase3/banco/test_cl.py:277-284`

Correzione dell'esterno B2: `fnxh_scrivi_bar4` ora legge gli errori della macchina e torna EMACCHINA
(`fnx_host.c:112`, `PROVA(pf_ocl_leggi(OCL_MACCH + 4u * M_ERR, &err));`); `CL.md` r. 130 "Poi guarda gli errori della
macchina". La prova (`test_cl.py:277-284`) mette VCPL 3000, avvia, scrive una parola: quando l'host guarda, il motore
è ancora in corsa, quindi anche lo **stato** è diverso da 0. Guasto mio J: r. 112 con `M_STATO` al posto di `M_ERR`.

```
$ python -I /tmp/gstack-p9-giro2/miei/lancia.py $PWD 1 "MIO:J BAR4 guarda lo stato invece degli errori della macchina"
prove a caso: 1 programmi x 2 Vcycle uguali al modello (...)
NON PRESO MIO:J BAR4 guarda lo stato invece degli errori della macchina  [85 s]
```

Il guasto "BAR4 senza gli errori della macchina" del file (torna sempre OK) è preso, ma un host che guarda lo stato
sbaglia quando il Vcycle finisce fra la scrittura e il controllo (la parola è buttata, lo stato è già 0: OK invece di
EMACCHINA). Perché BASSO: oggi il codice è giusto (r. 112 legge `M_ERR`), e un Vcycle con una parola buttata si vede
comunque dopo, in `fnxh_aspetta` (errori della macchina). Come si sistema: nella prova, anche un caso con il motore
fermo e il bit 0 della macchina già acceso (il commento di r. 110-111 dice che conta anche "da prima": EMACCHINA), o
un caso con VCPL piccolo in cui il Vcycle finisce prima del controllo.

### B2 — BASSO — `[INFORMATIONAL] (confidence: 8/10) lab/rtl-fpga/fase3/banco/piattaforma_cl.cpp:386; fnx_cl.sv:324`

Correzione di gstack B3 / esterno B1: `p_scrittura_in_corso` conta anche `P_LIBERO` con `awvalid` (`fnx_cl.sv:245`);
`CL.md` r. 133-135 lo promette per "`avvio` dall'OCL", che ha due strade: 0x44 (`fnx_cl.sv:316`) e il comando
indiretto 0x1C con `ind_addr` = avvio (`fnx_cl.sv:324`). Il maestro nuovo della finta usa solo 0x44
(`piattaforma_cl.cpp:386`, `t.ocl_awaddr = 0x44`), e `prova_avvio_ocl_durante_pcis` prova la strada indiretta solo
durante le corsie. Guasto mio B: a r. 324 l'espressione vecchia (`ps == P_WDATO || ps == P_WCORSIE || ps == P_BRESP`)
al posto di `p_scrittura_in_corso`:

```
NON PRESO MIO:B avvio indiretto: AW nello stesso ciclo non bloccato  [90 s]     (18 prove dirette + 1 programma)
```

Perché BASSO: oggi le due strade usano lo stesso filo (r. 316 e 324), quindi un errore vero toccherebbe quasi
sempre anche 0x44, che è provata; e succede solo se l'host non segue la regola 8. Come si sistema: in `finta_canali`
casi 5 e 6 anche la strada indiretta (scrivere `ind_addr` = 0x8000_0001, poi 1 a 0x1C), o scrivere nella riga della
regola 10 della tabella di `CL.md` che lo stesso ciclo e gli stati `P_WDATO`/`P_BRESP` sono provati solo con 0x44.

### B3 — BASSO — `[INFORMATIONAL] (confidence: 9/10) docs/rtl-fpga/contratti/CL.md:26`

La riga dice "20 guasti del ponte PCIS e dell'arbitro (corsie, righe, `bvalid`, `bid`, `rid`, `rlast`,
`awready`/`arready`/`wready` fuori tempo, ponte lento)". Conto delle sezioni di `GUASTI` (`test_guasti_cl.py`
r. 26-117):

```
$ awk ... test_guasti_cl.py
9  # ponte PCIS, scritture      4  # ponte PCIS, letture      1  # arbitro      4  # canali AXI
7  # finestra, burst, errori, contatore   4 # avvio   7 # OCL   13 # programma dell'host
```

I guasti delle categorie elencate sono 9 + 4 + 1 + 4 = **18**; con "finestra, burst, errori, contatore" sarebbero 25.
Nessun conto dà 20. È la sezione "Cosa ha verificato" che CLAUDE.md vuole esatta; BASSO perché i nomi della riga e i
guasti esistono e sono presi (51 su 51 in `log3`). Come si sistema: scrivere 18.

## Rilievi del giro 1: chiusi? (domanda 1)

| Rilievo del giro 1 | Correzione | Chiuso? Prova (mia) |
| --- | --- | --- |
| gstack M1.1: guasto equivalente su `r_pcis` | filo `r_pcis` e `r_ocl` tolti, `if (p_atteso)` (`fnx_cl.sv:184`) | **Sì**: `p_atteso` va a 1 solo con `p_grant` (r. 224-225), lint 0 avvisi; il guasto vicino "lettura: dato nella corsia sbagliata" (testo adattato) **preso** |
| gstack M1.2: errori della CL dopo il Vcycle non provati | `prova_tempi_host` (corsia parziale, poi `fnxh_vcycle` → ECL) | **Sì**: guasto "host: errori della CL non guardati dopo il Vcycle" **preso** |
| gstack M2: tempo massimo di `fnxh_scrivi_bar4` | `finta_perdi_bar4`; la prova vuole ETEMPO fra 50.000 e 60.000 cicli; `assert r == ECL` per la corsia scartata | **Sì**: prova 002 passata; guasti "BAR4 senza tempo massimo (con gli errori guardati)" e "attesa del contatore senza tempo massimo né errori" **presi** |
| gstack M3: `CL.md` "ogni riga e regola ha prova e guasto" | tabella riga per riga; regole 7 e 8 "nessuno" con il perché | **Sì**: ogni prova nominata è in `PROVE`, ogni guasto nominato è in `GUASTI`/`GUASTI_TOP` (script mio); resta il conto "20" (B3) |
| esterno M1 = gstack B2: una transazione alla volta, 4 guasti dei `ready` | `prova_canali` con `motore` (canali indipendenti) | **Sì**: i 4 guasti **presi**; guasto mio A (prima la lettura se AW e AR insieme) **preso**; guasto mio G (`wready` alto in `P_BRESP`) **preso** |
| gstack B1: rifiuto provato solo nelle corsie | `prova_canali` caso 6 (d 0, 5, 60) | **Sì**: guasti miei K (senza `P_WDATO`) e L (senza `P_BRESP`) **presi**, uno per stato; "bloccato solo durante le corsie" **preso** |
| gstack B3 = esterno B1: AW nello stesso ciclo dell'`avvio` | `(ps == P_LIBERO && pcis_awvalid)` in `p_scrittura_in_corso` | **Sì** per 0x44: caso 5 con d 0-4 vede "rifiutato" e "partito" al confine giusto (`t_aw <= c_ocl + 1`); guasto "… con l'AW preso nello stesso ciclo" **preso** (d 1). Per la strada indiretta vedi B2 |
| gstack B4: tempo massimo di `fnxh_aspetta` | `prova_tempi_host` (VCPL 4.000, tempo 2 µs) | **Sì**: guasto "fnxh_aspetta senza tempo massimo" **preso** |
| gstack B5: `prova_mappa` solo offset | una riga per offset, con il nome | **Sì**: prova 005 (righe 0x20/0x24 scambiate) → `AssertionError: OCL_IND_RLO = 0x20: la riga di CL.md non dice "dato letto, parte bassa"` |
| gstack B6 = esterno B3: letture 10 cicli per battuta | numeri misurati in `CL.md` §3, §6, regola 6, piano | **Sì**: prova 004, numeri uguali (tabella sotto) |
| gstack B7: `lint_f2.sh` riscriveva il top | `fai_top.py ... "$T/nuovo.sv"`, `trap` | **Sì**: con la modifica a mano rc 1 e la modifica resta; nessuna cartella lasciata |
| esterno B2: 0x0C conta le parole buttate | `fnxh_scrivi_bar4` → EMACCHINA; `CL.md` regola 9 | **Sì** (codice e guasto del file preso); la prova è debole, vedi B1 |
| consiglio: togliere `r_ocl`/`r_pcis` | fatto | **Sì**, lint 0 avvisi |

## Numeri (domanda 3)

| Dove | Scritto | Fonte o misura mia | Esito |
| --- | --- | --- | --- |
| `CL.md` §3 | scrittura 8,2 cicli/battuta, 4 KB in 527 cicli, 2,1 µs; lettura 10,1, 648 cicli, 2,6 µs | `misura_4k.py` mio: 527 (8,23), 648 (10,12); 8 KB 1.049 e 1.301 | giusto |
| `CL.md` §3 | transazione più lunga 1.314 cicli (5,3 µs) | `log3/cl.log` "1314 cicli"; 1.314 × 4 ns = 5,26 µs; nelle mie corse di PicoRV32 1.314 | giusto |
| `CL.md` §6 | 1,9 GB/s scrittura, 1,6 lettura | 64 B × 250 MHz / 8,23 = 1,94; / 10,12 = 1,58 | giusto |
| `CL.md` §6, piano | XSEND circa 2,1 ms per Vcycle | 64 × (0,97 + 26,1 + 5,2) µs = 2,07 ms (8 KB in lettura: 1.301 cicli = 5,2 µs) | giusto |
| `CL.md` regola 6 | 16 KB oltre gli 8 µs con 8-10 cicli/battuta | 256 battute × 8,2 = 2.099 > 2.000 | giusto |
| `CL.md` r. 26 | "20 guasti del ponte PCIS e dell'arbitro" | 18 nel file | **sbagliato (B3)** |
| risultati, prove dirette | 18 su 18 | mia corsa: 18 su 18 (40 s); `log3/cl.log` | giusto |
| risultati, prove a caso | 28 su 28, 3 Vcycle, 1.314 cicli, 579 s | `log3/cl.log`: "28 programmi x 3 Vcycle ... 1314 cicli ... 553 s", "18 prove dirette passate (579 s)" | giusto (letto, non rifatto) |
| risultati, guasti | 51 su 51 (49 + 2 del top), 685 + 721 + 700 s | `log3/0.log` 19/19 (685 s), `1.log` 16/16 (721 s), `2.log` 16/16 (700 s); `GUASTI` 49, `GUASTI_TOP` 2 | giusto; 15 rifatti da me, presi |
| risultati, giro 1 | 41 con 39 presi | `log2/`: 15 + 13 + 13 = 41, non presi i 2 di M1 | giusto (la frase nomina anche "bvalid", non preso solo in `log/`, una corsa interrotta: si legge come se fossero 3) |
| risultati, PicoRV32 | 875.729.628 cicli, circa 1.409 per Vcycle, 127.160.367 transazioni, 303 Vcycle/s | `log2/pico_cl.log`; 875.729.628 / 621.533 = 1.409,0 | giusto |
| risultati, Rocket | 191.886.448 cicli, 28.160.786 transazioni, 12 Vcycle/s, ultima lettura 238,5 s | `log2/rocket_cl.log` | giusto |
| risultati, "Cosa ha verificato" | un Vcycle di PicoRV32 circa 1.280 cicli della CL | mie due corse: (19.744.361 − 12.065.458) / 6.000 = 1.279,8 | giusto (1.409 della tabella comprende le 14 letture complete, circa 4 milioni di cicli l'una) |

## Note (consigli, non rilievi)

- `[ADVISORY]` `piattaforma_cl.h:28-33`: il commento di `finta_canali` elenca i casi 1-5, manca il 6.
- `[ADVISORY]` `fnx_host.h:37`: il commento di `fnxh_scrivi_bar4` non dice ECL/ETEMPO/EMACCHINA (lo dice `CL.md` regola 9).
- `[ADVISORY]` `fnx_host.c:110-111`: "l'host li spegne dopo averli guardati" vale per chi chiama: `fnx_host.c` non ha una
  funzione che spegne gli errori (lo fanno `Porta.spegni` nelle prove e la regola 3 per l'host).
- `[ADVISORY]` `P9-shell-F2-risultati.md` r. 21: il 1.280 è giusto (misurato qui) ma la "prova sotto" ne mostra un altro
  (1.409, con le letture complete); una mezza riga sul perché eviterebbe il dubbio.

## Plan Completion Audit (sezione della skill)

Piano legato: la tabella "Rilievi del giro 1 e cosa è cambiato" (`P9-shell-F2-risultati.md`, 12 righe).

- [DONE] 11 righe su 12, con la prova nella tabella "chiusi?" sopra.
- [PARTIAL] esterno B2 / correzione di `fnxh_scrivi_bar4`: codice giusto, prova che non distingue stato ed errori (B1).
- `COMPLETION: 11/12 DONE, 1 PARTIAL, 0 NOT DONE, 0 UNVERIFIABLE`

```
Scope Check: CLEAN
Intent: correggere i 14 rilievi (11 diversi) e il consiglio del giro 1 della revisione del codice di P9
Plan: tabella "Rilievi del giro 1 e cosa è cambiato" di docs/rtl-fpga/fase3/P9-shell-F2-risultati.md
Delivered: CL (avvio rifiutato anche con l'AW nello stesso ciclo, r_pcis/r_ocl tolti), host (BAR4 con gli errori della
  macchina), finta (scrittura BAR4 persa, maestro dei canali), 2 prove nuove e 3 più strette, 11 guasti nuovi, CL.md
  riga per riga, file dei risultati
Plan items: 11 DONE, 1 PARTIAL, 0 NOT DONE
Diff read: full (14 file, 31 hunk)
Undeclared behavior changes: fnxh_scrivi_bar4 torna EMACCHINA anche per errori della macchina accesi prima della
  chiamata (detto solo nel commento del codice, non in CL.md né in fnx_host.h)
```

## Specialisti (fatti da me uno per uno; niente strumento Agent)

`Dispatching 10 specialists: security, data-migration, api-contract, design, performance, state-machines, testing,
maintainability, simplification, cross-cutting.` (`DIFF_LINES` 9.743 sul merge-base; sul bersaglio 507 righe)

- security: NO FINDINGS (`lint_f2.sh`: `mktemp -d` e `trap 'rm -rf "$T"' EXIT` con le virgolette; `fai_top.py` scrive
  solo dove dice il secondo argomento; niente `shell=True`).
- data-migration: NO FINDINGS. design: saltato (`SCOPE_FRONTEND=false`). performance: NO FINDINGS (una lettura OCL in
  più per chiamata BAR4). state-machines: NO FINDINGS (`SCOPE_STATE_MACHINE=false`; le macchine della CL sono
  hardware, non code di approvazioni).
- api-contract: NO FINDINGS (il nuovo ritorno EMACCHINA è nell'enum e in `CL.md` regola 9; commento dell'header nelle
  note).
- testing: B1, B2. maintainability (consigli): commenti di `piattaforma_cl.h` e `fnx_host.h`. simplification: NO
  FINDINGS (`motore` è il banco che serviva). cross-cutting: B3 (contratto contro file dei guasti).

`SPECIALIST REVIEW: 3 findings (0 critical, 3 informational) from 10 specialists` — `PR Quality Score: 8.5/10`

## Edge-case audit (fatto da me; con `--all-specialists` sarebbe un subagente)

Guardati: la nuova condizione `P_LIBERO && pcis_awvalid` dipende da un ingresso solo verso registri (nessun anello
combinatorio; lint 0 avvisi) e rifiuta `avvio` solo se l'host non segue la regola 8; AW e AR insieme con la nuova
condizione (AR aspetta, la scrittura passa: caso 2 e guasto mio A); un `avvio` partito e un AW al ciclo dopo (la
scrittura trova il motore in corsa: regola 1, scritto in `CL.md` r. 135, caso 5 con d ≥ 2); `finta_perdi_bar4` con un
indirizzo non allineato (il secondo pezzo arriva, il contatore resta sotto n: ETEMPO lo stesso); `motore` che non
alza mai e poi abbassa un VALID prima del READY (regola AXI rispettata); il limite di 20.000 cicli del maestro.
Rilievi nuovi oltre a B1-B3: nessuno. `EDGE-CASE AUDIT (inline): NO FINDINGS` oltre a quelli sopra.
`Recommendation: correggere B3 (una cifra) e scegliere per B1 e B2 fra una prova in più o una riga in CL.md, because
sono buchi delle prove su codice che oggi è giusto.`

## Exploratory QA and Verification Results

| Field | Value |
| --- | --- |
| Date / revision | 22/12/2026, `fab4a470` (HEAD `4d1a4c41` uguale sul bersaglio), copie in `/tmp/gstack-p9-giro2/repo` e `repo2` |
| Caller / depth | review, solo lettura, smoke da 5 minuti (`gstack-qa-deadline`) più le prove della tabella del giro 1 |
| Surfaces | funzionale: `test_cl.py --solo`, `misura_4k.py`, lint, guasti |
| Runtime | Verilator 5.054, Python del venv, gcc/g++ di sistema |
| Fixture | librerie in `/tmp/gstack-p9-giro2/costruito`; nessun file del repo cambiato tranne questo rapporto |

| Contratto | Prova | Atteso → visto | Esito |
| --- | --- | --- | --- |
| canali AXI e `avvio` nello stesso ciclo | 001 `test_cl.py --solo prova_canali` | passata → passata | pass |
| BAR4: ECL, ETEMPO in 200 µs, EMACCHINA | 002 `--solo prova_corsie` | passata → passata | pass |
| tempi massimi dell'host, ECL dopo il Vcycle | 003 `--solo prova_tempi_host` | passata → passata | pass |
| velocità di `CL.md` §3 | 004 `misura_4k.py` | 527/648/1.049/1.301 → così | pass |
| `prova_mappa` lega offset e nome (B5) | 005 con 0x20/0x24 scambiate | fallisce → fallisce | pass |
| tutte le prove dirette | `test_cl.py --caso 0` | 18 passate → 18 | pass |
| lint e top non riscritto (B7) | `lint_f2.sh`, poi con una riga a mano | rc 0; rc 1 e riga rimasta → così | pass |
| guasti nuovi o cambiati presi | 15 di `GUASTI` | 15 presi → 15 | pass |
| BAR4 guarda gli errori, non lo stato | guasto mio J | preso → **non preso** | fail (B1) |
| `avvio` indiretto nello stesso ciclo | guasto mio B | preso → **non preso** | fail (B2) |

Checkpoint: [001](/tmp/gstack-p9-giro2/qa/.qa-evidence/001/observation.json),
[002](/tmp/gstack-p9-giro2/qa/.qa-evidence/002/observation.json), [003](/tmp/gstack-p9-giro2/qa/.qa-evidence/003/observation.json),
[004](/tmp/gstack-p9-giro2/qa/.qa-evidence/004/observation.json), [005](/tmp/gstack-p9-giro2/qa/.qa-evidence/005/observation.json).
Limiti: 34 guasti non rilanciati, PicoRV32 intero e Rocket con il codice corretto non rifatti, shell vera non
vista. Processi: tutti i miei sono finiti; restano solo file in `/tmp/gstack-p9-giro2/`.

## Per il prossimo giro

Giro 2 del codice: gstack `review` 0/0/0/3, **PULITO**. Il revisore esterno (altra istanza di Claude, solo file e
domanda) è un lavoro a parte del chiamante. I tre bassi vanno corretti o scritti con il motivo, e la correzione
ripassa da un revisore nuovo.
