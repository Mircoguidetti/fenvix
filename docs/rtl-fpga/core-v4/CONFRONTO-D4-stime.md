# Decisione D4: core di oggi (ISA v2) o core v4, prima delle 30 sintesi (22/12/2026)

Richiesta: `PIANO-v4.md` §11, D4 ("prima delle 30 sintesi si confrontano due numeri, costo del cambio del core e costo delle sintesi in
più"). **Decide Mirco.** Etichette: MISURATO, STIMATO, DICHIARATO, RIPORTATO.

**SUPERATA il 23/12/2026 da `CONFRONTO-D4.md`.** Qui lr10 era stimato dal Rocket a 64 core: lr10 vero scambia molto meno, e quasi tutto quello che §6 voleva misurare adesso è misurato.
Restano validi e si leggono qui: le misure del 64 core (§2), i giorni lavoro per lavoro (§4), l'area (§5) e la storia della revisione (§7). **Non usare i numeri di lr10 né la procedura di §6.**

## 1. La risposta
**Domanda per Mirco: passiamo al core v4 e gli diamo una delle 5 sintesi già approvate (di solito 9-15 €, al massimo 20)? Io consiglio sì.**

- **Le 30 sintesi sul core di oggi così com'è non si fanno.** Con 8 FPGA non sa scambiare in fretta, e il pezzo che manca cambia il circuito: andrebbero rifatte.
- **La scelta si conferma con R** (velocità della v4 diviso velocità della strada B, §3), rifatto con i valori misurati in sei casi prima di scrivere il
  compilatore. **R da 0,95 in su: v4. Sotto: B.** Se i sei casi non sono d'accordo, o se la strada scelta non arriva all'obiettivo, decide Mirco (§6).
  Se la v4 ci arriva solo con due cicli in volo, e B non ci arriva, si parte lo stesso con la v4, e i 14 giorni in più li decide Mirco dopo la sintesi alla taglia di lr10.

Le strade per 8 FPGA sono tre:

| | A: core di oggi, prima calcola e poi scambia | B: core di oggi, manda i valori mentre calcola | C: core v4, manda e riceve mentre calcola |
| --- | --- | --- | --- |
| Rocket 64 core, velocità al massimo (STIMATO) | 32-38 kHz | 46-51 kHz | 49-54 kHz |
| lr10, il chip dell'obiettivo, caso pesante (STIMATO): sopra 1 arriva all'obiettivo | 0,81-0,88 | da 0,81-0,88 (valori mandati tardi) a 1,06-1,15 (mandati entro il 40 % del calcolo) | da 0,81-0,87 a 1,20-1,29 (se in più quelli ricevuti servono dopo il 20 %) |
| Lavoro che manca (giorni da senior, STIMATI) | 26 | 30,5 | 35 |
| Soldi | 30 sintesi, 299 € | uguale | uguale |
| Passo dopo | nessuno | nessuno | due cicli del chip in volo: lr10 pesante a 1,33-1,47 senza dover mandare i valori presto (altri 14 giorni; solo se il banco di prova non interviene a ogni ciclo) |

**La verità sul guadagno.** Contro A la v4 va al massimo 1,33-1,66 volte più veloce sul Rocket a 64 core e 1,49-1,59 su lr10 pesante, ma gran parte viene dal mandare i valori presto, e quello può farlo anche B.
**Contro B la v4 vale poco:** su lr10 pesante perde l'1-2 % se i valori ricevuti servono subito, vince dell'8-11 % se servono dopo il 20 % del calcolo.

**Perché la consiglio lo stesso:**
1. Costa 4,5 giorni più di B e 0 € in più. Il suo core è già scritto e provato; il circuito di B no.
2. Ha un passo dopo, se il primo non basta. Con due cicli in volo lr10 pesante arriva a 1,33-1,47 anche se i valori partono tardi; B arriva a 1,20-1,25, e solo se li manda
   **tutti** entro il 20 % del calcolo. Costa altri 14 giorni (§4), più 9-163 € e fino a 2,5 giorni se si rifanno sintesi e prova di lr10 (§6, passo 5), e si fa solo se serve.
3. Con lo stesso clock perde al massimo il 2 % su lr10 pesante e il 3 % sul Rocket a 64 core. Il suo programma è già contato con le istruzioni in più (MISURATO, §2); se si allunga di un
   altro 10 % può perdere fino al 6 % e al 9 % (14 % se il compilatore conta lo scambio troppo lungo), e allora la regola può dire B.

**Nel caso pesante nessuna strada è al sicuro con un ciclo in volo:** se i valori partono entro il 60 % del calcolo e servono subito, a 266 core B e v4 si fermano a 0,95-0,98,
cioè 2,85-2,94 volte Verilator invece di 3: vicino, e già un buon risultato. Per arrivare a 3: mandarli entro il 40 %, usarli dopo il 20 %, o i due cicli in volo della v4. Quale basta lo dice la misura del passo 3 (§6), a 0 €.

**Il rischio vero è il clock della v4,** mai sintetizzata. Per questo la sintesi viene prima del compilatore.

**Più avanti servirà un altro tuo sì:** prima delle 30 sintesi si prova il vero lr10 nel compilatore, circa 143 €. Sono già nel piano (fase 4), solo anticipati, e uguali per B e per la v4.

**Se il taglio degli scambi (A2) su lr10 non funziona, nessuna delle tre arriva all'obiettivo nel caso pesante** (al massimo 0,53). Cosa si farebbe: §3. Si sa prima delle 30 sintesi (§6, passo 5).

**Le parole:** *obiettivo* = lr10 tre volte più veloce che con Verilator, cioè 27,81 kHz (`PIANO-v4.md` §2). *FNX-IR* = il chip tradotto nel nostro formato, da cui parte il compilatore. *VCPL* = cicli di clock che servono per calcolare un ciclo del chip. *A2* = modifica del compilatore che toglie scambi fra FPGA. *CL* = la parte
nostra dentro la FPGA di AWS. *PCIM* = la via con cui una FPGA scrive da sola nella memoria dell'host. *`XSEND`* = istruzione che manda un valore a un'altra FPGA.
*BRAM, LUT* = memorie e logica della FPGA. *Leggero, pesante* = caso migliore e peggiore del trasporto fra FPGA.
*Due cicli in volo* = la FPGA comincia a calcolare il ciclo dopo del chip mentre i valori di quello prima viaggiano ancora fra le FPGA.
*Clock* = la frequenza che il circuito regge davvero, ricavata dal margine sui tempi (WNS) della sintesi, fino ai 250 MHz chiesti.

## 2. Cosa ha verificato / cosa NON ha verificato
- **Verificato:** conti di `conti-d4/conti_d4.py`, rifatti in un altro modo in `conti_d4.awk` (stesse righe, `conti-d4/risultato.txt`). Ingressi MISURATI: VCPL (compilatore, A2),
  scambio dentro la macchina (RTL v4 in Verilator), latenze e bande di una FPGA (3a).
- **Un numero che avevo dato era troppo bello.** Lo scambio dentro la macchina, 381-788 cicli, era misurato con i valori ricevuti messi in core a caso. Nel Rocket vero vanno a pochi
  core, e un core ne prende uno per ciclo: con il compilatore di oggi sono **1.128 cicli nella v4 e 1.491 in B**, 1.841 e 1.673 se partono entro il 40 % del calcolo (un programma, MISURATO).
  In più un core ne riceverebbe fino a 548, e la cassetta della v4 ha 256 posti.
- **Rimedio, uguale per le due strade:** di uno stesso lotto (i valori che vanno da una FPGA a un'altra) un core ne riceve al più 16; gli altri entrano da un altro core e girano sulla
  rete. Così al più sono 112 posti per core, e sullo stesso programma lo scambio scende in tre casi su quattro (nel quarto è uguale: 1.128 e 1.141). Sei programmi per strada (80 e 96 core, tre ordini di partenza), Rocket a 64 core (MISURATO, `conti-d4/xrcv.txt` e `scambio_vero.txt`). Tutti i conti usano questi numeri:

  | | VCPL rispetto a oggi | scambio, valori mandati come oggi | scambio, tutti mandati entro il 40 % del calcolo |
  | --- | --- | --- | --- |
  | B (vale anche per A) | da −0,1 a +2,2 % | 877-1.354 cicli | 1.338-1.847 |
  | v4 (ogni valore ricevuto costa anche un'istruzione, `XRCV`) | da +1,7 a +3,6 % | 749-1.401 | 1.374-1.915 |

  A pari ordine il programma della v4 è l'1,3-2,4 % più lungo di quello di B. Mandare prima fa partire prima, ma allunga la fila: i conti lo comprendono.
- **Sono contate solo le parole che qualcuno legge,** 17.216 su 20.165 (il 15 % in meno; MISURATO, `conti-d4/xrcv.txt`). Il compilatore di oggi manda anche le altre: toglierle è nel lavoro del compilatore, uguale per tutte le
  strade. A mandarle, lo scambio cresce di circa 220 cicli e R non cambia (RIPORTATO, revisore esterno del giro 12). Il trasporto invece le conta tutte: è prudente, circa l'1 % del ciclo su lr10 (RIPORTATO, giro 24).
- **Lo scambio di lr10** è STIMATO: quello del 64 core più 1.699 cicli. È il caso peggiore fra 60, contati dal caricatore (che dà un limite alto) con 3 e 4 copie di ogni core e di ogni
  valore. È prudente per l'obiettivo, ma non per R: con i valori mandati presto può spostarlo verso B, quindi prima di scegliere si misura (§6, passo 4). Con 2 e 3 copie sull'RTL la crescita vera è il 39-59 % di quella contata (5 casi, MISURATO, `scambio_vero.txt`).
- **Non ancora a posto:** i registri della rete sono 256 per core, e in 3-7 FPGA su 8 qualche core ne vuole di più, fino a 384, in tutte e due le strade. Con al più
  32 valori per lotto invece di 16 il programma peggiore ne vuole ancora 320 (MISURATO). Il compilatore deve mandare quei
  valori più tardi: è dentro i suoi giorni (STIMATO). **Piano B:** banco della rete da 512 registri, 0 BRAM e 536 LUT in più per core (MISURATO con
  Yosys, `n4-memoria/BANCO-DIVISO.md`; il clock no), e gli altri registri scendono da 1.792 a 1.536; a 266 core sono circa 143.000 LUT. Costa 1 giorno (§4), e si decide **prima** della sintesi della v4 (§6, passo 2). Con due cicli in volo ne possono servire di più, e il programma si può
  allungare (`ISA-v4.md` §13): quanto, non è misurato. I margini con due cicli usano il programma a un ciclo; se fosse il 15 % più lungo sarebbero circa 1,33-1,44 invece di 1,33-1,47.
- **NON misurati:** in che punto del calcolo parte l'ultimo valore per le altre FPGA (**q**); in che punto serve il primo ricevuto (**d**, la scadenza); **quanto
  cresce VCPL** con gli ordini che mandano prima i valori e li usano dopo. Entrano in R e si misurano prima di scegliere (§6, passo 3).
- **La catena:** un valore ricevuto serve a calcolarne uno mandato, quindi nessuna strada scende sotto catena + scambio, nemmeno con due cicli in volo
  (`ISA-v4.md` §5.4). Qui 798 cicli, da Rocket grande (`sovrapposizione/RISULTATO.md`), più 14 nella v4; su lr10 non è misurata. È la media di
  due tratti: con il più lungo (1.078) R scende al massimo di 0,04, e con il programma di oggi resta 1,08 o più se d è almeno il 20 %.
- **NON verificato, serve la sintesi:** area e clock dei tre. VCPL è a 96 core per FPGA (per lr10 lo stesso carico per core, a 320), la sintesi in corso è a 64: il suo clock
  è un **limite alto** per lr10, che riempie molto di più la FPGA (§5).
- **B è solo un conto:** il suo circuito non esiste. Il contratto di oggi lo permette per gli scambi (`contratti/ISA.md` §5).
- **lr10 è STIMATO:** il suo FNX-IR non c'è. I byte sono quelli del 64 core × 3,32, i passi di consegna × 2,85 (da 2,77 a 2,95 in 30 casi, conto del caricatore). Con 3 e 4 copie le tabelle di raccolta e consegna bastano: al più 3.306 e 1.254 passi su
  4.096 (`scambio_vero.txt`), con al più 2 lotti in volo per coppia di FPGA.
- **NON verificato:** 8 FPGA insieme; il trasporto è STIMATO da una FPGA. Che la sintesi in corso sia partita lo dice il coordinatore (DICHIARATO).
- I giorni sono da senior e STIMATI. I lavori simili sono finiti molto prima (core v4: 18 g stimati, mezza giornata), ma vale per tutte e tre le strade.

## 3. La velocità
**La regola guarda sempre lr10, caso pesante, con A2 che funziona:** è dove l'obiettivo è più a rischio. Con i valori misurati si calcola sei volte (§6, passo 4).
**R = velocità di C diviso velocità di B** (STIMATO, stesso clock; qui il più basso fra 320 e 266 core per FPGA):

| Dove servono i valori ricevuti | programma della v4 com'è misurato (§2) | altro +5 % | altro +10 % |
| --- | --- | --- | --- |
| subito (d = 0) | 0,98-0,99 | 0,96-0,97 | **0,94-0,96: qui la scelta può passare a B** |
| dopo il 20 % del calcolo | 1,08-1,11 | 1,06-1,10 | 1,04-1,09 |
| dopo il 40 % | 1,13-1,26 | 1,13-1,25 | 1,13-1,24 |

Gli intervalli sono per q dal 40 al 100 %. **Perché 0,95 e non 1:** si accetta fino al 5 % in meno oggi in cambio del passo dopo, che B non ha.
Il compilatore deve contare lo scambio con il valore misurato, non con il limite prudente del caricatore: con quello, a d = 0, R scende a 0,93-0,94. Il contratto lo permette: se
uno scambio tarda, la macchina aspetta e il risultato non cambia (`ISA-v4.md` §5.4).

**lr10**, margine sull'obiettivo di 27,81 kHz, 250 MHz, q 60 % (STIMATO):

| | A | B | C, d = 0 | C, d = 20 % |
| --- | --- | --- | --- | --- |
| 320 core, leggero | 0,98-1,02 | 1,18-1,23 | 1,17-1,23 | 1,34-1,40 |
| 320 core, **pesante** | **0,86-0,88** | 1,01-1,04 | 1,00-1,04 | 1,12-1,16 |
| 266 core, pesante | 0,81-0,83 | **0,95-0,98** | **0,95-0,97** | 1,08-1,10 |

`RISULTATI-A2.md` §3 dava a lr10 con A2 1,34-1,63 a 320 core (1,17-1,42 a 266) per la strada A: contava solo il trasporto, senza lo scambio dentro la macchina (circa 2.600-3.100 cicli su lr10), misurato dopo.

**Se A2 su lr10 non toglie niente** (caso pesante, 320 core, con il VCPL di A2): A 0,43-0,44, B 0,47-0,50, C al massimo 0,53. **Cosa si farebbe:** nella raccolta leggere una volta sola
il valore che va a tutte le altre FPGA (sul 64 core la FPGA più carica manda circa 2.540 parole a ognuna; qui si suppone che siano le stesse) e portare raccolta e consegna da 8 a 16 parole per
passo. Con tutte e due B arriva a 0,84-0,95 (valori mandati entro il 60-40 %) e a 1,03 se manda tutto entro il 20 %; la v4 con un ciclo in volo fa 0,83-0,94 con d = 0 e 0,92-1,04 con
d = 20 %; con due arriva a 1,06. Al meglio appena sopra, STIMATO, non disegnato; qui lo scambio è ancora quello con i core a caso (`scambio_oggi.txt`), quindi i numeri veri sono un po' più bassi. Non si fa adesso: prima serve il FNX-IR di lr10, che dice se A2 basta.

**Rocket 64 core, 8 FPGA, 250 MHz** (STIMATO), dal caso leggero al pesante:

| | q 40 % | q 60 % | q 80 % | q 100 % |
| --- | --- | --- | --- | --- |
| B contro A | 1,26-1,45 | 1,25-1,30 | 1,11-1,15 | 1,00 |
| C contro A, d = 0 | 1,33-1,46 | 1,23-1,32 | 1,09-1,14 | 0,97-0,98 |
| C contro B, d = 0 | 0,97-1,07 | 0,99-1,05 | 0,98-0,99 | 0,97-0,98 |
| C contro B, d = 20 % | 1,05-1,15 | 1,05-1,19 | 1,13-1,18 | 1,11-1,15 |
| C contro B, d = 20 %, altro +10 % | 0,96-1,05 | 0,96-1,14 | 1,05-1,11 | 1,05-1,08 |
| C contro B, d = 0, altro +10 % | 0,94-0,97 | 0,94-0,96 | 0,92-0,94 | 0,91-0,93 |
| il peggio: anche con il limite prudente del caricatore | 0,87-0,97 | 0,87-0,91 | 0,86-0,88 | 0,86-0,88 |

**Chip che stanno in una FPGA sola:** la v4 non li fa calcolare più in fretta. Ha però già la corsa di N cicli senza passare dall'host; nel core di oggi è un lavoro a
parte (8-13 ore, `PIANO-v4.md` fase 3, "corri da solo"), non contato qui.

## 4. Cosa manca, lavoro per lavoro (giorni da senior, STIMATI)
| Lavoro | A | B | C | Motivo |
| --- | --- | --- | --- | --- |
| Misura di q, d, VCPL e scambio | 0 | 1,5 | 1,5 | con il compilatore di oggi (§6, passo 3) |
| Scambio avviato dalla FPGA nella CL (PCIM) | 5 | 5 | 5 | serve a tutti e non esiste: la CL di oggi passa solo da XDMA e BAR4. L'attacco alla shell già fatto, simile, era stimato 3,75 g; qui ci sono in più bandierine, crediti e la memoria dell'host nella shell finta |
| Scambio veloce dentro il core di oggi | 5 | 5 | 0 | nella v4 c'è già. Si riusano raccolta e consegna della v4: 1 + 1,5 di adattamento, con il buffer degli `XSEND` rimpicciolito; 1 di controllo, 1,5 di prove e revisione. Oggi leggere i buffer costa circa 2,1 ms per ciclo del chip (STIMATO, `contratti/CL.md` §6): meno di 0,5 kHz |
| Attacco del core alla shell | 0 | 0 | 2 | stessa CL: cambiano la mappa e i registri della corsa |
| Compilatore per 8 FPGA | 3 | 6 | 10 | registri con più FPGA 1 (oggi `compila_v2.py` fa solo una FPGA); tabelle dei lotti 1 (A), con l'ordine degli invii 3 (B); prove 1 (A), 2 (B). Per la v4 `PROGETTO-core-v4.md` §4 |
| Programma host | 11,5 | 11,5 | 14,5 | 10,5 del piano (fase 4) + 1 di "corri da solo", regola degli ingressi compresa. La v4 ha 3 giorni in più: lotti 0,5, posti che cambiano a ogni ciclo 0,5, caricatore in C 1, prove 1. Sono i 6 di `ISA-v4.md` §10 meno la parte che c'è già nei 10,5 |
| Comandi AWS da rifare | 0,5 | 0,5 | 1 | il circuito cambia in tutti e tre i casi |
| Programma e memoria nelle URAM | 1 | 1 | 1 | solo per la taglia di lr10; stima di P10 §7 |
| **Totale** | **26** | **30,5** | **35** | |
| Banco della rete da 512, **solo se serve** (§2) | — | +1 | +1 | la variante c'è già in `n4-memoria/banco-diviso`; oggi core, caricatore e modello hanno 256 fisso: parametro 0,25, prova di equivalenza e prove del core 0,5, revisione 0,25 |
| Due cicli in volo, **solo se servono** | — | — | +14 | compilatore 7 (`PIANO-v4.md`: 5 + 2); core 4: spegnimento del primo periodo 0,5, seconda raccolta 0,5, fermata e scolo 1, prove e guasti 1, revisione 1 (`PROGETTO-core-v4.md` §2.6); modello C++ 1,5 (oggi fa solo V = 1), caricatore 0,5, regole dell'host 1 (`ISA-v4.md` §5.5) |

**I due numeri di D4:**
- **cambiare core:** 9 giorni in più di A, 4,5 in più di B, 0 €;
- **sintesi da rifare** se si fanno le 30 sul core di oggi così com'è: 299 € (9,97 € l'una a 11 ore; 163 € se durano 6 ore, 435 € se ne durano 16) e altri 14
  giorni del piano, qualunque strada si scelga dopo. Con le 20 della fase 4 altri 199 €.

**La data:** in tutte e tre le strade le 30 sintesi aspettano i pezzi per 8 FPGA, e stanno sul cammino critico (`PIANO-v4.md`, calendario della v4). Contro B la v4 sposta la
fine di circa 4,5 giorni (STIMATO).

Le sintesi già approvate (5, circa 75 €) non sono perse: ALU, banco dei registri e rete sono gli stessi in A, B e C.

## 5. Cosa può cambiare la risposta: i numeri della sintesi in corso
È sul core di oggi, 64 core (`P10-kit-sintesi-piano.md`).

| Numero | Cosa si guarda | Cosa cambia |
| --- | --- | --- |
| **Il percorso peggiore**: conta più di tutti | in ALU, banco o rete | niente fra B e C: la correzione vale per tutti |
| | nella parte che emette le istruzioni | **contro la v4**: lì la v4 aggiunge il segnale che ferma tutti i core e le zone doppie. Si correggono prima della sua sintesi |
| | nel buffer degli `XSEND` | niente fra B e C: tutte e due lo rimpiccioliscono. Per il clock di B conta il percorso dopo |
| **Il clock** | serve per R, come clock di B (§6, passo 4) | dice se B può bastare: per lr10 pesante gli servono 203-230 MHz con q 40 %, 236-268 con q 60 %, 264-303 con q 80 %. La v4 con due cicli in volo ne vuole 143-163 |
| **Dove finiscono i buffer degli `XSEND`** (4.096 posti per core) | nelle BRAM (4 per core) | la v4 usa 104 BRAM in meno a 64 core e 200 in meno a 96 |
| | nelle LUT, come fa Yosys (`stima-yosys.txt`: 20 BRAM per core, buffer non compresi) | la v4 vuole fino a 152 BRAM in più a 64 core e libera circa 2.560 LUT per core |
| **Ore di una sintesi** | 6, 11 o 16 | più sono lente, più conviene non farle su un core che cambierà |

**Per lr10** (266-320 core per FPGA, programma e memoria nelle URAM) il core di oggi con il buffer nelle BRAM non ci sta: 2.128-2.560 su 2.016. B con il buffer piccolo e la v4 sì, ma
strette: 1.285-1.528 e 1.418-1.688. Con la shell (`capacita/CAPACITA.md` §2) lo spazio sicuro è per **266 core**:
le URAM libere sono circa 800 e ne servono 3 per core. A 320 core serve anche tenere le memorie solo in alcuni core (O8, già approvata da Mirco come D5 di `PIANO-v4.md`: restano 2,5-3 giorni, STIMATI: i 3-4 di `n4-memoria/N4-MEMORIA.md` §5 meno la parte nel core, che nei due core c'è già come parametro; uguali per tutte le strade e non contati in §4), e la v4 supera di 8 le 1.680 BRAM libere: se ne
recuperano 16 con la tabella della consegna da 2.048 posti. Le LUT a 320 core sarebbero circa 945.000 su 1.303.680, il 72 % (numeri di Yosys e di P10, buffer escluso; shell e pezzi nuovi della v4 non contati); con il banco della rete da 512, se serve,
circa 1.117.000 (86 %), e a 266 core circa 928.000 (71 %).

**Il numero che decide fra B e C non è in questa sintesi: è il clock della v4.** Per avere un'idea, clock minimo della v4, in % di quello di B, perché R resti 0,95 (colonne come in §3):

| | com'è misurato | altro +5 % | altro +10 % |
| --- | --- | --- | --- |
| d = 0 | 94-96 % | 97-98 % | 98-101 % |
| d = 20 % | 79-84 % | 79-86 % | 80-89 % |

## 6. Cosa fare, in ordine
1. **Subito, 0 €:** attacco della v4 alla shell, comandi AWS e stima dell'area con Yosys (3 giorni), con i rapporti che stampano il percorso peggiore **pezzo per pezzo** (oggi
   `rapporti.tcl` stampa solo il peggiore di tutti); scambio PCIM nella CL (5 giorni, serve in ogni caso).
2. **Una sintesi della v4**, 64 core come quella in corso, dentro le 5 già approvate. Il comando lo lancia Mirco. **Prima si decide il banco della rete** con i programmi del passo 3, che
   è gratis e finisce prima dell'attacco alla shell: se in ognuno dei sei casi i due ordini che vincono, quello di B e quello della v4 (comando del passo 4 senza crescite, con 250 MHz per tutte e due), stanno in 256 registri si sintetizza il core com'è, se no con il banco da 512. Oggi ne vogliono
   più di 256 tutti i programmi misurati con i valori divisi fra i core, quindi è probabile il 512. Così il clock misurato è quello del circuito che si usa. **Raccolta e consegna devono essere collegate** (al PCIM, o fra loro con un
   giro di registri): con le porte ferme a zero, come sono oggi nella CL, il sintetizzatore ne toglie gran parte e il clock esce troppo bello. Se il clock è sotto quello del core di
   oggi per un percorso solo, e per quello al passo 4 la v4 perde o non arriva all'obiettivo, un registro in più su quel percorso (1-2 giorni e un'altra delle 5 sintesi, come il piano B di P10).
3. **Intanto, 0 €** (1,5 giorni): si compila il Rocket a 64 core con ordini nuovi, a 80 e a 96 core per FPGA e con tre ordini di partenza ciascuno: 24 ordini, compilato una volta
   per B e una per la v4 (`conti-d4/xrcv.py`, al più 16 valori di un lotto per core) e poi provato sull'RTL (`scambio_vero.py 3`, cioè 3 righe
   aperte, come le misure di §2). Sono 48 programmi, circa 11 ore di computer,
   uno alla volta (7,1 GB l'uno, MISURATO: due insieme possono passare l'80 % della memoria):
   - uno con i valori per le altre FPGA prima di tutto, e quelli ricevuti usati subito, come fa da solo il compilatore di oggi;
   - tre in cui in più i valori ricevuti si usano non prima del 10, 20 e 40 % del calcolo: senza, il vantaggio della v4 non si vedrebbe.

   `xrcv.py` non sa ancora scegliere questi ordini, stampare ultimo invio e distanza, né lavorare a 266 o 320 core (`misura.py` accetta solo 80 e 96; serve al passo 5): si aggiungono qui, dentro gli 1,5 giorni.

   Per ogni programma si leggono VCPL, registri della rete e scambio sull'RTL (quello del 64 core: il comando qui sotto porta lui scambio e passi alla taglia di lr10); per B anche i passi di consegna e
   l'**ultimo invio** (in % di VCPL); per la v4 la
   **distanza** = ultimo invio di un lotto meno la sua scadenza (la prima `XRCV` che lo legge), in % di VCPL. Esempio: parte al 60 % e
   serve al 20 % del ciclo dopo, distanza 40; è negativa se serve più tardi di quanto parte. Vale la più alta fra i lotti (prudente).
