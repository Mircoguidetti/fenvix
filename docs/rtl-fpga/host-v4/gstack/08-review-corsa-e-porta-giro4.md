**Rilievi: 0 critici, 0 alti, 1 medio, 1 basso. Corsa (caricatore, run, backend, places): 0 rilievi, PULITO. Porta (cl.c, aws.c e le loro prove): 0 critici, 0 alti, 1 medio, 1 basso, PULITO**

# Revisione gstack della corsa e della porta, giro 4 (25/12/2026)

Skill gstack `review`, revisione completa in sola lettura. Codice al commit cf7e81b5, cambi 5dad7d76..cf7e81b5 più i file interi. Lavoro fatto solo in `/tmp/rev8-gstack` e `/tmp/rev8-gstack-build`.

**Risposta breve**
- I rilievi del giro 3 (`07` e `07b`) sono chiusi nel codice, tutti. In `src/` non ho trovato errori nuovi.
- **Medio (M1):** la prova nuova `--openings` non fa quello che dice. Il comando del README si ferma ai primi 54 accessi, su un percorso che ne ha fino a 651: non arriva mai al caricamento e alla corsa. Più avanti, dove il guaio di 4 ms prende l'apertura del programma, dà errore con la libreria giusta (11 su 11).
- **Basso (B1):** se `aws.c` non rimettesse a posto i segnali dopo un DMA, nessuna delle due prove che ho lanciato se ne accorgerebbe. Il codice di oggi li rimette.

Parole: **accesso perso** = la shell lo chiude da sola: una scrittura è buttata, una lettura torna tutta a 1; **guasto** = errore messo apposta; **AFI** = immagine caricata nella FPGA.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato con prove mie:**
  - i rilievi del giro 3, uno per uno (tabella sotto);
  - circa 390 aperture con un accesso perso o 4 ms di silenzio, anche oltre i punti del README, fino alla fine della prima corsa. Nessun valore sbagliato in silenzio;
  - 33 casi nuovi di un guaio che il banco non ha: la CL prende l'indirizzo di una scrittura e la shell butta i dati. Da lì ogni blocco va all'indirizzo di quello prima, e 0x0C sale giusto. Sempre un errore, anche a ogni caricamento dopo;
  - la sessione letta persa a ogni reset: sessione 1 dopo 1, 4 volte per 3 semi, 3 FPGA, traffico lungo. Stato giusto, come dice `PIANO.md` §5;
  - segnali veri (SIGINT, SIGTSTP) durante un DMA finto, con `aws.c` com'è;
  - 7 guasti di `faults.py` fra quelli nuovi: 7 visti. 7 guasti miei: 3 visti, 1 visto solo oltre i punti del README (M1), 1 no (B1), 2 non decisi (la prova è stata fermata dal tempo massimo di 480 s);
  - semi nuovi: `runs.py` 60 sequenze, RIGHT; sanitizer su `cl.py`, 3 sequenze con `lost_access`, puliti;
  - `cl.c` e `aws.c` compilati anche con `-Wconversion -Wshadow -Werror`: puliti.
- **Letto:** `cl.c`, `aws.c`, `backend.c`, `run.c`, `places.c`, `image.c`, `include/`, `cl.cpp`, `cl.py`, `faults.py`, `circuit.py`, `fnxs_host.h`, `exchange_platform.c`, `fnx4_cl.sv` (il ponte), l'incarico §3, il piano da §3 in poi, le due pagine di AWS sui tempi scaduti, `libxdma.c` (attesa e uscita). Solo in parte: `map.py`, `chip.py`, `SCAMBIO.md`.
- **NON verificato:**
  - la F2, la shell e il driver veri. Il caso "indirizzo preso, dati buttati" è una mia lettura della pagina di AWS («write data will be accepted and thrown away»);
  - 4-8 FPGA (provate fino a 3);
  - `ISA-v4.md`, `CL.md`, `cl-v4-exchange/RISULTATI.md` §3 e `fnx_backend.h`: non riletti, mi sono basato su circuito, piano e commenti;
  - le prove lunghe intere, `pico.py`, `reset.py`, `loader.py`, `map.py --change`, il resto di `faults.py` (anche "half of the addresses…");
  - `check.c` e le tabelle di `image.c`: fuori da questi cambi.

