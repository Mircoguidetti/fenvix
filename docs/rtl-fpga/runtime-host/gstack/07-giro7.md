# Giro 7 sul piano, ultimo (23/12/2026)

gstack `plan-eng-review` 1.113.3.0: **0 / 0 / 0 / 3 PULITO.** Revisore esterno (un'altra istanza di Claude, solo file e domanda): **0 / 0 / 0 / 4 PULITO.** Sul commit 567f992d. Solo bassi: corretti e chiuso (regola del 22/12).

| | Chi | Rilievo | Esito |
| --- | --- | --- | --- |
| B1 | gstack | l'errore di memoria mancata non deve entrare nella fotografia | corretto, §3 |
| B2 | gstack | "uguali con ogni anticipo" e "nessuna due volte" bocciano una libreria giusta in due casi | corretto, §7 |
| B3 | gstack | `voli`: §11 contro §1 | corretto, §11 |
| B4 | esterno | posti in comune di ISA §8 non nominati nei programmi a caso | corretto, §6 |
| B5 | esterno | dopo uno scarto il banco si richiede dal ciclo della macchina | corretto, §3 e §7 |
| B6 | esterno | bit sopra la larghezza in un'uscita | corretto, §7 |
| B7 | esterno | il JSON di Python accetta chiavi ripetute e `NaN` | corretto, §7 |

**Trovato giusto (MISURATO sui prototipi):** regola degli errori in coda, 0 diversi su 270.000 (gstack) e su 47.044 sequenze (esterno); derivati, 16.144 ricalcoli, 0 differenze; contenitore e stima.
