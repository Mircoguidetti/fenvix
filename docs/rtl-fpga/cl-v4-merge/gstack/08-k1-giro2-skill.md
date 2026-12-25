# K1, giro 2, skill gstack `review` completa: **PULITO**

Commit 187ee8ad. Correzioni riviste contro 3f236309, nel contesto di K1 (contro 653ecef1). **0 critici, 0 alti, 1 medio, 3 bassi.**

L'alto del giro 1 è chiuso: `lancia.sh` si ferma se i core non ci stanno. Il medio è un pezzo rimasto aperto di un rilievo del giro 1: a 324 core `regola.py` dice ancora "strada B" se il circuito non si riesce a piazzare.

Le prove segnate "in corso" in `RISULTATI.md` non erano finite: questo "pulito" non le sostituisce.

## Rilievi

### 1. MEDIO: se il circuito non si piazza, `regola.py` usa la tabella dei 64 core anche a 324
- **Dove:** `lab/rtl-fpga/core-v4-shell/regola.py`, riga 247.
- **Perché:** il programma riconosce la taglia solo dalla riga `FNX|taglia_costruita`. `rapporti.tcl` (righe 321-354) la scrive solo se si apre un circuito già piazzato (`post_place` o dopo). Se Vivado si ferma prima, quella riga non c'è, e il programma tratta la corsa come se avesse 64 core.
- **Prova:** in una copia ho aggiunto a `test_macchina.sh` un caso in cui il Vivado finto si ferma dopo `post_opt` con `ERROR: [Place 30-487]`, taglia 18 × 18. Nelle righe della corsa c'è `FNX|taglia|18 x 18 core|32768 parole|...`, ma non `taglia_costruita`. Risposta di `regola.py --corsa`:
  - con `0`: "NON RIESCE: si corregge il punto che l'ha fermata (1-2 giorni) e si rifà la sintesi";
  - con `1`: "**NON RIESCE: strada B**".
- **Che cosa comporta:** non riuscire a piazzare è un esito possibile proprio alle taglie grandi. `RISULTATI.md` riga 63 dice "Con un altro numero di core dà i clock e dice che con la tabella non si decide": in questo caso non è vero. La prova dell'autore non lo vede, perché `verdict` in `test_macchina.sh` (riga 206) si aspetta l'avviso solo quando la riga `taglia_costruita` c'è.
- **Perché non è alto:** non fa spendere da solo, e `LEGGIMI.md` (riga 68) e il piano (riga 132) dicono che per lr10 la tabella non vale.
- **Correzione, provata nella copia:** se manca `taglia_costruita`, prendere i core da `FNX|taglia|X x Y core`, che la macchina scrive sempre prima della build. Con le stesse righe la risposta diventa "NON SI DECIDE NIENTE CON LA TABELLA ... questa corsa ne ha 324", e `--prova` passa ancora. Le righe del 24/12 non hanno né l'una né l'altra e restano come prima. Aggiungere il caso a `check_runs` e a `test_macchina.sh`; correggere anche `LEGGIMI.md` riga 63.

### 2. BASSO: il rapporto dice che `prova_design.py` ha guardato i lati, anche se nessuno l'ha lanciata
- **Dove:** `lab/rtl-fpga/core-v4-shell/aws/rapporti.tcl`, riga 261.
- **Prova:** `TAGLIA="2 4 8192 41" test_macchina.sh passa`, senza lanciare `prova_design.py`: sulla console c'è "FNX|taglia_limiti|... li ha guardati prova_design.py". `lancia.sh` e `sulla_macchina.sh` non la nominano mai, quindi la macchina non può saperlo. Chi salta il passo 0 di `LEGGIMI.md` legge che il controllo è stato fatto.
- **Correzione:** "li guarda solo `prova_design.py --taglia`, da lanciare prima di pagare".

### 3. BASSO: il limite dei percorsi della coda resta diverso dal piano, e non è scritto
- **Dove:** `lab/rtl-fpga/cl-v4-exchange/space.py` riga 56; `docs/rtl-fpga/cl-v4-merge/RISULTATI.md` riga 90; `PIANO.md` riga 35.
- **Prova:** il piano chiede per la coda "al loro valore più il 2 %". Nel codice il limite è `QUEUE = 0.5`, metà del percorso più lungo. Nel core la coda sta a 3,01 ns su 6,62 (0,45): può arrivare a 3,31 ns, il 10 % in più, e la prova passa. `RISULTATI.md` parla solo del limite del 2 %, e la tabella delle revisioni dice "corretti tutti".
- **La metà chiusa:** `space.py` adesso scrive anche il rapporto della CL con il numero di versione vero e quante gemelle stanno nel limite. L'ho provato con i numeri di `space.txt`: 1,06 / 1,07 / 1,02.
- **Correzione:** una frase, quando si riempie la riga [SPACE]: "per la coda il limite è metà del percorso più lungo, non il 2 %", con il perché.

