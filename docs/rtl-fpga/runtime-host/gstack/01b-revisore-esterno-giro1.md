# Revisore esterno sul piano, giro 1 (23/12/2026)

**0 critici / 1 alto / 5 medi / 7 bassi. NON PULITO.** Un'altra istanza di Claude, solo i file e la domanda. Rapporto accorciato da Claude: i rilievi ci sono tutti.

| | Rilievo | Prova | Esito |
| --- | --- | --- | --- |
| A1 | manca la regola del trasporto vuoto prima di caricare | RTL, 30 programmi densi, 2 FPGA: svuotato 30 su 30, non svuotato 3 su 30 | corretto, §6 |
| M1 | derivati delle prove non nel formato di ISA §8; i programmi a caso non hanno derivati né pezzi | 158 rifiutati su 158; 0 derivati su 144 programmi | corretto, §8 |
| M2 | misure del core non nominate, e la prova non se ne accorge | tabelle per CN = 8 su un core con CN = 1: 11 corse sbagliate su 12, registro degli errori a 0 | corretto, §6 e §8 |
| M3 | gruppi in coda dopo ripristino o caricamento | lettura del testo, ISA §6.4 | corretto, §3 |
| M4 | "il guscio le passa senza convertirle" è falso | `g1-g2/guscio_comune.cpp`, `svdpi.h` r. 105 | corretto, §3 |
| M5 | nessuna prova sul confine fra due pezzi di una corsa | condizione vera all'ultimo ciclo di un pezzo | corretto, §3 e §8 |
| B1 | "se qualcosa della v4 entra nel nucleo, la prova non compila" è falso | `r ^ (j & 1)` compila | corretto, §2 |
| B2 | errore del banco al primo gruppo | §3 del piano | corretto, §3 |
| B3 | "non si muove niente" non è definito | registri 4 e 6 si leggono in corsa | corretto, §5 |
| B4 | pezzo di un registro derivato | deposito 7, si rilegge 0 | corretto, §3 |
| B5 | avvisi, uscite senza lotto, uscite a j = 0 | ISA §8 e §2.5 | corretto, §3 |
| B6 | limite dei controlli statici non dichiarato | `Programma` accetta una lettura con una scrittura in volo | dichiarato in cima |
| B7 | "quello che resta è la CL e il PCIM" non è nelle fonti | `CONFRONTO-D4-stime.md` §4 | corretto, §9 |

**Trovato giusto:** crediti a ciclo completo sull'RTL (60 programmi, 1-3 FPGA, Q 1-2, 240 corse: 0 blocchi, 0 differenze; solo tori 2 × 1); host reattivo che aspetta anche la parola; conto a 64 bit;
ripristino senza ricaricare; conti. **Non controllato:** tori grandi, Q = 4, PCIM, chip veri.
