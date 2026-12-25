**0 CRITICI, 0 ALTI, 2 MEDI, 5 BASSI. PULITO.** I due medi sono frasi di `RISULTATI.md`, non errori del programma.

# Revisione gstack di `RISULTATI.md` e degli ultimi cambi delle prove (25/12/2026)

Skill gstack `review`, completa, in sola lettura. Guardati `changes.diff` e `docs/rtl-fpga/host-v4/RISULTATI.md`, contro i log, i rapporti, il codice e il piano.

**Risposta breve**
- **Cambi (A):** giusti. Le prove nuove vedono i guasti che dicono di vedere, su tutti e due i circuiti.
- **Documento (B):** tutti i conti tornano con i log. Due frasi però non sono vere: che cosa contano le 2.990 fotografie, e quanti guasti non si vedono (9, non 1).

Parole: **guasto** = errore messo apposta. **Coda** = posti dove un core tiene gli invii (`XSEND`) che aspettano. **Margine** = cicli che il caricatore aggiunge prima di dire libero un posto della coda.

## Cosa ha verificato / cosa NON ha verificato

**Rifatto da me (in simulazione)**

| Prova | Esito |
| --- | --- |
| `map.py --groups start queue`, circuito di oggi e circuito di E2 | RIGHT tutti e due |
| `faults.py --only` con i 3 guasti chiesti, circuito di oggi e di E2 | 3 visti su 3, tutte e due le volte |
| `map.py --change --only V4_QUEUE_MARGIN` con il gruppo `queue` nuovo | 2 visti su 2 |
| `pico.py --cl` (nessun log lo mostrava) | RIGHT, 3.000 cicli |
| `pico.py`, firmware intero sul modello (nessun log) | RIGHT, 621.533 cicli |
| ASan e UBSan, corti: `loader.py` (400 rotti), `runs.py` (30 sequenze) | RIGHT |
| margine della coda sul circuito, 4 misure diverse (programma mio) | il §3.2 del documento è vero (vedi B4) |

**Numeri rifatti dai log con un programma** (`/tmp/rev12-gstack-build/t/count.py`): 25 lavori, 24 RIGHT e 1 WRONG, tutti al commit 3de2eb68; 8.659, 5.974 e 1.680 programmi; 297 memorie negate; 88 controlli; 3.000 sequenze e 5.220 programmi; 200, 100, 60 e 200 sequenze sulla CL; 2.555 + 1.461 = 4.016; 48 e 48 `reset`; 67 numeri e 43 + 44 + 44 = 131 cambi; guasti 129 su 130, più i 2 rifatti = 131. **Tornano tutti.**

**Controllati anche:**
- la tabella del §4 contro la prima riga dei 22 rapporti: giusta;
- dopo 121dcd01 sul ramo sono cambiati solo `small-cl` e `host-v4`: vero. Dopo la corsa su GitHub `src/`, `include/` e `machines/` non sono cambiati;
- fuori dalle cartelle di questo lavoro i suoi commit toccano solo `.github/workflows/host-v4.yml`, che l'incarico permette.

**NON verificato**
- La F2, la shell e il driver veri.
- Le prove lunghe non le ho rifatte: valgono i log.
- Il numero della corsa (51796745728): nei log non c'è, e non ho usato la rete.
- La CL intera con ASan e UBSan: vale quello che dicono `11` e `11b`.

## Rilievi

### M1. MEDIO. Le "2.990 fotografie prese con lotti in viaggio" non hanno lotti in viaggio
**Dove:** `RISULTATI.md` r. 24. Il log dice `2990 snapshots with a queue`.
**Che cosa conta davvero:** `fnxrt_queued_groups`, cioè gli ingressi già chiesti al banco e non ancora usati. Stanno nella memoria dell'host (`runtime-host/src/run.c:209`: `rt->queue.n + (rt->queue.error != 0)`; `sequences.py:298`). Non sono lotti fra le FPGA.
**Prova:** ho contato i lotti in viaggio nel modello al momento di ogni fotografia, nelle prime 300 sequenze della stessa corsa:
```
snapshots 1282 | with a queue 278 | with a queue, and batches on their way 3 | with a queue, nothing on its way and no credit missing 209
```
Quindi 3 su 278, circa l'1 %.
**Conseguenza:** il documento dice provato, 2.990 volte, un caso che in quelle 300 sequenze capita 3 volte.
**Correzione:** "2.990 fotografie prese con ingressi già chiesti al banco e non ancora usati".

### M2. MEDIO. I guasti che nessuna prova vede sono 9, il documento dice 1
**Dove:** `RISULTATI.md` r. 31: "131 su 131 visti. Un altro non cambia niente".
**Prova:** in fondo a `tests/faults.py` (r. 182, "Not in the list, because nobody could see them") le voci sono 9:
```
faults 131
not seen bullets 9
```
Il documento parla solo dell'ultima (`cl_reset` che non guarda `stopped`). Fra le altre otto ce ne sono che qualcosa cambiano: un errore falso alla seconda pausa lunga dell'host; un errore che arriva più tardi e con un testo più povero; lo stato letto prima di j, che farebbe danno se la shell di AWS non tenesse l'ordine.
**Conseguenza:** chi legge crede che la prova 7 copra più di quello che copre. Il codice di oggi in quei punti è giusto.
**Correzione:** "131 su 131 visti. Altri 9 non si possono vedere con queste prove: elenco e motivo in fondo a `tests/faults.py`", con una riga su quello dell'ordine della shell.

