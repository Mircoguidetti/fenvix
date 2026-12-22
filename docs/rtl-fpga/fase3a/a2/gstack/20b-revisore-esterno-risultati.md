# Revisore esterno (giro 7): `docs/rtl-fpga/fase3a/a2/RISULTATI-A2.md`

Revisore indipendente (un'altra istanza di Claude): ho ricevuto solo i file e la domanda. Non ho letto i file di
`gstack/` con numero 20 o più. Repo al commit 9f3de2b3, ramo `claude/agenti`. Tutti i miei programmi e temporanei
sono in una cartella `mktemp -d` sotto `/tmp` (`/tmp/rev20b.*`), fuori dal repo. Non ho cambiato nessun file del
repo tranne questo (`git status --short` vuoto prima di scriverlo).

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (rifatto con programmi miei, scritti da capo):**
  - il verdetto: un mio programma della regola (`regola.py`, scritto dal docstring di `a2/verdetto.py`, che fa fede)
    sull'ingresso `risultati/a2-ingresso-verdetto.txt` dà gli stessi campi (4 cifre) e "A2 tiene", come
    `risultati/a2-verdetto.txt` e `risultati/a2-verdetto-controllo.txt`;
  - l'ingresso del verdetto contro le uscite grezze: i 22 VCPL uguali a `vcpl` in `risultati/a2-misura/*.txt`, i 22
    coppie di t_x uguali a `TX_NS` in `risultati/a2-otto/*.txt` (diff vuoto);
  - `a2/prova_controllo.sh` eseguito: `PROVA CONTROLLO: OK` (41 s). I 12 casi fatti apposta, rigenerati, passati al
    mio programma: tutti con l'esito atteso; i 3 spareggi sono a parità esatta al bit;
  - `a2/mutanti_controllo.sh` eseguito una volta (11 min 28 s, uscita 0): uscita identica a
    `risultati/a2-mutanti-controllo.txt` (18 su 18 presi, prova di base sulla copia non cambiata OK). In più, per
    conto mio, ognuno dei 18 mutanti applicato all'awk e girato sull'ingresso vero (nessun errore di sintassi: tutti
    escono 0 con un verdetto) e su ogni caso di prova, per vedere quale caso lo prende;
  - sez. 1 "controllo in più" (s2, s3): VCPL e t_x dalle uscite di `risultati/a2-misura-extra/`, margini rifatti, e
    la prova "A2 all'ordine peggiore, oggi al migliore" rifatta in 3 letture del rumore;
  - altri numeri del documento: tabella "da dove viene il guadagno", 375 MHz, senza spostamento, rumori d'ordine
    0,098/0,018/0,096/0,088, scarti 0,20/0,19 e 0,20-0,43/0,19-0,53, km1 e parole, istruzioni (+1,5 %), FPGA più
    lenta a k 96, byte della matrice (35.840 / 9.792 / 8.960 oggi; 8.960 / 5.632 / 5.312 A2), "3 casi su 6" di
    k 80 < k 96, robustezza con t_x × 1,5, × 2, tutti uguali, t_x di A2 = t_x di oggi (resta "A2 tiene"; caso
    peggiore A2 a k 80 con t_x × 2 = 0,908);
  - il "per caso" con una mia simulazione (stesso modello del docstring, codice e semi miei, 200.000 prove):
    k 80 12,68 % e 12,57 %, k 96 5,60 % e 5,45 % (documento: 12,57 % e 5,48 %).
- **NON verificato:** le compilazioni stesse (non le ho rifatte: ore di macchina); la formula di t_x (`conto/otto.py`)
  e i suoi ingressi MISURATI della fase 3a; `righe.py`, `impacchetta.py`, `uguali.py`, `divisione_da_b.py`; la sez. 3
  su lr10; il PIANO-A2 (ho preso la regola da `verdetto.py`, come chiede la domanda).

## Confermati

1. **Il verdetto "A2 tiene" segue dalla regola e dai dati.** Mio programma sull'ingresso vero:
   ```
   k80 oggi(a) p0.9984-1.0329 l1.2008-1.2422 | a:meglio/meglio p1.2341-1.4281 ... | b:meglio/meglio p1.1306-1.4251 ... | passa=True
   k96 oggi(b) p1.0720-1.2237 l1.2957-1.4718 | a:meglio/meglio p1.4111-1.5982 ... | b:uguale/uguale p1.1981-1.2307 ... | passa=True
   VERDETTO A2 tiene
   ```
   Uguale a `a2-verdetto.txt` e `a2-verdetto-controllo.txt`. L'ingresso corrisponde riga per riga alle uscite grezze.
2. **`mutanti_controllo.sh` prova davvero i mutanti, e l'uscita salvata è quella vera.**
   - La copia ha la forma del repo (`fase3a/a2`, `fase3a/risultati`, `fase2/numeri/dati.txt`): `verdetto.py` nella
     copia legge `QUI/../../fase2/numeri/dati.txt` = la copia di `dati.txt`. La prova di base gira prima dei mutanti
     e, se fallisce, lo script esce con 2 senza contare mutanti.
   - Un mutante che non cambia il file (`s.count(da) != 1` o `s.replace(...) == s`) dà `NON APPLICATO`, non fa girare
     la prova e non entra in `presi`, ma entra in `tot`: lo script finisce con uscita diversa da 0. Quindi non può
     risultare preso.
   - Ogni mutante parte dall'awk vero (`$QUI/controllo_verdetto.awk`), non da quello del mutante prima.
   - Nessun comando di `prova_controllo.sh` legge lo standard input del ciclo (tutti hanno file o heredoc propri):
     la lista non viene consumata; infatti girano tutti e 18.
   - La mia esecuzione: uscita uguale a quella salvata (stesse 20 righe dopo l'intestazione), `rc=0`.
   - I mutanti sono presi per il motivo giusto, non per un errore di sintassi: sull'ingresso vero tutti escono 0 con
     un verdetto (16 su 18 danno proprio l'uscita vera). Caso che prende ognuno (mio conto): senza righe doppie →
     dop22; senza leggero → leggero; leggero meglio → toccaleggero, a0leggero, sceltaleggero, leggugu; maggiore o
     uguale → tocca; minore o uguale → toccaleggero; scelta rovesciata e scelta col massimo → a0leggero,
     sceltaleggero, minmax; scelta col leggero → sceltaleggero; senza leggero <= pesante → rovescio; tiene sempre →
     6 casi "piano B"; END senza fermo → doppia, vuota; senza forma dei numeri → nan, testo; VCPL 0 → zero; a0 tolto
     dal minimo pesante → pari_a0; a0 tolto dal minimo leggero → a0leggero; solo k 80 → solo80; solo k 96 → solo96;
     solo divisione (a) → solob.
3. **I casi fatti apposta di `prova_controllo.sh` hanno l'esito atteso dalla regola**, rifatti con il mio programma:
   uguale, leggero, solo80, solo96, pari_a0, tocca → piano B; solob, leggugu, minmax, sceltaleggero, a0leggero,
   toccaleggero → A2 tiene. I 3 spareggi sono a parità esatta (stessi VCPL e t_x, quindi stesso margine al bit):
   - pari_a0: minimo pesante di oggi (a) e (b) = a0 = 0.9999340672370128 in tutti e due; vince il massimo più alto
     (1,40 contro 1,15) → (a); A2 1,30-1,35 contro 1,00-1,40 → uguale → piano B. Giusto per il punto 4.
   - tocca: minimo pesante di A2 (a) = 1.199994840304773 = massimo di oggi (b) (riga a0); "meglio" vuole il minimo
     sopra il massimo → uguale; A2 (b) uguale → piano B. Giusto per il punto 3.
   - toccaleggero: pesante A2 1,3479 > oggi 1,2979 → meglio; massimo leggero di A2 1.3979144192736426 = minimo
     leggero di oggi (a0) → non è peggio → A2 tiene. Giusto per i punti 3 e 5.
4. **Le frasi su s2 e s3 sono vere rispetto ai dati**, se il rumore d'ordine si prende a ogni k (vedi il BASSO sotto).
   Margini rifatti uguali a `confronto.txt` e alla tabella (es. s3 k 80: 0,9557 → 1,1909; s2 k 80: 0,9988 → 1,4472).
   Cali del VCPL: s3 −8,3 % e −9,1 %, s2 −21,9 %, quindi "da −8 % a −22 %" giusto; rumore d'ordine di A2 15,7 % (k 80)
   e 13,3 % (k 96), quindi "13-16 %" giusto. Prova "A2 al peggiore, oggi al migliore" con i rapporti di ogni k
   (A2 5763/4980 e 5040/4450; oggi 6294/6084 e 5888/5135):
   ```
   s2 k80 pesante 1.2506 > 1.0333   leggero 1.4226 > 1.2410
   s2 k96 pesante 1.3822 > 1.2757   leggero 1.5723 > 1.5322      -> s2: 4 su 4
   s3 k80 pesante 1.0291 > 0.9886   leggero 1.1726 < 1.1949
   s3 k96 pesante 1.1895 < 1.2292   leggero 1.3554 < 1.4857      -> s3: 1 su 4 (k 80 pesante, 1,03 contro 0,99)
   ```
   Come nel documento. La conclusione "su s3 probabile ma non provato" e "non entrano nel verdetto" è vera in tutte
   le letture che ho provato.
5. **Altri numeri controllati e giusti**: tabella "solo t_x" (1,13-1,17; 1,21-1,39 → uguale contro 1,07-1,22) e
   "solo VCPL" (1,09-1,26; 1,25-1,41); 375 MHz (tutti gli 8 campi); senza spostamento (5.719-5.888, 4.584-5.164,
   6.084-6.294, 5.376-5.948); byte della matrice a blocchi da 64 B; VCPL di a0 = `fase2/numeri/dati.txt` r. 10-11
   (6.084 e 5.135); "3 casi su 6" (a1, s1, s2); robustezza a t_x × 1,5, × 2, uguali, di oggi; il "per caso" con una
   simulazione mia vicina a quella del programma (scarto 0,1-0,15 punti, dentro il rumore della simulazione).

## Corretti (con la prova)

1. **BASSO — la parentesi sul rumore non è quella usata nel conto.** Il testo dice "(visto in (a): VCPL fino a
   +16 % per A2 e fino a +15 % per oggi)" e poi "su s3 solo in 1 su 4 (k 80 pesante: 1,03 contro 0,99)". Lo 0,99 viene
   dal rumore di oggi **a k 80**, +3,45 % (6294/6084), non da +15 %. Con i numeri scritti nella parentesi, applicati
   come scritti, il conto dà un'altra cosa:
   ```
   rumore A2 +16 %, oggi +15 %:      s3 k80 pesante 1.0266 < 1.0990  -> s3: 0 su 4; s2 k96 leggero 1.5352 < 1.5366 -> s2: 3 su 4
   massimi esatti (15,72 %, 14,66 %): s3 k80 pesante 1.0291 < 1.0958  -> s3: 0 su 4; s2: 4 su 4
   ```
   (programma `extra.py` nella mia cartella temporanea; t_x da `a2-misura-extra/*.otto` e `a2-otto/oggi-k*-b-s*.txt`.)
   Le frasi sono vere con il rumore preso a ogni k, che è la lettura naturale ("al suo ordine peggiore" a quel k), ma
   chi rifà il conto con i numeri della parentesi trova "s3: 0 su 4". Correzione suggerita: scrivere i rumori per k
   (A2 +15,7 % a k 80 e +13,3 % a k 96; oggi +3,4 % a k 80 e +14,7 % a k 96) e che la prova li usa per k. Non cambia
   né il verdetto né la conclusione su s3 (non provato in ogni lettura).

## Aperti (non sono rilievi)

- `controllo_verdetto.awk` si ferma su una riga vuota (caso `vuota` di `prova_controllo.sh`), mentre `verdetto.py`
  la salta (`if not r: continue`); l'awk scarta anche t_x sopra 35.000 ns, `verdetto.py` no. Sull'ingresso vero non
  conta (nessuna riga vuota, nessun t_x così alto) e il documento non dice che i controlli d'ingresso sono uguali, ma
  "ingresso sbagliato" per l'awk non è la stessa cosa che per il programma che fa fede.
- Nessun caso di prova distingue l'ultimo spareggio del punto 4 ("a parità (a)") da "a parità (b)": in
  `toccaleggero` (a) e (b) hanno campi uguali anche nel leggero, quindi la scelta non cambia l'esito. Il documento
  non dice di provarlo; lo segnalo solo come spazio scoperto.

## Esito

Rilievi: CRITICO 0, ALTO 0, MEDIO 0, BASSO 1 (parentesi del rumore nella parte s2/s3).

**PULITO** (zero CRITICO e zero ALTO provati).
