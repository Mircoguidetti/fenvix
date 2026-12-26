> **Trentunesima lettura del giro 12 (26/12/2026): NON pulita.** Rapporto salvato così come l'ha scritto il revisore, sul codice `b0da4982`. I rilievi sono corretti dopo questa lettura (`CONSEGNA.md`, cause 214-225).

NON PULITO: 0 CRITICO, 1 ALTO, 1 MEDIO, 6 BASSO, 1 AVVISO (a parte)

# Lettura 31, lettore A (skill gstack `review`, "full review", tutti gli specialisti)

Codice letto: `b0da4982`, differenza `61b55a21..HEAD` su `front/`, più le funzioni che la chiamano. Le cartelle dei circuiti sono in `/tmp/rev_g31_a/findings/`.

| N. | Voto | Cosa | Nuovo? | Dove |
| --- | --- | --- | --- | --- |
| 1 | **ALTO** | Un processo che ascolta un filo fermo (`w = a & b & ~a; always @(w) y = c;`): due risposte di Verilator **senza avviso** se gli ingressi del filo hanno più bit di quelli che `never` prova. È la causa 210, chiusa a metà | c'era; la correzione 210 non lo copre | `netlist.py:518-521` (`quiet`), `graph.py:378-393` |
| 2 | MEDIO | Il giudice non entra dove il numero da indovinare sta dietro uno `xor` o una somma di **due cose che cambiano** (resto di un CRC, somma di controllo): un `+` scambiato con `-` lì dice "uguale". E `mutants.py` lo conta fra "niente da vedere", mentre c'era da vedere | causa 204 a metà | `bench.py:299-311`, `mutants.py:90-95` |
| 3 | BASSO | Avviso falso **nuovo** su funzioni costanti normali: `for (i = 0; i < 5; i++) s += L[i]`, priorità su 6 bit, da Gray a binario su 10 bit | nato in questo giro | `standard.py` `at_least` / `span` |
| 4 | BASSO | Avviso falso **nuovo** su `generate if (P ==? 4'b1???)` e `if (CFG inside {8'h3?})`: dice "per lo standard è falsa", ed è vera | nato in questo giro | `standard.py`, `asks` in `partly` |
| 5 | BASSO | Con due copie dello stesso modulo l'avviso del filo fermo (210) sparisce se l'altra copia parte all'inizio: al suo posto esce il motivo sbagliato | nuovo (regola 210) | `netlist.py:175` |
| 6 | BASSO | Lo stesso avviso esce anche dove il Verilator normale non fa quello che l'avviso dice | nuovo (regola 210) | `netlist.py:175` |
| 7 | BASSO | L'avviso sul predefinito di una porta dice "qui conta solo quando non è collegato niente", ma `logic [3:0] r = porta;` parte proprio dal predefinito | testo vecchio, falso anche dopo la 201 | `tree.py` `DEFAULT`, `netlist.py:774-776` |
| 8 | BASSO | Quattro avvisi falsi vecchi su codice normale | già in `base/` | vedi sotto |
| A1 | AVVISO | `logic [3:0] r = start + 1;` con `start = 9` collegata a 2: 10 per noi e per ogni Verilator, nessun avviso | c'era; la 201 copre solo gli `initial` | `netlist.py:774-776` |

## 1. ALTO: filo fermo, due risposte senza avviso

`findings/q/r/r21.sv`:

    module t(input clk, input [7:0] a, b, d, input sel, output logic [7:0] y);
      wire [7:0] w = a[0] & b[0] & ~a[0];
      logic [7:0] c = 8'h21; always_ff @(posedge clk) c <= c + 1; always @(w) y = c;
    endmodule

`python3 -I check.py r21.sv t - clk=2` (con e senza `FRONT_PLAIN=all`):

    DUE RISPOSTE SENZA AVVISO: DIFFERENZA tick 0: output y: ours 0x0, Verilator 0x21 (300 in all)

Rifatto senza il giudice, con un `main` C++ mio (`tools/vl.sh`), `y` nei primi 4 istanti:

    normale: 21 21 21 21    -O3: 21 21 21 21    -O0: 0 0 0 0    --public-flat-rw: 0 0 0 0

