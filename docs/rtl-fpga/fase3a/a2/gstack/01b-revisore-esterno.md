# A2, revisore esterno 1 sul piano (21/12/2026)

Revisore indipendente: ho letto `PIANO-A2.md`, il codice e i dati citati. Non ho letto le altre revisioni in questa
cartella. Ho scritto e fatto girare programmi miei, solo in `/tmp/a2-est1/` (non nel repo): un impacchettatore di
prova (`impacchetta_prova.py`), la prova di uguaglianza con l'interprete (`uguali_prova.py`), due compilazioni
complete a 8 FPGA e k 96 (`packed-k96.txt`, `fissa-k96.txt`). Non ho cambiato altri file.

## Esito: NON PULITO

Rilievi provati: CRITICO 0, ALTO 1, MEDIO 3, BASSO 4.

Prima la notizia buona, con i numeri: A2 funziona sulle parole. Ho impacchettato davvero il 64 core (140 registri da
16 bit: 128 di `mbus`, 12 di `sbus`) e l'ho compilato con il compilatore della fase 2 com'è. Le parole scambiate
scendono da 34.865 a 20.165 con la stessa divisione di prima (−42 %, esattamente la stima di `stima.py`), e il VCPL a
k 96 **scende** da 5.376 a 5.058 (−5,9 %). Il problema serio è nel modo di misurare e decidere descritto nel piano (rilievo 1).

## Cosa ho fatto (comandi, tutti con `ulimit -v 12000000`)

1. `python3 -I /tmp/a2-est1/usi.py`: come si usano i 2.242 contatori nel FNX-IR del 64 core.
2. `python3 -I /tmp/a2-est1/impacchetta_prova.py /tmp/a2/c64/rocket.fnx /tmp/a2-est1/packed.fnx`: 16 contatori da 1
   bit dello stesso bus in un registro da 16 bit, `extract` per ogni lettura, `concat` dei 16 next. Il lettore
   `fnx.leggi_testo` lo accetta: nodi 1.470.854 → 1.473.234, registri 78.173 → 76.073.
3. `uguali_prova.py SEME CICLI [MUTANTE]`: interprete della fase 1 sui due FNX-IR, stato a caso (registri e memorie),
   20 cicli, confronto di tutti i registri (contatori letti dai bit), memorie e uscite a ogni ciclo.
   `RESET=caso` = ingressi a caso come nel piano, `RESET=0` = reset fermo a 0.
4. `venv/bin/python -I fase2/analisi/albero_contatori.py /tmp/a2-est1/packed.fnx 8 96` (lo script della fase 2 com'è,
   divisione nuova fatta da KaHyPar): `packed-k96.txt`.
5. `venv/bin/python -I /tmp/a2-est1/fissa.py 96`: la divisione fra FPGA del FNX-IR originale (KaHyPar, seme 1, km1
   113.542), applicata al FNX-IR impacchettato con l'opzione `fissa` di `dividi_fpga` (i registri impacchettati nella
   FPGA dei loro contatori): `fissa-k96.txt`.
6. `python3 -I /tmp/a2-est1/legal_piccolo.py`: istruzioni dopo la legalizzazione per 16 contatori, prima e dopo.

## Confermati

- **Il circuito resta uguale ciclo per ciclo: sì.** In FNX-IR un registro ha solo `init` e `next` (il reset è già
  un `mux` nel `next`, `FNX-IR.md` §4), quindi impacchettare è solo spostare bit. Dal punto 1: i contatori sono
  letti solo da `add` (2.242, argomento 0), `mux` come dato (2.240), 2 `ne` e 2 `eq`; nessun contatore è il `next` di
  un registro, un'uscita o una scrittura di memoria; tutti hanno `init` 0 e nessuno è `interno`. La mia versione
  passa la prova: seme 1, 20 cicli, `RESET=caso` e `RESET=0`: "UGUALI" su registri, memorie e uscite.
- **Il compilatore e la divisione la accettano: sì.** Le due compilazioni complete (punti 4 e 5) finiscono senza
  errori: 719 s, picco 4.801 MiB; 880 s, picco 5.408 MiB.
