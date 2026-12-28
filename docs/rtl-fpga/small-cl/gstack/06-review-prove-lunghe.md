# Revisione: le prove lunghe sul circuito nuovo (28/12/2026)

## Cosa ha verificato / cosa NON ha verificato
- **Verificato:** il codice cambiato in `lab/rtl-fpga/small-cl/tests/` (`shaped.py`, `collect.py`, `shape_programs.py`) e in `small-cl-faults.yml`, dal commit a8486154 in poi. I revisori non hanno fatto simulazioni, per non rallentare quelle in corso: le ho fatte io, sotto.
- **NON verificato:** i risultati delle prove lunghe, ancora in corso quando è stato scritto questo foglio.

gstack `review` 1.113.3.0 (commit 1496096e): questa versione ha un solo lettore trasversale al posto degli specialisti, e lo dice ("Run no checklist, specialist"). Codex non è installato, quindi il revisore esterno è un'altra istanza di Claude, nuova a ogni giro, con solo i file e le domande.

| Giro | Chi | Critici / alti / medi / bassi | Che cosa si è fatto |
| --- | --- | --- | --- |
| 1 | gstack, lettore trasversale | 3 rilievi "informational" (li conto medi) | il circuito veloce, quello delle domande, adesso gira anche senza nessun bit bloccato, in ogni parte; la chiave delle risposte tenute comprende limiti, banco e intestazioni; un log che non si legge non ferma più la raccolta degli altri |
| 1 | revisore esterno | 0 / 0 / 2 / 1, **pulito** | gli stessi, tranne il primo; corretta la descrizione, che dichiarava una differenza sola invece di due |
| 2 | gstack, lettore trasversale nuovo | 2 "informational" | il controllo senza bit bloccati si fa con 1 e con 6 giri, non solo con 6; nella chiave anche i tempi del bus (`real_cores.py`) |
| 2 | revisore esterno nuovo | 0 / 0 / 0 / 2, **pulito** | lo stesso sulla chiave; un log arrivato senza fine si richiede |
| 3 | revisore esterno nuovo, le correzioni | 0 / 0 / 0 / 2, **pulito** | una riga di fine tagliata non vale più come fine; un log intero prende sempre il posto di uno tagliato |
| 4 | gstack, lettore trasversale nuovo: programma `lanes`, `--new`, `core_sees.py` | 1 critico, 3 "informational" | `--new` perdeva le righe `not held` se mancavano in un log: adesso rifiuta; nomi dei registri letti una volta sola |
| 4 | revisore esterno nuovo | 0 / 0 / 2 / 4, **pulito** | gli stessi, e numeri del foglio di passaggio |
| 5 | revisore esterno nuovo, le correzioni | 0 / 0 / 1 / 4, **pulito** | `--new` legge di quale commit è ogni log |
| 6 | gstack, lettore nuovo: nome del clock e costo | 2 "informational" | un costo vecchio nel piano; "0,94 euro l'ora" in un messaggio del lancio resta, vale 0,95 |
| 6 | revisore esterno nuovo | 0 / 0 / 1 / 2, **pulito** | la chiave delle risposte non dipende più da righe di `stuck.py` che non chiedono niente; due centesimi |
| 7 | revisore esterno nuovo, le correzioni | 0 / **1** / 2 / 1, **non pulito** | l'elenco dei file guardati era incompleto. Cambiato metodo: tutto conta, tranne un elenco scritto; e una prova automatica, `test_same_as.py` |
| 8 | revisore esterno nuovo, le correzioni | 0 / **2** / 2 / 1, **non pulito** | **non corretti: il lavoro è stato fermato.** Sono in `../FERMO-28-12.md`, punto 2 |

La correzione del giro 3, in `collect.py`, è provata con quattro righe intere e tagliate e sui log veri: non l'ha riletta un quarto revisore. Se sbagliasse, una parte risulterebbe da rifare o `stuck.py --merge` rifiuterebbe il suo log.

## Le prove fatte sul codice nuovo
- **Il circuito delle domande risponde come quello di prima:** stesse domande a caso ai due circuiti, un bit alla volta: 40 su `dense 22`, 40 su `early`, 60 su `pauses`. 140 risposte uguali su 140, 49 "visto". È 3,5 volte più veloce (MISURATO su `early`, tempo di processore: 6,8 s contro 24,3 per due giri).
- **Un circuito delle domande sbagliato ferma la parte** (`SHAPED_FAULT=bad-questions`): "the circuit of the questions is stopped with nothing held".
- **`early` con periodo 415:** con ognuno dei bit 0-4, 7 e 8 del periodo a 0 la ripetizione si ferma; 5, 6 e 9-15 sono già 0 in 415, quindi non cambia niente.
