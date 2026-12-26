> **Ventottesima lettura del giro 12 (26/12/2026): NON pulita; nell'insieme NON pulita.** Rapporto salvato così come l'ha scritto il revisore, sul codice `5c68040d`. I rilievi sono corretti dopo questa lettura (`CONSEGNA.md`, cause 183-190).

NON PULITO: 0 CRITICO, 2 ALTO, 1 MEDIO, 3 BASSO, 3 AVVISO

# Ventottesima lettura, lettore A: skill `review` completa sul diff `b131eb54..5c68040d`

Nessun valore nostro sbagliato trovato. Difetti del traduttore: A1, A2, M1, B3. Documenti: B1, B2. Avvisi che mancano dove Verilator non segue lo standard: V1, V2, V3. Del giudice: nessuno. I due ALTI stanno nel codice della ventisettesima lettura: A1 è la causa 181 chiusa a metà, A2 è nato con la correzione della causa 172.

## Tabella dei rilievi

| N. | Voto | Di che tipo | Che cosa | Dove |
| --- | --- | --- | --- | --- |
| A1 | **ALTO** | difetto del traduttore | Due risposte di Verilator **senza NOTE**: una porta con un valore predefinito, in un modulo usato due volte, se una copia è collegata a un'espressione e l'altra no | `tree.py`, `Tree.started` (righe 217-231) |
| A2 | **ALTO** | difetto del traduttore (tempo) | Il tempo degli avvisi cresce con il quadrato del numero di copie di un modulo con parametri diversi: 1.024 nodi, da 26 s a 391 s | `standard.py`, `partly` + `copies` (righe 820-844, 1059-1061) |
| M1 | MEDIO | difetto del traduttore (fermata falsa) | `logic [7:0] m [2][1024] = '{default: '0}` si ferma: la causa 173 è chiusa solo per gli array a una dimensione | `execute.py` 592 |
| B1 | BASSO | documento | `LEGGIMI.md` dice che `scale.py` ha 49 famiglie: sono 51 | `LEGGIMI.md`, riga di `scale.py` |
| B2 | BASSO | documento | `CONSEGNA.md` 181 dice "ora c'è l'avviso": non c'è nei casi di A1; e 171 non dice che il tempo ora cresce con il quadrato (A2) | `CONSEGNA.md`, cause 171, 172, 181 |
| B3 | BASSO | avviso falso | "an index with more bits than it needs" resta su indici protetti: `if (i >= 0 && i < 8) w[i]` con `i` di 16 bit con il segno, e `if (addr[31:5] == 0) regs[addr[31:2]]` | `execute.py` 394-402, `graph.py` `compared` |
| V1 | AVVISO | avviso che manca | Un bit tutto fuori da un parametro, o una cifra `x`, dentro la condizione di un `generate if` o di un `?:` calcolato prima: l'`if` per lo standard è falso, per Verilator e noi vero | `standard.py`, `partly.look` (`before and over`) |
| V2 | AVVISO | avviso che manca | Lo stesso con la posizione che è la variabile di un `generate for`: `if (M[g])` con `M` più corto del ciclo | `standard.py`, `partly.look` (`value` del genvar è None) |
| V3 | AVVISO | avviso che manca | La causa 182 (valori di un `enum` da numeri più stretti) tace quando il numero viene da un parametro che cambia fra le copie o da un `localparam` in un `generate for`, e quando c'è un `!`, un `&&` o una riduzione (`~(!K)`) | `standard.py`, `enums` |

## A1 (ALTO): predefinito di una porta, modulo usato più volte

`findings/e/e1.sv`:

```systemverilog
module sub(input clk, input logic en = 1'b1, input [7:0] a, output logic [7:0] q); always_ff @(posedge clk) if (en) q <= a; endmodule
module mid(input clk, input logic e = 1'b0, input [7:0] a, output logic [7:0] q); sub s(.clk, .en(e), .a, .q); endmodule
module e1(input clk, input g, input [7:0] a, output [7:0] y, z);
 mid m1(.clk, .e(g & a[0]), .a, .q(y)); mid m2(.clk, .a, .q(z));
endmodule
```

