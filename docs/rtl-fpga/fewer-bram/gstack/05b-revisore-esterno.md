# Revisore esterno delle correzioni, giro 3

Un'altra istanza di Claude, nuova, con solo i file e la domanda, sulla copia con base 73e28dc2 (commit 791c05ad). Rapporto accorciato senza cambiare i giudizi.

**PULITO: 0 critici, 0 alti, 0 medi, 2 bassi.** "Le modifiche sono pronte per l'innesto."

| | Rilievo | Prova | Che cosa si è fatto |
| --- | --- | --- | --- |
| B1 basso | `RISULTATI.md`, riga 9: la prova 5 sta ancora girando | corsa 51738864761 | corretto |
| B2 basso | `lavori-lanciabili/less_bram.py` non parte più dopo l'innesto: cerca una riga del core che è cambiata | lanciato nella copia: `AssertionError` | scritto in `RISULTATI.md`: il file è di un altro lavoro, e `space_large.py --fewer` lo sostituisce |

**Rifatto e giusto:** le 14 prove brevi; `pair-k1-256` su 51 programmi; le prove dell'orologio sulla copia, e i testi dei 207 e 267 guasti, che si trovano ancora; `lancia.sh` con la taglia vera (18 × 18, 32.768 parole, 1 su 4, 210 MHz, 256, lut): 486 URAM, 1.398 Block RAM, 873.400 LUT; `prova_design.py` con la maschera vera; posti di pico2 e Rocket; spazio del core nuovo, di quello di prima e del passaggio. La raccolta non si ferma mai per lo scambio, quindi il conto della coda senza pause è il caso peggiore.

**Non rifatto:** le corse intere da 2.042 programmi (letti i registri), `space.py`, `space_large.py`, i guasti interi, lr10 e pico8.
