# Registro delle decisioni passate da gstack (fasi 0, 1, 2 del simulatore FPGA)

Regola di Mirko (15/12/2026): ogni decisione ingegneristica passa da una skill di gstack prima di essere applicata.
Qui c'è ogni passaggio: skill, ora (UTC, da `gstack-skill-start`), bersaglio, esito, durata.
gstack: versione 1.111.7.0, commit `c2a5f2a` di github.com/garrytan/gstack, installato in `~/.claude/skills/gstack`,
non modificato. Revisore esterno: un'altra istanza di Claude con solo i file e la domanda (Codex non è installato).
Durate: MISURATE dagli orari di avvio delle skill e dalla durata riportata dal revisore.

| # | Ora | Skill | Bersaglio | Decisioni | Esito | Durata |
|---|---|---|---|---|---|---|
| 1 | 10:21 | plan-eng-review | `fase1/PROGETTO-fase1.md` (S1-S9) | D1 struttura; F1-F10 | 2 CRITICAL, 7 INFORMATIONAL, tutti accettati | 8 min + revisore 4,0 min |
| 2 | 10:29 | plan-eng-review | correzioni G1-G5 (giro 1) | G1-G5 | revisore giro 1: NON PULITO (1 ALTO, 3 MEDIO, 1 BASSO) | 6 min + revisore 4,4 min |
| 3 | 10:35 | plan-eng-review | correzioni H1-H6 (giro 2) | H1-H6 | revisore giro 2: NON PULITO (1 ALTO, 3 MEDIO) | 4 min + revisore 3,4 min |
| 4 | 10:38 | plan-eng-review | correzioni I1-I2 (giro 3) | I1-I2 | revisore giro 3: NON PULITO (1 ALTO, 1 MEDIO) | 5 min + revisore 4,0 min |
| 5 | 10:43 | plan-eng-review | correzioni J1-J3 (giro 4) | J1-J3 | revisore giro 4: NON PULITO (1 ALTO, 2 MEDIO); giro 5 in corso | - |

Rapporti completi: `docs/rtl-fpga/fase1/gstack/`.

Scelte fatte prima del registro e senza decisione ingegneristica nuova: lettura dei file, installazione di gstack,
download degli strumenti già scelti dal piano v3 (CIRCT, Verilator, KaHyPar) e prove per raccogliere i fatti (comandi
`--help`, conteggi). Le versioni e il modo di installarli sono la scelta S1, passata dal passaggio 1.
