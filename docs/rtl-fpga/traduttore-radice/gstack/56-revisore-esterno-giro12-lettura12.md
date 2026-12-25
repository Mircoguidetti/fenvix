> **Dodicesima lettura del giro 12 (25/12/2026): NON pulita.** Rapporto salvato così come l'ha scritto il revisore, sul codice `2f3b5b1d`. **Nessun rilievo è ancora corretto.** Rifatto da chi scrive il codice, con lo stesso esito: 1. Il 2 solo con 1.000 passi (42 s di giudizio). Il 3 ha la stessa causa di F3 del rapporto 55. Circuiti e programmi: `lab/rtl-fpga/traduttore-radice/casi/round12/pass12/reviewer_b/`; correzioni di prova: `.../pass12/proposed/reviewer_b.diff`.

NON PULITO — CRITICO 0, ALTO 2, MEDIO 1, BASSO 0

Revisore B, dodicesima lettura del giro 12. Commit letto: `2f3b5b1d` (diff nuovo `13de50bb..HEAD`).

| N. | Voto | Cosa | Nato con l'ultima correzione? |
| --- | --- | --- | --- |
| 1 | ALTO | Due calcoli uguali (due copie dello stesso modulo, due uscite con la stessa formula): Verilator ne tiene uno e copia il risultato. L'avviso di `cxx.py` parla solo della prima variabile. Le altre hanno due risposte di Verilator e nessun avviso le riguarda: il giudice dice `unwarned` | con due istanze sì (prima era `two answers`), con due `assign` c'era già |
| 2 | ALTO | Una divisione fra due registri con dietro una linea di ritardo: il conto nuovo `always_equal` cresce col quadrato. 7 righe di Verilog, 2.000 passi: 48 s di avvisi (prima 0,3) e 238 s di giudizio | sì, tutto |
| 3 | MEDIO | Fermata falsa su codice comune: una `function` normale con un contatore, chiamata sotto un `if` e da un altro processo, se in un punto qualsiasi del chip c'è un riporto a catena. Non è nella sezione 3 del piano | no, ma la funzione nuova `private()` doveva toglierla e la copre a metà |

Nessun valore sbagliato in silenzio trovato. Le correzioni proposte (3 righe in tutto) sono provate qui sui circuiti dei rilievi, non sui casi noti: `findings/proposed_fixes.diff`.

## 1. ALTO: l'avviso si ferma alla prima delle copie

Circuito `findings/f1/lockstep.sv`: due copie della stessa unità sugli stessi ingressi, come in una coppia "lockstep".

```verilog
module shifter(input [31:0] a, lim, input [4:0] n, input [1:0] k, output [31:0] mask);
  wire [31:0] full = ~(a < lim);
  assign mask = (full >> n) >> k;
endmodule
// u0 -> m0, u1 -> m1, stessi ingressi; q <= m1
```

`FRONT_PLAIN=all python3 -I check.py lockstep.sv lockstep - clk=2`:

```
HEAD:      DUE RISPOSTE SENZA AVVISO: output m0: ours 0x1f, Verilator 0xffffffff / output m1: ours 0x1f, Verilator 0xffffffff / output q: ... (883 in all; NOTE line 4: a negative `int` in the C++ of Verilator...)
13de50bb:  VERILATOR HA DUE RISPOSTE: stesso testo
```

Con un programma C++ mio (`findings/f1/main.cpp`; a=9, lim=3, n=16, k=2): normale e `-O3` danno `ffffffff`, `-O0` e `--public-flat-rw` danno `00003fff`. Giusto è `00003fff`: per lo standard `~(a<lim)` è su 32 bit e `>>` mette zeri. Il nostro valore è giusto; manca l'avviso.

Altri circuiti con lo stesso esito (`findings/b7/`): `v_two` (`assign x=E; assign y=E;`), `v_two2`, `v_arr` (due elementi di un array), `v_st` (due campi di uno struct), `v_ffwire` (due fili), `v_inst`. In `v_two` l'avviso dice "line 4", ma è sbagliata anche `y`, a riga 5: chi legge l'avviso non lo sa.

Stessa causa, effetto opposto: quando sbagliano tutti i modelli (`findings/b6/u_two`, `u_two2`, `u_fn`, `u_swap`, `u_ffwire`) il giudice dice `different` dove il nostro valore è giusto; con la correzione dice `no witness` (rifatti 4 su 5, senza `u_two2`).

**Dove.** `cxx.py`, `Reader.reads`, riga con `if y["type"] == "VARREF" and "__V" in y["name"]`: il valore sbagliato si segue solo attraverso le variabili inventate da Verilator. Nel C++ del cliente c'è `y = x;`, con `x` della sorgente: lì il filo si perde. In `netlist.py`, `remarks`, la forma nuova `about or written(...)` ha tolto le variabili della riga che prima coprivano le due istanze.

**Correzione provata.** Togliere `and "__V" in y["name"]`. I 15 circuiti di `b7` diventano tutti `two answers`.

## 2. ALTO: il controllo nuovo dei registri uguali costa col quadrato

Circuito `findings/f4/delay2000.sv`: due segnali, 2.000 registri di ritardo ciascuno, poi `q <= a[1999] / b[1999];`. Una sola divisione.

| Passi | Avvisi, `13de50bb` | Avvisi, HEAD | Giudizio intero, HEAD |
| --- | --- | --- | --- |
| 1.000 | 0,2 s | 10,8 s | 46 s |
| 2.000 | 0,3 s | 48,5 s | 238 s (passa i 100 s, viene rifatto con 400) |
| 3.000 | 0,2 s | 109,2 s | non misurato |

