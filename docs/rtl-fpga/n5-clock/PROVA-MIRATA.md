# Prova mirata dopo la chiusura di N5 (22/12/2026)

Chiesta da Mirco il 22/12/2026 alle 15:14 UTC, a 0 € e senza riaprire N5: "Coprine due: (1) le memorie che
circt-verilog tiene intere, per vedere se un elemento viene sostituito da una costante; (2) le 3 forme appena
corrette, con delle varianti vicine, per controllare che si fermino con un messaggio e che i casi giusti vicini
continuino a passare. Confronta sempre con Verilator. Scrivi la prova in un file separato. Se serve cambiare
converti.py, prepara la correzione ma non fare push finché Mirco non te lo dice."

## Cosa ha verificato / cosa NON ha verificato

Verificato (MISURATO, numeri nel file dei risultati `lab/rtl-fpga/n5-clock/fuzz/risultato_prova_mirata.txt`):
- Punto 1, memorie tenute intere: 1000 casi `mem` (673 accettati, tutti con la memoria tenuta da circt-verilog
  come registro-array) e 200 casi `firmem` (168 accettati, 64 con una `seq.firmem` e 104 con un registro-array):
  **0 valori sbagliati in silenzio**; ogni forma a rischio (elemento scritto solo con costanti, elemento che tiene
  se stesso, pezzi costanti, `case`, costante per un valore del parametro, tipi `bit`) arriva al confronto con
  Verilator in decine o centinaia di casi.
- Punto 2, le 3 forme corrette: 1000 casi `vicine`, 300 `bersaglio` e 200 `bersaglio2`, **0 valori sbagliati in
  silenzio** con il convertitore di oggi. Sugli stessi casi il convertitore di prima delle correzioni (c4d21662) ne
  sbaglia 3 (memoria divisa in registri con copie di grandezza diversa), che oggi si fermano con un messaggio: la
  prova vede l'errore che le correzioni hanno tolto.
- Fermate di troppo delle correzioni (casi giusti vicini che prima passavano uguali a Verilator e ora si fermano):
  26 su 1000 `vicine` per la regola `` `line `` con discesa o reset attivo basso, 2 su 1000 `vicine` e 8 su 300
  `bersaglio` per le copie di grandezza diversa, e ogni elemento di una memoria piccola scritto a pezzi di bit (anche
  solo con dati).
- La revisione ha trovato nel convertitore del ramo 10 forme che danno un valore sbagliato in silenzio (sezione
  3.4): `` `line `` dopo un commento o dentro una macro (giro 1); un `\r` senza `\n` dopo, un nome che comincia con
  `__V`, `` `line `` in un file incluso solo dentro `` `ifndef VERILATOR `` (giro 2); un nome che coincide con il
  nome codificato da Verilator di un'altra variabile, un `\r` in un file incluso con il nome da una macro o da una
  `-D`, una variabile di un blocco generate con lo stesso nome di una memoria (giro 3); `` `line `` costruito da
  una macro che mette `` ` `` davanti a un suo argomento, un generate `f[0]` accanto a un blocco `f_0`, un modulo
  dell'utente chiamato come una copia fatta da circt-verilog (`s_0` accanto a `s`) (giro 4). Tutte si fermano con
  la correzione preparata (sezione 4); nel ramo il convertitore le ha ancora. Altre 2 forme sbagliate erano state
  aperte dalla correzione stessa (giro 4: nome con escape e punto; pezzo costante accettato con `` `line `` da una
  macro): corrette.
- Correzione preparata (non nel ramo, patch `docs/rtl-fpga/n5-clock/correzione-prova-mirata.patch`):
  43 casi giusti su 200 `bersaglio2` (elemento scritto a pezzi con dati) passano uguali a Verilator invece di
  fermarsi; 0 valori sbagliati su 1900 casi delle 5 famiglie (e su 600 casi rifatti con la correzione finale);
  i 20 file dei revisori che danno un valore sbagliato si fermano; test della fase 1, PicoRV32 (stesso file .fnx di prima di N5, 72a19ad2…), prove
  N5, casi Q5, controesempi dei giri 8-14, del piano C e della prova mirata uguali a prima, salvo il testo di 2
  fermate. Toglie anche 2 fermate di troppo trovate dai revisori (`` `include `` di un file letto anche da
  Verilator, `\v`, con discesa o reset attivo basso) e una fermata di troppo del ramo (un nome con `$`, MISURATO
  con un caso dei revisori, gstack/63).

- **Revisione: 5 giri, nessuno pulito** (regola: dopo 5 giri ci si ferma e si dice a Mirco cosa resta, sezione 6).
  Restano aperte 4 forme CRITICHE trovate al giro 5, che danno un valore diverso da Verilator in silenzio **sia nel
  ramo sia con la correzione** (la correzione non le peggiora e non le corregge): `` `__LINE__ `` e `` `__FILE__ ``
  con valori diversi nei due preprocessori; un modulo con un nome che Verilator codifica (`k__x`) cercato con il
  nome codificato; un `` `line `` che porta un altro registro sul nome di una memoria divisa in registri (regola "un
  registro per elemento"); una macro con un parametro di default fra parentesi che costruisce `` `line ``.