- **Si contano davvero meno parole: sì.** Il conto vero è in `compila_fpga.py`: una casella per ogni (registro,
  parola j) con j fino a `ceil(larghezza/16)`, e `coppie[(padrone, FPGA)]` +1 per ogni casella che ha una
  destinazione in quella FPGA. Un registro da 16 bit è una casella sola. Misurato: i contatori passano da 15.694 a
  994 parole (7 × 128 + 7 × 14).
- **I numeri della stima sono giusti** (li ho rifatti): 7 × 2.048 + 7 × 194 = 15.694 (45 % di 34.865); 2.048 / 2.545 =
  80,5 %; tolte 7 × 1.920 + 7 × 180 = 14.700, 34.865 − 14.700 = 20.165; FPGA 3: 17.788 parole = 35.576 B → 4.348
  parole = 8.696 B; a blocchi da 64 B, 35.840 → 8.960 B. **Con la stessa divisione la misura dà 20.165 parole e la
  coppia più carica (3, 6) con 625, uguale alla stima.** Con la divisione nuova (punto 4): 20.220 parole, (3, x)
  538-573, e i contatori di `sbus` passano dalla FPGA 6 alla 2.
- "circa 200.000 operazioni per FPGA": misurato 191.881-205.909 (punto 5).
- 1,37 µs per il viaggio intero: `fase3a/RISULTATI.md` riga 50 (1,372 µs).
- I 20 selettori sono tutti `extract` da 1 bit (punto `selettori.py`): è un albero a indice, quindi l'idea di B1 ha senso.

## Rilievi

### 1. ALTO: la regola di decisione e il piano B confondono l'effetto di A2 con quello della divisione nuova

