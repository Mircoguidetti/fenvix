**Rilievi: 1 critico, 0 alti, 1 medio, 1 basso. Corsa: 0 critici, 0 alti, 1 medio, PULITO. Porta: 1 critico, 0 alti, 1 basso, NON PULITO**

# Revisione gstack della corsa e della porta, giro 3 (25/12/2026)

Skill gstack `review`, revisione completa in sola lettura. Codice al commit 5dad7d76, cambi 484d4f48..5dad7d76 più i file interi. Lavoro fatto solo in `/tmp/rev7-gstack` e `/tmp/rev7-gstack-build`.

**Risposta breve**
- I rilievi del giro 2 sono chiusi, tranne un resto del critico delle scritture perse.
- **Critico (C1):** la libreria conta le parole arrivate con il registro 0x0C. Se la *prima* lettura del contatore si perde, il conto parte da un numero falso. Con una coincidenza esatta dice "tutto arrivato" quando un blocco intero è andato perso. L'ho visto sulla CL intera, con la libreria com'è. È rarissimo e si corregge con una riga.
- **Medio (M1):** una sola lettura persa mentre si apre un programma dà un motivo falso ("il programma non è adatto"), oppure lascia il programma impossibile da caricare.
- Le due cose sfuggono per lo stesso motivo: nessuna prova perde un accesso fra l'apertura del programma e il primo caricamento dopo l'AFI.

Parole: **AFI** è l'immagine caricata nella FPGA; **OCL** è la strada dei registri, **DMA** quella dei blocchi; **accesso perso** vuol dire che la shell lo chiude da sola: una scrittura è buttata, una lettura torna tutta a 1; **guasto** è un errore messo apposta.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato con prove mie:**
  - i rilievi del giro 2, uno per uno (tabella sotto);
  - 19 guasti di `faults.py` vicini alle correzioni: 19 visti, e le 8 prove senza guasto sono giuste;
  - 9 guasti miei: 3 visti, 6 no (B1);
  - 191 aperture a caso di un programma con il primo caricamento (in 136 un accesso si è perso davvero), più circa 170 con il punto della perdita scelto da me;
  - semi nuovi: `cl.py` 8 sequenze normali e 12 con `lost_access`, `runs.py` 250, `reset.py` 2 casi. Tutto RIGHT;
  - sanitizer: `runs.py` 25 sequenze, `cl.py` 3 con `lost_access`. Puliti;
  - le due correzioni proposte, in una copia.
- **Letto:** tutti i file di `src/` cambiati, `run.c`, `backend.c`, `places.c`, `cl.cpp`, `cl.py`, `chip.py`, `circuit.py`, `reset.py`, `faults.py`, `fnx4_cl.sv`, `fnxs_host.h`, `exchange_platform.c`, il piano, le pagine di AWS sui tempi scaduti. Solo in parte: `map.py` e `runs.py` (i cambi), `SCAMBIO.md` (§7).
- **NON verificato:**
  - la F2 e la shell vere. Che OCL e DMA smettano insieme di rispondere per 4 ms è il modello del banco. AWS scrive 4 ms per il DMA e dice che ogni strada ha il suo tempo;
  - 4-8 FPGA;
  - `ISA-v4.md`, `CL.md` e `fnx_backend.h`: non li ho riletti, mi sono basato sul circuito e sui commenti che li citano;
  - le prove lunghe intere, `pico.py`, `map.py`, `loader.py` da solo, il resto di `faults.py`;
  - `check.c` e le tabelle di `image.c`, fuori da questi cambi.

## I rilievi del giro 2

| Rilievo | Stato | Prova mia |
| --- | --- | --- |
| `06` C1: deposito piccolo su una scheda caduta | chiuso | 1 e 3 parole, scheda caduta che poi torna: `error 7: 3 words written to 0x258, 0 have arrived`. Poi la libreria vuole un caricamento |
| `06b` C1: un accesso perso | **chiuso, tranne C1 qui sotto** | registri riletti, scambio non acceso, lettura tutta a 1: i guasti si vedono. 12 sequenze nuove con `lost_access`: RIGHT |
| `06` M1: `dead_state` accusa la libreria giusta | chiuso | `--first 70004 --often dead_state`: RIGHT |
| `06b` A1: altro programma dopo un errore | chiuso | tolto il reset: visto da `runs` e da `cl` (`0 resets to open a program and load it`) |
| `06b` M1: pausa dell'host nel DMA | chiuso | pausa di 200 ms, 1 e 3 parole: nessun errore, `q = 500`. Il guasto si vede |
| `06b` B1: conto delle riletture troppo basso | chiuso nel codice | il guasto "conto che non è arrivato" si vede. Un altro guasto lì vicino no: B1 |
| `06` B1: quattro guasti non visti | chiuso | tre visti, il quarto scritto con il motivo |
| `06` B2: libreria vecchia riusata | chiuso | `#error` in 7 file inclusi, uno per volta: ricostruita sempre |
| `06` B3: regola vecchia nel piano | chiuso | `PIANO.md` §4.6 dice due volte `wait_ns`, come `run.c` |

