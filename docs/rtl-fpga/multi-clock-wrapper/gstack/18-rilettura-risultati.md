# Rilettura delle correzioni ai fogli 16 e 17 (RISULTATI.md, PIANO.md, multi_clock.py)
**Cosa ho letto.** Alle 12:03 e alle 12:16 le correzioni NON erano in un commit: `git log -1` dà ancora `ac167842` (il testo criticato). Erano solo nell'indice (`git diff --cached`), 7 file. Ho giudicato quelle. Prove mie in `/tmp/rev-res-2/x` (programmi `t1.py`-`t4.py`).

## Rilievi: 0 CRITICI, 0 ALTI, 1 MEDIO, 5 BASSI
**1. MEDIO: il rimedio del limite 5 (10.000 e 7.500), seguito alla lettera, si ferma con un banco normale: manca la fase.**
- Chip `two.v`, guscio con `--clock ca=10000 --clock cb=7500`; banco `reg ca=0,cb=0; always #5000 ca=~ca; always #3750 cb=~cb;`. Chip: `END 99 77`. Guscio: `[3750] %Fatal ... an edge of ca that --clock (ca=10000@0 cb=7500@0) puts at the same instant as another one did not come`.
- Con `--clock ca=10000@1250 --clock cb=7500` è uguale al chip in ogni istante.
- Causa: senza fase il guscio aspetta che i due orologi salgano insieme la prima volta; qui salgono a 5000 e a 3750. Il limite 5 non lo dice, la pagina scrive solo `[@FASE]` senza spiegarla, e il messaggio nuovo di `genera.py` chiede solo gli stessi periodi ("the same ones here").
- Rimedio: dire nella pagina e nel messaggio che la fase è quanto dopo il primo orologio sale questo (5000 − 3750 = 1250). Nessun valore sbagliato: si ferma.

**2. BASSO: "Più lungo è il disegno, più il motore è lento e grande" è falso come regola.**
- Stesso chip: `2`/`6@2` (6 passi, 3 istanti) → VCPL 85, 1 core; `2`/`131070` (131.070 passi, 65.535 istanti) → VCPL 85, 1 core; `2000`/`1502` (1.750 istanti) → 232, 64 core. Conta quanto è irregolare l'ordine dei fronti, non la lunghezza. I numeri 127 e 245 sono giusti (`/tmp/rev-res-e/x/w2.log`, `w3.log`).

**3. BASSO: il limite 6 non descrive bene le scritture rifiutate** (chip con `--backdoor`, scrittura di `q`).
- Reset attivo basso: a 43 ns (appena sceso, nessun passo) è rifiutata; a 48 ns, reset ancora attivo ma un passo fatto, è **accettata** (`q=77`). `PIANO.md` lo dice giusto, la pagina dice "mentre il suo reset asincrono è attivo". Con il reset attivo alto è rifiutata in tutti e due i momenti.
- Scrittura subito dopo `@(posedge clk)`: non è rifiutata, risponde "fatto" e poi **si ferma tutta la simulazione** (`%Fatal ... a register written by the bench at the same instant as an edge`).
- È rifiutata anche dopo che il guscio ha visto il fronte, prima delle `<=` (`guscio_comune.cpp`, `if (moment)`: vale per 1 e per 2; provato con `#0`). La pagina dice solo "non ha ancora visto".

**4. BASSO: riga 1, "Ripetuta sul codice finale con altri semi" è vero solo per 32 corse su 48.**
- `cmp` fra `/tmp/finC/out/{tre,fifo}-{0..3}.sv` e `/tmp/finD/out2/`: 8 banchi su 8 identici, e i semi sono sempre 1-4 (`prova_outputs.py`, `for s in (1, 2, 3, 4)`). 37+11 e 24+24 comprendono quindi le 16 corse di prima. Frase giusta: "gli stessi 4 banchi più altri 8".

**5. BASSO: tabella dei file, `multi_clock.py` "nuovo, 536" non è più vero.** `git diff --cached --numstat 32d3599e` dà 542 con questa modifica. Le altre righe sono giuste.

**6. BASSO: "1,4 ms invece di 3,9 (`read_speed.py`)": il programma nuovo non dà quei numeri.**
- Tre corse: `before 2.8 ms, now 0.9 ms` tutte e tre. 1,4 e 3,9 vengono dal programma di prima con la macchina occupata, e quella precisazione è stata tolta. Il guadagno (circa 3 volte) è confermato.

## Domanda 1: rilievi corretti?
- Foglio 16: 1, 2, 3 e 5 corretti; 4 corretto con il rilievo 6 qui sopra. Foglio 17: 2, 3, 4, 5 corretti; 1 corretto in parte (rilievi 1 e 2); 6 in parte (rilievo 3); 7 come sopra.
## Domanda 2: il codice cambia altro? No.
- Stesso chip a due orologi, con e senza `--backdoor`: tutti i file del guscio uguali al codice di prima (10 su 10, 11 su 11). Cambia solo l'errore: `7518`, `20834` e `cb=262142` danno un messaggio, non più un Traceback. Senza `--backdoor` è identico anche a `9c4b6b72`; con `--backdoor` cambia solo `guscio_two.sv`, come scritto.
## Domanda 3: controllato e giusto
- Limite 3: `initial rst = 1;` va in 6 forme di banco, anche con due orologi (se il reset resta fino a un fronte, e il primo fronte non è al tempo 0); `rst_n` da 0 va; `reg rst = 1;` e `rst_n` 1→0 si fermano. Limite 1: `<=` e un momento diverso danno i valori del chip, per ingresso e reset.
- Limite 5: tetti 4.194.304 e 65.536 veri (`2`/`131070` e `2894`/`2898` passano); orologio fermato o che parte da 1: si ferma con un messaggio. `PIANO.md`, riga nuova: vera.
- Rocket (`RISULTATI-g4.md`, limite 1), 37/11 e 24/24 (`out2.log`), uso in cima a tutti i 10 programmi: veri. Non rifatte le prove lunghe; `@SAME@` non giudicato.

PULITO
