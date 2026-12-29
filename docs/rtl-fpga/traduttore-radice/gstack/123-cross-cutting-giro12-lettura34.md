> **Trentaquattresima lettura del giro 12 (29/12/2026): NON pulita.** Rapporto salvato così come l'ha scritto il revisore, sul codice `44b76386`. I rilievi sono corretti dopo questa lettura (`CONSEGNA.md`, cause 248-260).

NON PULITO: 0 CRITICO, 1 ALTO, 0 MEDIO, 4 BASSO, 5 AVVISO

# Lettura 34, lettore C (di traverso: una regola, tutti i posti dove vale)

Nessun valore nostro diverso da Verilator. L'unico ALTO è un programma che si rompe invece di fermarsi con il messaggio (nessun valore sbagliato esce). Uno degli AVVISI (A2) è nato con le correzioni della trentatreesima lettura: prima l'avviso c'era.

| N. | Voto | In una riga | Nato |
| --- | --- | --- | --- |
| 1 | ALTO | un `assign` su un posto di un array di struct non impacchettate, di `real` o di `string`, con un registro che ha un valore iniziale: GUASTO (`places_of`) | lettura 31 |
| A1 | AVVISO | il nuovo avviso sul latch che lascia passare non vede le memorie: né il dato letto da `m[a]`, né la chiusura letta da `m[b]` | ultimo diff |
| A2 | AVVISO | **avviso perso con l'ultimo diff**: `v[m] <= s` con `logic [0:15] v` e `m` con il segno | ultimo diff |
| A3 | AVVISO | indice fatto con `%`, `/`, `>>>`, `$signed(pezzo)`, `signed'(..)` in un vettore o array che non parte da 0, o che sale: si legge e si scrive un altro posto | da prima; in 4 circuiti l'avviso c'era e si è perso |
| A4 | AVVISO | `assign w = f(a[3])` con `f` che legge `a[1:0]`: la regola delle funzioni che leggono da sole guarda le variabili intere, non i bit | da prima |
| A5 | AVVISO | `p <= 0; if (a) p <= 1;` con `always @(posedge p)`: per lo standard un fronte in più; la regola c'è per `=` e non per `<=` | da prima |
| B1 | BASSO | avviso falso sulla lettura fuori misura in rami mai presi: `case (i)`, `case inside`, `for (k<i)`, `repeat (i)`, `disable` | corretto solo per `if`, `?:`, `&&` |
| B2 | BASSO | il controllo nuovo `dropped()` cresce come il quadrato: 800 letture fuori misura 16,3 s, prima 5,0 | ultimo diff |
| B3 | BASSO | `CONSEGNA.md` si contraddice (causa 245 e "Limiti che restano") sull'avviso in un `case` | documenti |
| B4 | BASSO | `PIANO.md` 5.1: "83 generatori scritti dai revisori"; in `fuzz.py` sono 167 | documenti |

Comando per tutti: `source /tmp/rev_g34_c/env.sh`, poi `FRONT_PLAIN=all python3 -I check.py FILE t - clk=2` (Verilator con variabili pubbliche, normale e `-O0`), `python3 -I other_simulator.py FILE:t` (Icarus). I circuiti sono in `/tmp/rev_g34_c/findings/`.

## 1. ALTO: GUASTO su un array di struct non impacchettate
`final/beats_comb.sv` (una pipeline normale):
```
typedef struct { logic [7:0] data; logic valid; } beat_t;
beat_t s [0:3]; beat_t head; logic [3:0] count = 0;
always_comb begin head.data = data; head.valid = valid; end
assign s[0] = head;
for (genvar i = 0; i < 3; i++) stage_ff u(.clk, .i(s[i]), .o(s[i+1]));
always_ff @(posedge clk) if (s[3].valid) count <= count + 1;
```
Uscita: `GUASTO: AttributeError("'NoneType' object has no attribute 'width'") places_of:885 < start:907 < __init__:125`.
- Lo stesso con `real v [0:1]; assign v[0] = d * 1.5;` (`final/real_array.sv`), `string`, `realtime`, `chandle`, classi: 36 circuiti su 340 della griglia tipi x usi (`sh/`), sempre la stessa riga. Anche con il file di Verilator `t_opt_decompose_unpacked_attr_bad.v`.
- **Perché è un difetto:** la forma è fra le fermate del piano (struct non impacchettate), quindi deve dire FERMATO. Senza `= 0` sul registro, `real_array_noinit.sv` si traduce e dà 0 differenze: conta un registro che con quel filo non c'entra.
- **Quanto pesa:** nessun valore sbagliato; il voto è ALTO perché la pagina dei voti conta ogni rottura.
- **Riga:** `netlist.py` 885, `places_of`: `self.tree.shape(...)` è None per ciò che non è fatto di bit. `git log -S` la data al commit `bb8dd1ea` (dopo la lettura 31).
- **Correzione provata:** in cima a `places_of`, `if any(self.shape(v) is None for v in self.written(n)): return`. Gli 8 circuiti di `final/` che non si traducono danno tutti FERMATO; i 24 circuiti della griglia rifatti non si rompono più.

