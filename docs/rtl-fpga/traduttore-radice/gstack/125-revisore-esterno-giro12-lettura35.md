> **Trentacinquesima lettura del giro 12 (29/12/2026): NON pulita.** Rapporto salvato così come l'ha scritto il revisore, sul codice `9bac5a77`. I rilievi sono corretti dopo questa lettura (`CONSEGNA.md`, cause 261-273).

NON PULITO: 0 CRITICI, 4 ALTI, 1 MEDIO, 4 BASSI, 1 AVVISO

I quattro ALTI sono tutti nel giudice. Nel traduttore non ho trovato nessun valore sbagliato, nessuna rottura e nessun tempo lungo.
Gli errori dei quattro ALTI li ho messi io apposta nel codice del traduttore: non dico che il traduttore li abbia, dico che se li avesse il giudice scriverebbe "0 differenze ... all tried".

| N. | Voto | Che cosa | Circuito | Che cosa dice il giudice |
| --- | --- | --- | --- | --- |
| 1 | ALTO | chi vince fra due `if` di fila sullo stesso registro: lo scambio non si vede | `findings/o/axil.sv` (timer con registri, 30 righe) | `same`, "391 limits all tried" |
| 2 | ALTO | un giro perso di un ciclo che cerca il primo bit acceso (una scelta su un bit solo) | `findings/m/lzs.sv` (una sottrazione e il ciclo), `findings/o/flt.sv` (somma fra numeri con la virgola) | `same`, "126 / 165 limits all tried" |
| 3 | ALTO | un `!= 0` che non guarda uno dei suoi bit | `findings/p/dec.sv` (decodificatore RISC-V) | `same`, "438 limits all tried" (435 per B = 5), per 6 bit su 7 |
| 4 | ALTO | un contatore che perde il riporto a metà | `findings/o/wdog.sv` (watchdog a 24 bit), `findings/o/vga.sv` | `same`, "125 / 70 limits all tried" |
| 5 | MEDIO | `unseen.py` dice di provare il circuito sbagliato con i limiti del circuito sbagliato: usa quelli del circuito giusto | `tools/cached.py` | 45 su 45 |
| 6 | BASSO | avviso falso NUOVO (nato con l'ultima correzione): `v[{p, 3'b0} +: 8]` con `[0:31]` | `findings/n/g.sv` e1, e3, e8, e9 | NOTE "partly outside", ma è sempre dentro |
| 7 | BASSO | avvisi falsi che c'erano già: `v[p * 8 +: 8]` con `[0:31]`; `m[int'(i) - 3]` con `[-3:4]` | `g.sv` e2, e4, e5; `f.sv` f10; `h/all.sv` h22 | NOTE, ma è sempre dentro |
| 8 | BASSO | modulo che richiama sé stesso usato come modulo più alto: l'avviso dice la cosa sbagliata | `findings/h/rec.sv` | "è z per lo standard", ma per lo standard è la somma |
| 9 | BASSO | due latch in fila con ritorno (`m = en ? d : q`, `q = m`): fermata non scritta per nome nella sezione 3 | `findings/h/ms.sv` ms2, ms3; `two.sv` k17 | FERMATO "a loop of logic without a register" |
| 10 | AVVISO | la nota nuova "written with <= more than once" manca se il secondo `<=` va a un posto che cambia, o in un array | `findings/n/n.sv` n2, n4, n5 | nessun avviso |

Per rifare tutto: `source /tmp/rev_g35_b/env.sh`. `tools/mut.py ERRORE FILE TOP CLOCK` mette un errore nel codice del traduttore (classi `Runner` e `Graph`) e poi chiama `check.judge` del progetto, non cambiato.
`tools/show.py ERRORE FILE TOP CLOCK NOMI < passi` fa girare rete e C++ di Verilator dall'inizio, con ingressi scritti da me e senza stati a caso: mostra che la differenza c'è davvero.

## La causa comune dei quattro ALTI
`solver.goals` fa le domande guardando **la rete tradotta**. Se la traduzione è sbagliata, le domande sono quelle del circuito sbagliato: quello che è andato perso non lo chiede nessuno, e il testo dice lo stesso `all tried`.
`Netlist.asked` rimette dentro solo i confronti persi (`DECIDED`), uno alla volta e senza la strada per arrivarci. Restano fuori:
1. due condizioni che nella rete sbagliata non sono più una dentro l'altra;
2. le scelte su un bit solo;
3. i bit che un confronto non guarda più;
4. i riporti delle somme (nessuna domanda li riguarda, nemmeno nel circuito giusto).

Nei circuiti piccoli il caso li copre lo stesso. Appena la condizione sta dietro ad altre due o tre, no.

## 1. ALTO: l'ordine fra due `if` che scrivono lo stesso registro
Errore messo: `first_wins` (in `Runner.merge`), con due `if` di fila vince il primo e non l'ultimo, solo per `hit`.
Il circuito è un timer: quando `cnt == cmp` si accende `hit`, e il programma lo spegne scrivendo 1 in `STAT`. Se succede sullo stesso fronte vince la scrittura, che nel testo viene dopo.
```
VAR=.hit python3 -I tools/mut.py first_wins findings/o/axil.sv axil
first_wins axil.sv hits 12 | same | 0 differenze (10 registers, 0 memories, 182 operations, 99% of the bits moved, 391 limits all tried)

VAR=.hit python3 -I tools/show.py first_wins findings/o/axil.sv axil clk=2 irq rd < findings/axil_steps.txt
awv=0 | irq: ours 0x1 Verilator 0x0 ... <-- DIFFERENT      (4 passi diversi; senza errore: 0)
```
Bastano tre scritture normali dopo il reset (CMP, CTRL, STAT). Con altri indirizzi (`findings/m/axil1..8.sv`) non lo vede in 7 casi su 8. Se il timer è da solo (`findings/m/tim*.sv`) lo vede sempre.
Il valore giusto è 0: fra due `<=` dello stesso processo resta l'ultimo (standard, e Verilator).
Punto del codice: `solver.py`, `order()`. Nella rete giusta `d ? x : (c ? y : z)` chiede c e d insieme; in quella sbagliata `c ? y : (d ? x : z)` con c = 1 non c'è più niente dentro, e "c = 1 e d = 1" non lo chiede nessuno.
Come si corregge: tenere nel `Runner`, per ogni variabile, l'elenco delle scritture con la loro strada (`st.path`), preso dal testo e non dal risultato, e chiedere per ogni coppia "tutte e due le strade vere".

## 2. ALTO: una scelta persa su un bit solo
Errore messo: `lost_round`, un giro del ciclo `for (i) if (d[i]) lz = 31 - i;` non scrive niente.
```
VAR=lz K=29 python3 -I tools/mut.py lost_round findings/m/lzs.sv lzs clk=2
lost_round lzs.sv hits 1 | same | 0 differenze (1 registers, 0 memories, 98 operations, 98% of the bits moved, 126 limits all tried)
VAR=lz K=20 python3 -I tools/mut.py lost_round findings/o/flt.sv flt -
lost_round flt.sv hits 1 | same | 0 differenze (..., 165 limits all tried)           (uguale con K = 18, 21, 22)

VAR=lz K=20 python3 -I tools/show.py lost_round findings/o/flt.sv flt - y < findings/flt_steps.txt
a=0x3f800008 b=0xbf800000 | y: ours 0x3f800008 Verilator 0x35800000 <-- DIFFERENT
```
Cioè 1,00000095 - 1 dà 1,00000095. È il caso normale di due numeri vicini che si sottraggono.
Punto del codice: `netlist.py`, `asked()`: `lost` prende solo i nodi in `DECIDED`; un bit preso con `extract` non c'è.
Come si corregge: per ogni scrittura con `=` chiedere uno stato dove è l'ultima che conta (la sua strada vera, quelle dopo false).

## 3. ALTO: un confronto che non guarda un bit
Errore messo: `cmp_bit`, i confronti a 7 bit con 0 non guardano il bit B.
```
W=7 K=0 B=0 python3 -I tools/mut.py cmp_bit findings/p/dec.sv dec -
cmp_bit dec.sv hits 2 | same | 0 differenze (..., 100% of the bits moved, 438 limits all tried)
```
Con B = 0, 1, 2, 3, 4, 5 non lo vede; con B = 6 sì.
```
W=7 K=0 B=0 python3 -I tools/show.py cmp_bit findings/p/dec.sv dec - rw ill alu < findings/dec_steps.txt
i=0x027302b3 | rw: ours 0x1 Verilator 0x0 ill: ours 0x0 Verilator 0x1 ... <-- DIFFERENT
```
`0x027302b3` è `mul`: questo decodificatore non la conosce e la deve rifiutare, la rete sbagliata la esegue come una somma.
Stessa classe, trovata con `tools/wn.py` (errore messo nella rete, limiti calcolati su quella): `d != 0` senza il bit più alto in `o/sdiv.sv`, `p1 >= p2` senza il bit più basso in `p/mmx.sv`.
Con `== K` in un decodificatore di indirizzi (`findings/m/addr.sv`, 9 prove) lo vede sempre.
Punto del codice: `solver.py`, `limits()`: per `eq` e `ne` chiede solo "uguali" e "diversi", mai "diversi in un bit solo".
Come si corregge: per ogni `EQ`/`NEQ` **dell'albero di Verilator** (non della rete) uno stato per bit, con i due lati uguali tranne quel bit. Oppure, più semplice: per ogni situazione del risolutore provare anche quelle con un bit d'ingresso o di registro cambiato.

## 4. ALTO: il riporto di un contatore
Errore messo: `carry`, le somme e le sottrazioni di W bit perdono il riporto che entra nel bit B.
```
W=24 B=12 python3 -I tools/mut.py carry findings/o/wdog.sv wdog
carry wdog.sv hits 2 | same | 0 differenze (7 registers, 0 memories, 61 operations, 100% of the bits moved, 125 limits all tried)
W=24 B=12 python3 -I tools/show.py carry findings/o/wdog.sv wdog clk=2 cnt < findings/wdog_steps.txt
en=1 | cnt: ours 0xf4fff Verilator 0xf3fff <-- DIFFERENT
```
Il contatore parte da 1.000.000 e basta lasciarlo contare 577 volte. Non lo vede con B = 12, 16, 18, 20, 22; in `vga.sv` (contatore dei quadri, W = 8) con B = 6 e 7.
Un contatore da solo (`findings/m/cnt.sv`, 12 prove) lo vede 11 volte su 12: non vede `down` con B = 20.
Punto del codice: `solver.py`, `goals()`: per `add` e `sub` non c'è nessuna domanda, e il piano non lo dice (sezione 4: confronti, scelte, divisioni per 0, spostamenti, fine di una memoria).
Come si corregge: per ogni somma con un numero o fra due cose, chiedere "il riporto passa per tutti i bit" (i bit bassi tutti 1, o tutti 0 per la sottrazione) con la strada vera. Finché non c'è, scriverlo nel testo e nel piano.

## 5. MEDIO: `unseen.py` non prova quello che dice
Riga 73: `asked = net.asked(wrong)`. Il commento sopra dice "here what the judge has to try comes from the wrong circuit, as it would". Ma `Netlist.asked` tiene il primo risultato in `self.wide` e ridà sempre quello, che è il circuito giusto.
```
python3 -I tools/cached.py findings/o/axil.sv axil
45 circuits with the order turned; those for which asked(wrong) is the RIGHT circuit already worked out: 45
```
Il piano (sezione 4) porta questa prova come garanzia che lo scambio d'ordine si vede: per questo il rilievo 1 non è uscito.
Per correggere non basta `net.wide = None`: `swapped()` dà al nodo nuovo il numero `max + 1`, lo stesso che `asked` dà poi ai suoi (`BitwuzlaException: terms with mismatching sort`). Serve un numero lontano, e prima di `solver.apart` va rifatto `net.asked(fnx)`, perché `net.rests` è cambiato. Versione che gira: `tools/unseen_fixed.py`. Su `axil.sv` da sola non vede ancora il rilievo 1 (13 scambi visti, 32 uguali): lo scambio lì è fatto nodo per nodo, non fra due scritture intere.

## 6. BASSO: avviso falso nuovo su codice comune
`y = v[{p, 3'b0} +: 8]` con `input logic [0:31] v` e `p` di 2 bit: prende sempre un byte intero (p = 0..3 dà 11, 22, 33, 44 con 0x11223344, uguale a Verilator). La NOTE dice "partly outside of it on the side of its lowest number".
Prima dell'ultima correzione (`base/`) non c'era: verificato su e1, e3, e8, e9. È il modo normale di prendere un byte in un vettore scritto alla rovescia.
Punto: `position.py`, `Index.standard`: `{p, 3'b0}` è una foglia opaca, e si provano anche valori che non può avere (7, 31). Correzione: aprire `CONCAT` e `REPLICATE` in `standard` e in `verilator`.

## 7. BASSO: avvisi falsi che c'erano già
- `v[p * 8 +: 8]` con `[0:31]`: dice "it has only its own bits, and after the last number it starts again from 0". Ma `8` è un numero di 32 bit e il conto è fatto a 32 bit: non ricomincia mai.
- `m[int'(i) - 3]`, `i` di 3 bit, `m [-3:4]`: l'indice va da -3 a 4, sempre dentro. Dice "a write past the end goes to another element".

## 8. BASSO: modulo che richiama sé stesso, usato come modulo più alto
`rec` (albero di somme) come TOP: Verilator e noi diamo 0, Icarus dà 40 con otto numeri che valgono 5 (`findings/h/r.v`). Verilator lascia via le istanze interne. Dentro un altro modulo (`rect`) è giusto.
Un avviso c'è, ma dice "it is z, or x, for the standard": falso, lo standard dà la somma. Chi lo legge pensa a un errore suo nel circuito. Correzione: un avviso (o una fermata) per un modulo più alto che contiene sé stesso.

## 9. BASSO: due latch in fila con ritorno
`always_latch if (!clk) m = en ? d : q; always_latch if (clk) q = m;` si ferma. È codice legale; senza `en` passa. La sezione 3 parla di due latch nello stesso vettore e di un latch chiuso da sé stesso, non di questo. Basta scriverlo.

## 10. AVVISO: la nota nuova non guarda tutti i posti
`p <= 0; if (we) p[i] <= 1;` e `always @(posedge p[2])` (n2); lo stesso con un array (n4 con un ciclo, n5 con `'{default: 0}`). Nessun avviso; con `p` di un bit (n1) c'è.
Dopo 5 fronti con `we = 1` noi e Verilator diamo 1. Icarus dà 5 per n4 e n5 (`findings/n/tb.v`), come per n1; in n5 per Icarus il `'{default: 0}` è scritto come un ciclo. Per n2 Icarus dà 1: lì mi baso solo sullo standard (ogni `<=` è un cambio a sé, quindi un fronte in più), come fa già la nota per n6.
Punto: `execute.py`, `assign`: `rewritten_later` si riempie solo con un posto che è un numero (`g.value(at) is not None`) e solo nel ramo `VARREF`, non in `ARRAYSEL`.

## Cosa ho verificato / cosa NON ho verificato
**Verificato**
- Generatori nuovi miei, contro Verilator: `tools/gq.py` (forme del linguaggio in fila) 385 circuiti, tutti uguali; `tools/gp.py` (un vettore scritto a pezzi da più processi e riletto) 274: 221 uguali, 50 fermate, 3 rifiutati da Verilator; `tools/gh.py` (istanze e porte) 225: 113 uguali, 27 "due risposte" con avviso, 85 rifiutati da Verilator per un errore del mio generatore. Nessun "diverso", "senza avviso", "rotto" o "lento". `gp`, `gh` e 110 dei `gq` anche con `-O0`.
- Scritti a mano: circa 130 circuiti (`h/`, `n/`, `o/`, `p/`, `m/`, `t/`): stesso esito, salvo quello che è scritto sopra.
- Contro Icarus: 60 `gq` (solo 13 girano), circa 240 `gi` (posizioni; quasi tutti già con avviso) e 150 `gh`. In `gh` 7 differenze: ne ho guardate a mano 4 (3 sono l'errore noto di Icarus sulle espressioni date a una porta più larga, 1 il fronte da x a 0 all'inizio); le altre 3 hanno le stesse forme, o un avviso, ma non le ho rifatte a mano.
- Tempi: AES, SHA-256, coda di 32 istruzioni, CAM di 64, Viterbi a 64 stati, incrocio 16 x 16, ordinamento di 16: al massimo 29 s in tutto con il giudice; la traduzione, misurata su 4 circuiti, sta sotto 1 s (con gli avvisi sotto 2).
- Errori messi apposta: circa 400 prove nel codice del traduttore (molte non toccano il circuito) e circa 1.700 nella rete con `tools/wn.py`: 1.538 visti, 160 dove il circuito resta uguale, 11 non visti e non dichiarati, più pochi che il risolutore non ha deciso o che il giudice dichiara NOT TRIED.

**Non verificato**
- Che uno di questi quattro errori ci sia davvero nel traduttore: non l'ho trovato.
- Le correzioni proposte per 1, 2, 3 e 4: non le ho scritte né provate, e non so quanto tempo aggiungono al giudice.
- Circa 120 errori di `wn.py` sono finiti in un errore del mio programma (numeri dei nodi): non contano né come visti né come non visti.
- Memorie da file, circuiti con migliaia di processi, i file di ChiBench dal posto 4.000 (mai aperti), la lista intera dei casi noti.
