# Passo 0 (R7), parte A: verifica nel codice della protezione in scrittura

Data: 12 dicembre 2026. Solo lettura del codice, nessun esperimento.

Sorgente letto: `openjdk/jdk21u` su GitHub, commit `44be5c6faa2608aa81e9bf95d7aeb669a5308e1c` (2 dicembre 2026).
Tutti i percorsi sotto sono relativi a `src/hotspot/` di quel commit.

Metodo: gstack `plan-eng-review` (formato dei risultati: gravità, fiducia 1-10, riga di codice citata). Lo script di avvio di gstack (`gstack-skill-start`) è stato bloccato dalla modalità automatica di questa sessione: ho seguito le istruzioni del file a mano, senza il suo script.

## La domanda

La difesa proposta nel passaggio di consegne (sezione 4, punto 9): le pagine fredde "chiuse" vanno in sola lettura (`mprotect`). Ogni scrittura provoca un'eccezione (segnale SIGSEGV), il gestore riapre la pagina e la scrittura riparte.

Tre cose da verificare nel codice: (1) il gestore dei segnali, (2) la riparazione dei puntatori durante la lettura, (3) il remembered set. In più ho cercato le altre scritture nascoste.

## Risposta breve

**La difesa si può fare, ma da sola non basta.** [codice]

