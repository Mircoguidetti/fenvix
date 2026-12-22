# Revisore esterno (giro 5): RISULTATI-A2.md (commit e57e88ce) e prova del secondo conto del verdetto

Revisore indipendente: ho ricevuto solo i file e le domande. Non ho letto niente in `docs/rtl-fpga/fase3a/a2/gstack/`
(il file è stato scritto lì solo perché la domanda lo chiede). Non ho lanciato `misura.py`, `corse.sh` né
`corse_extra.sh` e non ho scritto in `/tmp/a2/` (il FNX-IR in `/tmp/a2/c64/rocket.fnx` l'ho solo letto). I file
temporanei e i miei programmi sono in `/tmp/a2-ris5e/`. Nessun file del repo è cambiato tranne questo.

## Cosa ha verificato / cosa NON ha verificato

**Verificato (comandi eseguiti, 22/12):**
- `RISULTATI-A2.md` del commit e57e88ce è uguale al file di oggi (`git show e57e88ce:... | diff`: nessuna differenza).
- **Tutti i numeri del documento rifatti con un mio programma** (`/tmp/a2-ris5e/rifai.py`, scritto da capo): legge le 22
  uscite di `risultati/a2-misura/`, rifà i t_x dalla matrice 8 × 8 con la formula del modo PCIM diretto (blocchi da 64 B
  per coppia; scrittura = L_w + riga più pesante / B_w; lettura = L_r + colonna più pesante o media / B_r; `lo` = W + L_r +
  lettura media; `hi` = 1,5 × (W + 2 L_r + lettura massima) + 404 ns; L_r 1.152, L_w 208 ns, B_r 12,60, B_w 14,31 GB/s dalle
  uscite di `otto.py`). Risultato: VCPL e t_x di tutte le 22 righe di `a2-ingresso-verdetto.txt` uguali ai miei (scarto
  sotto 1e-6 ns). Dai miei t_x: le 4 tabelle di sez. 1, la tabella "da dove viene il guadagno", i 375 MHz, i margini
  senza spostamento, i t_x di sez. 2, la matrice 8 × 8, i byte (35.840 / 8.960 B, 9.792 / 5.632 B, 8.960 / 5.312 B), le
  parole (34.865 → 20.165, −42,2 %), le istruzioni (2.178.792 → 2.210.472, +1,45 %), le FPGA più lente (3 a 5.135; con A2
  la 3 a 4.124 e la 2 a 4.605), la tabella VCPL, i "3 casi su 6" con VCPL a k 80 sotto k 96, gli scarti +0,20 / +0,19 e
  0,20-0,43 / 0,19-0,53, i t_x × 2 (1,23 → 0,908). Tutto torna con gli arrotondamenti scritti.
- `verdetto.py` e `controllo_verdetto.awk` sull'ingresso vero ridanno byte per byte `a2-verdetto.txt` e
  `a2-verdetto-controllo.txt`. Il mio conto della regola (scritto dal piano, `/tmp/a2-ris5e/fuzz.py`, funzione `regola`)
  dà lo stesso verdetto: k 80 oggi (a), k 96 oggi (b); A2 (a) "meglio/meglio" a tutti e due i k; A2 (b) "meglio/meglio" a
  k 80, "uguale/uguale" a k 96.
- **Il verdetto non dipende da t_x** (lo dice sez. 1): rifatto da me con `verdetto.py` su ingressi cambiati: t_x × 1; 1,5;
  2; 2,5; 3; 3,2; 3,3; tutti i t_x uguali a 1.000, 5.000, 10.000, 20.000, 30.000 ns; t_x di A2 = quelli di oggi a0; t_x di
  A2 = quelli di oggi riga per riga. "A2 tiene" in tutti i casi.
- **Il numero "per caso"** rifatto da capo (numpy, vettoriale, 400.000 prove, semi 7, 11, 12345; `/tmp/a2-ris5e/caso.py`):
  k 80 12,68-12,70 % (documento 12,57 %, scarto di circa 1 errore standard di 100.000 prove), k 96 5,48-5,50 % (5,48 %).
  Rumori uguali: sa oggi 0,0183 / 0,08823, sa A2 0,09767 / 0,09632, sb 0,03409 / 0. 12,57 % × 5,48 % = 0,69 %.
- **Tabella delle divisioni in più** (`a2-misura-extra/`): rifatta dalle matrici: tutti i 6 VCPL, i margini e gli scarti
  tornano; i cali del VCPL sono −13,4, −10,3, −21,9, −19,6, −8,3, −9,1 % (da −8 a −22 % ✓). `oggi-k96-su-oggi-s2` ha la
  stessa matrice, lo stesso km1 e gli stessi VCPL per FPGA di `oggi-k96-b-s2` (ridà 5.662 ✓).
- **lr10**: rifatti a mano i t_x × 3,32 (13,19-22,25 µs oggi, 5,99-11,25 µs A2) e i margini 0,56-0,94, 0,67-1,11,
  0,65-1,08, 0,74-1,24, 1,17-1,42, 1,34-1,63 (tornano). I capi 0,14-0,94 e 0,17-1,11 della fase 3a sono in
  `fase3a/RISULTATI.md` r. 130-131.
- `otto.py` rifatto su tutte le 22 uscite e sui 2 capi di lr10: le 24 uscite sono uguali byte per byte a quelle salvate in
  `risultati/a2-otto/`; `otto.awk` dà le stesse righe di `otto.py` su 24 su 24 (filtro come `conto/prova_otto.sh`).
- sha256 del FNX-IR impacchettato: `impacchetta()` sul FNX-IR di oggi (`cc58e734...`), in memoria, dà
  `a451a2f9bd10dbab...`, uguale anche dopo una rilettura; 140 registri nuovi.
- `corse.log`: nessuna `FALLITA`; 3 riavvii e 1 limite di 2 h, come scritto; `parole_scambiate` = `parole_conto_mio` =
  somma della matrice in tutte e 22; nessuna riga `ATTENZIONE`; le 6 compilazioni (a) di ogni circuito hanno una sola
  matrice; A2 (b) ha lo stesso km1 a k 80 e k 96 per ogni seme; A2 k 96 e k 80 (b) s2 dicono "divisione riusata da
  div-A2-s2.pkl" (a k 80 è il riuso previsto dal piano, a k 96 il riuso dopo la corsa interrotta, come scritto).
- `prova_controllo.sh`: gira e dà OK (sulla copia del repo e su una copia in `/tmp/a2-ris5e/mut/`). Margini dei casi
  sintetici rifatti uno per uno (sotto). 30 mutanti miei dell'awk passati alla prova (sotto).
- `verdetto.py` contro la mia regola su 40 ingressi a caso: 0 differenze. `controllo_verdetto.awk` contro la mia regola
  su 3.000 ingressi a caso (valori a gradini, quindi con molte parità): 0 differenze.

**NON verificato:**
- i "14 mutanti dell'awk presi su 14" (sez. "Controlli", r. 38-39): nel repo, fuori da `gstack/`, nessun programma li
  contiene (`grep -rl controllo_verdetto`: solo `prova_controllo.sh`), e `gstack/` non lo potevo leggere;
- la prova di uguaglianza (`uguali.py`) non l'ho rifatta (9 min e il FNX-IR in `/tmp/a2/`): ho solo letto
  `a2-uguali-64core.txt`;
- le misure stesse (VCPL dal compilatore, la corsa del 21/12 da cui vengono L_r, L_w, B_r, B_w): le ho prese come sono;
- quanto il modello del numero "per caso" sia vicino al vero (non si può con 3 compilazioni per caso).

## Domanda 1: il documento è giusto rispetto ai dati?

Sì, per tutti i numeri: li ho rifatti tutti (elenco sopra) e nessuno è sbagliato. Etichette MISURATO / STIMATO giuste:
VCPL, matrici, parole e istruzioni vengono dal compilatore; t_x, margini, "per caso" e lr10 sono STIMATI e scritti così.
Le conclusioni ("A2 tiene", la strada è (a), (b) a k 96 "uguale", il verdetto non dipende dal t_x stimato, lr10 resta
aperto) tornano con i dati. Due frasi dicono un po' più dei dati (rilievi BASSO 4 e 5) e una frase è rimasta indietro
rispetto alla prova (BASSO 3).

## Domanda 2: prova_controllo.sh

**I commenti dei casi sintetici sono giusti** (margini rifatti con `awk -f controllo_verdetto.awk` sui casi rigenerati in
`/tmp/a2-ris5e/sint/` e a mano):
- `leggero`: oggi pesante 0,634-0,777, leggero 1,389-1,702 ("almeno 1,34": vero, ma largo); A2 0,838-1,177 (commento
  0,84-1,18 ✓); 4 righe "meglio; peggio" ✓; piano B ✓.
- `uguale`: 22 righe, A2 = oggi riga per riga, tutto "uguale", piano B ✓.
- `leggugu`: leggero / pesante = (35,958 − 4,808) / (35,958 − 10) = 1,2000 ✓; oggi (b) scelta perché 1,12 > 1,10 ✓;
  A2 (a) meglio nel pesante (1,30 > 1,18), uguale nel leggero (1,30-1,40 contro 1,344-1,416) ✓.
- `minmax`: oggi (a) 1,00-1,50, (b) 1,10-1,20 → (b) ✓; A2 (a) 1,30-1,40 meglio di (b), uguale contro (a) ✓.
- `sceltaleggero`: con t_x leggero 1.000 ns il leggero vale pesante × 34,958 / 25,958 = × 1,3467: oggi (a) 1,347-2,020,
  (b) 1,10-1,549 ✓; scegliendo con il leggero si prende (a) e A2 (a) viene "uguale" ✓; con la regola giusta tiene ✓.
- `solo80`, `solo96`, `solob`: come scritto ✓.

**Mutanti.** 30 mutanti dell'awk (`/tmp/a2-ris5e/mutanti.py`), ognuno con la prova intera: 21 presi, 9 no. Dei 9, uno
è equivalente (`passa++` al posto di `passa = 1`: stesso esito sempre). Gli altri 8 cambiano un esito su un ingresso
valido: rilievi MEDIO 1 e BASSO 2.

## Domanda 3: per Mirco è chiaro cosa è misurato, stimato e aperto?

Sì. In cima e in ogni tabella c'è l'etichetta; gli aperti sono scritti (lr10 senza FNX-IR, perché scende il VCPL, 8 FPGA
e clock, a1/a2 non riprovati con `uguali.py`) e ognuno ha la misura che lo decide. Le correzioni dei rilievi 3-5 sono
di poche parole.

## Confermati

1. Tutti i numeri delle sez. 1-4 (rifatti, elenco in cima).
2. Verdetto "A2 tiene", con (a) a k 80 e k 96, uguale nei due programmi e nel mio conto.
3. Il verdetto non cambia con t_x da × 1 a × 3,3, con t_x tutti uguali e con t_x di A2 uguali a quelli di oggi.
4. "Per caso" 12,57 % e 5,48 % (miei 12,7 % e 5,5 %); "al più il più piccolo dei due" è giusto: la probabilità che
   passino tutti e due i k non supera quella di uno solo.
5. otto.py ↔ otto.awk 24 su 24; sha256 del FNX-IR impacchettato; nessuna `FALLITA`; riavvii come scritti.
6. I commenti dei casi sintetici di `prova_controllo.sh` (margini rifatti).

## Rilievi

**MEDIO 1. `prova_controllo.sh` non prende un mutante che cambia l'esito senza nessuna parità.** Mutante
`b_senza_a0_leg`: nell'awk, `blmin = (a0l[k] < lmin[gb]) ? a0l[k] : lmin[gb]` diventa `blmin = lmin[gb]` (il minimo
leggero di oggi (b) senza a0). La prova dà ancora `PROVA CONTROLLO: OK`. Controesempio valido, senza parità
(`/tmp/a2-ris5e/C1.txt`, fatto da `contro.py`): oggi pesante a0 1,15, a1 1,10, a2 1,20, s2 1,12, s3 1,18 (VCPL 5643,
5900, 5408, 5794, 5500, t_x pesante 10.000 ns); t_x leggero 10.000 ns in a0-a2 e 1.000 ns in s2 e s3; A2 (a) 1,30-1,40
(VCPL 4992, 4807, 4635); A2 (b) = s1 5643, s2 5794, s3 5500; uguale a k 80 e k 96. Uscite:
- awk vero e `verdetto.py`: oggi (b) leggero 1,1500-1,5890; A2 (a) leggero 1,30-1,40 "uguale" → **A2 tiene**;
- awk mutato: oggi (b) leggero 1,5084-1,5890; A2 (a) leggero "peggio" → **piano B**.
Nessun caso della prova ha il leggero di a0 più basso di s2 e s3 in oggi (b), quindi il ramo che mette a0 nel leggero
di (b) non è provato. L'awk vero è giusto (3.000 casi a caso uguali alla regola) e il verdetto vero non cambia; manca un
caso di prova. Correzione: aggiungere C1 (atteso "A2 tiene" nei due programmi).

