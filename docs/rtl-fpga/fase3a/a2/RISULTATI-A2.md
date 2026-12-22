# A2: risultati della misura sul 64 core (serie dal 21/12 alle 22:27 al 22/12 alle 06:15 UTC)

**Verdetto: A2 tiene** (VCPL MISURATI, t_x e quindi margini STIMATI; verdetto dato dal programma della regola,
`lab/rtl-fpga/fase3a/a2/verdetto.py`, e rifatto in un secondo modo indipendente, `a2/controllo_verdetto.awk`:
stesso esito; quanto spesso "passerebbe" per caso se A2 non cambiasse niente: al più 5,48 %, STIMATO, sez. 1).
Impacchettare i contatori da 1 bit, con la
divisione fra FPGA fatta **prima** di impacchettare (divisione (a)), alza il margine verso l'obiettivo del 64 core a
k 80 e a k 96, oltre il rumore del compilatore, sia nel caso pesante sia nel leggero.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (MISURATO, questa macchina, 22/12):** le 22 compilazioni del piano (`PIANO-A2.md` sez. 3-4), tutte
  finite con uscita 0, nessuna `FALLITA` (`lab/rtl-fpga/fase3a/risultati/a2-misura/corse.log`). Uscite in
  `risultati/a2-misura/<circuito>-k<k>-<divisione>-<id>.txt`; ingresso del verdetto in
  `risultati/a2-ingresso-verdetto.txt` (da `a2/righe.py`); verdetto in `risultati/a2-verdetto.txt`; secondo conto in
  `risultati/a2-verdetto-controllo.txt`; conto di t_x e margini per ogni compilazione in `risultati/a2-otto/` (da
  `conto/otto.py --matrice`).
- **Verificato in più (MISURATO, 22/12, dopo il giro 2 di revisione):** 5 compilazioni di A2 e di oggi sulle altre due
  divisioni di oggi (`risultati/a2-misura-extra/`, sez. 1), tutte con uscita 0 (comandi in `a2/corse_extra.sh`).
- **Controlli fatti sulle uscite:**
  - oggi (a) a0 ridà i VCPL della fase 2: 6.084 a k 80 e 5.135 a k 96, come `fase2/numeri/dati.txt` r. 10-11;
  - le 3 divisioni rifatte sono diverse fra loro (km1 di oggi 113.539 / 113.786 / 113.299, di A2 114.816 / 116.080 /
    116.643), e quella di A2 (b) è la stessa a k 80 e a k 96 (stesso km1 e stesse parole per ogni seme), come vuole il
    piano;
  - in (a) i tre ordini dei registri danno la stessa divisione (stesso km1 e stesse parole: 34.865 oggi, 20.165 A2),
    quindi il rumore misurato in (a) è solo quello dell'ordine;
  - nessuna uscita ha la riga `ATTENZIONE` (il conto mio delle parole è uguale a quello del compilatore in tutte e
    22; `righe.py` si sarebbe fermato);
  - `otto.py` e `otto.awk` danno righe identiche su tutte le 22 uscite e sui 2 capi di lr10 (24 su 24);
  - il FNX-IR impacchettato fa la stessa cosa di quello di oggi: struttura uguale nodo per nodo e simulazione uguale
    su 20 semi × 20 cicli (`risultati/a2-uguali-64core.txt`, fatto prima della serie). Quello provato (`a2.fnx`) è
    lo stesso che `misura.py` compila in A2 a0: `impacchetta()` rifatto oggi in memoria dà lo stesso sha256
    (`a451a2f9bd10dbab...`). Gli ordini a1 e a2 sono lo stesso FNX-IR con registri rimescolati e rinominati
    (`rimescola`, provato in `a2/prova_misura.py`), non riprovati con `uguali.py`;
  - `a2/controllo_verdetto.awk` si ferma con 2, senza stampare un verdetto, su 12 ingressi sbagliati, e su 12 casi
    fatti apposta (3 sono spareggi a parità esatta) dà l'esito atteso, lo stesso di `verdetto.py`
    (`a2/prova_controllo.sh`: OK). Mutanti dell'awk: `a2/mutanti_controllo.sh`, uscita in
    `risultati/a2-mutanti-controllo.txt`.
- **STIMATO:** t_x (formula della fase 3a, `lab/rtl-fpga/fase3a/RISULTATI.md`, con i numeri MISURATI della corsa del 21/12) e
  quindi i margini; il numero "per caso" (simulazione del programma, sotto); lr10 (sotto).