NON verificato:
- Le memorie con più di una dimensione, le memorie scritte da un task o da una funzione, le memorie dentro una
  interface e le memorie con `generate`: la prova non le genera (il convertitore le ferma per classe o non le ha
  mai accettate nelle prove di N5, ma qui non sono state provate a caso).
- La correzione preparata non è nel ramo e non è stata provata dal lavoro U5 sui suoi banchi (la sua prova U5 qui
  dà gli stessi esiti del convertitore di oggi).
- Le corse a caso intere con la correzione (1000 `vicine`, 300 `mem`, 300 `bersaglio`, 100 `firmem`) sono state
  fatte con la prima parte della correzione; con la correzione finale sono state rifatte solo 200 `bersaglio2`,
  200 `mem` e 200 `vicine` (sezione 4). Le parti aggiunte dopo cambiano solo i design con `` `line `` non a inizio
  riga, l'operatore ``` `` ```, una macro che mette `` ` `` davanti a un argomento, `` `include ``, `\r`, nomi
  `__V…`, con `__`, con `$` o con escape, nomi dichiarati due volte nello stesso modulo (anche dopo il prefisso dei
  blocchi generate), moduli con nomi come `s` e `s_0`, copie di un modulo con indici diversi: i generatori producono
  solo le ultime due (copie di un sotto-modulo con parametri), per questo sono state rifatte le corse `mem`,
  `bersaglio2` e `vicine`.
- Le direttive `` `line `` costruite in altri modi (senza la parola `line`, senza ``` `` ``` e senza una macro che
  mette `` ` `` davanti a un suo argomento): non se ne conosce uno; il giro 4 ne ha trovato uno nuovo, quindi non si
  può escludere.
- Un `` `ifdef VERILATOR `` che dà ai due strumenti due circuiti diversi passa con un valore diverso (casi dei
  revisori del giro 4): è un limite già scritto in `RISULTATI-n5.md` (sezione D2/D6: lì Verilator e circt-verilog
  simulano chip diversi anche senza il convertitore); i revisori non l'hanno contato come errore e non è corretto.
- Fermate di troppo nuove della correzione (scritte, non misurate a caso): un registro o una memoria senza valore
  iniziale con un nome con escape o con un nome che per circt-verilog coincide con un altro; un registro senza valore
  iniziale in un modulo con un nome come `s_0` accanto a un modulo `s`; ``` `` ``` anche dentro un commento.
- Un `\r` dentro un commento `/* */` di un file che circt-verilog include con il nome dato da una macro o da una
  `-D`: il testo dopo il preprocessore di circt-verilog non lo mostra (toglie i commenti). Sposta solo le righe, e
  per questo conta solo per la discesa e il reset attivo basso, che con quell'`include` si fermano comunque (punto
  3 della sezione 4); non provato con un design.
- Che `circt-verilog -E` legga gli stessi file della conversione: ha gli stessi argomenti (stesse cartelle e
  `-D`), MISURATO solo sui casi `pm_cr_include_*`.
- Che le direttive `` `line `` siano lette nello stesso modo da circt-verilog e da Verilator: è il motivo per cui
  la regola di oggi ferma ogni discesa o reset attivo basso in un design con `` `line `` (sezione 3); non si è
  provato a toglierla.

## 1. Come è fatta la prova

