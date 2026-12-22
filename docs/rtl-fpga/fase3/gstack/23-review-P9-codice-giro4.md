# Fase 3, P9 (CL per la shell F2): `review` gstack del codice, giro 4 (22/12/2026)

Bersaglio: le correzioni dopo il giro 3, `git diff 4f53a38d 76ce0e46 -- lab/rtl-fpga/fase3
docs/rtl-fpga/contratti/CL.md docs/rtl-fpga/fase3/P9-shell-F2-risultati.md` (5 file, +50 −9). HEAD `ec5c0e34` è un
merge che non tocca questi file (`git diff --stat 76ce0e46 HEAD -- ...` vuoto; working tree pulito). Rilievi del giro 3:
`22-review-P9-codice-giro3.md` (0/0/0/1) e `revisore-esterno-P9-codice-giro3.md` (0/0/0/2). Lavoro mio solo in
`/tmp/gstack-p9-giro4/` (copia `repo/` = `git archive 76ce0e46`, librerie in `FNXR_CARTELLA=/tmp/gstack-p9-giro4/costruito`).
Nel repo ho scritto solo questo file. `/tmp/p9/` solo letto.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato leggendo**: tutto il diff; `fnx_cl.sv` r. 110-125 (`e_avvio`) e r. 285-335 (bit 2, ponte OCL, le due
  strade dell'`avvio`); `fnx_host.c` intero per le funzioni (`fnxh_scrivi_bar4` r. 89-115: nessuna funzione scrive
  `OCL_ERRORI` o `M_ERR`, come dice il commento nuovo); `test_cl.py` (`Porta`, `prova_corsie`,
  `prova_avvio_ocl_durante_pcis`, `prova_arbitro`); `test_guasti_cl.py` intero; `piattaforma_cl.cpp` r. 176-200
  (`fai_durante`: un'operazione OCL dopo ogni battuta) e r. 255-335; `rtl_cl.py` (etichette delle librerie);
  `programmi/prova_v2.py` (opzioni `--cicli-rif`, `--pico`); `CL.md` tabella in cima e regole 8-11; i log dell'autore
  `/tmp/p9/log6/` e `/tmp/p9/prove.sh`.
- **Verificato con comandi** (Verilator 5.054, `source /home/claude/strumenti/ambiente.sh`, tutti eseguiti qui):
  - `python test_cl.py --caso 0` → **18 su 18** prove dirette passate (41 s, `/tmp/gstack-p9-giro4/caso0.log`);
  - le 2 librerie fatte da questa corsa (`cl-620bd5d7e9fc57a9`, `cl-979cda0e88e26425`, etichetta = sha256 dei sorgenti,
    `rtl_cl.py` r. 33-37) sono anche in `/tmp/p9/costruito6`, la cartella di `log6/cl.log` (`prove.sh`): il log è del
    codice di `76ce0e46` byte per byte;
  - i 3 guasti nuovi del file, con le 18 prove dirette e 1 programma a caso, con la riga della prova che li prende
    (`/tmp/gstack-p9-giro4/miei.py`, `file_avvio.log`, `file_host.log`): **3 presi, ognuno dalla prova nuova**;
  - 4 guasti miei: 2 presi, **2 non presi** anche con 4 programmi a caso (`miei4.log`): rilievo B1;
  - una sonda (`sonda_macch.py`) che mostra cosa fa il guasto non preso MIO:1;
  - le due corse corte di PicoRV32 con il comando **così come è scritto ora** nel file dei risultati (`--cicli-rif N
    --ogni-n1 1000000 --ogni-dma 0`, N 1 e 21; `corte.sh`, `corte.log`): **8.014.161 e 8.039.734** cicli RTL, uguali;
  - i log `/tmp/p9/log6/`: 20 + 18 + 18 = 56 presi, 0 non presi, 765 + 778 + 782 s; `cl.log` 18 dirette, 28 programmi,
    1.314 cicli, 604 s; nomi dei 54 guasti di `GUASTI` contati per sezione (9 + 4 + 7 + 1 + 4 + 7 + 7 + 15) più 2 del top;
  - cosa girava sulla macchina durante `log6` (10:38:37-10:51:40): `find / -xdev -newermt` (rilievo B2).
- **NON verificato**: i 53 guasti vecchi non li ho rilanciati (li prendo da `log6/`, codice uguale per orari: ultimo
  sorgente cambiato alle 10:38:11, log dalle 10:38:37); le 28 prove a caso intere (solo lette in `log6/cl.log`);
  PicoRV32 intero e Rocket (solo letti, sono del giro 1-2); `piattaforma_vera.c` e la shell vera (serve la F2).

## Skill e revisore

- Skill: gstack `review` v1.0.0 (`/root/.claude/skills/gstack/review/SKILL.md`, preambolo `45dd687aefbf`), modalità
  "full review" con `--all-specialists`. File letti per intero: `SKILL.md`, `sections/preamble.md`,
  `sections/full-workflow.md`, `sections/plan-completion.md`, `sections/review-army.md`, `sections/edge-case-audit.md`,
  `sections/shared-code-reuse.md`, `checklist.md`, `references/blocker-gate.md`, `references/secondary-flows.md`,
  `references/specialist-dispatch.md`, `greptile-triage.md` (inizio: nessuna PR, triage saltato), le 10 checklist degli
  specialisti, `qa/sections/exploratory.md`, `qa/sections/scope.md`, `qa/sections/system-functional.md`,
  `qa/templates/functional-report-template.md`.
- Helper eseguiti: `gstack-skill-start` (SESSION_ID `407-1797936874-727f779f`), `gstack-contributor-mode detect` (off),
  `gstack-review-log --start review` e `--start edge-case-audit` (e i due `--finish`), `gstack-review-precision select
  --all-specialists --markers` (REVIEW_MODE multi-agent, 10 specialisti), `gstack-gate-diff 4f53a38d`,
  `gstack-banned-terms` (nessuna lista), `gstack-approval-classes` (non leggibile: nessuna base `origin/...`),
  `gstack-state-matrix detect` (false), `gstack-diff-scope`, `gstack-specialist-stats`, `gstack-learnings-search`,
  `gstack-review-read` (nessun "skipped" da riusare), `gstack-qa-deadline` e `gstack-qa-evidence` (3 catture in
  `/tmp/gstack-p9-giro4/qa/`), `gstack-learnings-log`, `gstack-skill-end`. `gstack-next-version`: saltato (nessuna base
  remota del bersaglio).
- **Specialisti**: in questa sessione non c'è lo strumento Agent. I 10 specialisti del selettore li ho fatti io, uno per
  uno, con la loro checklist; lo stesso per l'edge-case audit (con `--all-specialists` sarebbe un subagente). Non sono
  contesti freschi: è una riduzione di indipendenza, scritta qui.
- **Voce esterna della skill** (Codex): `CODEX_MODE: not_installed` ("outside coverage unavailable"). Per CLAUDE.md il
  revisore esterno è un'altra istanza di Claude lanciata a parte dal chiamante, con solo i file e la domanda: questo
  rapporto non lo sostituisce.
- Ricerca web: Aside non c'è (`NEEDS_ASIDE`); non serviva.
- Apprendimento applicato: **"Prior learning applied: p9-cicli-per-vcycle-ogni-dma (confidence 9/10, from
  2026-12-22)"** (il conto del 1.279 vuole `--ogni-dma 0`).
