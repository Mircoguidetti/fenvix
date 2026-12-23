# Giro 4 sul piano (23/12/2026)

gstack `plan-eng-review` 1.113.3.0: **0 / 0 / 1 / 3 PULITO.** Revisore esterno (un'altra istanza di Claude, solo file e domanda): **0 / 0 / 1 / 2 PULITO.** Sul commit 08f61c85. Rapporti accorciati da Claude: i rilievi ci sono tutti.

| | Chi | Rilievo | Prova | Esito |
| --- | --- | --- | --- | --- |
| M1 | tutti e due | segno d'errore in coda, poi una corsa a ingressi fermi: non detto, e l'esito dipende dall'anticipo | 996 esiti diversi su 269.568; se la corsa ferma toglie il segno, 0 | corretto, §3 e §7 |
| B1 | tutti e due | "dopo una corsa con un banco" gli ingressi fermi vanno ridati: troppo largo | ISA §5.5 | corretto, §3 |
| B2 | gstack | n = 2^32 + 5 con fermata nei primi 5 cicli non vede il guasto | conto | corretto, §7 |
| B3 | gstack | nessuna prova chiede coni con ["k", costante] | guasto visto da 0 programmi su 3.000, 104 se le costanti si scrivono così | corretto, §6 |
| B4 | esterno | memoria finita durante una corsa: stato dopo non detto | §3 contro §7 | corretto, §3 |

**Trovato giusto (MISURATO sui prototipi):** due errori insieme 0 diversi su 216.320, errori sulle uscite 0 su 39.520, fotografia con la coda 0 falliti; derivati con catene, 600 circuiti e 21.515 ricalcoli, 0
differenze; contenitore e stima. **Non controllato:** macchina vera, libreria C, JSON di lr10, GitHub Actions.
