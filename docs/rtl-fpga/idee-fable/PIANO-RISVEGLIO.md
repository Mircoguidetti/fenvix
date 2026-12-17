# Piano: quanto spesso i moduli spenti si svegliano (17/12/2026)

Seguito di `RISULTATI-BANDA-HOST.md` (proposto lì; sì di Mirco, 17/12 09:19 UTC). Costo 0 €. Solo file nuovi in
`lab/rtl-fpga/idee-fable/` e `docs/rtl-fpga/idee-fable/`; il motore, il compilatore, la fase 1 e la fase 2 non si
toccano (si usano così come sono: `compila.sh` no, perché legge solo il suo `main.c`; `converti.py`, `link.ld`,
l'interprete e `compila_fpga` sì, da fuori).

## Cosa ha verificato / cosa NON ha verificato (per il piano)

- Verificato nel codice: l'insieme spento S = A ∩ B ha 101 istanze (`risultati/test3-knockout.json`): PLIC, sorgente
  delle interruzioni del CLINT (`clint_domain/intsource`, non il CLINT stesso) e pozzi (intsink, intXbar), porta AXI esterna (fbus), code AXI di memoria e MMIO, TLB,
  PMP, PTW, `bpu`, `fpuOpt/fpmu`, dispositivo d'errore, 3 tracker del broadcast. Il programma di prova
  (`fase1/rocket/prova/main.c`) non usa interruzioni, memoria virtuale, PMP, conversioni fra float e double,
  indirizzi senza dispositivo.
- Verificato: il confronto spento contro originale costa 22-37 s per 12-18 mila cicli (`risultati/test3-corsa.txt`).
- NON verificato: il tempo dell'elaborazione di Rocket con una ROM nuova (Chisel, STIMATO 2-5 min l'una); che i
  programmi nuovi finiscano (C7 e C8 non hanno tetto di cicli).

## Domanda

Con l'insieme spento S = A ∩ B e le sue costanti (prese dal carico A): quali cose che una regressione vera fa
(interruzioni, memoria virtuale, PMP, conversioni, errori di bus) svegliano un modulo di S, un programma "normale"
ma diverso ne sveglia qualcuno, e quanto guadagno resta (a) tornando all'intero a ogni risveglio, (b) togliendo da S
i moduli che si svegliano, così che non serva mai tornare indietro?

Un modulo "si sveglia" quando una sua porta **messa a costante dal knock-out** (quelle di `costanti_di`, nate dentro
S: 453 porte, 435 valori diversi) diventa diversa dalla costante di A. Le porte nate fuori da S non contano: il knock-out non le
tocca, quindi se cambiano il risultato resta giusto (revisore giro 2, MEDIO). La frequenza dei risvegli di una suite
vera non si può misurare con carichi costruiti apposta per svegliare: per questo il verdetto si dà su (b), provato
su un carico tenuto fuori, e (a) si riporta per carico come informazione (revisore giro 2, MEDIO).

## Carichi (programmi nuovi nella ROM, stesso Rocket grande, stessa configurazione)

**Tutti i carichi eseguono il codice dalla RAM**, come un programma vero: un pezzo nella ROM copia il programma a
0x80008000, fa `fence.i` e salta lì. A e B girano dalla ROM, e il revisore giro 4 ha MISURATO che eseguire dalla RAM
sveglia da solo 6 moduli di S (`frontend/tlb/pma` al ciclo 226, poi `buffer/nodeIn_b_q`, `dcache/tlb_pmp`,
`buffer/nodeOut_c_q`, `Queue8_BundleMap_18`, `Queue8_BundleMap_2`). C0 misura solo questo.