- Decisioni ai punti di approvazione (**deciso da Claude, da rivedere**): (1) base del diff `4f53a38d` limitata ai
  percorsi del bersaglio (il selettore, sul diff intero dal `4f53a38d` al working tree, conta 8.116 righe di altri lavori
  portati dai merge); (2) piano legato = la tabella "Rilievi del giro 3 e cosa è cambiato" di
  `P9-shell-F2-risultati.md`; (3) solo lettura: nessuna correzione applicata (Fix-First si ferma al rapporto); (4)
  nessun rilievo di Gate Integrity, quindi nessuna domanda sui gate; (5) apprendimenti cross-project già attivi.

## Esito

**PULITO** — rilievi provati: **CRITICO 0, ALTO 0, MEDIO 0, BASSO 3** (C/A/M/B = 0/0/0/3).

1. I 3 rilievi del giro 3 (esterno B1, esterno B2, gstack B1) e le note: esterno B1 e gstack B1 chiusi del tutto con la
   prova; esterno B2 chiuso per le due condizioni che nomina (bit 31 e `w_d[0]`), ma il "solo `avvio`" ha una terza
   condizione (`[3:0] == 1`) che nessuna prova guarda: rilievo B1 qui sotto.
2. Le correzioni non hanno rotto niente: 18 prove dirette passate, 3 guasti nuovi presi dalla prova giusta, guasti
   miei MIO:3 e MIO:4 presi; il commento nuovo di `fnx_host.c` è vero.
