# Progetto del core v4, giro 7: gstack `plan-eng-review` (22/12/2026)

**Esito: PULITO.** 0 CRITICI, 0 ALTI, 0 MEDI, 2 BASSI. Skill gstack 1.113.1.0, fatta da un'istanza di Claude separata, a `1f29acde`.
Questo file riassume il suo rapporto: voti, prove e correzioni sono le sue.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: progetto, contratto, RTL, caricatore e prove; 232 programmi "XSEND a caso" con semi nuovi; conti rifatti; rilievi del giro 6
  tutti corretti.
- NON verificato: area, frequenza, shell, giorni; i numeri con la sola fonte in `gstack/`; le corse intere. Non lanciati gli script di
  servizio della skill, le righe `REALITY` e la ricerca web.

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| B1 | con l'X calcolato ci può essere una pausa nel secondo periodo: una FPGA con 60 scadenze all'inizio parte in ritardo, e l'altra aspetta il suo lotto (1 pausa di 44-48 cicli per corsa) | il ritardo d'avvio è nel conto di X; prova `caso_sfasate` |
| B2 | "6 cicli per lotto, pause di continuo" non è vero fra 3 e 6 (64 lotti, VCPL 256-447: solo le pause d'avvio) | soglia a 3 cicli, avviso più debole fra 3 e 6 |
