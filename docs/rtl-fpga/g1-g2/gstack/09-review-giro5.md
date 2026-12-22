# G1-G2, revisione gstack `review` (full review, `--all-specialists`), giro 5 (22/12/2026)

**Bersaglio:** `git diff 2f214d97 3e411760 -- lab/rtl-fpga/g1-g2` (correzioni del giro 4: `genera.py`, `chip/pos.v`,
`banco/tb_pos.sv`, `prova_vecchio.sh`, `prova_segno.sh`, `rifai_g12.sh`, `RISULTATI.md`,
`risultati/risultato-rifai.txt`; 8 file, +191 -76). Letti anche i rapporti del giro 4 (`07-review-giro4.md`,
`08-revisore-esterno-giro4.md`), le loro prove (`/home/claude/agw/rev-g12-gstack4`, `rev-g12-est4`) e la corsa
`/home/claude/agw/g12r6`. Il checkout (HEAD 4a69636c) ha `g1-g2`, `fase1` e `fase2` uguali a 3e411760 (`git diff
--stat 3e411760 HEAD` vuoto per le tre cartelle). Nessun file del repository cambiato tranne questo rapporto.
Prove mie in `/home/claude/agw/rev-g12-gstack5/`: codice preso da `git archive 3e411760` (`lab/`, `docs/`), il codice
di prima in `vecchio2f/` (`git archive 2f214d97`), chip e banchi miei in `c/`, corse in `p/`, mutanti in `mut/`,
script `confronta.sh` (genera il guscio, costruisce chip e guscio con lo stesso banco in Verilator 5.054, confronta le
righe `T ...`) e `prova.sh` (lo script del revisore esterno del giro 4, puntato sul mio codice). Cartelle `obj-*`
cancellate alla fine.

**Domande:** (1) ogni rilievo del giro 4 è corretto davvero? (2) le correzioni hanno rotto qualcosa? (3) i numeri di
`RISULTATI.md` tornano con `risultati/risultato-rifai.txt` e `g12r6`? (4) errori nuovi?

## Esito: PULITO (0 CRITICO, 0 ALTO)

| Voto | Quanti |
| --- | --- |
| CRITICO | 0 |
| ALTO | 0 |
| MEDIO | 0 |
| BASSO | 2 (B1, B2) |

