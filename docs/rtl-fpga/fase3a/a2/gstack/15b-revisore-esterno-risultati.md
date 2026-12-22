# A2, revisore esterno su RISULTATI-A2.md (commit b28c687c), 22/12/2026

## Cosa ha verificato / cosa NON ha verificato

- **Verificato, con un programma mio** (`/tmp/a2-ris2e/conto.py`, scritto da capo: non usa `otto.py` né `verdetto.py`):
  - legge le 22 uscite in `risultati/a2-misura/` e rifà i byte a blocchi da 64 B, t_x `lo` e `hi`, i margini, i campi,
    la scelta della divisione di oggi e i confronti;
  - rifà la tabella del verdetto, la tabella "Da dove viene il guadagno", la tabella lr10, i 375 MHz, i VCPL senza
    spostamento, la tabella t_x, le matrici, i byte, i rumori d'ordine e il numero "per caso" (una simulazione mia,
    con un altro seme).
- **Rifatto con i programmi del repo** (veloci, permessi):
  - `verdetto.py` sull'ingresso: uguale a `a2-verdetto.txt`;
  - `otto.py --matrice` sulle 22 uscite e sui 2 capi di lr10: uguale ai file salvati in `a2-otto/`;
  - `otto.awk`: uguale a `otto.py` su 24 file su 24;
  - `impacchetta.py` su `/tmp/a2/c64/rocket.fnx` (sha `cc58e734...`): sha256 dell'uscita `a451a2f9bd10dbab...`, come
    scrive il documento.
- **Controllo dell'awk:** ho provato `prova_controllo.sh`, 6 mutanti dell'awk e 4 ingressi sbagliati in più.
- **NON verificato:**
  - la formula di t_x della fase 3a: l'ho rifatta dalle parti che `otto.py` stampa (scrittura, attesa, lettura, K, ΔS),
    con le costanti stampate in testa ai file, e ridà i TX_NS al ns. Non ho riletto la sua derivazione;
  - che oggi a0 sia davvero KaHyPar con il seme 1, cioè uguale a oggi (b) s1: l'ho visto solo nel codice di `misura.py`
    (`divisione_oggi`);
  - le compilazioni stesse: non ho lanciato `misura.py` né `corse.sh`;
  - non ho letto `docs/rtl-fpga/fase3a/a2/gstack/`, come chiesto.

## Esito: PULITO (CRITICO 0, ALTO 0, MEDIO 2, BASSO 3)

## Confermati (numeri rifatti, uguali al documento)

1. **Tabella del verdetto** (il mio conto, alla 4ª cifra uguale a `a2-verdetto.txt` e a `a2-verdetto-controllo.txt`):
   - k 80: oggi (a) pesante 0,9984-1,0329, leggero 1,2008-1,2422;
     A2 (a) 1,2341-1,4281 / 1,4055-1,6264, meglio / meglio;
     A2 (b) 1,1306-1,4251 / 1,2905-1,6210, meglio / meglio.
   - k 96: oggi (b) 1,0720-1,2237 / 1,2957-1,4718 (oggi (a) ha il minimo 1,0672, più basso: la scelta (b) è giusta);
     A2 (a) 1,4111-1,5982 / 1,6071-1,8201, meglio / meglio;
     A2 (b) 1,1981-1,2307 / 1,3675-1,4020, uguale / uguale.
   - Verdetto: A2 tiene.
2. **"Da dove viene il guadagno"**, caso pesante, per ordine a0-a2:
   - k 80: solo il t_x di A2 1,1300-1,1690 (meglio); solo il VCPL di A2 1,0904-1,2618 (meglio).
   - k 96: solo il t_x 1,2079-1,3850 (**uguale**, perché 1,2079 < 1,2237); solo il VCPL 1,2468-1,4121 (meglio).
   - Tutto come nel documento.
3. **Sensibilità a t_x:**
   - con tutti i t_x × 1,5, × 2, × 2,5 e × 3,2, con t_x uguali per tutti (1, 5, 10, 20 e 30 µs) e con i t_x di A2
     presi uguali a quelli di oggi, il verdetto resta "A2 tiene";
   - con i t_x × 2, il caso peggiore di A2 (a) a k 80 vale 0,908 (il documento dice 0,91).
4. **Differenze:** 1,23 − 1,03 = 0,20 e 1,41 − 1,22 = 0,19; i campi 0,20-0,43 e 0,19-0,53 (1,4281 − 0,9984 = 0,43 e
   1,5982 − 1,0720 = 0,53).
5. **Numero "per caso":**
   - la mia simulazione (200.000 prove, seme 7) dà 12,68 % a k 80 e 5,60 % a k 96, contro 12,57 % e 5,48 %: la
     differenza sta nel rumore della simulazione;
   - sa = 0,0183 e 0,0977 (k 80), 0,0882 e 0,0963 (k 96); sb = 0,0341 a k 80 e 0 a k 96;
   - il prodotto 0,1257 × 0,0548 = 0,69 %.
