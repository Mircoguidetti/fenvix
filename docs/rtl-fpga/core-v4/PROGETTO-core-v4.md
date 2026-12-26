# Progetto: il core sull'ISA v4, un Vcycle alla volta (V = 1), 22/12/2026

Contratto da seguire: `docs/rtl-fpga/isa-v4/ISA-v4.md`. Codice: `lab/rtl-fpga/core-v4/`. Tutto in Verilator, 0 €.
Etichette: MISURATO, STIMATO, DICHIARATO, RIPORTATO. Le scelte sono "decise da Claude, da rivedere".

## Cosa ha verificato / cosa NON ha verificato
- Verificato (lettura del codice): i tempi e i segnali del core v2 (`fase3/rtl/fnx_core.sv`, `fnx_nodo.sv`, `fnx_macchina.sv`), il
  modello v4 (`isa-v4/modello_v4.py`) e il contratto intero. Cercato nel repository prima di cominciare: non esisteva un core v4 né un altro uso
  della cassetta fuori da `isa-v4/`.
- NON verificato: area e frequenza. Nessuna di queste parti è passata da Vivado: lo fa la sintesi, a pagamento e decisa da
  Mirco. Le misure di memoria qui sotto sono conti (STIMATO).
- NON verificato: l'attacco alla shell F2 (chi porta le righe da una FPGA all'altra). Il core si ferma a due porte a righe
  da 64 B; il DMA è un lavoro dopo (§5).

## 1. Cosa esiste già, e come si usa

| Pezzo | Dove | Uso |
| --- | --- | --- |
| Banco dei registri N4 | `n4-memoria/banco-diviso/rf_diviso_rete256_lutram.v` | dal suo posto, senza copia |
| Nodo della rete | `fase3/rtl/fnx_nodo.sv` | dal suo posto, senza copia |
| ALU | dentro `fase3/rtl/fnx_core.sv` (un blocco `always_comb`, non un modulo) | copiata uguale in `fnx4_alu.sv`; una prova confronta i due testi e fallisce se la fase 3 cambia la sua |
| Regole, controlli statici, modello lento | `isa-v4/modello_v4.py`, `genera_v4.py` | da fuori: ogni programma passa prima da lì |
| Costruzione con Verilator | `fase3/banco/rtl.py` | come esempio; il banco nuovo ha più FPGA e le pause |
| Programmi densi v2 | `fase3/banco/genera.py` | solo come esempio: non si convertono, perché violano le regole nuove di ISA §2.4 e §2.5 (il modello v4 ne rifiuta 60 su 60, MISURATO, `gstack/02`). Il generatore denso v4 è nuovo (§3) |
| Compilatore v2 di prova | `fase3/programmi/compila_v2.py` | da fuori, per i chip veri con F = 1 (§4) |

**Se la prima sintesi trova un pezzo lento.** Banco o rete: la correzione nella fase 3 arriva qui da sola, se tiene le
stesse porte e gli stessi tempi. ALU: la prova dice che i testi sono diversi, si ricopia il blocco. Se la correzione aggiunge
uno stadio, qui cambia solo il punto in cui l'ALU entra nella pipeline (stadio 1 → 2): L = 14 lascia 11 stadi vuoti.

## 2. Come funziona

### 2.1 Il core (`fnx4_core.sv`)
Stessa pipeline della v2: emissione a t, registri a t + 1, ALU a t + 1, scrittura alla fine di t + L − 1. Cambia questo:
1. **Periodi attaccati.** La lettura del programma, arrivata all'ultima parola, riparte dalla prima senza buchi. La prima parola
   ha un segno `primo` e va in testa solo all'ultimo ciclo del periodo (`fine`). I 4 cicli di preparazione restano solo
   all'avvio della corsa.
2. **Pausa.** Il core emette solo quando la macchina dice `avanza`. Testa e contatore dei NOP restano fermi; pipeline e rete
   vanno avanti (ISA §5.3).
3. **Zone doppie.** Quando una parola entra nella coda si calcola, campo per campo, se è un registro di una zona doppia (5 bit
   in più). Quando passa nella testa, il bit basso di quei campi fa XOR con j mod 2. Per la parola `primo` conta il j del periodo che
   comincia: il bit di parità del core si gira nello stesso momento. La strada testa → banco non cambia.
