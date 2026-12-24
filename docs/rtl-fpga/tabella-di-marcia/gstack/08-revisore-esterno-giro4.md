# Revisore esterno, giro 4: tabella di marcia (24/12/2026)

**Esito: PULITO.** 0 critici, 0 alti, 1 medio, 2 bassi. TM = `TABELLA-DI-MARCIA.md`, P4 = `PIANO-v4.md`.

## Controllato
- Rilanciati i tre programmi Python e i tre awk: uscite uguali ai file salvati, i due modi concordano. Date e clock di TM uguali; tabella UVM uguale tranne una cella (rilievo 2).
- Rifatti: 19,26 € e 25,68 € di Verilator; tre corse da 8 ore a 2,45× = 9,8 h, cioè +85 € di FPGA, circa 111 € con Verilator; orari 11:35/13:35 e 12:20/14:20 (`tetto.sh`: 1.055 e 1.100 min); costi delle fasi (P4 §7); voti dei giri 1-3 in TM §8.
- Rilievi di 06 (M1, M2, B1, B2, B3) e di 07 (1-5): corretti. **B4 di 06: resta nella tabella** (rilievo 2).
- **Non controllato:** prezzi AWS e quota (niente rete). Le durate restano stime.

## Rilievi

**1. MEDIO. I 110 € nuovi della prova UVM non sono nei totali.**
- TM r. 121: "178 € + circa 110 €, tetto 294 € più quelle ore". TM r. 127: totale 1.752 + 75 + 19, tetto "circa 3.912 €, senza le voci "da stimare"".
- 3.818 + 75 + 19 = 3.912: i 110 € non ci sono. E non sono esclusi in modo chiaro: ora hanno una stima, e in TM nessuna voce si chiama più "da stimare" (`grep`: solo r. 127).
- Correzione: "più circa 110 € per la prova UVM: circa 1.956 € stimati e 4.022 € di tetto (i 110 € sono una stima, non un tetto), senza P2 su AWS (tetto 12 €) e le voci "da vedere" e "da chiedere"".

**2. BASSO. Una cella della tabella UVM (§3) è arrotondata due volte.**
- Motore 5,5×, banco 50%, con pacchetti: TM dice "2,8-2,9×". Il valore è 2,7473, quindi 2,7 (2,75 in `uvm55.txt` è già arrotondato). TM §8 dice "corretti tutti".
- Correzione: "2,7-2,9×". Il "circa 2,8" di §1 può restare: è dentro l'intervallo.

**3. BASSO. Frase rotta nelle condizioni del 7,8-10,5× (§1).**
- "se lo scambio fra le 8 FPGA dura quanto stimato (2,7-6,4 µs) se passa la revisione il programma nuovo": manca la virgola, e due condizioni diverse sembrano una sola.
- Correzione: "(2,7-6,4 µs), se passa la revisione il programma nuovo...".