- **NON verificato:**
  - **perché** A2 abbassa anche il VCPL (sotto, "VCPL"): è misurato, la causa no;
  - lr10: i suoi byte non sono misurati (non c'è il FNX-IR di lr10), quindi per lr10 c'è solo un intervallo;
  - 8 FPGA insieme e il clock (250 o 375 MHz): come nella fase 3a;
  - gawk: il secondo conto di `otto` gira con mawk 1.3.4, l'unico sulla macchina.
- **Come è andata la serie:** la macchina si è riavviata 3 volte durante la serie e una volta il comando ha toccato
  il suo limite di 2 ore; ogni volta la compilazione in corso è stata buttata (nessuna uscita a metà, perché
  `misura.py` scrive l'uscita solo alla fine) e rifatta. Le 22 uscite sono tutte di una corsa intera. A2 k 96 (b)
  seme 2 ha riusato la divisione `div-A2-s2.pkl` salvata da una corsa interrotta: è la stessa che il seme 2 avrebbe
  rifatto (stesso FNX-IR, stesso seme; `misura.py` controlla sha256 del file e impronta del FNX-IR diviso).

## 1. Il verdetto (VCPL MISURATI, t_x STIMATI; margini = 250 MHz × (35,96 µs − t_x) / VCPL, con lo spostamento)

Ogni campo è il più basso e il più alto di 3 compilazioni dello stesso circuito. Caso pesante = t_x `hi`, caso
leggero = t_x `lo` (sez. 3 del piano).

| k | Oggi (divisione scelta dalla regola) | A2 (a): divisione fatta prima di impacchettare | A2 (b): divisione rifatta |
| --- | --- | --- | --- |
| 80, pesante | (a) 0,998-1,03 | **1,23-1,43, meglio** | 1,13-1,43, meglio |
| 80, leggero | (a) 1,20-1,24 | **1,41-1,63, meglio** | 1,29-1,62, meglio |
| 96, pesante | (b) 1,07-1,22 | **1,41-1,60, meglio** | 1,20-1,23, uguale |
| 96, leggero | (b) 1,30-1,47 | **1,61-1,82, meglio** | 1,37-1,40, uguale |

- A2 passa a k 80 e a k 96 con la divisione (a) ("per caso": 12,57 % a k 80, 5,48 % a k 96, sotto); a k 80 anche con
  la (b). A k 96 la (b) dà "uguale": per questo la
  strada è (a). Come dice il piano (sez. 5, B1), (a) è un passo del compilatore: **si divide prima di impacchettare,
  poi si impacchetta dentro ogni FPGA**. È da passare al thread del compilatore.
- Il caso peggiore di A2 (a) supera il caso migliore di oggi di 0,20 a k 80 (1,23 contro 1,03) e di 0,19 a k 96
  (1,41 contro 1,22), nel caso pesante.
- **Da dove viene il guadagno** (STIMATO, stessi file; per ogni ordine a0-a2, il t_x di un circuito con il VCPL
  dell'altro). Il guadagno ha due parti: t_x più basso (meno byte) e VCPL più basso.

  | k, caso pesante | Oggi (scelta) | Solo il t_x di A2 (VCPL di oggi) | Solo il VCPL di A2 (t_x di oggi) | A2 (a) |
  | --- | --- | --- | --- | --- |
  | 80 | 0,998-1,03 | 1,13-1,17, meglio | 1,09-1,26, meglio | 1,23-1,43 |
  | 96 | 1,07-1,22 | 1,21-1,39, **uguale** | 1,25-1,41, meglio | 1,41-1,60 |

  A k 80 basta ognuna delle due parti. **A k 96 il solo t_x non basta**: il "passa" lì regge anche sul calo del
  VCPL, che è MISURATO ma di cui non si sa il perché (sez. 2). Al contrario, il verdetto non dipende dal valore
  stimato di t_x: il revisore gstack del giro 1 l'ha rifatto con tutti i t_x uguali, con t_x di A2 uguali a quelli
  di oggi, e con tutti i t_x × 1,5 e × 2, e "A2 tiene" resta (`gstack/14c-review-risultati.md`). Il margine assoluto
  invece sì: con i t_x raddoppiati il caso peggiore di A2 a k 80 scende da 1,23 a 0,91.
- **Non vale per una sola divisione** (controllo in più chiesto dal revisore esterno del giro 2, MISURATO il VCPL,
  STIMATO t_x; `risultati/a2-misura-extra/confronto.txt`, da `a2/confronto_extra.py`). Le 6 compilazioni di A2 (a)
  stanno tutte sulla stessa divisione (a0). Si è compilato A2 anche sulle altre due divisioni di oggi (s2 e s3,
  quelle di oggi (b)), con l'ordine di oggi, a k 80 e a k 96: 4 compilazioni più una di oggi su s2 per provare la
  divisione ricostruita (`a2/divisione_da_b.py`), che ridà esattamente il VCPL di prima (5.662). Su ognuna delle 3
  divisioni A2 alza il margine e abbassa il VCPL:

  | Divisione di oggi | k | VCPL oggi → A2 | Pesante oggi → A2 | Leggero oggi → A2 |
  | --- | --- | --- | --- | --- |
  | a0 | 80 | 6.084 → 5.266 | 1,03 → 1,35 (+0,32) | 1,24 → 1,54 (+0,30) |
  | a0 | 96 | 5.135 → 4.605 | 1,22 → 1,54 (+0,32) | 1,47 → 1,76 (+0,29) |
  | s2 | 80 | 6.307 → 4.925 | 0,999 → 1,45 (+0,45) | 1,20 → 1,65 (+0,45) |
  | s2 | 96 | 5.662 → 4.553 | 1,11 → 1,57 (+0,45) | 1,34 → 1,78 (+0,44) |
  | s3 | 80 | 6.504 → 5.964 | 0,956 → 1,19 (+0,24) | 1,16 → 1,36 (+0,20) |
  | s3 | 96 | 5.798 → 5.272 | 1,07 → 1,35 (+0,28) | 1,30 → 1,54 (+0,24) |

  Quindi "si divide prima di impacchettare" funziona su tutte e 3 le divisioni di oggi, non solo su a0, e il calo
  del VCPL c'è in tutte e 6 le coppie (da −8 % a −22 %). Queste sono compilazioni con un solo ordine: su s3 il calo
  (−8 % a k 80, −9 % a k 96) è dentro il rumore d'ordine di A2 visto in (a) (13-16 % fra il più basso e il più alto dei 3 ordini: 4.980-5.763 a k 80, 4.450-5.040 a k 96), quindi
  lì il calo del VCPL da solo non è sicuro. Anche il guadagno di margine va letto con il rumore d'ordine di tutti e
  due i circuiti, preso a ogni k (visto in (a), massimo su minimo dei 3 ordini: A2 +15,7 % a k 80 e +13,3 % a k 96,
  oggi +3,5 % a k 80 e +14,7 % a k 96): mettendo A2 al suo ordine peggiore e oggi al suo migliore, su s2 il guadagno regge in tutti e 4 i casi (k 80 e 96, pesante e leggero), su s3 solo in
  1 su 4 (k 80 pesante: 1,03 contro 0,99). Su s3 quindi il guadagno è probabile ma non provato. Non entrano nel
  verdetto, che resta quello della regola.
- **Quanto spesso A2 "passerebbe" per caso se non cambiasse niente** (STIMATO, simulazione del programma con i
  rumori presi da questi dati): 12,57 % a k 80 e 5,48 % a k 96. Il verdetto vuole tutti e due i k, che usano le
  stesse divisioni: per il verdetto il numero è al più il più piccolo dei due (5,48 %); vale il prodotto (0,69 %)
  se i due k sono indipendenti, ma non lo sono. Il numero poggia su rumori presi da 3 compilazioni per caso, quindi è
  molto incerto (a k 96 il rumore del seme viene 0).
- Il rumore d'ordine è più alto in A2 che oggi (a k 80: 0,098 contro 0,018 di margine; a k 96: 0,096 contro 0,088):
  il programma ne tiene già conto, perché usa il rumore di ogni circuito.

## 2. Cosa cambia dentro: byte, t_x, VCPL

**Parole e byte scambiati per ciclo** (MISURATO, divisione (a), uguali a k 80 e a k 96):

| | Oggi | A2 |
| --- | --- | --- |
| Parole da 16 bit scambiate | 34.865 | 20.165 (−42 %) |
| di cui contatori | 15.694 | 994 |
| Scrittore più carico (a blocchi da 64 B per coppia) | 35.840 B (FPGA 3) | 8.960 B |
| Lettore più carico | 9.792 B | 5.632 B |
| Lettore medio | 8.960 B | 5.312 B |
| Registri nuovi | 0 | 140 |

Le parole di A2 sono esattamente la stima del piano (20.165). La differenza sta tutta nelle righe delle due FPGA dei
contatori: la FPGA 3 (bus `mbus`) mandava 2.539-2.545 parole a ognuna delle altre e ora 619-625; la FPGA 6 (bus
`sbus`) 631-671 e ora 451-491. Le altre 6 righe sono identiche.

**Matrice 8 × 8 vera, divisione (a)** (MISURATO; parole da 16 bit dalla FPGA della riga alla FPGA della colonna;
`coppie_da_<o>` nelle uscite):

Oggi:

| da \ a | 0 | 1 | 2 | 3 | 4 | 5 | 6 | 7 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 0 | 0 | 432 | 261 | 356 | 261 | 261 | 270 | 261 |
| 1 | 353 | 0 | 252 | 292 | 252 | 252 | 260 | 252 |
| 2 | 292 | 292 | 0 | 332 | 292 | 292 | 300 | 292 |
| 3 | 2.544 | 2.539 | 2.539 | 0 | 2.543 | 2.539 | 2.545 | 2.539 |
| 4 | 272 | 272 | 272 | 317 | 0 | 416 | 332 | 272 |
| 5 | 265 | 265 | 265 | 305 | 313 | 0 | 273 | 265 |
| 6 | 631 | 631 | 631 | 671 | 645 | 631 | 0 | 631 |
| 7 | 335 | 335 | 335 | 376 | 335 | 335 | 344 | 0 |

A2: uguale a oggi tranne la riga 3 (624, 619, 619, 0, 623, 619, 625, 619) e la riga 6 (451, 451, 451, 491, 465, 451,
0, 451).

**t_x con 8 FPGA, modo PCIM diretto** (STIMATO dai numeri MISURATI, `risultati/a2-otto/`):

| | Fase 3a (lettore al massimo possibile, 35.840 B) | Oggi, matrice vera | A2 (a), matrice vera |
| --- | --- | --- | --- |
| t_x | 5,71-13,92 µs | 5,73-10,82 µs | 3,56-7,51 µs |

La matrice vera da sola toglie 3,1 µs al caso pesante (l'ipotesi prudente del lettore al massimo); A2 ne toglie
altri 3,3. La scrittura scende da 2,71 a 0,83 µs, perché lo scrittore più carico passa da 35.840 a 8.960 B.

**VCPL** (MISURATO, con lo spostamento): con la divisione (a) A2 abbassa anche il VCPL. I prototipi dei revisori
l'avevano già visto (piano, r. 15-16: 5.058 contro 5.376 senza spostamento); il piano B2 temeva il contrario. Con la
divisione rifatta (b) i campi si sovrappongono a tutti e due i k, quindi con la regola dei campi è "uguale": a k 96
A2 (b) 5.781-5.900 contro oggi (b) 5.135-5.798, a k 80 5.009-6.252 contro 6.084-6.504 (a k 80 due semi su tre stanno
sotto tutti quelli di oggi).

| k | Oggi (a), 3 ordini | A2 (a), 3 ordini | Oggi (b) | A2 (b), 3 semi |
| --- | --- | --- | --- | --- |
| 80 | 6.084-6.294 | 4.980-5.763 | 6.084 (a0), 6.307, 6.504 | 5.009-6.252 |
| 96 | 5.135-5.888 | 4.450-5.040 | 5.135 (a0), 5.662, 5.798 | 5.781-5.900 |

Con l'ordine di oggi (a0) la FPGA più lenta era la 3, quella dei contatori mbus (5.135 a k 96); con A2 la 3 scende
a 4.124 e la più lenta diventa la 2 (4.605). Le istruzioni in tutto salgono dell'1,5 % (2.178.792 → 2.210.472 a
k 96), quindi non è il numero di istruzioni a far scendere il VCPL. Il perché non l'ho verificato: l'ipotesi è che
la FPGA 3 spendesse il suo tempo per mandare 2.540 parole a ognuna delle 7 altre, ma non è misurato.
Strano e scritto così com'è: in 3 casi su 6 di A2 il VCPL a k 80 è più basso che a k 96: (b) seme 1 5.009 contro
5.838, (b) seme 2 5.741 contro 5.781, (a) ordine 1 4.980 contro 5.040. È rumore del compilatore o un effetto di k che non conosco: non cambia il verdetto,
che usa i campi.

## 3. Numeri solo da guardare (non entrano nel verdetto)

**375 MHz** (STIMATO, stessa formula; pesante e leggero, 3 ordini): A2 (a) a k 80 pesante 1,85-2,14 e leggero
2,11-2,44, a k 96 pesante 2,12-2,40 e leggero 2,41-2,73; oggi (a) a k 80 pesante 1,50-1,55 e leggero 1,80-1,86, a
k 96 pesante 1,60-1,84 e leggero 1,93-2,21.

**Senza spostamento** (MISURATO il VCPL): A2 (a) VCPL 5.719-5.888 a k 80 e 4.584-5.164 a k 96; oggi (a) 6.084-6.294 e
5.376-5.948. Lo spostamento conta di più con A2 a k 80 (5.888 → 5.266 in a0) che oggi (6.084 → 6.084).

**lr10, il chip dell'obiettivo** (STIMATO; byte di lr10 = byte del 64 core × 3,32, R5 della fase 3a; a 250 MHz, con
lo spostamento, ordine di oggi a0). Con A2 i byte di lr10 non sono misurati, quindi c'è un intervallo fra due capi:

| k | Fase 3a (lettore al massimo) | Oggi, matrice vera | A2, se in lr10 non toglie niente | A2, se toglie la stessa parte del 64 core |
| --- | --- | --- | --- | --- |
| 80 | 0,14-0,94 | 0,56-0,94 | 0,56-0,94 o 0,65-1,08 | 1,17-1,42 |
| 96 | 0,17-1,11 | 0,67-1,11 | 0,67-1,11 o 0,74-1,24 | 1,34-1,63 |

Il capo "non toglie niente" ha due letture: se in lr10 A2 non toglie parole, forse non toglie nemmeno il calo del
VCPL (che qui sembra legato alla FPGA dei contatori), e allora resta il numero di oggi (0,56 / 0,67); se il VCPL
scende comunque, sono i byte di oggi con il VCPL di A2 (`otto.py --matrice oggi --vcpl-da A2`, file
`risultati/a2-otto/lr10-capo-oggi-byte-k*-a0.txt`). L'altro capo sono byte e VCPL di A2. Se lr10 ha la stessa parte di
contatori stretti del 64 core, con A2 anche lr10 arriva all'obiettivo a 250 MHz a k 80 e a k 96, nel leggero e
anche nel pesante, che nella fase 3a era il punto debole. Se non ce l'ha, il pesante resta sotto 1. Quanto vale davvero si sa
solo con il FNX-IR di lr10.

## 4. Cosa vuol dire e cosa segue

- Il risultato è buono: nel caso pesante a 250 MHz A2 (a) alza il margine del 64 core di 0,20-0,43 a k 80 e di
  0,19-0,53 a k 96 (dal minimo di A2 meno il massimo di oggi al massimo di A2 meno il minimo di oggi), e anche il
  caso più sfavorevole di A2 (1,23 a k 80) sta sopra 1, dove oggi il caso pesante a k 80 sta a 0,998-1,03 (con i
  t_x STIMATI di oggi).
- **Da passare al thread del compilatore** (piano sez. 5, B1): "si divide prima di impacchettare, poi si impacchetta
  dentro ogni FPGA". Il programma che impacchetta (`a2/impacchetta.py`) e la prova che il circuito non cambia
  (`a2/uguali.py`) ci sono già e sono provati.
- **Il punto aperto più grande resta lr10** (tabella sopra): il margine pesante di lr10 con A2 sta fra 0,56-0,74 e
  1,17-1,34 a seconda di quanto A2 toglie in lr10. Lo decide il FNX-IR di lr10, che oggi non c'è.
- I piani B2-B4 non servono: A2 tiene già. B3 (impacchettare tutti i registri stretti) resta un'idea in più: dopo A2
  restano 10.315 parole di registri da meno di 16 bit (contatori compresi) su 20.165.
- **Perché scende il VCPL:** non si sa ancora; si vede su tutte e 3 le divisioni di oggi, su s3 dentro il rumore (sopra). Lo decide una compilazione in più, gratis, su questa macchina: impacchettare solo `sbus`
  (FPGA 6) o solo `mbus` (FPGA 3) e guardare quale FPGA cambia, con e senza spostamento (senza spostamento, a k 96
  con a0, la FPGA 3 resta la più lenta: 5.058 contro 5.376). Non è nel piano: si propone a parte.
