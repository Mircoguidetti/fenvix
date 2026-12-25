# Contratto FNX-IR, versione 0

- Padrone: thread della fase 1 (piano v4, sezione 2). Ogni cambio alza la versione (`fnxir N` nella prima riga del
  testo) e il padrone avvisa i thread che lo usano (fase 2: generatore di istruzioni e programma degli scambi).
  La v0 è stata congelata il 15/12/2026 con il lettore stretto (rapporto gstack 16): prima non c'erano file `.fnx`
  salvati né thread che la usavano, quindi le regole aggiunte fino a quel giorno restano nella v0.
- Codice di riferimento: `lab/rtl-fpga/fase1/fnxir/` (`ops.py` è l'unico posto delle semantiche delle operazioni;
  `fnx.py` scrive e rilegge il testo e controlla le larghezze; `interprete.py` è il simulatore di riferimento).
- Cosa è provato (MISURATO, 15/12/2026, CIRCT firtool-1.165.0, Verilator 5.054): ogni operazione a 1, 7, 32, 33, 64,
  65, 128 bit contro Verilator (`test/test_operazioni.py`); memorie, porte e forme accettate dai controlli
  (`test/test_memorie.py`, 27 casi, 25 uguali nei due modi e 2 fermati da H5 come atteso); forme non supportate fermate
  con errore e Verilog valido accettato (`test/test_errori.py`, 77 casi); lettore stretto del testo
  (`test/test_lettore.py`, 24 casi); il banco vede ogni guasto messo apposta (`test/test_banco.py`, 16 guasti); i numeri
  si leggono nei file di `lab/rtl-fpga/fase1/risultati/`; andata e ritorno del testo in tutti i test; PicoRV32 intero fino alla fine di un programma
  (`risultati/picorv32-fine-firmware.txt`, 621.533 cicli uguali).

## 1. Modello

Un FNX-IR descrive un circuito sincrono con **un solo clock**. A ogni ciclo k:

1. gli ingressi I_k sono dati dal banco;
2. tutte le operazioni si calcolano dai valori di inizio ciclo: ingressi, registri R_k, memorie M_k;
3. le uscite O_k sono i valori di `out`;
4. al fronte del clock: ogni registro prende il suo `next`; poi le scritture `memw` si applicano **nell'ordine del
   testo** (a parità di indirizzo vince l'ultima). Una scrittura con indirizzo ≥ profondità si ignora.

Non esistono X e Z: ogni valore è un intero senza segno di larghezza fissa (1 bit o più, nessun limite superiore).
I registri partono dal valore `INIZIALE`; le memorie partono a 0, tranne quelle con un'immagine (§6).

## 2. Testo

Una riga per elemento, in quest'ordine: intestazione, dichiarazioni, operazioni in ordine topologico (ogni argomento
è definito prima), poi `next`, `memw`, `out`.

```
fnxir 0
modulo NOME
clock NOME
in %ID NOME LARGHEZZA
reg %ID NOME LARGHEZZA INIZIALE [interno]
mem %ID NOME LARGHEZZA PROFONDITA NOME_VERILOG
%ID = OP LARGHEZZA [%ARG ...] [#INTERO ...]
next %REG %VALORE
memw %MEM %ABILITAZIONE %INDIRIZZO %DATO
out NOME %VALORE
```

- La prima riga non vuota è `fnxir 0`. `//` inizia un commento fino a fine riga.
- `clock NOME` c'è quando ci sono registri o memorie; un circuito solo combinatorio può non averla (il banco di
  confronto della fase 1 vuole un clock: senza, si ferma con un messaggio).
- `%ID`: numero intero, unico in tutto il file (un `%ID` ripetuto è un errore).
- Larghezze e profondità ≥ 1; `INIZIALE` tra 0 e 2^LARGHEZZA - 1; ogni `%ID` usato è definito in una riga prima.
- Il lettore (`fnx.leggi_testo`) è stretto: righe, campi o valori fuori da queste regole sono un errore, mai
  accettati in silenzio.
- `interno`: registro senza una copia con lo stesso nome in Verilator: ritardi delle porte di lettura delle memorie
  aggiunti dal convertitore (I1), oppure registri a cui CIRCT non dà un nome (registro scritto a pezzi da più blocchi,
  memoria di profondità 1; il convertitore lo scrive tra gli avvisi). Non si confronta con Verilator; le uscite che ne
  dipendono sì.
