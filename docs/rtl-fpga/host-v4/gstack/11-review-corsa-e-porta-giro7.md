**Corsa (caricatore, run, backend, places): 0 critici, 0 alti, 0 medi, 0 bassi: PULITO. Porta (cl.c, aws.c e le loro prove): 0 critici, 0 alti, 0 medi, 3 bassi, tutti nelle prove: PULITO**

# Revisione gstack della corsa e della porta, giro 7 (25/12/2026)

Skill gstack `review`, revisione completa in sola lettura. Codice al commit 3de2eb68, cambi 60785176..3de2eb68 più i file interi. Nessun file del progetto è stato cambiato. Lavoro solo in `/tmp/rev11-gstack` e `/tmp/rev11-gstack-build`.

**Risposta breve**
- In `src/` non ho trovato difetti. I due cambi del programma (la parola in più scrivibile, i registri tolti dalla mappa) sono giusti.
- Con la coda da 256 posti il programma host è giusto al confine: 256 valori accettati e corsa giusta, 257 rifiutati con il numero nel testo.
- I tre rilievi sono bassi. Dicono che tre prove nuove guardano meno di quello che scrivono. Per ognuno c'è una correzione corta.

Parole: **guasto** = errore messo apposta in una copia. **Coda** = posti dove un core tiene gli invii (`XSEND`) che aspettano. **0x34** = stato dell'orologio dei core. **Accesso perso** = la shell lo chiude da sola, senza dirlo.

## Cosa ha verificato / cosa NON ha verificato
**Verificato con comandi miei** (programmi in `/tmp/rev11-gstack-build/t`):

| Prova | Esito |
| --- | --- |
| `map.py --groups start number clock cl`, circuito di oggi | RIGHT |
| gli stessi gruppi sul circuito di E2 (b1b6b9a1); `cl.py` su E2, 8 sequenze da 1710000 | RIGHT (`clock` su E2 non ha niente da guardare) |
| `map.py --groups start number clock` e `cl.py`, 5 sequenze da 1740001, con ASan e UBSan | RIGHT |
| `cl.py`: 26 sequenze da 1700000; 8 da 1730000 con `--often lost_clock` | RIGHT |
| `runs.py`: 400 sequenze da 1720000 | RIGHT |
| `queue256.py` (mia): programmi che vogliono 255, 256 e 257 posti, sulla CL intera | con 256 posti: 255 e 256 accettati e giusti, 257 rifiutato; con 512 posti: 257 accettato e giusto |
| `mid.py` (mia): orologio perso attorno e in mezzo a un DMA, 2 FPGA, 1-1.024 parole, a volte con accessi persi; 160 casi | 0 valori sbagliati; la FPGA sana non dà mai «orologio perso» (la prova ammette lì solo errori da accesso perso) |
| 5 guasti del progetto, quelli nuovi o cambiati (`faults.py --only`) | 5 visti su 5 |
| `map.py --change` per `V4_R_RUN` e per 4 numeri dell'orologio | 10 cambi visti su 10 |
| banco dell'orologio com'era prima (senza i 400 cicli di `connect_shell`) | `clock` dice DIFFERENT: la prova nuova vede il difetto del giro 6 |
| pagina di sola lettura: lettura O_DIRECT vera del kernel | pila 4096, `.rodata` `Bad address`; in `cl.o` non c'è più `nothing` statico |

**Letto:** `cl.c`, `aws.c`, `run.c`, `backend.c`, `places.c`, `image.c`, la fine di `check.c`, `include/`, `internal.h`, `cl.cpp`, `map.py`, `cl.py`, `faults.py`, `circuit.py`, `hooks.c`, `PIANO.md`, `README.md`, il workflow, `run.txt`; `fnx4_core.sv`, `fnx4_macchina.sv`, `fnx4_cl.sv`, `fnxk_control.sv`, `fnxk_flush.sv`, `fnxk_crossing.sv` in parte; `fnxs_host.h`, `exchange_platform.c`; i cambi del circuito.

