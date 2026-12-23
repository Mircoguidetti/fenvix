# gstack `review`, prova mirata, giro 5 (23/12/2026)

Skill gstack `review`, modalità "full review" con `--all-specialists`, eseguita a mano da un'altra istanza di Claude
(gstack non è installato: letti `/tmp/gstack/review/SKILL.md`, `sections/*.md`, `checklist.md`, `specialists/*.md`
e applicati qui). Ramo `claude/agenti`, HEAD 1344ff69. Correzione: `docs/rtl-fpga/n5-clock/correzione-prova-mirata.patch`
applicata con `git apply` a una copia di `git archive HEAD lab/rtl-fpga` (`/tmp/r65/fixmio`); i 3 file sono identici
byte per byte a quelli di `/tmp/pm/fix` (`cmp`). Albero del ramo senza correzione: `/tmp/r65/ramo`.

Banco per ogni caso: `/tmp/r65/prova.sh ALBERO FILE TOP RESET CLOCK` = il corpo Python di `misura_prova_mirata.sh`
copiato così com'è (`prova2.prepara` + `prova2.corsa`, semi 3 e 5, modi v2 e v0, 200 tick attivi, `@SELF@`
sostituito), dopo `source /home/claude/strumenti/ambiente.sh`.

## Cosa ha verificato / cosa NON ha verificato

Verificato (MISURATO):
- Con la correzione, 2 design che il convertitore accetta e che danno un valore diverso da Verilator (rilievi C1 e
  C2). Tutti e due sbagliano anche nel ramo.
- `misura_prova_mirata.sh` rifatto da me sui due alberi (31 casi ciascuno): testo uguale (primi 150 caratteri di ogni
  riga, `diff`) alle due parti di `prova-divisore/controesempi/risultato_prova_mirata.txt`.
- `fuzz/risultato_prova_mirata.sh` rifatto dagli esiti salvati: uguale byte per byte a `fuzz/risultato_prova_mirata.txt`.
- I numeri di PROVA-MIRATA.md che ho controllato tornano con quel file: mem 673/327/0, firmem 168/32/0 (64 firmem,
  104 registro-array), vicine 290/710/0, bersaglio 56/244/0, bersaglio2 37/163/0; prima (c4d21662) 1 + 2 DIVERSI;
  fermate di troppo 26 V3, 2 V1, 8 B1; 43 B2 da fermato a uguale; fix 1000+300+300+100+200 = 1900 casi con 0
  DIVERSI; fix3 e fix4 80/120, 132/68, 66/134 e 0 esiti cambiati; motivi di fermata 130 e 86 in `mem`.
- "i 20 file dei revisori che danno un valore sbagliato": 18 file con DIFFERENZA nel ramo + 2 con la correzione del
  giro 3 (`pm_nome_escape_punto.v`, `pm_pezzo_costante_line_da_argomento.v`) = 20, torna.
- `test_converti2.py` con la correzione: "68 su 68 come atteso".
- Forme vicine provate senza trovare errori: array 2-D piccolo con un elemento costante (fermato); memoria scritta da
  un task (fermata); variabile di un `package` con nome uguale alla memoria (`sm::zz`, resta un segnale globale,
  fermato); scrittura gerarchica verso il basso (`sm.zz`, resta un processo, non diventa registro); nomi dei blocchi
  generate senza nome (`genblk2`: stesso nome nei due strumenti, il registro tolto si ferma); due blocchi che
  scrivono una memoria e un'altra memoria `big_0` (accettata da `mlir_da_verilog`, poi fermata da D5); macro che
  scrive un pezzo di registro (il registro non viene contato per la memoria).

NON verificato:
- Le corse a caso non le ho rifatte (solo i conti dagli esiti salvati).
- PicoRV32, test della fase 1, Q5, prova U5 con la correzione: non rifatti.
- Domanda (2): non ho trovato design giusti che il ramo accettava uguali a Verilator e che la correzione ferma senza
  che il documento lo dica. Ho guardato le fermate nuove nel codice (`ambigui`, `_nomi_doppi`, `_varianti`,
  `righe_contate_diverse`, `_inclusioni_lette`, `direttiva_costruita`) e ognuna è scritta nella sezione 4 o fra i NON
  verificati; non ho fatto una ricerca a caso.
- Revisore esterno di gstack (Codex): non installato (`CODEX_MODE: not_installed`); il revisore esterno lo lancia
  chi ha chiesto questa revisione. Gate scan, learnings e `gstack-review-precision`: i programmi di gstack non ci sono
  (non installato), fatti a mano.

## Rilievi

