> **Quarantaduesima lettura del giro 12 (30/12/2026): NON pulita.** Rapporto salvato così come l'ha scritto il lettore, sul codice `2ae6b1f7`. I rilievi sono corretti dopo questa lettura (`CONSEGNA.md`, cause 333-337).

NON PULITO: 0 CRITICI, 1 ALTO, 2 MEDI, 0 BASSI, 1 AVVISO

# Lettura 42, lettore B (revisore esterno), 30/12/2026, commit 2ae6b1f7

**In una riga:** nessun valore sbagliato e nessuno sbaglio scusato dal giudice. Resta un circuito comune (griglia 64x64 in vettori impacchettati, dove ogni cella rilegge sé stessa) che non sta nei 3 GB del giudice: è la causa 327 chiusa a metà.

| N. | Voto | Che cosa | Circuiti | Dove | Nato con l'ultimo diff? |
| --- | --- | --- | --- | --- | --- |
| A1 | ALTO (tempo e memoria) | Griglia impacchettata scritta come "stato prossimo" (`acc_d = acc_q; if (clr) acc_d[i][j] = 0; if (en) acc_d[i][j] = acc_d[i][j] + ...`): il costo cresce ancora con il quadrato delle celle. 64x64 con due vettori finisce i 3 GB; con array normali 12 s e 229 MB | `acc2.sv`, `acc.sv`, `tn.sv` | `execute.py`, `Values.__getitem__` (206) e `value` (315) | no, la causa 327 l'ha corretta solo dove nessuno rilegge |
| M1 | MEDIO (fermata falsa, non nella sezione 3) | Array di struct scritto campo per campo nei due rami di un `if`, poi riletto nello stesso processo: "a loop of logic without a register" | `ag.sv` mshr, mshr_c; `af.sv` f1 f2 f4 f6 f7 | `execute.py`, `joined` di `Runner` (878) | no, la causa 328 è chiusa a metà |
| M2 | MEDIO (fermata falsa, non nella sezione 3) | Memoria a più porte con byte enable: `generate for` sulle porte e un ciclo sui byte, con `<=`: "written by more than one process on the same edge" | `dp3b.sv`, `dp.sv` dp3 | `netlist.py`, `check_order` (1604-1630) | no |
| V1 | AVVISO | Una funzione usata nel circuito con numeri giusti e in un `localparam` (o in un `generate if`) con un numero fuori: l'avviso che c'era è sparito, e il valore non è quello dello standard | `ga.sv` a4; `gb2.sv` b4 b5 b8 | `standard.py`, `given_there` (2012) | **sì** (causa 331) |

I circuiti sono in `/tmp/rev_g42_b/findings/n/`, gli strumenti in `/tmp/rev_g42_b/tools/`. Prima di ogni comando: `. /tmp/rev_g42_b/env.sh; export FRONT_PLAIN=all`.

## A1. ALTO: griglia impacchettata dove ogni cella rilegge sé stessa
```
logic [N-1:0][N-1:0][31:0] acc_q, acc_d; logic [N-1:0][N-1:0][15:0] cnt_q, cnt_d;
always_comb begin acc_d = acc_q; cnt_d = cnt_q;
 for (int i...) for (int j...) begin
  if (clr) begin acc_d[i][j] = '0; cnt_d[i][j] = '0; end
  if (en) begin acc_d[i][j] = acc_d[i][j] + a_q[i][j] * w_q[i][j]; cnt_d[i][j] = cnt_d[i][j] + 16'd1; end end end
```
`tools/tm.py FILE TOP N=...` fa solo traduzione e avvisi. I secondi sono di processore.

| Circuito | Lato | Traduzione | Avvisi | Memoria |
| --- | --- | --- | --- | --- |
| `accs`, due vettori | 32 | 2,2 s | 2,5 s | 305 MB |
| `accs` | 45 | 7,2 s | 7,8 s | 1.030 MB |
| `accs` | 64 | finita | **si rompe: `MemoryError`, `Cannot allocate memory` con un tetto di 3 GB** (`check.MEMORY`) | più di 3 GB |
| `accu`, uguale ma con array normali | 64 | 6,4 s | 5,4 s | 229 MB |
| `accn`, un solo vettore che si rilegge | 64 | 19,2 s | 17,9 s | 2.115 MB |
| `acco`, stesso circuito senza rileggere (`clr ? 0 : acc_q[i][j]`) | 64 | 6,3 s | 5,2 s | 186 MB |