**NON verificato:**
- la F2, la shell e il driver veri;
- la cassetta nelle LUT: in Verilator `CAS_STYLE` non cambia il comportamento, quindi le prove girano con il valore di serie. Cosa ne fa Vivado qui non si vede;
- più di 3 FPGA; `loader.py`, `pico.py`, `reset.py`, l'elenco intero dei guasti e di `--change`: non lanciati interi, le prove lunghe girano altrove. Il loro esito non l'ho guardato;
- la prima metà di `check.c`, `model.cpp`, `SCAMBIO.md`, `ISA-v4.md`: non riletti;
- `fewer-bram.yml`: è nel diff ma è di un altro lavoro, letto e basta.

I rapporti del giro 6 li ho letti solo dopo la mia lettura del codice.

## 1. I cambi sono giusti?
- **`uint64_t nothing` non più costante:** giusto. Il driver chiede le pagine in scrittura (`cdev_sgdma.c` r. 323). Il banco ora risponde EFAULT come il driver, e il guasto è visto.
- **`connect_shell`:** giusto, vedi la tabella.
- **Registri 0x10-0x24 tolti dalla mappa:** nessuno in `host-v4` li usa più. `bench_lost` li scrive con il numero, come dice il commento.
- **`number`:** vede davvero quello che dice. Un caricamento che non scrive il numero di corsa (guasto mio) dà «nothing moves».
- **`start`:** vede N e gli ingressi fermi non riletti (due guasti miei). Per gli altri due casi, vedi B1 e B2.

## 2. L'host è giusto su questo circuito?
Sì. Il circuito è cambiato solo nel parametro `CAS_STYLE` e nel numero di posti della coda, che l'host legge dal registro 19 (`image.c`, `v4_read_sizes`). Registri, indirizzi, 0x30, 0x08 e 0x34 non sono cambiati rispetto al commit del giro 6.

## 3. Valori sbagliati, errori falsi, lotti o crediti persi, blocchi, errori di memoria?
Nessuno trovato, né leggendo né con le prove sopra. Resta il caso già scritto nel piano: 0x0C già a tutti 1 all'apertura.

## Rilievi (porta, prove)

### B1. BASSO. `start` può prendere un errore vecchio per quello della corsa
**Dove:** `tests/map.py`, `group_start`: `why = L.fnxrt_error(…)`, poi `assert why, '… and no error'`.
**Che cosa succede:** la prima corsa con gli ingressi fermi lascia un testo di errore voluto, e `fnxrt_error` lo tiene. `why` quindi non è mai vuoto, e quell'`assert` non può scattare. Per N e per gli ingressi fermi rimedia la riga dopo («after writing»); per la maschera e per l'avvio no.
**Prova (a),** `stale.py`, il testo prima che la scrittura si perda, in tutti e 4 i casi:
```
before the loss, fnxrt_error is: 'input i: fnxrt_set_input is needed before a run with held inputs'
```
**Prova (b),** un guasto in `run.c`: se la corsa non parte, dà uscite a zero e dice che è andato tutto bene. È un valore sbagliato senza errore, proprio quello che la prova dice di cercare:
```
start | missed | RIGHT        e stampa: write of 0x44: input i: fnxrt_set_input is needed before a run with held inputs
lost  | seen   | DIFFERENT: sequence 61018 …
```
**Conseguenza:** nessuna per chi usa la libreria, e il guasto lo vede `cl.py --often lost_access`. Per questo è basso.
**Correzione, provata in una copia:** `before = L.fnxrt_error(x.s.rt.r).decode()` prima di `x.m.lose(…)`, e `assert why != before` al posto di `assert why`. Con la libreria giusta resta RIGHT; con il guasto: `DIFFERENT: start: AssertionError write 3 of a start lost, and no error`.