6. **Matrice di oggi:** uguale cella per cella alla tabella del documento.
   - Le righe 3 e 6 di A2 sono come scritto, le altre 6 uguali a quelle di oggi; in tutto 34.865 e 20.165 parole.
   - Byte: 35.840 / 9.792 / 8.960 oggi e 8.960 / 5.632 / 5.312 con A2.
   - Contatori 15.694 → 994; registri nuovi 140; parole strette 10.315.
7. **Divisioni:**
   - in (a) le matrici dei 3 ordini sono identiche (oggi e A2, k 80 e k 96);
   - in (b) la matrice di ogni seme è uguale a k 80 e a k 96;
   - i km1 sono come scritto.
8. **t_x:**
   - fase 3a: 5.708-13.923 ns, cioè 5,71-13,92 µs;
   - oggi 5,73-10,82 µs e A2 3,56-7,51 µs;
   - −3,10 e −3,31 µs; scrittura da 2.713 a 834 ns.
9. **VCPL:**
   - tutti i campi della tabella sono giusti;
   - per FPGA a k 96 a0: oggi la FPGA 3 vale 5.135; con A2 la FPGA 3 vale 4.124 e la FPGA 2 4.605;
   - istruzioni 2.178.792 → 2.210.472 (+1,45 %); anche la FPGA 3 da sola sale (263.269 → 265.800);
   - "3 casi su 6" con k 80 sotto k 96: giusto.
10. **375 MHz e VCPL senza spostamento:**
    - 375 MHz: A2 (a) 1,851-2,440 e 2,117-2,730, oggi (a) 1,498-1,863 e 1,601-2,208;
    - VCPL senza spostamento: come scritto.
11. **lr10:**
    - fase 3a 0,141-0,938 e 0,167-1,112;
    - oggi 0,564-0,936 e 0,668-1,109;
    - "non toglie niente" con il VCPL di A2 0,651-1,081 e 0,745-1,236;
    - "toglie la stessa parte" 1,173-1,423 e 1,342-1,627: tutto giusto;
    - anche con l'ordine A2 peggiore a k 80 (VCPL 5.763), il pesante di lr10 vale 1,07: resta sopra 1.
12. **Controlli dichiarati:**
    - nessuna riga `ATTENZIONE`, e `parole_conto_mio` = `parole_scambiate` in tutti e 22 i file;
    - nessuna `FALLITA` nel log, e `corse.sh` sposta il `.txt` solo se l'uscita è 0;
    - 3 riavvii e il limite di 2 h, come nel log; A2 k 96 b s2 è "divisione riusata da div-A2-s2.pkl", come nel suo
      `.log`;
    - `uguali.py` dà OK;
    - oggi a0 dà 6.084 e 5.135, come `dati.txt` r. 10-11; il piano alle r. 15-16 dice 5.058 contro 5.376.
13. **Etichette:** VCPL MISURATI; t_x, margini, "per caso" e lr10 STIMATI. Sono giuste.
14. **`controllo_verdetto.awk` sui dati veri:** rifà la regola del piano come la scrive il piano.
    - Margine 250 × (ciclo − t_x) / VCPL; oggi (b) = a0 + s2 + s3.
    - Scelta con minimo, poi massimo, poi (a).
    - "Meglio" nel pesante e non "peggio" nel leggero, almeno una divisione, e i due k.
    - Sull'ingresso vero dà lo stesso esito di `verdetto.py` e del mio conto.
    - Si ferma con 2 sui 5 casi di `prova_controllo.sh`.

## Rilievi

### MEDIO 1. Il "passa" di A2 (a) poggia su una sola divisione, e il documento non lo dice

- **Prova:** tutte e 6 le compilazioni A2 (a) hanno km1 114.519 e matrici identiche.
  - È una sola divisione, quella di oggi con il seme 1 (`misura.py`, `divisione_oggi`).
  - Il documento stesso scrive che a k 96 "il solo t_x non basta" e che il "passa" regge sul calo del VCPL.
- **Cosa dicono gli altri dati:** sulle divisioni nuove del circuito impacchettato, A2 (b) a k 96, quel calo non c'è
  (5.781-5.900 contro oggi (b) 5.135-5.798).
  - In ognuna delle 3 A2 (b) una sola FPGA sta a 5.781-5.900 e le altre a 3.401-4.162 (`vcpl_fpga` nei file).
  - Quindi il calo del VCPL è visto su 1 divisione su 4. Non si sa se viene da "dividere prima e poi impacchettare" o
    da quella divisione.
- **Cosa scrive il documento:** "si divide prima di impacchettare, poi si impacchetta dentro ogni FPGA", come passo
  generale del compilatore da passare al thread del compilatore. Fra le cose NON verificate non c'è "una sola
  divisione".
