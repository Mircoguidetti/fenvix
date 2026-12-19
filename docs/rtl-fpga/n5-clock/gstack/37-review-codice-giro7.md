# N5: review del codice e dei risultati, giro 7 (skill gstack `review`, full review, `--all-specialists`)

Data: 19/12/2026. Revisore: istanza di Claude separata. Solo rapporto: nel repo ho scritto solo questo file;
niente pull, commit o push. Tutto il mio lavoro sta in `/tmp/g11r7` (TMPDIR lì).

## Skill usata e file letti

- Skill: gstack `review` (commit c2a5f2a, in `/tmp/gstack/review/`, non installata in `~/.claude`), fatta a mano.
  Letti: `SKILL.md`, `sections/preamble.md`, `sections/plan-completion.md`, `sections/full-workflow.md`,
  `sections/review-army.md`, `sections/edge-case-audit.md`, `sections/shared-code-reuse.md`, `checklist.md`,
  `references/blocker-gate.md`, `references/secondary-flows.md`, `references/specialist-dispatch.md`, tutti gli
  specialisti di `specialists/` (api-contract, cross-cutting, data-migration, maintainability, performance,
  reliability, security, simplification, state-machines, targeted, testing, testing-reliability), più
  `greptile-triage.md` e `gate-integrity.md`.
- Passi fatti a mano perché i programmi `~/.claude/skills/gstack/bin/*` non ci sono: `gstack-skill-start` (preambolo
  in modo ridotto), `gstack-review-log` (il registro è questo file), `gstack-gate-diff` (scansione dei gate: letta a
  mano nel diff di `9c59ec4f`), `gstack-review-precision` (selezione degli specialisti e controllo di precisione:
  ogni riga citata riaperta sul disco, deduplica a mano), `gstack-specialist-stats` e `gstack-learnings-*` (nessun
  archivio), `gstack-codex-probe` / `gstack-outside-voice` (Codex non installato: `CODEX_MODE: not_installed`; il
  revisore esterno lo lancia chi mi ha chiamato), `gstack-next-version` e `gstack-banned-terms` (non pertinenti:
  nessuna versione né elenco di termini nel repo). Non ho lo strumento per lanciare sotto-agenti: **gli specialisti
  li ho fatti io, uno per uno** (tabella in fondo). QA esplorativa (passo 4.7): niente browser né server; le prove di
  fumo sono le corse dei programmi del repo e i miei chip.
- Punti di approvazione della skill (piano al passo 1.5, Fix-First al passo 5, domande sui gate): ho scelto la
  raccomandazione, **deciso da Claude, da rivedere**. Modalità solo rapporto: nessuna correzione applicata.
- Contesto letto: `CLAUDE.md`, `docs/rtl-fpga/n5-clock/PROGETTO-n5.md` (parti sui giri), `docs/rtl-fpga/contratti/FNX-IR-v2.md`
  (intero), `docs/rtl-fpga/n5-clock/RISULTATI-n5.md` (§0-§5 e storia dei giri), `docs/rtl-fpga/contratti/FNX-IR.md`
  §3-§4 (valori X), i rapporti del giro 6 `gstack/35-review-codice-giro6.md` e `gstack/36-revisore-esterno-codice-giro6.md`
  (nessun altro file di `gstack/`). Codice: diff intero di `converti.py` da `db4cba6b`, diff intero del commit di
  correzioni `9c59ec4f` (`converti.py`, `test_converti2.py`, `casi_q5.py`, `misura_q5_giro3.sh`, controesempi
  `f1.v`, `e2.v`, `ee1.v`, `ee2.v`, contratto, PROGETTO, RISULTATI), `converti.py` righe 95-262 (Q2d/Q2e) e 317-490
  (Q5 per intero), `prova_q.py`, `banco_q.cpp`, `casi_q5.py` (intero), `prova2.py` (inizio), `confronto.py` (testa).
  `n4-memoria`, `luce-giro4`, `vivado-licenza` e `mercato/` ignorati.

## Bersaglio

`git diff db4cba6b HEAD -- lab/rtl-fpga/n5-clock lab/rtl-fpga/fase1 docs/rtl-fpga/n5-clock
docs/rtl-fpga/contratti/FNX-IR-v2.md` (HEAD `9b55ab22`, ramo `claude/agenti`; l'ultimo commit di N5 è `9c59ec4f`, il
merge `9b55ab22` non tocca questi percorsi): 83 file, +8.525 / -29 righe. PR type: application.

