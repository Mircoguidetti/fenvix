# Codice e risultati, giro 2 (commit 3b10081e)
Due revisori nuovi, altre istanze di Claude, con i soli file, i registri delle prove e la domanda. Riassunto fedele. Voti: critici/alti/medi/bassi. Le corse lunghe erano ancora in corso, e il documento lo diceva.

## Skill gstack `review`, completa: 0/0/1/3, **PULITO**
Gli specialisti li ha fatti da solo, senza altre istanze (richiesto da noi: più debole). Non eseguiti i passi della skill che scrivono fuori o contattano servizi.
1. **MEDIO.** `host_faults.py` "dopo" girava su un albero di qualche commit prima, senza la prova della corsia fra quelle dei guasti: 4 guasti non visti che con le prove finali si vedono o sono noti. Corretto: albero rifatto sul commit finito e prova rilanciata.
2. **BASSO.** "Sette tipi di guasto, tre visti dal nucleo": sono nove, sette visti (provati da lui uno alla volta). Corretto, anche nel commento di `faults.py`.
3. **BASSO.** `owners_faults.py`: 1 guasto non si compila, prima e dopo. Corretto.
4. **BASSO.** "Ogni giro ha due revisori" non vale per il giro 2 del piano. Corretto: l'eccezione è scritta.

Eseguito da lui: `same.py` intero (28.193.364 parole uguali; con un guasto messo da lui in `image.c` cambiano), `run_tests.py lane`, `opening.py --scan`, numeri del documento contro i registri.

## Revisore esterno nuovo: 0/0/1/4, **PULITO**
1. **MEDIO.** Nei 450 cicli di lr10 il chip è in reset per 378: il documento non lo diceva. Corretto.
2. **BASSO.** Lo stesso conto dei tipi di guasto. Corretto.
3. **BASSO.** "509 casi" e "244 richieste" non sono due gruppi separati. Corretto.
4. **BASSO.** Le parole si confrontano solo per gli 860 programmi accettati. Corretto.
5. **BASSO.** `owners_faults.py`: 3 guasti non finiscono e 1 non si compila. Corretto.

Anche lui ha visto l'albero vecchio di `host_faults.py`. Nessuno dei due ha rifatto lr10 né le prove lunghe degli altri. Per la CL con ASan non c'era un registro: era stata guardata sullo schermo, 4 sequenze giuste; il revisore ne ha rifatta una, giusta.
