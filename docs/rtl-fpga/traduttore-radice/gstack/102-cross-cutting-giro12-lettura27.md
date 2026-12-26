> **Ventisettesima lettura del giro 12 (26/12/2026): per questo lettore pulita; nell'insieme NON pulita** (un critico in `100`). Rapporto salvato così come l'ha scritto il revisore, sul codice `b131eb54`. I rilievi sono corretti dopo questa lettura (`CONSEGNA.md`, cause 168-182). Circuiti: `lab/rtl-fpga/traduttore-radice/casi/round12/pass27/reviewer_c/`; righe con il valore giusto: `casi/tables/r27_a.txt` e `r27_c.txt`.

PULITO — CRITICO 0, ALTO 0, MEDIO 1, BASSO 3, AVVISO 1

Lettore C (trasversale), lettura 27, HEAD b131eb54. Metodo "regola per posto". Tutto è in `/tmp/rev_g27_c`: circuiti in `findings/`, tabelle e programmi in `tools/`.

| # | Voto | Cosa | Riga | Prova |
|---|---|---|---|---|
| 1 | MEDIO | Ferma falsa: un array con più di 256 elementi e un primo contenuto `'{default: '0}` o `'{...}` non passa; lo stesso con un `for` passa. Non è nella sezione 3 del piano | `execute.py:574` | `findings/time/{rw,rf,r512}.sv` |
| 2 | BASSO | L'avviso "make one module for both" esce, e dice una cosa falsa, quando le due larghezze sono diverse: lì Verilator fa due moduli | `standard.py:665`, `1026-1037` | `findings/m1.sv`, `findings/ord/ord.sv` |
| 3 | BASSO | Tempo: `still()` (nata nell'ultima modifica) cresce più che in proporzione con i numeri con cifre `x` dentro la stessa espressione: 70 s contro 5 s di prima | `standard.py:1557-1590` | `findings/time/tx1600.sv`, `dec512.sv` |
| 4 | BASSO | Avviso falso su `if (n < 4) v[n] <= ...` e `case (n) 0,1,2,3: v[n] <= ...` | `execute.py:394` | `tools/t15.txt` righe 14 e 19 |
| 5 | AVVISO | Manca l'avviso quando la lettura in parte fuori da un vettore sta in un valore calcolato prima del circuito (`localparam Q = P[1 -: 4] >> 2`) | `standard.py`, `partly()`, circa 975-1010 | `findings/c/o1.sv`, `o2.sv`; `tools/t1.txt`, `t14.txt` |

I comandi si lanciano dopo `source /tmp/rev_g27_c/env.sh` (che porta in `front/`), con `R=/tmp/rev_g27_c`. `tools/note.py` traduce e stampa gli avvisi.

## 1. MEDIO: array grande con un primo contenuto scritto tutto insieme

Circuito: `logic [31:0] mm [512] = '{default: '0};` più una scrittura e una lettura normali.

    python3 -I $R/tools/note.py $R/findings/time/{rw,rf,r512,rl}.sv
    == time/rw.sv   STOP line 1: array made by a CONSARRAY
    == time/rf.sv   STOP line 1: array made by a CONSARRAY
    == time/r512.sv STOP line 1: array made by a CONSARRAY
    == time/rl.sv   note in 0.3s: []            (lo stesso array riempito con un `for`: passa)

- Si fermano: `= '{default:'0}` nella dichiarazione, `initial mm = '{default:'0}`, la lista di valori `'{...}`, e `mm = '{default:'0}` in un `always_comb` (provato con 300 elementi).
- Con 256 elementi passa; con 257, 300, 512 e 1.024 si ferma.
- Una `localparam` da 1.024 o 2.048 elementi passa.
- Il piano (sezione 3) elenca le memorie grandi "con un primo contenuto **diverso da 0**". Qui il contenuto è 0, ed è un modo comune di scriverlo.
- Correzione: in `whole()` accettare anche il nodo CONSARRAY (e INITARRAY), come fa già `netlist.py:755` e `822` in altri posti. Se no, scriverlo nel piano e dare un messaggio che si capisca.

## 2. BASSO: avviso sui moduli uniti, falso con larghezze diverse

Circuito `findings/m1.sv`: `w #(5) u(...)` e `w #(4'd5) v(...)`, con `$bits(P)` in uscita.

    python3 -I $R/tools/note.py $R/findings/m1.sv
    == m1.sv  ["two instances that give the same number with another width or sign ... Verilator, and this circuit, make one module for both ..."]

- Le uscite sono giuste (32 e 4) e i moduli sono due: l'avviso dice una cosa che non succede.
- `V3Param.cpp` 1685-1698 toglie larghezza e segno dal nome solo per le costanti di 32 bit senza x. Con le altre larghezze il nome è diverso.
- In `tools/t6.txt` si uniscono davvero solo le righe con 32 bit e segno diverso (271, 280, 307, 316). Non si uniscono 5 con 4'd5, né 4'd3 con 4'sd3.
- Esce su codice normale: `dff #(.RESET(1))` accanto a `dff #(.RESET(1'b1))` (`findings/ord/ord.sv`, riga 57).
- Correzione: in `merged()` dare l'avviso solo se le due larghezze sono 32 e i segni diversi. Correggere anche il testo.

## 3. BASSO: tempo di `still()`

    cd $FR; python3 -I $R/tools/tim.py $R/findings/time/tx1600.sv

| Circuito | Tempo degli avvisi |
|---|---|
| catena di `?:`, una cifra `x` in ogni valore, 400 / 800 / 1.600 rami | 9,6 / 14 / 70,4 s (versione d89bdff4, 1.600 rami: 5,2 s) |
| decodificatore con `{8'h.., 4'bxxxx, a[..], 16'hxxxx}`, 512 righe | 25 s |
| concatenazione di `a[k], 7'bxxxxxxx`, 512 / 1.024 pezzi | 5,0 / 30,1 s |

- Profilo: 46 secondi su 51 sono in `still`, `named`, `walk`. Da ogni numero con `x` si risale tutta l'espressione e si rileggono ogni volta tutti i vicini.
- Non è ALTO: sono misure più grandi del codice normale. Le forme normali grandi vanno bene (multiplexer da 1.024: 2,9 s; 1.200 istanze: 9,1 s).
- Correzione: ricordare il risultato di `named` per ogni nodo e raccogliere i vicini una volta sola per nodo.

## 4. BASSO: avviso falso con l'indice già protetto

    logic [7:0] v [4]; always_ff @(posedge clk) if (n < 4) v[n] <= a[7:0];      // n ha 3 bit
    NOTE an index with more bits than it needs: a write past the end goes to another element ...

- La scrittura oltre la fine non può succedere. Lo stesso con `case (n) 0,1,2,3: v[n] <= ...`.
- Il piano (riga 158) ammette questo limite solo per l'altro avviso, "bits that may be written past the end".
- Correzione: aggiungerlo a quella frase del piano, oppure guardare la condizione del percorso.
- Comando: `python3 -I $R/tools/tabseq.py $R/tools/t15.txt`.

## 5. AVVISO: lettura in parte fuori, in un valore calcolato prima

    localparam logic [7:0] P = 8'hb5; localparam logic [15:0] Q = P[1 -: 4] >> 2; assign y = Q;

- I tre modelli di Verilator e noi diamo 0. Per lo standard è 1: i due bit che esistono valgono 01, e dopo `>> 2` quelli fuori non contano più. `note.py` su `c/o1.sv` e `c/o2.sv` stampa `[]`.
- Manca in: `localparam` (con tipo, senza tipo, `int`, di package), parametro di un'istanza (per posizione, per nome, `defparam`), `case` di un `generate`.
- Vale per vettori `[7:0]`, `[8:1]`, `[0:7]`, campi di struct, elementi di array.
- L'avviso c'è, invece, in: `if` di un `generate`, `enum`, funzioni, codice normale.
- 12 righe su 440 in `t1.txt`, 49 su 612 in `t14.txt`.
- Causa: `partly()` cerca i posti usati solo nell'albero finale (`t.wide`), dove questi valori sono già numeri.
- Correzione: guardare anche i valori calcolati prima, nel primo albero.

## Osservazioni, non contate

- `for (genvar g...) always_comb begin mm[g] = 0; if (n < 5) mm[g][n] = a[g]; end` con `mm` impacchettato diventa un latch con 3 registri in un circuito solo combinatorio (`findings/c/l1.sv`). I valori sono giusti. In un circuito più grande (`t4.txt`) ha dato un avviso falso su un latch.
- `v <= {v[N-2:0], c}` con `N = 1` dà l'avviso della lettura fuori, che lì è innocua (`t15.txt`, riga 25).

## Cosa ho verificato

Nessun valore sbagliato in silenzio e nessuna coppia di risposte diverse di Verilator senza un avviso.

| Prova | Quanti | Esito |
|---|---|---|
| Circuiti interi col giudice, `FRONT_PLAIN=all`: due clock, `iff`, latch, clock con porta (a, b) e porte, nomi strani, reset (e) | 60 | 58 uguali; 1 con due risposte e l'avviso; 1 rifiutato da Verilator |
| Un progetto normale di circa 17 moduli | 1 | 0 differenze |
| Letture in parte fuori x posti (t1) | 440 | 12 avvisi mancanti: n. 5 |
| Costanti di 22 origini x divisione per 0 o fuori (t2) | 440 | niente senza avviso; 60 rifiutate per un errore mio di sintassi |
| Parametri senza tipo (t6) | 394 | n. 2 |
| 10 regole di `standard.py` x 39 posti, con clock (t8) | 390 | 0 mancanti; 80 rifiutate |
| Codice normale contro lo standard (t9, t15, t17) | 271 | 3 avvisi falsi: n. 4 e osservazione su N = 1 |
| Costrutti comuni (t10) | 35 | n. 1, più ferme già elencate |
| Cifre `x` x usi, 3 modelli (t11) | 1.276 | 1.221 uguali, 55 rifiutate |
| Cicli e scritture a pezzi, valori iniziali, liste di eventi (t12, t13, t16) | 693 | niente senza avviso |
| Forme calcolate prima x posti (t14) | 612 | 49 avvisi mancanti: n. 5 |
| Origine del clock x uso, due clock, tre coppie di periodi (t7q) | 540 | niente senza avviso |
| Le forme di clock allargate a 100 bit (w1) | 700 | niente senza avviso |
| Task, funzioni, salti, primitive, streaming, più driver (t20) e altre piccole (t3, t4, t5, t18) | oltre 185 | niente senza avviso |
| Circuiti cambiati a caso, con due e tre clock (`tmp/loop*.out`, 46 semi da 100) | circa 4.600 | niente senza avviso |

## Cosa NON ho verificato

- Icarus: non l'ho usato per ogni riga; il valore giusto per lo standard nelle tabelle l'ho scritto io. Alcune righe avevano un mio errore, trovato e tolto dai risultati.
- `$sampled`, `$past`, `$rose` su un ingresso che fa partire un processo: il traduttore si ferma (ferma già elencata) e il resto di quel gruppo di righe salta. Nei circuiti cambiati a caso alcuni gruppi si sono persi così.
- La lista nota intera e le prove lunghe del progetto (vietate dal compito); ChiBench non l'ho aperto.
- `findings/time/dec1024.sv` non l'ho cronometrato.
- Le correzioni proposte: non le ho scritte né provate.
