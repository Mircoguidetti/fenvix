> **Trentottesima lettura del giro 12 (29/12/2026): NON pulita.** Rapporto salvato così come l'ha scritto il lettore, sul codice `e9593939`. I rilievi sono corretti dopo questa lettura (`CONSEGNA.md`, cause 297-303).

NON PULITO: 0 CRITICI, 1 ALTO, 0 MEDI, 5 BASSI, 0 AVVISI

Lettore C, "cross-cutting" (trentottesima lettura del giro 12). Nessun valore sbagliato della traduzione: il difetto alto è nel giudice, ed è nato con le ultime correzioni.

| # | Voto | Che cosa | Dove |
|---|---|---|---|
| C1 | ALTO | Il giudice si rompe (`GUASTO: TypeError`) su un array di più di 64 elementi, letto con un indice che cambia, quando il programma di Verilator fa più giri: matrice sistolica 9x9 e 16x16, somma a prefissi su 72 corsie, arbitro a priorità con 66 richieste, massimo ad albero su 128 valori. Il codice di prima (`base/`) gli stessi circuiti li giudicava "0 differenze" | `proof.py:1136`, `Model.equal` |
| C2 | BASSO | Avviso falso: "a cast to less bits of something worked out from a vector with more than one dimension" quando nella stessa espressione ci sono due conversioni giuste | `standard.py`, `early_cut` |
| C3 | BASSO | Avviso falso: "a division by a 0 that never changes" quando il divisore è una variabile locale di una funzione con il valore dato nella dichiarazione (`logic [7:0] k = l \| 1;`), che 0 non può essere | `standard.py`, `leaf`/`span`; testo in `netlist.py:231` |
| C4 | BASSO | Avviso perso con l'ultima correzione: un latch aperto che fa partire **lui stesso** un processo lascia passare l'impulso, e `barred` dice che è chiuso | `netlist.py`, `Netlist.barred` |
| C5 | BASSO | `unseen.py` dice `NOT SEEN` su due circuiti dove lo sbaglio non cambia niente | `unseen.py`, `forgotten` e `apart` |
| C6 | BASSO | Documenti: numeri e una frase rimasti indietro | `PIANO.md` righe 8 e tabella del paragrafo 2, `CONSEGNA.md`, `solver.py:33` |

## C1 (ALTO). Il giudice si rompe su array di più di 64 elementi

Circuito più piccolo (`findings/crash/pfx.sv`), una somma a prefissi come in ogni compressore di zeri:
```
module pfx #(parameter N=72)(input logic clk, input logic [N-1:0] v, input logic [6:0] sel, output logic [6:0] pos);
  logic [6:0] p [N];
  assign p[0] = 7'd0;
  for (genvar i=1;i<N;i++) assign p[i] = p[i-1] + 7'(v[i-1]);
  always_ff @(posedge clk) pos <= p[sel];
endmodule
```
Comando, da `front/` con il codice così come è stato dato: `python3 -I check.py .../findings/crash/pfx.sv pfx - clk=2`
```
pfx.sv GUASTO: TypeError("Argument 'other' has incorrect type (expected bitwuzla.Term, got NoneType)") equal:1136 < settled:1153 < until:1105
```
Lo stesso circuito con `N=64` (`pfx64.sv`): `0 differenze ... proved for all the states`. Con il codice di `base/` e `N=72`: `0 differenze ... NOT PROVED: too large`.

Gli altri che si rompono allo stesso modo:

| Circuito | Che cosa è | Oggi | `base/` |
|---|---|---|---|
| `crash/c3.sv` | matrice sistolica 9x9, risultati in `acc[N][N]` letti per riga | GUASTO | 0 differenze, **proved for all the states** |
| `big/sa16.sv` | matrice sistolica 16x16 (256 moltiplicatori con accumulatore) | GUASTO | 0 differenze, dimostrati 1.142 su 1.795 |
| `crash/d3.sv` | catena di XOR su 100 valori | GUASTO | 0 differenze |
| `crash/d4.sv` | somma a prefissi su 128 | GUASTO | 0 differenze |
| `crash/d9.sv` | massimo ad albero su 128 registri | GUASTO | 0 differenze |
| `wide/wa.sv` | arbitro a priorità, 66 richieste, catena in un array | GUASTO | 0 differenze |

