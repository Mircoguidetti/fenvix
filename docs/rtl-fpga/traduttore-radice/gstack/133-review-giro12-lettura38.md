> **Trentottesima lettura del giro 12 (29/12/2026): NON pulita.** Rapporto salvato così come l'ha scritto il lettore, sul codice `e9593939`. I rilievi sono corretti dopo questa lettura (`CONSEGNA.md`, cause 297-303).

NON PULITO: 0 CRITICO, 1 ALTO, 0 MEDIO, 2 BASSO, 2 AVVISO

# Lettore A, trentottesima lettura (commit e9593939, differenza c60d9743..HEAD)

Skill: `review` di gstack, letta la SKILL.md e il file degli specialisti (oggi nella cartella ce n'è uno solo, `cross-cutting.md`; non c'è un file "checklist"). Saltate le parti su push, richieste di unione, telemetria e domande all'utente. Nessun altro agente lanciato. Nessuna modifica fuori dalla mia cartella.

| N | Voto | Che cosa | Dove | Circuiti |
| --- | --- | --- | --- | --- |
| 1 | ALTO | Il giudice si rompe (`GUASTO`, TypeError) su catene e alberi di fili messi in un array di più di 64 parole. È nato con le ultime correzioni | `proof.py:1136`, `Model.equal` | `findings/ai/lz.sv` (lz1, lz4, lz5), `findings/ai/b.sv` (lz), `findings/lp/b.sv` (u3, u6, u7) |
| 2 | AVVISO | Avviso vero perso: un indice dietro una condizione `? :` stretta | `position.py`, `falls` + `tried` | `findings/pos3.sv` (avg_eqk, avg_eqn, avg_rng) |
| 3 | AVVISO | Avviso vero perso: elemento di un parametro array che non comincia da 0 | `standard.py`, `constant_element` | `findings/pa1.sv` (q1) |
| 4 | BASSO | Stessa causa del 3: avviso falso che resta | `standard.py`, `constant_element` | `findings/pa1.sv` (q3) |
| 5 | BASSO | Avviso prudente perso: un latch **aperto** mentre il suo ingresso cambia due volte, e un processo che parte dal latch | `netlist.py`, `barred` | `findings/ck/bar.sv` (b1, b4) |

## 1. ALTO: il giudice si rompe su un albero o una catena in un array grande

Circuito (il massimo di 64 numeri, scritto come albero in un array):

    module u7(input logic clk, input logic [63:0][7:0] d, output logic [7:0] y);
     logic [7:0] h[1:127]; for(genvar i=0;i<64;i++) assign h[64+i]=d[i];
     for(genvar i=1;i<64;i++) assign h[i]= h[2*i]>h[2*i+1] ? h[2*i] : h[2*i+1];
     always_ff @(posedge clk) y<=h[1]; endmodule

Comando: `python3 -I check.py findings/lp/b.sv u7 -`. Uscita:

    GUASTO: TypeError("Argument 'other' has incorrect type (expected bitwuzla.Term, got NoneType)") equal:1136 < settled:1153 < until:1105

Uguale per: un albero di somme di 64 bit (lz1), il conto degli zeri iniziali di 64 bit (lz in ai/b.sv), una catena letta a un posto variabile (lz4), una tabella 8 x 16 fatta un livello alla volta (lz5), uno spostamento a 4 livelli su 80 fili da 1 bit (u6), una catena di struct (u3). Sette circuiti su sette forme diverse.

Perché: `None not in (a, b)` e `LOST not in (a, b)` usano `==`. Quando `a` è un termine del risolutore (un array grande è un termine solo) il confronto con `None` lancia un errore, che nessuno prende. Succede quando il programma di Verilator gira in tondo per più di 4 giri e l'array non è diviso parola per parola.

È nuovo: con il codice di prima (`base/`) lz1, lz2, lz3, lz4, lz5 e lz danno "0 differenze, NOT PROVED: too large", in circa 35 s. Con il codice nuovo l'esito `broken` conta come fallito (`check.FAILED`).

