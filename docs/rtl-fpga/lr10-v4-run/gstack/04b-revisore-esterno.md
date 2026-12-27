# Revisore esterno, giro 3 sul codice (26/12/2026, commit `03813625`)

**Esito: PULITO.** Errori provati: CRITICO 0, ALTO 0, MEDIO 0, BASSO 0.
Ho ricevuto solo i file e la domanda. Non ho letto le altre revisioni in questa cartella. Ho scritto solo in `/tmp/rev4b`.

## Che cosa ho provato a rompere (comandi eseguiti)
| Prova | Risultato |
| --- | --- |
| `check_random.py`, circuiti 2000-2639 e 1233, un processo | 641 circuiti, 0 sbagliati. 547 scritture in una parola di nessuna memoria e 547 indirizzi fuori, tutti fermati con il messaggio giusto |
| `run_lr10.sh` sul chip a 6 core senza corsia, impronte attese rifatte da me da `short.bus` | prova fino a 30.000: esce 0 senza "WHOLE RUN"; `MINUTES=0`: "NOT FINISHED" e impronte scritte; `LIMIT_CYCLES=90000`: rifiutato; poi ripresa fino alla fine: "THE WHOLE RUN IS RIGHT" |
| Lo stesso con la corsia, dall'inizio alla fine | giusto; impronta dei registri di 83.479 cicli `47e6bf39...`, uguale a quella senza corsia |
| `compare_logs.py` sui due registri veri | uguali: 10 righe; anche con la data di GitHub davanti e il fine riga di Windows |
| `compare_logs.py` con una cifra cambiata, una riga rovinata, una riga tolta | tutte e tre: "DIFFERENT: first in 40000-49999", uscita 1 |
| `compare_logs.py` con due volte lo stesso programma, un pezzo al posto della corsa intera, un altro programma con `--first` | tutti rifiutati, uscita 1 |
| `chip_window.py` dal ciclo 1460, programma giusto | uguale: 13.715 registri, 780 memorie |
| `chip_window.py`, stesso stato di partenza, una MUX con gli ingressi scambiati (`--fault 20`) | "DIFFERENT, cycle 1500: memories", uscita 1 |
| `run_v4` su lr10 `words-1` con la corsia, 600 cicli, 4 thread, macchina già occupata | 52,9 cicli al secondo |

## Letto e confrontato, senza trovare errori
- Regole della memoria di `run_v4.cpp` e di `isa-v4/modello_v4.py` (righe 595-609): stesso limite (una lettura è permessa da `t + L`), e una scrittura spenta conta come in volo in tutti e due.
- Operazioni, riporti, ordine dentro il ciclo, corsia: confrontati con `fast_multi.py`.

## Tempo su GitHub
- Registro pubblico di `more-splits` (lavoro 160525230282, stesso programma con la corsia): 72 minuti dall'inizio alla fine della compilazione.
- Corsa intera: 491.400 / 52,9 = 155 minuti. Totale circa 227 minuti, contro il limite interno di 335 e quello di GitHub di 355. Ci sta anche a 35 cicli al secondo (306 minuti).
- La compilazione su GitHub ha dato gli stessi cicli per FPGA di quella nel container (1993, 2059, 1966, 2028, 1830, 2018, 2029, 1929; totale 2064).
- Corsa su GitHub 51921193722, **codice di prima** (`1155e951`): finiti e giusti `random`, `six host`, `six faults none`; `six delays` e `six faults lane` erano ancora in corso.

## Che cosa NON ho verificato
- `windows_lr10.sh` e `first_lr10.sh` su lr10: chiedono più memoria e tempo di quelli che avevo.
- Il lavoro `windows` su GitHub è quello con meno margine. Con i numeri del piano (3 minuti per ciclo, 30 cicli, 3 finestre, 2 alla volta) e `CYCLE` 100000 stimo circa 72 + 63 + 180 = 315 minuti su 355, e due processi da 7,4 GB su 16. È una stima, non un errore provato. Quel lavoro non ha un limite di tempo suo: conviene un `CYCLE` più basso o una macchina per finestra.
- `test_run_lr10.sh` intero: ho rifatto a mano solo i casi della tabella. Non ho rifatto i casi con `expected.txt` sbagliato.
- Il codice finale su GitHub: non è ancora girato lì.
