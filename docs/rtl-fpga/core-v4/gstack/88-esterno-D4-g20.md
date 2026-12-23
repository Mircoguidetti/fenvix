# Confronto D4, giro 20: revisore esterno (23/12/2026)

**Esito: PULITO.** 0 CRITICI, 0 ALTI, 0 MEDI, 1 BASSO. Altra istanza di Claude, nuova, con solo i file e la domanda, su `5b382533`. Questo file riassume il suo rapporto: voti e prove sono i suoi.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: conti rifatti da zero, 40.000 ingressi del comando uguali, dati, fonti, 2 misure RTL uguali, ISA 4.1, etichette.
- NON verificato: compilazioni, RTL con 2 e 3 copie, giorni, area e clock.

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| B1 | "tutti i programmi misurati" vogliono più di 256 registri: non i due senza tetto per lotto (93 e 201) | scritto: quelli con i valori divisi fra i core |
