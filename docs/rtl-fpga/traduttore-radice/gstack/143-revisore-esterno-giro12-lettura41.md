> **Quarantunesima lettura del giro 12 (30/12/2026): questo lettore da solo la dà per PULITA; la lettura nel suo insieme NON è pulita (`gstack/144`).** Rapporto salvato così come l'ha scritto il lettore, sul codice `b4ae973a`. I rilievi sono corretti dopo questa lettura (`CONSEGNA.md`, cause 327-332).

PULITO — CRITICO 0, ALTO 0, MEDIO 2, BASSO 2, AVVISO 0

# Lettura 41, lettore B (revisore esterno), 30/12/2026, commit b4ae973a

**In una riga:** nessun valore sbagliato, né del traduttore né scusato dal giudice. Restano due fermate false su codice comune con array scritti in logica, non scritte nella sezione 3 del piano. C'erano già prima dell'ultima modifica.

| N. | Voto | Che cosa | Circuiti | Dove |
|---|---|---|---|---|
| M1 | MEDIO | Un array scritto **un campo (o un pezzo) alla volta** in un `always_comb`, poi cambiato a un indice che varia: ci si ferma con "a loop of logic without a register" | `y/m05` `y/m06` `y/w07` `y/y01` `y/g03` `y/g04`; `y/m08` (messaggio "latch") | `execute.py`, `all_written` / `entire` |
| M2 | MEDIO | Una funzione (o un task, o un blocco) con un array suo e due uscite in due rami dello stesso `if`, chiamata sotto un `if`: ci si ferma, oppure un circuito senza registri ne riceve 5, con una nota falsa | si ferma: `f05` `c08` `c13` `y/m02`; registri e nota: `f01` `f03` `f04` `y/y10` | `execute.py`, `surely` |
| B1 | BASSO | Nota falsa su `'{default: R}` quando `R` è dello stesso tipo dell'elemento | `k01` `k02` `k03` | `standard.py:1618`, `fall` |
| B2 | BASSO | Una porta del modulo più alto con un nome fra parentesi (`\y[0] `) spegne la dimostrazione per tutto il circuito, e il motivo scritto è falso | `q01` `q04` `x/n01` `z01` `z02` | `proof.py:1627` |

I circuiti sono in `/tmp/rev_g41_b/findings/`. Comando per tutti: `source /tmp/rev_g41_b/env.sh; export FRONT_PLAIN=all; python3 -I check.py /tmp/rev_g41_b/findings/NOME.sv TOP -`.

## M1 (MEDIO). Tabella di struct scritta campo per campo
```
module m05(input logic clk, input logic [1:0] s, p, q, input logic en, ...);
 typedef struct packed {logic v; logic [6:0] d;} e; e r [4], n [4];
 always_ff @(posedge clk) r <= n;
 always_comb begin foreach (n[i]) begin n[i].v = r[i].v; n[i].d = r[i].d; end
   if (en) n[p].v = !n[q].v; end
 assign y = r[s]; assign z = r[0];
endmodule
```
```
m05.sv FERMATO: m05.n: a loop of logic without a register
g04.sv FERMATO: g04.w: a loop of logic without a register
m08.sv FERMATO: line 3: a latch that is read and then written again in the same process (m08.y depends on how many times it runs)
```
- Il giro non c'è: ogni bit di `n` è scritto prima di essere letto. È il modo normale di scrivere lo stato prossimo di una coda o di una tabella.
- Se le due righe diventano una (`n = r`, `y/m07`; `t[i] = {b, a}`, `y/w03`) passa ed è uguale a Verilator. Passa anche con un vettore impacchettato (`y/q01`, `y/q03`).
- Il caso più piccolo: `y/g04`, due parole da 16 bit scritte a byte, poi `w[p] = w[q] >> 1`.
- Il codice di prima (`base/`) fa lo stesso su `m05` e `y01`. La sezione 3 del piano non lo dice.
- **Causa:** `all_written` conta solo le scritture dell'elemento intero (`entire`: `x.low == 0` e tutta la larghezza). Due pezzi che insieme fanno l'elemento non contano, quindi il valore di prima sembra ancora vivo.
- **Correzione provata:** contare i bit scritti di ogni elemento, non le scritture intere (`tools/fix_arrays.diff`).

