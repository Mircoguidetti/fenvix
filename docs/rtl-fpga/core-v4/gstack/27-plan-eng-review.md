# Progetto del core v4, giro 9: gstack `plan-eng-review` (22/12/2026)

**Esito: PULITO.** 0 CRITICI, 0 ALTI, 0 MEDI, 1 BASSO. Skill gstack 1.113.1.0, fatta da un'istanza di Claude separata a `fd0221f2`.
Questo file riassume il suo rapporto: voti e prove sono i suoi.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: progetto, risultati, caricatore, RTL e modifiche; misura con A2 rifatta uguale (787 / 788 / 381); X = 3.150 basta anche con trasporto
  1.878; 292 programmi suoi, 0 pause dopo il primo periodo; rilievi del giro 8 tutti corretti.
- NON verificato: area, frequenza, shell, giorni; corse intere di prove, guasti e chip; `denso4.py`, `motore4.cpp`, `guasti4.py`.

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| B1 | `scambio_a2.py` non passa il suo programma dal modello Python del contratto (i numeri sono giusti: lui l'ha passato e va) | aggiunto; misura rifatta, stessi numeri |
| nota | numeri nuovi di `prove4.json` da riportare in `RISULTATI` | riportati da un programma |