3. I numeri nuovi sono veri (tabella "Numeri"), tranne "con altre 5 prove sulla macchina" (B2); e una frase vecchia
   è diventata falsa con questo diff (B3).

`Pre-Landing Review: 3 issues (0 critical, 3 informational)`
`Gate edits: 6 listed, 1 read, 0 findings` (l'unico pezzo letto, RH-13, è `lab/rtl-fpga/isa-v4/guasti_v4.py`, fuori dal
bersaglio, portato dal merge: lì un `TimeoutError` smette di contare come guasto preso, è una prova più stretta, non
allentata. Nel bersaglio `test_cl.py` e `test_guasti_cl.py` hanno solo righe aggiunte: nessuna prova tolta o allentata.)

| # | Voto | Rilievo in una riga |
| --- | --- | --- |
| B1 | BASSO | Il "rifiuto solo per `avvio`" (regola 10, B2 del giro 3) non è provato per i bit `[3:0]` di `e_avvio`: un guasto che rifiuta **ogni** scrittura nei registri della macchina durante un PCIS (es. VCPL a 0x40) non è preso |
| B2 | BASSO | `P9-shell-F2-risultati.md` r. 46: "604 s ... (`/tmp/p9/log6/cl.log`; con altre 5 prove sulla macchina)": durante `log6` giravano solo i 3 pezzi dei guasti (3, non 5) |
| B3 | BASSO | `P9-shell-F2-risultati.md` r. 49: "Dopo fab4a470 nel RTL e nell'host è cambiato solo un commento (`fnx_host.h`)": con questo diff è cambiato anche un commento di `fnx_host.c` |

## Rilievi, con la prova

### B1 — BASSO — `[INFORMATIONAL] (confidence: 9/10) lab/rtl-fpga/fase3/rtl/fnx_cl.sv:118` (prova mancante in `test_cl.py:457-470`)

