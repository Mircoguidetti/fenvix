# Caccia agli errori silenziosi del traduttore: risultati

**Il traduttore ha errori silenziosi? Sì, undici, con otto radici diverse.**
- In nove il valore giusto è il nostro: sbaglia Verilator 5.054. L'errore del traduttore è non avvisare che il cliente, con il suo Verilator, vedrà un altro numero.
- Nel numero 4 lo standard ammette tutti e due i valori. Anche qui manca l'avviso.
- Nel numero 11 il valore sbagliato è il nostro.

Caccia finita la notte del 24/12/2026. Traduttore provato: commit `1502b58d`.

## Cosa ha verificato / cosa NON ha verificato

- Verificato (MISURATO il 24/12/2026): i circuiti di `lab/rtl-fpga/extra-translator-hunt/cases/`, uno per volta con `front/check.py`. L'esito di ognuno sta in `results.tsv`.
- Verificato: gli stessi circuiti con due giudici cambiati, in una copia fuori dal repository: `-Os` compila il C++ come lo compila un cliente, `-hold` tiene fermi quasi tutti gli ingressi a ogni passo.
- Verificato: gli stessi circuiti dentro un altro modulo (`wrapped.py`), con l'ultimo Verilator (`-newer`) e contro un altro simulatore (`other_simulator.py`).
- Verificato: ognuno degli undici errori è stato rifatto da un lettore nuovo, che ha ricevuto solo il file e il comando e ha usato un suo banco di prova.
- In parte: sette prove sistematiche, senza niente di casuale. Le tabelle in fondo dicono quali gruppi sono finiti. `sweep.py`: coppie "come si fa un valore, come si usa". `orders.py`: coppie di processi. `drivers.py`: un vettore scritto a pezzi da tre processi. `two_writers.py`: due processi con clock che scrivono parti diverse della stessa variabile. `shapes.py`: forme di if e salti. `bit_trees.py`: espressioni di bit singoli. `case_sets.py`: insiemi di voci di case. Con `-wrap` una parte di queste prove è rifatta dentro un altro modulo. Ogni circuito di prova contiene molti pezzi: se il circuito intero dà due risposte con avviso, ma nessun pezzo da solo lo fa, la tabella conta solo i pezzi.
- In parte: gli errori che noi e Verilator 5.054 facciamo uguali. Il giudice non li può vedere, perché il traduttore parte dall'albero di Verilator. Li ho cercati in un altro modo e ne ho trovati nove: vedi "Sbagli che facciamo uguali alla 5.054".
- NON verificato: circuiti grandi. Qui sono tutti piccoli. Quanto spesso queste forme compaiano in un chip vero non l'ho misurato: i chip pubblici non si potevano aprire.
- Verificato: la caccia vede gli errori che ci sono. `test_hunt.py` li ritrova tutti, anche nascosti fra pezzi giusti.
- In parte: i circuiti anche con Verilator a due thread, `-threads`. Quasi tutti sono troppo piccoli: in 57 su 71 guardati a mano nel C++ prodotto, Verilator non dà nessun lavoro al secondo thread (di questo conto non c'è una tabella).
- NON verificato: circuiti con ritardi (`#1`) come li vede un cliente che accende `--timing`. Il giudice li toglie, come fa il traduttore.
- Le cause dentro Verilator vengono dalla lettura del codice e dal C++ prodotto. Verilator non è stato corretto e ricompilato.

## Errori, dal più grave

| N. | Che cosa succede | File in `findings/` | Noi | Verilator | Chi ha ragione | Sparisce con l'ultimo Verilator? |
|---|---|---|---|---|---|---|
| 1 | Un blocco con clock legge un filo e **dopo** cambia con `=` il registro da cui il filo è calcolato: Verilator esegue prima la seconda riga | `wire_before_blocking.sv` | `0x01` | `0x8c` | Noi | **No** |
| 2 | Un registro letto e scritto con `<=` dentro un ciclo di più di 64 giri: ogni giro legge il valore del giro prima, non quello di prima del clock | `loop_nonblocking.sv` | `0x63` | `0x9a3` | Noi | Sì |
| 3 | Due blocchi combinatori scrivono ognuno la sua parte dello stesso vettore, e uno legge la parte dell'altro: l'uscita resta ferma al valore vecchio | `comb_two_blocks.sv` | `0x7b` | `0x00` | Noi | Sì |
| 4 | Un blocco con clock cambia un registro con `=` e poi, nello stesso blocco, legge un filo calcolato da quel registro | `wire_after_blocking.sv` | `0x01` | `0x8c` | Tutti e due ammessi | **No** |
| 5 | Una differenza di 32 bit scritta in un campo di un registro largo mette a 1 anche i bit del campo vicino | `int_into_wide.sv` | `78633074b797…` | `78633074ffff…` | Noi | Sì |
| 6 | Il prodotto di due elementi di memoria da 16 bit confrontato con una costante. Il nostro giudice scrive `0 differenze` | `int_multiply.sv` | `1` | `0` | Noi | Sì |
| 7 | Una differenza di elementi di memoria messa in un filo, una variabile, una funzione o una porta, poi spostata a destra o confrontata | `int_wire_shift.sv` | `0x0ffffff1` | `0xfffffff1` | Noi | Sì |
| 8 | Come il 7, in una sola espressione, con una scelta `c ? a - b : 0` spostata a destra | `int_mux_shift.sv` | `0x0ffffff6` | `0xfffffff6` | Noi | Sì |
| 9 | 2 elevato a un esponente, su 64 bit, quando il 2 arriva da un campo di una struct: il conto è fatto su 32 bit | `late_power_of_two.sv` | `0x400000000000000` | `0x4000000` | Noi | Sì |
| 10 | Un clock con due nomi e due condizioni `iff`: una delle due viene persa | `iff_two_names.sv` | `8` | `7` | Noi | Sì |
| 11 | Il numero più piccolo diviso per -1 (32 o 64 bit), quando i due numeri sono costanti messe in variabili locali | `divide_smallest.sv` | `0x0` | `0x80000000` | **Verilator** | **No** |

Comando, da `lab/rtl-fpga/traduttore-radice/front`, con NOME uguale al nome del file:
`python3 -I check.py ../../extra-translator-hunt/findings/NOME.sv NOME - clk=2`

Tutti danno `DUE RISPOSTE SENZA AVVISO`, tranne il 6, che dà `0 differenze`.

### Cambiare Verilator basta?

No, non per tutti. Ho compilato l'ultimo Verilator (versione 5.055 in sviluppo, commit `9152bea` del 24/12/2026) e l'ho messo al posto di quello del cliente, con le opzioni normali. Otto errori su undici spariscono. Restano il numero 1, il più grave, il 4, dove lo standard ammette due valori, e l'11, che è nostro. MISURATO: stesso banco, stessi ingressi, prima con la 5.054 (tutti e undici presenti, il 6 con `-Os`) e poi con la nuova. Con la versione nuova si confrontano solo le uscite. In pochi circuiti (latch e scritture tarde) il giudice rifà anche il suo confronto solito con la 5.054.

Poi ho rifatto tutti i 1.053 circuiti con la versione nuova al posto di quella del cliente. L'esito di ognuno è in `results-newer.tsv`, e si rifà con `NEWER=COMANDO run.py -newer`. Restano senza avviso 13 forme su 14 dell'errore 1 (sparisce solo `wb_same`), quelle dell'errore 4, quelle dell'11, e due forme dell'errore 3 scritte con `always_comb` invece di `always @*` (`sn_two_blocks_bits` e `sn_two_blocks_reg`). Per queste due lo standard dà una ragione a Verilator: un `always_comb` non si sveglia per quello che scrive lui stesso, e un ciclo che scrive `x[i]` conta come se scrivesse tutto `x`.

### Sbagli che facciamo uguali alla 5.054

Non sono nella tabella, perché qui noi e Verilator 5.054 diamo lo stesso numero e il giudice dice uguale. Il numero però è sbagliato. Tre di questi sbagli l'ultimo Verilator li ha corretti (parametro, `iff`, divisione): chi passa alla versione nuova vede la differenza senza avviso. Per l'incarico non sono errori silenziosi, perché Verilator risponde come noi, ma il chip vero farebbe un'altra cosa. Li ho trovati con un altro simulatore, Icarus 12, e con l'ultimo Verilator. Il primo è il più importante.

| Che cosa succede | Circuito | Noi e la 5.054 | Ultimo Verilator |
|---|---|---|---|
| **Scrivere fuori da una memoria.** Lo standard dice che la scrittura non fa niente. Se l'indirizzo ha più bit di quelli che servono a contare le caselle, noi e Verilator buttiamo i bit in più e scriviamo in un'altra casella. Vale anche per un bit di un vettore. Nessuna nota dal traduttore. Con un indirizzo di 32 bit non avvisa neanche Verilator | `bounds/bo_write_wide`, `bo_write_one_more`, `bo_write_blocking` e altri 9 | `m[8] <= 0xAA` cambia `m[0]` da `0x10` a `0xAA` | Uguale (Icarus: `m[0]` resta `0x10`) |
| Un pezzo di vettore che esce in parte dal bordo, per esempio `q[i -: 3]` con `i` uguale a 1: lo standard scrive (o legge) solo i bit che esistono, noi e Verilator sbagliamo anche quelli, o scriviamo dall'altra parte del vettore. Qui il traduttore scrive una nota | `bounds/bo_part_*`, `bo_read_down`, `partial_assign/nba_overlap` | vedi `results-icarus.tsv` | Uguale |
| Un blocco `always @*` chiama una funzione che legge da sola un'altra variabile. Per lo standard il blocco parte solo se cambiano gli argomenti; noi e Verilator lo facciamo partire anche per quella variabile | `bounds/st_fn_reads_reg`, `st_fn_reads_input`, `sensitivity/sn_star_task` | `0x3F` | Uguale (Icarus: `0x0F`) |
| Un blocco che si sveglia solo per una parte di un segnale, `always @(a[3:0] or b[0])`: noi e Verilator lo facciamo partire per tutti i bit | `bounds/st_list_part` | `0x81` | Uguale (Icarus: `0x01`) |
| Un segnale che un blocco con clock alza e riabbassa con `=` nello stesso istante: per lo standard è un fronte, noi e Verilator non lo vediamo | `races/ra_blocking_pulse` | `0` | Uguale (Icarus: `1`) |
| Un parametro senza tipo riceve un valore di un'altra larghezza o con il segno, per esempio `#('1)` o `#(-4'sd1)`: deve prendere larghezza e segno del valore nuovo, noi teniamo quelli vecchi | `generate_params/g_untyped_width`, `nets_and_names/nn_param_untyped` | `$bits` = 32 | `$bits` = 1 |
| Due condizioni `iff` sullo stesso clock, scritte con lo stesso nome: una viene persa. È l'errore 10 senza il secondo nome | `sensitivity/sn_iff_two`, `sn_iff_edges`, `sn_iff_and_plain` | `0xd0` | `0x8d` |
| Il numero più piccolo diviso per -1, quando arrivano dagli ingressi: 0 invece di `0x80000000`. È l'errore 11 in forma più comune | `corner_values/cv_div_min32_pick` e altri 6 | `0x0` | `0x80000000` |
| Un valore `z` vale 0 per noi e per Verilator. In una voce di `casez` quella cifra non dovrebbe contare; un reset attivo basso lasciato scollegato, `.rn()`, da noi tiene il registro fermo a 0 | `case_xz/c_casez_var`, `interfaces_packages/lib_celldefine` | `3` | `3` (Icarus: `1`) |

