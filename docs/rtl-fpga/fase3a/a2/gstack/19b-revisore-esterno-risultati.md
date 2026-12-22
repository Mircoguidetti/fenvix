# A2 risultati, revisore esterno (seconda opinione), 22/12/2026

Revisore: un'altra istanza di Claude, indipendente. Ha ricevuto solo i file e le domande, non le conclusioni.
Documento rivisto: `docs/rtl-fpga/fase3a/a2/RISULTATI-A2.md` al commit 4843e701, che è anche lo stato del ramo:
`git diff 4843e701` su quei file è vuoto.

**Esito: NON PULITO.** Rilievi: 0 CRITICO, 1 ALTO, 0 MEDIO, 0 BASSO.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (comandi eseguiti su questa macchina, temporanei in `/tmp/a2-ris6e/`):**
  - l'ingresso del verdetto rifatto da capo dalle uscite (`vcpl` di `a2-misura/*.txt`, `TX_NS` di `a2-otto/*.txt`):
    è uguale riga per riga a `a2-ingresso-verdetto.txt`;
  - `verdetto.py` rilanciato sull'ingresso dà la stessa uscita di `a2-verdetto.txt` (anche 12,57 % e 5,48 %);
  - tutti i margini a 250 e a 375 MHz, i campi, le tabelle della sez. 1 (verdetto, "da dove viene il guadagno",
    le 3 divisioni), il rumore d'ordine, i cali del VCPL, la sez. 2 (matrice 8 × 8, parole, byte, t_x, VCPL,
    istruzioni), lr10, la sez. 4: rifatti con un mio programma (`/tmp/a2-ris6e/script/conti.py`) e con grep e awk
    sui file;
  - "il verdetto non dipende da t_x": rifatto con l'awk, con t_x × 1,5, t_x × 2, tutti i t_x uguali, e t_x di A2
    uguali a quelli di oggi. "A2 tiene" ogni volta; con t_x × 2 il caso peggiore di A2 a k 80 è 0,9083;
  - `prova_controllo.sh` (OK), `mutanti_controllo.sh` così com'è (18 su 18), `prova_verdetto.sh` (OK);
  - `mutanti_controllo.sh` rifatto con le cartelle giuste (`/tmp/a2-ris6e/script/mutanti_fix.sh`, uscita in
    `/tmp/a2-ris6e/mutanti_fix.out`), più 1.500 ingressi a caso per i 3 mutanti che sfuggono.
- **NON verificato:**
  - non ho rilanciato `mutanti_verdetto.py` (63 mutanti, circa 1 ora). Ho letto il codice: copia `dati.txt` nella
    cartella temporanea e prova prima il programma vero, quindi non ha il difetto del rilievo 1;
  - non ho rilanciato `misura.py`, `corse.sh`, `corse_extra.sh`, `uguali.py`, `otto.py` e `otto.awk`, come chiesto;
    lo sha256 del FNX-IR, i "24 su 24" di `otto` e le simulazioni di `uguali` non li ho rifatti;
  - non ho rifatto il numero "per caso" con un programma mio: ho solo rilanciato quello di `verdetto.py`.

## 1. 375 MHz, divisioni in più (s3 e rumore d'ordine), prove del controllo

**Confermati:**

- **375 MHz (sez. 3):** sono tutti giusti. Conto: 375 × (ciclo − t_x) / VCPL, con ciclo = 10⁶ / 27.810 =
  35,9583 µs. A2 (a) a k 80: pesante 1,8512-2,1422, leggero 2,1082-2,4397. A2 (a) a k 96: pesante 2,1167-2,3974,
  leggero 2,4106-2,7302. Oggi (a) a k 80: pesante 1,4976-1,5493, leggero 1,8012-1,8633. Oggi (a) a k 96: pesante
  1,6009-1,8356, leggero 1,9254-2,2077. È la stessa scala che usa `otto.py` (A2 k 80 a0: 250 MHz 1,35-1,54 e
  375 MHz 2,03-2,31).
- **Divisioni in più:** la tabella è uguale a `a2-misura-extra/confronto.txt`, e i VCPL sono quelli delle uscite
  (4.925, 5.964, 4.553, 5.272, 5.662). I cali del VCPL sono −13,4 / −10,3 / −21,9 / −19,6 / −8,3 / −9,1 %, quindi
  "da −8 % a −22 %" è giusto, e così "−8 % a k 80, −9 % a k 96" su s3.
- **Rumore d'ordine di A2 (a):** 4.980-5.763 a k 80 (+15,7 % sul minimo) e 4.450-5.040 a k 96 (+13,3 %). "13-16 %"
  è giusto se si misura sul più basso. Il calo di s3 (8-9 %) ci sta dentro, quindi la frase "lì il calo del VCPL da
  solo non è sicuro" è corretta.
