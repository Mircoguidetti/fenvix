# Piano T6, passo 1: catene di mux riordinate ad albero (Rocket a 64 core) (16/12/2026)

## Risultati (17/12): fatto; il 64 core scende da 4.193 a 3.394 (MISURATO, `risultati/catene-mux.txt`)
- **Codice:** `compilatore/catene_mux.py`; `compila_fpga.prepara` (catene, legalizzazione, C5a) e `catene=` in
  `compila_fpga` (di serie acceso); impronta della divisione in `dividi_fpga` (S5); `mgen.py --senza-catene`,
  `analisi/fpga_lenta.py --senza-catene`; `modello/prova_rocket_cpp.py`, `prova_pico_cpp.py`,
  `confronto_verilator.py` passano da `prepara`. Restano su `legalizza` senza catene, perché misurano la
  legalizzazione del FNX-IR dato: `costo.py`, `conta_legalizza.py`, `analisi/misura_bilancia.py`, `misura_cammino.py`,
  `misura_lut.py`, `misura_limite_rete.py`, `misura_divisione.py` (e `misura_bilancia_k.py` con `--senza-catene`), i
  test di `legalizza`, `compila` e `costo`. Chi chiama `compila_fpga` senza `catene=` (per esempio `analisi/misura_fra_fpga.py`)
  ora ha le catene accese: rifatto, non ridà più i numeri di `risultati/fra-fpga.txt` (che sono "prima").
