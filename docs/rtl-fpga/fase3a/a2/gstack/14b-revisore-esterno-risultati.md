# Revisore esterno (seconda opinione) su `RISULTATI-A2.md` (22/12/2026)

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (comandi eseguiti su questa macchina, temporanei in `/tmp/a2-ris1e/`):**
  - margini, campi e verdetto rifatti con un mio programma (`/tmp/a2-ris1e/mio.py`, scritto da capo), che parte
    dalle 22 uscite `risultati/a2-misura/*.txt` e dagli ingressi della corsa (M1 288, M2 343, b(1) 3, B_r 12,60,
    B_w 14,31, letti a mano da `corsa-21-12.txt` e `taratura.txt`), con t_x calcolato da me dalla matrice (non da
    `otto.py`). Esito: **A2 tiene**, con gli stessi campi di `a2-verdetto.txt` a tutte le cifre stampate;
  - `righe.py`, `verdetto.py` e `controllo_verdetto.awk` rilanciati: uscite identiche byte per byte ai file salvati
    (`a2-ingresso-verdetto.txt`, `a2-verdetto.txt`, `a2-verdetto-controllo.txt`);
  - `otto.py --matrice` rilanciato sulle 22 uscite e sui 2 capi di lr10: identico ai file in `a2-otto/`; confronto
    con `otto.awk` (stesse righe dopo la stessa normalizzazione di `prova_otto.sh`): 24 su 24;
  - lr10 rifatto con un mio programma (`/tmp/a2-ris1e/lr10.py`): tutti gli 8 campi della tabella sez. 3 uguali;
  - parole, byte, matrice, istruzioni, VCPL per FPGA, km1, `corse.log`, `a2-uguali-64core.txt`, versione di awk.
- **NON verificato:** non ho lanciato `misura.py` né `corse.sh` (vietato dalla domanda): i VCPL e le matrici li
  prendo dai file come sono. Non ho rifatto la simulazione del numero "per caso" con un mio programma (ho
  controllato solo i rumori sa che la alimentano e il prodotto 0,69 %). Non ho letto `docs/rtl-fpga/fase3a/a2/gstack/`.

## Confermati

1. **Verdetto e tabella sez. 1.** Mio conto: k 80 oggi (a) pesante 0,9984-1,0329, leggero 1,2008-1,2422 (oggi (b)
   0,9557-1,0329, quindi la regola sceglie (a)); A2 (a) 1,2341-1,4281 / 1,4055-1,6264 meglio/meglio; A2 (b)
   1,1306-1,4251 / 1,2905-1,6210 meglio/meglio. k 96 oggi (a) 1,0672-1,2237, oggi (b) 1,0720-1,2237 → (b); A2 (a)
   1,4111-1,5982 / 1,6071-1,8201 meglio/meglio; A2 (b) 1,1981-1,2307 / 1,3675-1,4020 uguale/uguale. Tutti i 16 campi
   della tabella e le etichette (divisione scelta, meglio/uguale) sono giusti.
2. "Caso peggiore di A2 (a) supera il migliore di oggi di 0,20 e 0,19": 0,201 e 0,187. Giusto.
3. Rumore d'ordine (deviazione dei 3 margini pesanti): 0,0183/0,0977 a k 80, 0,0882/0,0963 a k 96. Giusto.
   Prodotto 12,57 % × 5,48 % = 0,69 %. Giusto.
4. Parole 34.865 → 20.165 (−42,2 %), contatori 15.694 → 994, scrittore 35.840 → 8.960 B, lettore più carico
   9.792 → 5.632 B, lettore medio 8.960 → 5.312 B, registri nuovi 0 → 140, parole strette 10.315: tutto uguale ai file.
5. Matrice 8 × 8 di oggi nel documento = `coppie_da_*` di `oggi-k80-a-a0.txt`; `diff` con A2 (a): cambiano solo le
   righe 3 e 6, con i valori scritti (a k 80 e a k 96).
6. t_x: fase 3a 5,71-13,92 (rilanciato `otto.py` senza matrice), oggi 5,73-10,82, A2 3,56-7,51; −3,10 e −3,31 µs;
   scrittura 2,71 → 0,83 µs. Giusti.
7. VCPL: tutti i campi della tabella sez. 2; FPGA 3 da 5.135 a 4.124 e FPGA 2 a 4.605 (A2 k 96 a0); istruzioni
   2.178.792 → 2.210.472 (+1,45 %). Giusti.
8. 375 MHz (A2 (a) 1,85-2,44 e 2,12-2,73; oggi (a) 1,50-1,86 e 1,60-2,21) e senza spostamento (5.719-5.888,
   4.584-5.164, 6.084-6.294, 5.376-5.948; 5.888 → 5.266) giusti.
9. lr10: 0,14-0,94 / 0,56-0,94 / 0,65-1,08 / 1,17-1,42 a k 80 e 0,17-1,11 / 0,67-1,11 / 0,74-1,24 / 1,34-1,63 a k 96,
   rifatti da me con f = 5,12 M / 1.541.605 = 3,32. Giusti.
10. "Cosa ha verificato": km1 (113.539 / 113.786 / 113.299; 114.816 / 116.080 / 116.643), A2 (b) uguale a k 80 e
    k 96, (a) con un solo km1 per circuito, nessuna riga `ATTENZIONE` (0 file), `parole_conto_mio` = `parole_scambiate`
    in tutte e 22, `dati.txt` r. 10-11 = 6.084 e 5.135, `corse.log` (3 riavvii + limite di 2 h, nessuna `FALLITA`;
    `corse.sh` sposta il `.tmp` solo con uscita 0), `a2-uguali-64core.txt` (20 semi × 20 cicli, struttura uguale),
    mawk 1.3.4 unico awk. Tutto giusto.

