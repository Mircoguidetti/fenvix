# Riporto di E2, giro 3: `review` completa (25/12/2026)

Commit c093175a, confrontato con 4ae1ba34. Lette solo le correzioni di questo commit. Niente cambiato nel repository, 0 €.

**Esito: PULITO. Critici 0 / alti 0 / medi 0 / bassi 1.**

## Rilievo

**1. BASSO. Con `XCL_RTL` su una cartella vuota la prova passa ancora sul circuito vero, senza dirlo.**
Dove: `lab/rtl-fpga/cl-v4-exchange/make_rtl.py:41-45`, funzione `file`.
Prova: `XCL_RTL=<cartella vuota> python3 run_tests.py --quick lint` stampa `ALL PASSED`, rc 0. È il caso che il commento della riga 42 vuole evitare ("the tests would pass on the real circuit, without a word"). `run_faults.py` non è colpito: scrive sempre un file nella cartella.
Correzione: fermarsi anche se la cartella non contiene nessun file.

## I rilievi del giro 2

| Rilievo | Adesso | Prova |
| --- | --- | --- |
| skill 1 ed esterno 1 (medio): `stima_yosys.py`, minimo per filo e una gemella sola | corretto | la classe si giudica dentro ogni CL. Quattro CL lente con fili diversi: `['solo_v4']`; tre lente su quattro: niente, come è scritto |
| skill 2 ed esterno 3: file sbagliato in `XCL_RTL` | corretto; resta la cartella vuota (rilievo 1) | `fnx4_corre.sv`, `fnxs_crc.svh`, una sottocartella e una cartella che non c'è: `lint` dà rc 1. Con il `.svh` si fermano anche `reset`, `model` e `bridge`; con `fnx4_corre.sv` anche `space.py`. Con un file giusto passa |
| skill 2 ed esterno 4: README di `frozen/` | corretto | i lettori che mancavano adesso ci sono |
| skill 3: riga 102 del piano | corretto | `regola.py 130 200 210 150 1 memoria=110` dice quello che dice il piano |
| esterno 2: URAM letta dall'host | corretto | `regola.py 130 238 238 111.1 1 memoria=243.9` stampa la riga nuova. Le righe `FNX` che nomina esistono in `rapporti.tcl` (127 e 152), e anche le scritture dell'host vanno in "host" |
| esterno 4: `LEGGIMI.md` | corretto | 10 modi; i guasti sono "nei fili dello scambio" |

## Le correzioni hanno rotto qualcosa?
Non ho trovato niente.

| Prova | Esito |
| --- | --- |
| `regola.py --prova`, `make_rtl.py --check`, `fai_aws.py --controlla`, `same_as_e2.py` | passano |
| due guasti con la funzione `one` di `run_faults.py`: il 129, e un filo dello scambio troppo stretto nel top (`lint`) | visti |
| percorso allungato apposta, nelle due gemelle nuove (0 e 5) | visto in tutte e due: 1,30 / 1,34 / 1,38 volte |
| chi usa `stima_yosys.py` da fuori | solo `space.py`, che non usa le parti cambiate |
| file del circuito fra 5d21c288 e c093175a | nessuna differenza, quindi la corsa su GitHub vale ancora |
| segreti nel diff | nessuno trovato |

## I numeri di `RISULTATI.md`
Ricontati dai file con un programma: **tornano tutti quelli che stanno in un file.**

- Guasti della CL 183 su 183, numeri da 0 a 182 senza buchi. Guasti del core 179 su 179.
- Programmi dalla CL: 271 giusti, 29 saltati, 0 sbagliati. Core da solo: 1.021 + 1.021 per tre volte, 0 sbagliati.
- File vero: 5 guasti in 4 file, 12 prove; senza guasto 11 prove.
- Tabella dei quattro numeri di versione: solo v4 1,0529 / 0,98 / 0,98 / 1,0529; scambio 1,06 / 1,13 / 1,05 / 1,06.
- 164.267 LUT, 422 Block RAM, 128 URAM.

## Che cosa non ho provato
- `stima_yosys.py` intera: ho letto il file salvato. `--prova-lenti` l'ho rifatta solo per le gemelle 0 e 5, con il metro preso dal file. L'esito delle quattro insieme non è salvato in un file.
- Una corsa di `run_faults.py` con due guasti (129 e 168) l'ho fermata a 170 s, senza risultato: per questo ho lanciato i guasti uno alla volta.
- Le prove lunghe, `fault_in_real_file.py`, `space.py` intera e le prove di chi usa questi file da fuori: ho letto solo i registri.

## La skill
- `review` di gstack. Il lettore `cross-cutting` l'ho fatto io, come chiesto, quindi non è una lettura indipendente. Codex non è installato: la seconda opinione la dà il revisore esterno.
- **Danno che non si annulla:** pagare una sintesi per una risposta sbagliata. Queste correzioni non toccano il circuito né i comandi AWS.
- **Gate edits: none.** `gstack-gate-diff` non segnala niente. Chiedere "lenta in tutte e quattro" è meno severo di "in tutte e due": il motivo è misurato, e un percorso allungato apposta si vede ancora.
- Il registro interno di gstack (`gstack-review-log`) non l'ho scritto.