- **Prove (MISURATO):** `test_catene_mux.py`: catene isolate da 1 a 300 con profondità al più ceil(log2 n) + 1,
  stesso oggetto senza catene, deterministica; 600 circuiti a caso (4.639 catene, 47.899 mux) uguali
  all'originale a ogni ciclo. `test_compila_fpga.py`: 300 circuiti di prima, divisione sbagliata fermata, F = 1
  cammino 40 -> 15, 60 circuiti con catene a F 2/4/8 uguali all'interprete sul FNX-IR originale, 102 casi della fase
  1 con F 2/4/8 uguali (3 non stanno nei registri, come prima). `test_guasti_fpga.py`: 35 guasti presi su 35 (12
  nuovi). Rocket grande: interprete trasformato uguale all'originale per 1.000 cicli. Modello C++
  (`prova_rocket_cpp`, 2.000 cicli, stato per nome uguale all'interprete a ogni ciclo): Rocket piccolo F 1, grande F
  1, 2 e 8.
- **Misure (MISURATO, `mgen.py` con e senza catene):** Rocket piccolo VCPL 1.531 -> 1.232 (−19,5%; cammino 83 -> 66
  istruzioni; k 32 -> 64); Rocket grande 1.847 -> 1.465 (−20,7%; cammino 118 -> 81; k 64 -> 128). Istruzioni dopo la
  legalizzazione +0,5% (piccolo) e +0,8% (grande).
- **64 core, F = 8, k 256 per FPGA:** VCPL 4.193 -> **3.394** (−19%). La FPGA lenta (quella con `mem/srams/mem`, ora
  la 3) ha cammino 104 invece di 273 e VCPL 3.394; le altre sette 2.521-2.734 (prima 2.613-2.683), cammino 93 (114
  sulla FPGA 6; prima 125). Compilazione 2.004 s.
- **Vicino all'obiettivo, non ancora lì.** La stima era circa 2.700: sette FPGA su otto ci sono già. La FPGA della
  memoria grande resta a 3.394, ma ora non per il cammino (104; la FPGA 6 ha 114 e VCPL 2.734) né per il carico (core più
  carico 1.268 istruzioni contro 1.226-1.292): il limite è altrove. Per arrivare a circa 2.700 (−20% ancora sul 64
  core) il passo dopo è capire cosa ferma quella FPGA (attese sulle letture della memoria da 524.288 bit o sugli
  invii verso i core che la leggono) con lo stesso metodo di oggi: `fpga_lenta.py` sui tempi dei core di quella FPGA.
  È analisi gratis, si fa subito.

## Stato (17/12): il passo SERVE, si fa (decisione *di Claude, da rivedere*, dopo plan-eng-review e revisore esterno)
- **Dato nuovo (MISURATO, 17/12, `analisi/fpga_lenta.py --cammino` e `analisi/catene_mux_misura.py`, uscita in
  `risultati/fpga-lenta.txt`; FNX-IR del 64 core dopo C0, `/tmp/c0/64/rocket.fnx`, sha cc58e7341675cf68):** a F = 8,
  k 256 per FPGA, il VCPL è 4.193 solo per la FPGA 2; le altre sette 2.613-2.683. Il cammino critico della FPGA 2 è
  di 273 istruzioni, di cui 262 `MUX`; le altre hanno 125. Il core più carico ha 1.246 istruzioni sulla FPGA 2 e
  1.251-1.296 sulle altre: la FPGA 2 non ha più lavoro, ha un cammino più lungo.
- La catena nel FNX-IR: la più lunga è di **259 `mux` da 64 bit** (fino a 261 contando 2 passi nel secondo
  argomento), continua nel terzo argomento (258 passi su 260), condizioni `eq` (259 su 261), ogni mux intermedio
  letto una sola volta contando anche `next`, uscite e scritture. È la forma di §1. Catene nel secondo argomento:
  al più 14. (Il numero "catene >= 8" stampato dal programma conta ogni mux che ha sotto di sé almeno 7 mux della
  catena, non le catene distinte.)
- Perché il giro 2 aveva concluso "non serve": guardava il cammino più lungo del FNX-IR intero (269, di cui 261
  `or` e solo 2 `mux`) e la catena più lunga (259) come "nessuna catena da 512 in su". Le `or` le bilancia C5a dopo
  la legalizzazione, i `mux` no: sulla FPGA che riceve la catena di 259 resta lei il cammino. Quella conclusione era
  giusta per la catena di 8.191 (tolta da C0), non per questa.
- **Effetto atteso (STIMATO):** con la catena ad albero (profondità circa log2(259) + 2 = 11) il cammino della FPGA 2
  scende verso quello delle altre (125) e il suo VCPL verso 2.600-2.700, quindi il 64 core a F = 8 da 4.193 a circa
  2.700 (−35%). Il motivo: sulle altre sette FPGA, con cammino 125 e carico simile, il VCPL è 2.613-2.683. Lo misura
  la prova 5. Per lr10 la stessa forma (tabelle lette con `case`) è probabile: si misura con lo stesso programma
  quando lr10 è convertito.
- Altri dati del 17/12 (MISURATO dai due revisori): sul 64 core dopo C0, con N_MIN = 8, 1.460 catene distinte con
  33.545 `mux` (1.139 da 8-31, 320 da 32-63, una da 259); `or` in più circa 32.085 (+2,2% su 1.470.854). La catena
  da 259 ha condizioni `eq(sel, costante)` sullo stesso selettore, 259 dati `concat` (non costanti), `r` = 0. A 32
  core la più lunga è 131 = 4·32 + 3 (a 64 core 259 = 4·64 + 3): cresce con i core. Pico: 6 catene da almeno 8
  (la più lunga 48); Rocket piccolo 12 (24); Rocket grande 24 (62).
- Il resto del piano qui sotto (§1-§5) resta com'era, con le correzioni del 17/12 segnate "(17/12)": regola "nessuna
  catena → stesso FNX-IR" e contratto di `divisione=` (S5), prova F > 1 con catene vere (prova 4), misure della
  prova 5 (niente F = 1 sul 64 core, VCPL di tutte e otto le FPGA), numeri del §4 rifatti dopo C0, riserva C.

## Stato (16/12, dopo il giro 2, SUPERATO dallo stato del 17/12 qui sopra): il passo NON serve, non si fa
Il revisore esterno del giro 2 ha provato (CRITICO) che il FNX-IR del 64 core usato qui
(`/tmp/misura_core/64/rocket.fnx`, del 15/12) è di **prima del convertitore C0** (16/12, commit c4fe45b, che legge
gli array ad albero). Riconvertito con il `converti.py` di oggi (`/tmp/c0/64/rocket.fnx`, sha cc58e7341675cf68,
rifatto da Claude e uguale a quello del revisore): 1.470.854 operazioni, **cammino più lungo 269** (2 `mux`), nessuna
catena da 512 in su (la più lunga 259); a 32 core il cammino scende da 4.115 a 209 (MISURATO dal revisore). La catena
era un prodotto del convertitore vecchio, già tolto da C0. Il piano resta qui come storia (decisione *di Claude, da
rivedere*: non scritto, non serve); le misure del 64 core in FRA-FPGA.md §7 si rifanno sul FNX-IR di oggi (T6). Errore
di processo: il file non era stato controllato contro la versione del convertitore; da ora ogni FNX-IR usato in una
misura porta lo sha e la versione di `converti.py` con cui è fatto.

## Cosa ha verificato / cosa NON ha verificato (testo del giro 1, superato dallo stato qui sopra)
- **Verificato (MISURATO, 16/12, programmi scratch in `/tmp/t6/`: `fpga7.py`, `pezzo.py`, `cammino.py`, `catena.py`):**
  il Rocket a 64 core diviso in 8 FPGA (FRA-FPGA.md §7) ha VCPL 115.982 solo per la FPGA 7 (le altre 30.138-31.811).
  Compilata da sola a k = 256, la FPGA 7 dà VCPL 115.980, ma il suo core più lungo ha solo 1.597 istruzioni (mediana
  1.168): i core aspettano. Il cammino più lungo del suo FNX-IR è di 8.211 operazioni, 8.195 delle quali `mux`; le
  altre FPGA hanno cammini di circa 2.180. **La catena è nel chip, non in T7:** il FNX-IR intero del 64 core ha un
  cammino di 8.210 operazioni (8.194 `mux`), che finisce nella memoria `ldut/cbus/buffer/nodeIn_d_q/ram`; a 32 core
  è di 4.115 (4.099 `mux`): cresce con i core. La catena vera (terzo argomento, uso unico, stessa larghezza) è di
  8.191 mux a 64 core (gli altri 3 mux del cammino ne stanno fuori) e di 4.096 a 32 core: 4.095 `mux 64 (eq 1, const
  64, mux 64)` più l'ultimo con condizione `extract`; stesso selettore, `r` costante (MISURATO dai revisori del giro 1).
  Nel 64 core ci sono 1.634 catene di almeno 8 mux: 3 da 512 in su (8.191, 2.047, 2.047), 5 fra 64 e 511; il cammino
  di circa 2.180 delle altre FPGA è una catena da 2.047 (MISURATO dal revisore della plan-eng-review). È una tabella letta con un
  confronto per voce (un `case` con costanti), scritta come catena di priorità.
- **Ne segue (STIMATO, da verificare nel passo):** il VCPL del 64 core con F = 1 è anch'esso intorno a 116.000 (la
  catena sta tutta in una FPGA comunque): il limite non è la divisione fra FPGA ma questa catena. Con L = 14 cicli
  per salto fra core e un mux per istruzione, 8.194 mux in fila danno da soli decine di migliaia di cicli.