La scrittura fuori da una memoria, la funzione e la lista di eventi le ha rifatte un lettore nuovo, che ha ricevuto solo i file e il comando: lo standard ammette una risposta sola, e Icarus dà quella. Quello del parametro è confermato anche da Icarus.

**Il confronto con Icarus** è su tutti i circuiti (programma `other_simulator.py`). Icarus parte da zero come Verilator (`start_from_zero.c`): da solo parte da `x`, e tanti registri resterebbero `x` per sempre. Il conto e il motivo di ogni differenza sono nella tabella "Noi e Verilator uguali, confronto con Icarus 12", in fondo. Tre circuiti (`int_wire_lt`, `int_not_wire`, `io_mul_add`) per il giudice sono uguali senza nessuna nota, ma Verilator li sbaglia quando li compila insieme al loro banco: è il difetto dell'errore 7, e chi simula così lo incontra.

### Errore 1: due righe eseguite al contrario

- 252 differenze. Il blocco fa `seen <= next` e poi `count = count + step`, con `next` uguale a `count + 1`. Quando `next` viene letto, `count` non è ancora cambiato: il valore giusto è uno solo, quello vecchio.
- Con `step` sempre 5 il giusto è 1, 6, 11. Verilator con le opzioni normali dà 6, 11, 16. Con `-O0`, `--public-flat-rw` o `-fno-split` dà 1, 6, 11, e così un altro simulatore, Icarus 12 (200 fronti su 200).
- Causa in Verilator: il passo `split` divide un blocco in blocchi più piccoli quando le righe non dipendono una dall'altra. Per saperlo guarda solo le variabili scritte nelle righe (`src/V3Split.cpp`, righe 389-420): non vede che `next` dipende da `count`, perché il filo sta fuori dal blocco. Poi i due pezzi vengono messi in ordine al contrario.
- Causa nel traduttore: legge il blocco intero, quindi dà il valore giusto, ma non avvisa. L'avviso sui valori che dipendono dall'ordine guarda solo se il registro è scritto da un altro processo (`front/netlist.py`, righe 608 e 633).
- È il più grave: il circuito è corretto, senza ambiguità, ed è scritto in un modo normale. Ho provato 20 forme (`cases/wire_before.sv`) e 14 danno due risposte: anche `wire w = x`, una macchina a stati con `s = n`, una memoria letta con un filo e scritta con `=`, un filo che passa da un modulo.
- Le forme salgono a 15 quando il circuito sta dentro un altro modulo, come in un chip vero (`wrapped.py`). La forma nuova è `findings/wire_before_both.sv`: tutte e due le righe usano `=`. Da solo il circuito è uguale, dentro un altro è diverso senza avviso: noi `0xfe`, Verilator `0x73`, 252 differenze. Un lettore nuovo l'ha rifatta: il valore giusto è uno solo, il nostro, e Icarus dà lo stesso. Quindi un modulo provato da solo e risultato uguale non è al sicuro.
- Non succede se tutte le scritture sono con `<=`, o se l'espressione è scritta dentro il blocco al posto del filo.

### Errore 2: il ciclo lungo

- Esempio a mano: `q` vale 0 e sono accesi i bit 1 e 2 di `x`. L'ultima scrittura vince, quindi `q` deve valere 2. Verilator dà 3, cioè 1 più 2.
- Con 64 giri è giusto, con 65 è sbagliato: fino a 64 Verilator scrive i giri uno dopo l'altro, oltre lascia il ciclo.
- Causa in Verilator: `src/V3LifePost.cpp`, righe 199-218. Toglie la copia che tiene il valore vecchio guardando solo l'ordine delle righe, e non pensa che un ciclo torna indietro.
- Causa nel traduttore: nessun avviso su un registro letto e scritto con `<=` in un ciclo rimasto ciclo. Il riferimento principale del giudice usa `-fno-life-post` (`front/tree.py`, riga 11), quindi solo il confronto con il modello del cliente lo vede.
- È fra i primi perché è codice comune e il risultato è del tutto diverso.

### Errore 3: l'uscita ferma

- Esempio a mano: cambia solo `hi`. `y` è sempre uguale a `hi`, quindi deve cambiare. In Verilator resta al valore vecchio finché non cambia un altro ingresso.
- Causa in Verilator: `src/V3OrderGraphBuilder.cpp`, righe 245-257. Se un blocco ha già scritto una parte di `x`, la lettura di un'altra parte di `x` non conta come ingresso del blocco. Il commento nel codice la chiama "Dangerous assumption".
- Si vede quando Verilator non riesce a dividere il vettore in pezzi, per esempio perché c'è un ciclo lungo.
- Il giudice normale lo vede poco (5 differenze), perché a ogni passo cambia quasi tutti gli ingressi insieme (`front/bench.py`, funzione `given`, riga 377). Con `-hold` lo stesso circuito, `sn_two_blocks_star`, ne dà 108.
- C'è una forma molto più comune, `findings/comb_chain.sv`, stesso difetto: `x[3:0]` viene dagli ingressi, un `always_comb` dà a `x[7:4]` un valore e poi, `if (c)`, un altro che legge `x[3:0]`. Noi `0xcff`, Verilator `0x25f`, 103 differenze, valore giusto unico. Un lettore nuovo l'ha rifatta su tutte le 131.072 combinazioni degli ingressi, con `a` che cambia più in fretta: Verilator sbaglia 0 volte con le opzioni normali, 65.536 volte con `--public-flat-rw`, 61.440 volte con `-O0`. Il numero dipende dall'ordine: se è `c` a cambiare più in fretta non sbaglia mai. Quindi la vede chi simula con i segnali pubblici o senza ottimizzazioni. Verilator scrive l'avviso UNOPTFLAT, il traduttore niente. Altre forme in `cases/parts.sv`: 3 su 13 danno due risposte.

### Errore 4: il filo letto dopo un `=`

- 252 differenze. Il blocco fa `count = count + step` e poi `seen <= next`, con `next` uguale a `count + 1`. Noi prendiamo il `next` di prima, il Verilator del cliente quello di dopo.
- Con `step` sempre 5, noi diamo 1, 6, 11. Verilator con le opzioni normali dà 6, 11, 16. Con `--public-flat-rw` o con `-O0` dà 1, 6, 11.
- Chi ha ragione: nessuno dei due sbaglia. Il filo è un processo a parte, e lo standard non dice se si aggiorna prima o dopo la riga successiva (IEEE 1800, 4.7 e 4.8; il testo ufficiale non era leggibile, il lettore ha controllato su due pagine che lo riportano). È il circuito a essere ambiguo.
- Perché è un errore nostro: il traduttore avvisa già quando un valore dipende dall'ordine dei processi, ma qui non lo fa. In `front/netlist.py`, righe 608 e 633, guarda solo se il valore è scritto da un altro processo, e qui a scriverlo è lo stesso blocco che poi legge il filo.
- Causa in Verilator: i passi `gate` e `dfg` sostituiscono il filo con la sua espressione dentro il blocco, e così leggono il valore appena scritto. Senza tutti e due i passi torna il valore vecchio.
- Anche qui un modulo provato da solo può sembrare a posto: la coppia `x = x + b; y <= l`, con `l` fatto da un `always_comb` che legge il filo, da sola è uguale e dentro un altro modulo è diversa senza avviso (riga `comb` con `-wrap` nella tabella di `orders.py`).
- È quarto, prima di altri con un valore solo giusto, perché è un modo di scrivere comune nel codice vecchio (contatori con `=` e fili di confronto) e cambia tutto il valore. Quanto sia comune non l'ho misurato. Gli altri casi sono in `cases/wire_inside.sv`: con una memoria, un ciclo, una funzione, un modulo.

### Errori 5, 6, 7 e 8: una radice comune

Gli elementi di una memoria da 8 o 16 bit, in C++, diventano `int`, cioè un numero con il segno. Lo standard Verilog qui vuole numeri senza segno.
Verilator aggiunge la conversione giusta per le variabili semplici (`src/V3Cast.cpp`, righe 216-226), ma non per gli elementi di un vettore (riga 220 e righe 85 e 123-125).
Lo stesso succede con le differenze fra due confronti, come `32'(a < b) - 32'(b < c)`.

Il traduttore conosce già questo difetto, ma lo cerca solo in due posti: uno spostamento a destra e un confronto, quando tutto sta in una sola espressione (`front/execute.py`, `is_int` a riga 511, usata alle righe 172 e 182).

