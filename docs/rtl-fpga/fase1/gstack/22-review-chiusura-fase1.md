# gstack review (completa, --all-specialists): chiusura della fase 1, revisione da capo

## Cosa ha verificato / cosa NON ha verificato
- Verificato: tutto il codice della fase 1 (`git diff 82d769c^ HEAD -- lab/rtl-fpga/ docs/rtl-fpga/contratti/`), con
  11 specialisti; ogni rilievo è stato rifatto con un comando prima di correggerlo; dopo le correzioni sono stati
  rifatti tutti i test e le due prove Rocket con programma (file in `lab/rtl-fpga/fase1/risultati/`).
- NON verificato: le misure a più core (`misura-core-*.txt`, `divisore-rocket-32core.txt`, `divisore-rocket-64core.txt`)
  sono di prima di queste correzioni e non sono state rifatte (costano ore); il confronto a 64 core con Verilator invece
  è stato rifatto (giro 25, `rocket-64core-300cicli.txt`). Le correzioni aggiungono solo controlli
  che fermano (non cambiano FNX-IR sulla strada FIRRTL), quindi quei numeri restano validi; un rilievo che li
  tocca andrebbe rifatto.

- Skill: gstack `review`, "full review" con `--all-specialists`, 15/12/2026. Motivo (regola del progetto): la fase 1
  è finita molto prima della stima (circa 8 ore contro 12,5 giorni, `docs/rtl-fpga/STIMA-fasi-0-1.md`), quindi il
  codice si rivede da capo.
- Revisore esterno della skill (Codex): non installato; seconda opinione = altra istanza di Claude (registro).

Dispatching 11 specialists: testing, maintainability, security, performance, data-migration, api-contract, design,
simplification, state-machines, audit dei casi limite, cross-cutting (dopo gli altri).

| specialista | esito | rilievi |
|---|---|---|
| security (test letti in sola sintesi), performance, design (nessuna interfaccia grafica), state-machines (`STATE_MATRIX_CHECK: ok machines=0`) | NO FINDINGS | 0 |
| audit casi limite | 1 CRITICO, 1 INFO | **CRITICO**: sulla strada Verilog, un operando con segno in un'espressione senza segno (`$signed(a4) + b8`, `sa4 & b8`, `c ? sa4 : b8`, `sa4 < b8`, `$signed(a) * b`) dava FNX-IR sbagliato senza errore: circt-verilog 1.165 lo estende con il segno, lo standard IEEE 1800 §11.8.1 e Verilator con zeri (prova: `moore.sext %a : l4 -> l8` poi `moore.add`; interprete 12, Verilator 28). INFO: selezione variabile fuori intervallo (`a[n +: 4]`): Verilator dà lo stesso valore nei due modelli, non X, quindi falsa fermata |
| api-contract | 1 CRITICO, 1 INFO | **CRITICO**: la strada `mlir` da riga di comando saltava i controlli prima di circt-opt (Q2d, Q2e, Q4, S2): un ciclo `for` passava con uscita 0 e FNX-IR sbagliato. INFO: `test_memorie.py --solo` con un nome che non esiste dava uscita 0 |
| testing | 1 CRITICO, 2 INFO | **CRITICO**: `prova_rocket.py` stampava i nomi mai confrontati in modo stretto ma non fermava (pico lo fa): una regressione che rende un registro sempre X passava. INFO: file dei risultati vecchi rispetto ai test (`test-errori.txt` 49 casi, oggi 66); il caso `latch` accettava qualsiasi errore |
| cross-cutting | 1 CRITICO, 2 INFO | **CRITICO**: le porte non erano controllate: un'uscita più stretta o mancante in FNX-IR non veniva confrontata (prova: `out z` di 4 bit contro 8 in Verilator, 20 cicli "uguali"). INFO: Verilator definisce la macro `VERILATOR` e non aveva le cartelle `-I` del convertitore (falsa fermata); FNX-IR senza clock non si poteva confrontare (falsa fermata) |
| data-migration | 1 INFO | il banco non controllava profondità delle memorie e larghezze: una memoria dichiarata di 8 parole invece di 16 passava (prova: 400 cicli senza Differenza) |
| maintainability | 5 INFO | import non usati (`glob`, `re`, `field`, `random`), variabili non lette (`fw`, `tipo_a`), `rapporto` non controllato in `test_operazioni.py` |
| simplification | 1 INFO | tre rami uguali in `_controlla_scartate` |