- La differenza resta per tutta la prova: 300 confronti su 300.
- **Prova dei due valori:** il Verilator di un cliente fa partire il processo una volta, noi mai. È la stessa cosa della causa 210, che è stata corretta proprio con un avviso: qui l'avviso manca.
- **Quante volte:** 14 circuiti su 64 con fili sempre fermi, o quasi, e `y = c` con `c` registro. Fra le forme: `a ^ b ^ a ^ b`, `a & (b & ~a)`, `(a | b) & ~a & ~b`, `(a & b) & ~b`, `sel & (a == b) & ~sel`, `(a & ~b) & b` (`q/r/r21, r22`, `q/s/s01-05, s10-12`, `q/w/w01, w09, w15, w17`).
- **Causa, letta mentre gira (`tools/dq.py`):** `quiet` mette l'avviso solo se `g.never` **prova** che il filo è fermo. `never` prova tutti i valori solo se le foglie hanno pochi bit in tutto (`TRIED`): con `a` e `b` di 4 bit l'avviso c'è, con 8 bit no. Verilator lo capisce con l'algebra, a qualsiasi larghezza. Qui "non lo so provare" diventa "nessun avviso", cioè il lato sbagliato.
- **Come si corregge:** girare la domanda. Se con qualche centinaio di valori a caso il filo non cambia mai, mettere l'avviso, per prudenza. Oppure guardare nell'albero del Verilator senza variabili pubbliche se il processo parte ancora. Provare un bit alla volta con `never` **non basta**: l'ho provato, restano tutti senza avviso, perché le foglie sono ancora gli ingressi interi.
- **Quando si nota meno:** se il processo legge un ingresso, esce per caso un altro avviso (`q/i21.sv`, `q/nat.sv`) e l'esito diventa "due risposte", con un motivo che non c'entra.

## 2. MEDIO: il giudice non entra dietro uno xor o una somma di due cose che cambiano

`findings/j/rx.sv` (CRC di Ethernet: `if (last && n == 32'hDEBB20E3) good <= good + 1`), `j/sum.sv` (somma di controllo: `n == 16'hffff`), `j/cmp2.sv` (`acc + p == q`). Ho scambiato il `+` del contatore con un `-` nella traduzione (`tools/hold.py`):

| Circuito | Prova normale (150 istanti) | Prova lunga (2.500) |
| --- | --- | --- |
| `rx.sv` | **same** | different, all'istante 991 |
| `cmp2.sv` | **same** | different, all'istante 1.699 |
| `sum.sv` | **same** | different, all'istante 341 |
| `shiftdet.sv` (parola di sincronismo con al massimo 3 errori), `<=` diventa `<` | **same** | **same** |

- `aimed` torna indietro solo se uno dei due operandi è una costante: per questi confronti non trova nessun numero da provare.
- `mutants.py` fa la prova lunga solo se in 1.000 stati a caso qualcosa è cambiato. Qui non cambia niente, quindi scrive "nothing to see" e non conta l'errore fra quelli non visti. Per `rx`, `cmp2` e `sum` la prova lunga mostra invece che c'era da vedere: la percentuale di errori visti è un po' più alta del vero.
- **Perché MEDIO e non ALTO:** per la lettera della regola "il giudice non vede un valore sbagliato" è ALTO. L'ho messo MEDIO perché l'errore l'ho messo io, nessun valore vero sbagliato è nascosto, tre su quattro escono con la prova lunga, e il piano dice già che si torna indietro solo dietro "una somma con una costante". Il voto è da rivedere da chi decide; l'esito della lettura non cambia.
- **Come si corregge:** per `x ^ y == K` e `x + y == K` scegliere `x` a caso e ricavare `y`. Dove non si può, far dire al giudice quali confronti non sono mai stati veri. In `mutants.py` fare la prova lunga anche quando gli stati a caso non cambiano, o chiamare quella riga "non lo so".

## 3. BASSO: avviso falso nuovo sulle funzioni costanti

