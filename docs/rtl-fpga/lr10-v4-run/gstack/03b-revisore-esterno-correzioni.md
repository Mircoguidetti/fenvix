# Revisore esterno sulle correzioni (26/12/2026, codice al commit `3efe7d08`)

**Esito: 0 CRITICI, 1 ALTO, 1 MEDIO, 0 BASSI. Non pulito.**
Nessun caso trovato in cui un programma, il motore o lo scambio sbagliati passano. L'errore alto è l'opposto: una prova giusta che fallisce sempre.

## ALTO: la riga `random` di `run.txt` finisce sempre in errore, con il motore giusto
Il lavoro lancia `check_random.py --count 1000 --from 2000`. Ho rifatto gli stessi 1.000 circuiti, a pezzi e con un processo. Quattro risultano "wrong", quindi il codice di uscita è 1:
- 2002, 2765, 2938: `a write to a word of no memory: it stopped with "... writes a word of no memory, 45"` (poi 21 e 12);
- 2728: `an address outside the memory: it stopped with "FPGA 5 core 7 cycle 126: writes a word of no memory, 4"`.

**Causa: è la prova, non il motore.** `stops()` (righe 132 e 142) toglie dal programma **tutte** le istruzioni che scrivono il registro dell'indirizzo.
Quel registro è fisico: nello stesso ciclo del chip serve anche per altri valori. Nel circuito 2002 il registro 3 ha 9 scritture (cicli 0, 3, 6, 12, 15, 20, 51, 70, 74).
Tolte quelle, un'altra `LST` al ciclo 79 riceve dati sbagliati e il motore si ferma lì, giustamente, con la parola 45. La prova aspettava la 7625, al ciclo 81.
Lo stesso filtro toglie anche una `XSEND` (ciclo 41): la colonna 6 per lei è il numero della casella, non un registro.
**Controprova:** senza `stops()` i quattro circuiti passano tutti i confronti. I semi 0-299 passano per intero (0 sbagliati): il difetto si vede solo con altri semi.
**Rimedio:** far leggere alla sola `LST` scelta un registro che nessuno usa, senza togliere niente. Poi rifare i 1.000 circuiti.

## MEDIO: `compare_logs.py --first` dice "EQUAL" anche se la corsa è diversa prima della finestra
Confronta solo i blocchi interi da 10.000 cicli. `windows_lr10.sh` accetta ogni multiplo di 100, per esempio 25000: i cicli da 20.000 a 24.999 non li guarda nessuno.
Prova: due file di impronte da 25.100 cicli, diversi solo al ciclo 24.000, passati da `mark_blocks.py`:
`compare_logs.py A.log B.log --first` → `EQUAL marks: 2 lines, the last one 10000-19999`. Senza `--first` → `DIFFERENT: first in 20000-25099`.
Il §5 del piano chiede che l'impronta sia quella di P3 **a quel ciclo**. P3b e P5 restano prove valide da sole, ma non è provato che partano da uno stato di P3.
**Rimedio:** accettare solo multipli di 10.000.

## Che cosa ho provato a rompere, e ha tenuto
- **Fine della corsa lr10:** il programma ha 236 parole da caricare, quindi il reset è breve e il limite di 496.403 cicli basta. L'impronta del programma è quella di `expected.txt`.
- **Impronte su lr10:** rifatte da `common.py` dallo stato dopo 301 cicli, sono uguali a quelle di `run_v4`, registri e memorie.
- **Finestra contro l'interprete** (6 core, cicli 8000-8049): uguale. Con un bit cambiato nello stato finale: `DIFFERENT`, codice 1.
- **Ritardi** (6 core, corsia, 4 cicli): 0 pause con 1.919, 1 pausa con 1.920, valori uguali con ritardi fino a 5.757. Con un bit cambiato: `DIFFERENT`, codice 1.
- **`exchange_tolerated` senza corsia su lr10** (1.965) viene dal credito, non da una scadenza. Letto il modello: con 1.966 servono 4.458 cicli e ce ne sono 4.456, quindi la pausa c'è. Solo conto, non eseguito.
- **Guasti, semi 0-24, con e senza corsia:** seguito ogni valore nel programma, nessuno arriva alle sole uscite. La regola di `faults.py` non dà falsi errori per quel motivo.
- **Macchina vuota di GitHub:** nel giro già partito (codice di prima, `51921193722`) `six host` e `six faults none` sono finiti bene in 51 e 61 minuti.
- **Tempo:** qui `run_v4` con la corsia fa 47 cicli al secondo, a macchina occupata: circa 2 ore e 55 per 491.400 cicli. Il lavoro si ferma da solo dopo 335 minuti.

## Che cosa non ho provato
- La corsa intera di lr10, `windows_lr10.sh` e `first_lr10.sh`: superano i limiti dati a questa revisione (1 GB, 2 minuti). Quindi non so se una finestra su lr10 sta nei 355 minuti.
- `test_run_lr10.sh`, letto ma non eseguito.
