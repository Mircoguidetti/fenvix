# Fase 3, P9 (CL per la shell F2): `review` gstack del codice, giro 1 (22/12/2026)

Bersaglio: `git diff 684f1420 HEAD -- lab/rtl-fpga/fase3 docs/rtl-fpga/contratti/CL.md` (commit `c136d220` e
`9134ab45`; HEAD `19028906` è un merge che non tocca questi file: `git diff --stat 9134ab45 HEAD -- ...` vuoto).
Piano approvato: `docs/rtl-fpga/fase3/P9-shell-F2-piano.md` (correzioni del giro 3 nel commit `684f1420`).
Lavoro mio solo in `/tmp/gstack-p9-giro1/` (copia `repo/` fatta con `git archive HEAD`, librerie in
`FNXR_CARTELLA=/tmp/gstack-p9-giro1/costruito`). Nel repo ho scritto solo questo file.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato leggendo**: tutto il diff (19 file); `fnx_macchina.sv` (porta dell'host, `avvio`, stato, Vcycle fatti);
  `banco.cpp` (per il confronto con `banco_cl.cpp`); il piano, i due rapporti del giro 3
  (`19-plan-eng-review-P9-giro3.md`, `revisore-esterno-P9-piano-giro3.md`); la spec AWS al commit `c0671419`
  (`AWS_Shell_Interface_Specification.md` r. 120-128, 160-245, 296-358; `How_To_Detect_Shell_Timeout.md` r. 1-18;
  `AWS_Shell_ERRATA.md` r. 1-28; `cl_ports.vh` r. 40-60, 174-250; `CL_TEMPLATE.sv` r. 99-150).
- **Verificato con comandi** (Verilator 5.054, `source /home/claude/strumenti/ambiente.sh`, tutti eseguiti qui):
  - `bash lab/rtl-fpga/fase3/f2/lint_f2.sh` → "lint F2: passato (0 avvisi ...)", rc 0, `git status` invariato;
  - `python test_cl.py --caso 0` → 16 su 16 prove dirette passate (48 s);
  - `python test_cl.py --caso 7 --seme 3` → 7 programmi (uno per configurazione di `TORI`, anche 2 FPGA e W 32.768) ×
    3 Vcycle uguali al modello, transazione più lunga 1.314 cicli dal suo invio, 16 prove dirette passate, rc 0;
  - 17 dei 41 guasti di `test_guasti_cl.py` (15 di `GUASTI` e i 2 di `GUASTI_TOP`): 15 presi, 2 **non presi** (M1);
  - 4 guasti miei (`/tmp/gstack-p9-giro1/miei_guasti.py`): tutti e 4 **non presi** (M2, B1, B2, B4);
  - un banco Verilator mio per l'`avvio` dall'OCL nello stesso ciclo dell'AW del PCIS (`/tmp/gstack-p9-giro1/gara/`, B3);
  - misura dei cicli della CL per 4 e 8 KB (`misura_4k.py`, B6); prova di `prova_mappa` con due righe di `CL.md`
    scambiate (B5); prova di `lint_f2.sh` su una copia con il top cambiato a mano (B7).
- **NON verificato**: i 22 guasti di `GUASTI` che non ho lanciato e le prove a caso con 28 programmi (le ha
  lanciate l'autore: nel file dei risultati "IN CORSA"); PicoRV32 e Rocket con `prova_v2.py --rtl --cl` (troppo lunghi
  per il limite di 20 minuti); `piattaforma_vera.c` (serve l'SDK AWS e la F2). Il comportamento della shell vera
  (ordine, tempi, come XDMA spezza le chiamate) non si può vedere gratis: resta come scritto in `CL.md`.

## Skill e revisore

- Skill: gstack `review` v1.0.0 (`/root/.claude/skills/gstack/review/SKILL.md`, preambolo `45dd687aefbf`), modalità
  "full review" con `--all-specialists`. File letti per intero: `SKILL.md`, `sections/preamble.md`,
  `sections/full-workflow.md`, `sections/plan-completion.md`, `sections/review-army.md`, `sections/edge-case-audit.md`,
  `sections/shared-code-reuse.md`, `checklist.md`, `references/blocker-gate.md`, `references/secondary-flows.md`,
  `references/specialist-dispatch.md`, i 10 file degli specialisti scelti, `design-checklist.md` (inizio: si salta
  senza frontend), `qa/sections/exploratory.md`, `qa/sections/scope.md`, `qa/sections/system-functional.md`,
  `qa/templates/functional-report-template.md`.
- Helper eseguiti: `gstack-skill-start` (SESSION_ID `407-1797928348-75b00901`), `gstack-contributor-mode detect`
  (off), `gstack-review-log --start review` e `--start edge-case-audit`, `gstack-review-precision select
  --all-specialists --markers` (REVIEW_MODE multi-agent, 10 specialisti), `gstack-gate-diff`, `gstack-diff-scope`,
  `gstack-state-matrix detect` (false), `gstack-specialist-stats`, `gstack-banned-terms` (nessuna lista),
  `gstack-approval-classes` (non leggibile: nessuna base `origin/...`), `gstack-learnings-search`, `gstack-review-read`
  (nessuno "skipped" da riusare), `gstack-qa-deadline` e `gstack-qa-evidence` (5 prove registrate in
  `/tmp/gstack-p9-giro1/qa/`).
- **Specialisti**: lo strumento Agent non c'è in questa sessione. I 10 specialisti scelti dal selettore (security,
  data-migration, api-contract, design, performance, state-machines, testing, maintainability, simplification,
  cross-cutting) li ho fatti io, uno per uno, con la loro checklist; lo stesso per l'edge-case audit (che con
  `--all-specialists` sarebbe un subagente). Non sono contesti freschi: è una riduzione di indipendenza, scritta qui.