Scope Check: CLEAN. Intent: correggere i 3 rilievi del giro 6 (2 ALTI della review gstack, 1 ALTO del revisore
esterno, che è lo stesso del secondo). Delivered: controllo EXPRSTMT su tutto l'albero, fermata di ogni funzione o
task che scrive una variabile non sua, 4 controesempi, 2 forme nel generatore, 2 casi in `test_converti2`, testi.
Diff read: commit `9c59ec4f` per intero; resto del diff letto nelle parti toccate dalle domande. Cambi di
comportamento non scritti: nessuno (la fermata più larga, che ferma anche task giusti che scrivono variabili del
modulo, è scritta nel contratto §4 e in RISULTATI §5 come scelta prudente di D7).

## Prove rifatte (`source /home/claude/strumenti/ambiente.sh`)

| Programma | Mia corsa | Uguale al file salvato? |
|---|---|---|
| `fnxir2/test_converti2.py` | 34 su 34 come atteso | identico (`diff` vuoto) |
| `fnxir2/test_fnx2.py`, `test_guasti.py`, `test_forme.py`, `test_t6.py` | uscita 0 | identici |
| `fnxir2/test_cella.py` | 9 su 9 | uguale tranne il percorso della cartella temporanea |
| `controesempi/misura_q5.sh` + `misura_q5_giro3.sh` | 14 + 13 = 27 su 27 fermati con "(Q5)" | `misura_q5_giro3` identico a `risultato_q5_giro3.txt` (tolte le posizioni `(e,…)`) |
| `q5/casi_q5.py 300 1 2` | accettato_uguale 19, fermato_q5 281 | identico a `risultato_casi_q5.txt` |
| `guscio/misura_t10.py` | uscita 0 | identico a `risultato_misura_t10.txt` (tolti i percorsi) |
| PicoRV32 con `converti.py` di oggi | sha256 `72a19ad2…cbeb`, 3,0 s | uguale a T8 |

## Esito

**Pulito.** Rilievi provati: **0 CRITICI, 0 ALTI, 0 MEDI, 1 BASSO.**

## Rilievi del giro 6: sono corretti?

Banco per i chip a un clock: `/tmp/g11r7/q5/corri.sh` = gli stessi passi di `misura_q5_giro3.sh` per un file solo
(`converti.py` del repo, poi `banco_q.cpp` con Verilator `--timing` e `prova_q.py`, semi 7/11/23, 10.000 cicli).

| Rilievo | Stato | Prova (rifatta da me, chip scritti da me) |
|---|---|---|
| 35-1 ALTO funzione che scrive una variabile del modulo letta nella stessa istruzione | **corretto** | `f1.v` fermato ("funzione o task g … che scrive k, una variabile non sua (Q5)"); miei: `w <= k ^ g(a)` (p3), `m[k] = g(1)` in `always @*` (p7), task che scrive `k` (h6): tutti fermati. Strada a più clock: `converti2.py verilog --top w w3.v --clock clka=2 --clock clkb=6@1` (lo stesso `mm[k] <= g(a)` su `clka`) → uscita 2 con lo stesso messaggio |
| 35-2 ALTO assegnamento usato come espressione fuori da un blocco con fronte | **corretto** | `e2.v`, `ee1.v`, `ee2.v` fermati; miei, tutti fermati con "(Q5) assegnamento usato come espressione": `w = (t = t + 1) + t` (h1), `w = t + t++` (h2), `case (t++)` (h4), `m[t++] = 1; w = t` (j1), `m[{t++,0} +: 2] = t` (j2), `r[u++] = u[0]` in una funzione usata da un filo (j3), `setv(m[t++], t[0])` in `always @*` (j4), `m[t] = 1 ^ (t++ == 1)` in una funzione di un filo (p6), `$cast(e, …)` dentro un `if` (c1) |
| 36-1 ALTO (lo stesso del 35-2) | **corretto** | come sopra; `ee2.v` è il file del revisore esterno |