**Perché.** Un array con più di 64 elementi (`SMALL`), letto con un indice che cambia, è un `Term` solo del risolutore. `Model.equal` finisce con `... and None not in (a, b) and LOST not in (a, b) and a == b`: `None not in (a, b)` fa `a == None`, e il `Term` di Bitwuzla con `None` dà `TypeError`. Ci si arriva da `settled`, scritto dopo la trentasettesima lettura, quindi solo quando i giri sono più di quattro.
**Come si corregge.** `not any(x is None or x is LOST for x in (a, b)) and a == b`. Provato nella mia copia: `c3` torna a `0 differenze` (326 su 327 dimostrati), `sa16` dà `0 differenze ... NOT PROVED: too long` in 183 s con la macchina carica, `d9` `0 differenze ... NOT PROVED: too long`; altri dieci circuiti con array da 70 a 256 elementi (`findings/wide/`, `w1`-`w9` e `wb`) con la correzione non si rompono. Attenzione: con la sola correzione `sa16` non dice più quali registri sono dimostrati (`base/` ne dimostrava 1.142), perché il tempo finisce prima: il tempo di `settled` sugli array grandi va guardato insieme.
**Perché ALTO.** È un guasto su codice normale, e l'esito `broken` ferma la prova. `PIANO.md`, paragrafo 4, dice di questi vettori "dalla trentasettesima lettura si dimostrano": sopra i 64 elementi non è vero. Non nasconde niente: si vede.

## C2 (BASSO). Avviso falso su due conversioni nella stessa espressione
`findings/note/b9m.sv`: `assign z[i] = 8'(x[i] >> 1) ^ 8'((9'(x[i]) + 9'(y[i])) >> 1);` con `logic [3:0][7:0] x, y`. Esce l'avviso "for the standard the bits are cut at the end, Verilator and this circuit cut those of `v` first". Non è vero: il conto sta in 9 bit e viene tagliato alla fine, e ognuna delle due metà da sola (`a1.sv`, `a2.sv`) non ha l'avviso; Icarus dà gli stessi valori su `b1`, `b6` e `b9`. `early_cut` parte dalla cima dell'espressione e mette insieme il taglio di una conversione e lo spostamento dell'altra. C'era già in `base/`. Esce spesso: 3 dei miei circuiti a caso (`t22`, `t31`, `t131`) hanno questa forma. **Correzione:** cercare `early` e `deep` dentro la stessa conversione.

## C3 (BASSO). Avviso falso sulla divisione
`findings/note/k1.sv`: `function automatic logic [7:0] f(logic [7:0] a, l); logic [7:0] k = l | 8'd1; return a / k; endfunction`. Esce "a division by a 0 that never changes...". `k` non è mai 0 e cambia. Con `k` scritto su una riga a parte (`j4.sv`), o in un `always_comb` (`k3.sv`), l'avviso non c'è. C'era già in `base/`. L'ho trovato in una funzione normale, l'indirizzo di un burst AXI WRAP (`p6/axi_id.sv`), dove tutti i modelli di Verilator, anche `-O0`, danno i nostri valori.

## C4 (BASSO). Un avviso vero perso con `barred`
`findings/note/e7.sv` (e `eb.sv`, `g2.sv`, `g3.sv`):
```
always_comb begin en = 0; if (c[0] | c[1]) en = 1; end
always_latch if (!clk) l = en;
always_ff @(negedge l) q[3:2] <= d[3:2];
```
Con `base/` c'è l'avviso "a signal that starts processes and that a process writes with = more than once", oggi no. Il latch è aperto quando `clk` è 0 e il processo parte dal latch: l'impulso di `en` passa. Il commento di `barred` dice che in questo caso deve rispondere no ("where the process looks at it the latch is open, and lets everything through"), ma guarda solo se il valore **tenuto** dal latch è visibile mentre entra qualcosa, non se quello che entra arriva dritto al processo. `e2`, `e4`, `e5` (il latch passa da una porta) hanno ancora l'avviso.
**Perché solo BASSO:** lo standard lascia libero l'ordine (4.7), e Icarus su `e7` ed `eb` dà il nostro valore: non ho un simulatore che dia l'altro. **Correzione:** rispondere `False` anche se `reached(q.free, ...)` contiene qualcosa che entra nel latch mentre è aperto.

## C5 (BASSO). `unseen.py` dice NOT SEEN dove il circuito è lo stesso
- `p5/latrf.sv` (banco di registri fatto di latch): `the level of a clock is forgotten`. La traduzione "sbagliata" è lo stesso circuito: 3 prove da 3.000 tick, 2.000 stati a caso e la dimostrazione, 0 differenze (`tools/forget.py`). `forgotten` non fa il secondo confronto che `PIANO.md` promette per ogni sbaglio.
- `p1/clkdiv.sv`: `who wins between 62 and 59 in node 80`, con lo stato `clkdiv.q = 1, ~up:rst_n = 0`: un registro a 1 mentre il reset era attivo, che non può succedere. 25.000 tick dall'inizio: 0 differenze (`tools/mut2.py`).

## C6 (BASSO). Documenti
- `PIANO.md`, riga 8: "Le prime trentasette letture ... non erano pulite", e subito dopo "La trentasettesima lettura e le corse su GitHub devono ancora dirlo": la seconda deve essere la trentottesima.
- `PIANO.md`, tabella del paragrafo 2, righe contate oggi: `cxx.py` 334 (scritto 331), `standard.py` 2.476 (2.427), `position.py` 221 (207), `netlist.py` 2.411 (2.367), `bench.py`+`check.py` 1.068 (1.064), `proof.py` 1.679 (1.360), le prove 4.543 (4.517).
- `CONSEGNA.md`: "I casi noti ora sono 34.130"; `casi/known.tsv` ne ha 34.307. Manca la riga con le prove fatte dopo le correzioni della trentasettesima lettura.
- `solver.py`, riga 33: "On ordinary circuits neither is ever reached". `big/pack128.sv` (compressore di zeri su 128 byte, 4 righe) ci arriva: 92 s di processore di giudizio (`base/` 59 s), e il testo dice quello che non ha provato. La traduzione prende meno di un secondo: per questo non è un rilievo a parte.

