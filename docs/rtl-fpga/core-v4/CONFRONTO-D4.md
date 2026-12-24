# Decisione D4: core di oggi (ISA v2) o core v4, prima delle 30 sintesi (23/12/2026)

Richiesta: `PIANO-v4.md` §11, D4. **Decide Mirco.** Etichette: MISURATO, STIMATO, DICHIARATO, RIPORTATO. Una prima versione, del 22/12, usava lr10 stimato: è in `CONFRONTO-D4-stime.md`.

## 1. La risposta
**Domanda per Mirco: passiamo al core v4 e gli diamo una delle 5 sintesi già approvate (di solito 9-15 €, al massimo 20)? Io consiglio sì.**

- **La notizia buona:** l'obiettivo (lr10 tre volte più veloce che con Verilator) adesso è raggiunto **in tutte e tre le strade**, anche con il core di oggi, se il circuito regge circa 131-138 MHz
  (STIMATO) e se le FPGA si scambiano i valori da sole attraverso la memoria dell'host (PCIM). Se a spostarli è il programma dell'host, con i tempi misurati la A si ferma a 2,6-2,7; B e v4
  arrivano a 3 solo se i valori partono entro circa metà del calcolo (la v4 entro il 70 % se quelli ricevuti servono dopo il 20 %), e questo su lr10 non è misurato. Ieri sembrava al limite, perché lr10 era stimato; stanotte è stato compilato quello vero, e fra le FPGA manda molto meno.
- **Quindi la v4 non serve per arrivare a 3 volte. Serve per andare più veloce:** a pari clock 1,33-1,57 volte la strada A e **1,06-1,09 volte la strada B** sul Rocket a 64 core (§3). Un test più
  corto costa meno FPGA: con il motore al 3× contro Verilator si vince in costo solo in un caso stretto (`PIANO-v4.md` §2). Contro la B è un vantaggio piccolo, e resta solo se il clock regge.
- **Il prezzo:** circa 7,5 giorni in più di A e 4,5 in più di B (STIMATI), e i 9-20 € della sintesi di prova, già approvati.
- **Le 30 sintesi sul core di oggi così com'è non si fanno:** per usare 8 FPGA il suo circuito va cambiato comunque, e andrebbero rifatte (299 € e 14 giorni).

| | A: core di oggi, prima calcola e poi scambia | B: core di oggi, manda i valori mentre calcola | v4: manda e riceve mentre calcola |
| --- | --- | --- | --- |
| lr10 vero, quante volte Verilator a 250 MHz (STIMATO) | 4,9-6,1 | 4,9-8,3 | 4,9-8,6 |
| Clock che basta per 3 volte (STIMATO) | 131 MHz | 93-131 | 90-138 |
| Rocket a 64 core, cicli per ogni ciclo del chip: meno è meglio | 5.530-7.356 (STIMATO) | 4.415-5.135 (STIMATO) | 4.163-4.696 (calendari MISURATI, trasporto STIMATO) |
| Il suo circuito | da scrivere un pezzo | da scrivere un pezzo | scritto e provato; mai sintetizzato |
| Lavoro che manca (giorni da senior, STIMATI) | 28 | 31 | 35,5 |

**Perché la consiglio:**
1. È la più veloce dove è stata misurata, e il suo core è l'unico già scritto e provato.
2. Provarla costa poco (3 giorni e una sintesi), e se va male non si perde l'obiettivo: si torna alla B, che ci arriva lo stesso.
3. Ha un passo dopo (due cicli del chip in volo, 14 giorni), che A e B non hanno. Oggi non serve.

**Contro:** 4,5 giorni in più della B per il 6-9 %, e il clock della v4 si sa solo con la sintesi. Per questo la sintesi è la prima cosa da fare: sotto il 95 % del clock
della B si fa la B (§5). Fra 95 e 100 % si accetta che su lr10 la v4 possa andare un po' più piano, perché il circuito c'è già e ha un passo dopo.

