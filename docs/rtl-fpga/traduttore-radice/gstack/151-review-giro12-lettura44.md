> **Quarantaquattresima lettura del giro 12 (30/12/2026): NON pulita.** Rapporto salvato così come l'ha scritto il lettore, sul codice `21c64645`. I rilievi sono corretti dopo questa lettura (`CONSEGNA.md`, cause 345-350).

NON PULITO — 0 CRITICO, 1 ALTO, 1 MEDIO, 3 BASSO, 0 AVVISO

Lettore A, quarantaquattresima lettura (giro 12), commit 21c64645. Skill gstack `review` completa, tutti i passaggi fatti da me uno dopo l'altro (nella skill installata c'è una sola lista di "specialists", `cross-cutting.md`). Niente correzioni, niente commit.

Nessun valore nostro sbagliato, nessun crash del traduttore, nessuno sbaglio scusato trovato. L'unico ALTO è di tempo, su griglie 128x128: è al limite, e sotto dico perché.

| # | Voto | Che cosa | Dove |
| --- | --- | --- | --- |
| 1 | ALTO | Griglia tenuta come array di righe impacchettate (`logic [N-1:0][23:0] s [N]`) e riletta mentre si scrive: 128x128 da 1 min 44 s a 4 min 29 s; il tempo cresce fino a 8 volte per ogni raddoppio del lato (le celle crescono di 4). La stessa griglia come vettore solo: 18 s | `execute.py:1116` (`after`), `:398` (`grown`) |
| 2 | MEDIO | Griglia 64x64 in un array normale con **una sola** scrittura a un indice (`if (ld) p[row][col] <= wd`): si ferma. Il piano, sezione 3, dice che passa | `netlist.py`, `find_registers` (`ports`) |
| 3 | BASSO | Avviso falso nuovo: `vld ? {ver, d[27:0]} : 32'hx` con `ver` un filo che non cambia mai. Prima non c'era | `standard.py:2145` (`gather`), `:2207` (`brought`) |
| 4 | BASSO | Avviso falso vecchio: `n[(p^4'd1)*64+32 +: 32] = d`, che non esce mai dal vettore | nota "an index with more bits than it needs" |
| 5 | BASSO | Righe dei file nel piano: `standard.py` 2.656 (scritto 2.640), le prove 4.871 (scritto 4.827) | `PIANO.md`, sezione 2 |

## 1. ALTO — array di righe impacchettate, riletto nel ciclo: minuti a 128x128
Circuito (`findings/cell/col128.sv`):
```
logic [N-1:0][23:0] s [N], sn [N];
always_comb begin sn=s;
  for (int j=0;j<N;j++) for (int i=0;i<N;i++) begin
    if (j > last) continue;
    sn[i][j] = sn[i][j] + a[i]*w[j];
    if (clr) sn[i][j] = '0;
  end end
```
Comando: `. env.sh; cd findings; LIM=1200 python3 -I ../tools/cpu.py FILE:t` (secondi di processore, contati come in `scale.py`; Verilator escluso).

| Circuito | 32x32 (trad. + avvisi) | 64x64 | 128x128 |
| --- | --- | --- | --- |
| `cell/col*.sv`, array di righe | 2,0 + 2,8 | 13,2 + 13,4 | **103,9** + 0,2 (390 MB) |
| `cell/colp*.sv`, la stessa in un vettore solo | 0,9 + 1,2 | 3,8 + 4,0 | 17,8 + 0,3 (197 MB) |
| `g706/n*.sv`, il numero 706 di `gen_grid.py` (`rows`, `next`) | 4,8 + 6,9 | 33,4 + 36,7 | **269,0** + 1,4 (824 MB) |
| `cell/rl*.sv`, moltiplica e somma con tre campi, senza `continue` | 4,7 + 0,9 | 29,4 + 1,8 | **136,6** + 0,5 (999 MB) |
| `cell/rp*.sv`, la stessa in un vettore solo | — | 11,3 + 10,7 | 62,6 + 0,6 (664 MB) |

Raddoppiando il lato la traduzione cresce di 6,6 e 7,9 volte (`col`), 7,0 e 8,1 volte (706), 6,3 e 4,6 volte (`rl`); il vettore solo circa 4,2 e 4,7 volte.

