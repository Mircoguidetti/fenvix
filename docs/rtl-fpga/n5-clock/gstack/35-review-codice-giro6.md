# N5: review del codice e dei risultati, giro 6 (skill gstack `review`, full review, `--all-specialists`)

Data: 19/12/2026. Revisore: istanza di Claude separata. Solo rapporto: nessun file del repo cambiato tranne questo,
niente pull, commit o push. Tutto il mio lavoro sta in `/tmp/g11r6` (TMPDIR lì, `PYTHONDONTWRITEBYTECODE=1`).

## Skill usata e file letti

- Skill: gstack `review` (commit c2a5f2a, in `/tmp/gstack/review/`, non installata in `~/.claude`), eseguita a mano.
  Letti: `SKILL.md`, `sections/preamble.md`, `sections/plan-completion.md`, `sections/full-workflow.md`,
  `sections/review-army.md`, `sections/edge-case-audit.md`, `sections/shared-code-reuse.md`, `checklist.md`,
  `references/blocker-gate.md`, `references/secondary-flows.md`, `references/specialist-dispatch.md`, tutti gli
  specialisti in `specialists/` (api-contract, cross-cutting, data-migration, maintainability, performance,
  reliability, security, simplification, state-machines, targeted, testing, testing-reliability).
- Passi fatti a mano, perché i programmi `~/.claude/skills/gstack/bin/*` non ci sono: `gstack-skill-start`
  (preambolo: modo ridotto), `gstack-review-log` (registro: scritto qui sotto), `gstack-gate-diff` (scansione dei
  gate: fatta leggendo il diff di `bcda455f`), `gstack-review-precision` (selezione e gate di precisione: righe
  citate riaperte sul disco e deduplica a mano), `gstack-specialist-stats`, `gstack-learnings-*` (nessun archivio),
  `gstack-codex-probe` / `gstack-outside-voice` (Codex non installato: `CODEX_MODE: not_installed`; il revisore
  esterno lo lancia chi mi ha chiamato). Non ho lo strumento per lanciare sotto-agenti: **gli specialisti li ho
  fatti io, uno per uno** (tabella in fondo). QA esplorativa (passo 4.7): niente browser né server; le prove di fumo
  sono le corse dei programmi del repo e i miei chip.
- Approvazioni della skill (piano al passo 1.5, Fix-First al passo 5, domande sui gate): non chieste; ho scelto la
  raccomandazione ("deciso da Claude, da rivedere"). Modalità solo rapporto: nessuna correzione applicata.
- Contesto letto: `CLAUDE.md`, `docs/rtl-fpga/n5-clock/PROGETTO-n5.md` (parte del giro 5), `docs/rtl-fpga/contratti/FNX-IR-v2.md`,
  `docs/rtl-fpga/n5-clock/RISULTATI-n5.md`, i rapporti del giro 5 `gstack/33-review-codice-giro5.md` e
  `gstack/34-revisore-esterno-codice-giro5.md` (nessun altro file di `gstack/`). Codice: diff intero del commit di
  correzioni `bcda455f` (`converti.py`, `test_converti2.py`, `casi_q5.py`, controesempi `g3.v`, `f10.v`, `g8.v`,
  `misura_q5_giro3.sh`, contratto, testi), `converti.py` righe 100-180 (alberi di Verilator) e 300-470 (Q5 per
  intero), `prova_q.py`, `banco_q.cpp`, `prova2.py` (inizio). `n4-memoria`, `luce-giro4` e `mercato/` ignorati.

## Bersaglio

`git diff db4cba6b HEAD -- lab/rtl-fpga/n5-clock lab/rtl-fpga/fase1 docs/rtl-fpga/n5-clock
docs/rtl-fpga/contratti/FNX-IR-v2.md` (HEAD `e40e9113`, ramo `claude/agenti`; l'ultimo commit di N5 è `bcda455f`,
il merge `e40e9113` non tocca questi percorsi): 75 file, +7.615 / -29 righe. PR type: application.

