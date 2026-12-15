# gstack plan-eng-review: correzione dopo il revisore esterno, giro 8

- Skill: gstack `plan-eng-review`, bersaglio: H1 (lettura a latenza 0) e G1 (letture su array intermedi).
  Decisioni "deciso da Claude, da rivedere".
- Revisore giro 8: **NON PULITO**, 1 ALTO (lettura a latenza 0 senza abilitazione; il confronto avrebbe visto la
  differenza, non è silenzioso) + 1 nota (regola esplicita per `array_get(mux(...))`). L1, J1, I1, K3, H5 confermati.

## Difesa

Il revisore ha eseguito con Verilator il Verilog di firtool: `ren=0` dà `00`. La regola H1 a latenza 0 non lo
copriva. Accettato (N1). La nota N2 rende esplicita una regola già implicita: accettata.

## Sezioni 1-4

Architettura: nessun cambio; ogni porta ora segue lo schema "dato = abilitazione ? memoria : 0" a tutte le latenze.
Test: lettura a latenza 0 con abilitazione bassa; scritture a byte in Verilog con letture sull'array intermedio.

## Completion summary

2 correzioni (N1, N2). Unresolved: 0. Va a un revisore nuovo (giro 9, rilettura).
