# Giro 1 di G3, gstack completa (`plan-eng-review` + `review` con tutti gli specialisti)

**Verdetto: PULITO** per la soglia del giro: 0 CRITICO, 0 ALTO, 2 MEDIO, 5 BASSO. I due MEDI sono da correggere o da scrivere.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato (eseguito qui, chip e guscio con lo stesso banco), righe uguali:**
  - `fifo.sv`: 7 uscite calcolate, memoria con byte enable, registri con valore iniziale misto (dichiarazione e `initial`), due istanze, clock che parte da 1, intervallo `[0:3]`, uscita `signed`: 1.392 righe.
  - `xs.sv`: `default: 'x`, `casez`: 60 righe.
  - `cb2.sv`, `cb3.sv`: costante da `always_comb` dietro `assign`, registri non zero; uguali anche con `--public-flat-rw` (tutti e due) e `--no-timing` (`cb3`).
  - `fz.v`: `force` e `release` sul filo del banco collegato a un'uscita calcolata, e su un ingresso.
  - `dl2.v`: memoria scritta a ogni ciclo (abilitazione costante), 72 bit. Uguale con gli ingressi cambiati con `<=` al fronte o al fronte di discesa: cambia solo il punto in cui la riga "guscio dl: 150 Vcycle" di stderr si mescola alle altre.
- **Verificato, `genera.py` si ferma (nessun valore sbagliato):** `always @(a)` con lista incompleta (`ram.v`, `sens.v`), latch (`lat.v`), clock usato come dato (`gck.v`), `=` in un blocco con fronte dentro un sotto-modulo (`blk.v`).
- **Prova a caso:** `fuzz_comb.py` semi 9000:9005, 2 varianti: 9 `same`, 1 `unstable`, 2 `genera_stop` (BASSO 1).
- **NON verificato:** PicoRV32, `prova_casi.sh`, `prova_cone.py`, `prova_comb_rotto.sh`, 2 FPGA (non lanciati: vietati o fuori tempo); le corse di GitHub Actions; cocotb e UVM con le uscite calcolate; simulatori diversi da Verilator 5.054; il costo per ciclo.

I casi sono in `/tmp/rev48/gstack/w`. "RC" = `bash /home/claude/rev48/lab/rtl-fpga/g1-g2/run_case.sh`; "GENERA" = `/home/claude/strumenti/venv/bin/python -I /home/claude/rev48/lab/rtl-fpga/g1-g2/genera.py`.

## Rilievi

### MEDIO 1: `genera.py` si ferma su chip normali ("form not proven")
```verilog
module d1(input clk, input v, input [3:0] off, output r);
  reg [3:0] wp;
  always @(posedge clk) if (v & r) wp <= wp + 1;
  assign r = ~&wp[1:0] | off[3];
endmodule
module d2(input clk, input v, input [15:0] d, output [71:0] wide);
  reg [71:0] h;
  always @(posedge clk) h <= {h[55:0], d};
  assign wide = h ^ {72{v}};
endmodule
```
Comando: `GENERA --top d1 --verilog d1.v -o r/gen-d1` (lo stesso per `d2`): uscita 1.
- d1: `computed outputs at time 0, chip / wrapper: constant r 1 changes 1 / constant r 1 changes 0; ... with --no-timing (form not proven)`
- d2: `declared wide ffffffffffffffffff changes 0 / declared wide ffffffffffffffffff changes 1; ... with --no-timing (form not proven)`

