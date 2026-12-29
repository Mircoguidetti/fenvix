> **Trentottesima lettura del giro 12 (29/12/2026): NON pulita.** Rapporto salvato così come l'ha scritto il lettore, sul codice `e9593939`. I rilievi sono corretti dopo questa lettura (`CONSEGNA.md`, cause 297-303).

NON PULITO: CRITICO 0, ALTO 2, MEDIO 0, BASSO 1, AVVISO 1

# Lettore B, trentottesima lettura

Nessun valore sbagliato del traduttore, nessun blocco. I due ALTI sono nel giudice, in `proof.py`; l'AVVISO è una nota vera andata persa con le ultime correzioni.

| N. | Voto | Che cosa | Dove |
|---|---|---|---|
| A1 | ALTO | Un registro azzerato da un altro registro (reset software, watchdog, reset registrato): la dimostrazione dà per buona una cosa che il circuito smentisce, e conta come dimostrato un registro che è sbagliato. In `r2` il giudice dice `same` e non nomina il registro sbagliato | `proof.py`, `resets` e la riga `rules +=` subito dopo (circa 1545-1552) |
| A2 | ALTO | `if (rst) n <= 0; else n++;` spegne sempre la dimostrazione di `n`: una variabile locale che il C++ fa partire da 0 qui vale "qualsiasi numero". Su `z8` (17 operazioni) `unseen.py` trova 3 sbagli su 16 che il giudice non vede | `proof.py`, `forget` |
| V1 | AVVISO | Nota persa con le ultime correzioni: l'inizio di un array di parametri viene tolto due volte, si guarda l'elemento sbagliato e l'avviso "a write past the end goes to another element" sparisce | `standard.py`, `constant_element`, riga `k -= min(...)` |
| B1 | BASSO | Con un indice da 16 bit protetto da `? :` l'avviso giusto sui bit in parte fuori sparisce; resta solo quello generico | `position.py`, `falls` con `guards` e `tried` |

Prima di ogni comando: `source /tmp/rev_g38_b/env.sh; P=/tmp/rev_g38_b/findings; X=/tmp/rev_g38_b/tools`.

## A1 (ALTO). La dimostrazione parte da una cosa non vera e dichiara dimostrato un registro sbagliato

Circuito `r/r2.sv`, 5 registri: un contatore che scade dà un impulso (`to`, un registro), l'impulso azzera un altro blocco, un terzo registro copia `q` quando arriva un certo indirizzo.

```
always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin c <= 0; to <= 0; end else begin c <= en ? 0 : c + 1; to <= c == 32'd50000000; end
always_ff @(posedge clk or posedge to) if (to) q <= 8'h5a; else q <= q + d;
always_ff @(posedge clk) if (w == 32'h10203040) z <= q;
```

`python3 -I check.py $P/r/r2.sv r2 - clk=2`
-> `0 differenze (5 registers, 0 memories, 22 operations, ... proved 10 of 11, NOT PROVED r2.q, 39 limits all tried)`

La nostra traduzione è giusta. Ma non dimostra `q`, e soprattutto gli altri 10 non sono dimostrati davvero. Sbaglio messo apposta: `z` prende il registro `q` grezzo (nodo 4) invece del valore di `q` dopo il reset (nodo 10).

`python3 $X/arg.py $P/r/r2.sv 20 1 4`
```
node 20 mux args [19, 10, 5] -> [1]=4
   proof says: , proved 10 of 11, NOT PROVED r2.q
judge: ('same', 'mistake|')
unseen: ('tried', Counter({'not seen, and the judge says that it is not proved': 1}), [])
```

Il testo è identico a quello del circuito giusto: `r2.z`, che è sbagliato, è contato fra i 10 dimostrati.

Lo sbaglio si vede davvero, partendo dall'inizio:
- C++ di Verilator, 50.000.001 tick veri (`r/tb_r2.cpp`): `tick 50000001: to=1 q=5a`, poi `tick 50000002: z=5a`;
- nostra rete dallo stesso punto (`python3 $X/net_r2.py $P/r/r2.sv`): giusta `z = 0x5a`, con lo sbaglio `z = 0x81`.
Il valore giusto per lo standard è 5a: `posedge to` fa partire il reset nello stesso istante in cui `to` sale, e `z` legge `q` un clock dopo.

Perché: all'inizio del tick si suppone "se il reset è attivo, il registro ha già il valore di reset" (`resets`). Se il reset è un registro che sale sul clock non è vero: nella nostra rete il registro grezzo prende il valore di reset solo al tick dopo, e intanto l'uscita e chi legge lo correggono. La stessa cosa è chiesta di nuovo alla fine, risulta falsa, e per questo esce `NOT PROVED r2.q`. Ma la dimostrazione non si rifà senza quella regola: tutto il resto resta `proved` partendo da stati da cui mancano proprio quelli che contano. Il commento in testa al file dice che si rifà solo per i registri aggiunti (`loose`).