## Prove rifatte (`source /home/claude/strumenti/ambiente.sh`)

| Programma | Mia corsa | Uguale al file salvato? |
|---|---|---|
| `controesempi/misura_q5_giro3.sh` | 9 su 9 fermati (Q5), compresi `g3.v`, `f10.v`, `g8.v` | identico a `risultato_q5_giro3.txt` (tolte le posizioni `(e,…)`) |
| `fnxir2/test_converti2.py` | 32 su 32 come atteso | identico |
| `fnxir2/test_fnx2.py`, `test_guasti.py` (36/36), `test_t6.py` (108 corse), `test_forme.py` (256 corse, 0 fermate) | uscita 0 | identici |
| `fnxir2/test_cella.py` | 9 su 9 | uguale tranne il percorso della cartella temporanea in un messaggio |
| `q5/casi_q5.py 300 1 2` | accettato_uguale 24, fermato_q5 276 | identico a `risultato_casi_q5.txt` |
| `guscio/misura_t10.py` | 25 forme SV e 5 forme C++, uscita 0 | identico a `risultato_misura_t10.txt` (`diff` vuoto) |
| PicoRV32 con `converti.py` di oggi | sha256 `72a19ad2…cbeb` | uguale a T8 |
| chip a 2 clock miei (`w4.v`: discesa con reset attivo basso, reset attivo alto, temporanea con `=` in blocco senza reset; `prova2.py`, 2 semi × 2 modi × 800 tick attivi) | 0 differenze | — |

## Esito

**Non pulito.** Rilievi provati: **0 CRITICI, 2 ALTI, 0 MEDI, 0 BASSI.**
Tutti e due c'erano già prima di N5 (stesso esito con `converti.py` di `db4cba6b`) e danno un risultato sbagliato
in silenzio nel convertitore che N5 usa (strada v0 e strada v2, provato con `converti2.py` e `prova2.py`). Sono
"fratelli" del rilievo 2 del giro 5 (una scrittura e una lettura della stessa variabile nella stessa istruzione:
circt-verilog legge il valore di prima, Verilator quello dopo): la correzione `bcda455f` ferma solo la forma
EXPRSTMT e solo nei blocchi con fronte.

## Rilievi del giro 5: sono corretti?

| Rilievo | Stato | Prova (rifatta da me) |
|---|---|---|
| 33-1 ALTO `++`/`--` su 1 bit (circt-verilog toglie la scrittura) | **corretto** | `g3.v` fermato; miei: `k++` in un task (d2), in un `for` (d3), in `always @*` (d5), in una funzione di un filo (d6), su un campo di 1 bit di una struct (d1), `v[i]++` con indice variabile (c10): tutti fermati. Controlli giusti accettati: `v[3:2]++`, `v[1 +: 2]++`, `k[1:0]++` (2 bit), `k ^= 1`, `k \|= a`, `k &= a`, `k <<= 1`, `k *= a`, `k = k ^ 1` su 1 bit: 0/0/0 differenze (semi 7/11/23, 10.000 cicli) |
| 33-2 ALTO scrittura a destra con la stessa variabile nell'indice a sinistra | **corretto per la forma EXPRSTMT nei blocchi con fronte** (`f10.v`, `g8.v` fermati; anche dentro una funzione chiamata dal blocco, e3/e4); **non** per la stessa cosa fatta da una funzione (rilievo 1) o in un blocco senza fronte (rilievo 2) | `misura_q5_giro3.sh` 9/9 |
| 34-1 BASSO registro tolto da circt-verilog (dipende da X) | **corretto** (scritto come limite nel contratto §4 e in RISULTATI "NON verificato") | lettura dei due testi |
| 34-2 BASSO limiti fermati da `abbassa.py`, H oltre 4.194.304 senza test | **corretto** (testo del contratto e di RISULTATI §1; caso nuovo `clk=4096, clk2=4098` in `test_converti2.py`) | `test_converti2.py`: "OK periodo comune oltre il limite: periodo comune 8392704 troppo grande" |