**Le correzioni hanno portato errori nuovi?** No. C1 e M1 c'erano già prima.

## Rilievo della porta

### C1, CRITICO: un blocco perso può passare per arrivato
**Dove:** `src/cl.c:66` e `:73`, `write_block`.
```
TRY(peek(c, f, V4_CL_WORDS, &before, err));   una lettura persa dà before = 0xffffffff, e nessuno lo guarda
...
if (now - before == n) return 0;              diventa: parole già contate + arrivate + 1 == n
```
**Contratto:** `fnx_port.h` (`write` dà 0 o un errore); `PIANO.md` §5 («si guarda che 0x0C sia salito di tante quante ne sono partite»).

**Prova sulla CL intera, libreria com'è** (`/tmp/rev7-gstack-build/firstload.py`). Un programma con 989 istruzioni nel core 0, primo caricamento dopo l'AFI. Il guaio è quello del banco (`bench_lose` tipo 3, 4 ms) e comincia alla lettura di 0x0C prima del terzo blocco. Contatore: 989 + 34 = 1.023. Il blocco è di 1.024 registri, e nessuno arriva: 1.023 + 0 + 1 = 1.024, "tutto bene".
```
python3 firstload.py 989 79 80
after 79: 789 accesses lost, first: read of 0xc; load: code 0; resets 3;
  AFTER: AssertionError register q: 0xd9a, it should have been 0x5; error text of the library: ''
python3 firstload.py 988 79 80   (e 990)
after 79: 789 accesses lost, first: read of 0xc; load: code 0; resets 4; state right
```
Rifatto tre volte, sempre uguale. Con 988 o 990 istruzioni la coincidenza non c'è: la libreria se ne accorge e ricarica.
In piccolo, con le chiamate di AWS finte (`mock/t.c`): `counter 0 before, 1 of 9 words lost, first look lost: code 0`.

**Conseguenza:** caricamento e corsa dicono 0, e il registro è sbagliato.

**Quanto è probabile:** pochissimo. Servono insieme:
- il primo caricamento dopo l'AFI: dopo i primi blocchi il contatore supera 1.024 e il caso non può più succedere, finché non fa il giro a 2^32;
- la lettura di 0x0C persa e il blocco perso, tutto o in parte;
- il numero esatto. Con il blocco perso tutto intero, il core 0 deve avere 1, 33 o 989 istruzioni.

È CRITICO perché la scala dice così: risultato sbagliato senza errore.

**Correzione, provata:** dopo la riga 66, `if (before == UINT32_MAX)` dare `FNXRT_EMACHINE` ("non risponde"). Lo stesso caso dà allora `resets 4; state right`.
**Nelle prove:** in `opening` (`tests/cl.py:443`) si perdono solo scritture, e solo dentro `fnx_cl_open`. Le altre azioni partono da un programma già caricato. Serve un accesso perso, anche per 4 ms, durante apertura e primo caricamento dopo un'AFI nuova. Più il caso delle 989 istruzioni scritto a mano, perché a caso non esce: le mie 191 aperture a caso non l'hanno trovato.

## Rilievo della corsa (caricatore)

### M1, MEDIO: una lettura persa all'apertura del programma dà un errore falso, o lo lascia bloccato
**Dove:** `src/image.c`, `v4_read_sizes`: nessuno guarda se le misure lette sono tutte a 1. La correzione del giro 2 ha messo il controllo solo sulla memoria del core, poche righe sotto.
**Contratto:** `PIANO.md` §3: `EUNSUITABLE` vuol dire programma giusto ma non per questo core. E §5, accessi persi.
**Prova** (`firstload2.py`, `firstload3.py`): una sola lettura DMA persa, poi la scheda sta bene.
```
registro 18: code 3: the program is for L 3 and 2 x 1 cores, the machine has L 255 and 255 x 255
registro 19: code 3: this library does not know a machine with NLOT 255, CN 255, XF 65535, DT 2
registro 20: il programma si apre senza errore; poi load: code 5: FPGA 0: the core is not the one of when the program was opened
             altri tre caricamenti, senza perdere niente: codes [5, 5, 5]
```
**Conseguenza:** nei primi due casi si dà la colpa al programma o alla macchina. Nel terzo ogni caricamento fallisce per sempre: bisogna chiudere e riaprire il programma, e il testo non lo dice. Nessun valore sbagliato.
**Correzione, provata:** in `v4_read_sizes`, se una delle tre parole è tutta a 1, `FNXRT_EMACHINE` ("non risponde"). Con questa, 18 casi su 18 dicono il motivo giusto.

