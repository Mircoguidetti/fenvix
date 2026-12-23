# Decisione D4: core di oggi (ISA v2) o core v4, prima delle 30 sintesi (23/12/2026)

Richiesta: `PIANO-v4.md` §11, D4. **Decide Mirco.** Etichette: MISURATO, STIMATO, DICHIARATO, RIPORTATO. Una prima versione, del 22/12, usava lr10 stimato: è in `CONFRONTO-D4-stime.md`.

## 1. La risposta
**Domanda per Mirco: passiamo al core v4 e gli diamo una delle 5 sintesi già approvate (di solito 9-15 €, al massimo 20)? Io consiglio sì.**

- **La notizia buona:** l'obiettivo (lr10 tre volte più veloce che con Verilator) adesso è raggiunto **in tutte e tre le strade**, anche con il core di oggi, se il circuito regge circa 131-134 MHz
  (STIMATO). Ieri sembrava al limite, perché lr10 era stimato; stanotte è stato compilato quello vero, e fra le FPGA manda molto meno.
- **Quindi la v4 non serve per arrivare a 3 volte. Serve per andare più veloce:** a pari clock 1,33-1,57 volte la strada A e 1,07-1,17 volte la strada B sul Rocket a 64 core (§3). Un test più
  corto costa meno FPGA: con il motore al 3× contro Verilator si vince in costo solo in un caso stretto (`PIANO-v4.md` §2).
- **Il prezzo:** circa 7,5 giorni in più di A e 4,5 in più di B, 0 € (STIMATI).
- **Le 30 sintesi sul core di oggi così com'è non si fanno:** per usare 8 FPGA il suo circuito va cambiato comunque, e andrebbero rifatte (299 € e 14 giorni).

| | A: core di oggi, prima calcola e poi scambia | B: core di oggi, manda i valori mentre calcola | v4: manda e riceve mentre calcola |
| --- | --- | --- | --- |
| lr10 vero, quante volte Verilator a 250 MHz (STIMATO) | 4,9-6,1 | 4,9-8,3 | 4,9-8,6 |
| Clock che basta per 3 volte (STIMATO) | 131 MHz | 93-131 | 90-134 |
| Rocket a 64 core, cicli per ogni ciclo del chip: meno è meglio (trasporto STIMATO) | 5.530-7.356 | 4.524-5.517 | 4.163-4.696 |
| Il suo circuito | da scrivere un pezzo | da scrivere un pezzo | scritto e provato; mai sintetizzato |
| Lavoro che manca (giorni da senior, STIMATI) | 28 | 31 | 35,5 |

**Perché la consiglio:**
1. È la più veloce dove è stata misurata, e il suo core è l'unico già scritto e provato.
2. Costa 0 € in più, e se va male non si perde l'obiettivo: si torna alla B, che ci arriva lo stesso.
3. Ha un passo dopo (due cicli del chip in volo, 14 giorni), che A e B non hanno. Oggi non serve.

**Il rischio vero è il clock della v4,** che si sa solo con la sintesi. Per questo è la prima cosa da fare, e la regola è un numero solo (§5).

**Le parole:** *lr10* = il chip dell'obiettivo, 97 core Rocket. *Clock* = la frequenza che il circuito regge davvero. *Trasporto* = il viaggio dei valori da una FPGA all'altra; *leggero* e *pesante* sono il suo
caso migliore e peggiore. *CL* = la parte nostra dentro la FPGA di AWS. *PCIM* = la via con cui una FPGA scrive da sola nella memoria dell'host. *VCPL* = cicli di clock per calcolare un ciclo del chip.

## 2. Cosa ha verificato / cosa NON ha verificato
- **MISURATO da altri lavori, usato qui senza rifarlo:** lr10 vero compilato per 8 FPGA in due divisioni, VCPL 3.074 e 3.164 a 266 core (`../lr10-fnxir/RISULTATI-LR10.md` §4); i calendari completi del Rocket a 64 core
  per la v4, controllati e provati sull'RTL, e quelli per la strada B (`../quota-scambio/RISULTATI.md` §1 e §4).
