# gstack plan-eng-review: correzioni dopo il revisore esterno, giro 5

- Skill: gstack `plan-eng-review`, bersaglio: H1, F2, F7, S6 di `PROGETTO-fase1.md`. Decisioni "deciso da Claude, da rivedere".
- Revisore giro 5: **PULITO** (0 CRITICO, 0 ALTO), 4 MEDIO provati. Per CLAUDE.md i medi provati si correggono e la
  correzione ripassa da un revisore nuovo.

## Difesa prima di accettare

| Rilievo | Difesa cercata | Esito |
|---|---|---|
| M1 più porte di scrittura | il nostro riferimento è il Verilog di firtool: il revisore lo ha eseguito con Verilator (`q=aa`; `q_1=44 q_0=11`) | accettato (K1) |
| M2 `preset` | "init 0" era scritto per PicoRV32, che non ne ha; ma l'attributo esiste e senza regola darebbe un errore silenzioso nel convertitore (il confronto lo vede al ciclo 0) | accettato (K2) |
| M3 verso dell'indice su firtool | rifatto il ragionamento: la regola nasceva da `comb.sub` di circt-verilog, che firtool non mette | accettato (K3) |
| M4 divisione per zero | la forma protetta `b!=0 ? a/b : 0` calcola comunque la divisione in CIRCT | accettato (K4) |

## Sezioni 1-4

- Architettura: nessun cambio di forma; le regole seguono il riferimento (Verilog eseguito da Verilator).
- Qualità: K1 lega una regola a una versione di firtool: test obbligatorio a ogni cambio di versione.
- Test: due porte stesso indirizzo (con e senza maschera); `preset`; quattro versi d'intervallo; divisione per zero.
- Prestazioni: K1 fa una scrittura per corsia: più scritture, costo lineare nel numero di corsie.

## Completion summary

4 correzioni (K1-K4). Unresolved: 0. Le correzioni vanno a un revisore nuovo (giro 6, solo rilettura delle correzioni).
