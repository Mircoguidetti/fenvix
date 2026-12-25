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
| Chip scritti apposta | `prova_casi.sh CARTELLA '^g3_'` | vedi "Revisioni" |
| Chip e banchi a caso | `fuzz_comb.py --genera genera.py --work CARTELLA --seeds A:B` | vedi "Revisioni" |
| PicoRV32, 621.533 cicli, le 5 uscite `mem_la_*` lette prima del fronte, 2 unità dopo e a metà ciclo, e i loro cambi contati | `prova_pico.sh CARTELLA` | impronte uguali al chip con 1 e con 2 FPGA (`logic f2789e4b7088e326`, 375.686 cambi); passa anche il banco UVM |

Su PicoRV32 la parte calcolata nel guscio è 56 operazioni su 1.870 (3%) e 12 registri su 142.

## Limiti (con la prova)
1. **Il banco cambia un ingresso con `=` proprio al fronte** (invece che con `<=` o in un altro momento): è una corsa (IEEE 1800-2017 §4.7). Il chip da solo dà righe diverse con `--public-flat-rw` o `-fno-gate`, e anche fra due righe dello stesso fronte può leggere un ingresso nuovo e uno vecchio. Il guscio legge tutti gli ingressi nuovi, quindi può dare altri **valori**, non solo un altro ordine. C'era già in G1-G2, con le sole uscite a registro. Un banco che usa `<=`, un clocking block o cambia gli ingressi lontano dal fronte non lo vede.
2. **Due processi del banco svegliati nello stesso istante** possono stampare in un altro ordine: l'ordine lo sceglie Verilator (casi `unstable` della prova a caso: il chip da solo dà le righe del guscio con un'altra opzione).
3. **Al tempo 0, prima che la logica si assesti**, un banco che legge una di queste uscite in un `initial`, o ne conta i cambi, può vedere una cosa diversa se nel banco c'è un solo altro lettore. Verilator unisce la logica al lettore quando è uno solo (`V3Gate.cpp`, `shouldInline`); il controllo del guscio sul `force` è un lettore in più. Il chip da solo cambia allo stesso modo se al banco si aggiungono due lettori che non fanno niente (da `start 3 f a` a `start 3 0 a`). Togliere il controllo toglierebbe la differenza, ma un `force` darebbe valori sbagliati in silenzio.
4. **`force` su una di queste uscite**, o su un'uscita a registro da cui dipendono: il guscio si ferma con il suo messaggio, perché il chip può leggere quel valore dentro e il motore no.
5. **Uscite a tre stati** (`z`, `bufif`): `genera.py` si ferma. Il motore non ha la `z`: con una resistenza verso l'alto nel banco il chip dà 1 e il guscio darebbe 0.
6. **Valori X:** la parte calcolata nel guscio li porta, il motore no; Verilator ha 2 stati e non li mostra.
7. **`genera.py` ci mette di più** su questi chip: prova il guscio e il chip al tempo 0 con almeno tre costruzioni di Verilator ciascuno.

## Difetti di G1-G2 trovati qui, dopo la chiusura
- **Riga mancante al tempo 0** (`fuzz_env.py`, seme 13641, 1 chip inventato su 500): una costante data da un `always_comb` dietro un `assign`, con `--no-timing`. Il valore era giusto, mancava il cambio. Corretto in `time_zero`; casi `g3_constant_behind*`.
- **Uscita open drain** (`assign scl = low ? 1'b0 : 1'bz` con una resistenza nel banco): il guscio dava 0 al posto di 1 senza messaggio (ALTO, revisore esterno). Ora `genera.py` si ferma; casi `g3_tri_state*`.

## Revisioni
| Giro | gstack (`plan-eng-review` + `review` con tutti gli specialisti) | Revisore esterno | Correzioni |
|---|---|---|---|
| 1 | PULITO: 0 CRITICO, 0 ALTO, 2 MEDIO, 5 BASSO (`gstack/03`) | NON PULITO: 0 CRITICO, 1 ALTO, 2 MEDIO, 2 BASSO (`gstack/04`) | ALTO: tre stati, ora ci si ferma. MEDI: due fermate inutili su chip normali (la prova al tempo 0 ora sceglie la forma del primo valore registro per registro e tiene come fili le uscite che servono); `force` e `release` nello stesso ciclo su un'uscita dietro un `assign`, ora il guscio si ferma; corsa al fronte, limite 1 riscritto. BASSI: tutti corretti |
