# Fase 3, P9 (CL per la shell F2): `review` gstack del codice, giro 3 (22/12/2026)

Bersaglio: le correzioni dopo il giro 2, `git diff fab4a470 4f53a38d -- lab/rtl-fpga/fase3
docs/rtl-fpga/contratti/CL.md docs/rtl-fpga/fase3/P9-shell-F2-risultati.md` (7 file, +74 −36). HEAD `906dcd6d` è un
merge che non tocca questi file (`git diff --stat 4f53a38d HEAD -- ...` vuoto). Rilievi del giro 2:
`21-review-P9-codice-giro2.md` (0/0/0/3) e `revisore-esterno-P9-codice-giro2.md` (0/0/0/2). Lavoro mio solo in
`/tmp/gstack-p9-giro3/` (copie `repo/` = `git archive 4f53a38d` e `repo_fab/` = `git archive fab4a470`, librerie in
`FNXR_CARTELLA=/tmp/gstack-p9-giro3/costruito`). Nel repo ho scritto solo questo file. `/tmp/p9/` solo letto.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato leggendo**: tutto il diff; `fnx_cl.sv` r. 150-367 (ponte PCIS, `p_scrittura_in_corso`, ponte OCL, le due
  strade dell'`avvio`), `fnx_host.c` r. 1-140 (`fnxh_scrivi_bar4`), `piattaforma_cl.cpp` r. 340-465 (`motore`,
  `finta_canali`), `piattaforma_cl.h`, `test_cl.py` (`Porta`, `prova_corsie`, `prova_canali`), `test_guasti_cl.py`
  intero, `rtl_cl.py` (come si costruisce e si etichetta la libreria), `banco_cl.cpp` r. 370-400 (quando legge lo stato
  via OCL e via XDMA), `prova_v2.py` (come conta i cicli); `CL.md` tabella in cima e regole 6-11; i log dell'autore
  `/tmp/p9/log4/`, `/tmp/p9/log5/` e `/tmp/p9/prove.sh`, `chip.sh`.
- **Verificato con comandi** (Verilator 5.054, `source /home/claude/strumenti/ambiente.sh`, tutti eseguiti qui):
  - `python test_cl.py --caso 0` → **18 su 18** prove dirette passate (37 s, `/tmp/gstack-p9-giro3/caso0.log`);
  - i 3 guasti nuovi del giro 2 del file, con le 18 prove dirette e 1 programma a caso: **3 presi**
    (`guasti.log`); "avvio indiretto … stesso ciclo" preso con `(7, 1, 1, 0, 4, 1)`, come nel log dell'autore;
  - 4 guasti miei (`/tmp/gstack-p9-giro3/miei.py`) sulle due correzioni: **4 presi** (tabella sotto);
  - le due corse corte di PicoRV32 che il file dei risultati usa per il 1.279: **rifatte, stessi numeri**
    (8.014.161 e 8.039.734 cicli RTL), ma solo con `--ogni-dma 0`; con le opzioni della corsa intera
    (`--ogni-dma 5000`) vengono 8.224.371 e 8.250.224 (`corte0.log`, `corte.log`);
  - il conto del costo per Vcycle (`/tmp/gstack-p9-giro3/conto.py`, rilievo B1);
  - che i log dell'autore siano del codice giusto: le etichette delle librerie sono lo sha256 dei sorgenti
    (`rtl_cl.py` r. 33-37). Le 2 librerie che fa `test_cl.py --caso 0` dal commit `4f53a38d` (`cl-2a7af5e4920756f1`,
    `cl-6f450937ef64e09a`) sono in `/tmp/p9/costruito5`, quella di `log5/cl.log`: stesso codice byte per byte. Le
    etichette di PicoRV32 (3 × 3, W 16.384) e Rocket (8 × 8) calcolate sui sorgenti di `fab4a470`
    (`43b6d80be5722990`, `54992a3f80862b5b`) sono in `/tmp/p9/costruito3`, quella di `chip.sh` (`log4/`): giusto
    "rifatta con il codice di fab4a470";
  - i nomi dei 53 guasti presi in `log5/0-2.log` sono esattamente i 51 di `GUASTI` più i 2 di `GUASTI_TOP` (script,
    nessuno in più o in meno), 0 "NON PRESO".