- **MISURATO qui:** passi di consegna e istruzioni in più della v4 sul Rocket a 64 core (`conti-d4/dati.txt`).
- **STIMATO:** il trasporto (da una FPGA vera, non da 8); lo scambio dentro la macchina per lr10, 693 cicli: è il più alto fra 60 conti del caricatore, che dà un limite alto, con le parole vere di lr10 ma i core di
  arrivo del Rocket a 64 core. Sull'RTL quattro casi danno 289-410 (`conti-d4/lr10_scambio.txt`).
- **I conti** sono in `conti-d4/lr10_vero.py`, rifatti in un altro modo in `lr10_vero.awk`, che rilegge i numeri dai file degli altri lavori: stesse righe (`lr10_vero.txt`).
- **lr10 è senza lo stato che non arriva alle uscite** (due contatori di debug): con quello non arriva a 3 volte in nessuna strada. Toglierlo è nei giorni di §4.
- **NON verificato:** clock e area di A, B e v4 (serve la sintesi); 8 FPGA insieme; quanto presto partono e quanto tardi servono i valori in lr10, quindi lì il vantaggio della v4 su B va da quasi zero a circa il 17 %.
- **Vale senza un banco di prova che interviene a ogni ciclo.** Con quello si scambia due volte per ciclo e tutte le strade rallentano.
- **Un numero mio di ieri era sbagliato:** lo scambio dentro la macchina, 381-788 cicli, era misurato con i valori ricevuti messi in core a caso. Con i core veri del Rocket a 64 core è 749-1.401, e fino a
  1.915 se i valori partono presto (MISURATO, `CONFRONTO-D4-stime.md` §2). Il contratto `ISA-v4.md` 4.1 è corretto.

## 3. La velocità
**lr10 vero,** 266 core per FPGA, 250 MHz, quante volte il miglior Verilator (STIMATO). q = in che punto del calcolo parte l'ultimo valore; d = in che punto serve il primo ricevuto.

| | A | B | v4, d = 0 | v4, d = 20 % |
| --- | --- | --- | --- | --- |
| pesante, q 40 % | 4,9-5,0 | 7,3 | 7,3 | 7,3 |
| pesante, q 60 % | 4,9-5,0 | 6,4-6,5 | 6,3-6,4 | 7,3 |
| pesante, q 80 % | 4,9-5,0 | 5,6-5,7 | 5,5-5,6 | 6,3-6,4 |
| pesante, q 100 % | 4,9-5,0 | 4,9-5,0 | 4,9 | 5,5-5,6 |
| leggero, da q 100 a q 40 % | 5,9-6,1 | da 5,9-6,1 a 8,1-8,3 | da 5,8-5,9 a 8,3-8,6 | da 6,7-6,9 a 8,3-8,6 |

**Rocket a 64 core,** 8 FPGA, stessa divisione per le tre strade, tre compilazioni (calendari MISURATI, trasporto STIMATO). Alla B si aggiunge la scrittura nei registri a motore fermo, con il circuito veloce da fare:

| Trasporto | A | B | v4 | v4 contro A | v4 contro B |
| --- | --- | --- | --- | --- | --- |
| lento | 6.496 / 7.356 / 6.765 | 5.490 / 5.517 / 5.450 | 4.690 / 4.696 / 4.679 | 1,39-1,57 | **1,16-1,17** |
| veloce | 5.530 / 6.390 / 5.799 | 4.524 / 4.992 / 4.651 | 4.163 / 4.643 / 4.327 | 1,33-1,38 | **1,07-1,09** |

La v4 vince perché ogni lotto arriva quando serve, mentre la B deve ricevere tutto prima di ripartire. I registri della rete stanno nei 256 del core di oggi (al più 252): il banco più grande non serve.

## 4. Giorni e soldi che mancano (STIMATI)
Lavoro per lavoro e con il motivo: `CONFRONTO-D4-stime.md` §4. Da ieri cambiano tre righe: la misura di q e d è fatta (−1,5 per B e v4), si aggiungono la divisione in due passi (+1) e lo stato
morto con le parole non lette (+1). Queste due servono a tutte le strade, e il lavoro sul compilatore le sta già facendo.

