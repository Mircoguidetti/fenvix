# Codice, giro 1: revisore esterno (23/12/2026)

**Esito: NON PULITO. 0 critici, 2 alti, 0 medi, 4 bassi.** Sul commit ef92a3d7. Altra istanza di Claude, solo file e domanda (Codex non è installato). Riassunto del suo rapporto: voti e prove sono i suoi; la colonna "Dopo" è di chi ha corretto.

| | Rilievo e prova | Dopo |
| --- | --- | --- |
| A1 | `WVALID` aspetta `AWREADY`: 3 corse su 3 bloccate con una shell che aspetta il dato | come `06` M1 |
| A2 | registro 23: 2.501 in 10.001 cicli | come `06` A1 |
| B1 | nessuna prova guarda i registri 7, 19 e 23: 4 guasti suoi scappati | dirette 22, 24, 25; i 4 guasti nella lista |
| B2 | `niente` si alza con l'ultimo campanello offerto ma non ancora preso dalla shell | corretta la frase del contratto: `AWVALID` si è alzato |
| B3 | anello pieno: dal credito 17 per chi non ha posto si fermano anche i crediti per gli altri | corretta la frase del progetto, §2 |
| B4 | `LEGGIMI.md`: tre funzioni | corretto |

**Verificato da lui, con un banco scritto da zero:** 174 corse, 229.271 lotti, 47,6 milioni di cicli, 33.000 riletture, 208 spegnimenti: 0 sbagliate; 4 guasti suoi presi dal suo banco. La parte host su un processore x86 vero (gcc 13.3 e clang 18.1.3) mentre un altro filo cambia la memoria: 252 milioni di messaggi accettati, 0 con dati sbagliati.
**NON verificato da lui:** shell vera, clock, 8 µs con memoria dell'host lentissima, macchine v4 vere.
