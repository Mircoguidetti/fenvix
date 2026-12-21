# Revisore esterno indipendente: risultati del knock-out più fine, 21/12/2026

Cosa ho guardato: `RISULTATI-KO-FINE.md`, `PIANO-KO-FINE.md`, `ko_fine.py`, `ko_fine_conto.sh`, i dati in
`lab/rtl-fpga/idee-fable/risultati/ko-fine/` e in `/home/claude/dati`, `risveglio-base.json`, `risveglio.json`.
Nessun file del repo modificato; i miei script sono in `/tmp/rev/`.

## Cosa torna (controllato da me)

1. **Guadagni.** `bash ko_fine_conto.sh /home/claude/dati` ridà le 13 righe di `conto-corsa.txt` alla quarta cifra
   (es. `F_tutto_F1 C266 1.1494 (M1 k=12)`, `F_provato_F2 C266 1.1189`). `compila-corsa.txt`, `conto.json`,
   `confronta-corsa.txt`, `compilati/*` e `confronti/*` del repo sono uguali byte per byte (`cmp`) a quelli in `/home/claude/dati`.
2. **Operazioni senza `const`** dal testo dei `.fnx`: intero 29.399, S' 26.741, F-provato 26.137, F-tutto 25.124,
   B1-provato 13.990, B1-tutto 12.978; F2: 29.329, 26.692, 26.088, 25.074, 13.579, 12.573. Come nel documento.
3. **Costanti e lascia-uno-fuori rifatti con un mio script** (`/tmp/rev/riconta.py`, istanza presa dal testo del
   `.fnx` e da `A.ist.json`, non da `KO.nasce`): costanti 360 / 1.059 / 11.007 / 11.706, zero rotte da C8, e per
   tutte e 4 le regioni e gli 11 carichi gli stessi `imparate` e `rotte` di `varianti-riassunto.json`. F-provato:
   47 (C3) + 1 (C4) = 48 rotture. F-tutto: rotture in C1, C2, C3, C4, C5, C6, C7 = 7 carichi. W_uno = le 5 istanze
   dette (uguale con o senza C8 nel conto delle sveglie).
4. **Confronti:** 121 (11 file × 11 varianti), tutti `primo_diverso = None`; K = 89 (0 per intero-F2). Tracce:
   N e K_S di ogni carico uguali a `risveglio.json`.
5. **Riferimento del 17/12:** intero M1 k = 12 VCPL 3.954 (`compilati/intero.json`); S' 1,0953766 = 
   `risveglio-base.json` `S_primo_contro_intero`; S 1,191.
6. **A.fnx e B.fnx** differiscono solo in righe `const` (un blocco, 368 righe), quindi gli id delle tracce di B
   corrispondono a quelli di A.
7. **Verdetto su F-provato:** 1,103 (F1) o 1,119 (F2), tutte e due fra 1,06 e 1,15 → "piccolo", con 48 rotture.
   Segue la regola del piano. B1 e F-tutto trattati come tetto: segue la regola.

## Problemi trovati

### MEDIO 1. Si usa il numero F1 dove il piano dice che vale F2

Piano, "Regole di decisione": "Vale il numero di F2 solo se l'intero con la pulizia F2 è compilato e misurato come
gli altri; altrimenti vale F1." L'intero-F2 è compilato e misurato (`compilati/intero_F2.json`, M1 k = 14,
VCPL 3.383). Quindi i numeri che valgono sono quelli F2. Il documento invece mette F1 come numero principale:
- r. 25-26 e r. 32: F-provato **1,103** (vale 1,119);
- r. 36: F-tutto **1,149** e "mancano 2 cicli di VCPL su 3.413, circa 20 istruzioni"; r. 90-92 lo ripetono.
  Con F2 (`conto.json` `soglia_1_15.F_tutto_F2`): VCPL 4.039 contro un massimo di 4.025,5 → **14 cicli**, e
  39.359 − 39.228 = **131 istruzioni**, non 20;
- r. 92: F-provato "circa 1.700 istruzioni in meno" (F1: 40.928 − 39.245 = 1.683); con F2: 40.725 − 39.625 = **1.100**.
Il verdetto (piccolo) non cambia, ma la distanza dalla soglia scritta per F-tutto è sbagliata di circa 6 volte
in istruzioni.

### MEDIO 2. La "strada più corta" per 1,15 non può arrivare a 1,15

r. 46-51: "la strada più corta è provare le costanti delle 5 istanze con più carichi, non cercare altre
istruzioni ... se le costanti non si rompono più, F-tutto diventa 'provato' con il suo numero"; r. 54: "Se il numero
scende sotto 1,15 con i carichi nuovi".
- Il numero di F-tutto con 266 core è **già sotto 1,15**: 1,1494 (F1) e 1,1462 (F2) (`conto.json`). Diventare
  "provato con il suo numero" dà "piccolo", non VIVA.
- Una costante è tale solo se è ferma e uguale in **tutti** i carichi (`ko_fine.py` `costanti_da`, r. 147-155).
  Con più carichi l'insieme delle costanti può solo restare uguale o calare, quindi la logica tolta non cresce.
  Carichi nuovi non possono portare F-tutto sopra 1,149.
- Il ramo del piano "da provare con carichi nuovi" vale solo "se F-tutto supera 1,15 e F-provato no": qui F-tutto
  non supera 1,15.
Quindi servono comunque **altre istruzioni in meno** (almeno circa 20 con F1, circa 131 con F2), oltre ai carichi
nuovi. La proposta 3 (divisione attenta alla memoria) non è un ripiego da usare "se scende": senza qualcosa del
genere non si arriva a 1,15 con 266 core. Il 1,168 di r. 55 è con i core liberi, non con i 266 core su cui si
decide il verdetto.

### BASSO 1. "Circa 20 istruzioni" stima VCPL come se fosse proporzionale alle istruzioni

`cmd_conto` (r. 425-427) calcola `istruzioni_obiettivo = vcpl_max × istruzioni / vcpl`. I dati salvati dicono che
VCPL e istruzioni non vanno insieme: intero M1 k = 14: 45.566 istruzioni, VCPL 4.095; intero-F2 M1 k = 14: 45.401
istruzioni (−0,4%), VCPL 3.383 (−17%). F-tutto M1 k = 12: F1 39.527 istr. / VCPL 3.413, F2 41.784 / 3.640. Con
salti del 5-17% fra varianti quasi uguali, uno scarto di 2 cicli (0,06%) è sotto il rumore del compilatore: il
risultato si può dire "vicino a 1,15", non "mancano 20 istruzioni". Il verdetto non cambia.

### BASSO 2. "Recupera quasi tutto"

r. 36-37: "recupera quasi tutto quello che il risveglio aveva tolto (da 1,095 a 1,149 contro 1,19 di S intero)".
(1,149 − 1,095) / (1,191 − 1,095) = **56%** (F2: (1,146 − 1,095)/(1,191 − 1,095) ≈ 53%). Più della metà, non quasi tutto.

### BASSO 3. Segnaposto non riempito

r. 105: "Risultati: RISULTATI_REVISIONE": manca il testo.

## Verdetto

Zero CRITICO, zero ALTO provati. I numeri misurati tornano con i dati salvati (controllati con un secondo conto e
con un mio script indipendente), e il verdetto su F-provato ("piccolo") segue la regola scritta prima. Da correggere
nel testo: il numero che vale è F2 (MEDIO 1) e la strada per 1,15 (MEDIO 2).

**PULITO**