| | A | B | v4 |
| --- | --- | --- | --- |
| Compilatore per 8 FPGA | 3 | 6 | 10 |
| Divisione in due passi, stato morto, parole non lette | 2 | 2 | 2 |
| Attacco alla shell | 0 | 0 | 2 |
| Scambio fra FPGA nella CL (PCIM) | 5 | 5 | 5 |
| Scambio veloce dentro il core di oggi | 5 | 5 | 0 |
| Programma host | 11,5 | 11,5 | 14,5 |
| Comandi AWS, programma e memoria nelle URAM | 1,5 | 1,5 | 2 |
| **Totale** | **28** | **31** | **35,5** |

- **Sintesi:** 30 per 299 € (9,97 € l'una a 11 ore) in tutte le strade, una volta sola se si fanno sul core giusto. Farle sul core di oggi così com'è vuol dire pagarle due volte.
- I lavori simili sono finiti molto prima della stima (core v4: 18 giorni stimati, mezza giornata), ma vale per tutte e tre le strade.

## 5. Cosa fare, in ordine
1. **Subito, 0 €:** attacco della v4 alla shell, comandi AWS, area con Yosys (3 giorni). Raccolta e consegna devono essere collegate, al PCIM o fra loro con un giro di registri: con le porte ferme a zero
   il sintetizzatore ne toglie gran parte e il clock esce troppo bello. I rapporti devono stampare il percorso peggiore **pezzo per pezzo** (oggi `rapporti.tcl` stampa solo il peggiore di tutti).
2. **Una sintesi della v4,** 64 core come quella in corso, dentro le 5 approvate. La lancia Mirco. Poi la regola, contro il clock della sintesi del core di oggi:
   - **clock v4 almeno il 90 % → v4.** A quel punto resta alla pari o meglio della B anche nel caso misurato peggiore (1,07 × 0,90 = 0,96, cioè al più il 4 % dietro);
   - **sotto il 90 % →** un registro in più sul percorso peggiore e un'altra sintesi (1-2 giorni, 9-20 €, sempre dentro le 5). **Se è ancora sotto, si va con la B.**
3. **Prima delle 30, una sintesi alla taglia di lr10** (266 core): le 30 partono se regge almeno **134 MHz**, che bastano per 3 volte anche nel caso peggiore della tabella. Se no, decide Mirco: si corregge il
   percorso peggiore, o si usano meno core per FPGA.

**Quale numero della sintesi in corso (core di oggi) può cambiare la risposta:**
- **il suo clock:** è il metro della regola qui sopra;
- **dove sta il percorso peggiore:** se è nella parte che emette le istruzioni è un cattivo segno per la v4, che lì aggiunge logica, e va corretto prima della sua sintesi. Se è in ALU, banco o rete non cambia niente
  fra le strade. Se è nel buffer degli `XSEND` conta il percorso dopo, perché B e v4 quel buffer lo rimpiccioliscono;
- **le BRAM:** a 266 core la v4 ne vuole 1.418 su 2.016, la B 1.285 (`CONFRONTO-D4-stime.md` §5).

**Piano B:** la strada B. Tornarci dopo la sintesi della v4 costa 3 giorni e 9-20 € (il doppio di euro se si prova il registro); raccolta e consegna della v4 si riusano. Anche la A arriva all'obiettivo.
**Se Mirco dice no alla v4:** si fa la B, non la A: 3 giorni in più, e sul Rocket a 64 core va 1,18-1,33 volte più veloce.

## 6. Revisione
La prima versione ha fatto 25 giri (tabella in `CONFRONTO-D4-stime.md` §7, rapporti `gstack/29`-`103`). Questa versione ha solo i numeri nuovi e una procedura più corta. Critici / alti / medi / bassi.

| Giro | gstack `plan-ceo-review` | gstack `review` completa | Revisore esterno | Dopo |
| --- | --- | --- | --- | --- |
