# G1, giro 34: revisione gstack (`review`, full, `--all-specialists`)

## Cosa ha verificato / cosa NON ha verificato

- Verificato (MISURATO, Verilator 5.054, sul commit `0197ab0e`): i difetti qui sotto, ognuno con chip, banco e uscita del
  chip e del guscio (`run_case.sh`); circa 100 forme di `bind`, 682 combinazioni di valore di serie e valore dato dal
  banco per i parametri, i semi 9100-9105 di `fuzz_scope.py` (tutti uguali).
- NON verificato: nessuno specialista ha rifatto `prova_vecchio.sh`, `rifai_g12.sh` o PicoRV32.

## Skill e modo

- gstack 1.111.7.0 (commit `c2a5f2a`), skill `review`, modo full con `--all-specialists`, 4 istanze di Claude separate
  come nei giri 32 e 33. `design` non si applica.
- Codex non c'è: il revisore esterno è un'altra istanza di Claude, con solo i file e la domanda
  (`70-revisore-esterno-giro34.md`: 0 CRITICO, 2 ALTO, 2 MEDIO, 3 BASSO).

## Rilievi (doppioni fra gli specialisti e con il revisore esterno uniti)

| Voto | Difetto | Prova | Esito |
| --- | --- | --- | --- |
| ALTO | uscita costante (`assign ready = 1'b1`) a 0 al tempo 0, con un cambio che il chip non ha (nato dal giro 33) | banco che legge al tempo 0: chip 1, guscio 0 | corretto cambiando metodo: il tempo 0 si misura; `chip/time_zero.sv` |
| ALTO (esterno, vecchio) | un file prima del chip include il suo header e cambia una macro | `TIMEOUT` 200 e 10: chip `cnt 10`, guscio `cnt 200` | corretto, `chip/header_macros/` |
| MEDIO | due guardie definite insieme a mano: nessuna delle due da sola mostra che manca `DW` | chip `DW 4`, guscio `DW 8` | corretto, stessa cartella |
| MEDIO | cambio al tempo 0 non visto attraverso `always_comb`, `always @*`, un sotto-modulo; cambio in più con dichiarazione e `initial` uguali o ramo non preso | 97 casi di cinque revisori | corretto con la misura |
| MEDIO | `always @*` che non legge niente: nel chip non parte mai | chip `mode 0`, guscio `mode 6` | `genera.py` si ferma, `chip/stops/comb_constant.v` |
| MEDIO | nomi di una netlist che non sono un array regolare fermano `genera.py` (in parte nato dal giro 33) | `\t_reg[0]` e `\t_reg[1]` di due celle | corretto, `chip/netlist_cells.v` |
| MEDIO | `parameter signed OFFSET = 8'hFD` cambiato con -3: accettato in silenzio; `'0`, `'1`, `(5)`, `+5` fermati senza motivo | combinazioni in `ov.py` | corretto, `chip/parameter_text.sv` |
| BASSO | SIGHUP lascia il processo del confronto; istanza legata con il nome di una parola del modulo; commenti e frasi vecchi; sezione e righe che mancano in RISULTATI.md; `suite vecchio` tolta dalle prove su GitHub Actions senza un motivo scritto; arresti mai provati | lettura e corse | corretti o scritti fra i limiti (`RISULTATI.md`, "Giro 34") |

Esito: **NON PULITO** (0 CRITICO, 2 ALTO, 5 MEDIO, BASSI). Dei 97 casi sul tempo 0 rifatti con il codice corretto nessuno ha
un valore diverso in silenzio, a parte la corsa fra due `initial` scritta fra i limiti.
