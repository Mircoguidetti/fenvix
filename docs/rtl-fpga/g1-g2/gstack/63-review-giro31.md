# G1, giro 31: revisione gstack (`review`, full, `--all-specialists`)

## Cosa ha verificato / cosa NON ha verificato

- Verificato (MISURATO, Verilator 5.054, sul commit `8271ccf7`): i difetti qui sotto, ognuno con chip, banco e uscita.
- NON verificato: il passo trasversale (`cross-cutting`) e il controllo dei casi limite della skill non sono partiti in
  questo giro: con un ALTO già provato il codice doveva cambiare, quindi si fanno nel giro 32 sul codice corretto.
  Nessuno specialista ha rifatto `prova_vecchio.sh` o `rifai_g12.sh` (li ho corsi io: esito 0 tutti e due).

## Skill e modo

- gstack 1.111.7.0 (commit `c2a5f2a`), skill `review`, modo full con `--all-specialists`, letti
  `sections/full-workflow.md` e `sections/review-army.md`. Specialisti lanciati come 4 istanze di Claude separate:
  testing; state-machines e reliability; api-contract e data-migration; security, performance, maintainability e
  simplification. `design` non si applica (nessuna interfaccia).
- La skill non ha Codex (non installato). Il revisore esterno è un'altra istanza di Claude, con solo i file e la
  domanda: `64-revisore-esterno-giro31.md`.

## Rilievi (doppioni con il revisore esterno uniti)

| Voto | Chi | Difetto | Prova |
| --- | --- | --- | --- |
| ALTO | api-contract (e esterno) | un `bind` del banco che usa un nome importato da un package (`STOP`, `LIMIT`) o il valore di un enum del modulo trova nel guscio un filo implicito a 0 | chip `mon: q 2 is_stop 1 limit 42`, guscio `is_stop 0 limit 0` |
| MEDIO | testing (e esterno) | copia dell'albero: array `[0:N]` e cicli che scendono scritti sempre `[alto:basso]` e in salita, le istanze del `bind` partono in un altro ordine | chip `r[3] r[2] r[1] r[0]` con `id 0..3`, guscio al contrario |
| BASSO | api-contract, state-machines | uscita con un enum a 2 stati lasciata a X con `--senza`: `output wire` di un tipo a 2 stati, il guscio non si costruisce mai (nato in questo giro) | `sz` con `--senza cb,cl` |
| BASSO | state-machines | `prova_vecchio.sh` in una cartella già usata può passare leggendo i log della corsa prima (`clock_glitch`) | simulazione `stale.sh` |
| BASSO | testing | mai provati: arresto su un parametro di tipo, su un nome `fnx_`, su un parametro stringa; parametro con segno letto dal banco; sotto-modulo con due versioni elaborate. Un parametro `real` fa abortire il confronto a caso (`vpiHexStrVal`, "Aborting...") senza un messaggio di `genera.py`, contro quello che dice RISULTATI.md | `cov.py`, `rr.v` |
| BASSO | maintainability | il programma che avvia Verilator alza anche il limite dello stack: chiamando `verilator_bin` da solo si perde | lettura di `bin/verilator` r. 268-294 |
| BASSO | maintainability | `run_case.sh` riusa un `libmotore.so` vecchio se il motore cambia | lettura |

Esito: **NON PULITO** (0 CRITICO, 1 ALTO, 1 MEDIO, 5 BASSO). Correzioni: `RISULTATI.md`, "Giro 31".
