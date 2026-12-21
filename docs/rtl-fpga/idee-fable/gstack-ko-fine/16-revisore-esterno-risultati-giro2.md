# Revisore esterno, risultati del knock-out fine, giro 2 (21/12/2026)

File rivisto: `docs/rtl-fpga/idee-fable/RISULTATI-KO-FINE.md`, confrontato con `PIANO-KO-FINE.md`, i dati in
`lab/rtl-fpga/idee-fable/risultati/ko-fine/` e `/home/claude/dati`, il codice `ko_fine.py` e `ko_fine_conto.sh`.
Nessun file del repo modificato. Script miei solo in `/tmp/rev2/s/` (fuori dal repo).

## Cosa ho controllato e torna

- I file in `risultati/ko-fine/` sono uguali byte per byte a quelli di `/home/claude/dati` (`cmp` e `diff -r` su
  `conto.json`, i 6 registri delle corse, `compilati/`, `confronti/`).
- Secondo conto rifatto da me: `bash ko_fine_conto.sh` su `compila-corsa.txt` e `/home/claude/dati/varianti/*.fnx`
  dà gli stessi guadagni di `conto.json` alla quarta cifra (F-provato F2 1,1189, F-tutto F2 1,1462, S' 1,0954,
  S'-F2 1,1048, B1 1,89-2,05) e le stesse operazioni senza `const` del file (29.399, 26.741, 26.137, 25.124, 13.990,
  12.978; con F2 29.329, 26.692, 26.088, 25.074, 13.579, 12.573).
- 671 righe `COMPILA` (327 M1 da k = 5 a 32, 344 M2 da k = 11 a 40) = 671 punti nei `compilati/*.json`.
- 121 confronti (11 file × 11 varianti), nessun `primo_diverso`.
- Bit per l'host (1.235, 1.717, 2.583, 10.236, 10.860), costanti nuove (360, 1.059, 11.007, 11.706), lascia-uno-fuori
  (F-provato: C3 47 = 40 `tlb_pmp` + 7 `pma`, C4 1; F-tutto rotture in 7 carichi; B1 in 10, B 1.610), C8 zero rotture:
  tutti uguali a `varianti-riassunto.json`.
- Soglie: F-provato F2 VCPL 3.819 contro 3.715,9 e 40.725 contro 39.625 istruzioni (circa 1.100); F-tutto F2 4.039
  contro 4.025,5 (13,5 cicli, 131 istruzioni); 56% = (1,1494 − 1,0954) / (1,1910 − 1,0954), con 1,1910 da
  `risveglio-base.json`. Verdetto "piccolo" per F-provato coerente con la regola del piano.

## Problemi

### ALTO 1. La strada 1 raccomandata ("K più alto di K_S dopo il salto in RAM") non dà costanti nuove a F-provato

Il file (r. 59-63 e r. 72-73) propone come prossima strada contare i valori di W da dopo il salto in RAM
(cicli 1.578-2.569), perché "prima di quel salto molti valori si muovono per l'avvio". L'ho misurato, con
l'interprete e le funzioni di `ko_fine.py` così come sono (`/tmp/rev2/s/traccia_k.py`, `conf_k.py`), sugli 8 carichi
corti A, B, C0-C5 (25-35 s a carico). Con 8 carichi invece di 10 il numero è un **tetto**: aggiungere C6 e C7 può solo
togliere costanti.

| K | costanti F-provato (8 carichi, tetto) | costanti F-tutto (8 carichi, tetto) |
| --- | --- | --- |
| 89 (oggi; con 10 carichi: 360 e 1.059) | 360 | 1.114 |
| **2.600 (dopo il salto, la proposta)** | **360 (0 in più)** | 1.211 |
| 4.000 | 373 (+13) | 1.227 |
| 8.000 | 463 (+103) | 1.402 |

