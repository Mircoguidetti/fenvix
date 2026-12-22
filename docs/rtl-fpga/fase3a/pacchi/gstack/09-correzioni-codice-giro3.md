# Correzioni dopo il giro 3 sul codice (22/12/2026)

Giro 3: **PULITO** per tutti e due.
- `08c-review-codice.md` (gstack `review`, full, `--all-specialists`): 3 BASSI.
- `08b-revisore-esterno-codice.md` (revisore esterno nuovo): 1 MEDIO e 1 BASSO.

Nessun programma sbagliato e nessuna fermata fuori dai casi descritti, nemmeno nei fuzz dei revisori (800 circuiti
in 08b).

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (eseguito):** `prova_pacchi.py 7` (prima si fermava, ora OK), `prova_pacchi.py 1000` e
  `mutanti_pacchi.py 150`, rifatti dopo le correzioni. Le uscite sono in `lab/rtl-fpga/fase3a/risultati/pacchi/`.
- **NON verificato:** `prova_c64.py` non è rifatto. `compila_pacchi.py` non cambia in questo giro.

| Rilievo | Voto | Correzione |
| --- | --- | --- |
| 08b M1: il generatore non fa mai contatori interni, zeri davanti, indici doppi o nomi fuori regola; 3 mutanti sfuggivano; il docstring diceva "nome fuori regola" | MEDIO | il generatore li fa (contatori interni circa 2 %, un nome strano nel 15 % dei bus); la prova chiede almeno un caso di ognuno; 3 mutanti aggiunti |
| 08b B1: alfa non provato | BASSO | un circuito su 7 con alfa 0,25 o 3, e d0 confrontata con `dividi_fpga(g0, F, alfa=alfa)`; mutante "alfa ignorato" |
| 08c B1: con N piccolo la prova si fermava su codice giusto (`prova_pacchi.py 7`) | BASSO | i controlli sui conti valgono solo da N 50 in su |
| 08c B2: il documento diceva "per ogni F" anche per bus divisi e catene | BASSO | riscritto: per F solo i registri nuovi, il resto sul totale |
| 08c B3: "tutti sulle prove" per il giro 2, ma 06b M1 era nel codice | BASSO | riscritto |