- Nomi: senza spazi, non vuoti, unici tra registri e memorie, unici tra gli ingressi e unici tra le uscite; nessun
  ingresso ha il nome del clock. Numeri e `%ID` solo con cifre ASCII. Righe nell'ordine sopra, `modulo` una volta,
  `clock` al più una volta. Sulla strada Verilog il nome di
  una memoria è il percorso dell'istanza più il nome nel sorgente (circt-verilog le chiama tutte `mem`).
- `NOME` di registri e memorie: percorso gerarchico con `/` (per esempio `core/alu/q`).
- Ogni registro ha esattamente un `next`. `memw`: abilitazione 1 bit, dato largo come la memoria.

## 3. Operazioni

w = larghezza del risultato. Gli argomenti sono interi senza segno; "con segno" vuol dire complemento a due sulla
larghezza dell'argomento.

| op | argomenti | regola delle larghezze | risultato |
|---|---|---|---|
| `const` | `#v` | w ≥ 1 | v mod 2^w |
| `and` `or` `xor` | a, b | tutti w | bit per bit |
| `add` `sub` `mul` | a, b | tutti w | mod 2^w |
| `divu` `modu` | a, b | tutti w | b = 0 → 0; altrimenti quoziente/resto senza segno |
| `divs` `mods` | a, b | tutti w | b = 0 → 0; quoziente troncato verso zero, resto con il segno del dividendo; **a 32 e 64 bit, minimo negativo / -1 → 0** (come Verilator 5.054, `VL_DIVS_III/QQQ`, `VL_MODDIVS_*`); alle altre larghezze minimo negativo / -1 = minimo negativo (troncato) |
| `shl` `shru` | x, n | x e risultato w, n qualsiasi | n ≥ w → 0 |
| `shrs` | x, n | x e risultato w | spostamento con segno; n ≥ w → tutti i bit uguali al segno |
| `eq` `ne` `ult` `ule` `ugt` `uge` | a, b | a e b uguali, w = 1 | confronto senza segno |
| `slt` `sle` `sgt` `sge` | a, b | a e b uguali, w = 1 | confronto con segno |
| `mux` | c, a, b | c 1 bit, a e b w | c ? a : b |
| `extract` | x, `#lo` | lo + w ≤ larghezza(x) | bit da lo a lo + w - 1 |
| `concat` | a1 … an (n ≥ 1) | w = somma | a1 sono i bit alti |
| `repl` | x | w multiplo di larghezza(x) | x ripetuto |
| `memr` | %MEM, indirizzo | w = larghezza della memoria | parola all'indirizzo, stato di inizio ciclo; indirizzo ≥ profondità → 0 |

Note:
- La divisione per zero in Verilog dà X; FNX-IR dà 0 come Verilator (decisione K4). Il caso minimo negativo / -1 a
  32/64 bit segue Verilator (decisione R2, `docs/rtl-fpga/fase1/gstack/12-plan-eng-review-test-memorie.md`).
- `comb.parity` di CIRCT non è un'operazione FNX-IR: il convertitore la scrive come catena di `extract` e `xor` (R1).
- `memr` con indirizzo fuori misura: fuori dal supporto v0 (nel Verilog il valore è X). Il convertitore dà un avviso
  (J3, H6) quando l'indice è più largo della profondità, e anche quando circt-verilog ha già ristretto un indice
  Verilog più largo (forma `mux(c, extract(x), costante)`): lì CIRCT sceglie una parola e Verilator può sceglierne
  un'altra. Lo stesso avviso vale per le scritture: nel Verilog una scrittura fuori misura si ignora, ma
  circt-verilog la porta su un indirizzo valido; FNX-IR segue CIRCT, quindi il risultato può differire da Verilator
  (fuori dal supporto v0; il banco lo ferma come differenza).

## 4. Da dove viene (convertitore)

Due strade, strumenti esterni usati così come sono:

- Verilog/SystemVerilog: controlli sull'albero di Verilator `--json-only` (Q2d, Q2e) e sulle estensioni (Q2g) →
  `circt-verilog --ir-hw` → pulizia S2 (solo chiamate a coroutine vuote) → `circt-opt` (elenco fisso di passi in
  `converti.py`) → `converti.py`.
- Non c'è una terza strada da riga di comando: un MLIR già pronto salterebbe questi controlli (la funzione
  `converti_testo(testo, "mlir")` resta solo per i test).
