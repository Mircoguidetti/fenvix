# Piano corto: caccia agli errori silenziosi del traduttore

## Cosa ha verificato / cosa NON ha verificato
- Verificato: come lavora il giudice (`front/check.py`, `front/bench.py`) e quali errori sono già noti (`docs/rtl-fpga/traduttore-radice/CONSEGNA.md`, `gstack/21-24`).
- NON verificato: quanti errori restano. Una caccia può dire "ho trovato", mai "non ce ne sono altri".

## Obiettivo
Trovare circuiti in cui la traduzione dà un risultato diverso da Verilator 5.054 senza avviso. Solo trovare e spiegare: il codice di `front/` non si tocca.

## Che cosa conta come errore
- Sì: `DIFFERENZA` e `DUE RISPOSTE SENZA AVVISO`.
- No: `VERILATOR HA DUE RISPOSTE`, `FERMATO`, `SENZA RIFERIMENTO`.
- A parte: `0 differenze` con `NOT COMPARED` (provato solo in parte) e i casi in cui il giudice stesso si rompe.

## Dove cercare
Il traduttore legge l'albero di Verilator dopo il passo `active`. Ne seguono tre zone:
1. errori del traduttore nel leggere quell'albero: 13 argomenti del linguaggio, circuiti scritti a mano (`cases/`);
2. passi di Verilator che vengono dopo `active` e cambiano il risultato: circuiti fatti apposta per quei passi (`cases/late_rewrites.sv`, `cases/int_types.sv`), scelti leggendo il codice di Verilator e le correzioni uscite dopo la 5.054;
3. incroci: ogni modo di fare un valore, per ogni modo di usarlo, per ogni strada fra i due, per 15 larghezze (`sweep.py`). Non è un generatore a caso: è una tabella completa.
Gli errori che Verilator fa prima di `active` non si possono vedere con questo giudice: è scritto come limite.

## Come si tratta un "diverso"
1. Si riduce al minimo in `findings/`.
2. Si calcola a mano la risposta dello standard IEEE 1800.
3. Lo rifà un lettore nuovo che riceve solo file e comando.
4. Si scrivono file, comando, le due risposte e la causa probabile con file e riga.
5. Commit e push.
Due casi con la stessa causa sono un errore solo, con più forme.

## Consegna
`RISULTATI.md` (errori dal più grave, tabella per argomento, limiti), `results.tsv` con l'esito di ogni circuito, commit e push almeno ogni 30 minuti. Alla fine revisione gstack e un revisore esterno.

## Fuori dal piano
Correggere il traduttore, segnalare i difetti a chi fa Verilator, provare chip pubblici, spendere, usare GitHub Actions.
