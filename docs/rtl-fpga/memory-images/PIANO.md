# Memorie riempite da file: la regola e il piano (24/12/2026)

**In breve.** Un circuito o un programma che porta il contenuto iniziale di una memoria prende un numero di versione nuovo: quello di oggi **più 100**. Chi oggi legge quei file rifiuta un numero che non conosce, quindi si ferma invece di partire con la memoria a 0. Il programma compilato dice, per ogni memoria con un contenuto, se il file si può cambiare senza ricompilare oppure no.

Parole usate: **immagine** è il file con il contenuto iniziale di una memoria; **lettura anticipata** è una lettura che, con più FPGA, il compilatore fa un ciclo prima e tiene in un registro in più (`anticipa.py`); **caricatore** è chi mette il programma compilato in un modello o nelle FPGA.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato leggendo il codice** (commit c63cefc3, traduttore 30076969): i lettori di oggi che controllano il numero di versione e quali accettano (`fnx.py`: solo 0; `fnx2.py`: solo 2; `fase2/motore/modello_rif.py`: solo 1; `fase3/modello/modello_rif.py`: 1 e 2; `modello_v4.py` e `program.c`: solo 4); i passi che ricreano le memorie; il codice di Verilator 5.054 che legge i file (`verilated.cpp`).
- **Verificato leggendo:** anche `modello_v5.py` rifiuta un numero diverso da 5 (regola K1, `docs/rtl-fpga/corsia-v4/prova/corsia_isa.py` r. 162); lo riprova la prova F.
- **NON verificato, lo dicono le prove di questo piano:** tutto quello che riguarda il risultato.
- **Fuori:** memorie più grandi di 64 KiB per core, file ELF, stampa, fine del test, prove RISC-V.

## 1. La regola

### 1.1 Che cosa porta il circuito (FNX-IR)
- `fnxir 100` = la versione 0 con immagini, `fnxir 102` = la versione 2 con immagini. **Un circuito senza immagini si scrive come oggi, carattere per carattere.**
- Dopo le dichiarazioni, per ogni memoria con immagine:

```
image %MEM loadable|fixed hex|bin|- LSB START|- END|- SHA256|- PERCORSO|-
words %MEM INDICE v0 v1 ... v15
```

  - `LSB`, `START`, `END` sono i numeri della chiamata nel sorgente (`END` = `-` se non è data): servono a leggere un altro file con le stesse regole. Per una memoria senza file nel sorgente il formato e `START` sono `-`: il formato lo deve dire chi carica, se no ci si ferma. `PERCORSO` è quello assoluto usato in traduzione, `SHA256` l'impronta del file; `-` se il contenuto non viene da un file. Un percorso con spazi si scrive con `%20` e simili.
  - `words`: valori in esadecimale, righe da 16 con indice multiplo di 16; le righe tutte a 0 non si scrivono. Il lettore è stretto: indici in ordine, valori che stanno nella larghezza, niente ripetizioni.
- **In memoria** (oggetto `Fnx`, senza passare dal testo): le immagini stanno in `f.images`. Se ce n'è almeno una, leggere `f.mems` **è un errore**: un passo che non conosce le immagini si ferma da solo. Chi le conosce usa `f.take_images()`, che dà il circuito senza contenuti e, a parte, i contenuti per nome.
- `leggi_testo(testo)` rifiuta 100 e 102; li accetta solo con `leggi_testo(testo, images=True)`. Così anche dopo l'innesto ogni strada non preparata si ferma.

### 1.2 Che cosa porta il programma compilato
- `isa` + 100: 101, 102, 104, 105. In più rispetto a oggi:
  - `immagini`: per nome della memoria, formato, `lsb`, `start`, `end`, percorso, impronta, parole diverse da 0;
  - `derivati`: tutti i registri delle letture anticipate, nel formato di `ISA-v4.md` §8 con le operazioni FNX-IR. Il modello v4 di oggi legge invece operazioni dell'ISA, perché così sono scritti i suoi circuiti di prova: da 100 in su vale solo il formato del contratto, sotto resta quello di oggi;
  - `loadable`: i nomi delle memorie che si possono riscrivere. È una garanzia di chi ha scritto il programma: **ogni valore calcolato prima della corsa dal contenuto di quelle memorie è in `derivati`**. Le memorie `fixed` non ci sono. È obbligatorio da 100 in su.
