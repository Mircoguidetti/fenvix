# Sintesi di prova, giro 3: gstack `plan-eng-review` completa (23/12/2026)

**Esito: PULITO** (0 CRITICI, 0 ALTI), 3 MEDI, 1 BASSO. Istanza di Claude nuova, su piano e codice `0a96ded8`. Questo file riassume il suo rapporto: voti e prove sono i suoi.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: rapporti, regola, equivalenze, lint, 84 casi della CL, comandi AWS, macchina finta con il kit vero, costi, percorsi per classe sulla CL 2 × 2 con conti suoi.
- NON verificato: Vivado vero; guasti e area per intero; `prove4.py` solo su una sua variante.

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| M1 | INCERTO dà sempre la colpa a raccolta e consegna: `regola.py 190 195 250 240`, con lo scambio a 250 | `regola.py` nomina solo chi va piano; la prova controlla il testo su tutta la griglia |
| M2 | un registro solo dalla consegna ai 64 core, e quel percorso conta contro la v4 anche se la B ne avrebbe uno simile | DT registri, come nella raccolta; il testo di SOTTO lo ricorda |
| M3 | "nessun pezzo troppo lento" vale solo con 0,20 ns di filo: con 0,30 la consegna è a 1,14 | decisione in due cicli (consegna 0,77-0,98); tabella con tre fili nel piano §6 |
| B1 | la soglia del controllo gratis (10 %) non è quella della regola; i percorsi fra pezzi non si vedono | limite 1,05 per "solo v4", peggiore di ogni classe nella CL intera |
