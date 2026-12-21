# A2, giro 9: revisore esterno (seconda opinione) sulle correzioni del giro 8

Diff rivisto: `git diff 9572a363 7b3212b5 -- lab/rtl-fpga/fase3a/a2/ lab/rtl-fpga/fase3a/conto/ docs/rtl-fpga/fase3a/a2/PIANO-A2.md`.
Prove e temporanei in `/tmp/a2-est9/` (`mut_ug.py`, `mut_mis.py`, `mut_otto.py`, `mut_ip.py`, copie in `/tmp/a2-est9/rt/`).

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (comandi eseguiti, sotto):**
  - `uguali.py` contro 12 FNX-IR sbagliati fatti da me, oltre ai 17 mutanti della prova;
  - `misura.py` sul caso a mano (`caso()`), con KaHyPar: riuso e blocco delle divisioni salvate, (a) e (b);
  - `rimescola`, `fissa_per`, `vcpl_senza` contro il loro commento; 12 mutanti di `misura.py` contro `prova_misura.py`;
  - `otto.py --matrice/--vcpl-da` e `otto.awk -v matrice/-v vcpl_da` sulle matrici vere già finite
    (`oggi-k96-a-a0.txt` con i VCPL di `A2-k96-a-a0.txt`), con un caso rifatto a mano; 15 ingressi sbagliati;
    8 mutanti contro `prova_otto.sh`;
  - 7 mutanti di `uguali.py`/`impacchetta.py` contro `prova_impacchetta.py`; il mutante M17i contro
    `prova_verdetto.sh`; `prova_verdetto.sh`, `prova_righe.sh`, `prova_impacchetta.py`, `prova_misura.py` e
    `prova_otto.sh` passano sul codice vero;
  - che `corse.sh` si ferma alla prima compilazione fallita (copia in `/tmp`, python finto);
  - in sola lettura: l'impronta in `/tmp/a2/div/div-oggi.pkl` è quella di `/tmp/a2/c64/rocket.fnx`.
- **NON verificato:**
  - `misura.py` e `corse.sh` sul 64 core (vietato, compilazioni in corso), quindi nemmeno (b) sul 64 core;
  - `mutanti_verdetto.py` intero (solo M17i, a mano);
  - `prova_impacchetta.py` con il file del 64 core (parte 4);
  - niente in `docs/rtl-fpga/fase3a/a2/gstack/`, come chiesto.

## Confermati

1. **uguali.py prende i FNX-IR sbagliati, anche con clock e modulo diversi.** I miei FNX-IR sbagliati, presi tutti
   dal controllo nodo per nodo:
   - clock e modulo cambiati nel testo;
   - un ingresso in più, le uscite in ordine inverso;
   - `count_pacco_1` largo 2 bit;
   - un vecchio contatore rimasto come registro in più;
   - `vnome` di una memoria cambiato;
   - due bit scambiati fra due registri nuovi, in modo coerente (extract, concat e valore iniziale);
   - una memoria in più letta al posto di `m`;
   - un registro nuovo `interno`;
   - un concat con un argomento ripetuto.

   La larghezza di un ingresso cambiata la ferma già `fnx.py`. Il controllo (ordine dei registri al contrario,
   circuito uguale) dà UGUALE, giusto. Non ho trovato un FNX-IR che cambia cosa fa e passi `struttura`. La mappa uno a
   uno parte da next, memw e uscite e controlla ogni foglia (ingresso, registro, `memr`, `extract`), quindi non
   lascia buchi.
2. **misura.py, divisioni salvate.**
   - (a): `div-oggi.pkl` fatta su `mano.fnx` e data a `altro.fnx` (solo il modulo cambiato): `MISURA SI FERMA`,
     uscita 2 (`prova_misura` parte 5).
   - (b): `div-A2-s2.pkl` fatta su `mano.fnx` e data a `altro.fnx` a k 80: si ferma, `ErroreMisura: ... fatta su un
     altro FNX-IR`, uscita 1 (vedi BASSO 1).
   - I pickle vecchi, senza `fnx_sha`, vengono rifiutati (`x.get('fnx_sha')` vale None).
   - Il pickle vero in `/tmp/a2/div/` ha `fnx_sha` uguale allo sha256 di `rocket.fnx` (True).
3. **rimescola, fissa_per e vcpl_senza fanno quello che dice il loro commento.**
   - Il sorteggio dei registri da una prova (`prova_misura` parte 1) e il cambio di nome solo dove `cambia` è vero
     sono presi dai mutanti "senza mescolare" e "rinomina tutti".
   - Il circuito resta lo stesso: rimessi nomi e ordine, il testo è identico.
   - `fissa_per`: l'ordine degli `anticipa` al contrario è preso; la mancanza di FPGA e il numero sbagliato di
     letture anticipate lo fermano.
   - `vcpl_senza`: `sposta.py` ricompila la stessa FPGA, quindi `vcpl_prima` è il VCPL di quella FPGA prima dello
     spostamento. Il massimo fra `vcpl_prima` (dove tenuto) e gli altri VCPL è il VCPL della macchina senza
     spostamento.
   - Sul dato vero `A2-k96-a-a0.txt` (`3:5058->tenuto 2:4605->no`, `vcpl_fpga` con massimo 4605) dà 5058, giusto.
