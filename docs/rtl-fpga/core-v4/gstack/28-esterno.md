# Progetto del core v4, giro 9: revisore esterno (22/12/2026)

**Esito: PULITO.** 0 critici, 0 alti, 0 medi, 2 bassi. Un'altra istanza di Claude, con solo i file e la domanda.
Questo file riassume il suo rapporto: voti e prove sono i suoi.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: tabella delle prove, chip, memorie, giorni, trasporto e matrice di A2 rifatti e giusti; scambio rifatto anche con valori tutti diversi
  (748 e 333, meno di quelli scritti); la correzione di X serve e basta; 302 programmi a caso, 0 errori.
- NON verificato: guasti, corse intere dei chip, numeri che stanno solo in `gstack/`, `denso4.py`, `motore4.cpp`, area e frequenza.

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| B1 | X "da 1.050": il minimo vero è 890 + 381 = 1.271 | da 1.250 |
| B2 | "561-611 con gli `XSEND` in fondo": `scambio-a2.txt` ne dà 547 | 547-611 |
| nota | ISA §9 (operazioni nel primo 57-82 % del periodo) conta solo il trasporto: con lo scambio dentro la macchina la quota scende | detto al coordinatore: il contratto qui non si tocca |
