# Giro 1 sul codice: gstack `review`, commit cea6e9a5 (25/12/2026)
Skill `review` completa in modo degradato (clonata, non installata; un solo specialista in questa versione, `cross-cutting.md`; Codex non c'è). Riassunto del rapporto del revisore.

**NON PULITO: 0 CRITICO, 1 ALTO, 2 MEDIO, 2 BASSO.**

| Voto | Dove | Rilievo e prova | Correzione |
| --- | --- | --- | --- |
| ALTO | `compare.py`, `runs.sh` | Alla fine il guscio scrive la sua riga `guscio FnxTop: N Vcycle` su un altro canale, nello stesso file: cade in mezzo a una riga a metà. Provato con un guscio vero di un chip piccolo (200.000 cicli: impronta uguale, verdetto DIFFERENT) e con 44 log veri ristampati: 0 su 44 uguali, e in 3 anche il conteggio degli errori cambia. Falso allarme, non falso "uguale" | `stdbuf -oL` in `runs.sh`: 44 su 44. Fatta. La corsa GitHub 51779571471 fermata prima delle corse e rilanciata |
| MEDIO | `check_results.py`, `ports.py` | L'impronta contiene la porta che sceglie il guasto: il controllo "i guasti a caso cambiano qualcosa" non può fallire. I guasti 1, 3, 6 e 7 a 10.000 cicli non cambiavano niente | impronta delle sole uscite, a parte; ogni guasto deve essere diverso dal guasto 0; ingressi a caso cambiati perché i core si scambino blocchi |
| MEDIO | `compare.py`, `check_results.py` | Niente dice che il secondo lato era il guscio, né che era quello della prova 2: chip contro chip chiudeva le prove 3 e 4c | cicli del motore sui due lati, impronta del guscio in ogni file, controllate |
| BASSO | `check_results.py` | traffico non controllato in 2b | soglia aggiunta |
| BASSO | `PIANO.md` | macchine GitHub e cicli della prova 6 diversi dal codice | piano corretto |

Provato e a posto: catena intera su un chip piccolo (conversione, `genera_fast.py`, costruzione, ingressi a caso nei 3 modi), `defect.py` (un solo ciclo diverso su 2.000), `z_readers.py`.