Codice (`fnx_cl.sv` r. 117-119): `function automatic logic e_avvio(input logic [31:0] a); return a[31] && a[3:0] ==
4'd1;`. È usata nel bit 2 (r. 293-296) e nel rifiuto delle due strade (r. 316 per 0x40-0x7C, r. 324 per l'indiretta).
Il "solo `avvio`" sta quindi in tre condizioni: bit 31, bit `[3:0] == 1`, `w_d[0]` (solo scrittura) nella strada
indiretta. La prova nuova (`test_cl.py` r. 457-470, commento "il rifiuto vale solo per `avvio`") tocca le prime due e la
terza no: una scrittura in un core con `[3:0] = 1` (bit 31 a 0) e una lettura di `avvio`; nessuna scrittura in un altro
registro della macchina durante un PCIS (in `prova_arbitro` l'unico registro della macchina durante il PCIS è una
lettura, `(1, OCL_MACCH, 0)`).

Prova 1, guasti miei (`/tmp/gstack-p9-giro4/miei.py`, stesso metodo di `test_guasti_cl.py`: le 18 prove dirette e 4
programmi a caso, `miei4.log`):

```
senza guasti: passano
NON PRESO MIO:1 e_avvio senza i bit [3:0] (ogni registro della macchina e avvio)          return a[31];
NON PRESO MIO:2 e_avvio con il solo bit 0 (registri dispari della macchina, M_ERR compreso) return a[31] && a[0];
preso     MIO:3 bit 2 acceso anche per la lettura indiretta di avvio  (AssertionError @ test_cl.py:469)
preso     MIO:4 host: dopo l'attesa ignora il bit 0 della CL          (AssertionError @ test_cl.py:297)
```

(anche con 1 programma a caso: MIO:1 e MIO:2 non presi, `file_avvio.log`.)

Prova 2, cosa fa MIO:1 (`sonda_macch.py`): durante una scrittura PCIS di 64 parole, una scrittura OCL diretta di 77 in
0x40 (VCPL, registro 0 della macchina) e una indiretta in `A_MACCH(3)` (errori della macchina):

```
codice giusto           {'vcpl_prima': 50, 'vcpl_dopo': 77, 'err_cl': 0, 'err_m': 0}
MIO:1 e_avvio = a[31]   {'vcpl_prima': 50, 'vcpl_dopo': 50, 'err_cl': 4, 'err_m': 0}
```

Con MIO:1 la scrittura in VCPL è buttata e si accende il bit 2 (4 = `CLE_AVVIO`): un comando buono rifiutato, contro la
regola 10 ("solo `avvio` è rifiutato", `CL.md` r. 32 e 132-136). Nessuna prova se ne accorge.

Perché BASSO: il codice oggi è giusto (sonda, prima riga), e `fnx_host.c` non scrive nei registri della macchina mentre
va un DMA (regola 8). È lo stesso buco del B2 del giro 3, per la terza condizione. Come si sistema: in
`prova_avvio_ocl_durante_pcis` aggiungere fra le operazioni `durante` una scrittura diretta in un registro della
macchina che non è `avvio` (es. `(0, G['OCL_MACCH'], 77)`, poi `P.r(G['OCL_MACCH']) == 77`) e un guasto
"avvio: bit [3:0] non guardati" (`return a[31];`).

### B2 — BASSO — `[INFORMATIONAL] (confidence: 8/10) docs/rtl-fpga/fase3/P9-shell-F2-risultati.md:46`

Testo: "604 s in tutto con le prove dirette, col codice finale (`/tmp/p9/log6/cl.log`; con altre 5 prove sulla
macchina)". La frase è copiata dal giro 2 (`log5`: 3 pezzi dei guasti, PicoRV32 e Rocket = 5).

Prova: `/tmp/p9/prove.sh` fa o `test_cl.py` (argomento `cl`) o un pezzo dei guasti; `log6/` ha 4 log (`cl.log`, `0.log`,
`1.log`, `2.log`), nessun PicoRV32 né Rocket. I file cambiati su tutto il disco fra 10:38:40 e 10:51:30
(`find / -xdev -newermt '2026-12-22 10:38:40' ! -newermt '2026-12-22 10:51:30' -type f`) sono solo `/tmp/p9/log6/*`,
`/tmp/p9/costruito6/*` e `/home/claude/ext/aws-fpga-f3/.git` (il lint del top dentro i guasti), più 4 file di
`/root/.claude`. Le altre prove erano 3, non 5 (ed è coerente: 604 s contro 771 s del giro 2 con 5 prove accanto).

Perché BASSO: è il contorno di un tempo, non cambia nessuna prova né numero di esito. Come si sistema: "con altre 3
prove sulla macchina (i 3 pezzi dei guasti)".