Tutto in `lab/rtl-fpga/n5-clock/fuzz/` (file nuovi, nessun file di N5 cambiato):
- `prova_mirata.py`: genera moduli piccoli a caso e li passa alla stessa macchina della prova a caso di N5
  (`fuzz_n5.py`): convertitore v2, poi confronto ciclo per ciclo con Verilator (copia 0, confronto stretto di
  uscite e registri, modi "v2" e "v0", 200 tick attivi). Ogni caso finisce in uno di tre esiti: fermato (con un
  messaggio), accettato e uguale, accettato e DIVERSO (valore sbagliato in silenzio: deve essere 0).
  Cinque famiglie:
  - `mem` (punto 1): memorie da 8 a 64 elementi, larghe 1, 4 o 8 bit, `reg`/`logic`/`bit`, indici normali o al
    contrario, nel top o in un sotto-modulo con 1-3 copie e parametri (anche una copia in cui il parametro rende
    costante la scrittura di un elemento); scritture con indice variabile o costante, con dati o costanti,
    elementi che tengono se stessi, pezzi di bit (anche costanti), `case` con indici costanti, uno o due blocchi
    su uno o due clock, in salita o in discesa; letture con indice variabile, costante e registrate.
  - `vicine` (punto 2): varianti vicine delle 3 forme corrette dopo la revisione unica (memoria piccola divisa in
    registri con copie di grandezza uguale o diversa; elemento di una memoria piccola scritto a pezzi di bit;
    reset attivo basso e discesa con `` `line `` in posti diversi, anche dentro `` `ifdef VERILATOR ``).
  - `bersaglio` (punto 2, aggiunta dopo la prima corsa): le stesse 3 forme con le scelte pesate verso le forme
    esatte dei revisori (`p_r55_*`, `p_c56_*`) e verso i loro vicini giusti, che in `vicine` escono di rado.
  - `firmem` (punto 1, aggiunta dopo la revisione gstack/57): una scrittura e una lettura, la forma in cui
    circt-verilog fa una `seq.firmem`.
  - `bersaglio2` (punto 2, aggiunta dopo la revisione gstack/58): `bersaglio` con gli elementi letti uno per uno
    (in `vicine` e `bersaglio` la lettura `{sm[0], ...}` faceva fermare il convertitore su `hw.bitcast` e nessun
    caso "elemento a pezzi" arrivava al confronto) e con `` `line `` dopo un commento o in una macro.
- `analisi_mirata.py`: conti per famiglia e per forma, e confronto caso per caso fra due convertitori sugli stessi
  casi (il testo di un caso dipende solo da seme e numero).
- `conta_firmem.py`: per i casi accettati della famiglia `mem`, quanti hanno davvero la memoria tenuta intera da
  circt-verilog (`seq.firmem` o registro-array).
- `prova-divisore/controesempi/misura_prova_mirata.sh` e i file e cartelle `pm_*`: 24 casi scritti a mano (7 della
  prima corsa; gli altri 17 sono 15 controesempi dei revisori dei giri 1-3 e 2 casi giusti vicini).
- `risultato_prova_mirata.sh` e `risultato_prova_mirata.txt`: i conti, dagli esiti salvati in `esiti/pm_*.jsonl.xz`.

Convertitori confrontati sugli stessi casi: quello di oggi (ramo `claude/agenti`, commit 7065644b), quello di
prima delle correzioni della revisione unica (commit c4d21662, albero intero con `git archive`), e quello con la
correzione preparata qui (sezione 4).

## 2. Punto 1: memorie tenute intere

Risultati MISURATI (seme 1, convertitore di oggi; conti in `fuzz/risultato_prova_mirata.txt`):

| famiglia | casi | accettati e uguali | fermati | accettati e DIVERSI |
|---|---|---|---|---|
| `mem` | 1000 | 673 | 327 | 0 |
| `firmem` | 200 | 168 | 32 | 0 |

Come circt-verilog tiene la memoria nei casi accettati (MISURATO con `conta_firmem.py`): in `mem` 673 su 673 come
registro-array (con più di una lettura circt-verilog 1.165 non fa una `seq.firmem`: rilievo di gstack/57, per questo
c'è la famiglia `firmem`); in `firmem` 64 `seq.firmem` e 104 registro-array. Le due forme sono tutte e due "memoria
tenuta intera": un solo stato con il nome della memoria e tutti gli elementi.

Casi accettati e confrontati con Verilator per le forme a rischio di "elemento sostituito da una costante" (un caso
conta una volta): in `mem` elemento scritto solo con una costante 117, con indice costante e dati 138, che tiene se
stesso 183, pezzi di bit costanti 152, `case` con indici costanti 132, costante per un valore del parametro 268,
memoria di tipo `bit` 134 (il conto per scelta del generatore in `risultato_prova_mirata.txt` dice `bit` 261
perché la stessa etichetta vale anche per la scrittura di un solo bit; il 134 è contato a parte, rilievo basso di
gstack/59); in `firmem` scrittura solo con costanti 35, costante per un valore del parametro 45. Nessuno dà un
valore diverso da Verilator.

Le fermate più frequenti in `mem`: memoria scritta da più di un blocco `always` (130, forma che il convertitore non
accetta per classe); memoria da 8 a 64 elementi che circt-verilog non tiene intera, cioè sostituisce in tutto o in
parte con costanti (86: è proprio il rischio del punto 1, e il convertitore lo ferma con un messaggio); discesa del
clock su una memoria (D2).

Risposta al punto 1: nelle prove fatte nessun elemento di una memoria tenuta intera viene sostituito da una
costante in silenzio. Non è una dimostrazione: vale per le forme generate (sezione 1).

## 3. Punto 2: le 3 forme corrette e i loro vicini

### 3.1 Valori sbagliati

| famiglia | casi | oggi: uguali / fermati / DIVERSI | prima (c4d21662): DIVERSI |
|---|---|---|---|
| `vicine` | 1000 | 290 / 710 / 0 | 1 (caso 315) |
| `bersaglio` | 300 | 56 / 244 / 0 | 2 (casi 85, 209) |
| `bersaglio2` | 200 | 37 / 163 / 0 | non provato |

I 3 casi sbagliati dal convertitore di prima sono tutti memoria piccola divisa in registri in un sotto-modulo con
copie di grandezza diversa e un elemento costante solo per un valore del parametro (la forma di
`p_r55_mem_varianti_elementi.v`): oggi si fermano con il messaggio "memoria senza valore iniziale che circt-verilog
non tiene come memoria". Le altre due forme (elemento scritto a pezzi, `` `line `` dentro `` `ifdef VERILATOR ``) il
convertitore di prima non le ha sbagliate in queste corse: sono coperte dai file dei revisori (`p_*`) e da quelli
scritti a mano (`pm_*`), che oggi si fermano tutti.

### 3.2 Casi giusti vicini che non passano più (fermate di troppo)

Confronto caso per caso, convertitore di prima -> oggi (MISURATO):
- `vicine`: 26 casi `V3` (reset attivo basso o discesa in un design con `` `line ``, anche quando il risultato era
  giusto) e 2 casi `V1` (copie di grandezza diversa) passano da "uguale" a "fermato";