- **NON verificato**: i 48 guasti vecchi non li ho rilanciati (li prendo da `log5/`, codice uguale per orari: ultimo
  sorgente cambiato alle 09:59:31, log dalle 10:00); i guasti li ho lanciati con 1 programma a caso, non 4; le 28 prove
  a caso intere (`log5/cl.log`, solo letto); PicoRV32 intero e Rocket (solo letti in `log4/`); `piattaforma_vera.c` e la
  shell vera (serve la F2).

## Skill e revisore

- Skill: gstack `review` v1.0.0 (`/root/.claude/skills/gstack/review/SKILL.md`, preambolo `45dd687aefbf`), modalità
  "full review" con `--all-specialists`. File letti per intero: `SKILL.md`, `sections/preamble.md`,
  `sections/full-workflow.md`, `sections/plan-completion.md`, `sections/review-army.md`, `sections/edge-case-audit.md`,
  `sections/shared-code-reuse.md`, `checklist.md`, `references/blocker-gate.md`, `references/secondary-flows.md`,
  `references/specialist-dispatch.md`, `greptile-triage.md`, `qa/sections/exploratory.md`, `qa/sections/scope.md`,
  `qa/sections/system-functional.md`; le checklist degli specialisti le ho usate una per una (sotto).
- Helper eseguiti: `gstack-skill-start` (SESSION_ID `407-1797934703-bddb9e9f`), `gstack-contributor-mode detect`
  (off), `gstack-review-log --start review` e `--start edge-case-audit` (e i due `--finish`),
  `gstack-review-precision select --all-specialists --markers` (REVIEW_MODE multi-agent, 10 specialisti),
  `gstack-gate-diff fab4a470`, `gstack-banned-terms` (nessuna lista), `gstack-approval-classes` (non leggibile:
  nessuna base `origin/...`), `gstack-state-matrix detect` (false), `gstack-diff-scope`, `gstack-specialist-stats`,
  `gstack-learnings-search` (nessuna voce su questo diff), `gstack-review-read` (nessuno "skipped" da riusare),
  `gstack-next-version` (offline: saltato), `gstack-codex-probe` (`CODEX_MODE: not_installed`), `gstack-qa-deadline`
  e `gstack-qa-evidence` (3 prove in `/tmp/gstack-p9-giro3/qa/`).
- **Specialisti**: in questa sessione non c'è lo strumento Agent. I 10 specialisti scelti dal selettore li ho fatti io,
  uno per uno, con la loro checklist; lo stesso per l'edge-case audit (con `--all-specialists` sarebbe un subagente).
  Non sono contesti freschi: è una riduzione di indipendenza, scritta qui.
- **Voce esterna della skill** (Codex): non installato ("outside coverage unavailable"). Per la regola di CLAUDE.md il
  revisore esterno è un'altra istanza di Claude lanciata a parte dal chiamante, con solo i file e la domanda: questo
  rapporto non lo sostituisce.
- Ricerca web: Aside non c'è (`NEEDS_ASIDE`); non serviva (nessuna API esterna da scegliere).
- Decisioni ai punti di approvazione (**deciso da Claude, da rivedere**): (1) base del diff `fab4a470` limitata ai
  percorsi del bersaglio (il selettore, sul diff intero dal `fab4a470` al working tree, conta 8.769 righe di altri
  lavori portati dal merge); (2) piano legato = la tabella "Rilievi del giro 2 e cosa è cambiato" di
  `P9-shell-F2-risultati.md`; (3) solo lettura: nessuna correzione applicata (Fix-First si ferma al rapporto);
  (4) nessun rilievo di Gate Integrity, quindi nessuna domanda sui gate; (5) apprendimenti cross-project già attivi.

