**Rilievi: 1 critico, 1 alto, 0 medi, 2 bassi. Corsa (caricatore, run, backend, places): 0 rilievi, PULITO. Porta (cl.c, aws.c e le sue prove): 1 critico, 1 alto, 2 bassi, NON PULITO**

# Revisione gstack della corsa e della porta, giro 5 (25/12/2026)

Skill gstack `review`, revisione completa in sola lettura. Codice al commit 86f41502, cambi cf7e81b5..86f41502 più i file interi. Lavoro solo in `/tmp/rev9-gstack` e `/tmp/rev9-gstack-build`.

**Risposta breve**
- **Critico (C1):** la correzione del critico del giro 4 ha un caso scoperto. Una scrittura può dire "tutto bene" con una parola mancante. Servono tre guai di fila, quindi è quasi impossibile. È critico solo perché la scala dice "risultato sbagliato in silenzio". Ho provato una correzione di 6 righe: 0 casi sbagliati.
- **Alto (A1):** la prova 7 (guasti) a questo commit non può passare: 4 guasti su 121 non valgono: 2 non si possono provare, 2 non sono visti. Il codice in quei 4 punti è giusto: messi bene, i guasti si vedono tutti.
- Nella corsa non ho trovato niente. Il workflow è sicuro.

Parole: **accesso perso** = la shell lo chiude da sola: una scrittura è buttata, una lettura torna tutta a 1. **Guasto** = errore messo apposta. **AFI** = immagine caricata nella FPGA. **0x0C** = conto delle parole arrivate con il DMA.

## Cosa ha verificato / cosa NON ha verificato
**Verificato con comandi miei:**
- i rilievi del giro 4, uno per uno (tabella al §1);
- 273 strade intere (apertura, caricamento, corsa) con accessi persi a gruppi o sparsi, 1-3 FPGA: sempre giuste o un errore (`t/pat.py`);
- 6.000 letture di registri e 500 blocchi da 1 a 2.048 parole attorno al giro di 0x0C, con accessi persi a caso: 0 sbagliati, 0 errori falsi. Guardati anche il ciclo j e gli errori (`t/regs.py`);
- 42 punti di `--openings` (passo 97): RIGHT;
- guasti del progetto rifatti: 6 di `map` sul conto delle parole, 2 di `opening`, crediti di un'altra FPGA: 9 visti su 9. I 4 di A1: vedi sotto;
- guasti miei: §3 e B1.

**Letto:** `cl.c`, `aws.c`, `backend.c`, `run.c`, `places.c`, `common.c`, `image.c`, `internal.h`, `include/`, `cl.cpp`, `cl.py`, `faults.py`, `circuit.py`, i cambi di `map.py`, `model.cpp` e `runs.py`, il workflow, `fnxs_host.h` (quasi tutto), `exchange_platform.c`, `fnx4_cl.sv`, `CL.md`, `RISULTATI.md` §3, `PIANO.md`, incarico §3, le pagine AWS sui tempi scaduti.

**NON verificato:**
- la F2, la shell e il driver veri. Se il driver possa tornare prima che le parole siano arrivate non lo so: il codice e il piano lo danno per possibile;
- 4-8 FPGA (provate 1-3);
- le prove lunghe intere, e gli esiti su GitHub (non guardati);
- `reset.py`, `pico.py`, `loader.py`, `map.py --change`, sanitizer: non lanciati in questo giro;
- gli altri guasti di `map` nati prima: la mia corsa è stata fermata dal tempo massimo senza risultato;
- `ISA-v4.md`, `SCAMBIO.md`, `fnx_backend.h`, `check.c`, `chip.py`, `reset.py`: non riletti. Il driver xdma: solo cercato per parole.

## 1. I rilievi del giro 4
| Rilievo | Stato | Prova mia |
| --- | --- | --- |
| `08b` C1: due letture perse con una riuscita in mezzo | **chiuso com'era descritto; resta C1 qui sotto** | `pat.py` e `regs.py`: 0 sbagliati |
| `08` M1: `--openings` si fermava al punto 53 | chiuso nella prova | 4.000 punti; con 3 FPGA 674 letture e 366 scritture; 42 punti giusti. Il guasto nato da lì però non è visto (A1) |
| `08` B1 e `08b` B1: segnali mai ridati | chiuso | tolta la riga, `cl` dà DIFFERENT |
| `08b` B1, gli altri due | uno spiegato in `faults.py`; per `fnx_cl_open` senza `cl_reset` c'è il nuovo controllo in `opened()` (letto, non rifatto) | |
| `08b` B2: credito da un'altra FPGA | chiuso | guasto visto da `runs`; gli altri due sono spiegati |

## 2. Rilievi della porta

