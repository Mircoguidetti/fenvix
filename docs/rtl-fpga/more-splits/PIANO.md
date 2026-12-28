# Piano: più divisioni di lr10 fra le 8 FPGA (26/12/2026)

**Cosa vendiamo e a chi** (`../PIANO-v4.md`): ore di simulazione RTL più veloci di Verilator, dentro la CI, a startup di chip. Qui non ci sono numeri di mercato. Spesa: 0 €.
Incarico: lavoro 3 di `../lavori-lanciabili/CONTROLLO-26-12.md` §1 e §7. Etichette: MISURATO, STIMATO. Le scelte sono "decise da Claude, da rivedere".

## Cosa ha verificato / cosa NON ha verificato
- **Verificato (dati già sul ramo, `lab/rtl-fpga/multi-fpga/github/results/run2-86c3a8fd2.txt`):** con la corsia il calcolo di ogni FPGA quasi non dipende dal seme (di solito ±1-2%), ma dipende dalla divisione. Fra le istruzioni **compilate** di una FPGA (`speed-ideas/results/*.rapporto.json`) e i suoi cicli di calcolo la correlazione è 0,94 su 32 FPGA (4 divisioni × 8).
- **NON verificato, lo dice la prova:** che una divisione più pari dia davvero un ciclo più corto.

## 1. L'idea
Il ciclo è lungo quanto la FPGA più lenta. Con `words-1` la media delle 8 è 1.987 cicli e la più lenta fa 2.066 (mediana dei 6 semi): fra le due c'è il 4%. Quindi non si provano semi a caso: **si fanno molte divisioni, che costano minuti, si stimano i cicli di ogni FPGA, e si compilano le sei con la FPGA più lenta più veloce.**
- `pool.py`: molti semi, tolleranze di KaHyPar più strette (oggi 3%) e pesi diversi.
- `choose.py`: la stima, controllata sulle 32 FPGA delle 4 divisioni già compilate.

**Che cosa dicono quelle 32 FPGA** (qui le istruzioni sono quelle **stimate** prima di compilare, da `costo.py`: solo quelle si possono contare in minuti; scritto prima di compilare una sola divisione nuova; cambia la stima del primo testo, che contava solo le istruzioni):
| Stima dei cicli di una FPGA | Errore | Errore su una divisione mai vista dalla stima |
| --- | --- | --- |
| dalle istruzioni compilate, che prima di compilare non si sanno | 43,2 | 44,7 |
| dalle istruzioni stimate | 63,7 | 72,9 |
| dalle istruzioni stimate **dentro** e **fuori** dai 96 processori di lr10 | 19,4 | 23,0 |

A parità di numero, un'istruzione stimata dei processori allunga il ciclo 1,6 volte una della rete del chip (3,06 contro 1,92 cicli ogni 1.000). Quindi una divisione pari nelle istruzioni non è pari nei cicli: la prima fatta così (`cost`, seme 6, 1%) ha istruzioni quasi uguali su tutte le FPGA ma una stima di 2.071 cicli, come `words-1` (2.058).
**Limiti della stima** (revisore esterno, `gstack/02`): sulle 4 divisioni la FPGA più lenta viene stimata da 8 a 18 cicli più veloce di com'è, quindi differenze così piccole fra due candidate non vogliono dire niente. E la media stimata è 1.995 per tutte: contro 2.066 il guadagno massimo è circa il 3,5%.
Per questo c'è un peso nuovo, `time`: 8 per le istruzioni dei processori, 5 per le altre. **È un numero di lr10**, preso da lr10: per un altro chip va rimisurato.