Il piano (sez. 4 passo 4 e sez. 7) rifà la divisione da capo sul FNX-IR nuovo, con una corsa sola per k, e decide
"A2 tiene se ... il VCPL non sale più dell'1 %". Se il VCPL sale, la cura scritta è B1 (cambiare l'albero); B2
(fissare la divisione) parte solo "se la divisione diventa peggiore (per esempio una coppia più carica)".

Prova (k 96, MISURATO):

| | parole | coppia più carica | VCPL della macchina | VCPL per FPGA |
|---|---|---|---|---|
| originale (fase 2, `a2-contatori-k96.txt`) | 34.865 | (3, 6) 2.545 | 5.376 | 3909, 3829, 3794, 5376, 3873, 3832, 4522, 3833 |
| impacchettato, divisione nuova (`packed-k96.txt`) | 20.220 | (3, 2) 573 | **5.965 (+11,0 %)** | 3569, 4242, 3709, 5965, 4747, 3645, 3712, 3630 |
| impacchettato, divisione di prima (`fissa-k96.txt`) | 20.165 | (3, 6) 625 | **5.058 (−5,9 %)** | 3730, 4357, 4605, 5058, 4534, 3719, 4526, 3770 |

Con il piano com'è scritto, la corsa del passo 4 dà +11 %: A2 "non tiene" e si passa a B1. Ma la stessa
trasformazione, con la divisione di prima, abbassa il VCPL. Nella corsa con la divisione nuova il core più lento
della FPGA 3 (core 34) non tiene copie dei contatori, e i VCPL delle FPGA si spostano in modo diverso (FPGA 4 +23 %,
FPGA 6 −18 %): è la divisione, non le operazioni in più. B1 non cura questo. Anche con la stessa divisione alcune FPGA
cambiano del 14-21 % (FPGA 1, 2, 4), quindi una soglia dell'1 % su una corsa sola è sotto il rumore del compilatore.

Come si sistema: la misura principale si fa con la divisione di prima fissata (come `fissa.py`), la divisione nuova
è la seconda misura; si misura il rumore (qualche seme di KaHyPar, o la stessa corsa con il FNX-IR originale e i
semi diversi); la decisione si prende sul tempo per ciclo (VCPL / frequenza + t_x), non su una soglia dell'1 % sul VCPL.

### 2. MEDIO: B2 come è scritto non si può fare con `fissa`

B2 dice "si fissano i padroni dei registri impacchettati ... (opzione `fissa` di `dividi_fpga`)". Nel codice
(`dividi_fpga.py`, ramo `if fissa is not None`) c'è `b = fissa[chiave(g, t, i)]` per **ogni** pozzo: o si fissa
tutto o è un `KeyError`; non si possono fissare solo alcuni registri. In più i registri creati da `anticipa` si
chiamano `anticipa/<id>` (`anticipa.py` riga 88) e gli id cambiano quando si aggiungono gli `extract`: la mia prima
corsa di `fissa.py` si è fermata su `('r', 'anticipa/79679')`, che non esiste nella divisione di prima. L'ho risolto
abbinando i registri `anticipa/` per ordine (stesse letture nello stesso ordine), e la corsa è andata (punto 5).
Il piano deve dire questo abbinamento, e B2 diventa la misura principale (rilievo 1), non una riserva.

### 3. MEDIO: la prova di uguaglianza come è scritta è debole, e il suo motivo è sbagliato

Il piano dice "stato a caso, ingressi a caso ... lo stato a caso fa cambiare i contatori subito". Misurato:
- l'unico ingresso del 64 core è `reset` (1 bit), l'unica uscita `io_vivo`: "ingressi a caso" vuol dire reset a
  caso, che a metà dei cicli cancella lo stato a caso;
- i contatori quasi non cambiano: con `RESET=0`, 1 contatore cambiato in 20 cicli; con `RESET=caso`, 1.164 al ciclo
  1 (è il reset che li porta a 0) e poi 0 fino al ciclo 19;
- mutante "un bit spostato" (l'`extract` di `count_308` legge il bit vicino), 20 cicli: preso con i semi 1 e 4,
  **non preso con i semi 2 e 3**, sia con `RESET=caso` che con `RESET=0`. Quando è preso, è al ciclo 0: i cicli dopo
  non servono, perché dopo un ciclo i due bit sono uguali.

Quindi un errore su un contatore solo passa con probabilità circa 1/2 per seme (1/8 con 3 semi), e il mutante del
piano "deve far fallire la prova" fallisce o no a seconda del seme. Come si sistema: reset a 0; molti semi
riusando lo stesso interprete (l'interprete va a circa 5 cicli al secondo dopo 45 s di preparazione: 100 semi
costano pochi minuti); oppure stati scelti apposta (per ogni bit j del registro, un giro con i bit tutti a 0 tranne
j, e il suo contrario), che prendono ogni scambio di bit sicuramente; più un controllo diretto sul testo: ogni
lettura del contatore c è `extract(P, j(c))` e il posto di c nel `concat` è lo stesso j(c).

### 4. MEDIO: le operazioni in più sono contate in FNX-IR, ma costano il doppio e più in istruzioni

Il piano stima "circa 2.240 `extract` ... e i `concat` ... circa l'1 %" e da qui la soglia dell'1 % sul VCPL. In
`legalizza.py` un `extract` di 1 bit da una posizione diversa da 0 diventa `SHR` + `SLICE` (2 istruzioni), e un
`concat` di 16 bit diventa 15 `SHL` + 15 `OR`. Misurato su 16 contatori (`legal_piccolo.py`): 31 istruzioni prima,
92 dopo (+16 `SLICE`, +15 `SHR`, +15 `SHL`, +15 `OR`). Conto per la FPGA 3: 128 × 61 + 12 × 31 ≈ 8.200 istruzioni
su 265.525 (punto 5) = circa 3 %; nelle altre FPGA circa 4.340 su 267.000-284.000 = circa 1,6 %. (Il passo LUT può
fondere una parte degli `OR`, quindi è un massimo.) La soglia dell'1 % è più stretta del costo vero; vedi anche il
rilievo 1, dove la misura con la stessa divisione dà comunque un VCPL più basso.

### 5. BASSO: le stime di tempo sono troppo alte (non è un rischio, ma i numeri citati non sono quelli delle fonti)

- Interprete: il piano dice 1-2 cicli al secondo e "circa 1 h" per 3 semi. Misurato: 26 s per leggere e impacchettare,
  45 s per preparare i due interpreti, poi 20 cicli in 4 s. 3 semi: pochi minuti.
- Compilazione: il piano dice "circa 40 min per la divisione e 20 min per compilare, per corsa (MISURATO,
  `FRA-FPGA.md`, `a2-contatori-k96.txt`)". Le fonti dicono altro: `a2-contatori-k96.txt` "in tutto 1108 s" (18 min
  in tutto); `FRA-FPGA.md` "dividere 504 s" sul FNX-IR vecchio. Misurato da me: divisione 381-391 s, corsa intera
  719-880 s.

