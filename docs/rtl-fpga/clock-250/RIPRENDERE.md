# Da dove riprendere (27/12/2026, 14:30)

Fermato da Mirco per oggi. Il lavoro è salvato sul ramo `claude/project-thread-2mzare`, **non ancora su `claude/agenti`**. Nessuna sintesi, nessuna spesa.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato:** quello che dice `RISULTATI.md`. Il circuito non cambia più dalla corsa 11; dopo sono cambiati solo prove, liste e fogli.
- **NON verificato:** le parti 18 e 19 su 20 di `circuit_faults.py` (corsa GitHub 52065210872); le ultime correzioni non sono ancora state rilette da un revisore.

## Resta da fare, in ordine
1. Leggere le parti 18 e 19. Se non c'è nessun `UNDECLARED` o `STALE` nuovo, i conti sono 198 visti e 109 non visti su 307: togliere i due "da ricontrollare" e il "da completare" dai fogli (`RISULTATI.md` qui e in `../f2-exchange-prep/`), e scrivere le 20 parti in `lab/rtl-fpga/f2-exchange-prep/results/circuit_faults.txt`.
2. Rifare `clock-250/github/collect.py` con tutte le corse, compresa 52065210872.
3. Giro 12: gstack e un revisore esterno nuovo, su quello che è cambiato dopo il commit `6ebe83e57`.
4. Riempire `@COMUNE@` e `@GIRI@` in `RISULTATI.md`, unire `claude/agenti`, controllare che non ci siano segreti, salvare su `claude/agenti`.
5. Dire al coordinatore il commit e le note per l'idea 4 (`RISULTATI.md`, punto 5; bozza in `/mnt/project-files/clock-250/idea-4-draft.patch`), poi il risultato a Mirco.