Ognuno fa **prima** una cosa in più che una suite di regressione vera prova di sicuro (come fa un test vero, che
prepara trappole, timer e memoria all'avvio), e poi il lavoro di A (ordinamento, mul/div, atomica). Così il
risveglio cade presto e il conto non è favorito dalla posizione (revisore giro 1, ALTO):

| | cosa fa in più | moduli di S che dovrebbe svegliare |
|---|---|---|
| C0 | solo il lavoro di A, dalla RAM | i 6 moduli visti dal revisore giro 4 |
| C1 | conversioni float ↔ double (`fcvt.d.s`, `fcvt.s.d`) | `fpuOpt/fpmu` |
| C2 | interruzione del timer (CLINT `mtimecmp`, `mie`, `wfi`, gestore) | `clint_domain/intsource`, intsink, intXbar |
| C3 | memoria virtuale Sv39 in modo S con una tabella di una pagina (prima una regione PMP che permette tutto: in modo S senza regioni ogni accesso è vietato, `PMP.scala:156`), poi ritorno in modo M (il lavoro di A legge `mcycle`, solo M) | PTW, TLB, PMP |
| C4 | PMP: una regione con il bit L (vale anche in modo M) che vieta la scrittura, e una lettura dentro | PMP della dcache (`io_r/w/x` = 1,0,1 invece di 1,1,1) |
| C5 | lettura dal dispositivo d'errore (0x3000, `memmap.json`), eccezione e ritorno | dispositivo d'errore |
| C6 | solo il lavoro di A, più lungo (N = 200 invece di 48) | nessuno atteso: controllo dei falsi risvegli |
| C7 | il lavoro di A su un array più grande della dcache da 16 KB (4.400 parole, riscritture di righe sporche) | `buffer/nodeOut_c_q`, `mbus/.../Queue8_BundleMap_16` (già visto dal revisore giro 3, MISURATO da lui) |
| C8 (tenuto fuori) | codice diverso: copia e somma a blocchi su 24 KB, lettura e scrittura alternate | non si sa: serve a provare S' su un programma che non ha costruito S' |

C6 dice se un programma "normale" ma diverso sveglia qualcosa (code AXI, tracker): è il caso più importante per una
regressione fatta di tanti programmi simili. C7 e C8 non hanno tetto di cicli (C7 finisce a circa 187.000, misura
del revisore giro 3): un tetto escluderebbe proprio i programmi che riempiono la cache (revisore giro 3, ALTO).

## File (5, tutti nuovi)

`casi/risveglio/main.c` e `casi/risveglio/start.S` (un solo sorgente, il carico si sceglie con `-DC0` ... `-DC8`),
`genera_risveglio.sh` (ROM, elaborazione, conversione), `risveglio.py` (misura e conto), `test_risveglio.py` (prova
sul caso piccolo `casi/ko.fir`: un modulo che si sveglia a un ciclo noto).

## Misura (programma `risveglio.py`, nuovo)

Per ogni carico C:
1. ROM con `clang` e le stesse opzioni di `compila.sh` 64fpu (script nuovo `genera_risveglio.sh`). Il `.fnx` di C
   si fa **cambiando la ROM nel `.fnx` di A** (le 512 costanti della ROM, programma seguito dal DTB; è il piano C di
   prima, provato dal revisore giro 3): molto più rapido dell'elaborazione. Controllo una volta che il metodo è
   giusto: la ROM di B messa nel `.fnx` di A deve dare esattamente `B.fnx` (fatto con l'elaborazione vera). Se non
   torna, si usa l'elaborazione (`FNX_BOOTROM` di `genera_fpu.sh`) e `converti.py firrtl --mappa-istanze`.
   Controllo strutturale: il `.fnx` di C deve essere uguale a quello di A tranne le costanti della ROM (le costanti
   di A sono legate ai numeri dei valori; se la ROM passa i 4 KB la struttura cambia: `BootROM.scala:48`). Se non è
   uguale, si accorcia il programma: il DTB sta in coda alla ROM (2.388 byte), quindi il programma ha circa 1,7 KB.
2. Fine del programma: il ciclo in cui `mmio_mem` parola 0 diventa 0xC0FFEE01 (N). Controlli: il valore di
   controllo (parola 1) uguale a quello rifatto in Python; parola 2 = segno della funzione, scritto dal gestore della
   trappola o dell'interruzione, in modo S, o dopo la conversione (C1-C5), uguale al valore atteso. Se un controllo
   non torna, il carico è sbagliato e non si usa: "non sveglia" vale solo per un carico che ha fatto davvero la sua
   funzione (revisore giro 4, MEDIO).
3. Traccia delle porte di S nell'originale C (interprete, ciclo per ciclo come `knockout.traccia`, che però conta
   solo i cambi fra cicli e non il confronto con un'altra costante: per questo un ciclo nuovo in `risveglio.py`):
   per ogni istanza di S il primo ciclo in [K_S, N] in cui una porta di `costanti_di` è diversa dalla costante di A,
   e quanti cicli diversi in tutto. **K_S nuovo e piccolo**: l'ultimo ciclo in cui una porta di `costanti_di` è
   diversa dalla costante in A o in B, più uno (STIMATO circa 90: il PMP del TLB si assesta al ciclo 89, `main` parte
   al 105, revisore giro 2). Con K = 1.186 del test 3 il lavoro in più, che sta all'inizio, cadrebbe prima della
   finestra e non si vedrebbe (revisore giro 2, ALTO). Si controlla che A e B restino uguali all'originale con
   `confronta` da K_S.
4. Knock-out costruito dal `.fnx` di C (che contiene la ROM di C) con S e le costanti di A, fatto girare (`knockout.confronta` da K_S): primo
   ciclo diverso. Deve stare dopo o uguale al primo risveglio del passo 3 (controllo incrociato).
5. Se qualcosa si sveglia: S' = S meno le istanze svegliate da C0-C7 (e i loro padri in S), knock-out con S',
   controllo che resti uguale all'originale su A, B, C0-C7 e, **tenuto fuori**, su C8 (dalla RAM anche lui): C8 non serve a costruire S',
   quindi dice se S' regge su un programma nuovo (revisore giro 1, MEDIO); compilazione a k = 9-16 come `due_rocket.py` e guadagno con gli
   stessi core (C libero e C = 266). Così si sa quanto resta senza mai tornare indietro.

## Conto della velocità vera con il ritorno all'intero (STIMATO, `risveglio.py`)

Il guadagno di 1,18 è di quantità con gli stessi core (24 copie spente da 11 core contro 19 intere da 14), non di
velocità della singola copia. Il conto si fa quindi in core × cicli del motore per ciclo simulato: spento
11 × 3.619, intero 14 × 3.385 (`test3-due-rocket.json`, il k migliore di ognuno con C = 266; rapporto 1,19, che
diventa 1,18 con le copie arrotondate, 24 × 11 = 264 e 19 × 14 = 266 core), e vale se i core liberati da una copia si possono
dare a un'altra (STIMATO). Regola prudente: si parte spenti da K_S; al primo risveglio al ciclo t si torna all'intero
dall'ultimo punto salvato e si resta interi fino alla fine (tornare spenti non è sicuro: lo stato di S non è più
quello costante). Con P = cicli fra due punti salvati e D = ritardo del controllo sull'host:
  costo = K_S × c_i + (t − K_S) × c_s + spreco × c_i + (N − t) × c_i, spreco = min(P, t − K_S) + D
  (i cicli rifatti girano sulla copia intera); guadagno vero = N × c_i / costo. Il costo di salvare i punti non è
  contato (si scrive). Formula corretta dopo il revisore giro 3 (contava due volte i primi K_S cicli).
Si riporta con P = 1.000 e 10.000 e D = 0 e 1.000 cicli (STIMATI), per ogni carico con t/N, e il caso peggiore
t = K_S. Lo spento vale dal ciclo K_S (su A il PMP del TLB cambia fino al ciclo 89): i cicli prima di K_S si contano
come interi.
Non è contato il costo di passare una copia da spenta (11 core) a intera (14 core) su una FPGA già piena: si scrive.

## Regola

- Per carico: "sveglio" se una porta di `costanti_di` è diversa dalla costante di A (stessa definizione della
  misura); si scrive il ciclo e il modulo.
- Verdetto su S' (passo 5): guadagno con gli stessi core ≥ 1,15 e S' uguale all'originale anche su C8 tenuto fuori →
  utile senza ritorni; 1,06-1,15 piccolo; < 1,06 nessuno. **Se C8 sveglia qualcosa o diverge**, S' non è "senza
  ritorni": si scrive, si riporta (a) anche per C8, e si calcola S'' togliendo anche quello che C8 sveglia,
  segnandolo come non più provato su un carico tenuto fuori (revisore giro 5). S' si compila in due varianti, con e
  senza gli ingressi per l'host (senza, se non serve controllare i risvegli; 1,1-1,8% di istruzioni in meno,
  `test3-knockout.json`), e si riportano tutte e due; **il verdetto si dà sulla variante con gli ingressi** (quella
  del 1,18, prudente: il controllo serve per i programmi non provati). Con S'' il verdetto è solo provvisorio, finché
  non c'è un nuovo carico tenuto fuori. Limite: C8 è della stessa famiglia di C7 (molti dati), quindi
  non prova funzioni nuove. Il guadagno con ritorno (a) si riporta per carico, senza
  media della suite. Questa regola non chiude l'idea: dice quale S usare.

