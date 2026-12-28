# gstack `review` sui risultati di `lr10-v4-run` (26/12/2026, commit `30022bcf`)

**Esito: pulito. 0 critici, 0 alti, 5 medi, 8 bassi.** Il risultato principale è vero: i due log dicono 491.400 cicli uguali, memoria uguale, fine allo stesso ciclo, e le 51 righe di impronte dei due programmi sono le stesse. I medi sono frasi che dicono più di quello che è provato, o cose non dette.

**Come:** gstack `review` (`SKILL.md`, sezioni, `cross-cutting.md`) a mano, su `RISULTATI.md`, i log e `git diff 03813625..HEAD`. Saltati: avvio, telemetria, domande, altri agenti, seconda voce, registri. Controlli allentati (gate edits): nessuno. Le righe "in corso" (corsa 52019901519) non sono contate. Rete: per errore ho lanciato `git ls-remote` e `git fetch --dry-run` su GitHub (sola lettura); il loro contenuto non è usato qui.
**Eseguito:** `compare_logs.py` sulle due corse intere, sulle 4 finestre e su `run3-first`: uguali. Somma dei tempi nei log: 107 e 88 minuti, 77 e 93 cicli al secondo, giusti. Niente di lr10 è stato rifatto girare.

## MEDIO
**M1. §7: "Nessun revisore ha trovato un errore nel motore" non è vero.** `gstack/02` B3: `run_v4.cpp` accettava una scrittura in una parola di nessuna memoria. `gstack/02b` B1: ripartendo da una corsa finita scriveva uscite a 0 nello stato. Il `PIANO.md` §7 dice che il primo è stato corretto.
- Correzione: "Nessun revisore ha trovato un calcolo sbagliato nel motore. Due difetti bassi, trovati al primo giro, sono corretti."

**M2. §7 e §6: il codice è cambiato dopo l'ultimo giro "pulito", e non è scritto.** Il giro 3 ha letto `03813625`. Dopo, 5 commit (`a5c5cd7e`, `9a539cd7`, `2e41f424`, `a3d95b49`, `9b4d15df`) hanno cambiato `build_lr10.sh`, `run_lr10.sh`, `compare_logs.py`, `windows*.sh`, `job.sh`, `build_3x3.sh`: sono gli script della corsa lunga e delle finestre. In più §6 dice "Revisioni: fatto", ma in §7 manca il giro sui risultati.
- Li ho letti qui: nessun errore che faccia passare una corsa sbagliata. Correzione: aggiungere la riga "Risultati e ultimi cambi agli script" (questo giro e il revisore esterno) e scrivere "fatto" solo dopo.

**M3. §2: "corsa con un thread solo: uguale a quella intera" non è provato.** Il log dice `with one thread: the same 5000 cycles`, e `check_3x3.sh` usa `--cycles 5000`: 5.000 cicli su 83.479. La corsa in 3 pezzi invece è intera.
- Correzione: "Corsa spezzata in 3: uguale a quella intera. Con un thread solo: uguali i primi 5.000 cicli".

**M4. §3: 1.919 non è "il massimo promesso dal compilatore": è il valore che gli abbiamo chiesto noi.** Per il 6 core il compilatore scrive `"guaranteed": false`, con limite prudente 3.233 e 3.166 cicli. Per lr10 il limite prudente è 2.585 (corsia) e 2.588, sempre sopra 1.919. Chi legge non lo sa, e "non aspettano mai" sembra una garanzia.
- Correzione: "quello chiesto al compilatore (1.919)" e una riga: "Il ciclo non è garantito: se lo scambio vero supera 1.992 cicli (1.965 senza corsia) ci sono pause. Il limite prudente è circa 2.590. Le pause sono misurate con ingressi fermi e senza programma host."

**M5. §3: la prova contro l'interprete è più corta di quella del piano, e non è scritto.** P3b chiede registri **e memorie** uguali, **per nome, a ogni ciclo**. Il log: registri con un'impronta a ogni ciclo e per nome solo alla fine; memorie `marks 1 times and by name at the end`.
- Il testo descrive bene che cosa è stato fatto. Correzione: aggiungere "Il piano chiedeva le memorie a ogni ciclo e tutto per nome: qui è meno".

## BASSO
- **B1. §5, i guasti sono contati due volte.** I 20 bit del 6 core sono 10 bit provati sui due programmi (stesse parole e cicli nei due log). I 6 di lr10 sono 3 (parole 125335, 166999, 121398). Il piano ne chiedeva 20 e 3. Correzione: "10 bit, su due programmi" e "3 bit, su due programmi".
- **B2. §5, ultima riga:** le prove sono sul 6 core senza corsia, non su lr10, e rilanciate sono 4 su 5 (il programma scambiato no, `test-run-lr10.txt`). Scriverlo.
- **B3. §6, modello C++:** `PASSAGGIO.md` chiede 2-8 FPGA. Provate 8 (qui) e 2-4 (`multi-fpga/tests.py`, prova M4, che usa anche il modello C++). Da 5 a 7 no. Scriverlo, anche nelle "tre cose" che restano.
- **B4. §1, i segnali:** dei 40 se ne muovono 19 (`19 of 40 signals change`); 21 stanno sempre fermi. Aggiungerlo dove si dice che i bus parlano poco.
- **B5. §3, le finestre stanno tutte in circa il primo 12% della corsa.** Dopo il ciclo 80.000 cambiano per la prima volta altri 19.403 registri su 108.786 (log): lì l'interprete non ha guardato. Aggiungerlo a "NON verificato".
- **B6. Numeri senza un log o una fonte.** I "primi 300" chip a caso (in `results/` ci sono solo i 1.000); 7,6 e 15,3 GB "MISURATO"; "il lavoro 3 ha tenuto questa" (nessun collegamento). E sui 1.000 chip non è detto che la prova dura 8 cicli per chip e che 176 programmi su 2.000 sono stati rifiutati dal compilatore. Correzione: salvare i log o togliere MISURATO, mettere il collegamento, aggiungere i due numeri.
- **B7. `README.md` non torna.** Dice `three at a time`, ma il workflow ne fa 7 (e il piano dice 3, senza una riga sul cambio). Il comando a mano usa `words-1 3 lane`, cioè il seme 3: la corsa dei risultati è il seme 4. Correzione: 7, e `words-1 4 lane`.
- **B8. `windows_lr10.sh:12`: dice `EVERY WINDOW OF lr10 IS RIGHT` anche quando `CASES` ne lancia una sola.** Sono i 6 lavori della corsa in attesa. Correzione: stampare anche i casi fatti, e nei risultati contare le righe `transport`, non quella frase.

## I punti di `PASSAGGIO.md` §5
Giudicati bene, tranne B3 (modello C++) e la riga delle revisioni (M2). Controllati nel codice: circuito con 2-4 FPGA, caricatore chiamato dal compilatore, 753 casi, `coverage_check.py` solo sulla cartella vecchia, `PASSAGGIO.md` e `CONSEGNA.md` non aggiornati. La corsia per più FPGA lì è esclusa (§7), quindi non contarla fra le cose che restano è giusto.