- Un programma v4 senza immagini può avere `loadable` anche lui: serve per i depositi (1.4). Se manca, nessuna memoria si può riscrivere.
- **Chi apre il programma deve dire di conoscere le immagini**, come per il circuito: `Programma(...)` e `da_file(...)` rifiutano da 100 in su se non ricevono `images=True`. E sull'oggetto già aperto `p.memorie` è un errore se ci sono immagini: chi le conosce usa `p.memories_with_images()`. Così si ferma anche chi riceve un `Programma` aperto da un altro (`fast_run.py`, `carica4.py`).
- **Nell'host il contenuto lo scrive la libreria**, non la strada: `fnxrt_load`, dopo il `load` della strada, scrive da sé le parole di `immagini` con la `write` che c'è già. Un'immagine data da fuori sostituisce quella del programma nella libreria: vale anche dopo un altro `fnxrt_load`, che la riscrive e rifà i `derivati`. Così vale per ogni strada, anche per una scritta dopo che non sa niente delle immagini.
- Lo stesso per il file di testo dei modelli C++ (`.fnxm`): numero nuovo, il contenuto dentro, i nomi in `loadable` e quanti sono i `derivati` (servono a `nomi.cpp` per fermarsi).
- I registri delle letture anticipate partono già dal valore giusto: la parola che l'indirizzo iniziale legge nell'immagine.

### 1.3 Quando un'immagine si può cambiare (`loadable`) e quando no (`fixed`)
- `loadable` se **tutte e due** le cose sono vere:
  1. il contenuto viene da una sola `$readmem` eseguita sempre, oppure la memoria parte tutta a 0;
  2. ogni valore calcolato da quel contenuto si sa rifare. Nel circuito che esce dal traduttore vuol dire: il traduttore non l'ha usato per calcolare niente. Nel programma compilato vuol dire: i soli valori calcolati sono quelli delle letture anticipate, e sono tutti in `derivati`. Lo controlla il codice, non chi legge: il contenuto sta in un contenitore che segna ogni lettura.
- In ogni altro caso `fixed`: il programma gira giusto con il suo contenuto e rifiuta di cambiarlo.
- Una memoria che nessuno scrive e che non ha un contenuto oggi sparisce. Resta una memoria se chi traduce ne dà il nome (`--loadable NOME`); lo stesso per una RAM senza file da riempire da fuori. Se il nome è sbagliato, o la memoria diventa registri, la traduzione si ferma. Senza quell'opzione niente cambia rispetto a oggi.

