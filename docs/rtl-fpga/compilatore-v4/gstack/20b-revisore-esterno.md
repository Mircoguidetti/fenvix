# Revisione esterna, compilatore v4 prima parte (24/12/2026)

**Esito: NON PULITO. Critici 0, alti 2, medi 1, bassi 1.**

Commit rivisto: `53cc8cdd` (differenza da `a5e90ee0`). Non ho letto i rapporti in `gstack/`.
Nessun programma sbagliato è uscito. I due alti sono chip validi rifiutati, lo stesso tipo di difetto del giro 9.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato:** letti tutti i moduli del compilatore, la differenza, il §3, LEGGIMI e RISULTATI. Rilanciati `golden.py`, `coverage_check.py rules`, `prove.py mano`.
  305 chip miei a caso con memorie difficili (F 1-3, N 1-4, usate e no, in memoria e su disco). Tre regole nuove rotte a mano in una copia.
- **NON verificato:** `mutants`, `reasons`, `guasti` ed `errors` non rilanciati. P3, P7, P8 (chip grandi) non rifatti: solo letti i log. Non ho controllato i 9 chip dei giri 8 e 9 citati nel RISULTATI.
- `caso`, `disco`, `uguale`, `divisione`, `riparto`, `comando`, `morti` li ho lanciati solo sulla copia con la regola rotta (medio 1): tutti verdi.

I miei programmi stanno in `/tmp/rx-w/`. Prima: `. /tmp/env.sh; ulimit -v 4000000`.

## ALTO 1. La seconda sistemazione ammucchia le memorie piccole in un core solo, e il chip si rifiuta per programma troppo lungo
**Dove:** `lab/rtl-fpga/compilatore-v4/dividi4.py:82-83` (`choices`: sempre il core più pieno) e `:103-113` (`_repack`: conta le parole, non le istruzioni).
**Contro:** PIANO §3.4 ("Si rifiuta se non esiste nessuna sistemazione, o dopo 100.000 scelte cambiate") e LEGGIMI r. 36-37 ("il programma può venire più lungo, ma il chip si compila").

