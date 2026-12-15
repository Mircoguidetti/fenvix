# gstack plan-eng-review: correzioni dopo il revisore esterno, giro 2

- Skill: gstack `plan-eng-review`, bersaglio: sezione S3b di `PROGETTO-fase1.md`. Decisioni "deciso da Claude, da
  rivedere".
- Revisore giro 2: **NON PULITO**, 0 CRITICO, 1 ALTO, 3 MEDIO, 0 BASSO, più 2 punti non provati (indici fuori
  intervallo, denominatore della copertura).

## Difesa prima di accettare

| Rilievo | Voto | Difesa cercata | Esito |
|---|---|---|---|
| R1 `seq.firmem` non gestito | ALTO | la mia prova `ix.v` (scrittura senza condizione) dava `hw.array`; con `if (we)` circt-verilog dà `seq.firmem` (file del revisore `t2.v`), e firtool lo dà sempre (`G.fir`, rifatto da me con `firtool --ir-hw`) | accettato |
| R2 array impacchettati di firtool | MEDIO | rifatto: con `--lowering-options=disallowPackedArrays` e `--ir-hw` resta `hw.array_create` + `array_get`, niente `bitcast` | accettato, con la strada firtool --ir-hw |
| R3 assert/printf lasciano `llhd.process` | MEDIO | rifatto: con `firtool --ir-hw` non c'è nessun `llhd`; assert e printf sono `sv.*` senza risultati (`H.fir`) | superato cambiando strada per Chisel (H2) + regola H3 |
| R4 crescita 2^k − 1 delle scritture | MEDIO | conto del revisore corretto per la regola scritta | accettato |
| Indici fuori intervallo | non provato | caso reale non trovato, ma si definisce e si prova | H6 |
| Denominatore copertura | non provato | ambiguo davvero | H5 |

## Sezione 1. Architettura

Due forme per i chip in Chisel: (A) FIRRTL → firtool `--ir-hw` → convertitore; (B) FIRRTL → firtool → Verilog →
circt-verilog → convertitore. Scelta A: una lettura in meno, niente processi llhd, assert già separate; B passa due
volte da un formato testuale e riporta i problemi R3. Il convertitore ha due ingressi (strada Verilog e strada firtool)
ma una sola uscita (FNX-IR) e una sola tabella di operazioni.

## Sezione 2. Qualità

H3 scarta operazioni: rischio di scartare qualcosa che conta. Rimedio già in H3: si scarta solo ciò che non ha
risultati usati; rapporto con i conteggi.

## Sezione 3. Test

Nuovi test: `seq.firmem` con latenza 0 e 1, con e senza maschera, con abilitazione di lettura; scrittura e lettura
nello stesso ciclo; array_create; assert/printf scartati; indice fuori intervallo; quattro corsie di byte (conteggio
scritture = 4, non 15).

## Sezione 4. Prestazioni

H4 rende lineare la lista delle scritture.

## Completion summary

Scope accepted as-is. 6 correzioni (H1-H6), tutte accettate. Unresolved: 0. Le correzioni vanno al revisore giro 3.