## Rilievo delle prove (porta)

### B1, BASSO: cinque guasti che nessuna prova vede e nessuno spiega
**Contratto:** `PIANO.md` §7, prova 7: ogni guasto visto, o scritto perché non cambia niente. Il codice di oggi è giusto in tutti e cinque i casi.

| Guasto | Prova che resta RIGHT | Che cosa succederebbe |
| --- | --- | --- |
| `cl.c`, `count_rereads`: tolto `n == FNX_REREADS_UNKNOWN` | `lost`, 24 sequenze | dopo un "non si sa" il conto riparte da quasi 0 e sembra buono |
| `image.c`: tolto `memory > s->W`, riga nuova | `lost`, 24 sequenze | una lettura persa vale "il core ha la memoria" |
| `cl.c`, `cl_reset`: tolto `c->on = 0` | `loads`, 6 sequenze | riletture contate due volte dopo un reset fallito |
| `cl.c`: attesa delle parole 0 invece di 100 ms | `late`, 4 sequenze | errore falso se le parole arrivano appena più tardi. Nel banco arrivano sempre entro la seconda occhiata |
| `cl.c`, `write_exchange`: metà alte degli indirizzi (registri da 32) non rilette | `opening`, 200 aperture (semi 60-259) | niente nell'uso normale: `fnxrt_open` rifà il reset e riscrive tutto prima che parta un lotto. Quindi la prova non può vedere un indirizzo sbagliato lì, anche se il suo commento lo promette |

Un sesto, la cadenza (registro 7) non riletta, passa anche lui: cambia solo la velocità, e non lo conto.
**Correzione:** dopo un "non si sa", pretendere "non si sa" fino alla chiusura; la prova di M1 copre la seconda riga; nel banco, parole che arrivano dopo qualche ms; per l'ultima, scrivere il motivo in `faults.py`.

## Le quattro domande
1. **Rilievi del giro 2 chiusi?** Sì, tranne il resto descritto in C1.
2. **Errori nuovi dalle correzioni?** No.
3. **Altri casi?** Valore sbagliato: C1. Errore falso e programma bloccato: M1. Lotti o crediti persi, scritture fuori posto in memoria: nessuno trovato.
4. **Le prove vedono gli errori?** Quasi: B1, e il buco fra apertura del programma e primo caricamento.

**Consiglio sul metodo:** è il terzo giro di fila con la stessa classe, "una lettura tutta a 1 presa per buona". Conviene chiuderla in un punto solo: `peek` in `cl.c` e la lettura delle misure rifiutano il valore tutto a 1, tranne dove è già trattato. Poi una prova che perde ogni accesso, uno per volta, dall'apertura della CL alla prima corsa.

## Dettagli che non conto
- **Un segnale durante il DMA.** Nel sorgente pubblico del driver XDMA di Xilinx (`libxdma.c`), con alcuni kernel, un segnale ferma il trasferimento e chi l'ha chiesto riceve `ETIMEDOUT`, non `EINTR`. `aws.c` lo dà come errore, quindi nessun valore sbagliato. Quale versione usi AWS non l'ho trovato: non è nei file scaricati, e all'indirizzo che ho provato non c'è.
- I due guasti di `opening` si vedono perché il banco cade ("a process has died"), non per un testo dell'arbitro. Vale lo stesso.

## Parti della skill
- **Eseguite:** passo 1 (cambi e file interi), passo 3 (lettura, casi limite, controlli allentati), passo 4 con `sections/review-army.md` e `specialists/cross-cutting.md`, l'unico specialista che c'è, fatto da me: C1, M1. Le prove le ho lette intere, non in forma breve.
- **`gate-integrity.md`:** nessuna prova tolta o spenta. `dead_state` pretende l'errore solo da una FPGA che ha qualcosa da leggere: giustificato da `06` M1. I due guasti tolti da `faults.py` erano su codice che non c'è più.
- **`sections/edge-case-audit.md`:** letto, non eseguito. Codex non è installato, e il revisore esterno è un altro lavoro.
- **Saltate perché gstack non è installato:** telemetria, programma di avvio, `gstack-review-log`, `gstack-gate-diff`, `gstack-review-precision`. Passo 5 (correzioni) saltato: sola lettura.

Pre-Landing Review: 3 issues (1 critical, 2 informational)
- `[CRITICAL] (10/10) src/cl.c:66` - prima lettura del contatore persa e non guardata
- `[INFORMATIONAL] (10/10) src/image.c, v4_read_sizes` - misure tutte a 1 prese per buone
- `[INFORMATIONAL] (10/10) tests/faults.py` - cinque guasti non visti

Gate edits: none: nessun controllo allentato senza motivo.