PR type: mixed (Python + documenti). Specialisti applicati a mano (testing, maintainability, security, performance,
reliability, simplification, cross-cutting; data-migration, api-contract, state-machines: non applicabili, nessun
file di quel tipo). Edge-case audit fatto in linea.

### C1 — CRITICO (anche nel ramo): la regola "un registro per elemento" si inganna con `` `line ``

La correzione toglie le "posizioni sicure" solo alla regola nuova (pezzi di bit, `_diviso_per_intero` dopo la prima
riga). La prima riga di `_diviso_per_intero` (la regola del ramo: tanti registri senza nome sul nome della memoria
quanti sono gli elementi, larghi quanto l'elemento) vale anche con `` `line ``:

```python
    if [w for w, _t in registri] == [larghezza] * (a.get("elementi") or -1):
        return True
    if not posizioni_sicure or not larghezza or not indici or basso is None:
```

I registri si attribuiscono alla memoria leggendo il nome nel file alla posizione data da circt-verilog
(`_elementi_per_nome` → `_nome_da_loc`). Con un `` `line `` la posizione di un registro di un'altra variabile cade su
una riga dove a quella colonna c'è scritto `sm[0]`, e quel registro conta come un elemento di `sm`. Così un elemento
sostituito da una costante (`sm[1] <= 4'd5`) è "coperto" dal pezzo `zz[7:4]` di un'altra variabile.

File (`/tmp/r65/casi/r65_conta_line.v`; `zz[7:4]` è alla colonna 40 come `sm[0]` alla riga 4):

```verilog
module q(input clka, input we, input [3:0] a, input [7:0] b, output [7:0] o0, output [7:0] o1);
  reg [3:0] sm [0:1];
  reg [7:0] zz = 8'd0;
  always @(posedge clka) if (we) begin sm[0] <= a; sm[1] <= 4'd5; end
  always @(posedge clka) begin
    zz[3:0] <= b[3:0];
`line 4 "@SELF@" 0
                                       zz[7:4] <= b[7:4];
`line 9 "@SELF@" 0
  end
  assign o0 = {sm[1], sm[0]};
  assign o1 = zz;
endmodule
```

Comando: `/tmp/r65/prova.sh ALBERO /tmp/r65/casi/r65_conta_line.v q - clka=2`. Risultato, uguale con la correzione
(`fixmio`) e nel ramo (`ramo`):

```
  seme 3 modo v2: DIFFERENZA: tick attivo 0 (tick base 0): uscita o0 diversa: interprete 0x50, verilator 0x0
  seme 3 modo v0: DIFFERENZA: tick attivo 0 (tick base 0): uscita o0 diversa: interprete 0x50, verilator 0x0
  seme 5 modo v2: DIFFERENZA: tick attivo 0 (tick base 0): uscita o0 diversa: interprete 0x50, verilator 0x0
  seme 5 modo v0: DIFFERENZA: tick attivo 0 (tick base 0): uscita o0 diversa: interprete 0x50, verilator 0x0
```

Registri contati (spia su `_elementi_per_nome`, `/tmp/r65/spia.py`):
`con la correzione: {'sm': [(4, 'sm[0]'), (4, 'sm[0] <')], 'zz': [(4, 'zz[3:0]')]}` → ACCETTATO;
`ramo: {'sm': [4, 4], 'zz': [4]}` → ACCETTATO. Il secondo registro di `sm` è quello di `zz[7:4]`.
Prova di controllo: lo stesso file senza le due righe `` `line `` (`r65_conta_senza_line.v`) si ferma in tutti e due
gli alberi ("memoria senza valore iniziale che circt-verilog non tiene come memoria: q.sm").

Correzione possibile: senza posizioni sicure (`_posizioni_sicure` falso) anche la regola "un registro per elemento"
deve fermare l'array diviso in registri (fermata di troppo da scrivere).

### C2 — CRITICO (anche nel ramo): `` `line `` da una macro con un argomento di default che contiene `)` non si vede

`direttiva_costruita` legge i parametri di una macro con `` `define[ \t]+NOME\(([^)]*)\) ``: si ferma alla prima `)`.
Con un parametro di default fra parentesi (`` `define LA(z=(0), d) `d 13 "f" 0 ``) i parametri letti sono solo
`z=(0`, il parametro `d` non c'è e il `` `d `` del corpo non viene visto. È la stessa forma di
`pm_d6_line_da_argomento.v` (giro 4), con le due macro cambiate così.

```
$ python3 -I -c "... C.direttiva_costruita(open('r65_d6_line_argomento_default.v').read())"
direttiva_costruita: False
```

`verilator -E` esegue la direttiva (stampa `` `line 13 "/tmp/x.v" 0 `` e `` `line 5 "/tmp/x.v" 0 ``).

File (`/tmp/r65/casi/r65_d6_line_argomento_default.v`):

```verilog
`define LA(z=(0), d) `d 13 "@SELF@" 0
`define LB(z=(0), d) `d 5 "@SELF@" 0
module s(input clk, input rst_n, input [3:0] x, output [3:0] o);
`LA(,line)
  reg [3:0] k = 4'd0;
`LB(,line)
  always @(posedge clk or negedge rst_n) if (!rst_n) k <= 4'd0; else k <= x;
  assign o = k;
endmodule
module q(input clk, input rst_n, input [3:0] x, output [3:0] o0, output [3:0] o1);
  wire rst = ~rst_n;
`ifdef VERILATOR
  reg [3:0] k = 4'd0;
`else
  reg [3:0] k = 4'd0;
`endif
  always @(posedge clk or posedge rst) if (rst) k <= 4'd5; else k <= k + x;
  s u(.clk(clk), .rst_n(rst_n), .x(x), .o(o1));
  assign o0 = k;
endmodule
```

I due rami dell'`` `ifdef VERILATOR `` sono uguali (stesso circuito): non è il limite già scritto. Comando:
`/tmp/r65/prova.sh ALBERO /tmp/r65/casi/r65_d6_line_argomento_default.v q rst_n clk=2`. Risultato, uguale con la
correzione e nel ramo:

```
  seme 3 modo v2: DIFFERENZA: tick attivo 0 (tick base 0): uscita o0 diversa: interprete 0x0, verilator 0x5
  seme 3 modo v0: DIFFERENZA: tick attivo 0 (tick base 0): uscita o0 diversa: interprete 0x0, verilator 0x5
  seme 5 modo v2: DIFFERENZA: tick attivo 0 (tick base 0): uscita o0 diversa: interprete 0x0, verilator 0x5
  seme 5 modo v0: DIFFERENZA: tick attivo 0 (tick base 0): uscita o0 diversa: interprete 0x0, verilator 0x5
```

Con la macro del giro 4 (`` `define LA(d) `d ... ``) la correzione si ferma (`pm_d6_line_da_argomento.v`, "fermato"
nel file dei risultati e nella mia corsa). La stessa funzione decide anche `_posizioni_sicure`.

Correzione possibile: non leggere a mano i parametri delle macro; per esempio fermare (per D2/D6 e per le posizioni
sicure) ogni `` ` `` seguito da un nome che non è una direttiva o una macro definita senza argomenti, o confrontare
il testo di `circt-verilog -E`/`verilator -E` cercando `` `line `` nel testo espanso.

### B1 — BASSO: PROVA-MIRATA.md, sezione 1, numero dei casi scritti a mano non aggiornato

Riga 104-105: "24 casi scritti a mano (7 della prima corsa; gli altri 17 sono 15 controesempi dei revisori dei giri
1-3 e 2 casi giusti vicini)". La lista di `misura_prova_mirata.sh` ha 31 casi (comando: le righe fra `<<'LISTA'` e
`LISTA` → 31): il giro 4 ne ha aggiunti 7 (5 controesempi e 2 casi giusti), e la tabella 3.3 li elenca.

