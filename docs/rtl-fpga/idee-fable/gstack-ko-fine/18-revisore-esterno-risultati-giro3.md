# Revisore esterno, risultati del knock-out fine, giro 3 (21/12/2026)

Oggetto: `RISULTATI-KO-FINE.md` contro `PIANO-KO-FINE.md`, i dati in `lab/rtl-fpga/idee-fable/risultati/ko-fine/`
e `/home/claude/dati`. Nessun file del repo modificato. Script miei in `/tmp/rev3/`.

## Cosa ho rifatto (torna)

- `ko_fine_rapporti.py`: 1,0215; 1,0128; 1,0067; 0,401; 0,0147; 0,566 (S = 1,191); 0,0278. Uguali al testo.
- `bash ko_fine_conto.sh /home/claude/dati`: i 13 guadagni a 266 core e a core liberi sono uguali a `conto.json`
  alla quarta cifra. Le operazioni senza `const` (29.399, 26.741, 26.137, 25.124, 13.990, 12.978 e le F2) sono
  uguali al testo.
- `compila-corsa.txt`: 671 righe COMPILA; k più piccolo provato M1 5 e M2 11. `confronti/*.json`: 121 confronti,
  tutti con `primo_diverso` None.
- `varianti-riassunto.json`: lascia-uno-fuori di F-provato C3 47 (40 `tlb_pmp` + 7 `pma`) e C4 1, totale 48;
  F-tutto con rotture in 7 carichi (C1-C7); B1 in 10 su 11; B rompe 1.610; C8 rompe 0. Bit per l'host 1.235, 1.717,
  2.583, 10.236, 10.860. Soglie: 40.725 − 39.625 = 1.100 istruzioni; 4.039 − 4.026 = 13,5 cicli, 131 istruzioni.
- Verdetto con le regole del piano: F-provato F2 = 1,119, nella fascia 1,06-1,15, quindi "piccolo". Corretto.
  F-tutto (1,146) non supera 1,15, quindi la regola "F-tutto sì e F-provato no" non scatta. B1 ≥ 1,15 con rotture,
  quindi tetto. Corretto. Vale F2 perché l'intero-F2 è compilato (regola del piano). Corretto.

## Errori trovati

### ALTO 1. "A ogni k provato meno istruzioni e VCPL più basso di S'" è falso

Riga: "La direzione è coerente (a ogni k provato meno istruzioni e VCPL più basso di S'), ma il margine è piccolo"
(sezione "Verdetto", voce F-provato). È l'unico argomento del file per dire che il +1,3% non è rumore.

Comando (awk su `compila-corsa.txt`, stessi k che stanno per tutte e due le varianti):

| Confronto | k comuni | VCPL non più basso | Istruzioni non meno |
| --- | --- | --- | --- |
| F-provato F2 contro S'-F2 | 42 | **23** | 6 |
| F-provato F1 contro S' | 42 | **22** | 5 |

Esempi: M1 k = 13: F-provato F2 3.545 contro S'-F2 3.343; M1 k = 14: 3.223 contro 3.062 (e 41.917 contro 41.367
istruzioni); M2 k = 25: 4.006 contro 3.451. Con F1: M1 k = 13: 3.548 contro 3.311; M1 k = 14: 3.464 contro 3.306.