Giudizio del capo: 4 rilievi critici, tutti veri (rifatti con un comando) e corretti; tutti gli INFO veri e corretti
o scritti come limite dichiarato con il motivo. Il rilievo sul segno conferma la regola della revisione da capo: era
un risultato sbagliato in silenzio, il peggior tipo di errore per il progetto.

## Correzioni (decisioni "deciso da Claude, da rivedere")
1. **Q2g (segno)**, `converti.py`: prima della conversione, `circt-verilog --ir-moore` sullo stesso testo che legge
   Verilator (dopo il preprocessore, Q2f), preso **subito dopo l'import, prima di `cse`** (con `cse` due estensioni
   uguali si fondono e una posizione sbagliata sparisce: MISURATO, il caso `sa < b` non si vedeva). Ogni `moore.sext`
   deve stare nella stessa riga e colonna di un `EXTENDS` di Verilator (e non di un `EXTEND`); nessun `moore.zext`
   dove Verilator fa solo `EXTENDS`. Altrimenti la conversione si ferma con riga, colonna e come riscriverla.
   Direzione prudente: un'estensione che non si trova in Verilator ferma. Contratto §4 e §5 aggiornati.
   Prove: i 5 progetti dell'audit si fermano tutti; picorv32 passa e resta uguale (MISURATO, 20.000 cicli e
   firmware intero); `V_SEGNO` (estensioni giuste: confronto con segno, `>>>`, assegnamento, mux con segno) 3.000
   cicli uguali nei due modi; 3 casi nuovi in `test_errori.py`, fra cui quello che `cse` nascondeva.
2. **Strada `mlir` tolta dalla riga di comando** (resta solo `converti_testo(..., "mlir")` per i test). Contratto §4.
3. **Nomi mai stretti in Rocket**: `prova_rocket.py --mai-stretti-permessi FILE`; con `--controllo` è obbligatorio.
   Un nome mai confrontato in modo stretto che non è nel file ferma la prova con uscita 1. Elenchi in
   `lab/rtl-fpga/fase1/rocket/mai-stretti-{piccolo,grande}.txt`, con il motivo per gruppo; elenco intero di ogni
   prova in `mai_stretti.txt` nella cartella di lavoro.
4. **Porte (H5)**, `banco/verilator.py`: le porte di `V<top>.h` devono essere esattamente clock, ingressi e uscite di
   FNX-IR con le stesse larghezze. 2 casi rossi nuovi per progetto in `test_banco.py`.
5. **Forma di memorie e registri (H5)**, `banco/confronto.py`: profondità (intervallo VPI e numero di parole),
   larghezza (cifre esadecimali di VPI = ceil(w/4)), bit oltre la larghezza a ogni ciclo, indice fuori o ripetuto.
   3 casi rossi nuovi per progetto in `test_banco.py` (profondità dimezzata, registro +4 bit, registro −1 bit).
6. INFO: `--solo` sconosciuto → errore d'uso; `latch` vuole il suo messaggio (J2); `test_operazioni` ferma su avvisi
   non attesi; import e variabili non usati tolti; rami di `_controlla_scartate` uniti; `-I` delle cartelle dei file
   anche a Verilator; FNX-IR senza clock ferma il banco con un messaggio (contratto §2); `VERILATOR` e selezione
   fuori intervallo scritti come limiti dichiarati nel banco (fermano, mai un risultato sbagliato accettato).
7. Tutti i file dei risultati dei test rifatti sul codice corretto.

## Prove dopo le correzioni (MISURATO, 15/12)
Tutti sul codice corretto, file in `lab/rtl-fpga/fase1/risultati/`:
- `test-errori.txt` 77/77 (dopo il giro 25); `test-lettore.txt` 24/24; `test-operazioni.txt` 5 larghezze × 2 modi, 2.000 cicli uguali;
  `test-banco.txt` 16 guasti visti su 16; `test-misura.txt` 5/5; `test-memorie.txt` 50 righe "cicli uguali"
  (25 casi × 2 modi, fra cui `F_LARGO`, `F_DUE_ISTANZE`, `V_SEGNO`, `V_SEGNO_PORTA`, `V_INDICI_E_FUNZIONI`; rifatto dopo il giro 25) e 4 fermate H5 attese; `test-divisore.txt`
  27 casi × k 2, 4, 8 uguali all'interprete (dopo il giro 25).
