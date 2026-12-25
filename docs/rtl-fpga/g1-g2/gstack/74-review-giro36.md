# G1, giro 36: revisione gstack (`review`, full, `--all-specialists`)

## Cosa ha verificato / cosa NON ha verificato

- Verificato (MISURATO, Verilator 5.054, sul commit `a3d7fdda`): i difetti qui sotto, ognuno con chip, banco e uscita del
  chip e del guscio, o con una modifica sbagliata messa apposta nel codice. I casi sono ora in
  `lab/rtl-fpga/g1-g2/cases/round36/`.
- NON verificato: gli specialisti non hanno rifatto `prova_vecchio.sh`, `rifai_g12.sh` e PicoRV32. Cosa hanno dato quelle prove
  sul codice corretto si legge in `lab/rtl-fpga/g1-g2/RISULTATI.md`, "Rifatto da zero".

## Skill e modo

- gstack 1.111.7.0 (commit `c2a5f2a`), skill `review`, modo full con `--all-specialists`, 4 istanze di Claude separate
  (direttive; albero e uscite; prove; manutenzione, sicurezza e tempi). `design` non si applica.
- Codex non c'è: il revisore esterno è un'altra istanza di Claude, con solo i file e la domanda
  (`75-revisore-esterno-giro36.md`: 0 CRITICO, 0 ALTO, 5 MEDIO, 1 BASSO).

## Rilievi (doppioni uniti, anche con il revisore esterno)

| Voto | Difetto | Prova (chip, guscio) | Nato | Esito |
| --- | --- | --- | --- | --- |
| ALTO | macro del banco fatta con un'altra macro che il chip cambia dopo | `bench_macro`: `r 32 64 96 128`, `r 24 48 72 96` | giro 35 | corretto: ogni uso si confronta di nuovo dopo ogni `define` |
| ALTO (esterno: MEDIO) | macro con `__LINE__` o `__FILE__` in un package del chip | `line_in_package`: `ID_A 30`, `ID_A 100` | giro 35 | corretto: righe e file del chip nel package |
| MEDIO | macro con un nome con escape definita due volte nel chip | `escaped_twice`: `q 000d`, `q 0005` | giro 35 | corretto: un segno per ogni `define` |
| MEDIO | due moduli uguali tranne gli spazi in una stringa | `space_in_string`: `r 2041`, `r 4120` | prima | corretto |
| MEDIO | `genera.py` si ferma con gli argomenti di una macro su più righe | `argument_lines` | giro 35 | corretto |
| MEDIO | `genera.py` si ferma con una macro che fa una stringa del suo argomento | `string_of_argument` | giro 35 | corretto |
| MEDIO | un byte Latin-1 nel commento di un `define` rompe `genera.py` | `latin_comment` | giro 35 | corretto |
| MEDIO | header con la guardia che si includono fra loro: il lavoro cresce senza limite | `headers_that_include_headers`: 24 header, fermato; ora 4 s | giro 35 | corretto |
| MEDIO | uscite costanti da una cella o da un `always_comb` con `--public-flat-rw` | `public_outputs`: `ready 1`, `ready 0` al tempo 0 | prima | corretto: il tempo 0 si misura anche così |
| MEDIO | un banco C++ che non fa avanzare il tempo ferma il guscio al secondo fronte | `time_not_advanced` | prima | corretto |
| MEDIO | `__FILE__` scritto in un package, con il chip dato con un percorso relativo | `pf/pk.sv`, `/tmp/.../pf/pk.sv` | prima | corretto; per gli header resta un limite scritto |
| MEDIO | `prova_lettore.py` passa anche se il confronto finale non dice più niente | confronto spento: 14 `safe`, uscita 0 | giro 35 | corretto: elenco `cases/lettore_safe.txt`, uscita 1 |
| MEDIO | `fuzz_env.py` conta come fermata normale un errore di Python dentro il messaggio | errore messo apposta, stessi conti | giro 35 | corretto |
| BASSO | `prova_casi.sh` non guardava il codice di uscita e le cartelle fuori dalla tabella; numero 53 invece di 54; codice morto; nomi di modulo con un trattino; `"""` in un commento; un controllo lento con netlist grandi; righe di `$error` | letture e corse | misto | corretti |
| BASSO | commento `public` con `always_comb`; byte Latin-1 in una stringa; nomi di modulo di Yosys | corse | prima | limiti scritti (fermate) |

Esito: **NON PULITO** (0 CRITICO, 2 ALTO). I due ALTI sono nella parte nuova, di un tipo che il controllo automatico di `genera.py` non
provava: ora lo prova. Il controllo è stato rifatto con il difetto rimesso apposta (`genera.py` si ferma con "DATA_W made with WIDTH").