Correzione provata nella mia copia: `a is not None and b is not None and a is not LOST and b is not LOST and a == b`. Con questa lz1, lz4, lz5, lz, u3, u6 e u7 danno 0 differenze, ma `NOT PROVED: too long` (da 40 a 95 s a macchina carica; u3 38 s di processore). Quindi la frase di PIANO.md (sezione 4) "dalla trentasettesima lettura si dimostrano" per gli alberi in un array vale solo fino a 64 parole, o con indici tutti fissi: va scritto. Serve anche un caso noto con un array sopra le 64 parole: non ce n'era nessuno.

## 2. AVVISO: un indice dietro una condizione stretta non ha più l'avviso

    module avg_rng(input logic [255:0] a, input logic [7:0] i, n, ..., output logic y);
     logic [127:-128] v; assign v=a; assign y = (i >= 8'd200 && i < 8'd204) ? v[(i + n) >> 1] : 1'b0; endmodule

L'indice ha 8 bit: per lo standard con i = 200 e n = 60 la somma è 4 e si legge `v[2]`. Verilator fa la somma con più bit e legge da un'altra parte.

- Prima (`base/`): avviso "an index made of a sum...". Adesso: nessun avviso. Senza la condizione l'avviso c'è ancora.
- `FRONT_PLAIN=all check.py`: 0 differenze (tutti i Verilator e noi danno lo stesso valore, per questo è un AVVISO).
- Icarus su avg_rng: `DIFF y at tick 60: Icarus 0, ours 1`.
- Lo stesso avviso manca con `i == 8'd200` e con `i == n + 8'd3`. Su questi due Icarus dice "same", perché con ingressi a caso la condizione non è quasi mai vera: lì il valore giusto l'ho ricavato solo a mano, come sopra.

Perché: la condizione ora butta via i valori che non la rispettano. Con più di 16.384 combinazioni `tried` ne prova solo alcune a caso, e quasi nessuna rispetta la condizione: non trova niente e tace. Con indici piccoli (tutte le combinazioni provate) va bene.

Correzione: se si prova a caso, e nessun valore provato (o pochi) ha rispettato le condizioni, rifare il conto senza condizioni; oppure partire da valori che le rispettano.

## 3. AVVISO e 4. BASSO: l'elemento sbagliato di un parametro array

    module q1(input logic [3:0] a, output logic [3:0] y);
     localparam int W [1:3] = '{4, 7, 4};
     always_comb begin y=0; for (int l=0;l<4;l++) y[W[2]-1-l] = a[l]; end endmodule

`W[2]` vale 7: per lo standard le scritture a 6, 5 e 4 non fanno niente. Verilator, e noi, le mettiamo a 2, 1 e 0.

- Prima: avviso "an index with more bits than it needs". Adesso: nessun avviso. 0 differenze con tutti i Verilator.
- Icarus con 7 scritto al posto di `W[2]` (non legge i parametri array): `Icarus 8, ours b`.
- Con lo stesso array da 0 (`W [0:2]`, q2) l'avviso c'è.
- q3 (`W[3]`, che vale 4 ed è giusto) ha ancora l'avviso, falso: è il BASSO.

Perché: nell'albero del passo `width` la posizione è già contata da 0, e `constant_element` toglie un'altra volta il numero più basso (`k -= min(...)`). Prova diretta con `tools/ce.py`: per `R [4:1]` il traduttore dà a `R[2]` il valore di `R[1]`, e a `R[1]` nessun valore; per gli array che cominciano da 0 è giusto. Correzione: togliere quella riga (e provare `[1:4]`, `[4:1]`).

Ho cercato se lo stesso sbaglio toglie anche un avviso dove Verilator ha due risposte (sarebbe ALTO): 21 circuiti (`en.sv`, `en2.sv`, `en3.sv`), nessuno: gli avvisi c'erano dove servivano.

## 5. BASSO: `barred` non guarda il latch aperto

    module b1(input logic clk, a, output logic [3:0] n); logic p, l; initial begin p=0; n=0; l=0; end
     always @(posedge clk) begin p<=0; if(a) p<=1; end
     always_latch if(clk) l=p; always @(posedge l) n<=n+1; endmodule

