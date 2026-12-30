> **Quarantacinquesima lettura del giro 12 (30/12/2026): pulita per questo lettore.** Rapporto salvato così come l'ha scritto il lettore, sul codice `6f59f27c`. I rilievi sono corretti dopo questa lettura (`CONSEGNA.md`, cause 352-356).

PULITO: CRITICO 0, ALTO 0, MEDIO 0, BASSO 4, AVVISO 0

# Lettura 45, giro 12, lettore B

| N. | Voto | Cosa | Circuito |
| --- | --- | --- | --- |
| B1 | BASSO | Avviso falso "values that depend on the order that Verilator gives to the processes" su una variabile interna di Verilator (`__Vconcswap_*`), quando una funzione con uno scambio `{a, b} = {x, a}` è chiamata da due processi con lo stesso clock | `findings/n1.sv`, `wb2.sv`, `s5.sv`; controllo senza avviso: `n2.sv` |
| B2 | BASSO | Fermata non scritta nel piano: `{v, v[2]} = E` (la stessa variabile due volte a sinistra) in una funzione chiamata da logica e da un processo con reset asincrono. Il messaggio nomina la variabile interna | `findings/y24.sv`, `y25.sv`, `t1102.sv` |
| B3 | BASSO | L'avviso "resets that are active when high" esce su un clock, non su un reset, quando il clock è un campo di una struct, un bit di un vettore o un elemento di un array di porte | `findings/o1.sv`, `d01.sv`, `d02.sv` |
| B4 | BASSO | PIANO, sezione 3: "memorie grandi con un reset" è nell'elenco delle fermate, ma si traducono (fino a 16.384 parole, come dice la riga più sotto della stessa sezione) | `findings/r4.sv`, `t4.sv` |

## B1. Avviso falso su una temporanea di Verilator
Comando (da `front/`): `FRONT_PLAIN=all python3 -I check.py findings/n1.sv n1 - -`
Uscita: `0 differenze (... proved for all the states, 154 limits of which 1 NOT TRIED; NOTE 2 values that depend on the order that Verilator gives to the processes: n1.__Vconcswap_1_h94cd2301__0, n1.__Vconcswap_1_h94cd2907__0)`.

Perché è falso: `V3Const.cpp` (righe 2494-2620) mette le temporanee dello scambio nel modulo, e non nella funzione. Ogni processo le scrive e le rilegge subito dopo, quindi l'ordine fra i due processi non cambia nessun valore che qualcuno legge.
`n2.sv` ha una funzione dello stesso tipo (i due minimi) con una variabile `t` al posto dello scambio, e non ha nessun avviso.
`Netlist.explained` risponde "sì" per tutte le uscite di `n1` e di `wb2`, con tutti e tre i modelli: quindi una differenza vera fra due modelli lì risulterebbe spiegata.
Non ho però trovato un caso dove nasconde qualcosa: con `misread.py`, su `n1`, `wb2`, `wg2` e `wc7`, 10 errori messi apposta sono stati visti tutti; gli altri non cambiavano il circuito (5) o lo fermavano (1). Per questo il voto è BASSO e non MEDIO.
È codice comune: i due minimi, un passo di divisione `{r, q} = {r, q} << 1`, un ordinamento, chiamati da due registri.

Dove: `netlist.py`, dove si riempie `self.raced` (righe 1565, 1651, 1862, 2076-2103). Non ho cercato quale delle righe scatta.
Correzione possibile: non mettere in `raced` una `BLOCKTEMP` di Verilator che ogni processo scrive sempre prima di leggerla (la riga 1354 usa già una regola simile).

## B2. Fermata su `{v, v[2]} = E`
`y24.sv`: `v = d; {v, v[2:2]} = {3{v}};` in una funzione chiamata da un `always_comb` e da un `always_ff` con reset asincrono.
Uscita: `FERMATO: y24.__Vconcswap_1_h4b0cbbf5__0: written both on a clock edge and by a combinational process`.
Con le parti a sinistra che non si toccano passa (`y9`, `y21`, `y26`-`y30`, e 42 circuiti con funzioni comuni: ordinamento, divisione, giri di hash, massimo comun divisore, due minimi).
Non è una forma comune, perché scrive due volte lo stesso bit. È parente di `{w, w} = 1`, che il piano elenca.
Dove: `moment.py` riga 124. Correzione: scriverla nella sezione 3, accanto a `{w, w} = 1`.

