> **Undicesima lettura del giro 12 (25/12/2026): NON pulita.** Rapporto salvato così come l'ha scritto il revisore, sul codice `13de50bb`. Ogni rilievo alto è stato rifatto da chi scrive il codice, ed era vero. F1 corretto con la stessa regola di A1. F2 corretto: un avviso di `cxx.py` vale per le variabili che nomina, non per la riga. F3-F8 corretti; gli 82 circuiti che mancavano dai casi noti ora ci sono (89 righe, alcune erano lo stesso circuito).

NON PULITO: 0 CRITICO, 2 ALTO, 5 MEDIO, 1 BASSO

Lettore trasversale (C), undicesima lettura del giro 12. Codice letto: `13de50bb`. Metodo: `review/specialists/cross-cutting.md` di gstack. Tutto è in `/tmp/rev_g12p11_c`.

| n. | voto | cosa | dove | nato con l'ultima modifica? |
|---|---|---|---|---|
| F1 | **ALTO** | Numero più piccolo diviso -1, modulo usato due volte con due larghezze: una copia diventa tabella e l'altra no. Il cliente vede `0x80000000`, noi 0, **nessun avviso**. Stesso buco nell'avviso su `d / d` (solo `-O0`) | `front/tree.py:173` (`tabled`), `tree.py:99-103` (`itself`) | **sì** (`tabled`): F1 della decima lettura è chiuso a metà |
| F2 | **ALTO** | Il giudice scusa una differenza vera e senza avviso ("due risposte" invece di "senza avviso") se nel circuito c'è un avviso di `cxx.py` su altro: una `$display`, un'asserzione, o un'altra uscita scritta sulla stessa riga | `front/netlist.py:197` | no: la decima lettura l'ha corretto per "no witness", non per il suo gemello `explained` |
| F3 | MEDIO | `exam.py` non conosce la regola nuova: con dei "no witness" esce con 0 (tutto bene), e se il modulo è una copia lo perde del tutto. È il programma dell'esame, che si apre una volta sola | `front/exam.py:12, 27, 39` | **sì**: corretto in `check.FAILED`, non qui |
| F4 | MEDIO | I casi noti non coprono quello che i documenti dicono: girano senza `-O0`, quindi 8 circuiti della corsa 12 passano anche con il codice di prima della correzione; altri 89 circuiti segnalati dalle corse 5-8 non sono nell'elenco | `github/corsa.txt:2-4`, `casi/known.tsv`, `CONSEGNA.md` (riga della quattordicesima corsa) | in parte |
| F5 | MEDIO | Valori che il C++ non definisce, senza un avviso loro: se c'è anche una differenza già spiegata non si guardano più | `front/check.py:167-170` | **sì**: F4 della decima lettura è chiuso a metà |
| F6 | MEDIO | I 17 casi "written over" passano anche se l'avviso sparisce | `front/known.py:24-26` | **sì** |
| F7 | MEDIO | `corsa_intera.txt` dice "all seeds new": 13 righe riusano i semi della corsa 12, 23.000 circuiti già visti | `github/corsa_intera.txt:2` | no |
| F8 | BASSO | `covered.py` non guarda `cxx.py`; `LEGGIMI.md` dice 79 generatori (sono 84) e non nomina `guarded.py` e `by_hand.py`; `bad.sh` non stampa i "no witness" | vari | in parte |

Nessun valore sbagliato in silenzio che sia diverso da **tutte** le versioni di Verilator.

Comandi: `tools/j.sh NOME...` lancia `check.py` su `findings/NOME.sv` con `clk=2`; `T=cartella` usa una copia del codice.

## F1 — ALTO: l'avviso cercato per posto nel testo, quando lo stesso posto è due circuiti

`findings/t1.sv`:

```verilog
module unit #(parameter W = 4) (input signed [W-1:0] a, input signed [W-1:0] b, input [1:0] op, output logic signed [31:0] y);
  always_comb case (op)
    0: y = $signed({a, {(32-W){1'b0}}}) / 32'(b);
    1: y = 32'(a) * 32'(b) + 32'sd5;
    2: y = (a > b) ? 32'(a) - 32'(b) : 32'(b) - 32'(a);
    default: y = {{(32-W){1'b0}}, a ^ b} | 32'h100;
  endcase
endmodule
module t1(input clk, input signed [3:0] a, b, input signed [11:0] c, d, input [1:0] op, output logic signed [31:0] y, z);
  unit #(4) small_one(.a(a), .b(b), .op(op), .y(y));
  unit #(12) large_one(.a(c), .b(d), .op(op), .y(z));
endmodule
```