Causa (profilo di `col64`): 27,1 dei 38,2 secondi sono in `after`, che per 4.096 celle chiama `insert` 267.008 volte, circa 65 per lettura. La strada cambia a ogni colonna, quindi `grown` non ritrova quello che aveva già calcolato e rifà tutte le scritture della riga; ogni `insert` ricopia una riga di N pezzi. Il metodo a pezzi (`Values`, `Row`) vale per i vettori, non per gli elementi di un array.

Perché ALTO: `COMMON.md` dice "minutes of time on ordinary code", e le letture 40 e 43 hanno votato ALTO 9 e quasi 6 minuti sulla stessa misura. Il piano dice "128x128: 54 s" e non mette questa forma fra quelle lente. **Contro**: a 64x64 bastano da 27 a 70 s, non si passano i 3 GB, i valori sono giusti (`cell/col8.sv` e `cell/rl4.sv`: 0 differenze, dimostrati), e il codice di prima dava lo stesso tempo (`rl64` sul `base`: 34,8 s): non è nato con le ultime correzioni. Chi considera 128x128 fuori misura lo può abbassare a MEDIO.

Perché non si era visto: `scale.py grid` è stato fatto a 8, 16 e 32 celle per lato. Lì il 706 cresce di 3,4 e 5,9 volte, intorno alla soglia di 5,6: una volta mi ha dato `SLOW`, una volta `ok`.

Correzione possibile: tenere a pezzi anche l'elemento di un array quando è largo (una `Row` per elemento in `grown`), e tenere la parte già calcolata anche quando la strada cambia ma quelle scritture sono sicure. Poi `scale.py grid` con lato 32 per le forme `rows`.

## 2. MEDIO — una sola scrittura con l'indice ferma la griglia 64x64
`findings/cell/b64.sv`:
```
logic [31:0] p [64][64];
always_ff @(posedge clk) begin
  if (en) for (int i=0;i<N;i++) for (int j=0;j<N;j++) p[i][j] <= i==0 ? x[j] : p[i-1][j];
  if (ld) p[row][col] <= wd; end
```
`python3 -I check.py cell/b64.sv t - clk=2` → `FERMATO: t.p: array of 4096 x 32 bits written in too many ways`.
- A 32x32 (`b32.sv`) passa: 0 differenze, dimostrato. Senza la riga `if (ld)` (`c64.sv`) passa anche a 64x64, in 2,6 s.
- Stessa fermata, da 48x48, con una struct per cella e il peso caricato per riga e colonna (`cell/a48.sv`, `a64.sv`), e nel 711 di `gen_grid.py` a 64x64. Anche nel codice di prima (`a64.sv`).
- `PIANO.md`, sezione 3: ci si ferma "se le parole moltiplicate per i posti che le scrivono **con un indice** sono più di 262.144". Qui sono 4.096 x 1. Il codice conta in `ports` ogni cambio di indirizzo, anche i posti fissi del ciclo: 4.096 x 4.097.
- La tabella della sezione 3 nomina "memoria scritta a pezzi in troppi modi", ma non dice che vale per un registro con una sola scrittura a indice.

Correzione: contare in `ports` solo gli indirizzi che cambiano (e rimisurare il tempo), oppure scrivere nel piano il limite vero.