### B3 — BASSO — `[INFORMATIONAL] (confidence: 9/10) docs/rtl-fpga/fase3/P9-shell-F2-risultati.md:49` (causa: `lab/rtl-fpga/fase3/host/fnx_host.c:110-112` di questo diff)

Testo (riga PicoRV32): "Dopo fab4a470 nel RTL e nell'host è cambiato solo un commento (`fnx_host.h`)". Questa frase
dice perché le corse di PicoRV32 e Rocket (fatte con `fab4a470`) valgono per il codice finale.

Prova: `git diff --stat fab4a470 76ce0e46 -- lab/rtl-fpga/fase3/rtl lab/rtl-fpga/fase3/host lab/rtl-fpga/fase3/f2`:

```
 lab/rtl-fpga/fase3/host/fnx_host.c | 3 ++-
 lab/rtl-fpga/fase3/host/fnx_host.h | 3 ++-
```

Tutte e due le righe cambiate sono commenti (letti), quindi la conclusione regge; ma la frase "solo un commento
(`fnx_host.h`)" con questo diff è falsa. Perché BASSO: la sostanza (cambiati solo commenti) è vera. Come si sistema: "è
cambiato solo il testo di due commenti (`fnx_host.h`, `fnx_host.c`)".

## Rilievi del giro 3: chiusi? (domanda 1)

| Rilievo del giro 3 | Correzione | Chiuso? Prova (mia) |
| --- | --- | --- |
| esterno B1: "guarda 0x08" dopo l'attesa non provato | `prova_corsie` r. 293-299: bit 0 della CL acceso da prima, 8 parole buone, vuole ECL e le 8 parole scritte; guasto "BAR4 senza gli errori della CL dopo l'attesa" | **Sì**: guasto del file **preso a `test_cl.py:297`** (l'asserzione ECL nuova; `file_host.log`); mio MIO:4 (dopo l'attesa ignora il bit 0) **preso** alla stessa riga. Nella finta le scritture BAR4 finiscono dentro `pf_bar4_scrivi`, quindi l'attesa esce al primo giro e l'ECL può venire solo dal controllo dopo (r. 108-109): la prova guarda proprio quello |
| esterno B2: nessuna prova che il rifiuto valga solo per `avvio` | `prova_avvio_ocl_durante_pcis` r. 457-470: scrittura indiretta in `ind(0, 0, 1793)` (0x701, `[3:0] = 1`, bit 31 a 0) e lettura indiretta di `A_MACCH(1)` durante 8 battute PCIS; guasti "bit 31 non guardato" e "rifiutata anche la lettura" | **In parte**: guasto "bit 31" **preso a `test_cl.py:469`** (bit 2 acceso); "rifiutata anche la lettura" **preso a `:468`** (`[0, 0, 0, 0, 0, 0, 1431660134]` = il dato vecchio 0x5555_6666, quindi la lettura cade davvero durante il PCIS); mio MIO:3 **preso**. Ma la terza condizione del "solo" (`[3:0] == 1`) resta senza prova → **B1** |
| gstack B1: corse corte senza opzioni, 1.409 spiegato a metà | comando scritto (`--cicli-rif N --ogni-n1 1000000 --ogni-dma 0`), le 125 letture XDMA nel conto | **Sì**: il comando così com'è scritto dà **8.014.161** (N 1) e **8.039.734** (N 21) (`corte.log`), (8.039.734 − 8.014.161) / 20 = 1.278,65; il conto con 14 OCL e 125 XDMA chiude (giro 3: 1.278,13 contro 1.278,65) |
| note: commento di `fnx_host.c`, riga "Prove dirette" | commento: "nessuna funzione di fnx_host li spegne, lo fa il chiamante"; riga che nomina i casi nuovi | **Sì**: `grep` in `fnx_host.c`: nessuna scrittura di `OCL_ERRORI` né di `M_ERR`; `fnxh_macch_scrivi` (`fnx_host.h:31`) e `pf_ocl_scrivi` (`piattaforma.h:27`) esistono. La riga "Prove dirette" nomina BAR4 con gli errori accesi da prima e il rifiuto solo per `avvio`, `avvio` indiretto in `prova_canali` |