## Rilievi nuovi

Banco usato per tutti i chip a un clock: `/tmp/g11r6/q5/corri.sh` = gli stessi passi di `misura_q5_giro3.sh` del
repo per un file solo (`converti.py` del repo, poi `banco_q.cpp` con Verilator `--timing` e `prova_q.py`, semi
7/11/23, 10.000 cicli). Il riferimento è Verilator, come in tutte le prove Q5 (lo standard non fissa l'ordine fra un
effetto collaterale e la lettura nella stessa espressione).

### 1. ALTO (preesistente, fase 1) — Q5: una funzione che scrive una variabile del modulo, chiamata in un'istruzione che legge la stessa variabile (indice a sinistra o operando prima della chiamata), è accettata e il modello sbaglia

- File: `lab/rtl-fpga/fase1/fnxir/converti.py:394` e `:430-434`. Per una funzione della regione del blocco, le
  scritture di variabili non locali finiscono in `scritte` e si controlla solo se la variabile è nominata fuori dalla
  regione:
  ```
  scritte[y.get("varp")] = parte
  ...
  if tot_var.get(v, 0) > in_var.get(v, 0):
  ```
  Se la variabile e la funzione stanno solo nel blocco, non scatta niente. Il controllo EXPRSTMT (riga 423) non vede
  la chiamata (FUNCREF), e quello "scrittura dentro il lato sinistro o dentro un argomento" (righe 407-416) guarda
  solo i nodi sotto il lato sinistro o sotto un `ARG`, non il corpo della funzione.
- Prova (`/tmp/g11r6/q5/f1.v`):
  ```
  module q(input clk, input a, output y_o, output r_o);
    reg y = 1'b0, z = 1'b0;
    reg [1:0] k = 2'd0; reg [3:0] mm = 4'd0;
    function bit g(input x); k = k + 2'd1; g = x; endfunction
    always @(posedge clk) begin mm[k] <= g(a); y <= mm[0] ^ mm[2]; z <= mm[1] ^ mm[3]; end
    assign y_o = y; assign r_o = z;
  endmodule
  ```
  - `converti.py` di oggi: **ACCETTATO, differenze 4994/4967/4951**. Con `converti.py` di `db4cba6b`: uguale.
  - Nel `.fnx` l'indice della scrittura di `mm` è `%9 = concat 4 %8 %1` (k di prima). Verilator (`banco` con
    a = 1,1,1,1): uscite `(r_o, y_o)` = `0 0`, `1 0`, `1 1`, `0 1`; il modello dà `0 0`, `0 1`, …: al primo fronte
    Verilator scrive `mm[1]` (k dopo la chiamata), il modello `mm[0]`.
  - Altre forme, stesso esito: `mm[k] = g(a)` (f2, blocking) 4995/4967/4952; `w <= k ^ g(a)` con g che fa
    `k = k + x` (f3, operando letto prima della chiamata) 4946/4993/4888, uguale con `db4cba6b`; in un `always @*`
    (f7: `m[k] = g(1'b1)`) 10000/10000/10000.
  - Controllo: `w <= g(a) ^ k` (f4, la chiamata prima) 0/0/0; funzioni con argomento `output` in un'espressione
    (f8, f9) già fermate da Q2e.
  - Strada a più clock (`/tmp/g11r6/v2/w3.v`, lo stesso `mm[k] <= g(a)` su `clka`, `s` su `clkb`):
    `converti2.py verilog --top w w3.v --clock clka=2 --clock clkb=6@1 -o w3.fnx2` → uscita 0; `prova2.py
    --semi 1,2 --tick 400`: **DIFFERENZA** in tutti e due i semi e tutti e due i modi (seme 2, tick attivo 0:
    `registro mm diverso: interprete 0x1, verilator 0x2`).