- FIRRTL (Chisel): `firtool --ir-hw --lowering-options=disallowPackedArrays` → pulizia S8l (via le righe
  `hw.hierpath` e i simboli interni ` sym @nome`, che servono a firtool solo per i nomi nel Verilog; se un nome tolto
  è ancora usato la conversione si ferma) → `circt-opt --hw-flatten-modules` → `converti.py`. Con l'opzione esplicita `--ignora-annotazioni-sconosciute` firtool riceve anche
  `--disable-annotation-unknown` (come fa rocket-chip; S8d) e il rapporto conta le annotazioni per classe; il Verilog
  per Verilator si fa con le stesse opzioni. Il banco legge i nomi finali del Verilog di firtool (parole riservate
  rinominate, `hw.verilogName` da `firtool --ir-verilog`, S8g); un nome ambiguo ferma il confronto (H5).

Mappa principale: `seq.firreg` → `reg` (con reset sincrono → `mux` sul `next`; `preset` → INIZIALE; con reset
asincrono `r`, valore `v` → `next = mux(r, v, d)` e ogni lettura = `mux(r, v, reg)`, S8c-bis);
`hw.aggregate_constant` (array piatto di interi) → elementi `const` (primo campo = elemento più alto, S8e);
`seq.firmem.read_port` che non serve a nessuno stato né uscita → scartata e contata (S8f);
`seq.firmem` e array-registri → `mem` (letture `memr`, scritture `memw`, maschere per corsia ricomposte in una sola
scrittura M1; latenza di lettura L ≥ 1 → L registri `interno`; più `write_port` con `port_order` → `memw`
nell'ordine del modulo `_ext` di firtool, dall'ultima alla prima nel testo, così vince la prima del testo come nel
Verilog di firtool; le corsie con maschera 0 prendono il valore delle
porte precedenti allo stesso indirizzo, S8i-bis); `comb.*` → tabella sopra; reti `llhd.net` con un
assegnamento continuo per elemento → valori diretti (Q1).

## 5. Fuori dal supporto v0 (la conversione si ferma con un errore, mai un risultato sbagliato in silenzio)