Guasti (con le 18 prove dirette e 1 programma a caso; MIO:1-4 anche con 4 programmi):

| Guasto | Esito | Riga che lo prende |
| --- | --- | --- |
| file: avvio: bit 31 non guardato | preso | `test_cl.py:469` |
| file: avvio indiretto: rifiutata anche la lettura | preso | `test_cl.py:468` |
| file: host: BAR4 senza gli errori della CL dopo l'attesa | preso | `test_cl.py:297` |
| MIO:1 `e_avvio` = `a[31]` | **non preso** (B1) | — |
| MIO:2 `e_avvio` = `a[31] && a[0]` | **non preso** (B1) | — |
| MIO:3 bit 2 acceso anche per la lettura indiretta di `avvio` | preso | `test_cl.py:469` |
| MIO:4 dopo l'attesa BAR4 ignora il bit 0 della CL | preso | `test_cl.py:297` |

## Errori nuovi delle correzioni? (domanda 2)

Nessuno provato. Guardati: la prova nuova di `prova_corsie` parte da errori spenti (`P.spegni()` prima) e spegne alla
fine; la corsia parziale tocca solo la parola `a`, che le 8 buone riscrivono; `fnxh_scrivi_bar4` con `a` = 1.700
(`a % 8 = 4`) fa 2 pezzi da 4 parole, e la prova vuole tutte e 8. In `prova_avvio_ocl_durante_pcis` le 7 operazioni
cadono dopo le battute 1-7 di 8 (`fai_durante`, `piattaforma_cl.cpp:268`), quindi tutte durante la scrittura (lo
confermano i due guasti presi); `IND_ADDR` è riscritto dalla prima operazione; il dato vecchio 0x5555_6666 rende la
lettura di `avvio` distinguibile da una lettura rifiutata; `P.nvc() == n0` controlla che nessun `avvio` sia partito. Il
blocco dopo ("a PCIS fermo lo stesso avvio va") non dipende dal nuovo. I due guasti RTL nuovi stanno nella sezione
`# avvio`: il conto "18 guasti del ponte PCIS e dell'arbitro" di `CL.md` r. 26 resta giusto. 18 prove dirette passate.

## Numeri (domanda 3)

| Dove | Scritto | Fonte o misura mia | Esito |
| --- | --- | --- | --- |
| risultati r. 21-26 | comando delle corse corte; (8.039.734 − 8.014.161) / 20 = 1.279; "rifatto dalla `review` del giro 3 con gli stessi totali" | mia corsa col comando scritto: 8.014.161 e 8.039.734; giro 3 (`/tmp/gstack-p9-giro3/corte0.log`, con `--pico`): gli stessi | giusto |
| risultati r. 24-26 | 1.409 con 14 OCL (circa 4 milioni) e 125 XDMA (circa 210.000) | giro 3: 3.920.246 e 210.210; `len(range(0, 621533, 5000))` = 125 | giusto |
| risultati, prove dirette | 18 su 18, casi nuovi nominati | `caso0.log` 18 su 18; casi nel codice | giusto |
| risultati, prove a caso | 28 su 28, 1.314 cicli, 604 s, `log6/cl.log`, codice finale | `log6/cl.log`: "28 programmi x 3 Vcycle ... 1314 cicli ... 580 s", "18 prove dirette passate (604 s)"; librerie = sorgenti di `76ce0e46` | giusto |
| risultati, prove a caso | "con altre 5 prove sulla macchina" | 3 (sopra) | **sbagliato (B2)** |
| risultati, guasti | 56 su 56, 54 + 2, 765 + 778 + 782 s, 4 programmi, `log6/` | `log6/0.log` 20/20 (765 s), `1.log` 18/18 (778 s), `2.log` 18/18 (782 s), "4 programmi x 2 Vcycle"; `GUASTI` 54 + `GUASTI_TOP` 2 | giusto |
| risultati, guasti | storico: giro 1 51/51 `log3`, giro 2 53/53 `log5` | giro 3 ha verificato `log5` (53); `log3` non riletto | giusto per `log5` |
| risultati, riga PicoRV32 | "Dopo fab4a470 ... solo un commento (`fnx_host.h`)" | `git diff --stat fab4a470 76ce0e46`: anche `fnx_host.c` | **non più vero (B3)** |
| risultati, tabella dei giri | giro 3: 0/0/0/1 e 0/0/0/2, PULITO tutti e due | i due rapporti del giro 3 | giusto |
| `CL.md` r. 31 | regola 9: EMACCHINA ed ECL a motore fermo con errori accesi da prima; guasto "BAR4 senza gli errori della CL dopo l'attesa" | `test_cl.py:285-299`; nome in `GUASTI` | giusto |
| `CL.md` r. 32 | regola 10: "solo `avvio` è rifiutato, non le scritture nei core né la lettura di `avvio`"; guasti "bit 31 non guardato", "rifiutata anche la lettura" | `test_cl.py:457-470`; nomi (abbreviati) in `GUASTI` | giusto per quello che dice (il buco è in B1) |

