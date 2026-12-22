# A2, risultati: correzioni dopo il giro 4 (22/12/2026)

Giro 4 sui risultati: **PULITO** per tutti e due. `17c-review-risultati.md` (gstack `review`, full,
`--all-specialists`, specialisti in linea) **0 rilievi**; `17b-revisore-esterno-risultati.md` (revisore esterno)
1 MEDIO e 3 BASSI, nessun numero sbagliato: il revisore ha rifatto tutti i numeri del documento dalle uscite grezze.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (eseguito):** `a2/prova_controllo.sh` OK con 3 casi sintetici nuovi (8 in tutto); i 3 mutanti del
  17b (scelta di oggi con il leggero, solo la divisione (a), "non passa" a k 80 ignorato) e quello del 17c ("non
  passa" a k 96 ignorato) presi.
- **NON verificato:** perché scende il VCPL (proposta a parte, ora con e senza spostamento).

## Rilievi e correzioni

| Rilievo | Voto | Correzione |
| --- | --- | --- |
| 17b M1, 17c aperti 1-2: la prova del controllo non prende "passa solo a k 96", "passa solo A2 (b)", "scelta di oggi col leggero" | MEDIO | casi `solo96` (→ piano B), `solob` (→ tiene), `sceltaleggero` (→ tiene), confrontati anche con `verdetto.py`; mutanti presi |
| 17b B1: "con la (b) a k 80 sì" non segue la regola dei campi | BASSO | "i campi si sovrappongono a tutti e due i k: uguale"; scritto a parte che a k 80 due semi su tre stanno sotto oggi |
| 17b B2: il numero "per caso" non sta accanto al verdetto | BASSO | accanto al verdetto in cima (al più 5,48 %) e accanto a "A2 passa" (12,57 % e 5,48 %) |
| 17b B3: parità esatte non provate nella prova del controllo | BASSO | non corretto: le prova `a2/prova_verdetto.sh` su `verdetto.py`, che dà il verdetto; nei dati veri non ci sono margini uguali. Scritto in testa alla prova |
| 17b aperto: il calo del VCPL della FPGA 3 c'è solo con lo spostamento | aperto → scritto | la proposta "solo `mbus` o solo `sbus`" guarda con e senza spostamento |
| 17c note: controllo "contatori" di `divisione_da_b.py` vero anche per A2; `otto.py` non controllato in `corse_extra.sh` | nota | il controllo intero (con `count_pacco_`) ferma A2, provato; `corse_extra.sh` non si rilancia (le uscite ci sono) |
