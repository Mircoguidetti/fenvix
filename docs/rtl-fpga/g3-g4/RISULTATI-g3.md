# G3: risultati (25/12/2026)

Piano: `PIANO-g3.md` (versione 2). Codice: `lab/rtl-fpga/g1-g2/cone.py` e `genera.py`.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato (MISURATO):** le prove della tabella qui sotto, tutte rifacibili con il comando scritto.
- **NON verificato:** simulatori diversi da Verilator 5.054 (serve P2/P3); chip con più clock o reset asincrono (il convertitore o `genera.py` si fermano, N5); divisioni nel chip (il compilatore del motore si ferma; l'espressione è provata da sola); quanto è grande questa parte in chip più grandi di PicoRV32.

## Che cosa fa
Un'uscita che non è un registro né una costante (per esempio `ready = !full || out_ready`) prima fermava `genera.py`. Ora il guscio la calcola da solo, in SystemVerilog, con la logica presa dal FNX-IR del chip; i registri che servono arrivano dal motore dopo ogni fronte. Il motore resta il padrone di tutto lo stato, non torna mai indietro e non fa cicli in più.

`--senza USCITA` la lascia ancora a X. Con il solo `--fnx` ci si ferma: senza sorgente non si vede un reset asincrono.

## Prove (da `lab/rtl-fpga/g1-g2`)
| Prova | Comando | Risultato |
|---|---|---|
| Ogni operazione contro `fase1/fnxir/ops.py` | `prova_cone.py`, poi `--seed 2 --graphs 200 --vectors 100` | 260 circuiti a caso, 32.000 confronti, 0 diversi |
| La stessa con un errore messo apposta | `prova_cone.py --broken` | trovati tutti e 5 i tipi di errore; nessun circuito giusto segnato come sbagliato |
| Guasti nel guscio (registro in ritardo, scrittura di memoria persa, somma sbagliata, ingresso letto solo al fronte) | `prova_comb_rotto.sh CARTELLA` | 4 su 4 trovati; il guscio giusto dà le 2.304 righe del chip |
| Chip scritti apposta | `prova_casi.sh CARTELLA '^g3_'` | 53 casi su 53 come previsto |
| Chip e banchi a caso | `fuzz_comb.py --genera genera.py --work CARTELLA --seeds A:B` | non ancora finita sul codice di adesso (GitHub Actions) |
| Le classi della prova a caso (`order`, `unstable`, `same`, `stop_run`, `genera_stop`) non nascondono un difetto | `prova_classi.py --work CARTELLA` | 815 corse con un difetto messo apposta, in 5 gusci: valori sbagliati di un filo, registri aggiornati con `=` al fronte, una fermata senza motivo, valori sbagliati prima di una fermata giusta, l'ultimo cambio di un istante scambiato (nelle righe stampate), la fermata giusta con un altro motivo o in ritardo (nel testo). In 106 il difetto cambia le righe, e tutte e 106 sono segnate `WRONG`. Più 10 messaggi di `genera.py`, tutti nella classe giusta |
| Uscite che possono essere `z`: `genera.py` deve fermarsi su ognuna che una resistenza del banco fa vedere | `fuzz_tristate.py --seeds 0:1999` e `6000:7999` | 2.384 uscite viste, 2.384 fermate, 0 sfuggite; con il codice prima della correzione ne sfuggivano 28 su 200 chip |
| La stessa su chip senza `z` | `fuzz_tristate.py --no-z --seeds 0:999` | 1.000 chip, 0 fermate inutili |
| PicoRV32, 621.533 cicli, le 5 uscite `mem_la_*` lette prima del fronte, 2 unità dopo e a metà ciclo, e i loro cambi contati | `prova_pico.sh CARTELLA` | impronte uguali al chip con 1 e con 2 FPGA (`logic f2789e4b7088e326`, 375.686 cambi); passa anche il banco UVM |

Su PicoRV32 la parte calcolata nel guscio è 56 operazioni su 1.870 (3%) e 12 registri su 142. Costo (5 corse alternate per versione, `tb_base.sv`, `lab/rtl-fpga/g4/risultati/velocita-pico.csv`): 53,3 µs per ciclo contro 50,5 con quelle 5 uscite a X (`--senza`), cioè il 5% in più in media e il 2% sulla corsa più veloce; le corse della stessa versione variano fino al 19%, quindi il numero è solo indicativo. Vale con il motore in C++, non su FPGA.

## Limiti (con la prova)
1. **Il banco cambia un ingresso con `=` proprio al fronte** (invece che con `<=` o in un altro momento): è una corsa (IEEE 1800-2017 §4.7). Il chip da solo dà righe diverse con `--public-flat-rw` o `-fno-gate`, e anche fra due righe dello stesso fronte può leggere un ingresso nuovo e uno vecchio. Il guscio legge tutti gli ingressi nuovi, quindi può dare altri **valori**, non solo un altro ordine. C'era già in G1-G2, con le sole uscite a registro. Un banco che usa `<=`, un clocking block o cambia gli ingressi lontano dal fronte non lo vede.
2. **Due processi del banco svegliati nello stesso istante** possono stampare in un altro ordine: l'ordine lo sceglie Verilator (casi `unstable` e `order` della prova a caso: di solito il chip da solo dà le righe del guscio con un'altra opzione; nel seme 9013, con gli ingressi cambiati con `=` proprio al fronte, no: stesse righe, ordine diverso).
3. **Al tempo 0, prima che la logica si assesti**, un banco che legge una di queste uscite in un `initial`, o ne conta i cambi, può vedere una cosa diversa se nel banco c'è un solo altro lettore. Verilator unisce la logica al lettore quando è uno solo (`V3Gate.cpp`, `shouldInline`); il controllo del guscio sul `force` è un lettore in più. Il chip da solo cambia allo stesso modo se al banco si aggiungono due lettori che non fanno niente (da `start 3 f a` a `start 3 0 a`). Togliere il controllo toglierebbe la differenza, ma un `force` darebbe valori sbagliati in silenzio.
   Vale anche per il numero di cambi al tempo 0 di un'uscita data da un `case`, da una catena di `if` o di `?:`: il chip da solo ne dà 0 o 1 secondo l'ottimizzazione di Verilator (`-fno-dfg`, `-fno-gate`, `--public-flat-rw`). `genera.py` cerca prima un guscio con lo stesso numero del chip; se non c'è, ne accetta uno con un numero che il chip dà con una di quelle opzioni (con gli ingressi legati a una costante, qualsiasi numero) e scrive nel resoconto quali uscite sono. Il numero è scelto uscita per uscita: l'insieme può non essere quello di nessuna costruzione del chip. Il **valore** deve essere sempre uguale, se no si ferma.