Il giudice intero su `accs` con N=64 e i suoi 3 GB (`tools/one64.py`): `('slow', 'more than 400 s')`. Non ho misurato il giudice sulla versione con array normali, quindi questo da solo non prova che la colpa sia dei vettori impacchettati: lo provano le righe della tabella.

- Dai lati 32 e 45, a 64 mi aspetto circa 4,2 GB e un minuto: è una stima. Con più memoria finisce.
- Sono gli stessi numeri del rilievo C1 della lettura 41 (lato 44: 1.030 MB), votato ALTO: per questo il voto è lo stesso.
- **Il piano dice il contrario.** Sezione 3: "resta lento solo con un riporto", "cioè dove ogni bit rilegge quello prima". Qui il riporto non c'è: ogni cella rilegge solo sé stessa.
- Ho provato a darmi torto: se si decide che è lo stesso limite del riporto, il voto scende, ma la frase del piano va corretta.
- **Causa:** `Values.__getitem__` rimette insieme tutto il vettore appena qualcuno ne legge un pezzo. Con 4.096 celle sono 4.096 vettori, ognuno di migliaia di pezzi.
- **Correzione possibile (non provata):** quando si legge un pezzo fisso, guardare prima fra i pezzi che aspettano (`there`, o una ricerca nella lista). Se è proprio quello, o se non ne tocca nessuno, prenderlo da lì senza svuotare la lista. Aggiungere questa famiglia a `scale.py`.