`a/m2.sv, m4, m5, n2, n4, l5, l7, r4, r5`. Esempio:

    localparam int L [5] = '{1, 2, 3, 4, 5};
    function automatic int mx(input int k); mx = L[0]; for (int i = 1; i < 5; i++) if (L[i] > mx) mx = L[i]; endfunction

`NOTE a function that is worked out before the circuit is there ... may read past the end of something`. In `base/` non c'era, in tutti e 9. L'indice arriva a 4 e i posti sono 5.

- **Causa:** l'indice tagliato `i[2:0]` porta il segno di `i`. Il 4 in 3 bit con il segno non ci sta, `span` risponde "da -4 a 3" e `at_least` "da 0 a 7". Capita quando i posti non sono una potenza di 2.
- **Correzione provata:** in `span`, per un nodo `SEL`, `signed = False` (un pezzo di vettore non ha mai il segno). Con questa riga i 9 avvisi spariscono, e anche quello vecchio di `while (i < 8 && !v[i])`. L'avviso di `sb5.sv` resta. Non ho rifatto i casi noti con questa riga.

## 4. BASSO: avviso falso nuovo su `==?` e `inside` in un `generate if`

`a/z01.sv ... z07.sv`: `if (P ==? 4'b1??0)`, `if (P inside {4'b1???})`, `if (CFG inside {8'h3?, 8'h4?})`. Esce `a digit x or z as the condition of a generate if ... for the standard it is false, for Verilator and here it is true`. In `base/` non usciva.

- Con `P = 1010` la condizione è vera anche per lo standard: a destra di `==?` la cifra `?` vuol dire "qualsiasi". Icarus dà i nostri valori su `z02, z03, z04`. In `z04` la condizione è falsa per tutti, e l'avviso dice che per noi è vera.
- **Causa:** `true4` non sa calcolare `EQWILD`, `NEQWILD`, `INSIDE` e risponde "?"; la regola nuova `k == "?" and digits(c)` mette l'avviso.
- **Correzione:** calcolarli in `four` (le cifre x/z a destra non contano), o non guardare le cifre a destra di questi operatori.

## 5. BASSO: avviso del filo fermo perso con due copie

`q/x/two.sv`, `two2.sv`, `three.sv`: lo stesso modulo due volte, in una copia il filo è fermo a 0, nell'altra parte da un valore. `quiet` salta tutte le righe che stanno in `self.begun`, che conta per riga e non per copia. Da solo (`q/x/one.sv`) l'avviso c'è; con due copie no. L'esito resta "due risposte", perché l'avviso "processes that start before the first clock edge" copre la riga, ma per quella copia il motivo è falso. Correzione: contare i processi, non le righe.

## 6. BASSO: l'avviso del filo fermo dove non succede niente

`q/r/r16, r20, r25, r30, r33` (`(b == 3) & (b == 4)`, `^{a, a}`, `$signed(a) > 127`...): l'avviso dice che il Verilator normale fa partire il processo una volta. Tutti i modelli danno invece il nostro valore (0 differenze). È prudente; il testo dovrebbe dire "può".

## 7. BASSO: il testo dell'avviso sul predefinito

`a/b6.sv`, `a/a2.sv`, `a/t2.sv`: `logic [3:0] r = a;` con `a = 9` collegata a un registro che parte da 2. L'avviso dice "for the standard, **and here**, it counts only when nothing is connected"; il nostro `r` parte da 9 (letto nella netlist, `init: 9`). I valori sono quelli di Verilator, è sbagliata la frase.

## 8. BASSO: avvisi falsi vecchi su codice normale (ci sono anche in `base/`)

- `while (i < 8 && !v[i])` in una funzione costante (`a/n1, l3, l4`): stessa causa del n. 3.
- `(a != 0) ? y[a] : 0` con `logic [31:1][31:0] y` o `[7:1]` (`a/f3, f5, f6`): "bits that may be read past the end". Con un `if` è uguale; con un array non impacchettato (`f4`) l'avviso non c'è.
- `m[i] <= d` con `m [-8:7]` e `i` di 4 bit con il segno (`a/ac1, ac2, ac6`): l'indice è sempre dentro.
- `y[W[i]] = a[i]` con `W` tabella costante (`a/ae1`).