- **Errore 5.** 210 differenze. Con `m[0]=0` e `m[1]=1` la differenza è `0xffffffff` e deve finire solo nei bit da 16 a 47. Verilator mette a 1 anche i bit da 48 a 63. Per scrivere un valore a cavallo di due parole Verilator lo sposta a destra da solo (`src/V3Expand.cpp`, riga 298): nel sorgente non c'è nessuno spostamento, quindi il traduttore non ha niente da riconoscere. Lo stesso errore può restare nascosto quando il modulo si prova da solo: il mio circuito `iw_cat` da solo è uguale, messo dentro un altro modulo (`wrapped.py`) è diverso senza avviso.
- **Errore 6.** Con le opzioni normali di Verilator `65535 * 65535 >= 0x80000000` dà 0. Lo standard dà 1, perché il prodotto è `0xfffe0001`. Il prodotto supera il massimo di un `int`: il C++ non definisce questo caso, e il compilatore dà per scontato che non succeda. Il giudice non lo vede perché compila con `-O0` (`front/bench.py`, riga 72), mentre un cliente riceve `-Os`. Come rifarlo: `python3 -I run.py -Os int_overflow` in `lab/rtl-fpga/extra-translator-hunt`.
- **Errore 7.** 147 differenze. Con `m[0]=0` e `m[1]=240` la differenza è `0xffffff10`, e spostata di 4 dà `0x0ffffff1`. `is_int` si ferma quando trova una variabile, ma Verilator più tardi sostituisce la variabile con la sua espressione.
- **Errore 8.** 92 differenze. Verilator porta lo spostamento dentro i due rami della scelta (`src/V3DfgPeephole.cpp`, riga 2991). `is_int` guarda i rami prima di questa modifica e trova una costante, che non è `int`.

### Errore 9: la potenza di 2

- 134 differenze. `2 ** 40` su 64 bit dà `0x100` invece di `0x10000000000`: sbagliano tutti gli esponenti da 32 a 63.
- Causa in Verilator: `src/V3Const.cpp`, righe 2260-2268. Trasforma `2 ** e` in `1 << e`, ma quell'1 è un numero di 32 bit.
- Causa nel traduttore: conosce già questo caso quando vede `1 << e` (`front/execute.py`, riga 181). Qui la trasformazione avviene dopo, quindi vede ancora una potenza e non avvisa.

### Errore 10: due condizioni sullo stesso clock

- 290 differenze. Con `e=0` e `f=1` il registro deve cambiare, e Verilator lo tiene fermo.
- Causa in Verilator: `src/V3Const.cpp`, righe 3649-3661. Toglie i fronti doppi confrontando solo il clock, senza guardare la condizione `iff`.
- Causa nel traduttore: legge l'albero quando i due nomi sono ancora diversi, e non avvisa.

### Errore 11: il numero più piccolo diviso per -1

- 121 differenze. `-2147483648 / -1` fa 2147483648, che non sta in 32 bit con il segno: restano i bit `0x80000000`. Noi diamo 0.
- Lo standard non nomina questo caso. Vale la regola generale: si tengono i 32 bit bassi del risultato, e 0 non lo è in nessun modo.
- Da dove viene lo 0: Verilator ha due conti diversi. Quando il conto lo fa il circuito che gira, dà 0, per non far fermare il programma (`include/verilated_funcs.h`, riga 1323). Quando i due numeri sono costanti e li semplifica prima, dà `0x80000000`. Il traduttore copia sempre il primo.
- Causa nel traduttore: conosce il caso e sa avvisare (`front/netlist.py`, riga 351), ma in `front/execute.py`, riga 167, il conto fra due costanti è fatto subito e la divisione sparisce prima di arrivare al controllo. L'eccezione prevista è solo 0 diviso 0.
- Succede con variabili locali, argomenti di funzione e cicli su costanti (circuiti `cv_div_if` e `cv_div_loop`). È raro, per questo è l'ultimo.
- Da sapere: quando i numeri arrivano dagli ingressi, noi e Verilator diamo tutti e due 0. Il giudice dice uguale, ma il valore resta sbagliato rispetto alla regola generale (circuito `cv_div_min32_pick`).

## Tabella per argomento

Un solo circuito sta nella colonna "prova non riuscita": `late_rewrites/top_word_ones_big` scrive bit oltre la fine di un vettore. Il modello di Verilator scrive fuori dalla sua memoria e si rompe. Non è un errore silenzioso: il traduttore dà il valore giusto e avvisa.

Gli argomenti con gli elementi di memoria sono fatti apposta per l'errore trovato, quindi lì i "diversi" sono tanti ma la radice è una sola. Lo stesso vale per i cicli lunghi e per le liste di sensibilità.

<!-- tables -->
### Con il giudice normale (`results.tsv`)

| argomento | provati | uguali | **diversi senza avviso** | due risposte, con avviso | fermati | rifiutati da Verilator | uguali solo in parte | prova non riuscita |
|---|---|---|---|---|---|---|---|---|
| segni e larghezze | 28 | 23 | 5 | 0 | 0 | 0 | 0 | 0 |
| assegnamenti parziali | 22 | 22 | 0 | 0 | 0 | 0 | 0 | 0 |
| struct e union | 11 | 8 | 0 | 0 | 2 | 1 | 0 | 0 |
| array a più dimensioni | 27 | 27 | 0 | 0 | 0 | 0 | 0 | 0 |
| funzioni e task | 23 | 18 | 0 | 0 | 3 | 0 | 2 | 0 |
| generate e parametri | 15 | 15 | 0 | 0 | 0 | 0 | 0 | 0 |
| case con ? e z | 18 | 18 | 0 | 0 | 0 | 0 | 0 | 0 |
| reset asincroni | 17 | 17 | 0 | 0 | 0 | 0 | 0 | 0 |
| più clock | 25 | 25 | 0 | 0 | 0 | 0 | 0 | 0 |
| latch | 18 | 16 | 0 | 0 | 2 | 0 | 0 | 0 |
| memorie | 19 | 19 | 0 | 0 | 0 | 0 | 0 | 0 |
| valori iniziali | 18 | 16 | 0 | 1 | 1 | 0 | 0 | 0 |
| interfacce e package | 14 | 14 | 0 | 0 | 0 | 0 | 0 | 0 |
| funzioni con effetti, ordine | 30 | 29 | 0 | 0 | 0 | 0 | 1 | 0 |
| forme rare (enum, primitive, porte) | 47 | 42 | 0 | 1 | 4 | 0 | 0 | 0 |
| riscritture tarde di Verilator | 54 | 46 | 0 | 2 | 5 | 0 | 0 | 1 |
| elementi di memoria: spostamenti e confronti | 107 | 77 | 26 | 4 | 0 | 0 | 0 | 0 |
| elementi di memoria in vettori larghi | 22 | 17 | 5 | 0 | 0 | 0 | 0 | 0 |
| elementi di memoria: prodotti e somme | 18 | 16 | 2 | 0 | 0 | 0 | 0 | 0 |
| cicli di più di 64 giri | 19 | 13 | 5 | 1 | 0 | 0 | 0 | 0 |
| liste di sensibilità e blocchi combinatori | 39 | 23 | 13 | 0 | 2 | 1 | 0 | 0 |
| costanti che si scoprono tardi | 58 | 37 | 2 | 0 | 0 | 19 | 0 | 0 |
| vettori che dipendono da se stessi | 32 | 21 | 0 | 0 | 11 | 0 | 0 | 0 |
| tabelle, case e ordine delle scritture | 33 | 32 | 0 | 1 | 0 | 0 | 0 | 0 |
| valori estremi: divisioni, conteggi, spostamenti enormi | 40 | 27 | 2 | 1 | 6 | 4 | 0 | 0 |
| conti fra costanti in variabili locali | 25 | 25 | 0 | 0 | 0 | 0 | 0 | 0 |
| reti a più guide, istanze, nomi | 28 | 22 | 0 | 0 | 4 | 2 | 0 | 0 |
| ordine delle scritture con <= | 26 | 26 | 0 | 0 | 0 | 0 | 0 | 0 |
| latch e blocchi che si leggono a vicenda | 18 | 7 | 0 | 0 | 11 | 0 | 0 | 0 |
| fili letti dopo aver cambiato il registro con = | 19 | 11 | 8 | 0 | 0 | 0 | 0 | 0 |
| fili letti prima di cambiare il registro con = | 20 | 6 | 14 | 0 | 0 | 0 | 0 | 0 |
| letture e scritture nello stesso istante | 25 | 19 | 5 | 1 | 0 | 0 | 0 | 0 |
| valori all'inizio | 19 | 14 | 0 | 0 | 5 | 0 | 0 | 0 |
| blocchi quasi uguali | 17 | 17 | 0 | 0 | 0 | 0 | 0 | 0 |
| altre forme: ritardi, assert, bind, pattern, eventi | 52 | 40 | 0 | 0 | 8 | 4 | 0 | 0 |
| indici fuori dai limiti, liste di eventi incomplete | 37 | 37 | 0 | 0 | 0 | 0 | 0 | 0 |
| un vettore scritto a pezzi da più blocchi | 13 | 10 | 3 | 0 | 0 | 0 | 0 | 0 |
| **totale** | 1053 | 852 | 90 | 12 | 64 | 31 | 3 | 1 |

### Con il C++ compilato come da un cliente, `-Os` (`results-Os.tsv`)

