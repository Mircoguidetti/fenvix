# G1, giro 38: revisione gstack (`review`, full, `--all-specialists`) delle correzioni del giro 37

## Cosa ha verificato / cosa NON ha verificato

- Verificato (MISURATO, Verilator 5.054, sul commit `8737e260`): i difetti qui sotto, ognuno con chip, banco e uscite, o con una modifica sbagliata messa apposta nel
  codice (13 modifiche: le prove del giro 37 le prendono tutte; due righe di `genera.py` non hanno una prova che le protegga). Anche 5 moduli pubblici
  (`uart_rx`, `uart_tx`, `axis_register`, `i2c_master`: righe uguali; `sha256_core`: si ferma il convertitore) e un chip con 17 uscite al tempo 0 con 12 gruppi di opzioni.
- NON verificato dagli specialisti: tutti i 99 casi insieme, `prova_vecchio.sh`, `rifai_g12.sh`, PicoRV32, cocotb, un compilatore C++ con i messaggi in un'altra lingua.

## Skill e modo

- gstack 1.111.7.0 (commit `c2a5f2a`), skill `review`, modo full con `--all-specialists`, 3 istanze di Claude separate (direttive; `genera.py`, chip veri, tempi e sicurezza;
  prove e documenti). `design` non si applica. Codex non c'è: il revisore esterno è un'altra istanza di Claude (`79-revisore-esterno-giro38.md`).

## Rilievi (doppioni uniti, anche con il revisore esterno)

| Voto | Difetto | Caso | Nato | Esito |
| --- | --- | --- | --- | --- |
| MEDIO | `genera.py` si ferma se un `ifdef` cambia solo una direttiva o un commento `lint_off` | `lint_in_ifdef`, `timescale_guard_alone` | giro 37 | corretto |
| MEDIO | `genera.py` si ferma con una macro costante con `__FILE__`, o che è un elenco con una stringa | `file_macro*`, `list_*` | giro 37 | corretto: si confrontano i bit del testo |
| MEDIO | un'espressione regolare che non finisce mai | `constant_and_name` | giro 37 | corretto |
| MEDIO | un commento per Verilator dopo `endpackage` ferma `genera.py` | `comment_after_package` | prima | corretto |
| MEDIO (esterno) | `\000` in una macro non costante: valori diversi in silenzio | `bits_of_text_other` | prima | corretto |
| BASSO | numero reale e operatore con una macro vuota, in un package | `real_from_macro`, `empty_macro_in_operator` | giro 37 | corretti |
| BASSO | `prova_lettore.py` accetta `missed` per ogni riga dell'elenco; tre frasi non vere nei documenti | letture e corse | giro 37 | corretti |
| BASSO | un commento sopra la guardia fa rileggere l'header; due righe di `genera.py` senza una prova (`UNUSEDSIGNAL`, una cartella per misura) | corse | giro 37 | scritti, senza valori sbagliati |

Esito: **PULITO** (0 CRITICO, 0 ALTO).
