# gstack `review` completa, giro 2 (25/12/2026)

gstack 1.111.7.0, skill `review` seguita per intero da un'altra istanza di Claude (`gstack-skill-start --skill review`; passi 0-5.8; i 10 specialisti in fila; passo Codex saltato: il revisore esterno è a parte, `06-revisore-esterno-giro2.md`). Sola lettura. Bersaglio: le due cartelle dopo le correzioni del giro 1 e la corsa di controllo a 5 stadi. Ha rifatto `make_results.sh` in una copia (uscite uguali byte per byte) e cinque errori messi apposta (tutti presi). Ha creato e tolto subito una cartella `__pycache__` nel repository; `git status` uguale a prima.

**Esito: PULITO. 0 critici, 0 alti, 1 medio, 5 bassi.**

| # | Voto | Rilievo (con la prova del revisore) | Che cosa ho fatto |
| --- | --- | --- | --- |
| M1 | MEDIO | Il −2,4 % del calcolo era scritto come sicuro e come effetto del peso. Per tentativo: 2.620/2.322/2.676 contro 2.392/2.494/2.557; con il tentativo 2 la pesata perde (+7,4 %); una FPGA sola cambia di 304-354 cicli fra i tentativi; la mediana a 5 stadi è uguale (2.221 e 2.221,5) | riscritto in apertura, §1 e §2: sicuro è solo il −3,8 % di istruzioni; il calcolo "non distinguibile dal caso"; numeri per tentativo in `results/compare.txt` |
| L1 | BASSO | Percentuali, differenze e ultimi invii per tentativo erano letti a mano dai rapporti (stessa classe del rilievo 17 del giro 1) | **metodo cambiato:** `compare.py` + `compare.jq` stampano quei numeri; `check_numbers.py` controlla che ogni numero del foglio sia in un risultato stampato o in `cited.csv`; `make_results.sh` lo fa girare alla fine |
| L2 | BASSO | "3546 compare solo in `fase2/REGISTRI.md`" falso: 20 file, due come cicli del Rocket a 64 core | frase corretta |
| L3 | BASSO | "peso perfetto 2.102-2.191" usava lo squilibrio di un altro chip | ora da 1,068 a 1,000: 2.127-2.203 |
| L4 | BASSO | `make_results.sh`: il 698 scritto a mano falliva in silenzio; nomi fissi in `/tmp`; risultati sovrascritti prima del confronto | i due ultimi invii si leggono dai rapporti, con un controllo su `numbers.csv`; cartella temporanea propria; `results/` si aggiorna solo se tutto è uguale |
| L5 | BASSO | I registri salvati vengono da una versione di `weighted_split.py` senza `SPLIT_SEED` | scritto nel README (senza `SPLIT_SEED` la sostituzione non cambia niente) |

Il controllo nuovo ha trovato anche un numero sbagliato che nessun revisore aveva visto: "4-7,5 %" per la distanza fra calendario e limite. Rifatto con un programma (`bound_gap.py`, secondo modo con `jq`): 0,1-6,9 %. Corretto nel foglio e in `01-office-hours.md`.
