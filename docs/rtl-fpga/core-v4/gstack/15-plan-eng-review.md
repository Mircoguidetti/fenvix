# Progetto del core v4, giro 6: gstack `plan-eng-review` (22/12/2026)

**Esito: PULITO.** 0 CRITICI, 0 ALTI, 1 MEDIO, 2 BASSI. Skill gstack 1.113.1.0, fatta da un'istanza di Claude separata, a `e4127753`.
Questo file riassume il suo rapporto: voti, prove e correzioni sono le sue.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: progetto, contratto, moduli RTL, caricatore, prove e banco; conti rifatti; rilievi del giro 5 tutti corretti tranne il conto
  dello scambio, corretto a metà (M1).
- NON verificato: area, frequenza, shell, realismo dei giorni; i numeri con la sola fonte in `gstack/`; le corse intere. Gli script di
  servizio della skill, le righe `REALITY` e la ricerca web non sono stati lanciati.

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| M1 MEDIO | il conto dello scambio guarda solo i lotti di stato, ma ISA §5.4 usa lo stesso X per la fermata. Toro 4 × 3, 40 + 40 `XSEND`: X calcolato 158, vero 1.025; 6 pause in 12 Vcycle | conta anche la fermata; quattro forme nuove con la fermata nella prova `scambio` |
| B1 | consegna con più passi del periodo: 1.152 passi con VCPL 1.000 danno scambio 3.011 contro 1.322 calcolato | il caricatore avvisa e il conto rifiuta di dare un X |
| B2 | due Vcycle nel modello Python non vedono una violazione che viene dopo (esempi al Vcycle 3 e 4); `caso_rifiuti` li saltava | limite scritto; 20 Vcycle sui chip veri; `caso_rifiuti` ci passa |