**BASSO 2. Mutanti sulla parità "strutturale" non presi.** Il commento in testa (r. 3-5) dice che le parità esatte non
sono provate qui "e sui dati veri non ci sono". Ma una parità c'è sempre quando a0 è il margine pesante più basso dei 5
(a0 sta sia in (a) sia in (b), quindi i due minimi sono lo stesso numero): non è un caso raro, succede circa 1 volta su 5
se le 5 compilazioni sono scambiabili. Mutanti che cambiano l'esito lì e la prova non prende:
- `pari_le` (`pmax[ga] >= bpmax` → `<=`), `pari_via` (tolto lo spareggio con il massimo), `b_senza_a0` (`bpmin =
  pmin[gb]`): su `/tmp/a2-ris5e/C2.txt` (oggi a0 1,00, a1 1,30, a2 1,50, s2 1,20, s3 1,25; A2 (a) 1,30-1,40; A2 (b)
  1,00-1,10) l'awk vero e `verdetto.py` danno piano B, i tre mutanti **A2 tiene**;
- `scelta_ge` (`pmin[ga] > bpmin` → `>=`): su `C3.txt` (oggi a0 1,00, a1 1,05, a2 1,10, s2 1,20, s3 1,50; A2 (a)
  1,20-1,30) vero piano B, mutante **A2 tiene**.