- **Verificato (MISURATO dal revisore della plan-eng-review, giro 1, con una trasformazione di prova in
  `/tmp/rev_t6/`, poi legalizzazione, C5a e compilazione a k = 256):** FPGA 7 VCPL 115.980 -> 2.437, FPGA 0 30.190 ->
  2.686; dopo, il limite è il carico dei core (1.241-1.330 istruzioni il più lungo) e il cammino del FNX-IR è di 269
  operazioni (261 `or`, che C5a bilancia dopo la legalizzazione). La regola di §1 è esatta anche con più condizioni
  vere insieme: tutte le combinazioni per catene da 1 a 11, 0 differenze (due revisori).
- **NON verificato:** il VCPL col passo vero (lo misura il passo).

## 1. Cosa fa
Un passo nuovo sul FNX-IR, `compilatore/catene_mux.py`, prima della legalizzazione (F = 1) e prima di `anticipa`
(F > 1): trova le catene di priorità `m_1 = mux(c_1, d_1, m_2)`, `m_2 = mux(c_2, d_2, m_3)`, ..., `m_n = mux(c_n,
d_n, r)` in cui ogni `m_i` interno ha **una sola lettura** in tutto il FNX-IR (letture contate per argomento, non per
nodo lettore: `mux(c, m, m)` o `mux(m, d, m)` sono due letture e chiudono la catena; contate anche `next`, `memw`,
`out`), ed è il terzo argomento del mux sopra, e le riscrive come albero bilanciato con la stessa
semantica esatta (il primo `c_i` vero sceglie `d_i`, se nessuno è vero `r`):
- foglia i: (`q_i = c_i`, `v_i = d_i`); unione di due segmenti A (prima) e B (dopo): `q = or(q_A, q_B)`,
  `v = mux(q_A, v_A, v_B)`; radice: `mux(q, v, r)`.
