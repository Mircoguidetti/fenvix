# Confronto D4, giro 14: revisore esterno (23/12/2026)

**Esito: PULITO.** 0 CRITICI, 0 ALTI, 1 MEDIO, 0 BASSI. Altra istanza di Claude, nuova, con solo i file e la domanda, su `0bfa472d`. Questo file riassume il suo rapporto: voti e prove sono i suoi.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: le tre strade riscritte da capo, 400 casi uguali, 2 misure RTL uguali, tabelle, fonti, ISA 4.1.
- NON verificato: compilazioni, 3 copie sull'RTL, area e clock, giorni.

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| M1 | i 1.699 cicli sono prudenti per il margine ma non per R: con i valori mandati entro il 20 % il comando può dire B (0,906) dove con la crescita vera direbbe v4 (0,95-1,02), e la carta non fa rimisurare | la misura si fa sempre; scritto in §2 |
