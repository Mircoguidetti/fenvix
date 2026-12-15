# gstack plan-eng-review: correzioni dopo il revisore esterno, giro 3

- Skill: gstack `plan-eng-review`, bersaglio: H1 e H5 di `PROGETTO-fase1.md`. Decisioni "deciso da Claude, da rivedere".
- Revisore giro 3: **NON PULITO**, 0 CRITICO, 1 ALTO, 1 MEDIO.

## Difesa prima di accettare

| Rilievo | Voto | Difesa cercata | Esito |
|---|---|---|---|
| ALTO-1 latenza di lettura | ALTO | il riferimento del confronto è il Verilog di firtool eseguito da Verilator, non la semantica astratta di `seq.firmem` (dove il dato con abilitazione bassa non è definito): quindi vince il Verilog. Il revisore lo ha mostrato con Verilator (`rd=ab` nel ciclo della scrittura, `rd=00` con abilitazione bassa) | accettato (I1) |
| MEDIO-1 nomi delle memorie | MEDIO | rifatto: circt-verilog chiama la memoria `mem`, ma la posizione nel sorgente (`t.v`:2:13) dà `m` | accettato (I2), con la posizione come mappa |

## Sezioni 1-4

- Architettura: la semantica delle memorie segue chi fa da riferimento (il Verilog che Verilator esegue). Seconda
  forma considerata: definire noi la semantica e forzare firtool con opzioni; scartata perché il dato con abilitazione
  bassa è X nel Verilog e diventa 0 solo per `--x-assign 0`: seguire il Verilog è l'unica scelta verificabile.
- Qualità: i registri interni del convertitore portano la parola `interno` nel file: niente nomi inventati nel confronto.
- Test: memoria con latenza 1 e 2, lettura e scrittura stesso indirizzo nello stesso ciclo, abilitazione bassa;
  mappa dei nomi delle memorie sulle due strade.
- Prestazioni: nessun cambio.

## Completion summary

Scope accepted as-is. 2 correzioni (I1, I2) e 2 note del revisore aggiunte (`--hw-flatten-modules` dopo firtool;
ordine degli operandi di `hw.array_create`). Unresolved: 0. Le correzioni vanno al revisore giro 4.
