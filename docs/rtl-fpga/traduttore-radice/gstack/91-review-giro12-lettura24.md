> **Ventiquattresima lettura del giro 12 (26/12/2026): NON pulita.** Rapporto salvato così come l'ha scritto il revisore, sul codice `e4ce104d`. I rilievi sono corretti dopo questa lettura. Circuiti: `lab/rtl-fpga/traduttore-radice/casi/round12/pass24/reviewer_a/`.

NON PULITO: 0 CRITICO, 2 ALTO, 0 MEDIO, 1 BASSO

Lettore A, giro 12, ventiquattresima lettura. Codice `e4ce104d`. Metodo: skill gstack `review` completa (modo "full review", `--all-specialists`), tutti i passaggi fatti da me uno dopo l'altro; saltate le parti che scrivono fuori dalla cartella, chiedono all'utente o lanciano altri lettori. Nessuna correzione fatta. `Gate edits`: nessuna prova tolta; il limite di `scale.py` alzato da 3,2 a 4,6 vale solo per le famiglie con 20 n porte e il motivo è nel diff (causa 138): giustificato.

| N | Voto | Cosa | Dove | Circuiti (in `findings/PROVE/`) |
| --- | --- | --- | --- | --- |
| 1 | ALTO | `'{addr: base + 16'(off >>> 2), ...}`, cioè una struct (o un vettore) scritta con un elenco, in un `assign` o in un registro qualsiasi: valore diverso dallo standard in ogni Verilator, noi uguali, **nessun avviso**. Lo stesso negli estremi di `inside {[A:B]}` | `standard.py:452` (`again`) | `min_struct`, `min_vec`, `min_inside`, `a6`, `d6`, `gi3` |
| 2 | ALTO | Le regole su quello che Verilator calcola prima del circuito non guardano le larghezze (`wire [V + P ** 2 - 1:0]`), le dimensioni degli array, i valori di un `enum`, il numero di `{N{...}}`, `[POS -: 8]`: larghezza o costante sbagliata, **nessun avviso** | `standard.py:265` (`constant`) | `ea2`, `ea3`, `ea4`, `c2`, `c3`, `c4`, `d2`, `ge2`, `ge4`, `gf4`, `gh8` |
| 3 | BASSO | Avviso falso "may read past the end" su una funzione calcolata prima con `continue`, o chiamata anche con un `genvar` | `standard.py:383` e `Run.call` | `nt1`, `y1` |

## 1. ALTO: la conversione guardata due volte succede anche mentre il circuito gira

```systemverilog
module min_struct(input clk, input [15:0] base, input signed [7:0] off, input we, output logic [15:0] addr, right, output e1);
  typedef struct packed {logic we; logic [15:0] addr;} req_t;
  req_t r;
  assign r = '{we: we, addr: base + 16'(off >>> 2)};
  assign addr = r.addr;
  assign right = base + 16'(off >>> 2);     // la stessa espressione, da sola
  assign e1 = addr != right;
endmodule
```

- Il giudice: `FRONT_PLAIN=all python3 -I check.py min_struct.sv min_struct - clk=2` dice `0 differenze`, senza NOTE.
- Il modello C++ di Verilator, con `base = 0x100` e `off = -8` (`tools/sim.sh`): `addr=40fe right=fe e1=1`, uguale senza opzioni, con `-O0`, `-O3`, `--public-flat-rw`.
- Il valore giusto è `0xfe`: -8 >>> 2 è -2, portato a 16 bit è `fffe`, `0x100 + 0xfffe = 0xfe`. Lo standard (6.24.1) dice che la conversione è un valore a sé: il segno di quello che sta dentro non dipende da `base`. Verilator stesso dà `0xfe` se la stessa espressione è scritta fuori dall'elenco: due risposte nello stesso circuito.