- Il gestore dei segnali: si può fare. HotSpot ha già un caso identico (una pagina protetta che il gestore riapre e fa ripartire l'istruzione). Va messo nel punto giusto, perché anche i thread del GC e il codice nativo devono essere coperti.
- La riparazione in lettura: una **lettura** di un riferimento con colore vecchio fa una **scrittura** (CAS). Quindi anche certe letture riaprono la pagina. È corretto (la pagina si sta scaldando), non è un pericolo.
- Il remembered set: è fuori dall'heap, quindi non tocca la pagina. Ma la protezione **non risolve** il problema principale del punto 9: quando un colore vecchio sembra di nuovo buono, la scrittura salta il percorso lento. Il gestore la fa ripartire, ma il lavoro del percorso lento (remembered set e marcatura del valore vecchio) resta non fatto. Serve una regola in più: **ogni pagina riaperta va ripassata tutta dal GC**, come se ogni campo fosse nel remembered set.

## Risultati

### 1. Gestore dei segnali

`[INFORMATIONAL] (fiducia: 9/10) os/posix/signals_posix.cpp:562 — c'è un punto dove aggiungere il controllo per tutti i thread`

Il gestore di HotSpot è `JVM_handle_linux_signal`. Riceve il segnale per qualunque thread. Prima di chiamare la parte per i thread Java prova casi speciali generali (`handle_safefetch`, riga 612). Le righe 649-650:

```
JavaThread* const jt = (t != nullptr && t->is_Java_thread()) ? JavaThread::cast(t) : nullptr;
signal_was_handled = PosixSignals::pd_hotspot_signal_handler(sig, info, uc, jt);
```

Se nessuno gestisce il segnale, la JVM si ferma (riga 662, `VMError::report_and_die`).

Conseguenza: il controllo "l'indirizzo è in una pagina chiusa?" va messo **prima** della riga 650, accanto a `handle_safefetch`. Lì vale per thread Java, thread del GC e thread nativi. Dentro `pd_hotspot_signal_handler` (`os_cpu/linux_x86/os_linux_x86.cpp:207`) no: quella parte riceve `thread == nullptr` per i thread del GC e non li gestisce.

`[INFORMATIONAL] (fiducia: 9/10) utilities/debug.cpp:780-799 — HotSpot fa già "riapri la pagina e riprova"`

```
if (faulting_address == g_assert_poison) {
    // Disarm poison page.
    if (os::protect_memory((char*)g_assert_poison, os::vm_page_size(), os::MEM_PROT_RWX) == false) {
    ...
    return true;
```

È la "pagina avvelenata" usata nelle versioni di debug: il gestore chiama `mprotect` e torna `true`; l'istruzione riparte. È lo stesso schema che serve a noi. Un secondo esempio, solo a 32 bit, è `UnguardOnExecutionViolation` in `os_cpu/linux_x86/os_linux_x86.cpp:348-407`.

`[INFORMATIONAL] (fiducia: 9/10) os/linux/gc/z/zPhysicalMemoryBacking_linux.cpp:709 — l'heap di ZGC si può proteggere`

```
mmap((void*)untype(addr), size, PROT_READ|PROT_WRITE, MAP_FIXED|MAP_SHARED, _fd, untype(offset));
```

L'heap è un file in memoria (`memfd_create`, riga 209) mappato condiviso. ZGC non chiama mai `mprotect` (cercato in `share/gc/z`, `os/linux/gc/z`, `os/posix/gc/z`: zero risultati). Quindi non c'è conflitto con protezioni già esistenti. Pagine di ZGC: 2 MB (`share/gc/z/zGlobals.hpp:35-36`).

Cosa deve fare il nostro gestore (progetto, **non verificato con un test**):
1. si attiva solo se `si_code == SEGV_ACCERR` e l'indirizzo cade in una pagina chiusa (tabella delle pagine di ZGC, `ZPageTable::get`, è una semplice lettura da un array: `share/gc/z/zPageTable.inline.hpp:35-38`);
2. `mprotect` in lettura e scrittura, segna la pagina come "riaperta" con una scrittura atomica, torna `true`;
3. niente lock, niente memoria allocata (siamo dentro un gestore di segnali).
Due thread che sbattono sulla stessa pagina insieme: entrambi fanno `mprotect`, il risultato è lo stesso. Non è un problema.

### 2. Riparazione durante la lettura

`[INFORMATIONAL] (fiducia: 9/10) share/gc/z/zBarrier.inline.hpp:96 — una lettura con colore vecchio scrive nel campo`

```
const zpointer prev_ptr = Atomic::cmpxchg(p, ptr, heal_ptr, memory_order_relaxed);
```

Chiamata da `ZBarrier::barrier` alla riga 344 ogni volta che il percorso veloce fallisce. Su x86 l'istruzione `lock cmpxchg` scrive sempre, anche quando il confronto fallisce. Quindi sulla pagina in sola lettura provoca il segnale.

Conseguenze:
- Un thread Java che **legge** un riferimento da una pagina chiusa, con colore vecchio, riapre la pagina. Il gestore riapre, la CAS riparte e va a buon fine. Corretto.
- Dopo una raccolta giovane i colori cambiano (`share/gc/z/zAddress.hpp`, righe 107-122), quindi molte letture di riferimenti da pagine chiuse riaprono la pagina. Una pagina fredda per definizione si legge poco. Quanto spesso succede sulla NameNode: **non misurato**.
- Anche il GC scrive con questa CAS (lo dice il punto 9 del passaggio di consegne). Coperto se il controllo sta nel punto indicato al risultato 1.

### 3. Remembered set

`[INFORMATIONAL] (fiducia: 9/10) share/gc/z/zRememberedSet.hpp:95 — il remembered set sta fuori dall'heap`

```
ZMovableBitMap _bitmap[2];
```

`ZMovableBitMap` è un `CHeapBitMap` (`share/gc/z/zBitMap.hpp:29`): memoria del C, non dell'heap Java. Segnare un campo nel remembered set non tocca la pagina. Lo stesso vale per la mappa dei vivi (livemap).

`[CRITICAL] (fiducia: 8/10) share/gc/z/zRemembered.cpp:574-584 — la scansione del remembered set legge e ripara i campi`

```
bool ZRemembered::scan_field(volatile zpointer* p) const {
  ...
  const zaddress addr = ZBarrier::remset_barrier_on_oop_field(p);
```

`remset_barrier_on_oop_field` (`zBarrier.inline.hpp:679-682`) passa per `barrier`, quindi può fare la CAS sul campo. Una pagina chiusa con voci nel remembered set verrebbe riletta (riportata in RAM) e riaperta a ogni raccolta giovane. Regola necessaria: **si chiude solo una pagina con remembered set vuoto** (nessun puntatore verso oggetti giovani). Vale anche per i buffer delle scritture (`zStoreBarrierBuffer.cpp:182`, `scan_remembered_field`): una pagina con voci in sospeso non è fredda e non si chiude.

`[CRITICAL] (fiducia: 8/10) share/gc/z/zBarrier.inline.hpp:693-703 e zBarrier.cpp:266-276 — la protezione non sostituisce il percorso lento`

```
inline void ZBarrier::store_barrier_on_heap_oop_field(volatile zpointer* p, bool heal) {
  const zpointer prev = load_atomic(p);
  ...
    barrier(is_store_good_fast_path, slow_path, color_store_good, p, prev);
```

La barriera prima **legge** il valore vecchio del campo (lettura: nessun segnale) e guarda il colore. Se il colore è vecchio ma sembra buono (il problema del punto 9), salta il percorso lento: niente `mark_and_remember` (`zBarrier.cpp:273`). Poi la scrittura vera provoca il segnale, il gestore riapre la pagina e la scrittura riparte. Risultato: il campo è scritto, ma il remembered set non lo sa. Se il nuovo valore è un oggetto giovane, la raccolta giovane non lo vede: rischio di perdere un oggetto vivo.

Rimedio (progetto, **non verificato**): il gestore segna la pagina come "riaperta". Alla raccolta successiva il GC ripassa **tutti** i campi della pagina, giovane e vecchia, come se fossero tutti nel remembered set e come radici della marcatura. Il valore vecchio sovrascritto è già tenuto vivo, perché sta nella lista dei riferimenti uscenti (R6-A).
Il codice di ZGC ha già una scansione "di tutti i campi" quando non si fida dei bit dei vivi (`zRemembered.cpp:132-140`), ma lì scorre solo i campi segnati nel remembered set. La scansione dell'intera pagina va scritta: è codice nuovo, piccolo, ma è il punto più delicato.

### 4. Altre scritture trovate

`[INFORMATIONAL] (fiducia: 9/10) runtime/synchronizer.cpp:521, 537 — lock e hashCode scrivono nell'intestazione dell'oggetto`

`synchronized` su un oggetto freddo, o il primo `System.identityHashCode`, fanno `cas_set_mark` sull'intestazione. Segnale, riapertura, la CAS riparte. Corretto, nessun lavoro in più.

`[INFORMATIONAL] (fiducia: 7/10) java.base, codice nativo — il kernel non scrive direttamente nell'heap`

Se il kernel scrivesse in una pagina in sola lettura (per esempio una `read()` dentro un array Java) non arriverebbe un segnale ma un errore `EFAULT`, e la nostra difesa non funzionerebbe. Nel JDK, `FileInputStream.read` legge in un buffer C e poi copia con `SetByteArrayRegion` (`java.base/share/native/libjava/io_util.c:111`): la copia è codice normale, quindi arriva il segnale. Gli unici usi di `GetPrimitiveArrayCritical` in `java.base` sono zip (Inflater, Deflater, CRC32, Adler32) e la conversione delle stringhe: scrivono con codice normale, non con il kernel. Le librerie native di Hadoop (`libhadoop`) e di altri programmi: **non verificato**.

`[INFORMATIONAL] (fiducia: 5/10) limite del numero di mappe del kernel — da verificare, fiducia media`

Ogni `mprotect` su una pagina in mezzo a pagine aperte può spezzare una mappa del kernel in tre (+2 mappe). Limite predefinito di Linux: `vm.max_map_count` = 65.530 [fonte: documentazione del kernel, non verificata in questa sessione]. Conto [stima]: 65.530 ÷ 2 ≈ 32.000 pagine chiuse da 2 MB ≈ 64 GB di freddo. Sulla NameNode a 8M file (RSS 5 GB) siamo molto sotto. Per heap molto grandi: alzare il limite o chiudere pagine vicine insieme.

## Regola nuova trovata: come chiudere una pagina

Ordine sicuro (progetto, **non verificato**):
1. `mprotect` in sola lettura;
2. solo dopo, il GC calcola la lista dei riferimenti uscenti leggendo la pagina;
3. se nel frattempo la pagina è stata riaperta, si annulla la chiusura.

Così nessuna scrittura può sfuggire tra il calcolo della lista e la protezione. `mprotect` su Linux ha effetto per tutti i thread quando ritorna [non verificato in questa sessione: è il comportamento documentato del kernel].

## Cosa resta fuori (da fare dopo)

- Un test vero del gestore (passo 4, verifiche): oggi è solo lettura del codice.
- La scansione completa delle pagine riaperte: va scritta e provata con le verifiche a tre livelli (R2).
- Quante pagine si riaprono sulla NameNode: è la misura del passo 1 (cancellazioni).
- Classi e Reference fuori dalle pagine chiuse: già deciso nel passaggio di consegne, qui non ho cercato altro.

## Effetto sulle decisioni

- R6 e R3-A con pagine in sola lettura restano valide, **con due regole in più**: (a) si chiude solo con remembered set vuoto; (b) ogni pagina riaperta si ripassa tutta.
- Il costo in RAM della protezione è zero (non servono strutture nuove oltre a un segno per pagina). Il costo della regola (b) è CPU e letture dalla zram quando una pagina si riapre: non misurato.
