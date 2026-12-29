# Revisore esterno, risultati (26/12/2026)

**Esito: NON pulito. 0 critici, 1 alto, 1 medio, 4 bassi.** L'alto è nel §6, non nella prova di lr10. Le righe "in corso" non sono contate.

**I log provano che lr10 intero ha gli stessi 40 segnali di Verilator in tutti i 491.400 cicli, con tutti e due i programmi? Sì.** Come l'ho controllato:
- I due log salvati (`run3-whole-*`) sono uguali, riga per riga, a quelli originali di GitHub (lavori 160704124757 e 160704124790): 0 righe diverse.
- L'impronta di tutta la corsa, `82d9bfda…`, è la stessa in `expected.txt` e nei due log. Lo script confronta anche i 50 blocchi e si ferma se il test non finisce (letto nel codice). `expected.txt` non cambia dal 24/12, prima di questo lavoro.
- È un confronto di impronte SHA-256, non di tracce affiancate: per questo scopo vale lo stesso. La memoria finale è uguale (`bdb5fa17…`).
- `compare_logs.py` rilanciato: 51 righe di impronte dei registri uguali fra i due programmi; uguali anche le 4 finestre e la corsa `first`.
- È una prova sui valori, nel modello senza ritardi: RISULTATI lo dice.

## ALTO
**A1. §6, riga 1 e frase finale: "Da 5 a 8 sul circuito non è fatto", "Mai fatto sul circuito della corsia", "restano tre cose: il circuito con 5-8 FPGA…". È falso.** Il lavoro è già su `claude/agenti`, prima di questo foglio (`docs/rtl-fpga/lane-circuit/RISULTATI.md`, commit `c90c28ea` delle 12:26 e `e6094719` delle 13:46 UTC). Lì si legge:
- T3: "programmi del compilatore vero, 1-8 FPGA: 200 programmi (171 con la corsia), 0 sbagliati";
- §1 e `results/lr10-chip.txt`: lr10 su "8 FPGAs of 18 x 17 cores, 8 lanes", sul circuito in Verilator, 12 cicli: "172243 registers and 9773 memories equal to the chip".

Questo ramo non ha ancora quella cartella, e per questo non si vede. Da correggere: citare quel lavoro e togliere il punto dalle cose che restano. Lì lr10 è provato solo con la corsia e per 12 cicli.

## MEDIO
**M1. §3, "se lo scambio vero dura quanto previsto le FPGA non aspettano mai": manca un dato contrario che c'è già.** Sul circuito della corsia, con un viaggio di 2.032 cicli, lo scambio più lungo è 2.240 (`scambio_max: 2240`, stesso log). I programmi provati qui sopportano 1.992 e 1.965. Quel foglio lo scrive: "A 2.046 ci arriva solo se lo scambio sta entro 1.992 cicli, meno dei 2.240 visti qui". I valori restano giusti, ma con quello scambio ci sarebbero pause. Va detto accanto a 2.046 e 2.228.

## BASSI
- **B1. §5, guasti contati due volte.** I "20" bit del chip a 6 core sono 10 bit diversi, provati in due programmi: stesse parole e stessi cicli nei due log (8333 al ciclo 10154, 5638 al 35687…). I "6" di lr10 sono 3 (125335, 166999, 121398).
- **B2. §1, manca che si muovono solo 19 segnali su 40** ("19 of 40 signals change"). Gli altri 21 stanno fermi per tutta la corsa, nei due lati. `../lr10-all-cores/RISULTATI.md` lo dice.
- **B3. §4, "finora arrivavano a 3 FPGA":** vale per le prove del repository. Un revisore ne ha già provate 8, con 3 semi (`../host-v4/RISULTATI.md`, riga 16).
- **B4. Due numeri senza log salvato:** i 7,6 e 15,3 GB "MISURATO" (§3) stanno solo in commenti; dei primi 300 chip a caso (§2) non c'è il log. Questi li ho rifatti io: semi 0-299, 548 programmi, **0 sbagliati**.

## Ricalcolato e giusto
- Tempi: 6.417 s (1 ora e 47, 77 al secondo) e 5.269 s (1 ora e 28, 93). Fine: 491.634 − 236 = 491.398. Tolti: 12.632 + 2 = 12.634.
- Registri e memorie che cambiano: uguali a `lr10-all-cores`. Bus fermi: 27 blocchi su 50 uguali a quello prima.
- §2, §3 e §4: cicli, pause e 3 serie di ritardi come nei log. Guasti alle istruzioni: 25 visti, 12 dai soli bus, 25 senza effetto.
- §6, il resto: 200 programmi con 2-4 FPGA, 87 guasti su 87, 753 casi, formato 5 rifiutato (`check.c`), `PASSAGGIO.md` e `CONSEGNA.md` fermi anche su `claude/agenti`. `words-1` tenuta: confermato in `more-splits/RISULTATI.md`.
