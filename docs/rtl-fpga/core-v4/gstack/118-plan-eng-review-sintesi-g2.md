# Sintesi di prova, giro 2: gstack `plan-eng-review` completa (23/12/2026)

**Esito: NON PULITO.** 0 CRITICI, 2 ALTI, 2 MEDI, 0 BASSI. Istanza di Claude nuova, su piano e codice `cc6515b2`. Questo file riassume il suo rapporto: voti e prove sono i suoi.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: prove del repo rifatte (rapporti, regola, comandi AWS, macchina finta con il kit vero, lint), costo in due modi, kit AWS letto, percorsi con Yosys e un modello di tempi suo.
- NON verificato: Vivado vero; `prove_cl4.py`, guasti e `prove4.py` non rilanciati.

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| A1 | O manca: con 250 al suo posto quasi tutto diventa "incerto" (`regola.py 200 200`), e D4 dice di usare solo C. O preso dalla porta dell'host o dal buffer: `regola.py 165 200 170` dà V4, con O vero 200 dà SOTTO | O è un minimo: il più alto fra i pezzi di oggi nella stessa corsa e la corsa P10. I controesempi sono in `regola.py --prova` |
| A2 | consegna: 28 livelli di LUT per scegliere il lotto; raccolta: 21 per prendere la parola di un core; la ALU ne ha 7 (Yosys) | logica ad albero e indice; uguale a prima per tutti gli ingressi (`equivalenze.py`). Il controllo dei livelli è ora in `stima_yosys.py` |
| M1 | l'inizio del periodo, uguale nei due core, contava "solo v4" | classe "oggi", e `pcnt` nel pezzo stato |
| M2 | le righe dell'area filtrate e tagliate a 20 perdevano raccolta e consegna | una riga per nome; la prova usa un rapporto finto con 64 core |