Più di un clock, clock generati o usati come dati; reset asincrono che non è direttamente una porta di ingresso di
1 bit attiva alta (attivo basso, logica o registro sul reset) o con valore di reset non costante, e reset asincrono
su un array-registro (S8c-bis); tabelle costanti non piatte o con campi non previsti (S8e); porte `inout`; latch e processi che CIRCT non
trasforma in registri; anelli combinatori; `==?`/`!=?` (predicati 12, 13); memorie con più porte che scrivono e
`writeUnderWrite` diverso da `port_order`, con porte che scrivono con valori di clock diversi nel modulo prima
dell'appiattimento, con una `read_write_port` insieme ad altre porte che scrivono (blocchi `always` separati nel
Verilog di firtool: ordine non definito), o con più porte che scrivono fuori dalla strada FIRRTL (S8i-bis); latenza di scrittura diversa da 1; memorie con contenuto iniziale da file (`$readmemh`, `MemoryFileInlineAnnotation`: il convertitore `converti.py` si ferma ancora; le leggerà il traduttore di `traduttore-radice/front/`, §6, con l'ultimo innesto di `memory-images`: oggi si ferma anche lui);
memorie senza nome; reti con elementi senza assegnamento, assegnati due volte o con indice variabile;
valore iniziale nella dichiarazione di una porta, di una variabile di interface, di un array o di una struct
(circt-verilog 1.165 lo perde, Q2d); variabile statica locale di un blocco procedurale o di una funzione/task con
valore iniziale, o che non è scritta tutta come prima istruzione del suo blocco (circt-verilog non la tiene come
stato, Q2e) o nominata con un nome gerarchico fuori dal suo blocco; ciclo `for`/`while` in un processo che arriva
al passo `llhd-deseq` di CIRCT (Q4); operando con segno esteso in un'espressione senza segno, per esempio
`$signed(a4) + b8` (circt-verilog 1.165 lo estende con il segno, lo standard IEEE 1800 §11.8.1 e Verilator con zeri,
MISURATO): ogni `EXTEND` (estensione con zeri) con un figlio con segno nell'albero di Verilator subito dopo
V3Width (variabili, `$signed`, letterali e parametri con segno: nell'albero finale le costanti sono già piegate);
ogni `moore.sext` del testo appena importato, prima di `cse`, deve stare nella stessa riga e colonna di un
`EXTENDS` di Verilator, e nessun `moore.zext` dove Verilator fa solo `EXTENDS`; connessione di porta di un
sottomodulo in cui la parte che dà il valore ha il segno e la larghezza è diversa (circt-verilog estende un'uscita
con segno con zeri, MISURATO) (Q2g); funzione statica il cui valore di ritorno non è scritto tutto su ogni strada
(per lo standard tiene il valore della chiamata prima, circt-verilog rende 0, MISURATO; Q2e-ter); funzione con
argomenti `output`, `inout` o `ref` (circt-verilog non ricopia un argomento non scritto, MISURATO; Q2e-quater); scrittura in un pezzo
di un vettore con indice variabile che può uscire dal vettore (standard: nessuna scrittura; circt-verilog: ultimo bit;
Verilator: indice troncato; MISURATO; H6-bis); variabile scritta con `=` in un blocco con fronte e nominata in un altro
blocco con fronte (ordine dei blocchi non definito, IEEE 1800 §4.7; Q5); design che Verilator non legge; qualsiasi operazione non riconosciuta (J2).
Memorie con un punto nel nome (Verilog: dentro un blocco `generate` o con nome, anche in un'istanza più sopra, o
identificatore con escape): il nome non arriverebbe uguale al confronto, la conversione si ferma (rapporto 16); i
registri dentro blocchi `generate` si fermano al banco (nome che manca in Verilator, H5).

Limiti noti dichiarati:
- Sulla strada firtool non esiste `preset` (firtool 1.165 non conosce `PresetAnnotation`, MISURATO): i registri senza
  reset partono da 0 in FNX-IR e da X in Verilog (confronto libero su quei bit, decisione P1).
- Valori iniziali nelle dichiarazioni (Q2d): circt-verilog 1.165 li tiene solo per le variabili semplici (intero
  o enum) nel corpo di un modulo (MISURATO). Il convertitore legge l'albero di Verilator (`--json-only`,
  sul testo già passato dal preprocessore di circt-verilog, `circt-verilog -E`, Q2f) e ferma la conversione per ogni
  altro valore iniziale dichiarato (la versione di `` `begin_keywords `` dei file, che `-E` toglie, va a Verilator con
  `--default-language`; si può solo se ogni file comincia con la stessa direttiva: una direttiva su una parte di un
  file o solo su alcuni file ferma la conversione, falso errore dichiarato, Q2f-bis; una direttiva dentro un file
  incluso non è letta: se cambia le parole chiave, Verilator o circt-verilog si fermano con un errore di sintassi,
  nessun risultato sbagliato trovato dai revisori) (porte, interface, array, struct).
  Il design deve quindi passare anche da Verilator.
- Variabili statiche locali (Q2e): circt-verilog 1.165 non le tiene come stato tra due attivazioni di un blocco
  `always` o di una funzione (MISURATO, revisore giro 5). Sono permesse solo senza valore iniziale e scritte tutte
  dalla prima istruzione del blocco che le nomina, senza leggerle (forma comune delle funzioni Verilog-2001: il
  valore vecchio non serve mai). Altrimenti la conversione si ferma; una forma sicura ma diversa (per esempio
  scritta in tutti i rami di un `if`) dà un falso errore: rimedio `automatic` o un assegnamento all'inizio.
  Il corpo `begin ... end` delle funzioni Verilog-2001 è guardato dentro (Q2e-bis).
- Cicli nei processi (Q4): il passo `llhd-deseq` di CIRCT 1.165 sostituisce con una costante il valore calcolato da
  un ciclo `for`/`while` dentro un blocco `always` con clock (o una funzione chiamata da lì) (MISURATO, revisore giro
  6). Il convertitore legge il testo che entra in quel passo (`--mlir-print-ir-before=llhd-deseq`, sia in
  circt-verilog sia nel `circt-opt` che lo ripassa, Q2f) e si ferma se un processo ha un ciclo. I cicli nei blocchi combinatori si fermavano già (J2). I cicli che CIRCT toglie prima (per
  esempio in un ramo spento, `if (0)`) passano; un `initial` che riempie una memoria con un ciclo si ferma. Sulla strada FIRRTL non ci sono cicli. Piano B in
  `fase1/gstack/12-plan-eng-review-test-memorie.md` (Q4).
- Valori X del Verilog (`'bx`, `full_case`, letture fuori misura): CIRCT sceglie un valore; FNX-IR segue CIRCT. Il
  confronto con Verilator è stretto sui bit che i due Verilator (x-assign 0 e 1) danno uguali (P1). Un bit X che
  Verilator risolve sempre allo stesso valore (per esempio una lettura fuori misura) resta stretto: se CIRCT sceglie un
  altro valore il confronto si ferma (falso allarme); se CIRCT sceglie lo stesso valore di Verilator il confronto passa.
  In quel caso il valore è uguale a Verilator (l'obiettivo della fase 1) ma può essere diverso da quello che chiede lo
  standard: una selezione `a[n +: 4]` o `a[n -: 4]` in parte fuori dal vettore dà per IEEE 1800 §11.5.1 i bit dentro
  e X per gli altri. Se CIRCT e Verilator danno lo stesso valore il confronto passa; altrimenti si ferma. Su
  `input [7:0] a` (revisori esterni giri 27 e 28, MISURATO, n variabile o costante passata da un filo
  `wire [W-1:0] n = K`): con indice di 3 bit passano tutti i casi `+:` e `-:`; con indice di 4 bit passano `+:` in parte fuori (n = 5..7) e `-:` in parte fuori sopra
  (n = 8..10), si fermano `-:` in parte fuori sotto (n = 0..2) e le selezioni tutte fuori. Nessun valore diverso da
  Verilator è accettato. Con n numero scritto o `localparam`, ogni selezione in parte o tutta fuori si ferma già
  nella conversione (circt-verilog: errore `-Wrange-oob`, MISURATO giro 28). Limite dichiarato: FNX-IR segue CIRCT, il riferimento del progetto è Verilator.

## 6. Memorie con un contenuto iniziale (`fnxir 100`)

Un circuito in cui almeno una memoria non parte da 0 si scrive con `fnxir 100`: è la versione 0 con le righe qui sotto. **Senza
immagini la versione resta 0 e il testo è lo stesso di prima, carattere per carattere.** Chi legge solo la versione 0 rifiuta il
numero 100, quindi si ferma invece di partire con la memoria a 0. (`fnxir 102` è lo stesso per la versione 2, `FNX-IR-v2.md`.)

Le righe stanno dopo le dichiarazioni e prima delle operazioni, per ogni memoria con immagine:

```
image %MEM loadable|fixed hex|bin|- LSB START|- END|- SHA256|- PERCORSO|-
words %MEM INDICE v0 v1 ... v15
```

- `loadable`: il contenuto si può cambiare senza rifare la traduzione. Vale solo se viene da una sola `$readmemh`/`$readmemb` eseguita
  sempre, o se la memoria parte tutta a 0, **e** se nessun valore del circuito è stato calcolato da quel contenuto. In ogni altro caso
  è `fixed`: il circuito è giusto con il suo contenuto, e un'immagine nuova si rifiuta. È `fixed` anche una memoria il cui file riempie
  pure un'altra memoria che non si può cambiare, o che non è rimasta una memoria: cambierebbe una sola delle due, senza che si veda.
- `LSB` è l'indirizzo più basso della memoria nel sorgente; `START` ed `END` sono quelli della chiamata (`END` è `-` se non c'è). Servono
  a leggere un altro file con le stesse regole. Senza un file nel sorgente il formato e `START` sono `-`: il formato lo dice chi carica.
- `PERCORSO`: assoluto (se nel sorgente lo stesso file ha due nomi, per un collegamento, vale per tutti il primo), con gli spazi e i caratteri speciali scritti `%20` e simili; `SHA256`: l'impronta del file. `-` se non c'è un file.
- `words`: valori in esadecimale, sempre 16 per riga (0 oltre la fine della memoria), `INDICE` multiplo di 16 e contato da 0 (la voce 0 è quella
  all'indirizzo `LSB`). Le righe tutte a 0 non si scrivono. Il lettore è stretto: righe in ordine, una volta sola, valori nella larghezza.

**Per chi usa il codice.** `leggi_testo(testo)` rifiuta 100: chi conosce le immagini scrive `leggi_testo(testo, images=True)`. Sull'oggetto
`Fnx` le immagini stanno in `f.images`; se ce n'è una, `f.mems` è un errore, così un passo che non le conosce si ferma da solo.
`f.take_images()` dà il circuito senza contenuti e, a parte, i contenuti; `f.with_images(...)` li rimette.

**Un'immagine data da fuori** (`load_image`), prima del ciclo 0: la memoria prende **solo** il contenuto del file nuovo, e vale 0
dove il file non dice niente. È quello che fa Verilator rilanciato con quel file al posto del primo. Un caso diverso: se un `initial`
scrive zeri in una memoria che si riempie solo da fuori, qui vince il file, perché entra dopo gli `initial`. E se lo stesso file riempie due
memorie `loadable`, cambia solo quella nominata, con un avviso: chi vuole cambiarle tutte e due le nomina tutte e due.

**Come si legge un file** (`images.read_file`): come Verilator 5.054, tranne che un file che manca e le cifre `x` e `z` fermano. Un file corto
e una parola più larga della memoria passano, con un avviso. Uguale a Verilator su 4.000 file a caso e 23 casi strani
(`lab/rtl-fpga/memory-images/proofs/prove_reader.py`).
