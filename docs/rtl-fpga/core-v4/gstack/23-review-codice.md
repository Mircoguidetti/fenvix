# Codice del core v4, giro 5: gstack `review` (22/12/2026)

**Esito: PULITO.** 0 CRITICI, 0 ALTI, 0 MEDI, 1 BASSO. Skill gstack 1.113.1.0, "full review" con `--all-specialists`, fatta da un'istanza
di Claude separata su tutto `lab/rtl-fpga/core-v4/` a `070f3d6f`. Questo file riassume il suo rapporto: voti e prove sono i suoi.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: diff riga per riga; RTL della macchina, caricatore, prove e banco per intero; 359 programmi con semi nuovi (anche 3 × 3, L 5,
  DP 4, DT 2, CN 3, XF 128), 675 partenze sfasate di un suo generatore, 9 consegne al minimo del periodo: 0 errori; somme di `prove4.json`.
- NON verificato: Vivado, area, frequenza, shell; prove, guasti e chip interi; modello C++, `denso4.py` e `prove_modello.py` non riletti;
  di `guasti4.py` e `chip4.py` solo una parte.
- **Nessun programma valido con un valore sbagliato o un blocco.** I rilievi del giro 4 sono corretti (22-B1 tranne il caso qui sotto).

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| B1 | `scambio_massimo` non conta che una pausa dura almeno hmax cicli: su 12 × 8, con 4 o 5 lotti all'inizio, 1 pausa di 18 cicli nel secondo periodo; valori giusti | aggiunto max(1, hmax); tre casi su 12 × 8 nella prova "scambio", il primo provato: fallisce con il conto vecchio |