- **"Il guadagno di margine sì" su s3:** regge. La sola parte del t_x, che non dipende dall'ordine perché i 3
  ordini di (a) hanno lo stesso t_x, vale da sola 250 × (11,096 − 7,548) / 6.504 = +0,136 nel pesante a k 80 e
  +0,153 a k 96. Il guadagno resta positivo anche con un calo del VCPL uguale a zero.
- **Deviazioni del margine** (0,098 contro 0,018 a k 80; 0,096 contro 0,088 a k 96) e "per caso" (12,57 % e
  5,48 %; il prodotto vale 0,69 %): giusti.
- **Prove del controllo:** `prova_controllo.sh` passa, e i suoi conteggi sono giusti: 12 ingressi sbagliati e 9 casi
  fatti apposta, tutti e 9 provati anche su `verdetto.py`. `prova_verdetto.sh` passa.

## 2. `mutanti_controllo.sh` e il caso a0leggero

**Rilievo 1 (ALTO): `mutanti_controllo.sh` non prova niente. Con lui ogni mutante risulta "PRESO", anche il
programma non cambiato. Per questo "I 18 mutanti dell'awk sono presi tutti" (`RISULTATI-A2.md`, "Controlli fatti
sulle uscite"; `risultati/a2-mutanti-controllo.txt`) non è vero. Quelli presi davvero sono 15 su 18.**

- **Causa.** Lo script copia `prova_controllo.sh` e `verdetto.py` in `$M/a2/`, ma non copia
  `fase2/numeri/dati.txt`. Nella copia `verdetto.py` cerca `$M/a2/../../fase2/numeri/dati.txt`, che non c'è: si
  ferma con "INGRESSO SBAGLIATO". Allora le 9 righe di `prova_controllo.sh` che controllano `verdetto.py` danno
  sempre ERRATO, e la prova fallisce qualunque sia l'awk. Nella cartella temporanea lo script non prova mai il
  programma vero.
- **Prova (comando eseguito).** Ho preparato la stessa cartella dello script, con l'awk vero e senza mutanti, e ho
  lanciato `bash $M/a2/prova_controllo.sh`. Risultato: `ERRATO: verdetto.py non dà piano B sul caso leggero` … (9
  righe ERRATO), poi `PROVA CONTROLLO: FALLITA`, rc=1. `python3 -I $M/a2/verdetto.py …` dà `INGRESSO SBAGLIATO: non
  si legge /tmp/a2-ris6e/tmp.hnZUzy4IMt/a2/../../fase2/numeri/dati.txt`. Anche i tempi lo mostrano: una prova vera
  dura 26 s, i 18 mutanti in tutto 9 s.
- **Con le cartelle giuste** (`$M/fase3a/a2`, `$M/fase3a/risultati`, `$M/fase2/numeri/dati.txt`), il programma
  non cambiato passa (`PROVA CONTROLLO: OK`). Ogni mutante si applica una volta sola e cambia davvero il file.
  Risultato: **15 presi, 3 sfuggono**: "maggiore o uguale", "minore o uguale", "a0 tolto dal minimo pesante".
- **Peso.** Il verdetto non cambia, perché lo dà `verdetto.py`, e l'awk è d'accordo sui dati veri. I 3 mutanti che
  sfuggono, da soli, non sono rilievi: cambiano l'esito solo a parità esatta, cioè negli spareggi che il commento di
  `prova_controllo.sh` dice di non coprire. Per "a0 tolto dal minimo pesante" l'ho provato su 1.500 ingressi a caso:
  l'esito cambia in 9, e in tutti e 9 a0 è il pesante più basso delle 5 righe di oggi (lo spareggio citato nel
  commento). Per "maggiore o uguale" e "minore o uguale" su 1.500 ingressi a caso l'esito cambia 0 volte. Un
  controesempio per a0: `rand/1034.txt`, k 96. Il programma vero sceglie oggi (a) 1,0715-1,4002 e dà "piano B"; il
  mutante sceglie (b) 1,1685-1,2960 e dà "A2 tiene".
  Il rilievo è ALTO perché nel "Verificato" il documento dà per misurato un controllo che lo strumento non può
  fare. In più lo strumento direbbe "PRESO" anche per un mutante che rompe un caso coperto, e nessuno se ne
  accorgerebbe.