## A1. Il latch che lascia passare, con una memoria
`lat/mem_nba_lat.sv`: `always @(posedge clk) mm[a] = d; wire r = mm[b]; always @(posedge clk) en <= !en; always @* if (en) q = r;`
- Senza la memoria (`f/a1.sv`) l'avviso esce. Con la memoria no: `0 differenze`, nessuna nota; Icarus a tick 8-14 dà un altro valore.
- Griglia: 12 modi di scrivere il dato x 10 di chiudere x 12 di leggere (1.440 circuiti, tutti con Icarus): 69 senza avviso dove lo standard dice altro, tutti con una memoria nel dato o nella chiusura. Icarus non legge 351 di questi circuiti. Sei dei 69 rifatti con tutti i Verilator: uguali a noi.
- **Riga:** `netlist.py` 770, `lets_through`: `states` guarda solo i nodi `"state"`. **Correzione provata:** `in ("state", "memr")`: l'avviso esce su 69 su 69.

## A2. Avviso perso con l'ultimo diff
`ix/up_m.sv`: `input signed [3:0] m; reg [0:15] v; always @* begin v = 0; v[m] = s; y = v; end`
- Con `m = -3` lo standard non scrive niente (e così Icarus); noi e ogni Verilator scriviamo `v[13]`. Prima del diff: 1 nota. Adesso: 0.
- 8 forme (`m`, `-m`, `m + 4'sd1`, `m - 4'sd1`, `4'(m)`, `5'(m)`, `$signed(i)`, `c ? m : 4'sd2`): tutte in logica, le prime quattro rifatte anche in un registro. In più `v[n + 3'(i)]` con `[-8:7]` (somma di 3 bit): scrive il bit 15 invece del 7, e anche lì l'avviso si è perso.
- **Riga:** `standard.py`, `within_turns`, ramo `whole_turns(y) and away == ones(...)`: vale solo per un indice senza segno e per un vettore che ha proprio `away + 1` posti (ora chiede `<= many`). Spento quel ramo, l'avviso torna su tutti gli 8 circuiti `up_*`/`upff_*`.
- **Attenzione:** guardare il segno con `positive(t.wide, y)` non basta (provato): Verilator l'ha già tolto. Va letto dal sorgente. Mettere `== many` corregge invece `n + 3'(i)`.
- Contro: lo stesso diff fa uscire 12 avvisi giusti che prima mancavano (`3'(i)`, `signed'(3'(i))`).

## A3. Il segno dell'indice si perde quando Verilator gli aggiunge l'inizio del vettore
`ix/modrd.sv`: `reg [7:-8] v; y = v[m % 4'sd3]`; con `m = -2` lo standard legge `v[-2]`, noi e Verilator `v[2]` (Icarus 1, noi 0). Nessuna nota.
- Uguale in scrittura (`mod78`), negli array (`modar`, `divar`, `shrar`, `sgar`), con `$signed(a[2:0])` (`sg78c`), nei campi di struct, nelle funzioni, e in `logic [0:3][1:0] v` con `m / 4'sd2`.
- `sg78`, `sg78c`, `sg78ff` e `sgar` prima del diff avevano una nota: l'ha tolta `within_turns` (seconda parte), che chiede se il posto è dentro il vettore, non se è quello giusto.
- **Riga:** `standard.py`, `turned_wide`: la lista delle operazioni (`ADD SUB MUL NEGATE SHIFTL NOT XNOR POW`) non ha `DIVS`, `MODDIVS`, `SHIFTRS`, né un pezzo letto con il segno.

## A4. Funzioni che leggono da sole altri bit della stessa variabile
`hid/asb.sv`: `function [3:0] f(input x); f = {3'b0,x} + a[1:0]; endfunction assign w = f(a[3]);`
- Quando cambia solo `a[0]`, per lo standard l'`assign` non si rifà (10.3.2: conta ciò che è scritto a destra). Icarus 0, noi 2. Con `b` al posto di `a[1:0]` (`hid/var.sv`) l'avviso c'è.
- Anche con una porta, una porta logica, un campo di struct, due posti della stessa memoria (6 circuiti).
- **Riga:** `standard.py` 1732, `hidden`: confronta nomi di variabili. Va confrontato il pezzo letto quando il posto è un numero.

## A5. Due `<=` sullo stesso segnale
`pu/idiom.sv`: `always @(posedge clk) begin p <= 0; if (a[0]) p <= 1; end always @(posedge p) q <= q + 1;`
- Lo standard (4.6) fa i due aggiornamenti uno dopo l'altro: con `p` già a 1 e `a[0]` a 1 il segnale scende e risale, e il fronte conta. Icarus 2, noi e ogni Verilator 1. Nessuna nota.
- La stessa cosa con `=` ha l'avviso ("a signal that starts processes and that a process writes with = more than once"). È una forma comune (un valore di base e poi l'eccezione), ma il segnale deve far partire un processo. Con 6 lettori diversi su 7: `pu/nb_*`.
- **Riga:** `execute.py` 708 e 738: `rewritten` si riempie solo `if not later`.

