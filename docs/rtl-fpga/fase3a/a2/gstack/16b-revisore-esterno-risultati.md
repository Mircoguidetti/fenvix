# A2, RISULTATI-A2.md (commit f73762cc): revisore esterno, giro 3 (22/12/2026)

Revisore esterno indipendente (un'altra istanza di Claude). Ho ricevuto solo i file e le domande. Non ho letto niente
in `docs/rtl-fpga/fase3a/a2/gstack/`, tranne questo file, che ho scritto io.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (comandi eseguiti, temporanei in `/tmp/a2-ris3e/`):**
  - `divisione_da_b.py`, rilanciato su `/tmp/a2/div/div-oggi.pkl` con `div-oggi-s2.pkl` e `div-oggi-s3.pkl`: la
    sua prova interna passa ("costruzione provata su div-oggi.pkl"; 78.173 registri, 1.457 letture anticipate) e le
    due uscite hanno lo stesso sha256 di `/tmp/a2/divx/div-oggi-s{2,3}-come-a.pkl` (`ca8a00ce…`, `b964fb88…`).
  - Ho letto `misura.py`: in modo `a` la divisione arriva da `divisione_oggi()` → `carica()`, cioè dal file così
    com'è (controllato solo `fnx_sha`), e si usa in `padroni_pacchi` (`fpga_nome`) e in `fissa_per`
    (`blocco_pozzo`, `anticipa`). `divisione_da_b.py` scrive proprio queste chiavi.
  - Le 5 compilazioni in `a2-misura-extra/` sono davvero sulle divisioni s2 e s3 (prova con un mio programma,
    `/tmp/a2-ris3e/prog/mio.py`):
    - `oggi-k96-su-oggi-s2.txt` è uguale riga per riga a `a2-misura/oggi-k96-b-s2.txt`: km1 113.786, VCPL 5.662,
      VCPL per FPGA, istruzioni, matrice 8 × 8. Cambiano solo `divisione/id/metodo`, `secondi` e `picco_mib`;
    - A2 su s2: la matrice 8 × 8 è uguale a quella di oggi s2 in tutte le righe tranne la 1 e la 6 (le FPGA dei
      contatori). A2 su s3: è uguale a quella di oggi s3 tranne la riga 3. Nessun'altra colonna cambia;
    - il km1 sale di 980 su ogni divisione: a0 113.539 → 114.519, s2 113.786 → 114.766, s3 113.299 → 114.279. Le
      parole scendono di 14.700 su ognuna: 34.865 → 20.165, 34.883 → 20.183, 34.744 → 20.044.
  - I 5 file `.otto` di `a2-misura-extra/` e gli 8 `a2-otto/*` che usa la tabella, rifatti con
    `conto/otto.py --matrice`: identici byte per byte (`cmp`).
  - La tabella "Non vale per una sola divisione", rifatta con il mio programma. I byte (scrittore e lettori a
    blocchi da 64 B) li ho contati da capo dalla matrice e sono uguali a quelli di `otto.py`. I margini li ho
    ricalcolati da VCPL e `TX_NS`. Tutti i 36 numeri e i 12 aumenti sono uguali a `confronto.txt` e sono arrotondati
    bene (caso al limite: s3 k80 leggero oggi 1,155024 → "1,16", giusto). I cali del VCPL: −13,4 %, −10,3 %,
    −21,9 %, −19,6 %, −8,3 %, −9,1 %, cioè "da −8 % a −22 %", giusto.
  - `otto.awk` e `otto.py` su tutte le 27 uscite (22 + 5 extra): ogni riga di `otto.awk` si ritrova uguale
    nell'uscita di `otto.py` (27 su 27).
  - Gli altri numeri del documento, ricontrollati sui file: verdetto e campi (`a2-verdetto.txt`,
    `a2-verdetto-controllo.txt`), tabella "da dove viene il guadagno", km1, parole, contatori, stretti (10.315),
    registri nuovi (140), byte 35.840/9.792/8.960 e 8.960/5.632/5.312, t_x 5,73-10,82 e 3,56-7,51, scrittura
    2.713 → 834 ns, VCPL per FPGA (3 → 4.124, la più lenta 2 a 4.605), istruzioni 2.178.792 → 2.210.472 (+1,45 %),
    VCPL con e senza spostamento, 375 MHz, lr10 (0,56-0,94, 0,65-1,08, 1,17-1,42, 0,67-1,11, 0,74-1,24,
    1,34-1,63), "per caso" 12,57 % e 5,48 % (prodotto 0,69 %), rumori 0,098/0,018 e 0,096/0,088, guadagno 0,20-0,43
    e 0,19-0,53, VCPL di fase 2 6.084/5.135 (`fase2/numeri/dati.txt` r. 10-11).
  - `prova_controllo.sh` (originale): "PROVA CONTROLLO: OK". Ci ho fatto girare 30 mutanti miei dell'awk, in una
    copia in `/tmp/a2-ris3e/mut/`; l'awk del repo è rimasto intatto (`cmp`).
- **NON verificato:**
  - non ho lanciato `misura.py` né `corse.sh` (vietato dal compito). Quindi non ho rifatto le compilazioni: mi baso
    sulle loro uscite e sul codice;
  - lo sha256 `a451a2f9bd10dbab…` di `impacchetta()` e `a2-uguali-64core.txt`: non rifatti;
  - il codice di `verdetto.py` (simulazione "per caso", controlli d'ingresso): non letto riga per riga. Ho usato solo
    le sue uscite e la sua regola scritta in cima;
  - quale comando preciso ha lanciato le 5 compilazioni extra: nel repo non c'è uno script, c'è solo la
    descrizione in `confronto_extra.py` (vedi rilievo B1).

## Confermati

1. **Domanda 1, le 5 compilazioni:** sono quello che dice il documento: A2 compilato sulle divisioni s2 e s3 di oggi,
   con l'ordine di oggi (a0, nessun rimescolamento), a k 80 e a k 96, più oggi su s2. Lo provano la matrice (fuori
   dalle FPGA dei contatori è identica a quella di oggi sulla stessa divisione), lo stesso salto di km1 (+980) e lo
   stesso calo di parole (−14.700) su tutte e 3 le divisioni.
2. **`divisione_da_b.py` è corretto:**
   - ricostruisce `anticipa` e `fpga_nome` da `blocco_pozzo` e prima prova la stessa costruzione su `div-oggi.pkl`.
     Il confronto è fra dizionari, quindi prende anche i registri che mancano o in più;
   - rilanciato, dà file identici a quelli usati;
   - `misura.py` usa la divisione così com'è. Su s2 lo prova la compilazione di oggi, uguale in tutto. Su s3 non c'è
     una compilazione di oggi di prova, ma la matrice di A2 su s3 coincide con quella di oggi s3 fuori dalla riga 3,
     e questo non si spiegherebbe se la divisione fosse un'altra.
3. **Tabella della sez. 1, parte nuova:** tutti i numeri sono giusti (rifatti in un secondo modo). "Su ognuna delle
   3 divisioni A2 alza il margine e abbassa il VCPL" è vero in tutte e 6 le coppie.
4. **Le conclusioni della parte nuova non vanno oltre i dati.** Il documento scrive che sono compilazioni con un
   solo ordine e che non entrano nel verdetto. Gli aumenti (+0,20 … +0,45) sono più grandi del rumore d'ordine
   misurato (0,018-0,098 di margine).
5. **Il resto del documento:** non ho trovato numeri, etichette o conclusioni che non tornano con i file (elenco nella
   sezione in cima). Le etichette MISURATO e STIMATO sono messe bene. Le frasi su lr10 sono condizionali ("se") e
   dicono che lr10 non è misurato.
6. **`controllo_verdetto.awk`, letto contro la regola** (`verdetto.py` in cima, `PIANO-A2.md` r. 127-130), è
   corretto:
   - 3 compilazioni per insieme, con a0 dentro oggi (b);
   - "meglio", "peggio" e "uguale" come nella regola, "uguale" anche se i campi si toccano;
   - scelta della divisione di oggi con il minimo pesante, a parità il massimo, a parità (a);
   - "passa" se è "meglio" nel pesante e non "peggio" nel leggero;
   - "tiene" se A2 passa a tutti e due i k.

   Sull'ingresso vero dà lo stesso verdetto di `verdetto.py`. Le frasi del documento "11 ingressi sbagliati → 2" e
   "piano B sui due casi fatti apposta" sono vere: la prova le controlla e passa.

## Rilievi

### M1, MEDIO: `prova_controllo.sh` non prende mutanti dell'awk che cambiano il verdetto

Sui 30 mutanti che ho fatto io, la prova ne prende 13. Dei 17 che lascia passare, 3 sono equivalenti: tolgono il
controllo `nv != 22` o i controlli `n[gb] != 2` / `n[g] != 3`, che `attesa` e `vista` rendono superflui. Gli altri
14 cambiano la regola e la prova resta "OK". I più gravi cambiano il verdetto su ingressi validi:

- **"tiene" con un solo k** (`tiene = 0` all'inizio e `if (passa) tiene = 1`, contro la regola 6 / PIANO r. 130).
  Ingresso: quello vero, con le righe di A2 a k 96 uguali a quelle di oggi (`/tmp/a2-ris3e/solo80.txt`). L'awk
  originale dà `CONTROLLO: piano B`, `verdetto.py` dà `VERDETTO: piano B`, il mutante dà `CONTROLLO: A2 tiene`.
  Con il mutante `prova_controllo.sh` dà "PROVA CONTROLLO: OK";
- **"leggero meglio" al posto di "non peggio"** (`cl == "meglio"`, contro la regola 5 / PIANO r. 127). Ingresso:
  quello vero, con t_x leggero = t_x pesante per A2 (`/tmp/a2-ris3e/leggugu.txt`). L'originale e `verdetto.py`
  danno "A2 tiene" (pesante meglio, leggero uguale), il mutante dà "piano B". La prova resta "OK";
- altri mutanti che la prova non prende:
  - scelta della divisione di oggi con il massimo o con il leggero al posto del minimo pesante (regola 4);
  - a0 tolto dal minimo di oggi (b), nel pesante e nel leggero;
  - `>=` e `<=` al posto di `>` e `<` nei confronti, e i due spareggi;
  - soglia del t_x abbassata a 5 o 100 ns;
  - tetto di 35.000 ns tolto;
  - VCPL 0 accettato: con il mutante l'ingresso con `oggi 80 a a0 0` dà un verdetto ("piano B", uscita 0) invece
    di fermarsi.

Comandi: `/tmp/a2-ris3e/prog/mutanti.py` (elenco ed esiti), più le due prove sopra con `awk -f` e `verdetto.py`.
Perché è MEDIO e non ALTO: l'awk di oggi è giusto, e sull'ingresso vero dà lo stesso verdetto di `verdetto.py`,
quindi "A2 tiene" non cambia. Quello che manca è la difesa contro un errore futuro proprio nelle regole 4-6, che sono
il cuore del verdetto. La frase del documento "9 mutanti dell'awk presi su 9" è vera per quei 9, ma non dice che la
prova non copre "tutti e due i k" e "non peggio". Cosa la chiuderebbe: in `prova_controllo.sh`, tre casi fatti
apposta:

- A2 meglio solo a un k → piano B;
- pesante meglio e leggero uguale → A2 tiene;
- divisione di oggi in cui minimo e massimo scelgono in modo diverso.

Più un VCPL 0 che deve fermare con 2. Poi si rifanno girare i mutanti.

### B1, BASSO: "tutte con uscita 0" per le 5 compilazioni extra non sta scritto in nessun file

`a2-misura-extra/corse.log` ha solo le righe `== ora circuito k divisione`, senza esito. Nel repo non c'è uno
script che le abbia lanciate: `corse.sh` scrive in `a2-misura/`, e `grep su-oggi\|divx a2/` trova solo
`confronto_extra.py`. Il contenuto però è sano: `misura.py` scrive l'uscita solo alla fine, nessuna uscita ha
`ATTENZIONE`, e oggi su s2 ridà l'uscita di prima. Quindi i numeri reggono, ma il "MISURATO, uscita 0" e il comando
esatto non si possono rifare dal repo. Cosa lo chiude: salvare i 5 comandi, con il codice d'uscita, in un file
accanto alle uscite.

## Aperti

- Su s3 manca una compilazione di oggi sulla divisione ricostruita, come quella fatta su s2. La prova indiretta (la
  matrice fuori dalla riga 3) mi basta, ma la deciderebbe solo una compilazione `oggi … a a0 --divisione-oggi
  div-oggi-s3-come-a.pkl`: dovrebbe ridare `oggi-k*-b-s3.txt`.
- Quanto è solido il "+0,24 / +0,45" di una singola compilazione con un solo ordine su s2 e s3: lo deciderebbero gli
  ordini a1 e a2 di A2 anche su s2 e s3. Il documento non lo usa per il verdetto, quindi non è un rilievo.

## Esito

**PULITO**: 0 CRITICO, 0 ALTO, 1 MEDIO (M1), 1 BASSO (B1).
