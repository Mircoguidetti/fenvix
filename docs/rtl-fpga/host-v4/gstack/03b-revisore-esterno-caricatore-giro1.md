**Esito: 0 critici, 0 alti, 0 medi, 5 bassi.** PULITO

Revisore esterno, giro 1, sul caricatore in C (`lab/rtl-fpga/host-v4`, commit 2dfef172, copia in `/tmp/rev3-ext`). Non ho guardato `src/run.c` (tranne `v4_errors` e `v4_drain`, che `program()` e `load()` chiamano), `machines/` e i rapporti in `gstack/`. `src/places.c` l'ho solo letto, non rivisto. Non ho cambiato niente nel repository tranne questo file.

In breve: su tutti i programmi che le due parti accettano, l'immagine scritta dal C è uguale a quella di `carica4.py`. Le differenze trovate sono solo su che cosa si accetta in casi estremi, e su due testi.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato (MISURATO):** quello che c'è nella tabella in fondo, con programmi e strumenti miei.
- **NON verificato:** la CL vera e il DMA (`cl.c` non c'è ancora); la corsa; il circuito con più di 6 core caricato con le parole del C (lì ho solo il confronto con Python); se una scelta sbagliata è uguale nel C e in Python, il confronto non la vede.

## Rilievi

### B1. BASSO. Con una macchina da più di 4.096 parole di programma il C accetta, Python rifiuta
- **Dove:** `src/image.c`, `suitable()`: `c->nwords <= s->P`, con P letto dalla macchina. `carica4.py` confronta sempre con la costante P = 4.096.
- **Prova:** un core, 4.097 istruzioni `SET`, `P` del documento 8.192, macchina che dice P = 8.192. Python: `unsuitable, core (0, 0): 4097 parole di programma, il core ne tiene 4096`. C: `good`. Con 4.096 sono uguali.
- **Conseguenza:** nessuna sul core di oggi (P = 4.096). La scelta del C segue il piano (§2: i limiti sono quelli letti), ma la differenza non è scritta e la prova 1 non la vede: `CHANGES` prova P solo più piccolo.
- **Correzione:** scriverla nel `README.md` e in `compare()`, con un caso P = 8.192 in `edges()`.

### B2. BASSO. Numeri sopra 2^40: il C dice "programma sbagliato", Python no, e non è scritto
- **Dove:** `src/check.c`, `MOST` e `parameters()`.
- **Prova:** programma vuoto, un parametro alla volta.

| Parametro | Python | C |
| --- | --- | --- |
| `X` = 2^40 + 1 (nessun lotto di stato) | accettato | sbagliato: `X: 1099511627777 outside 1-1099511627776` |
| `P` = 2^40 + 1 | accettato | sbagliato |
| `Q` = 2^40 + 1 | non adatto | sbagliato |
| `vcpl` = 2^40 + 1 | non adatto | sbagliato |

  Con 2^40 esatto le due risposte sono uguali. La prova 1 usa 2^40 come valore più grande, quindi non arriva mai al caso diverso.
- **Conseguenza:** nessun programma vero ha questi numeri. È una differenza che manca nell'elenco del `README.md` ("Where our loader is stricter").
- **Correzione:** una riga nel `README.md`, e un valore sopra 2^40 nella prova.

### B3. BASSO. Un'uscita costante più larga della sua larghezza viene accettata, poi ogni lettura fallisce dando la colpa alla macchina
- **Dove:** `src/check.c`, `written()`: il controllo "it starts with bits set above its width" c'è per i registri, non per le uscite che sono costanti (ISA §2.5: il valore sta in `init`).
- **Prova:** uscita `o` larga 4 bit nel posto [0, 0, 700], `init` = [[700, 65535]], nessuna istruzione, su una porta finta con memoria vera. Apertura e caricamento: bene. Dopo una corsa di 1 ciclo la lettura di `o` dà l'errore 7 (`EMACHINE`): `o: the machine gives bits set above the width`, e la chiamata dopo (la fotografia): `fnxrt_load is needed first`. Il modello Python, sulla stessa uscita: `ErroreV4 o: bit accesi sopra la larghezza 4`.
- **Conseguenza:** un errore del compilatore sembra un guasto della macchina, e ricaricare non serve. Anche `carica4.py` accetta questo programma: quindi non è una differenza fra i due caricatori, è un controllo che manca accanto a quello dei registri.
- **Correzione:** in `written()`, per ogni uscita guardare l'ultima parola: se il posto è `P_CONSTANT`, i bit sopra la larghezza devono essere 0.

### B4. BASSO. Se dopo un errore della macchina falliscono i `reset`, il testo del primo errore si perde
- **Dove:** `src/backend.c`, `load()`: ogni tentativo riscrive `err`. Il piano (§3, ordine del caricamento) dice: "Dopo un `reset` gli errori letti prima finiscono nel testo, se poi va male".
- **Prova:** porta finta che accende il bit 0 degli errori alla prima scrittura, poi due `reset` che falliscono con il testo "fermo non arriva". Risultato: `5: load: fermo non arriva`. Dell'errore `errors 01 of the machine` non resta niente.
- **Conseguenza:** chi legge il messaggio cerca un guasto dello scambio, e non sa del primo errore. Il codice di ritorno è comunque un errore, nessun valore sbagliato.
- **Correzione:** tenere il testo del primo tentativo e metterlo in coda all'ultimo.

### B5. BASSO. Un nome con un "a capo" rompe la regola "un avviso per riga"
- **Dove:** `src/image.c`, `v4_tables()`, avviso `input %s, word %u: no core uses it`. `fnx_backend.h` dice degli avvisi "one line each".
- **Prova:** ingresso con nome `a\nFPGA 0: x` che nessun core usa. `fnxrt_warnings` torna `input a\nFPGA 0: x, word 0: no core uses it\n`: due righe, e la seconda sembra un avviso di una FPGA.
- **Conseguenza:** solo il testo. Anche la prova 1 si ferma con questi nomi (`english()` non riconosce l'avviso): 33 dei miei primi 2.196 programmi, tutti per questo motivo, con l'immagine già trovata uguale.
- **Correzione:** scrivere i caratteri di controllo del nome in un altro modo, o una riga nel `README.md`.

## Che cosa ho provato senza trovare problemi

| Prova | Risultato |
| --- | --- |
| Generatore mio: 1-8 FPGA, tori fino a 4 × 3, periodi da 6 a 900 cicli, caselle in più lotti, lotti fino a 200 voci in ordine a caso, copie che usano parole del padrone, messaggi in rete, CN 1-8, DT 1-12, limiti stretti a caso | 3.425 programmi, 1.921 accettati da tutti e due: stesse parole, stessi rifiuti (a parte gli avvisi di B5) |
| Riempimento delle code degli `XSEND`: il numero esatto (con XF = 2 lo scrivono tutti e due nel testo), non solo "sta o non sta" | 705 confronti, 0 diversi, 39 dei quali con 20 valori o più, il più grande fra 180 e 199 |
| Programmi del mio generatore con una o due cose cambiate a caso, nel documento o nelle istruzioni | 5.358, stesso esito e stessa immagine |
| Istruzioni: parole da 64 bit a caso e quasi giuste contro `decodifica` di Python, campo per campo | 2.496.000 parole, 1.936.733 buone: 0 diverse. `make_isa_table.py --check`: a posto |
| AddressSanitizer e UBSan: generatore, 414 programmi cambiati, 6.854 richieste di memoria rifiutate su 76 programmi | nessun errore, memoria tutta resa |
| `program()` e `load()` in fila sulla stessa macchina: 600 aperture di 12 programmi (1-3 FPGA) con letture, scritture, `check` e `reset` che falliscono a caso ed errori accesi dalla macchina | dopo ogni caricamento riuscito la memoria della macchina è quella di Python; senza guasti nessun errore; memoria tutta resa |
| Ogni scrittura sta in uno spazio solo e dentro le misure della macchina | mai fuori |
| **Il circuito vero** (Verilator, banco di `core-v4`) caricato con le parole del C, nell'ordine del C, comprese quelle in più che Python non scrive | CN = 1 su 1 core e CN = 2 su 2 × 3 core: 318 programmi, 27.314 parole in più, corse uguali al modello a ogni ciclo |
| Campi delle tabelle contro i bit letti da `fnx4_raccolta.sv`, `fnx4_consegna.sv`, `fnx4_passo.sv`, `fnx4_core.sv` | uguali (letti nel codice, e provati dalla riga sopra) |
| Misure grandi: 2.048 core, 4.096 passi di raccolta, un lotto di 4.096 parole | uguale a Python; apertura e caricamento 1,5 s |
| Valori al limite: `W` 32.768, `Cp` 2.048 con il posto 2.047, un posto di cassetta scritto due volte, `NX` 256 e 2.048 | uguali |
| `tests/loader.py` con altri numeri (`--programs 12 --broken 3000 --first 900000`) | `RIGHT` |

I miei programmi di prova sono in `/tmp/rev3-ext/mio` (`gen.py`, `peak.py`, `mut.py`, `isa_fuzz.py`, `ext.py`, `port.py`, `seq.py`, `testo.py`, `mem.py`, `rtl.py`, `grande.py`): non sono nel repository.