- `bersaglio`: 8 casi `B1` (copie di grandezza diversa) da "uguale" a "fermato";
- elemento di una memoria piccola scritto a pezzi di bit: si ferma sempre, anche con soli dati (casi scritti a
  mano `pm_elemento_a_pezzi_dati.v`, `pm_elemento_a_pezzi_bit_da_1.v`: con il convertitore di prima passavano
  uguali a Verilator). Questa fermata di troppo la toglie la correzione preparata (sezione 4).

Le altre due restano: sono il prezzo delle regole prudenti scelte dopo la revisione unica. Per le copie di
grandezza diversa servirebbe sapere quale copia di circt-verilog (`s`, `s_0`, ...) corrisponde a quale insieme di
parametri; per `` `line `` servirebbe provare che circt-verilog e Verilator leggono la direttiva nello stesso modo,
cosa che i giri 13-15 hanno smentito più volte. Non le ho cambiate.

### 3.3 Casi scritti a mano

`prova-divisore/controesempi/misura_prova_mirata.sh` (convertitore + Verilator, semi 3 e 5, modi v2 e v0):

| file | oggi | con la correzione |
|---|---|---|
| `pm_elemento_a_pezzi_dati.v` (giusto) | fermato | 0 differenze |
| `pm_elemento_intero_e_pezzo.v` (giusto) | 0 differenze | 0 differenze |
| `pm_elemento_a_pezzi_bit_da_1.v` (giusto, `reg [4:1]`) | fermato | 0 differenze |
| `pm_pezzo_costante.v` | fermato | fermato |
| `pm_elemento_mai_scritto.v` | fermato | fermato |
| `pm_mem_scritta_solo_costante.v` | 0 differenze | 0 differenze |
| `pm_mem_elemento_costante.v` | 0 differenze | 0 differenze |
| `pm_d6_commento_prima_di_line.v` | **DIFFERENZA** (4 corse su 4) | fermato |
| `pm_c56_2_commento_prima_di_line.v` | **DIFFERENZA** (4 corse su 4) | fermato |
| `pm_d6_line_in_macro.v` | **DIFFERENZA** (4 corse su 4) | fermato |
| `pm_cr_d6.v` (`\r` da solo, D6) | **DIFFERENZA** | fermato |
| `pm_cr_commento.v` (`\r` da solo in un commento) | **DIFFERENZA** | fermato |
| `pm_nome_V_array.v`, `pm_nome_V_registro.v`, `pm_nome_V_c56_3.v`, `pm_nome_V_r55_varianti.v` (nomi `__V…`) | **DIFFERENZA** | fermati |
| `pm_d6_include_solo_circt/` (`` `line `` in un file incluso solo per circt-verilog) | **DIFFERENZA** | fermato |
| `pm_nome_codificato.v` (`k__x` e un registro `k___05Fx`) | **DIFFERENZA** | fermato |
| `pm_cr_include_macro/`, `pm_cr_include_sub/`, `pm_cr_include_D/` (`\r` in un file incluso con il nome da una macro o da una `-D`) | **DIFFERENZA** | fermati |
| `pm_gen_registro_prestato.v` (variabile `g.sm` di un blocco generate e memoria `sm`) | **DIFFERENZA** | fermato |
| `pm_include_defs/` (giusto: `` `include `` di soli `` `define ``, reset attivo basso) | 0 differenze | 0 differenze |
| `pm_vt_reset.v` (giusto: `\v`, reset attivo basso) | 0 differenze | 0 differenze |
| `pm_d6_line_da_argomento.v` (`` `line `` da una macro con argomento, reset attivo basso) | **DIFFERENZA** | fermato |
| `pm_gen_f0_e_blocco_f_0.v` (`f[0].k` e un blocco `f_0` con `k`) | **DIFFERENZA** | fermato |
| `pm_modulo_chiamato_s_0.v` (modulo `s_0` accanto alle copie di `s`) | **DIFFERENZA** | fermato |
| `pm_nome_escape_punto.v` (`` \g.k `` accanto al blocco generate `g` con `k`) | fermato | fermato (con la correzione del giro 3: **DIFFERENZA**) |
| `pm_pezzo_costante_line_da_argomento.v` | fermato | fermato (con la correzione del giro 3: **DIFFERENZA**) |
| `pm_copie_indici_diversi.v`, `pm_copie_bit_basso_diversi.v` (giusti) | 0 differenze | 0 differenze (con la correzione del giro 3: fermati) |

Conti esatti delle corse in `prova-divisore/controesempi/risultato_prova_mirata.txt`.

### 3.4 Errori trovati dalla revisione nel convertitore di oggi

Il revisore esterno (gstack/58) ha mostrato che la regola "un design con `` `line `` si ferma" (forme_negedge.py,
dopo la revisione unica) cercava la direttiva solo a inizio riga: con un commento `/**/` prima della direttiva
sulla stessa riga, o con la direttiva dentro una macro, le forme di `p_r55_d6_ifdef_line.v` e
`p_c56_2_d6_stesso_nome_line.v` passano e danno un valore diverso da Verilator al tick 0 (uscita o0: interprete 0,
Verilator 5). Rifatto qui: 3 file `pm_d6_*`/`pm_c56_2_*`, 4 corse su 4 diverse con il convertitore del ramo. È una
forma che dà un valore sbagliato in silenzio: per la regola di Mirco deve fermarsi. La correzione è nella patch
preparata (sezione 4), non nel ramo.

