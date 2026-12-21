# A2, piano v2: revisore esterno (giro 2), 21/12/2026

Revisore esterno indipendente (un'altra istanza di Claude). Ha ricevuto solo i file e le domande, non le conclusioni
di chi ha scritto il piano. Non ha letto `docs/rtl-fpga/fase3a/a2/gstack/`. Programmi e uscite in `/tmp/a2-est2/`.
Ha letto i prototipi dei revisori del giro 1 in `/tmp/a2-est1/` e `/tmp/a2-rev1/` (codice e uscite, non i rapporti)
solo per capire da dove viene il numero 5.058 citato nel piano.

**Esito: NON PULITO.** 0 CRITICO, 1 ALTO, 0 MEDIO, 4 BASSO.

## Cosa ho rifatto (MISURATO, k 96, senza spostamento, un processo alla volta, `ulimit -v 12000000`)

| Corsa | Programma | Parole | VCPL per FPGA | max | Tempo, picco |
| --- | --- | --- | --- | --- | --- |
| oggi | `oggi.py 96` | 34.865 | 3909, 3829, 3794, 5376, 3873, 3832, 4522, 3833 | 5376 | 856 s, 5,8 GB |
| oggi, id tutti spostati di 1 | `sposta_id.py` | 34.865 (matrice uguale) | uguali a oggi | 5376 | 923 s, 6,0 GB |
| A2 (a), impacchettato mio | `a2a.py 96 a` | 20.165 | 3953, 3562, 3404, 5314, 3585, 3740, 4570, 3653 | 5314 | 545 s, 5,5 GB |
| A2 (a), prototipo del giro 1 | `/tmp/a2-est1/fissa-k96.txt`, `/tmp/a2-rev1/stessa-dopo.txt` | 20.165 | 3730, 4357, 4605, 5058, 4534, 3719, 4526, 3770 | 5058 | (loro) |

- La corsa "oggi" rifà esattamente la fase 2 (`fase2/risultati/a2-contatori-k96.txt`): stesse parole, stessi VCPL.
- Il mio impacchettato (`/tmp/a2-est2/comune.py`, funzione `impacchetta`) segue la sez. 2 del piano: gruppi per bus
  in ordine di indice, nome `count_pacco_<n>`, bit j = contatore 16 n + j, next = `concat` con il bit 15 per primo,
  `extract` per ogni lettura. La divisione (a) è fatta come scritto nel piano: divisione di oggi intera, registri
  `anticipa/<id>` abbinati per ordine, registro nuovo nella FPGA dei suoi contatori.

## Rilievi

### ALTO 1. Nella misura (a) c'è un rumore che il piano non conta, grande quanto l'effetto di A2

Il piano (sez. 4) dice che la divisione (a) "fa vedere l'effetto di A2 da solo". Il rumore della regola (sez. 3) è
solo "la differenza fra i semi di KaHyPar", cioè quello di (b). Nell'intestazione il piano dà come verificato che con
la divisione di prima "il VCPL a k 96 scende da 5.376 a 5.058".

Prova (tabella sopra): due FNX-IR impacchettati che fanno la stessa cosa, con la **stessa divisione fissata** e le
**stesse 20.165 parole** (matrice uguale), danno:
- VCPL della macchina 5.058 (prototipo del giro 1) contro 5.314 (il mio): 256 istruzioni, 4,8 %;
- FPGA 2: 4.605 contro 3.404 (1.201, il 35 %); FPGA 1: 4.357 contro 3.562; FPGA 4: 4.534 contro 3.585.
- Le istruzioni in tutto sono quasi uguali (FPGA 0: 282.566 contro 282.608), quindi non è un impacchettato "più caro".
- Non è caso: spostare tutti gli id di 1 lascia tutto identico (riga 2 della tabella). Il compilatore è deterministico
  ma sensibile a dettagli che non cambiano il circuito. Fra i due impacchettati cambiano solo il nome dei registri
  nuovi (`count_pacco_<n>` contro `count_a2pacco_<n>` o `count_a2p<n>`) e il punto della lista dei registri dove sono
  dichiarati (io dove c'era il primo contatore del bus; i prototipi in fondo o in testa). Quale dei due conta non l'ho
  misurato.

Perché è serio:
- l'effetto di A2 sul VCPL in (a) va da −62 (il mio) a −318 (il prototipo): sta dentro questo rumore. Il numero 5.058
  nell'intestazione non è "l'effetto di A2", ma un'estrazione; con il nome del piano (`count_pacco_<n>`) ho 5.314;
- B2 parte "se il VCPL sale per le istruzioni in più (lo si vede in (a))": con questo rumore (a) non lo fa vedere;
- la regola dice "dentro il rumore si scrive uguale", ma per (a) il rumore non si misura, quindi una differenza di
  rumore si leggerebbe come "meglio" o "peggio".

Quanto pesa sulla decisione (STIMATO con la formula di `otto.py`, numeri della corsa 21-12, scrittore e lettore più
carichi presi dalla matrice vera a blocchi da 64 B, `/tmp/a2-est2/margini.py`): a 250 MHz oggi 1,40 (leggero) e 1,17
(pesante); A2 con 5.314: 1,52 e 1,34; A2 con 5.058: 1,60 e 1,41. In questo caso A2 vince lo stesso, ma la grandezza del
guadagno cambia del 5 % solo per il rumore, e nel caso leggero il guadagno (+8,5 %) è meno di due volte il rumore.

Come si sistema (poco costo): misurare il rumore anche per (a), per esempio compilando 2-3 FNX-IR uguali ma con
l'ordine dei registri (o i nomi) diverso, per oggi e per A2, e usare quel rumore nella regola; togliere 5.058
dall'intestazione come "effetto di A2" o scriverlo come una delle estrazioni.

### BASSO 2. In (a) non è scritto in che FPGA va il registro nuovo

La sez. 4 dice "si prende la divisione di oggi intera", ma `count_pacco_<n>` nella divisione di oggi non c'è, e
`dividi_fpga(fissa=...)` vuole la FPGA di tutti i pozzi (`dividi_fpga.py`, `b = fissa[chiave(g, t, i)]`, KeyError
altrimenti). Io l'ho messo nella FPGA dei suoi 16 contatori, controllando che sia la stessa per tutti e 16 (nel 64 core
lo è: assert passato in `a2a.py`). Va scritto, con il controllo.

### BASSO 3. Il contatore numero 0 si chiama `count`, non `count_0`

Prova: `grep -E '^reg .*tl2axi4/count(_0)? ' /tmp/a2/c64/rocket.fnx` dà solo
`.../sbus/.../tl2axi4/count 1 0` e `.../mbus/.../tl2axi4/count 1 0`; `count_0` non esiste. Il piano scrive
"in ordine di indice nel nome (`count_0`, `count_1`, ...)". Un programma che legge solo `count_<n>` perde il contatore
0 o si ferma. Va scritto che `count` senza numero vale 0.

### BASSO 4. B2 nel bus `sbus`: non è solo un ordine da cambiare

Prova (`/tmp/a2-est2/b2.py`): nel `mbus` tutti i 128 sotto-alberi di livello 3 hanno 16 contatori consecutivi,
allineati a 16, con `count_{2k+1}` come primo dato (B2 lì regge, confermato). Nel `sbus` nessuno dei sotto-alberi da
16 foglie è fatto solo di contatori: per esempio `['?or', 63, 129, 193, '?const', 62, 128, 192, '?const', ...]`. Le
foglie dei contatori 0-63 sono `mux` con una costante (63 casi) o un `or` (1 caso); solo 66-129 sono in coppia con
+64. Quindi per lo `sbus` B2 dovrebbe mettere costanti nei bit del registro, non solo riordinare. Pesa poco (12 parole
su 140), ma la frase del piano è incompleta.

### BASSO 5. B3 dice che il passo 4 misura già le parole dei registri stretti, ma il passo 4 non lo prevede

Sez. 5, B3: "Il passo 4 misura già quante parole sono di registri stretti". Sez. 4, passo 4: `a2/misura.py` stampa la
matrice, il VCPL di ogni FPGA, le parole dei contatori e il tempo. Le parole dei registri stretti non ci sono. Va
aggiunto alla lista di `misura.py` (servono le caselle con il nome del registro, come fa `albero_contatori.py` con
`unisci`).

## Confermati (con prova)

- **La trasformazione lascia il circuito uguale.** In FNX-IR un registro ha solo valore iniziale e next
  (`fnx.py`, `registro`/`prossimo`; `interprete.py`, `fronte` scrive `R[i] = prossimi[k]`); `concat` ha il primo
  argomento come parte alta (`interprete.py` e `legalizza.py`, "il primo argomento è la parte alta"); `extract` è
  `(x >> lo) & maschera`. Sul FNX-IR del 64 core (`/tmp/a2-est2/an1.py`): l'unico ingresso è `reset`; nessun registro
  ha come next un contatore; nessun contatore è uscita, scrittura di memoria o `interno`; tutti hanno init 0. La prova
  su cicli non l'ho rifatta (lo hanno fatto i revisori del giro 1; si rifà nel passo 3).
- **La prova di uguaglianza del passo 3 basta**, per una trasformazione locale come questa: stato a caso dà il
  confronto della funzione "stato → stato dopo"; il controllo diretto bit per bit, gli stati scelti apposta e i due
  mutanti coprono gli errori di posizione dei bit. Unico ingresso `reset`: confermato.
- **La misura (a) si fa come scritta:** fatta (`a2a.py`). L'abbinamento dei `anticipa/<id>` per ordine dell'id dà lo
  stesso numero di registri prima e dopo, nessun registro senza FPGA, nessun errore "pozzi dello stesso vertice in due
  FPGA", e le parole sono 20.165, uguali alla stima. Il seme di KaHyPar per (b) non è un parametro di
  `compila_fpga`: si passa con `divisione=lambda g: DF.dividi_fpga(g, 8, seme=s)` (il controllo dell'impronta lo
  accetta, perché la divisione è fatta sul `g` giusto).
- **Stime delle parole:** `stima.py` rifatto a mano e misurato: coppie (3, x) 619-625, (6, x) 451-491, totale 20.165,
  FPGA 3 8.960 B a blocchi. Tutte uguali alla misura.
- **Istruzioni in più:** misurate +1,1 % nella FPGA 3 (262.546 → 265.553) e +1,4-1,7 % nelle altre. Il piano dice
  "al più 3 % e 1,6 %": giusto come tetto (nelle altre 1,72 % nella FPGA 7, appena sopra 1,6, ma è una stima "circa").
  `extract` di 1 bit = 1-2 istruzioni e `concat` di 16 bit circa 30: confermato da `legalizza.py`.
- **Tempi e memoria:** 9-15 min a corsa, picco 5,5-6,0 GB: dentro quanto scritto. Con lo spostamento il VCPL di prima
  della FPGA spostata è già in `info['sposta']` (`sposta.py`, `vcpl_prima`), quindi "con e senza spostamento" può
  stare in una corsa sola.
- **Albero (sez. 1):** 2.307 `mux`; i selettori sono i bit 0-10 di un indice per `mbus` e 0-8 di un altro per `sbus`,
  uno per livello; foglie `mbus` = `mux(sel, count_{2k+1}, count_{2k})` per 1.024 coppie (`an1.py`).
- **Matrice vera di oggi** (esce gratis, sez. 7): il lettore più carico riceve 9.792 B a blocchi da 64 B, non
  i 35.840 B di `R_MAX` in `otto.py`. Il piano confronta oggi e A2 tutti e due con la matrice vera: giusto, così il
  guadagno della matrice non va ad A2.
- Le righe citate di `compila_fpga.py` (278-288 per `coppie`) sono giuste (279-288).
- **Piano B:** B1 è concreto (la divisione (a) si fa, l'ho fatta); B2 è concreto per `mbus` (vedi BASSO 4 per
  `sbus`); B3 e B4 sono descritti con costo e condizione.

## Aperti (non provati come errori)

- In (b) "oggi" ha un solo seme e A2 tre: il rumore si misura solo su A2. Non è sbagliato, ma con 3 semi l'intervallo
  è stretto per caso; meglio anche 2-3 semi per oggi.
- Quale dettaglio crea il rumore dell'ALTO 1 (nome o posizione del registro nuovo) non l'ho misurato.
- k 80 non l'ho misurato (la divisione fra FPGA è la stessa a k 80 e k 96, `fase2/risultati/a2-contatori-k80.txt`).
- Il margine qui sopra usa una mia semplificazione di `otto.py` (scrittore e lettore massimi dalla matrice in tutti e
  due i casi): serve solo a dire quanto pesa il rumore, non è il conto del passo 5.