Si fermano anche `d4` (come d1, con `wp = 0` nella dichiarazione), `d3` e `dl` (contengono la stessa `r`). Passano `p1` (registro valid/ready), `p2` (contatore full/empty), `d5`, `d6` (8 bit), `d7` e `fifo`: la forma più classica di `ready` va, ma una riduzione su un pezzo di contatore o uno xor largo no.
Il **valore è uguale**: cambia solo quante volte un `always @(uscita)` scatta al tempo 0. Per d1 il chip da solo dà sempre 1 (di serie, con due lettori in più, `-fno-dfg`, `-fno-gate`, `--public-flat-rw`): la differenza è del guscio.
Causa: `lab/rtl-fpga/g1-g2/genera.py` 1023-1032 (`if got == want` alla 1029): `comb_at_zero` prova solo due testi (copie dei registri nella dichiarazione o nell'`initial`) e vuole l'elenco uguale in tutte le forme e opzioni.
Correzione più piccola: aggiungere un terzo testo che dia lo stesso conto; oppure, se i valori sono uguali e cambia solo il conto al tempo 0, fare il guscio e scriverlo nel resoconto e fra i limiti (oggi il limite 2 dice già che quel conto può cambiare). La seconda allarga il contratto: è una scelta da mostrare, non da fare in silenzio.

### MEDIO 2: ingressi cambiati con `=` proprio al fronte: cambiano i valori, non solo l'ordine. C'era già in G1-G2
Banco (`tb_dl.sv`): `always @(posedge clk) begin d = d*5+3; v = d[3]; off = d[7:4]; end`. Chip `dl2.v`: `assign r = (wp != 7) || v;`, `if (v & r) wp <= wp + 1;`, `assign c = wp + 1;`.
Comando: `RC dl2 dl dl2.v tb_dl.sv`
- chip: `125 acc 420d 8 492770c533da02420d 0`
- guscio: `125 acc 0000 9 492770c533da02420d 0` (il registro `wp` è diverso, 155 righe di differenza)

Il motivo, misurato con un modello (`model.py`, valori di `c`): il chip legge `v` nuovo ma `r` ancora vecchio (76 righe su 76); con `--public-flat-rw` legge tutto vecchio (76 su 76); il guscio tutto nuovo (75 su 75).
Quindi il chip da solo cambia con un'opzione, ma le righe del guscio **non sono nessuna** di quelle provate: di serie, `-fno-dfg`, `-fno-gate`, `--public-flat-rw`, `-O0`, `-fno-reorder`, `-fno-inline`, `-fno-dfg --public-flat-rw`.
**Non nasce da questo diff:** il `genera.py` di `d95fc144`, su un chip con sole uscite a registro (`g1d.v`), dà lo stesso difetto (`95 7 5c6acf160e6e492770 1` contro `... 0`, 279 righe). È una corsa nel banco (IEEE 1800 §4.7) e con `<=` o con il fronte di discesa le righe sono uguali.
Causa: `genera.py` 1929, una sola chiamata `fnxg_TOP_ciclo` con gli ingressi letti in quel momento (riga non nuova). Quello che non va in G3 è il testo: `RISULTATI-g3.md`, limite 1 (riga 16), dice solo "in un altro ordine" e che il chip dà le righe del guscio con `--public-flat-rw`. Qui non è vero.
Correzione più piccola: riscrivere il limite 1: con ingressi cambiati con `=` al fronte anche i registri possono prendere valori diversi, e il guscio usa un solo campione degli ingressi.

### BASSO 1: una fermata nuova su chip che G1 accettava (sonda `--no-timing`)
Chip del seme 9001 con solo registri e costanti (`nc/g1.v`): il `genera.py` di `d95fc144` esce con 0, quello nuovo si ferma: `the probe of the outputs at time 0 stopped: ... %Error-DIDNOTCONVERGE: Settle region did not converge`.
La sonda nuova (`genera.py` 934, fermata alla 928) `plain = measure(1, '--no-timing')` fallisce perché Verilator con `--no-timing` non converge su quel chip con quella sonda; con `--timing` va. È una forma rara (chip a caso).
Correzione più piccola: in `measure`, se una corsa con un'opzione in più finisce con `DIDNOTCONVERGE`, rendere `[{}]` come si fa già quando il C++ non si costruisce.

### BASSO 2: `fuzz_comb.py` conta quella fermata come normale
`fuzz_comb.py` 285: `proof = re.search('does not build|chip / wrapper', ...)` non prende `the probe of the ... at time 0 stopped`: il seme 9001 risulta `genera_stop` e la prova passa. I semi 100-699 possono averne altri: non l'ho verificato, i riassunti delle corse non sono fra i file dati.
Correzione: aggiungere `at time 0 stopped` all'espressione.

### BASSO 3: `RISULTATI-g3.md` rimanda a una tabella che non c'è
"Verificato (MISURATO): vedi la tabella delle prove; ogni riga ha il comando per rifarla": (riga 6) nel file non c'è nessuna tabella. Mancano anche il costo per ciclo su PicoRV32 (piano, prova 6) e i numeri della prova a caso.
Correzione: aggiungere la tabella, o togliere la frase finché non c'è.

### BASSO 4: manca il caso fisso per il clock come dato
Il piano dice "il convertitore si ferma, si prova"; in `cases/g3/cases.txt` non c'è. Provato qui (`gck.v`: `clock usato come dato ... non supportato in v0`): si ferma bene. Correzione: aggiungere il caso con `genera clock usato come dato`.

### BASSO 5: due prove di G3 non sono in nessuna corsa automatica
`prova_cone.py` (le operazioni) e `prova_comb_rotto.sh` (le versioni rotte) sono le prove 1 e 5 del piano, ma `grep -n "comb_rotto\|prova_cone"` su `rifai_g12.sh`, `github/` e `.github/workflows/g1-g2.yml` non trova niente. Chi rifà "tutte le prove" non le lancia.
Correzione: aggiungerle a `rifai_g12.sh` e a `github/jobs.txt`.

## 1. `plan-eng-review` su `PIANO-g3.md` versione 2
- **Ambito:** accettato com'è. Il diff tocca 48 file (quasi tutti casi di prova) e un modulo nuovo, `cone.py`. La domanda sulla complessità scatta: scelta consigliata, "Original arrangement".
- **Due forme:** il piano ha già la seconda (A, la fotografia) con il motivo dello scarto. Scelta consigliata: B. Un solo padrone dello stato; le copie nel guscio si scrivono solo dal motore.
- **Architettura:** nessun rilievo. Flusso: `chip.v -> FNX-IR -> Cone -> motore (registri e scritture nascoste) -> copie nel guscio -> assign -> uscite`.
- **Qualità del codice:** MEDIO 1 (due soli testi provati al tempo 0).
- **Prove:** BASSO 2, BASSO 4 e BASSO 5. Coperti da casi fissi: `force`, memorie, anelli, tempo 0, `--no-assert`, versioni rotte.
- **Prestazioni:** nessun rilievo provato; il costo per ciclo promesso dal piano non è ancora scritto (BASSO 3). Qui `genera.py` ha preso da 20 a 60 s per chip.
- **Modi di guasto:** registro in ritardo, scrittura persa e operazione sbagliata hanno la loro versione rotta in `prova_comb_rotto.sh` (letta, non lanciata).
- **Fuori ambito:** più clock, reset asincrono, valori X, come scritto nel piano. **Lavoro in parallelo:** no, un solo filo.
- **Copertura (letta nei file, le corse non rifatte):**
```
cone.py  operazioni ........ [coperto] prova_cone.py, fuzz_comb.py
         memorie ........... [coperto] mix (due scritture), memory_end
genera.py comb_at_zero ..... [coperto] at_zero/*   [MANCA] d1, d2 (MEDIO 1)
          time_zero ........ [coperto] constant_behind   [MANCA] sonda --no-timing che non finisce (BASSO 1)
guscio   force ............. [coperto] forced/*
         ingressi al fronte  [coperto] `<=` in edges e mix   [limite] `=` (MEDIO 2)
         istanze ........... [coperto] due e più: loop, at_zero
convertitore, clock come dato [MANCA] caso fisso (BASSO 4)
```
- **Lavori, in ordine:** (1) MEDIO 1: `comb_at_zero` più i casi d1 e d2; (2) MEDIO 2: riscrivere il limite 1; (3) BASSO 1 e 2 insieme; (4) BASSO 3, 4 e 5.
- **Decisioni aperte:** quale delle due correzioni per il MEDIO 1.

## 2. `review`, "full review" con `--all-specialists`
`PR type: application`. `Pre-Landing Review: 7 issues (0 critical, 7 informational)` nella scala del brief (nella scala di gstack MEDIO 1 e BASSO 1 sarebbero difetti di comportamento provati). 
`Gate edits: none detected (3 listed, 3 read)`: `gstack-gate-diff` segna 3 pezzi RH-13, gli `# noqa: E402` sugli import dei file Python: non nascondono un guasto. A parte, `jobs.txt` toglie le parti di G1-G2 dalla corsa di Actions: vanno rifatte prima di chiudere G3 (piano, prova 6).
- **Piano contro diff (`plan-completion`):** `Scope Check: REQUIREMENTS MISSING`. Fatti: punti 1-7 di "Come si fa". Prove 2 e 5: in parte (BASSO 4, BASSO 5). Prova 6: il costo per ciclo non è scritto e il rifacimento di tutte le prove di G1-G2 non risulta dai file (BASSO 3). Prove 3 e 4: il codice c'è, i risultati non sono nel documento. Niente fuori dal piano, tranne `comb behind`, che è dichiarato in `RISULTATI-g3.md`.
- **Lista principale:** SQL, LLM, corse su dati, interfaccia: non si applicano. Comandi: liste di argomenti, niente `shell=True`. Tipi nuovi (`comb`, `comb behind`): seguiti nei punti di `genera.py` che li leggono, nessun rilievo.
- **testing:** BASSO 2, BASSO 4, BASSO 5.
- **testing-reliability:** nessun altro rilievo; semi fissi nella prova a caso.
- **maintainability:** BASSO 3 (testo che non corrisponde); limite 1 di `RISULTATI-g3.md` (MEDIO 2).
- **security:** NO FINDINGS (nomi controllati da `NOME_OK` e `RISERVATI`, nessun segreto visto nel diff).
- **performance:** NO FINDINGS con prova; 3 costruzioni in più per il chip e fino a 6 per i gusci, già scritte come limite 4.
- **reliability:** MEDIO 1, BASSO 1.
- **api-contract:** NO FINDINGS: le opzioni di `genera.py` non cambiano; `--senza` vale ancora.
- **data-migration:** NO FINDINGS (non si applica).
- **state-machines:** NO FINDINGS (nessuna macchina di approvazione).
- **targeted (money, gate, auth, secret):** gate: BASSO 2 (una fermata della sonda letta come normale); il resto non si applica.
- **simplification (consiglio):** NO FINDINGS.
- **design:** non si applica (nessuna pagina).
- **codice da condividere (`shared-code-reuse`):** nessuna proposta.
- **cross-cutting e casi limite (`edge-case-audit`):** MEDIO 2, trovato con un banco che scrive gli ingressi al fronte.

**Come sono state seguite le skill.** Tutti gli specialisti li ho percorsi io, uno dopo l'altro, con lo stesso contesto: non sono pareri indipendenti. I casi sono stati fatti prima di leggere `full-workflow.md`, `review-army.md`, `edge-case-audit.md`, `plan-completion.md`, `shared-code-reuse.md` e il resto di `review-sections.md`; dopo averli letti ho aggiunto il confronto piano-diff, la lettura dei gate, lo schema di copertura e il BASSO 5.
**Non fatti:** preambolo, telemetria, domande, registro delle revisioni, correzioni, revisore esterno (esclusi dal compito); ricerca web; `gstack-plan-reality` e `gstack-review-precision` (nessun CRITICO da controllare). `gstack-gate-diff` ha scritto il suo elenco in `/root/.gstack/projects/.../gate-diff/`. Il giro è durato più dei 30 minuti chiesti.