Il secondo giro (gstack/59, gstack/60) ne ha trovate altre 3, tutte con un valore diverso da Verilator nel
convertitore del ramo (rifatte qui, `pm_cr_*`, `pm_nome_V_*`, `pm_d6_include_solo_circt/`):
- un `\r` senza `\n` dopo: circt-verilog lo conta come fine riga, Verilator no. Le righe si spostano solo per
  circt-verilog (D6 aggirato) e un `//` nasconde a Verilator del codice che circt-verilog legge (due circuiti
  diversi);
- un nome che comincia con `__V`: il controllo dei registri e delle memorie senza valore iniziale lo saltava come
  variabile fatta da Verilator (guardava `name`; per una variabile dell'utente Verilator scrive
  `origName` = `___05FV…`): l'elemento o il registro costante passava;
- un file incluso solo dentro `` `ifndef VERILATOR ``: Verilator non lo legge, quindi il suo `` `line `` non si vedeva.

Il terzo giro (gstack/61, gstack/62) ne ha trovate altre 3, anche queste nel convertitore del ramo (rifatte qui):
- un nome che coincide con il nome codificato da Verilator di un'altra variabile (`pm_nome_codificato.v`: `k__x`
  scritto solo con 6 e un registro vero `k___05Fx`): il controllo cercava nel MLIR il nome codificato (`origName`)
  e trovava l'altro registro;
- un `\r` in un file incluso con il nome dato da una macro, in una sottocartella, o da un `` `include `` scritto in
  una `-D` (`pm_cr_include_*`): il controllo del giro 2 non leggeva quel file;
- una variabile `g.sm` di un blocco generate accanto a una memoria `sm` del modulo divisa in registri
  (`pm_gen_registro_prestato.v`): circt-verilog mette il registro senza nome di `g.sm` sul testo `sm[7:4]`, che
  veniva contato fra i registri della memoria e copriva un elemento sostituito da una costante.

Il quarto giro (gstack/63, gstack/64) ne ha trovate altre 3 nel convertitore del ramo (rifatte qui):
- `` `line `` costruito da una macro che mette `` ` `` davanti a un suo argomento (`` `define LA(d) `d 13 "f" 0 ``,
  usata come `` `LA(line) ``): nel testo non c'è né `` `line `` né ``` `` ```, ma i due preprocessori eseguono la
  direttiva; D6 aggirato (`pm_d6_line_da_argomento.v`);
- un generate a ciclo `f[0]` accanto a un blocco con nome `f_0`: le due variabili `k` hanno lo stesso nome per
  circt-verilog (`f_0.k`) e il controllo guardava il registro dell'altra (`pm_gen_f0_e_blocco_f_0.v`);
- un modulo dell'utente chiamato `s_0` accanto a un modulo `s` con due copie: circt-verilog chiama `s_0` la copia di
  `s` e rinomina quello dell'utente `s_0_1`; il controllo guardava il modulo sbagliato (`pm_modulo_chiamato_s_0.v`).

## 4. Correzione preparata (non nel ramo)

Patch: `docs/rtl-fpga/n5-clock/correzione-prova-mirata.patch` (copia in `/mnt/project-files/n5-prova-mirata/`) (si applica a 7065644b con
`git apply`; tocca `lab/rtl-fpga/fase1/fnxir/converti.py`, `lab/rtl-fpga/n5-clock/fnxir2/forme_negedge.py` e
`converti2.py`). Non è nel ramo: Mirco ha chiesto di non fare push di converti.py finché non lo dice lui, perché il
lavoro U5 usa il convertitore di adesso.