4. **otto.py e otto.awk danno gli stessi numeri con `--matrice`/`--vcpl-da`.** Sulle uscite vere
   (`--matrice oggi-k96-a-a0.txt --vcpl-da A2-k96-a-a0.txt`, righe di `mano.txt` della prova) il `diff` fra i due
   modi è vuoto, in tutte le righe (PCIM, con l'host, margini, lr10).

   **Caso a mano** (L_r = L_w = 1000 ns, B_w = 8,96, B_r = 10, ciclo 1e6 / 27.810 = 35,958 µs):
   - matrice di oggi a blocchi da 64 B: W = 35.840 B, lettore più carico 9.792 B, lettore medio 8.960 B;
   - lo = 1000 + 35.840 / 8,96 + 1000 + 1000 + 8960 / 10 = 7.896 ns, cioè 7,90 µs;
   - hi = 1,5 × (1000 + 4000 + 2000 + 1000 + 979,2) + 404 = 13.872,8 ns, cioè 13,87 µs;
   - margine a 250 MHz con il VCPL di A2 (4605): 250 × (35,958 − 13,873) / 4605 = 1,20 e
     250 × (35,958 − 7,896) / 4605 = 1,52;
   - senza spostamento (5058): 1,09 e 1,39.

   I due programmi stampano proprio `7.90 e 13.87`, `VCPL 4605 ... 250 MHz 1.20-1.52` e `VCPL 5058 ... 1.09-1.39`.

   **Ingressi sbagliati.** Si fermano con 2 nei due modi:
   - una riga `coppie_da_` che manca;
   - un numero non valido (`x`) nella matrice;
   - una riga `vcpl` che manca;
   - un VCPL negativo;
   - `--vcpl-da` senza `--matrice` (python).

   Le eccezioni sono nel BASSO 5.
5. **Le prove prendono gli errori nuovi.**
   - `prova_impacchetta.py` prende questi mutanti: niente controllo di clock e modulo, solo il modulo, solo il
     clock, niente controllo degli zeri davanti, regola dei nomi lasciata libera, clock non copiato da
     `impacchetta`.
   - Il mutante "esiste solo fra i registri" ferma la prova con un `ErroreFnx` non atteso: la prova fallisce, ma per
     un crash.
   - `prova_verdetto.sh` prende M17i (`ERRATO ... manca 'non cambiasse niente: 16.61 %'`).
   - `prova_otto.sh` prende "vcpl-da ignorato", "vcpl_da solo vcpl" (awk), "senza isdigit" e "senza controllo dei
     numeri" (awk).
   - `prova_misura.py` prende 8 mutanti su 12.
   - `corse.sh` (copia, python finto che esce con 3): stampa `FALLITA ... ci si ferma`, esce con 1 dopo la prima
     compilazione e non lascia file `.txt`.
6. **Piano e codice d'accordo.**
   - Sez. 3, i due capi di lr10: `--matrice <A2>` e `--matrice <oggi> --vcpl-da <A2>`, come in `otto.py`/`otto.awk`.
   - Sez. 4, "se una compilazione fallisce ci si ferma": è `corse.sh`.
   - Le 22 compilazioni sono quelle di `corse.sh`.
   - La riga tolta ("il tempo per ciclo si stampa soltanto") non ha più codice: `grep` non trova chi lo stampa.
   - Il codice ha più casi di arresto di quelli scritti nella sez. 4 (`nome`, `zeri`, `esiste`) e più mutanti
     (clock, modulo): è in più, non in contrasto.

## Rilievi

**BASSO 1. Il blocco delle divisioni (b) non è provato da `prova_misura.py`, e in (b) l'arresto è un traceback.**
- Prova: il mutante `fissa=pickle.load(open(salvata, 'rb'))['blocco_pozzo']` al posto di `carica(salvata, sha)`
  lascia `prova_misura.py` a rc = 0. La parte 5 prova l'altro FNX-IR solo con `oggi 96 a a0`, cioè solo con
  `div-oggi.pkl`.
- A mano (`altro.fnx A2 80 b s2` dopo `mano.fnx A2 96 b s2`, stessa cartella): esce con 1, con traceback
  `ErroreMisura`, non con `MISURA SI FERMA` e 2. La corsa si ferma comunque.
- Correzione: in (b) prendere l'`ErroreMisura` attorno a `compila_fpga` e uscire con 2; aggiungere a `prova_misura`
  il caso (b) con l'altro FNX-IR.

**BASSO 2. In (b) l'impronta è quella del file d'ingresso, non del FNX-IR diviso.**
- Prova: dopo `mano.fnx A2 96 b s2` ho cambiato solo gli id dei nodi nuovi in una copia di `impacchetta.py` (+1000).
  `A2 80 b s2` con la copia: rc = 0, `metodo fissa (divisione riusata da div-A2-s2.pkl)`. Il FNX-IR A2 diviso è
  diverso (`testo A2 uguale: False`).
- Se `impacchetta.py`, `catene_mux` o `anticipa` cambiano fra k 96 e k 80, la divisione si riusa in silenzio su un
  altro circuito. Ma resta una divisione valida e uguale per i due k, cioè quello che vuole il piano, quindi l'effetto
  sui numeri è piccolo.
- Correzione: salvare e confrontare `DF.impronta(g)`, il FNX-IR passato a `divisione(g)`.

**BASSO 3. `prova_misura.py` parte 2 non prova due cose che il suo commento promette.**
- Prova:
  - mutante `if t == 'r' and n in pacchi:` (registri nuovi rinominati in A2 a1/a2): rc = 0;
  - mutante `ant = sorted((d['nome'], d['nome'])` (ordine degli `anticipa` come testo e non come numero): rc = 0,
    perché la prova usa solo `anticipa/5` e `anticipa/9`.
- Sul codice vero va bene: `A2-k96-a-a1.txt` ha 140 registri nuovi e le stesse `coppie_da_` di a0. Il primo mutante
  fermerebbe la misura, il secondo darebbe una divisione sbagliata senza fermarsi.
- Correzione: nella parte 2 un registro nuovo rinominato (`..._r1`) e `anticipa/10` accanto ad `anticipa/9`.

**BASSO 4. `prova_otto.sh` (4b) con `--vcpl-da` guarda solo la riga "con lo spostamento", e non prova un VCPL ≤ 0.**
- Prova: il mutante python `vcpl_m['con lo spostamento'] = matrice(...)[3]['con lo spostamento']` (il VCPL senza
  spostamento resta quello della matrice) passa la prova. Passano anche "py senza controllo positivo" e "awk VCPL
  basta non vuoto".
- Il codice vero è giusto: nel caso a mano sopra la riga "senza spostamento" ha 5058, quello di A2.
- Correzione: in (4b) anche `senza spostamento (VCPL 5100)` e un `diff` python/awk; un caso `vcpl 0`.

**BASSO 5. `otto.py` e `otto.awk` non fanno la stessa cosa su alcuni ingressi sbagliati.** Comandi in `/tmp/a2-est9`:

| Ingresso sbagliato | python | awk |
| --- | --- | --- |
| `coppie_da_3` due volte | rc = 0, prende l'ultima (t_x 4,57-8,82) | 2 |
| `vcpl 05135` | rc = 0 | 2 |
| cifra araba `٣` nella matrice (`isdigit`) | rc = 0, la legge come 3 | 2 |
| `²` nella matrice | rc = 1, `ValueError` | non provato |
| file di `--matrice` o `--vcpl-da` che non c'è | rc = 1, `FileNotFoundError` | 2 |
| `vcpl_da` senza matrice | non vale (python esce con 2) | rc = 0, opzione ignorata in silenzio |
| file `--vcpl-da` con solo le righe `vcpl` | 2, vuole anche le `coppie_da_` | rc = 0 |

`misura.py` non scrive mai questi ingressi, quindi sui numeri veri non cambia niente. Correzione:
`re.fullmatch('[0-9]+')` come in `fnx.py`, `except OSError` → 2, in awk fermarsi se c'è `vcpl_da` senza `matrice`.

**BASSO 6 (della corsa, non del codice). Il `corse.sh` in corso non si ferma a un fallimento.**
- È partito alle 22:27 (PID 29482), prima del commit delle 23:17. Bash legge tutto il `for` prima di eseguirlo,
  quindi usa ancora il corpo vecchio, senza `exit 1`.
- Prova: `/tmp/a2-est9/loop.sh` cambiato a metà corsa stampa `vecchio 1/2/3`.
- `misura.py` invece si rilegge a ogni chiamata, quindi è già quello nuovo.
- Se una compilazione fallisce, la corsa stampa `FALLITA` e va avanti. Il `.txt` non si scrive, quindi `righe.py` si
  fermerà dopo. Controllare `corse.log` per `FALLITA`.

## Aperti (e il test che li decide)

- **(b) con semi diversi davvero.** Il mutante `seme=1` fisso in (b) non è preso da nessuna prova. Il codice vero
  fa `seme = int(x.id[1])`. Lo decide, quando ci sono, il confronto fra `A2-k96-b-s1.txt`, `-s2` e `-s3`: `km1` o
  `coppie_da_` devono essere diversi. Oppure un caso nella parte 5 di `prova_misura` con s2 contro s3.
- **`div-oggi.pkl` riscritto alle 23:12, mentre girava `A2 a a1`.** L'impronta è giusta, ma non ho visto il pickle di
  prima. Le quattro uscite finite hanno le stesse `coppie_da_` (a0 e a1, oggi e A2), segno di una sola divisione. Lo
  deciderebbe rifare `oggi 96 a a0` con il pickle di oggi e confrontare le `coppie_da_`: non fatto, perché è una
  compilazione lunga sul 64 core.

## Esito

**PULITO**: 0 CRITICO, 0 ALTO, 0 MEDIO, 6 BASSO.