Con il K proposto F-provato, la variante che decide, non guadagna **nessuna** costante. Le costanti in più arrivano
solo con K molto tardi, e allora il chip gira intero per gran parte del carico: con K = 8.000 su A (N = 11.869), anche
se la variante valesse 1,15 da K in poi, il carico intero va a 11.869 / (8.000 + 3.869 / 1,15) = **1,04**. Il file non
conta questo tratto iniziale (la proposta usa lo stesso `velocita`, che guarda solo la parte dopo K). Quindi la
strada 1 non regge come raccomandata per F-provato; resta solo come tetto per F-tutto (+152 costanti a K = 2.600, non
ancora compilate: quanto valgono in guadagno non l'ho verificato).

### MEDIO 2. "Carichi nuovi non servono a salire" è sbagliato per F-provato

R. 55-56 e r. 58: "Carichi nuovi non servono a salire ... possono solo togliere costanti". Vale per F-tutto (le
costanti sono quelle ferme in tutti i carichi, quindi con più carichi calano), ma F-provato è definito dalle istanze
di W svegliate da almeno 2 carichi (`ko_fine.py` r. 304-306, `W_prov = W - W_uno`). Un carico nuovo che sveglia per
esempio `ptw` o `fpmu` sposta quell'istanza dentro F-provato, che allora prende costanti dove oggi non ne ha: F-provato
**può salire**, fino al massimo verso F-tutto (1,146 F2, 1,149 F1). Non arriva a 1,15 da solo (giusto quello che dice
il file sulla soglia), ma è la strada misurabile più vicina per portare il numero che decide da 1,119 a circa 1,146,
cioè a 13,5 cicli di VCPL dalla soglia (CLAUDE.md: un risultato vicino si scrive con la strada per arrivarci). Il
file la scarta con un ragionamento che vale solo per F-tutto.

### MEDIO 3. Il passo avanti di F-provato su S' (0,7-1,3%) è grande quanto la differenza fra due programmi quasi uguali

Il file scrive "funziona e alza il guadagno da 1,095 a 1,119 (MISURATO)" e chiede di mettere 1,119 nella riserva
al posto di 1,095 (r. 70-71). I numeri sono giusti, ma:
- +2,2% mescola due basi (1,119 contro intero-F2, 1,095 contro intero). Con la stessa pulizia: F1 1,1027 / 1,0954 =
  **+0,7%**, F2 1,1189 / 1,1048 = **+1,3%**.
- Coppie di programmi che differiscono solo per la pulizia F2 (circa 50-70 operazioni morte, 0,2%) danno guadagni
  diversi fino all'1,5%: F-provato F1 1,1027 contro F2 1,1189; S' 1,0954 contro 1,1048 (`conto.json`). Al singolo k
  la differenza arriva al 17% (intero e intero-F2 a M1 k = 14: VCPL 4.095 contro 3.383, il file lo dice a r. 66).
- A favore: allo stesso k = 11 F-provato ha sempre meno istruzioni (−1,0% F1, −1,2% F2) e VCPL più basso (3.881 contro
  3.907; 3.819 contro 3.889), quindi la direzione è coerente.
Quindi: il miglioramento probabilmente c'è, ma la sua grandezza non è separata dalla sensibilità del compilatore, e
1,119 ha in più 48 rotture nel lascia-uno-fuori (non è provato fuori campione). Va scritto con questo margine
(circa ±1,5%), non come "MISURATO" secco che sostituisce 1,095.

### BASSO 4. Il piano diceva di misurare la strada del K più alto in questa corsa

`PIANO-KO-FINE.md`, ultima voce del Piano B: "un K per i valori di W più alto di K_S ... si misura solo se il
risultato è fra 1,06 e 1,15". Il risultato è 1,119, quindi la condizione c'era; il file la lascia come proposta "non
misurato". Effetto: vedi ALTO 1 (misurata qui, dà 0 a K = 2.600).

### BASSO 5. "S' in 11 core con VCPL 3.819-3.907" (r. 65)

3.819 è F-provato F2, non S' (S' 3.907, S'-F2 3.889 a M1 k = 11, `compilati/`). Non cambia nulla.

## Verdetto

**NON PULITO**: 0 CRITICO, 1 ALTO (la strada raccomandata per 1,15 misurata qui non dà costanti nuove a F-provato),
2 MEDI, 2 BASSI. I numeri misurati del file tornano tutti con i dati salvati e con il secondo conto, e il verdetto
"piccolo, 1,119" segue la regola del piano; il problema è nelle proposte per arrivare a 1,15 e nel peso dato a 1,119.
Le mie tracce con K diverso sono su 8 carichi su 10 (tetto) e non le ho compilate.