### C1. CRITICO. Con il conto sconosciuto, la parola in più può contare al posto di una persa
**Dove:** `src/cl.c` r. 89-95, `write_block`.
**Contratto violato:** `PIANO.md` §3, «dopo ogni scrittura con il DMA il contatore 0x0C deve essere salito di tante parole quante ne sono partite». Qui `write` dà 0 e una parola manca.

**Che cosa succede**, con 0x0C a 0 (primo blocco dopo l'AFI):
1. le 8 letture di 0x0C sono perse: `before` diventa 0xFFFFFFFF, che non è vero;
2. parte la parola in più, ma arriva un momento dopo;
3. il conto è ancora 0, e 0 − 0xFFFFFFFF fa 1: il programma crede che sia arrivata. Da qui `before` = 0;
4. parte il blocco da n parole e una si perde. Il conto è 1 + (n − 1) = n: "tutte arrivate".

**Prova alla porta** (`t/late.py`: libreria com'è, 60 semi, blocchi da 2, 3 e 5 parole, banco com'è con `bench_pattern` 0x4ff e `bench_late` 1):
```
seed 0 code 0 written [1000, 1001] there is [5807, 1001] count 2
seed 1 code 0 written [1000, 1001, 1002] there is [1000, 63677, 1002] count 3
2 parole: 34 sbagliate in silenzio, 26 errori   3 parole: 27, 32, 1 giusta   5 parole: 12, 42, 6 giuste
```
**Prova con il caricamento intero** (`t/e2e2.py 1000 1220 [9] 6`): 1 volta su 220 `fnxrt_load` dà 0 e manca una parola del programma. Lì la corsa dopo si ferma con un errore («a core without its program»). Con un'altra istruzione persa potrebbe dare numeri sbagliati: questo non l'ho riprodotto.

**Quanto è probabile:** quasi niente. Servono insieme 8 letture perse di fila (un silenzio della shell basta), il driver che torna prima delle parole, e una sola parola persa subito dopo. E solo con il conto vero a 0.
**Perché le prove non lo vedono:** `map.py` prova gli accessi persi e `late_words` le parole in ritardo, mai insieme.

**Correzione, provata** (nella copia `/tmp/rev9-gstack-build/dbg`): aspettare una lettura vera, e credere a "tutti 1" solo se durano 100 ms. Al posto della r. 89:
```c
const uint64_t since = aws_now();
while (peek(c, f, V4_CL_WORDS, &before, err)) {
  before = UINT32_MAX;
  if (aws_now() - since > WRITES_LAND_NS) break;
  aws_relax();
}
```
Dopo: 0 sbagliati in silenzio su 180 (erano 73), 167 giusti; `map.py --groups cl rereads` RIGHT; `regs.py` 0 sbagliati. Costa 100 ms ogni 2^32 parole. Conviene mettere `bench_late` a caso anche nel giro da 6.000 di `map.py`.

### A1. ALTO. La prova 7 non passa: 4 guasti su 121 non valgono
**Dove:** `tests/faults.py` r. 28 (prova `third`), e le voci «words that have arrived not counted», «the time is looked at after the words», «the registers of the third FPGA not looked at», «half of the addresses of the rings not looked at».
**Contratto violato:** incarico §3, prova 7: «guasti messi apposta, tutti visti».

**Prova (a), testo che non c'è più.** `cl.c` r. 82-83 è cambiata e le due voci no:
```
python3 tests/faults.py --only 'the time is looked at after' --processes 1
A FAULT THAT CANNOT BE TRIED late  the time is looked at after the words: the text to change is there 0 times
WRONG
```
Lo stesso per «words that have arrived not counted» (testo trovato 0 volte).

**Prova (b), punti sbagliati.** `third` prova i punti 988-1090. Sono letture del programma a **2** FPGA (2, (2, 218)) … (2, (2, 316)). Le scritture di quello a 3 cominciano a 1920:
```
python3 tests/faults.py --only third --processes 1
MISSED  third  the registers of the third FPGA not looked at: RIGHT
MISSED  third  half of the addresses of the rings not looked at: RIGHT
0 of 2 seen
WRONG
```
In più il numero del punto cambia con il guasto: chi guarda meno registri fa meno letture, e la lista si sposta (da 1920 a 1876 con «half of the addresses»). Quindi correggere solo i due numeri non basta: con 1990-2030 il secondo guasto resta MISSED.

**Il codice è giusto e le prove possono vederli:**
- con il testo nuovo, i primi due sono visti (`t/myfaults.py M1 M2`);
- `third` alla scrittura 84 dà «FPGA 2 is turned on with an address that is not its own in register 32»; «half of the addresses» si vede alle scritture 85, 87 e 89.

**Conseguenza:** la lista intera (che non ho rifatto) finisce per forza WRONG, e il guasto che accende una FPGA con un indirizzo sbagliato non è coperto. L'errore si vede, non è silenzioso.
**Correzione:** aggiornare i due testi; scegliere i punti di `third` con programma, tipo e numero (3 FPGA, scritture 79-110), non con il posto nella lista; prima di lanciare tutto, un controllo veloce che ogni testo ci sia una volta.

### B1. BASSO. Tre guasti nelle righe nuove che le prove indicate non vedono, e che `faults.py` non spiega
**Contratto:** prova 7, come sopra. Il codice di oggi è giusto.

| Guasto mio | Resta RIGHT |
| --- | --- |
| `cl.c` r. 115: tolto `*d == UINT64_MAX`, la scheda muta è creduta anche dal DMA | `map` e `dead`; anche `cl`, semi 30000-30015 |
| `cl.c` r. 115: DMA fallito ignorato (è la correzione di 86f41502) | `map`, `cl`, `dead` |
| `cl.c` r. 92: la parola in più va sul registro j e azzera il ciclo | `map`, `cl`, `lost` |

**Perché:** nel giro da 6.000 di `map.py`, `read` legge solo la memoria (`1 << 18`), mai un registro, e dopo un blocco nessuno riguarda j.
**Correzione:** `read` anche su 0x80000006, e dopo ogni blocco rileggere j. Il mio `regs.py` fa tutte e due le cose.

### B2. BASSO. `PIANO.md` §5 descrive ancora la regola tolta
**Dove:** `docs/rtl-fpga/host-v4/PIANO.md` r. 94: «un registro tutto a 1 si rilegge dopo aver letto l'identità della CL, ed è un valore solo se torna uguale e l'identità c'è».
**Prova:** in `peek` (r. 47-53) l'identità non si legge più e tutti 1 non sono mai un valore; il piano non è nei cambi di questo giro. È la regola che al giro 4 ha dato il critico: chi la segue lo rimette.
**Correzione:** scrivere la regola nuova, il DMA per i registri a tutti 1 e la parola in più.

## 3. Le cinque domande
1. **Rilievi del giro 4 chiusi?** Sì, tranne il resto di C1.
2. **Errori nuovi?** Sì: C1 (la parola in più è nata qui) e A1.
3. **Altri valori sbagliati, blocchi, errori falsi, lotti o crediti persi, scritture fuori posto?** Solo C1.
4. **Le prove vedono gli errori?** Non tutte: A1 e B1. Miei guasti visti: parole non contate, tempo guardato dopo, base non spostata, credito di un'altra FPGA, segnali bloccati.
5. **Workflow sicuro?** Sì: `contents: read`, nessun segreto, credenziali non tenute, `ubuntu-24.04` standard, `max-parallel: 6`, parte solo se cambia `run.txt` sul ramo del lavoro. Nessun segreto nel diff.

## Dettagli che non conto
- `cl.py --openings 7 --first 100000` e `cl.py --sequences 0` provano zero casi e dicono RIGHT. Nessuna riga di `run.txt` lo fa.
- `faults.py` conta come "seen" una prova che supera 480 s, come già scritto nel giro 4.

## Parti della skill
- **Eseguite:** passo 1 (cambi e file interi), passo 3 (lettura, casi limite, controlli allentati), passo 4 con `sections/review-army.md` e `specialists/cross-cutting.md`, l'unico specialista che c'è, fatto da me e non da un altro agente, come chiesto.
- **`gate-integrity.md`:** nessuna prova tolta. `tests/cl.py`, `not_written`: da `==` a `<= … < before + 60`. Nel diff il motivo non c'è; lo segno aperto, senza prova di danno.
- **`sections/edge-case-audit.md`:** letto, non eseguito: vuole Codex, che non è installato.
- **Saltate perché gstack non è installato:** avvio, telemetria, `gstack-review-log`, `gstack-gate-diff`, `gstack-review-precision`. Passo 5 (correzioni) saltato: sola lettura.

Pre-Landing Review: 4 issues (2 critical, 2 informational)
- `[CRITICAL] (9/10) src/cl.c:89` - la parola in più in ritardo copre una parola persa
- `[CRITICAL] (10/10) tests/faults.py:28` - prova 7 WRONG: 2 guasti non provabili, 2 non visti
- `[INFORMATIONAL] (9/10) src/cl.c:92,115` - tre guasti nelle righe nuove non visti
- `[INFORMATIONAL] (10/10) PIANO.md:94` - regola vecchia

Gate edits: `tests/cl.py`, `not_written`: conto esatto diventato un intervallo: open.

Programmi miei in `/tmp/rev9-gstack-build/t`.
