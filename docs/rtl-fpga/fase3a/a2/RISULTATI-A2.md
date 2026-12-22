# A2: risultati della misura sul 64 core (22/12/2026)

**Verdetto: A2 tiene** (MISURATO con il programma della regola, `lab/rtl-fpga/fase3a/a2/verdetto.py`, e rifatto in
un secondo modo indipendente, `a2/controllo_verdetto.awk`: stesso esito). Impacchettare i contatori da 1 bit, con la
divisione fra FPGA fatta **prima** di impacchettare (divisione (a)), alza il margine verso l'obiettivo del 64 core a
k 80 e a k 96, oltre il rumore del compilatore, sia nel caso pesante sia nel leggero.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (MISURATO, questa macchina, 22/12):** le 22 compilazioni del piano (`PIANO-A2.md` sez. 3-4), tutte
  finite con uscita 0, nessuna `FALLITA` (`lab/rtl-fpga/fase3a/risultati/a2-misura/corse.log`). Uscite in
  `risultati/a2-misura/<circuito>-k<k>-<divisione>-<id>.txt`; ingresso del verdetto in
  `risultati/a2-ingresso-verdetto.txt` (da `a2/righe.py`); verdetto in `risultati/a2-verdetto.txt`; secondo conto in
  `risultati/a2-verdetto-controllo.txt`; conto di t_x e margini per ogni compilazione in `risultati/a2-otto/` (da
  `conto/otto.py --matrice`).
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
    su 20 semi × 20 cicli (`risultati/a2-uguali-64core.txt`, fatto prima della serie).
- **STIMATO:** t_x (formula della fase 3a, `fase3a/RISULTATI.md`, con i numeri MISURATI della corsa del 21/12) e
  quindi i margini; il numero "per caso" (simulazione del programma, sotto); lr10 (sotto).
- **NON verificato:**
  - **perché** A2 abbassa anche il VCPL (sotto, "VCPL"): è misurato, la causa no;
  - lr10: i suoi byte non sono misurati (non c'è il FNX-IR di lr10), quindi per lr10 c'è solo un intervallo;
  - 8 FPGA insieme e il clock (250 o 375 MHz): come nella fase 3a;
  - gawk: il secondo conto di `otto` gira con mawk 1.3.4, l'unico sulla macchina.
- **Come è andata la serie:** la macchina si è riavviata 3 volte durante la serie e una volta il comando ha toccato
  il suo limite di 2 ore; ogni volta la compilazione in corso è stata buttata (nessuna uscita a metà, perché
  `misura.py` scrive l'uscita solo alla fine) e rifatta da capo. Le 22 uscite sono tutte di una corsa intera.

## 1. Il verdetto (MISURATO; margini = 250 MHz × (35,96 µs − t_x) / VCPL, con lo spostamento)

Ogni campo è il più basso e il più alto di 3 compilazioni dello stesso circuito. Caso pesante = t_x `hi`, caso
leggero = t_x `lo` (sez. 3 del piano).

| k | Oggi (divisione scelta dalla regola) | A2 (a): divisione fatta prima di impacchettare | A2 (b): divisione rifatta |
| --- | --- | --- | --- |
| 80, pesante | (a) 1,00-1,03 | **1,23-1,43, meglio** | 1,13-1,43, meglio |
| 80, leggero | (a) 1,20-1,24 | **1,41-1,63, meglio** | 1,29-1,62, meglio |
| 96, pesante | (b) 1,07-1,22 | **1,41-1,60, meglio** | 1,20-1,23, uguale |
| 96, leggero | (b) 1,30-1,47 | **1,61-1,82, meglio** | 1,37-1,40, uguale |

- A2 passa a k 80 e a k 96 con la divisione (a); a k 80 anche con la (b). A k 96 la (b) dà "uguale": per questo la
  strada è (a). Come dice il piano (sez. 5, B1), (a) è un passo del compilatore: **si divide prima di impacchettare,
  poi si impacchetta dentro ogni FPGA**. È da passare al thread del compilatore.
- Il caso peggiore di A2 (a) supera il caso migliore di oggi di 0,20 a k 80 (1,23 contro 1,03) e di 0,19 a k 96
  (1,41 contro 1,22).
- **Quanto spesso A2 "passerebbe" per caso se non cambiasse niente** (STIMATO, simulazione del programma con i
  rumori presi da questi dati): 12,57 % a k 80 e 5,48 % a k 96. Il verdetto vuole tutti e due i k, che usano le
  stesse divisioni: per il verdetto il numero sta fra il prodotto (0,69 %) e il più piccolo dei due (5,48 %).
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

**VCPL** (MISURATO, con lo spostamento): A2 lo abbassa anche, cosa che il piano non si aspettava (temeva il
contrario, B2).

| k | Oggi (a), 3 ordini | A2 (a), 3 ordini | Oggi (b) | A2 (b), 3 semi |
| --- | --- | --- | --- | --- |
| 80 | 6.084-6.294 | 4.980-5.763 | 6.084 (a0), 6.307, 6.504 | 5.009-6.252 |
| 96 | 5.135-5.888 | 4.450-5.040 | 5.135 (a0), 5.662, 5.798 | 5.781-5.900 |

Con l'ordine di oggi (a0) la FPGA più lenta era la 3, quella dei contatori mbus (5.135 a k 96); con A2 la 3 scende
a 4.124 e la più lenta diventa la 2 (4.605). Le istruzioni in tutto salgono dell'1,5 % (2.178.792 → 2.210.472 a
k 96), quindi non è il numero di istruzioni a far scendere il VCPL. Il perché non l'ho verificato: l'ipotesi è che
la FPGA 3 spendesse il suo tempo per mandare 2.540 parole a ognuna delle 7 altre, ma non è misurato.
Strano e scritto così com'è: per A2 (b) seme 1 e per A2 (a) ordine 1 il VCPL a k 80 è più basso che a k 96 (5.009
contro 5.838; 4.980 contro 5.040). È rumore del compilatore o un effetto di k che non conosco: non cambia il verdetto,
che usa i campi.

