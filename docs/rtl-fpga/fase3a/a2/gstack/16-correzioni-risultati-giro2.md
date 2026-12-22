# A2, risultati: correzioni dopo il giro 2 (22/12/2026)

Giro 2 sui risultati: **PULITO** per tutti e due. `15c-review-risultati.md` (gstack `review`, full,
`--all-specialists`, specialisti in linea) 0 MEDI e 2 BASSI; `15b-revisore-esterno-risultati.md` (revisore esterno)
2 MEDI e 3 BASSI. Tutti i numeri delle tabelle sono stati rifatti dai due con programmi propri: giusti.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (MISURATO):** 5 compilazioni nuove (`lab/rtl-fpga/fase3a/risultati/a2-misura-extra/`, uscita 0):
  oggi k 96 sulla divisione s2 ricostruita (ridà VCPL 5.662, km1 113.786 e 34.883 parole, come `oggi-k96-b-s2`), e A2
  sulle divisioni s2 e s3 di oggi a k 80 e a k 96. `a2/divisione_da_b.py` prova la sua costruzione su `div-oggi.pkl`
  prima di usarla. `otto.py` e `otto.awk` uguali sulle 5 uscite. `a2/confronto_extra.py` rifà la tabella.
- **Verificato (eseguito):** `a2/prova_controllo.sh` OK; 9 mutanti dell'awk presi su 9 (senza righe doppie, senza
  condizione sul leggero, `>=`, `<=`, scelta di oggi rovesciata, senza leggero ≤ pesante, "tiene" sempre, `END` senza
  `fermo`, senza la forma dei numeri).
- **NON verificato:** perché scende il VCPL (ora si sa che succede su tutte e 3 le divisioni).

## Rilievi e correzioni

| Rilievo | Voto | Correzione |
| --- | --- | --- |
| 15b M1: il "passa" di A2 (a) poggia su una sola divisione | MEDIO | misurato: A2 su s2 e s3 di oggi, a k 80 e 96; A2 alza il pesante di +0,24 a +0,45 e abbassa il VCPL in tutte e 6 le coppie (tabella nuova, sez. 1) |
| 15b M2: l'awk accetta `inf`, `nan`, testo attaccato | MEDIO | forma dei numeri controllata (e t_x sotto il ciclo); casi `inf`, `nan`, `testo` nella prova |
| 15b B2, 15c B1: dopo un FERMO l'awk stampa lo stesso il verdetto | BASSO | `fermo` e `exit 2` anche in `END`; la prova controlla che non stampi `CONTROLLO` |
| 15b B3: 6 mutanti dell'awk passano la prova | BASSO | casi nuovi: riga doppia al posto di un'altra, leggero > pesante, riga vuota, "A2 uguale a oggi" → piano B, "meglio nel pesante, peggio nel leggero" → piano B (anche con `verdetto.py`); 9 mutanti presi su 9 |
| 15b B1, 15c B2: "con la (b) il VCPL non scende" vale solo a k 96 | BASSO | "dipende da k": a k 96 no, a k 80 sì |
| 15c aperto 1: la divisione s2 riusata è quella che KaHyPar rifarebbe? | aperto | resta: la conferma indiretta è che oggi su s2 ricostruita ridà esattamente 5.662 |
| 15b aperto: oggi a0 uguale a oggi (b) seme 1 | aperto | resta come nel piano (visto nel codice di `misura.py`) |
