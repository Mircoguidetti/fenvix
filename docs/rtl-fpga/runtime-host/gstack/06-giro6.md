# Giro 6 sul piano (23/12/2026)

gstack `plan-eng-review` 1.113.3.0: **0 / 0 / 1 / 3 PULITO.** Revisore esterno (un'altra istanza di Claude, solo file e domanda): **0 / 0 / 1 / 4 PULITO.** Sul commit 98655ac3. Rapporti accorciati da Claude: i rilievi ci sono tutti.

| | Chi | Rilievo | Prova | Esito |
| --- | --- | --- | --- | --- |
| M1 | gstack | la fotografia e la corsa ferma perdono in silenzio l'errore del banco in coda | 413 esiti diversi su 80.000; se la fotografia lo porta, 0 | corretto, §3: l'errore in coda è un gruppo come gli altri |
| M2 | esterno | uscite e parola insieme: con V = 2 la macchina reattiva si blocca, e il piano non dice che vale solo V = 1 | V = 2: 61 bloccati su 192; V = 1: 0 su 299 | corretto, §1: solo V = 1, il resto si rifiuta |
| B1 | gstack | "errore della macchina" non sta in nessuna condizione | 277 depositi a metà su 277 | corretto, §3 e §7 |
| B2, B3 | gstack | due frasi imprecise sulle condizioni | righe citate | corretto, §3 |
| B4 | esterno | strada B: uscita sul registro di un ingresso | `compila.py`, circuito `out o %in` | corretto, §1 |
| B5 | esterno | bit sopra la larghezza nelle memorie | `modello_v4.leggi_memoria` | corretto, §3 e §7 |
| B6 | esterno | condizioni con lo stesso nome | `modello_v4._leggi` | corretto, §3 |
| B7 | esterno | come si arriva al ciclo 2^32 | §3 | corretto, §7 |

**Trovato giusto (MISURATO sui prototipi):** 200.000 casi con errori del banco che restano, 0 diversi fra anticipi; i 6 rilievi del giro 5; contenitore e stima.
