# Codice del core v4, giro 3: gstack `review` (22/12/2026)

**Esito: PULITO.** 0 CRITICI, 0 ALTI, 1 MEDIO, 4 BASSI. Skill gstack 1.113.1.0, "full review" con `--all-specialists`, fatta da un'istanza
di Claude separata su tutto `lab/rtl-fpga/core-v4/` a `e4127753`. Questo file riassume il suo rapporto: voti e prove sono i suoi.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: letto tutto (di `denso4.py` 130 righe); misure mai provate, 0 differenze: 3 × 1 con tabelle non potenze di 2 (749 programmi,
  20.206 Vcycle), 6 × 6 con core senza memoria oltre il 31, 3.438 programmi pieni di `XSEND`, VCPL 65.535 con tutto oltre il ciclo 32.768;
  PicoRV32 700 Vcycle, Rocket 40; modello C++ contro Python 5.757 Vcycle. Rilievi del giro 2 rifatti: corretti.
- NON verificato: Vivado, area, frequenza, shell; prove e guasti interi; il firmware completo.
- **Nessun programma valido che l'RTL sbagli, nessun blocco.**

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| M1 MEDIO | il conto dello scambio non guarda la fermata: 2 × 2, 30 + 30: X 102 invece di 279, 9 pause in 20 Vcycle | come 15-M1 |
| B1 | nessuna prova ha raccolta e agenda in un periodo lungo: `quando` a 11 bit non si vede | `limite_lungo` (VCPL 65.535), `limite_agenda`; guasti nuovi |
| B2 | XF = 1 accettato, valori sbagliati | rifiutato dal caricatore e dalla costruzione |
| B3 | il banco conta male le code con XF ≤ 128 | puntatori letti con la loro larghezza |
| B4 | DP manca nella descrizione del registro 20 | aggiunto |
