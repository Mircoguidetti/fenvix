# Revisore esterno, giro 4: `PROVA-DIVISORE.md` (18/12/2026)

Revisore: istanza di Claude nuova, solo i file e la domanda. Ramo `claude/agenti`, commit `a2727f4`. Ho letto
`docs/rtl-fpga/n5-clock/PROVA-DIVISORE.md` e tutta `lab/rtl-fpga/n5-clock/prova-divisore/`; per controllare alcune
frasi ho guardato anche `fase1/fnxir/converti.py` (Q5, r. 310-338), `controllo-piano/CONTROLLO.md` (N5) e
`contratti/FNX-IR.md` §5. Non ho letto gli altri file di `gstack/` (una ricerca con grep di `bbb60a4` ha mostrato
una riga di `04-...giro2.md`, nient'altro). Tutto compilato in `/tmp/rev4`, nessun file del repo cambiato tranne
questo. Strumenti: `source /home/claude/strumenti/ambiente.sh`, Verilator 5.054, CIRCT 1.165.

## Esito: **non pulito** (0 critici, 1 alto, 1 medio, 1 basso)

## Cosa ho rifatto e torna (MISURATO da me)

| Frase del documento | Etichetta nel doc | Mio risultato |
|---|---|---|
| `div.v`, Verilator: V 9.954 / 9.966 / 9.946, N 0, c 0 | MISURATO | uguale (`prova.py`, semi 5/11/23) |
| `div.v`, arcilator: V 0, N 9.954 / 9.966 / 9.946 | RIPORTATO | uguale (arcilator → `llc` → banco C uguale a `banco.cpp`, stesso `prova.py`) |
| `div_bloccante.v`, Verilator: V 0, N 9.954 / 9.966 / 9.946 | MISURATO | uguale |
| MLIR uguale per `<=` e `=` | RIPORTATO | uguale (`circt-verilog`, e anche `--ir-hw --mlir-print-debuginfo` come il convertitore: diverso solo nelle posizioni `loc`); uguale anche `rsC.v` contro la sua copia con `<=` |
| `rs.v`: 1 differenza al ciclo 0, 492 cambi, 5.267 cicli con r2 alto | MISURATO | uguale; provati anche semi 11, 23, 99: sempre 1 sola differenza, al ciclo 0 |
| `g.v`: 1.904 / 1.146 / 1.505 | MISURATO | uguale |
| `rsC.v`: 4.973 / 5.578 / 4.913; con `<=` 0 | MISURATO | uguale; con `<=` 0 / 0 / 0 |
| `rsD.v`: 5.199 / 5.795 / 5.162 | RIPORTATO | uguale (`controesempi/prova_rs0.py`) |
| `rp.v`: 1.409 / 1.214 / 1.797 | RIPORTATO | uguale (modello S8c-bis composto scritto da me: `s` resettato dalla porta, `x` resettato da `s`) |
| sincronizzatore classico (asserzione dalla porta): 0 | RIPORTATO | 0 / 0 / 0 su semi 7/11/23 (mio `cl.v`: r1, r2 a 1 con `arst`, poi 0 che scorre) |
| convertitore ferma `div.v` con "clock generato" | MISURATO | uguale, stesso messaggio; ferma anche `div_bloccante.v` e 5 varianti mie (clock da filo, da `always @*`, `clk & dv`, `~clk`, `negedge clk`) |
| convertitore ferma `g.v`, `rsC.v`, `rsD.v`, `rp.v` per S8c-bis | MISURATO / RIPORTATO | tutti e quattro fermati con il messaggio S8c-bis (e anche `rs.v`) |
| `q.v`, `q2.v`, `qf.v` accettati, 5.061 / 5.092 / 5.006 | MISURATO | uguale |
| PicoRV32, forma stretta: 0 casi | RIPORTATO | 0: con l'albero `--json-only` di Verilator, ogni modulo di `picorv32.v` come top (parametri di default), le variabili scritte con `=` in un blocco con fronte (`next_irq_pending`, `current_pc`, `set_mem_do_*`, due `__Vconcswap`) non sono nominate fuori dal loro blocco |

Le decisioni per la v1 seguono dai dati: (a) clock generati fermati: il risultato cambia con `<=`/`=` e col
simulatore (Verilator N, arcilator V) e il MLIR è lo stesso, quindi il convertitore non può scegliere; (b) reset
asincrono da registro fuori dalla v1: quattro controesempi rifatti da me, tutti con differenze, e il convertitore
di oggi li ferma tutti. La soluzione per Q5 è scritta come "non ancora provata", con prove da fare e piano B: onesto.

## Rilievi

### 1. ALTO: quinto buco di Q5 (scrittura dentro una funzione), non nella tabella e non coperto dalla soluzione proposta

La tabella del buco elenca solo modi in cui la **lettura** esce dal blocco (filo, `always @*`, funzione, porta). Ma
anche la **scrittura** può uscire dal blocco: `r2 = r1` dentro una `function void` chiamata dal blocco con fronte.
Il convertitore di oggi lo accetta senza errore e il risultato è sbagliato in silenzio (contro FNX-IR §5).

File `/tmp/rev4/qvf.v` (uguale a `q.v`, ma senza filo: legge `r2` direttamente un altro blocco):

```
module q(input clk, input a, output y_o, output r_o);
  reg r1 = 1'b0, r2 = 1'b0, y = 1'b0;
  function automatic void scrivi(); r2 = r1; endfunction
  always @(posedge clk) r1 <= a;
  always @(posedge clk) scrivi();
  always @(posedge clk) y <= r2;
  assign y_o = y; assign r_o = r2;
endmodule
```

```
verilator --cc --exe --build -O2 -Wno-fatal --prefix Vq --top-module q -Mdir qvf qvf.v .../controesempi/banco_q.cpp -o sim
python3 -I lab/rtl-fpga/fase1/fnxir/converti.py verilog qvf.v --top q -o qvf.fnx   -> nessun errore
python3 -I .../controesempi/prova_q.py qvf/sim qvf.fnx 7|11|23
  seme 7: differenze 5061   seme 11: 5092   seme 23: 5006
```

Controprova: la stessa cosa scritta direttamente nel blocco (`always @(posedge clk) r2 = r1;`, `/tmp/rev4/qdir.v`)
è fermata da Q5. Con un `task` invece della funzione il convertitore si ferma (`llhd.prb` sconosciuta, J2).
Motivo nel codice: `bloccanti_letti_da_altri_blocchi` (converti.py r. 322-326) cerca gli `ASSIGN` solo dentro
`stmtsp` del blocco; il corpo della funzione è un nodo a parte.

Perché è ALTO per il documento: la soluzione "una variabile scritta con `=` in un blocco con fronte si accetta solo
se non è nominata fuori dal suo blocco" parte dal riconoscere la scrittura nel blocco; se la scrittura si cerca nei
corpi dei blocchi (come fa oggi Q5), `qvf.v` passa anche dopo la correzione, e i test previsti "su questi quattro
file" non lo vedono. Correzione: aggiungere `qvf.v` alla tabella e scrivere nella regola che contano anche le
scritture fatte da funzioni chiamate dal blocco (o fermare le funzioni che scrivono variabili del modulo).

### 2. MEDIO: `controesempi/qc.v` non è il caso "porta di un sotto-modulo"

Il documento dice che `qc.v` è il caso in cui `r2` esce "da una porta di un sotto-modulo". Il file invece è:
`reg t; always @* t = r2; always @(posedge clk) y <= t;`, cioè di nuovo il caso `always @*` di `q2.v` (nessun
sotto-modulo). Quindi il programma salvato non misura quello che il documento dice, e i "test su questi quattro
file" non proverebbero la forma "porta".

La frase in sé è vera: ho scritto due versioni con un vero sotto-modulo (`/tmp/rev4/qsub.v`: `pass1 u(.i(r2),
.o(t))` con `assign o = i`; `/tmp/rev4/qsub2.v`: il registro `y` dentro il sotto-modulo `reader`). Il convertitore
le accetta tutte e due; differenze 5.061 / 5.092 / 5.006 (semi 7/11/23) per entrambe. Correzione: sostituire
`qc.v` con un vero sotto-modulo e togliere RIPORTATO (ora si può misurare anche il seme 23).

### 3. BASSO: righe di `CONTROLLO.md` sbagliate di una

Il documento cita `CONTROLLO.md` "r. 283-284" per "legge il valore nuovo secondo SystemVerilog" e "STIMATO dalla
regola dello standard, non provato con Verilator". Nel file di oggi sono alle righe 284 e 285 (`sed -n 283,285p`).

## Cose che non ho verificato

- Il testo dello standard (bozza Accellera, arXiv 2502.19348 §5.1.4): non l'ho letto. Il ragionamento (gli
  aggiornamenti NBA passano nella regione attiva e il processo svegliato da `dv` può girare prima o dopo
  l'aggiornamento di `a`) è coerente con i due simulatori che danno risultati diversi, ma è un mio giudizio.
- Gli orari della sezione "Durata".
- PicoRV32 con parametri diversi dai default (per esempio `ENABLE_MUL=1`): i moduli `pcpi_*` li ho provati da soli
  come top, 0 casi.