### 6. BASSO: i nomi dei registri impacchettati non sono scritti nel piano, e servono

`albero_contatori.py` "usato com'è" riconosce i contatori solo dal nome (`CONTATORE = 'tl2axi4/count'`): se i registri
nuovi non hanno quel pezzo nel nome, lo script stampa 0 contatori e non stampa le righe per FPGA. Io li ho chiamati
`.../tl2axi4/count_a2pN` e lo script li conta (142 registri, 994 parole). In più i contatori non sono `interno`:
un confronto con Verilator per nome (banco della fase 1) non troverebbe `count_a2pN`; va detto per il lavoro dopo.

### 7. BASSO: il piano cita il posto sbagliato per il conto delle parole

"ogni registro scambiato costa `ceil(larghezza/16)` parole (`dividi_fpga.py`, `_parole`)": in `dividi_fpga.py`
`_parole` è solo il peso degli iperarchi per KaHyPar. Le parole scambiate misurate si contano in `compila_fpga.py`
(caselle per (registro, parola) e `coppie`). Usano la stessa regola, quindi la conclusione non cambia.

### 8. BASSO: B4 si contraddice sul numero di scambi

Sez. 1: "sono due scambi in ogni ciclo invece di uno" (uno in più). Sez. 5 B4: "due viaggi interi in più per ciclo,
circa 2 × 1,37 µs". Uno dei due è sbagliato; il costo di B4 va scritto una volta sola, con il conto.

## Aperti (non verificati da me)

- k 80: non l'ho compilato. La divisione fra FPGA non dipende da k (`REGISTRI.md` §6 punto 10), quindi le parole
  dovrebbero essere le stesse; il VCPL no.
- Il rumore vero del VCPL (stesso FNX-IR, semi diversi di KaHyPar): non misurato; le differenze per FPGA sopra dicono
  solo che è grande.
- Il programma compilato a 8 FPGA non l'ho fatto girare nel modello C++ (`prova_rocket_cpp.py --F` della fase 2): la
  prova del piano è solo sul FNX-IR, prima del compilatore. Per i numeri (parole, VCPL) basta; per mettere A2 nel
  compilatore vero servirà.
- B1: l'albero è a indice (20 selettori da 1 bit), ma B1 funziona solo se i 16 contatori di un registro sono le 16
  foglie dei primi 4 livelli dell'albero. Il piano non dice in che ordine si raggruppano; il mio impacchettatore li
  prende in ordine di id, e non ho controllato se coincide.
- Nel cono dei selettori ci sono 129 letture di memoria (`memr`, buffer dei tile): per B4 vuol dire che la FPGA 3 non
  può calcolare i selettori da sola senza le letture anticipate; non ho controllato quante restano dopo `anticipa`.
- t_x e il conto a 8 FPGA con la matrice vera: fuori da questa revisione.

## Risposte brevi alle domande

- Circuito uguale ciclo per ciclo: **sì** (semantica di FNX-IR e prova con l'interprete).
- Compilatore e divisione lo accettano e contano meno parole: **sì**, 20.165-20.220 invece di 34.865 (MISURATO).
- Numeri attesi giusti: **sì** per le parole con la stessa divisione (20.165, (3, 6) 625); il "+1 % di operazioni" è
  troppo basso in istruzioni (rilievo 4).
- La prova di uguaglianza basta: **no** come è scritta (rilievo 3).
- Stime di tempo realistiche: **sì**, anzi troppo larghe (rilievo 5).
- Piano B concreto: **in parte**: B2 non si può fare come scritto (rilievo 2), B1 cura la causa sbagliata se il VCPL
  sale per la divisione (rilievo 1), B4 si contraddice (rilievo 8).
- Cosa manca: misura principale con la divisione fissata, misura del rumore, decisione sul tempo per ciclo, prova di
  uguaglianza che prende ogni bit spostato.
