# Review gstack della tappa con tutti i 97 core (25/12/2026)

**Zero problemi provati: 0 critici, 0 alti, 0 medi, 0 bassi.** La tappa nuova non cambia il numero di prima, non alza il massimo e, se si rompe, il numero arriva lo stesso.

Skill: gstack `review` completa, con la lista `cross-cutting` (è l'unica lista di specialisti che c'è in questa versione), fatta tutta da me. Saltati, come chiesto: altri modelli, telemetria, commit, GitHub. Quindi qui **non** c'è il revisore esterno.
Guardato: le modifiche non ancora salvate con un commit, più i file nuovi, sopra il commit 57d59a27. I segnaposto (NUOVO_COMMIT, REAL_LR10, REAL_3X3) non contano.

## Cosa ho verificato / cosa NON ho verificato
| Domanda | Prova | Esito |
| --- | --- | --- |
| Il numero di prima può cambiare? | `bench.sh` vecchio (dal commit) e nuovo, corsa intera con strumenti finti, 5 casi: nessun guasto, impronta sbagliata nelle finali, programma caduto, programma bloccato, due guasti insieme | file delle corse identici (40-45 righe), righe della console identiche, tolte le durate; di nuovo solo le righe `ALLCORES` |
| Se la tappa si rompe? | `test_bench.sh allcores one twice good` | giusto |
| Sul server finto? | `test_machine.sh brakes sums full extra program late final` | giusto: con un file sbagliato, un programma sbagliato o una corsa che non finisce mai, il numero c'è e non resta niente acceso |
| La regola di lettura | `test_allcores.py` (400 casi) e `test_choose.py` | uguale in tutti i modi, con lo stesso tipo di `awk` che Ubuntu usa di serie (`mawk`) |
| Le percentuali scritte nel piano §3 | 20.000 casi a caso per riga, rifatti da me | tornano: programmi uguali, "cambia" al più 0,7 volte su 100; un 6% vero si vede sempre se le corse ballano dello 0,5%, 40 volte su 100 se ballano del 2% |
| La spesa | `cost.py` e `cost.awk` | uguali: c8a tipica 199 min, 12,91 €; massimo 345 min, 22,39 €, come prima |
| Una seconda misura per sbaglio? | `test_fake_aws.py` (40 gruppi); la riga cercata nel vecchio `user-data.sh` confrontata con il `launch.sh` del commit 6adb4a37 | si ferma senza chiamare AWS e stampa la raccolta giusta |
| Il programma è quello giusto? | impronta di `all-cores-97.hex`, ciclo e impronte attese confrontati con `expected.txt` al commit 460904c7 | uguali |
| I tempi | letti in `on_machine.sh` e `limits.sh` | le corse nuove si fermano al minuto 283, il rapporto al 285; l'ultima ora per raccogliere è il 290 |

**NON verificato:**
- La velocità vera sul server e quanto ballano le corse: lo dice solo la misura.
- I freni e i pacchetti veri: letti solo come testo.
- I casi `user-data`, `packages`, `chip` e `stopped` di `test_machine.sh` e gli altri casi di `test_bench.sh`: non rilanciati.
- Il programma nuovo non l'ho ricostruito: ho confrontato solo l'impronta.
- Il programma nuovo su lr10 vero: la corsa era ancora in corso quando ho finito.

## Da sapere, non è un difetto del kit
La corsa vera su lr10 in questo computer girava insieme alle mie prove. La sua prima corsa (programma A) è giusta, ma la velocità è disturbata: 0,651 kHz, con finestre da 0,28 a 1,02. Da quella corsa si possono usare ciclo e impronte, **non** velocità e rapporto.

`Pre-Landing Review: No issues found.` Gate edits: none: nessuna prova tolta o allentata. Le righe cambiate nelle prove vecchie sono più precise (`FNX|MISSING`, `FNX|REFERENCE`), perché ora esistono anche quelle con `ALLCORES`.

PULITO
