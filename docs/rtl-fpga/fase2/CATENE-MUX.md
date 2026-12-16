# Piano T6, passo 1: catene di mux riordinate ad albero (Rocket a 64 core) (16/12/2026)

## Stato (16/12, dopo il giro 2): il passo NON serve, non si fa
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
   accesa.
5. Misure: catene trovate (quante, lunghezza massima) e cammino più lungo prima/dopo sui Rocket piccolo, grande, 32 e
   64 core; VCPL prima/dopo sui Rocket piccolo e grande (F = 1) e sul 64 core con F = 1 e F = 8.

## 4. Rischi e catena (tutte a 0 €)
- Il VCPL del 64 core non scende abbastanza perché c'è un'altra catena (non di mux): si misura il nuovo cammino più
  lungo e si guarda cosa c'è; B: lo stesso riordino per le catene di `or`/`and` non associative già bilanciate
  (C5a le fa dopo la legalizzazione); C: tabelle di costanti trasformate in una memoria di sola lettura (ROM nel core,
  una lettura `LLD`) quando tutte le condizioni sono `eq(sel, costante)` sullo stesso `sel`.
- Più operazioni: sul 64 core con N_MIN = 8, 47.587 `or` (1.517.711 -> 1.565.298, +3,1%); le istruzioni dopo la
  legalizzazione cambiano da −1,6% a +1,7% per pezzo (MISURATO dal revisore).
- Memoria: il FNX-IR trasformato vivo insieme all'originale porta il 64 core da 1.238 a 2.729 MiB (MISURATO dal
  revisore). `compila_fpga` usa il FNX-IR trasformato e non tiene riferimenti all'originale; il picco si misura nella
  prova 5; se sale oltre 7 GB, B: trasformare alla lettura e tenere solo il trasformato (i nomi di registri, memorie,
  uscite non cambiano, quindi le prove possono confrontare per nome con l'interprete sul trasformato e, una volta,
  trasformato contro originale). La riduzione della memoria è il passo 2 di T6.

## 5. Stima (da senior, STIMATO)
Passo e prove 1,5 h; guasti 0,5 h; misure (64 core: 45 min a corsa) 1,5 h di macchina; revisioni 1,5 h. Circa 5 h.
