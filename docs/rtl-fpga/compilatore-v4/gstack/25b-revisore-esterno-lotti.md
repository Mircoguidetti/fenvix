# Revisore esterno, giro 5: `PIANO-lotti-invii.md` (24/12/2026)

**Esito: PULITO.** Critici 0 / alti 0 / medi 0 / bassi 6.

**Risposta alla domanda:** sì. Chi segue il piano ottiene un compilatore giusto e una misura che vale. I numeri del piano che ho rifatto sui pezzi veri tornano, tranne una frase (B1). I sei bassi sono parole da precisare: nessuno fa uscire un programma sbagliato.

## Cosa ha verificato / cosa NON ha verificato
**Verificato** (prototipo mio in `/tmp/rv-l5es`, fatto dalle regole del piano; altre revisioni non lette):
- **Regole 2 e 3 sul Rocket (`/tmp/v4/p7/n4`), 8 FPGA e 3 semi, X 2.666:** periodo della macchina **5.645**, 5.050 se ognuna riparte appena può. Nessun rimedio dei registri parte. Con X 1.700: 4.679 e 4.094,5 (un seme per FPGA, scelto da me). Stanno tutti nella soglia dell'1 % del §5.
- **Regola 5, FPGA 3, seme 3, tagli ottimi:** X 2.431 più 235 cicli di righe: 5.645 / 5.459,1 / 5.434,6 con K 1 / 2 / 3, come nel piano. X 1.543 più 157: 4.679 / 4.546,6 / 4.538,4. Da K 4 a 7 non cambia più niente.
- **Strada B:** passi di consegna 591-1.077 (X 2.666) e 580-1.090 (X 1.700), come dice il piano. Il conto dà 5.649 e 4.964: con X 1.700 decide la consegna, e il piano prevede di dirlo.
- **lr10 (`/tmp/v4/p8`), solo FPGA 5, seme 1, X 2.288:** il pezzo si riusa, 6,7 s, periodo 3.418, 255 passi di raccolta, nessun rimedio.
- **Limiti:** 134 righe con testate sulla FPGA 3 del Rocket, 41 sulla più carica di lr10, lontane da 1.024. Raccolta al più 2.086 passi (tetto 4.096).
- **Una parola, una casella:** `calendario.py` r. 153-155 fa un `XSEND` per parola di stato, quindi una casella non può comparire due volte nello stesso lotto (ISA §5.1).
- **L2, limite della raccolta:** 727 compilazioni di circuiti a caso (F 2-8, X piccoli e grandi, K 1): i passi non passano mai il periodo della macchina.
- **L7:** la finestra 200 + 840 è giusta: 1.500 grafi a caso da 1 a 8 FPGA, 0 differenze dalla media massima dei giri.
- **Conti:** 157 / 235 e 105 / 168 cicli, X di lr10 (685 + 693 e 1.595 + 693), 59 lotti su 64, 6.269 di oggi, 542 = 478 + 64.
- **§7:** `SENZA_MEM`, `MEM_MASK` tutta a 1 di serie, `controlla_misure` ci sono e fanno quello che dice il piano. Nel repo la maschera la passano solo i banchi di prova.

**NON verificato:** trasporto vero (serve AWS); le altre FPGA di lr10; `--sposta` con X; la coda di 512 posti sui lotti veri; passi con K > 1 sui circuiti a caso; i giorni del §6; "6 circuiti su 529 e 1 su 434". Le prove del §4 non esistono ancora: ne ho giudicato solo il testo.

