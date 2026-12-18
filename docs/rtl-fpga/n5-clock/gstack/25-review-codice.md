# N5 — review del codice e dei risultati (skill gstack `review`, full review, `--all-specialists`)

Data: 18/12/2026. Revisore: istanza di Claude separata, solo rapporto (nessun file del repo cambiato tranne questo).

## Skill usata e file letti

- Skill: gstack `review` (commit c2a5f2a, in `/tmp/gstack/review/`, non installata in `~/.claude`), eseguita a mano.
  Letti per intero: `SKILL.md`, `sections/preamble.md`, `sections/plan-completion.md`, `sections/full-workflow.md`,
  `sections/review-army.md`, `sections/edge-case-audit.md`, `sections/shared-code-reuse.md`, `checklist.md`,
  `references/blocker-gate.md`, `references/secondary-flows.md`, `references/specialist-dispatch.md`, tutti gli
  specialisti in `specialists/` (api-contract, cross-cutting, data-migration, maintainability, performance,
  reliability, security, simplification, state-machines, targeted, testing, testing-reliability).
- Cosa della skill non si è potuto eseguire, e perché: i programmi `~/.claude/skills/gstack/bin/*` non ci sono
  (`gstack-skill-start`, `gstack-review-log`, `gstack-gate-diff`, `gstack-review-precision`, `gstack-codex-probe`,
  `gstack-outside-voice`, ecc.): i passi che li chiamano li ho fatti a mano (scansione dei "gate", controllo delle
  righe citate, deduplica). Non ho lo strumento per lanciare sotto-agenti: **gli specialisti li ho fatti io, uno per
  uno** (elenco sotto). Codex non è installato: la "outside voice" del passo 4.8 è `CODEX_MODE: not_installed`,
  copertura esterna assente in questo giro (il revisore esterno lo lancia chi mi ha chiamato).
- Approvazioni della skill (passo 1.5 con il piano, passo 5 Fix-First, domande sui gate): non ho chiesto; scelta la
  raccomandazione, "deciso da Claude, da rivedere". Modalità solo rapporto: nessuna correzione applicata.
- Contesto letto: `CLAUDE.md`, `docs/rtl-fpga/n5-clock/PROGETTO-n5.md` (D1-D12, scelte prese scrivendo il codice),
  `docs/rtl-fpga/contratti/FNX-IR-v2.md`, `docs/rtl-fpga/n5-clock/RISULTATI-n5.md`; codice della fase 1 usato da
  fuori: `fase1/fnxir/converti.py` (parti di `_stato`, `_usa_clock`, porte di memoria, `converti`, Q5), `fnx.py`,
  `interprete.py` (memr), `ops.py`, `banco/verilator.py`, `banco/confronto.py` (Mappa). Non ho letto i rapporti già
  presenti in `gstack/`.

## Bersaglio

`git diff db4cba6b HEAD -- lab/rtl-fpga/n5-clock lab/rtl-fpga/fase1 docs/rtl-fpga/n5-clock/PROGETTO-n5.md
docs/rtl-fpga/n5-clock/RISULTATI-n5.md docs/rtl-fpga/contratti/FNX-IR-v2.md` (HEAD 2f2a04f4, ramo `claude/agenti`):
39 file, +3.719 / -24 righe. Letti per intero: `fnxir2/` (calendario, fnx2, converti2, forme_negedge, abbassa,
interprete2, banco2, prova2, test_*, misura_t7, chip), `guscio/` (guscio, misura_t10), `q5/casi_q5.py`, la parte
cambiata di `fase1/fnxir/converti.py`, i file `risultato_*`. PR type: application (Python + Verilog + doc).

## Cosa ho rifatto io (cartella `/tmp/g11r1`, strumenti di `/home/claude/strumenti/ambiente.sh`, Verilator 5.054)