- profondità circa log2(n) + 2 invece di n (n = 8.191: 15 invece di 8.191, MISURATO dal revisore esterno);
  operazioni in più: n − 1 `or` da 1 bit (e lo stesso numero di `mux`).
- solo catene lunghe almeno `N_MIN` = 8 (sotto non conviene: la legalizzazione e C5a già lavorano bene); il valore è
  *deciso da Claude, da rivedere* e si misura.
È un passo nostro sul nostro formato (FNX-IR): nessuno strumento esterno cambia. La semantica di `mux` è quella del
contratto FNX-IR (`a[1] if a[0] else a[2]`, `ops.py`); la condizione è di 1 bit.

## 2. Le scelte
- **S1. Dove:** sul FNX-IR, non dopo la legalizzazione: lì un `mux 64` è già diventato 4 `MUX` da 16 bit e la
  catena è 4 catene parallele; sul FNX-IR è una sola, e così serve sia a F = 1 sia a F > 1. Oggi con F = 1
  `legalizza` è chiamato in più punti (`compila_fpga` con F = 1, `mgen.py:54`, `modello/prova_rocket_cpp.py:80`,
  `prova_pico_cpp.py`, `confronto_verilator.py:105`, e prove): si fa una sola funzione `compila_fpga.prepara(f,
  catene=True)` (catene, poi legalizzazione e C5a) e tutti quei punti passano da lì (si cercano con `grep -rn
  "legalizza.legalizza("` e si scrivono nel risultato). `compila_fpga` con F > 1 chiama `catene_mux` prima di
  `anticipa`. `catene=False` dà il compilatore di prima: `stesso_programma` in `test_compila_fpga.py` confronta
  `compila_fpga(f, 1, catene=False)` con `legalizza` + `bilancia` + `compila`, e in più controlla che con
  `catene=True` un circuito senza catene lunghe dia lo stesso programma.
- **S2. Uso unico:** un `m_i` letto anche da altro (registro, uscita, altra operazione) chiude la catena lì (resta
  un nodo, la catena sotto diventa una catena a parte): così nessun valore intermedio sparisce.
- **S3. Larghezze:** tutti i mux della catena hanno la stessa larghezza (lo vuole il contratto per `mux`); se no la
  catena si chiude.
- **S4. Ordine topologico:** il FNX-IR nuovo si scrive in ordine topologico come vuole il contratto (si ricostruisce
  con `fnx.Fnx` come fa `anticipa.py`), e si rilegge con `fnx.leggi_testo` per controllarlo.