### 1.4 L'immagine data da fuori
- Si dà per nome della memoria: `load_image(NOME, FILE)`, solo prima del ciclo 0; il formato (`hex` o `bin`) si aggiunge quando il circuito non lo dice.
- **Entra dopo gli `initial` e prende il posto di tutto il contenuto:** la memoria vale 0 dove il file nuovo non dice niente, non il valore del file vecchio. È uguale a Verilator rilanciato con quel file al posto del primo. Dove "prima" e "dopo" gli `initial` darebbero valori calcolati diversi la memoria è `fixed`, quindi la domanda non si pone. Resta un caso, scritto nel manuale: un `initial` che mette solo zeri. Caricando prima, Verilator li rimetterebbe; noi carichiamo dopo. E se due memorie leggono lo stesso file, qui ne cambia una sola, quella nominata: il caricatore lo scrive in un avviso. (Corretto il 25/12 dopo la revisione del codice: vale solo se si possono cambiare tutte e due. Se una non si può cambiare, o diventa registri, anche l'altra è `fixed`, perché l'avviso poteva perdersi.)
- Il caricatore accetta solo se quel nome è in `loadable`. Poi scrive la memoria e rifà **tutti** i `derivati`, in ogni copia. Se no si ferma: nome sbagliato, memoria tolta perché non serve a nessuna uscita, memoria `fixed`, o programma di oggi, che `loadable` non ce l'ha.
- **Lo stesso controllo entra in tutti i caricatori che ci sono già** (cercati con `git grep` su chi scrive una memoria). Sono di due tipi:
  - **deposito di alcune voci:** `deposita` (`modello_v4.py`) e `fnxrt_deposit` (`state.c`). Vuole il nome in `loadable`, a ogni ciclo e non solo al ciclo 0;
  - **stato rimesso:** `ripristina` (`modello_v4.py`, ereditato da `motore4.py` e `modello_v5.py`) e `load` (`fast_run.py`). Una regola sola per ogni caso:
    - **programma da 100 in su:** si rimette solo una fotografia vera dello stesso programma. `fotografia()` ci scrive un'impronta (programma, immagini e valori); se manca o non torna, cioè se lo stato è fatto o cambiato a mano, ci si ferma. Per cambiare una memoria c'è `load_image` o il deposito. `fast_run.py` su questi programmi non parte proprio;
    - **programma senza immagini (1, 2, 4, 5):** se manca anche un solo registro ci si ferma; se ci sono tutti passa, come oggi. Resta un limite, dichiarato: questi programmi non portano i dati per controllare uno stato **messo insieme a mano** con memorie diverse. Le prove della corsia lo fanno apposta, con stati presi dall'interprete.
  - `fnxrt_restore` e il ripristino del banco della fase 3 (`br_ripristina`) prendono solo fotografie intere: non cambiano. Il file della fotografia dell'host ha già la sua impronta; chi la riscrive apposta dopo aver cambiato i valori la inganna, oggi come domani: limite dichiarato.