`tools/j.sh t1 t1a` (`t1a` ha solo la copia piccola):

```
t1.sv  DUE RISPOSTE SENZA AVVISO: DIFFERENZA tick 125: output y: ours 0x0, Verilator 0x80000000 (1 in all)
t1a.sv VERILATOR HA DUE RISPOSTE: ... NOTE the smallest number divided by -1 in a process that Verilator turns into a table ...: line 3
```

Con un programma mio, senza codice del progetto (`tools/vers.sh findings/t1.sv t1 -DBIG`, a=-8, b=-1, op=0):

```
[] y=80000000   [-O0] y=00000000   [-O3] y=80000000   [--public-flat-rw] y=80000000   [-fno-table] y=00000000
```

**Il valore giusto.** -2^31 / -1 = 2^31, in 32 bit `0x80000000`. Il piano (R5) accetta il nostro 0 perché lo dà anche il C++, ma chiede l'avviso.

**Causa.** `tabled(place)` dice "tabella" solo se nell'ultimo albero non resta **nessuna** divisione a quella riga e colonna. La copia grande ha la sua divisione nello stesso posto del testo, e nasconde quella piccola. `divisions()`, il gemello per `0 / 0`, questo caso lo conosce ("mixed").

**Stessa causa in `itself()`.** `findings/t7.sv` (`{d[7:4], d[3:0]} / (d ^ M)`, un modulo con M=0 e uno con M=3), con `FRONT_PLAIN=all`:

```
t7.sv  DUE RISPOSTE SENZA AVVISO: DIFFERENZA tick 7: output y1: ours 0x1, Verilator 0x0 (43 in all)
t7a.sv (una copia sola) VERILATOR HA DUE RISPOSTE: ... NOTE a division of a value by itself ...
```

**Perché non CRITICO:** `-O0` dà il nostro valore (t1), il cliente dà il nostro (t7).

**Correzione provata** per `tabled` (`tools/fix_f1.diff`): se il modello ha una tabella costante (`CONSARRAY_`) e quel posto compare più di una volta nell'albero `active`, dare l'avviso. t1 diventa "due risposte" con l'avviso; `t4.sv` (due copie, nessuna tabella) resta uguale senza avviso. Per `itself()`, non provata: guardare processo per processo, non posto per posto.

## F2 — ALTO: il giudice scusa una differenza vera per un avviso che parla d'altro

Codice **non modificato**. `findings/u5.sv` è t1 con in più un processo che stampa soltanto:

```verilog
always_ff @(posedge clk) if (((~32'(m != n)) >> s) > x) $display("late");
```

`tools/j.sh t1 u5 u6 u7 u8`:

| circuito | in più rispetto a t1 | esito |
|---|---|---|
| `t1` | niente | `DUE RISPOSTE SENZA AVVISO` (giusto) |
| `u8` | `w <= (m ^ n) >> s` | `DUE RISPOSTE SENZA AVVISO` (giusto) |
| `u5` | la stampa | `VERILATOR HA DUE RISPOSTE`, con il solo avviso sulla riga della stampa |
| `u6` | la stessa forma in `assert property` | `VERILATOR HA DUE RISPOSTE` |
| `u7` | `w <= (~32'(m != n)) >> s`, un altro registro | `VERILATOR HA DUE RISPOSTE` |

In tutti `y` è diversa allo stesso modo (`ours 0x0, Verilator 0x80000000`) e nessun avviso parla di `y`. "Due risposte" non è in `check.FAILED`: la corsa resta verde. Questa è una differenza vera del codice di oggi (F1), non un errore messo da me.

**Causa, due rami della stessa riga 197** (`written(lines[line]) if line in lines else {*self.names}`):
1. la riga non appartiene a nessun processo tenuto (stampa, asserzione): l'avviso vale per **tutte** le variabili;
2. la riga appartiene a più processi: vale per tutto quello che scrivono. Le porte dichiarate sulla stessa riga della testata bastano (u7: avviso "line 9"). Il numero di riga non dice nemmeno il file: con due file si scontrano righe che non c'entrano (`findings/two/same.sv`).

