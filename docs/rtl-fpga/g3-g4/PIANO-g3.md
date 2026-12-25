# G3: uscite che dipendono dagli ingressi dello stesso ciclo (piano, versione 2, 24/12/2026)

Piano generale: `docs/rtl-fpga/PIANO-v4.md`, fase 5, riga G3 (10-15 h STIMATE). Parte da G1-G2 chiuso (`docs/rtl-fpga/g1-g2/CONSEGNA-chiusura.md`).

## Cosa ha verificato / cosa NON ha verificato
- **Verificato (MISURATO):** su PicoRV32 le 5 uscite che non sono registri (`mem_la_*`) vengono da 56 operazioni su 1.987 e da 12 registri (138 bit su 1.070), e da 1 ingresso. Su `sfifo` (ZipCPU) le 2 uscite di questo tipo vengono da 4 operazioni, 2 registri e una memoria di 16 parole letta con un registro.
- **Verificato (dai due revisori della versione 1, con prove):** i difetti della strada con la fotografia, sotto.
- **NON verificato:** quanto è grande questa parte in chip più grandi (7 chip pubblici provati, il convertitore di oggi ne accetta 1). Simulatori diversi da Verilator: non si possono provare qui. Il resto è un progetto, i numeri si misurano alla fine.

## Problema
Oggi un'uscita del chip che non è un registro né una costante ferma `genera.py`. Queste uscite cambiano **fra** un fronte e l'altro, quando il banco cambia un ingresso, e il motore sa fare solo cicli interi. È la parte in cui si sbaglia in silenzio.

## Le due strade
**A. Fotografia (versione 1, quella scritta nel piano generale).** A ogni cambio di ingresso: rimetti lo stato del motore, fai un Vcycle, leggi le uscite. I revisori (`gstack/01`, `gstack/02`) hanno provato che la chiamata al C nasconde a Verilator la forma della logica: un'uscita che è un filo diretto di un ingresso arriva dopo, al tempo 0
c'è un fronte in più, e il motore può essere già avanti quando i registri del guscio non lo sono. Costa almeno un Vcycle in più per ciclo, e su FPGA non si può fare (ISA §2 punto 4).

**B. Logica nel guscio (scelta).** Il motore resta il padrone di tutto lo stato. Il guscio contiene, in SystemVerilog, solo la logica fra i registri e queste uscite, presa dal FNX-IR, e a ogni fronte riceve dal motore i registri che servono. Non si rimette mai lo stato.
- I tempi sono quelli del chip per costruzione: registri con `<=` al fronte, il resto `assign`.
- Nessun Vcycle in più. **Va anche su FPGA**, dove con A restava solo il piano B (uscite al fronte e test fermati): il prezzo è leggere qualche registro in più per ciclo.
- Prezzo: quella parte del chip la calcola il computer. Il resoconto scrive quanta è (operazioni e bit, su quelli del chip).
Scelta tecnica dentro il passo G3, **decisa da Claude, da rivedere**.

## Contratto
Lo stesso di G1: il banco stampa le stesse righe che con il chip, oppure il guscio non si costruisce o si ferma con il suo messaggio. **Eccezione da scrivere fra i limiti:** se il chip da solo, in Verilator, stampa righe diverse con e senza `-fno-dfg` (un'ottimizzazione), il riferimento non è definito e il guscio può dare le une o le altre.
Succede con `$monitor`, `$strobe` e con una lettura subito dopo una scrittura con `=` nello stesso processo (`gstack/01`, A2).

## Come si fa
1. **Parte da calcolare.** Da ogni uscita all'indietro nel FNX-IR fino a registri, ingressi e memorie.
2. **Registri.** Ognuno ha nel guscio una copia (`fnx_r_N`, con il valore iniziale del FNX-IR), scritta al fronte con `<=` dal valore che il motore dà dopo il Vcycle. Se il registro è già un'uscita si usa quella, così un `force` su di essa arriva dove arriva nel chip.
3. **Memorie lette da queste uscite.** Copia nel guscio, zero all'inizio come nel FNX-IR. Le scritture si leggono dal motore: al FNX-IR che va al compilatore si aggiungono uscite nascoste con abilitazione, indirizzo e dato di ogni `memw`. Il motore le dà con i valori di prima del fronte, che sono quelli usati al fronte. Il file del motore non cambia.
4. **Operazioni.** Ogni nodo è un filo con la sua larghezza e un'espressione. Un filo diretto da un ingresso è un `assign` diretto.
5. **`force` su una di queste uscite.** Il chip può leggere quel valore altrove. Un processo normale confronta la porta con il valore calcolato a ogni cambio dell'una o dell'altro, e ferma (non un'asserzione: `--no-assert` la toglie).
6. **Solo `--fnx`, senza sorgente:** ci si ferma. Il FNX-IR v0 non distingue un reset asincrono da un normale `mux`, e la fermata che lo vede sta nella lettura del sorgente (`gstack/01`, A1).
7. **Tempo 0.** Si misura come fa G1 (`time_zero`): il chip e il guscio, con un banco che conta i cambi di ogni uscita al tempo 0. Se non sono uguali, `genera.py` si ferma.

## Che cosa resta fuori
Più clock e reset asincrono (N5, U6). Valori X: la parte nel guscio li porterebbe, il motore no; limite scritto. Un'uscita che dipende dal clock come dato: il convertitore si ferma, si prova.

## Prove (ognuna prende anche una versione rotta apposta)
1. **Operazioni:** grafi a caso con tutte le operazioni del FNX-IR, larghe da 1 a 200 bit, guscio contro l'interprete della fase 1.
2. **Chip scritti apposta**, chip e guscio con lo stesso banco: ingresso cambiato fra due fronti, al fronte con `=` e con `<=`, più volte nello stesso istante; filo diretto; anello fra banco e chip (`ready` che dipende da `valid`); uscita solo dai registri; memoria letta con un indirizzo in ingresso, con due scritture nello stesso
   ciclo; uscita metà registro e metà logica; `enum`, `signed`, intervalli, 200 bit; due istanze; due gusci in fila; uscita usata come clock; tempo 0; `@(uscita)`; `force` su un'uscita e su un registro; `ar.fnx` da solo si ferma.
3. **Prova a caso** (`fuzz_comb.py`): chip e banchi a caso, un solo processo che stampa tutte le uscite a ogni cambio. I casi in cui il chip da solo cambia con `-fno-dfg` si contano a parte.
4. **PicoRV32** con le 5 `mem_la_*` lette a ogni mezzo ciclo, con i banchi di G0, anche su 2 FPGA.
5. **Versioni rotte:** un registro in ritardo di un ciclo, una scrittura di memoria persa, un'operazione sbagliata, un ingresso letto solo al fronte.
6. Tutte le prove di G1-G2 ripassano. Costo per ciclo misurato su PicoRV32 con e senza queste uscite.

## Piano B
La strada A, con le correzioni dei revisori, se la parte da calcolare è troppo grande per un chip vero. Poi quella del piano generale: uscite solo al fronte e fermata per i banchi che leggono prima.