| argomento | provati | uguali | **diversi senza avviso** | due risposte, con avviso | fermati | rifiutati da Verilator | uguali solo in parte | prova non riuscita |
|---|---|---|---|---|---|---|---|---|
| segni e larghezze | 28 | 23 | 5 | 0 | 0 | 0 | 0 | 0 |
| assegnamenti parziali | 22 | 22 | 0 | 0 | 0 | 0 | 0 | 0 |
| struct e union | 11 | 8 | 0 | 0 | 2 | 1 | 0 | 0 |
| array a più dimensioni | 27 | 27 | 0 | 0 | 0 | 0 | 0 | 0 |
| funzioni e task | 23 | 18 | 0 | 0 | 3 | 0 | 2 | 0 |
| generate e parametri | 15 | 15 | 0 | 0 | 0 | 0 | 0 | 0 |
| case con ? e z | 18 | 18 | 0 | 0 | 0 | 0 | 0 | 0 |
| reset asincroni | 17 | 17 | 0 | 0 | 0 | 0 | 0 | 0 |
| più clock | 25 | 25 | 0 | 0 | 0 | 0 | 0 | 0 |
| latch | 18 | 16 | 0 | 0 | 2 | 0 | 0 | 0 |
| memorie | 19 | 19 | 0 | 0 | 0 | 0 | 0 | 0 |
| valori iniziali | 18 | 16 | 0 | 1 | 1 | 0 | 0 | 0 |
| interfacce e package | 14 | 14 | 0 | 0 | 0 | 0 | 0 | 0 |
| funzioni con effetti, ordine | 30 | 29 | 0 | 0 | 0 | 0 | 1 | 0 |
| forme rare (enum, primitive, porte) | 47 | 42 | 0 | 1 | 4 | 0 | 0 | 0 |
| riscritture tarde di Verilator | 54 | 46 | 0 | 2 | 5 | 0 | 0 | 1 |
| elementi di memoria: spostamenti e confronti | 107 | 77 | 26 | 4 | 0 | 0 | 0 | 0 |
| elementi di memoria in vettori larghi | 22 | 17 | 5 | 0 | 0 | 0 | 0 | 0 |
| elementi di memoria: prodotti e somme | 18 | 13 | 5 | 0 | 0 | 0 | 0 | 0 |
| cicli di più di 64 giri | 19 | 13 | 5 | 1 | 0 | 0 | 0 | 0 |
| liste di sensibilità e blocchi combinatori | 39 | 23 | 13 | 0 | 2 | 1 | 0 | 0 |
| costanti che si scoprono tardi | 58 | 37 | 2 | 0 | 0 | 19 | 0 | 0 |
| vettori che dipendono da se stessi | 32 | 21 | 0 | 0 | 11 | 0 | 0 | 0 |
| tabelle, case e ordine delle scritture | 33 | 32 | 0 | 1 | 0 | 0 | 0 | 0 |
| valori estremi: divisioni, conteggi, spostamenti enormi | 40 | 27 | 2 | 1 | 6 | 4 | 0 | 0 |
| conti fra costanti in variabili locali | 25 | 25 | 0 | 0 | 0 | 0 | 0 | 0 |
| reti a più guide, istanze, nomi | 28 | 22 | 0 | 0 | 4 | 2 | 0 | 0 |
| ordine delle scritture con <= | 26 | 26 | 0 | 0 | 0 | 0 | 0 | 0 |
| latch e blocchi che si leggono a vicenda | 18 | 7 | 0 | 0 | 11 | 0 | 0 | 0 |
| fili letti dopo aver cambiato il registro con = | 19 | 11 | 8 | 0 | 0 | 0 | 0 | 0 |
| fili letti prima di cambiare il registro con = | 20 | 6 | 14 | 0 | 0 | 0 | 0 | 0 |
| letture e scritture nello stesso istante | 25 | 19 | 5 | 1 | 0 | 0 | 0 | 0 |
| valori all'inizio | 19 | 14 | 0 | 0 | 5 | 0 | 0 | 0 |
| blocchi quasi uguali | 17 | 17 | 0 | 0 | 0 | 0 | 0 | 0 |
| altre forme: ritardi, assert, bind, pattern, eventi | 52 | 40 | 0 | 0 | 8 | 4 | 0 | 0 |
| indici fuori dai limiti, liste di eventi incomplete | 37 | 37 | 0 | 0 | 0 | 0 | 0 | 0 |
| un vettore scritto a pezzi da più blocchi | 13 | 10 | 3 | 0 | 0 | 0 | 0 | 0 |
| **totale** | 1053 | 849 | 93 | 12 | 64 | 31 | 3 | 1 |

### Con quasi tutti gli ingressi fermi a ogni passo, `-hold` (`results-hold.tsv`)

| argomento | provati | uguali | **diversi senza avviso** | due risposte, con avviso | fermati | rifiutati da Verilator | uguali solo in parte | prova non riuscita |
|---|---|---|---|---|---|---|---|---|
| segni e larghezze | 28 | 23 | 5 | 0 | 0 | 0 | 0 | 0 |
| assegnamenti parziali | 22 | 22 | 0 | 0 | 0 | 0 | 0 | 0 |
| struct e union | 11 | 8 | 0 | 0 | 2 | 1 | 0 | 0 |
| array a più dimensioni | 27 | 27 | 0 | 0 | 0 | 0 | 0 | 0 |
| funzioni e task | 23 | 18 | 0 | 0 | 3 | 0 | 2 | 0 |
| generate e parametri | 15 | 15 | 0 | 0 | 0 | 0 | 0 | 0 |
| case con ? e z | 18 | 18 | 0 | 0 | 0 | 0 | 0 | 0 |
| reset asincroni | 17 | 17 | 0 | 0 | 0 | 0 | 0 | 0 |
| più clock | 25 | 25 | 0 | 0 | 0 | 0 | 0 | 0 |
| latch | 18 | 16 | 0 | 0 | 2 | 0 | 0 | 0 |
| memorie | 19 | 19 | 0 | 0 | 0 | 0 | 0 | 0 |
| valori iniziali | 18 | 16 | 0 | 1 | 1 | 0 | 0 | 0 |
| interfacce e package | 14 | 14 | 0 | 0 | 0 | 0 | 0 | 0 |
| funzioni con effetti, ordine | 30 | 29 | 0 | 0 | 0 | 0 | 1 | 0 |
| forme rare (enum, primitive, porte) | 47 | 42 | 0 | 1 | 4 | 0 | 0 | 0 |
| riscritture tarde di Verilator | 54 | 46 | 0 | 2 | 5 | 0 | 0 | 1 |
| elementi di memoria: spostamenti e confronti | 107 | 78 | 26 | 3 | 0 | 0 | 0 | 0 |
| elementi di memoria in vettori larghi | 22 | 17 | 5 | 0 | 0 | 0 | 0 | 0 |
| elementi di memoria: prodotti e somme | 18 | 16 | 2 | 0 | 0 | 0 | 0 | 0 |
| cicli di più di 64 giri | 19 | 13 | 5 | 1 | 0 | 0 | 0 | 0 |
| liste di sensibilità e blocchi combinatori | 39 | 23 | 13 | 0 | 2 | 1 | 0 | 0 |
| costanti che si scoprono tardi | 58 | 37 | 2 | 0 | 0 | 19 | 0 | 0 |
| vettori che dipendono da se stessi | 32 | 21 | 0 | 0 | 11 | 0 | 0 | 0 |
| tabelle, case e ordine delle scritture | 33 | 32 | 0 | 1 | 0 | 0 | 0 | 0 |
| valori estremi: divisioni, conteggi, spostamenti enormi | 40 | 27 | 2 | 1 | 6 | 4 | 0 | 0 |
| conti fra costanti in variabili locali | 25 | 25 | 0 | 0 | 0 | 0 | 0 | 0 |
| reti a più guide, istanze, nomi | 28 | 22 | 0 | 0 | 4 | 2 | 0 | 0 |
| ordine delle scritture con <= | 26 | 26 | 0 | 0 | 0 | 0 | 0 | 0 |
| latch e blocchi che si leggono a vicenda | 18 | 7 | 0 | 0 | 11 | 0 | 0 | 0 |
| fili letti dopo aver cambiato il registro con = | 19 | 11 | 8 | 0 | 0 | 0 | 0 | 0 |
| fili letti prima di cambiare il registro con = | 20 | 6 | 14 | 0 | 0 | 0 | 0 | 0 |
| letture e scritture nello stesso istante | 25 | 19 | 5 | 1 | 0 | 0 | 0 | 0 |
| valori all'inizio | 19 | 14 | 0 | 0 | 5 | 0 | 0 | 0 |
| blocchi quasi uguali | 17 | 17 | 0 | 0 | 0 | 0 | 0 | 0 |
| altre forme: ritardi, assert, bind, pattern, eventi | 52 | 40 | 0 | 0 | 8 | 4 | 0 | 0 |
| indici fuori dai limiti, liste di eventi incomplete | 37 | 37 | 0 | 0 | 0 | 0 | 0 | 0 |
| un vettore scritto a pezzi da più blocchi | 13 | 10 | 3 | 0 | 0 | 0 | 0 | 0 |
| **totale** | 1053 | 853 | 90 | 11 | 64 | 31 | 3 | 1 |

### Con Verilator a due thread, `-threads` (`results-threads.tsv`)

| argomento | provati | uguali | **diversi senza avviso** | due risposte, con avviso | fermati | rifiutati da Verilator | uguali solo in parte | prova non riuscita |
|---|---|---|---|---|---|---|---|---|
| segni e larghezze | 28 | 23 | 5 | 0 | 0 | 0 | 0 | 0 |
| assegnamenti parziali | 22 | 22 | 0 | 0 | 0 | 0 | 0 | 0 |
| struct e union | 11 | 8 | 0 | 0 | 2 | 1 | 0 | 0 |
| array a più dimensioni | 27 | 27 | 0 | 0 | 0 | 0 | 0 | 0 |
| funzioni e task | 23 | 18 | 0 | 0 | 3 | 0 | 2 | 0 |
| generate e parametri | 15 | 15 | 0 | 0 | 0 | 0 | 0 | 0 |
| case con ? e z | 18 | 18 | 0 | 0 | 0 | 0 | 0 | 0 |
| reset asincroni | 17 | 17 | 0 | 0 | 0 | 0 | 0 | 0 |
| più clock | 25 | 25 | 0 | 0 | 0 | 0 | 0 | 0 |
| latch | 18 | 16 | 0 | 0 | 2 | 0 | 0 | 0 |
| memorie | 19 | 19 | 0 | 0 | 0 | 0 | 0 | 0 |
| valori iniziali | 18 | 16 | 0 | 1 | 1 | 0 | 0 | 0 |
| interfacce e package | 14 | 14 | 0 | 0 | 0 | 0 | 0 | 0 |
| funzioni con effetti, ordine | 30 | 29 | 0 | 0 | 0 | 0 | 1 | 0 |
| forme rare (enum, primitive, porte) | 47 | 42 | 0 | 1 | 4 | 0 | 0 | 0 |
| riscritture tarde di Verilator | 54 | 46 | 0 | 2 | 5 | 0 | 0 | 1 |
| elementi di memoria: spostamenti e confronti | 107 | 77 | 26 | 4 | 0 | 0 | 0 | 0 |
| elementi di memoria in vettori larghi | 22 | 17 | 5 | 0 | 0 | 0 | 0 | 0 |
| elementi di memoria: prodotti e somme | 18 | 16 | 2 | 0 | 0 | 0 | 0 | 0 |
| cicli di più di 64 giri | 19 | 13 | 5 | 1 | 0 | 0 | 0 | 0 |
| liste di sensibilità e blocchi combinatori | 39 | 23 | 13 | 0 | 2 | 1 | 0 | 0 |
| costanti che si scoprono tardi | 58 | 37 | 2 | 0 | 0 | 19 | 0 | 0 |
| vettori che dipendono da se stessi | 32 | 21 | 0 | 0 | 11 | 0 | 0 | 0 |
| tabelle, case e ordine delle scritture | 33 | 32 | 0 | 1 | 0 | 0 | 0 | 0 |
| valori estremi: divisioni, conteggi, spostamenti enormi | 40 | 27 | 2 | 1 | 6 | 4 | 0 | 0 |
| conti fra costanti in variabili locali | 25 | 25 | 0 | 0 | 0 | 0 | 0 | 0 |
| reti a più guide, istanze, nomi | 28 | 22 | 0 | 0 | 4 | 2 | 0 | 0 |
| ordine delle scritture con <= | 26 | 26 | 0 | 0 | 0 | 0 | 0 | 0 |
| latch e blocchi che si leggono a vicenda | 18 | 7 | 0 | 0 | 11 | 0 | 0 | 0 |
| fili letti dopo aver cambiato il registro con = | 19 | 11 | 8 | 0 | 0 | 0 | 0 | 0 |
| fili letti prima di cambiare il registro con = | 20 | 6 | 14 | 0 | 0 | 0 | 0 | 0 |
| letture e scritture nello stesso istante | 25 | 19 | 5 | 1 | 0 | 0 | 0 | 0 |
| valori all'inizio | 19 | 14 | 0 | 0 | 5 | 0 | 0 | 0 |
| blocchi quasi uguali | 17 | 17 | 0 | 0 | 0 | 0 | 0 | 0 |
| altre forme: ritardi, assert, bind, pattern, eventi | 52 | 40 | 0 | 0 | 8 | 4 | 0 | 0 |
| indici fuori dai limiti, liste di eventi incomplete | 37 | 37 | 0 | 0 | 0 | 0 | 0 | 0 |
| un vettore scritto a pezzi da più blocchi | 13 | 10 | 3 | 0 | 0 | 0 | 0 | 0 |
| **totale** | 1053 | 852 | 90 | 12 | 64 | 31 | 3 | 1 |

