# Revisore esterno: il kit e il lavoro 1 usano la stessa cosa? (24/12/2026)

**0 CRITICO, 0 ALTO, 0 MEDIO, 1 BASSO.** Letti la sezione 3, `bench.sh` e il commit 2ea5d561. Rifatti qui i sorgenti dei due lavori; le corse lunghe non le ho rifatte, ho letto i loro file dei risultati.

**Kit e Verilator di riferimento del lavoro 1: sì, la stessa cosa.**
- Sorgenti lr10 rifatti con i due metodi (1.569 file): `diff -rq` trova diverso solo `TestHarness.sv`, dove il lavoro 1 aggiunge righe che leggono i bus e non toglie niente. L'impronta del kit è quella attesa (faf54e0e…).
- `mt-mm_32.hex`: 0cc13ba3… nei due. Memoria: `SIZE(8192)`, 64 KiB, nei due.
- La riga `N4A4` è uguale in `lr10-original-32.txt`, in `bench.sh` e nelle 4 corse lr10 del kit: 2.312 letture, 24 scritture, impronte 599429b5… e 400aef38…, ciclo 451.524.

**BASSO: la frase della sezione 3 vale per quel Verilator, non alla lettera per il modello del motore.**
- `lr10-mt-mm_32.txt`: nel motore `test_done at cycle 453354 (451519 after the reset fell)`, non 451.524. Il reset dura 1.835 cicli (carica il programma) invece di 5; dopo il reset i cicli sono gli stessi 451.519.
- Il motore non conta accessi né impronta delle scritture: la prova è che i bus sono uguali per 451.521 cicli, più l'impronta finale della memoria, 400aef38….
- Il Verilog dato al motore non è identico: reset sincrono in 3 file, memoria con porta di carico, risponditore mmio senza stampe, niente `Main.sv` (`diff -rq` fra i sorgenti del kit e quelli di `harness.py`).
- Peso: 1.830 cicli in più sono lo 0,4%, e zero se si confrontano i cicli al secondo. "Nel kit non cambia niente" resta vero. Basta precisare la frase.

**Nota, non un errore:** il chip con memoria e risponditore dentro è quello da 2.862 cicli del motore per ciclo; i 2.556 sono di un lr10 senza (`lr10-program/RISULTATI.md` §4). Per il 5,5× va usato un programma compilato con la memoria.

PULITO
