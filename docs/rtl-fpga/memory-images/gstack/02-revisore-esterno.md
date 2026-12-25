# Revisore esterno del piano (un'altra istanza di Claude, nuova a ogni giro: riceve solo i file e la domanda)

| Giro | Critici / alti / medi / bassi | Esito |
| --- | --- | --- |
| 1 | 0 / 2 / 2 / 0 | non pulito; corretti tutti |
| 2 | 0 / 1 / 0 / 2 | non pulito; corretti tutti |
| 3 | 0 / 1 / 1 / 1 | non pulito; corretti tutti; cambiato metodo |
| 4 | 0 / 1 / 0 / 0 | non pulito; corretto |
| 5 | 0 / 1 / 1 / 1 | non pulito; corretti tutti |
| 6 | 0 / 1 / 1 / 1 | non pulito; corretti tutti |
| 7 | 0 / 0 / 1 / 2 | **pulito**; corretti tutti |

## Giro 1
1. ALTO: per il programma c'era solo il numero + 100. Aperto un 104, `fast_run.py` e `motore4.cpp` partivano con la memoria a 0 senza errore (provato: 0, 0, 0, 0 invece di 68, 51, 34, 17). **Corretto:** la regola del circuito vale anche per `Programma`.
2. ALTO: `deposita` e `fnxrt_deposit` accettavano una memoria `fixed` (provato: `first` resta 68, Verilator dà 1). **Corretto:** un solo controllo, l'elenco `loadable`, per immagini e depositi.
3. MEDIO: le prove C, D, E chiedevano meno dell'incarico. **Corretto.**
4. MEDIO: le prove che i padroni hanno già si fermano con il controllo nuovo, e i loro file non erano in tabella. **Corretto.**

## Giro 2
1. ALTO: altri due caricatori scrivono una memoria senza controllo, `ripristina` (`modello_v4.py`) e `load` (`fast_run.py`). Provato: 34 programmi su 100 sbagliati senza avviso dando solo le memorie. **Corretto:** stato intero, o fermo. L'elenco dei caricatori ora viene da una ricerca nel codice.
2. BASSO: formato e inizio non definiti per una memoria senza file. **Corretto.**
3. BASSO: due memorie con lo stesso file. **Corretto:** scritto, con un avviso.

## Giro 3
1. ALTO: la libreria dell'host non carica le memorie, chiama la strada; aperto `program.c` a 104 la memoria resta a 0 (provato). **Corretto:** il contenuto lo scrive la libreria.
2. MEDIO: uno stato intero con memorie nuove e registri vecchi passava (provato: 94 programmi su 217). **Corretto:** i derivati si ricalcolano e si confrontano.
3. BASSO: mancavano `denso4.py` e `compile_lane.py`. **Corretto.**

## Giro 4
1. ALTO: `chip.fnx` è il circuito dopo le letture anticipate; con un'immagine nuova dava 68, 119, 102, 85 invece di 136, 119, 102, 85, senza avviso (provato). **Corretto:** nei file di lavoro ogni immagine è `fixed`.

## Giro 5
1. ALTO: `fnxn_scrivi` di UVM cambia un registro e non rifà le letture anticipate: con un'immagine il primo valore era 68 invece di 34 (provato). **Corretto:** lì si ferma.
2. MEDIO: `loadable` si contraddiceva fra §1.3 e §3, e la prova D accettava una fermata anche dove l'incarico vuole il valore giusto. **Corretto.**
3. BASSO: un secondo `fnxrt_load` rimetteva l'immagine del programma senza dirlo. **Corretto:** resta quella data da fuori.

## Giro 6
1. ALTO: uno stato fatto a mano passava per una memoria `fixed` che il circuito scrive, con `first = mem[0]` diventato una costante (provato: 85 invece di 0). **Corretto:** con le immagini si rimette solo una fotografia vera, con impronta.
2. MEDIO: uno stato con una parte dei registri lasciava vecchi i derivati (78 programmi su 100). **Corretto:** ci si ferma.
3. BASSO: il file `.fnxm` non portava il dato che serve a `nomi.cpp`. **Corretto.**

## Giro 7: pulito
1. MEDIO: la prova F chiedeva anche all'host di fermare una fotografia riscritta apposta con la sua impronta. **Corretto:** limite dichiarato.
2. BASSO: mancava `CORSIA-v4.md`. BASSO: mancavano le impronte della corsia (`sources.py`). **Corretti.**

Le correzioni del giro 7 le rilegge il revisore del codice.
