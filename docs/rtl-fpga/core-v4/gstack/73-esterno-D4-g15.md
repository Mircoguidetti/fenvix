# Confronto D4, giro 15: revisore esterno (23/12/2026)

**Esito: PULITO.** 0 CRITICI, 0 ALTI, 1 MEDIO, 1 BASSO. Altra istanza di Claude, nuova, con solo i file e la domanda, su `0ea9836b`. Questo file riassume il suo rapporto: voti e prove sono i suoi.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: formule riscritte, 43 casi uguali, dati, fonti, tabelle, ISA 4.1.
- NON verificato: compilazioni, RTL, giorni, area e clock.

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| M1 | come B3 di `71`: con un ordine che allunga molto il programma R può uscire 0,928 invece di 1,038 (2,3 % dei casi simulati) | si riscelgono dopo la misura, finché vince un ordine misurato |
| B1 | come B2 di `71` | una alla volta |