| Programma | Esito della mia corsa | Uguale al file salvato? |
|---|---|---|
| `fnxir2/test_fnx2.py` | FALLITI: 0 | identico |
| `fnxir2/test_converti2.py` | 19 su 19 | identico |
| `fnxir2/test_guasti.py` | 30 su 30 | identico |
| `fnxir2/test_forme.py` | 192 corse, 0 fermate | identico |
| `fnxir2/test_cella.py` | 9 su 9 | identico (cambia solo il percorso di `/tmp` nel messaggio) |
| `fnxir2/test_t6.py` | 108 corse, 0 fermate | identico |
| `fnxir2/misura_t7.py` | tabella | identico |
| `prova2.py` 2×PicoRV32 con `--maschera-p1` | 6 corse, 0 differenze | identico |
| `prova2.py` 2×PicoRV32 **senza** maschera, seme 1 | si ferma su `A/alu_out_0_q` (tick attivo 131) | conferma la frase di §2; `alu_out_0 = 'bx` in `picorv32.v` r. 1250 |
| `guscio/misura_t10.py` | 11 forme SV + 5 C++ | identico |
| `q5/casi_q5.py 300 1` | accettato_uguale 68, fermato_q5 232 | identico |
| `q5/casi_q5.py 300 1` con `converti.py` di prima (db4cba6b) | accettato_DIVERSO 4, accettato_uguale 145, fermato_q5 151 | uguale a `risultato_casi_q5_vecchio.txt` (77 casi giusti in più fermati: 145 - 68) |
| PicoRV32 con `converti.py` di prima (db4cba6b) e di adesso | sha256 72a19ad2…cbeb tutti e due | conferma T8 |

Prove mie in più (programmi in `/tmp/g11r1`, non nel repo):
- guasti che il banco deve vedere, oltre a quelli del repo: registro `c` messo in salita invece che in discesa, `memw`
  nel dominio sbagliato, registro `b` nel dominio di `clka`, `areset` di `d` tolto, E = R sul registro `e` di
  `tre.v` (valore iniziale + reset attivo basso): **tutti visti** al primo o secondo tick attivo;
- un modulo con discesa e reset attivo basso istanziato due volte con clock e reset diversi (`ist.v`): 6 corse, 0
  differenze;
- `seq.clock_mux` sulla strada FIRRTL (`mux(sel, clock, clock2)`): fermato con il messaggio D5; più di 65.536 tick
  attivi (`clka=2`, `clkb=131074`): `abbassa.py` si ferma con il messaggio; 65.535 tick attivi: passa, contatore 16 bit;
- memoria scritta da due blocchi con clock diversi sulla strada Verilog: fermata (messaggio "nome m ripetuto");
- le due prove che hanno dato i rilievi 1 e 2 (sotto).

## Esito

**Non pulito.** Rilievi provati: **0 CRITICI, 2 ALTI, 0 MEDI, 3 BASSI.**

Risposte brevi alle 4 domande:
1. Il codice fa quello che dicono progetto, contratto e risultati? Sì nel cuore (convertitore v2, abbassa, Interprete2,
   calendario, banco): tutte le prove si rifanno uguali e i guasti in più che ho messo si vedono. No in due punti:
   la correzione Q5 non copre una forma che dice di coprire (rilievo 1) e il guscio non ha la fermata "reset a 1
   prima del tick 0" chiesta da D6 e D10 (rilievo 2).
2. Errori che danno un risultato sbagliato in silenzio: i rilievi 1 e 2. Nel convertitore v2, in abbassa,
   nell'interprete v2, nel calendario e nel banco non ho trovato errori provati.
3. I numeri di RISULTATI-n5.md si rifanno dai programmi salvati: sì, tutti quelli che ho rifatto sono identici. Ci
   sono però conteggi ed etichette sbagliati nel testo (rilievi 4 e 5).
4. Le prove vedono davvero un errore: sì per i guasti del repo e per i 5 in più che ho messo io. Manca nei test un
   guasto scritto nel piano (rilievo 3). Il limite della maschera P1 su 2×PicoRV32 (tutti i 286 nomi confrontati sono
   mascherati) è scritto in RISULTATI §2.

## Rilievi