## Esito

**PULITO** — rilievi provati: **CRITICO 0, ALTO 0, MEDIO 0, BASSO 1** (C/A/M/B = 0/0/0/1).

1. I 5 rilievi del giro 2 (gstack B1-B3, esterno B1-B2, B3 = esterno B2) e i due consigli: 4 chiusi del tutto con la
   prova; esterno B1 chiuso per il numero (1.279 rifatto da me, uguale) ma la spiegazione nuova del 1.409 è a metà: è
   il rilievo B1 qui sotto.
2. Le correzioni non hanno rotto niente: 18 prove dirette passate, 3 guasti nuovi presi, 4 guasti miei presi, il
   maestro dei canali con un argomento in più ha un solo chiamante (`finta_canali`, `piattaforma_cl.cpp:464`).
3. I numeri nuovi di `CL.md` e di `P9-shell-F2-risultati.md` sono veri (tabella "Numeri"), tranne la spiegazione del
   1.409 (B1).

`Pre-Landing Review: 1 issues (0 critical, 1 informational)`
`Gate edits: 5 listed, 1 read, 0 findings` (l'unico pezzo letto è `test_cl.py` `prova_canali`: i casi 5 e 6 messi
dentro un ciclo con i casi 7 e 8; le asserzioni dei casi 5 e 6 sono le stesse di prima, più il numero del caso nel
messaggio; nessuna prova allentata).

| # | Voto | Rilievo in una riga |
| --- | --- | --- |
| B1 | BASSO | `P9-shell-F2-risultati.md` r. 23-24: "1.409 per Vcycle perché ci sono dentro le 14 letture complete via OCL" lascia fuori le 125 letture dello stato via XDMA, che sono un terzo della differenza; con le sole 14 letture OCL il conto dà 1.320, non 1.279. E il 1.279 si rifà solo con `--ogni-dma 0`, che il file non dice |

## Rilievi, con la prova

### B1 — BASSO — `[INFORMATIONAL] (confidence: 9/10) docs/rtl-fpga/fase3/P9-shell-F2-risultati.md:21-24` (anche r. 47)