## M1. MEDIO: tabella scritta campo per campo nei due rami di un `if`
```
for (int i = 0; i < 4; i++)
 if (alloc && ap == i) begin d[i].valid = 1; d[i].tag = tag; d[i].cnt = 3; end
 else begin d[i].valid = q[i].valid; d[i].tag = q[i].tag; d[i].cnt = q[i].cnt; end
if (done) begin d[dp].cnt = d[dp].cnt - 1; if (d[dp].cnt == 0) d[dp].valid = 0; end
```
```
check.py ag.sv mshr -    -> FERMATO: mshr.d: a loop of logic without a register
check.py ag.sv mshr_c -  -> FERMATO (qui anche l'ultima riga usa solo l'indice del ciclo)
check.py ag.sv mshr_ok - -> 0 differenze, proved for all the states (la stessa tabella, impacchettata)
check.py af.sv f3 -      -> 0 differenze (un campo solo nei due rami)
```
- Ogni bit è scritto prima di essere letto, quindi il giro non c'è. È il modo normale di scrivere una tabella di richieste o una coda con lo svuotamento (`f1`, `f2`, `f4`, `f6`).
- **Causa:** `joined` unisce le scritture dei due rami solo se sono di elementi interi (`entire`). `all_written` guarda poi un ramo alla volta e non le trova sicure.
- **Correzione provata** (`tools/fix_joined.diff`): unire per (elemento, primo bit, larghezza). Passano `mshr`, `mshr_c`, `f1`, `f2`, `f7`, tutti `proved for all the states`. `f4` e `f6` (elemento intero da una parte, campi dall'altra) si fermano ancora: serve spezzare il pezzo più grande. Non l'ho provata sui casi noti.

## M2. MEDIO: memoria a più porte con byte enable
```
for (genvar p = 0; p < P; p++) always @(posedge clk) if (en[p]) begin
 for (int b = 0; b < B; b++) if (we[p] && be[p][b]) m[ad[p]][b*8 +: 8] <= wd[p][b*8 +: 8];
 rd[p] <= m[ad[p]]; end
```
`check.py dp3b.sv dp3b -` -> `FERMATO: dp3b.m: written by more than one process on the same edge (the order is not defined)`. Il codice di prima fa lo stesso.
- Passano, con l'avviso sull'ordine: due processi scritti a mano con lo stesso ciclo (`dq.sv` dq1), il `generate` senza ciclo (dq2), un processo per byte (dq3), il `generate` senza byte enable (`dp.sv` dp2). Si ferma solo l'insieme dei due.
- La sezione 3 parla dei processi fatti con un `generate for` che scrivono con `=`, non con `<=`.
- **Causa:** con il ciclo la memoria finisce in `unordered`, e `turns` non distingue due processi che stanno nello stesso punto del testo.
- **Correzione:** leggere l'ordine dalle copie nell'albero finale, oppure scriverlo nella sezione 3.

## V1. AVVISO: avvisi veri persi nelle funzioni chiamate anche da un parametro
```
function automatic logic [7:0] f(input logic [31:0] x, input int k); logic [7:0] r; r = 8'h11; r[k] = x[0]; return r; endfunction
localparam bit [7:0] P = f(32'h12345679, 10);          // scrive oltre la fine: per lo standard non succede niente, P = 11
assign y = f({4{a}}, 3); assign z = P;
```
| Circuito | Che cosa | Standard e Icarus | Verilator e noi | Avviso prima | Avviso adesso |
| --- | --- | --- | --- | --- | --- |
| `gb2.sv` b4 | scrittura oltre la fine | 11 | 15 | sì | **no** |
| `gb2.sv` b5 | elemento 5 di 4 | 0 | 21 | sì | **no** |
| `gb2.sv` b8 | `if (sel(4) == 8'h01)` in un `generate`: cambia il ramo | aa | bb | sì | **no** |
| `ga.sv` a4 | bit 9 di 5 | 0 | 1 | sì | **no** |

- Senza la chiamata giusta nel circuito l'avviso c'è ancora (`ga.sv` a5).
- Tutti i Verilator danno il nostro valore, quindi è un AVVISO.
- **Causa:** `given_there` guarda le chiamate nell'albero `width`, dove quelle dei parametri sono già state calcolate e non ci sono più. Crede che `k` valga solo quello che danno le altre.
- **Correzione possibile (non provata):** contare anche le chiamate dell'albero scritto (`t.written()`), e non stringere l'intervallo di una funzione chiamata da un parametro, una larghezza o un `generate`.

## Cosa ho verificato
- **Circa 135 circuiti scritti a mano**, giudicati contro tutti i Verilator, più 9 usati per i tempi. Nessun valore nostro diverso senza avviso.
- **`Values` (la parte nuova):** letta tutta. Un generatore mio (`tools/gv.py`: `if`, `case`, `break`, `continue`, pezzi che si toccano, letture in un solo ramo, `=` e `<=`). 210 circuiti tradotti con `WIDE = 4` e con la strada vecchia: 103 reti identiche, 107 dimostrate uguali, avvisi uguali. Un'altra corsa di 25 minuti non ha stampato differenze, ma il limite di tempo l'ha chiusa prima del conto. 12 giudicati interi con `WIDE = 4`: uguali.
- **`all_written` e `surely`:** un secondo generatore (`tools/gu.py`, array di struct a campi, funzioni con `return`). 70 circuiti giudicati senza il solver: 51 uguali, 19 fermati (quelli che ho aperto sono tutti la forma di M1), 0 diversi.
- **Sbagli messi da me nel codice nuovo:** due in `Values`, visti subito dal giudice. Altri due in `surely` e `all_written` non hanno dato differenze, ma il tempo (27 s) bastava per pochi circuiti: non provano niente. `misread.py` su due circuiti miei: 5 sbagli visti, 2 senza differenza, 1 fermato, 0 scusati.
- **`apart_from_0`:** provato a perdere un avviso vero cambiando il divisore dentro l'`if` (21 circuiti): dove l'avviso è sparito tutti i Verilator danno lo stesso valore.
- **`steady`, i nomi `\y[0] `, `partly`, `own`:** letti; per i nomi 5 circuiti, per le copie di `generate` 7.
- **Avvisi prima e dopo:** 57 circuiti di 6 generatori, nessuna differenza. `standard_check.py`, i sedici tipi con un seme nuovo (1.600 circuiti): nessun avviso che manca.
- **Tempi:** trasposta e farfalla fino a 64x64 (al massimo 9 s, 524 MB).

## Cosa NON ho verificato
- Le correzioni sui casi noti, e nessuna correzione per A1, M2 e V1.
- `proof.py` e `solver.py`: letti solo nelle righe cambiate. `blind.py`, `starts.py`, `scale.py`, `variants.py`, `by_value/` non lanciati.
- I numeri di `CONSEGNA.md` sulle corse e sui 385 circuiti; le righe dei file nel piano le ho controllate per `execute.py`, `standard.py`, `proof.py`, `bench.py` + `check.py`: giuste.
- I file di ChiBench: non aperti. Nessuna misura a macchina libera (carico da 7 a 17), per questo i tempi sono di processore.