In breve: tutti i rilievi del giro 4 sono corretti, rifatti con i loro chip e banchi (anche il banco per posizione
`pos` dell'esterno). Nessun chip o banco legale che il guscio sbaglia in silenzio. Una cosa sola che prima andava e ora
si ferma (B1): `force` e poi `release`, fra due fronti, su un'uscita costante che nel chip è un filo. Il guscio si ferma
con un messaggio, e il limite scritto in `RISULTATI.md` r. 39-42 lo copre già in generale. I numeri tornano tutti; il
testo su PicoRV32 è rimasto in parte quello del convertitore di prima (B2). Ho rifatto io `prova_vecchio.sh`,
`prova_segno.sh` e `prova_pico.sh`: stesso testo di `g12r6`.

## Rilievi del giro 4: corretti?

| Rilievo | Correzione | Verificato da me |
| --- | --- | --- |
| esterno A1 (ALTO): banco per posizione, valori sbagliati in silenzio | porte nell'ordine del sorgente (`genera.py` r. 181-184) | **Sì.** `pos.v`/`tb_pos.sv` dell'esterno (ANSI, `pos dut(clk, q, d, p, e)`): `TRACCE UGUALI (6 righe)` (`p/e-pos`). Miei, uguali: `c/na.v` (porte alla vecchia maniera, intestazione `(q, d, clk, p)` e dichiarazioni in un altro ordine) e `c/cw.v` (8 porte alternate, 5 costanti) per posizione; `mix.sv` dell'esterno rifatto per posizione (`c/tb_mixp.sv`): uguale. Nell'albero di Verilator (`c/nb.v`, con `reg` e `wire` dichiarati prima delle porte) le `VAR` delle porte sono le prime di `stmtsp`, nell'ordine dell'intestazione: `q, d, clk, p` |
| gstack M1 / esterno M1 (MEDIO): uscita costante scritta o forzata da fuori | `output reg ... = V` e `if (k !== V) $fatal` a ogni fronte (r. 171, 179-180, 235-237) | **Sì.** `kf.v` con `tb_kf.sv` (force tenuto) e `tb_kw.sv` (`dut.k = 8'h01`) del giro 4: il chip va avanti con `k=01`, il guscio si ferma a 15 con "l'uscita costante k e' stata scritta da fuori" (`p/g-kf`, `p/g-kw`). `kf.v`/`tb_kf.sv` dell'esterno (`force` a 12 e `release` a 14): si ferma a 15 (`p/e-kf`). `tb_kf0.sv` dell'esterno (costante letta al tempo 0): uguale (`p/e-kf0`) |
| esterno B1 (BASSO): `force`/`release` su un'uscita a registro che nel chip è un filo | scritto fra i limiti (r. 39-42) | **Sì**, come scritto: `p/e-frel`, chip `dopo release q=01` e avanti, guscio `q=40` e fermata |
| esterno B2 (BASSO): `--nessun-segno` toglie anche gli intervalli | scritto (`genera.py` r. 20-24, `RISULTATI.md` r. 93-94, commento nel modulo generato) | **Sì** |
| gstack B1 (BASSO): tempo | rifatto con tutte le corse (r. 277-283) | **Sì**: 1 h 45 + 1 h + 1 h 30 + 30 min + 1 h 15 + 45 min + 1 h 05 = 7 h 50, "circa 8 h"; 8/11 = 73% |
| gstack B2 (BASSO): struct | testo corretto (r. 35-36) | **Sì** |
| esterno, aperto: `define` e convertitore di oggi | `define` scritto (r. 42-43); PicoRV32 rifatto | **Sì** per tutti e due; i numeri sotto |

## Le correzioni hanno rotto qualcosa?

- **Ordine delle porte.** Nessun caso sbagliato trovato: ANSI, vecchia maniera con dichiarazioni in un altro ordine,
  due porte in una dichiarazione (`output [7:0] q, q2` di `mix.sv`), `output integer`, enum, porte a X (`--senza`),
  PicoRV32 (banchi di G0 per nome, stesse impronte). `genera()` r. 299 ferma ogni differenza fra le porte del sorgente
  e del FNX-IR, quindi `ordine.index` non può mancare un nome.
- **Uscite costanti `reg` controllate a ogni fronte.** Nessuna fermata per sbaglio con banchi che non toccano il chip:
  `c/cw.v` (costanti da un filo `assign kf = 8'h5a`, da registri che non cambiano, 130 bit, 1 bit, `[0:7]` letto come
  `dut.ki[0]`, `signed` letto su un filo più largo), 20 cicli, per posizione e per nome: uguali al chip. `c/kn.v` (un
  registro che parte da 00 e diventa 77 al primo fronte) resta un registro (`costanti: []`), traccia uguale.
  PicoRV32 con 3 costanti (`trace_data` compresa): tutte le corse come `g12r6`. Lint di Verilator con le opzioni
  normali: gli stessi avvisi del guscio di prima (`p/lint-new`, `p/lint-old`). Una fermata dove il chip va: B1.
- **Le prove prendono un passo indietro?** Mutanti di `genera.py` (`mut/`), `prova_vecchio.sh` 3.000 cicli:
  m1 (ordine tolto) -> uscita 1 (`pos-gus: traccia diversa`); m2 (controllo delle costanti tolto) -> uscita 1
  (`scrivik-gus: uscita 0`); m3 (costanti di nuovo `wire` con `assign`, controllo tenuto) -> `prova_vecchio.sh`
  **uscita 0** (il `force` di `tb_pos.sv` resta acceso fra 12 e 32, attraverso i fronti, quindi il controllo lo vede
  anche su un filo), ma `prova_segno.sh` -> uscita 1 (`attese 2 righe): 1`). Quindi `rifai_g12.sh` prende m3, solo
  con il controllo sul testo del guscio (vedi "Consigli").
- **Gate:** `gstack-gate-diff 2f214d97`: `listed=21 eligible=19 inspected=19 unread=0`, nessuna riga in `g1-g2` (tutte
  in `core-v4`, `fase3`, `fase3a`, `n5-clock`). In `prova_vecchio.sh` e `prova_segno.sh` nessun controllo allentato:
  il conto `costante` passa da 1 a 2 righe attese (dichiarazione + controllo), più stretto. `Gate edits: none in g1-g2`.

## I numeri tornano?

- `risultati/risultato-rifai.txt` = `g12r6/riassunto.txt` (`diff` vuoto); ricostruito anche dai file di ogni passo
  (`g12r6/*/prova_*.txt` e `g12r6/pico-2/prova_pico.txt`): uguale. I tempi 405 + 418 + 71 + 112 + 50 + 48 + 136 =
  1.240 s tornano con `g12r6` (`nomi.log` alle 14:54:33 dopo 405 s, quindi partenza 14:47:48; `risultato.txt` alle
  15:08:28 = 14:47:48 + 1.240 s); `pico-2` 904 s, fine 15:37:45. `rifai_g12.sh` r. 5 ha gli stessi numeri.
- `g12r6` è stata fatta con il codice del commit: il guscio di `pos` generato da me da 3e411760 è uguale a
  `g12r6/vecchio/gen-pos/guscio_pos.sv` (tolti i percorsi).
- Tabella di `prova_nomi` (r. 139-147): tutti i numeri uguali al file (169 nomi, 142 registri, 46 e 161 copie, 91
  scambi, 38.400 letture, 105 e 117 scritture); i numeri "di prima" (175, 148, 67 e 147, 89, 39.600, 84 e 105) uguali a
  `g12r5/nomi/prova_nomi.txt`.
- `prova_vecchio` (r. 175-187) e `prova_segno` (r. 166-170): uguali al file. Rifatti da me: `prova_vecchio.sh` (3.000
  cicli, uscita 0, 102 s) e `prova_segno.sh` (5.000 cicli, uscita 0): stesso testo di `g12r6`.
- PicoRV32 (r. 196-215): rifatto da me `prova_pico.sh` sul codice di 3e411760 (`p/pico`, uscita 0): `prova_pico.txt`
  uguale a `g12r6/pico-2/prova_pico.txt` (tolti i percorsi): `.fnxm` 924658ef..., 10 registri e 3 costanti, 91 scambi,
  `tutto 05a0b1b32028b015`, `altre 232cf090af3908ad`, 621.533 Vcycle, rotto `tutto 5ecfc5aeca77d195`, ritardo fermato,
  UVM_ERROR 0 con impronta 68aff4b0567ced7e. I testi intorno: B2.

## Rilievi nuovi (con la prova)

### B1 (BASSO). `force` e `release` fra due fronti su un'uscita costante che nel chip è un filo: prima andava, ora il guscio si ferma

- **Dove:** `genera.py` r. 171 (`'const': 'reg'`) e r. 235-237 (controllo delle costanti a ogni fronte).
- **Prova:** `c/cw.v` ha `output [7:0] kf; assign kf = 8'h5a;` (costante nel FNX-IR, filo nel chip, letta dal chip in
  `q <= q + d + kf`). Banco `c/tb_cwn.sv` con `+define+FR`: `#12 force dut.kf = 8'h01; #2 release dut.kf;` (tutti e due
  fra il fronte a 5 e quello a 15).
  - codice di 3e411760 (`p/cw-frn`): chip 21 righe, uscita 0; guscio `[15] %Fatal: ... l'uscita costante kf e' stata
    scritta da fuori`, uscita 1;
  - codice di 2f214d97 (`p/cw-fr-2f`, stesso chip e banco): `righe rtl 21 gus 21; UGUALI`, uscita 0 di tutti e due.
  Nel chip `kf` è un filo: dopo `release` torna subito a `5a`. Nel guscio ora è un `reg`: tiene `01` fino al fronte e lì
  si ferma.
- **Perché BASSO:** il guscio si ferma con un messaggio, nessun valore sbagliato oltre il fronte; serve `force` +
  `release` fra due fronti su una porta. `RISULTATI.md` r. 39-42 ("`force` e poi `release` su un'uscita che nel chip è
  un filo ... il guscio, dove l'uscita è un registro, tiene il valore forzato fino al fronte dopo e poi si ferma") lo
  copre già alla lettera, perché ora anche le costanti sono registri nel guscio. Quello che manca è dire che per le
  costanti questo caso prima andava: la riga 4 di "Revisioni" presenta la correzione solo come un guadagno.
- **Correzione:** una frase in r. 39-42 ("anche un'uscita costante che nel chip è un filo, `assign k = 8'h5a`: con il
  guscio del giro 3 andava, ora si ferma"), oppure leggere dall'albero di Verilator se la porta del chip è un filo e
  lasciare quelle costanti `wire` con `assign`.

### B2 (BASSO). PicoRV32: il testo sulle costanti è rimasto quello del convertitore di prima

- **Dove:** `RISULTATI.md` r. 117-119: "costanti `pcpi_insn` ed `eoi` (`picorv32.fnx` r. 2313 e 2316, `out ... %174`
  con `%174` costante 0)"; r. 198, intestazione della tabella: "`altre` (7 uscite nuove: 5 registri, 2 costanti)".
- **Prova:** nel FNX-IR del convertitore di oggi (`g12r6/pico-2/gen/picorv32.fnx`, uguale a quello generato da me:
  stesso sha256 924658ef del `.fnxm`) le costanti sono 3: r. 2297 `out pcpi_insn %168`, r. 2300 `out eoi %168`, r. 2302
  `out trace_data %2137` con r. 2141 `%2137 = const 36 #0`; il resoconto dice `uscite a registro 10; costanti:
  ['pcpi_insn', 'eoi', 'trace_data']`. `banco/tb_pico_porte.sv` r. 57-62 mette in `altre` `pcpi_valid`, `trace_valid`,
  `pcpi_rs1`, `pcpi_rs2`, `trace_data`, `pcpi_insn`, `eoi`: con il convertitore di oggi sono 4 registri e 3 costanti,
  non 5 e 2. Le r. 62-64 e 211-215 dello stesso file lo dicono giusto, quindi il file si contraddice. In più
  `trace_data` nel sorgente riceve `'bx` (`picorv32.v` r. 1455) ed è cambiata solo con `ENABLE_TRACE`: vale anche per
  lei la nota di r. 120-123 (il guscio dà 0 dove un simulatore a 4 stati darebbe X), che oggi nomina solo `pcpi_insn`.
  Anche il commento in testa a `banco/tb_pico_porte.sv` (r. 2-4, fuori dal diff) dice ancora "5 a registro ... 2
  costanti".
- **Perché BASSO:** nessun numero cambia (le impronte sono giuste e uguali fra chip e guscio); è sbagliata la
  descrizione delle uscite dietro quelle impronte.
- **Correzione:** r. 117-123 e r. 198 con le 3 costanti, le righe nuove del FNX-IR e `trace_data` nella nota sulla X;
  commento di `tb_pico_porte.sv`.

## Consigli (non sono rilievi)

- `RISULTATI.md` r. 62 e 145 chiamano il convertitore di oggi "commit 47210950 di N5", e r. 267 dice che è cambiato
  dopo 2f214d97 con "bd6b160a e 47210950". C'è anche 5b6af70b (14:42:55, prima della corsa `g12r6` delle 14:47; `git
  diff --stat 47210950 5b6af70b -- lab/rtl-fpga/fase1`: `converti.py` 41 righe). Il FNX-IR di PicoRV32 con il
  convertitore di 3e411760 (che contiene 5b6af70b) ha lo stesso sha256 di `g12r6`, quindi i numeri valgono; è solo il
  nome del commit.
- `RISULTATI.md` r. 266: "cambiano solo le righe di PicoRV32": cambiano anche le righe nuove di `prova_vecchio` (`pos`,
  `scrivik`) e quella della costante di `prova_segno` (`diff` fra `g12r5/risultato.txt` e il file), come ci si aspetta
  dalle correzioni.
- `RISULTATI.md` r. 126-127 dice che l'ordine va "anche alla vecchia maniera con le dichiarazioni in un altro ordine".
  È vero (`c/na.v`, `c/nb.v`), ma `chip/pos.v` dichiara le porte nello stesso ordine dell'intestazione, quindi
  `rifai_g12.sh` non lo prova. Basta spostare una dichiarazione in `chip/pos.v`.
- m3 (costanti di nuovo `wire`) lo prende solo il controllo sul testo di `prova_segno.sh`, non una corsa. Un `force` e
  `release` fra due fronti in `tb_pos.sv` (come il `tb_kf.sv` dell'esterno del giro 4) lo prenderebbe anche nella corsa.
- `genera.py` r. 14-15 ("la costante, sempre") e r. 64-66 (struct "il guscio scrive [w-1:0]": il convertitore si ferma
  prima, B2 del giro 4) sono rimasti come prima.
- Con `--fnx --nessun-segno` un banco per posizione dà ancora valori sbagliati in silenzio (`pos-intervalli` della
  prova). È scritto nel modulo generato ("collegare solo per nome"), in `genera.py` r. 22-24 e in `RISULTATI.md` r.
  93-94, ed è un modo scelto da chi lancia il generatore; per questo non lo conto come rilievo.

## Come ho seguito la skill

`gstack` (router) -> `review`. Letti `review/SKILL.md`, `sections/preamble.md`, `sections/full-workflow.md`, le parti
di `review-army.md` ed `edge-case-audit.md` sul caso senza agenti, e l'elenco attivo stampato da `gstack-review-precision
select`.

- **Passo 0-1:** base 2f214d97, bersaglio fino a 3e411760 (solo `g1-g2`). `gstack-skill-start --skill review`
  (telemetria: domanda non fatta, nessun utente in questa sessione; resta `off`). `gstack-review-log --start review` e
  `--start edge-case-audit`. `gstack-review-precision select --all-specialists`: `REVIEW_MODE: multi-agent`,
  `Dispatching 10 specialists: security, data-migration, api-contract, design, performance, state-machines, testing,
  maintainability, simplification, cross-cutting.` (conta tutto il diff del repository; il bersaglio è `g1-g2`). Questo
  agente non ha uno strumento per lanciare altri agenti: gli specialisti li ho applicati io sui file di `g1-g2`.
  data-migration, design, state-machines: non applicabili (nessuno schema, interfaccia grafica o macchina a stati).
  api-contract: l'ordine delle porte e il contratto "si ferma se un'uscita è scritta da fuori" (B1). testing: i 3
  mutanti. security: nessun `shell=True`; i testi nuovi di `$fatal` usano solo nomi di porta già controllati da
  `NOME_OK` (r. 142) e valori esadecimali. performance: il riordino è `list.index` per porta (quadratico nel numero di
  porte, niente per i chip provati); un confronto in più per costante a ogni fronte, scritto come STIMATO in r. 217-220.
  maintainability: B2 e i consigli. simplification: niente. cross-cutting ed edge-case (inline, lente
  "defensive-security and chaos engineer"): la ricerca di fermate sbagliate e di valori sbagliati in silenzio sopra (B1).
- **Passo 1.5 (piano = rilievi del giro 4):** 7 voci, 7 DONE.
- **Passo 3.5:** gate scan sopra; parole vietate: `none` (nessun elenco); slop scan non disponibile.
- **Passo 4.7 (QA funzionale):** corse in `p/` (giro 4 rifatto, chip miei, `prova_vecchio.sh`, `prova_segno.sh`,
  `prova_pico.sh`), mutanti in `mut/`.
- **Passo 4.8:** audit dei casi limite inline (la skill chiede un agente: non disponibile qui). `CODEX_MODE:
  not_installed`: "Codex not installed; outside coverage unavailable"; il revisore esterno lo lancia il chiamante a parte.
- **Calibrazione:** nessun CRITICO, quindi `gstack-review-precision gate` non serve. B1 e B2 sono INFORMATIONAL nella
  scala di gstack, BASSO in quella del progetto.
- **Passo 5.8:** `gstack-review-log` chiuso con `issues_found`, `completed: true`.
- **Passo 5 (correzioni):** nessuna: revisione di sola lettura, come chiesto.
