# UVM dopo G3 e G4: appunti (25/12/2026)

> **SOSPESO e non revisionato.** Mirco, 25/12 alle 09:05: per ora non parte niente di nuovo. Questi sono appunti di metà lavoro: **niente gstack, niente revisore esterno, nessun testo di incarico**. Non è una decisione: quando Mirco riapre si riparte da qui.

## Un chip dato solo in Verilog: un lavoro a parte non sembra servire
Il convertitore di oggi riempie la memoria perché fa stampare il circuito prima di ogni passaggio (`lab/rtl-fpga/fase1/fnxir/converti.py`, `--mlir-print-ir-before-all`) e usa solo la prima stampa. Il traduttore nuovo, ancora in lavorazione, legge il Verilog solo con Verilator e quella stampa non la usa.

MISURATO qui, una corsa ciascuno, tempo e memoria soltanto:
| Chip | Convertitore di oggi, letta solo la prima stampa | Traduttore nuovo (commit 2f3b5b1d) |
| --- | --- | --- |
| UART di OpenTitan | memoria a posto (0,07 GB), ma si ferma su altre sue regole | tradotta in 2 s, 0,10 GB |
| Rocket a 6 core, solo Verilog | memoria a posto (0,63 GB), ma si ferma su un registro senza valore iniziale | tradotto in 194 s, 4,91 GB |

- **NON verificato:** che le due traduzioni siano giuste. Il confronto con Verilator non è stato fatto.
- **Da guardare quando il traduttore prova i chip interi:** 4,91 GB per 6 core. lr10 ne ha 97: se la memoria cresce con il chip, su 16 GB non ci sta. Non misurato.
- Quindi correggere solo la stampa non basta: i due chip si fermano lo stesso. La strada è chiudere il traduttore e poi unirlo al convertitore (R2).
- Programmi ed esiti: `lab/rtl-fpga/lavori-lanciabili/light_convert.py`, `new_translator_size.py`, `verilog_chips.txt`.

## Che cosa G4 sembra sbloccare a 0 €
| Lavoro | Stato secondo questi appunti |
| --- | --- |
| Test alleggerito attaccato al motore (PK) | sembra poter partire in una cartella nuova, senza toccare i file del guscio: chip e parte sintetizzabile nel modello del motore, UVM in un programma a parte. Darebbe la prova che manca in `docs/rtl-fpga/uvm-packets/RISULTATI.md` §6, cioè quanto costa UVM con il chip fuori. **Non prova da solo il 4×:** quello chiede anche il motore a 5,5× e la misura di Verilator su lr10. Il convertitore è quello fermo al commit 8581e1fc |
| Registri letti e scritti dal test, asserzioni, prove dei casi di G3 (U3, U4, U5b) | è il passo dopo del thread UVM (`docs/rtl-fpga/g3-g4/CONSEGNA.md`). Per scrivere una memoria manca una funzione nel modello del motore, che cambia anche con l'innesto A delle memorie |
| Reset asincrono e più orologi (RA) | aspettava solo G4. Cambia `genera.py`, come U3: mai i due innesti insieme |
| Guscio in un secondo simulatore (XS) | secondo il piano serve un account AMD e la rete verso AMD: sì di Mirco |
| Banchi pubblici dietro il guscio (U5) | aspetta U3 e RA |

## Memorie da file
L'ordine già scritto resta giusto: lotti del compilatore, innesto A, poi A3. L'innesto B aspetta A e il programma host. La sua modifica 4 cambia `guscio_comune.cpp`, `nomi.cpp` e `programma.py`, che anche U3 può toccare: chi entra secondo rifà la sua parte.