## Note (consigli, non rilievi)

- `[ADVISORY]` La docstring di `prova_avvio_ocl_durante_pcis` (`test_cl.py:442-443`) dice ancora solo "rifiutato con
  il bit 2"; ora la prova controlla anche che il resto non sia rifiutato.
- `[ADVISORY]` Commento `test_cl.py:465` "8 battute: un'operazione dopo ognuna": le operazioni sono 7, dopo le prime 7
  battute.

## Plan Completion Audit (sezione della skill)

Piano legato: la tabella "Rilievi del giro 3 e cosa è cambiato" (`P9-shell-F2-risultati.md`, 4 righe).

- [DONE] esterno B1, gstack B1, note — con la prova nella tabella sopra.
- [PARTIAL] esterno B2: bit 31 e lettura provati; `[3:0]` no (B1).
- `COMPLETION: 3/4 DONE, 1 PARTIAL, 0 NOT DONE, 0 UNVERIFIABLE`

```
Scope Check: CLEAN
Intent: correggere i 3 bassi e le note del giro 3 della revisione del codice di P9
Plan: tabella "Rilievi del giro 3 e cosa è cambiato" di docs/rtl-fpga/fase3/P9-shell-F2-risultati.md
Delivered: BAR4 con errore della CL acceso da prima (ECL), rifiuto solo per avvio (core e lettura), 3 guasti nuovi,
  comando delle corse corte e 125 letture XDMA nel conto, commento di fnx_host.c, numeri di log6
Plan items: 3 DONE, 1 PARTIAL, 0 NOT DONE
Diff read: full (5 file, 9 hunk)
Undeclared behavior changes: none (CL e host cambiano solo in un commento; cambiano prove, guasti e documenti)
```

## Specialisti (fatti da me uno per uno; niente strumento Agent)

`Dispatching 10 specialists: security, data-migration, api-contract, design, performance, state-machines, testing,
maintainability, simplification, cross-cutting.` (`DIFF_LINES` 8.116 dal `4f53a38d` al working tree; sul bersaglio 59
righe)

- security: NO FINDINGS (nessun `subprocess` nuovo; i guasti scrivono solo in cartelle temporanee).
- data-migration: NO FINDINGS. design: nessuna interfaccia. performance: NO FINDINGS (le prove nuove durano 0,0 s).
  state-machines: NO FINDINGS (`SCOPE_STATE_MACHINE=false`; nessuna macchina a stati cambiata). api-contract: NO
  FINDINGS (nessuna firma cambiata). simplification: NO FINDINGS.
