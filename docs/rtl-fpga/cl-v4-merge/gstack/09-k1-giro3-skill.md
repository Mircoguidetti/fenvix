# K1, giro 3, skill gstack `review` completa: **PULITO**

Commit 1a405848. Riviste le correzioni del giro 2 (contro 187ee8ad), nel contesto di K1 (contro 653ecef1). **0 critici, 0 alti, 0 medi, 2 bassi.**

L'alto del giro 2 è chiuso, provato con i comandi veri e un Vivado finto. Le correzioni non introducono errori gravi. Le prove con [..] in `RISULTATI.md` non erano finite: questo "pulito" non le sostituisce.

## Rilievi

### 1. BASSO: `LEGGIMI.md` dice ancora di riconoscere la taglia dalla sola riga `taglia_costruita`
- **Dove:** `lab/rtl-fpga/core-v4-shell/LEGGIMI.md`, riga 63: "Con un numero di core diverso da 64 (lo dice la riga `FNX|taglia_costruita`) la tabella non vale".
- **Prova:** 18 × 18 core, Vivado finto fermo su `ERROR: [Place 30-487]` prima di `post_place`. Sulla console c'è `FNX|taglia|18 x 18 core|32768 parole|maschera 41`, e `taglia_costruita` non c'è. `regola.py` risponde bene, il documento no: chi cerca quella riga non la trova. Il rapporto della skill del giro 2 chiedeva di correggere questa riga, e `RISULTATI.md` §3 dice "corretti tutti".
- **Correzione:** "(lo dice la riga `FNX|taglia`, quella chiesta, o `FNX|taglia_costruita`, quella contata)".

### 2. BASSO: `prova_design.py` senza `--taglia` lascia ancora una cartella da circa 400 MB se una delle due taglie non si prepara
- **Dove:** `lab/rtl-fpga/core-v4-shell/aws/prova_design.py`, riga 163, `(design, tutto), (altra, tutta) = ex.map(prepara, TAGLIE)` in `main`, che sta fuori dal `try/finally`.
- **Prova:** in una copia, `TAGLIE=('4 2 32768 41', '2 5 8192')`: la seconda fallisce con `RuntimeError`, come deve, e la cartella della prima, 406 MB, resta in `/tmp`. Rifatto due volte (la seconda: `/tmp/v4-macchina.AfbN`); le ho cancellate io. La correzione del giro 2 cancella solo quella della taglia che fallisce.
- **Peso:** solo disco, e solo quando la prova è già fallita. Il caso `--taglia`, quello da usare prima di pagare, è a posto.
- **Correzione:** raccogliere le cartelle in un elenco man mano che nascono, e cancellarle in un `finally` che copre anche la preparazione.

## I rilievi del giro 2

| Rilievo | Stato | Come l'ho controllato |
| --- | --- | --- |
| Esterno 1 (ALTO) e skill 1 (MEDIO): a 324 core `regola.py` dice "strada B" se Vivado si ferma prima di piazzare | **chiuso** | Corsa finta intera a 18 × 18 ferma prima di `post_place`: "NON SI DECIDE NIENTE CON LA TABELLA ... ne ha 324". Con la funzione di prima, la prova nuova dentro `regola.py --prova` fallisce e mostra "NON RIESCE: strada B": quindi la prova vede l'errore. Coperti anche il tempo massimo, e chiesti 324 ma contati 64. A 64 core le risposte non cambiano. Resta la riga di `LEGGIMI.md` (rilievo 1) |
| Skill 2: "li ha guardati prova_design.py" | **chiuso** | la riga adesso dice "li guarda solo prova_design.py --taglia, da lanciare prima di pagare"; è lunga meno dei 300 caratteri a cui la macchina taglia |
| Skill 3: limite della coda diverso dal piano | **chiuso** | adesso è il valore misurato più il 2 %, come nel piano. Il giudizio di `space.py` con numeri finti: quelli di `space.txt` passano; coda +1 % passa; coda +3 % in un solo gemello **non passa**; guasto della coda troppo piccolo, "not seen"; CL intera +3 % non passa |
| Skill 4: cartella da 401 MB con una taglia rifiutata | **chiuso** per `--taglia` | `--taglia "4 2 32768"`: nessuna cartella nuova in `/tmp`. Resta il caso senza `--taglia` (rilievo 2) |

## Le frasi e i numeri nuovi di `RISULTATI.md` §2: veri
- **Percorso più lungo**, rifatto da `space.txt`: K1 vera 1,06 / 1,07 / 1,02 volte quella di prima; tre gemelli su quattro dentro il 2 %; i migliori dei quattro sono quelli della tabella; core da solo 6-8 % più lento di E2; i due cambi che non c'entrano riportano a 4,72 / 5,42 / 6,12. Il gemello di E2 citato (5,32 / 6,22 / 7,12) è il 5. Fuori dal limite c'è anche il 3 di E2 (6,17 e 7,47), e il 5 del circuito di prima: rafforza la frase, non la smentisce.
- **Prove lunghe**, lette nei registri di GitHub (corsa 51701565621, commit 9dc83739; dopo, i file del circuito non sono cambiati):
  - contro il modello: 1.021 + 1.021 programmi, 0 sbagliati;
  - affiancato a E2: gli stessi 2.042, 6.584.398 + 7.219.882 = 13,8 milioni di cicli, nessuna differenza;
  - affiancato al core di prima e con le memorie a caso: gli stessi 2.042, 0 sbagliati;
  - `guasti4.py`: "179 guasti presi su 179".
- Coda sbagliata apposta, vista: `/tmp/k1q2.log`, 2 guasti su 2, e senza guasto passa.

## Nota, non è un rilievo
Nella stessa corsa di GitHub la parte `space.py` è **fallita**: Yosys si è fermato durante `synth_xilinx` di una CL 2 × 2 senza scrivere un errore. Non è un limite superato: non è arrivato a nessun numero. Può essere la memoria (tre Yosys insieme), ma **la causa non l'ho verificata**, perché `stima_yosys.yosys` non scrive il codice di uscita. I numeri di `space.txt` vengono quindi dal container. Prima di chiudere conviene rifarlo lì, o su GitHub con meno processi, e guardare se `stima_yosys.py` e `space_large.py`, ancora in coda, si fermano allo stesso modo.

## Altre prove passate
`regola.py --prova`; `fai_aws.py --controlla` (7 file, 22 della corsa); `make_rtl.py --check` (impronte giuste); `test_macchina.sh` `fino_phys_opt`, `sha` e `rotta` a 4 × 2 e `fino_phys_opt` a 8 × 8. Nessuna chiave o password nel diff.

## Che cosa non ho provato
`space.py`, `space_large.py`, `stima_yosys.py`, `run_faults.py` interi (girano altrove); tutti i casi di `test_macchina.sh`; `test_aws_finto.sh`, `test_collect.py` e `prova_rapporti.py`, che questo giro non cambia; Vivado vero, che gratis non si può.

## Come ho lavorato
Skill `review` per intero, sola lettura: diff, chi usa i file cambiati, prove allentate (`gstack-gate-diff`: 0 in elenco), ruolo trasversale (`cross-cutting`, l'unico specialista della skill installata). L'ho fatto io in sequenza, come chiesto: non è un secondo lettore indipendente. Codex non è installato. Domande della skill: nessuna. Il registro di gstack non l'ho scritto. Modifiche alle prove (Gate edits): nessuna.
`/tmp/rk3` non è cambiato. Le mie copie sono in `/tmp/rev09`. Nessuna spesa, nessuna macchina accesa.