- Correzione proposta: fermare ogni funzione (non task chiamato come istruzione) che scrive una variabile non sua
  (VARREF WR/RW con `varp` fuori da `locali` e diverso dalla variabile del risultato), in qualsiasi parte del design,
  con un messaggio che chiede di spostare la scrittura in un'istruzione a parte. Aggiungere `f1.v`, `f3.v`, `f7.v`
  ai controesempi e una forma "funzione con effetto collaterale" a `casi_q5.py`.

### 2. ALTO (preesistente, fase 1) — Q5: un assegnamento usato come espressione fuori da un blocco con fronte (`always @*`, `always_comb`, funzione di un filo) è accettato e il modello sbaglia

- File: `lab/rtl-fpga/fase1/fnxir/converti.py:373` e `:380`, `:421-426`. Il controllo EXPRSTMT nuovo gira solo
  dentro `for b in con_fronte:` (blocchi con fronte e funzioni chiamate da lì):
  ```
  for b in con_fronte:
  ...
                if x.get("type") == "EXPRSTMT":
  ```
  Lo stesso EXPRSTMT in un blocco combinatorio o in una funzione usata da un `assign` non si guarda.
- Prova (`/tmp/g11r6/q5/e2.v`, k di 2 bit così il controllo dei `++` su 1 bit non c'entra):
  ```
  module q(input clk, input a, output y_o, output r_o);
    reg y = 1'b0, z = 1'b0;
    reg [1:0] k; reg [3:0] m;
    always @* begin k = {a, 1'b0}; m = 4'b0; m[k] = 1'b1 ^ ((k += 2'd1) == 2'd1); end
    always @(posedge clk) begin y <= m[0] ^ m[2]; z <= m[1] ^ m[3]; end
    assign y_o = y; assign r_o = z;
  endmodule
  ```
  - `converti.py` di oggi: **ACCETTATO, differenze 4947/4994/4888**; con `db4cba6b` uguale. Calcolo a mano per
    a = 1: k = 2, `k += 1` dà 3, `3 == 1` falso, si scrive 1: circt-verilog (k di prima) in `m[2]` → y = 1, z = 0;
    Verilator (k dopo) in `m[3]` → y = 0, z = 1. Per a = 0 si scrive 0 e non si vede: per questo ~5.000 su 10.000.
  - Altre forme, stesso esito: `m[k] = 1 ^ (k++ == 2'd1)` in `always @*` (e1) 10000/10000/10000 (con `db4cba6b`
    uguale); `always_comb` con `k--` (e5) 4947/4994/4888; `w = k ^ (k += 2'd1)` in `always @*` (e7, operando)
    10000/10000/10000; funzione con `m[t] = 1 ^ (t++ == 1)` su una variabile locale usata da `wire [3:0] o = h(c)`
    (e6) 7473/7524/7444 (la stessa funzione chiamata da un blocco con fronte, e4, si ferma).
  - Controllo: `k++` come istruzione a parte nello stesso `always @*` (e8) 0/0/0.
  - Strada a più clock (`/tmp/g11r6/v2/w2.v`, lo stesso `always @*` letto da un registro su `clka`):
    `converti2.py ... --clock clka=2 --clock clkb=6@1 -o w2.fnx2` → uscita 0; `prova2.py --semi 1,2 --tick 400`:
    **DIFFERENZA** in tutti e due i semi e tutti e due i modi (`registro r diverso: interprete 0x4, verilator 0x8`).
- Correzione proposta: fare il controllo EXPRSTMT su tutto l'albero (`for x in _nodi(albero)`), non solo nella
  regione dei blocchi con fronte. Costo misurato: l'albero di Verilator di PicoRV32 ha 0 nodi EXPRSTMT (sha256 non
  cambierebbe). Aggiungere `e2.v`, `e6.v`, `e7.v` ai controesempi e la forma in `always @*` a `casi_q5.py`.
  Aggiornare contratto §4 e RISULTATI §1/§5 ("in un blocco con fronte" → "in qualsiasi parte del design").

