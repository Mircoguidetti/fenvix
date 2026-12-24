# G1, giro 33: revisione gstack (`review`, full, `--all-specialists`)

## Cosa ha verificato / cosa NON ha verificato

- Verificato (MISURATO, Verilator 5.054, sul commit `e92900a8`): i difetti qui sotto, ognuno con chip, banco e uscita del
  chip e del guscio (`run_case.sh`).
- NON verificato: nessuno specialista ha rifatto `prova_vecchio.sh`, `rifai_g12.sh` o PicoRV32.

## Skill e modo

- gstack 1.111.7.0 (commit `c2a5f2a`), skill `review`, modo full con `--all-specialists`, 4 istanze di Claude separate
  come nel giro 32. `design` non si applica.
- Codex non c'è: il revisore esterno è un'altra istanza di Claude, con solo i file e la domanda
  (`68-revisore-esterno-giro33.md`).

## Rilievi (doppioni fra gli specialisti e con il revisore esterno uniti)

| Voto | Difetto | Prova | Esito |
| --- | --- | --- | --- |
| ALTO | parametro senza tipo, con un'espressione come valore di serie, cambiato con lo stesso numero in un'altra larghezza o segno: accettato in silenzio | `OFFSET = -3`, banco con -3 a 8 bit: chip `q 258`, guscio `q 2` | corretto, `chip/parameter_width.v` |
| ALTO per uno, MEDIO per gli altri | ordine in cui partono le istanze legate diverso dal chip | chip `a1 f1 a0 f0`, guscio in un altro ordine | difeso: IEEE 1800-2017 4.7 non lo fissa, e il chip da solo lo cambia con `-fno-inline`; limite scritto, contato a parte dalla prova a caso |
| ALTO/MEDIO | rami di un `generate if` con lo stesso nome o senza nome: copia dell'albero buttata via in silenzio, il `bind` non mette niente | chip `mon tb.dut.st[1].g.u.mm`, guscio nessuna riga | corretto, `chip/same_block_names.sv` |
| MEDIO | cambio al tempo 0 di un'uscita con il primo valore in un `initial` non visto dal banco | `always @(posedge ready)`: chip `edges 2`, guscio `edges 1` | corretto, `chip/initial_outputs.v` |
| MEDIO | avviso SIMILARNAME con `-Wall` (porte `q` e `Q`) | `wall`, `pinup` | corretto, controllo `-Wall` in `prova_vecchio.sh` |
| MEDIO | nomi di una netlist con un buco (`u[0]`, `u[2]`) presi per un array | `i2` | corretto, `chip/netlist_names.v` |
| BASSO | fermate senza `FNX_GUSCIO` nel messaggio; fermata in più senza `--top-module`; `kill` lascia vivo il processo del confronto; `ValueError` con nomi con escape; frasi false in RISULTATI.md; arresti mai provati; descrizioni vecchie nel codice; PicoRV32 su GitHub Actions senza clang e con l'errore nascosto; sezione dei risultati di `fuzz_scope.py` mancante | lettura e corse | corretti o scritti fra i limiti (`RISULTATI.md`, "Giro 33") |

Esito: **NON PULITO** (0 CRITICO, 2 ALTO dopo aver difeso l'ordine, 4 MEDIO, BASSI).