## Rilievi

**MEDIO 1 — Il verdetto e i margini sono etichettati MISURATO, ma sono STIMATI.** Riga 3: "Verdetto: A2 tiene
(MISURATO con il programma della regola…)"; riga 39: "## 1. Il verdetto (MISURATO; margini = …)". Ma la riga 28
dello stesso documento dice "STIMATO: t_x (…) e quindi i margini". I margini usano t_x con K 1,0-1,5 e ΔS 0-404 ns
stimati. L'etichetta del risultato principale è più forte dei dati e contraddice il documento stesso.
Correzione: "STIMATO (VCPL MISURATO, t_x STIMATO), calcolato con il programma della regola".

**MEDIO 2 — Non dice che a k 96 il "passa" dipende dal calo del VCPL, cioè proprio dalla parte di cui non si sa il
perché.** Prova (`/tmp/a2-ris1e/scomponi.py`): con il solo t_x di A2 e i VCPL di oggi (a), il pesante a k 96 è
1,2079-1,3850, mentre il massimo di oggi (b) è 1,2237: 1,2079 < 1,2237, quindi "uguale" e a k 96 non passerebbe.
Con il solo VCPL di A2 e il t_x di oggi passa (1,2468-1,4121). A k 80 passano tutte e due da sole (1,130-1,169 e
1,090-1,262 contro 1,0329). La sez. 2 ("la matrice vera toglie 3,1 µs, A2 ne toglie altri 3,3") lascia pensare che
il guadagno venga dai byte; a k 96 non basta. Il calo del VCPL non si vede con la divisione rifatta (A2 (b) a k 96
5.781-5.900, sopra oggi (b) 5.135-5.798). Da scrivere, perché chi mette A2 nel compilatore vero deve sapere che a k 96
il verdetto regge sul calo del VCPL con la divisione (a).

**BASSO 1 — "alza il margine … di 0,20-0,40 a k 80 e di 0,19-0,53 a k 96" (sez. 4) usa due definizioni diverse.**
Differenze pesanti (A2 (a) meno oggi scelto): k 80 min−max 0,201, min−min 0,236, max−max 0,395, max−min 0,430;
k 96 0,187, 0,339, 0,374, 0,526. Il 0,40 di k 80 è max−max, il 0,53 di k 96 è max−min. Con una sola definizione:
0,20-0,43 e 0,19-0,53 (da min−max a max−min), oppure 0,24-0,40 e 0,34-0,37 (min−min, max−max).

**BASSO 2 — Il capo basso di lr10 non è un capo, secondo l'ipotesi del documento stesso.** "A2, se in lr10 non toglie
niente" usa i byte di oggi con il VCPL di A2. La sez. 2 dice che l'ipotesi per il calo del VCPL è il tempo della FPGA 3
per mandare le parole dei contatori. Se A2 in lr10 non toglie parole, con quell'ipotesi non toglie nemmeno VCPL, e il
pesante è quello di "oggi, matrice vera": 0,56 (k 80) e 0,67 (k 96), sotto 0,65 e 0,74. La frase della sez. 4 "sta fra
0,65-0,74 e 1,17-1,34" è più forte dei dati. La conclusione "se non ce l'ha, il pesante resta sotto 1" non cambia.
Il capo è quello del piano, ma va scritto che dipende dal fatto che il calo del VCPL resti.

**BASSO 3 — Il caso "strano" (VCPL a k 80 sotto quello a k 96) manca di un caso.** Il documento cita A2 (b) s1
(5.009 < 5.838) e A2 (a) a1 (4.980 < 5.040). Anche A2 (b) s2: 5.741 (k 80) < 5.781 (k 96), dai file
`A2-k80-b-s2.txt` e `A2-k96-b-s2.txt`. Sono 3 su 6 compilazioni di A2, non 2.

**BASSO 4 — Data.** "Verificato (MISURATO, questa macchina, 22/12)": la serie è partita il 21/12 alle 22:27
(`corse.log`, prima riga; i file k 96 a sono datati 21 dic 22:44-23:43). Da scrivere "21-22/12".

## Aperti (cosa li deciderebbe)

1. **Perché scende il VCPL** (decide anche MEDIO 2): compilare A2 (a) impacchettando solo `sbus`, oppure oggi (a) con
   i contatori della FPGA 3 tolti dallo scambio. Se il VCPL della FPGA 3 scende solo quando calano le sue parole
   mandate, l'ipotesi regge e il calo si porta nel compilatore vero.
2. **Numero "per caso"**: i rumori sa e sb sono deviazioni stimate su 3 compilazioni (a k 96 sb viene 0, perché la
   deviazione di oggi (b) è sotto quella di oggi (a)). Il 12,57 % / 5,48 % ha quindi un'incertezza grande. Lo
   deciderebbero più ordini per circuito (per esempio 6 invece di 3) nella divisione (a).
3. **Ordini mescolati a1/a2**: `uguali.py` ha provato solo l'A2 con l'ordine a0. `rimescola` di `misura.py` tiene gli
   id e cambia solo l'ordine e i nomi, quindi il rischio è basso, ma non è provato. Lo deciderebbe `uguali.py` su
   un'uscita di `rimescola`.

## Esito

**PULITO**: 0 CRITICO, 0 ALTO, 2 MEDIO, 4 BASSO.
