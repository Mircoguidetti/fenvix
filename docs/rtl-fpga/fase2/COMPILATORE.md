# Piano del compilatore dentro una FPGA: divisione, calendario, registri, invii, uscita (16/12/2026)

PROGETTO-fase2 T3, passi 2-7, solo dentro una FPGA (F = 1). Il livello fra FPGA (T2: copia della logica, letture
anticipate, `XSEND`) ha un piano suo dopo M-GEN, come dice l'ordine dei lavori di PROGETTO-fase2.

## Cosa ha verificato / cosa NON ha verificato
- **Codice fatto e provato (MISURATO, 16/12, `fase2/risultati/compilatore.txt` e `m-gen.txt`):**
  `compilatore/dividi.py`, `calendario.py`, `compila.py`, `mgen.py`.
  - `test_compila.py`, 11 prove: 1.500 circuiti a caso (8 combinazioni di k e L a turno), casi di bordo di C2,
    registro largo letto a metà (copie per nome intero), legami (riporto, memorie, padrone, registri), tre
    disposizioni sul toro con lo stesso risultato, due memorie in un core, memorie spostate, memoria troppo grande,
    attesa più lunga di un `NOP` (VCPL > 65.535), memoria da 32.768 parole (2 URAM), scelta di k quando un k non sta
    per parole di programma o per registri;
  - `test_guasti_compila.py`: 29 guasti messi apposta in `dividi.py`, `calendario.py`, `compila.py`, tutti presi;
  - `test_compila_fase1.py`: i 34 casi della fase 1 × 8 combinazioni (k = 1, 2, 4, 8; L = 1, 14), 100 cicli, tutti
    uguali all'interprete (267 compilazioni, ognuna provata da sola); `F_LARGO` (registro da 20.000 bit) non sta in
    1-16 core per registri, sta in 32 core con L = 1 (VCPL 21.393) ma non con L = 14 (4.729 parole di programma), e sta
    in 64 con L = 1 e 14 (100 cicli con L = 1, 20 con L = 14, VCPL 281.246);
  - **M-GEN:** Rocket piccolo in 8 core (toro 3 × 3), 300 cicli uguali all'interprete con il programma scritto su
    file e riletto, VCPL 7.729 cicli contro il minimo del cammino critico 7.658 (1,009), parole di programma per core
    al più 2.785 (di cui 188 `NOP`), 210 invii, 31 copie dello stato, al più 839 registri, compilazione 1,2 s.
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
per le uscite: una parola d'uscita che è una costante o un ingresso sta in un core che ha quel valore (core 0 se
nessuno). Casi di bordo: una memoria senza letture né scritture va nel core 0; un ingresso che nessuno legge ha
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
Più di 2.048 registri in un core: il k sale (C1). Salvare in memoria locale (T3 passo 5) è la voce B di questo piano:
si fa solo se un chip delle prove non sta con nessun k (MISURATO prima).

**C5. Funzioni a 4 ingressi (`LUT`).** Dopo M-GEN, non prima (*deciso da Claude, da rivedere*): è
un'ottimizzazione e non cambia nessun risultato, mentre M-GEN è sul cammino critico verso la fase 3. Regola golosa
per core: un `AND`/`OR`/`XOR` con argomenti fatti da `AND`/`OR`/`XOR` dello stesso core, usati una volta sola, diventa
una `LUT` se gli ingressi diversi sono al più 4 (le costanti 0 e 0xFFFF valgono come funzione, non come ingresso), al
più 32 funzioni diverse per core. Ha il suo interruttore: le prove girano con e senza.

**C6. Uscita.** `scrivi_file` di `modello_rif.py` (JSON + binario, ISA §8): core elencati, `init` (valore iniziale
di ogni parola di stato in ogni suo posto, padrone e copie, e le costanti di C1), tabella, mappa di ingressi (tutti i posti), registri (padrone e copie), uscite, memorie (core e base).
Più una mappa dei nomi per il test del debug (valore FNX-IR → core, registro, parole).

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
dentro le 16 h di PROGETTO-fase2 per i passi 2-6 (le 6 h del livello fra FPGA restano per il piano suo). `LUT` 2 h
dopo M-GEN. Fuori da 10-18 h: si rivede da capo (regola del progetto).

## 5. Catena (se qualcosa non va)
- B: più di 2.048 registri con ogni k → salvataggio in memoria locale (T3 passo 5), +3 h.
- C: il calendario a lista dà un VCPL lontano dal cammino critico (più del 30% sopra 547 × L) → priorità con la
  rete, spostamento di istruzioni fra core vicini, +1 g.
- D: KaHyPar lascia troppi invii sul cammino critico → divisione con pesi sugli archi del cammino critico, +1 g.
- E: copia di logica fra core (voce D di PROGETTO-fase2), +7-14 g.
Tutte a 0 €.
