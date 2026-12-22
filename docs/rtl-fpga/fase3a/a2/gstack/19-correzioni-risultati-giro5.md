# A2, risultati: correzioni dopo il giro 5 (22/12/2026)

Giro 5 sui risultati: **PULITO** per tutti e due. `18c-review-risultati.md` (gstack `review`, full,
`--all-specialists`, specialisti in linea) 0 MEDI e 2 BASSI; `18b-revisore-esterno-risultati.md` (revisore esterno)
1 MEDIO e 4 BASSI. Nessun numero sbagliato: il revisore esterno ha rifatto tutti i numeri dalle 22 matrici e dai
VCPL. Cinque giri di fila sui risultati, tutti puliti.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (eseguito):** `a2/prova_controllo.sh` OK con il caso nuovo `a0leggero` (9 casi in tutto);
  `a2/mutanti_controllo.sh`, nuovo, salva i mutanti dell'awk nel repo: **18 presi su 18**
  (`lab/rtl-fpga/fase3a/risultati/a2-mutanti-controllo.txt`).
- **NON verificato:** gli spareggi a parità esatta nella prova dell'awk (li prova `prova_verdetto.sh` su
  `verdetto.py`, che dà il verdetto).

## Rilievi e correzioni

| Rilievo | Voto | Correzione |
| --- | --- | --- |
| 18b M1, 18c aperto: a0 tolto dal minimo leggero di oggi (b) sfugge | MEDIO | caso `a0leggero` (→ tiene; il mutante dà piano B), mutante preso |
| 18b B3, 18c B1: "su 5 casi" e "14 mutanti" non aggiornati né rifacibili | BASSO | "9 casi"; i mutanti sono ora in `a2/mutanti_controllo.sh` con la loro uscita salvata (18 su 18) |
| 18c B2, 18b B2: "nei dati veri non ci sono parità" non è vero alla lettera; lo spareggio con a0 minimo di (a) e (b) succede spesso | BASSO | commento corretto: "nessuno spareggio decide l'esito nei dati veri"; gli spareggi non sono nella prova dell'awk perché li prova `prova_verdetto.sh` su `verdetto.py`, che dà il verdetto |
| 18b B4: campi a 375 MHz dal minimo del pesante al massimo del leggero, senza dirlo | BASSO | pesante e leggero scritti a parte |
| 18b B5: su s3 il calo del VCPL sta dentro il rumore d'ordine | BASSO | scritto (−8/−9 % contro 13-16 % fra ordini); il guadagno di margine resta |