4. **`force` su una di queste uscite**, o su un'uscita a registro o costante da cui possono dipendere: il guscio si ferma con il suo messaggio, perché il chip può leggere quel valore dentro e il motore no. Resta senza messaggio una forma rara, che c'è anche senza uscite calcolate: due uscite a registro in catena (`assign q = r; assign q2 = q;`), `force` su `q` e `release` prima del fronte. Il chip cambia anche `q2`, il guscio no. Senza messaggio anche un `force` messo proprio al tempo 0 su una costante data da un `always_comb` dietro un `assign`, e tolto prima del primo fronte: al tempo 0 quella costante cambia anche da sola, e il guscio non distingue i due casi (revisore del giro 4, MEDIO; scritto e non corretto perché servono insieme un `force` a tempo 0, una costante di quella forma e un `release` prima del fronte). Se il `force` dura fino al fronte, il guscio si ferma.
   Se un'uscita ha già il suo valore prima degli `initial` ma al tempo 0 cambia lo stesso, `genera.py` si ferma e lo dice ("the wrapper cannot do both"; 1 chip a caso su 240, seme 241).
5. **Uscite a tre stati** (`z`, `bufif`, `pullup`): `genera.py` si ferma, anche su qualche uscita dove la `z` sta nel sorgente ma non arriva mai fuori. Il motore non ha la `z`: con una resistenza verso l'alto nel banco il chip dà 1 e il guscio darebbe 0.
6. **Valori X:** la parte calcolata nel guscio li porta, il motore no; Verilator ha 2 stati e non li mostra.
7. **La stessa logica scritta in due modi sullo stesso segnale** (`~|q` su un'uscita e `q == 0` su un'altra): vale il limite 3, cioè il guscio si fa con un numero di cambi al tempo 0 che il chip dà con un'altra ottimizzazione, oppure `genera.py` si ferma con "form not proven".
8. **`#0` nel banco:** se un ingresso cambia con `=` dopo un `#0`, Verilator 5.054 lascia la logica al valore vecchio fino all'evento dopo. Lo fa con il chip da solo, senza niente di nostro (`lab/rtl-fpga/g1-g2/prove/verilator_zero_delay.sv`: `y` diverso da `~a` un'unità dopo; con `--public-flat-rw` è giusto). Chip e guscio possono restare indietro in punti diversi, quindi dare **valori** diversi senza messaggio. È un difetto di Verilator, non si corregge nel guscio.
9. **`genera.py` ci mette di più** su questi chip: prova il guscio e il chip al tempo 0 con almeno tre costruzioni di Verilator ciascuno.

