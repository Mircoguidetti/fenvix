# plan-ceo-review e plan-eng-review: la strada per il 5,5× (25/12/2026)

gstack 1.114.1.0, commit 225af30, skill `plan-ceo-review` (Step 0 e lettura strategica) e `plan-eng-review`, seguite a mano: gli script non sono installati, Codex nemmeno. Oggetto: `../STRADA-5.5x-25-12.md`, calcoli in `lab/rtl-fpga/lavori-lanciabili/road/`. Modo: HOLD SCOPE, una strada sola. Non si lancia niente da qui.

## Step 0
- **Premessa sfidata.** "Serve più lavoro per ciclo" è vero solo a metà: il lavoro medio è il 42% dei cicli. Il resto è attesa, squilibrio e scambio. La strada parte da lì.
- **Seconda premessa sfidata.** "Meno stadi vuol dire clock più basso" (`luce-giro4`, 18/12) valeva prima del circuito v4. Oggi gli stadi dal quarto in poi sono solo ritardo: letto nel codice.
- **Che cosa c'è già:** opzione `--L` del compilatore, parametro L del circuito, calendario con la corsia, calcoli dello scambio. Per la prima prova non si scrive codice del motore.
- **Fra 12 mesi:** il numero di stadi e il formato si scelgono una volta sola; sbagliarli costa una sintesi e un formato rifatti. Per questo la prova viene prima di A3 e della sintesi.

| REALITY | Esito |
| --- | --- |
| premise-table | pass: stadi vuoti e L nel codice; attesa ridotta misurata su 6 core, non su lr10 |
| already-done | finding: `luce-giro4` aveva già misurato l'attesa corta. Citato nel documento, con il motivo per cui la conclusione cambia |
| surface-check | pass: percorsi aperti |
| binding-decisions | pass: 5,5× non toccato, limite 16/04, nessun lavoro partito, file dell'altro account non toccati, niente ibrido con sintesi (brevetto) |
| numbers | pass: `road.py` e `road.awk` uguali su 73 righe |
| deferred-asks | pass: i quattro punti chiesti hanno un paragrafo ciascuno |
| pr-count | n/a |

## Alternative
| Strada | Sforzo | Esito |
| --- | --- | --- |
| **Attesa corta: meno stadi, poi corsia se serve** | 0 di sviluppo per la prova | **scelta** |
| Subito la corsia | almeno 8 giorni, più otto FPGA | rende di più con lo stesso programma sul chip piccolo, ma con lo scambio il compilatore vero a 5 stadi fa meglio: non è provato chi vince. Si decide dopo la prova |
| Solo clock e scambio, a 14 stadi | sintesi e AWS | si ferma a 4,8× a 250 MHz sul conto dello scambio |
| Due cicli in volo | circa 14 giorni | non toglie lo scambio (`ISA-v4.md` §9) |
| Chip più grandi | nessuno | il rapporto cambia di 0,8-1,2 volte: non è una strada |

## Architecture
```
prima prova (lr10, L 14/7/5, con e senza scambio)
   |-- sotto soglia o non deciso --> istruzioni ricche, scadenze --> A3 (L parametro, scadenze) --> sintesi 324 core a 5-7 stadi
   |-- sopra soglia ---------------------> corsia: decide Mirco, prima della sintesi
scambio su FPGA vera --> ritardo misurato --> se vicino a 2.288 cicli nessuna leva basta
```
- **[P1] (9/10) Il freno è lo scambio, non il calcolo,** in quasi tutti i casi migliori. La prova deve leggere anche l'ultimo dato. Corretto.
- **[P1] (9/10) Sintesi a 14 stadi prima della prova:** spesa da rifare. Il documento consiglia di aspettare 1-2 giorni.
- **[P2] (8/10) Istruzioni ricche dentro lo stadio più lento:** chiedono uno stadio in più. La prova include 7.

## Code quality
- I programmi di calendario sono usati in copia, senza toccare `corsia-lr10` e `compilatore-v4`. Nessun file loro è cambiato.
- `fuse.py` è una stima che conta, non un compilatore: scritto in testa al file.

## Tests
- Ogni calendario ricontrollato da un programma a parte: zero errori.
- `compare_road.sh`: 50 ingressi mossi, uno alla volta. Limite: stesse formule nei due modi, prova il calcolo e non il modello.
- `fuse.py`: valori uguali su stati a caso; passi uniti giusti su 200.000 coppie, guasti messi apposta visti tutti; sul programma intero ne vede 10-15 su 20, perché spostare un campo di un posto spesso non cambia il valore.
- **[GAP]** circuito con L = 5 su griglie grandi: messo nella prima prova.

## Performance
- Prima prova: 36 compilazioni da circa 30 minuti (tre valori di L, con e senza scambio, sei tentativi). Su 20 macchine gratis circa due giri. La memoria su GitHub non è provata.

## Outside voice
Revisori esterni nuovi: `29-revisore-esterno-strada-5.5x.md`, tutti i giri.

## Decisione
Deciso da Claude, da rivedere: la strada è l'attesa corta. Aperto, lo decide Mirco: se la prima prova parte.
