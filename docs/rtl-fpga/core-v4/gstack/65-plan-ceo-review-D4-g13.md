# Confronto D4, giro 13: gstack `plan-ceo-review` (23/12/2026)

**Esito: PULITO.** 0 CRITICI, 0 ALTI, 2 MEDI, 2 BASSI. Skill gstack 1.113.1.0, istanza di Claude separata; sezione 11 saltata (nessuna interfaccia), voce esterna della skill non lanciata (c'è il revisore esterno, `67`), su `5bb9cbc8`. Questo file riassume il suo rapporto: voti e prove sono i suoi.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: `prova_casi.sh`, conti con un programma suo, procedura di §6, due misure sull'RTL con 3 copie: B 96 core da 1.107 a 1.715 cicli, v4 80 core al 60 % da 1.742 a 2.441 (52-54 % della crescita contata; 74 e 78 minuti).
- NON verificato: area e clock, giorni, q e d veri, lr10.

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| M1 | il passo 4 fa misurare lo scambio con 3 copie ma non dice come usarlo: il comando aggiunge comunque 1.699 cicli, quindi li conta due volte | il comando prende le due crescite misurate al posto dei 1.699 cicli; formula scritta (× 1,2 da 3 a 3,32 copie, sopra i 60 casi contati), sempre per le due strade; quattro casi di prova e tre ingressi sbagliati in più |
| M2 | la soglia 0,92 è troppo alta: con la crescita vera arriva all'obiettivo anche un margine di 0,88 | 0,85, che vale da 200 MHz in su |
| B1 | passo 2: "l'ordine che vince" può essere quello di B o quello della v4 | scritto: tutti e due |
| B2 | O8 è già approvata (D5) e costa 3-4 giorni, ma la carta la chiama solo "lavoro a parte" | costo e fonte scritti in §5 |
