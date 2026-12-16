# plan-eng-review: scambio sovrapposto nel piano v4, dopo la fase 2, 16/12/2026

Skill: gstack `plan-eng-review` 1.111.7.0 (commit `c2a5f2a`), avvio 14:36 UTC (SESSION_ID 408-1797431792-5d952113).
Bersaglio: la sezione "Primo passo dopo la fase 2: scambio sovrapposto al calcolo" in `docs/rtl-fpga/PIANO-v4.md`.
Origine: sì di Mirco del 16/12 ("Se bisogna aspettare la fase 2 si aspetta, basta che non ci dimentichiamo"), con la
nota del coordinatore: primo passo dopo la fase 2, non costruirlo ora, non toccare i file del thread delle fasi.
Revisore esterno: un'altra istanza di Claude nuova a ogni giro, con solo i file e la domanda.

| giro | esito | rilievi | correzione |
|---|---|---|---|
| 1 | NON PULITO | ALTO: il cambio dell'ISA è certo (ISA.md r. 54-56, 135-136 vietano due cicli in volo), tocca core (fase 3) e runtime (fase 4) e si scontra con le sintesi F3.4 del giorno 33; MEDIO: riga dei numeri 1 g contro 3 g della fase 2; MEDIO: chi fa il lavoro e in quali cartelle | sezione riscritta: ISA v2 certa, righe per ISA v2 e scambi valore per valore, totale 19,5 g, due strade di calendario per Mirco, thread e cartelle |
| 2 | PULITO | 3 BASSI: installazione 0,5 g mancante; 4 thread insieme; eccezione alle cartelle non dichiarata | corretti (totale 20 g) |
| 3 | PULITO | MEDIO: la fase 5 cambia anche lei l'ISA negli stessi giorni; BASSO: ritardo della strada (1) almeno 3 g; BASSO: intervallo dei 4 thread | corretti |
| 4 | PULITO | MEDIO: conto dei thread sbagliato per la strada (1) | corretto per strada |
| 5 | PULITO | MEDIO: soglia "meno di 2 g" è "meno di 3 g" (rifatto con `calendario.py` su copie) | corretto |
| 6 | **PULITO, 0 rilievi** | conto rifatto con `calendario.py`: strada (2) fine 86,5, 4 thread g 47-49,5; strada (1) +3 g + cambio del core, 4 thread solo sotto 3 g | - |

Decisioni "deciso da Claude, da rivedere": ISA v2 dentro questo lavoro; codice della fase 2 cambiato solo con
un'opzione spenta per difetto. Decisioni lasciate a Mirco alla fine della fase 2: strada (1) o (2) del calendario e il
quarto thread.