## M2 (MEDIO). Funzione con un array e due uscite
```
function automatic logic [3:0] med(input logic [3:0][3:0] v, input logic [1:0] m);
  logic [3:0] s [4]; logic [3:0] t; for (int i=0;i<4;i++) s[i] = v[i];
  if (m[1]) begin if (v == 0) return 4'd0; end else if (&v) return 4'd15;
  ... ordina s ... return s[m]; endfunction
always_comb begin n = '0; if (en) n = med(v, m); end
```
```
f05.sv FERMATO: line 6: a latch that is read and then written again in the same process (f05.n depends on how many times it runs)
c13.sv FERMATO: __Vfunc_c13.f__z_3: a loop of logic without a register
f03.sv 0 differenze (5 registers, ... NOTE a value that a function or a process leaves from the time before, because on some path it does not give one: __Vfunc_f03.quant__th_3 ...)
f04.sv 0 differenze (6 registers, ... 168 limits of which 168 NOT TRIED ...) NOT COMPARED 1
```
- `f03` e `f04` sono solo logica: i registri non dovrebbero esserci. Il valore è giusto, ma il circuito costa di più, la nota dice una cosa falsa e su `f04` il giudice prova meno.
- La sezione 3 parla solo di `continue` e `return` insieme. Qui c'è solo `return` (o `disable`). Anche `base/` fa lo stesso su `f03` e `f05`.
- **Causa:** `surely` cerca la condizione solo dentro gli AND del cammino. Dopo due uscite in due rami il cammino è un OR (`en & ...` oppure `en & ...`), e `en` non si trova più.
- **Correzione provata:** per un OR (e per una scelta) la condizione è sicura se lo è in tutti i lati. È nello stesso `tools/fix_arrays.diff`.

**Le due correzioni insieme** (copia in `repo/.../front_fix1`), tutte `proved for all the states`:
- passano `m02` `m05` `m06` `m08` `y01` `w07`, e con la sola seconda correzione `f04` `f05` `c08` `c13`;
- `f03` scende da 5 registri e 81 operazioni a 0 registri e 36 operazioni; `y10` da 10 registri a 2, che sono quelli veri;
- `y02` `y03` `y04` restano identici, `a01` dà lo stesso esito.
- Non le ho provate sui casi noti. Da aggiungere: non contare gli indirizzi fissi oltre l'ultima parola.