- `picorv32-fine-firmware.txt` (rifatto dopo il giro 25): firmware intero (`ok`), 621.533 cicli uguali a Verilator, uscita 0. Il valore
  predefinito di `--cicli` era 200.000 (il firmware non finiva): ora 1.000.000, la prova si ferma da sola alla fine.
- `rocket-piccolo-programma.txt`: 24.000 cicli uguali, hash finale `19924d6d90606a1a` (lo stesso di prima delle
  correzioni), programma giusto (0xc0ffee01, 0x2d13de8), 156 nomi mai stretti tutti dichiarati, uscita 0.
- `rocket-grande-programma.txt`: 26.000 cicli uguali, hash finale `931e949ea7e58ada` (lo stesso di prima), programma
  giusto, 558 nomi mai stretti tutti dichiarati (474 registri senza reset e 84 memorie, controllati sul .fir con
  `rocket/verifica_mai_stretti.py`), uscita 0.
- `divisore-pico.txt` e `divisore-rocket-piccolo.txt` (nuovi: il piano chiede anche questi due chip divisi):
  3.000 cicli uguali all'interprete per k = 2, 4, 8.

## Revisore esterno

### Giro 22 (istanza nuova, solo obiettivo della fase 1, file e domanda): NON PULITO, 1 CRITICO, 1 BASSO
- CRITICO (provato): un'uscita con segno di un sottomodulo collegata a un filo più largo passava Q2g: circt-verilog
  la estende con zeri (`moore.zext`), Verilator con il segno, ma lo fa dopo `--json-only`, quindi non c'era un
  `EXTENDS` nella stessa posizione (prova: interprete 0xf, Verilator 0xff). Correzione: nuovo controllo sulle
  connessioni di porta nell'albero di Verilator (`porte_con_segno_di_larghezza_diversa`): se la parte che dà il
  valore ha il segno e la larghezza è diversa (o non si sa), la conversione si ferma. Caso nuovo in `test_errori.py`;
  il caso opposto (ingresso più largo collegato a un valore con segno) circt-verilog lo fa giusto: `V_SEGNO_PORTA`
  in `test_memorie.py`, 3.000 cicli uguali (MISURATO). Provato anche: argomenti e risultati di funzioni con segno,
  300 cicli uguali (MISURATO, nessun controllo in più serve).
- BASSO (provato): `verifica_mai_stretti.py` leggeva le righe `#` degli elenchi come nomi (falso allarme). Corretto:
  sui due elenchi salvati uscita 0 (474 + 84 e 117 + 39).
- Visti dal revisore, non rilievi: le prove a 64 core sono di prima delle correzioni (già scritto sopra come NON
  verificato); il confronto stretto del Rocket grande copre il 2,2% dei bit-ciclo, il resto dipende da X (regola P1:
  nei due Verilator quei bit sono diversi, quindi non definiti).

