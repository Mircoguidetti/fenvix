# gstack `review` sulle seconde correzioni di `lr10-v4-run` (26/12/2026, commit `03813625`)

**Esito: pulito. 0 critici, 0 alti, 0 medi, 4 bassi.** L'alto del giro 2 è corretto davvero. Nessun caso trovato in cui una prova dice "giusto" su una corsa sbagliata.

**Come:** gstack `review` (`SKILL.md`, `preamble.md`, `review-army.md`, `cross-cutting.md`) a mano, sul commit e sui file interi. Saltati: avvio, telemetria, rete, domande, altri agenti, seconda voce, registri. Controlli allentati (gate edits): nessuno; il filtro cambiato in `check_random.py` è giustificato dalle prove qui sotto.
**Prove:** in `/tmp/rev4g`, un processo, circa 8 minuti. Per gli script ho usato un finto `run_v4` che ricopia la corsa giusta del 6 core.

## BASSO
**B1. `build_3x3.sh:9`: le tabelle delle istruzioni non sono nell'impronta del compilatore.** Il compilatore legge `isa-v4/isa-v4.csv`, `corsia-v4/corsia-v4.csv` e `contratti/isa.csv` (visto registrando i file aperti). Il `find` prende solo `.py`, `.cpp`, `.h`.
- Prova, su una copia: scambiati i codici di `OR` e `XOR` in `isa-v4.csv`, il programma compilato cambia (`d95abae5` → `8d844fa9`), ma `build_3x3.sh`, con un compilatore finto, dice `exit 0, 0 compiled`. Vale solo nel container: GitHub compila sempre da zero.
- Correzione: aggiungere `-o -name '*.csv'` al `find`.

**B2. `windows_lr10.sh:3-4`: il limite di 100.000 cicli su GitHub è solo un commento.** La corsa si fa ancora due volte e il lavoro `windows` di `job.sh:15` non passa `MINUTES`.
- Prova: `windows_lr10.sh none 300000` parte (`engine called: --cycles 20000`). Con i tempi del giro 2 (`03`, M2) sono 355-400 minuti su 355: la macchina si ferma e le finestre si perdono. Con 100.000 lo stesso conto dà circa 230-280: ci sta (STIMATO).
- Correzione: in `job.sh`, rifiutare CYCLE oltre 100.000 prima di compilare.

**B3. `run_lr10.sh:30`: una prova corta che si ferma negli ultimi cicli fallisce anche se è giusta.** `cycles` di `expected.txt` non conta il reset, `at` sì.
- Prova sul 6 core (`cycles` 83.334, corsa vera 83.479): `LIMIT_CYCLES=83400` → `DIFFERENT: test_done never comes`, uscita 1. Con 83.331 → `A TRIAL`; con 88.000 → `THE WHOLE RUN IS RIGHT`. La corsa intera e le finestre non ci passano mai.
- Correzione: rifiutare `LIMIT_CYCLES` uguale o maggiore di `cycles`.

**B4. `compare_logs.py`: due lanci scritti nello stesso log danno un falso DIFFERENT.** Adesso anche una corsa fermata dal tempo scrive le sue impronte, quindi il log ne ha due serie.
- Prova: prova da 40.000 cicli più corsa intera nello stesso file, contro la corsa giusta con la corsia: `DIFFERENT: first in of 40000 cycles`. Non succede su GitHub, dove ogni log ha un lancio solo.
- Correzione: leggere solo il testo dopo l'ultima riga `RUN OF`.

## Corretti davvero
- **`03` A1 e `03b` alto (`check_random.py`):** 2002, 2728, 2765 e 2938 passano. La sola prova delle fermate, rifatta con altre scelte a caso su tutti i circuiti 2033-2999: 0 sbagliati. La prova intera su 2003-2032 e 2690-2859: 0 sbagliati su 200.
- **`03` M1:** con una riga in più in `schedule.cpp`, in `corsia_isa.py` o con `--exchange 5000` ricompila; senza cambi no. Resta B1.
- **`03` M3 e `03b` medio (`compare_logs.py`):** rifiuta due prove corte, lo stesso log due volte, due programmi diversi con `--first` e una prima corsa non intera. Vede un'impronta cambiata e una riga mancante. Accetta le corse giuste, anche con l'ora di GitHub davanti a ogni riga. CYCLE 45000 e 0: rifiutati.
- **`03` B1:** fermata a 40.000 cicli, scrive `NOT FINISHED` e le impronte. **`03` B2:** `LIMIT_CYCLES=90000` rifiutato.
- **`test_run_lr10.sh`** con lo script nuovo: `ALL RIGHT`, le stesse 15 righe del log di prima (cambiano solo le cartelle).

## Ancora aperto o non verificato
- **`03` B3:** il 6 core con il codice finale non è ancora ripetuto. Il lavoro su GitHub parte solo se cambia `run.txt`, e questo commit non lo cambia.
- Non provati: corsa intera, finestre e tempi di lr10; il workflow su GitHub; i 1.000 circuiti con la prova intera (fatti 202).