Altri circuiti, tutti senza NOTE:
- `a6.sv`: una richiesta di bus in un registro, `rq <= '{st: REQ, addr: base + 16'(imm >>> sz), size: sz}`: è il modo normale di scriverla.
- `min_vec.sv`: `logic [1:0][15:0] p; assign p = '{base + 16'(off >>> 2), base};`.
- `min_inside.sv`: `x inside {[base + 16'(off >>> 2) : 16'hfff0]}`. Anche l'espressione guardata, se la lista ha un intervallo e un valore (`bc/c9.sv`, uscita `e2`).
- `d6.sv`: `? :` fra due elenchi, elenchi di struct in un array, `union`. In `bc/cc.sv`: elenco dentro una funzione, dato a una porta, un elenco dentro l'altro. In `bc/d3.sv`: `'{2{...}}`.
- `gi3.sv`: un `localparam` di tipo struct.

Vanno bene (provati): lo stesso conto in `+=`, concatenazioni, `case`, argomenti, porte, posizioni, `$past`, array non impacchettati. Non sbaglia sempre dentro un elenco: `min_pos.sv` e `min_div.sv` (ultimo posto, elenco per posizione) sono giusti.

**Perché.** È la causa 131, vista solo a metà. `V3Width.cpp` toglie la conversione appena l'ha vista (riga 3364). L'elenco diventa una fila di `AstConcat` fatta di valori già guardati (righe 6234, 6393, 6661), e un intervallo di `inside` copia l'espressione già guardata (riga 3869): la seconda volta lo `>>>` prende il segno di fuori. `again()` guarda solo `roots`, cioè le espressioni calcolate prima del circuito, e per quelle che non sono più nell'albero dopo `width` solo quelle di un `generate` (`id(root) in at["ways"]`). Anche il testo dell'avviso e il piano (sezione 2, R5) dicono che succede solo lì.

**Come si potrebbe correggere.** Non elencare i posti: per ogni spostamento o divisione che nella sorgente ha il segno e sta dentro una conversione in un'espressione senza segno, guardare in tutto l'albero dopo `width` se l'operazione rimasta è quella senza segno (`made == {False}`). La tabella `made` c'è già. In `standard_check.py` serve un tipo che scrive un'espressione in un elenco e in un estremo di `inside`, e da sola: il tipo `twice` non lo fa.

## 2. ALTO: le costanti nelle larghezze, negli `enum`, nelle ripetizioni

```systemverilog
localparam logic signed [3:0] P = -3; localparam logic [7:0] V = 20;
wire [V + P ** 2 - 1:0] w = '1;  assign o = $bits(w);     // ea2.sv
```

- Per lo standard `P` perde il segno (c'è `V`, che non lo ha): 13 ** 2 = 169, e il filo ha 189 bit. Qui, e in ogni Verilator (senza opzioni, `-O0`, `-O3`, `--public-flat-rw`): `o=29`. Icarus: `bd`, cioè 189. `check.py`: `0 differenze`, senza NOTE.
- La stessa espressione in un `localparam` (`b3/ge3.sv`) ha l'avviso.

| Posto | Circuito | Standard | Qui e in Verilator | NOTE |
| --- | --- | --- | --- | --- |
| larghezza di un filo | `ea2` | 189 bit | 29 | no |
| larghezza, conversione di un vettore a più dimensioni (`[8'(VV >> 4):0]`) | `ea3` | 104 bit | 8 | no |
| `enum`, conversione guardata due volte (`FIRST = BASE + 16'(LO >>> 2)`) | `ea4` | 16 (Icarus 16) | 16.400 | no |
| `enum`, potenza | `ge2` | 189 (Icarus 189) | 29 | no |
| numero di posti di un array | `ge4`, `gh8` | 189 e 16 (Icarus dice lo stesso) | altri | no |
| numero di ripetizioni `{(V + P ** 2 - 8'd180){1'b1}}` | `c2` | 9 (Icarus `1ff`) | 16 bit tutti a uno | no |
| tipo che torna da una funzione, campo di una struct | `c3`, `c4` | 189 e 190 bit (Icarus dice lo stesso) | altri, `c4` 30 | no |
| `x[V + P ** 2 -: 8]`, letto e scritto | `gf4`, `d2` | bit 189-182 (Icarus dice lo stesso) | altri | no |

Anche il numero di giri di un `for (genvar ...)` non è guardato: con `(B inside {[-3:80]}) ? 4 : 5` un giro in più e nessun avviso su quello (`bc/ea1.sv`; trovato 3 volte su 3.100 circuiti a caso con `tools/sc2_gen.py`, semi 28, 38, 39).

**Perché.** `constant()` prende il valore dei parametri, le condizioni di `if` e `case` fuori dai processi, `defparam`, i parametri delle istanze e le funzioni calcolate prima. Non prende gli intervalli, i valori di `enum`, i `for` di un `generate`, il numero di una ripetizione. `raises`, `early_cut` e `again` partono tutte da quella lista.

**Come si potrebbe correggere.** Aggiungere questi nodi a `here` (e a `ways`, per la conversione guardata due volte), e nel tipo `twice` di `standard_check.py` scrivere la stessa espressione in una larghezza, in un `enum`, in una dimensione, in una ripetizione e in un `for` di `generate` (`tools/sc2.py` lo fa già: undici posti).

**Voto.** Alto, come le due forme uguali della ventitreesima lettura: la costante di un circuito vero è sbagliata e nessuno lo dice.

## 3. BASSO: due avvisi falsi

- `nt1.sv`: `for (int i = 0; i < 8; i++) begin if (!x[i]) continue; cnt = cnt + 1; end` su un `x` di 8 bit, in una funzione che dà un `localparam`. Esce "may read past the end of something", ma `i` non passa mai 7. Con `if (x[i]) cnt = cnt + 1;` (`b2/nt2.sv`) non esce. Con `continue` il `LOOPTEST` non è più direttamente nel corpo del ciclo, `tests` resta vuoto (riga 383) e il ciclo viene seguito senza numeri.
- `y1.sv`: `localparam int O = off(i)` con `i` un `genvar` e una funzione che somma i primi `k` posti di un array: il valore non si conosce e l'avviso esce.

I valori sono giusti e questi avvisi non scusano nessuna differenza: per questo è basso.

## Cosa ho verificato / cosa NON ho verificato

Verificato:
- Letto il diff `232c26fa..HEAD` di `front/`, tutto; di `standard.py` le regole nuove e quelle da cui dipendono.
- 394 circuiti scritti da me (in `findings/`), giudicati con il valore giusto scritto due volte, molti anche con Icarus e con `check.py`. In una parte il valore atteso era sbagliato da me (numeri senza misura, che portano il conto a 32 bit): non sono fra i rilievi.
- A caso: 200 circuiti con `fuzz.py` (`first`, `r_whole`, `r_forms`, `r_const`, seme 1463000000): 180 uguali, 20 con due risposte e l'avviso. `standard_check.py twice` 7000-7012: 0 senza avviso. Lo stesso tipo cambiato da me: 3.900 circuiti con le costanti in altri posti (4 senza avviso: rilievi 1 e 2) e 4.200 con elenchi e `inside` (0 senza avviso: la forma del rilievo 1 l'ho trovata a mano, e non ho contato quante volte il caso la scrive).
- La memoria nuova di `graph.support`: i nodi non cambiano mai dopo che sono fatti, quindi è giusta. `scopes`, `wild`, `BELOW`, `Run` con argomenti per nome, valori di default, istanze con parametri diversi, `defparam`, interfacce, package: 0 rilievi.
- Tempi su 12 circuiti normali (tabelle calcolate, CRC a 256 bit, 256 richieste con priorità, 16 x 16 celle, `case` da 2.000 voci): il più lento 5,2 s.
- I numeri dei documenti: 19.442 casi noti, 48 famiglie, 3.215 righe di prove, 712 del giudice, 343 righe in `other_known.tsv`: veri.

NON verificato:
- `netlist.py`, `cxx.py`, `execute.py`, `moment.py` riletti riga per riga: solo provati con i circuiti.
- `mutants.py`, `variants.py`, `past_end.py`, i casi noti interi, le corse su GitHub, ChiBench.
- Quante volte la forma del rilievo 1 esce nel codice vero.
- `fuzz.py r_empty`: non ho letto un risultato.
