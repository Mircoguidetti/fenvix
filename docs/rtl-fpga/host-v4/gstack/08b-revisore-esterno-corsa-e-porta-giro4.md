**1 critico, 0 alti, 0 medi, 2 bassi. Corsa (caricatore, run, backend, places): PULITO (0 critici, 0 alti, 1 basso). Porta (cl.c, aws.c e le loro prove): NON PULITO (1 critico, 1 basso).**

# Programma host v4: revisore esterno, giro 4 (25/12/2026)

## Risposta breve
- (a) Valore sbagliato senza errore: **sì, in un caso solo, riprodotto sulla CL intera con la libreria com'è** (C1). Servono tre accessi persi, separati da letture che invece rispondono. Con la shell come la descrive AWS è quasi impossibile. È critico perché la scala dice "risultato sbagliato in silenzio", non perché sia probabile.
- (b) Blocchi, errori su macchina sana, lotti o crediti persi o doppi: nessuno trovato.
- (c) Scritture dove non si deve nella memoria del computer: nessuna trovata.
- (d) Resti del programma di prima: nessuno trovato.
- Le prove di chiusura vedono quello che dicono, con i buchi piccoli di B1 e B2.
- I rilievi di `07` e `07b` sono chiusi. C1 qui sotto è quello che resta del loro C1: la correzione ferma *una* lettura persa (anche per 4 ms), non due letture perse con in mezzo una riuscita.

Parole: **accesso perso** = la shell lo chiude da sola: una scrittura è buttata, una lettura torna tutta a 1. **OCL** = la strada dei registri. **DMA** = la strada dei blocchi. **Guasto** = errore messo apposta.

## Cosa ha verificato / cosa NON ha verificato
**Verificato, con comandi eseguiti qui:**
- Accessi persi a caso, dallo 0,5 % al 100 %, solo letture o scritture, solo OCL o DMA, in ogni azione (`mine.py losses`, 34 sequenze, più di 300 azioni con almeno un accesso perso). Stato e corsa dopo: sempre giusti, o un errore. Due differenze, tutte e due di C1.
- Host fermo una volta sola in un punto a caso (30 ms, 150 ms o 5 s, con le FPGA che intanto vanno avanti o no), in ogni azione (`mine.py pauses`): circa 560 pause, 0 errori falsi, 0 valori sbagliati.
- Primo caricamento dopo una AFI nuova, con 989 istruzioni (il caso di `07` C1): scheda muta 4 ms, muta 3 µs, una lettura persa, una scrittura persa, da ognuno dei punti 3-24: 88 su 88 giusti.
- Una lettura persa in ogni punto da 14 a 259 di `fnxrt_open`: o si apre e si carica, o errore 7 con il motivo giusto.
- 18 guasti miei: 10 visti (uno solo con la prova `opening`), 8 no (B1 e B2).
- Rifatti 6 guasti di `faults.py` nati da `07` e `07b`: 6 su 6 visti.
- Semi nuovi: `runs.py` 40 sequenze con i sanitizer; `loader.py` 1.500 programmi rotti e 100 tempeste; `map.py --groups cl rereads states cycle`. Tutto RIGHT.
- Circuito: `fnx_cl_f2.sv` di questa copia è uguale a quello sul ramo oggi (letto con `git show`, niente toccato). L'orologio di E3 sul ramo non c'è.
- **Letti:** `src/` (di `check.c` e `image.c` solo una parte), `include/`, `machines/cl.cpp`, le prove, PIANO, incarico §3, SCAMBIO, RISULTATI §3, `fnx4_cl.sv`, `fnx4_macchina.sv`, `fnx4_consegna.sv`, `fnxs_exchange.sv`, `fnxs_host.h`, `exchange_platform.c`, le pagine AWS sui tempi scaduti, i pezzi del driver xdma che muovono i dati.

**NON verificato:**
- La F2, la shell e il driver veri.
- Se la shell, dopo un tempo scaduto sull'**OCL**, chiude tutto per 4 ms. AWS lo scrive solo per il PCIS (`AWS_Shell_Interface_Specification.md` r. 241); per l'OCL ho cercato in `hdk/docs` e non c'è.
- 4-8 FPGA (provate 1-3).
- Non rifatte, come chiesto: le prove lunghe intere. Nemmeno `pico.py`, `map.py --change`, il resto di `faults.py`.

