**PULITO: 0 CRITICO, 0 ALTO, 3 MEDIO, 2 BASSO.**

# Revisore esterno sul piano del banco UVM sul guscio (25/12/2026)

**Domanda:** se il piano si fa come è scritto e tutte le prove passano, l'incarico è provato? **Sì**, se i cicli a caso non sono pochissimi (rilievo 1). **Qualche passo non funziona come è scritto?** Probabilmente uno: le corse da 300.000 cicli sul guscio (rilievo 2).

## Cosa ho verificato / cosa NON ho verificato
**Verificato** (letto, e provato con un chip di 14 operazioni scritto da me, stessi strumenti e stessi flag di `build.sh`):
- il file con le tre macro a 0 serve e funziona: senza, `genera.py` si ferma ("Assertion failed", uscita 1); con il file esce con 0, e il guscio si costruisce anche con `-DSTOP_COND=0` del banco;
- `bind` e impronta (1 ps prima del fronte e a metà ciclo): chip e guscio danno la stessa impronta su 2.000 cicli, anche con un'uscita che dipende dall'ingresso dello stesso ciclo;
- un filo `41'bz` e lo stesso filo a 0 danno lo stesso C++ in Verilator, su un modulo di prova: la prova 1 può passare;
- `tb.sv` può restare com'è: la riga in più in `tiles_connect.svh` va bene se si aggiunge dopo `prepare.sh`, perché `tiles.txt` conta le righe di quel file.

**NON verificato:** il guscio vero a 6 core non l'ho generato né eseguito (macchina occupata, vietati i programmi pesanti). I tempi qui sotto sono stime da misure già nel repository.

## Rilievi

### 1. MEDIO: la prova 2 passa anche con 1 ciclo
Il piano dice solo "se è meno di 8000 si scrive". Non c'è un minimo.
**Prova:** `genera.py ... --accetta-rapporto --cicli-confronto 1` sul chip di prova: uscita 0, resoconto "a caso: 1 cicli uguali, 1 registri e 1 memorie a ogni fronte". Il criterio della prova 2 è soddisfatto.
La prova 2b aiuta, ma guarda solo le uscite e solo `wrap`, non `wrapf`. Anche per 1b e 2b non è scritto quanti semi e cicli, né che il chip deve lavorare: con risposte a caso può bloccarsi, e due chip fermi hanno la stessa impronta.
**Correzione:** scrivere un minimo prima di misurare (per esempio 1.000 cicli per corsa) e fermarsi sotto; fare 2b anche per `fault` e `wrapf`; stampare quante richieste escono sui due bus nelle corse a caso.
**Per scegliere il numero:** `genera.py` fa 5 corse (un reset). Le sole memorie (circa 145.000 parole, lette due volte a ciclo) costano 0,22 s a ciclo in Python, misurato con dati finti della stessa misura: 8.000 cicli sono almeno 2,4 ore per guscio, senza contare l'interprete e la lettura da Verilator.

### 2. MEDIO: `run.sh` uccide una corsa dopo 3.600 secondi, e 6 corse sul guscio ci arrivano
**Prova:** `run.sh`: `timeout "${LIMIT:-3600}"`. Sullo stesso chip il modello di riferimento fa 84,6 e 87,8 cicli al secondo (`lr10-program/results/3x3-engine.txt`). In `3x3-faults.txt` 6 corse arrivano al ciclo 300.001 (guasto 1 con 1 e 2 agenti, guasto 5 con tutti): 3.417-3.546 s di solo motore, senza UVM e con 4 corse insieme. Oltre il limite la corsa dà "no end" e la prova 4c non passa.
In tutto: 44 corse, circa 24-25 ore di un processore, più le 6 corse lente della prova 6 (circa 33 minuti l'una, da sole). Il rimedio del piano, "si dividono in parti brevi", non vale dentro una corsa: la più corta che finisce è di circa 171.000 cicli, cioè 33 minuti, e il guscio non salva lo stato.
**Limite di questa prova:** la misura è di un programma compilato per 8 FPGA e di un modello quasi uguale, non del guscio.
**Correzione:** dare `LIMIT=14400` a tutte le corse sul guscio (`run.sh` non cambia); misurare prima i cicli al secondo; scrivere nel piano le ore totali.

### 3. MEDIO: si perdono gli avvisi del convertitore
Il piano usa `--fnx` senza `--rapporto`.
**Prova:** sul chip di prova (memoria di 5 parole, indice di 3 bit) il convertitore avvisa "indice a 3 bit su 5 elementi, può uscire (H6)". Il resoconto di `genera.py` invece dice: "what its converter dropped or warned about is not known". Il chip vero ha lo stesso caso: `next_combMem_0.sv` ha 33 parole e un indice di 6 bit.
Fuori misura il guscio può differire da Verilator: chi legge il resoconto non saprebbe dove guardare.
**Correzione:** salvare la stampa del convertitore e riportare gli avvisi in `RISULTATI.md`, oppure scrivere il file per `--rapporto` (`converti_lr10.py` oggi non lo scrive).

### 4. BASSO: la prova 5 non dice quanti agenti e in quale ciclo
**Prova:** `bench_cfg.svh` r. 27: `watched = agents > 2 ? agents - 2 : 0`. Con 1 o 2 agenti nessuno guarda le porte dei core, e i controlli leggono i campi solo quando `valid` e `ready` sono a 1. Un bit sbagliato in un ciclo qualsiasi può non dare errori.
**Correzione:** 8 agenti, e un ciclo con `valid` e `ready` a 1.

### 5. BASSO: "uguali" non vuol dire "giusti"
Le prove 1a e 3 chiedono solo messaggi e impronte uguali. Due corse fermate allo stesso modo (per esempio file del programma mancante, `UVM_FATAL` in tutte e due) passerebbero.
**Correzione:** chiedere anche che `orig` dia `PASS` e lo stesso ciclo di fine di `results/3x3-good.txt`, 12 righe su 12.

## Nota sul mio lavoro
Per errore ho creato per meno di due minuti dei file di prova nella radice del repository (`chip/`, `w1/`, `w200/`, `wn/`, `g1.log`, `g200.log`, `gn.log`, `z0.sv`). Erano solo miei e li ho tolti; `git status` è come prima.
