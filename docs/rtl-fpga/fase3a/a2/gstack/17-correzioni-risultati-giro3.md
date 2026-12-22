# A2, risultati: correzioni dopo il giro 3 (22/12/2026)

Giro 3 sui risultati: **PULITO** per tutti e due. `16c-review-risultati.md` (gstack `review`, full,
`--all-specialists`, specialisti in linea) 0 MEDI e 2 BASSI; `16b-revisore-esterno-risultati.md` (revisore esterno)
1 MEDIO e 1 BASSO. Tutti e due hanno rifatto la tabella delle altre divisioni con un proprio programma: giusta; tutti
e due confermano che `divisione_da_b.py` costruisce la divisione giusta (16c anche dal codice di `dividi_fpga.py`).

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (eseguito):** `a2/prova_controllo.sh` OK con 3 casi sintetici nuovi e VCPL 0; 5 mutanti nuovi
  dell'awk presi su 5 (passa con un solo k, "leggero meglio" al posto di "non peggio", scelta di oggi con il massimo,
  VCPL 0 accettato, a0 tolto dal minimo di oggi (b)); in tutto 14 su 14. `divisione_da_b.py` si ferma con 2 su
  `div-A2-s2.pkl` e ridà lo stesso file di prima su `div-oggi-s3.pkl` (sha256 `b964fb88...`).
- **NON verificato:** gli ordini a1 e a2 sulle divisioni s2 e s3 (aperto, sotto).

## Rilievi e correzioni

| Rilievo | Voto | Correzione |
| --- | --- | --- |
| 16b M1, 16c B1: la prova del controllo non prende molti mutanti della regola | MEDIO | casi sintetici: passa solo a k 80 → piano B; pesante meglio e leggero uguale → tiene; minimo e massimo che scelgono divisioni diverse → tiene; tutti confrontati anche con `verdetto.py`; VCPL 0 → 2 |
| 16c B2: `divisione_da_b.py` accetta una divisione di A2 | BASSO | si ferma con 2 se B non ha i contatori di oggi o ha registri `count_pacco_` |
| 16b B1: "uscita 0" delle 5 corse in più non scritta da nessuna parte | BASSO | comandi in `a2/corse_extra.sh` (ora scrive il codice d'uscita); nota in `corse.log`: un `.txt` esiste solo dopo `misura.py ... && mv` |
| 16c note: commento della prova vecchio, 0,66 invece di 0,63, regola `fermo` mai usata | nota | corretti; la regola tolta |
| 16c aperto, 16b aperto: quanto reggono gli aumenti su s2 e s3 con altri ordini | aperto | resta: lo direbbero 4-8 compilazioni con gli ordini a1 e a2 su s2 e s3; non entra nel verdetto |