## BASSI
- **B1.** `drop/`: `case (i) 0: ...; default: q[i*2+:2] <= q[i*2-1-:2];` dentro un `generate for`. Nella copia 0 quel ramo non c'è mai, e l'avviso esce. `dropped()` conosce `COND`, `IF`, `GENIF`, `LOGAND`, `LOGOR`, `LOGIF`; mancano `CASE` e i cicli. Il `case` è già fra i limiti scritti; `for`, `repeat` e `disable` no.
- **B2.** `tm/rd100..800.sv`: 0,6 / 1,4 / 4,9 / 16,3 s; prima 0,7 / 1,2 / 2,5 / 5,0. `dropped()` ripassa tutto il sorgente per ogni lettura segnalata. Su un modulo con 1.024 righe e 400 `if` (`tm/mx1024.sv`) 14,6 s contro 11,7: su codice normale pesa poco.
- **B3.** `CONSEGNA.md` causa 245: avviso falso tolto "in un ramo di un `if` o di un `case` che non si prende mai"; più sotto lo dà ancora presente "in un `case` dentro un `generate`". È vera la seconda (`drop/case.sv`); un `case` del `generate` stesso invece è a posto (`drop/casegen.sv`).
- **B4.** `len(fuzz.REVIEWERS)` = 167.

## Avvisi su codice vero, prima e dopo il diff
- 624 file del progetto (chip compresi) e delle prove di Verilator: 306 tradotti da tutte e due le versioni, **nessun avviso cambiato**.
- 361 casi noti presi uno ogni 40 (dal posto 15.000 in poi): ne cambiano 6. Uno perso, ed è giusto che sia perso (`6 || V[15:8]` vale 1 comunque); cinque nuovi, tutti giusti: sono le forme corrette dopo la lettura 33 e una porta con un predefinito.
- Quindi A2 non si vede su questi file: l'ho trovato solo con la griglia degli indici.

## Cosa ho verificato / cosa NON ho verificato
**Verificato**
- Con il giudice e tutti i Verilator (`FRONT_PLAIN=all`), circa 1.500 circuiti: 494 su processi che partono da segnali fermi (`start/`), 384 su porte con un predefinito (`port/`), 360 con il latch e la sua chiusura nella stessa variabile (`cl/`, tutti fermati, è nel piano), 160 con celle a parametri diversi su uno o due clock (`gx/`), e i circuiti dei rilievi. Nessun `different`, nessun `unwarned`.
- Con Icarus circa 2.100: `lat/` 1.440, `sl/` 336 liste di segnali, `pu/` 113 segnali scritti due volte, `ex/` 71 costrutti, `ed/` 43 fronti, altri. Differenze lette: quelle sopra; le altre sono gare fra ingressi che cambiano insieme.
- Tabelle mie con il valore giusto accanto, 7.111 righe: indici in 12 intervalli (2.160), indici in array, struct e funzioni (3.264), la stessa conversione in più copie del modulo (1.687, **0 avvisi mancanti**). Le righe di sola lettura fuori misura non contano: lì lo standard dà `x`.
- Rotture: 2.503 file delle prove di Verilator tradotti o fermati, una sola rottura (il rilievo 1). 13 hanno superato i 12 secondi che avevo dato; almeno 5 perché li avevo messi in pausa io.
- Documenti: righe dei file nella tabella del piano, 71 famiglie di `scale.py`, 16 tipi di `standard_check.py`, 29.478 casi noti: veri.
- `{q[a], q[b]} <= ...` con `a == b`: Icarus scrive prima il pezzo a destra, Verilator l'altro. Lo standard non dà un ordine che io abbia trovato: non lo conto.

**NON verificato**
- Il giudice nuovo (`solver.py`, `unseen.py`) non l'ho provato con sbagli messi apposta: l'ho solo usato.
- `mutants.py`, `blind.py`, `known.py` intero, le corse su GitHub, `COME-FINIRE.md` oltre alla lettura.
- La correzione completa di A2 e quella di A3, A4 e A5: ho indicato la riga, non le ho scritte.
- Il testo dello standard (4.6 per A5, 10.3.2 per A4): cercato sul web due volte, la copia pubblica trovata è bloccata dalla rete di questa sessione. I due punti sono citati a memoria; la prova eseguita è Icarus.
- Icarus non legge tutto: 351 circuiti di `lat/` e altri con forme solo SystemVerilog sono rimasti senza confronto.