### B1. BASSO. "Stessi sì e stessi no" lascia fuori 201 programmi
**Dove:** r. 23. **Prova:** i programmi del log sono 8.860. Gli 8.659 si hanno togliendo quelli dove la prova ammette una differenza voluta: 179 con due cicli in volo, 19 con campi malformati, 3 troppo grandi per Python.
```
loader all 8860 apart 201 compared 8659
```
Anche i controlli di Python sono 90: 2 sono tolti con il motivo (`loader.py`, `NOT_HERE`).
**Correzione:** aggiungere "altri 201 li trattiamo diversamente apposta: elenco nel `README.md`" e "88 su 90, gli altri 2 qui non possono scattare".

### B2. BASSO. Due righe della tabella contano una cosa un po' diversa da quella scritta
- **r. 26, "un accesso perso in ogni punto, 4.016 casi":** i punti sono 193+98, 449+215 e 691+362, cioè 2.008. Ogni punto è provato due volte: 2.008 casi con un accesso perso, 2.008 con la scheda muta per 4 ms (`cl.py`, `every_point`). I programmi sono 3.
- **r. 27, "48 casi":** sono 24 casi con 2 `reset` ciascuno (`reset.py --cases 24`; il log somma 48 `resets`).

**Correzione:** scrivere "2.008 punti, ognuno con un accesso perso e con 4 ms di silenzio" e "48 `reset` in 24 casi".

### B3. BASSO. "Sul circuito che sta oggi […]: tutte le prove del §1" non è vero per tutte
**Dove:** r. 12. **Prova:** `loader.py` scrive in una porta finta (`Recorder`, in `tests/recorder.c`). `runs.py` e il firmware intero di `pico.py` girano sul modello C++ (`build/model.so`), senza Verilator e senza il circuito. La tabella lo dice per la prova 2 e per il firmware, la frase in cima no.
**Correzione:** "prove 3, 4, 6 e il pezzo di PicoRV32 sul circuito; 1, 2 e il firmware intero sulla libreria e sul modello".

### B4. BASSO. Due commenti del gruppo `queue` dicono il contrario di quello che si misura
**Dove:** `tests/map.py` r. 205 e r. 228.
**Prova (a).** Il commento dice che il margine 4 "is not larger than it has to be". Il §3.2 del documento dice il contrario, e ha ragione il documento. Sul circuito, con 8 posti e una libreria che accetta tutto:

| Misure | margine 2: accettati che traboccano | margine 3: accettati che traboccano / rifiutati ma giusti | margine 4: rifiutati ma giusti |
| --- | --- | --- | --- |
| L=4, DT=2 | 6 | 0 / 0 | 7 |
| L=7, DT=2 | 6 | 0 / 0 | 7 |
| L=3, DT=1 | 6 | 0 / 0 | 6 |

Con L=3 e DT=2 l'elenco dei casi dice lo stesso.

**Prova (b).** Il commento nuovo dice "256 places, all used". Il programma scelto (305 invii per core) ne usa 255. L'ho provato su una copia del circuito che dà errore già al 256° valore:
```
256 places, 305 XSENDs a core: right
256 places, 306 XSENDs a core: … errors 20 of the machine: a queue of XSENDs is full
```
**Conseguenza:** nessuna per chi usa la libreria: sul circuito vero 306 invii vanno bene.
**Correzione:** nella scelta di `at`, a pari picco prendere il programma più lungo (306 invii); correggere il commento di r. 205. Nel documento si può scrivere che il margine in più vale anche con L = 4 e 7.

### B5. BASSO. Una misura promessa dal piano manca e non è dichiarata
**Dove:** `PIANO.md` r. 118, prova 3: "Si misura quanto rallenta il credito".
**Prova:** nessuna prova stampa questo numero (cercato in `tests/` e in tutti i log), e `RISULTATI.md` non ne parla. L'unico numero, +29 %, è del giro 1 (`gstack/01`) e vale per la regola vecchia, poi cambiata.
**Conseguenza:** non è fra le prove di chiusura dell'incarico, quindi non blocca.
**Correzione:** misurarlo, o scriverlo fra le cose non misurate.

## Parti della skill
- **Eseguite:** passo 1 (il diff era già pronto), passo 3, passo 4 con `review-army.md` e `specialists/cross-cutting.md`, l'unico specialista che c'è. L'ho fatto io, come chiesto.
- **Danni che non si possono annullare:** nessuno. Cambiano solo prove, commenti e documenti.
- **Non eseguite:** `edge-case-audit.md` vuole Codex, che non è installato. Avvio, telemetria e i programmi `gstack-review-*` non li ho lanciati, perché scrivono fuori dalle cartelle permesse. Il passo 5 (correzioni) è saltato: sola lettura.
- **Deciso da Claude, da rivedere:** M1 e M2 sono medi e non alti, perché sono frasi sbagliate su prove vere e non nascondono un difetto del programma.

Pre-Landing Review: 7 issues (0 critical, 7 informational).
Gate edits: "is not asked again" passa dalla prova `lost` a `start`: kept, perché `lost` non lo vedeva e `start` lo vede sui due circuiti. Gli `assert` di `start` sono diventati più severi.

## Nota di servizio
I primi due comandi (`map.py` e `faults.py`) li ho lanciati senza `HOST_V4_CL_BUILD`, che la riga assegnata non metteva. Hanno quindi usato, e forse riempito, la cartella comune `/tmp/host-v4/cl`. Non ho cancellato niente. `make` ha creato `build/` dentro l'esportazione. Il circuito di E2 l'ho estratto dal repo in sola lettura.