### Con l'ultimo Verilator al posto della 5.054, solo le uscite, `-newer` (`results-newer.tsv`)

| argomento | provati | uguali | **diversi senza avviso** | due risposte, con avviso | fermati | rifiutati da Verilator | uguali solo in parte | prova non riuscita |
|---|---|---|---|---|---|---|---|---|
| segni e larghezze | 28 | 28 | 0 | 0 | 0 | 0 | 0 | 0 |
| assegnamenti parziali | 22 | 22 | 0 | 0 | 0 | 0 | 0 | 0 |
| struct e union | 11 | 8 | 0 | 0 | 2 | 1 | 0 | 0 |
| array a più dimensioni | 27 | 27 | 0 | 0 | 0 | 0 | 0 | 0 |
| funzioni e task | 23 | 18 | 0 | 0 | 3 | 0 | 2 | 0 |
| generate e parametri | 15 | 14 | 1 | 0 | 0 | 0 | 0 | 0 |
| case con ? e z | 18 | 18 | 0 | 0 | 0 | 0 | 0 | 0 |
| reset asincroni | 17 | 17 | 0 | 0 | 0 | 0 | 0 | 0 |
| più clock | 25 | 25 | 0 | 0 | 0 | 0 | 0 | 0 |
| latch | 18 | 16 | 0 | 0 | 2 | 0 | 0 | 0 |
| memorie | 19 | 19 | 0 | 0 | 0 | 0 | 0 | 0 |
| valori iniziali | 18 | 16 | 0 | 1 | 1 | 0 | 0 | 0 |
| interfacce e package | 14 | 14 | 0 | 0 | 0 | 0 | 0 | 0 |
| funzioni con effetti, ordine | 30 | 29 | 0 | 0 | 0 | 0 | 1 | 0 |
| forme rare (enum, primitive, porte) | 47 | 42 | 0 | 1 | 4 | 0 | 0 | 0 |
| riscritture tarde di Verilator | 54 | 46 | 0 | 2 | 5 | 0 | 0 | 1 |
| elementi di memoria: spostamenti e confronti | 107 | 106 | 0 | 1 | 0 | 0 | 0 | 0 |
| elementi di memoria in vettori larghi | 22 | 22 | 0 | 0 | 0 | 0 | 0 | 0 |
| elementi di memoria: prodotti e somme | 18 | 18 | 0 | 0 | 0 | 0 | 0 | 0 |
| cicli di più di 64 giri | 19 | 19 | 0 | 0 | 0 | 0 | 0 | 0 |
| liste di sensibilità e blocchi combinatori | 39 | 31 | 5 | 0 | 2 | 1 | 0 | 0 |
| costanti che si scoprono tardi | 58 | 58 | 0 | 0 | 0 | 0 | 0 | 0 |
| vettori che dipendono da se stessi | 32 | 21 | 0 | 0 | 11 | 0 | 0 | 0 |
| tabelle, case e ordine delle scritture | 33 | 33 | 0 | 0 | 0 | 0 | 0 | 0 |
| valori estremi: divisioni, conteggi, spostamenti enormi | 40 | 25 | 8 | 1 | 6 | 0 | 0 | 0 |
| conti fra costanti in variabili locali | 25 | 24 | 1 | 0 | 0 | 0 | 0 | 0 |
| reti a più guide, istanze, nomi | 28 | 21 | 1 | 0 | 4 | 2 | 0 | 0 |
| ordine delle scritture con <= | 26 | 26 | 0 | 0 | 0 | 0 | 0 | 0 |
| latch e blocchi che si leggono a vicenda | 18 | 7 | 0 | 0 | 11 | 0 | 0 | 0 |
| fili letti dopo aver cambiato il registro con = | 19 | 11 | 8 | 0 | 0 | 0 | 0 | 0 |
| fili letti prima di cambiare il registro con = | 20 | 7 | 13 | 0 | 0 | 0 | 0 | 0 |
| letture e scritture nello stesso istante | 25 | 19 | 5 | 1 | 0 | 0 | 0 | 0 |
| valori all'inizio | 19 | 14 | 0 | 0 | 5 | 0 | 0 | 0 |
| blocchi quasi uguali | 17 | 17 | 0 | 0 | 0 | 0 | 0 | 0 |
| altre forme: ritardi, assert, bind, pattern, eventi | 52 | 40 | 0 | 0 | 8 | 4 | 0 | 0 |
| indici fuori dai limiti, liste di eventi incomplete | 37 | 37 | 0 | 0 | 0 | 0 | 0 | 0 |
| un vettore scritto a pezzi da più blocchi | 13 | 13 | 0 | 0 | 0 | 0 | 0 | 0 |
| **totale** | 1053 | 928 | 42 | 7 | 64 | 8 | 3 | 1 |

### Noi e Verilator uguali, confronto con Icarus 12 (`results-icarus.tsv`, `icarus-reasons.tsv`)

I circuiti sono 1053, quelli che per il giudice sono uguali 852. Di questi: uguali anche in Icarus 624, diversi 90, non provati 132 (Icarus, Verilator o il banco non li accetta, o Verilator si ferma da solo per un `unique case` senza voce), non decisi perché Icarus conosce meno di metà dei bit 6. I diversi, guardati uno per uno:

| Perché | Di chi è lo sbaglio | Quanti | Circuiti |
|---|---|---|---|
| Scrittura fuori da una memoria o da un vettore | Comune a noi e a Verilator | 13 | `a_oob_wideidx`, `bo_bit_reg`, `bo_bit_wide`, `bo_write_blocking`, `bo_write_byte_of_word`, `bo_write_comb`, `bo_write_integer`, `bo_write_minus`, `bo_write_one_more`, `bo_write_six_wide`, `bo_write_sum_wide`, `bo_write_two_dims`, `bo_write_wide` |
| Pezzo di vettore a cavallo del bordo | Comune, il traduttore scrive una nota | 11 | `bo_part_down`, `bo_part_down_32`, `bo_part_packed`, `bo_part_reg`, `bo_part_signed`, `bo_part_up`, `bo_part_wide_down`, `bo_read_down`, `bo_read_signed`, `ko_part_over`, `nba_overlap` |
| `always @*` con una funzione o un task che legge altro | Comune | 4 | `sn_star_task`, `st_fn_reads_input`, `st_fn_reads_reg`, `st_task_reads` |
| Lista di eventi con solo una parte di un segnale | Comune | 1 | `st_list_part` |
| Impulso di durata zero | Comune | 1 | `ra_blocking_pulse` |
| Parametro senza tipo | Comune | 2 | `g_untyped_width`, `nn_param_untyped` |
| Il numero più piccolo diviso per -1 | Comune | 9 | `cv_div_cond_const`, `cv_div_cond_same`, `cv_div_min32`, `cv_div_min32_pick`, `cv_div_min64`, `cv_div_min_reg`, `cv_div_neg_arg`, `cv_div_table`, `ko_div_by_one` |
| Valore `z` letto come 0 | Comune | 2 | `c_casez_var`, `lib_celldefine` |
| La radice degli errori 5-8: si vede quando il circuito è compilato insieme al banco | Solo Verilator: il nostro valore è giusto | 20 | `e_add_after`, `e_cmp_diff`, `e_elem_xor`, `e_gte_mux`, `e_lt_two`, `e_lt_zero_diff`, `e_mux_elems`, `e_rot`, `e_sel_of_diff`, `e_shr_or`, `e_shr_shr`, `e_shr_var`, `e_wide_lt`, `int_cond`, `int_div`, `int_not_wire`, `int_reg_shr`, `int_wire_lt`, `io_average`, `io_mul_add` |
| Inizio della simulazione: valori che partono da `x`, fronti fatti da un `initial` o dal primo valore | Nessuno | 7 | `i_clk_like_reg`, `i_function_state`, `k_ripple`, `r_gated`, `r_gen`, `ra_toggle_event`, `so_edge_initial_write` |
| Lo standard non fissa l'ordine o non dice niente | Nessuno | 10 | `dw_concat`, `lo_function`, `ra_blocking_then_edge`, `ra_clock_inverted`, `se_order_args`, `se_out_index`, `se_var_then_call`, `st_fn_assign`, `wi_comb_twice`, `wi_edge_two_blocks` |
| Icarus sbaglia o resta a un valore vecchio | Icarus | 10 | `a2d`, `g_width_expr`, `rf_bits_fn`, `rf_signed_packed`, `rf_union`, `se_foreach_rev`, `se_implies`, `sn_feedback_alias`, `sn_feedback_latch`, `wi_comb_read_before` |