Effetto: le istruzioni calano quasi sempre (36 k su 42), ma il VCPL è peggiore in più di metà dei k. Il +1,3%
viene dal confronto fra due punti migliori (F-provato a M1 k = 11 contro S'-F2 a M1 k = 14), non da una direzione
coerente. Il verdetto "piccolo" non cambia (anche senza il +1,3% resta fra 1,06 e 1,15), ma la frase va tolta. Al suo
posto va il dato: istruzioni più basse in 36 k su 42, VCPL più basso solo in 19 su 42.

### MEDIO 2. Strada 2: "tetto: non supera 1,15" è scritto come certo, ma il guadagno misurato non è monotono

Riga: "un'istanza svegliata da 2 carichi entra in F-provato, che così può salire al massimo fino a F-tutto, 1,146
(tetto: non supera 1,15)". Da qui viene anche "la strada 3 è la sola che resta".

La logica tolta si può solo ridurre rispetto a F-tutto, questo è vero. Il guadagno compilato invece non segue la
logica tolta, e lo mostrano i dati del file:
- F-tutto F2 ha meno istruzioni di F-tutto F1 al punto migliore (39.359 contro 39.527, `conto.json` `soglia_1_15`)
  e meno operazioni (25.074 contro 25.124), ma guadagna meno (1,1462 contro 1,1494);
- F-tutto F1 sta a 1,1494, a 2 cicli di VCPL dalla soglia (3.413 contro 3.411);
- lo stesso file scrive (strada 3) che con −0,4% di istruzioni il VCPL cambia del −17% (intero contro intero-F2 a
  M1 k = 14: 4.095 contro 3.383, verificato).

Quindi una variante fra F-provato e F-tutto può uscire sopra o sotto 1,146. "Non supera 1,15" è una stima, non una
misura. Va scritto "STIMATO: probabilmente sotto 1,15, ma è entro il rumore del compilatore", e la strada 3 non è
"la sola strada".

Nota mia, non un errore del file: ho provato una variante a caso fra le due (costanti di B1-provato solo nelle
istanze che non hanno nessuna rottura nel lascia-uno-fuori; scelta dopo la misura, quindi non vale per il verdetto):
1.200 costanti, 25.433 operazioni, **1,134** con 266 core (M1 k = 11, VCPL 3.768, contro intero-F2 a M1 k = 14).
Non arriva a 1,15. Script `/tmp/rev3/b1sicuro.py` e `/tmp/rev3/comp.py`.

### BASSO 3. Strada 1 (K più alto): l'argomento della diluizione vale solo per i carichi corti; F-tutto non citato

Riga: "Con K alto il chip gira intero per gran parte del carico: su A (11.869 cicli) con K = 8.000 ... = 1,04".
Il conto è giusto per A, ma per i carichi lunghi non vale (stessa formula N / (K + (N − K) / 1,15)):

| Carico | N | K = 2.600 | K = 8.000 |
| --- | --- | --- | --- |
| A | 11.869 | 1,113 | 1,044 |
| C6 | 147.884 | 1,147 | 1,141 |
| C7 | 205.209 | 1,148 | 1,143 |

Un carico vero è lungo milioni di cicli, quindi la diluizione non è una proprietà del metodo. La chiusura della
strada regge comunque per F-provato, con il dato giusto: 360 costanti a K = 89 e 360 a K = 2.600 (`ko-k.json`).
Mancano però i numeri di F-tutto dello stesso file: 1.114 → 1.211 a K = 2.600 (+97, +8,7%). F-tutto è solo un
tetto, quindi il verdetto non cambia. In più il 1,04 non viene da un programma salvato (`ko_fine_k.py` conta solo le
costanti), contro la regola di CLAUDE.md "ogni calcolo da un programma salvato".

### BASSO 4. "S' e F-provato M1 k = 11" con 266 core: S'-F2 sta a M1 k = 14

Riga: "Migliori con 266 core: ... S' e F-provato M1 k = 11". Per la colonna che vale (F2), `conto.json` dà
`Sp_F2` "M1 k=14". La base del +1,3% è proprio quel punto. Va scritto "S'-F2: M1 k = 14".

## Altro controllato, senza errori

- Plan passo 4: l'intero e S' con la regola vecchia non sono stati confrontati. È dichiarato nel file. `Sp.fnx` e
  `Sp_vecchia.fnx` non sono uguali byte per byte (`cmp`: differiscono alla riga 33.223, dove c'è il `reset` all'host
  già scritto). Nessun effetto sul verdetto.
- `knockout.knockout` con S = tutte le istanze (pulizia F2) usa S solo per le radici (r. 199-206). Quindi
  `S_istanze` = 4 nelle varianti F2 è giusto.

## Esito

0 CRITICI, 1 ALTO (provato), 1 MEDIO, 2 BASSI. Numeri, verdetto con le regole del piano e secondo conto tornano.
Il testo sbaglia su due punti: la "direzione coerente a ogni k" (falsa) e il tetto della strada 2, dato come certo.

**NON PULITO**
