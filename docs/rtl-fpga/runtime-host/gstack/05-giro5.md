# Giro 5 sul piano (23/12/2026)

gstack `plan-eng-review` 1.113.3.0: **0 / 0 / 0 / 3 PULITO.** Revisore esterno (un'altra istanza di Claude, solo file e domanda): **0 / 0 / 1 / 2 PULITO.** Sul commit fbbe36fd. Rapporti accorciati da Claude: i rilievi ci sono tutti.

| | Chi | Rilievo | Prova | Esito |
| --- | --- | --- | --- | --- |
| M1 | esterno | non è detto cosa si può fare prima del primo caricamento: una fotografia rimessa in un processo nuovo dà valori sbagliati in silenzio | `modello_v4.py` con le costanti a 0: fotografia uguale in 79 programmi su 79, dopo 5 cicli 63 diversi | corretto, §3, §6, §7 |
| B1 | esterno | due pezzi dello stesso registro in un gruppo: ordine non detto | q = 0, bit 0 e bit 1 a 1: 3 oppure 2 | corretto, §3 e §7 |
| B2 | esterno | un derivato non può essere un pezzo | `modello_v4._derivati` | corretto, §6 |
| B3 | gstack | la prova scarta sempre i gruppi, quindi non vede il segno da solo | due guasti: 0 e 0 esiti diversi; scartando solo se serve 996 e 372 | corretto, §7 |
| B4 | gstack | quale parola delle condizioni dopo un errore sulle uscite | anticipi 0, 1, 3, 99: 1, 3, 14, 8 | corretto, §3 |
| B5 | gstack | memoria finita: "lo stato è buono" è falso se prima non lo era | prototipo | corretto, §3 |

**Trovato giusto (MISURATO sui prototipi):** 0 esiti diversi fra anticipi su 269.568 casi nei tre modi mescolati; memoria che manca 11.232 casi, 0 gruppi persi; contenitore e stima.