## B3. Un clock chiamato reset
`o1.sv` ha `input ck_t c`, con i campi `clk` e `rst_n` (attivo basso). Uscita: `NOTE resets that are active when high: they have to start from 0 (c)`.
La richiesta è vera per il clock, ma la parola "reset" manda fuori strada: il solo reset del circuito è attivo basso. I valori sono giusti e provati.
Dove: `netlist.py` riga 245. Correzione: "clocks inside a vector, or resets that are active when high".

## B4. Il piano dice che si ferma, e non si ferma
`r4.sv` (4.096 x 32 con reset asincrono di tutte le parole): `0 differenze (4099 registers, ... proved for all the states, 6000 limits of which 2996 NOT TRIED and others NOT TRIED)`.
`t4.sv` (due scritture e reset sincrono): 0 differenze, provati 159 registri su 4.098, e il giudice lo dice.
Un primo contenuto diverso da 0 invece ferma davvero (`i4`). Correzione: togliere "con un reset" dall'elenco, o mettere il limite accanto.

## Cosa ho verificato / cosa NON ho verificato

**Verificato, senza trovare valori sbagliati, avvisi mancanti, rotture o errori scusati:**
- Circa 100 circuiti scritti a mano e giudicati, quasi tutti con `FRONT_PLAIN=all`: somma e conversione in virgola mobile, celle in fila con saturazione e interfacce, due banchi, memorie con abilitazione per byte e due clock, FIFO fra due clock, crossbar, arbitri, ECC, cordic, softmax, clock spenti con un latch, divisori, scan, primitive, struct e union, porte con array e con struct, nomi con caratteri strani, funzioni e task vecchio stile, indici dei cicli condivisi.
- Il codice nuovo: letto `around`, `element_part`, `after` a pezzi, `values_of_chain`, le scritture a pochi posti, `zeros_below`, `signed_source`, `clocks_of`. Provato con `b01`, `b02`, `b03`, `h1`, `h2` (righe larghe scritte a corsie, banchi che cambiano, `break` e `continue`).
- 347 circuiti a caso da due generatori miei. `gen_t.py` (tipi annidati, funzioni, cicli): 175 circuiti, 141 uguali, 28 fermate (27 su `{w, w}`, già elencata, e una è B2), 5 volte il C++ di Verilator non si compila, 1 "due risposte" con avviso. `gen_k.py` (clock come nei chip): 172 circuiti, 163 uguali, 8 "due risposte" con avviso, 1 fermata elencata; gli ultimi due erano a metà quando li ho fermati.
- Errori messi apposta: `unseen.py` su 6 circuiti miei (catene di riporto, alberi in un array, clock interni): 112 visti, nessuno perso. `misread.py` su 11 circuiti miei: nessuno scusato.
- Tempi della traduzione su circa 40 blocchi di misura media. I più lenti, in tempo di processore: 64 corsie con una tabella `case` da 1.024 voci (`l1`) 68 s, 32 corsie con un'unità che cambia larghezza (`q_vec`) 53 s, memoria di 16.384 x 64 con reset e byte 43 s. Crescono in modo lineare con le corsie. I tempi a orologio erano 2-3 volte più lunghi perché la macchina era carica (carico 10 su 4 processori).

**Non verificato:**
- Chip interi e raccolte di codice vero; griglie 64x64 e 128x128; `scale.py`, `blind.py`, `starts.py`, `table.py` e i generatori del progetto: non li ho rifatti.
- `proof.py` non l'ho letto riga per riga: l'ho provato solo con gli errori messi apposta.
- Il codice nuovo di `still` e `brought` in `standard.py` (divisioni per uno 0 scritto) l'ho solo letto, senza circuiti miei.
- Non ho confrontato con Icarus: i valori giusti vengono dai modelli di Verilator e dalla lettura del codice. Un errore che tutti i modelli di Verilator fanno, senza avviso (AVVISO), poteva sfuggirmi.
- Il giudice non ha finito in 200 s la memoria con 8 porte di scrittura da 4.096 parole (`m14`): la traduzione di un circuito uguale (`mp_8_4096`) prende 17 s, il valore non l'ho controllato.