## Stima (ore di Claude e di macchina)

| Passo | Claude | Macchina | Motivo |
|---|---|---|---|
| Piano e revisione | 30 min | - | plan-eng-review e revisore esterno |
| Piano e revisione (fatti 4 giri) | 2 h | - | i revisori hanno trovato 3 cose che cambiano il risultato |
| 9 programmi e script | 75 min | 5 min | copia in RAM, gestori di trappola, tabella delle pagine, segni di controllo |
| ROM nel `.fnx` e controllo con B | 15 min | 2 min | metodo già provato dai revisori giri 3-4 |
| `risveglio.py` e prova sul caso piccolo | 30 min | 5 min | riusa `knockout.py` |
| Corse e S' | 15 min | 40-60 min | circa 500 cicli/s: C7 e C8 (circa 187.000 cicli) 6 min a passata, 3 passate |
| Risultati, review, revisore | 60 min | - | review completa e revisore esterno |
| Totale | circa 6 h | circa 1-1,5 h | la stima di 3 ore era bassa: il piano è cresciuto con le correzioni |

Piano B: se un programma non finisce o l'elaborazione fallisce, si tiene il carico che funziona e si scrive quale
manca e perché; C6 da solo risponde già alla domanda "un programma normale sveglia qualcosa?". Piano C: se
l'elaborazione costa troppo, la ROM si cambia nel `.fnx` (le costanti della ROM), controllando con un caso che il
risultato sia uguale all'elaborazione vera.