- (`cmp_ge`, `amin > omax` → `>=`: cambia l'esito solo se un margine di A2 è uguale al bit a uno di oggi, cioè stesso
  VCPL e stesso t_x: il fuzz ne ha trovato 1 su 1.500; questa è la parità per coincidenza che il commento esclude.)
Sui dati veri a0 non è il più basso (a k 80 e k 96 è il più alto di oggi (a)), quindi il verdetto non cambia. Correzione:
aggiungere C2 e C3, oppure scrivere nel commento che la parità dei minimi con a0 è frequente e non è provata sull'awk.

**BASSO 3. Il documento è rimasto indietro rispetto alla prova.** `RISULTATI-A2.md` r. 35-39: "su 5 casi fatti apposta
… 14 mutanti dell'awk presi su 14". Il commit e57e88ce ha portato i casi a 8 (`prova_controllo.sh` r. 3: "su 8 casi";
aggiunti `solo96`, `solob`, `sceltaleggero`) e il documento non è cambiato in quel punto. I 14 mutanti non sono in un
programma del repo fuori da `gstack/`, quindi la frase non si può rifare da chi legge solo il repo; con i miei 30 mutanti
la prova non ne prende 8 che cambiano un esito (rilievi 1 e 2). Correzione: "8 casi" e il nome del file dei mutanti.