Tempi di `tools/tm.py` (HEAD) e `tools/tmo.py` (prima), con la macchina usata anche da altri. Con 128 canali da 32 passi e una divisione per canale (`dv_128_32.sv`): 175 s contro 49 s; le due misure in parte girate insieme.

**Dove.** `netlist.py`, `always_equal`: a ogni giro rifà il conto di tutti i registri per separare un solo passo della catena, quindi giri × registri. In più `check.py` rifà `remarks()` da capo a ogni `notes()` ed `explained()`.

**Correzione.** Provata: in `remarks` guardare prima `self.tree.gone(x)` (costa quasi niente) e chiamare `always_equal` solo se in qualche modello la divisione è sparita. `delay2000` scende a 0,1 s di avvisi e 8 s di giudizio; `d_regs` (due registri uguali) ha ancora il suo avviso. **Non basta** quando la stessa riga è molte divisioni (`generate`): lì `gone` non sa quale manca, e `dv_64_32` resta a 33 s. Per quello serve rifare a ogni giro solo i registri che leggono qualcosa di cambiato, e tenere da parte il risultato di `remarks()` (non provato).

## 3. MEDIO: fermata falsa su una `function` con un contatore

Circuito `findings/f3/chip.sv`, top `chip2`: un sommatore a riporto (`c[g+1] = ... c[g] ...`) e, in un altro modulo che non lo tocca:

```verilog
function [7:0] crc8(input [7:0] p); integer j; begin crc8 = p; for (j = 0; j < 8; j = j + 1) ... end endfunction
always @* begin next = d; if (sel) next = crc8(crc ^ d); end
always @(posedge clk) if (clr) crc <= 8'hff; else crc <= crc8(crc ^ d);
```

```
chip2:                    FERMATO: chip2.u1.crc8__Vstatic__j: written both on a clock edge and by a combinational process
old2 (senza sommatore):   0 differenze
```

Con due processi di logica (`r1.sv`, `r1` e `r4`) il messaggio è `bits 0 to 31 are driven by 2 processes`. Succede uguale con `13de50bb`. È codice legale: `j` è scritto prima di ogni lettura, il suo valore vecchio non serve a nessuno. Il messaggio nomina una variabile che nella sorgente non c'è e non parla di anelli. La sezione 3 non elenca questa forma.

**Dove.** `netlist.py`, `private()`: chiede che la variabile sia di un processo solo (`self.by_variable.get(v) != [p]`), ma il contatore di una funzione non `automatic` è di tutti i processi che la chiamano.

**Correzione provata.** Togliere quella condizione e tenere solo "nessuno la legge prima di scriverla": `chip2` e `r1`...`r5` si traducono con 0 differenze. Va rifatta sui casi noti: qui non l'ho fatto.

## Cosa ho verificato / cosa NON ho verificato

**Verificato** (tutto con `FRONT_PLAIN=all`, quindi anche contro `-O0`), circa 750 circuiti giudicati:

- circa 250 scritti a mano (`findings/b1`-`b9`, `f1`-`f4`, `perf`): FIFO anche a due clock, arbitri, APB con interfacce, AXI-lite, registri con byte enable, un RISC-V a 5 stadi, porte di clock, CDC, DDR, AES, SHA-256, ChaCha, Keccak, CRC, 8b/10b, somma, prodotto e divisione, FIR, cache, CAM, ROB, PLIC, crossbar 16x16, array sistolico; 65 costrutti del linguaggio, uno per file; 38 forme di `x / x`;
- circa 500 a caso, da tre generatori miei: `tools/g1.py` (struct, intervalli rovesciati, array, funzioni; circa 200, con la variante grande `g1b.py`), `g2.py` (116 circuiti da 14 espressioni strette ciascuno; 7 rifiutati da Verilator), `g3.py` (Verilog vecchio stile, due clock; 360). Nessuno `different`, `unwarned` o guasto. `g1` ha usato anche semi fuori dall'intervallo indicato (1-400 e da 1000): i generatori sono miei, quindi non si sovrappongono ad altri;
- `g2` e `g3` sono girati con la correzione del rilievo 1 già messa, il secondo lotto di `g3` anche con quella del rilievo 3: su quei due punti non provano il codice così com'è;
- tempi: un chip di 43 blocchi (741 registri, 24.737 operazioni) si giudica in 79 s, di cui traduzione 3 s e avvisi 7 s; 28 blocchi comuni da soli fra 2 e 13 s. Un ventinovesimo, una rete 4x4 di router, si ferma per un anello di logica vero nella sua struttura (forma già elencata);
- la strada nuova di `bench.py` che compila i file uno per uno: forzata con `LARGE_SOURCE = 0` su 16 circuiti, stessi esiti.

**NON verificato:**
- le tre correzioni sui casi noti e sulle prove lunghe del progetto (girano altrove);
- i generatori del progetto e `mutants.py`: ho usato solo i miei;
- la compilazione a pezzi di `bench.py` su un circuito che supera davvero i 4 MB di C++;
- la copia protetta della libreria (`guarded.py`) e i conti a mano (`by_hand.py`): non rifatti;
- le fermate `made with = by a clocked process and read by another one` uscite con due clock (19 in `g3`): ne ho ridotta una sola, è una gara vera fra due clock. Le altre non le ho guardate.
