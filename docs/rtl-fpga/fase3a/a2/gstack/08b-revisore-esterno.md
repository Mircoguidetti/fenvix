# A2, piano v8 e codice: revisore esterno 08b (21/12/2026)

Revisore esterno indipendente (un'altra istanza di Claude). Ho ricevuto solo i file e le 5 domande. Non ho letto
niente in `docs/rtl-fpga/fase3a/a2/gstack/` né nelle cartelle `/tmp` di altri revisori. I miei programmi di prova
stanno in `/tmp/a2-est8/` (fuori dal repo). Nel repo non ho cambiato niente tranne questo file.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (comandi eseguiti, uscite qui sotto):**
  - `impacchetta.py` su un FNX-IR mio con due bus, registri dichiarati in ordine sparso, un gruppo corto, un contatore
    largo in mezzo e letture strane: tutto uguale (struttura, 20×30 e 30×30 cicli con ingressi a caso). Poi su 400
    FNX-IR fatti a caso: 318 impacchettati, tutti uguali; 82 fermati da `ErroreA2` come vuole il piano;
  - `impacchetta.py` sul 64 core vero: 140 registri nuovi, e `uguali.py --solo-struttura` dice uguale;
  - `uguali.py`: 16 mutanti miei, diversi da quelli di `prova_impacchetta.py`, tutti presi. Poi 1.341 mutanti a caso
    sui 318 FNX-IR: quando la struttura passa (175 casi, tutti su nodi morti) la simulazione non trova mai differenze;
  - `misura.py` sul caso a mano: la divisione (a) tiene ogni pozzo nella sua FPGA, i registri nuovi vanno nella FPGA
    dei loro contatori, e a1/a2 danno la stessa divisione di a0; in (b) il seme arriva a KaHyPar e il k 80 riusa la
    divisione del k 96, identica. L'abbinamento dei registri `anticipa/<n>` per ordine l'ho provato su un FNX-IR mio
    con 10 letture da 4 memorie e una catena di mux;
  - conto a mano, con un programma mio, su `risultati/a2-misura/oggi-k96-a-a0.txt` (finito): t_x e margini uguali a
    quelli di `otto.py --matrice`, `otto.awk -v matrice=`, `righe.py` e `verdetto.py`;
  - stima "per caso": rifatta con un programma mio (numpy, 4 milioni di prove, un altro generatore di numeri a caso);
  - le prove del repo che ho lanciato: `prova_impacchetta.py` (caso a mano), `prova_righe.sh` e `prova_verdetto.sh`
    passano tutte; `risultati/a2-mutanti-verdetto.txt` dice 62 mutanti presi su 62.
- **NON verificato:**
  - `prova_otto.sh`: non l'ho lanciata, perché costruisce la piattaforma finta con Verilator su 4 core mentre la
    macchina fa la serie lunga. Il caso della matrice l'ho rifatto a mano sul file vero (domanda 4);
  - l'ordine delle letture anticipate sul 64 core vero, dopo `catene_mux`: l'ho dimostrato leggendo il codice e
    provato su un FNX-IR piccolo, non sul 64 core (aperto 1);
  - nessuna compilazione del 64 core: come chiesto, niente `misura.py`, `corse.sh` o `compila_fpga` sul 64 core.

## Domanda 1: `impacchetta.py` fa la trasformazione della sez. 2 senza cambiare il circuito?

**Sì. Non ho trovato un FNX-IR su cui sbaglia.**

- `t_imp.py`, il mio FNX-IR:
  - due bus (`p` con 20 contatori, `q` con 21 e un `count_3` da 2 bit);
  - registri contatori e normali dichiarati in ordine mescolato;
  - un `interno` normale;
  - un contatore letto due volte dallo stesso `xor`;
  - un indirizzo di `memr` fatto con `concat` di contatori di bus diversi;
  - un contatore che entra in una `memw` attraverso un `or`.

  Uscita:
  ```
  pacchi [('p/tl2axi4/count_pacco_0', 16), ('p/tl2axi4/count_pacco_1', 4), ('q/tl2axi4/count_pacco_0', 16), ('q/tl2axi4/count_pacco_1', 4)]
  q/count_4 -> ('q/tl2axi4/count_pacco_0', 3)  q/count_5 -> ('q/tl2axi4/count_pacco_0', 4)  q/count_20 -> ('q/tl2axi4/count_pacco_1', 3)
  struttura (176, 40, 4)
  simula 20x30 ok
  simulazione con ingressi a caso e contatori a caso: 30x30 uguali
  ```
  Dopo `count_2` viene `count_4` al bit 3: il contatore largo si salta, come dice la sez. 2.
- `fuzz.py`: 400 FNX-IR a caso, con 1-2 bus, da 1 a 40 contatori, il 10 % più larghi di 1 bit, `count` o `count_0`
  per l'indice 0, memorie, `memr`, `memw` e uscite. Ogni FNX-IR passa per `impacchetta`, poi per `struttura`, poi per 15
  cicli con reset e ingressi a caso, confrontando tutti i registri e le memorie. Risultato:
  `casi impacchettati e uguali ...: 318 ; fermati da ErroreA2: 82`. I casi fermati hanno un contatore come next
  diretto, come uscita o dentro una `memw`.
- 64 core vero:
  ```
  ldut/mbus/...: 2048 contatori da 1 bit in 128 registri (larghezze [16])
  ldut/sbus/...: 192 contatori da 1 bit in 12 registri (larghezze [16])
  lasciati come sono: 2 contatori più larghi di 1 bit
  registri: 78173 -> 76073; operazioni: 1470854 -> 1473234
  STRUTTURA UGUALE: 1548772 nodi vecchi abbinati, 2240 contatori in 140 registri nuovi
  ```
  Il conto torna: 78.173 − 2.240 + 140 = 76.073 registri; 2.240 `extract` + 140 `concat` = 2.380 operazioni in più.

## Domanda 2: `uguali.py` prende ogni trasformazione sbagliata?

**Sì, per tutto quello che cambia il comportamento ciclo per ciclo.** Resta fuori solo il nome del clock e del modulo
(BASSO 1).

- `t_mut.py`, 16 mutanti miei, tutti presi da `struttura`:
  - `extract` sul registro sbagliato (stesso bit, altro bus);
  - `extract` del gruppo corto spostato sul gruppo pieno;
  - `concat` ruotato di una posizione;
  - `sub` con gli argomenti scambiati;
  - `memr` sulla memoria sbagliata della stessa forma;
  - abilitazione di una `memw` presa da un'altra memoria;
  - una scrittura in più;
  - nome Verilog della memoria cambiato;
  - registro nuovo `interno`;
  - valore iniziale del contatore largo cambiato;
  - registro morto in più;
  - ingresso rinominato;
  - uscite in ordine diverso;
  - contatore tenuto anche come registro vecchio e letto da una foglia;
  - valore iniziale del gruppo corto sbagliato;
  - argomenti di un `concat` d'indirizzo invertiti.
- `fuzzmut.py`, mutanti a caso sui 318 FNX-IR buoni, fino a 6 per FNX-IR. Ogni mutante cambia una cosa: un
  argomento (con un valore della stessa larghezza), un intero, l'operazione, il next di un registro o un valore
  iniziale. Risultato: `mutanti presi dalla struttura 1145 ; passati 175 ; di questi diversi in simulazione 0`. Quando
  la struttura dice uguale, anche la simulazione dice uguale. Questo torna con il codice: `struttura` controlla che i
  nodi usati del nuovo siano una copia uno a uno di quelli del vecchio, partendo dalle radici, con le foglie
  (ingressi, registri, memorie, `extract` dei contatori) controllate una per una.

## Domanda 3: `misura.py` misura quello che dice il piano?

**Sì.** Le prove sono sul caso a mano (`caso()` di `prova_impacchetta.py`), passato a `misura.py` com'è attraverso
una spia (`harness.py`) che registra ogni divisione.

- **Divisione fissata (a) e padroni.** Il caso a mano, con la divisione di KaHyPar, ha i contatori in FPGA diverse,
  e `misura.py` si ferma come vuole il piano: `MISURA SI FERMA: x/tl2axi4/count_pacco_0: i suoi contatori stanno in
  FPGA diverse [4, 6, 7]`. Ho quindi messo i contatori nella FPGA 3 nel file della divisione di oggi (copia in
  `/tmp/a2-est8/div2/`). Poi ho confrontato oggi a0 con oggi a1 e con A2 a0, a1 e a2, per tutte e due le chiamate a
  `dividi_fpga`:
  - registri normali, memorie, uscite e letture anticipate stanno nella stessa FPGA;
  - in A2 cambiano solo i contatori, che spariscono, e i due registri nuovi, che vanno nella FPGA 3;
  - il contatore da 4 bit resta dov'era.
  Le parole: oggi 58 (53 di contatori), A2 13 (8 di contatori), con 2 registri nuovi.
- **Letture anticipate.** `catene_mux` rinumera tutti gli id seguendo l'ordine del dizionario (r. 85-103), e
  `impacchetta` tiene le operazioni vecchie nel loro ordine (gli `extract` vanno prima, i `concat` dopo). Quindi
  l'ordine delle `memr`, e dei loro `anticipa/<n>`, è lo stesso nei due circuiti, anche se i numeri cambiano. Prova
  (`t_ant.py`, 10 letture intrecciate su 4 memorie, una catena di 31 mux):
  ```
  ('anticipa/140', 'm3', 'concat') ('anticipa/142', 'm3', 'concat')     <- lo stesso nome indica letture diverse
  stesso ordine (memoria, indirizzo): True 10 10
  A2 a1 stesso ordine: True
  ```
  Il nome `anticipa/140` c'è in tutti e due i circuiti, ma indica due letture diverse. `fissa_per` abbina prima le
  letture per ordine, e solo dopo cerca le altre per nome (`if (t, n) in m: continue`), quindi il caso è gestito.
- **Rimescolamenti a1/a2:** registri in ordine mescolato con il seme 1 o 2 e il suffisso `_r<seme>`. In oggi si
  rinominano i contatori, in A2 i `count_pacco_`; `rinomina` riporta i nomi a quelli della divisione di oggi. La
  divisione esce identica ad a0 (sopra).
- **Divisione (b):** il seme arriva a `dividi_fpga`, metodo `kahypar` con seme 3 per oggi s3. Il k 80 riusa il file
  `div-<circuito>-<id>.pkl` del k 96:
  ```
  oggi b s3 96: metodo kahypar, km1 145.0, parole 61
  oggi b s3 80: metodo fissa (divisione riusata da div-oggi-s3.pkl), km1 145.0, parole 61
  oggi-b-s3: chiamata 0 e 1 uguali fra k96 e k80: True True
  ```
  Su un grafo con al più 8 vertici `dividi_fpga` usa la "guardia", che non guarda il seme: a me è successo con A2 b
  s2 sul caso piccolo. Sul 64 core non succede, perché i vertici sono molti di più. È una nota, non un rilievo.
- **Parole, matrice e VCPL.** Sul file finito `oggi-k96-a-a0.txt`:
  - `parole_conto_mio` = `parole_scambiate` = 34.865;
  - le parole dei contatori sono 15.694 = 2.048 × 7 + 194 × 7: è proprio l'albero copiato in tutte le FPGA della
    sez. 1;
  - `vcpl_senza_sposta` 5.376 = la FPGA 3 prima dello spostamento (`spostate 3:5376->tenuto`), come nella fase 2.
  Nel codice, `vcpl_senza` prende `vcpl_prima` (`sposta.py` r. 131-134, cioè la compilazione della stessa divisione
  prima dello spostamento) solo per le FPGA spostate e tenute, e il VCPL della scansione per tutte le altre.

## Domanda 4: `otto.py --matrice`, `otto.awk -v matrice=` e `righe.py` danno i numeri giusti?

**Sì.** Ho rifatto il conto a mano con un programma mio (`mano_tx.py`), sul file vero `oggi-k96-a-a0.txt` e con la
corsa del 21/12:
- L_r = 4 × 288 = 1.152 ns; L_w = 4 × (343 − 288 − 3) = 208 ns; B_r = 12,60 e B_w = 14,31 B/ns;
- a blocchi da 64 B: scrittore più carico (riga 3) 7 × 5.120 = 35.840 B; lettore più carico 9.792 B; lettore medio
  8.960 B;
- lo = 208 + 35.840 / 14,31 + 1.152 + 1.152 + 8.960 / 12,6 = **5.727,653 ns**;
- hi = 1,5 × (208 + 2.504,5 + 2.304 + 1.152 + 9.792 / 12,6) + 404 = **10.822,528 ns**;
- margini a 250 MHz con VCPL 5.135: **1,22375** (pesante) e **1,47179** (leggero).

Gli stessi numeri escono dai programmi del repo:
- `otto.py`: `TX_NS 5727.653389238295 10822.527702905061`, `250 MHz 1.22-1.47`;
- `otto.awk`: righe identiche a quelle di `otto.py` (5,73-10,82 µs e tutti i margini);
- `righe.py` (22 copie del file, con l'intestazione cambiata): `oggi 80 a a0 5135 5727.653389238295 10822.527702905061`;
- `verdetto.py`: campo pesante 1,2237468686741861 e leggero 1,471793329904311.

`prova_righe.sh`: `PROVA RIGHE: OK`.

## Domanda 5: la regola e la stima "per caso" di `verdetto.py` sono giuste?

**Sì.**
- **Regola:** letta riga per riga contro la sez. 3, ed è la stessa:
  - margine a 250 MHz a precisione piena;
  - oggi (b) = a0 + s2 + s3;
  - campo = (minimo, massimo);
  - "meglio" se il minimo di A2 supera il massimo di oggi, "peggio" se il massimo di A2 sta sotto il minimo di oggi;
  - divisione di oggi = minimo pesante più alto, poi massimo più alto, poi (a);
  - A2 passa se almeno una divisione è "meglio" nel pesante e non "peggio" nel leggero, a tutti e due i k.

  `prova_verdetto.sh`: `PROVA VERDETTO: OK`; mutanti 62 presi su 62.
- **Per caso:** l'ho rifatto con un programma mio (`nullo_mio.py`), scritto dalla descrizione del modello e non dal
  codice: numpy, 4 milioni di prove, un altro generatore e un altro seme. I rumori li ho stimati dai casi di
  `prova_verdetto.sh`, come fa il programma:

  | caso | sa oggi | sa A2 | sb | `verdetto.py` (100.000 prove) | mio (4 milioni) |
  | --- | --- | --- | --- | --- | --- |
  | sb0 | 0,02 | 0,02 | 0 | 5,19 % | 5,22 % ± 0,01 |
  | sb4 | 0,02 | 0,02 | 0,08004 | 9,65 % | 9,60 % ± 0,01 |
  | asim | 0 | 0,02 | 0,02 | 16,61 % (piano) | 16,71 % ± 0,02 |

  Le differenze stanno dentro l'errore di 100.000 prove: circa ±0,07, ±0,09 e ±0,12 punti, quindi tutte sotto
  1 errore. Anche la stima di sb è giusta: oggi (b) = {q1 + e, q2 + e, q3 + e} con q indipendenti, quindi in media
  la varianza dei tre è sb² + sa², e `sb² = dev(b)² − sa²` è lo stimatore giusto.

## Punti confermati (provati giusti)

1. `impacchetta.py` segue la sez. 2: indici, salto dei contatori larghi, gruppi da 16, gruppo corto, nomi, bit,
   valore iniziale, `concat` con il bit alto per primo, `extract` per ogni lettura, controlli che fermano. Sul 64 core
   dà 140 registri nuovi.
2. `uguali.py --solo-struttura` è completo per il comportamento: 0 casi su 175 in cui la struttura passa e la
   simulazione no; tutti i 16 mutanti miei presi.
3. Nella divisione (a) di `misura.py` restano fermi tutti i pozzi; i registri nuovi vanno nella FPGA dei contatori;
   le letture anticipate si abbinano per ordine, anche quando lo stesso nome indica letture diverse.
4. a1/a2 cambiano ordine e nomi senza cambiare la divisione; in (b) il seme si usa e la divisione si riusa fra i k.
5. Parole, matrice 8 × 8 e VCPL con e senza spostamento sono quelli che dice il piano; sul file finito del 64 core
   tornano con la fase 2 (34.865 parole, VCPL 5.135 e 5.376, lettore più carico 9.792 B).
6. `otto.py --matrice`, `otto.awk` e `righe.py` danno a `verdetto.py` t_x e VCPL giusti (conto a mano qui sopra).
7. La regola di `verdetto.py` è quella della sez. 3; il "per caso" è giusto entro l'errore delle sue 100.000 prove.

## Rilievi

- **BASSO 1: `uguali.py` non confronta il nome del clock e del modulo.** Prova:
  ```
  x = copia di t1_nuovo.fnx con clock 'altro' e modulo 'altro_modulo', riletto con fnx.leggi_testo
  clock clk -> altro modulo t -> altro_modulo struttura: (176, 40, 4)
  ```
  Il comportamento ciclo per ciclo non cambia, e `impacchetta.py` copia tutti e due i nomi (r. 98), quindi oggi non
  fa danni. È però una trasformazione sbagliata che passa, e la domanda 2 chiede "ogni". Correzione: due righe in
  `struttura`, `g.clock == h.clock` e `g.nome == h.nome`, con un mutante in `prova_impacchetta.py`.

Nessun rilievo CRITICO, ALTO o MEDIO.

## Aperti (non provati: cosa li deciderebbe)

1. **Ordine delle letture anticipate sul 64 core.** È dimostrato leggendo il codice (`catene_mux` r. 85-103,
   `impacchetta` r. 127-137) e provato su un FNX-IR piccolo, ma non sul 64 core. Se le letture fossero tante quante
   ma in ordine diverso, nessuno se ne accorgerebbe. Lo deciderebbe questo controllo, quando la macchina è libera:
   `catene_mux` + `anticipa` sul 64 core di oggi e su quello impacchettato, poi confrontare le sequenze (memoria,
   operazione dell'indirizzo) dei registri `anticipa/<n>` ordinati per n, come fa `/tmp/a2-est8/t_ant.py`.
2. **"Fra il quadrato del numero e il numero stesso" (sez. 3, i due k).** Il limite basso p80 × p96 vale solo se i
   due "passa per caso" tendono ad andare insieme. È probabile, perché le divisioni sono le stesse, ma non è
   dimostrato; e i due numeri sono due, non uno. Lo deciderebbe una simulazione con i due k insieme, con i rumori
   misurati di tutti e due.
3. **`prova_otto.sh` non lanciata da me** (costruisce con Verilator). Il caso della matrice l'ho rifatto a mano sul
   file vero; resta da lanciarla quando la macchina è libera.

## Esito

**PULITO**: 0 CRITICO, 0 ALTO, 0 MEDIO, 1 BASSO.
- BASSO 1: `uguali.py` non confronta il nome del clock e del modulo; un FNX-IR con il clock rinominato passa (non
  cambia il comportamento).