**Prova A**, `python t1.py` e `python t3.py`: 900 code da 8 voci x 64 bit (32 parole l'una) più una memoria da 30.000 parole che nessuno usa. F 1, toro 4x4, N 4, semi 1 2 3, `--tieni-stato-morto`. Sono 58.800 parole su 131.072 (45 %).
```
without the idle one: OK vcpl 2698 maxprog 2658 run=None
as delivered: REFUSED ... programmi oltre 4096 parole: {6: 9752} / {0: 9741} / {14: 9752}
same chip, _pack emptiest first: OK vcpl 3766 maxprog 3713 run=None
```
`run=None` vuol dire uguale all'interprete (20 cicli). Dalla riga di comando il rifiuto è lo stesso con 1 e con 2 processi, e anche con F 2.

**Prova B**, senza memorie inutili e senza `--tieni-stato-morto`, `python t9.py` e `python t5.py`: N 1, toro 4x1, memorie usate da 8185, 7172, 8179, 5960, 5047, 7672, 5203, 5255, 4983 parole più 560 code da 2 voci x 64 bit.
```
NON COMPILATO: ... programmi oltre 4096 parole: {0: 4287} / {0: 4278} / {0: 4274}
stesso chip, code divise fra i core: OK vcpl 1948 maxprog 1935 run=None
```
Anche quando compila costa: con 400 code (`t2.py`) VCPL 3.810, contro 1.711 mettendole nel core più vuoto.

**Correzione proposta:** contare anche le istruzioni di ogni memoria (`g.pesi`), con un tetto per core come fa `o8.assegna`: prima le memorie grandi, poi le piccole dove ci sono meno istruzioni.
Solo "il core più vuoto" non basta: con N 1 e memorie inutili [9185, 10874, 15682, 13684, 5475, 12628, 9080] più 750 code la regola di oggi compila e quella no (4.582 istruzioni). Aggiungere A e B alle prove e correggere la frase del §3.4.

## ALTO 2. Con più FPGA la divisione non conta le parole di memoria: chip validi rifiutati, e il motivo spiegato nel LEGGIMI è falso
**Dove:** `lab/rtl-fpga/compilatore-v4/fronte.py:100` (usa `fase2/compilatore/dividi_fpga.py`, dove i pesi sono solo operazioni). La frase falsa è LEGGIMI r. 38: "le memorie non stanno": **nessuna sistemazione esiste**.
Non viene dall'ultimo cambiamento: c'era già. La frase del LEGGIMI invece è nuova. Il limite non è scritto in nessun documento.

**Prova A**, `python f5.py`: 4 memorie da 16.000 parole, tutte lette e scritte, nessuna opzione speciale. `--F 4 --toro 4x2 --memorie-ogni 8`: 64.000 parole su 131.072 (49 %).
```
NON COMPILATO: FPGA 0: ... le memorie (48000 parole) non stanno in 1 core da 32768 parole
```
Tre memorie finiscono nella FPGA 0, una nella 1, nessuna nella 2 e nella 3. Una memoria per FPGA, data con `--divisione`, compila:
```
VCPL 186 (per FPGA [186, 150, 167, 167]) ... UGUALE all'interprete a ogni ciclo: 300 cicli, 98 registri, 4 memorie
```
**Prova B**, `python f4.py`: 16 memorie da 3.000 parole usate e due da 30.000 inutili, F 2, toro 4x2, N 4. Le due grandi vanno nella stessa FPGA e il chip è rifiutato. Con `--divisione` e una spostata: VCPL 109, uguale all'interprete per 100 cicli.
Nella stessa prova, su 400 chip a caso con al più una memoria grande inutile per FPGA, in 264 la divisione ne mette due nella stessa FPGA, dove c'è un solo core con memoria. Il chip meno pieno è al 15 %. Questi 264 li ho contati dalla divisione, non compilati.

**Nota sul voto:** il §3.2 dice di usare la divisione della fase 2 com'è, e `--divisione` permette di aggirare il problema. Resta un chip valido rifiutato, con una spiegazione falsa: per la regola data è alto.
**Correzione proposta:** quando una FPGA ha più parole di quante ne tiene, spostare gruppi di memorie nelle FPGA con posto, prima di rifiutare. Se non si fa adesso, scrivere il limite nel piano e nel LEGGIMI e dire nel messaggio che vale per *quella* divisione fra le FPGA.

## MEDIO 1. La seconda sistemazione si può togliere con più FPGA e tutte le prove restano verdi
**Dove:** `lab/rtl-fpga/compilatore-v4/prove.py:718` (`memory_packing`: compila solo con F 1) e i casi "memories placed again" di `golden.py:112-116` (tutti F 1).
**Prova:** nella copia `/tmp/rx-m` ho aggiunto in `_memorie_1` e `_memorie_n` la riga `if esporta: raise` prima di `_repack`. Risultato:
- `golden.py`: 560 uguali, ALL GOOD. `prove.py mano`: TUTTO BENE.
- `caso --quanti 2400`, `disco --quanti 1200`, `uguale --quanti 800`, `divisione`, `riparto --quanti 800`, `comando`, `morti`: TUTTO BENE.
- `python f6.py`, 60 chip con F 2: il codice consegnato ne compila 60, quello rotto ne rifiuta 14.

Medio e non alto perché la metà con F 1 è guardata bene.
**Correzione proposta:** un caso con F 2 in `memory_packing` e in `golden.py`, e il guasto relativo.

## BASSO 1. Numero vecchio nel LEGGIMI
`lab/rtl-fpga/compilatore-v4/LEGGIMI.md:62` dice "553 casi"; la riga 76 e `golden.py` ne danno 560. **Correzione:** 560.

## Punti confermati, con i numeri
- `golden.py`: 560 uguali. `rules`: 67 pezzi, 58 con guasti, 9 non regole. `prove.py mano`: TUTTO BENE, con gli stessi conti del log.
- **Nessun programma sbagliato:** 305 chip miei: 92 rifiutati, 213 compilati ed eseguiti 25 cicli anche sul modello Python, 0 diversi dall'interprete; 25 passano dalla seconda sistemazione (15 con N 1, 10 con N > 1; 9 con F > 1), 46 dalla strada su disco.
- **I rifiuti "non stanno" sono veri dentro una FPGA:** in 208 ricerche finite senza una sistemazione un conto esatto scritto a parte dice lo stesso, 208 su 208.
- **Il limite di 100.000 scelte pesa poco:** su 1.215.319 casi costruiti perché una sistemazione esista, 21 non trovati, tutti pieni almeno al 96 %. Tempo della ricerca fermata: 0,3 s con 81 core, 1,2 s con 324, 9,2 s con 2.048.
- I 10 chip compilati di `memory_packing` passano davvero dalla seconda sistemazione.
- `golden.txt`: solo 7 righe nuove, le 553 di prima non sono cambiate. `mutants.txt`: 214 righe, come scritto.
- Spostamento di alberi: 4 circuiti con lo stesso programma della fase 2 e il quinto con lo stesso Vcycle, come dice il RISULTATI.
- Altre due rotture a mano: "N > 1, le prime M parti invece di quelle scelte da O8" è presa da `golden.py` (2 casi diversi); "N 1, solo i primi 10 core" sfugge a `golden.py`, `memory_packing` e `limiti`, ma è un limite inventato da me e non lo conto come rilievo.