Cosa cambia:
1. Elemento scritto a pezzi (converti.py, `memorie_tolte`): un array piccolo diviso da circt-verilog in registri
   si accetta anche quando ogni registro si attribuisce dal testo a un elemento e a un intervallo di bit
   (`m[2]`, `m[2][5:3]`, `m[2][4]`, indici decimali; il testo è quello indicato dalla posizione del registro nel
   MLIR), largo quanto il registro, e i registri di ogni indice dichiarato coprono tutti i bit dell'elemento una
   volta sola. Solo con posizioni sicure: nessun `` `line `` né `` `include `` nei file e nessuna `-D` con
   `` `line ``; array a una dimensione; elemento `[alto:basso]`. Altrimenti si ferma come prima. Un pezzo o un
   elemento che circt-verilog sostituisce con una costante non ha registro, quindi la copertura non è completa e
   si ferma.
2. `` `line `` (forme_negedge.py): la direttiva si cerca in tutto il testo di ogni file letto da Verilator (non solo
   a inizio riga), anche l'operatore ``` `` ``` delle macro e le definizioni `-D`; il messaggio lo dice.
3. (giri 2 e 3) Un `` `include `` in un file letto da Verilator ferma la discesa e il reset attivo basso come
   `` `line ``, tranne quando ha il percorso scritto fra virgolette e indica un solo file (dalla cartella del file
   che include, dalle cartelle di inclusione, dalla cartella corrente) che Verilator legge: quel file è controllato
   anche lui. Un `` `include `` in una `-D` ferma sempre. Al giro 2 fermava ogni `` `include `` (fermata di troppo,
   gstack/62).
4. (giri 2 e 3) La conversione si ferma con un messaggio se c'è un `\r` senza `\n` dopo in un file dato, in un
   file nominato da un `` `include "..." `` (anche dentro i commenti), in una `-D`, o nel testo dopo il
   preprocessore di circt-verilog (`circt-verilog -E` con gli stessi argomenti della conversione: copre i file
   inclusi con il nome da una macro o da una `-D`, giro 3). `\v` e `\f` non fermano più: i due strumenti li
   contano allo stesso modo (gstack/62, MISURATO).
5. (giri 2 e 3) Le variabili fatte da Verilator si riconoscono da `origName` (comincia con `__V`); il nome che si
   cerca nel MLIR e nel testo è `name`, il nome vero (`origName` è codificato: `k__x` -> `k___05Fx`).
6. (giro 3) Una memoria divisa in registri si ferma se nello stesso modulo c'è un'altra variabile con lo stesso
   nome (blocco generate, funzione, task, blocco con nome): i suoi registri si confonderebbero con quelli della
   memoria. Si conta per copia del modulo (parametri diversi).
7. (giro 4) Una macro con argomenti che mette `` ` `` davanti a un suo argomento (`` `define LA(d) `d 13 "f" 0 ``) conta
   come `` `line ``: ferma la discesa e il reset attivo basso e toglie le "posizioni sicure" del punto 1; una `-D`
   con un `` ` `` qualsiasi fa lo stesso.
8. (giro 4) Un registro o una memoria senza valore iniziale si ferma se ha un nome con escape (`` \g.k ``) o se due
   variabili dello stesso modulo hanno lo stesso nome per circt-verilog (`f[0].k` e `f_0.k`).
9. (giro 4) Se due moduli hanno nomi come `s` e `s_0`, le copie di `s` fatte da circt-verilog non si possono
   riconoscere: i registri e le memorie senza valore iniziale di quei moduli si fermano.
10. (giro 4) Copie di un modulo con la stessa grandezza della memoria ma indici o bit più basso diversi: vale la
    regola del ramo (un registro per elemento), non si fermano più. `circt-verilog -E` parte con lo stesso ambiente
    degli altri comandi del convertitore (senza, ogni design si fermava: gstack/63, gstack/64).

