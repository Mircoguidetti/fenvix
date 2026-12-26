# Revisore esterno, giro 1 (25/12/2026)

Un'altra istanza di Claude con solo i file e la domanda. Sola lettura. Ha rifatto girare i dieci script (uscite uguali byte per byte), ha confrontato la corsa di controllo con `lr10-program/results/lr10-compile.txt` (uguale), ha rifatto il 2.266 dalle righe del log, ha controllato che le tre corse pesate usano la stessa divisione (`bfb3fb4a…`) e che `weighted_split.py` cambia solo il peso dei vertici.

**Esito: PULITO** (0 critici, 0 alti provati), **6 medi, 6 bassi**.

| # | Voto | Rilievo (con la sua prova) | Che cosa ho fatto |
| --- | --- | --- | --- |
| M1 | MEDIO | "2.266 sotto i 2.277" contraddice la soglia già scritta nel foglio della strada (2.224, che conta le parole ricevute): 2.266 cade nella fascia "si continua con le istruzioni ricche" | apertura riscritta con la soglia 2.224 |
| M2 | MEDIO | Idea 1: il guadagno in cicli non è misurato; fra i tre semi della stessa divisione a 5 stadi ci sono 2.392-2.557; il 2.622 contro 2.805 è una differenza di ultimo invio fra corse diverse in tre cose | fatta la corsa di controllo che mancava; idea 1 riscritta |
| M3 | MEDIO | "A 14 stadi comanda l'attesa" contraddice il foglio della strada (lavoro 1.917, attesa 945); "è il caso del tentativo" detto come fatto con un seme | frase sostituita con quella proposta |
| M4 | MEDIO | La stima con la corsia mescolava due chip (1,081 senza memoria, 1,028 con memoria) | `balance_gain` usa il cambio misurato sullo stesso chip (1,068 → 1,028) |
| M5 | MEDIO | "danno le stesse righe" falso per `read_reports` | secondo modo esteso |
| M6 | MEDIO | L'idea 2 è già scritta due volte nel repository (`PROGETTO-scambio.md` r. 67 e `scambio-pcim/gstack/01-plan-eng-review-giro1.md` r. 72, che ne dà il costo: una lettura per mittente) e il riassunto non lo diceva; per l'idea 1 va citata la lezione di `divisione-urgenti` ("il caso pesa quanto l'idea") | scritto nel riassunto e nei paragrafi |
| L1 | BASSO | 520.295 nella riga 4; ultimi invii di quella corsa 597-717 | corretto |
| L2 | BASSO | manca il +5 nell'ultimo dato permesso | corretto |
| L3 | BASSO | il banco conta 531 cicli, non 533 | scritto |
| L4 | BASSO | la corsa a 1.386 non è una misura indipendente: i calendari sono gli stessi della corsa a 1.919, cambia solo il conto del periodo | scritto |
| L5 | BASSO | "istruzioni vere": il peso è una stima | titolo cambiato |
| L6 | BASSO | segnaposto rimasto | tolto |

**Dopo questo giro:** fatta la corsa di controllo a 5 stadi con la divisione di oggi (M2): 2.890 contro 2.622 con lo scambio, 2.322 contro 2.266 di solo calcolo. Foglio riscritto; le correzioni tornano a un revisore nuovo nel giro 2.
