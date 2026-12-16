# Piano del modello C++ del motore (PROGETTO-fase2 T4) e della voce C (16/12/2026)

## Cosa ha verificato / cosa NON ha verificato
- **Verificato (MISURATO, 16/12):** il modello Python di riferimento (`fase2/motore/modello_rif.py`, 508 righe) esegue i
  programmi un ciclo del core alla volta, con un dizionario per ogni effetto in volo; le sue prove sono
  `motore/test/test_modello.py` (27 prove) e `test_guasti.py` (67 guasti nel modello). M-GEN dopo C5: Rocket piccolo
  300 cicli in 14,8 s (circa 20 Vcycle/s), grande 100 cicli in 12,3 s (circa 8 Vcycle/s) (`risultati/m-gen.txt`). La
  prova contro Verilator della fase 1 dura 24.000 cicli sul piccolo e 26.000 sul grande: con il modello Python sarebbero circa 20 minuti sul piccolo e
  50 sul grande, e i chip a 64 core non si possono provare.
- **Verificato (MISURATO):** sulla macchina ci sono g++ 13.3 e clang++; 4 core, 15 GB.
- **Verificato dopo il passo (MISURATO, sezione 6):** la velocità del modello C++ (145 e 138 volte il Python nell'ultima corsa, 110-151 in tutte, obiettivo 100) e l'equivalenza col modello Python sulle prove della sezione 3.
- **Voce C (calendario con priorità alla rete):** la soglia della catena (sezione 5 di `COMPILATORE.md`: "VCPL più del 30%
  sopra il cammino × L") dopo C5 è appena passata sul Rocket piccolo (1.531 / 1.162 = 1,318, MISURATO) e non sul
  grande (1.847 / 1.652 = 1,118, MISURATO). Decisione sotto, sezione 4.

**Revisioni del piano:** gstack `plan-eng-review` completa (`gstack/12-plan-eng-review-modello.md`: 0 critici, 0 alti,
8 medi, 6 bassi, tutti accettati e scritti qui sotto con la loro sigla R1-R14) e revisore esterno nuovo (PULITO, 1
medio e 1 basso, gli stessi di R2 e R1); piano corretto riletto da un revisore esterno nuovo: PULITO, 3 bassi (testi,
corretti; ha anche compilato PicoRV32 con `mgen`: k = 4, VCPL 731, 200 cicli uguali, MISURATO da lui).

## 1. Cosa fa
Esegue gli stessi programmi del modello Python (stesso file `.fnxp.json` + `.fnxp.bin`, ISA §8) con la stessa
semantica e le stesse regole strette (ISA §2 punto 5), e dà lo stesso stato a ogni Vcycle; molto più veloce, così si
possono fare i 24.000 cicli dei Rocket, i chip a 64 core (T6) e il test del debug (T10).

## 2. Come è fatto (`lab/rtl-fpga/fase2/modello/`)
- **Il caricamento resta in Python.** `modello_rif.Programma` legge il JSON e il binario, decodifica le istruzioni
  con `isa.py` e fa tutti i controlli del documento (un solo punto per la codifica e per il formato: il C++ non
  rilegge JSON, che senza librerie esterne vorrebbe un lettore scritto a mano). `modello/esporta.py` scrive da un
  `Programma` già controllato un file nostro, piatto (`.fnxm`): parametri, tabelle, valori iniziali, la lista delle
  emissioni ordinate per ciclo (core, operazione, campi già decodificati), le mappe di ingressi, registri, uscite,
  memorie e scambi. Strumenti esterni: solo g++ di sistema (regola del progetto), e `ctypes` della libreria standard
  di Python.
- **Il C++** (`modello/motore.cpp`, circa 600 righe STIMATO) è una libreria condivisa (`libmotore.so`) con poche
  funzioni C: carica, scrivi un ingresso, un Vcycle, leggi e scrivi una parola di registro `V` e il suo riporto `C`
  (le prove di `test_modello.py` li usano alle righe 322-326, 414-422 e 644: scambio, riporto azzerato dall'host,
  scambio a 16 bit; plan-eng-review R2 e revisore esterno), copia di tutto lo stato per nome in un buffer con una sola
  chiamata (leggerlo una parola alla volta con `ctypes` costa 5,3 ms per Vcycle, MISURATO dalla review, R4), ultimo
  errore. `modello/veloce.py` la avvolge con la stessa interfaccia di `modello_rif` (`Programma` è lo stesso;
  `Macchina` esporta il programma quando nasce, ha `scrivi_ingressi`, `vcycle` che dà lo stesso dizionario dello stato,
  e `V`, `C` leggibili e scrivibili per core come nel modello Python; `vcycle` passa da `self._vcycle` e un errore o
  un'interruzione segnano la macchina come ferma, come nel Python (`prova_interruzione_ferma_la_macchina` sostituisce
  `m._vcycle`); `ErroreModello` è la stessa classe), così le
  prove esistenti girano su tutti e due cambiando solo il modulo.
- **Formato `.fnxm`:** ha un numero di versione; le operazioni sono scritte per nome nella testa del file e il C++
  rifiuta un nome che non conosce (niente lista di codici tenuta a mano in due file, R8). *Cambiato nel passo (§6):*
  il nome sconosciuto si carica e ferma il Vcycle solo quando viene eseguito, come modello_rif.
- **Costruzione:** `veloce.py` compila `motore.cpp` con g++ `-O2` in una cartella sua quando la libreria manca o è più
  vecchia; la libreria porta lo sha256 del sorgente con cui è nata e `veloce.py` lo confronta a ogni caricamento: una
  libreria vecchia non gira mai in silenzio (R7). Una volta per passo le prove girano anche con
  `-fsanitize=address,undefined` (R12).
  Un programma a riga di comando (`modello/corri`) fa le corse lunghe senza Python per ciclo: ingressi da una tabella
  per ciclo (i Rocket hanno solo `reset`), hash dello stato a ogni ciclo e fotografia completa ai cicli chiesti.
- **Due modi: il primo Vcycle controllato, poi veloce (R1, revisore esterno).** Il primo Vcycle di ogni macchina gira
  in **modo controllato**: il C++ fa, con un suo codice (non quello Python), tutti i controlli di ISA §2 punto 5 e §4
  ciclo per ciclo nello stesso ordine del modello Python, così il primo errore è lo stesso e ha lo stesso testo
  (con un errore che dipende dai dati prima di uno fisso, il Python dà quello dei dati: un controllo fatto tutto al
  caricamento darebbe l'altro, controesempio della review e del revisore). Se il primo Vcycle finisce senza errori,
  le regole che non dipendono dai dati (letture in volo, un effetto in volo per registro, collisioni sui collegamenti e
  sulle porte di arrivo, effetti dopo VCPL, casella di `XSEND` scritta due volte o non scritta, R9) sono vere per ogni
  Vcycle, perché dipendono solo dal programma statico; dal secondo Vcycle il C++ gira in **modo veloce** senza
  ripeterle. Le regole che dipendono dai dati restano a ogni Vcycle: indirizzo di memoria ≥ W, `LLD` di un indirizzo
  con un `LST` in volo (per core bastano le ultime L − 1 `LST`, R10), bit sopra la larghezza negli stati per nome,
  copie uguali al padrone dopo lo scambio.
- **Modo veloce: le scritture di un ciclo si applicano quando tutti i core hanno eseguito quel ciclo** (R3). Con le
  regole sopra vere questo dà lo stesso risultato del ritardo di L cicli: chi legge il registro al ciclo t vede il
  valore vecchio (giusto), chi legge fra t + 1 e l'arrivo sarebbe un errore già trovato. Vale anche per i `SEND`
  verso altri core: applicarli subito, prima che il core di arrivo abbia eseguito lo stesso ciclo, dà un risultato
  sbagliato senza errore (MISURATO dalla review: 20 programmi su 20.000). Prova della review su una copia del modello
  Python con la scorciatoia: 27 prove passate, 150.000 programmi a caso senza differenze, Rocket piccolo 60 Vcycle
  uguali (MISURATO, `12-plan-eng-review-modello.md`).
- **Fra FPGA (F > 1):** `XSEND` e la consegna fra due Vcycle come nel modello Python (T7 li userà).

## 3. Prove (regola del progetto: nessuna prova senza un errore che prenderebbe)
1. `motore/test/test_modello.py` (27 prove) gira due volte: con `modello_rif` e con `veloce`, con lo stesso stato e gli
   stessi errori con lo stesso testo; ogni prova gira con la macchina al primo Vcycle (modo controllato) e, dove ha
   senso, dopo un Vcycle a vuoto (modo veloce). In più una prova con il core che riceve un `SEND` numerato dopo il
   core che lo manda (l'ordine che prende R3; *corretto nella revisione giro 4, prima diceva "prima"*).
2. `motore/test/test_guasti.py` resta per il modello Python; in più `modello/test/test_guasti_cpp.py`: guasti messi
   apposta nel sorgente C++ (ricompilato per ogni guasto in una cartella a parte): per ogni regola stretta e per ogni
   operazione almeno un guasto, tutti presi dalle prove del punto 1 o 3.
3. Programmi grezzi a caso (R6): un generatore di programmi di poche istruzioni su 1-4 core, con e senza errori
   (letture in volo, collisioni, indirizzi fuori, `XSEND`, F = 2), eseguiti per alcuni Vcycle in tutti e due i
   modelli: stesso stato o stesso errore. I programmi compilati non hanno mai errori, quindi solo questo prova gli
   errori oltre le 27 prove.
4. Equivalenza con il modello Python su programmi veri: i circuiti a caso di `compilatore/test/test_compila.py` e i
   casi della fase 1 (`test_compila_fase1.py`) eseguiti in tutti e due i modelli, stato uguale a ogni Vcycle; in più
   programmi scritti apposta per la scorciatoia della sezione 2 (letture al ciclo di emissione, a t + L esatto, `SEND`
   letti all'arrivo, `LST`/`LLD` vicini, `NOP` lunghi).
5. Rocket piccolo e grande (M-GEN): 300 e 100 cicli uguali al modello Python a ogni Vcycle (stato per nome), poi
   24.000 cicli (piccolo) e 26.000 (grande) con `corri` contro l'interprete della fase 1 **a ogni ciclo, su tutti i bit** (PROGETTO T5): `corri`
   scrive un hash dello stato per nome per ogni ciclo, e lo stesso hash è calcolato in Python sullo stato
   dell'interprete. L'hash è definito nel piano del codice (sha256 di una forma fissa: nomi in ordine, parole a 16 bit
   in little endian) e scritto due volte, in C++ e in Python, con una prova che i due danno lo stesso numero (R4, R5).
   Più il segno di fine del programma di prova (la prova completa contro Verilator è il passo dopo, T5).
6. **PicoRV32** (T4, T6, R11): il banco reattivo della fase 1 guida `veloce.Macchina` ciclo per ciclo (gli ingressi
   del ciclo dopo dipendono dalle uscite); stesso stato dell'interprete fino alla fine del firmware.
7. **Velocità (MISURATO nel passo, numero con etichetta):** Vcycle al secondo e istruzioni del core al secondo su
   Rocket piccolo e grande. Obiettivo (STIMATO): almeno 100 volte il modello Python (2.000 Vcycle/s sul piccolo); il
   numero non entra nell'efficienza (T8 usa il VCPL, non la velocità del modello).

## 4. Voce C: rimandata (*deciso da Claude, da rivedere*)
La soglia della catena era scritta su 547 × L, il cammino di prima di C0; qui la applico al cammino di oggi (83 × 14 =
1.162), che è la lettura più severa (R14): con la soglia scritta alla lettera (7.658) la voce C non scatterebbe proprio. Il calendario con priorità alla rete toglierebbe al più una parte dei 369
cicli sopra il cammino × L del piccolo (MISURATO: 1.531 − 1.162), circa il 24% del VCPL; sul grande la soglia non
scatta. 1,318 contro 1,30 è dentro la variazione di circa il 15% che il calendario a lista mostra per dettagli che non
contano (MISURATO, `COMPILATORE.md`, "C5a fatto"). È un miglioramento del numero, non della correttezza: si fa dopo
T4-T10, quando T8 dirà se l'efficienza ammessa è raggiunta; se T8 mostra che serve, si fa prima di chiudere la fase.
Contro: il numero di T8 esce con il calendario di oggi (scritto come tale).

## 5. Stima (ritmo misurato) e catena
- Stima: circa 6 h (esportazione e formato 0,5 h; C++ con i due modi 2 h; involucro, costruzione e prove doppie 1 h;
  generatore di programmi grezzi 0,5 h; guasti C++ 1 h; Rocket, PicoRV32 e velocità 1 h), più le revisioni. Base: C5
  (513 righe aggiunte nei file di C5 con le prove, MISURATO `git diff --numstat 8c2df36 c992995` filtrato su `lut.py`, `compila.py`, `mgen.py` e le tre prove del compilatore, e 5 giri di revisione) 152 min
  (REGISTRO riga 55); qui il codice è circa 3 volte tanto. È anche la cifra di PROGETTO-fase2 per T4 (R13). Fascia per
  la regola: 3-12 h.
- B: se l'equivalenza della scorciatoia (sezione 2) non regge in un caso, il C++ tiene gli effetti in volo come il
  modello Python (una coda per ciclo): più lento, stessa semantica, +1 h.
- C: se il C++ resta sotto 100 volte il Python, si misura dove va il tempo (callgrind di valgrind, già sulla macchina: `/usr/bin/valgrind`, perf no, MISURATO;
  altrimenti contatori nel codice) e si rifà il ciclo interno, +2 h.
- D: se `ctypes` per ciclo è troppo lento per le prove, le prove lunghe passano da `corri` con il confronto sugli hash.
Tutte a 0 €.

## 6. T4 fatto (16/12/2026; numeri MISURATI in `lab/rtl-fpga/fase2/risultati/modello-cpp.txt`)
- **Codice** (`lab/rtl-fpga/fase2/modello/`): `motore.cpp` (lettore del `.fnxm` con i controlli dei limiti, modo
  controllato, modo veloce, fine del Vcycle con lo stato letto prima dello scambio, API C), `esporta.py`, `veloce.py`,
  `corri.cpp` (corse lunghe con sha256 scritto a mano, ingressi controllati come `scrivi_ingressi`),
  `prova_rocket_cpp.py`, `prova_pico_cpp.py`; prove in `modello/test/`. La catena B (coda degli effetti come in
  Python) non è servita: la scorciatoia del modo veloce regge in tutte le prove.
- **Limiti del C++ (DICHIARATI, revisione giri 2 e 3):** VCPL e L fino a 2^24, ingressi, registri e uscite fino a
  4.096 parole (65.536 bit), voci di memoria fino a 4.096 parole (modello_rif accetta fino a W = 32.768; revisione
  giro 5), P (istruzioni per core, non usato dal C++) senza tetto; oltre, il caricamento dice "fuori dai limiti" mentre modello_rif (che non ha questi tetti)
  li eseguirebbe. I programmi veri hanno L = 14, VCPL sotto 2.000 e nomi di poche parole (MISURATO, M-GEN). F, R, W e
  il campo `base` hanno gli stessi tetti di modello_rif e dell'ISA (8, 2.048, 32.768, 0x7FFF).
- **Differenza dal piano §2 (R8):** un'istruzione di `isa.csv` che il C++ non conosce non ferma il caricamento: si
  ferma il Vcycle che la esegue, con lo stesso testo di modello_rif ("senza semantica"; revisione giro 2).
- **Differenza dal piano §2:** non c'è una funzione C "scrivi un ingresso": `veloce.py` fa i controlli in Python e
  scrive ogni posto con `fnxm_scrivi_v` e `fnxm_scrivi_c` (stesso risultato, qualche chiamata in più per ciclo; le
  corse lunghe passano da `corri`).
- **Prove (tutte MISURATE sul sorgente finale, sha in testa al file dei risultati):**
  1. `test_doppio.py`: le 27 prove di `test_modello.py` più 11 sue (`SEND` verso un core numerato dopo, R3; finestra
     dell'`LST` dal secondo Vcycle con un indirizzo che cambia coi dati; uscita su un posto di arrivo dello scambio;
     nomi con NUL, surrogati e lettere accentate; sei caselle mancanti; un'istruzione di `isa.csv` che il modello non
     conosce; `SUBB` con prestito e operandi uguali; `LLD`/`LST` con base oltre W; LST di un Vcycle che non restano in volo nel
     successivo; FSHR che legge prima b; registri `V` e `C` letti come la lista di modello_rif nelle operazioni elencate in `_Core`: indice anche negativo o bool, fette in lettura, len, iterazione, index, count, in, ==; le altre, come `+`, `copy` o le fette in scrittura, non ci sono e nessun chiamante le usa). Due giri: nel primo ogni prova gira con
     modello_rif e con il C++ e i testi interi di tutti gli errori attesi devono essere uguali; nel secondo tutto
     nel modo veloce (`fnxm_solo_veloce`, solo per le prove), dove un errore atteso di una regola statica può
     mancare e tutto il resto deve essere uguale, testi interi degli errori compresi (revisione giro 5). Il secondo giro copre i programmi "scritti apposta per la
     scorciatoia" del punto 4 (letture al ciclo di emissione e a t + L, `SEND` all'arrivo, `LST`/`LLD` vicini, `NOP`
     lunghi sono già fra le 27 prove).
  2. `test_guasti_cpp.py`: 84 guasti (anche 5 in `corri.cpp` e 7 nel lettore dei file `.fnxm`, provati da `test_corri`; ogni operazione, ogni regola stretta nei due modi, R3, predicato dell'`LST`,
     controlli di fine Vcycle, stato prima dello scambio, copie, C = 0 alla consegna e sugli ingressi, primo Vcycle
     non controllato, stato per nome, testo degli errori in `veloce.py`), ognuno compilato e provato in un processo
     a parte: tutti presi (uno facendo cadere la libreria con un segnale).
  3. `test_fuzz.py`: 60.000 programmi grezzi (semi 1-3) con copie, uscite sui posti di arrivo, 2-6 caselle con 1-3
     destinazioni, registri e memorie a più parole e larghezze 1-32 (anche 15 e 31): nessuna differenza di stato, di registri `V` e `C` o di testo
     d'errore.
  4. `test_compilati.py`: 17 prove del compilatore e, con `--fase1`, 35 casi della fase 1 (275 compilazioni, 100
     cicli) con il C++ accanto a ogni Vcycle: uguali.
  5. `test_corri.py`: lo sha256 di `corri` è uguale a `veloce.hash_stato` su modello_rif per 2.000 programmi a caso
     (e allo stesso Vcycle lo stesso errore, con il testo intero anche per nomi con NUL e surrogati); un ingresso di
     due parole che arriva nello stato (con il riporto rimesso a 0 dall'host), scritto a `corri` solo quando cambia; ingressi sbagliati e file `.fnxm`
     rovinati fermati con un errore (anche numeri che non stanno in un int, core fuori dalla griglia, valori oltre 16
     bit, memorie di profondità 0 o con voci troppo larghe; un P oltre un int si carica).
  6. Rocket piccolo 24.000 cicli e grande 26.000: sha256 dello stato per nome (uscite, tutti i registri compresi gli
     interni, memorie) uguale all'interprete della fase 1 a ogni ciclo; programma di prova giusto (0xC0FFEE01,
     0x2D13DE8) letto dalla memoria del C++.
  7. PicoRV32 col banco reattivo guidato dalle uscite del C++: 621.533 cicli uguali all'interprete, firmware 'ok\n'
     e valore di fine uguali alla fase 1.
  8. ASan e UBSan: prove 1, 3 (3.000 programmi), 5 (200 programmi) e 600 cicli di Rocket piccolo senza rilievi.
- **Velocità:** motore da solo 3.138 Vcycle/s sul piccolo e 1.038 sul grande, 145 e 138 volte il modello Python
  nell'ultima corsa (obiettivo 100, raggiunto senza la catena C; in tutte le corse fra 110 e 151 volte); circa 40-54
  milioni di istruzioni del core al secondo. Le corse
  cambiano di circa il 10-15% con la macchina carica.
- **Tempo:** 44 min di codice e prove (12:32-13:16 UTC) contro una stima di 6 h (fascia 3-12 h): molto prima della
  fascia. Per la regola del progetto il codice si rivede da capo: lo fa la revisione gstack completa con tutti gli
  specialisti e un revisore esterno nuovo, a cui si chiede anche cosa manca rispetto al piano
  (`gstack/13-review-modello.md`). Il giro 1 ha trovato due differenze vere dal modello Python (uscite lette dopo lo
  scambio con F > 1, testo dell'errore di una copia con bit alti) che le prove non vedevano, perché il generatore a
  caso non faceva copie né uscite sui posti di arrivo: corrette, con prove e guasti nuovi. La stima era fatta sul
  ritmo di C5 (codice nuovo nel compilatore); qui buona parte del lavoro era la traduzione di un modello Python già
  scritto e provato, con le prove già pronte da riusare.