Prove della correzione (MISURATO): 0 valori sbagliati su 1000 `vicine`, 300 `mem`, 300 `bersaglio`, 100 `firmem`,
200 `bersaglio2`; 43 casi giusti `bersaglio2` (B2) passano da "fermato" a "uguale"; nessun altro esito cambia.
`test_converti2.py` 68 su 68; test della fase 1 uguali; PicoRV32 .fnx identico (72a19ad2…cbeb) e firmware uguale a
Verilator (prova_pico uscita 0); `test_fnx2`, `test_guasti`, `test_cella`, `test_t6`, `test_forme`, `misura_t7`,
`due_pico` uguali; 300 casi Q5 uguali; controesempi dei giri 8-14, delle memorie e del piano C uguali, salvo il
testo della fermata di `c14_d6a`/`c14_d6c` (ora nomina anche l'operatore ``` `` ``` e `` `include ``); prova U5
con gli stessi esiti. Queste prove sono state rifatte tutte con la correzione finale (giro 4).

Corse a caso rifatte con la correzione del giro 3 (MISURATO, seme 1, conti in `fuzz/risultato_prova_mirata.txt`,
esiti `fix3_*`): 200 `bersaglio2` (80 uguali, 120 fermati), 200 `mem` (132
uguali, 68 fermati), 200 `vicine` (66 uguali, 134 fermati): 0 valori sbagliati, e ogni caso ha lo stesso esito
della corsa fatta con la prima parte della correzione. Con la correzione finale (giro 4, esiti `fix4_*`): stessi conti (80/120, 132/68, 66/134), 0 valori
sbagliati, ogni caso con lo stesso esito della corsa `fix3`. La corsa `mem` è stata interrotta da un riavvio della
macchina dopo 16 casi e ripresa da dove era (i casi già fatti non si rifanno).

## 5. Come rifare

Dopo `bash lab/rtl-fpga/installa.sh` e `source /home/claude/strumenti/ambiente.sh`, dalla cartella
`lab/rtl-fpga/n5-clock/fuzz`:

```
python3 -I prova_mirata.py mem 1000 1 4 /tmp/pm/nuovo_mem
python3 -I prova_mirata.py vicine 1000 1 4 /tmp/pm/nuovo_vic
python3 -I prova_mirata.py bersaglio 300 1 4 /tmp/pm/nuovo_ber
python3 -I prova_mirata.py firmem 200 1 3 /tmp/pm/nuovo_fm
python3 -I prova_mirata.py bersaglio2 200 1 3 /tmp/pm/nuovo_b2
python3 -I analisi_mirata.py vic=/tmp/pm/nuovo_vic ... [--confronta A B]
python3 -I conta_firmem.py /tmp/pm/nuovo_mem 1 mem 2
bash risultato_prova_mirata.sh > risultato_prova_mirata.txt    # conti dagli esiti salvati in esiti/pm_*.jsonl.xz
```

Per un altro convertitore: `git archive <commit> lab/rtl-fpga` in una cartella, `prova_mirata.py` copiato nella
stessa posizione, e gli stessi comandi da lì (le correzioni sono anche in `converti2.py` e `forme_negedge.py`:
`FNX_CONVERTI` non basta). Durata su questa macchina (4 processori): circa 1 ora per 1000 casi `mem`, 40 minuti
per 1000 casi `vicine`.

## 6. Revisione

Skill gstack `review` (full review, `--all-specialists`, eseguita a mano da un'altra istanza di Claude: gstack non è
installato) e revisore esterno (un'altra istanza di Claude con solo i file e la domanda; Codex non c'è).

Giro 1 (gstack/57, gstack/58), sulla prova e sulla prima parte della correzione: non pulito.
- gstack/57: 1 ALTO (la famiglia `mem` non produce mai una `seq.firmem`: corretto con la famiglia `firmem`), 2 BASSI
  (`conta_firmem.py` contava le istruzioni invece dei casi: corretto; commenti di `memorie_tolte` non aggiornati
  nella patch: corretti). Nessun rilievo sulla correzione delle memorie (21 design costruiti per ingannarla: 10
  accettati con 0 differenze, 11 fermati).
- gstack/58: 1 CRITICO (`` `line `` dopo un commento o in una macro aggira D6, anche nel convertitore del ramo:
  corretto nella patch, sezione 3.4), 1 MEDIO (nessun caso "elemento a pezzi" arrivava al confronto: corretto con
  la famiglia `bersaglio2`).

Giro 2 (gstack/59, gstack/60), sulle correzioni del giro 1: non pulito.
- gstack/59: 2 CRITICI (nomi che cominciano con `__V` saltati dal controllo dei registri e delle memorie senza
  valore iniziale; `` `line `` in un file incluso solo dentro `` `ifndef VERILATOR ``), 1 BASSO (tre frasi del
  documento: memoria di tipo `bit` 134 e non 261, "memoria piccola" per memorie da 8 a 64 elementi, "tre famiglie"
  invece di cinque). Tutti corretti (sezione 4, punti 3 e 5; testo di questo documento).
- gstack/60: 1 CRITICO (un `\r` senza `\n` dopo: circt-verilog e Verilator contano le righe in modo diverso), 1
  ALTO (nomi `__V…`, lo stesso rilievo di gstack/59). Corretti (sezione 4, punti 4 e 5). I conti della prova li ha
  ritrovati giusti, rifatti in modo indipendente.
- Tutti e 3 gli errori nuovi erano anche nel convertitore del ramo.

Giro 3 (gstack/61, gstack/62), sulle correzioni del giro 2: non pulito.
- gstack/61: 2 CRITICI (nome codificato da Verilator che coincide con un altro registro; `\r` in un file incluso
  con il nome da una macro in una sottocartella o da una `-D`), 2 MEDI (in `misura_prova_mirata.sh` 3 casi avevano
  il clock sbagliato, `clk` invece di `clka`, e il file dei risultati non sosteneva la tabella 3.3: corretto e
  rifatto; le corse "rifatte dopo il giro 2" non erano finite né nel repo: ora rifatte con la correzione finale e
  salvate, esiti `pm_fix3_*`).
- gstack/62: 2 CRITICI (`\r` in un file incluso con il nome da una macro, lo stesso di gstack/61; variabile di un
  blocco generate con lo stesso nome di una memoria divisa in registri), 1 MEDIO (ogni `` `include `` fermava
  discesa e reset attivo basso: fermata di troppo, corretta), 2 BASSI (`\v`, `\f` e ``` `` ``` in un commento
  fermavano senza motivo: `\v` e `\f` non fermano più; ``` `` ``` in un commento ferma ancora, fermata di troppo
  scritta qui; i 3 casi con il clock sbagliato, lo stesso di gstack/61).
- Tutti e 3 gli errori nuovi erano anche nel convertitore del ramo. Corretti nella patch (sezione 4, punti 3-6) e
  rifatti come casi a mano (sezione 3.3).
- Nella validazione della correzione del giro 3, `test_forme.py` ha trovato una fermata di troppo della correzione
  stessa (memoria in un sotto-modulo usato con due parametri: le due copie di Verilator contavano come un nome
  doppio, ora si conta per copia): corretta prima di questo documento. Dopo la correzione sono stati rifatti
  `test_forme.py`, Q5, controesempi, casi a mano, prova U5, `test_converti2.py` e le 600 corse a caso; i test della
  fase 1, PicoRV32 e le altre 6 prove N5 erano stati fatti con la versione più severa (che ferma un sovrainsieme
  dei casi) e già davano gli stessi esiti della correzione del giro 2, che non ha il controllo: la versione
  corretta sta fra le due e dà gli stessi esiti (ragionamento, non rifatto).

Giro 4 (gstack/63, gstack/64), sulle correzioni del giro 3: non pulito.
- gstack/63: 3 CRITICI (nome con escape e punto `` \g.k ``, aperto dalla correzione del giro 3 che cercava `name`;
  generate `f[0]` accanto a un blocco `f_0`, anche nel ramo; modulo dell'utente `s_0` accanto alle copie di `s`,
  anche nel ramo), 2 MEDI (`circt-verilog -E` senza l'ambiente degli altri comandi: senza `ambiente.sh` ogni design
  si fermava; copie di un modulo con indici o bit più basso diversi fermate per troppo), 1 BASSO (la frase "solo
  nomi `__V…` o con `__`" dimenticava i nomi con `$` e con escape). Tutti corretti (sezione 4, punti 7-10).
- gstack/64: 2 CRITICI (`` `line `` costruito da una macro con argomento, anche nel ramo; con lo stesso trucco la
  correzione del giro 3 accettava un pezzo costante di una memoria), 1 MEDIO (lo stesso `-E` senza ambiente).
  Corretti (sezione 4, punto 7).
- I conti della prova li hanno ritrovati giusti tutti e due, rifatti in modo indipendente.
- Tutti e due hanno visto che un `` `ifdef VERILATOR `` con due circuiti diversi passa con un valore diverso; non
  l'hanno contato perché è un limite già scritto (sezione "NON verificato").

Giro 5 (gstack/65, gstack/66), sulle correzioni del giro 4: **non pulito; è l'ultimo giro** (dopo 5 giri la regola
dice di fermarsi e riportare a Mirco i rilievi che restano). Nessuna correzione fatta dopo questo giro.
- gstack/65: 2 CRITICI, anche nel ramo: (1) la regola "un registro per elemento" di una memoria divisa in registri
  vale anche con `` `line ``: un `` `line `` porta il registro di un'altra variabile (`zz[7:4]`) sul nome `sm` e copre
  un elemento sostituito dalla costante 5 (`/tmp/r65/casi/r65_conta_line.v`, uscita o0: interprete 0x50,
  Verilator 0x0); (2) `direttiva_costruita` legge i parametri di una macro fino alla prima `)`: con un parametro di
  default fra parentesi (`` `define LA(z=(0), d) `d 13 "…" 0 ``) il `` `line `` costruito non si vede e D6 è
  aggirato (interprete 0x0, Verilator 0x5). 1 BASSO: in sezione 1 "24 casi scritti a mano", la lista ne ha 31 (non
  corretto: ogni correzione deve passare da un revisore nuovo).
- gstack/66: 2 CRITICI, anche nel ramo: (1) `` `__LINE__ `` dentro una macro con un argomento su più righe e
  `` `__FILE__ `` hanno valori diversi nei due strumenti (circt-verilog: riga dove comincia la chiamata e percorso
  relativo; Verilator: riga dove finisce e percorso intero; uscite 0x6 contro 0x7 e 0x14 contro 0x1d); (2) i moduli
  si cercano con `origName`, che Verilator codifica (`k__x` -> `k___05Fx`): un registro tolto nel modulo `k__x`
  viene cercato nel modulo dell'utente `k___05Fx` e il controllo passa (interprete 0x6, Verilator 0x0). I conti li ha
  ritrovati tutti giusti.
- I file di prova sono nei due rapporti (testo intero); non sono stati copiati fra i casi `pm_*`.