**Le parole:** *lr10* = il chip dell'obiettivo, 97 core Rocket. *Sintesi* = la traduzione del nostro circuito in quello vero della FPGA: dice clock e spazio. *Clock* = la frequenza che il circuito regge
davvero, contata al più 250 MHz perché la CL gira lì. *Trasporto* = il viaggio dei valori da una FPGA all'altra; *leggero* e *pesante* (o *veloce* e *lento*) sono il suo caso migliore e peggiore. *VCPL* = cicli di clock per calcolare un ciclo del chip.
*XSEND* = l'istruzione che manda un valore a un'altra FPGA. *Raccolta* e *consegna* = i pezzi che mettono insieme i valori in partenza e portano ai core quelli arrivati. *CL* = la parte nostra dentro la
FPGA di AWS. *PCIM* = la via con cui una FPGA scrive da sola nella memoria dell'host, dove le altre leggono (su F2 un filo diretto fra FPGA non c'è). *O8* = la memoria dei dati solo in 1 core su 4, per farci stare più core. *BRAM*, *URAM*, *LUT*, *ALU* = memorie, logica e calcolo della FPGA. *Yosys* = un programma gratis che stima lo spazio.

## 2. Cosa ha verificato / cosa NON ha verificato
- **MISURATO da altri lavori, usato qui senza rifarlo:** lr10 vero compilato per 8 FPGA in due divisioni, VCPL 3.074 e 3.164 a 266 core (`../lr10-fnxir/RISULTATI-LR10.md` §4); i calendari completi del Rocket a 64 core
  per la v4, controllati e provati sull'RTL (`../quota-scambio/RISULTATI.md` §1).
- **MISURATO qui:** passi di consegna e istruzioni in più della v4 sul Rocket a 64 core (`conti-d4/dati.txt`).
- **STIMATO:** il trasporto (da una FPGA vera, non da 8); lo scambio dentro la macchina per lr10, 693 cicli: è il più alto fra 60 conti del caricatore, che dà un limite alto, con le parole vere di lr10 ma i core di
  arrivo del Rocket a 64 core. Sull'RTL quattro casi danno 289-410 (`conti-d4/lr10_scambio.txt`).
- **STIMATO, e contro A e B può essere poco:** A e B sul Rocket a 64 core. I loro calendari ci sono (`../quota-scambio/RISULTATI.md` §4) ma non sono provati su un circuito, e usano uno scambio dentro la
  macchina di 788-810 cicli. Misurato con la divisione vecchia era 897-1.709 (`conti-d4/dati.txt`, 96 core): se fosse così anche con la nuova, A e B sarebbero più lente e il vantaggio della v4 più grande. I passi di
  consegna di B sono quelli della divisione vecchia. Se le 8 FPGA devono partire insieme, B sale a 4.653-5.828.
- **I conti** sono in `conti-d4/lr10_vero.py`, rifatti in un altro modo in `lr10_vero.awk`, che rilegge i numeri dai file degli altri lavori: stesse righe (`lr10_vero.txt`).
- **lr10 è senza lo stato che non arriva alle uscite** (due contatori di debug): con quello non arriva a 3 volte in nessuna strada. Toglierlo è nei giorni di §4.
- **I VCPL di lr10 vengono dal compilatore di oggi** (ISA v1), che non rispetta ancora la regola del banco diviso: il VCPL con quella regola non è misurato, e i programmi di lr10 intero non sono mai stati
  eseguiti (`RISULTATI-LR10.md`). Se sale, sale per tutte e tre le strade, e la soglia di §5 si ricalcola.
- **NON verificato:** clock e area di A, B e v4 (serve la sintesi); 8 FPGA insieme; quanto presto partono e quanto tardi servono i valori in lr10, quindi lì, a pari clock, la v4 può stare
  fra il 2 % sotto la B (valori mandati alla fine e usati subito; 5 % se il programma della v4 si allunga del 7 %, come nel caso peggiore del Rocket, e non del 2,4 %) e il 18 % sopra (primo valore usato dopo il 20 % del calcolo; 38 % dopo il 40 %).
- **Ipotesi:** i valori non partono prima di 1.386 cicli, la fila di istruzioni più lunga di lr10. I viaggi fra i core possono allungarla: abbassa i casi migliori di B e v4 (con 1.850 cicli da 7,3 a 6,5), non
  il caso peggiore né la scelta.
- **Vale senza un banco di prova che interviene a ogni ciclo.** Con quello si scambia due volte per ciclo e tutte le strade rallentano.
- **Un numero mio di ieri era sbagliato:** lo scambio dentro la macchina, 381-788 cicli, era misurato con i valori ricevuti messi in core a caso. Con i core veri del Rocket a 64 core è 749-1.401, e fino a
  1.915 se i valori partono presto (MISURATO, `CONFRONTO-D4-stime.md` §2). Il contratto `ISA-v4.md` è corretto (4.1).