### 4. BASSO: `prova_design.py --taglia` con una taglia rifiutata lascia 401 MB in `/tmp`
- **Dove:** `lab/rtl-fpga/core-v4-shell/aws/prova_design.py`, righe 30-36 (`prepara`) e 151-157 (`main`).
- **Prova:** `--taglia "4 2 32768"` (maschera dimenticata) finisce con codice 1, come deve, ma resta una cartella `/tmp/v4-macchina.XXXX`. `du -sh` su quattro prove così: 401 MB ognuna. `prepara` si ferma prima di restituire il nome della cartella, quindi il `finally` non la cancella. Il comando adesso è un passo da fare a mano prima di pagare, quindi un errore di scrittura è normale.
- **Correzione:** in `prepara`, prima di `raise`, cancellare `t[1]` se c'è.

## I rilievi del giro 1

| Rilievo | Stato | Come l'ho controllato |
| --- | --- | --- |
| Esterno 1, ALTO, e skill 2: `lancia.sh` guarda solo le URAM | **chiuso** | `test_aws_finto.sh` passa: 350 core parte, 351 e 400 no, e prima di chiamare AWS. Il conto 4,5 per core + 102 torna con le CL intere di Yosys: 103,5 a 2 × 2, 157,5 a 4 × 4, 175,5 a 20 core, 198 a 5 × 5, più 16,5 dello scambio |
| Skill 1: `prova_design.py` si rompe con le taglie vere | **chiuso** | 18 × 18 con memoria in 1 su 4: riesce in 1 min 33 s con la macchina carica. I 12 errori apposta sono ancora visti tutti |
| Skill 3: `regola.py` usa la tabella a qualunque taglia | **chiuso a metà** | vedi rilievo 1 |
| Skill 4: il rapporto non scrive i suoi limiti | chiuso, con una parola sbagliata | vedi rilievo 2 |
| Skill 5 ed esterno 2: "il limite non è stato alzato" | **chiuso a metà** | vedi rilievo 3 |

Una nota sul giro 1: la skill aveva scritto 162,5 Block RAM a 4 × 4 (90,5 fisse). Yosys ne dà 157,5 (85,5 fisse): il numero giusto è quello usato nella correzione.

## Che cosa ho provato senza trovare problemi
- `regola.py --prova`, `fai_aws.py --controlla` (7 file, 22 della corsa), `make_rtl.py --check`, `lint.sh`, `same_as_e2.py --at 653ecef1`: passano. Senza `--at` dice "diverso", com'è giusto dopo K1.
- `test_macchina.sh`, tutti i casi a 4 × 2 e quattro casi a 8 × 8: passano. `prova_rapporti.py`: 16 errori su 16 visti. `test_collect.py`: 756 situazioni, 0 sbagliate.
- Le taglie in `test_aws_finto.sh` sono davvero 51 fermate e 3 partite, come scritto.
- `space_large.py`, solo la logica dei confronti, con numeri finti: passa se il conto torna; con 5 Block RAM in più a 324 core dice "NOT PASSED".
- Prove allentate (`gstack-gate-diff`): nessuna nell'elenco. Nessuna chiave o password nel diff.

## Che cosa non ho provato
- Le prove lunghe (`model`, `pair-e2`, `guasti4.py`, `run_faults.py`) e `space.py`, `space_large.py`, `stima_yosys.py` interi: girano già altrove.
- Le LUT a 350 core. `lancia.sh` scrive "Le LUT finiscono molto dopo"; `space_large.py` le confronta con tutto il chip, perché non si sa quante ne tiene la shell. Prima di pagare una taglia sopra 324 conviene guardare quel numero.
- La raccolta e la consegna da sole a 350 core: Yosys non aveva finito dopo 7 minuti e l'ho fermato. Il massimo di 350 viene quindi dalla retta delle CL intere fino a 25 core, più i pezzi a 256 e 324 core che conta `space_large.py`.
- Vivado vero: non si può gratis.

## Come ho lavorato
Skill `review` per intero, sola lettura: diff, chi usa i file cambiati, controllo delle prove allentate, ruolo trasversale (`cross-cutting`, l'unico specialista della skill installata). L'ho fatto io, senza altri agenti, come chiesto: non è un secondo lettore indipendente. Codex non è installato. Il registro di gstack non l'ho scritto. Modifiche alle prove (Gate edits): nessuna.
Nel repository non ho cambiato niente. La mia copia è in `/tmp/rev08`. Nessuna spesa, nessuna macchina accesa.