- **Come si sistema.** In `mutanti_controllo.sh`: usare le cartelle `$M/fase3a/{a2,risultati}` e copiare
  `fase2/numeri/dati.txt` in `$M/fase2/numeri/`. Poi, prima dei mutanti, lanciare la prova sulla copia non cambiata
  e fermarsi se non dà OK, come fa già `mutanti_verdetto.py`. Per i 3 mutanti degli spareggi: o si aggiungono a
  `prova_controllo.sh` casi a parità esatta, o si tolgono dalla lista con il motivo. Poi si corregge la riga del
  documento e si rifà `a2-mutanti-controllo.txt`.

**Confermato: il commento del caso a0leggero è giusto.** Con i VCPL arrotondati come nel file, rifatti:

- oggi (a), pesante: a0 1,1500, a1 0,9999, a2 1,5001, quindi il campo è 1,00-1,50;
- oggi (b), pesante: s2 1,1201, s3 1,1799 (più a0 1,15), quindi 1,12-1,18. La regola sceglie (b), perché
  1,12 > 1,00;
- oggi (b), leggero: a0 1,1500, s2 1,5084, s3 1,5890, quindi 1,15-1,59. Senza a0 sarebbe 1,51-1,59;
- A2 (a): 1,3000-1,4001, uguale nel pesante e nel leggero. Nel pesante è meglio (1,30 > 1,18); nel leggero è
  uguale contro 1,15-1,59, quindi "A2 tiene". Senza a0 sarebbe peggio (1,40 < 1,51). A2 (b) 1,12-1,18 è uguale
  nel pesante, quindi verrebbe "piano B".

Il mutante "a0 tolto dal minimo leggero" viene preso proprio da questo caso: l'ho visto con le cartelle giuste.
Ho controllato anche i commenti dei casi "leggero" (0,63-0,78 sulle divisioni scelte, almeno 1,34, 0,84-1,18) e
"leggugu" (rapporto 1,2000): sono giusti.

## 3. Il resto del documento

**Confermati** (nessun numero sbagliato trovato):

- verdetto e tabella della sez. 1, tutti i campi; "supera di 0,20 / 0,19"; sez. 4 "0,20-0,43" e "0,19-0,53";
- "da dove viene il guadagno": solo t_x di A2 1,1300-1,1690 a k 80 e 1,2079-1,3850 a k 96 (uguale contro
  1,0720-1,2237); solo VCPL di A2 1,0904-1,2618 e 1,2468-1,4121;
- km1 (113.539 / 113.786 / 113.299; 114.816 / 116.080 / 116.643; (a): 113.539 e 114.519, gli stessi nei 3
  ordini), parole 34.865 e 20.165, contatori 15.694 e 994, 140 registri nuovi, 10.315 parole strette. La divisione
  (b) di A2 è la stessa a k 80 e a k 96;
- la matrice 8 × 8 di oggi e di A2 (righe 3 e 6) è uguale a `coppie_da_*`, e le somme fanno 34.865 e 20.165. Le
  `coppie_da` sono identiche nei 3 ordini e nei 2 k. Byte 35.840, 9.792, 8.960 contro 8.960, 5.632, 5.312;
  t_x 5,73-10,82 e 3,56-7,51; scrittura 2.713 e 834 ns; "−3,1" e "−3,3 µs";
- VCPL con e senza spostamento, FPGA più lenta (3 a 5.135; con A2 la 3 a 4.124 e la 2 a 4.605; senza spostamento
  5.058), istruzioni 2.178.792 e 2.210.472 (+1,45 %), "3 casi su 6", "due semi su tre";
- lr10: 0,56-0,94 / 0,67-1,11; 0,65-1,08 / 0,74-1,24; 1,17-1,42 / 1,34-1,63; fase 3a 0,14-0,94 / 0,17-1,11
  (`fase3a/RISULTATI.md` r. 130-131);
- `dati.txt` r. 10-11 (6.084 e 5.135); nessuna `ATTENZIONE` nelle uscite; `corse.log` senza righe di errore.

Non ho trovato frasi che dicono più dei dati, oltre a quella del rilievo 1.

## Aperti

- I 3 mutanti degli spareggi nell'awk ("maggiore o uguale", "minore o uguale", "a0 tolto dal minimo pesante"): si
  decide aggiungendo a `prova_controllo.sh` un caso a parità esatta, per esempio a0 come pesante più basso delle 5
  righe di oggi (come `/tmp/a2-ris6e/rand/1034.txt`, k 96), e uno con il minimo di A2 uguale al massimo di oggi.
  Poi si rilancia `mutanti_controllo.sh` sistemato. Oggi la prova dice di non coprirli, quindi non sono rilievi.
- `mutanti_verdetto.py` (63 su 63): da rilanciare se serve rivederlo. Il codice non ha il difetto del rilievo 1.
