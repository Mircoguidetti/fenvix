# Sintesi di prova, giro 10: gstack `review` completa, tutti gli specialisti (23/12/2026)

**Esito: PULITO** (0 CRITICI, 0 ALTI), 4 MEDI, 2 BASSI. Istanza di Claude nuova, su `2d80fd0b`. Questo file riassume il suo rapporto: voti e prove sono i suoi.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: la maschera degli errori dopo il reset (180 prove per HR = 0 e HR = 1); i cicli delle copie; i banchi nuovi con guasti suoi. Nessun errore del circuito oltre a B1: i medi sono buchi delle prove.
- NON verificato: Vivado, 8 × 8, chip veri, prove lunghe intere.

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| M1 | il guasto "preparazione corta" (NPREP = 2) fa fermare il simulatore, e `guasti4.py` aspetta per sempre | NPREP = 3 (preso); ogni guasto gira in un processo suo, e se muore lo dice |
| M2 | il banco del ponte non si accorge di un blocco: il limite è 600.000 cicli e il reset arriva prima. Due guasti suoi passano | limiti di 400 cicli (PCIS) e 60 (OCL) senza che niente vada avanti; i due guasti sono nella lista |
| M3 | il banco della porta fa il reset solo a cose finite: tolto ogni reset dai registri nuovi, passa lo stesso | reset in ogni momento, con richieste in viaggio; sei guasti di reset nella lista |
| M4 | `larghi` non vede un filo verso tutti i nodi (un registro con il nome di due core) | corretto, si ferma se un registro resta in due core; il caso è in `--prova-larghi` |
| B1 | scritture a cavallo del reset | come nel file 142 |
| B2 | avviso di `regola.py` inesatto | come nel file 142 |