- **Voce esterna della skill** (Codex): `CODEX_MODE: not_installed` → "Codex not installed; outside coverage
  unavailable". Per la regola di CLAUDE.md il revisore esterno è un'altra istanza di Claude lanciata a parte dal
  chiamante; questo rapporto non lo sostituisce e non l'ho letto.
- Ricerca web: Aside non c'è (`NEEDS_ASIDE`); non ho usato WebSearch perché le correzioni proposte sono prove e testi
  locali, nessuna API esterna da scegliere.
- Decisioni ai punti di approvazione (**deciso da Claude, da rivedere**): (1) la base del diff è `684f1420` limitata ai
  percorsi del bersaglio, non il merge-base con `main` (che porta 9.206 righe di altri lavori); (2) piano legato = il
  piano P9 indicato dal chiamante; (3) modalità solo lettura: nessuna correzione applicata (Fix-First si ferma al
  rapporto, come chiesto); (4) nessun rilievo di Gate Integrity, quindi nessuna domanda sui gate.

## Esito

**PULITO** — rilievi provati: **CRITICO 0, ALTO 0, MEDIO 3, BASSO 7.** Il codice della CL, dell'host e della finta è
giusto in ogni prova che ho fatto; i rilievi sono quasi tutti su prove e guasti che non provano quello che il piano e
`CL.md` dicono. I medi e i bassi vanno corretti o scritti con il motivo, e la correzione ripassa da un revisore nuovo.

`Pre-Landing Review: 10 issues (0 critical, 10 informational)`
`Gate edits: 8 listed, 8 read, 0 findings` (3 nei file del bersaglio: `# noqa` per gli import dopo `sys.path.insert`
in `rtl_cl.py`, `test_cl.py`, `test_guasti_cl.py`, e il `NotImplementedError` di `comando_in_corsa`; sono file
nuovi, nessun gate allentato. Gli altri 5 sono fuori dal bersaglio.)

| # | Voto | Rilievo in una riga |
| --- | --- | --- |
| M1 | MEDIO | `test_guasti_cl.py` non può finire con "tutti presi": un guasto è equivalente (non si può prendere) e un altro non lo vede nessuna prova (provato: 2 NON PRESO) |
| M2 | MEDIO | Il tempo massimo di `fnxh_scrivi_bar4` (R8, regola 9) non lo prova niente: la prova accetta ECL, torna ECL dopo 337 cicli, e il guasto "solo il tempo massimo tolto" passa tutte le prove |
| M3 | MEDIO | `CL.md` dice che ogni riga delle tabelle e ogni regola ha una prova e un guasto preso: non è vero per le regole 7 e 8, per una parte delle 9, 10, 11 e per le righe 0x04, 0x14, 0x18 |
| B1 | BASSO | L'`avvio` dall'OCL rifiutato è provato solo in `P_WCORSIE`: con il rifiuto ristretto a quello stato tutte le prove passano |
| B2 | BASSO | "Se arrivano insieme, prima la scrittura" (`CL.md` §3) non lo prova niente: la finta non alza mai AW e AR insieme |
| B3 | BASSO | `avvio` dall'OCL deciso nello stesso ciclo in cui il PCIS prende l'AW: parte, e la scrittura accettata finisce sul motore in corsa (banco mio: Vcycle fatti 1, errori CL 0, macchina 1) |
| B4 | BASSO | Il tempo massimo di `fnxh_aspetta` non lo prova niente (guasto che lo toglie: non preso) |
| B5 | BASSO | `prova_mappa` guarda solo che l'offset compaia in `CL.md`, non con quale registro: due righe scambiate passano |
| B6 | BASSO | `CL.md` §3 "8 cicli per battuta, 4 KB in circa 2,06 µs" vale per le scritture; le letture fanno 10,1 cicli per battuta, 2,59 µs (misurato) |
| B7 | BASSO | `lint_f2.sh` riscrive il top del repo prima di confrontarlo: se è diverso, la modifica a mano sparisce dall'albero |

