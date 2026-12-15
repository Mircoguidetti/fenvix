# gstack plan-eng-review: correzioni dopo il revisore esterno, giro 4

- Skill: gstack `plan-eng-review`, bersaglio: H1, H3, H6 di `PROGETTO-fase1.md`. Decisioni "deciso da Claude, da rivedere".
- Revisore giro 4: **NON PULITO**, 0 CRITICO, 1 ALTO, 2 MEDIO.

## Difesa prima di accettare

| Rilievo | Voto | Difesa cercata | Esito |
|---|---|---|---|
| ALTO-1 porta lettura-scrittura | ALTO | rifatto: `firtool infm.fir` scrive `RW0_rdata = _RW0_ren_d0 & ~_RW0_rmode_d0 ? Memory[_RW0_raddr_d0] : 'bx` e scrive ogni byte con `RW0_en & RW0_wmask[k] & RW0_wmode`; fonte rocket-chip DCache.scala 70-75 | accettato (J1) |
| MEDIO-1 operazioni non trattate | MEDIO | `hw.wire`, `seq.from_clock`, modulo esterno `plusarg_reader`: reali in Rocket | accettato (J2) con regola generale "sconosciuto → errore" |
| MEDIO-2 indici fuori memoria | MEDIO | non si difende: l'informazione si perde in circt-verilog | accettato (J3): fuori supporto v0, con avviso |

## Sezione 1. Architettura: perché i giri trovano sempre un caso Rocket nuovo

Ogni giro ha trovato un costrutto di Rocket letto dal sorgente Scala. Forma A (seguita fin qui): descrivere nel progetto
ogni forma. Forma B (aggiunta ora): regola generale "sconosciuto → errore" + un test per ogni forma di porta contro il
Verilog di firtool. Scelta A+B: il progetto non può elencare tutto Rocket prima di generarlo; con B nessun caso non
previsto può dare un risultato sbagliato in silenzio, e il lavoro S8 (Rocket) aggiunge le forme che trova, ognuna con
il suo test e la sua revisione.

## Sezioni 2-4

- Qualità: J2 rende esplicita la regola che prima era implicita.
- Test: porta lettura-scrittura con maschera; modulo esterno scartato e non scartato; `hw.wire`.
- Prestazioni: nessun cambio.

## Completion summary

Scope accepted as-is. 3 correzioni (J1-J3). Unresolved: 0. Le correzioni vanno al revisore giro 5 (ultimo prima della
regola dei 5 giri di CLAUDE.md).