- **S5 (17/12). Nessuna catena, stesso oggetto; divisione data da fuori.** Se non c'è nessuna catena da almeno
  `N_MIN`, `catene_mux` restituisce `f` così com'è, senza ricostruirlo (così `stesso_programma` con `catene=True`
  regge: la ricostruzione rinumera gli id, `anticipa.py:79-97`). `compila_fpga(..., divisione=D)` oggi vuole una
  `DivisioneFpga` fatta su `anticipa.anticipa(f)` (`compila_fpga.py:150-151`); con le catene accese gli id cambiano,
  quindi la regola diventa: `divisione=` va fatta su `anticipa(catene_mux(f))` (il docstring lo dice). Gli id sono
  contatori densi, quindi controllare che "esistano" non prenderebbe niente (rilievo del revisore, 17/12): la
  `DivisioneFpga` porta un'impronta (sha del testo FNX-IR) del FNX-IR su cui è fatta, e `compila_fpga` la confronta
  con quella di g1 = `anticipa(catene_mux(f))` (quello a tutte le letture, riga 159 di oggi), subito dopo averla
  ricevuta e prima della seconda divisione, anche nel ramo `callable`; anche `anticipa(..., solo=tagliate)` (riga 175)
  riceve `catene_mux(f)`, non `f`. Impronta = `sha256(g.testo())` (`Fnx.testo()` esiste; il testo porta gli id).
  `catene_mux` è deterministica (stesso ingresso, stesso testo d'uscita), e una prova lo controlla. Un caso di prova
  passa una divisione fatta su `anticipa(f)` con catene e deve dare errore; il guasto in `test_guasti_fpga` è
  "controllo dell'impronta tolto", che quel caso deve prendere.
- **S1, elenco aggiornato (17/12):** i punti che chiamano `legalizza.legalizza(` comprendono anche `costo.py`,
  `conta_legalizza.py`, `analisi/misura_cammino.py`, `analisi/misura_bilancia.py`, `misura_divisione.py`,
  `misura_lut.py`, `analisi/misura_limite_rete.py`, `sovrapposizione/ricorrenze.py`, i test `test_compila.py` e
  `test_legalizza.py` (`confronto_verilator.py` alla riga 122); si cercano con `grep -rln "legalizza("` (trova anche chi la
  importa direttamente) più `grep -rn "legalizza\.legalizza\b"` (trova gli alias, come `misura_bilancia_k.py:6`,
  che resta con `catene=False`); mancano anche `test_compila_fase1.py`, `test_costo.py`. I programmi di prova e
  di misura passano da `prepara`; quelli di analisi che misurano "prima" restano con `catene=False`. L'elenco vero
  si rifà con `grep` e si scrive nel risultato.

## 3. Prove (regola: nessuna prova senza un errore che prenderebbe)
1. `test_catene_mux.py`: circuiti a caso con catene di priorità (condizioni qualunque, non solo `eq` con costanti, così più condizioni sono vere insieme e l'ordine delle foglie
   conta; casi `mux(c, m, m)` e `mux(m, d, m)`;
   catene lunghe 1-300; mux intermedi letti anche fuori; larghezze diverse; catene annidate nei dati), il FNX-IR
   trasformato nell'interprete della fase 1 uguale all'originale a ogni ciclo (uscite, registri, memorie); profondità
   misurata più bassa del vincolo 2·log2(n) + 3 su ogni catena trasformata.
2. I casi della fase 1 (`test_casi_fase1`) e i Rocket piccolo (2.000 cicli) e grande (1.000) con la trasformazione,
   uguali all'interprete sull'originale.
3. Guasti (`test_guasti_fpga.py`, sezione nuova): ordine delle foglie invertito; `mux(q_B, v_B, v_A)` al posto di
   `mux(q_A, ...)`; `and` al posto di `or`; mux intermedio letto fuori trattato come interno; radice senza `r`. Tutti
   devono essere presi; più "uso unico contato per nodo lettore" (con un circuito `mux(c, m, m)` nella prova 1).
4. Tutte le prove di oggi (compilatore, F FPGA, modello C++, T5 contro Verilator su PicoRV32) con la trasformazione
   accesa. (17/12) I circuiti a caso dei test del compilatore non hanno catene da almeno 8 (300 semi: la più lunga
   1, MISURATO dal revisore): si aggiungono a `test_compila_fpga` circuiti con catene lunghe (8-300) per F = 2, 4, 8,
   e si fa girare `prova_rocket_cpp --F 2` e `--F 8` sul Rocket grande (catene fino a 62), che confronta con
   l'interprete sul FNX-IR originale.
5. Misure: catene trovate (quante, lunghezza massima) e cammino più lungo prima/dopo sui Rocket piccolo, grande, 32 e
   64 core; VCPL prima/dopo sui Rocket piccolo e grande (F = 1) e sul 64 core con F = 8, per tutte e otto le FPGA
   (anche le altre hanno catene da 32-62 che cambiano). (17/12) Niente F = 1 sul 64 core: oggi KaHyPar si ferma per
   memoria (`risultati/fra-fpga.txt`, FRA-FPGA.md §8); se serve un confronto, F = 1 con k 128 o 64.

## 4. Rischi e catena (tutte a 0 €)
- Il VCPL del 64 core non scende abbastanza perché c'è un'altra catena (non di mux): si misura il nuovo cammino più
  lungo e si guarda cosa c'è; B: lo stesso riordino per le catene di `or`/`and` non associative già bilanciate
  (C5a le fa dopo la legalizzazione); C: tabelle di costanti trasformate in una memoria di sola lettura (ROM nel core,
  una lettura `LLD`) quando tutte le condizioni sono `eq(sel, costante)` sullo stesso `sel` e i dati sono costanti.
  (17/12) La catena da 259 del 64 core ha dati `concat`, non costanti: C non si applica a lei così com'è; per lei la
  riserva è B, oppure una memoria scritta con i dati a ogni ciclo (più lavoro, si valuta solo se l'albero non basta).
- Più operazioni: (17/12, dopo C0) sul 64 core con N_MIN = 8 circa 32.085 `or` in più su 1.470.854 (+2,2%, MISURATO
  dal revisore esterno). Il numero di prima, 47.587 su 1.517.711 (+3,1%), era sul FNX-IR di prima di C0 (SUPERATO);
  così pure "istruzioni dopo la legalizzazione da −1,6% a +1,7% per pezzo", che si rimisura nella prova 5.
- Memoria: il FNX-IR trasformato vivo insieme all'originale porta il 64 core da 1.238 a 2.729 MiB (MISURATO dal
  revisore, prima di C0: SUPERATO, si rimisura). (17/12) A F = 8 il picco di oggi è 5.795 MiB; con il trasformato
  vivo durante KaHyPar e l'originale tenuto dal chiamante si arriva a circa 7 GB (STIMATO), vicino alla soglia: il
  programma di misura della prova 5 non tiene l'originale (legge, trasforma, butta). `compila_fpga` usa il FNX-IR trasformato e non tiene riferimenti all'originale; il picco si misura nella
  prova 5; se sale oltre 7 GB, B: trasformare alla lettura e tenere solo il trasformato (i nomi di registri, memorie,
  uscite non cambiano, quindi le prove possono confrontare per nome con l'interprete sul trasformato e, una volta,
  trasformato contro originale). La riduzione della memoria è il passo 2 di T6.

## 5. Stima (da senior, STIMATO)
Passo e prove 1,5 h; guasti 0,5 h; misure (64 core: 45 min a corsa) 1,5 h di macchina; revisioni 1,5 h. Circa 5 h.
