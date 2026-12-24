# G3: risultati (24/12/2026)

Piano: `PIANO-g3.md` (versione 2). Codice: `lab/rtl-fpga/g1-g2/cone.py` e `genera.py`.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato (MISURATO):** vedi la tabella delle prove; ogni riga ha il comando per rifarla.
- **NON verificato:** simulatori diversi da Verilator 5.054 (serve P2/P3); chip con più clock o reset asincrono (il convertitore o `genera.py` si fermano, N5); divisioni nel chip (il compilatore del motore si ferma; l'espressione è provata da sola).
- **Da rileggere:** i giri di revisione, in fondo.

## Che cosa fa
Un'uscita che non è un registro né una costante (per esempio `ready = !full || out_ready`) prima fermava `genera.py`. Ora il guscio la calcola da solo, in SystemVerilog, con la logica presa dal FNX-IR del chip; i registri che servono arrivano dal motore dopo ogni fronte. Il motore resta il padrone di tutto lo stato, non torna mai indietro e non fa cicli in più.

`--senza USCITA` la lascia ancora a X. Con il solo `--fnx` ci si ferma: senza sorgente non si vede un reset asincrono.

## Limiti (con la prova)
1. **Due processi del banco svegliati nello stesso istante** da un ingresso cambiato con `=` proprio al fronte possono stampare in un altro ordine rispetto al chip. L'ordine lo sceglie Verilator: il chip da solo dà le righe del guscio con `--public-flat-rw` (prova a caso, casi `unstable`).
2. **Al tempo 0, prima che la logica si assesti**, un banco che legge una di queste uscite in un `initial`, o ne conta i cambi, può vedere una cosa diversa se nel banco c'è un solo altro lettore. Verilator unisce la logica al lettore quando è uno solo (`V3Gate.cpp`, `shouldInline`); il controllo del guscio sul `force` è un lettore in più. Il chip da solo cambia allo stesso modo se al banco si aggiungono due lettori che non fanno niente (MISURATO: da `start 3 f a` a `start 3 0 a`). Togliere il controllo toglierebbe la differenza, ma un `force` darebbe valori sbagliati in silenzio.
3. **`force` su una di queste uscite:** il guscio si ferma con il suo messaggio, perché il chip può leggere quel valore dentro e il motore no.
4. **`genera.py` ci mette di più** su questi chip: prova il guscio e il chip al tempo 0 con tre costruzioni di Verilator ciascuno.

## Un difetto di G1-G2 trovato qui
`fuzz_env.py`, seme 13641 (1 chip inventato su 500, corsa di GitHub Actions 51668821484): un'uscita costante data da un `always_comb` dietro un `assign`, con `--no-timing`. Il banco vedeva il cambio al tempo 0 con il chip e non con il guscio. Il valore era giusto. Corretto in `time_zero` (forma `comb behind`), caso fisso `g3_constant_behind*`; lo stesso seme ora passa su Actions.