### Giro 23 (istanza nuova): NON PULITO, 1 CRITICO
- CRITICO (provato): una costante con segno (letterale `4'shD`, `localparam signed`, parametro con segno anche dato
  all'istanza) in un'espressione senza segno passava: circt-verilog la piega già estesa con il segno
  (`moore.constant -3 : l8`, nessun `moore.sext` da controllare), Verilator e lo standard con zeri (prova:
  interprete 0x4f, Verilator 0x5f).
- Giudizio del capo: due giri di seguito hanno trovato un caso nuovo della stessa famiglia, quindi la correzione a
  pezzi non bastava. Correzione alla radice (deciso da Claude, da rivedere): regola generale sull'albero di
  Verilator **subito dopo V3Width** (`--dump-tree-json --dumpi-V3Width 3`, strumento non modificato), dove le
  costanti non sono ancora piegate: ogni `EXTEND` (estensione con zeri) con un figlio con segno ferma la
  conversione (`estensioni_con_zeri_di_valori_con_segno`). È la definizione stessa del caso sbagliato: un valore con
  segno in un contesto senza segno. I controlli di prima (posizioni `moore.sext`/`EXTENDS`, porte) restano.
- Prove (MISURATO): i 19 progetti del revisore: i 9 sbagliati si fermano tutti, i 10 giusti passano e restano uguali
  a Verilator per 300 cicli; picorv32: nessun `EXTEND` con figlio con segno (nessuna fermata nuova); 3 casi nuovi in
  `test_errori.py` (73/73).

### Giro 24 (istanza nuova): NON PULITO, 2 ALTI, 1 MEDIO, 1 BASSO
Il revisore ha provato più di 60 costrutti con segno: Q2g ha retto in tutti (solo fermate in più, mai valori
sbagliati accettati). Rilievi nuovi, tutti provati con un caso contro Verilator:
- ALTO: funzione statica con il valore di ritorno non scritto su ogni strada (`if (x[0]) f = x;`): per lo standard
  (IEEE 1800 §13.4.2) tiene il valore della chiamata prima, circt-verilog rende 0; Q2e escludeva il valore di
  ritorno. Correzione Q2e-ter (`_ritorno_sempre_scritto`): nelle funzioni statiche il valore di ritorno deve essere
  scritto tutto su ogni strada prima di ogni lettura, scrittura parziale e `return`; tutto quello che non si sa
  leggere ferma.
- ALTO: scrittura in un bit o in un pezzo di un vettore con indice variabile che può uscire (`q[c] <= ...`, q di
  8 bit, c di 4): standard nessuna scrittura, circt-verilog ultimo bit, Verilator indice troncato. Correzione H6-bis
  (`scritture_fuori_misura`): massimo dell'indice calcolato sull'albero di Verilator (prima del taglio che Verilator
  aggiunge; somme, prodotti, concatenazioni e spostamenti per eccesso); se indice massimo + bit scritti supera il
  vettore, la conversione si ferma.
- MEDIO: variabile scritta con `=` in un blocco con fronte e letta da un altro blocco con fronte: l'ordine dei
  blocchi non è definito dallo standard e i due strumenti danno valori diversi. Correzione Q5
  (`bloccanti_letti_da_altri_blocchi`): si ferma, come S8i-bis per l'ordine delle porte di memoria.
- BASSO: registri dentro un blocco `generate` con nome: il banco si ferma per copertura (H5). Scritto come limite
  dichiarato nel banco (nessun valore nascosto; tradurre quei nomi è lavoro per quando servirà un design così).
- Prove (MISURATO): i 166 progetti dei revisori dei giri 23 e 24 rifatti sul codice corretto, 300 cicli ciascuno:
  77 fermati dal convertitore, 84 uguali a Verilator, 3 differenze tutte del limite già dichiarato (lettura fuori
  misura: lo standard dice X, il banco si ferma), 1 fermato dal banco per H5 (il BASSO sopra), 1 che circt-verilog
  stesso rifiuta. Nessun valore sbagliato accettato. 3 casi nuovi in `test_errori.py`; le forme accettate
  (indice ristretto, pezzo con indice moltiplicato, funzioni con `return` o con tutti i rami) in `V_INDICI_E_FUNZIONI`
  (`test_memorie.py`, 3.000 cicli uguali nei due modi).

### Giro 25 (istanza nuova): NON PULITO, 2 ALTI, 1 MEDIO
- ALTO (provato): argomento `output` di una funzione non scritto su ogni strada: circt-verilog non lo ricopia,
  Verilator e lo standard sì (tre valori diversi). MEDIO (provato): la stessa ricopia è una scrittura con `=` che Q5
  non vedeva. Correzione Q2e-quater: una funzione con argomenti `output`, `inout` o `ref` ferma la conversione (i
  task si fermavano già, J2). Caso nuovo in `test_errori.py` (77/77); i 5 progetti del revisore si fermano tutti.
- ALTO (provato): il Rocket più grande (64 core) era confrontato con il banco di prima delle correzioni e senza il
  controllo dei nomi mai stretti; i documenti dicevano "copertura al 100%" senza dire che il confronto stretto copre
  il 2,5% dei bit-ciclo. Correzione: confronto rifatto sul codice attuale (300 cicli uguali, stesso hash finale
  `0f6bfcc778ac3b2d`, picco della macchina 10,19 GB, MISURATO); i 46.455 nomi mai stretti controllati sul .fir
  (45.906 registri senza reset, 549 memorie) e dichiarati in `rocket/mai-stretti-64core.txt`; seconda prova con
  l'elenco (uscita 0 se nessun nome nuovo); `misura_core.sh` ora stampa anche i nomi mai stretti e i bit-ciclo;
  doc 17 corretto. Difesa (dato in mano): il piano approvato S8k chiede per il Rocket più grande la misura e 300 cicli
  uguali (doc 17, giro 20 PULITO); il programma vero gira sul Rocket grande a 1 core. A 64 core il programma di prova
  non è adatto così com'è: tutti i core partirebbero dalla stessa ROM con la stessa pila (`rocket/prova/start.S`).

### Giro 26 (istanza nuova): PULITO, 0 CRITICI, 0 ALTI, 2 MEDI, 3 BASSI
Via libera del revisore (zero critici e alti provati). Medi e bassi provati, tutti corretti (la correzione va a un
revisore nuovo, giro 27):
- MEDIO: lettura con `-:` in parte fuori misura: il banco non si ferma, il nostro valore è uguale a Verilator ma non
  allo standard (che dà X sui bit fuori). Correzione: il limite dichiarato in `contratti/FNX-IR.md` (punto X) e in
  `banco/confronto.py` ora lo dice com'è (prima diceva che il banco si ferma sempre).
- MEDIO: nessuno script per rifare da zero gli strumenti di Rocket. Correzione: `lab/rtl-fpga/installa-rocket.sh`
  (versioni e sha256 fissati), provato da zero in `/tmp/inst-rocket`: FIRRTL uguali agli originali tolti i
  localizzatori di sorgente, ROM identiche (MISURATO, `risultati/installa-rocket.txt`).
- BASSO: doc 17 diceva male il reset delle prove del divisore: ora "un solo reset nei primi 10 cicli, --cicli 80
  --reset 10".
- BASSO: conteggi vecchi in `contratti/FNX-IR.md` e `STIMA-fasi-0-1.md`: aggiornati (77, 27, 16).
- BASSO: la riga "0 cicli/s" nel risultato a 64 core: nota aggiunta (il codice di allora arrotondava a 0 cifre; dagli
  stessi numeri 300 / 754,2 s = 0,40 cicli/s; il codice di oggi stampa 2 cifre).

### Giro 27 (istanza nuova): PULITO, 0 CRITICI, 0 ALTI, 1 MEDIO, 1 BASSO
- MEDIO (provato con 30 casi `+:`/`-:` su `input [7:0] a`): il testo del limite era vero in generale ma gli esempi
  no: con indice di 4 bit `-:` in parte fuori sotto si ferma, e `+:` in parte fuori passa con un valore diverso dallo
  standard. Correzione: contratto §5 e `confronto.py` riscritti con la tabella misurata dal revisore.
- BASSO: `risultati/installa-rocket.txt` contava le righe di uscita di diff (86, 94) invece delle righe diverse
  (40, 44). Corretto.
Le correzioni vanno a un revisore nuovo (giro 28).

### Giro 28 (istanza nuova): PULITO, 0 CRITICI, 0 ALTI, 0 MEDI, 1 BASSO
Il revisore ha rifatto 112 casi: la tabella del §5 è vera per n variabile o costante passata da un filo; il conteggio
40/44 è vero. BASSO (provato): con n numero scritto o `localparam` ogni selezione fuori si ferma già in circt-verilog
(`-Wrange-oob`), il testo non lo diceva. Corretto nel contratto §5; va a un revisore nuovo (giro 29).

### Giro 29 (istanza nuova): PULITO, 0 rilievi
Il revisore ha rifatto 161 casi (n da 0 a 15, `+:` e `-:`, cinque forme di n): numero scritto, numero senza
dimensione, `localparam` e `parameter` locale si fermano tutti in circt-verilog con `-Wrange-oob`; filo costante di 3
e di 4 bit come la tabella del §5; nessun valore diverso da Verilator accettato. Lavoro chiuso.

Conteggio dei giri del revisore esterno per questo passo: 8 (22-29). Rilievi per giro: 22 CRITICO 1, BASSO 1;
23 CRITICO 1; 24 ALTO 2, MEDIO 1, BASSO 1; 25 ALTO 2, MEDIO 1; 26 MEDIO 2, BASSO 3; 27 MEDIO 1, BASSO 1;
28 BASSO 1; 29 nessuno. Esito dell'ultimo giro: PULITO.

## Riepilogo della fase 1 (`docs/rtl-fpga/fase1/RISULTATI-fase1.md`), 16/12/2026
- Skill: gstack `review` "full review" `--all-specialists` sul diff `673e9b5..77ba53b` (riepilogo, `copertura_stretta.py`,
  riga 45 del registro). Dispatching 10 specialists: security, data-migration, api-contract, design, performance,
  state-machines, testing, maintainability, simplification, cross-cutting; più l'audit dei casi limite. Codex non
  installato.
- Esito: 0 CRITICAL nel codice; 7 NO FINDINGS (security, data-migration, api-contract, design, performance,
  state-machines `STATE_MATRIX_CHECK: ok machines=0`, simplification). Rilievi (tutti corretti):
  - audit casi limite, MEDIO bloccante: "Rocket piccolo e grande rifatti dopo le correzioni" non era vero (ultima
    scrittura f7c6731). Correzione: rifatti davvero il 16/12 sul codice 77ba53b, insieme al divisore su PicoRV32,
    Rocket piccolo e Rocket grande: stessi hash (`19924d6d90606a1a`, `931e949ea7e58ada`) e stessi numeri del divisore
    riga per riga (MISURATO, `risultati/*.txt` con la riga "# rifatto il 16/12").
  - audit, MEDIO: "il più grande in 15 GB" era una stima: ora dichiarato STIMATO (80 core non provati).
  - audit, MEDIO: il riepilogo contraddiceva il contratto §5 (`+:`/`-:`): corretto.
  - audit e testing, MEDIO/INFO: il secondo modo di `copertura_stretta.py` non era indipendente: ora legge la riga in
    un altro modo, e il testo dice cosa controlla e cosa no (non esiste un'altra fonte dei conteggi).
  - audit, BASSO: fragilità del programma (prima riga presa in silenzio, `assert`, file scritto a mano, uscita):
    ora una sola riga per file o uscita 1, niente `assert`, il file lo scrive il programma con il commit.
  - audit, BASSO: durata "dai commit f7c6731..673e9b5": ora detta con la sua fonte (riga 45 e commit 673e9b5).
  - audit e cross-cutting, BASSO: divisore su Rocket grande, PicoRV32 e Rocket piccolo di prima della revisione:
    rifatti (sopra).
  - audit, BASSO: titolo della tabella che diceva "uguali" senza riserva: corretto.
  - cross-cutting, INFO: k = 8 a 64 core fermato dal tetto della prova (10,7 GB), non dalla sessione: corretto.
  - cross-cutting, INFO: "ogni riga con revisore esterno": righe 11, 22, 25 lo hanno nelle righe dopo: corretto.
  - maintainability, INFO: `import sys` non usato: ora usato (file di uscita).
- Revisore esterno del riepilogo (istanza nuova, giro 1): PULITO, 0 CRITICI, 0 ALTI, 1 MEDIO, 4 BASSI, tutti corretti:
  MEDIO "Raggiunto" con il punto "più grande" solo stimato: misurato 80 core (non sta: confronto fermato dal tetto,
  `risultati/misura-core-80.txt`); BASSI: "Verilator riempie a caso" (sono tutti 0 e tutti 1), memoria del divisore
  cambiata (0,09 → 0,13 GB), fonte delle 5 ore nella riga 45, conteggio dei progetti dei revisori ora RIPORTATO e
  "dopo le correzioni". Le correzioni vanno a un revisore nuovo (giro 2).
- Revisore esterno del riepilogo, giro 2 (istanza nuova): PULITO, 0 rilievi. Lavoro chiuso.