## 3. BASSO — avviso falso nuovo su `: 'x`
`findings/x4.sv`: `wire [3:0] ver = 4'h2; assign o = vld ? {ver, d[27:0]} : 32'hx;`. Esce "a division by a 0 that never changes, or a comparison with a number that has digits x ... all that is made from it in the same expression is 0"; con il codice di prima `NO NOTES`. Con `FRONT_PLAIN=all`: 0 differenze, dimostrato per tutti gli stati. Lo stesso in cinque delle otto forme piccole provate (`y1`, `y2`, `y5`, `y6`, `y8`); `y3` e `y4` l'avevano già. Con `if`/`else` e con `default: y = 'x` in un `case` non esce.
Causa: ogni pezzo di `{...}` conta ora come vicino, anche quando il numero con le x è un ramo intero di `?:` e quindi nessuna operazione lo tocca.
Correzione: niente avviso se il numero con le x è da solo un ramo di `?:` e sopra ci sono solo altri `?:`.

## 4. BASSO — avviso falso vecchio con `^` dentro una somma
`findings/n2.sv` e `p1.sv`: `n[(p^4'd1)*64+32 +: 32]` con `p` di 4 bit e 1.024 bit: il posto più alto è 992, sempre dentro. Esce "an index with more bits than it needs: a write past the end goes to another element". Senza `^` (`n5.sv`) o senza `+32` (`n6.sv`) non esce. Uguale nel codice di prima.

## 5. BASSO — numeri del piano
`wc -l` sul commit: `standard.py` 2.656 e non 2.640; le prove 4.871 e non 4.827. Gli altri file controllati e i casi noti (38.821) tornano.

## Cosa ho verificato
- **Codice nuovo di `spots`, `values_of`, `which`, `Values.joined`, `leave`**: un generatore mio (`gen_rva.py`: banchi, vettori che non partono da 0 o che salgono, struct, task con `inout`, `break`, `continue`, latch, `=` e `<=`). Ogni circuito tradotto due volte, con la strada nuova (`FRONT_WIDE=4`) e con quella di prima, e le due reti confrontate per 300-400 tick: circa 870 circuiti confrontati, nessun valore diverso. Altri 1.003 con l'unione a due a due dei `break` forzata (`FEW=1`): nessuno diverso. Dove solo la strada nuova accetta il circuito (4 latch), il giudice dice uguale e dimostrato.
- `test_bounds.py 1500`: 0 sbagliati. Generatore `grid`: 12 uguali.
- **Divisioni per 0 e cifre x**: un generatore mio (`gen_rvb.py`: funzioni, porte, `case`, struct, array, segni, spostamenti), circa 200 circuiti giudicati con `FRONT_PLAIN=all`: nessuno senza avviso, nessuno diverso.
- **`blind` e `lost_starts`**: 3 circuiti con il clock che è un bit di un ingresso e 6 con liste che non cambiano mai: uguali; nei 3 il vecchio avviso era falso, negli altri gli avvisi sono gli stessi di prima.
- **Funzioni chiamate anche prima del circuito** (`given_there`, `as_written`): 4 circuiti, l'avviso c'è.
- **Pezzi di chip AI scritti a mano, giudicati con tutti i modelli**: griglia con due banchi, somme in virgola mobile, buffer da 1.024 bit, coda fuori ordine, compressore, rete di Benes, coda con byte, DMA con interfacce e struct, FIFO fra due clock con clock spento da un latch, unità vettoriale con maschere e saturazione: tutti 0 differenze. Dove il testo dice `NOT PROVED` o `NOT TRIED` è un limite dichiarato.
- **Tempi**: circa 25 famiglie a più misure e 25 griglie di `gen_grid.py` a 64x64 (dalla 706 in poi). Il 708 non finisce per il `break` in due cicli, già scritto nel piano. Una rete 8x8 di router (98 s) e una griglia 32x32 fatta di moduli (circa 97 s con la macchina carica) sono lente ma crescono con il numero dei moduli: non le conto.
- `git diff beb79f9c..HEAD` di tutta la cartella `front`, letto; i documenti cambiati confrontati con i fatti.

## Cosa NON ho verificato
- Il resto del traduttore l'ho provato con circuiti, non riletto riga per riga; `proof.py` e `solver.py` non li ho riletti.
- Non ho messo sbagli apposta (`unseen.py`, `misread.py`): che il giudice non scusi errori non l'ho riprovato.
- Il confronto degli avvisi vecchi e nuovi sui casi noti: l'ho fatto solo per il codice nuovo (1.120 casi), senza la metà vecchia, quindi non dice niente.
- Il revisore esterno della skill (un altro modello) non l'ho lanciato: mi è stato chiesto di lavorare da solo.
- Per qualche minuto ho avuto più di due processi miei insieme: i tempi presi allora (`tools/big64.log`, prima metà) sono gonfiati; quelli della tabella del punto 1 sono stati rifatti dopo, con al massimo due.

Numero di circuiti: circa 2.200 fatti a caso (di cui circa 215 giudicati contro Verilator), circa 100 scritti a mano o da piccoli programmi.