- testing: B1 (prova del "solo `avvio`" senza la terza condizione; guasti MIO:1 e MIO:2 non presi).
- maintainability: B3 (frase diventata falsa con il commento nuovo) e le due note.
- cross-cutting: B2 (documento contro log e macchina).

`SPECIALIST REVIEW: 3 findings (0 critical, 3 informational) from 10 specialists` — `PR Quality Score: 8.5/10`

## Edge-case audit (fatto da me; con `--all-specialists` sarebbe un subagente)

Guardati: dove cade ogni operazione `durante` rispetto alle battute (dopo le battute 1-7 di 8); che la lettura di
`avvio` rifiutata sia distinguibile (dato vecchio 0x5555_6666); che l'ECL della prova di BAR4 venga dal controllo dopo
l'attesa e non da quello dentro (nella finta l'attesa esce al primo giro); stato lasciato dalle prove (errori spenti
alla fine di tutte e due); rifiuto di un comando OCL buono che non è `avvio` (B1). Nessun rilievo oltre a B1-B3.
`EDGE-CASE AUDIT (inline): NO FINDINGS` (oltre a quelli già sopra).
`Recommendation: correggere B1 (una scrittura in VCPL durante il PCIS e un guasto) because è l'unica parte del "solo
avvio" della regola 10 che nessuna prova guarda; B2 e B3 sono due frasi del file dei risultati.`

## Exploratory QA and Verification Results

| Field | Value |
| --- | --- |
| Date / revision | 22/12/2026, `76ce0e46` (HEAD `ec5c0e34` uguale sul bersaglio), copia in `/tmp/gstack-p9-giro4/repo` |
| Caller / depth | review, solo lettura, smoke da 5 minuti (`gstack-qa-deadline`) più le prove della tabella del giro 3 |
| Surfaces | funzionale: `test_cl.py --solo`, guasti, corse corte di PicoRV32, sonda |
| Runtime | Verilator 5.054, Python del venv, gcc/g++ di sistema |
| Fixture | librerie in `/tmp/gstack-p9-giro4/costruito` e cartelle temporanee dei guasti; nessun file del repo cambiato tranne questo rapporto |

| Contratto | Prova | Atteso → visto | Esito |
| --- | --- | --- | --- |
| regola 9: BAR4 con errore della CL acceso da prima → ECL | 001 `--solo prova_corsie` | passata → passata | pass |
| regola 10: rifiutato solo `avvio` (core, lettura) | 002 `--solo prova_avvio_ocl_durante_pcis` | passata → passata | pass |
| regola 10: un rifiuto di ogni registro della macchina deve far fallire una prova | 003 (`miei4.log`) | preso → non preso | fail (B1) |
| tutte le prove dirette | `test_cl.py --caso 0` | 18 → 18 | pass |
| guasti nuovi del file | 3 | 3 presi → 3, dalla prova nuova | pass |
| corse corte col comando scritto | `prova_v2.py --cicli-rif 1` e `21` | 8.014.161 / 8.039.734 → così | pass |

Checkpoint: [checkpoint 002](/tmp/gstack-p9-giro4/qa/exploration-002.json),
[checkpoint 003](/tmp/gstack-p9-giro4/qa/exploration-003.json) (catture in `/tmp/gstack-p9-giro4/qa/.qa-evidence/`,
`materialize` fatto). Limiti: 53 guasti vecchi non rilanciati, prove a caso intere, PicoRV32 intero e Rocket non rifatti,
shell vera non vista. Processi: tutti i miei sono finiti; restano solo file in `/tmp/gstack-p9-giro4/`.

## Per il prossimo giro

Giro 4 del codice: gstack `review` 0/0/0/3, **PULITO**. Il revisore esterno (altra istanza di Claude, solo file e
domanda) è un lavoro a parte del chiamante. I tre bassi vanno corretti o scritti con il motivo, e la correzione ripassa
da un revisore nuovo.