## 1. I rilievi del giro 3

| Rilievo | Stato | Prova mia |
| --- | --- | --- |
| `07` C1 e `07b` C1: primo sguardo a 0x0C perso | chiuso | 989 istruzioni, silenzio di 4 ms da 8 punti diversi: 8 volte su 8 `load: code 0; resets 4; state right`. Il guasto che rimette l'errore è visto da `map` |
| `07` M1 e `07b` B1: misure tutte a 1 | chiuso | 8 punti e 2 FPGA: sempre `code 7 … does not answer`, mai più codice 3 né programma bloccato |
| `07b` M1: un segnale durante il DMA | chiuso | durante il DMA il gestore non parte (0 volte); dopo, parte 2 volte su 2; la maschera di chi chiama torna com'era, anche se il DMA fallisce |
| `07` B1 e `07b` B2: guasti non visti | chiuso | visti: "a count unknown that starts again", "messages read again counted twice", "no time for the words to arrive". Il controllo in `image.c` non serve più. Gli indirizzi a metà ora hanno la prova `addresses` (letta, non lanciata) |
| `07b` B2, conto con 3 reset falliti | chiuso | 131.044 prima e 131.044 dopo |

## 2. Rilievo della porta: le prove

### M1, MEDIO: `--openings` non arriva dove dice, e più avanti dà errori falsi
**Dove:** `tests/cl.py:456`, `m.lose(…, seed // 12)`; `tests/cl.py:472`, seconda apertura del programma; `README.md:32`.
**Contratto:** `README.md`: «an access lost at every point from the opening to the first run»; `PIANO.md` §7, prova 3: «uno in ogni punto dell'apertura». Il messaggio del commit dice «losses on the whole road to the first run».

**Prova (a): i punti.** 640 / 12 dà i punti 0-53. Quanti ce ne sono davvero (`t/points.py`):

| Programma | Accessi | Fino alla CL aperta | Fino alla fine della prima corsa |
| --- | --- | ---: | ---: |
| 3 FPGA | scritture | 114 | 361 |
| 3 FPGA | letture | 162 | 651 |
| 2 FPGA | scritture | 64 | 221 |
| 2 FPGA | letture | 95 | 413 |

Il punto più lontano, 53, è sotto il numero più piccolo della tabella, 64: la perdita cade sempre prima che la CL sia aperta. Prima di questo commit il punto era `seed // 4`: 160, e le scritture dell'apertura c'erano tutte. **Quindi la correzione ha ristretto la prova.**

**Prova (b): un guasto che così scappa.** In `write_exchange` tolto lo sguardo ai registri della terza FPGA (`if (f == 2) return;`), `t/part.py`, scritture:
```
punti 45, 47, 49, 51, 52, 53 (gli ultimi che il README prova):  RIGHT, 6 su 6
punti 84, 88, 92, 96, 100, 104 (dopo):                          DIFFERENT, 6 su 6
  FPGA 2 is turned on with an address that is not its own in register 32
```
È proprio il danno per cui la prova esiste: una FPGA accesa con un indirizzo sbagliato scrive a caso nella memoria del computer.

**Prova (c): più avanti la prova è sbagliata.** Libreria com'è, comando del README con un altro seme:
```
python3 tests/cl.py --openings 1 --first 6716 --processes 1 --one
DIFFERENT: opening 6716: LibError 7: … the exchange does not stop, load the AFI again: slot 0 1 2
```
Semi 6500, 6512, … 6620: 11 su 11 sbagliati. Il motivo: `fnxrt_open` fallisce, giusto, e la prova lo riprova subito, mentre la scheda è ancora muta. Lo spegnimento dello scambio si perde e dopo 1 s c'è un altro errore. La libreria fa bene. Ho rifatto gli stessi punti finendo il silenzio prima del secondo tentativo (`t/fixed.py`): semi 6500-6848, 30 su 30 giusti; semi 5204-7700, 17 su 17.