## Revisione (plan-eng-review)

Skill gstack `plan-eng-review`. Scope: 5 file nuovi, nessuna classe o servizio nuovo (sotto la soglia di 8 file e 2
classi): scope accettato com'è. Premesse verificate: S e le sue 101 istanze (`test3-knockout.json`), cosa fa
`main.c` (righe 15-60), opzioni di `converti.py` (`--annotazioni`, `--ignora-annotazioni-sconosciute`,
`--mappa-istanze`, righe 1661-1672), `FNX_BOOTROM` (`genera_fpu.sh` riga 16), memoria MMIO `mmio_mem/srams/mem`
(`prova_rocket.py` riga 87), `knockout.traccia` vuole 0 < K ≤ N e conta solo i cambi (righe 71-75; corretto il passo
3). Nessun lavoro uguale già fatto (`git log` della cartella dal 17/12: vuoto). Architettura: un solo sorgente con
`-D` invece di 6 programmi. Test: `test_risveglio.py` deve prendere un risveglio a un ciclo noto e un falso
risveglio no. Prestazioni: 8 confronti da 30-60 s e 6 elaborazioni, STIMATO. Voce esterna (altra istanza di Claude), giro 1: NON PULITO (1 ALTO, 3 MEDI, 3 BASSI), corretti così:
- ALTO: il lavoro in più messo dopo quello di A spostava il risveglio in fondo e gonfiava il guadagno (1,164 contro
  1,018 per carico con il risveglio all'inizio, calcolo del revisore); A e B nella suite hanno zero risvegli per
  costruzione. Ora il lavoro in più è all'inizio, la suite è C1-C6 senza A e B, e si riporta il caso peggiore.
- MEDIO: C5 su un indirizzo senza dispositivo non arriva al bus (lo ferma il PMA del TLB, `PMA.scala:36-42`): ora
  legge anche 0x3000. MEDIO: C4 in modo M senza bit L non cambia le uscite del PMP (`PMP.scala:156-188`): ora con L.
  MEDIO: S' provato sugli stessi carichi da cui nasce: ora C6 è tenuto fuori.
- BASSI: spento valido da circa il ciclo 89, non da 0 (scritto nel modello); `uguale_mappa.py` non era il controllo
  giusto (ora diff strutturale A contro C); CLINT non è in S (solo la sua sorgente d'interruzione), 22-37 s, riga 16.
Giro 2: NON PULITO (1 ALTO, 3 MEDI, 4 BASSI), corretti così:
- ALTO: con K = 1.186 il lavoro in più all'inizio cadeva prima della finestra (`main` parte al ciclo 105, misura del
  revisore): ora K_S piccolo, misurato su A e B.
- MEDIO: si contavano anche le porte nate fuori da S, che il knock-out non tocca: ora solo quelle di `costanti_di`.
  MEDIO: C5 non sveglia la TLB (`dcache/tlb_pma` non è in S): tolta. MEDIO: la regola sulla suite non era
  raggiungibile e dipendeva da come è fatta la suite: ora verdetto su S' con C6 tenuto fuori, (a) solo per carico.
- BASSI: programma entro circa 1,7 KB per il DTB; C4 deve vietare qualcosa (vieta la scrittura); C3 torna in modo M
  prima di `mcycle`; 1,18 è di quantità con gli stessi core: conto ora in core × cicli, costo dei punti salvati non
  contato.
Giro 3: NON PULITO (1 ALTO, 2 MEDI, 1 BASSO), corretti così:
- ALTO: un programma normale con più dati della cache sveglia due moduli di S (`buffer/nodeOut_c_q` dal ciclo 18.394,
  `Queue8_BundleMap_16` dal 18.395; MISURATO dal revisore con la ROM cambiata nel `.fnx`), e nessun carico del piano
  lo avrebbe visto: ora C7 (dati oltre la cache) e C8 tenuto fuori con codice diverso, senza tetto di cicli.
- MEDIO: C3 in modo S senza regioni PMP non gira (`PMP.scala:156`): ora prima una regione che permette tutto.
  MEDIO: formula del costo con ritorno sbagliata: corretta.
- BASSO: K e K_S confusi: ora solo K_S.
- Preso dal revisore: la ROM si può cambiare nel `.fnx` (controllo con B).
Giro 4: NON PULITO (2 ALTI, 1 MEDIO, 4 BASSI), corretti così:
- ALTO: tutti i carichi eseguivano dalla ROM; dalla RAM si svegliano 6 moduli di S (MISURATO dal revisore): ora
  tutti i carichi, C8 compreso, girano dalla RAM, e C0 misura solo questo. ALTO: la regola diceva C6 tenuto fuori,
  il passo 5 C8: ora C8 ovunque; `-DC0 ... -DC8`.
- MEDIO: nessun controllo che la funzione sia avvenuta: ora segno in MMIO e valore di controllo confrontati.
- BASSI: stessa definizione di "sveglio" nella regola e nella misura; c_s e c_i con l'etichetta giusta (1,19 senza
  arrotondare le copie, 1,18 con); tempo di macchina rifatto (1-1,5 h); passo 4: il knock-out si costruisce dal
  `.fnx` di C. Verificato dal revisore: la ROM di B messa nel `.fnx` di A dà esattamente `B.fnx`; K_S = 89.
Giro 5: PULITO (1 MEDIO, 2 BASSI), corretti: regola scritta prima anche per "C8 non regge"; S' in due varianti,
con e senza ingressi per l'host; tolto il tetto di 60.000 cicli rimasto nelle premesse; C8 della stessa famiglia di
C7 scritto come limite. Verificato dal revisore: rapporto 1,19 / 1,18; il ritorno all'intero da un punto salvato non
perde stato (su A cambia un solo registro di S, `ptw/mem_resp_data`, che si riallinea in un ciclo); C7 sta nella RAM.
Rilettura delle correzioni: PULITO (1 MEDIO: quale variante decide il verdetto, ora scritto; 2 BASSI: 1,1-1,8%,
435 su 888 e non 906; corretti). Queste ultime correzioni le rilegge il revisore dei risultati.