## 3. La velocità
**lr10 vero,** 266 core per FPGA, 250 MHz, quante volte il miglior Verilator (STIMATO). q = in che punto del calcolo parte l'ultimo valore; d = in che punto serve il primo ricevuto.

| | A | B | v4, d = 0 | v4, d = 20 % |
| --- | --- | --- | --- | --- |
| pesante, q 40 % | 4,9-5,0 | 7,3 | 7,3 | 7,3 |
| pesante, q 60 % | 4,9-5,0 | 6,4-6,5 | 6,4 | 7,3 |
| pesante, q 80 % | 4,9-5,0 | 5,6-5,7 | 5,5-5,6 | 6,4 |
| pesante, q 100 % | 4,9-5,0 | 4,9-5,0 | 4,9 | 5,5-5,6 |
| leggero, da q 100 a q 40 % | 5,9-6,1 | da 5,9-6,1 a 8,1-8,3 | da 5,8-5,9 a 8,3-8,6 | da 6,8-6,9 a 8,3-8,6 |

**Rocket a 64 core,** 8 FPGA, tre compilazioni, tutte con la divisione nuova. La v4 è MISURATA a parte il trasporto; A e B sono STIMATE (§2), con il circuito veloce per la consegna, da fare:

| Trasporto | A | B | v4 | v4 contro A | v4 contro B |
| --- | --- | --- | --- | --- | --- |
| lento | 6.496 / 7.356 / 6.765 | 5.084 / 5.135 / 5.061 | 4.690 / 4.696 / 4.679 | 1,39-1,57 | **1,08-1,09** |
| veloce | 5.530 / 6.390 / 5.799 | 4.415 / 4.992 / 4.651 | 4.163 / 4.643 / 4.327 | 1,33-1,38 | **1,06-1,08** |

La v4 vince perché ogni lotto arriva quando serve, mentre la B deve ricevere tutto prima di ripartire. In questi sei calendari i registri della rete stanno nei 256 del core di oggi (al più 252), quindi non serve il banco più grande.
Non è una garanzia: con la stessa divisione un altro seme, 1 su 9, ne ha voluti 331 (`../divisione-urgenti/RISULTATI.md`). Il compilatore prova più semi e scarta quelli che non ci stanno. Per lr10, senza le istruzioni della v4, il massimo visto è 234 a 331 core (`../o8-memorie/RISULTATI-O8.md` §4) e 253 a 315 con la corsia (`../corsia-lr10/RISULTATI.md` §4).

## 4. Giorni e soldi che mancano (STIMATI)
Lavoro per lavoro e con il motivo: `CONFRONTO-D4-stime.md` §4. Da ieri cambiano tre righe: la misura di q e d sul Rocket non serve più, ci sono i calendari completi (−1,5 per B e v4), si aggiungono la divisione in due passi (+1) e lo stato
morto con le parole non lette (+1). Queste due servono a tutte le strade, e il lavoro sul compilatore le ha già in programma (DICHIARATO).

| | A | B | v4 |
| --- | --- | --- | --- |
| Compilatore per 8 FPGA | 3 | 6 | 10 |
| Divisione in due passi, stato morto, parole non lette | 2 | 2 | 2 |
| Attacco alla shell | 0 | 0 | 2 |
| Scambio fra FPGA nella CL (PCIM), solo il modulo (nota sotto) | 5 | 5 | 5 |
| Scambio veloce dentro il core di oggi | 5 | 5 | 0 |
| Programma host | 11,5 | 11,5 | 14,5 |
| Comandi AWS, programma e memoria nelle URAM | 1,5 | 1,5 | 2 |
| **Totale** | **28** | **31** | **35,5** |

- **Scambio, nota del 23/12:** i totali restano quelli del giorno del confronto. I 5 giorni sono il solo modulo, già fatto (`../scambio-pcim/RISULTATI-scambio.md` §5). L'innesto nella CL è di altri 2 giorni (STIMATO, `../scambio-pcim/PROGETTO-scambio.md` §6):
  1 è la parte che non dipende dalla sintesi, già scritta in `../exchange-shell/` (a che punto è: il suo `RISULTATI.md`), 1 si fa dopo la sintesi di prova. I 2 giorni sono uguali nelle tre strade, quindi il confronto non cambia.