### B2. BASSO. La maschera persa è provata dove non cambia niente
**Dove:** `tests/map.py`, `group_start`, caso `lost = 1` (registro 0x60).
**Che cosa succede:** la maschera vale 0 prima e 0 dopo, quindi perderne la scrittura non cambia niente («all is right»).
**Prova:** guasto mio, la maschera scritta e non riletta (`if (a == … V4_R_MASK) return poke(…)`):
```
start | missed | RIGHT      lost | missed | RIGHT      cl | missed | RIGHT
```
Gli stessi guasti su N e sugli ingressi fermi sono visti.
**Conseguenza:** il codice di oggi rilegge la maschera ed è giusto. Se la rilettura si rompesse, leggendo `run.c` la corsa finirebbe comunque in errore o giusta (l'host conosce la maschera per conto suo), solo più tardi e con un testo più povero. Questo l'ho dedotto dal codice, non provato.
**Correzione:** in `start` un programma con il lotto di fermata e una maschera diversa fra le due corse, e il guasto in `faults.py`. Oppure scriverlo fra i guasti che non fanno danno, in fondo all'elenco.

### B3. BASSO. Le sequenze con la coda da 256 posti non la riempiono mai
**Dove:** `tests/cl.py` r. 30 (`CONFS`, `XF=256`) e il commento in cima a `github/run.txt`.
**Che cosa succede:** i programmi a caso di quella misura usano al più 2 posti. Provano che il circuito da 256 si costruisce e che l'host ne legge la misura, non che 256 posti bastino.
**Prova (a),** `peaks.py`, le sequenze 300000-300199 di `run.txt`:
```
121 programs of run.txt with XF 256; the most places that one needs: 2
```
**Prova (b),** una copia con `XF=2` al posto di 256, 32 di quelle sequenze sulla CL intera:
```
16 sequences, 23 programs with a queue of 2 places; RIGHT
16 sequences, 24 programs with a queue of 2 places; RIGHT
```
**Conseguenza:** nessun difetto nascosto. Il confine è provato dal gruppo `queue` di `map.py` con 8 posti, e a 256 l'ho provato io. Manca solo una prova che resti nel progetto. Inoltre «half of the time» in `run.txt` è 2 sequenze su 5, e nessuna delle `--openings`.
**Correzione:** un caso in più nel gruppo `queue`, come `t/queue256.py`: 4 core, una corsia, 256 posti giusti e 257 rifiutati. Dura circa 30 secondi, con la costruzione del circuito.

## Parti della skill
- **Eseguite:** passo 1, passo 3 (lettura, casi limite, controlli allentati), passo 4 con `sections/review-army.md` e `specialists/cross-cutting.md`. È l'unico specialista che c'è: `checklist.md` e l'opzione `--all-specialists` in questa versione non esistono. L'ho fatto io e non un altro agente, come chiesto.
- **Danno che non si può annullare:** nessuno trovato.
- **`sections/edge-case-audit.md`:** letto, non eseguito: vuole Codex, che non è installato.
- **Saltati:** avvio, telemetria, `gstack-review-log`, `gstack-gate-diff`, `gstack-review-precision`: non li ho lanciati, perché scrivono fuori dalle cartelle permesse. Il passo 5 è saltato: sola lettura.
- **Deciso da Claude, da rivedere:** i tre rilievi sono BASSI e non MEDI, perché ogni errore che potrebbe fare danno è visto da un'altra prova.

Pre-Landing Review: 3 issues (0 critical, 3 informational)
- `[INFORMATIONAL] (10/10) tests/map.py, group_start` - un testo di errore vecchio vale come errore della corsa
- `[INFORMATIONAL] (9/10) tests/map.py, group_start` - la scrittura persa della maschera non cambia niente
- `[INFORMATIONAL] (10/10) tests/cl.py:30` - la coda da 256 posti non si riempie oltre 2

Gate edits: `faults.py`, tempo massimo da 480 a 900 s: kept (un guasto che non finisce resta «seen», solo più tardi); `opening` da un punto su 40 a uno su 6, solo 2 FPGA e scritture: kept (i due guasti sono visti); «a register written is not looked at» da `lost` a `start`: kept (visto).