4. **Cassetta.** Una RAM da 2 · Cp parole da 16 bit per core. `XRCV` la legge allo stadio 1 ed entra nella pipeline allo stadio
   2, come una `LLD`. La scrive solo la consegna (o l'host da fermo).
5. **`XSEND`.** Il valore va in una coda da XF = 512 parole. La v2 ha un buffer da 4.096 × 32 bit per core: STIMATO 4 BRAM36
   (se Vivado lo mette nelle BRAM; Yosys lo mette nelle LUT, `CONFRONTO-D4-stime.md` §5) contro mezza; cassetta compresa, 3 BRAM36 in meno per core. In cambio la macchina ha memorie nuove, una volta per FPGA:
   raccolta 24, consegna 32, righe dei lotti in partenza e in arrivo 32, cioè 88 BRAM36 con le misure di partenza (STIMATO).
   Con 96 core il saldo è 200 BRAM36 in meno; con 9 core 61 in più. La tabella della consegna può scendere a 1.024 voci
   (8 invece di 32) se ogni parola va in un core solo **e le parole di una riga vanno in core diversi**: per la matrice di A2
   bastano 336 passi se ogni passo è pieno, ma con ogni riga intera in un core solo sono 2.666. Quella della raccolta no: servono 547
   passi solo se ogni passo è pieno, 547-611 con gli `XSEND` in fondo al periodo (547 in `scambio_a2.py`), 1.824-3.195 se sono
   sparsi (`gstack/08`), fino a 3.685 se lo sono su quasi tutto il periodo e i valori sono tutti diversi (`gstack/20`), **e solo se le `voci` di ogni lotto sono nell'ordine in cui partono i loro `XSEND`**. Quell'ordine lo sceglie il
   compilatore e il caricatore non può cambiarlo: con un ordine a caso, sulla FPGA 3 di A2, i passi con gli `XSEND` in fondo salgono da circa
   550 a 840-2.350, e con gli `XSEND` sparsi possono passare 4.096, che si rifiuta (`gstack/20`).
6. **Core senza memoria locale** (O8 di `PIANO-v4.md`, sì di Mirco): parametro `SENZA_MEM`, un bit per core.

### 2.2 Il passo (`fnx4_passo.sv`), uno per FPGA
Tiene j e t, riceve N e la maschera dai registri della macchina (il numero di corsa va a raccolta e consegna) e decide a ogni ciclo
vero se la FPGA avanza.
- La decisione passa da DP registri prima di arrivare ai core, uguale per tutti: così la sintesi può spandere il segnale. Non
  serve prevedere niente, perché tutto quello che segue è spostato di DP cicli. L'apertura dei lotti guarda j spostato di
  altrettanto: così una copia non si riscrive mentre un core la sta ancora leggendo, con qualunque DP. La lettura della
  cassetta è già finita, perché l'ultima `XRCV` sta almeno L cicli prima della fine del periodo.
- **Agenda:** una tabella in ordine di ciclo con due tipi di voce: "qui serve il lotto i" (la scadenza) e "qui comincia il
  lotto i" (il primo `XSEND`: serve un credito). Un lettore la scorre in anticipo, una voce per ciclo, al più un periodo
  avanti. La FPGA si ferma solo se arriva al ciclo di una voce non ancora soddisfatta. Nel primo periodo di una
  corsa lo stato è già nella cassetta: ogni lotto di stato parte con una copia già "pronta" (ISA §5.2).
- **Credito:** la voce "comincia il lotto i" prenota un posto se copie in viaggio più prenotazioni sono meno di Q. Quando il lotto
  parte la prenotazione diventa una copia in viaggio. All'avvio di una corsa le prenotazioni tornano a zero (il lettore può
  averne prese per un periodo che non c'è stato); le copie in viaggio no.
- Fine del periodo: se il programma ha la fermata, serve la parola di j (se non ce l'ha, si contano solo gli N). Se in AND con la maschera
  non è 0, o se i Vcycle sono N, si passa allo
  scolo; se no il periodo dopo comincia al ciclo dopo, senza buchi.
- Pausa: almeno max(1, hmax) cicli.
- Scolo: si aspettano la pipeline, la rete, la raccolta, i lotti di stato dell'ultimo Vcycle **e la consegna che sta scrivendo**
  (di qualunque tipo: se no un ingresso a metà copre gli ingressi fermi scritti dall'host). Poi la FPGA è ferma.

### 2.3 La raccolta (`fnx4_raccolta.sv`)
Porta i valori delle code degli `XSEND` nelle righe da 32 parole dei lotti in uscita. La guida una tabella fissa, fatta dal
caricatore: ogni passo prende al più CN = 8 parole da core diversi e le scrive in una riga. Ogni passo porta il ciclo
logico di emissione del suo ultimo `XSEND`, e parte quando quel ciclo è stato emesso da almeno L cicli **veri**: nessun segnale
torna dai core. Quando un lotto è completo parte. Un valore che sta in più lotti (la fermata sta in F + 1) si legge una volta
per lotto ed esce dalla coda solo all'ultima.

La raccolta non si ferma mai per altri motivi (lo spazio in uscita lo garantisce il credito). Durante una pausa i valori già
partiti arrivano, ma arriva anche il permesso di prenderli, perché si contano cicli veri: una pausa dà solo tempo in più alla
raccolta. Quindi il caso peggiore per le code è senza pause, e lo calcola il caricatore: un programma che le farebbe
traboccare si rifiuta al caricamento. Una coda che trabocca accende comunque un errore.

Fra la raccolta e le code dei core ci sono DT registri all'andata e DT al ritorno, uguali per tutti: come DP per `avanza`, servono alla
sintesi per spandere i segnali sul chip. Tutto il passo si sposta di 2 · DT cicli: la tabella non cambia, il caricatore aggiunge
DT al conto delle code e 2 · DT a quello dello scambio. Per questo DT deve essere uguale a quello del core costruito (§2.7).

### 2.4 La consegna (`fnx4_consegna.sv`)
Ogni lotto in arrivo ha Q posti nella memoria di arrivo: il credito garantisce che ce n'è sempre uno libero, quindi la porta di
arrivo non dice mai "aspetta". È la forma "una coda per ogni lotto" di ISA §5.1. A ogni giro si guarda un lotto, in
quest'ordine: corsa più nuova di quella della FPGA → aspetta, anche se la FPGA è ferma; corsa vecchia o FPGA ferma → si butta;
copia ancora in uso → aspetta; se no si scrive nelle cassette e alla fine diventa "pronto". In tutti i casi in cui esce torna un credito.
**Dal 23/12 (prima della sintesi di prova):** guardare un lotto costa 4 cicli e non 3, perché confronti e decisione stanno in due cicli (se nel mezzo cambia
lo stato o j si guarda di nuovo; la corsa cambia solo a FPGA ferma, dove un lotto si butta o aspetta, e l'avvio cambia anche lo stato); e fra la consegna e le cassette ci sono DT registri, come per la raccolta. I valori non cambiano, il contratto neanche;
cambia il conto dello scambio del caricatore (un ciclo per lotto in arrivo, più DT).

**Punto aperto di ISA §13, chiuso qui:** un core prende al più una parola per passo. L'ordine dei passi della consegna lo sceglie il
caricatore, non il compilatore: il contratto e il lotto non cambiano. Per la raccolta invece conta l'ordine delle `voci` (§2.1, punto 5).

### 2.5 Le porte della macchina
- **Host (N1):** quella della v2, con in più la cassetta, i registri della corsa (N, maschera, numero di corsa, j, ingressi
  fermi), i conti del credito e le tabelle. **Il numero di corsa nuovo e l'avvio sono la stessa scrittura**: fra i due non c'è
  nessun ciclo in cui la FPGA è ferma con il numero già nuovo, e butterebbe i lotti buoni di chi è partito prima (ISA
  §5.6). Il registro del solo numero serve a caricamento e ripristino. Tre registri di sola lettura (più uno per core, per la
  memoria) dicono tutte le misure del core costruito: chi carica le confronta con il programma e con le tabelle.
- **Righe in uscita e in arrivo:** 512 bit con a fianco lotto, corsa, k, numero di riga e "ultima". **Crediti:** un lotto per
  volta nei due versi. Come queste informazioni entrano nei byte di una riga lo decide il lavoro sulla shell.

- **Dal 23/12: nessun registro della macchina arriva dentro tutti i core, e nessuno dipende da tutti** (`fnx4_macchina.sv`, `fnx4_passo.sv`). I core sono sparsi su tutto il chip: un filo così decide il clock, come nel core di oggi
  (112,9 MHz, `CONFRONTO-D4.md` §5). Ogni core ha la sua copia, in un registro, di quello che riceve: motore non fermo, preparazione, avanza, fine del periodo, `Rnd`, bit basso di j. I cicli sono gli stessi, perché la copia prende il
  valore che il registro del passo sta per prendere (`…_d`). Gli errori tornano con un registro per core e uno per riga. Tre cose si vedono da fuori:
  - il motore risulta fermo un ciclo dopo (il passo è già fermo, i core lo sanno il ciclo dopo; in mezzo `o_stato` dice ancora "scolo");
  - gli errori dei core si accendono 2 cicli dopo;
  - la preparazione deve durare almeno 3 cicli (`NPREP`; sono 4).
- **`HR`: registri sulla porta dell'host.** Con `HR = 0` la macchina risponde il ciclo dopo, come sempre: è quella delle prove del core. Con `HR = 1`, per la CL vera, ci sono due registri all'andata (il secondo è di ogni core) e tre al ritorno
  (core, riga, uscita): risponde 6 cicli dopo. La provano le prove della CL (`core-v4-shell/prove_cl4.py` e `guasti_cl4.py`).

### 2.6 Cosa si prepara per V = 2
Raccolta e consegna restano quasi uguali. Mancano: il bit `u` (uno spegnimento nel primo periodo), la seconda raccolta per
lotto, la chiusura di j − 1 invece di j, l'apertura della fermata (k + V − 2 nella consegna), e lo scolo: con V = 2 non aspetta i
lotti di stato, e quelli del Vcycle buttato non entrano nel conto (se no la FPGA non si ferma mai).

### 2.7 Cosa rifiuta il caricatore
Il contratto permette più cose di questo core. Si rifiutano al caricamento, con il motivo: `voli` = 2; R diverso da 2.048 o Rn
diverso da 256 (è il banco N4 misurato); L < 3; VCPL sopra 65.535; programma di un core più lungo di 4.096 parole; un posto di
cassetta usato, W, Q, numero di lotti o lunghezza delle tabelle oltre quelli costruiti; lotti di più di 255 righe, o più di 1.024 righe per verso
contando le Q copie; code degli `XSEND` che traboccano. CN sopra 8, XF non potenza di 2 o meno di 2, DT = 0 (li rifiuta anche la
costruzione dell'RTL). `LLD`, `LST` o una memoria del chip su un core senza memoria. L, NX, NY, CN e DT devono essere **uguali** a quelli
del core costruito, le altre misure non più grandi: su una FPGA
vera un L o un CN diverso darebbe valori sbagliati senza nessun errore, quindi si leggono i registri delle misure prima di caricare. DP si legge
e basta: non cambia i valori, serve a scegliere X. Il conto delle code
va avanti finché un periodo comincia come quello prima; se i passi della raccolta sono più dei cicli del periodo, il ritardo
cresce sempre e il programma si rifiuta.

Non si rifiutano, perché rallentano e basta, un'agenda con più voci dei cicli del periodo e una consegna con più lavoro dei cicli del
periodo (4 cicli per lotto di stato o di fermata, più i suoi passi, almeno 1): fanno pause di continuo, il caricatore lo dice (`avvisi`) e il conto dello
scambio risponde che nessun X basta. Il caricatore avvisa anche quando la consegna ci sta così, ma non se gli ingressi arrivano a flusso o i lotti
arrivano in anticipo e si riguardano (altri 4 cicli per lotto). Si dice all'host, senza rifiutare, anche una parola di ingresso che nessuno usa
(ISA §8).

Le regole che si vedono solo eseguendo (lotti e copie che non valgono come il registro, cassetta di partenza, valori sopra la larghezza,
letture con una scrittura in volo) il caricatore non le vede. Le controlla il modello Python nei primi Vcycle: due prima di ogni programma
delle prove (tranne quelli sbagliati apposta), venti prima di ogni chip vero. Una violazione che dipende dai dati e viene dopo non si vede:
sui chip veri la mostra il confronto con l'interprete.

## 3. Modello e banco
- **Modello C++ (`motore4.cpp`)**, V = 1: esegue un Vcycle intero di tutte le FPGA e tiene ogni effetto (core, tipo, posto,
  valore, ciclo logico). I controlli delle regole restano nel modello Python: ogni programma passa prima dai suoi
  controlli statici e da qualche Vcycle eseguito lì (§2.7), perché modello C++ e RTL sarebbero d'accordo anche su un programma vietato. Il C++ si
  prova contro il Python: stato a ogni fermata, uscite, parola della fermata.
- **Banco (`banco4.cpp`)**: F macchine RTL, un trasporto con ritardi e fermate a caso, l'host (ingressi fermi, a flusso o
  reattivi). Vede dalla RTL in quale ciclo vero parte ogni ciclo logico e da lì sa quando deve arrivare ogni effetto del
  modello: confronta tutte le scritture di tutti i core nei registri, nella memoria e nelle code degli `XSEND` a **ogni ciclo
  vero**, pause comprese (quelle nella cassetta si vedono dalle `XRCV` e, per lo stato, a ogni fermata). Poi confronta i lotti parola
  per parola, lo stato intero a ogni fermata (letto dalla simulazione; con la porta dell'host alla fine di ogni programma), j, gli errori
  accesi, la durata di ogni pausa, e
  che ogni lotto, anche verso l'host, non abbia mai più di Q copie in viaggio. Misura lo scambio dei lotti di stato e della fermata, che nel contratto
  hanno lo stesso X (ultimo `XSEND` arrivato → lotto pronto o parola arrivata, trasporto compreso); i DP cicli della decisione e la coda dell'agenda li aggiunge il conto del
  caricatore, che conta anche i passi della raccolta rimasti indietro dal periodo prima e quanto una FPGA può partire dopo un'altra
  perché all'avvio aspetta la sua agenda (una voce per ciclo, più la durata minima di una pausa, max(1, hmax)). Con ingressi fermi, Q sufficiente, agenda e consegna che stanno nel
  periodo (§2.7), FPGA che partono insieme e un X che copre tutto questo, dopo il primo periodo di
  una corsa non ci devono essere pause. Nel primo ce ne possono essere alcune corte, dove più voci dell'agenda (scadenze o primi
  `XSEND`) cadono in cicli vicini: l'agenda si legge una voce per ciclo e all'avvio ha solo i 4 cicli di preparazione di anticipo. X non copre gli ingressi a flusso.
  All'accensione registri e memorie della simulazione partono da valori a caso: un reset che manca si vede.
- **Generatore denso v4 (`denso4.py`)**: programmi pieni (quasi nessun NOP) che rispettano ISA §2.4 e §2.5, provati con L = 3, 4, 7 e 14,
  tori fino a 12 × 8, letture appena il valore c'è, zone doppie, molti lotti. Serve perché `genera_v4` usa L fino a 5 e al più 6
  core.
- **Prove:** programmi a caso di `genera_v4` (1-3 FPGA, quelli con Rn = 256 e L ≥ 3), programmi densi, prove dirette (corsa da 1,
  fermata, lotti vecchi e nuovi, FPGA che parte tardi, consegna a metà quando il motore si ferma, credito prenotato e non usato,
  partenza da un j e da un numero di corsa scritti dall'host (7, 65.533, 2^32 − 5), programma senza fermata, DP = 12 con L = 3 (serve DP ≥ L
  + 8 perché un'apertura troppo presto si veda per un lotto che già aspettava, L + 6 per uno appena arrivato; provato con il
  guasto), i limiti dichiarati uno per uno (4.096 parole, VCPL 65.535, W da 1 a 32.768, 255 righe, 64 lotti nei due versi, 8 FPGA, più di
  2.048 passi di raccolta e di consegna, una coda con più di 256 valori, scadenze e `XSEND` oltre il ciclo 62.000, 70.000 Vcycle in una
  corsa, N = 2^32 − 1), lo scambio con l'X calcolato (casi peggiori e programmi a caso pieni di `XSEND`: 0 pause dopo il primo periodo), reset a metà corsa, Q =
  1, periodo pieno senza NOP, core senza programma), porta dell'host, **guasti**
  (si rompe apposta una riga alla volta dell'RTL e si guarda che una prova se ne accorga).

## 4. Chip veri, e cosa manca al compilatore per la v4
**Senza compilatore v4** si può già provare un chip vero con **una FPGA**: PicoRV32 e Rocket compilati da `compila_v2.py`, con
una conversione di prova (ingressi con `XRCV` in testa, uscite con `XSEND` in coda, tutto il resto spostato, le costanti a zero
scritte in `init`, che la v2 lascia fuori, e la mappa dei nomi v4; `chip/chip4.py`). Serve a provare
il core con programmi veri, non a misurare la velocità.

**Con più FPGA serve il compilatore.** Cosa manca, STIMATO in giorni da senior:

| Pezzo | g | Motivo |
| --- | --- | --- |
| Registri a due parti con F > 1 | 1 | `compila_v2.py` fa solo F = 1: mancano gli arrivi da altre FPGA |
| `XRCV` nel calendario al posto degli scambi a fine Vcycle | 2 | nodi nuovi, con una scadenza; un ingresso per core e poi `SEND` |
| Divisione in lotti, ordine delle voci (quello degli `XSEND`, §2.1) e scelta delle scadenze (voce B del piano, V = 1) | 3 | prima i valori per altre FPGA, poi quelli locali; X = trasporto (890-1.878 cicli) + scambio dentro la macchina + DP + agenda. Con la matrice di A2 (8 FPGA, 96 core) lo scambio dentro la macchina è 387 cicli con gli `XSEND` sparsi e 788-789 se partono tutti insieme (MISURATO sull'RTL il 23/12, `scambio_a2.py`; il conto del caricatore, che è un limite alto e comprende DP e agenda, dà 700 e 1.236), ma lì i core di arrivo sono a caso. Con quelli veri è 1.128-1.841 (un programma), e 749-1.915 (sei programmi) se di uno stesso lotto un core riceve al più 16 valori e gli altri arrivano con un `SEND` (`conti-d4/scambio_vero.txt`): la divisione in lotti deve farlo. Si prova da 1.650 a 4.300 cicli (890 + 749 e 1.878 + 2.390, arrotondati) e l'X giusto per ogni programma lo dà `scambio_massimo` |
| Costanti a zero, uscite riscritte, mappa, `lotti` nel file | 1 | regole di ISA §2.5 e §8 |
| Prove su PicoRV32 e Rocket con 2-8 FPGA, gstack e revisore | 3 | |
| **Totale** | **10** | 0 €; lo schedule con V = 2 (5 + 2 g, `PIANO-v4.md`) è a parte |

Non si comincia in questo lavoro: tocca al coordinatore decidere quando.

## 5. Cosa resta fuori
V = 2; il compilatore v4; il DMA fra FPGA e la shell; la sintesi; il runtime dell'host in C (qui il caricatore è in Python).

**Un difetto piccolo da correggere con il prossimo cambio del core** (trovato il 23/12 da un revisore; c'era già il 22/12): dopo una corsa con zero passi di raccolta, se l'host carica un altro programma senza fare il reset, la raccolta
può partire appena si scrive `n_passi`, a motore fermo e con le tabelle vecchie, e mandare righe che nessuno ha chiesto (`fnx4_raccolta.sv`, `rel`). Per ora: un reset prima di ogni caricamento. Correzione: `rel` e `ta` a zero quando
`n_passi` è zero, con una prova. Non cambia la sintesi di prova. **Fatta il 26/12** con il circuito della corsia (`../lane-circuit/PIANO.md` §3.3), con la prova in `prove4.py`: il reset prima di ogni caricamento non serve più per questo.

## 6. Stima

| Parte | g | Motivo | Piano B |
| --- | --- | --- | --- |
| Progetto | 0,5 | questo file | — |
| Caricatore: tabelle di agenda, raccolta e consegna | 1 | tre ordinamenti, più il conto delle code | tabelle senza accorpare (una parola per passo) |
| Modello C++ e confronto con il Python | 1,5 | più semplice di quello v2: i controlli restano nel Python | il modello Python nel banco, più lento |
| Banco con più FPGA, trasporto e host | 2 | la parte nuova è legare i cicli veri ai logici | confronto solo dello stato a fine periodo |
| Core: periodi attaccati, pausa, doppie, cassetta | 1,5 | ISA §10: 1 + 0,5 + 1, meno quello che sta nel passo | una pausa di hmax a ogni periodo |
| Passo: agenda, crediti, fermata, scolo | 1,5 | ISA §10: 1 + 1,5, senza V = 2 | tutte le scadenze a inizio periodo |
| Raccolta e consegna | 2,5 | ISA §10: 3, con una raccolta sola per lotto | CN = 1, più lente ma più semplici |
| Porta dell'host | 0,5 | estende quella della v2 | — |
| Generatore denso v4 | 1,5 | nuovo: regole di ISA §2.4 e §2.5 e i lotti | `genera_v4` con L e tori più grandi, meno denso |
| Prove a caso, dirette, guasti | 3 | nella fase 3 erano 3 g (P4) + 1 g (P7), con il banco dentro | — |
| Chip veri con F = 1 | 1 | conversione di prova, poi le corse | solo PicoRV32 |
| gstack e revisore | 1,5 | | — |
| **Totale** | **18** | 0 €. In ISA §10 erano 13 senza il modello C++, il generatore denso e i chip veri | |

## 7. Scelte (decise da Claude, da rivedere)
1. Agenda, raccolta e consegna guidate da tabelle fisse, non da logica che decide: il programma è già tutto noto prima.
2. Credito preso al **primo** `XSEND` del lotto, non a ognuno: più severo del contratto, mai più permissivo.
3. In scolo si prendono solo i lotti di stato; ingressi e fermate si buttano. Per l'ISA è come se fossero arrivati dopo.
4. Una coda per ogni lotto, con Q fino a 4 e al più 64 lotti in arrivo e 64 in partenza per FPGA (parametri).
5. VCPL al più 65.535 (16 bit nelle tabelle): sul Rocket a 64 core è 4.450-5.040 (MISURATO, `fase3a/a2/RISULTATI-A2.md`).

## 8. Revisione
Un giro = skill gstack 1.113.1.0 `plan-eng-review` e un revisore esterno (un'altra istanza di Claude, nuova, che riceve solo i file
e la domanda; Codex non è installato). Rapporti in `gstack/`. Voti: critici / alti / medi / bassi, solo con la prova.

| Giro | `plan-eng-review` | Revisore esterno | Dopo |
| --- | --- | --- | --- |
| 1 | 0 / 1 / 5 / 4 NON PULITO | 0 / 3 / 3 / 1 NON PULITO | corretti tutti: ordine dei controlli nella consegna, scolo che aspetta la consegna, conto delle code, credito, limiti dichiarati, generatore denso, Q controllato |
| 2 | 0 / 0 / 2 / 4 PULITO | 0 / 0 / 2 / 1 PULITO | corretti tutti: programma senza fermata, limite di 4.096 parole, prova "zero pause" con tutti i ritardi, partenze scritte dall'host, conto delle code a regime |
| 3 | 0 / 0 / 1 / 4 PULITO | 0 / 0 / 1 / 3 PULITO | corretti tutti: X con lo scambio dentro la macchina, numero di corsa e avvio nella stessa scrittura (il core lo faceva già, non era scritto), pausa nel primo periodo, prova con DP grande, misure del core lette prima di caricare, conto intero delle memorie, limiti delle righe, conversione dei chip veri |
| 4 | 0 / 0 / 0 / 4 PULITO | 0 / 0 / 3 / 1 PULITO | corretti tutti: tutte le misure del core nei registri (prima mancavano CN e le tabelle), passi veri della raccolta per A2, core senza memoria (O8), pause all'avvio, frasi sul banco e sull'apertura. In più, deciso da Claude: DT registri fra raccolta e core |
| 5 | 0 / 0 / 0 / 7 PULITO | 0 / 0 / 1 / 6 PULITO | corretti tutti: conto dello scambio con il ritardo del periodo prima (era troppo basso), regole che si vedono solo eseguendo, DP nei registri, scolo per V = 2, condizione vera per la tabella della consegna, agenda più lunga del periodo, frasi su banco, cassetta e L |
| 6 | 0 / 0 / 1 / 2 PULITO | 0 / 0 / 1 / 1 PULITO | corretti tutti: il conto dello scambio vale anche per la fermata, dice quando la consegna non sta nel periodo, limite dichiarato del controllo a due Vcycle |
| 7 | 0 / 0 / 0 / 2 PULITO | 0 / 0 / 1 / 2 PULITO | corretti tutti: ordine delle parole nei lotti in uscita (regola per il compilatore), ritardo d'avvio fra FPGA dentro X, soglia vera della consegna |
| 8 | 0 / 0 / 0 / 2 PULITO | 0 / 0 / 1 / 4 PULITO | corretti tutti: scambio dentro la macchina misurato con le quantità di Rocket (787-788 cicli, non 588), durata minima di una pausa dentro X, frasi su prove e limiti |
| 9 | 0 / 0 / 0 / 1 PULITO | 0 / 0 / 0 / 2 PULITO | corretti tutti: controllo delle regole anche nella misura con A2, X da provare da 1.250, passi della raccolta. Solo bassi: chiuso qui (regola di Mirco del 22/12) |
