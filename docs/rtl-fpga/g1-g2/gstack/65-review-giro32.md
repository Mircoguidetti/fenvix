# G1, giro 32: revisione gstack (`review`, full, `--all-specialists`)

## Cosa ha verificato / cosa NON ha verificato

- Verificato (MISURATO, Verilator 5.054, sul commit `f6bfb531`): i difetti qui sotto, ognuno con chip, banco e uscita
  del chip e del guscio (`run_case.sh`).
- NON verificato: nessuno specialista ha rifatto `prova_vecchio.sh`, `rifai_g12.sh` o PicoRV32 (corsi a parte:
  `rifai_g12.sh` esito 0, 9 passi su 9, 1.927 s).

## Skill e modo

- gstack 1.111.7.0 (commit `c2a5f2a`), skill `review`, modo full con `--all-specialists`. Specialisti lanciati come 4
  istanze di Claude separate: testing; state-machines, reliability e controllo dei casi limite; api-contract,
  data-migration e passo trasversale; security, performance, maintainability e simplification. `design` non si applica.
- La skill non ha Codex (non installato). Il revisore esterno è un'altra istanza di Claude, con solo i file e la
  domanda: `66-revisore-esterno-giro32.md`.

## Rilievi (doppioni fra gli specialisti e con il revisore esterno uniti)

| Voto | Chi | Difetto | Prova |
| --- | --- | --- | --- |
| ALTO | api-contract, reliability (e esterno) | un segnale con lo stesso nome di un'istanza di un altro modulo resta senza segnaposto: un `bind` legge 0 | esterno `n1`: chip `mon count 5 10 15`, guscio `0 0 0` |
| ALTO | testing, state-machines, api-contract (e esterno) | un parametro del chip in cima perde intervallo, dimensioni e "senza segno" (`dut.TAB[1]`, `MSK[7]`, `P > -1`): il banco legge altri valori; con una struct impacchettata il guscio non si costruisce, senza un nome | `lut` con `parameter logic [3:0][7:0]` letto da uno scoreboard: chip giusto, guscio no |
| MEDIO (ALTO per uno) | tutti | nomi senza segnaposto: il secondo nome di un `localparam type a, b`, i valori di un `localparam type e = enum {...}`, il tipo array di un enum, una funzione che rende un tipo di un package | `$bits(cnt_t)` chip 4, guscio 1 |
| MEDIO | state-machines | ordine delle istanze legate quando un sotto-modulo ha più versioni elaborate (larghezze diverse) | chip `u_tx u_rx u_ctl`, guscio in un altro ordine |
| MEDIO | state-machines | un nome con escape che contiene `//` nasconde un `import` sulla stessa riga | chip `mon x 9`, guscio `mon x 0` |
| MEDIO | api-contract (e esterno) | parametro senza tipo cambiato dal banco con lo stesso valore ma reale (`#(.K(2.0))`): `K / 4` nel chip dà 0,5 | chip `q 10`, guscio `q 9` |
| BASSO | maintainability | un parametro di tipo con una struct o un enum scritti lì: il guscio non si costruisce mai | `e2`, `e4` |
| BASSO | testing, maintainability | un `localparam` stringa, una funzione `static` con un `real` o una classe fanno morire `genera.py` senza un suo messaggio | `r2`, `p2` |
| BASSO | maintainability | un letterale o un tipo che comincia con `FNX_` non fermava `genera.py` | `n` |
| BASSO | reliability | `if (1) import p::X;` preso per un `import` del modulo; un chip Verilog 2001 con un segnale `import` fermato senza motivo; ciclo con `if (i == 0) ... else` senza copia dell'albero | `kw2`, `loop` |
| BASSO | testing | `fuzz_scope.py` passa anche se `genera.py` si ferma su tutti i chip meno uno, e la sua forma "un'istanza sola" non è mai valida in Verilator; RISULTATI dice 26 forme, sono 27 | lettura e corsa |

Esito: **NON PULITO** (0 CRITICO, 2 ALTO, 4 MEDIO, 5 BASSO). È lo stesso tipo di difetto dei giri 30 e 31 (nomi del chip
visti dal banco), quindi per la regola di Mirco si cambia metodo: `RISULTATI.md`, "Giro 32".