### 1. ALTO — Q5: una variabile scritta con `=` che è la porta di uscita di un sotto-modulo passa e dà un risultato sbagliato

- File: `lab/rtl-fpga/fase1/fnxir/converti.py:330-384` (`bloccanti_letti_da_altri_blocchi`), riga 370:
  `if tot_var.get(v, 0) > in_var.get(v, 0):`. La regola conta solo i riferimenti `VARREF`/`VARXREF` alla variabile;
  se la variabile è la porta di uscita del suo modulo, il collegamento nel modulo padre nomina il filo del padre, non
  la porta, quindi la variabile risulta "nominata solo nel suo blocco" e passa.
- Cosa dichiarano il codice e i risultati: docstring r. 331-336 ("... porte di sotto-moduli, uscite"); RISULTATI §5
  r. 96 ("si accetta solo se nessun altro la nomina (filo, altro blocco, `always @*`, funzione, porta, uscita)").
- Prova (eseguita, `/tmp/g11r1/q5/qs.v`, banco e misura di `prova-divisore/controesempi/`):
  ```
  module sub(input clk, input d, output reg q);
    always @(posedge clk) q = d;
  endmodule
  module q(input clk, input a, output y_o, output r_o);
    reg r1 = 1'b0, y = 1'b0;  wire w;
    always @(posedge clk) r1 <= a;
    sub u(.clk(clk), .d(r1), .q(w));
    always @(posedge clk) y <= w;
    assign y_o = y; assign r_o = r1;
  endmodule
  ```
  `python3 -I fase1/fnxir/converti.py verilog qs.v --top q -o qs.fnx` → uscita 0 (accettato);
  `prova_q.py` contro Verilator: semi 7 / 11 / 23 → **5061 / 5092 / 5006 differenze su 10.000 cicli**.
  Il convertitore di prima (db4cba6b) dà lo stesso `.fnx` (`cmp` uguale): il buco c'era già, ma D7 doveva chiudere
  proprio questa classe ("design accettati e sbagliati in silenzio") e il testo dice che la chiude.
- Perché i test non lo vedono: `q5/casi_q5.py` genera solo moduli singoli; i 10 controesempi hanno la porta come
  ingresso del sotto-modulo (`qc.v`), non come uscita scritta con `=`.