## Note (non rilievi: nessun danno provato)

- `prova2.py` su un chip fermato dal convertitore esce con un traceback Python invece di un messaggio (programma di
  prova, non il convertitore): solo comodità.
- Gate integrity (a mano, commit `bcda455f`): nessun test tolto o ammorbidito. Aggiunti: 4 casi in
  `test_converti2.py` (32), 3 controesempi in `misura_q5_giro3.sh`, 2 forme in `casi_q5.py` (risultati di tutti i
  convertitori vecchi rifatti con il generatore nuovo, stessi casi per tutti). Disposizione: nessun gate da decidere.
- Plan completion (passo 1.5): piano = `PROGETTO-n5.md`; l'ultimo commit doveva chiudere i 4 rilievi del giro 5:
  4 su 4 fatti (tabella sopra; 33-2 solo per la forma provata dal revisore). Scope Check: CLEAN. Diff read: ultimo
  commit per intero; resto del diff letto nelle parti toccate dalle domande (Q5 per intero). Cambi di comportamento
  non scritti nel commit: nessuno trovato.
- Shared-code (passo 5.0): nessuna proposta nuova.

## Specialisti (fatti uno per uno da me, `--all-specialists`)

| Specialista | Esito |
|---|---|
| testing | nessuna prova con una funzione che scrive una variabile del modulo letta nella stessa istruzione (rilievo 1), nessuna con EXPRSTMT fuori da un blocco con fronte (rilievo 2) |
| maintainability (consultivo) | NO FINDINGS (testi di contratto e RISULTATI coerenti col codice per quello che dicono) |
| security | NO FINDINGS (nessun segreto; `subprocess` con liste) |
| performance | NO FINDINGS (PicoRV32 si converte in 4,1 s; la lettura di un albero in più di Verilator non pesa) |
| data-migration | NO FINDINGS (non pertinente) |
| api-contract | NO FINDINGS sul contratto v2 (le fermate scritte in §4 ci sono, provate da `test_converti2.py`) |
| design | non pertinente (nessuna interfaccia grafica) |
| simplification (consultivo) | NO FINDINGS |
| state-machines | NO FINDINGS (nessuna macchina a stati di proposte o approvazioni) |
| reliability / cross-cutting | rilievi 1 e 2 (stesso meccanismo del 33-2 in posti non coperti) |
| targeted | NO FINDINGS (nessuna spesa, segreto o accesso) |

Edge-case audit (a mano, come "defensive-security and chaos engineer"): ha trovato i rilievi 1 e 2. Provati e
scartati: le 10 forme di operatori composti e selezioni di 2 bit della tabella del giro 5 (0/0/0); `++` su 1 bit in
task, `for`, `always @*`, funzione, struct, indice variabile (tutti fermati); funzioni con argomento `output` in
un'espressione (fermate da Q2e); chip a 2 clock con discesa e reset (0 differenze). Outside voice (Codex): non
installato, copertura esterna assente in questo giro.

Pre-Landing Review: 2 issues (2 alti, tutti e due preesistenti; 0 medi, 0 bassi). Gate edits: none detected (fatto a
mano: 0 test tolti o ammorbiditi).

File delle mie prove (non nel repo): `/tmp/g11r6/q5/` (`corri.sh`, chip `c*.v`, `d*.v`, `e*.v`, `f*.v`, uscite in
`out_*`), `/tmp/g11r6/v2/` (`w2.v`, `w3.v`, `w4.v`), `/tmp/g11r6/rif/` (uscite dei programmi del repo),
convertitore vecchio in `/tmp/g11r6/vecchi/db4/` (`db4cba6b`).