## 3. Numeri solo da guardare (non entrano nel verdetto)

**375 MHz** (STIMATO, stessa formula): A2 (a) 1,85-2,44 a k 80 e 2,12-2,73 a k 96; oggi (a) 1,50-1,86 e 1,60-2,21.

**Senza spostamento** (MISURATO il VCPL): A2 (a) VCPL 5.719-5.888 a k 80 e 4.584-5.164 a k 96; oggi (a) 6.084-6.294 e
5.376-5.948. Lo spostamento conta di più con A2 a k 80 (5.888 → 5.266 in a0) che oggi (6.084 → 6.084).

**lr10, il chip dell'obiettivo** (STIMATO; byte di lr10 = byte del 64 core × 3,32, R5 della fase 3a; a 250 MHz, con
lo spostamento, ordine di oggi a0). Con A2 i byte di lr10 non sono misurati, quindi c'è un intervallo fra due capi:

| k | Fase 3a (lettore al massimo) | Oggi, matrice vera | A2, se in lr10 non toglie niente | A2, se toglie la stessa parte del 64 core |
| --- | --- | --- | --- | --- |
| 80 | 0,14-0,94 | 0,56-0,94 | 0,65-1,08 | 1,17-1,42 |
| 96 | 0,17-1,11 | 0,67-1,11 | 0,74-1,24 | 1,34-1,63 |

Il capo "non toglie niente" sono i byte di oggi con il VCPL di A2 (`otto.py --matrice oggi --vcpl-da A2`, file
`risultati/a2-otto/lr10-capo-oggi-byte-k*-a0.txt`); l'altro sono byte e VCPL di A2. Se lr10 ha la stessa parte di
contatori stretti del 64 core, con A2 anche lr10 arriva all'obiettivo a 250 MHz a k 80 e a k 96, nel leggero e
anche nel pesante, che nella fase 3a era il punto debole. Se non ce l'ha, il pesante resta sotto 1. Quanto vale davvero si sa
solo con il FNX-IR di lr10.

## 4. Cosa vuol dire e cosa segue

- Il risultato è buono: A2 alza il margine del 64 core a 250 MHz di 0,20-0,40 a k 80 e di 0,19-0,53 a k 96 (campo di A2 (a) meno campo di oggi), e anche il caso più sfavorevole
  di A2 (1,23 a k 80) sta sopra 1, dove oggi il caso pesante a k 80 sta a 1,00-1,03.
- **Da passare al thread del compilatore** (piano sez. 5, B1): "si divide prima di impacchettare, poi si impacchetta
  dentro ogni FPGA". Il programma che impacchetta (`a2/impacchetta.py`) e la prova che il circuito non cambia
  (`a2/uguali.py`) ci sono già e sono provati.
- **Il punto aperto più grande resta lr10** (tabella sopra): il margine pesante di lr10 con A2 sta fra 0,65-0,74 e
  1,17-1,34 a seconda di quanto A2 toglie in lr10. Lo decide il FNX-IR di lr10, che oggi non c'è.
- I piani B2-B4 non servono: A2 tiene già. B3 (impacchettare tutti i registri stretti) resta un'idea in più: dopo A2
  restano 10.315 parole di registri da meno di 16 bit (contatori compresi) su 20.165.
