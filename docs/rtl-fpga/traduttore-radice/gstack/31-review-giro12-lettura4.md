> **Quarta lettura del giro 12 (24/12/2026): NON pulita.** Rapporto salvato così come l'ha scritto il revisore, sul codice `b4113c57`. Ogni rilievo critico e alto è stato rifatto da chi scrive il codice, ed era vero. A1 e A2 corretti (A1 ora si ferma, A2 ha il suo avviso), M1, M2 e M3 corretti (`i < len` a 10 bit: da oltre 520 s a 16 s), B1 e B2 corretti nel piano. La correzione deve ancora passare da revisori nuovi (quinta lettura). I circuiti citati sono in `lab/rtl-fpga/traduttore-radice/casi/round12/pass4/reviewer_a/`, i generatori in `casi/round12/generators/` (`gen_a`...`gen_h` lì si chiamano `q_a`...`q_h`).

NON PULITO: 0 CRITICO, 2 ALTO, 3 MEDIO, 2 BASSO

# Lettura A, giro 12, quarta lettura (skill gstack `review`, full review, `--all-specialists`)

Base del diff `4e21426c`, parte più nuova `0861210a..HEAD`. Il codice sotto esame non è stato cambiato: le correzioni sono provate solo in una copia (`fix/`, differenze in `findings/correzioni_provate.diff`).

| N. | Voto | Cosa succede | Nato con | Prova |
| --- | --- | --- | --- | --- |
| A1 | ALTO | Un registro scritto con `<=` su un fronte di un segnale interno e letto sull'altro fronte, quando il segnale sale e scende nello stesso istante: valore diverso da Verilator, senza NOTE. `check.py` dice `DIFFERENZA` | c'era già in `0861210a` | `findings/C1_both_edges.sv`, `findings/A1b_ripple.sv` |
| A2 | ALTO | Un processo con clock scrive una variabile con `=` e poi legge un filo fatto con quella variabile: due risposte di Verilator, senza NOTE | c'era già in `0861210a` | `findings/A2_wire_of_blocking.sv` |
| M1 | MEDIO | NOTE falsa "a vector or an array that a process writes in part..." su codice molto comune | `0861210a..HEAD` | `findings/M1_notes.sv` |
| M2 | MEDIO | NOTE falsa "in a loop that Verilator leaves as a loop" su cicli piccoli, che Verilator invece svolge | `0861210a..HEAD` | `findings/M2_loops.sv` |
| M3 | MEDIO | Cicli con limite variabile (`i < len`): il tempo cresce circa col cubo; 9 bit = 336 s | c'era già (`eb366553`) | `findings/A1_len.sv` |
| B1 | BASSO | `$value$plusargs` e `$test$plusargs` si fermano (con messaggio) ma non sono nell'elenco della sezione 3 | non controllato | `tools/b3.txt` |
| B2 | BASSO | Il piano dice 1.412 righe di file di prova; `wc` ne conta 1.413 | - | `wc -l` |

Comando usato per tutte le prove, dalla cartella `front/`: `python3 -I check.py FILE TOP - clk=2`.

## A1 (ALTO): scritto su un fronte, letto sull'altro, nello stesso istante

```verilog
module C1(input clk, input [7:0] d, output logic [7:0] a, b);
  logic dv, x;
  always @(posedge clk) dv = ~dv;
  always @(posedge dv)  x  = ~x;
  wire m = dv ^ x;                 // sale e scende nello stesso istante
  always @(posedge m) a <= a + d;
  always @(negedge m) b <= a;
endmodule
```
Uscita: `DIFFERENZA tick 0: register C1.b: ours 0x0, Verilator 0x8b (218 in all)`, nessuna NOTE.
Confronto con 5 modelli di Verilator (normale, `-O0`, `-O3`, pubblico, pubblico `-O0`): tutti e 5 diversi da noi in 834 istanti su 1.200.

Caso più vicino al vero, `A1b_ripple.sv` (contatore a 4 bit in cascata, `strobe = q[1:0] == 2`, scritto e letto sui due fronti di `strobe`): `DIFFERENZA tick 11: register A1b.last: ours 0x7, Verilator 0xd0 (41 in all; NOTE ... A1b.q)`. La NOTE parla di `q`, non di questo punto. Qui il modello normale e `-O3` sono uguali a noi, gli altri tre diversi in 772 istanti su 1.200: quindi due risposte.

