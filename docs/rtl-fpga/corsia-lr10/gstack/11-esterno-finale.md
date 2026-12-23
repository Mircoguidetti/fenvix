# Revisore esterno, giro finale: RISULTATI.md della corsia su lr10 (23/12/2026)

**Verdetto: PULITO.** 0 CRITICO, 0 ALTO, 0 MEDIO, 2 BASSO. Non ho letto gli altri file di `gstack/`. Programmi miei in `/tmp/est6` (`a.py`, `c.py`, `f.py`, `t.py`), senza `conti.py`/`conti.sh`.

## Cosa ho verificato / cosa NON ho verificato
- **Tabelle §1 e §2** rifatte dai 96 JSON: tutti i VCPL, i massimi, le 5 righe di velocità e le mediane tornano. Scendono 22 coppie su 24 (sale la FPGA 5 nel seme 1 e la 1 nel seme 2). Margini 3,25/2,89, 3,77/3,36, 4,30/3,83, 3,11/2,77: tornano.
- **La regola** (`PIANO.md`): risposta 1 = 1,123 / 1,213 / 1,122; risposta 2 = 1,100 / 1,095 / 1,104: mediana sopra il 5% e tre semi su tre sopra 1, quindi "serve" in tutte e due. "Senza corsia no" = 0,960 / 1,042 / 1,025: tutti sotto il 5%, quindi "non servono".
- **Caso peggiore §2:** 1,086 / 1,078 / 1,074 e 1,063 / 1,061 / 1,068: tornano. 2.059 è il massimo sulle 8 FPGA del limite più basso visto (256 e 512 registri), seme 1: dà 1,048. Il `limite` in `corsia.cpp` è un limite vero per quella divisione: cammino più lungo e, per core, regola di Jackson con nodi da un ciclo (letto nel codice).
- **Cause §3** da 9 calendari: FPGA 5 a 331, ultimi quattro decimi 8,2 / 3,6 / 1,2 / 0,1% dei core. FPGA 6: catena finale di 56 istruzioni da 14 cicli senza corsia; con la corsia 35 da 4 e 10 da 14 (c'è un pari merito: l'altra strada dà 40 e 6). Core più carico 1.915 → 1.404. La coda a 420 core c'è ancora (21, 15, 6%).
- **Registri:** 19 corse su 24 a 256, 1 a 420 core; con 512 registri 2.197 e 318; massimi dei core normali come scritto.
- **LUT §4:** 58.196 / 74.176 / 57.408 / 89.996, core 314 / 309 / 314 / 304, LUT per core 3.264 / 3.213 / 2.449 / 2.372: tornano. 200 e 84 LUT vengono dalla formula di `registri/costo.py`; 1.643 e 1.566 LUT di logica (−33%, −37%) tornano da 2.586 → 1.780 di O8.
- **§5:** 413.523 + 551.619 = 965.142 nodi; 15 guasti su 15 presi; il VCPL di partenza è uguale a O8 in 36 corse su 36 che c'erano già. `ricontrolla.py` rifatto su 4 calendari (FPGA 6 a 315 e a 420, seme 2; FPGA 5 a 331, seme 2, e a 420, seme 1, senza corsia): 0 errori, stessi VCPL.
- **NON verificato da me:** gli altri 92 calendari con il ricontrollo; i 2 riporti spezzati su 879; le frasi su cosa hanno fatto gli altri revisori (§3, §5, §7); che la corsia da sola regga 250 MHz (letto nella fonte, non rifatto).

## Rilievi provati

**B1 (BASSO), §3, terzo punto.** "Le FPGA che prima comandavano ora sono le più veloci" non vale sempre.
- Prova (tabella §1): a 315 core, seme 3, la più veloce è la 2 (1.606), non la 5 (1.629). E la 6, che nel seme 1 a 331 core comanda alla pari con la 5 (2.549 tutte e due), adesso comanda lei.
- Correzione: "**La FPGA che prima comandava, la 5, ora è fra le due più veloci:** con la corsia scende a 1.578-1.629 (più veloce o vicina alla 2). Adesso comanda la 6, che ha più lavoro."

**B2 (BASSO), §3, secondo punto.** "La fila più lunga (90 istruzioni, 1.260 cicli) resta quasi sempre nei core normali" non vale per la FPGA 5, che è quella che comandava prima.
- Prova (`f.py`, seme 1, 315 core): nelle altre 7 FPGA la fila è di 90, tutta nei core normali. Nella 5 è di 99 (1.386 cicli) e una delle file più lunghe ha nella corsia 70, 66 e 73 istruzioni su 99 (semi 1, 2, 3); a 420 core, seme 1, 87.
- Correzione: "La fila più lunga (90 istruzioni, 1.260 cicli) resta nei core normali in 7 FPGA su 8 (seme 1, 315 core): lì non è lei che comanda. Nella FPGA 5 è di 99 e per due terzi va nella corsia."

## Aperti (senza prova che siano errori)
- "Togliere 6 core costa circa 20-45 cicli": con una curva a / k vengono 21 cicli, in proporzione al lavoro 43, ma con una retta fra 315 e 420 ne vengono 15. Basta scrivere quale curva. La conclusione non cambia.
- Il passaggio da 1.915 a 1.404 nodi è del solo seme 1; negli altri semi il core più carico della FPGA 6 passa da 1.911 a 1.467 e da 1.902 a 1.513. Il testo dice già "seme 1".
- La ricerca più lunga (`@@LUNGA@@`) non aveva ancora numeri quando ho guardato. Se porta la risposta 2 sotto il 5%, il punto 2 di "In breve" va riscritto e questo via libera non lo copre.
