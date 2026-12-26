# plan-eng-review sul piano: ritardi permessi e corsia per 8 FPGA (25/12/2026)

gstack, skill `plan-eng-review`, seguita a mano: gli script non sono installati. Oggetto: `../PIANO.md`. Modo: HOLD SCOPE.

## Step 0
- **Che cosa c'è già:** divisione fra FPGA (`compilatore-v4/fronte.py`), formato v4 e v5, `XRCV`, `XSEND`, controllo per nome ed esecutore (`lane-compiler/`), interpreti e caricatore, banco Verilator del core v4 con più FPGA (`core-v4/prove4.py`).
- **Minimo che serve:** un grafo esteso, la scelta delle scadenze, l'unione dei documenti e un controllo dello scambio. Un compilatore nuovo da zero sarebbe un doppione.
- **Alternativa scartata:** aggiungere scadenze a `compilatore-v4`. Dovrebbe imparare anche `XRCV` e il formato v4, che stanno già nell'altro.

## Architecture
```
chip -> fronte (F pezzi) -> grafo con arrivi e partenze -> calendario, giro 0 -> scadenze -> calendario, giro 1 -> registri -> documento unico -> controlli
                                      ^                                              |
                                      +------------- corsia (catena critica) --------+
```
- **[P1] Credito dei lotti: mancava.** Il posto si prende al primo invio del lotto, non all'ultimo. Con le scadenze un lotto può restare aperto a lungo, e le misure fatte finora non lo guardavano. Con ciclo 2.316, X 1.919 e ritorno uguale a X, un lotto può stare aperto al più 2 · 2.316 − 5 − 3.838 = 789 cicli con Q = 2. Aggiunti al piano la regola, la scelta di Q e la prova M2 con il ritorno.
- **[P2] `X` lungo rispetto al ciclo:** il lotto del ciclo k può arrivare nel periodo k + 1, prima della sua scadenza. Il contratto lo permette (§5.2, apertura); va provato con X sopra il ciclo, è in M1.
- **[P2] Registri:** `compile_lane.py` scarta il seme se un core non sta; su lr10 i rimedi servono (il compilatore v4 li ha usati). Sono nel piano, §3.7.

## Tests
- Ogni regola del §3 ha un guasto (M6). M2 è la prova che la lunghezza del programma è davvero il ciclo.

## Performance
- lr10: circa 5 GB per dividere una FPGA fra i core, due alla volta. Il grafo in Python si rifà a ogni prova della corsia: se è lento c'è il piano B.

## Decisione
Si parte (deciso da Claude, da rivedere) dopo il revisore esterno. 0 critici, 1 alto già corretto nel piano, 2 medi.