## Rilievi, con la prova

### M1 — MEDIO — `[INFORMATIONAL] (confidence: 9/10) lab/rtl-fpga/fase3/banco/test_guasti_cl.py:62, :94`

Il piano §4 dice dei guasti "tutti presi"; `test_guasti_cl.py` torna 1 se uno solo non è preso (r. 198). Due non si
prendono:

1. **`'arbitro: risposta al PCIS anche se non servito'` (r. 62) è un guasto equivalente.** `r_pcis` si usa solo in
   `fnx_cl.sv:187` `if (p_atteso && r_pcis) p_rbuf[...] <= h_rd;`, e `p_atteso` va a 1 solo con `p_grant`
   (`fnx_cl.sv:227-228`). Se `p_atteso` è 1 al ciclo t+1, al ciclo t c'era `p_grant`, quindi anche `p_req`: con il
   guasto (`r_pcis <= p_req`) e senza (`r_pcis <= p_grant`) `r_pcis` vale 1 in tutti i cicli in cui conta. Nessuna
   prova lo può prendere. (Anche `r_ocl`, r. 108, non si legge mai: serve solo a `_non_usato`, r. 368.)
2. **`'host: errori della CL non guardati dopo il Vcycle'` (r. 94)**: nessuna prova diretta si aspetta `FNXH_ECL` da
   `fnxh_aspetta`/`fnxh_vcycle` (l'unica con un errore della CL acceso, `prova_avvio_ocl_durante_pcis`, si ferma prima
   su `FNXH_EAVVIO`, `fnx_host.c:152`), e nelle prove a caso gli errori della CL sono sempre 0.

Prova (comandi nella copia, `FNXR_CARTELLA` come sopra):

```
$ python -I /tmp/gstack-p9-giro1/miei_guasti.py "ORIG:errori della CL non guardati|risposta al PCIS anche" --programmi 2
prove a caso: 2 programmi x 2 Vcycle uguali al modello (...)
NON PRESO arbitro: risposta al PCIS anche se non servito
prove a caso: 2 programmi x 2 Vcycle uguali al modello (...)
NON PRESO host: errori della CL non guardati dopo il Vcycle
```