Succede nei circuiti con un reset che è un registro e sale sul clock: `r1`, `r4`, `r5`, `r6`, `r7`, `r8`, `k/k4` (due registri in fila), `y/p19`, `y/s9` (dietro un clock spento). In `r4`, `r5`, `r6` e `r8` lo stesso sbaglio la dimostrazione non lo nomina, però lo vede il banco. Non succede con il reset attivo basso rilasciato da due registri (`r3`): quello è dimostrato.

Come correggere (PROVATO in una copia, `/tmp/rev_g38_b/tmp/b3/lab/rtl-fpga/traduttore-radice/front/proof.py`): trattare quella regola come i registri aggiunti (`loose`). Si comincia con la regola; se alla fine del tick risulta falsa per un registro, la si toglie per quel registro e si rifà tutto. Sono quattro righe: un insieme `self.unsettled`; `resets` salta i registri che ci stanno; le coppie di `resets` alla fine del tick hanno un nome loro (`nome~reset`); `run`, quando ne trova una falsa, aggiunge il registro all'insieme e ricomincia.
Risultato: `r1`-`r8`, `k4`, `p19`, `s9` e nove circuiti fatti apposta (`y/u1`-`u9`: memoria, vettore, reset in fila, clock diviso, reset fatto dal registro stesso) sono tutti dimostrati per intero, e lo sbaglio di `r2` dà `proved 9 of 10, NOT PROVED r2.z`: il nome giusto. Poi 360 sbagli a caso su nove di questi circuiti: nessuno chiamato dimostrato quando un'uscita cambia.
Una correzione più semplice, togliere la regola a tutti i registri con una vista, non basta: `u7`, che adesso è dimostrato, non lo sarebbe più.

## A2 (ALTO). Un contatore con `<=` nel reset e `++` nel resto non è mai dimostrato

Circuito `x/z8.sv`, 2 registri, 17 operazioni:
```
always_ff @(posedge clk) if (rst) n <= 0; else if (v) n++;
always_ff @(posedge clk) if (rst) k <= 0; else if (32'(x) * y == 32'h9c41) k += 3; else k++;
```

`python3 -I check.py $P/x/z8.sv z8 - clk=2`
-> `0 differenze (2 registers, 0 memories, 17 operations, ... proved 2 of 4, NOT PROVED z8.n, z8.k, 11 limits all tried)`

`python3 -I unseen.py $P/x/z8.sv:z8`
-> `mistakes {'seen': 13, 'not seen, and the judge says that it is not proved': 3}`

Uno dei tre rifatto da solo, il confronto `x*y == 40001` che vale sempre 0: `python3 $X/con.py $P/x/z8.sv 19 0 0`
-> `unseen: ... 'not seen, and the judge says that it is not proved': 1`. `x` e `y` sono ingressi: ci si arriva sempre.
Controprova: `x/z7.sv`, uguale ma con `k <= k + 3` e `k <= k + 1`: `z7.k` è dimostrato, e lo stesso sbaglio è `seen`.

Il testo dice `NOT PROVED`, quindi il giudice non dice il falso; ma il circuito è piccolo e la forma è comune. È lo stesso tipo dei due ALTI della lettura 37. Vale solo quando il registro non è letto da altri processi: in quel caso il traduttore si ferma (scritto nel PIANO).

Perché: Verilator per un registro scritto con `=` e con `<=` usa una maschera locale (`__Vdly_Mask`), e nel C++ la dichiara `= 0`. `Model.forget` la toglie e `initial` le dà un valore qualsiasi, quindi l'ultimo albero e la nostra rete risultano sempre diversi per una maschera che non può esistere. Lo stato trovato è finto, il banco non lo conferma, e il giro vero non viene mai provato.

Come correggere (PROVATO nella stessa copia): in `forget`, dopo aver tolto la variabile, se non ha `noReset` darle 0. Con questa riga `x9`, `y9`, `y8`, `z8` diventano `proved for all the states`, e `unseen.py` su `z8` vede 16 sbagli su 16:
```
if not d.get("noReset") and s and not s.dims and s.width: self.write(d["addr"], self.bits(s.width, 0))
```

## V1 (AVVISO). Una nota vera persa con le ultime correzioni

Circuito `c/pu.sv`: una tabella di basi numerata da 1.
```
localparam int BASE [4:1] = '{12, 8, 4, 0};
logic [7:0] m [0:7];
always_ff @(posedge clk) begin if (v) m[lane + BASE[3]] <= d; o <= m[ra]; end
```
`BASE[3]` è 8, quindi si scrive nei posti da 8 a 11, che non ci sono: per lo standard non succede niente. Verilator e noi scriviamo `m[0..3]`.

- codice nuovo: `0 differenze (...)`, nessuna NOTE;
- codice di prima (`base/`): `NOTE an index with more bits than it needs: a write past the end goes to another element for Verilator and here, for the standard it does nothing: line 5`.