- Una lista `derivati` che manca o è vuota non dice niente (`emit_v5.py` la scrive vuota sempre): conta solo `loadable`. I depositi **sui registri** restano come oggi dove i derivati si rifanno già (`deposita`, `fnxrt_deposit`). `fnxn_scrivi` di UVM (`nomi.cpp`) non li rifà: con un'immagine e una lettura anticipata un registro cambiato lascerebbe il valore vecchio. Quindi lì, se il programma ha immagini e `derivati` non è vuoto, la scrittura di un registro si ferma con un messaggio.
- Restano fuori dal controllo le funzioni che scrivono **una parola a un indirizzo** della macchina (`fnxm_scrivi_m`, `m4_scrivi_mem`, la porta dell'host): non sanno i nomi. Le chiama solo un caricatore con il controllo.

### 1.5 I quattro vincoli
| Vincolo | Come |
| --- | --- |
| un programma vecchio si ferma | numero + 100; `f.mems` e `p.memorie` che si fermano sugli oggetti in memoria |
| cambiare solo il file non fa ricompilare | `loadable` e `derivati` |
| una memoria mai scritta non sparisce | `--loadable NOME` |
| valori calcolati dal contenuto | rifatti (`derivati`), se no `fixed` |

## 2. Il lettore dei file
Uguale a Verilator 5.054, con tre scelte nostre: **ci fermiamo** se il file manca e se ci sono cifre `x` o `z` (Verilator va avanti, con valori che dipendono dalle opzioni); un file **corto** passa, con un avviso; una parola più larga della memoria perde le cifre alte come in Verilator, con un avviso.

## 3. Come si lavora
- **Un albero di prova fuori dal repository:** i file di c63cefc3, il traduttore di 30076969, e sopra le modifiche. I percorsi fra le cartelle restano quelli veri, quindi si sa quale file è caricato.
- **Nel repository** (`lab/rtl-fpga/memory-images/`): una modifica pronta (`patches/`) per ogni padrone, il programma che costruisce l'albero e le applica, i circuiti, le prove, i risultati. **Quello che si consegna è quello che si prova.**
- **I file di lavoro del compilatore** (`chip.fnx`, `pezzoP.fnx`), che altre prove rileggono, si scrivono con il contenuto dentro e quindi con il numero nuovo, e lì **ogni immagine è `fixed`**: sono circuiti già passati dalle letture anticipate, con registri che partono dal contenuto. Lo stesso per il circuito che `compila_fpga.py` dà alle prove (`info['fnx']`). Cambiare immagine si può solo sul circuito di partenza e sul programma, che ha i `derivati`.
- **Il contenuto si stacca all'ingresso del compilatore e si riattacca all'uscita.** I passi in mezzo (`catene_mux.py`, `morti.py`, divisione, parole, LUT) lavorano sul circuito senza contenuti e non cambiano: meno file da toccare e meno posti dove perderlo. Solo `anticipa.py` riceve i contenuti, per il valore iniziale dei suoi registri. Un controllo scritto a parte confronta il programma finito con il circuito di partenza, memoria per memoria e parola per parola.

| # | Modifica | File |
| --- | --- | --- |
| 1 | contratti e lettori | `FNX-IR.md`, `FNX-IR-v2.md`; `fase1/fnxir/` (`images.py` nuovo, `fnx.py`, `interprete.py`); `n5-clock/fnxir2/` (`fnx2.py`, `abbassa.py`, `interprete2.py`) |
| 2 | compilatore | `fase2/compilatore/` (`anticipa.py`, `compila_fpga.py`), `compilatore-v4/` (`compila4.py`, `fronte.py`, `controlla4.py`), `fase3/programmi/compila_v2.py` |
| 3 | modelli | `fase3/modello/` e `fase2/motore/` + `fase2/modello/`: `modello_rif.py`, `veloce.py`, `esporta.py`, `motore.cpp` con `fnxm_scrivi_m` |
| 4 | UVM | `g1-g2/programma.py`; `nomi.cpp` legge il numero nuovo, resta chiuso alle scritture in memoria e, con `derivati`, a quelle nei registri |
| 5 | core v4 | `isa-v4/modello_v4.py`, `corsia-v4/modello_v5.py`, `core-v4/modello/carica4.py`, `core-v4/chip/chip4.py`, `lane-compiler/emit_v5.py` e `compile_lane.py`; `ISA-v4.md`. `fast_run.py` e `motore4.py`/`motore4.cpp` restano chiusi alle immagini: li ferma `p.memorie`, e per `carica4.py` anche `blocco()`; in `fast_run.py` cambia solo `load` (tutti i registri o fermo). I programmi di prova `genera_v4.py`, `prove_v4.py`, `genera_v5.py`, `prove_v5.py`, `core-v4/banco/denso4.py` scrivono `loadable`. Cambia anche il contratto della corsia, `CORSIA-v4.md` (r. 98, 111 e 136: `isa` = 5) |
| 6 | host | `runtime-host/src/` e il commento di `include/fnx_backend.h`, `ISA.md`, `CL.md`; `runtime-host/tests/` scrive `loadable` |
| 7 | apertura | traduttore (`execute.py`, `netlist.py`, riga di comando) |

Un pezzo di 4-6 può restare **chiuso** invece che aperto, ma allora la prova d'apertura deve vederlo fermarsi con il messaggio delle immagini.

## 4. Le prove, in ordine
| # | Che cosa | Passa se |
| --- | --- | --- |
| A | lettore contro Verilator, 2.000 file a caso e i casi strani uno per uno | 0 diversi; dove si ferma lui ci fermiamo |
| B | un circuito per forma (elenco in `CONTROLLO-24-12-memorie.md`, prova 2), più una catena di due letture anticipate fra due memorie con immagine e un indirizzo iniziale fuori dalla memoria; Verilator contro interprete contro modello C++ con 1 e 2 FPGA, dal ciclo 0 | 0 diversi, o fermi con un messaggio |
| C | PicoRV32 con la memoria dentro, letta senza un registro in mezzo, firmware della fase 1 | registri, memorie e uscite uguali **dal ciclo 0** per almeno 1.000 cicli, poi uscite e stato finale fino alla fine; con 2 FPGA almeno una lettura anticipata **della memoria con l'immagine** |
| D | lo stesso programma compilato, **con 1 e con 2 FPGA**, con due immagini che danno parole diverse al ciclo 0: PicoRV32, `rom_reg.sv`, `first = mem[0]` dopo `$readmemh` nello stesso `initial`, memoria mai scritta letta a un indirizzo costante | PicoRV32 e `rom_reg.sv`: **uguali** dal ciclo 0 a Verilator rilanciato con quel file. Gli altri due: uguali, o fermi con un messaggio |
| E | i guasti: `anticipa.py` di oggi (devono fallire PicoRV32 e `rom_reg`); contenuto portato ma registro che parte da 0 (`rom_reg`: 0, 51, 34, 17); registro con il valore dell'immagine di prima, su tutti e quattro i circuiti di D; memoria `fixed` accettata lo stesso, da `load_image` e dai due depositi; caricatore senza controllo; contenuto perso in ogni passo | ogni guasto visto, con l'errore atteso |
| F | i lettori di oggi davanti a 100-105; ogni caricatore, nuovo o già esistente (`load_image`, i due depositi, `ripristina`, `fast_run.load`), davanti a un'immagine per un programma di oggi (anche quelli di `genera_v4.py` senza `derivati`) o per una memoria `fixed`; nei modelli Python, uno stato fatto o cambiato a mano su un programma con immagini, anche con `first = mem[0]` diventato una costante in una memoria scritta; un'immagine nuova su `chip.fnx` e `pezzoP.fnx`; un registro scritto da `fnxn_scrivi` in un programma con immagini e derivati; un `Programma` con immagini dato a chi non le conosce | tutti fermi |
| G | circuiti senza immagini: testo, programma e file identici a prima byte per byte, più le prove che ogni padrone ha già (per la corsia anche `sources.py`: le impronte dei file cambiati vanno rifatte), con i soli documenti v4 che depositano in una memoria cambiati (`loadable`) | nessuna differenza |
| H | **prova d'apertura:** cerca nel codice ogni strada che legge un circuito o scrive o esegue un programma; una strada non in elenco è un errore; su ognuna passa `rom_reg` | 68, 51, 34, 17 o fermo con il messaggio; sui file di oggi fallisce |

A ogni passo: skill gstack e un revisore nuovo, fino a zero critici e alti.

## 5. Rischi
- **Il traduttore cambia ogni ora.** La modifica 7 è fatta su 30076969 e andrà riportata: per questo è piccola e separata, e ha le sue prove.
- **Un valore calcolato dal contenuto che sfugge.** È il rischio più serio. Difese: il contenitore che segna ogni lettura; la prova D con la seconda immagine; circuiti a caso con due immagini.
- **Una strada o un caricatore dimenticato.** È successo tre volte già in questo piano, sempre trovato dal revisore. Per questo si cambia metodo: la ricerca automatica della prova H si scrive **per prima**, e l'elenco dei file di §3 è quello che trova lei.
- **La prova d'apertura che non trova una strada.** Le strade sono tante (centinaia di file di `lab/rtl-fpga/`, prove comprese; il numero e l'elenco li scrive la prova) ma passano tutte da poche **porte**: i lettori del circuito, l'oggetto `Fnx`, i lettori e gli scrittori del programma, i caricatori in C e C++. La prova d'apertura fa tre cose:
  1. prova ogni porta con `rom_reg` in tutte le forme: contenuto nel sorgente e immagine per nome, da file e da oggetto in memoria, 1 e 2 FPGA, anche su un programma compilato con i file di oggi;
  2. mette ogni file in una sola riga di elenco: **chiusa** (usa le porte senza dire di conoscere le immagini, quindi la porta la ferma) o **aperta** (dice di conoscerle: `images=True`, `take_images`, `memories_with_images`, `load_image`). Una strada aperta senza una sua prova con `rom_reg` è un errore;
  3. cerca chi **salta** le porte: un lettore scritto a parte (chi guarda da sé `fnxir`, `isa` o `FNXM`), una seconda classe `Programma` o `Fnx`, chi usa i campi interni, chi esegue un `Programma` senza toccare `p.memorie`, chi scrive una memoria. Ognuno deve avere la sua prova o la prova si ferma.
