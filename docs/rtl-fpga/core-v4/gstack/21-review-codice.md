# Codice del core v4, giro 4: gstack `review` (22/12/2026)

**Esito: PULITO.** 0 CRITICI, 0 ALTI, 1 MEDIO, 3 BASSI. Skill gstack 1.113.1.0, "full review" con `--all-specialists`, fatta da un'istanza
di Claude separata su tutto `lab/rtl-fpga/core-v4/` a `1f29acde`. Questo file riassume il suo rapporto: voti e prove sono i suoi.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: diff, RTL e caricatore per intero; 235 casi `XSEND` a caso, circa 1.850 programmi di un suo generatore (1-3 FPGA, stato, uscite e
  fermata insieme), una misura mai provata (5 × 1, DT 3, XF 128): 0 errori; rilievi del giro 3 corretti, tranne un guasto (M1).
- NON verificato: Vivado, area, frequenza, shell; prove, guasti e chip interi; `denso4.py` e `motore4.cpp` non riletti riga per riga.
- **Nessun programma valido che l'RTL sbagli, nessun blocco.**

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| M1 MEDIO | `limite_agenda` non vede l'agenda a 10 bit: con la scadenza a 1.324 il guasto passa tutte le 170 prove, con 1.030 è preso | scadenza a 1.030; l'altro guasto (confronto a 10 bit) non cambia mai i valori ed è fra i cambi equivalenti |
| B1 | "nessun X" detto anche quando un X c'è (16 lotti da 32 parole, VCPL 562: 0 pause) | come 19-B2 |
| B2 | "raccolta: vuota con un passo in viaggio" non è preso; con DT = 12 sì | prova `limite_ritorno` |
| B3 | `risultati/prove4.json` vecchio | rifatto alla fine |
