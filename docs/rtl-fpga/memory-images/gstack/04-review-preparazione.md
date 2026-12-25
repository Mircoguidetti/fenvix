# Revisione della preparazione dell'innesto (25/12/2026)

## Cosa ha verificato / cosa NON ha verificato
**Verificato:** le modifiche in `lab/rtl-fpga/memory-images/ported/`, le prove cambiate in `proofs/`, i circuiti nuovi, i programmi per GitHub Actions, con esperimenti dei revisori. Le correzioni di ogni giro sono state rilette nel giro dopo.
**NON verificato:** i lavori su GitHub mentre erano in coda; una FPGA vera; i file degli altri cambiati dopo i commit scritti in `PREPARAZIONE-INNESTO.md`.

Skill gstack: `review` completa (1.114.1.0, con `--all-specialists`): in quella versione gli specialisti sono un solo lettore trasversale (`specialists/cross-cutting.md`). Codex non è installato: il revisore esterno è ogni volta un'istanza nuova di Claude che riceve solo i file e la domanda. Dal giro 4 le correzioni erano piccole: un revisore nuovo solo, che seguiva anche il metodo del lettore trasversale.

| Giro | Chi | Critici | Alti | Medi | Bassi | Esito |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | lettore trasversale + esterno | 0 | 0 | 3 | 2 | corretti |
| 2 | lettore trasversale + esterno, sulle correzioni | 0 | 0 | 1 | 2 | corretti |
| 3 | lettore trasversale + esterno, sulle correzioni | 0 | 1 | 1 | 4 | corretti |
| 4 | esterno, sulle correzioni | 0 | 0 | 1 | 1 | **pulito**; corretti lo stesso |
| 5 | esterno, sulle correzioni | 0 | 0 | 1 | 1 | **pulito**; corretti lo stesso |
| 6 | esterno, sulle correzioni | 0 | 0 | 0 | 1 | **pulito** |

## Che cosa è stato trovato
**Giro 1**
- MEDIO: un innesto che perde i lotti del compilatore passava in silenzio.
- MEDIO: il contenuto perso solo nella strada di riserva ("il programma di oggi") non si vedeva. Prova aggiunta in `test_batches.py`.
- MEDIO: nel README mancava il passo dello scambio (`make_rtl.py`).
- BASSO: gli indirizzi calcolati delle letture anticipate erano poco provati: circuito `wide_early.sv`.
- BASSO: un calcolo si faceva anche nei circuiti senza immagini.

**Giro 2**
- MEDIO: la modifica 2 apre anche due compilatori vecchi (`compila_fpga.py` con 1 FPGA, `compila_v2.py`), e nessuna prova dava loro un'immagine.
- BASSO: `prefixes.py` si interrompeva se mancava l'intera cartella di una prova.
- BASSO: a `opening.py` mancavano le righe per i file nati dopo: `ported/paths.txt`.

**Giro 3**
- ALTO: uno degli errori nuovi cercava un testo che nell'albero vecchio non c'è, e `faults.py` si fermava a metà. Adesso i testi si cercano tutti prima di cominciare.
- MEDIO: nei due compilatori vecchi si provava un circuito con una memoria sola. **Metodo cambiato:** tutti i 43 circuiti passano anche da loro.
- BASSO, quattro: tre su motivi sbagliati in `ported/paths.txt`; uno su due righe vecchie in `proofs/paths.txt`.

**Giro 4**
- MEDIO: ai compilatori vecchi non si chiedeva di rifiutare un'immagine nuova dove la memoria non si può cambiare. **Metodo cambiato:** un solo ciclo, le stesse domande a tutti e tre.
- BASSO: un nome sparito dai loro programmi non si vedeva.

**Giro 5**
- MEDIO: nel ciclo nuovo il conto delle letture anticipate guardava anche i programmi con 1 FPGA.
- BASSO: una fermata nascondeva gli errori già trovati.

**Giro 6**
- BASSO, **non corretto e scritto qui**: se un modello si ferma con un errore mentre fa girare il programma di un compilatore vecchio, `compiled.py` finisce lì e non elenca gli altri errori. Il circuito risulta comunque sbagliato: si perde solo il dettaglio. Il compilatore di oggi si comportava già così.
