# Review della conferma del programma (24/12/2026)

Skill gstack `review`, solo sul paragrafo cambiato al §3 punto 1 di `RISULTATI-KIT.md`. La lettura "cross-cutting" (l'unico specialista della skill) l'ho fatta io, senza agenti. Saltati, come chiesto: avvio, registro, telemetria, GitHub, altri modelli. Questo non sostituisce il revisore esterno.

**Pre-Landing Review: 0 CRITICO, 0 ALTO, 0 MEDIO, 3 BASSO.** Gate edits: none (nessun controllo toccato).

Giusto, confrontato con `bench.sh`: commit di Parendi 46cb8a77; impronta del programma 0cc13ba3… (rifatta anche sul file con `sha256sum`); memoria 8.192 × 8 byte = 64 KiB; ciclo 451.524; riga `SIZE 8192 … 400aef3865d9d447` identica carattere per carattere a `lr10-original-32.txt`; il commit 2ea5d561 è sul ramo indicato. "Nel kit non cambia niente": vero, `bench.sh` non è modificato.

1. **BASSO, frase imprecisa.** Il ciclo 451.524, il conto degli accessi (2.312 letture, 24 scritture) e l'impronta delle scritture li stampa il chip originale in Verilator del lavoro 1 (`lr10-original-32.txt`), non il modello del motore. Il modello finisce al suo ciclo 453.354, perché il suo reset è più lungo. `lr10-mt-mm_32.txt`: `EQUAL: 451521 cycles from cycle 1834 (reference 4) … test_done at cycle 453354 (reference 451524)`. La sostanza regge: bus uguali a ogni ciclo confrontato e stessa memoria finale (400aef3865d9d447).
2. **BASSO, fonte incompleta.** Il commit 46cb8a77 non è in `results/`: `git grep -c 46cb8a77 2ea5d561 -- lab/rtl-fpga/lr10-program/results` non trova niente. È in `count_cycles.sh` e `convert.sh`, una cartella sopra.
3. **BASSO, ora.** Il testo dice 14:10, ma quando l'ho letto erano le 14:08:48 (`TZ=Europe/Rome date`). Il commit è delle 14:07.

PULITO