### Gli stessi circuiti dentro un altro modulo (`results-wrapped.tsv`)

Nell'ultima colonna ci sono anche i circuiti con una porta che non è un vettore semplice: non si possono chiudere in un altro modulo.

| argomento | provati | uguali | **diversi senza avviso** | due risposte, con avviso | fermati | rifiutati da Verilator | uguali solo in parte | prova non riuscita |
|---|---|---|---|---|---|---|---|---|
| segni e larghezze | 28 | 23 | 5 | 0 | 0 | 0 | 0 | 0 |
| assegnamenti parziali | 22 | 22 | 0 | 0 | 0 | 0 | 0 | 0 |
| struct e union | 11 | 8 | 0 | 0 | 2 | 1 | 0 | 0 |
| array a più dimensioni | 27 | 23 | 0 | 0 | 0 | 0 | 0 | 4 |
| funzioni e task | 23 | 18 | 0 | 0 | 3 | 0 | 2 | 0 |
| generate e parametri | 15 | 15 | 0 | 0 | 0 | 0 | 0 | 0 |
| case con ? e z | 18 | 17 | 0 | 0 | 0 | 1 | 0 | 0 |
| reset asincroni | 17 | 17 | 0 | 0 | 0 | 0 | 0 | 0 |
| più clock | 25 | 25 | 0 | 0 | 0 | 0 | 0 | 0 |
| latch | 18 | 16 | 0 | 0 | 2 | 0 | 0 | 0 |
| memorie | 19 | 19 | 0 | 0 | 0 | 0 | 0 | 0 |
| valori iniziali | 18 | 16 | 0 | 1 | 1 | 0 | 0 | 0 |
| interfacce e package | 14 | 14 | 0 | 0 | 0 | 0 | 0 | 0 |
| funzioni con effetti, ordine | 30 | 29 | 0 | 0 | 0 | 0 | 1 | 0 |
| forme rare (enum, primitive, porte) | 47 | 42 | 0 | 1 | 4 | 0 | 0 | 0 |
| riscritture tarde di Verilator | 54 | 46 | 0 | 2 | 5 | 0 | 0 | 1 |
| elementi di memoria: spostamenti e confronti | 107 | 77 | 26 | 4 | 0 | 0 | 0 | 0 |
| elementi di memoria in vettori larghi | 22 | 16 | 6 | 0 | 0 | 0 | 0 | 0 |
| elementi di memoria: prodotti e somme | 18 | 16 | 2 | 0 | 0 | 0 | 0 | 0 |
| cicli di più di 64 giri | 19 | 13 | 5 | 1 | 0 | 0 | 0 | 0 |
| liste di sensibilità e blocchi combinatori | 39 | 24 | 12 | 0 | 2 | 1 | 0 | 0 |
| costanti che si scoprono tardi | 58 | 37 | 2 | 0 | 0 | 19 | 0 | 0 |
| vettori che dipendono da se stessi | 32 | 21 | 0 | 0 | 11 | 0 | 0 | 0 |
| tabelle, case e ordine delle scritture | 33 | 32 | 0 | 1 | 0 | 0 | 0 | 0 |
| valori estremi: divisioni, conteggi, spostamenti enormi | 40 | 27 | 2 | 1 | 6 | 4 | 0 | 0 |
| conti fra costanti in variabili locali | 25 | 25 | 0 | 0 | 0 | 0 | 0 | 0 |
| reti a più guide, istanze, nomi | 28 | 22 | 0 | 0 | 4 | 2 | 0 | 0 |
| ordine delle scritture con <= | 26 | 25 | 0 | 0 | 0 | 0 | 0 | 1 |
| latch e blocchi che si leggono a vicenda | 18 | 7 | 0 | 0 | 11 | 0 | 0 | 0 |
| fili letti dopo aver cambiato il registro con = | 19 | 11 | 8 | 0 | 0 | 0 | 0 | 0 |
| fili letti prima di cambiare il registro con = | 20 | 5 | 15 | 0 | 0 | 0 | 0 | 0 |
| letture e scritture nello stesso istante | 25 | 19 | 5 | 1 | 0 | 0 | 0 | 0 |
| valori all'inizio | 19 | 14 | 0 | 0 | 5 | 0 | 0 | 0 |
| blocchi quasi uguali | 17 | 17 | 0 | 0 | 0 | 0 | 0 | 0 |
| altre forme: ritardi, assert, bind, pattern, eventi | 52 | 40 | 0 | 0 | 8 | 4 | 0 | 0 |
| indici fuori dai limiti, liste di eventi incomplete | 37 | 37 | 0 | 0 | 0 | 0 | 0 | 0 |
| un vettore scritto a pezzi da più blocchi | 13 | 13 | 0 | 0 | 0 | 0 | 0 | 0 |
| **totale** | 1053 | 848 | 88 | 12 | 64 | 32 | 3 | 6 |

### Gli stessi circuiti dentro un altro modulo, con `-Os` (`results-wrapped-Os.tsv`)

Nell'ultima colonna ci sono anche i circuiti con una porta che non è un vettore semplice: non si possono chiudere in un altro modulo.

| argomento | provati | uguali | **diversi senza avviso** | due risposte, con avviso | fermati | rifiutati da Verilator | uguali solo in parte | prova non riuscita |
|---|---|---|---|---|---|---|---|---|
| segni e larghezze | 28 | 23 | 5 | 0 | 0 | 0 | 0 | 0 |
| assegnamenti parziali | 22 | 22 | 0 | 0 | 0 | 0 | 0 | 0 |
| struct e union | 11 | 8 | 0 | 0 | 2 | 1 | 0 | 0 |
| array a più dimensioni | 27 | 23 | 0 | 0 | 0 | 0 | 0 | 4 |
| funzioni e task | 23 | 18 | 0 | 0 | 3 | 0 | 2 | 0 |
| generate e parametri | 15 | 15 | 0 | 0 | 0 | 0 | 0 | 0 |
| case con ? e z | 18 | 17 | 0 | 0 | 0 | 1 | 0 | 0 |
| reset asincroni | 17 | 17 | 0 | 0 | 0 | 0 | 0 | 0 |
| più clock | 25 | 25 | 0 | 0 | 0 | 0 | 0 | 0 |
| latch | 18 | 16 | 0 | 0 | 2 | 0 | 0 | 0 |
| memorie | 19 | 19 | 0 | 0 | 0 | 0 | 0 | 0 |
| valori iniziali | 18 | 16 | 0 | 1 | 1 | 0 | 0 | 0 |
| interfacce e package | 14 | 14 | 0 | 0 | 0 | 0 | 0 | 0 |
| funzioni con effetti, ordine | 30 | 29 | 0 | 0 | 0 | 0 | 1 | 0 |
| forme rare (enum, primitive, porte) | 47 | 42 | 0 | 1 | 4 | 0 | 0 | 0 |
| riscritture tarde di Verilator | 54 | 46 | 0 | 2 | 5 | 0 | 0 | 1 |
| elementi di memoria: spostamenti e confronti | 107 | 77 | 26 | 4 | 0 | 0 | 0 | 0 |
| elementi di memoria in vettori larghi | 22 | 16 | 6 | 0 | 0 | 0 | 0 | 0 |
| elementi di memoria: prodotti e somme | 18 | 13 | 5 | 0 | 0 | 0 | 0 | 0 |
| cicli di più di 64 giri | 19 | 13 | 5 | 1 | 0 | 0 | 0 | 0 |
| liste di sensibilità e blocchi combinatori | 39 | 24 | 12 | 0 | 2 | 1 | 0 | 0 |
| costanti che si scoprono tardi | 58 | 37 | 2 | 0 | 0 | 19 | 0 | 0 |
| vettori che dipendono da se stessi | 32 | 21 | 0 | 0 | 11 | 0 | 0 | 0 |
| tabelle, case e ordine delle scritture | 33 | 32 | 0 | 1 | 0 | 0 | 0 | 0 |
| valori estremi: divisioni, conteggi, spostamenti enormi | 40 | 27 | 2 | 1 | 6 | 4 | 0 | 0 |
| conti fra costanti in variabili locali | 25 | 25 | 0 | 0 | 0 | 0 | 0 | 0 |
| reti a più guide, istanze, nomi | 28 | 22 | 0 | 0 | 4 | 2 | 0 | 0 |
| ordine delle scritture con <= | 26 | 25 | 0 | 0 | 0 | 0 | 0 | 1 |
| latch e blocchi che si leggono a vicenda | 18 | 7 | 0 | 0 | 11 | 0 | 0 | 0 |
| fili letti dopo aver cambiato il registro con = | 19 | 11 | 8 | 0 | 0 | 0 | 0 | 0 |
| fili letti prima di cambiare il registro con = | 20 | 5 | 15 | 0 | 0 | 0 | 0 | 0 |
| letture e scritture nello stesso istante | 25 | 19 | 5 | 1 | 0 | 0 | 0 | 0 |
| valori all'inizio | 19 | 14 | 0 | 0 | 5 | 0 | 0 | 0 |
| blocchi quasi uguali | 17 | 17 | 0 | 0 | 0 | 0 | 0 | 0 |
| altre forme: ritardi, assert, bind, pattern, eventi | 52 | 40 | 0 | 0 | 8 | 4 | 0 | 0 |
| indici fuori dai limiti, liste di eventi incomplete | 37 | 37 | 0 | 0 | 0 | 0 | 0 | 0 |
| un vettore scritto a pezzi da più blocchi | 13 | 13 | 0 | 0 | 0 | 0 | 0 | 0 |
| **totale** | 1053 | 845 | 91 | 12 | 64 | 32 | 3 | 6 |

### Gli stessi circuiti dentro un altro modulo che tiene le uscite in registri (`results-wrapped-reg.tsv`)

Nell'ultima colonna ci sono anche i circuiti con una porta che non è un vettore semplice: non si possono chiudere in un altro modulo.

