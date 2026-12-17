# Piano del compilatore dentro una FPGA: divisione, calendario, registri, invii, uscita (16/12/2026)

PROGETTO-fase2 T3, passi 2-7, solo dentro una FPGA (F = 1). Il livello fra FPGA (T2: copia della logica, letture
anticipate, `XSEND`) ha un piano suo dopo M-GEN, come dice l'ordine dei lavori di PROGETTO-fase2.

## Cosa ha verificato / cosa NON ha verificato
- **Codice fatto e provato (MISURATO, 16/12, `fase2/risultati/compilatore.txt` e `m-gen.txt`):**
  `compilatore/dividi.py`, `calendario.py`, `compila.py`, `mgen.py`.
  - (numeri del compilatore prima di C5a; dopo C5a: 15 prove, 48 guasti, 35 casi e 275 compilazioni, vedi "C5a
    fatto" sotto; dopo C5, oggi: 17 prove, 70 guasti, 35 casi e 275 compilazioni, vedi "C5 fatto")
  - `test_compila.py`, 11 prove: 1.500 circuiti a caso (8 combinazioni di k e L a turno), casi di bordo di C2,
    registro largo letto a metà (copie per nome intero), legami (riporto, memorie, padrone, registri), tre
    disposizioni sul toro con lo stesso risultato, due memorie in un core, memorie spostate, memoria troppo grande,
    attesa più lunga di un `NOP` (VCPL > 65.535), memoria da 32.768 parole (2 URAM), scelta di k quando un k non sta
    per parole di programma o per registri;
  - `test_guasti_compila.py`: 30 guasti messi apposta in `dividi.py`, `calendario.py`, `compila.py`, tutti presi;
  - `test_compila_fase1.py`: i 34 casi della fase 1 × 8 combinazioni (k = 1, 2, 4, 8; L = 1, 14), 100 cicli, tutti
    uguali all'interprete (267 compilazioni, ognuna provata da sola); `F_LARGO` (registro da 20.000 bit) non sta in
    1-16 core per registri, sta in 32 core con L = 1 (VCPL 21.393) ma non con L = 14 (4.729 parole di programma), e sta
    in 64 con L = 1 e 14 (100 cicli con L = 1, 20 con L = 14, VCPL 281.246);
  - **M-GEN:** Rocket piccolo in 8 core (toro 3 × 3), 300 cicli uguali all'interprete con il programma scritto su
    file e riletto, VCPL 7.729 cicli contro il minimo del cammino critico 7.658 (1,009), parole di programma per core
    al più 2.785 (di cui 188 `NOP`), 210 invii, 31 copie dello stato, al più 839 registri, compilazione 1,2 s.
- **Dopo M-GEN (MISURATO, 16/12, `fase2/risultati/misura-lut.txt`; misure fatte per il piano, prima del codice di
  C0 e C5a, che è fatto sotto):** il VCPL di
  M-GEN è il cammino critico, e il cammino critico è una catena di 511 `MUX` che il convertitore fa per leggere un array
  di 512 elementi. Lettura ad albero (C0): cammino da 547 a 267 (Rocket piccolo) e 219 (grande); poi alberi
  bilanciati (C5a): 88 e 125; la LUT (C5) dopo C0 da sola: 128 e 133, e il 16% di istruzioni in meno. Senza C0 né la
  LUT né il bilanciamento accorciano il cammino di più di circa l'1% (547 → 541). Con C0 e C5a nella versione dello
  script del revisore del piano (`analisi/misura_bilancia_k.py`), compilato e provato: VCPL 1.673 a k = 32 contro
  7.729 di M-GEN a k = 8, e 2.827 a k = 8. Con il codice consegnato (`bilancia.py`) i numeri sono 1.929 a k = 32,
  2.846 a k = 8 e 1.616 a k = 128, il k che sceglie la regola con solo C5a: vedi "C5a fatto". **Oggi, con la LUT (C5)
  di serie, la regola sceglie k = 32 con VCPL 1.531** (Rocket grande: k = 64, VCPL 1.847): vedi "C5 fatto".
- **C0 fatto (MISURATO, 16/12; `fase1/fnxir/converti.py`, caso `create` di `_leggi_array_uno`):** prove della fase 1
  tutte passate (`fase1/risultati/test-*.txt`: memorie 28 casi con il nuovo `V_ARR_N`, operazioni, errori 77/77,
  banco 16/16 guasti, lettore 24/24, misura 5/5, divisore 28 casi × 3 k); `test_albero_c0.py`: lettura fuori misura
  (8 indici × 3 valori × 2 modi) e 3 guasti (bit dell'indice rovesciato, figli del mux scambiati, cache dei bit unica), presi
  tutti e tre da `V_ARR_N`; Rocket piccolo convertito con C0 uguale a quello di prima per 24.000 cicli
  nell'interprete (uscite e stato, `fase2/risultati/c0-uguale-prima.txt`); Rocket piccolo con il programma di prova contro Verilator con `prova_rocket.py`:
  24.000 cicli uguali, segno di fine e valore di controllo giusti, hash finale 19924d6d90606a1a uguale a quello della
  fase 1 (`fase2/risultati/c0-rocket-piccolo.txt`, 13-15 minuti); cammino critico 267 (come la misura); M-GEN rifatto: VCPL **3.841** contro
  7.729 (2,0 volte più veloce, stessi 8 core), 300 cicli uguali all'interprete (`fase2/risultati/m-gen.txt`).
  Trovato facendo la prova: la lettura fuori misura di un array di fili Verilog (indice più largo dell'array) era già
  diversa da Verilator prima di C0 (il Verilog dà X; l'interprete dà l'elemento 0 dell'array hw, che per CIRCT è
  l'ultimo del Verilog, o quello che sceglie CIRCT quando restringe un indice più largo); C0 la lascia uguale e ora il convertitore lo dice con un avviso (H6-ter), come per le
  memorie (H6). L'avviso è prudente: scatta anche quando CIRCT allarga un indice che non può uscire. In Rocket
  piccolo e grande tutti gli array letti per indice hanno 2^bit elementi (29 letture nel piccolo: 4, 8, 16, 32, 512
  elementi; 79 nel grande, anche 128: MISURATO sull'MLIR di firtool, `fase2/risultati/misura-array.txt`), e
  convertendoli l'avviso non scatta.
- **C5a fatto (MISURATO, 16/12; `compilatore/bilancia.py`, regola di k in `compila.py`; `fase2/risultati/
  compilatore.txt`, `m-gen.txt`, `c5a-numerazione.txt`):** `test_compila.py` 15 prove (nuove: bilanciamento diretto,
  bordo della regola di k, regola di k, `mgen`; i 1.500 circuiti a caso con il bilanciamento a giri alterni, 78 alberi
  rifatti, e per ognuno ogni valore al suo minimo ⌈log2 Σ 2^arrivo⌉ calcolato a parte; casi diretti con alberi
  annidati e foglie lente); `test_guasti_compila.py` 48 guasti presi (nuovi: 10 in `bilancia.py`, 6 nella regola di
  k, 2 in `mgen.py`); casi della
  fase 1: 35 casi, 275 compilazioni uguali all'interprete, metà con il bilanciamento (ma solo 13 casi hanno alberi da
  rifare, 31 in tutto: la prova vera del bilanciamento sono i circuiti a caso, le prove dirette e Rocket). Cammino critico 88 (piccolo) e 125 (grande), come la misura e
  uguale al minimo calcolato a parte.
  **M-GEN dopo C0 + C5a + regola di k:** Rocket piccolo k = 128, VCPL **1.616** (4,8 volte meno di 7.729 di prima di
  C0, 2,4 volte meno di 3.841 dopo C0; rapporto con il cammino × L 1,31),
  300 cicli uguali; **Rocket grande** (FNX-IR con C0) k = 128, VCPL **1.918** (rapporto 1,10), 100 cicli uguali
  all'interprete, compilazione 107 s. La regola di k compila tutti i k fino a 256: 75 s sul piccolo.
  **Trovato facendolo (MISURATO, `c5a-numerazione.txt`):** lo stesso grafo bilanciato con un'altra numerazione dei
  valori e un altro ordine degli argomenti (lo script del revisore del piano) dà a k = 32 VCPL 1.673 invece di 1.929,
  con la stessa divisione (km1 765); con la regola di k quello sceglie k = 32 (1.673), `bilancia.py` k = 128 (1.616).
  Quindi il calendario a lista è sensibile a dettagli che non contano (circa 15% a k = 32): è la voce C della
  sezione 5 (calendario con priorità alla rete), già indicata sopra come il pezzo più grande che resta; non un difetto
  di C5a (le due versioni sono uguali all'interprete e hanno lo stesso cammino).
  *Deciso da Claude, da rivedere:* non scegliere l'ordine degli argomenti sul risultato di una misura (sarebbe
  adattarsi al rumore); lo sistema la voce C.
- **C5 fatto (MISURATO, 16/12; `compilatore/lut.py`, di serie in `compila(..., lut=True)` e in `mgen.py`, che ha
  `--senza-lut`; `fase2/risultati/compilatore.txt`, `m-gen.txt`, `lut-soglia.txt`):** `test_compila.py` 17 prove (nuove:
  LUT diretta, con coni di 4, 2 e 1 foglia, costante e `NOT`, coni ripetuti, foglie in ordine non simmetrico, valori
  usati due volte, `next` e uscite non fusi, riporto mai dentro un cono; 32 classi tenute su 54 e una classe ripetuta 3
  volte che entra; le classi scelte per istruzioni tolte e non per numero di coni; riporto di `ADDC`, `SUBB` e
  `GETC`; `W.origine` rifatta; il cammino stampato da `mgen` uguale a quello del programma con la LUT; una seconda passata di `fondi` o una tabella di 0 o più di 32 voci si fermano; `fondi` non cambia l'FNX-W di chi chiama (nemmeno `origine`); un cono senza foglie non si fonde; due scritture della stessa funzione con le foglie in un altro ordine finiscono nella stessa classe; catena di 4.000 `XOR` fusa, più di 3.900 istruzioni tolte; i 1.500 circuiti a caso con la LUT a
  blocchi di 16 alterni, 286 coni fusi nei 748 con la LUT); `test_guasti_compila.py` **70 guasti presi** (nuovi: 20 in
  `lut.py`, la tabella non scritta nei core in `compila.py` e il cammino senza la LUT in `mgen.py`); casi della fase 1: 35 casi, 275 compilazioni uguali
  all'interprete, a scacchiera con e senza bilanciamento e con e senza LUT (136 con la LUT, 510 coni fusi).
  **Soglia del piano passata** (il 5%): a parità di k la LUT toglie VCPL da k = 8 a k = 128 nel Rocket piccolo (dal 6,1%
  al 20,6%) e da k = 16 a k = 128 nel grande (dal 7,9% al 23,7%; k = 8 lì non sta); a k = 256 il VCPL del piccolo cresce
  del 2,5% e quello del grande cala del 4,2%; con la regola di k: **Rocket piccolo k = 32,
  VCPL 1.531** contro k = 128 e 1.616 (−5,3% e 4 volte meno core), 300 cicli uguali; **Rocket grande k = 64, VCPL
  1.847** contro k = 128 e 1.918 (−3,7% e metà dei core), 100 cicli uguali. Parole di programma in tutto, ai k scelti
  (32 contro 128 e 64 contro 128, quindi anche meno `NOP`): 18.093 contro 25.906 (−30%) e 49.022 contro 61.149 (−20%).
  Istruzioni tolte dalla LUT: 14,0% (2.621 su 18.687) e 14,7% (7.341 su 50.020), un po' meno del 16% della misura
  del piano, fatta prima di C5a e con la LUT senza il limite di 32 classi (il motivo preciso della differenza non è
  misurato). Cammino critico 83 e 118 (88 e 125 con solo C5a). 32 classi
  usate su 52 (piccolo) e 63 (grande); coni fusi 1.608 su 1.643 e 4.496 su 4.614; istruzioni tolte 2.621 e 7.341.
  **Limite scritto, non un errore (revisione C5 giro 1):** un cono cresce un figlio alla volta e si ferma quando un
  figlio porterebbe le foglie a 5, anche se un figlio dopo le riporterebbe a 4: per esempio
  `((a&b)|(c&d)) ^ ((a|c)&(b^d))` (4 foglie, 7 istruzioni) toglie 2 istruzioni invece di 6. È la regola del piano;
  quanto si perde su Rocket non è misurato: resta come voce B (coni cercati per insiemi di foglie).
  **Trovato facendolo:** la tavola del cono calcolata con una funzione ricorsiva andava oltre il limite di Python su una
  catena lunga (prova della scelta di k, 4.000 `XOR` con le stesse foglie): ora si calcola con una pila, e la catena
  è una prova. Quella prova, e quella dei registri, ora girano con `lut=False`: provano la regola di k sulle parole e
  sui registri, che con la LUT la catena non raggiungerebbe più.
- **Cambi rispetto al piano scritto prima del codice, con il motivo (MISURATO):**
  - il filtro dei k "più di P / 2 istruzioni" era sbagliato: su Rocket a 8 core i `NOP` sono al più 188 per core, non
    circa 2.549 (le istruzioni sono fitte, i buchi pochi). Ora si salta un k solo se le istruzioni in media per core
    superano P (allora nessuna divisione sta). Con il filtro vecchio M-GEN usava 16 core invece di 8;
  - le disposizioni sul toro si provano tutte solo fino a 40.320 (per k = 8 su 3 × 3 sono 362.880: troppo lento per
    le prove, che compilano migliaia di volte); oltre, ricerca locale da quella in fila (scambi a coppie e
    spostamenti su core liberi, C1-bis);
  - un buco più lungo di 65.535 cicli prende più `NOP` (il campo `#n` è da 16 bit): trovato da `F_LARGO`;
  - KaHyPar 1.3.7 si ferma con un segmentation fault quando non ci sono iperarchi (trovato da un circuito a caso con
    3 istruzioni indipendenti e k = 2): allora la divisione si fa a mano, bilanciando i pesi;
  - i guasti si mettono cambiando il testo dei file, come per la legalizzazione (nessun interruttore nel codice);
  - la memoria locale per core era fissa a 16.384 parole: ora segue T1 (1 o 2 URAM secondo la memoria più grande),
    così una memoria da 32.768 parole (Rocket grande) si compila (review giro 1).
- **Da sapere per T8 (non cambia M-GEN):** il VCPL di `F_LARGO` con L = 14 è 281.246 perché il convertitore della
  fase 1 scrive `comb.parity` (`xorr`) di 20.000 bit come una catena di 19.999 `xor` di un bit (`fase1/fnxir/converti.py:1060`, MISURATO sul FNX-IR: 20.000 `extract` e 19.999 `xor` da 1 bit): un albero darebbe circa 15 livelli.
  Su Rocket non pesa (VCPL all'1% del minimo).
- MISURATO (16/12, `lab/rtl-fpga/fase2/analisi/misura_divisione.py`, uscita in `fase2/risultati/misura-divisione.txt`): sul
  FNX-W di Rocket piccolo (20.938 istruzioni, di cui 1.073 `SET`) i vertici della divisione sono 19.507 (gruppo più
  grande 16 istruzioni) e gli iperarchi 19.667. KaHyPar 1.3.7 non modificato, stessa configurazione della fase 1
  (`km1_kKaHyPar_sea20.ini`, ε = 0,03, seme 1):

  | k | valori da mandare (km1) | istruzioni per core senza `SET`, max / min | tempo di KaHyPar |
  |---|---|---|---|
  | 4 | 132 | 5.101 / 4.763 | 0,6 s |
  | 8 | 242 | 2.549 / 2.392 | 0,8 s |
  | 16 | 426 | 1.269 / 1.198 | 1,3 s |
  | 32 | 705 | 639 / 563 | 2,1 s |

  Quindi Rocket piccolo non sta in 4 core (5.101 istruzioni > 4.096 parole). Che stia in 8 non è detto: le parole
  di programma contano anche i `SEND` e i `NOP` dei buchi del calendario: con un VCPL di almeno 7.658 cicli e 2.549
  istruzioni c'è in media un buco ogni 3 cicli, quindi circa 2.549 + 2.549 `NOP` = 5.100 parole (STIMATO, voce
  esterna): k = 8 quasi certamente non sta, k = 16 sì (1.269 + 1.269). Il k vero lo dà C1 dopo C3 e C4. *Superato
  dalla misura (sotto, "Cambi"): i `NOP` sono pochi e Rocket sta in 8 core.*
- MISURATO (stesso programma): cammino critico del FNX-W di Rocket piccolo 547 istruzioni, cioè almeno
  547 × 14 = 7.658 cicli del core per Vcycle con L = 14, senza contare gli invii. Con k = 8 il cammino critico
  pesa più delle istruzioni per core (2.549): il VCPL lo decide il cammino, non il numero di core. Questo numero
  entra in T8 (efficienza); qui serve solo a dire che il calendario deve seguire il cammino critico.
- Letti nel codice: `legalizza.py` (FNX-W, legami L14), `in_fila.py` (registri fissi, scritture dei `next` dopo le
  letture), `modello_rif.py` (regole strette dell'ISA §2, rete §4, copie dei registri §6), `fase1/fnxir/divisore.py`.
- NON verificato: le stime di tempo qui sotto; il VCPL vero (lo misura M-GEN); che 2.048 registri bastino per core
  (lo misura il passo C4 sui Rocket).

## 1. Cosa esiste già e cosa si riusa
- `legalizza.py` dà il FNX-W: istruzioni in ordine topologico, valori, stato, ingressi, uscite, memorie, legami L14.
- `modello_rif.py` esegue il programma con tutte le regole strette: è la prova (come in `test_legalizza.py`).
- KaHyPar 1.3.7 nel venv della fase 1 (`/home/claude/strumenti/venv`), usato com'è, stesso obiettivo (km1) e
  stessa configurazione.
- `in_fila.py` resta l'ordinatore delle prove della legalizzazione; il compilatore nuovo è un file a parte.

**Non sono d'accordo con T3 su un punto, e lo scrivo:** T3 dice "il divisore della fase 1 com'è". Il divisore della
fase 1 divide il FNX-IR; qui la legalizzazione viene prima (T3 passo 1) e i vertici devono essere istruzioni FNX-W,
perché una catena di riporto o un valore largo si divide a parole. Si usa lo stesso strumento (KaHyPar non
modificato), lo stesso obiettivo e la stessa configurazione, ma il grafo si costruisce sul FNX-W (C1). Il grafo della
fase 1 resta per il livello fra FPGA, dove i vertici sono coni del FNX-IR (T3 passo 3).

## 2. Le scelte

**C1. Divisione in k core.** Vertici: gruppi di istruzioni che devono stare nello stesso core:
- una catena di riporto (`ADDC`/`SUBB` con il loro campo `c`, `GETC` con `a`): il `SEND` azzera il riporto (ISA §4),
  quindi il riporto non passa fra core (legame L14);
- tutte le `LLD`/`LST` di una memoria (la memoria intera in un core, T1);
- ogni altra istruzione da sola. Le `SET` non sono vertici e non diventano istruzioni: ogni core che usa una
  costante la riceve in un registro fisso con `init` al caricamento (ISA §2 passo 1; i registri tengono il valore fra
  un Vcycle e l'altro). Così una costante non costa parole di programma né la latenza L di una `SET` a ogni Vcycle,
  e non serve un invio (rilievo della voce esterna; la prima versione del piano metteva una `SET` per core).

Pesi: numero di istruzioni del gruppo, più 1 per ogni parola di stato di cui il gruppo fa il `next` (la scrittura
del padrone, `OR stato, next, next`: 876 parole di stato su Rocket piccolo, MISURATO dal revisore esterno, giro 2; la
tabella sopra non le conta, quindi il carico vero è circa 55 istruzioni in più per core a k = 16). Iperarchi: uno per valore, pin = gruppo che lo produce + gruppi che lo usano;
per una parola di stato il produttore è il gruppo del suo `next` (il core "padrone", che scrive il valore nuovo).
Ingressi e costanti non fanno iperarchi (l'host scrive ogni ingresso in ogni core che lo usa, ISA §6).
Dopo KaHyPar: se le memorie di un core superano W parole, la memoria più piccola di quel core passa al core con meno
memoria (si ripete finché sta; se non sta, errore con il conteggio). k: il più piccolo della serie 1, 2, 4, 8, 16, ...
(o un k dato) per cui tutti i core rispettano P = 4.096 parole, R = 2.048 registri e W dopo C3 e C4; se un core non
sta, si prova il k dopo. Si salta subito un k solo se le istruzioni in media per core superano P (allora nessuna
divisione sta; il filtro "P / 2" scritto prima del codice era sbagliato, vedi "Cambi" in cima). Memoria locale per
core: W = il numero intero di URAM da 16.384 parole che contiene la memoria più grande del chip, almeno 1, al più 2
(32.768 parole, tetto della codifica, ISA §1), come dice T1.

**C1-bis. Posto dei pezzi sul toro.** KaHyPar non conosce la rete. Dopo la divisione, il pezzo i va sul core del toro
che rende più piccola la somma, su tutti i valori mandati, dei salti h (pesati con il numero di valori fra due
pezzi): si provano tutte le disposizioni quando sono al più 40.320 (tori e disposizioni: k = 2 → 2 × 1, 2; k = 3-4 → 2 × 2,
24; k = 5-6 → 3 × 2, 720; k = 7 → 3 × 3, 181.440; k = 8-9 → 3 × 3, 362.880; quindi tutte fino a k = 6; cambio scritto
in "Cambi"), oltre si parte dalla disposizione in fila (pezzo i sul core i) e si prova, per ogni pezzo e ogni core, a
scambiarlo con il pezzo che sta lì o, se il core è libero, a spostarlo lì; si tiene ogni mossa che fa scendere la
somma, finché nessuna la fa scendere. È qualità, non correttezza: le prove girano anche con una disposizione a
caso. Torus: NX = ⌈√k⌉, NY = ⌈k / NX⌉.

**C2. Invii e copie.** Un valore usato in un core diverso dal suo produce un solo `SEND` per core di arrivo (non
uno per uso), verso un registro di quel core. Una parola di stato letta in più core ha il posto padrone nel core del
suo `next` e un posto copia in ogni altro core che la legge; il padrone e le copie sono nella mappa dei nomi
(`padrone`, `copie`, ISA §6), così il modello controlla le copie a fine Vcycle. Il modello vuole ogni copia per nome
intero, con tutte le parole (`modello_rif.py:168-170`): una copia in un core che legge solo alcune parole si completa
con i posti del padrone per le altre (una copia per ogni core che legge almeno una parola). Se il `next` non è un'istruzione
la legalizzazione ha già messo una copia (`OR x, x`, L12) solo quando è un'altra parola di stato; può restare una
costante (`SET`) o una parola di un ingresso (`legalizza.py:455-464`). Allora il padrone è il core che legge di più
quella parola di stato (core 0 se nessuno la legge), con la costante in `init` o con l'ingresso scritto lì dall'host. Lo stesso
per le uscite: una parola d'uscita che è una costante o un ingresso sta nel primo core usato (`c0`, `calendario.py:63-64`,
che sul toro può non essere il core 0), con la costante o l'ingresso scritti lì, anche se un altro core li ha già:
costa al più un registro, e per un ingresso anche una scrittura in più dell'host a ogni ciclo (ISA §6) (codice più
semplice; differenza trovata dalla revisione da capo, *deciso da Claude, da
rivedere*). Casi di bordo: una memoria senza letture né scritture va nel core 0; un ingresso che nessuno legge ha
comunque un posto nel core 0 (ISA §6: ogni ingresso si scrive ogni ciclo); k più grande dei vertici: i core vuoti
non entrano nel programma.

**C3. Calendario (tutti i core insieme, ciclo per ciclo).** Lista con priorità = cammino più lungo fino alla fine,
con L per istruzione e L + h + 1 per un invio. Ogni core emette al più un'istruzione per ciclo. Un'istruzione è pronta
quando ogni argomento è visibile nel suo core: dal ciclo t + L se fatto lì al ciclo t, dal ciclo s + L + h + 1 se
arriva con un `SEND` emesso al ciclo s. Un `SEND` è un'istruzione del core che manda, pronta quando il valore è
visibile lì; si emette al ciclo s solo se tutti i collegamenti del suo percorso (prima x, poi y) sono liberi nei
cicli s + L ... s + L + h − 1 e la porta del core di arrivo è libera al ciclo s + L + h; altrimenti aspetta un ciclo.
Legami (L14 e ISA §2) come archi del calendario:
- tutte le `LLD` di una memoria sono emesse prima della prima `LST` della stessa memoria; le `LST` restano nell'ordine
  della legalizzazione (l'ultima `memw` vince);
- la scrittura del padrone (`OR stato, next, next`) è emessa dopo l'ultima lettura della parola di stato nel suo core;
- il `SEND` che aggiorna una copia è emesso non prima dell'ultima lettura della copia nel core di arrivo (ISA §2: la
  lettura dello stesso ciclo vede ancora il valore vecchio); questo lega i calendari di due core, e si rispetta perché
  i `SEND` delle copie entrano nella lista solo dopo che tutte le letture di quella copia sono emesse.
I cicli vuoti diventano `NOP #n`. VCPL = l'ultimo arrivo di un effetto (scrittura t + L, invio s + L + h + 1).

**C4. Registri (per core, dopo il calendario).** Scansione lineare sui tempi veri: un valore occupa il registro dal
ciclo in cui è emessa l'istruzione che lo scrive (per un valore arrivato, il ciclo del `SEND`) fino all'ultima
istruzione del core che lo legge; un registro passa a un valore nuovo solo se la scrittura nuova è emessa non prima
dell'ultima lettura del valore vecchio (ISA §2: un effetto in volo per registro, nessuna lettura in volo). Fissi per
tutto il Vcycle: parole di stato (padrone e copie), ingressi, costanti (C1, scritte una volta al caricamento); uscite dal ciclo in cui sono scritte fino alla fine.
Più di 2.048 registri in un core: prima il riparto dei lettori di valori fissi sullo stesso k (`compilatore/registri.py`,
`REGISTRI.md`), poi, se non basta, il k sale (C1). Salvare in memoria locale (T3 passo 5) è la voce B di questo piano:
si fa solo se un chip delle prove non sta con nessun k (MISURATO prima).

**C0. Letture di array ad albero (nel convertitore della fase 1; aggiunta del 16/12 dopo M-GEN).** M-GEN ha VCPL
7.729 contro il minimo 547 × 14 = 7.658 (1,009): il VCPL **è** il cammino critico, e 519 delle sue 547 istruzioni sono
`MUX`, 512 dei quali in fila sul lato `b` della stessa catena (MISURATO, `fase2/risultati/misura-lut.txt`). La catena viene da `converti.py`
(`_leggi_array_uno`, caso `create`, `fase1/fnxir/converti.py:1251-1260`): `hw.array_get` su un `hw.array_create` di 512
elementi da 64 bit diventa `idx == 1 ? e1 : idx == 2 ? e2 : ...`, 511 `mux` uno dopo l'altro. La stessa lettura fatta
ad albero sui bit dell'indice (bit alto in cima, ogni foglia un elemento, indici oltre il numero di elementi =
elemento 0 come oggi) porta il cammino critico da 547 a **267** su Rocket piccolo e da 547 a **219** su Rocket grande,
e toglie 2.251 / 2.210 istruzioni (MISURATO, con `fase2/analisi/converti_albero_misura.py`, che fa la stessa cosa in
una sottoclasse senza toccare `converti.py`); Rocket piccolo convertito così è uguale a quello di oggi per 3.000 cicli
nell'interprete (uscite e stato a ogni ciclo, MISURATO).
- **Cosa cambia:** solo il caso `create` di `_leggi_array_uno` (circa 15 righe). È codice nostro (il convertitore che
  legge l'MLIR di CIRCT), non uno strumento esterno.
- **Prove:** quelle della fase 1 che passano per `converti.py` (`test_memorie.py`, `test_operazioni.py`,
  `test_divisore.py`, `test_errori.py`, `test_banco.py`) rifatte, più un caso nuovo in `test_memorie.py` con array letti per indice (2, 3, 5,
  8 e 512 elementi, indice più largo e più stretto del necessario) confrontato con Verilator come gli altri; un guasto
  (bit dell'indice rovesciato nell'albero) che la prova deve prendere; Rocket piccolo di nuovo con `prova_rocket.py`
  contro Verilator (circa 13 minuti, MISURATO in fase 1) e Rocket vecchio e nuovo uguali nell'interprete.
- **Effetti:** i file `/tmp/rifai/*/rocket.fnx` cambiano (sha nuovi); M-GEN si rifà e i numeri vecchi restano nei
  risultati come "prima di C0". **Catena:** B se un altro progetto ha catene `mux(eq(x, k), v, ...)` scritte a mano
  (non da `array_create`): passo generale sull'FNX-IR che riconosce la catena e la rifà ad albero, +4 h.
- **Stima:** sotto, sezione 4.

**C5a. Alberi bilanciati (dopo C0; aggiunta del 16/12 dal giro 2 del revisore sul piano).** Un albero di `AND`, `OR`
o `XOR` uguali, con i figli usati una volta sola (le stesse regole dei coni di C5, senza limite di foglie), si rifà
mettendo insieme per prime le due foglie che arrivano prima (tempo = cammino più lungo fino alla foglia): stesse
istruzioni (n − 1 per n foglie), cammino più corto. **MISURATO** (`misura_bilancia.py`, contando solo i nodi che restano
dopo il bilanciamento; la prima versione dello script contava anche quelli tolti e dava 246 e 200, errore trovato dal
revisore): dopo C0 il cammino critico scende da 267 a **88** (Rocket piccolo) e da 219 a **125** (grande); senza C0
da 547 a 541. Fa più della LUT sul cammino (128 e 133) e non cambia il numero di istruzioni.
- **Dove:** `compilatore/bilancia.py` sull'FNX-W, dopo la legalizzazione e prima di C5 e della divisione; dà un FNX-W
  nuovo (come C5). Esatto: `AND`, `OR`, `XOR` a 16 bit sono associative e commutative.
- **VCPL con C0 + C5a, compilato ed eseguito (MISURATO, `analisi/misura_bilancia_k.py`, Rocket piccolo con C0, L =
  14, 20 cicli uguali all'interprete per ogni k):**

  | k | VCPL | VCPL / (88 × 14) | parole per core (max) |
  |---|---|---|---|
  | 8 | 2.827 | 2,29 | 2.501 |
  | 16 | 2.130 | 1,73 | 1.348 |
  | 32 | 1.673 | 1,36 | 766 |
  | 64 | 1.687 | 1,37 | 440 |

  A k = 8 conta il numero di istruzioni (18.687 − 630 `SET` + 876 scritture del padrone = 18.933, almeno 2.367 cicli
  per core). Da k = 32 in su il VCPL resta a circa 1,36 volte il cammino × L. Dove si perde (MISURATO,
  `analisi/misura_limite_rete.py`: cammino più lungo del grafo del calendario con latenze e salti veri): a k = 32 il
  limite dato da dipendenze e rete è 1.397, lo stesso grafo con gli invii a costo zero dà 1.246
  (`analisi/misura_senza_rete.py`: 88 × 14 = 1.232 più la scrittura del padrone in fondo al cammino, 14), e il VCPL è
  1.673. Quindi dei 441 cicli sopra 1.232: 151 (circa 34%) sono la rete, 14 (3%) la scrittura del padrone, 276 (63%) li
  perde il calendario a lista (un'istruzione per core per ciclo, collegamenti occupati); a k = 64: limite 1.516 (rete
  270), VCPL 1.687. Il pezzo più grande è la voce C della sezione 5
  (calendario con priorità che tiene conto della rete); la voce D (divisione che tiene il cammino in un core) chiude al
  più gli invii. Non la LUT.
- **Scelta di k:** prima di C5a `compila` prendeva il k più piccolo che sta. Dopo C5a (fatto, `compila.scegli_k`):
  si compilano i k della serie fino ai core della FPGA (256, `compila.K_MAX`) e si tiene il più piccolo con VCPL al più
  1,05 volte il VCPL migliore trovato (su Rocket piccolo la misura del piano dava k = 32; con `bilancia.py` esce
  k = 128, vedi "C5a fatto" in cima)
  (*deciso da Claude, da rivedere*; prima regola "10% dal cammino × L" tolta: non si raggiunge mai, rilievo del giro 3).
- **Prove:** 1.500 circuiti a caso con il bilanciamento a turno, uguali all'interprete; prove dirette (catena di 64
  `OR` → profondità 6; foglie che arrivano in tempi diversi; figlio usato due volte non preso; `next` o uscita come
  figlio non preso; operazioni diverse non mescolate); guasti (figlio usato due volte preso, operazioni mescolate,
  foglie perse o ripetute, ordine di arrivo ignorato).
- **Stima e catena:** sotto, sezione 4. B: se il VCPL resta lontano dal cammino × L con tutti i core della FPGA,
  calendario con priorità alle istruzioni del cammino (voce C della sezione 5).

**C5. Funzioni a 4 ingressi (`LUT`).** Dopo M-GEN, non prima (*deciso da Claude, da rivedere*), e **dopo C0 e C5a**.
*Piano rifatto il 16/12, con la misura `fase2/risultati/misura-lut.txt` (MISURATO).* Con la catena di C0 ancora lì la
LUT toglie il 14-16% delle istruzioni ma accorcia il cammino critico solo da 547 a 541 (1%) (rilievo 1 della voce
esterna, giusto). Dopo C0 la LUT da sola porta il cammino da 267 a 128 e da 219 a 133: meno di C5a (88 e 125). Il suo
valore vero è un altro: **16% di istruzioni in meno**, che contano dove il limite sono le istruzioni per core (k
piccoli, come k = 8 in C5a) e servono a usare meno core per lo stesso VCPL (più chip in una FPGA). Si fa dopo C5a e
si misura a ogni k quanto VCPL toglie e quanti core risparmia per lo stesso VCPL; se nessuna delle due cose supera il
5% si ferma lì e resta scritta come voce B.
- **`NOT`:** `XOR x, 0xFFFF` non lo piega L13 (`legalizza.py:121-131`; 80 su Rocket piccolo, prima e dopo C0, MISURATO):
  dentro un cono la costante 0xFFFF non è una foglia, il `NOT` va nella tavola.
- **Dove:** un passo nuovo `compilatore/lut.py` sull'FNX-W, **prima** della divisione (cambio rispetto al testo
  vecchio "per core"): un cono diventa una sola istruzione, quindi un vertice solo per KaHyPar, e non può finire
  diviso fra due core. La tabella delle funzioni è **una sola per tutti i core** (32 voci, ISA §1): il limite "al più 32
  per core" vale così da solo.
- **Coni:** si parte dall'ultima istruzione e si scende (ordine topologico rovesciato). Una radice è un `AND`/`OR`/
  `XOR` non ancora preso; un figlio entra nel cono se è un `AND`/`OR`/`XOR`, il suo valore è usato una volta sola in
  tutto il programma (istruzioni, uscite, `next`) e le foglie del cono restano al più 4 diverse. Le copie
  `OR x, x` di L12 (27 su Rocket piccolo, 31 su Rocket grande, MISURATO) non entrano mai, ma non serve un controllo: sono
  fatte dopo tutte le altre istruzioni e le leggono solo `next` e uscite (`legalizza.py:455-464`), quindi non sono mai
  figlie usate una volta da un'istruzione, e come radice hanno una foglia sola (voce esterna, rilievo 2: per questo
  niente guasto "copia presa", che nessuna prova potrebbe vedere). Le costanti
  sono foglie come le altre, tranne 0xFFFF in un `XOR` (il `NOT`, sopra); 0 e 0xFFFF in `AND`/`OR` li piega già L13. Un cono di una istruzione sola resta com'è.
- **Mai dentro un cono:** un valore letto come riporto (`c` di `ADDC`/`SUBB`, `a` di `GETC`): oggi sono sempre di somme
  e sottrazioni (ISA §3, solo loro scrivono C), ma il passo lo controlla da sé invece di fidarsi (plan-eng-review A2).
- **Funzione:** la tavola di verità a 16 bit del cono, con le foglie in a, b, c, d (bit `a + 2b + 4c + 8d`); con meno
  di 4 foglie i posti vuoti ripetono la prima foglia e la tavola si scrive in modo che non dipenda da loro (i bit
  ripetuti; è la regola usata da `misura_lut.py`, voce esterna rilievo 3). La tavola si calcola una volta;
  le tavole con le foglie in un altro ordine si ottengono spostando i bit (24 ordini), senza ricalcolare il cono.
- **Quali coni:** una sola tabella per tutti i core costa poco: le 32 classi più utili tengono 3.018 → 2.951 e
  8.394 → 8.179 istruzioni tolte sul Rocket attuale (MISURATO, 98%). Due tavole sono della stessa *classe* se una è l'altra con le foglie in un altro ordine; la classe ha
  come voce la sua tavola più piccola. Prima si trovano tutti i coni, poi si tengono le 32 classi che tolgono più
  istruzioni; un cono di una classe tenuta mette le foglie nell'ordine che dà la voce della classe; i coni delle altre
  classi restano `AND`/`OR`/`XOR` come prima (plan-eng-review A1).
- **Uscita:** `lut.fondi(W)` dà un **FNX-W nuovo** (quello di chi chiama non cambia: le prove e `mgen.py` lo usano dopo,
  plan-eng-review A3). La radice diventa `LUT rd, a, b, c, d, #f` (stesso `rd`, stesso posto nell'ordine); le
  istruzioni prese dentro si tolgono (il loro valore non serve più a nessuno) e `W.origine` si rifà come in
  `togli_inutili` (`legalizza.py:490-497`: indici nuovi, `None` per i valori tolti). La mappa dei nomi di C6 perde i
  valori presi dentro un cono: resta per stato, ingressi, uscite e memorie, che sono quello che legge la prova del
  debug (opzione A: fotografia dello stato e replay nell'interprete); `W.tabella` (32 voci, quelle non usate a
  0) va nel campo `tabella` di ogni core. `info` riporta coni fusi, istruzioni tolte e classi usate.
- **Interruttore:** `compila(..., lut=True)`, `mgen.py --senza-lut`; le prove girano con e senza. Prove: i 1.500
  circuiti a caso con `lut` a turno insieme a k e L, i casi della fase 1 e M-GEN con la LUT, uguali all'interprete;
  prove dirette (cono con 4 foglie, con meno di 4, con una costante, foglia ripetuta, cono asimmetrico come
  `(a & b) ^ c` la cui classe chiede di cambiare l'ordine delle foglie, figlio usato due volte non preso,
  figlio che è un `next` o un'uscita non preso, valore letto come riporto non preso, più di 32
  classi: tenute le 32 che tolgono di più, FNX-W di chi chiama non cambiato); guasti nuovi (uso contato male, più di 4
  foglie, bit della tavola nell'ordine sbagliato, foglie non messe nell'ordine della classe o nell'ordine rovesciato, limite
  di 32 tolto, tabella non scritta nei core). Misura: VCPL e parole di Rocket con e senza, in `risultati/m-gen.txt`,
  ognuno con il suo cammino critico (dopo la LUT il minimo non è più 547 × L).
- **Stima:** sotto, sezione 4. **Catena:** B se toglie meno del 5% del VCPL a k fissato: la `LUT` resta
  scritta e non entra (si usano più core); C: anche `MUX` con la
  scelta fatta da una maschera piena (0 o 0xFFFF) dentro i coni, +3 h.

**C6. Uscita.** `scrivi_file` di `modello_rif.py` (JSON + binario, ISA §8): core elencati, `init` (valore iniziale
di ogni parola di stato in ogni suo posto, padrone e copie, e le costanti di C1), tabella, mappa di ingressi (tutti i posti), registri (padrone e copie), uscite, memorie (core e base).
La mappa dei nomi per il test del debug sono i campi `registri`, `ingressi`, `uscite` e `memorie` del file (nome
FNX-IR → core, registro o base, parole): è quello che legge l'opzione A del debug (registri, memorie e porte,
`/mnt/project-files/debug-fpga/memo-debug-v4.md` righe 87-91). La mappa dei valori combinatori (ogni valore FNX-IR →
core, registro) non c'è e non serve finché i fili non hanno un nome in FNX-IR (stesso memo, righe 87-91 e 140-141): la
fa il passo del debug se ci arriva (revisione da capo, rilievo 1; *deciso da Claude, da rivedere*).

**File.** `compilatore/dividi.py` (C1: gruppi, iperarchi, KaHyPar, memorie), `compilatore/calendario.py` (C2-C4:
invii, calendario, registri; sono legati dai tempi), `compilatore/compila.py` (C6 e il giro sui k), più le prove. Si
eseguono con il Python del venv (KaHyPar). `in_fila.py` resta com'è: è l'oracolo semplice delle prove della
legalizzazione, indipendente dal compilatore (due ordinatori, ma uno solo per i programmi veri; *deciso da Claude, da
rivedere*).

## 3. Prove (regola: nessuna prova senza un errore che prenderebbe)
- `test_compila.py`: i progetti di prova della fase 1 (`test_memorie.py` 27, `test_operazioni.py` 7 senza
  divisione, F_LARGO compreso se sta con k core) compilati con k = 1, 2, 4, 8 e L = 1 e 14 (8 combinazioni ciascuno),
  e i 1.500 circuiti a caso di `test_legalizza.py`, ognuno con una delle 8 combinazioni a turno (tutte e 8 per 8
  volte sarebbero 12.000 compilazioni, circa 20 minuti STIMATO), eseguiti nel modello e uguali all'interprete a ogni
  ciclo (stato, uscite, memorie, copie). In più i casi di bordo di C2 (stato con `next` costante o ingresso, uscita
  costante, memoria non usata, ingresso non letto, k più grande dei vertici).
- Prove dirette dei legami: catena di riporto mai divisa, una memoria in un core, padrone dopo le letture, `SEND`
  della copia dopo l'ultima lettura, nessuna collisione sulla rete (il modello la prende), registri ≤ 2.048.
- `test_guasti_compila.py` (come `test_guasti_legalizza.py`): un invio tolto, latenza ignorata, `h` ignorato, porta
  di arrivo non controllata, collegamento non controllato, registro riusato troppo presto, copia mandata prima
  dell'ultima lettura, scrittura del padrone prima dell'ultima lettura, `LST` prima di una `LLD`, catena di riporto
  divisa, memoria troppo grande accettata, `NOP` contato male: ognuno deve far fallire una prova.
- **M-GEN:** Rocket piccolo (`/tmp/rifai/piccolo/rocket.fnx`, sha 2c58738f9f454910) compilato con il k più piccolo
  che sta, eseguito nel modello Python per 300 cicli uguali all'interprete; uscita in `fase2/risultati/m-gen.txt`
  con k, VCPL (e il confronto con il minimo 547 × L del cammino critico), istruzioni e `NOP` per core, invii,
  registri per core, tempo. Detto al coordinatore.

## 4. Stima (ore di lavoro di Claude, STIMATO, da senior)
Divisione, memorie e posto sul toro 2,5 h; calendario con la rete 3 h (è la parte più delicata: tempi di due core legati); registri
1,5 h; uscita 1 h; prove e guasti 2,5 h; M-GEN (Rocket in Python, 300 cicli: 30.000 istruzioni per Vcycle × 300 /
500.000 al secondo, MISURATO in ISA.md, fa circa 18 s di modello, più l'interprete e la compilazione: minuti, non
ore) 1 h; gstack e revisori 3 h. Totale circa 14,5 h,
dentro le 16 h di PROGETTO-fase2 per i passi 2-6 (le 6 h del livello fra FPGA restano per il piano suo). Fuori da 10-18 h: si rivede da capo (regola del progetto).

**Tempo vero (MISURATO dai commit, 16/12):** piano dopo la review dalle 04:05 alle 04:18, codice e prove fino alle
04:41, review in 6 giri fino alle 05:26: circa **1 h 20 min contro 14,5 h stimate**. È fuori dalla fascia: per la
regola del progetto il codice del compilatore si rivede **da capo**, contro il piano voce per voce, da un revisore
nuovo, cercando quello che manca (non i difetti già cercati nei 6 giri); se manca qualcosa si butta e si rifà. **Fatta il
16/12** (revisore nuovo, ogni promessa di C1-C6, sezione 3 e sezione 5 contro il codice, con file:riga): PULITO, nessuna
parte da buttare; mancavano la mappa dei valori combinatori di C6 (ora scritto cosa serve davvero), un guasto e due prove
dirette (aggiunti), e il posto delle uscite costanti era diverso dal testo (testo corretto); dettagli in
`fase2/gstack/07-review-compilatore.md`. Le
stime di questo piano erano in "ore di una persona", non nel ritmo misurato di Claude con gstack: da qui le stime si
fanno sul ritmo misurato (dall'inizio del piano alla review chiusa: legalizzazione circa 62 min, 03:04-04:06 nel registro gstack riga 50;
compilatore circa 81 min, 04:05-05:26 dai commit).

**Stime dopo M-GEN (sul ritmo misurato):** C0 circa 1 h (15 righe, prove della fase 1 e Rocket contro Verilator, che da
solo dura circa 13 min di macchina, MISURATO in fase 1); C5a circa 1 h (un passo piccolo, prove e guasti come la LUT);
C5 circa 1,5 h. Fascia per la regola: metà-doppio di ognuna.

## 5. Catena (se qualcosa non va)
- B: più di 2.048 registri con ogni k → salvataggio in memoria locale (T3 passo 5), +3 h.
- C: il calendario a lista dà un VCPL lontano dal cammino critico (più del 30% sopra 547 × L) → priorità con la
  rete, spostamento di istruzioni fra core vicini, +1 g.
- D: KaHyPar lascia troppi invii sul cammino critico → divisione con pesi sugli archi del cammino critico, +1 g.
- E: copia di logica fra core (voce D di PROGETTO-fase2), +7-14 g.
Tutte a 0 €.