- Comando: `FRONT_PLAIN=all python3 -I check.py findings/e/e1.sv e1 - clk=2`
- Uscita: `DUE RISPOSTE SENZA AVVISO: DIFFERENZA tick 1: output z: ours 0x0, Verilator 0x54 (257 in all)`, e **nessuna NOTE**.
- **Valore giusto:** `m2` non ha `e` collegato, quindi vale 0 (il suo predefinito) e `en` di `sub`, che è collegato a `e`, vale 0: `z` resta 0. Icarus: uguale a noi. Il Verilator con le variabili pubbliche: uguale a noi. Il Verilator di un cliente fa vincere il predefinito di `sub` e l'uscita segue `a` per sempre.
- **Con la sola copia `m2`** (`findings/d/d3.sv`) l'avviso c'è: è la presenza di `m1` che lo toglie.
- **Causa:** `started` tiene il conto per variabile (`VAR`), ma in quell'albero la variabile è una sola per tutte le copie del modulo; la copia è nel `varScopep`. In `m1` la porta è guidata da un `cont_assign`, finisce in `driven`, e così esce anche quella di `m2`.
- **Altri circuiti:** `findings/c/c9.sv` (la NOTE c'è per `y` ma non copre `z`, esito "senza avviso"), e a caso (`tools/gen_port.py`) i semi 18 e 149 su 160.
- **Come si corregge (provato):** usare la coppia `(varp, varScopep)` al posto di `varp` in tutta `started`. In una copia (`fix/`) `e1`, `c9`, 18 e 149 diventano "due risposte" con la NOTE, e 160 semi nuovi (160-319) non danno più nessun "senza avviso".

## A2 (ALTO): il tempo degli avvisi cresce con il quadrato delle copie

Una griglia normale: un modulo `node #(.X(i % 32), .Y(i / 32))` con una quindicina di pezzi di vettore a posizione fissa (`in[3:0]`, `h[15:8]`), tutti dentro. È la famiglia `router` di `tools/sc.py`. Comando: `python3 tools/sc.py router 256 512 1024`.

| Copie | Avvisi, codice di oggi | Avvisi, codice di prima (`b131eb54`) |
| --- | --- | --- |
| 256 | 21,1 s | 5,6 s |
| 512 | 106,7 s | 13,0 s |
| 1.024 | **391,0 s** | 26,5 s |

La traduzione vera, per 1.024, prende 11 s. Gli avvisi trovati sono zero in tutti e due. Tempi presi con altri lavori sulla macchina, ma nello stesso modo.

- **Causa** (profilo con 200 copie della famiglia `copies`: `look` chiamata 360.200 volte): `partly` gira su ogni selezione di ogni copia, e per ognuna `copies` rifà `look` in **tutte** le copie. Con N copie sono N x N.
- **Come si corregge (provato):** `copies` guarda già tutte le copie, quindi basta una volta per posto della sorgente (`x["loc"]`). In `fix/` con quella riga: 128 copie 8,9 s, 256 copie 16,6 s (macchina più carica): il doppio, non più il quadruplo.
- `scale.py` non ha una famiglia "un modulo con molte copie dai parametri diversi": va aggiunta.

## M1 (MEDIO): array a due dimensioni riempito tutto insieme

`findings/x/x6.sv`: `logic [7:0] m [2][1024] = '{default: '0};` (una memoria a due vie, forma comune), poi scritture e letture normali.

- Comando: `python3 -I check.py findings/x/x6.sv x6 - clk=2`. Uscita: `FERMATO: line 3: whole array written through a ARRAYSEL`.
- Lo stesso con una dimensione (`x7`) passa, e con lo stesso contenuto scritto da due cicli (`x5`) passa: 0 differenze. Con al più 256 elementi per riga (`x4`, `[2][256]`) passa.
- Si fermano anche `x1` (`[2][300]`), `x2` (lo stesso in un reset) e `w4` (contenuto diverso da 0); queste due la sezione 3 le dice ("memorie grandi con un reset o con un primo contenuto diverso da 0"). `x1` e `x6`, che partono da 0, no; e `CONSEGNA.md` 173 dice "Ora passa".
- Causa: Verilator divide l'assegnamento in uno per riga, `m[0] = '{...}`, e a sinistra resta un ARRAYSEL. Correzione: accettare a sinistra una riga a posizione fissa e scrivere i suoi posti. Non l'ho provata.

## Avvisi che mancano (dove Verilator non segue lo standard e noi facciamo come lui)

In tutti: `check.py` con `FRONT_PLAIN=all` dice 0 differenze e nessuna NOTE; `other_simulator.py` dice `DIFF`.

**V1.** `findings/k/k1.sv`: `localparam logic [8:1] T = 8'hff; if (T[0]) assign w = 1; else assign w = 2;` Noi e Verilator 1, Icarus 2. Per lo standard `T[0]` è `x`, e un `if` con `x` prende l'`else`. Uguali: `k4`, `k5` (vettore di 70 bit, posizione -1), `k6`, `k7` (parametro di un modulo, uno sbaglio di uno molto facile da fare), e `p/p1.sv` (`localparam logic X = 1'bx; if (X)`). In un `?:` (`k3`, `localparam int K = EN[N] ? 5 : 6` con `EN` di `[8:1]` e `N` 0) noi e Verilator diamo 6; per lo standard i due numeri si mescolano bit per bit e in un `int` resta 4, come dice Icarus. `T[8]` di un `[7:0]` (`k8`) l'avviso ce l'ha. Correzione: in `look`, con `before`, avvisare anche quando la lettura è tutta fuori; e una condizione di `generate` che vale `x`.

**V2.** `findings/p/p5.sv`: `parameter [7:0] M = 8'b0000_0001; for (g = 0; g < 16; g++) if (M[g]) assign y[g] = a[g]; else assign y[g] = ~a[g];` Per `g = 8` Verilator rilegge `M[0]`: noi `fefe`, Icarus `fffe`. Anche `p6`, `k2`. Lo stesso per una lettura fuori solo in parte: `for (gg ...) begin localparam int LO = gg ? -3 : -2; localparam int P = PR[LO +: 4] >> 2;` dà 0 a noi e 1 per lo standard (righe 2911, 2912, 2913 e 2915 di `tmp/gc.txt`, con `table.py`); fuori dal ciclo l'avviso c'è. Nella sorgente la posizione è la variabile del ciclo e il suo valore non si conosce. Correzione: provare i valori che il ciclo prende davvero, o avvisare se il ciclo può passare la fine.

**V3.** `findings/t/t3.sv`: `module sub #(parameter logic [3:0] P = 1)(...); localparam logic [3:0] Q = P + 1; typedef enum logic [7:0] {A = -Q, C = 8'd1} t;` usato con `P` = 3 e 4. Noi `fc` e `fb`, Icarus `c` e `b` (per lo standard il conto resta di 4 bit). Con lo stesso `P` nelle due copie (`t2`) l'avviso c'è. Anche `t5` (`localparam` in un `generate for`: noi `fd` e `fc`; a mano, con la regola della causa 182, `0d` e `0c`; Icarus non lo legge). Lo stesso senza nessuna copia, quando nel conto c'è un operatore che la regola non sa calcolare: `findings/y/y1.sv` (`A = ~(!K)`: noi `ff`, Icarus 1), `y2` (`~(K && 1)`: `fe` contro 0), `y4` (`~(^K)`: `ff` contro 1). Causa: in `enums`, se i due valori non si conoscono, senza segno la regola tace. Correzione: farla passare da `copies`, o avvisare quando non è sicura e il numero è più stretto dell'`enum`.

## Rilievi bassi

- **B1.** `scale.py` ha 51 famiglie (contate nel file); `CONSEGNA.md` 171 dice 51, `LEGGIMI.md` 49.
- **B2.** Vedi A1 e A2: le frasi vanno corrette insieme al codice.
- **B3.** `findings/l/l1.sv` e `l3.sv`: avviso in più, valori giusti (Icarus uguale). Con `int` (`l5`) e con numeri piccoli non esce. La causa 170 dice che l'avviso con l'indice protetto è tolto: per questi due modi di scriverlo no.

## La skill `review`, passo per passo

- **Passo 1:** diff di 18 file, 859 righe aggiunte e 119 tolte. Base presa dal compito, niente `fetch`.
- **Passo 3:** letto il diff del codice. Dei documenti: le righe cambiate di `CONSEGNA.md` e `PIANO.md`, tutto `COME-FINIRE.md` e `LEGGIMI.md`; di `PIANO.md` le sezioni 3 e 4. I rapporti `gstack/100-102` non li ho letti.
- **Prove o controlli allentati (gate):** uno solo da guardare, `known.py` e `fuzz.py` accettano "no witness" se Icarus dà il nostro valore. È giustificato (prima serviva un conto a mano) e non nasconde l'esito. Lo strumento `gstack-gate-diff` non l'ho lanciato (scrive fuori dalla mia cartella): letto a mano.
- **Passo 4, "cross-cutting":** il compito vieta di lanciare altri agenti, quindi ho seguito io la lista: errori inghiottiti, condizioni al limite, tempi, casi senza ingressi. Da lì vengono A2 e V3.
- **Seconda voce (Codex):** non lanciata, il compito lo vieta. Copertura che manca, la danno gli altri due lettori.
- **Passo 5:** solo revisione, niente corretto nel codice; le due correzioni provate stanno in `fix/`. Dove la skill chiede a una persona ho preso la sua raccomandazione (lasciare aperto). Niente registro né telemetria.

Pre-Landing Review: 9 rilievi (2 bloccanti, 7 no). Gate edits: uno, giustificato (`known.py`, `fuzz.py`).


## I documenti

- Giusti, contati: 22.351 casi noti; 51 famiglie in `scale.py`; le righe dei file nella tabella di `PIANO.md` (298, 315, 1.866, 808, 615, 2.110, 714 e 3.480); i 3 circuiti `async_array_*.sv`.
- Il clock letto solo da un latch (causa 168): vero, su circa 320 circuiti con un generatore scritto da me, a parte da `gen_given.py`, più 26 scritti a mano.
- Le cause 169 e 170: vere sulle forme provate, tranne B3.
- Falsi o a metà: 173 (M1), 181 (A1), 182 (V3), la riga di `LEGGIMI.md` (B1). 172 "corretti tutti" non copre V1 e V2.
- `COME-FINIRE.md`: nessuna frase falsa trovata; le tabelle delle letture vecchie non le ho ricontate. Con A1 e A2 il conto delle letture di fila senza difetti nostri resta a zero.

## Cosa ho verificato / cosa NON ho verificato

**Verificato**
- 176 circuiti scritti a mano (`findings/`), la maggior parte con il giudice (`FRONT_PLAIN=all`) e con Icarus, alcuni solo con uno dei due.
- A caso con il giudice, circa 1.500: `given` 200, `beyond` 200, `n_pow` 200 (44 dove sbagliano tutti i modelli, e Icarus dà il nostro valore); e con i miei generatori (`tools/`) indici protetti 130, porte con predefinito 160 (altri 160 sulla copia corretta), progetti con package, struct e due clock 110, valori calcolati prima 80, `enum` 40, clock attraverso la gerarchia circa 320 (corsa chiusa dal limite di 15 minuti, senza il conto finale: stampa subito ogni esito sbagliato e non ne ha stampati). Nessun valore diverso; i soli "senza avviso" sono i due di A1.
- A caso solo contro Icarus: 700 scritture con l'indice protetto (0 differenze senza avviso, quindi gli avvisi tolti dalla causa 170 qui erano davvero di troppo), 200 `enum`, 250 letture calcolate prima, 150 potenze. Le 10 differenze sulle potenze sono di Icarus, che dà 0 per 1 e -1 a una potenza sotto zero. Quelle sulle porte sono di circuiti dove un ingresso cambia insieme al latch, o al segnale, che apre: valori di passaggio, un limite già scritto.
- 3.072 righe di `casi/tables/`, riscritte in due modi: dentro un modulo fatto due volte con parametri diversi (0 avvisi mancanti) e dentro un `generate for` con due valori (4 mancanti, sono V2).
- Tempi di 15 famiglie nuove (`tools/sc.py`): crescono troppo solo quelle con molte copie dai parametri diversi (`router`, `copies`, `copies_in`, `gensel`).
- Le correzioni proposte per A1 e A2 le ho provate, in una copia a parte. Non ho rifatto i casi noti con quelle.

**NON verificato**
- La lista intera dei casi noti, `variants.py`, `past_end.py`, `mutants.py`, `scale.py` e le corse lunghe: girano altrove, come dice la pagina comune.
- ChiBench: mai aperto. I numeri delle corse su GitHub scritti in `CONSEGNA.md`: non li ho rifatti.
- Il tempo su un chip vero con molte copie: misurato solo sulla griglia di prova.
- Non contato come rilievo: `s[V[8:6]] = 1` con `V` di 8 bit (`tmp/gen_early/gen_early_314.sv`): per lo standard la posizione è `x` e non si scrive niente, Verilator e noi scriviamo `s[2]`. La sezione 3 dice una volta per tutte che dove lo standard dà `x` qui c'è 0.
- Forme fermate viste e già in sezione 3: due latch in fila nello stesso array, un filo e un registro nello stesso array.