| argomento | provati | uguali | **diversi senza avviso** | due risposte, con avviso | fermati | rifiutati da Verilator | uguali solo in parte | prova non riuscita |
|---|---|---|---|---|---|---|---|---|
| segni e larghezze | 28 | 23 | 5 | 0 | 0 | 0 | 0 | 0 |
| assegnamenti parziali | 22 | 20 | 0 | 2 | 0 | 0 | 0 | 0 |
| struct e union | 11 | 8 | 0 | 0 | 2 | 1 | 0 | 0 |
| array a più dimensioni | 27 | 23 | 0 | 0 | 0 | 0 | 0 | 4 |
| funzioni e task | 23 | 14 | 0 | 5 | 3 | 0 | 1 | 0 |
| generate e parametri | 15 | 15 | 0 | 0 | 0 | 0 | 0 | 0 |
| case con ? e z | 18 | 17 | 0 | 0 | 0 | 1 | 0 | 0 |
| reset asincroni | 17 | 16 | 0 | 1 | 0 | 0 | 0 | 0 |
| più clock | 25 | 25 | 0 | 0 | 0 | 0 | 0 | 0 |
| latch | 18 | 16 | 0 | 0 | 2 | 0 | 0 | 0 |
| memorie | 19 | 18 | 0 | 1 | 0 | 0 | 0 | 0 |
| valori iniziali | 18 | 16 | 0 | 1 | 1 | 0 | 0 | 0 |
| interfacce e package | 14 | 14 | 0 | 0 | 0 | 0 | 0 | 0 |
| funzioni con effetti, ordine | 30 | 21 | 0 | 8 | 0 | 0 | 1 | 0 |
| forme rare (enum, primitive, porte) | 47 | 40 | 0 | 3 | 4 | 0 | 0 | 0 |
| riscritture tarde di Verilator | 54 | 45 | 0 | 3 | 5 | 0 | 0 | 1 |
| elementi di memoria: spostamenti e confronti | 107 | 77 | 26 | 4 | 0 | 0 | 0 | 0 |
| elementi di memoria in vettori larghi | 22 | 16 | 6 | 0 | 0 | 0 | 0 | 0 |
| elementi di memoria: prodotti e somme | 18 | 16 | 2 | 0 | 0 | 0 | 0 | 0 |
| cicli di più di 64 giri | 19 | 18 | 1 | 0 | 0 | 0 | 0 | 0 |
| liste di sensibilità e blocchi combinatori | 39 | 27 | 9 | 0 | 2 | 1 | 0 | 0 |
| costanti che si scoprono tardi | 58 | 37 | 2 | 0 | 0 | 19 | 0 | 0 |
| vettori che dipendono da se stessi | 32 | 21 | 0 | 0 | 11 | 0 | 0 | 0 |
| tabelle, case e ordine delle scritture | 33 | 33 | 0 | 0 | 0 | 0 | 0 | 0 |
| valori estremi: divisioni, conteggi, spostamenti enormi | 40 | 27 | 2 | 1 | 6 | 4 | 0 | 0 |
| conti fra costanti in variabili locali | 25 | 25 | 0 | 0 | 0 | 0 | 0 | 0 |
| reti a più guide, istanze, nomi | 28 | 22 | 0 | 0 | 4 | 2 | 0 | 0 |
| ordine delle scritture con <= | 26 | 25 | 0 | 0 | 0 | 0 | 0 | 1 |
| latch e blocchi che si leggono a vicenda | 18 | 7 | 0 | 0 | 11 | 0 | 0 | 0 |
| fili letti dopo aver cambiato il registro con = | 19 | 11 | 8 | 0 | 0 | 0 | 0 | 0 |
| fili letti prima di cambiare il registro con = | 20 | 5 | 14 | 1 | 0 | 0 | 0 | 0 |
| letture e scritture nello stesso istante | 25 | 18 | 5 | 2 | 0 | 0 | 0 | 0 |
| valori all'inizio | 19 | 14 | 0 | 0 | 5 | 0 | 0 | 0 |
| blocchi quasi uguali | 17 | 16 | 0 | 1 | 0 | 0 | 0 | 0 |
| altre forme: ritardi, assert, bind, pattern, eventi | 52 | 39 | 0 | 1 | 8 | 4 | 0 | 0 |
| indici fuori dai limiti, liste di eventi incomplete | 37 | 36 | 0 | 1 | 0 | 0 | 0 | 0 |
| un vettore scritto a pezzi da più blocchi | 13 | 13 | 0 | 0 | 0 | 0 | 0 | 0 |
| **totale** | 1053 | 834 | 80 | 35 | 64 | 32 | 2 | 6 |

### Prova sistematica, coppie "come si fa un valore, come si usa" (`sweep.tsv`)

| larghezza | provati | uguali | **diversi senza avviso** | due risposte, con avviso | fermati | rifiutati da Verilator | uguali solo in parte | prova non riuscita |
|---|---|---|---|---|---|---|---|---|
| 5 bit | 15840 | 15840 | 0 | 0 | 0 | 0 | 0 | 0 |
| 16 bit | 15840 | 15840 | 0 | 0 | 0 | 0 | 0 | 0 |
| 32 bit | 15840 | 15756 | 84 | 0 | 0 | 0 | 0 | 0 |
| 33 bit | 15840 | 15840 | 0 | 0 | 0 | 0 | 0 | 0 |
| 64 bit | 15840 | 15840 | 0 | 0 | 0 | 0 | 0 | 0 |
| 70 bit | 15840 | 15840 | 0 | 0 | 0 | 0 | 0 | 0 |
| **totale** | 95040 | 94956 | 84 | 0 | 0 | 0 | 0 | 0 |

Non provate: larghezze 2, 8, 13, 31, 48, 63, 65, 96, 100.

### Prova sistematica, costanti che arrivano da un campo, una porta o un vettore (`sweep-constants.tsv`)

| larghezza | provati | uguali | **diversi senza avviso** | due risposte, con avviso | fermati | rifiutati da Verilator | uguali solo in parte | prova non riuscita |
|---|---|---|---|---|---|---|---|---|
| 32 bit | 4080 | 4080 | 0 | 0 | 0 | 0 | 0 | 0 |
| 33 bit | 4080 | 3900 | 0 | 0 | 0 | 180 | 0 | 0 |
| 40 bit | 4080 | 3900 | 0 | 0 | 0 | 180 | 0 | 0 |
| 64 bit | 4080 | 3820 | 8 | 0 | 0 | 252 | 0 | 0 |
| 70 bit | 4080 | 3864 | 0 | 0 | 0 | 216 | 0 | 0 |
| **totale** | 20400 | 19564 | 8 | 0 | 0 | 828 | 0 | 0 |

Non provate: larghezze 2, 5, 8, 13, 16, 31, 48, 63, 65, 96, 100. Strade non provate: `edge_local`, `edge_module`, `function`, `function_edge`, `register`, `wire`.

### Prova sistematica, coppie di processi che si leggono a vicenda (`orders.py`) (`orders.tsv`)

Sono escluse apposta le coppie con la forma degli errori 1 e 4, quando il filo è letto direttamente e non attraverso un altro blocco.

| gruppo | provati | uguali | **diversi senza avviso** | due risposte, con avviso | fermati | rifiutati da Verilator | uguali solo in parte | prova non riuscita |
|---|---|---|---|---|---|---|---|---|
| comb, giudice normale | 1704 | 1704 | 0 | 0 | 0 | 0 | 0 | 0 |
| latch, giudice normale | 1704 | 1704 | 0 | 0 | 0 | 0 | 0 | 0 |
| other_edge, giudice normale | 1704 | 1704 | 0 | 0 | 0 | 0 | 0 | 0 |
| derived, giudice normale | 1704 | 1560 | 0 | 0 | 144 | 0 | 0 | 0 |
| same_edge, giudice normale | 1704 | 1450 | 0 | 134 | 120 | 0 | 0 | 0 |
| gated, giudice normale | 1704 | 1556 | 0 | 0 | 148 | 0 | 0 | 0 |
| any_change, giudice normale, solo in parte | 568 | 520 | 0 | 0 | 48 | 0 | 0 | 0 |
| clock2, giudice normale, solo in parte | 568 | 530 | 0 | 0 | 38 | 0 | 0 | 0 |
| clock2_together, giudice normale, solo in parte | 568 | 526 | 0 | 4 | 38 | 0 | 0 | 0 |
| edges, giudice normale, solo in parte | 568 | 568 | 0 | 0 | 0 | 0 | 0 | 0 |
| one_process, giudice normale, solo in parte | 1030 | 1030 | 0 | 0 | 0 | 0 | 0 | 0 |
| same_edge, giudice `-wrap`, solo in parte | 432 | 384 | 0 | 26 | 22 | 0 | 0 | 0 |
| comb, giudice `-wrap`, solo in parte | 432 | 431 | 1 | 0 | 0 | 0 | 0 | 0 |
| gated, giudice `-wrap`, solo in parte | 432 | 392 | 0 | 0 | 40 | 0 | 0 | 0 |
| derived, giudice `-wrap`, solo in parte | 432 | 400 | 0 | 0 | 32 | 0 | 0 | 0 |
| **totale** | 15254 | 14459 | 1 | 164 | 630 | 0 | 0 | 0 |

### Prova sistematica, due processi con clock che scrivono parti diverse di una variabile (`two_writers.py`) (`two_writers.tsv`)

| gruppo | provati | uguali | **diversi senza avviso** | due risposte, con avviso | fermati | rifiutati da Verilator | uguali solo in parte | prova non riuscita |
|---|---|---|---|---|---|---|---|---|
| other_edge, giudice normale, solo in parte | 455 | 455 | 0 | 0 | 0 | 0 | 0 | 0 |
| clock2, giudice normale, solo in parte | 455 | 455 | 0 | 0 | 0 | 0 | 0 | 0 |
| same_edge, giudice normale, solo in parte | 455 | 440 | 0 | 15 | 0 | 0 | 0 | 0 |
| clock2_together, giudice normale, solo in parte | 455 | 440 | 0 | 15 | 0 | 0 | 0 | 0 |
| reset_too, giudice normale, solo in parte | 455 | 440 | 0 | 15 | 0 | 0 | 0 | 0 |
| same_edge, giudice `-hold`, solo in parte | 184 | 178 | 0 | 6 | 0 | 0 | 0 | 0 |
| other_edge, giudice `-hold`, solo in parte | 184 | 184 | 0 | 0 | 0 | 0 | 0 | 0 |
| clock2, giudice `-hold`, solo in parte | 184 | 184 | 0 | 0 | 0 | 0 | 0 | 0 |
| clock2_together, giudice `-hold`, solo in parte | 184 | 178 | 0 | 6 | 0 | 0 | 0 | 0 |
| reset_too, giudice `-hold`, solo in parte | 184 | 178 | 0 | 6 | 0 | 0 | 0 | 0 |
| same_edge, giudice `-wrap`, solo in parte | 231 | 231 | 0 | 0 | 0 | 0 | 0 | 0 |
| clock2_together, giudice `-wrap`, solo in parte | 231 | 231 | 0 | 0 | 0 | 0 | 0 | 0 |
| **totale** | 3657 | 3594 | 0 | 63 | 0 | 0 | 0 | 0 |