- **Il verdetto resta:** segue la regola del piano, che definisce (a) proprio così. Manca la frase sul limite.
- **Cosa lo decide:** compilare A2 con la divisione fissata di oggi s2 e di oggi s3 (dividere prima e poi
  impacchettare), a k 96 e a k 80. Bastano a0 o i 3 ordini: 4-12 compilazioni da 10-15 min, gratis, su questa macchina.

### MEDIO 2. `controllo_verdetto.awk` non si ferma su numeri non validi

Il documento scrive "si ferma con 2 su ingressi sbagliati", ma vale solo per i 5 casi provati. Comandi eseguiti
(mawk 1.3.4):

| Ingresso cambiato | awk | `verdetto.py` |
| --- | --- | --- |
| t_x pesante di `A2 96 b s3` = `inf` | stampa `A2 (b): pesante -inf-1.2307`, poi "CONTROLLO: A2 tiene", **uscita 0** | "numero non finito", uscita 2 |
| t_x di `oggi 96 a a0` = `nan nan` | stampa `oggi (a) pesante nan-nan`, poi "CONTROLLO: piano B", **uscita 0** | si ferma |
| `3559.72xyz 7509.68ns` | "CONTROLLO: A2 tiene", **uscita 0** | "numeri non validi", uscita 2 |

- Sull'ingresso vero l'awk è giusto (i numeri sono confermati sopra): oggi non cambia niente.
- Come secondo conto, però, dà un esito con uscita 0 su un ingresso guasto.
- **Correzione:** controllare `$6` e `$7` con una regex numerica (come per `$5`). Poi scrivere nel documento quali
  ingressi sono provati, oppure aggiungere i casi `inf`, `nan` e testo a `prova_controllo.sh`.

### BASSO 1. "Con la divisione rifatta (b) no" vale a k 96, non a k 80

- A k 80, A2 (b) vale 5.009 e 5.741: tutti e due sotto il minimo di oggi (b), 6.084.
- La frase (sez. 2, "VCPL") porta solo l'esempio di k 96.
- **Correzione:** "a k 96 no; a k 80 2 semi su 3 sotto oggi (b)".

### BASSO 2. Dopo un FERMO, l'awk stampa lo stesso un verdetto intero

- **Caso:** `{ cat ingresso; tail -1 ingresso; }`, cioè l'ultima riga ripetuta. L'awk stampa:
  - "FERMO: riga sconosciuta o doppia";
  - poi tutto il conto e "CONTROLLO: A2 tiene";
  - esce con 2.
- **Perché:** in awk, `exit` dentro una regola fa girare lo stesso il blocco `END`. Lì `nv` vale già 22, quindi il
  conto va fino in fondo.
- L'uscita 2 è giusta, ma chi legge solo il testo vede un verdetto.
- **Correzione:** una variabile `fermo` messa nel blocco principale e controllata all'inizio di `END`.

### BASSO 3. `prova_controllo.sh` non prova il controllo delle righe doppie, né la regola

Mutanti dell'awk provati con `prova_controllo.sh` (copie in `/tmp/a2-ris2e/mut/`):

| Mutante | Esito della prova |
| --- | --- |
| M1: tolto `\|\| (id in vista)` | **OK**: il caso "doppia" aggiunge una 23ª riga e lo ferma il conto `nv != 22`, non il controllo delle doppie |
| M2: tolta la condizione `cl != "peggio"` | **OK** |
| M3: `>=` e `<=` nei confronti | **OK** |
| M4: regola di parità rovesciata | **OK** |
| M5: tolto il controllo leggero ≤ pesante | **OK** |
| M6: "tiene" sempre | **OK** |

- Con M1, un ingresso dove `A2 96 b s3` è sostituita da una seconda `A2 96 b s2` (22 righe) dà "CONTROLLO: A2 tiene",
  con uscita 0. L'awk originale invece si ferma.
- La prova fa quello che dice (si ferma sui 5 ingressi e l'uscita è uguale a quella salvata).
- Però la regola la controlla solo con la regressione sull'ingresso vero. Il file atteso
  (`a2-verdetto-controllo.txt`) l'ha scritto l'awk stesso.
- Il valore indipendente dell'awk sta nel confronto con `verdetto.py`. Il documento non dice di più, quindi BASSO.
- **Correzione:**
  - il caso "doppia" sostituisce una riga invece di aggiungerla;
  - un caso a mano con il leggero "peggio";
  - un caso a mano di parità.

## Aperti

1. Se il calo del VCPL di A2 (a) dipende dalla divisione: lo decidono le compilazioni del MEDIO 1. A k 96 il verdetto
   dipende da questo calo.
2. Perché scende il VCPL: lo decide la prova che il documento propone (impacchettare solo `mbus` o solo `sbus`). Si può
   fare insieme alla 1.
3. Che oggi a0 sia uguale a oggi (b) con il seme 1: lo dice il codice (`divisione_oggi` = KaHyPar con il seme di
   default). Lo deciderebbe una divisione rifatta con `seme=1` e il confronto di `blocco_pozzo`. Non l'ho lanciata,
   perché vuol dire usare `misura.py`.