## A1. AVVISO: il predefinito di una porta collegata, letto da una variabile che nasce con un valore

`a/a3.sv`: `module m(input [3:0] start = 9, ...); logic [3:0] r = start + 1;`, con `start` collegata a un filo che vale 2. Noi e tutte le versioni di Verilator: `r` parte da 10. Nessun avviso. Lo stesso con `initial r = start;` ora si ferma (`a9.sv`).

- Per lo standard il predefinito vale solo se la porta non è collegata, quindi 10 non può uscire.
- **Dubbio:** la variabile prende il valore prima che partano gli `initial`, e il filo può non avere ancora il suo 2. Il valore giusto è 3 oppure x; "un altro valore preciso" vale solo nel primo caso.
- In una tabella (`logic [3:0] tb [2] = '{a, a + 1}`, `a/t3.sv`) il valore resta per sempre; lì esce un avviso, che parla però di `-O0`.
- **Correzione:** togliere il predefinito anche prima dei valori dichiarati (`k < self.statics`), o fermarsi come per gli `initial`.

## Cosa ho verificato / cosa NON ho verificato

- **Quanti circuiti:** 341 scritti a mano o con piccoli programmi (`findings/`), 350 a caso dai miei tre generatori, 168 da quelli degli altri, più le prove automatiche qui sotto. Tempo usato: circa 55 minuti.
- **Skill:** letto tutto `SKILL.md`, `sections/` e `cross-cutting.md`. Il passo "cross-cutting" l'ho fatto io, senza lanciare un altro agente. Codex e la seconda voce non li ho lanciati (vietato dal compito). Non ho scritto nei registri di gstack né lanciato i suoi programmi di controllo, perché scrivono fuori dalla mia cartella: le prove sono i comandi qui sopra.
- **Danni che non si annullano:** nessuno trovato nella differenza; è un programma che legge file e scrive in cartelle sue.
- **Controlli allargati nella differenza (`check.py`, `hidden`; `outcome` di `variants.py`):** letti. Con un avviso "only with -O0" su un registro nascosto un errore nostro resta `unwarned`: **ricavato leggendo il codice, non provato con un circuito**.
- **`settled` e `reached` (causa 209):** 260 circuiti a caso fatti da due generatori miei (`tools/ga_set.py`, `ga_ff.py`): 237 uguali, 23 fermati, nessun valore diverso, nessuna doppia risposta senza avviso. Una corsa in più da 150 non è finita in tempo e non la conto. Altri 50 contro Icarus: 46 uguali, 4 fermati.
- **Porte con un predefinito (201, 212):** 90 circuiti a caso (`tools/ga_hier.py`): 67 uguali, 13 fermati, 10 due risposte con avviso.
- **Filo fermo (210):** circa 150 circuiti scritti (`findings/q`).
- **Tempi (206):** catene di 16 e 32 `localparam` in 16-64 copie: 0,6-2,1 s, in `base/` più di 45 s. `case` completi letti nello stesso processo: da 6,1 a 0,1 s. Moduli che richiamano sé stessi, CRC calcolato da una funzione: sotto i 3 s.
- **Generatori degli altri**, semi 1.880.000.000: `zb_mod`, `beyond`, `given`, `idle`, `m_cdc`, `za_w`, `kf`, 24 ognuno: nessun valore diverso. `test_bounds.py` 6.000 (68.135 espressioni) e `test_graph.py` 800: 0 sbagliate. `typed_check.py` 123 circuiti e `standard_check.py` 7 tipi, 2.100 circuiti: 0 avvisi mancanti.
- **Codice come lo scrive la gente** (FIFO, UART, banco di registri, arbitro, bus con interfacce, moltiplicatore complesso, clock con porta, cache, BTB): 0 differenze, nessun avviso.
- **NON verificato:** i casi noti, le corse lunghe, le 66 famiglie di `scale.py` (le ho solo contate), ChiBench, i chip interi, `variants.py`, `table.py`. Non ho rifatto le percentuali di `CONSEGNA.md`.
