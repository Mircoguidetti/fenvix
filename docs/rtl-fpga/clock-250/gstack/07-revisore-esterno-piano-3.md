# Revisore esterno sul piano 3, giro 1 (28/12/2026)

Un'altra istanza di Claude, nuova: ha ricevuto solo i file e la domanda. Codex non è installato. Esito: **non pulito**, 1 alto, 2 medi, 1 basso.

| Voto | Rilievo, con la sua prova | Che cosa è cambiato |
| --- | --- | --- |
| ALTO | A 3 e 4 stadi il core non è quello di prima nemmeno con `high` e `q_high` legati a `SPLIT`: la coda e la testa hanno ancora parole di 72 bit. `same_core.one`: reti diverse, coda di 79 bit contro 71 | la parola è di `WB` bit dappertutto, e i campi del passo si leggono solo dentro `g_split`. `same_core.py` rifatto: 8 forme su 8 uguali, stesse celle |
| MEDIO | A 4 stadi il contratto e il modello accettano il passo, il circuito lo ignora senza dirlo | contratto, modello e compilatore chiedono almeno 5 stadi nel core, 4 nella corsia |
| MEDIO | La prova 8 non può passare com'è scritta: `stuck.py` dà sempre errore a circuito cambiato, i comandi partono da un altro ramo con 8 macchine, e le ore non sono scritte | piano corretto; file di lancio nuovo, 4 macchine; 16-40 ore scritte |
| BASSO | Il codice di uscita di `space.py --lr10` passa anche se ci sta solo la forma senza corsia | conta solo la corsia con la coda da 256 |

Controllato da lui senza errori: i campi del contratto contro il circuito, la formula del passo (31.416 casi), i tempi della corsia, il reset che azzera i bit alti. Ha chiesto nel banco di `lv` anche voci di fila sullo stesso lotto: aggiunte.