Controlli giusti accettati con 0 differenze (semi 7/11/23): funzione che scrive il proprio argomento `input`, statica
(k1) e automatica chiamata due volte nella stessa espressione (k2); funzione statica con una locale scritta prima di
essere letta, chiamata due volte (k3). Due chip a due clock miei (`/tmp/g11r7/v2/n1.v`: reset attivo basso su salita e
discesa di `clka`, funzione pura usata in due domini, `clka=4`, `clkb=4@1`; `n2.v`: reset attivo alto con valore da
un parametro, memoria scritta e letta su `clkb`, `clka=2`, `clkb=6@1`): `prova2.py --semi 1,2 --tick 600`, 0
differenze nei modi v2 e v0.

Altre forme provate e fermate (nessun buco): task con due argomenti `output` (`t(k, m[k], …)`, `t(m[k], k, …)`,
`t(k, k, a)`) fermati da J2 (circt-verilog lascia `llhd.prb`); `$random(seed)` fermato (circt-verilog fallisce);
`$value$plusargs` fermato (Q2g); `++` su un elemento di 1 bit di un array unpacked fermato (Q5 1 bit); lettura
`u.v` gerarchica di una variabile scritta con `=` fermata (Q5).

## Rilievi nuovi

### 1. BASSO — Gate integrity (RH-5): una delle due forme nuove del generatore `casi_q5.py` non può mai vedere il buco per cui è stata messa