- Correzione proposta: contare come "nominata fuori" anche una variabile che è porta (`direction` OUTPUT o INOUT) di
  un modulo istanziato (oppure cercare nell'albero i `PIN` il cui `modVarp` è la variabile); aggiungere a
  `casi_q5.py` casi con sotto-moduli (porta di uscita scritta con `=`, letta da un blocco del padre o da un'altra
  istanza). In alternativa il piano B di D7 (fermare ogni `=` su una variabile che sopravvive al blocco). Correggere
  la docstring e RISULTATI §5 di conseguenza.

### 2. ALTO — Guscio: un reset attivo alto a 1 dall'inizio (banco con `reg rst = 1;`) non ferma il guscio, e il modello sbaglia

- File: `lab/rtl-fpga/n5-clock/guscio/guscio.py:94-192` (`tick_da_fronti`). Il valore delle porte prima del primo
  campionamento è preso per 0 (r. 161 `valore = {n: 0 ...}`), e i controlli dei reset (r. 153-171 e 172-191)
  guardano solo i cambi registrati (righe `R`/`I`). Un reset messo a 1 dall'inizializzatore del banco non produce
  nessun cambio, quindi nessun controllo scatta.
- Cosa chiedono progetto e contratto: D6 (`PROGETTO-n5.md` r. 112-113): "Se un banco o il guscio mettono un reset a
  1 prima del tick 0, lo schema sbaglia ... il guscio (D10) lo controlla e si ferma con un errore"; D10 (r. 176-177):
  "Il guscio controlla anche ... che clock e reset valgano 0 prima del tick 0". Il contratto v2 §5 non elenca questa
  fermata e RISULTATI §6 non la scrive come limite.
- Prova (eseguita, `/tmp/g11r1/t10x/prova_reset1.py`): il banco di `misura_t10.py` con `rst = 1, rst_n = 1`
  nell'inizializzatore (al posto di `rst = 0, rst_n = 0`), ingressi come la forma (a), `rst = 0` al tempo 400;
  chip `due.v`, `--clock clka=2 --clock clkb=6@1`, `t_zero = T` come in T10. Risultato:
  ```
  righe R nel registro: ['R 400 rst 0']
  guscio: NESSUNA fermata, 2000 tick attivi
  rigioca: 0 tick confrontati, prima differenza: tick attivo 0 (tempo 10, fronti ['clka']): uscita yb: modello 0x7, chip 0x0
  ```
  Il modello resetta `b` subito (E = R = 1 al tick 0), il chip in Verilator no (nessun fronte del reset): è
  esattamente il caso che D6 voleva fermare, e `reg rst = 1;` è la forma più comune di reset in un banco.
- Correzione proposta: in `tick_da_fronti`, fermarsi se al primo campionamento una porta di reset (o un clock) vale
  un valore diverso da 0 senza una riga di cambio registrata prima, e se c'è una riga di cambio al tempo `< t_zero`
  fermarsi se il valore va a 1 (reset attivo alto) o, per il reset attivo basso, controllare la stessa regola di
  `Rp`; aggiungere la forma a `misura_t10.py` (fermata provata) e la riga al contratto v2 §5.

### 3. BASSO — Un guasto messo apposta scritto in D9 non è nei test

- D9 (`PROGETTO-n5.md` r. 156-159): i guasti di T4 "comprendono ... il registro con valore iniziale e reset attivo
  basso del revisore esterno del giro 3". `test_guasti.py` usa solo `chip/due.v`, che non ha registri con valore
  iniziale e reset attivo basso; `test_forme.py` e `test_t6.py` non mettono guasti su quel registro (`tre.v`, `e`).
- Prova: `grep` dei test (nessun guasto su un registro con `init` e reset attivo basso). Il banco lo vedrebbe: con il
  guasto E = R sul registro `e` di `tre.v` (`/tmp/g11r1/t10x/guasto_e.py`) la differenza esce al tick attivo 0 in 3
  semi su 3 (`uscita ya: interprete 0x2, verilator 0x9`). Quindi è una prova mancante, non un errore del banco.
- Correzione proposta: aggiungere a `test_guasti.py` la serie su `tre.v` con E = R sul registro `e`.

### 4. BASSO — "MISURATO in `risultato_test_converti2.txt`" anche per due fermate che quel test non prova

- `RISULTATI-n5.md:45-47`: "Si fermano con un messaggio (MISURATO in `risultato_test_converti2.txt`, 19 casi su 19
  ...): ... `clock_mux`, ... più di 65.536 tick attivi". `test_converti2.py` non ha né un caso `clock_mux` né un
  caso con più di 65.536 tick attivi (`grep -rn "clock_mux\|65536\|65.536"` nei `.py`/`.txt` di `n5-clock`: solo
  `calendario.py` e `converti2.py`). Inoltre i 19 casi comprendono 6 casi accettati, non 19 fermate.
- Le due fermate funzionano (le ho provate io, vedi sopra): il difetto è l'etichetta MISURATO senza programma salvato,
  contro la regola delle etichette scritta in testa a RISULTATI.
- Correzione proposta: aggiungere i due casi a `test_converti2.py` (o a un test di `abbassa.py` per il limite, che sta
  lì e non nel convertitore) e rifare il file del risultato; scrivere "13 fermate e 6 forme accettate".

### 5. BASSO — Conteggi ed etichette sbagliati in RISULTATI e nel contratto

- `RISULTATI-n5.md:18` e `FNX-IR-v2.md:10`: "30 casi con guasti messi apposta, tutti visti" / "30 guasti messi apposta
  tutti visti". In `risultato_test_guasti.txt` i 30 casi sono 14 guasti (7 per calendario × 2) e 16 corse giuste.
  La tabella di §2 ("30 come atteso (guasti visti, versioni giuste 0 differenze)") è giusta.