La decima lettura aveva scritto la causa 1 parlando di "no witness". La correzione usa i nomi trovati da `cxx.py` (`self.wrong`) solo in `unwitnessed`; `explained` legge ancora la riga.

**Correzione provata** (`tools/fix_f2.diff`): usare i nomi di `cxx.py`; la riga solo se i nomi non si ritrovano, mai tutte le variabili. u5, u6, u7 e i due file tornano "senza avviso"; 24 casi noti delle corse 12 e 13, con `FRONT_PLAIN=all`: nessuno diventa "senza avviso". Non provata su tutti i casi noti.

## F3 — MEDIO: `exam.py` lascia passare "no witness"

`findings/exam_a.log` ha righe scritte da me nel formato di `sample.py`. Con le prime tre (un "uguale", un "no witness", un "no witness" con la stessa impronta del primo):

```
TOTAL {'same': 1, ..., 'no witness': 1, 'copy of a module already seen': 1} ...
RESULT compared 1, ... broken 0, to do again with more time 0, to work out by hand 1
exit 0
check.FAILED {'unwarned','broken','slow','no witness','different'}   exam.WRONG ('different','unwarned','broken','slow')
```

**Perché conta.** Il piano (sezione 4) dice che "no witness" conta come errore finché non c'è il conto a mano. L'esame vale alla prima corsa e i suoi totali li fa questo programma. Il terzo circuito non compare da nessuna parte.
**Correzione:** `WRONG = check.FAILED`, e il codice d'uscita calcolato da lì.

## F4 — MEDIO: i casi noti non provano le correzioni degli errori di `-O0`

`corsa.txt` ha `known` **prima** di `plain all`, quindi i casi noti non si confrontano con `-O0`. Anche `corsa_intera.txt`. Ho rimesso il codice della corsa 12 (`73232a88`, in `old/r12`) e rifatto 8 circuiti che quella corsa aveva segnato "senza avviso":

| codice | `known.py` com'è nella corsa | con `FRONT_PLAIN=all` |
|---|---|---|
| `73232a88`, con il difetto | 8 uguali, **0 non attesi** | 8 "senza avviso" |
| di oggi | come attesi | 8 "due risposte" con l'avviso |

Circuiti: `case_267100733`, `267100745`, `267101320`, `267100914`, `268700090`, `268700227`, `268200296`, `268300032`. Se quelle correzioni si rompono, i casi noti non lo dicono.

**Inoltre** `corsa.txt` e `CONSEGNA.md` dicono che nei casi noti "ci sono tutti i circuiti segnalati dalle corse prima". Cercati per seme o nome di file, 89 non ci sono: 23 della corsa 5, 2 della 6, 6 della 7, 58 dell'8 (54 erano "diversi"). Ne ho rifatti 82 dal seme, con `-O0`: 23 due risposte con avviso, 52 fermati, 7 senza riferimento. **Oggi sono a posto**; è la frase a non essere vera.
**Correzione:** `known` dopo `plain all`, con gli esiti riscritti, o una colonna in più in `known.tsv`; aggiungere gli 89 o cambiare la frase.

## F5 — MEDIO: valori non definiti nascosti da un'altra differenza

Ho tolto apposta gli avvisi di `cxx.py` (copia `nod/`), come nella decima lettura:

| circuito | esito |
|---|---|
| `u0.sv` (`z <= (~{31'd0, a != b}) >> s`) | `DUE RISPOSTE SENZA AVVISO: 0 differenze; 378 values that the C++ of Verilator does not define` |
| `u2.sv`, lo stesso `z` più una divisione che diventa tabella su `y` | `VERILATOR HA DUE RISPOSTE`, con l'avviso di `y` soltanto |

**Causa.** La regola nuova (`net.explained(unknown, PUBLIC)`) sta dopo il `return` di `if found:`. **Correzione:** controllarla prima, in tutti e due i casi. MEDIO perché serve anche un avviso che manca, e lì l'ho tolto io.

## F6 — MEDIO: "written over" non guarda l'avviso

Copia `mut/`: tolto l'avviso "bits that may be written past the end of a vector" (`execute.py:580`). `known.py` su 4 dei 17 (`pos_800400000`, `pos_800400004`, `v02`, `w01`):

```
COUNT known {'written over': 4} | not as expected: 0
```