## 2. Le regole, scritte prima di compilare
1. **Le sei:** fra tutte quelle fatte, le sei con la FPGA più lenta più veloce secondo `choose.py` (istruzioni dentro e fuori dai processori). *Aggiunto alle 08:50 (UTC) del 26/12, prima di compilarne una:* le divisioni `time` si fermano ai semi 1-6, con tolleranza 1% e 0,5%. Con 0,5% la stima è 2.000-2.001 e con 1% è 2.009, quindi le sei saranno quasi certamente le `time` a 0,5%: le prime due partono subito, le altre quando ci sono. Se una delle due restasse fuori dalle sei si prova lo stesso, in più. L'elenco, con la stima, sta in `CANDIDATE.md` e si salva sul ramo prima di lanciare.
2. **Controllo:** `words-1` seme 3 con la corsia rifatta con il compilatore di oggi (è cambiato dopo quelle misure) deve ridare 2.064 e 2.234 cicli. Se no, i numeri vecchi non si possono confrontare e `words-1` si rifà.
3. **Scelta:** con la corsia, 306 core, scambio 1.919, semi 1, 2, 3. La migliore è quella con la mediana più bassa.
4. **Si cambia** se la migliore batte `words-1` di almeno il 2% sui semi 1, 2, 3, **e** di nuovo di almeno il 2% sui semi 4, 5, 6, mai visti per lei (`words-1`: 2.046 / 2.097 / 2.082, già misurati). Il guadagno è uno solo: la mediana dei tre rapporti seme per seme (cicli di `words-1` diviso cicli della nuova), come in `../multi-fpga/gstack/03`.
5. **Sotto il 2%** resta `words-1`, e il numero si scrive lo stesso.
6. **Senza corsia, dopo:** `words-1` e la migliore, 324 e 330 core; semi 1-3 per la migliore (di `words-1` ci sono già) e 4-6 per tutte e due. Non cambia la scelta: serve a sapere quanto pesa il seme.
7. Accanto, sempre, i cicli con lo scambio lento (2.700).

## 3. Come gira
Macchine gratuite di GitHub, al massimo 9 insieme (3 al lavoro 2, 12 in due). Ogni lavoro è `lab/rtl-fpga/more-splits/lr10.sh`: stessi passi e stesse opzioni di `multi-fpga/github/lr10.sh`, cambia solo chi fa la divisione. Scarica il chip, rifà la divisione, compila, confronta con il chip per 30 cicli. L'impronta della divisione rifatta deve essere quella fatta qui, se no il lavoro si ferma. Circa 70 minuti a lavoro: 19 lavori, poi 3, poi 9.

## 4. Che cosa può andare male
| Che cosa | Che cosa succede |
| --- | --- |
| KaHyPar dà un'altra divisione su un'altra macchina | impronta diversa, il lavoro si ferma |
| una divisione più pari taglia più parole e lo scambio torna a frenare | si vede nei cicli; accanto c'è il calcolo di ogni FPGA |
| la migliore vince per caso sui semi 1-3 | la conferma sui semi 4-6 |
| una divisione non entra nei registri o nei lotti | il lavoro è rosso, la divisione resta fuori e si scrive |

## 5. Aggiunta (26/12, 17:19 UTC): il seme migliore per ogni FPGA
**Perché:** la prova del §2 è chiusa e resta `words-1`. Ma nei dati si vede perché `time2-3-0.005` guadagna poco: le sue 8 FPGA sono pari, quindi ne basta una con un seme sfortunato per allungare il ciclo, e con un seme solo una sfortunata c'è quasi sempre. `compile_multi.py --seeds` con più semi tiene già, per ogni FPGA, il seme con il calcolo più corto. Con i semi 1-6 la FPGA più lenta sarebbe di **1.979 cicli con `time2-3-0.005` e di 2.042 con `words-1`** (STIMATO da `table.py`, senza i cicli che aggiunge lo scambio, finora 6-25 e 4-17): circa il 3% in meno. A `words-1` i semi in più servono poco, perché la sua FPGA lenta ha proprio più lavoro.
**Prova:** quattro programmi con la corsia, scambio 1.919 (e 2.700 accanto): `words-1` e `time2-3-0.005`, ognuno con i semi 1-6 e con i semi 7-12. I semi 7-12 non li ha visti nessuno.
**Regola, scritta prima:** si passa a `time2-3-0.005` con 6 semi per FPGA se batte `words-1` con gli stessi 6 semi di almeno il 2% **in tutte e due** le sestine. Se no resta `words-1` e ci si ferma. Vale solo con la corsia: senza, sui semi 1-3 `time2-3-0.005` è più lenta dell'1,8%.
**Costo:** 0 €, circa 4 ore a lavoro invece di 75 minuti. La compilazione di lr10 diventa più lunga, il ciclo no.