**Conseguenza:** il codice di oggi è giusto, ma il `RIGHT` di 640 aperture non dice niente su caricamento, prima corsa e registri della terza FPGA. Le perdite a caso (`lost_access`) coprono quelle parti solo per fortuna.
**Perché non ALTO:** l'incarico §3 non chiede questa prova; la chiede il nostro piano. E i miei punti sparsi oltre il 53 sono giusti.
**Correzione:**
1. al secondo tentativo, aspettare che la scheda risponda di nuovo (`m.found()` prima di `Scenario`, tenendo il numero);
2. far girare il programma con il punto invece di moltiplicare: `after = seed // 3`, tipo `seed % 3`, programma `after % 4`. Con 1.953 aperture si passano tutti i 651 punti;
3. far fallire la prova se nessuna apertura arriva a "the road was over": così non può più fermarsi prima senza dirlo;
4. README e piano con il numero giusto.

### B1, BASSO: segnali bloccati per sempre, e le prove non lo vedono
**Dove:** `src/aws.c`, `move`: `pthread_sigmask(SIG_SETMASK, &before, NULL)`. Banco: `machines/cl.cpp:318` guarda solo che *durante* il DMA siano bloccati.
**Contratto:** `PIANO.md` §7, prova 7: ogni guasto visto, o scritto perché non cambia niente.
**Prova:** tolta quella riga, `cl` (16 sequenze) e `late` (4) restano RIGHT.
**Conseguenza se succedesse:** dopo il primo DMA Ctrl-C, SIGTERM e i timer non arrivano più al programma. Oggi non succede (tabella sopra).
**Correzione:** nel banco, in `peek`, errore se SIGALRM è bloccato; e il guasto in `faults.py`.

## 3. Le quattro domande
1. **Rilievi del giro 3 chiusi?** Sì, tutti.
2. **Errori nuovi dalle correzioni?** Nel codice no. Nelle prove sì: M1.
3. **Altri casi di valore sbagliato, blocco, errore falso, lotti o crediti persi, scritture fuori posto?** Nessuno trovato in `src/`.
4. **Le prove vedono gli errori?** Quasi: M1 e B1.

## Dettagli che non conto
- **"load the AFI again" a volte è troppo.** Se si perde lo spegnimento dello scambio mentre si apre un programma, basta riaprirlo. L'errore si vede e AWS consiglia comunque di ricaricare.
- **`faults.py`, tempo massimo = "seen".** Una prova che supera 480 s conta come guasto visto. Con le prove di oggi c'è margine: `opening` senza guasto dura 251 s qui, con la macchina occupata. In una mia prova più lunga (473 s senza guasto) due guasti sono risultati "visti" solo così.
- **SIGSTOP e SIGKILL** non si possono bloccare: un DMA fermato così può ancora dare un errore, visibile.

## Parti della skill
- **Eseguite:** passo 1 (cambi e file interi), passo 3 (lettura, casi limite, controlli allentati), passo 4 con `sections/review-army.md` e `specialists/cross-cutting.md`, l'unico specialista che c'è, fatto da me. Le prove le ho lette intere, non in forma breve.
- **`gate-integrity.md`:** nessuna prova tolta o spenta. Un controllo ristretto senza motivo: i punti di `opening`, da 160 a 54 (M1). Le due righe cambiate in `lost_access` sono giustificate: una perdita sola ora si rilegge, e il conto "non si sa" resta tale.
- **`sections/edge-case-audit.md`:** letto, non eseguito. Codex non è installato, e il revisore esterno è un altro lavoro.
- **Saltate perché gstack non è installato:** programma di avvio, telemetria, `gstack-review-log`, `gstack-gate-diff`, `gstack-review-precision`. Passo 5 (correzioni) saltato: sola lettura.

Pre-Landing Review: 2 issues (0 critical, 2 informational)
- `[INFORMATIONAL] (10/10) tests/cl.py:456 e :472` - la prova delle aperture si ferma al punto 53 e, più avanti, dà errori falsi
- `[INFORMATIONAL] (10/10) src/aws.c, move; machines/cl.cpp:318` - segnali non ridati dopo il DMA: guasto non visto

Gate edits: `tests/cl.py:456`, punti di perdita da `seed // 4` a `seed // 12`: open (M1).

Programmi miei in `/tmp/rev8-gstack-build/t`; banco cambiato in `/tmp/rev8-gstack-build/x`.