## Il banco è fedele?
Sì nelle cose che contano:
- circuito vero, compreso il top di AWS;
- un arbitro del bus controlla ogni indirizzo che la FPGA scrive o legge nella memoria del computer;
- il DMA si ferma a metà e dà ETIMEDOUT come il driver;
- una lettura può superare una scrittura; le parole possono arrivare tardi.

Un limite: `bench_lose` perde *un* accesso o *tutti quelli* di un intervallo. Non fa mai "perso, riuscito, perso". Per questo C1 non esce dalle prove.

## Rilievi

### C1. CRITICO (porta). Due letture perse, con in mezzo una riuscita, passano per un valore vero
**Dove:** `src/cl.c` r. 53, `peek`: `if (*v != UINT32_MAX || (again && id != UINT32_MAX)) return 0;`. Il danno è a r. 78 e 85 (`write_block`) e a r. 176 (`count_rereads`).

**Contratto violato:** `include/fnx_port.h` r. 26: "a machine that does not answer is an error: never words that it has not given". Domanda (a): "non risponde a uno o più accessi". Il PIANO §5 (r. 94) scrive questa regola, ma non dice che cosa resta fuori.

**Che cosa succede:** il registro torna tutto a 1, l'identità risponde, il registro torna di nuovo tutto a 1, l'identità risponde: `peek` ci crede. Se è il conto delle parole prima di un blocco (0x0C), allora `now - before` è il conto vero + 1. Un blocco perso può così risultare "arrivato".

**Prova** (cartella `/tmp/rev8-ext-build/w/lab/rtl-fpga/host-v4`, `src/` identico a quello da rivedere; nel banco ho aggiunto solo la scelta di quali accessi perdere). Primo caricamento dopo l'AFI; persi: prima lettura di 0x0C, seconda lettura di 0x0C, blocco DMA:
```
python3 tests/first.py 1 pattern 6 7 10101
  WRONG after a run: (0, 5) q=0 want 5     load: 0 ''   persi: 'rc rc w40000000'
python3 tests/first.py 989 pattern 12 13 10101
  WRONG q=30162 want 0   FPGA 0 core 0 register 0: 75d2, not 0     load: 0 ''   persi: gli stessi tre
```
Caricamento 0, corsa 0, nessun testo di errore, valore sbagliato. Nel primo caso il programma ha una istruzione sola nel core 0.

**Con due sole letture perse** (trovato dalle prove a caso, `mine.py losses`):
- sequenza 33: la porta dà come ciclo della FPGA `4294967295, not 16`, con codice 0. Dentro una corsa `run.c` lo ferma come errore, quindi lì non fa danno;
- sequenza 29: il conto delle riletture è `4294967295` invece di "non si sa" (`FNX_REREADS_UNKNOWN`). È il numero che SCAMBIO §7 vuole accanto a ogni risultato.

**Quanto è probabile:** quasi niente. Per il valore sbagliato servono insieme:
- tre tempi scaduti in pochi microsecondi, con due letture riuscite in mezzo. Se dopo il primo la shell chiude tutto per 4 ms, serve anche l'host fermo più di 4 ms due volte, proprio lì;
- un conto che torna per caso: nel primo blocco dopo l'AFI basta che si perda una parola sola; dopo serve il numero esatto (core 0 con 33 o 989 istruzioni). Passate le prime 1.024 parole non può più succedere, fino al giro a 2^32.

**Correzione, provata** (`/tmp/rev8-ext-build/fix/c1.diff`, 6 righe). (1) In `write_block`, se `before` è tutto a 1, si manda il blocco una volta senza contarlo, si rilegge il conto, e se è ancora tutto a 1 è "does not answer". È esatta anche quando il conto vale davvero 0xFFFFFFFF, perché il blocco lo sposta, e riscrivere le stesse parole non cambia niente. Con questa i due casi sopra sono giusti. (2) In `count_rereads` un valore tutto a 1 dà `FNX_REREADS_UNKNOWN`.

Le 48 combinazioni di 5 accessi che cominciano con uno perso, in 3 punti attorno al primo blocco (`sweep.py 1 6 9 5`): prima 45 giuste, 1 valore sbagliato, 2 conti falsi; con la correzione 48 giuste. Restano RIGHT anche `map.py --groups cl rereads` e `cl.py --sequences 1 --first 880001`.

