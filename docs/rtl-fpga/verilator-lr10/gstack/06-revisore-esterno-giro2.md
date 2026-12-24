# Revisore esterno, giro 2: kit e piano (24/12/2026)

**Esito: zero critici, zero alti, zero medi, 1 basso.** Ho letto solo i file e la domanda. Non ho aperto i rapporti degli altri revisori.

## Rilievi
| Voto | Dove | Prova | Correzione proposta |
| --- | --- | --- | --- |
| BASSO | `bench.sh:51` (`cut -c1-300`) con `choose.py:66` e `choose.awk:49` | Quando manca molto, la riga `MISSING` supera 300 caratteri e viene tagliata in fondo, proprio dove c'è scritto `the number is "at least"`. Prova: `choose.py report` su un file fatto da me (c8a, un solo numero di thread misurato, 5 corse finali giuste, niente corse "select"). La riga è di 356 caratteri; sulla console arriva `...guide-8-auto guide-28-pinne` e la scritta "at least" non c'è. Nello stesso caso senza corse "select", la scritta sparisce con 1-3 numeri di thread misurati su c7i e con 1-4 su c8a; con 4 su c7i resta (282 caratteri). Il numero non è sbagliato e l'elenco (tagliato) si vede, quindi è basso. | Mettere la scritta prima dell'elenco: `MISSING\|the number is "at least"\|...`, nei due programmi e nei test. |

## Che cosa ho controllato senza trovare errori
**Prove eseguite**
- `test_bench.sh`: tutti i casi giusti (34 s). `test_choose.py 300`: i due modi sono uguali.
- `test_fake_aws.py`: tutti i casi giusti (gruppi 19, 15, 1).
- `test_machine.sh brakes sums user-data packages chip full final`: tutti giusti. **Non ho lanciato** il caso `stopped`.
- `cost.py` e `cost.awk`: uguali, e uguali alla tabella del piano (18,56 / 22,39 / 19,48 € al massimo).

**(a) Numero giusto**
- Opzioni "articolo" uguali a `rules.mk` e al Makefile di Parendi (`-O3 --x-assign 0`, `-Os` di serie). Opzioni "guida" uguali al testo della guida di Verilator 5.054.
- Il tempo contato è solo il ciclo di simulazione, e i cicli si contano come nel programma di Parendi.
- Scelta dei core, provata con un `lscpu` finto: su 32 core con 2 thread per core prende prima i core veri e poi i gemelli (48 thread); su 64 core li prende tutti.
- Il modo "automatico" e quello "fissato" fanno quello che dice il piano (`verilated_threads.cpp`, `numaAssign`).

**(b) Soldi e macchina**
- I freni sono scritti prima di ogni download. La macchina si cancella allo spegnimento. Se l'allarme non si crea, la macchina viene terminata.
- L'etichetta `fnx-prova` è la stessa delle altre corse che ho guardato (`fase3`, `vivado-licenza`, `corsia-calendario`), quindi le macchine accese da quelle vengono viste.

**(c) Prima volta sul server**
- L'immagine `ami-0bc61800db4b2b4d5` è nell'elenco pubblico di Canonical. Il commit bbb60a40 è davvero il tag v5.054 (`git ls-remote`).
- Memoria: ho compilato 2 file veloci e 2 lenti fra i più grandi di lr10. Usano 683-716 MB l'uno. Anche con 64 compilazioni insieme (circa 46 GB) e 8 preparazioni ancora aperte (circa 57 GB) si sta sotto 128 GB.
- Tempi: qui, con 4 CPU occupate anche da altro, preparare lr10 con 4 thread dura 423 s e compilarlo 966 s. Il tempo riservato alla compilazione sul server (100 minuti) è largo.

**(d) Piano**
- Conto delle corse giusto: 16 + 12 + 12 + 5 + 2 di prova = 47 (49 su c8a). Le velocità di EPYC 9V45 e Xeon 6973P-C sono quelle di `RISULTATI-MULTITHREAD.md`. Non ho trovato frasi false.

## Che cosa NON ho potuto verificare
- I numeri dell'articolo di Parendi (9,27 e 6,27 kHz, Verilator 5.006): il sito arXiv è bloccato da questa macchina.
- I prezzi nel listino di AWS: ho rifatto il conto, non ho riletto il listino.
- L'installazione vera dei pacchetti e la compilazione di Verilator su un Ubuntu 24.04 nuovo: nel test sono finti, come dice `test_machine.sh`.
- Le prove del §6 punti 1 e 2 (lr10 e 3×3 veri) erano ancora in corso: lr10 non aveva ancora nessuna corsa finita, e il 3×3 non era ancora arrivato ai profili. **Vanno viste finite prima di accendere il server.**

PULITO