4. **Si calcola R, prima di scrivere il compilatore,** una volta per ognuno dei sei casi (tre ordini di partenza, 80 e 96 core):
   `python3 conti_d4.py <clock v4> <clock B> <B: VCPL> <ultimo invio %> <scambio> <passi di consegna> <v4: VCPL> <distanza %> <scambio> [<crescita B> <crescita v4> [<trasporto µs>]]` (il trasporto solo al passo 5)
   - **Prima si scelgono gli ordini,** con i primi nove numeri. Tutti e quattro gli ordini valgono per tutte e due le strade, e ognuna si tiene quello che le dà il margine più alto (per la v4
     sempre quello con un ciclo in volo; a pari margine, il VCPL più basso). Un programma conta solo se i suoi **registri della rete** stanno nel banco che è stato sintetizzato (256 o 512);
     se no si ricompila con al più 32 valori per lotto e core, che sono meno giri sulla rete.
   - **Poi si misura lo scambio di lr10, sempre,** per i due ordini scelti: `scambio_vero.py --copie 3 3 <file>.lotti`. Almeno 12 prove da circa un'ora e un quarto, due alla volta: 7-8 ore di
     computer, 0 €. Senza, il comando aggiunge 1.699 cicli, che sono prudenti per l'obiettivo ma possono spostare R verso B (§2).
     **Crescita = (scambio con 3 copie − scambio con 1) × 1,25**, arrotondata in su (STIMATO: da 3 a 3,32 copie il conto del caricatore cresce al più di 1,195 volte in 60 casi; con l'ultimo
     tratto misurato sull'RTL viene 1,224). Esempio, con due casi già misurati: B da 1.107 a 1.715 cicli, crescita 760; v4 da 1.742 a 2.441, crescita 874.
   - **Si ripete il comando con le due crescite in fondo, su tutti e quattro gli ordini,** perché l'ordine migliore può cambiare. A un ordine non ancora misurato si dà la crescita più bassa fra
     quelle misurate per la stessa strada, in tutti i casi. Se vince un ordine non misurato si misura anche quello e si ripete, finché vince un ordine misurato: R e margini sono i suoi. Vale dopo ogni misura nuova, anche quelle fatte per i due cicli in volo.
   - **La strada la dice R,** con tutti e sei i casi: **da 0,95 in su v4, sotto B.** Se non danno tutti la stessa, **decide Mirco**; io consiglio quella che esce in più casi e, a pari numero, la v4.
   - **L'obiettivo lo dicono i tre casi a 80 core** (266 su lr10): vale il margine più basso dei tre per la strada scelta, e deve essere almeno 1.
     I casi a 96 core (320 su lr10) valgono per l'obiettivo solo quando O8 è finito: nel core c'è già come parametro, nel contratto e nel compilatore no.
   - Se la strada è la v4 e con un ciclo in volo non arriva, si guarda il margine con due cicli (il più basso dei tre casi, ognuno con l'ordine che lo dà più alto, scelto e misurato allo stesso modo). Se
     arriva, la v4 con un ciclo si fa lo stesso per prima, e i 14 giorni in più li **decide Mirco** dopo il passo 5. Se però B arriva già (il più basso dei suoi tre), **decide Mirco** subito.
   - Se non arriva nemmeno così, o se la strada è B e non arriva, **decide Mirco**: gli si porta il conto con le soluzioni (l'altra strada, se il più basso dei suoi tre casi arriva;
     un registro sul percorso peggiore; un ordine migliore degli invii; la v4 con due cicli in volo anche se R diceva B; O8, qui sotto).
     **Se il margine è vicino a 1 si dice prima quanto vale:** margine × 3 = quante volte Verilator (0,95 vuol dire 2,85). È già un buon risultato (`PIANO-v4.md`, fase 4, catena E), e fra le scelte di
     Mirco c'è anche partire così e migliorare dopo il compilatore. Se dopo si cambia il circuito, le 30 si rifanno.
   - **Ogni volta che a 80 core la strada scelta non arriva con un ciclo in volo,** ma il più basso dei suoi tre casi a 96 sì, a Mirco si porta anche **O8 con 320 core**: 2,5-3 giorni (§5) invece di 14,
     vale per B e per la v4. Glielo si porta subito, prima del passo 5, perché decide se quella sintesi è a 266 o a 320 core. Il margine a 96 letto adesso è un limite alto: con le memorie solo in
     alcuni core VCPL può salire (`n4-memoria/N4-MEMORIA.md` §5, A1; quanto, non è misurato). O8 è già approvato: se Mirco dice di farlo adesso, si cambia prima il compilatore (dentro i 2,5-3 giorni), si ricompilano i tre casi a
     96 core e si rifà il conto, 0 €. Solo se arriva ancora si fa la sintesi a 320, che può anche non starci: con il banco da 512 le LUT sono all'86 %
     senza contare la shell e i pezzi nuovi della v4 (§5).

   La "Scelta" che il comando stampa applica le stesse regole a un caso solo: la decisione si prende su tutti e sei come scritto qui.

   **Clock di B** (il suo circuito non c'è, quindi STIMATO): il più basso fra il percorso peggiore del core di oggi fuori dal buffer degli `XSEND`, e quello della v4 nei pezzi che B
   riusa (ALU, banco, rete, raccolta, consegna, CL). Se del core di oggi si conosce solo il peggiore e sta nel buffer, si usa il secondo.
   Se una sintesi non dà un clock (non sta, o supera 16 ore) si segue `P10` §7; se manca quello del core di oggi, si usano i pezzi della v4.
5. **Prima delle 30 sintesi, due prove insieme:**
   - **una sintesi della strada scelta alla taglia di lr10,** cioè **266 core** (320 solo con O8), dentro le 5 approvate; se sono finite, o se sono finiti i 75 €, serve un sì di Mirco (9-20 €). Il
     clock vero di lr10 è quello;
   - **lr10 vero passato nel compilatore,** per sapere quanto toglie A2 e quanti cicli vuole: i tre ordini di partenza, con l'ordine degli invii scelto al passo 4. È già nella fase 4 del piano
     (r7i.8xlarge, 60 ore, 2,5 giorni, circa 143 € a listino): qui si anticipa, sposta le 30 di circa 2 giorni (la sintesi gira nello stesso tempo) e serve il sì di Mirco. Prima, sulla stessa macchina, si
     genera il suo FNX-IR (qui non ci sta: già a 96 core del nostro Rocket finisce la memoria, MISURATO, `fase1/RISULTATI-fase1.md`); prepararlo prima è mezza giornata, 0 € (STIMATO). Senza questa prova, le 30
     partirebbero sperando che A2 funzioni: se non funziona il circuito cambia (§3) e si rifanno, 299 € e 14 giorni.

   **Poi si rifà il controllo dell'obiettivo con lo stesso comando,** in ognuno dei tre ordini, con i numeri di lr10 vero, `0 0` al posto delle crescite e in fondo il **trasporto** in µs:
   - trasporto = secondo numero della riga `TX_NS` (caso pesante) diviso 1.000: `python3 conto/otto.py risultati/corsa-21-12.txt risultati/taratura.txt --matrice <file>.txt` in `lab/rtl-fpga/fase3a`;
   - scambio e passi di consegna: `scambio_vero.py 3 <file>.lotti`, che allarga da solo la griglia sopra i 96 core per FPGA;
   - il clock è quello di questa sintesi. R non si guarda più: la strada resta quella scelta.

   **Regola unica: le 30 partono se lr10 vero, in tutti e tre gli ordini, sta nel circuito appena sintetizzato e ha un margine di almeno 1.** Se no aspettano e **decide Mirco** fra le soluzioni
   del passo 4; se qualche ordine ce la fa, io consiglio di partire con quello.
   - **Ci sta** = il caricatore di `scambio_vero.py` accetta il programma (con lr10 vero usa i limiti del circuito: 1.024 righe con 2 lotti in volo, 256 posti di cassetta), i registri della rete stanno nel
     banco sintetizzato (256 o 512) e gli altri registri in quelli che restano (1.792 o 1.536; oggi sul 64 core il core più pieno ne usa 1.231 in tutto, RIPORTATO, revisore esterno del giro 24). `xrcv.py`
     deve stampare anche questi. Se il caricatore lo rifiuta, di solito A2 non ha tolto abbastanza (§3).
   - **Il margine** si legge per la strada scelta, alla taglia sintetizzata (266 core, o 320 con O8). Se il circuito ha due cicli in volo si danno VCPL, distanza e scambio dei programmi ricompilati per due
     e si legge la colonna **v4**: la colonna "due cicli in volo" è una stima, che serve solo prima di avere quei programmi. `scambio_vero.py` oggi misura solo un ciclo in volo, e con due si ferma e lo
     dice: adattarlo è dentro i 14 giorni (§4).
   - **lr10 si compila solo per la strada scelta.** Al posto dei numeri dell'altra si ripetono i suoi, e si legge solo il suo margine. Se la strada è la v4, come ultimo invio di B si scrive 100.
   - **Se la soluzione cambia il circuito** si rifà questa sintesi (un'altra delle 5, o un altro sì di Mirco, 9-20 €). Se cambia il programma (O8, due cicli in volo, un altro ordine degli invii) si
     ricompila anche lr10: ogni volta fino a 143 € e 2,5 giorni in più, con un altro sì di Mirco. Il suo FNX-IR si conserva, così si rifà solo il compilatore.

**Piano B, e quanto costa cambiare idea:**
- **dalla v4 a B** dopo la sintesi: si perdono 3 giorni e una sintesi (9-20 €), due se si prova il registro; raccolta e consegna della v4 si riusano. Dopo il
  passo 5 le sintesi perse sono una in più, e si perde la parte del compilatore già scritta solo per la v4 (al più 6 giorni: `XRCV` 2, costanti e mappa 1, prove 3, `PROGETTO-core-v4.md` §4);
- **da B alla v4** più tardi: si perdono i 5 giorni dello scambio veloce e, a sintesi fatte, 299 € e 14 giorni.

**Se Mirco dice no alla v4:** si va con B, non con A, e il passo 1 parte lo stesso con il solo PCIM. I passi 3 e 4 si fanno solo per B: nel comando si ripetono i suoi numeri al posto di quelli della v4 e si
legge solo il suo margine, con il clock del core di oggi fuori dal buffer degli `XSEND`. Se quel clock non si conosce, l'obiettivo si controlla al passo 5. Il banco della
rete (256 o 512) si sceglie come al passo 2 guardando solo gli ordini di B: i programmi si contano su quel banco, e la sintesi del passo 5 si fa con quello (+1 giorno se è da 512, §4).

## 7. Revisione
Un giro = skill gstack 1.113.1.0 `plan-ceo-review` su questa carta, skill `review` completa (`--all-specialists`) su conti e contratto 4.1, e un revisore esterno
(un'altra istanza di Claude, nuova a ogni giro, con solo i file e la domanda). Voti: critici / alti / medi / bassi, solo con la prova. Rapporti: `gstack/29`-`103`.

| Giro | `plan-ceo-review` | `review` conti e ISA 4.1 | Revisore esterno | Dopo |
| --- | --- | --- | --- | --- |
| 1 | 0 / 1 / 4 / 3 | 0 / 0 / 2 / 4 PULITO | 0 / 1 / 1 / 3 | aggiunta la terza strada (B), conti rifatti |
| 2 | 0 / 1 / 6 / 3 | 0 / 0 / 1 / 4 PULITO | 0 / 2 / 2 / 2 | una regola sola, su lr10 pesante; scambio senza A2 misurato |
| 3 | 0 / 1 / 3 / 3 | 0 / 1 / 2 / 3 | 0 / 1 / 2 / 2 | lo stesso alto per tutti: due cicli in volo contati oltre il contratto. Conti rifatti con la catena; R si ricalcola sempre |
| 4 | 0 / 0 / 3 / 2 PULITO | 0 / 0 / 0 / 5 PULITO | 0 / 0 / 2 / 2 PULITO | R usato alla pari: clock di B, crescita del programma per tutte e due, controllo dell'obiettivo prima del compilatore |
| 5 | 0 / 0 / 4 / 2 PULITO | 0 / 0 / 0 / 2 PULITO | 0 / 0 / 1 / 3 PULITO | la regola guarda anche 266 core e dice quando servono due cicli in volo; motivo 2 e passo 5 riscritti |
| 6 | 0 / 0 / 2 / 2 PULITO | 0 / 0 / 0 / 3 PULITO | 0 / 0 / 1 / 2 PULITO | misura di d con ordini fatti apposta per la v4; sintesi di lr10 a 266 core; due cicli in volo fra le soluzioni |
| 7 | 0 / 0 / 3 / 2 PULITO | 0 / 0 / 1 / 3 PULITO | 0 / 0 / 1 / 1 PULITO | il comando prende i numeri di ogni strada dal suo ordine; rumore del compilatore; due cicli in volo da 11 a 14 giorni; casi di prova salvati |
| 8 | 0 / 0 / 3 / 1 PULITO | 0 / 0 / 1 / 2 PULITO | 0 / 0 / 0 / 2 PULITO | il comando prende i VCPL misurati, un caso alla volta; raccolta e consegna collegate nella sintesi della v4 |
| 9 | 0 / 0 / 2 / 2 PULITO | 0 / 0 / 0 / 4 PULITO | 0 / 0 / 0 / 2 PULITO | distanza e ordine migliore definiti in un modo solo; §1 e §3 dicono la stessa regola di §6 |
| 10 | 0 / 0 / 1 / 2 PULITO | 0 / 0 / 0 / 5 PULITO | 0 / 0 / 1 / 0 PULITO | trovato un numero troppo basso: le `XRCV` allungano il programma del 3-4 %, non dello 0,6 %. Misurato, conti rifatti: contro B la v4 perde l'1-2 % invece di pareggiare quando i valori servono subito |
| 11 | 0 / 0 / 2 / 1 PULITO | 0 / 0 / 1 / 4 PULITO | **0 / 1 / 0 / 1 NON PULITO** | lo scambio dentro la macchina era misurato con core di arrivo a caso: rimisurato con quelli veri, rimedio provato, conti, carta e contratto rifatti; R sempre con un ciclo in volo; regola sui registri della rete |
| 12 | 0 / 0 / 2 / 4 PULITO | 0 / 0 / 0 / 3 PULITO | 0 / 0 / 0 / 3 PULITO | misurato anche il terzo ordine di partenza, il peggiore; il banco dei registri della rete si decide prima della sintesi; crescita dello scambio di lr10 contata su 60 casi |
| 13 | 0 / 0 / 2 / 2 PULITO | 0 / 0 / 1 / 2 PULITO | 0 / 0 / 1 / 1 PULITO | la misura dello scambio di lr10 con 3 copie adesso entra nel comando, al posto dei 1.699 cicli, e per le due strade insieme; si fa da 0,85 in su; costo di O8 scritto |
| 14 | 0 / 0 / 2 / 3 PULITO | 0 / 0 / 0 / 2 PULITO | 0 / 0 / 1 / 0 PULITO | §6 passo 4 riscritto più semplice: lo scambio di lr10 si misura sempre, senza soglie; detto cosa fare se i casi si dividono sull'obiettivo |
| 15 | 0 / 0 / 1 / 3 PULITO | 0 / 0 / 0 / 2 PULITO | 0 / 0 / 1 / 1 PULITO | gli ordini si riscelgono dopo la misura; O8 con 320 core fra le soluzioni; un ordine doppio tolto |
| 16 | 0 / 0 / 1 / 1 PULITO | 0 / 0 / 0 / 2 PULITO | 0 / 0 / 1 / 0 PULITO | passi di consegna di lr10 × 2,85 invece di 3,32 (erano a favore della v4; le tabelle non cambiano); O8 si riprova con il compilatore cambiato prima della sintesi |
| 17 | 0 / 0 / 1 / 2 PULITO | 0 / 0 / 0 / 1 PULITO | 0 / 0 / 0 / 1 PULITO | passo 5: scritto cosa si fa se con il clock vero l'obiettivo non è raggiunto; O8 costa 2,5-3 giorni, non 3-4 |
| 18 | 0 / 0 / 1 / 4 PULITO | 0 / 0 / 0 / 1 PULITO | 0 / 0 / 0 / 1 PULITO | passo 5 accorciato: si rifà il controllo del passo 4, ogni strada con il suo clock |
| 19 | 0 / 0 / 2 / 2 PULITO | 0 / 0 / 0 / 1 PULITO | 0 / 0 / 0 / 0 PULITO | passo 5: le 30 partono solo se si arriva con un ciclo in volo; con O8 si guardano i casi a 96 |
| 20 | 0 / 0 / 1 / 4 PULITO | 0 / 0 / 0 / 0 PULITO | 0 / 0 / 0 / 1 PULITO | passo 5: una regola sola, vale per qualunque circuito si sintetizzi |
| 21 | 0 / 0 / 2 / 2 PULITO | 0 / 0 / 0 / 1 PULITO | 0 / 0 / 0 / 0 PULITO | prima delle 30 sintesi si passa lr10 vero nel compilatore (già nel piano, si anticipa); con un margine vicino a 1 Mirco può anche partire così |
| 22 | 0 / 0 / 2 / 2 PULITO | 0 / 0 / 1 / 1 PULITO | 0 / 0 / 2 / 1 PULITO | passo 5: il comando accetta i numeri di lr10 vero (prima teneva fisso il trasporto stimato); si provano tre ordini; scritto quanto costa ricompilare lr10 |
| 23 | 0 / 0 / 2 / 3 PULITO | 0 / 0 / 0 / 2 PULITO | 0 / 0 / 1 / 1 PULITO | passo 5: lr10 vero deve anche starci nel circuito (righe, posti, registri), non solo essere veloce; con due cicli in volo si legge il programma ricompilato |
| 24 | 0 / 0 / 1 / 2 PULITO | 0 / 0 / 0 / 3 PULITO | 0 / 0 / 0 / 1 PULITO | `scambio_vero.py` si ferma da solo con un programma per due cicli in volo, che misurerebbe troppo bello; passo 5 più corto: lr10 si compila solo per la strada scelta |
| 25 | 0 / 0 / 0 / 3 PULITO | 0 / 0 / 0 / 1 PULITO | 0 / 0 / 0 / 1 PULITO | solo bassi: corretti, prove automatiche rifatte, revisione chiusa (regola del 22/12) |