### Prova sistematica, un vettore scritto a pezzi da tre processi (`drivers.py`) (`drivers.tsv`)

Sono esclusi apposta i modi con la forma dell'errore 3: restano 640 terne su 1.000.

| gruppo | provati | uguali | **diversi senza avviso** | due risposte, con avviso | fermati | rifiutati da Verilator | uguali solo in parte | prova non riuscita |
|---|---|---|---|---|---|---|---|---|
| 012, giudice normale, solo in parte | 320 | 152 | 0 | 0 | 145 | 23 | 0 | 0 |
| 021, giudice normale, solo in parte | 110 | 52 | 0 | 0 | 44 | 14 | 0 | 0 |
| 102, giudice normale, solo in parte | 110 | 52 | 0 | 0 | 44 | 14 | 0 | 0 |
| 120, giudice normale, solo in parte | 110 | 52 | 0 | 0 | 44 | 14 | 0 | 0 |
| 201, giudice normale, solo in parte | 110 | 52 | 0 | 0 | 44 | 14 | 0 | 0 |
| 210, giudice normale, solo in parte | 110 | 52 | 0 | 0 | 44 | 14 | 0 | 0 |
| 012, giudice `-wrap`, solo in parte | 70 | 32 | 0 | 0 | 27 | 11 | 0 | 0 |
| 021, giudice `-wrap`, solo in parte | 70 | 32 | 0 | 0 | 27 | 11 | 0 | 0 |
| 102, giudice `-wrap`, solo in parte | 70 | 32 | 0 | 0 | 27 | 11 | 0 | 0 |
| 120, giudice `-wrap`, solo in parte | 70 | 32 | 0 | 0 | 27 | 11 | 0 | 0 |
| 201, giudice `-wrap`, solo in parte | 70 | 32 | 0 | 0 | 27 | 11 | 0 | 0 |
| 210, giudice `-wrap`, solo in parte | 70 | 32 | 0 | 0 | 27 | 11 | 0 | 0 |
| **totale** | 1290 | 604 | 0 | 0 | 527 | 159 | 0 | 0 |

### Prova sistematica, tutte le forme piccole di if e salti (`shapes.py`) (`shapes.tsv`)

| gruppo | provati | uguali | **diversi senza avviso** | due risposte, con avviso | fermati | rifiutati da Verilator | uguali solo in parte | prova non riuscita |
|---|---|---|---|---|---|---|---|---|
| comb, giudice normale | 105 | 105 | 0 | 0 | 0 | 0 | 0 | 0 |
| comb_two, giudice normale | 105 | 105 | 0 | 0 | 0 | 0 | 0 | 0 |
| latch, giudice normale | 105 | 105 | 0 | 0 | 0 | 0 | 0 | 0 |
| edge, giudice normale | 105 | 105 | 0 | 0 | 0 | 0 | 0 | 0 |
| edge_blocking, giudice normale | 105 | 105 | 0 | 0 | 0 | 0 | 0 | 0 |
| reset, giudice normale | 105 | 105 | 0 | 0 | 0 | 0 | 0 | 0 |
| return, giudice normale | 294 | 241 | 0 | 53 | 0 | 0 | 0 | 0 |
| return_edge, giudice normale | 294 | 294 | 0 | 0 | 0 | 0 | 0 | 0 |
| disable, giudice normale | 294 | 241 | 0 | 53 | 0 | 0 | 0 | 0 |
| disable_edge, giudice normale | 294 | 294 | 0 | 0 | 0 | 0 | 0 | 0 |
| break, giudice normale | 294 | 293 | 0 | 1 | 0 | 0 | 0 | 0 |
| continue, giudice normale | 294 | 241 | 0 | 53 | 0 | 0 | 0 | 0 |
| break_long, giudice normale | 294 | 293 | 0 | 1 | 0 | 0 | 0 | 0 |
| break_edge, giudice normale | 294 | 294 | 0 | 0 | 0 | 0 | 0 | 0 |
| comb_own, giudice normale | 105 | 105 | 0 | 0 | 0 | 0 | 0 | 0 |
| two_own, giudice normale | 105 | 105 | 0 | 0 | 0 | 0 | 0 | 0 |
| edge_own, giudice normale | 105 | 105 | 0 | 0 | 0 | 0 | 0 | 0 |
| memory_own, giudice normale | 105 | 105 | 0 | 0 | 0 | 0 | 0 | 0 |
| comb, giudice `-hold` | 105 | 105 | 0 | 0 | 0 | 0 | 0 | 0 |
| comb_two, giudice `-hold` | 105 | 105 | 0 | 0 | 0 | 0 | 0 | 0 |
| latch, giudice `-hold` | 105 | 105 | 0 | 0 | 0 | 0 | 0 | 0 |
| edge, giudice `-hold` | 105 | 105 | 0 | 0 | 0 | 0 | 0 | 0 |
| edge_blocking, giudice `-hold` | 105 | 105 | 0 | 0 | 0 | 0 | 0 | 0 |
| reset, giudice `-hold` | 105 | 105 | 0 | 0 | 0 | 0 | 0 | 0 |
| return, giudice `-hold` | 294 | 241 | 0 | 53 | 0 | 0 | 0 | 0 |
| return_edge, giudice `-hold` | 294 | 294 | 0 | 0 | 0 | 0 | 0 | 0 |
| disable, giudice `-hold` | 294 | 241 | 0 | 53 | 0 | 0 | 0 | 0 |
| disable_edge, giudice `-hold` | 294 | 294 | 0 | 0 | 0 | 0 | 0 | 0 |
| break, giudice `-hold` | 294 | 293 | 0 | 1 | 0 | 0 | 0 | 0 |
| continue, giudice `-hold` | 294 | 241 | 0 | 53 | 0 | 0 | 0 | 0 |
| edge, giudice `-wrap` | 105 | 105 | 0 | 0 | 0 | 0 | 0 | 0 |
| edge_blocking, giudice `-wrap` | 105 | 105 | 0 | 0 | 0 | 0 | 0 | 0 |
| return_edge, giudice `-wrap` | 294 | 294 | 0 | 0 | 0 | 0 | 0 | 0 |
| edge_own, giudice `-wrap` | 105 | 105 | 0 | 0 | 0 | 0 | 0 | 0 |
| memory_own, giudice `-wrap` | 105 | 105 | 0 | 0 | 0 | 0 | 0 | 0 |
| comb, giudice `-wrap` | 105 | 105 | 0 | 0 | 0 | 0 | 0 | 0 |
| latch, giudice `-wrap` | 105 | 105 | 0 | 0 | 0 | 0 | 0 | 0 |
| **totale** | 6720 | 6399 | 0 | 321 | 0 | 0 | 0 | 0 |

Gruppi non provati: `comb_6`, `comb_two_6`, `latch_6`, `edge_6`, `edge_blocking_6`, `reset_6`, `comb_own_6`, `two_own_6`, `edge_own_6`, `memory_own_6`, `return_6`, `return_edge_6`, `disable_6`, `disable_edge_6`, `break_6`, `continue_6`, `break_long_6`, `break_edge_6`.

### Prova sistematica, espressioni con tre bit singoli, il gruppo è la larghezza (`bit_trees.py`) (`bit_trees.tsv`)

| gruppo | provati | uguali | **diversi senza avviso** | due risposte, con avviso | fermati | rifiutati da Verilator | uguali solo in parte | prova non riuscita |
|---|---|---|---|---|---|---|---|---|
| 32, giudice normale | 31200 | 31200 | 0 | 0 | 0 | 0 | 0 | 0 |
| 8, giudice normale | 31200 | 31200 | 0 | 0 | 0 | 0 | 0 | 0 |
| 64, giudice normale | 31200 | 31200 | 0 | 0 | 0 | 0 | 0 | 0 |
| **totale** | 93600 | 93600 | 0 | 0 | 0 | 0 | 0 | 0 |

Gruppi non provati: `7`, `16`, `29`, `33`, `40`, `70`, `96`.

### Prova sistematica, insiemi di voci di case (`case_sets.py`) (`case_sets.tsv`)

Nei gruppi con tre voci c'è un terzo delle terne.

| gruppo | provati | uguali | **diversi senza avviso** | due risposte, con avviso | fermati | rifiutati da Verilator | uguali solo in parte | prova non riuscita |
|---|---|---|---|---|---|---|---|---|
| casez, giudice normale | 729 | 729 | 0 | 0 | 0 | 0 | 0 | 0 |
| casez_before, giudice normale | 729 | 729 | 0 | 0 | 0 | 0 | 0 | 0 |
| casez_three, giudice normale | 6561 | 6561 | 0 | 0 | 0 | 0 | 0 | 0 |
| casez_latch, giudice normale | 729 | 729 | 0 | 0 | 0 | 0 | 0 | 0 |
| casez_hold, giudice normale | 729 | 729 | 0 | 0 | 0 | 0 | 0 | 0 |
| casez_hold_three, giudice normale | 6561 | 6561 | 0 | 0 | 0 | 0 | 0 | 0 |
| inside, giudice normale | 729 | 729 | 0 | 0 | 0 | 0 | 0 | 0 |
| case, giudice normale | 64 | 64 | 0 | 0 | 0 | 0 | 0 | 0 |
| case_x, giudice normale | 729 | 729 | 0 | 0 | 0 | 0 | 0 | 0 |
| one_hot, giudice normale | 729 | 729 | 0 | 0 | 0 | 0 | 0 | 0 |
| wide, giudice normale | 729 | 729 | 0 | 0 | 0 | 0 | 0 | 0 |
| list, giudice normale | 6561 | 6561 | 0 | 0 | 0 | 0 | 0 | 0 |
| piece, giudice normale | 729 | 729 | 0 | 0 | 0 | 0 | 0 | 0 |
| **totale** | 26308 | 26308 | 0 | 0 | 0 | 0 | 0 | 0 |
<!-- end -->