**Chi ha ragione.** Per lo standard il `<=` arriva dopo tutta la parte attiva, quindi il nostro valore (il vecchio `a`) è quello giusto. Per questo non è CRITICO. È ALTO perché il modello del cliente dà un altro valore e noi non lo diciamo. Verilator considera i due fronti dello stesso segnale mai attivi insieme (`V3OrderMoveGraph.cpp:98-130`, `domainsExclusive`) e non mette ordine fra i due processi.

**Ho provato a smentirlo.** Restano uguali: divisore fatto con `<=`, processi con più segnali nella lista, scrittura con `=`, memoria e DDR sui due fronti del clock vero, SPI, clock gating.

**Codice:** `netlist.py:891`, `turn()`: tutti i processi rimasti leggono il valore vecchio dei `<=`.

**Correzione.** Provata: fermarsi quando due processi su fronti opposti dello stesso segnale partono in passaggi diversi e uno legge ciò che l'altro scrive con `<=`. Ferma C1 e le varianti, lascia passare i casi comuni qui sopra. È però troppo severa: ferma anche un caso oggi uguale (`findings/h/rip.sv`). Meglio leggere l'ordine dall'albero, oppure dare una NOTE.

## A2 (ALTO): un filo letto dopo aver scritto con `=` ciò da cui è fatto

```verilog
module A2(input clk, input [3:0] d, output logic [3:0] total, output logic [3:0] next);
  wire [3:0] plus1 = total + 4'd1;
  always @(posedge clk) begin
    total = d;
    next  = plus1;
  end
endmodule
```
Uscita: `DUE RISPOSTE SENZA AVVISO: DIFFERENZA tick 1: output next: ours 0x1, Verilator 0x9 (157 in all)`. È lo stesso in `0861210a`.

C++ letto: il modello normale fa `total = d; next = 1 + total` (valore nuovo); quello con `--public-flat-rw` fa `next = plus1` prima di aggiornare `plus1` (valore vecchio, come noi). Sul circuito gemello `w1` (`findings/h/w.sv`) il modello normale e `-O3` sono diversi da noi in 580 istanti su 1.200; `-O0` e i due pubblici in nessuno.

**Chi ha ragione.** Per lo standard l'`assign` è un processo a parte: può ripartire solo quando il simulatore lascia il blocco. Noi diamo il valore vecchio, che è ammesso e di solito atteso. Ma il Verilator con le opzioni normali dà quello nuovo, e la regola R5 del piano (`PIANO.md:104`) promette un avviso quando le risposte sono due: su questa forma non è vera.

**Codice:** `netlist.py:115`, `remarks()`: manca il caso.

