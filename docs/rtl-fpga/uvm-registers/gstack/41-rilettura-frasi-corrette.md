## Cosa ha verificato / cosa NON ha verificato

Revisore esterno (un'altra istanza di Claude), 25/12/2026, commit `e27e5084`. Lette solo le frasi di `RISULTATI.md` cambiate da `2edad2a8`.

**Verificato:**
- **File cambiati dopo `ef3cb1ef`:** `git diff --name-only` su `g1-g2` e `uvm-registers` dà `list_binds.py`, `prova_binds.py`, `prova_faults.py` e `g3/prova_g3_uvm.py`. In quest'ultimo cambia solo il controllo di `g3_idle_arbiter` (la riga dei conti cercata per nome), come dice la riga 5 della tabella. La frase è vera.
- **`rifai_g12.sh`, circa 4 ore e un quarto:** passi sommati come li mette in fila lo script, con il più lungo di ogni gruppo: 797 + 1.675 + 5.439 + 4.154 + 173 + 418 + 1.609 + 1.083 = 15.348 s, cioè 4,26 ore. `vecchio` 5.439 s, cioè 1,51 ore. Vero.
- **`rifai_uvm.sh`, circa un'ora:** 19:00:56-19:48:25 sono 2.849 s, più 513 s di `g3` = 3.362 s, cioè 56 minuti. Vero.
- **I 28-47 minuti del 22/12** sono all'inizio di `rifai_g12.sh`, con quella data. I core sono 4 (`nproc`). Vero.
- **Riga "Finale, con il foglio":** `gstack/39` ha 0C 0A 0M 1B, pulito; `gstack/40` ha 0C 0A 0M 2B, pulito. Le colonne sono giuste.

**NON verificato:** non ho rifatto nessuna prova, ho letto i log. L'ora di inizio 19:00:56 di `rifai_uvm.sh` viene dall'incarico (`runA.sh` e `runB.sh` hanno la stessa ora); la fine è la data di `f6.log`. Le 4 ore e un quarto sono una somma di passi misurati in tre gruppi, non una corsa sola. Non ho controllato se durante `g3` (21:42-21:51) giravano altre prove. Che i guasti dell'elenco siano stati rifatti non l'ho ricontrollato qui.

## Rilievi
Nessuno.

## Conteggio
0 CRITICI, 0 ALTI, 0 MEDI, 0 BASSI.

**PULITO**
