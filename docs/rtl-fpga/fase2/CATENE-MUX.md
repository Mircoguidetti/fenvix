# Piano T6, passo 1: catene di mux riordinate ad albero (Rocket a 64 core) (16/12/2026)

## Cosa ha verificato / cosa NON ha verificato
- **Verificato (MISURATO, 16/12, programmi scratch in `/tmp/t6/`: `fpga7.py`, `pezzo.py`, `cammino.py`, `catena.py`):**
  il Rocket a 64 core diviso in 8 FPGA (FRA-FPGA.md §7) ha VCPL 115.982 solo per la FPGA 7 (le altre 30.138-31.811).
  Compilata da sola a k = 256, la FPGA 7 dà VCPL 115.980, ma il suo core più lungo ha solo 1.597 istruzioni (mediana
  1.168): i core aspettano. Il cammino più lungo del suo FNX-IR è di 8.211 operazioni, 8.195 delle quali `mux`; le
  altre FPGA hanno cammini di circa 2.180. **La catena è nel chip, non in T7:** il FNX-IR intero del 64 core ha un
  cammino di 8.210 operazioni (8.194 `mux`), che finisce nella memoria `ldut/cbus/buffer/nodeIn_d_q/ram`; a 32 core
  è di 4.115 (4.099 `mux`): cresce con i core. Forma (32 core): 4.096 `mux 64 (eq 1, const 64, mux 64)` in fila, la
  catena continua sempre dal terzo argomento, ogni mux intermedio è letto una volta sola. È una tabella letta con un
  confronto per voce (un `case` con costanti), scritta come catena di priorità.
- **Ne segue (STIMATO, da verificare nel passo):** il VCPL del 64 core con F = 1 è anch'esso intorno a 116.000 (la
  catena sta tutta in una FPGA comunque): il limite non è la divisione fra FPGA ma questa catena. Con L = 14 cicli
  per salto fra core e un mux per istruzione, 8.194 mux in fila danno da soli decine di migliaia di cicli.
- **NON verificato:** quante altre catene simili ci sono nei chip delle prove (lo misura il passo); di quanto scende il
  VCPL (lo misura il passo).

## 1. Cosa fa
Un passo nuovo sul FNX-IR, `compilatore/catene_mux.py`, prima della legalizzazione (F = 1) e prima di `anticipa`
(F > 1): trova le catene di priorità `m_1 = mux(c_1, d_1, m_2)`, `m_2 = mux(c_2, d_2, m_3)`, ..., `m_n = mux(c_n,
d_n, r)` in cui ogni `m_i` interno è letto solo dal mux sopra, e le riscrive come albero bilanciato con la stessa
semantica esatta (il primo `c_i` vero sceglie `d_i`, se nessuno è vero `r`):
- foglia i: (`q_i = c_i`, `v_i = d_i`); unione di due segmenti A (prima) e B (dopo): `q = or(q_A, q_B)`,
  `v = mux(q_A, v_A, v_B)`; radice: `mux(q, v, r)`.
- profondità circa 2·log2(n) + 1 invece di n (n = 8.194: circa 27 invece di 8.194); operazioni in più: n − 1 `or`
  da 1 bit (e lo stesso numero di `mux`).
- solo catene lunghe almeno `N_MIN` = 8 (sotto non conviene: la legalizzazione e C5a già lavorano bene); il valore è
  *deciso da Claude, da rivedere* e si misura.
È un passo nostro sul nostro formato (FNX-IR): nessuno strumento esterno cambia. La semantica di `mux` è quella del
contratto FNX-IR (`a[1] if a[0] else a[2]`, `ops.py`); la condizione è di 1 bit.

## 2. Le scelte
- **S1. Dove:** sul FNX-IR, non dopo la legalizzazione: lì un `mux 64` è già diventato 4 `MUX` da 16 bit e la
  catena è 4 catene parallele; sul FNX-IR è una sola, e così serve sia a F = 1 sia a F > 1. Si chiama da
  `compila_fpga` (sempre) e da `mgen.py` / le prove di oggi solo attraverso `compila_fpga` con F = 1, che oggi chiama
  `legalizza` diretto: lì si aggiunge la chiamata prima di `legalizza`. Opzione `catene=False` per avere il compilatore
  di prima (prove di confronto e misure prima/dopo).
- **S2. Uso unico:** un `m_i` letto anche da altro (registro, uscita, altra operazione) chiude la catena lì (resta
  un nodo, la catena sotto diventa una catena a parte): così nessun valore intermedio sparisce.
- **S3. Larghezze:** tutti i mux della catena hanno la stessa larghezza (lo vuole il contratto per `mux`); se no la
  catena si chiude.
- **S4. Ordine topologico:** il FNX-IR nuovo si scrive in ordine topologico come vuole il contratto (si ricostruisce
  con `fnx.Fnx` come fa `anticipa.py`), e si rilegge con `fnx.leggi_testo` per controllarlo.

## 3. Prove (regola: nessuna prova senza un errore che prenderebbe)
1. `test_catene_mux.py`: circuiti a caso con catene di priorità (condizioni qualunque, non solo `eq` con costanti;
   catene lunghe 1-300; mux intermedi letti anche fuori; larghezze diverse; catene annidate nei dati), il FNX-IR
   trasformato nell'interprete della fase 1 uguale all'originale a ogni ciclo (uscite, registri, memorie); profondità
   misurata più bassa del vincolo 2·log2(n) + 3 su ogni catena trasformata.
2. I casi della fase 1 (`test_casi_fase1`) e i Rocket piccolo (2.000 cicli) e grande (1.000) con la trasformazione,
   uguali all'interprete sull'originale.
3. Guasti (`test_guasti_fpga.py`, sezione nuova): ordine delle foglie invertito; `mux(q_B, v_B, v_A)` al posto di
   `mux(q_A, ...)`; `and` al posto di `or`; mux intermedio letto fuori trattato come interno; radice senza `r`. Tutti
   devono essere presi.
4. Tutte le prove di oggi (compilatore, F FPGA, modello C++, T5 contro Verilator su PicoRV32) con la trasformazione
   accesa.
5. Misure: catene trovate (quante, lunghezza massima) e cammino più lungo prima/dopo sui Rocket piccolo, grande, 32 e
   64 core; VCPL prima/dopo sui Rocket piccolo e grande (F = 1) e sul 64 core con F = 1 e F = 8.

## 4. Rischi e catena (tutte a 0 €)
- Il VCPL del 64 core non scende abbastanza perché c'è un'altra catena (non di mux): si misura il nuovo cammino più
  lungo e si guarda cosa c'è; B: lo stesso riordino per le catene di `or`/`and` non associative già bilanciate
  (C5a le fa dopo la legalizzazione); C: tabelle di costanti trasformate in una memoria di sola lettura (ROM nel core,
  una lettura `LLD`) quando tutte le condizioni sono `eq(sel, costante)` sullo stesso `sel`.
- Più operazioni (n − 1 `or`): sul 64 core circa 8.000 su 1.517.711 (0,5%, STIMATO).
- La memoria per il 64 core resta 6 GB (FRA-FPGA.md §7): il passo non la peggiora in modo misurabile; la riduzione è
  il passo 2 di T6.

## 5. Stima (da senior, STIMATO)
Passo e prove 1,5 h; guasti 0,5 h; misure (64 core: 45 min a corsa) 1,5 h di macchina; revisioni 1,5 h. Circa 5 h.