**Correzione provata:** ricordare in `execute.py`, a ogni lettura, le variabili già scritte con `=`; in `remarks()` dare una NOTE se il filo letto dipende da una di quelle. I 6 circuiti `w1..w6` diventano `VERILATOR HA DUE RISPOSTE`; tre circuiti che non devono avere la NOTE (`findings/h/wneg.sv`: lettura prima della scrittura, scrittura con `<=`, filo che non c'entra) restano senza.

## M1 (MEDIO): NOTE falsa su vettori riempiti in un ciclo

Cinque circuiti: gray→binario, somma con riporto, OR a catena, catena di somme, struct riempita campo per campo. Esempio:
```verilog
always_comb begin b[7] = g[7]; for (int i = 6; i >= 0; i--) b[i] = b[i+1] ^ g[i]; end
```
Uscita: `0 differenze (...; NOTE a vector or an array that a process writes in part and then reads as a whole, or in bits that it does not write itself: ... g2b.b at line 1 ...)`. Con `0861210a` nessuna NOTE su nessuno dei cinque. Con tutti i modelli (`FRONT_PLAIN=all`) 0 differenze.

**Perché conta:** la NOTE copre tutto ciò che il processo scrive, quindi può far passare per "due risposte" una differenza vera in quel processo.

**Codice:** `execute.py:312` guarda se `lsbp` è di tipo `CONST` (l'indice di un ciclo non lo è, anche se il valore è noto); `execute.py:287` usa `halfway`, che resta acceso anche quando la variabile è ormai scritta tutta.

**Correzione provata:** usare il valore calcolato di `low` e chiedere che il valore di adesso contenga ancora quello vecchio. La NOTE sparisce nei casi falsi e resta in due casi veri (`part5`, `part9`).

## M2 (MEDIO): NOTE falsa sui cicli piccoli

```verilog
always_ff @(posedge clk) begin q[0] <= d; for (int i = 1; i < 8; i++) q[i] <= q[i-1]; end
```
Uscita: `0 differenze (...; NOTE a register written with <= and read again in a loop that Verilator leaves as a loop: ... shr.q ...)`. Con `0861210a` nessuna NOTE. Lo stesso per `cnts`, `rr4`, `shr32`, `sync`.

**La frase non è vera:** contando i `LOOP` dopo ogni pass, in `shr` e `cnts` diventano 0 al pass `unroll`; restano solo oltre 64 giri (`shr65`).

**Codice:** `execute.py:79, 284, 520` (`turned`, `turning`) guardano l'albero dopo `active`, cioè prima di `unroll`.

**Correzione (non provata):** guardare se il `LOOP` c'è ancora nell'albero dopo `unroll`, oppure escludere i cicli con al massimo 64 giri fissi.

## M3 (MEDIO): tempo dei cicli con limite variabile

```verilog
always_ff @(posedge clk) begin keep <= '0; for (int i = 0; i < len; i++) keep[i] <= 1'b1; end
```
| `len` | Tempo del giudice intero |
| --- | --- |
| 8 bit (`mask8`) | 17-40 s secondo il carico della macchina |
| 8 bit con somma (`sum8`) | 73 s |
| 9 bit (`mask9`) | 336 s |
| 10 bit (`mask10`) | oltre 520 s: fermato da me, non finito |

**Codice:** `graph.py:294`, `never()`: a ogni giro del ciclo riprova tutti i valori di tutta la catena di condizioni.

**Correzione provata:** tenere i valori già calcolati per ogni nodo. La sola traduzione passa da 40,8 a 0,4 s (`mask8`) e a 0,6 s (`mask9`), con 0 differenze su `mask8`.

**Perché MEDIO e non ALTO:** molti strumenti di sintesi rifiutano un limite variabile, quindi non lo considero codice ordinario. Questo sulla sintesi non l'ho verificato con uno strumento. Se chi legge lo considera ordinario, per la regola sui minuti diventa ALTO.

## Specialisti (fatti da me, uno dopo l'altro)

| Specialista | Esito |
| --- | --- |
| Testing | A1, A2: nessuna delle due forme dà un avviso; servono due casi noti nuovi |
| Maintainability | M1, M2 |
| Performance | M3; altri 20 circuiti normali di prova in 2-15 s |
| Security | nel diff nessuna shell, comandi passati come liste, nessun segreto visto |
| Data / API | niente da segnalare |
| Cross-cutting | a parte (altro lettore) |

**Pre-Landing Review:** 5 rilievi da correggere (A1, A2, M1, M2, M3), 2 minori. Non ho scritto su GitHub né cambiato il codice. Avrei chiesto: per A1, fermata o NOTE? Consiglio l'ordine letto dall'albero e, se non si può, la NOTE.
**Gate edits:** il giudizio per nome in `check.py` è cambiato; l'ho provato con 40 errori rari messi apposta: 37 visti, 3 mai accaduti nella prova (quindi uguali), nessuno scusato.
**Strumenti gstack:** i programmi in `~/.claude/skills/gstack/bin` non ci sono, quindi niente registro della revisione. Codex non è installato: il secondo parere sono gli altri lettori.

## Cosa ho verificato / cosa NON ho verificato

**Verificato (circa 2.300 circuiti):**
- circa 180 scritti a mano (UDP, tri-state, porte, enum, stream, funzioni, package, generate, clock gating, FIFO asincrone, memorie, 20 di velocità);
- 343 mutazioni di casi noti: nessun problema;
- 140 dei generatori del progetto con il conteggio finale (semi 951001000-069 e 951003000-069), più altri di `c_multi`, `c_small` e `a_jump` (semi 951002xxx e 951006xxx) che non ho contato, con tutti i modelli: solo uguali, fermate, due risposte con NOTE o rifiuti di Verilator;
- 984 del mio generatore `gx` (clock interni, due fronti, reset), sulla copia con la correzione di A1: 908 uguali, 23 due risposte con NOTE, 53 fermate, nessun problema;
- circa 620 del mio generatore `gy`: 1 problema, cioè A2; più 60 sulla copia corretta: 48 uguali, 10 fermate, 2 due risposte con NOTE;
- 40 errori messi apposta per provare il giudice;
- i conteggi di `gen_twice` scritti nel piano (136.900, 99.812, 37.088): giusti.

**NON verificato:**
- l'elenco intero dei casi noti e le corse lunghe (vietati qui), quindi nemmeno le mie correzioni contro quell'elenco;
- i file di ChiBench dal posto 4.000 in poi: mai aperti;
- quanto spesso A1 e A2 capitano nel codice vero: non l'ho contato;
- gli altri numeri del piano, a parte quelli scritti sopra;
- un simulatore diverso da Verilator: il "valore dello standard" viene dal ragionamento sulle regole, non da un secondo programma.
