> **Quarantottesima lettura del giro 12 (31/12/2026): NON pulita per questo lettore.** Rapporto salvato così come l'ha scritto il lettore, sul codice `f0a34d74`. I rilievi sono corretti, o scritti fra i limiti, dopo questa lettura (`CONSEGNA.md`, cause 373-381).

NON PULITO: 0 CRITICO, 1 ALTO, 1 MEDIO, 3 BASSO, 0 AVVISO

# Lettura 48, lettore B (revisore esterno)

| n | voto | in una riga | circuito |
| --- | --- | --- | --- |
| 1 | ALTO | due risposte di Verilator senza avviso: porta con un default su un filo, e un processo che parte da un ALTRO filo fatto di quello | `findings/F1/f1_real.sv`, `f1.sv` |
| 2 | MEDIO | `test_folded.py` si rompe subito sul codice consegnato, e `CONSEGNA.md` dice "0 errori" | (il programma del progetto) |
| 3 | BASSO | un reset scelto da un mux di scan (`scan_mode ? scan_rst_n : rst_n`) viene preso per un clock, se nessuno dice i clock | `findings/d/w1.sv` |
| 4 | BASSO | avviso falso sul default `'1` di un parametro, quando il valore dato e' una scelta fra due numeri larghi | `findings/e/x2b.sv` |
| 5 | BASSO | cicli tutti costanti ma lunghi (piu' di 400.000 passi): ci si ferma dopo 80 s, e il limite non e' nella sezione 3 del piano | `findings/p/st2.sv` |

## 1. ALTO: la porta con un default, vista attraverso la logica

```
module lane(input busy = 1'b1, input [7:0] d, output [7:0] y);  assign y = busy ? d : 8'd0;  endmodule
module t(input [1:0] v, input hold, input [7:0] d, output [7:0] y, output logic [7:0] jobs);
  wire any = |v;
  lane u(.busy(any), .d, .y);
  wire run = any | hold;
  always_ff @(negedge run) jobs <= jobs + 8'd1;   // conta i lavori finiti
endmodule
```

Comandi: `findings/i/run4.sh findings/F1/f1_real.sv findings/F1/tb_real.sv` (Verilator da solo, senza il giudice) e
`FRONT_PLAIN=all python3 -I check.py findings/F1/f1_real.sv t -`.

```
[verilator ]                                  at rest jobs=1 after one job jobs=2
[verilator -O0]                               at rest jobs=0 after one job jobs=1
[verilator -O3]                               at rest jobs=1 after one job jobs=2
[verilator --public-flat-rw -fno-life-post]   at rest jobs=0 after one job jobs=1
f1_real.sv DUE RISPOSTE SENZA AVVISO: DIFFERENZA tick 0: output jobs: ours 0x0, Verilator 0x1 (307 in all)
```

Perche' e' un difetto: il contatore resta diverso per sempre fra il Verilator normale (e -O3) e il nostro circuito, e nessuna riga lo dice. Con `negedge any` al posto di `negedge run` l'avviso c'e'
("variables connected through a port...", `f1_direct.sv`): la regola e' giusta ma guarda un posto solo.

Riga: `netlist.py`, `shared_starts`, `asked = {... for i in g.support(s.node) ...} & made`: prende solo le variabili scritte nel segnale che fa partire il processo, non quelle dietro ai suoi fili.
C'era anche prima delle ultime correzioni (stesso esito con `base/`): le ultime (cause 370 e 371) lo hanno chiuso a meta'.

Quanto e' larga la causa: 216 circuiti generati (`findings/i/g_in1*.sv`: modi di fare il filo x modi di far partire il processo), giudicati tutti con lo stesso codice consegnato:

```
codice consegnato:   {'same': 84, 'unwarned': 24, 'two answers': 108}
con la correzione:   {'same': 84, 'two answers': 132}
```

I 24 senza avviso sono tutti di questa forma (un filo o della logica fra la porta e il processo).

Correzione provata in una copia (`front_fix`): `asked = self.seen_through({... le stesse variabili ...}) & made`. I 24 casi hanno tutti l'avviso, e nessuno degli 84 uguali ne riceve uno di troppo.
Anche `f1.sv` e `f1_real.sv` hanno l'avviso. Non ho rifatto con la correzione i casi noti ne' ChiBench.

## 2. MEDIO: `test_folded.py` non gira piu'

`python3 test_folded.py 5 1` (e con ogni altro seme) da `front/`:

```
  File "execute.py", line 539, in surely
    if self.made[0] != path: ...
AttributeError: 'Runner' object has no attribute 'made'. Did you mean: 'makes'?
```

`self.made` e' nato con l'ultimo commit (`f0a34d74`: 3 volte nel file, 0 in `09727540`). La prova si costruisce un `Runner` a mano (`runner()`) e non ce l'ha. `CONSEGNA.md`, riga 159, dice "sul codice corretto
dopo la quarantasettesima lettura ... `test_folded.py` ...: 0 errori": vero per il commit prima, falso per il codice consegnato, proprio nella parte (`surely`, `makes`) che quel commit ha riscritto. Chi legge crede provata una cosa che non lo e'.
Correzione: `r.made = (None, ())` in `runner()`. Con questa riga (`tools/test_folded_fix.py`) passa: 54.315 scritture e 5.815 letture, tutte giuste. Quindi il codice e' buono: e' la prova che manca.

## 3. BASSO: il reset di scan preso per un clock

`python3 -I tools/ck.py findings/d/w1.sv` stampa `({'rst_n', 'clk', 'scan_mode'}, set())`: tre clock e nessun reset. `check.py w1.sv t -` prova quindi `rst_n` come un clock di periodo 6 e `scan_mode` di periodo 10
(lo scrive fra parentesi quadre). I valori sono uguali a Verilator, anche con `clk=2` dato a mano; ma chi si fida dei clock trovati da soli riceve un circuito con il reset che batte.
Riga: `find_clocks`, ultime righe: `if not clocks & set(found)` guarda solo se fra quei segnali c'e' gia' un clock, non se il PROCESSO ne ha gia' uno. Correzione: in `mixed` mettere solo i segnali dei processi che non hanno un clock fra le altre partenze (`roots` vuoto). Questa correzione non l'ho provata.

## 4. BASSO: avviso falso

`ram #(.INIT(i ? 12'habc : 12'hfff))` con `parameter bit [DW-1:0] INIT = '1`, dentro un `generate for`: esce "a parameter with a type and '1 as its default that is given 1". Nessuno dei due numeri e' 1, e per i = 0 il valore e' proprio il default: niente da avvisare.
Riga: `standard.py`, `defaults`: `value(x) in (1, None)`, dove None vuol dire "non lo so" (dipende dalla `genvar`). Correzione: per un `COND` chiedere il valore dei due rami, come fa gia' `full`. Questa correzione non l'ho provata.

## 5. BASSO: il limite dei passi

`findings/p/st2.sv` (prodotto di due matrici 64x64 di bit, tre cicli costanti): `Stop line 3: too many steps, or a loop whose number of rounds is not constant`, dopo 80 s di processore. A 32x32 si traduce (7,6 s, 6 s di avvisi).
Il limite e' `MAX_STEPS = 400_000` in `execute.py`. La sezione 3 parla solo degli `initial` sopra 131.072 posti. Correzione: scriverlo nel piano, e dire nel messaggio quale delle due cose e' successa.

## Cosa ho verificato / cosa NON ho verificato

**Verificato** (1.382 circuiti in `findings/`, non tutti giudicati; il giudice con `FRONT_PLAIN=all`, cioe' anche contro -O0):

- circa 60 progetti scritti a mano, come li porterebbe un cliente: FIFO normali e fra due clock, arbitri, banchi di registri, ponti di bus, passaggi fra clock, processori, clock spenti da un cancello, unita' di calcolo. Tutti uguali;
- 41 forme comuni piccole: uguali, tranne due fermate gia' dette nel piano (struct non impacchettate);
- due tabelle di circa 200 espressioni, con il valore atteso calcolato a mano dallo standard: giuste;
- circa 30 blocchi grandi in versione piccola: uguali; circa 50 in versione grande, solo tempo e memoria: il peggiore 23 s, tranne quello del punto 5 e la sua variante (`e_rs.sv` con 128 corsie, ferma dopo 22 s);
- 200-270 progetti cambiati a caso (`tools/mut.py`): nessuna differenza senza avviso;
- famiglie generate: j 364 (liste e fronti con segnali fermi), k 138 (porte con default), l 70 (scritture larghe a un posto letto dallo stesso array), m 90 (indici che si muovono in un ciclo), o 90 (valori iniziali dentro un modulo; 10 fermate), i 216 (sopra). Solo in i ci sono casi senza avviso;
- `misread.py` su 3 miei progetti: nessun difetto scusato;
- le prove del progetto `test_bounds.py` (4.000 grafi, seme 2000481: 0 sbagliati), `test_log.py`, `test_values.py`: giuste. `fuzz` dal seme 2.048.000.000, 5 famiglie da 25, fatto con una copia del traduttore con i limiti interni abbassati, poi tolta: uguali;
- Icarus su 21 progetti: stessi valori;
- due numeri dei documenti: 104 famiglie in `scale.py` e 41.162 casi in `known.tsv`: giusti.

**NON verificato:**

- `test_lanes.py` e `test_graph.py`: non finiscono in 60 s, quindi nessun esito;
- l'elenco intero dei casi noti e ChiBench: non rifatti (regola del lavoro);
- circuiti con piu' di 262.144 parole di memoria larghe 128 bit: il giudice supera i 100 s, ho guardato solo la traduzione;
- `es_sch.sv`: uguale nelle prove, ma il solutore ha provato 21 registri su 33;
- le parti di `netlist.py`, `standard.py`, `check.py` e `bench.py` che non ho letto riga per riga.