## B1 (BASSO). Nota falsa su `'{default: R}`
```
typedef struct packed {logic [3:0] a; logic [7:0] b;} t; localparam t R = '{a:4'h9, b:8'd5}; t p [4];
always_ff @(posedge clk) if (rst) p <= '{default:R}; else ...
```
```
k01.sv | 0 differenze (...; NOTE `'{default: ...}` for something made of vectors of vectors, or of packed structs: for the standard the value goes to each of the smallest ones, Verilator and this circuit put it only once in each of the largest: line 3)
```
- Per lo standard (IEEE 1800, 10.9.1), se il tipo dell'elemento è lo stesso del valore, il valore va all'elemento intero. Quindi Verilator e noi facciamo la cosa giusta. Il testo dello standard lo cito a memoria: non l'ho riaperto.
- È il modo comune di azzerare una tabella di struct con una costante. La nota non scusa differenze.
- **Correzione (non provata):** in `fall` fermarsi quando il tipo del valore è lo stesso dell'elemento.

## B2 (BASSO). Nomi con le parentesi nelle porte
```
module q04(input clk, input \d[0] , \d[1] , output reg \y[0] , \y[1] ); always @(posedge clk) begin \y[0] <= \d[0] ; \y[1] <= \d[1] ; end endmodule
```
```
q04.sv | 0 differenze (2 registers, ... NOT PROVED: an input that is not there)
q01.sv | 0 differenze (1 registers, ... NOT PROVED: an output that is a large array)
```
- È la forma delle porte nelle reti che escono da una sintesi. Con un nome interno (`q03`) o con un punto (`q02`) la dimostrazione c'è.
- Il testo dice `NOT PROVED`, quindi il lettore è avvisato, ma il motivo non è vero.
- Il giudice vede lo stesso gli sbagli: `unseen.py` su `z01` e `z02` (una FIFO e un calcolo con una porta così) ne vede 42 su 42 che cambiano il circuito.
- **Correzione (non provata):** cercare la porta con il suo nome intero prima di leggere le parentesi come il numero di un elemento.

## Cosa ho verificato
- **Circa 265 circuiti scritti da me**, quasi tutti giudicati interi con `FRONT_PLAIN=all`; una parte solo tradotta, per i tempi. Nessun valore diverso da Verilator.
- Che cosa c'è dentro: matrici di moltiplicatori con segno, saturazione e arrotondamento, somma e prodotto in virgola mobile a mano, memorie a una e due porte con byte enable, doppio banco, FIFO anche asincrone, crediti, arbitri, crossbar, anello, router, code di emissione, ordinatori, CRC, ECC, clock spenti con latch, clock divisi e scelti, reset di tutti i tipi, interfacce, classi con funzioni statiche, struct come parametri, nomi strani.
- **Circuiti a caso, due generatori miei:** 193 memorie con più scritture nello stesso processo (`tools/genmem.py`), tutte uguali, anche loro senza il solver; 109 circuiti con vettori a più dimensioni (`tools/genlogp.py`), tutti uguali; circa 45 con array (`tools/genlog.py`, fermato da me prima del conto), nessun valore sbagliato. Questi due scrivono con `if`, `case`, `break`, `continue` e task annidati, e sono giudicati senza il solver, solo con le prove sui valori. Unica differenza uscita: `lg1021`, due risposte con la nota giusta (due processi in gara, colpa del mio generatore).
- **Il codice nuovo di `Log` e `Segment`:** letto tutto, più `test_log.py` con un seme mio. Nessuna scrittura persa.
- **Sbagli messi a mano nell'albero**, di tipi che `misread.py` non ha (`tools/mis2.py`: processo perso, scrittura in un'altra variabile, posizione spostata, `<=` letto come `=`, ramo o operando perso, fronte perso): nessuno scusato. Le due corse finite ne hanno visti 76 su 76 che cambiano le uscite. Una terza, più lunga (circa 60 circuiti piccoli), è stata fermata dal limite di tempo prima di scrivere il conto: in 21 minuti non aveva stampato nessuno sbaglio scusato, ma non so quanti ne ha provati. Visti anche gli sbagli a mano su letture oltre la fine, su una parola di una memoria da 1.024 e su un confronto a 32 bit.
- **Icarus 12** su circa 25 circuiti che riesce a leggere: uguale.
- **Tempi della traduzione:** 8 famiglie nuove di array con `if` dentro i cicli, più CRC fino a 2.048 bit, ECC fino a 4.096, code e ordinatori fino a 128. Crescono come il circuito. Il più lento: compattatore di 256 byte, 59 s su una macchina carica, con 173.000 operazioni.
- **Documenti:** righe dei file nel piano (`execute.py`, `standard.py`, `bench.py` + `check.py`) giuste.

## Cosa NON ho verificato
- Le correzioni di M1 e M2 sui casi noti; quelle di B1 e B2 per niente.
- I tempi del giudice sui circuiti grandi: 96 s su un CRC di 2.048 bit, 115 s su un ECC di 4.096 bit, 133 s su due memorie da 1.024 parole con un valore iniziale e uno sbaglio messo a mano. Non li conto: è il banco, non la traduzione, e il piano dice già che è lento.
- Griglie sopra 64x64, i conti delle corse su GitHub e i numeri di `CONSEGNA.md` sui circuiti dei lettori prima.
- I file di ChiBench: non aperti.
