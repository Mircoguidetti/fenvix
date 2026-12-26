# Piano, giro 1: revisore esterno nuovo (commit 56f67cf12)
Un'altra istanza di Claude, che ha ricevuto solo i file e la domanda. Riassunto fedele. **Esito: NON PULITO.** 0 critici, 1 alto, 3 medi, 2 bassi.
1. **ALTO.** B4 e B5 si fermerebbero alla prima domanda: `build.sh` dà a UVM i 97 core del chip, e `pk_attach.cpp` chiederebbe gli anelli t20-t96, che non ci sono. Con 20 per tutti si ferma invece il test ("program for 97 cores, chip with 20"). Corretto: due numeri separati.
2. **MEDIO.** `pk_top.py 20` scrive `.cores(8'd20)`, ma `pk_logic.sv` vuole i core del chip: il risultato del core 50 sarebbe ignorato. Corretto in `chip.sh` prima di ogni conversione con agenti.
3. **MEDIO.** Uscite oltre 64 bit in `run_v4.cpp`: come gstack, punto 2.
4. **MEDIO.** Tempi massimi di B4: come gstack, punto 1.
5. **BASSO.** Il confronto delle memorie copiato non è a ogni ciclo dopo i primi 3.000. Corretto nel testo.
6. **BASSO.** §7, 2.680 e non 2.681. Corretto.
