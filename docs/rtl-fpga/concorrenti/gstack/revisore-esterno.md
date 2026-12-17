# Verdetti del revisore esterno su VERIFIRE.md (17/12/2026)

Ogni giro: un'istanza nuova di Claude, con solo il documento, la cartella `calcoli/` e la domanda ("contiene errori
seri?"), senza le conclusioni dell'autore. Riassunto fedele dei rapporti.

## Giro 1 (circa 09:58-10:01 UTC): PULITO
0 CRITICO, 0 ALTO, 0 MEDIO, 3 BASSO. Fonti tutte confermate; conti py e awk uguali (9 risultati).
1. BASSO: prezzo f2.6xlarge etichettato MISURATO, ma è un listino del venditore.
2. BASSO: "vende su F2 da due anni": su F1 da agosto 2024, su F2 documentato da maggio 2025.
3. BASSO: l'awk rifà le stesse formule, controlla la trascrizione e non il metodo.

## Giro 2 (circa 10:08-10:11 UTC): PULITO
0 CRITICO, 0 ALTO, 1 MEDIO, 4 BASSO.
1. MEDIO: "contro FireSim no" troppo pessimista: FireAxe non è sulle F2, F1 chiusa ai nuovi utenti (forum, RIPORTATO),
   e i numeri valgono staccando un core su un'altra FPGA.
2. BASSO: etichette DICHIARATO per Aldec, FireSim 150 MHz, FireAxe; prezzi F2 non presenti in PIANO-v4 sez. 7.
3. BASSO: "80%" solo nei metadati; bio del fondatore su Sessionize diversa; schede Aldec anche di terzi; frase su Oboe
   da SemiEngineering e non da SemiWiki.

## Giro 3 (circa 10:15-10:18 UTC): PULITO
0 CRITICO, 0 ALTO, 0 MEDIO, 5 BASSO. Fonti e file del repo tutti confermati; conti py e awk uguali (10 risultati),
rifatti anche a mano. Fatti nuovi trovati (EMiX, BSC: OpenPiton su 8 Alveo U55C a 50 MHz; FoldSim, UCLA: costruzioni
da 5 a 12 h) confermano la conclusione.
1. BASSO: la frase "300 Hz - 1 kHz" non separa l'ambiente VeriFire da quello Verilator.
2. BASSO: il blog non dice esplicitamente che i 125 MHz siano misurati sulla FPU.
3. BASSO: il commento del .py chiamava l'awk "indipendente".
4. BASSO: elenco dei fork GitHub incompleto (6 su 9).
5. BASSO: nome "Mirco" nel documento, "Mirko" in CLAUDE.md.

## Giro 4: vedi sotto (rilettura delle correzioni del giro 3).

## Giro 4 (circa 10:21-10:24 UTC): PULITO
0 CRITICO, 0 ALTO, 0 MEDIO, 4 BASSO. Conti uguali (10) e rifatti a mano; fonti e file del repo confermati.
1. BASSO: nell'esempio FPU il blog scrive "running at 125 MHz": la frase del giro 3 andava oltre la fonte.
2. BASSO: NeuroBlade è su F2, AstraZeneca su F1.
3. BASSO: le schede Aldec "in ufficio" sono un'inferenza (STIMATO).
4. BASSO: prezzo Aldec RIPORTATO nel .py, DICHIARATO nel documento.

## Giro 5 (circa 10:28-10:29 UTC, solo il diff delle correzioni del giro 4): PULITO
0 CRITICO, 0 ALTO, 0 MEDIO, 2 BASSO. Fonti delle frasi nuove confermate (blog AWS 2024, comunicato F2, comunicato Aldec);
conti uguali.
1. BASSO: la riga del giro 4 era finita fuori dalla tabella della sezione 8.
2. BASSO: la frase su Verilator sotto VeriFire non aveva l'etichetta DICHIARATO.