## Cose viste che non sono rilievi
- **Tempo del giudice.** La traduzione è sempre veloce (meno di un secondo su tutti i circuiti cronometrati). Il giudice arriva ai suoi tetti su `pack128` (92 s di processore) e su circuiti con prodotti larghi: lo dice nel testo.
- **Una sola somma di prodotti può togliere la dimostrazione a tutto il circuito**, se i clock sono due: in `ai3/t1002.sv` (9 registri, due clock) la domanda difficile su `acc13` consuma i 30 s nel primo momento del periodo, e il testo dice `NOT PROVED: too long` senza nomi, anche se 21 cose su 22 si dimostrano. Anche con `base/` finiva così (`too large`). Il testo lo dichiara, e il paragrafo 4 del piano dice che c'è un tetto: non è un rilievo, ma tenere quello che è già dimostrato costerebbe poco.
- `systolic.sv` e nove circuiti a caso si fermano con "written both on a clock edge and by a combinational process" (il primo posto di una catena scritto con un `assign`). È nel paragrafo 3 del piano, ma è un modo molto comune di scrivere matrici e catene: vale la pena di farlo presto.
- La ripetizione dell'avviso su un latch scritto con `<=` (`scanmux.sv`, `s12.sv`) è già fra gli avvisi di troppo del paragrafo 3.

## Cosa ho verificato / cosa NON ho verificato
**Verificato** (codice `e9593939`, giudice intero salvo dove è scritto):
- Circa 370 circuiti scritti da me: 73 pezzi scritti a mano (moltiplicazioni e somme bfloat16 e a 32 bit, matrici sistoliche, alberi di somme, Booth e Wallace, softmax con tabella, sigmoide, requantizzazione, DMA, AXI, APB, TLB, banchi di registri con byte, memorie a due porte e a due clock, FIFO asincrona, arbitri, crossbar, router con crediti, clock spenti e divisi, scan, codice come lo scrivono HLS, firtool, NVDLA, PULP e OpenTitan), 145 a caso di due generatori miei (`tools/gen_ai.py`, `gen_ai2.py`: pezzi in molti stili, anche con larghezze 33, 17, 11), 43 forme per cercare fermate, il resto per gli avvisi e per il guasto.
- Giudice intero: 218 circuiti uguali, 0 diversi, 0 senza avviso; 10 fermati, tutti con la forma del paragrafo 3; 7 rotti (C1); uno (`t1023`, 12 corsie da 33 bit) oltre i miei 95 secondi, poi 0 differenze pezzo per pezzo in 44 s di processore. Dopo aver trovato C1 ho usato una copia con quella sola riga corretta; il guasto è stato rifatto con il codice originale (`front_orig` nella mia copia).
- Sbagli messi apposta (`unseen.py`) in 37 circuiti: 752 visti, 76 che lasciano lo stesso circuito, 3 in un registro che nessuno vede, 2 `NOT SEEN`, tutti e due falsi (C5). Quindi nessuno sbaglio vero sfuggito, neanche dove il testo dice `NOT PROVED` (`t1002`: 14 visti su 14).
- Icarus 12 su circa 60 circuiti (gli altri non li sa leggere): una differenza sola senza avviso, `rstsync.sv` al tick 0, il fronte da `x` a 0 di un reset, già scritta nel piano.
- Fermate: 43 forme comuni, 4 fermate, tutte nel paragrafo 3 (struct non impacchettata, registro e filo nella stessa variabile), e una che Verilator stesso non accetta.
- Avvisi: 15 forme di clock spento e di `iff` e 16 indici protetti da `? :`, confrontati con il codice di `base/` o ragionati a mano: `narrowed` e `meanwhile` rispondono giusto, `barred` sbaglia in C4.
- Documenti: righe dei file, numero dei casi noti, 81 famiglie di `scale.py`, 16 tipi di `standard_check.py`, le frasi del paragrafo 4 su array e vettori. `COME-FINIRE.md` e `LEGGIMI.md`: niente di falso nei punti guardati.
**NON verificato:** la corsa intera, i casi noti e l'esame ChiBench (vietati qui); i numeri delle corse su GitHub scritti nei documenti; le tabelle e i generatori vecchi, tranne 12 circuiti di `ze_ai` e `ze_pipes`; chip interi; `-O0` su tutti i circuiti (acceso solo su quelli di `p6` e su pochi altri); il lato del C++ letto dall'albero (`proof.py`) riga per riga: l'ho letto in parte, senza trovare regole sbagliate.