- File: `lab/rtl-fpga/n5-clock/q5/casi_q5.py:101-106` (forma del giro 6 "assegnamento usato come espressione in un
  `always @*`"):
  ```
  righe.append(f"  always @* begin tc = {{...}}; wc = tc + (tc += 2'd1); end")
  righe.append("  reg uw = 1'b0; always @(posedge clk) uw <= wc[0] ^ wc[1];")
  ```
  Con circt-verilog (operando sinistro di prima) `wc = 2·tc + 1`; con Verilator (tutti e due dopo) `wc = 2·(tc + 1)`.
  In tutti e due i casi `wc[0] ^ wc[1]` vale `~tc[0]`: lo XOR dei due bit nasconde sempre la differenza.
- Prova (convertitore del commit `bcda455f`, quello di prima delle correzioni del giro 6, che questa forma non la
  ferma; chip in `/tmp/g11r7/q5/`):
  - `u1.v` = la forma del generatore così com'è (`uw <= wc[0] ^ wc[1]`, `uw` sulle uscite): **ACCETTATO, 0/0/0**
    differenze;
  - `u2.v` = uguale ma `uw <= wc[0]`: **ACCETTATO, 10000/10000/10000**;
  - `u3.v` = la forma "funzione che scrive `kg`" del generatore con `ug` sulle uscite: ACCETTATO, 5097/5194/5002
    (questa forma invece funziona).
  - Nei 300 casi del seme 1 (`/tmp/g11r7/q5/analisi.py`, che rifà `genera` con gli stessi semi di `casi_q5.py`): 39
    casi hanno la forma `always @*` e 42 la forma `kg`; il convertitore `bcda455f` ne accetta solo 3 (casi 66, 228,
    271), e tutti e 3 danno 0 differenze (`c271.v`, dove `uw` è su `y_o`: 0/0/0; `c228.v`: 0/0/0). Per questo la
    riga del giro 6 della tabella (`risultato_casi_q5_giro6.txt`) ha 0 casi DIVERSI.
- Perché è solo BASSO: il convertitore di oggi è giusto (i buchi del giro 6 si fermano, provato sopra), e la prova
  vera della correzione sono i controesempi `f1.v`, `e2.v`, `ee1.v`, `ee2.v` e i 2 casi di `test_converti2`.
  RISULTATI §5 dice già che "i casi casuali non separano la versione del giro 6 da quella di oggi". Ma lo spiega come
  caso ("davano risultati uguali"), mentre la forma `always @*` non può dare differenze con nessun seme; e
  RISULTATI riga 22 ("Verificato") conta "assegnamenti usati come espressione anche in `always @*`" fra le forme
  coperte dai 300 casi.
- Correzione proposta: nel generatore leggere un bit solo (`uw <= wc[0]`) o tutto `wc` in un registro di 2 bit
  messo sulle uscite; rifare la tabella dei 300 casi con tutti i convertitori; in RISULTATI riga 22 e §5 scrivere che
  la forma `always @*` di prima non poteva vedere il buco.

## Note (non rilievi)

- Lettura di un array unpacked fuori misura (`reg m [0:2]`, indice di 2 bit, `m[3]`; `m4.v`): accettata, 2591/2545/2469
  differenze con il mio banco a un solo Verilator, e nessun avviso perché circt-verilog ha già tolto la memoria
  (valori costanti). È un limite già scritto in `FNX-IR.md` §3 e §4 ("letture fuori misura": valore X, fuori dal
  supporto v0; il banco vero con due Verilator lo ferma come Differenza). C'era prima di N5, nel codice della fase 1
  che N5 non tocca. Non contato.
- Il messaggio di ogni fermata Q5 finisce con il testo fisso su Q2g e H6-bis anche quando non c'entra (comodità,
  c'era già).
- `prova2.py` su un chip fermato esce con un traceback (nota del giro 6, programma di prova, non il convertitore).
- Gate integrity (a mano, commit `9c59ec4f`): nessun test tolto o ammorbidito; il controllo EXPRSTMT tolto da
  `bloccanti_letti_da_altri_blocchi` è sostituito da uno più largo (`scritture_dentro_espressioni`, tutto
  l'albero). Aggiunti 2 casi in `test_converti2.py` (34), 4 controesempi in `misura_q5_giro3.sh`, 2 forme in
  `casi_q5.py` (una non può fallire: rilievo 1). Disposizione: rilievo 1, da decidere (gate: ASK).
- Plan completion (passo 1.5): piano = `PROGETTO-n5.md` + i rilievi del giro 6; 3 su 3 fatti. Scope Check: CLEAN.
- Shared-code (passo 5.0): nessuna proposta.
- Costo della fermata nuova: PicoRV32 si converte in 3,0 s con lo stesso sha256.

## Specialisti (fatti uno per uno da me, `--all-specialists`)

| Specialista | Esito |
|---|---|
| testing | rilievo 1 (forma del generatore che non può fallire); i casi nuovi di `test_converti2` e i 4 controesempi fermano davvero i buchi (provato col convertitore `bcda455f`: accettati con 4994/4947/10000/10000 differenze, `risultato_q5_giro6_prima.txt`) |
| maintainability (consultivo) | NO FINDINGS (docstring di `scritture_dentro_espressioni` e testi di contratto/RISULTATI coerenti col codice) |
| security | NO FINDINGS (nessun segreto; `subprocess` con liste) |
| performance | NO FINDINGS (la visita in più dell'albero e dei corpi di funzione: PicoRV32 3,0 s) |
| data-migration | NO FINDINGS (non pertinente) |
| api-contract | NO FINDINGS (le fermate scritte nel contratto §4 ci sono e sono provate) |
| design | non pertinente (nessuna interfaccia grafica) |
| simplification (consultivo) | NO FINDINGS |
| state-machines | NO FINDINGS (nessuna macchina a stati di proposte o approvazioni) |
| reliability / cross-cutting | NO FINDINGS oltre al rilievo 1 (cercati fratelli dei buchi del giro 6: 20 forme, tutte fermate o giuste) |
| targeted | NO FINDINGS (nessuna spesa, segreto o accesso) |

Edge-case audit (a mano, come "defensive-security and chaos engineer"): cercate scritture durante il calcolo di
un'espressione per strade diverse da EXPRSTMT e dalle funzioni (task con più `output` sulla stessa variabile, `$cast`,
`$random(seed)`, `$value$plusargs`, argomenti `input` scritti, locali statiche, riferimenti gerarchici, `++` di 1 bit
in un array unpacked): tutte fermate o con 0 differenze. Outside voice (Codex): non installato, copertura esterna
assente in questo giro (il revisore esterno lo lancia chi mi ha chiamato).

Pre-Landing Review: 1 issue (0 critici, 0 alti, 0 medi, 1 basso). Gate edits: 1 (rilievo 1, RH-5, ASK).

File delle mie prove (non nel repo): `/tmp/g11r7/q5/` (`corri.sh`, `analisi.py`, chip `h*.v`, `j*.v`, `k*.v`,
`p*.v`, `t*.v`, `c*.v`, `u*.v`, `x1.v`, `m*.v`, uscite in `out_*`), `/tmp/g11r7/v2/` (`n1.v`, `n2.v`, `w3.v`),
`/tmp/g11r7/rif/` (uscite dei programmi del repo), convertitore vecchio in `/tmp/g11r7/vecchi/bcd/` (`bcda455f`).