Con Icarus, su `c/pl.sv` (la stessa scrittura con il numero al posto della tabella): `o at tick 9: Icarus 0, ours b`.

Perché: in `constant_element` il numero dell'elemento letto dall'albero `width` parte già da 0, e `k -= min(...)` toglie l'inizio un'altra volta: si legge un altro elemento, o nessuno. 10 circuiti su 24 (`c/p1`-`p24`) perdono la nota: tutti e soli fra quelli con l'array che non parte da 0 (`[2:5]`, `[5:2]`, `[1:4]`, `[4:1]`). Con `[0:3]` e `[3:0]` la nota c'è sempre.

Come correggere: togliere quella sottrazione. PROVATO nella copia: la nota torna in `p11`, `p13`, `p18`, `p23` e `pu`, e resta in `p2` e `p6`. Aggiungere alla tabella di `table.py` gli array di parametri che non partono da 0.

## B1 (BASSO). Avviso preciso perso dietro un `? :`

`d/g3.sv`: `o <= (x == 16'd5000) ? v[x - 16'd5000 +: 2] : 2'd0;` con `logic [8:1] v`, `x` di 16 bit. Con `x = 5000` si legge `v[0 +: 2]`: per lo standard il bit alto è `v[1]`, per Verilator e per noi è 0. Prima c'era la nota "some bits of a vector that does not begin at 0 ... partly outside"; ora no, in `g1`, `g3`, `g4`, `g5`. Resta la nota generica "bits that may be read past the end of a vector" sulla stessa riga, per questo è BASSO.
Perché: con più di 14 bit i valori si provano a campione, e la condizione è vera per pochi valori su 65.536: il campione non li prende mai e la ricerca non ha niente che la guidi. Come correggere: quando la condizione non è mai stata vera in nessun tentativo, rifare il conto senza la condizione.

## Cosa ho verificato / cosa NON ho verificato

Verificato (circa 390 circuiti miei più 180 dei generatori, in `/tmp/rev_g38_b/findings/`):
- Circa 130 circuiti scritti a mano nello stile dei chip per AI: virgola mobile, matrici sistoliche, FIFO, `ready` in catena, crossbar, sommatori e alberi in un vettore, interfacce, byte enable, clock spenti e divisi, latch, due clock, prodotti e spostamenti larghi, 512 bit. Nessuna differenza con Verilator; le fermate sono quelle scritte nella sezione 3 del PIANO, o circuiti che Verilator stesso rifiuta.
- 47 circuiti con `iff` su un segnale fatto dentro (12 modi di fare il segnale, 8 di fare la condizione), giudicati anche con `-O0`: ogni volta che i modelli davano due risposte c'era la nota.
- 40 circuiti a caso miei (`tools/gb.py`) e 180 dei generatori `ze_flat`, `ze_wait`, `ze_acc`, `ze_pipes`, `zd_mix`, `ya_w` (semi da 2.030.000.000): nessun `different`, nessun `unwarned`. Dei 180: 171 uguali, 4 di `ze_flat` con due risposte e la nota, 3 fermate in `ya_w`, 2 senza riferimento.
- La sola dimostrazione contro sbagli a caso nella rete (`tools/esc.py`: argomenti scambiati, registri fermi, reset, clock, scritture in memoria, uscite) su 154 circuiti noti, 3.318 sbagli. Dove il circuito giusto era dimostrato per intero, tutti sono stati detti, o non cambiavano niente in un'uscita. Un caso solo da spiegare (`pass35/reviewer_c/p/c14.sv`): la dimostrazione dice sì e il banco vede la differenza, solo da stati scelti a caso; partendo dall'inizio i due circuiti fanno la stessa cosa.
- Valori di partenza sbagliati apposta su 2 circuiti (`k3`, `k4`, 8 registri): il banco li ha visti tutti.
- `test_proof.py 30 2012345678`: 69.676 valori, tutti giusti.
- Tempi di traduzione di 8 forme che non sono in `scale.py` (istogramma a 16 corsie, CAM da 256, spostamento a 4.096 bit, compattatore, banchi): al massimo 3 secondi.
- Letti `proof.py` intero e le differenze degli altri file; `Values`, `steady`, `values_of`, `narrowed`, `barred`, `in_other_bits`: non ho trovato errori, a parte V1.

NON verificato:
- Le correzioni proposte solo sui circuiti detti qui: non sull'elenco noto né sulle corse lunghe.
- Quanti circuiti dell'elenco noto hanno A1 o A2: ho cominciato il conto e l'ho fermato per il tempo.
- `standard.py`, `netlist.py` e `cxx.py` interi; Icarus solo su 7 circuiti; più di 4.096 bit; ChiBench non aperto.
- Lo stato subito dopo gli `initial`, oltre ai 2 circuiti detti.
