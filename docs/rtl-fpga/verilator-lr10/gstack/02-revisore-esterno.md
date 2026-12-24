**PULITO: 0 CRITICO, 0 ALTO, 3 MEDIO, 2 BASSO.**

# Revisore esterno del piano "Misurare Verilator su lr10" (24/12/2026)

Risposta breve: **sì, il metodo è onesto e in più punti va contro di noi**, che è giusto. Ci sono 3 punti da sistemare prima di scrivere il kit: la regola del tempo, quale numero vale per il 5,5×, e una frase sull'articolo che la fonte non conferma.

## Che cosa ho verificato
- **Articolo di Parendi (arXiv 2403.04714 v2):** 9,27 kHz con 28 thread sullo Xeon 6348, 6,27 kHz con 32 thread sull'EPYC 9554, Verilator 5.006 `-O3`, da 2 a 32 thread, nessuna parola su PGO. Tutto come nel piano. Letto con uno strumento che risponde a domande sul PDF, perché lo scarico diretto è bloccato qui (403).
- **Makefile e programma principale di Parendi** (commit 46cb8a7): opzioni, `numactl -C0-(N-1)`, `mt-mm_32.hex`.
- **Verilator 5.054, sorgente e guida:** con `numactl` la scelta automatica si spegne da sola (`verilated_threads.cpp`, "processor affinity already set"), quindi i due modi sono davvero diversi. Le 4 opzioni di Verilator di "guida" sono quelle della guida.
- **Asserzioni:** dalla 5.038 sono accese di serie, ma nel Verilog di lr10 non ci sono istruzioni `assert` (`grep -lE '^\s*(assert|\w+: *assert)' *.sv *.v | wc -l` → 0). Quindi "articolo" non è penalizzata.
- **Preparazione con 4 thread:** 519 s e 7.181 MB (`/tmp/v/t4/verilator.log`). Il ciclo 451.524 del piano è quello di `corsa-s8192.txt`, che contiene anche accessi e impronte.
- **Costi:** rifatti con i prezzi del piano, cambio 1,0855 e IVA 22%: tornano, al più un centesimo di differenza.
- **AWS:** c8a ha un core vero per vCPU, 64 vCPU e 128 GiB (pagina AWS di C8a).

## Che cosa NON ho verificato
- I prezzi nel listino AWS (sito bloccato qui, 403): ho controllato solo i conti.
- I core veri di c7i e c8i, e la quota del conto (non ho toccato AWS; che sia 64 lo dice `fase3a/PIANO-3a.md` r. 232).
- La velocità con più di 4 thread e la durata vera: le dice solo la corsa.
- Il kit: non esiste ancora.

## Rilievi

### 1. MEDIO. Se il tempo finisce, la regola salta proprio il passo che dà il numero
- **Dove:** §3, ultima riga: "il kit salta i passi che restano" e "il numero vale solo se il punto 4 è completo". Il punto 4 (le 5 corse nuove) è l'ultimo.
- **Prova:** se il tempo finisce durante il punto 3, il passo che resta è il 4. Si paga fino a 20,44 € e non c'è il numero. Il §7 lascia capire il contrario (saltano solo i profili).
- **Quanto margine c'è:** le corse sono 47 (16 + 12 + 12 + 5, più 2 per raccogliere i profili) da 451.524 cicli. A 5.000 cicli al secondo sono 71 minuti di sole corse, a 2.190 sono 162. Sotto 2.358 di media le sole corse passano le 2 ore e mezza della tabella, senza contare le compilazioni. Il piano non scrive da dove vengono le 2 ore e mezza.
- **Non ho provato** che le 5 ore non bastino: per questo è MEDIO e non ALTO.
- **Correzione:** tenere da parte il tempo delle 5 corse finali. Prima di ogni passo il kit controlla se ci sta; se no, salta al punto 4 con la migliore trovata fin lì. Scrivere il conto delle 2 ore e mezza.

### 2. MEDIO. Due regole diverse per il numero del 5,5×
- **Dove:** §3 punto 4 ("il numero è la loro mediana", delle 5 corse nuove; quelle che hanno fatto scegliere non contano) e punto 8 ("vale il più alto di tutti").
- **Prova, con i numeri:** "guida" vince la scelta con 10,4 kHz e nelle 5 corse nuove fa 10,0. Un'altra configurazione aveva fatto 10,2. Per il punto 4 il numero è 10,0 e il traguardo 55,0 kHz. Per il punto 8 può essere 10,2 (56,1 kHz) o 10,4 (57,2 kHz). Due persone oneste ottengono traguardi diversi.
- **Correzione:** punto 8: "vale il più alto fra la mediana delle 5 corse nuove e 9,27 kHz". Se si usano più macchine, vale la più alta di queste mediane.

### 3. MEDIO. "Lo stesso programma dell'articolo" non è confermato dall'articolo
- **Dove:** §1, riga "Programma", e "Si usa lo stesso perché è quello dell'articolo".
- **Prova:** l'articolo non dice quale programma gira sui chip Rocket. Alla domanda diretta, "mt-mm", "matrix" e "matmul" non compaiono nel testo, e i cicli simulati non sono scritti. Il programma è quello di serie del Makefile della demo pubblica (`workloads/medium/rocket/Makefile`, `BINARY_PATH`).
- **Perché conta:** il piano stesso dice che "il confronto vale solo a parità di programma", e poi usa i 9,27 kHz come minimo. Che il programma sia lo stesso non si sa. Il minimo resta prudente, perché può solo alzare il traguardo.
- **Correzione:** scrivere "il programma della demo pubblica degli autori; l'articolo non dice quale ha usato".

### 4. BASSO. "Guida" non segue la guida per il compilatore
- **Dove:** §2, riga "guida", e §3 punto 7 ("quello che un cliente ottiene seguendo la guida").
- **Prova:** `docs/guide/simulating.rst`, "Benchmarking & Optimization": `-O3` del compilatore spesso dà "only a minimal performance benefit"; l'esempio è `-Os -march=native`; per il meglio consiglia `-march=native`, clang recente e "link statically". Il piano usa `-O3` e non collega in modo statico. La guida nomina anche un terzo modo per i thread, `VERILATOR_NUMA_STRATEGY=none`, che il piano non prova.
- **Peso:** su un file di lr10 il codice è quasi uguale (56.156 byte con `-Os`, 58.017 con `-O3`). L'effetto sulla velocità non è misurato.
- **Correzione:** collegare in modo statico e provare anche `-Os -march=native` con clang sui thread vincenti; oppure cambiare la frase del punto 7.

### 5. BASSO. "Un core vero per thread" non esiste con 48 thread su c7i e c8i
- **Dove:** §2 (thread e modi) e §4 (32 core veri).
- **Prova:** 48 è più di 32.
- **Correzione:** scrivere che cosa fa il kit in quel caso: 32 core veri più 16 secondi thread, oppure solo la scelta automatica.
