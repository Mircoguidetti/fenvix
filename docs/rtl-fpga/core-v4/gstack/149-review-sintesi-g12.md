# Sintesi di prova, giro 12: gstack `review` completa, tutti gli specialisti (23/12/2026)

**Esito: PULITO** (0 CRITICI, 0 ALTI), 1 MEDIO, 2 BASSI. Nessun errore nel circuito. Istanza di Claude nuova, su `3763e9ae`. Questo file riassume il suo rapporto: voti e prove sono i suoi.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: circuito nuovo letto e seguito ciclo per ciclo; un banco suo con un errore a ogni periodo e 3.000 reset; banchi a caso del ponte e della porta con e senza guasti; i 45 guasti della CL e i 179 del core si applicano ancora.
- NON verificato: Vivado, 8 × 8, liste intere dei guasti, chip veri, comandi AWS.

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| M1 | `core_di` non si ferma su un registro di core sconosciuto se Yosys gli dà il file della sua libreria (vettori di registri): con `e_core` rinominato, il filo largo messo apposta non si vedeva. Il circuito di oggi è a posto | decide anche dal nome; una prova (`check_guard`) lo controlla a ogni lancio |
| B1 | avviso sull'host mancante con "v4" | come M2 di 148 |
| B2 | "quattro" fili | corretto |
