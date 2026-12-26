> **Trentunesima lettura del giro 12 (26/12/2026): NON pulita.** Rapporto salvato così come l'ha scritto il revisore, sul codice `b0da4982`. I rilievi sono corretti dopo questa lettura (`CONSEGNA.md`, cause 214-225).

NON PULITO: 0 CRITICO, 1 ALTO, 1 MEDIO, 5 BASSO, 5 AVVISO

# Trentunesima lettura, lettore C: ogni regola in ogni posto

Codice letto: `b0da4982`, con attenzione al diff da `61b55a21`. Tutto è in `/tmp/rev_g31_c`. La correzione provata è in `fixtree/`, non nel progetto.
Nessun valore sbagliato che Verilator dia giusto. Dove sbagliamo rispetto allo standard (B1 e gli AVVISO) Verilator sbaglia allo stesso modo, in ogni modello provato. Il voto ALTO è solo di tempo.

## Tabella dei rilievi

| N. | Voto | Di che tipo | Che cosa | Dove | Nato nel diff nuovo? |
|---|---|---|---|---|---|
| A1 | **ALTO** | tempo | Latch, o `case` completo senza `default`, con molta logica a un bit: sommatore a 512 bit scritto bit per bit da 6 s a 209 s; ALU a 384 bit da 9 s a 114 s | `netlist.py`, `reached`, righe 1108-1110 | **sì** (causa 209) |
| M1 | MEDIO | fermata falsa | `case` completo senza `default` su un pezzo (campo di struct, bit di un vettore, elemento di un array), poi riletto e riscritto: ci si ferma. Con `default` passa | `netlist.py`, `settled`; `execute.py` 353-355 | causa 209 chiusa a metà |
| B1 | BASSO | avviso che dice il falso | Porta con predefinito collegata, letta da `logic q = e;`: partiamo da 9 come Verilator, ma l'avviso dice "for the standard, and here, it counts only when nothing is connected" | `netlist.py`, `start` 774-776; testo in `tree.py` 17 | causa 201 chiusa a metà |
| B2 | BASSO | avviso falso | `if (P[2])` con una cifra `x`, dentro una funzione costante: l'avviso dice che Verilator lo prende per vero, ma Verilator prende l'`else`, come lo standard | `standard.py`, `asks` / `asked` | sì (causa 207) |
| B3 | BASSO | falso allarme del giudice | "different" con il nostro valore giusto, su un `initial` e su logica che non cambia mai | `netlist.py`, `self.wrong` riga 262 | no |
| B4 | BASSO | falso allarme del giudice | "different" su una funzione scritta a pezzi, dove l'avviso c'è ed è giusto | `check.py` 162-166 | no (prima mancava anche l'avviso) |
| B5 | BASSO | prova e documento | `table.py -copies` salta in silenzio tutte le 46 righe di `r30.txt` | `table.py`, `copied` | sì |
| V1 | AVVISO | avviso che manca | `case (1'b1) V[8]:` in una funzione costante: la voce del `case` legge fuori dal vettore | `standard.py`, `Run` e `constant` (`asked`) | regola nuova, incompleta |
| V2 | AVVISO | avviso che manca | `v[~n]`, `v[(lo + hi) >> 1]`, `/`, `%`, `**`, `~^` come indice di un vettore che non comincia da 0 o che va al contrario | `standard.py`, `turned_wide` 2118-2120 | regola nuova (causa 207), incompleta |
| V3 | AVVISO | avviso che manca | `if ($signed({c, n}) < 0)`: tutto quello che sta dentro viene creduto morto, e perde ogni avviso | `standard.py`, `span` usato da `alive` | no |
| V4 | AVVISO | avviso che manca | `export *::*;` in un package | `standard.py`, `constant` riga 274 | regola nuova, incompleta |
| V5 | AVVISO | avviso che manca | `#(.K(1'b0 - $clog2(A0)))` con `A0` negativo e `K` più largo di 32 bit | `standard.py`, `NARROW` / `worth` | no |

## A1 - ALTO: minuti di attesa con molta logica a un bit

`findings/T/lat512.sv` (`lat256` e `lat384` sono uguali, con un altro numero):

```systemverilog
module t(input clk, input [511:0] a, b, output reg [511:0] y); reg c;
 always @* if (!clk) begin c = 0;
  for (int i = 0; i < 512; i++) begin y[i] = a[i] ^ b[i] ^ c; c = (a[i] & b[i]) | (c & (a[i] | b[i])); end
 end
endmodule
```

`findings/T/alu384.sv`: un `always_comb` con un `case (op)` completo (`0: 1: 2: 3:`), somma e sottrazione bit per bit. Non c'è nessun latch.

Comando: `python3 tools/am.py lat:512 alu:384 ...` (secondi della sola traduzione):

| Circuito | `61b55a21` | Codice nuovo | Con la correzione |
|---|---|---|---|
| `lat:256` | 1,4 | 21,2 | 2,1 |
| `lat:384` | non misurato | 78,1 | 2,8 |
| `lat:512` | 6,1 | **208,7** | 5,4 - 11,0 |
| `alu:256` | 1,3 | 10,3 | non misurato |
| `alu:384` | 9,4 | **114,2** (rifatto: non finito in 110 s) | 6,7 - 6,9 |
| `alu:512` | 2,5 | 22,9 | 5,1 |

- La macchina era divisa con altri: i secondi ballano, il rapporto (da 10 a 34 volte) no. `check.py` su `lat256`: 38,3 s invece di 8,4 s, stesso esito.
- **Causa:** nel ramo nuovo di `reached` per `and` e `or` di un bit, ogni nodo chiede `g.support(b)` per tutti e due gli operandi, e `support` rifà tutta la logica sotto. Il profilo di `bitcase(96)` dà 20 s su 35 in `support`.
- **Quanto è comune:** con `a + b` non succede. Serve logica scritta bit per bit (riporti, priorità, confronti) larga più di circa 200 bit, dentro un latch o un `case` completo senza `default`. A 64 bit costa 1 s.
- **Correzione provata** in `fixtree/`: chiedere con `g.touches`, che tiene quello che ha già visto, e non scendere dove il valore vecchio non c'è.
  ```python
  seen = memo.setdefault("touches", {}); has = {y: g.touches(y, lambda i: i in own, seen) for y in args}
  for a, b in (args, args[::-1]):
      if has[a]: r = g.either(r, g.both(self.reached(a, own, memo, choosing), g.const(1, 1) if has[b] else b if op == "and" else g.invert(b)))
  ```
  Con questa, 45 circuiti di `gset.py`: 42 uguali, 2 fermati, 1 che Verilator rifiuta. Non ho rifatto i casi noti.
- Manca una famiglia così in `scale.py`.

## M1 - MEDIO: fermata falsa su un `case` completo, se scrive un pezzo

`findings/a/bc.txt`, G5:

```systemverilog
typedef struct packed {logic [3:0] r; logic z;} st; st q;
always_comb begin
 case (s) 0: q.r = a; 1: q.r = b; 2: q.r = a + b; 3: q.r = a - b; endcase
 q.z = q.r == 0; if (q.z) q.r = 5;
end
```

- Uscita: `FERMATO: line 1: a latch that is read and then written again in the same process (t.q ...)`. Non c'è nessun latch: `s` ha 2 bit e le voci sono tutte.
- Lo stesso con un bit di un vettore (G1, G2: "a loop of logic without a register"), con una metà del vettore (G4) e con un elemento di un array (G6).
- **Controprova:** gli stessi circuiti con `default:` al posto di `3:` (`findings/a/bcd.txt`, H1-H6) danno tutti "0 differenze".
- La causa 209 dice che questa fermata è tolta: è vero solo se la variabile è scritta tutta intera. `settled` toglie il valore vecchio di tutta la variabile o niente, e qui gli altri bit non sono ancora scritti.
- **Correzione possibile (non provata):** fare la stessa domanda solo per i bit che si leggono.

## BASSO

- **B1** `findings/a/last.txt`, `def1`: `input logic [3:0] e = 4'd9`, `logic [3:0] q = e;`, collegata a un registro che parte da 2. Noi e tutti i modelli di Verilator partiamo da 9, Icarus da 0. Per lo standard può uscire 2 o `x`, mai 9. L'avviso esce, ma dice che anche qui il predefinito non conta. Con la porta collegata a una costante (`def2`) l'avviso parla solo di `-O0`.
- **B2** `findings/a/fcase.txt`, `fc2`: `function ... if (P[2]) return 1; else return 2;` con `P = 4'b1x00`. Noi, Verilator e Icarus 2; l'avviso dice "for Verilator and here it is true". Vale per tutte le condizioni con una cifra `x` provate dentro una funzione (`tools/xp.py`, posti `funif`, `cls`). Non copre nessuna variabile, quindi non nasconde niente.
- **B3** `findings/a/late.txt`, `l1`: `always_comb w = a & !a; always @(w) g = 3; initial g = 2;`. Noi 3, Icarus 3, tutti e cinque i modelli di Verilator 2. L'avviso c'è, ma il giudice dice `different` e non `no witness`: quell'avviso non entra in `self.wrong`.
- **B4** `findings/T/f2021.sv`: `different` tre volte su tre. L'avviso dice "only with -O0, only with public variables"; il modello del cliente e Icarus danno il nostro valore. La causa precisa non l'ho cercata fino in fondo.
- **B5** `python3 -I table.py 1 ../casi/tables/r30.txt -copies` dà `COUNT table | 0 lines {}`. Il piano (riga della ventottesima lettura) dice che ogni riga si prova anche in due copie. `copied` non riconosce `P@ =` né i numeri con `x`. Tolta la `@`, 16 righe si copiano e danno 0 `MISSING`; per i numeri con `x` ho fatto io 1.116 righe (`tools/xc.py`): 0 `MISSING`.

## AVVISO (Verilator e noi uguali in tutti i modelli, lo standard diverso, nessun avviso)

- **V1** `findings/a/fcase.txt`, A1, A2, A3: `localparam logic [7:0] V = 8'hff; function ... case (1'b1) V[8]: return 1; default: return 2; endcase`. Noi 1, Icarus 2. Con `case (V[k])`, `if`, `while`, `repeat` l'avviso c'è.
- **V2** `findings/a/m1.txt`, E6: `input [0:15] v; assign y = v[~n];` con `n` di 3 bit: noi 1, Icarus 0. `findings/a/idx.txt`, B2: `m[(lo + hi) >> 1] <= d` con `m [1:12]`: noi 47, Icarus 0 (esadecimale). In `findings/a/ap.txt` 16 righe su 35. `turned_wide` cerca solo somme, prodotti, `-` e `<<`, e guarda se ci sta il risultato finale, non la somma di dentro.
- **V3** `findings/a/sg.txt`, S4 e S5: `if ($signed({c, n}) < 0) q[i] <= ~q[i];` con `i` di 4 bit e `q` di 8. Noi 18, Icarus 10. Con `if (c)` l'avviso c'è. `span` legge `{c, n}` senza segno, trova che non può essere minore di 0, e `alive` salta il ramo. In `findings/a/al.txt` 12 righe su 20.
- **V4** `findings/a/tb.txt`, riga `exp3`: un package con `export *::*;`, 14 posti (esadecimale) contro 4. Manca quando un altro package ha lo stesso nome; da solo l'avviso esce. Icarus non legge `export *::*`, il valore 4 è fatto a mano.
- **V5** `findings/a/m1.txt`, E1 e E2: `1'b0 - $clog2(A0)` con `A0 = -128` e `K` di 40 bit: noi `fffffff9`, giusto `fffffffff9` (a mano: `$clog2` di `8'h80` è 7; Icarus dà un altro numero ancora, ma con tutti i bit alti accesi). Con `A0 = 9` l'avviso c'è.

## Cosa ho verificato / cosa NON ho verificato

### Verificato

- **Contro tutti i modelli di Verilator** (`FRONT_PLAIN=all`), generatori nuovi in `tools/`:

| Generatore | Che cosa | Circuiti | Esito |
|---|---|---|---|
| `gset.py` | `case` completi e `if` complementari, poi riletti, in nove posti | 610 | 522 uguali, 41 fermati, 47 che Verilator rifiuta. Le fermate che ho letto (una decina) hanno un ramo che manca davvero |
| `gq.py` | processi che ascoltano segnali fermi, con copie e parametri | 556 | 366 uguali, 171 due risposte con l'avviso, 16 fermati, 3 rifiutati |
| `gfn.py` | funzioni scritte intere e a pezzi, in modulo, package, interfaccia, `generate` | 306 | 0 senza avviso, 1 `different` (B4), 3 `no witness` con l'avviso (Icarus dà il nostro valore), gli altri uguali, in parte, due risposte o rifiutati |

- **Tabelle con il valore giusto accanto** (`table.py`): condizioni con `x` in 31 posti (961 righe), le stesse in due copie (1.116), letture e scritture oltre la fine in funzioni costanti (518 e 253), indici per vettori per posti (circa 2.800), scritture protette da una condizione (circa 2.150; tre di questi giri sono finiti per tempo, senza il conto finale), divisioni con il segno in undici posti (3.000), avvisi vecchi in 29 posti (435), circa 130 righe a mano. I `MISSING` sono V1-V4, oppure un mio valore atteso sbagliato, oppure cose che per lo standard sono `x` (scritte nella sezione 3 del piano). Restano tre righe con un vettore che comincia da un numero negativo (`[3:-4]`), che non ho approfondito.
- **Espressioni costanti in 17 posti nuovi** (`tools/con2.py`): 334 semi da 60 circuiti, più un giro con vettori e struct fermato per tempo. Un solo senza avviso: V5.
- `test_bounds.py`, 1.500 grafi: 0 sbagliati. Righe dei file, 66 famiglie, 25.976 casi noti: i numeri del piano sono veri.
- Tempi: circa 20 famiglie nuove. Lente solo quelle di A1 e `bitcase` (256 bit: si ferma, dopo più di 50 s; prima 31).

### NON verificato

- Se A1 e M1 capitano in codice vero: non ho cercato nelle raccolte.
- La correzione di A1 sui casi noti, sulle tabelle e sugli avvisi.
- Clock diversi, latch in fila, `iff`: solo di passaggio, dentro `gq.py`.
- Le eccezioni nuove del giudice (cause 205 e 212): lette, senza mettere errori apposta.
- La lista nota, `scale.py` e le corse lunghe: non rifatte, come chiesto.
