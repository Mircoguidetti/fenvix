# A2, correzioni dopo il giro 6 (21/12/2026)

Rilievi dei tre rapporti del giro 6 (`06-plan-eng-review.md`, `06b-revisore-esterno.md`, `06c-review-verdetto.md`) e
cosa è cambiato. Le correzioni passano dal giro 7 (revisori nuovi).

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (MISURATO, eseguito):**
  - `bash lab/rtl-fpga/fase3a/a2/prova_verdetto.sh` → `PROVA VERDETTO: OK`;
  - `python3 -I lab/rtl-fpga/fase3a/a2/mutanti_verdetto.py 4` → 47 mutanti presi su 47 (i 21 di 06c, i 35 di 06b
    che si applicano ancora, altri nuovi per i controlli aggiunti; uscita in
    `lab/rtl-fpga/fase3a/risultati/a2-mutanti-verdetto.txt`);
  - il "per caso" del programma nuovo sui due casi della prova: 5,2 % senza rumore del seme e 9,6 % con il seme 4
    volte l'ordine; il `nullo.py` del revisore 06 dava 5,3 e 9,5 % (STIMATO tutti e due: stesso modello).
- **NON verificato:** quanto valgono davvero sa e sb sul 64 core (si sa solo con le compilazioni del passo 4); il
  modello normale del rumore è una scelta.

## Rilievi e correzioni

| Rilievo | Voto | Correzione | Prova |
| --- | --- | --- | --- |
| 06c R1, 06b BASSO 1, 06 BASSO 2: `nan`/`inf` passano | ALTO | `math.isfinite` su tutti e 3 i numeri; anche t_x ≥ 0 | casi 17 della prova: 9 righe sbagliate escono con 2; mutanti M14c, M14b |
| 06c R2, 06b MEDIO 1: la prova prende pochi mutanti | MEDIO | 10 casi nuovi (8-17) nella prova; `a2/mutanti_verdetto.py` nel repo | 47 su 47 |
| 06c R3: dati mancanti o obiettivo 0 → traceback | BASSO | `ciclo_ns` e `leggi` escono con 2; obiettivo deve essere finito e > 0 | caso 17: 4 casi; mutante M22 |
| 06c R4: rumore uniforme senza commento | BASSO | la simulazione è stata rifatta (riga sotto) e commentata | docstring di `per_caso` |
| 06 MEDIO 1: "per caso" quasi costante | MEDIO | `per_caso` con due rumori presi dai dati: sa da oggi (a), sb da oggi (b) tolto sa; A2 (a) sulla divisione di oggi, A2 (b) su divisioni nuove (il modello `nullo.py` del giro 6); avviso con 3 VCPL uguali; piano r. 123-131 | caso 16: 5,2 % e 9,6 %; caso 8: 0,0 % e AVVISO; mutanti M16, M17, M17b-d, M36 |
| 06 aperto 1: l'ordine da solo può non fare rumore | aperto | avviso nel programma; nel piano anche oggi (a) cambia i nomi dei contatori nei due ordini mescolati | si decide con la misura (passo 4) |
| 06 aperto 2: "per caso" è per k | aperto | il piano dice che per il verdetto sta fra p² e p | testo |
| 06 BASSO 1: nessun caso "solo A2 (b)" | BASSO | casi 10 e 11 | mutanti M19, M8 |
| 06 BASSO 3: B1 è già dentro il verdetto | BASSO | sez. 5 riscritta: B1 non è un piano B a parte | testo |
| 06 BASSO 4, 06b aperto 3: chi scrive l'ingresso di `verdetto.py` | BASSO | passo 5: `misura.py` scrive le righe, `otto.py` dà solo t_x `lo` e `hi`; campi e verdetto solo in `verdetto.py` | testo |
| 06b BASSO 2: "tempo per ciclo" contro "margine" | BASSO | r. 93 riscritta: si decide con il margine, e perché | testo |
| 06b BASSO 3: init dei registri che non cambiano, forma delle memorie | BASSO | passo 3: confronto per nome di tutte le `reg` e `mem` non contatori | da provare con i mutanti del passo 3 |
| 06b aperto 1: controllo nodo per nodo come esistenza | aperto | passo 3: mappa unica dalle radici (next, `memw`, uscite) all'indietro; mutante "copia morta" | da provare con `uguali.py` |
| 06b aperto 2: a0 = oggi (b) con il seme 1 | aperto | resta: si controlla una volta nel passo 4 (stesse `coppie`, stesso VCPL) | misura |
| 06b TX: quali formule di `otto.py` | BASSO | sez. 3: TX_LEGGERO = `lo`, TX_PESANTE = `hi` del modo PCIM diretto, con K, ΔS e L_r scritti | testo |
| 06b MEDIO 2 (passo 3 senza mutanti per init, `memw`, interi, altri next) | MEDIO | passo 3: 6 mutanti nuovi nell'elenco | da provare con `uguali.py` |

Un mutante del primo giro di questa correzione (lo scarto fra leggero e pesante nella simulazione ignorato)
sfuggiva: non cambia niente, perché uno scarto fisso non cambia nessun giudizio. Lo scarto è stato tolto dal
programma (codice morto) e il mutante dall'elenco.