mentre `check.py` su `v02` e `w01` dà `DIFFERENZA` **senza nessun NOTE**. Il piano dice che lì l'avviso c'è, ed è l'unica cosa che lo dice al cliente. `known.py` chiede solo a `guarded.py`, che risponde "uguale".
**Correzione:** volere in `found[1]` il testo dell'avviso, e `found[0] == "different"`.

## F7 — MEDIO: la corsa intera non ha semi nuovi

Ho confrontato i semi di tutte le 22 versioni di `corsa.txt` con `corsa_intera.txt`. Con la corsa 12 (`73232a88`) sono gli stessi: `order` 265100000, `rare` 265200000, `xa` 268500000, `xb` 268600000, `b_wide` 268700000, `c_gt` 268800000, `c_gt2` 268900000, `c_gt3` 269000000, i nove a turno 268200000, `chain` 268300000, `corners` 268400000: **23.000 circuiti**. Anche `mutants` 267700000 e `graph` 267800000.
**Perché conta.** Il criterio 5.1 vuole circuiti "mai usati", e proprio quei semi hanno guidato le correzioni. La riga 2 del file dice "all seeds new": chi la lancia ci crede. **Correzione:** cambiare i 13 semi. `corsa.txt` di oggi invece è a posto.

## F8 — BASSO

- `covered.py:15`: `FILES` non ha `cxx.py`, che per `LEGGIMI.md` e per il piano fa parte del traduttore. La regola R7 per quel file non si misura.
- `LEGGIMI.md:32` dice 79 generatori dei revisori: in `fuzz.py` e nella cartella sono 84 (il piano dice bene, 83 più `d_part`). `by_hand.py` e `guarded.py` non ci sono.
- `casi/round11/tools/bad.sh`: il filtro non ha "no witness"; `CONSEGNA.md` lo dà come il modo di vedere le righe non uguali.

## Cosa ho verificato / cosa NON ho verificato

**Verificato**
- Letto tutto il cambio `12ba1816..HEAD` in `front/` e `github/`; letti per intero `tree.py`, `schedule.py`, `cxx.py`, `check.py`, `bench.py`, `known.py`, `fuzz.py`, `mutants.py`, `exam.py`, `public.py`, `sample.py`; `netlist.py` ed `execute.py` in parte.
- **48 file scritti a mano** (`findings/*.sv`, `two/`, `big/`): la maggior parte giudicata, molti anche con `-O0`; di quelli in `big/` ho misurato solo il tempo di traduzione.
- **635 circuiti a caso** di tre generatori miei, tutti anche con `-O0`: `g_par` 305 (moduli usati con due larghezze, operazioni rare), `g_arr` 200 (array scritti un bit alla volta e riletti), `g_soil` 130 (somme oltre 64 bit messe da parte e riusate). 0 diversi, 0 senza avviso, 1 rifiutato da Verilator.
- 82 circuiti delle corse vecchie rifatti dal seme (F4); `test_graph.py` su 400 grafi nuovi: 0 sbagliati.
- Nomi completi ripetuti (`\s.w ` e `w` in `s`), anche per i fili: 4 circuiti, giusti o fermati.
- Tempi di sola traduzione: CRC a 512 bit 0,8 s, 256 registri con 4 byte 0,5 s, crossbar 32 x 32 1,9 s e 64 x 64 16,6 s, ordinamento di 32 valori 0,8 s, vettore di 4.096 bit 16 s (il piano dice 14, macchina carica).
- Numeri veri: 5.814 casi noti, le righe di ogni file nel piano, 84 generatori, 1.200 prove per circuito di `by_hand.py` (2 rifatti: 0 differenze).
- Il flusso di GitHub e `corri.sh`: a parte F4 e F7 non ho trovato difetti.

**NON verificato**
- L'elenco intero dei casi noti, le corse lunghe, ChiBench dal posto 4.000 (vietati).
- Le mie correzioni di F1 e F2 su tutti i casi noti; quelle di F3, F5, F6 e di `itself()` non le ho scritte.
- La somma dei casi in cui F2 ha già coperto qualcosa nelle corse vecchie: i "due risposte" delle corse 12 e 13 andrebbero rigiudicati dopo la correzione.
- Il modello del cliente che non finisce mai: lì l'esito provvisorio usa ancora `explained` senza dire il modello (`check.py:132`). L'ho letto, ma `u4.sv` non basta a provarlo: non lo conto.