## Difetti di G1-G2 trovati qui, dopo la chiusura
- **Riga mancante al tempo 0** (`fuzz_env.py`, seme 13641, 1 chip inventato su 500): una costante data da un `always_comb` dietro un `assign`, con `--no-timing`. Il valore era giusto, mancava il cambio. Corretto in `time_zero`; casi `g3_constant_behind*`.
- **Uscita open drain** (`assign scl = low ? 1'b0 : 1'bz` con una resistenza nel banco): il guscio dava 0 al posto di 1 senza messaggio (ALTO, revisore esterno). Ora `genera.py` si ferma; casi `g3_tri_state*`.

## Revisioni
| Giro | gstack (`plan-eng-review` + `review` con tutti gli specialisti) | Revisore esterno | Correzioni |
|---|---|---|---|
| 1 | PULITO: 0 CRITICO, 0 ALTO, 2 MEDIO, 5 BASSO (`gstack/03`) | NON PULITO: 0 CRITICO, 1 ALTO, 2 MEDIO, 2 BASSO (`gstack/04`) | ALTO: tre stati, ora ci si ferma. MEDI: due fermate inutili su chip normali (la prova al tempo 0 ora sceglie la forma del primo valore registro per registro e tiene come fili le uscite che servono); `force` e `release` nello stesso ciclo su un'uscita dietro un `assign`, ora il guscio si ferma; corsa al fronte, limite 1 riscritto. BASSI: corretti |
| 2 | NON PULITO: 0 CRITICO, 1 ALTO, 2 MEDIO, 3 BASSO (`gstack/05`) | NON PULITO: 0 CRITICO, 1 ALTO, 2 MEDIO, 1 BASSO (`gstack/06`) | ALTO, lo stesso trovato da tutti e due: tre stati di 1 bit con due `?:` uno dentro l'altro. È il secondo giro sullo stesso punto, quindi metodo cambiato: `fuzz_tristate.py` prova tutta la famiglia. MEDI: `pullup` nel chip, ora ci si ferma; `idle = ~|req` non si ferma più; `force` breve su una costante, ora il guscio si ferma (la catena di due uscite è scritta nel limite 4). BASSI: corretti |
| 3 | PULITO: 0 CRITICO, 0 ALTO, 1 MEDIO (`gstack/07`) | PULITO: 0 CRITICO, 0 ALTO, 2 MEDIO (`gstack/08`) | MEDIO trovato da tutti e due: fermata inutile su macchine a stati, arbitri e codificatori a priorità (terza volta nello stesso punto, quindi metodo cambiato: vedi il limite 3; forme aggiunte a `fuzz_comb.py`). MEDIO: `force` al tempo 0 su una costante, ora il guscio si ferma. Correzioni rilette nel giro 4 |
| 4 | PULITO: 0 CRITICO, 0 ALTO, 1 MEDIO (`gstack/09`) | PULITO: 0 CRITICO, 0 ALTO, 0 MEDIO, 2 BASSO (`gstack/10`) | Nessuna modifica al codice. Il MEDIO è scritto nel limite 4 con il motivo, i BASSI nei limiti 3 e 7 |
