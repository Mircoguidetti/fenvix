# G1, giro 35: revisione gstack (`review`, full, `--all-specialists`)

## Cosa ha verificato / cosa NON ha verificato

- Verificato (MISURATO, Verilator 5.054, sul commit `6f507447`): i difetti qui sotto, ognuno con chip, banco e uscita del
  chip e del guscio (`run_case.sh`). I casi delle macro sono ora in `lab/rtl-fpga/g1-g2/cases/round35/`.
- NON verificato: gli specialisti non hanno rifatto `prova_vecchio.sh`, `rifai_g12.sh` e PicoRV32 (li ha fatti girare
  GitHub Actions sullo stesso commit: 15 parti su 15 passate, corsa 51604123892).

## Skill e modo

- gstack 1.111.7.0 (commit `c2a5f2a`), skill `review`, modo full con `--all-specialists`, 4 istanze di Claude separate
  come nei giri 32-34. `design` non si applica.
- Codex non c'è: il revisore esterno è un'altra istanza di Claude, con solo i file e la domanda
  (`72-revisore-esterno-giro35.md`: 0 CRITICO, 1 ALTO, 1 MEDIO, 1 BASSO).

## Rilievi (doppioni fra gli specialisti e con il revisore esterno uniti)

| Voto | Difetto | Prova | Esito |
| --- | --- | --- | --- |
| ALTO | `timescale` in un header con la guardia, letto anche dal banco prima del chip: il chip salta l'header e il guscio no | `timescale_in_header`: chip `t 202 ... done 0`, guscio `t 202000 ... done 1` | corretto cambiando metodo (`docs/rtl-fpga/g1-g2/PIANO-direttive.md`) |
| ALTO (esterno) | un segnale con il nome base delle celle di una netlist (`count_reg` con `\count_reg[0]`) vale 0 in un `bind` | `netlist_base`: chip `mon cnt 4`, guscio `mon cnt 0` | corretto: il nome ferma il guscio ("as a GENBLOCK") |
| MEDIO | due chip con un modulo o un package dello stesso nome ma diverso: con i due gusci insieme nessuna fermata | `two_module`, `two_package`: chip `q 16 16`, gusci `q 16 28` | corretto: il segno contiene un'impronta del testo |
| MEDIO | fermate senza motivo: header letto anche dal banco con `undef`, header dentro un header, guardia scritta con `else` o dopo una direttiva o un commento, due chip con lo stesso header e valori diversi | `header_undef`, `header_in_header`, `guard_else`, `directive_before_guard`, `comment_before_guard`, `two_base`, `two_default`, `two_ifndef`; esterno `cfh` | corretto: ora le stesse righe del chip |
| MEDIO | celle `\ar[9]` accanto a un array `ar` in un modulo con due versioni; blocchi `\g[0]` e `g` | `chip/stops/netlist_versions.v`, `netlist_generate.v` | `genera.py` si ferma |
| MEDIO | un'uscita che cambia al tempo 0 solo da un valore a caso fermava `genera.py`; uscite costanti con `--public-flat-rw` diverse al tempo 0 | `tie_off` | corretto: `assign` come nel chip |
| BASSO | due registri con lo stesso nome dopo aver tolto la `\`; un segnale durante la misura del tempo 0 lasciava processi; la prova del segnale passava anche se la fase non era mai vista; `fuzz_env.py` contava come fermata un `genera.py` che si rompe; frasi vecchie | lettura e corse | corretti |

Esito: **NON PULITO** (0 CRITICO, 2 ALTO contando l'esterno, alcuni MEDI e BASSI). Il primo ALTO e quasi tutti i MEDI sono
dello stesso tipo dei giri 18-34 (il banco ha un altro stato del preprocessore): per la regola di Mirco si cambia metodo.
