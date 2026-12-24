# Revisore esterno, prova sui chip, seconda versione, giro 3 (24/12/2026)

**Esito: PULITO.** Critici 0, alti 0, medi 0, bassi 0.

## Cosa ha verificato / cosa NON ha verificato
**Verificato** (file letti, programmi rifatti senza scrivere):
- `campaign.py` e `campaign.awk` danno le stesse righe di `campaign.txt`. `calendar.py` dà le stesse righe di `calendar.txt`; `calendar.awk` dà gli stessi giorni per i passi C0-C5, C6 e P2.
- Tabella dei gruppi: 25, 150, 60 e 60. Medi 222, grandi 28 (20 fino al primo esame), banchi UVM 25, lista "altri 245".
- Nomi: 9 grandi con taglia + 22 da misurare = 31. Primi 25 = 3 + 11 + 7 + 4. I 22 del traduttore = 3 + 11 + 8, confrontati con la tabella di `PIANO-v1-due-lettori.md` §5.3.
- Date di tutti i passi, liscio e con intoppi: uguali al calendario e uguali nei tre file (06/01, 27/02, 06/03, 14/04, 21/04). 16 giorni liberi e 5 giorni oltre i 4 mesi: giusti.
- Percentuali: 5, 8, 22, 3, 1, 6, 37, 4 e quelle dell'esame e del cancello. Il "9 con il secondo esame" non è in `campaign.txt`: rifatto a parte, 8,9%.
- Correzioni: 18 chip e 12 giorni, 40 chip e 26 giorni.
- Euro: 246, 369, 591. Totale 1.752 + 75 + 19 + 110 + 2,30 + 246 = 2.204. Tetto 3.818,16 (`PIANO-v4.md`) + 75 + 19 + 110 + 5,10 + 591 = 4.618.
- Regola del reset, 90.408 circuiti con 1 sbagliato, obiettivo 15 su 22: uguali ai file di origine.

**NON verificato:**
- le fonti sul web e le taglie pubblicate dei chip;
- le celle dei 10 chip misurati (la misura non è nei file che ho letto);
- i circa 11.700 pezzi di chip della corsa 4 (non ho trovato il conto nella ricerca fatta);
- se le durate stimate sono realistiche: ho controllato solo che i conti tornino.

## Rilievi
Nessun errore serio provato. `PROVA-300-CHIP.md`, `TABELLA-DI-MARCIA.md` e `SINTESI.md` dicono la stessa cosa sulla tappa 7b.