- `RISULTATI-n5.md:22`: "11 forme di banco (8 SystemVerilog, 4 C++ ...)". In `risultato_misura_t10.txt` e nella
  tabella di §6 sono 11 forme SystemVerilog e 5 C++ (`a`, `e`, `f`, `c`, `d`); §6 stesso dice "Totale: 11 forme SV".
- `RISULTATI-n5.md:76`: colonna "3 clock" per 2×PicoRV32, L = 7. In `misura_t7.py` r. 48 e nel risultato è
  `"2:3:5 come tre"` con `clka=4@1, clkb=10@4`: due clock, rapporto 2:5 (`due_pico` ha solo due clock).
- Correzione proposta: "14 guasti e 16 corse giuste"; "11 forme SV e 5 C++"; "2 clock 2:5 (fasi come tre 2:3:5)".

## Note (non rilievi: nessun danno provato)

- D6 dice "con 0 blocchi o più di uno la conversione si ferma"; `converti2.py:211-216` accetta più blocchi se tutti
  hanno la forma giusta (serve per le istanze multiple dello stesso modulo; la mia prova `ist.v` dà 0 differenze).
  Scostamento dal testo di D6 da scrivere tra le "scelte prese".
- D8 voleva la regola del tick 0 scritta a parte in Interprete2; il codice la mette nel testo v2 (`Rp` dominio `*`),
  scelta scritta in PROGETTO ("Scelte prese"): il giudice indipendente della regola è solo Verilator. Coerente con
  quanto scritto.
- Calendario del test (`test_fnx2.py` r. 28-30) e calendario di `calendario.py` sono la stessa formula; l'indipendenza
  vera è quella del banco (`banco2.livello_banco`), e il guasto "fase sbagliata" la prova.
- `abbassa(..., abilitazioni=X)` con un valore sconosciuto usa `eq` senza errore: solo per la misura T7.
- Gate integrity (a mano, senza `gstack-gate-diff`): unico rilassamento è `--maschera-p1` per 2×PicoRV32, giustificato
  da una decisione visibile (piano B di D9, "Scelte prese") e da una misura che ho rifatto (fermata su
  `A/alu_out_0_q`, `'bx` nel sorgente). Disposizione del gate: "tenuto — giustificato (verificato)", deciso da Claude,
  da rivedere. La correzione Q5 è un controllo più stretto, non un rilassamento.

## Specialisti (fatti uno per uno da me, `--all-specialists`)

| Specialista | Esito |
|---|---|
| testing | rilievo 3; casi Q5 solo a modulo singolo (causa del rilievo 1) |
| maintainability (consultivo) | nessun difetto; testi con numeri sbagliati: rilievi 4-5 |
| security | NO FINDINGS (nessun segreto; `subprocess` con liste, niente `shell=True`; download a commit e sha256 fissati) |
| performance | NO FINDINGS (`tick_attivi` scorre H tick in Python: 0,2 s misurati con H = 131.074; il massimo ammesso, 4,2 M, non l'ho misurato) |
| data-migration | NO FINDINGS (non pertinente) |
| api-contract | contratto v2 §5 senza la fermata del rilievo 2; per il resto coerente con il codice |
| design | non pertinente (nessuna interfaccia grafica) |
| simplification (consultivo) | NO FINDINGS |
| state-machines | NO FINDINGS (nessuna macchina a stati di proposte o approvazioni) |
| reliability / cross-cutting | rilievi 1 e 2 (silenzio su due forme di ingresso) |
| targeted | NO FINDINGS (nessuna spesa, nessun segreto, nessun accesso) |

Edge-case audit (a mano, come "defensive-security and chaos engineer"): ha trovato il rilievo 2; provate e
scartate: istanze multiple con fronti diversi, memoria scritta da due clock, `clock_mux`, limite di 65.536.
Outside voice (Codex): non installato, copertura esterna assente in questo giro.

Pre-Landing Review: 5 issues (2 alti, 3 bassi). Gate edits: 1 listed, 1 read, 0 findings — 1 kept (giustificato,
verificato).