Conseguenza: la parte "poi gli errori della CL" della regola 11 (`CL.md` r. 116-117) non ha una prova; se quella riga
di `fnx_host.c` (r. 158) si rompe, sulla F2 un Vcycle con un errore della CL torna OK. Perché MEDIO e non ALTO: oggi
il codice è giusto (r. 158 c'è), e il banco controlla gli errori per conto suo (`banco_cl.cpp`, `if (em || ec)`).

Come si sistema: togliere `r_pcis`/`r_ocl` (o sostituire il guasto con uno che si vede, per esempio la risposta presa
anche nei cicli dell'OCL: `if (p_atteso && r_pcis)` → `if (r_pcis || r_ocl)`, che `prova_arbitro` prende con le
letture OCL in mezzo a una lettura PCIS); una prova diretta che accende un errore della CL (una corsia BAR4 parziale)
e poi chiama `fnxh_vcycle` aspettandosi `FNXH_ECL`.

### M2 — MEDIO — `[INFORMATIONAL] (confidence: 9/10) lab/rtl-fpga/fase3/banco/test_cl.py:246-255; test_guasti_cl.py:86-88`

Piano §4: "una corsia BAR4 scartata durante l'attesa del contatore: l'host torna errore **per tempo massimo** (R8)" e
il guasto "attesa del contatore senza tempo massimo". Il codice fa altro, senza dirlo:

- la prova accetta tutti e due: `assert r in (FNXH['ECL'], FNXH['ETEMPO']), r` (r. 253);
- il guasto toglie insieme il controllo degli errori e il tempo massimo ("senza tempo massimo **né errori**", r. 86);
- la finta finisce ogni scrittura BAR4 prima di tornare (aspetta `bvalid`, `piattaforma_cl.cpp:300-314`), quindi il
  ramo "contatore non ancora arrivato" di `fnxh_scrivi_bar4` (`fnx_host.c:100-107`) si raggiunge solo con un errore
  acceso, che lo chiude con `FNXH_ECL` (r. 104) prima del tempo massimo (r. 105).

Prova:

```
$ python -I /tmp/gstack-p9-giro1/sonda_bar4.py        # stessa scrittura della prova R8 (corsie da 4 byte)
fnxh_scrivi_bar4 -> 4 (ECL), 337 cicli = 1348 ns su un tempo massimo di 200000 ns; errori CL 0x1
$ python -I /tmp/gstack-p9-giro1/miei_guasti.py F1     # fnx_host.c:105 sostituita con "(void)t0; (void)ns;"
NON PRESO F1 bar4: solo il tempo massimo tolto
```

Conseguenza: il tempo massimo, che `CL.md` regola 9 dà come provato ("senza tempo massimo l'attesa non finirebbe"),
non lo esercita nessuna prova. Sulla F2 serve quando una scrittura si perde prima della CL (per esempio dopo un
timeout la shell "accetta e butta" i dati, spec r. 239): errori 0, contatore fermo. Se la r. 105 si rompe, l'host
aspetta per sempre e nessuna prova lo vede. Perché MEDIO: oggi la r. 105 c'è ed è giusta a vista.

Come si sistema: un'opzione della finta che perde in silenzio una scrittura BAR4 (come la shell dopo un timeout), la
prova che si aspetta `FNXH_ETEMPO`, e il guasto del piano (solo il tempo massimo tolto). Oppure scrivere in `CL.md` e
nel piano che il tempo massimo non è provato.

### M3 — MEDIO — `[INFORMATIONAL] (confidence: 8/10) docs/rtl-fpga/contratti/CL.md:13-16`

`CL.md` r. 13-16: "ogni riga delle due tabelle e ogni regola qui sotto ha una prova in `test_cl.py` e almeno un guasto
di `test_guasti_cl.py` che la rompe ed è preso". Non è vero per:

- **regola 7** (un DMA per spazio e per core): nessuna prova scrive attraverso due spazi, nessun guasto
  (`grep -n "regola\|spazio" test_cl.py` trova solo la regola 1, r. 384 e 461);
- **regola 8** (aspettare la fine di ogni DMA, niente BAR4 durante un DMA): con la finta che blocca a ogni chiamata
  non si può provare; nessuna prova, nessun guasto;
- **regola 9**: il tempo massimo (M2); **regola 10**: il rifiuto in `P_WDATO`/`P_BRESP` (B1); **regola 11**: gli
  errori della CL dopo il Vcycle (M1);
- **righe 0x04, 0x14, 0x18** della tabella §2: nessun guasto in `GUASTI` le tocca (`grep -n "VERSIONE\|ind_wlo\|ind_whi"
  test_guasti_cl.py` trova solo `ind_wlo` nella riga del reset di 0x10, r. 73).

In più la frase cita i guasti come presi, ma nel file dei risultati i guasti sono ancora "IN CORSA" e due non si
possono prendere (M1). È la sezione "Cosa ha verificato" che CLAUDE.md chiede esatta. Come si sistema: elencare cosa ha
prova e guasto e cosa no (regola 8: "regola dell'host, non provata in Verilator"); una prova per la regola 7 (un DMA
di 2.049 registri: il 2.049° finisce nel registro 0).

### B1 — BASSO — `[INFORMATIONAL] (confidence: 8/10) lab/rtl-fpga/fase3/banco/test_cl.py:392-407`

`CL.md` regola 10: "`avvio` dall'OCL con una scrittura PCIS accettata e non finita non parte". Il codice copre tre
stati (`fnx_cl.sv:248`: `P_WDATO || P_WCORSIE || P_BRESP`), ma la prova fa l'OCL subito dopo una battuta presa, quando
il ponte è in `P_WCORSIE`. Guasto mio `wire p_scrittura_in_corso = ps == P_WCORSIE;` → `NON PRESO F4 avvio OCL
rifiutato solo in P_WCORSIE` (16 prove dirette). Il caso `P_WDATO` (dati della shell in ritardo fra due battute) è
reale con XDMA. Perché BASSO: se succede, le corsie dopo trovano il motore in corsa e il bit 0 della macchina lo dice
(`fnxh_aspetta` torna `FNXH_EMACCHINA`). Come si sistema: nella finta, un'operazione `durante` con `wvalid` basso per
più di 8 cicli prima (ponte in `P_WDATO`) e una dopo l'ultima battuta (ponte in `P_BRESP`).

### B2 — BASSO — `[INFORMATIONAL] (confidence: 8/10) lab/rtl-fpga/fase3/banco/piattaforma_cl.cpp:264, :327`

`CL.md` §3 r. 75: "se arrivano insieme, prima la scrittura". La finta mette sempre `arvalid = 0` quando manda un AW e
`awvalid = 0` quando manda un AR (r. 264, 327), e fa una transazione alla volta. Guasto mio `pcis_arready = ps ==
P_LIBERO && !rst;` (AR preso anche con AW valido: l'AR si perde e la shell andrebbe in timeout) → `NON PRESO F2`. Il
codice di oggi è giusto a vista (`fnx_cl.sv:165-166, 191-200`: AW prima, `arready` basso con `awvalid` alto). BASSO
perché l'host, seguendo la regola 8, non manda mai le due cose insieme. Come si sistema: un'opzione della finta che
alza AR e AW nello stesso ciclo, o scrivere la frase come "non provata".

### B3 — BASSO — `[INFORMATIONAL] (confidence: 8/10) lab/rtl-fpga/fase3/rtl/fnx_cl.sv:248, 296-299, 319, 327`

Controesempio a `CL.md` regola 10. Il rifiuto si decide in `O_LIBERO` con lo stato del ponte di quel ciclo; in
`P_LIBERO` `pcis_awready` è alto (r. 165), quindi un AW che arriva in quel ciclo viene preso **nello stesso fronte**
in cui l'OCL decide di mandare `avvio`. Al ciclo dopo `avvio` va alla macchina (r. 351) mentre la scrittura è già
accettata (`ps = P_WDATO`). Banco mio (`/tmp/gstack-p9-giro1/gara/tb_gara.cpp`, NX = NY = 1, VCPL 50; AW e W dell'OCL
per 0x44 al ciclo 0, AW del PCIS al ciclo RITARDO, una battuta piena sui registri 1700-1707):

```
== ritardo 0   ciclo 0: AW del PCIS preso   -> Vcycle fatti 0, errori CL 4 (rifiutato), errori macchina 0
== ritardo 1   ciclo 1: AW del PCIS preso   -> Vcycle fatti 1, errori CL 0, errori macchina 1
== ritardo 2   ciclo 2: AW del PCIS preso   -> Vcycle fatti 1, errori CL 0, errori macchina 1
```

Con ritardo 1 la scrittura è accettata (fine del ciclo 1) prima che `avvio` arrivi alla macchina (ciclo 2): `avvio`
parte, la scrittura va persa sul motore in corsa. Ritardo 2 è il caso "non ancora accettata", già nei rischi del piano.
BASSO: la finestra è un ciclo, e si vede (bit 0 della macchina → `FNXH_EMACCHINA`). Come si sistema: contare come in
corso anche `ps == P_LIBERO && pcis_awvalid` (in r. 248), o scrivere in `CL.md` che il ciclo stesso dell'AW non è
coperto.

### B4 — BASSO — `[INFORMATIONAL] (confidence: 7/10) lab/rtl-fpga/fase3/host/fnx_host.c:154`

Piano §3.3: `fnxh_vcycle` aspetta "con un tempo massimo". Guasto mio (r. 154 sostituita con `(void)t0; (void)ns;`) →
`NON PRESO F3 aspetta: tempo massimo tolto`: nessuna prova fa un Vcycle che non finisce. Il piano non chiedeva questa
prova, per questo BASSO. Come si sistema: una prova con VCPL grande e `ns` piccolo che si aspetta `FNXH_ETEMPO`.

### B5 — BASSO — `[INFORMATIONAL] (confidence: 9/10) lab/rtl-fpga/fase3/banco/test_cl.py:170-175`

Piano §3.1 (T7): una prova confronta gli offset "fra loro e con la tabella di `CL.md`". La parte `CL.md` cerca solo
`| 0x20` ecc. da qualche parte nel testo. Prova: in una copia di `CL.md` ho scambiato le descrizioni di 0x20 e 0x24
(parte bassa/alta) e scritto "parole scritte dal PCIS" nella riga 0x08 → `prova_mappa: passata`. Come si sistema:
confrontare anche la descrizione (per esempio una tabella nome → offset letta da `CL.md`).

### B6 — BASSO — `[INFORMATIONAL] (confidence: 9/10) docs/rtl-fpga/contratti/CL.md:82-84`

`CL.md` §3: "Velocità: una parola per ciclo, 8 cicli per battuta; un burst da 4 KB circa 2,06 µs". Vale per le
scritture. Le letture fanno 8 corsie + il passaggio a `P_RVALID` + la battuta data (`fnx_cl.sv:221-241`). Misura
(`misura_4k.py`, una chiamata sola, `br_cicli_f`):

```
w 4096 B: 527 cicli (8.23 cicli per battuta, 2.11 us)    r 4096 B: 648 cicli (10.12 cicli per battuta, 2.59 us)
w 8192 B: 1049 cicli (4.20 us)                           r 8192 B: 1301 cicli (5.20 us)
```

Il margine sugli 8 µs resta (1.314 cicli il massimo), ma il costo degli XSEND per Vcycle di `CL.md` §6 (2,0 ms)
usa 4,1 µs di CL per chiamata c2h: con 5,2 µs sono 64 × (0,97 + 26,1 + 5,2) = 2,07 ms. Come si sistema: scrivere i
due numeri (scrittura 8, lettura 10 cicli per battuta).

### B7 — BASSO — `[INFORMATIONAL] (confidence: 9/10) lab/rtl-fpga/fase3/f2/lint_f2.sh:95-97`

`lint_f2.sh` copia il top in `$T`, poi lancia `fai_top.py`, che **riscrive** `f2/fnx_cl_f2.sv`, poi confronta. Su una
copia con una riga aggiunta a mano in fondo al top:

```
cmp: EOF on .../fnx_cl_f2.sv after byte 11260, line 302
ERRORE: fnx_cl_f2.sv del repo diverso da quello di fai_top.py
rc=1
$ grep -c "modifica a mano" .../fnx_cl_f2.sv  ->  0
```

La modifica non c'è più nell'albero; resta solo in una cartella `mktemp` che lo script non stampa e non cancella.
BASSO perché il top non si cambia a mano (`CL.md` §5) e git la ridà se era committata. Come si sistema: far scrivere
`fai_top.py` in `$T` e confrontare lì.

## Note (consigli, non rilievi)

- `[ADVISORY]` `fnx_cl.sv:106-110, 368`: `r_ocl` non si legge mai e `r_pcis` è ridondante con `p_atteso` (radice di
  M1). Togliendoli: circa 3 righe in meno.
- `[ADVISORY]` `piattaforma_vera.c`: se `apri_uno` fallisce per la FPGA k, `pf_apri_n` torna 1 con `NF = n` e le
  maniglie delle FPGA prima aperte (le chiude `pf_chiudi`). Nessun errore, solo da sapere.

## Confermati (veri, con la prova)

- **CL contro spec AWS**: tutte le uscite della CL nel template sono pilotate (`CL_TEMPLATE.sv` r. 99-150 contro
  `fai_top.py` r. 53-78: le stesse 21 uscite PCIS/OCL, più `ruser` a 0); larghezze uguali a `cl_ports.vh` r. 174-250;
  solo burst INCR e `AxSIZE` 6 accettati (spec r. 175-177, ERRATA r. 16); risposte sempre OKAY (spec r. 318); ogni
  indirizzo risponde (`How_To_Detect_Shell_Timeout.md` r. 12: "fully decoded"); reset `rst_main_n` sincrono passato
  per 2 flop (spec r. 210). Lint: 0 avvisi nei nostri file, rc 0.
- **Prove e configurazioni**: 16 prove dirette e 7 programmi a caso su tutte le 7 configurazioni passano; il tempo
  più lungo dall'invio è 1.314 cicli (limite 2.000), come scritto in `CL.md` §3.
- **Guasti presi** (lanciati da me): corsia a 0 scritta, ponte lento (2.070 cicli > 2.000), bvalid prima della fine,
  rlast una battuta prima, contatore non azzerato dal reset, arbitro (PCIS servito con l'OCL), OCL risposta prima del
  dato, registri 8-15 come 0-7, avvio indiretto non bloccato, `fnxh_aspetta` che guarda solo lo stato, attesa del
  contatore senza tempo massimo né errori, secondo pezzo degli XSEND, memoria non azzerata, e i 2 del top (lint).
- **Host**: `fnxh_scrivi_blocco`/`fnxh_leggi_blocco` spezzano a 1.024 parole (8 KB); `fnxh_aspetta` legge lo stato
  prima di "Vcycle fatti", giusto perché i due cambiano nello stesso ciclo (`fnx_macchina.sv` r. 74-80);
  `fnxh_xsend` legge a pezzi da 1.024 con l'indirizzo giusto (guasto preso: "casella non scritta (1024)").
- **Finta**: 8 µs contati dall'invio (`chiamata()`, r. 370-381: le prime 32 all'inizio, la 33ª quando se ne chiude
  una); ritardi con il tetto del piano (al più 16 cicli prima di ogni transazione, `bready`/`rready` bassi al più 1
  ciclo ogni 8 battute; `wvalid` senza ritardi); controlli di ID, `rlast`, battute, risposte non chieste.

## Correzioni del giro 3 del piano: il codice le segue? Sì

| Correzione (commit `684f1420`) | Nel codice | Prova |
| --- | --- | --- |
| H1/M1: 8 µs dall'invio anche in §3.4 | `piattaforma_cl.cpp:370-381` | 16 KB segnalata (`prova_tempi`), ponte lento preso |
| H2: XSEND con 4.096 e 1.025 voci + guasto del secondo pezzo | `test_cl.py:479-503`, `test_guasti_cl.py:89` | prova passata, guasto preso |
| H3/B2: tetto ai ritardi, burst da 4 KB | `piattaforma_cl.cpp:236-246, 259, 299, 338` | 8 KB al più 1.314 cicli |
| B3: letture BAR4 da 32 bit | `pf_bar4_leggi32`, `prova_bar4` | passata (parte bassa e alta) |
| H4/B1: costo degli XSEND con c2h e CL | `CL.md` §6 (2,0 ms) | giusto a meno di B6 (2,07 ms) |
| Ordine sull'OCL fra i NON verificati | `CL.md` r. 21 | c'è |
| T5-T9 del giro 2 (avvio per strada, `fnxh_vcycle`, più FPGA, script AWS con sha256, contatore 0x0C) | tutti presenti | prove dirette passate; restano M1, M2, B1 |

## Plan Completion Audit (sezione della skill)

Piano: `docs/rtl-fpga/fase3/P9-shell-F2-piano.md`.

- [DONE] `fnx_cl.sv` (ponte OCL, PCIS, arbitro, errori, contatore) — §3.1.
- [DONE] top F2 da `CL_TEMPLATE.sv` + `prendi_aws_cl.sh` con sha256 + lint — §3.2.
- [CHANGED] più FPGA: `pf_scegli(f)` invece del numero della FPGA in ogni funzione (stesso scopo) — §3.3.
- [DONE] `fnx_host.c/.h` (scrivi/leggi, blocchi da 8 KB, BAR4 con contatore e tempo massimo, carica, vcycle, xsend,
  errori) — §3.3.
- [DONE] finta con due maestri, tempi con tetto, controlli, 8 µs dall'invio — §3.4.
- [CHANGED] `rtl_cl.py` nuovo invece di un parametro in `rtl.py`; chip veri da `prova_v2.py --cl` invece di
  `test_cl.py` (scritti come scarti nel file dei risultati).
- [PARTIAL] prova "corsia BAR4 scartata: errore per tempo massimo" — torna ECL, il tempo massimo non è provato (M2).
- [PARTIAL] `test_guasti_cl.py` "tutti presi" — 2 non si possono prendere (M1); guasto del contatore allargato (M2).
- [DONE] `CL.md` v1 — §5 (con M3, B5, B6).
- [UNVERIFIABLE qui] PicoRV32 e Rocket con la CL: "IN CORSA" nel file dei risultati, non lanciati da me.

`COMPLETION: 7/10 DONE (2 CHANGED compresi), 2 PARTIAL, 0 NOT DONE, 1 UNVERIFIABLE`

```
Scope Check: REQUIREMENTS MISSING
Intent: CL per la shell F2 con host, finta e prove in Verilator (P9, parte gratis)
Plan: docs/rtl-fpga/fase3/P9-shell-F2-piano.md
Delivered: CL, top F2, host, finta, banco, prove dirette e a caso, guasti, CL.md v1
Plan items: 7 DONE, 2 PARTIAL, 0 NOT DONE
Diff read: full (19 file)
Undeclared behavior changes: la prova R8 accetta ECL al posto del tempo massimo, e il guasto R8 è allargato a "né
errori" (né il piano né il file dei risultati lo dicono)
```

## Specialisti (fatti da me uno per uno; niente strumento Agent)

`Dispatching 10 specialists: security, data-migration, api-contract, design, performance, state-machines, testing,
maintainability, simplification, cross-cutting.` (`DIFF_LINES: 9206` sul merge-base; sul bersaglio 3.381 righe)

- security: NO FINDINGS (nessuna autenticazione; `prendi_aws_cl.sh` fissa il commit e controlla gli sha256;
  `subprocess` sempre con liste, mai `shell=True`; `popen` di `pf_metriche` copiato dalla 3a, guidato da una variabile
  d'ambiente dell'operatore).
- data-migration: NO FINDINGS (niente migrazioni). api-contract: B6 (testo del contratto). design: saltato
  (`SCOPE_FRONTEND=false`). performance: NO FINDINGS oltre a B6. state-machines: NO FINDINGS (`SCOPE_STATE_MACHINE=
  false`; le macchine a stati della CL sono hardware, non code di proposte/approvazioni).
- testing: M1, M2, M3, B1, B2, B4, B5. maintainability (consigli): `r_ocl`/`r_pcis`. simplification (consigli): lo
  stesso, circa 3 righe. cross-cutting: B3 (gara fra OCL e PCIS al confine dei due ponti), B7.

`SPECIALIST REVIEW: 10 findings (0 critical, 10 informational) from 10 specialists` — `PR Quality Score: 5.0/10`

## Edge-case audit (fatto da me; con `--all-specialists` sarebbe un subagente)

Guardati: x = 0 voci in `fnxh_xsend`; n = 0 in `fnxh_scrivi_bar4`, `*_blocco`, `carica_core` (np = 0, w = 0);
contatore 0x0C e "Vcycle fatti" che girano a 32 bit (sottrazioni in `uint32_t`, giuste); `awlen` 255 (`p_battuta` e
`p_len` a 8 bit, giusti); indirizzi di partenza non allineati a 64 byte (corsie con `wstrb` 0 saltate senza errore;
provato in `prova_lunghezze` da 1.090); reset a metà di una lettura PCIS (non provato, nessun danno visto nel codice).
Rilievi nuovi: B3. `Recommendation: correggere M1 e M2 prima perché senza di loro la suite dei guasti non può dare
"tutti presi" e il tempo massimo dell'host non ha prova.`

## Exploratory QA and Verification Results

| Field | Value |
| --- | --- |
| Date / revision | 22/12/2026, HEAD `19028906` (bersaglio uguale a `9134ab45`), copia in `/tmp/gstack-p9-giro1/repo` |
| Caller / depth | review, solo lettura, smoke da 5 minuti (`gstack-qa-deadline`) più le prove del piano |
| Surfaces | funzionale: lint, `test_cl.py`, `test_guasti_cl.py`, sonde Python sulla libreria del banco |
| Runtime | Verilator 5.054, Python del venv, gcc/g++ di sistema |
| Fixture | librerie in `/tmp/gstack-p9-giro1/costruito`, nessun file del repo cambiato |

| Contratto | Prova | Atteso → visto | Esito |
| --- | --- | --- | --- |
| top F2 passa il lint | 001 `bash ../f2/lint_f2.sh` | rc 0, 0 avvisi nostri → così | pass |
| 8 KB dentro, 16 KB fuori dagli 8 µs | 002 `test_cl.py --solo prova_tempi` | passata → passata | pass |
| R8 BAR4 | 003 `test_cl.py --solo prova_corsie` | passata → passata | pass |
| R8: errore per tempo massimo | 004 `sonda_bar4.py` | ETEMPO (piano) → ECL dopo 337 cicli | fail (M2) |
| velocità della CL (`CL.md` §3) | 005 `misura_4k.py` | 8 cicli/battuta → scrittura 8,2, lettura 10,1 | fail (B6) |
| prove dirette e a caso | `test_cl.py --caso 7 --seme 3` | tutte uguali al modello → così | pass |
| guasti tutti presi | 17 guasti lanciati | tutti presi → 2 non presi | fail (M1) |

Checkpoint: [002](/tmp/gstack-p9-giro1/qa/exploration-002.json), [003](/tmp/gstack-p9-giro1/qa/exploration-003.json),
[004](/tmp/gstack-p9-giro1/qa/exploration-004.json), [005](/tmp/gstack-p9-giro1/qa/exploration-005.json).
Limiti: 22 guasti e PicoRV32/Rocket non lanciati; la shell vera non si vede. Processi: tutti i miei sono finiti;
restano solo file in `/tmp/gstack-p9-giro1/` (e una cartella `mktemp` di `lint_f2.sh` in `/tmp`, vedi B7).

## Per il prossimo giro

Giro 1 del codice: gstack `review` 0/0/3/7. Il revisore esterno (altra istanza di Claude) è un lavoro a parte del
chiamante. Le correzioni dei medi e dei bassi tornano a un revisore nuovo.