- **O8 non è nei totali:** 2,5-3 giorni, uguali per tutte le strade (già approvata, D5 di `PIANO-v4.md`).
- **Sintesi:** 30 per 299 € (9,97 € l'una a 11 ore) in tutte le strade, una volta sola se si fanno sul core giusto. Farle sul core di oggi così com'è vuol dire pagarle due volte.
- I lavori simili sono finiti molto prima della stima (core v4: 18 giorni stimati, mezza giornata), ma vale per tutte e tre le strade.

## 5. Cosa fare, in ordine
1. **Subito, 0 €:** attacco della v4 alla shell, comandi AWS, area con Yosys (3 giorni). Raccolta e consegna devono essere collegate fra loro con un giro di registri: con le porte ferme a zero
   il sintetizzatore ne toglie gran parte e il clock esce troppo bello. I rapporti devono stampare il percorso peggiore **pezzo per pezzo** (oggi `rapporti.tcl` stampa solo il peggiore di tutti).
2. **Una sintesi della v4,** 64 core come quella in corso, dentro le 5 approvate. La lancia Mirco. **La regola: se il clock della v4 è almeno il 95 % di quello della B si fa la v4, se no la B.** Un clock sopra 250 MHz conta 250: se la v4 regge 250 MHz si fa la v4.
   - *Perché 95:* nel caso peggiore del Rocket la v4 resta alla pari (1,06 × 0,95 = 1,01). Su lr10 può finire fino al 6 % dietro (9-10 % se il programma si allunga del 7 %), se i valori partono alla fine e servono subito: l'obiettivo si raggiunge lo stesso.
   - *Il clock della B* è STIMATO, perché il suo circuito non c'è. È quello dei pezzi della v4 che la B avrebbe uguali (ALU, banco, rete, raccolta, consegna). Così un percorso lento in un pezzo comune non conta contro
     la v4: la B lo avrebbe uguale.
     *Cambiato il 23/12, prima della sintesi della v4.* Prima si prendeva il più basso fra quello e il core di oggi, fuori dal buffer degli `XSEND`. La sintesi del core di oggi ha dato 112,9 MHz (MISURATO, RIPORTATO dal
     coordinatore), con il percorso peggiore sul filo fra il ponte dell'host e i core. Quel filo si corregge con un registro in tutte le strade: nella v4 è già corretto. Contarlo nella B vorrebbe dire che alla v4 bastano 107 MHz, solo
     perché a lei il filo è stato corretto e alla B no. Quindi si toglie, come il buffer degli `XSEND`; il percorso dopo non si conosce, perché i rapporti di quella corsa ne danno uno solo.
   - *I casi dubbi* (la regola dice v4, ma raccolta o consegna più lente nascondono la differenza, o i pezzi di oggi vanno più piano che da soli) li decide Claude con gstack, con le proposte scritte in `PIANO-sintesi-v4.md` §4.
   - *Se la v4 è sotto il 95 %, non sta nella FPGA o supera le 16 ore,* un tentativo solo: si corregge quel punto (1-2 giorni) e si rifà la sintesi (9-20 €, sempre dentro le 5). Se non basta, B.
     Una sola eccezione: se dopo la correzione la v4 è ancora sotto, ma il pezzo più lento di tutti è la porta dell'host, si corregge lei e si chiede a Mirco un'altra sintesi, dentro le 5; se è sotto anche lì, B. Il tentativo si conta dalla prima sintesi andata male, cioè sotto il 95 % o non riuscita (tabella in `PIANO-sintesi-v4.md` §4).
   - *Soldi:* le sintesi approvate sono 5 e circa 75 €. Con questa carta se ne usano di solito 3, compresa quella in corso; se le 5 o i 75 € finiscono, serve un sì di Mirco.
3. **Poi, 0 €:** lo scambio fra le FPGA nella CL (PCIM: il modulo è fatto, resta l'innesto; nota in §4), programma e memoria nelle URAM (già in §4), O8 e il compilatore. Servono a tutte le strade. Se la strada è la B, anche lo scambio veloce dentro
   il core di oggi (5 giorni, già in §4).
   *Se il PCIM non funziona:* si torna allo scambio fatto dall'host, ma con una barriera attiva da 1-2 µs (da misurare): così la A fa 5,1-5,8 volte Verilator (STIMATO dai margini di `RISULTATI-LR10.md` §4, con in più lo scambio dentro la macchina).
4. **Una sintesi alla taglia di lr10** con la CL completa (9-20 €, dentro le 5): 331 core per FPGA con O8, come da D5; se non ci stanno, 266. A 331 la v4 vuole 1.743 BRAM su 1.680, quindi la sua coda degli
   `XSEND` va nelle LUT (`../o8-memorie/RISULTATI-O8.md` §3): si fa prima di questa sintesi. **Le 30 sintesi partono solo dopo, con due condizioni:**
   - lr10 compilato per la strada scelta ci sta (anche nei 256 registri della rete). Se non ci sta serve il banco da 512: +1 giorno, si torna a 266 core perché a 331 le LUT non bastano, e si rifà questa sintesi;
   - il clock è almeno **140 MHz**. Bastano per 3 volte in ogni caso di §3, anche con il programma più lungo del 7 % (138 MHz). Con il compilatore finito la soglia si rifà: MHz = (VCPL + 707) / 29,6, che per la B è
     prudente. Sotto 250 MHz serve anche un clock più lento nella CL: 3 giorni, uguali per tutte le strade e non contati in §4 (`../fase3/P10-kit-sintesi-piano.md` §7).

   Se una manca, decide Mirco: si corregge il percorso peggiore, o si usano meno core per FPGA. **Prima di questa sintesi Mirco decide anche sulla corsia** (un core speciale per FPGA: lr10 1,10-1,13 volte più veloce, STIMATO,
   `../corsia-lr10/RISULTATI.md`): cambia il circuito in ogni strada, e deciderla dopo vorrebbe dire rifare questa sintesi, o le 30.

**Quale numero della sintesi in corso (core di oggi) può cambiare la risposta:**
- *(risposta, 23/12: 112,9 MHz, fermo sul filo fra il ponte dell'host e i core; vedi "Il clock della B" qui sopra)*
- **il suo clock:** non conta più: il suo percorso peggiore è un filo che ogni strada corregge;
- **dove sta il percorso peggiore:** se è nella parte che emette le istruzioni è un cattivo segno per la v4, che lì aggiunge logica, e va corretto prima della sua sintesi. Se è in ALU, banco o rete non cambia niente
  fra le strade. Se è nel buffer degli `XSEND` il clock vale solo come minimo, perché B e v4 quel buffer lo rimpiccioliscono;
- **le BRAM:** se ne servono molte più del previsto, a 266 core la v4 com'è adesso è la prima a non starci. Ne vuole 1.418 e la B 1.285, su 1.680 libere con la shell; con la coda nelle LUT ne vuole 1.285 anche la v4 (STIMATO, `CONFRONTO-D4-stime.md` §5).

**Piano B:** la strada B. Tornarci dopo la sintesi della v4 costa 3 giorni e 9-20 € (il doppio di euro e 1-2 giorni in più se si fa il secondo tentativo, il triplo di euro con l'eccezione del punto 2); raccolta e consegna della v4 si riusano. Anche la A arriva
all'obiettivo.
**Se Mirco dice no alla v4:** si fa la B, non la A: 3 giorni in più, e sul Rocket a 64 core va 1,25-1,43 volte più veloce (STIMATO).

## 6. Revisione
La prima versione ha fatto 25 giri (tabella in `CONFRONTO-D4-stime.md` §7, rapporti `gstack/29`-`103`; dal giro 26 `104` in poi). Questa versione ha solo i numeri nuovi e una procedura più corta. Critici / alti / medi / bassi.

| Giro | gstack `plan-ceo-review` | gstack `review` completa | Revisore esterno | Dopo |
| --- | --- | --- | --- | --- |
| 26 | 0 / 1 / 3 / 5 NON PULITO | 0 / 1 / 2 / 2 NON PULITO | 0 / 1 / 3 / 2 NON PULITO | corretto: la consegna della B era contata due volte, quindi il vantaggio della v4 su B è 6-9 % e non 7-17 %; soglia della v4 dal 90 al 95 %; le 30 sintesi aspettano il PCIM |
| 27 | 0 / 0 / 2 / 6 PULITO | 0 / 0 / 1 / 3 PULITO | 0 / 0 / 3 / 3 PULITO | corretto: lo scambio passa dalla memoria dell'host, O8 rimessa, perdita massima su lr10, condizioni per le 30 |
| 28 | 0 / 0 / 1 / 4 PULITO | 0 / 0 / 0 / 1 PULITO | 0 / 1 / 1 / 4 NON PULITO | corretto: la regola non diceva che un clock conta al più 250 MHz; scambio dall'host, URAM, corsia e strada B nel passo 4 |
| 29 | 0 / 0 / 0 / 5 PULITO | 0 / 0 / 0 / 5 PULITO | 0 / 0 / 0 / 4 PULITO | solo bassi: corretti, prove automatiche rifatte, revisione chiusa (regola del 22/12) |