**Metodo:** è il secondo giro sulla stessa riga. Invece di un altro giro uguale, conviene mettere nel banco la scelta "quali dei prossimi N accessi si perdono" e provarle tutte sul primo blocco: `first.py` e `sweep.py` sono pronti.

### B1. BASSO (porta, prova 7). Tre guasti che nessuna delle prove indicate vede, e che `faults.py` non spiega
**Contratto:** incarico, prova 7 ("guasti messi apposta, tutti visti"); PIANO §7 ("o scritto perché non cambiano niente"). Il codice di oggi è giusto in tutti e tre. Prova: `python3 /tmp/rev8-ext-build/mine/myfaults.py` (`f1.log`).

| Guasto | Resta RIGHT | Che cosa succederebbe |
| --- | --- | --- |
| `aws.c` r. 45: i segnali non si riaccendono dopo un DMA | `cl`, 16 sequenze | dal primo DMA in poi Ctrl-C, SIGTERM e i timer del cliente non funzionano più |
| `cl.c` r. 244: `fnx_cl_open` senza `cl_reset` | `cl`, 16 sequenze | nessun valore sbagliato (`fnxrt_open` rifà il reset), ma `fnx_cl.h` promette core e scambio puliti |
| `cl.c` r. 225: "the exchange does not turn on" ignorato | `opening`, 144 aperture | invece del motivo giusto si aspetta il tempo massimo |

**Correzione:** nella prova, confrontare la maschera dei segnali prima e dopo una chiamata; per gli altri due, una prova o una riga di spiegazione in `faults.py`.

Un quarto, "la chiusura non dice che la FPGA non si ferma", non esce nelle 16 sequenze di `faults.py`, ma `cl.py` ha il controllo (`falls off`): non lo conto.

### B2. BASSO (corsa, prova 7). Tre guasti di `run.c` non visti e non spiegati
**Contratto:** lo stesso di B1. Il codice di oggi è giusto. Prova: `myfaults.py`, prova `runs`, tutti e tre RIGHT (`f1.log`, numeri 9, 13, 14).
- r. 52: credito accettato anche da un'altra FPGA (tolto `to != f`). È la difesa contro un errore del circuito, e nessuna prova la mette alla prova.
- r. 206: il ciclo più indietro preso dall'ultima FPGA. Non ho visto effetti.
- r. 198: lo stato "è cambiato qualcosa" senza il ciclo t. Non ho visto effetti con l'attesa normale.

**Correzione:** per il primo un guaio nuovo nel banco (un lotto con il mittente sbagliato); per gli altri due una riga di spiegazione in `faults.py`.

L'ottavo non visto (tutti a 1 guardati solo nelle prime 1.024 parole) non cambia niente: chi chiama ne chiede al più 512.

## I rilievi di prima, ricontrollati dopo la mia lettura
| Rilievo | Esito | Prova mia |
| --- | --- | --- |
| `07`/`07b` C1, conto delle parole da una lettura persa | chiuso per una lettura e per 4 ms; il resto è C1 | 88 caricamenti con 989 istruzioni; guasto visto da `map` |
| `07b` M1, segnale durante un DMA | chiuso | guasto visto da `cl` |
| `07` M1 / `07b` B1, misure perse all'apertura | chiuso | 15 letture DMA perse all'apertura: sempre "does not answer", codice 7 |
| `07` B1 / `07b` B2, guasti non visti | chiusi quelli rifatti | "contate due volte", "non si sa che riparte", "nessun tempo per arrivare", "tempo guardato dopo": visti. Gli indirizzi degli anelli: letto, non rifatto |

## Dettaglio che non conto
SIGSTOP e il congelamento di un container non si possono bloccare con `pthread_sigmask`. Dal sorgente del driver (`libxdma.c` r. 3377 e 3433) penso che un DMA in corso finirebbe in ETIMEDOUT, quindi un errore dichiarato e un nuovo caricamento. Non provato: serve il driver vero.

## Come rifare le mie prove
Nella cartella del §C1, con `HOST_V4_BUILD=/tmp/rev8-ext-build/wb HOST_V4_CL_BUILD=/tmp/host-v4`: `tests/mine.py`, `first.py`, `sweep.py`, `open1.py`. Per la correzione: `HOST_V4_SOURCES=/tmp/rev8-ext-build/fix/lab/rtl-fpga/host-v4`. In `/tmp/rev8-ext` nessun sorgente cambiato.