Testo (r. 21-24): "un Vcycle di PicoRV32 costa circa 1.280 cicli della CL contro 587 di VCPL (MISURATO con due corse
corte, 1 e 21 Vcycle, senza letture complete in mezzo: (8.039.734 − 8.014.161) / 20 = 1.279 cicli); nella corsa
intera sono 1.409 per Vcycle perché ci sono dentro le 14 letture complete via OCL (circa 4 milioni di cicli l'una)".
Stessa cosa a r. 47: "circa 1.409 per Vcycle con VCPL 587: il resto è l'host via OCL".

Prova 1, le corse corte (comandi in `/tmp/gstack-p9-giro3/corte.sh` e `corte0.sh`, da `fase3`, `prova_v2.py
/tmp/prova_pico/pico.fnx --pico ... --rtl --cl --ogni-n1 50000 --cicli N`):

```
--ogni-dma 0:     1 Vcycle → 8014161 cicli RTL;   21 Vcycle → 8039734     (i numeri del file)
--ogni-dma 5000:  1 Vcycle → 8224371 cicli RTL;   21 Vcycle → 8250224     (le opzioni della corsa intera)
```

La differenza 8.224.371 − 8.014.161 = **210.210 cicli** è una lettura dello stato intero via XDMA al Vcycle 0
(`banco_cl.cpp:392`, `if (ogni_dma > 0 && (vc % ogni_dma == 0)) confronta_dma();`). Nella corsa intera, con
`--ogni-dma 5000` e 621.533 Vcycle, queste letture sono `len(range(0, 621533, 5000))` = **125**.

Prova 2, il conto (`python3 /tmp/gstack-p9-giro3/conto.py`, cattura QA 003):

```
c = 1278.65 per Vcycle; con XDMA al Vcycle 0: 1292.65
lettura OCL r = 3,920,246; lettura XDMA x = 210,210; letture XDMA nella corsa intera = 125
corsa intera: 1408.98 per Vcycle
togliendo carico, 14 OCL e 125 XDMA: 1278.13 per Vcycle
togliendo solo carico e 14 OCL: 1320.40 per Vcycle
differenza da spiegare: 80,834,068 cicli; 14 OCL: 54,883,446 (68%); 125 XDMA: 26,276,250 (33%)
```

Secondo modo, indipendente: il modello "caricamento + 621.533 × 1.278,65 + 14 × 3.920.246 + 125 × 210.210" dà
876.055.254 contro i 875.729.628 del log (`/tmp/p9/log4/pico_cl.log`): chiude allo 0,04 %. Senza le 125 letture XDMA
mancano 26,3 milioni di cicli (3 %), cioè 42 cicli per Vcycle.

Quindi il 1.279 è giusto (rifatto da me, uguale alla cifra), ma la frase sul perché del 1.409 spiega solo due terzi
della differenza; e chi rifà le "due corse corte" con le opzioni della riga di PicoRV32 (`--ogni-dma 5000`) trova
1.292,65 per Vcycle e totali diversi di 210.210, perché il file non dice `--ogni-dma 0`.

Perché BASSO: è la spiegazione di un numero dentro un punto "NON verificato" (la velocità vera è un'altra), non cambia
nessuna regola né prova; il numero scritto (1.279) è vero. Come si sistema: a r. 22-24 "(…, con `--ogni-dma 0`: …)"
e "perché ci sono dentro le 14 letture complete via OCL (circa 3,9 milioni di cicli l'una) e le 125 letture dello stato
via XDMA (circa 210.000 l'una)"; a r. 47 "il resto è l'host via OCL e le letture dello stato".

## Rilievi del giro 2: chiusi? (domanda 1)

| Rilievo del giro 2 | Correzione | Chiuso? Prova (mia) |
| --- | --- | --- |
| gstack B1: la prova di BAR4 non distingue gli errori della macchina dallo stato | `prova_corsie` r. 285-292: a motore fermo con il bit 0 della macchina ancora acceso vuole EMACCHINA (e la parola scritta), dopo `spegni` OK | **Sì**: guasto del file "BAR4 guarda lo stato al posto degli errori della macchina" **preso** (mio e `log5/2.log`); guasto mio 3 (EMACCHINA solo se errori **e** motore non fermo) **preso**. Il guasto J del giro 2 è questo stesso del file |
| gstack B2: "AW nello stesso ciclo" provato solo con 0x44 | `finta_canali` casi 7 e 8 (0x1C, `IND_ADDR` = 0x8000_0001), `prova_canali` cicla su (5, 7) e (6, 8); guasto nuovo nel file | **Sì**: il guasto nuovo del file è uguale al mio B del giro 2 (`p_scrittura_in_corso && !(ps == P_LIBERO && pcis_awvalid)` = `P_WDATO || P_WCORSIE || P_BRESP`, perché in quegli stati `ps != P_LIBERO`), **preso** con `(7, 1, 1, 0, 4, 1)`: AW preso al ciclo della decisione, bit 2 acceso, ma il Vcycle è partito. Guasti miei 2 (bit 2 della strada indiretta senza il caso nuovo) **preso** `(7, 1, 1, 0, 0, 0)` e 4 (indiretto rifiutato solo in `P_WCORSIE`) **preso**; mio 1 (solo r. 316, 0x44) **preso** |
| gstack B3 = esterno B2: "20 guasti" in `CL.md` | "18 guasti … (9 delle scritture, 4 delle letture, 1 dell'arbitro, 4 dei canali …)" | **Sì**: conto delle sezioni di `GUASTI` (script): scritture 9, letture 4, arbitro 1, canali 4 = 18 |
| esterno B1: "circa 1.280 cicli per Vcycle" non nel log | scritte le due corse corte e il conto; perché 1.409 | **In parte**: il 1.279 è vero (8.014.161 e 8.039.734 rifatti da me, uguali); il perché del 1.409 è a metà → **B1** |
| consigli: commenti di `piattaforma_cl.h` e `fnx_host.h` | `piattaforma_cl.h` r. 31-35 descrive i casi 5-8; `fnx_host.h` r. 37-38 dice ECL, ETEMPO, EMACCHINA | **Sì** (letti contro `finta_canali` e `fnxh_scrivi_bar4`) |

Guasti miei (con le 18 prove dirette e 1 programma a caso, `/tmp/gstack-p9-giro3/guasti.log`):

| Guasto mio | Esito |
| --- | --- |
| 1: r. 316 (`avvio` a 0x44) con l'espressione vecchia al posto di `p_scrittura_in_corso` | preso `(5, 1, 1, 0, 4, 1)` |
| 2: bit 2 della strada indiretta (r. 295) senza il caso dello stesso ciclo | preso `(7, 1, 1, 0, 0, 0)` |
| 3: `fnxh_scrivi_bar4` torna EMACCHINA solo se errori della macchina e motore non fermo | preso |
| 4: `avvio` indiretto rifiutato solo in `P_WCORSIE` (r. 324) | preso `(7, 0, 0, 0, 4, 1)` |

## Errori nuovi delle correzioni? (domanda 2)

Nessuno provato. Guardati: `motore` ha un argomento in più (`ocl_a`) e un solo chiamante; `br_canali` passa il
caso così com'è (`banco_cl.cpp:532-533`) e `finta_canali` rifiuta un caso sconosciuto; nel caso 7 l'`avvio` indiretto
scrive in `avvio` il dato `{ind_whi, ind_wlo}` rimasto dalle letture prima, ma `fnx_macchina.sv:58` parte con
qualunque dato (`avvio = h_req && macch && h_we && !occupato && h_addr[3:0] == 4'd1`), quindi il ramo "partito" non
dipende da quel dato; `IND_ADDR` si riscrive a ogni giro perché `P.hr` lo cambia; i casi 5 e 6 hanno le stesse
asserzioni di prima. Le 18 prove dirette passano sul commit e il "senza guasti" del giro guasti passa.

## Numeri (domanda 3)

| Dove | Scritto | Fonte o misura mia | Esito |
| --- | --- | --- | --- |
| `CL.md` r. 26 | 18 guasti del ponte e dell'arbitro (9 + 4 + 1 + 4) | conto delle sezioni di `GUASTI` | giusto |
| `CL.md` r. 31-32 | guasti nominati delle regole 9 e 10, casi 5-8 | ogni nome è una chiave di `GUASTI`; casi in `finta_canali` | giusto |
| risultati r. 21-24 | (8.039.734 − 8.014.161) / 20 = 1.279 | mie corse con `--ogni-dma 0`: 8.014.161 e 8.039.734; 25.573 / 20 = 1.278,65 | giusto (ma vedi B1 per le opzioni) |
| risultati r. 23-24 | 1.409 perché ci sono le 14 letture OCL, circa 4 milioni l'una | 3.920.246 l'una (giusto "circa 4 milioni"); ma il 33 % della differenza sono 125 letture XDMA | **a metà (B1)** |
| risultati, prove a caso | 28 su 28, 1.314 cicli, 771 s, col codice finale, con altre 5 prove sulla macchina | `log5/cl.log`: "28 programmi x 3 Vcycle … 1314 cicli … 662 s", "18 prove dirette passate (771 s)"; librerie di `costruito5` con le etichette dei sorgenti di `4f53a38d`; in quei minuti giravano i 3 pezzi dei guasti, PicoRV32 e Rocket | giusto |
| risultati, guasti | 53 su 53 (51 + 2), 894 + 858 + 864 s, `log5/` | `log5/0.log` 19/19 (894 s), `1.log` 17/17 (858 s), `2.log` 17/17 (864 s); nomi = `GUASTI` ∪ `GUASTI_TOP` | giusto |
| risultati, PicoRV32 rifatta | fab4a470, stessi numeri, 290 Vcycle/s | `log4/pico_cl.log`: 621533 Vcycle, 875729628, 127160367, 1314, 0, 0, "290 Vcycle/s", firmware uguale; etichetta della libreria = sorgenti di `fab4a470` | giusto |
| risultati, Rocket rifatta | stessi numeri, 11 Vcycle/s, ultima lettura 262,9 s | `log4/rocket_cl.log`: 24000, 191886448, 28160786, 1314, 0, 0, "11 Vcycle/s", "262.9 s" | giusto |
| risultati, riga PicoRV32 | "Dopo fab4a470 nel RTL e nell'host è cambiato solo un commento (`fnx_host.h`)" | `git diff fab4a470 4f53a38d -- lab/rtl-fpga/fase3/rtl lab/rtl-fpga/fase3/host`: solo `fnx_host.h` r. 37-38, commento | giusto |
| risultati, tabella dei giri | giro 2: 0/0/0/3 e 0/0/0/2 | i due rapporti del giro 2 | giusto |

## Note (consigli, non rilievi)

- `[ADVISORY]` `CL.md` r. 31 e la riga "Prove dirette" dei risultati descrivono `prova_corsie` solo "a motore in corsa:
  EMACCHINA": manca il caso nuovo "a motore fermo con gli errori accesi: EMACCHINA, spenti: OK"; la riga "Prove dirette"
  non dice che `prova_canali` prova anche l'`avvio` indiretto (lo dice `CL.md` r. 32).
- `[ADVISORY]` resta il consiglio del giro 2 su `fnx_host.c:110-111` ("l'host li spegne dopo averli guardati": lo fa
  chi chiama, non `fnx_host.c`); la tabella del giro 2 non lo nomina.

## Plan Completion Audit (sezione della skill)

Piano legato: la tabella "Rilievi del giro 2 e cosa è cambiato" (`P9-shell-F2-risultati.md`, 5 righe).

- [DONE] gstack B1, gstack B2, gstack B3 = esterno B2, consigli — con la prova nella tabella sopra.
- [PARTIAL] esterno B1: numero giusto e rifatto; spiegazione del 1.409 a metà (B1).
- `COMPLETION: 4/5 DONE, 1 PARTIAL, 0 NOT DONE, 0 UNVERIFIABLE`

```
Scope Check: CLEAN
Intent: correggere i 5 bassi (4 diversi) e i consigli del giro 2 della revisione del codice di P9
Plan: tabella "Rilievi del giro 2 e cosa è cambiato" di docs/rtl-fpga/fase3/P9-shell-F2-risultati.md
Delivered: prova di BAR4 con gli errori accesi a motore fermo, casi 7 e 8 dei canali (avvio indiretto), 2 guasti
  nuovi, "18 guasti" in CL.md, conto del 1.279, commenti, numeri delle corse rifatte
Plan items: 4 DONE, 1 PARTIAL, 0 NOT DONE
Diff read: full (7 file, 15 hunk)
Undeclared behavior changes: none (il codice di CL e host non cambia; cambiano solo la finta, le prove e i commenti)
```

## Specialisti (fatti da me uno per uno; niente strumento Agent)

`Dispatching 10 specialists: security, data-migration, api-contract, design, performance, state-machines, testing,
maintainability, simplification, cross-cutting.` (`DIFF_LINES` 8.769 dal `fab4a470` al working tree; sul bersaglio
110 righe)

- security: NO FINDINGS (niente shell, niente `subprocess` nuovo; i guasti scrivono solo nella cartella temporanea).
- data-migration: NO FINDINGS. design: nessuna interfaccia (`SCOPE_FRONTEND` falso). performance: NO FINDINGS (8
  chiamate dei canali in più, 0,0 s). state-machines: NO FINDINGS (`SCOPE_STATE_MACHINE=false`; le macchine della CL
  non cambiano).
- api-contract: NO FINDINGS (`motore` è nel namespace anonimo, un chiamante; `finta_canali` stessa firma).
- testing: NO FINDINGS (le due prove nuove prendono il guasto del file e i miei 4).
- maintainability (consigli): le due note sopra. simplification: NO FINDINGS.
- cross-cutting: B1 (documento contro banco e log).

`SPECIALIST REVIEW: 1 findings (0 critical, 1 informational) from 10 specialists` — `PR Quality Score: 9.5/10`

## Edge-case audit (fatto da me; con `--all-specialists` sarebbe un subagente)

Guardati: nel caso 7 con d da 0 a 4 il confine "rifiutato / partito" (`t_aw <= c_ocl + 1`) si vede tutti e due
(asserzione `visti`); nel ramo "partito" del caso 7 una scrittura PCIS a motore in corsa butta la parola e accende gli
errori della macchina, che `P.spegni` spegne prima del giro dopo; `prova_corsie` nuova dipende da `P.err_m() == 1`
lasciato dalla parola buttata, controllato con `assert` prima; `P.hr` cambia `IND_ADDR`, riscritto a ogni giro;
il limite di 20.000 cicli del maestro non si tocca (le prove durano 0,0 s). Nessun rilievo oltre a B1.
`EDGE-CASE AUDIT (inline): NO FINDINGS`
`Recommendation: correggere B1 (due frasi del file dei risultati) because il resto delle correzioni è giusto e provato.`

## Exploratory QA and Verification Results

| Field | Value |
| --- | --- |
| Date / revision | 22/12/2026, `4f53a38d` (HEAD `906dcd6d` uguale sul bersaglio), copie in `/tmp/gstack-p9-giro3/repo` e `repo_fab` |
| Caller / depth | review, solo lettura, smoke da 5 minuti (`gstack-qa-deadline`) più le prove della tabella del giro 2 |
| Surfaces | funzionale: `test_cl.py --solo`, guasti, corse corte di PicoRV32, conto |
| Runtime | Verilator 5.054, Python del venv, gcc/g++ di sistema |
| Fixture | librerie in `/tmp/gstack-p9-giro3/costruito`; nessun file del repo cambiato tranne questo rapporto |

| Contratto | Prova | Atteso → visto | Esito |
| --- | --- | --- | --- |
| BAR4: errori della macchina, non lo stato | 001 `--solo prova_corsie` | passata → passata | pass |
| `avvio` indiretto nello stesso ciclo e negli stati | 002 `--solo prova_canali` | passata → passata | pass |
| conto del 1.279 / 1.409 | 003 `conto.py` | chiude con le 14 letture OCL → chiude solo con le 125 XDMA | fail (B1) |
| tutte le prove dirette | `test_cl.py --caso 0` | 18 → 18 | pass |
| guasti nuovi del file | 3 di `GUASTI` | 3 presi → 3 | pass |
| guasti miei | 4 | 4 presi → 4 | pass |
| corse corte del file | `prova_v2.py --cicli 1` e `21`, `--ogni-dma 0` | 8.014.161 / 8.039.734 → così | pass |

Checkpoint: [checkpoint 002](/tmp/gstack-p9-giro3/qa/exploration-002.json),
[checkpoint 003](/tmp/gstack-p9-giro3/qa/exploration-003.json) (catture in `/tmp/gstack-p9-giro3/qa/.qa-evidence/`).
Limiti: 48 guasti vecchi non rilanciati, prove a caso intere, PicoRV32 intero e Rocket non rifatti, shell vera non
vista. Processi: tutti i miei sono finiti; restano solo file in `/tmp/gstack-p9-giro3/`.

## Per il prossimo giro

Giro 3 del codice: gstack `review` 0/0/0/1, **PULITO**. Il revisore esterno (altra istanza di Claude, solo file e
domanda) è un lavoro a parte del chiamante. Il basso B1 va corretto o scritto con il motivo, e la correzione ripassa da
un revisore nuovo.
