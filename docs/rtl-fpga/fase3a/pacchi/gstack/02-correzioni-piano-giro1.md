# Correzioni del piano dopo il giro 1 (22/12/2026)

Giro 1 sul piano: **NON PULITO** per tutti e due. `01c-plan-eng-review.md` (gstack `plan-eng-review`): 1 ALTO, 4
MEDI, 1 BASSO. `01b-revisore-esterno-piano.md` (revisore esterno): 1 ALTO, 2 MEDI, 1 BASSO.

## Cosa ha verificato / cosa NON ha verificato

- Verificato: le correzioni sono scritte in `PIANO-PACCHI.md`; i numeri citati (400 su 400, 0 contatori esclusi
  sul 64 core, 22 giri di A2) sono dei revisori, rifatti da loro con prototipi; io non li ho rieseguiti.
- NON verificato: niente codice nuovo ancora; le correzioni si provano con le prove del piano.

| Rilievo | Voto | Correzione nel piano |
| --- | --- | --- |
| 01b R1, 01c R1: la compilazione si ferma quando un contatore entra nell'indirizzo di una lettura anticipata | ALTO | passo 2: quei contatori non si impacchettano; caso fatto apposta nella prova 3; piano B nuovo |
| 01b R2, 01c R3: "ogni registro nuovo in una sola FPGA" è sempre vero | MEDIO | prova 3: FPGA padrona di ogni registro nel `doc` uguale a quella di `d0` di tutti i suoi contatori, e tutto il resto come `d0`; mutante "`dove` ignorato" |
| 01b R3, 01c R2: `uguali.py` raggruppa per bus | MEDIO | `uguali.py` esteso con FPGA per nome da `d0` ed esclusi; senza argomenti resta com'è |
| 01c R4: la `fissa` parziale non esiste | MEDIO | tolta dal piano B |
| 01c R5: stima delle revisioni troppo bassa | MEDIO | 6 ore, totale 13,5 |
| 01b R4, 01c R6: `divisione` come oggetto già fatto | BASSO | passo 3: ramo per l'oggetto con controllo dell'impronta su `g0` |
| 01c aperto: `fissa_per` in un modulo comune rompe `prova_misura.py` | — | resta in `misura.py`, importata da lì |