**BASSO 4. I campi a 375 MHz mettono insieme pesante e leggero senza dirlo.** Sez. 3, r. 177: "A2 (a) 1,85-2,44 a k 80".
Rifatto: pesante 1,851-2,142, leggero 2,108-2,440. 1,85-2,44 va dal minimo del pesante al massimo del leggero. Nel resto
del documento ogni campo è di un caso solo (pesante o leggero, sez. 1), quindi si può leggere 1,85-2,44 come il campo del
pesante. Stesso per 2,12-2,73, 1,50-1,86, 1,60-2,21. Correzione: "pesante 1,85-2,14, leggero 2,11-2,44" (o una riga che
dica come è fatto il campo).

**BASSO 5. "Il calo del VCPL c'è in tutte e 6 le coppie" / "c'è su tutte e 3 le divisioni di oggi" (r. 100-101 e 211)
con una compilazione per coppia.** I 6 cali misurati ci sono. Ma su s3 a k 80 il calo (6.504 → 5.964, −8,3 %) è più
piccolo del rumore d'ordine di A2 misurato in (a) allo stesso k: da a0 al più alto degli ordini il VCPL sale del 9,4 %
(5.266 → 5.763). Con quel rumore 5.964 × 1,094 = 6.527, sopra 6.504: con un altro ordine il calo su s3 k 80 potrebbe non
esserci. A k 96 regge appena (5.272 × 1,094 = 5.768 < 5.798). Il guadagno di margine invece regge anche su s3 k 80
(1,19 − 0,12 = 1,07 contro 0,956 + 0,035 = 0,99 di oggi). Correzione: per s3 scrivere "calo più piccolo del rumore
d'ordine", oppure togliere s3 dal "c'è su tutte e 3" di sez. 4.