`p` va a 0 e poi a 1 mentre il clock è alto, cioè quando il latch è aperto. Prima c'era l'avviso "writes with <= more than once"; adesso no. Con `=` (b4) succede lo stesso. Con un `assign l = p` al posto del latch (b2) l'avviso c'è, e Icarus dà davvero un altro valore (`Icarus 2, ours 1`).

Perché: `barred` chiede solo che non succedano insieme "il latch lascia entrare" e "il processo guarda il valore tenuto". Quando il processo parte dal latch stesso, a latch aperto vede direttamente l'ingresso, e questo non viene chiesto. Un circuito dei generatori ha la stessa forma: c_hz_1 (`negedge w6`, con w6 aperto da `ck`).

Il voto è BASSO e non AVVISO: qui Icarus dà il nostro stesso valore, e per lo standard l'ordine fra il latch e la seconda scrittura è libero, quindi non c'è un solo valore giusto. Per il clock spento con un latch (`clk & l`, latch aperto con `!clk`) togliere l'avviso è giusto.

Correzione: dire di sì solo se il segnale del processo, a latch aperto, non dipende da quello che entra nel latch.

## Cosa ho verificato

- Letto tutto il diff nuovo e quasi tutto `proof.py`; di `position.py`, `standard.py`, `netlist.py`, `check.py`, `execute.py` solo le parti toccate o vicine.
- Circa 200 circuiti scritti a mano: matrici di moltiplicatori, somme in virgola mobile, FIFO su uno e due clock, memorie con byte enable e due porte, clock spenti con latch, arbitri, crossbar, reti ad anello, interfacce, struct, CRC, divisori, catene e alberi in vettori e array, scambi di clock, indici con il segno. Circa 150 passati dal giudice, gli altri solo per gli avvisi. Fuori dai rilievi: nessuna differenza, e fermate solo su forme scritte nel piano o vicine (registro o latch in un array misto a fili).
- `unseen.py` su 29 miei circuiti (2 non si traducono, 1 è quello del rilievo 1, 1 non ha finito nel tempo): nessun `NOT SEEN`. Con sbagli di altro tipo messi da me (`tools/more.py`: clock spento perso, reset perso o con un altro valore, scritture in memoria perse, sempre fatte o altrove, uscite girate) su 17 circuiti: nessuno sfuggito in silenzio (uno, in g2, non visto ma il testo dice che lì non è dimostrato).
- `test_proof.py 80 3801`: 314.435 valori, tutti giusti.
- Avvisi di prima contro avvisi di adesso su 1.025 circuiti dei generatori (semi da 2.037.000.000 in poi). Spariti: 9 circuiti per i segnali che fanno partire processi, 2 per le letture prima della scrittura. Guardati a mano 7: in 6 (c_g_quiet_0, c_ze_acc_2, c_hd_2, c_p_units_3, c_z_dfg_3, c_gloop_0) toglierli era giusto, in uno (c_hz_1) è la forma del rilievo 5. Gli altri 4 non li ho guardati a fondo.
- 11 circuiti a caso pieni di scritture a pezzi (`tools/genw.py`): 0 differenze in quelli finiti; tre superavano 80 s a macchina carica, due rifatti da soli prendono circa 45 s di processore.
- Tempi: matrice 16 x 16 che si traspone 3 s, albero di 15 sommatori in virgola mobile 16 s, crossbar 16 x 16 con arbitri 22 s.

## Cosa NON ho verificato

- La lista intera dei casi noti e le corse lunghe; i file di ChiBench dal 4.000 in poi (mai aperti).
- Con `FRONT_PLAIN=all` solo i circuiti dei rilievi 2 e 3, quelli delle due risposte e gli `iff`; gli altri con il giudice normale.
- `cxx.py`, `solver.py` e `by_hand.py`: letto solo il diff, nessuna prova fatta apposta. `graph.py`, `moment.py`, `schedule.py`, `early.py`: non letti.
- I conti di CONSEGNA.md e PIANO.md, tranne la frase del rilievo 1.
- Se con la correzione del rilievo 1 un array sopra le 64 parole si può anche dimostrare: nei sette provati finisce sempre il tempo.

Pre-Landing Review: 5 issues (1 critical nel senso della skill, cioè il rilievo 1; 4 informational). Gate edits: none: revisione in sola lettura, nessuna prova allentata trovata nel diff.