## Pre-Landing Review

```
Pre-Landing Review: 3 issues (2 critical, 1 informational)
[CRITICAL] (confidence: 10/10) lab/rtl-fpga/fase1/fnxir/converti.py (_diviso_per_intero, prima riga; nel ramo
  memorie_tolte) - un registro di un'altra variabile spostato con `line conta come elemento: elemento costante accettato
[CRITICAL] (confidence: 10/10) lab/rtl-fpga/fase1/fnxir/converti.py (direttiva_costruita, regex dei parametri)
  - macro con parametro di default fra parentesi: `line costruito non visto, D6 aggirato
[INFORMATIONAL] (confidence: 9/10) docs/rtl-fpga/n5-clock/PROVA-MIRATA.md:104 - 24 casi invece di 31
Gate edits: none: nessun test, CI o soglia cambiati in questo giro (gate scan di gstack non disponibile, letto a mano)
EDGE-CASE AUDIT (inline): C1, C2 (sopra)
Codex: not_installed; outside coverage unavailable
```

## Esito

**Non pulito**: 2 CRITICI provati (C1, C2; tutti e due anche nel convertitore del ramo), 0 ALTI, 0 MEDI, 1 BASSO.
Domanda (1): sì, 2 design. Domanda (2): nessuno trovato. Domanda (3): i numeri tornano; una frase non aggiornata (B1).