## Rilievi
### B1 (BASSO) §2.3: la FPGA sbagliata
"FPGA 3 del Rocket, X 2.666: da 3.603 a 3.882". Quei numeri sono della **FPGA 0**, che è anche il VCPL della macchina. `grande.py`:
```
FPGA 0 seme 1 oggi 3603      FPGA 0 seme 2 X 2666 vcpl 3882 periodo 4291 (il migliore dei 3 semi)
FPGA 3 seme 3 oggi 3596      FPGA 3 seme 3 X 2666 vcpl 3842 periodo 5645
```
Anche `RISULTATI-compilatore-v4.md` §2 dà 3.603 alla FPGA 0 e 3.596 alla 3. La conclusione (il VCPL può crescere) resta vera.
**Correzione:** "VCPL della macchina sul Rocket (FPGA 0), X 2.666: da 3.603 a 3.882; la FPGA 3 da 3.596 a 3.842".

### B2 (BASSO) §2.8: "al più il periodo", quale?
La regola 3 definisce il periodo di una FPGA, quello della macchina e quello di quando ognuna riparte. Il limite giusto è quello della **macchina**: `carica4.py`, `_raccolta`, confronta con `p.vcpl`, che è uno solo per tutte. Letto come periodo della singola FPGA, il controllo ferma un programma giusto.
Prova: `prove.caso(69)` con F 7, toro 4 × 3, L 3, X 2. La FPGA 0 ha VCPL 8, ultimo `XSEND` al ciclo 2, periodo 8 e **9 passi**; la macchina ha periodo 60. È 1 circuito su 356 (`piccoli.py`), quindi in L2 può capitare.
È basso perché il codice citato dal piano dice già quale usare, e l'errore si vedrebbe subito.
**Correzione:** "al più il periodo della macchina (partenza insieme), come `carica4.py`".

### B3 (BASSO) §2.3 e L7: la linea fra un Vcycle e il dopo
Il periodo di quando ognuna riparte non conta che la linea può essere ancora occupata dal Vcycle prima. Se le righe pesano più del VCPL il numero è troppo basso. Controesempio (`giri.py`): due FPGA, una manda soltanto, VCPL 1.000, ultimo `XSEND` 900, righe · costo 1.500: la regola dà 1.000, la simulazione con la linea **1.500**.
Sui chip veri non succede (al più 235 cicli di righe contro un VCPL di 3.842), e su quel numero non si sceglie. Conta per L7: con costi a caso, una simulazione che occupa la linea boccerebbe un compilatore giusto.
**Correzione:** una frase: "non conta la linea ancora occupata dal Vcycle prima: vale se righe · costo è molto meno del VCPL; la simulazione di L7 usa gli stessi archi".

### B4 (BASSO) §2.7: il file dei lotti vecchio resta
Il piano non dice di aggiungere `NOME.batches.json` ai file tolti all'inizio. `compila4.py` r. 222 toglie solo `.fnxp.json`, `.fnxp.bin`, `.rapporto.json`, `.tolti.txt`. Seguendo il piano, se la seconda compilazione con lo stesso nome si ferma, restano i lotti della prima; `LEGGIMI.md` promette che non resta niente di vecchio.
**Correzione:** aggiungerlo a `togli_vecchi`, scriverlo solo dopo il controllo, e una prova in `test_batches.py`.

### B5 (BASSO) §2.5 e §5: K di serie
Il §2.5 dice "di serie 3"; la regola del §5 (il più piccolo entro l'1 % del migliore) sul Rocket dà già **2**: 5.459,1 contro 5.434,6 (0,45 %) e 4.546,6 contro 4.538,4 (0,18 %); FPGA 3, seme 3, K fino a 7. Su lr10, FPGA 5, K 2 è già il migliore. In più la regola non dice su quale dei due periodi e con quale X.
**Correzione:** "3 finché la misura non decide"; nel §5: "periodo della macchina, su tutte le X con costo per riga".

### B6 (BASSO) L1: "478 con un programma"
Fra i 478 casi, 42 hanno almeno un rifiuto al posto del programma (`golden.txt`: random 24, rich 9, command 3, edge 6). La prova funziona lo stesso: si confronta "refused".
**Correzione:** "478 compilazioni, 42 con almeno un rifiuto".