## Aperti (con cosa li deciderebbe)

1. **Quanto vale davvero il numero "per caso".** Con 3 compilazioni per caso il rapporto fra i rumori d'ordine di A2 e
   di oggi è molto incerto, e il numero dipende soprattutto da quello: con il modello del programma, a k 96, sn = 2 × sa
   dà 8,4 %, sb da 0 a 0,09 lo porta da 5,5 % a 6,6 % (`/tmp/a2-ris5e/sens.py`). Il documento lo dice ("molto incerto").
   Lo deciderebbero più ordini per caso (per esempio 6 invece di 3, gratis su questa macchina, circa 10-15 min l'uno).
2. **lr10**: come scrive il documento, lo decide solo il FNX-IR di lr10.
3. **Perché scende il VCPL**: la compilazione con un solo bus impacchettato proposta in sez. 4.
4. I 14 mutanti citati: li deciderebbe un file dei mutanti nel repo (o la lettura di `gstack/`, che io non potevo fare).

## Esito

**PULITO**: 0 CRITICO, 0 ALTO, 1 MEDIO, 4 BASSO.
- MEDIO 1: `prova_controllo.sh` non prende `blmin` senza a0 (cambia l'esito senza parità, controesempio C1).
- BASSO 2: i mutanti sulla parità dei minimi con a0 (frequente, non rara) non sono presi (C2, C3).
- BASSO 3: il documento dice ancora "5 casi" (sono 8) e i "14 mutanti" non sono in un programma del repo.
- BASSO 4: i campi a 375 MHz uniscono pesante e leggero senza dirlo.
- BASSO 5: il calo del VCPL su s3 k 80 è più piccolo del rumore d'ordine misurato: "c'è su tutte e 3" dice un po' troppo.
