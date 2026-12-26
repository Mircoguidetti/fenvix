# Piano: più divisioni di lr10 fra le 8 FPGA (26/12/2026)

**Cosa vendiamo e a chi** (`../PIANO-v4.md`): ore di simulazione RTL più veloci di Verilator, dentro la CI, a startup di chip. Qui non ci sono numeri di mercato. Spesa: 0 €.
Incarico: lavoro 3 di `../lavori-lanciabili/CONTROLLO-26-12.md` §1 e §7. Etichette: MISURATO, STIMATO. Le scelte sono "decise da Claude, da rivedere".

## Cosa ha verificato / cosa NON ha verificato
- **Verificato (dati già sul ramo, `lab/rtl-fpga/multi-fpga/github/results/run2-86c3a8fd2.txt`):** con la corsia il calcolo di ogni FPGA quasi non dipende dal seme (di solito ±1-2%), ma dipende dalla divisione. Fra le istruzioni di una FPGA (`speed-ideas/results/*.rapporto.json`) e i suoi cicli di calcolo la correlazione è 0,94 su 32 FPGA (4 divisioni × 8).
- **NON verificato, lo dice la prova:** che una divisione più pari dia davvero un ciclo più corto.

## 1. L'idea
Il ciclo è lungo quanto la FPGA più lenta. Con `words-1` la media delle 8 è 1.987 cicli e la più lenta fa 2.066 (mediana dei 6 semi): fra le due c'è il 4%. Quindi non si provano semi a caso: **si fanno molte divisioni, che costano minuti, si stima il lavoro di ogni FPGA, e si compilano le sei con la FPGA più piena più leggera.**
- `pool.py`: semi e pesi diversi, e una tolleranza di KaHyPar più stretta (oggi 3%).
- La stima: `pool.py` dà tre conti per ogni FPGA (operazioni, parole, istruzioni della legalizzazione). Si usa quello che sulle 32 FPGA già compilate segue meglio le istruzioni vere, e solo se mette `words-1` prima delle altre tre. Se nessuno ci riesce, si contano le istruzioni vere con il primo passo del compilatore (circa 7 minuti a divisione).

## 2. Le regole, scritte prima di compilare
1. **Le sei:** quelle con il massimo stimato più basso. L'elenco, con la stima, sta in `CANDIDATE.md` e si salva sul ramo prima di lanciare.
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
