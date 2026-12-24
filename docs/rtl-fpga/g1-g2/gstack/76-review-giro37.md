# G1, giro 37: revisione gstack (`review`, full, `--all-specialists`)

## Cosa ha verificato / cosa NON ha verificato

- Verificato (MISURATO, Verilator 5.054, sul commit `91d4c8fc`): i difetti qui sotto, ognuno con chip, banco e uscita del chip e
  del guscio. I casi sono ora in `lab/rtl-fpga/g1-g2/cases/round37/`.
- NON verificato dagli specialisti: `prova_vecchio.sh` intera, `rifai_g12.sh`, PicoRV32. Girano su GitHub Actions: l'esito è in
  `lab/rtl-fpga/g1-g2/RISULTATI.md`, "Rifatto da zero".

## Skill e modo

- gstack 1.111.7.0 (commit `c2a5f2a`), skill `review`, modo full con `--all-specialists`, 4 istanze di Claude separate
  (direttive; albero, uscite e chip veri; prove; manutenzione, sicurezza e tempi). `design` non si applica.
- Codex non c'è: il revisore esterno è un'altra istanza di Claude, con solo i file e la domanda (`77-revisore-esterno-giro37.md`).

## Rilievi (doppioni uniti, anche con il revisore esterno)

| Voto | Difetto | Caso | Nato | Esito |
| --- | --- | --- | --- | --- |
| MEDIO | `` `line `` nel package copiato spezza un operatore o un nome fatto da una macro | `operator_macro`, `name_macro_package` | giro 36 | corretto |
| MEDIO | macro costanti con stringhe uguali per valore e diverse nei bit (`\000`, `\"`, numero e stringa) | `string_value_*` | giro 35 | corretto: confronto anche sui bit |
| MEDIO | il commento `// synopsys full_case` si perde nel package | `case_comment` | giro 35 | corretto |
| MEDIO | elementi senza corpo di un package contati male | `package_functions`, `package_prototypes` | giro 36 | corretto |
| MEDIO | tre header che si includono fra loro: lavoro esponenziale; chip veri a 150-200 s | `headers_three` | giro 36 | corretto: 7-17 s |
| MEDIO | con `-Wall` avvisi che il chip non dà | `wall_package` | prima | corretto |
| MEDIO | `prova_casi.sh`: `error_in_package` non poteva passare (il chip finisce con 1) | `error_in_package` | giro 36 | corretto: chip e guscio devono finire con lo stesso codice |
| MEDIO | costante da un filo di un sotto-modulo con `-O0`, al tempo 0 | chip `ready 0`, guscio `ready 1` | prima | limite scritto (corsa per lo standard) |
| BASSO | tre righe di `cases/lettore_safe.txt` che non erano senza effetto; righe doppie o vecchie nei documenti; un argomento non usato in `fuzz_env.py` | letture | misto | corretti |
| BASSO | nomi e tipi che fermano il convertitore della fase 1; linguaggio vecchio; ordine delle righe di due monitor | corse | prima | limiti scritti |

Esito: **PULITO** (0 CRITICO, 0 ALTO).

La prova a caso su GitHub Actions ha poi trovato un difetto che nessun revisore aveva visto: `genera.py` si fermava su un chip con uno `specparam` (nato nel giro 36,
MEDIO: una fermata senza motivo). Corretto, caso `specparam`.
