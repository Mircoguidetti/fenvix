# Decisione D4: core di oggi (ISA v2) o core v4, prima delle 30 sintesi (22/12/2026)

Richiesta: `PIANO-v4.md` §11, D4 ("prima delle 30 sintesi si confrontano due numeri, costo del cambio del core e costo delle sintesi in
più"). **Decide Mirco.** Etichette: MISURATO, STIMATO, DICHIARATO, RIPORTATO.

## 1. La risposta
**Raccomandazione:**
1. **Il core di oggi così com'è: no.** Niente 30 sintesi su quello. Su 8 FPGA non sa scambiare in fretta, e il pezzo che manca cambia il circuito.
   Restano solo le poche già approvate, per il clock dei pezzi comuni.
2. **Core v4, se una misura gratis di 1-2 giorni dice che va almeno 1,10 volte la strada B.** Se no, strada B.
3. Prima di scrivere il compilatore, **una sola sintesi della v4** (circa 10 €), per vedere se tiene il clock.

Le strade per 8 FPGA sono tre, non due:

| | A: core di oggi, scambio in coda al calcolo | B: core di oggi, i valori partono mentre calcola | C: core v4 (V = 1), anche la consegna mentre calcola |
| --- | --- | --- | --- |
| Rocket 64 core, 250 MHz, al massimo (STIMATO) | 32-44 kHz | 46-52 kHz | 49-56 kHz |
| lr10, il chip dell'obiettivo, caso pesante: margine sul 3× (sopra 1 ci arriva; STIMATO) | 0,86-0,91 | 0,95-1,25 | 0,95-1,42 |
| Lavoro che manca (giorni da senior, STIMATI) | 25 | 29,5 | 34 |
| Soldi | 30 sintesi, 299 € | uguale | uguale |
| Dopo | si ferma lì | si ferma lì | porta a due cicli in volo (V = 2) |

**La verità sul guadagno della v4.** Contro A va da 1,25 a 1,59 volte, ma gran parte viene dal mandare i valori presto, e quello lo può fare anche il core di
oggi (B). **Contro B la v4 vale da 1,00 a 1,08 volte** nel caso sfavorevole, e **da 1,07 a 1,39** se i valori ricevuti non servono subito all'inizio del ciclo:
la v4 li può aspettare, B no. Quanto tardi servono non è misurato. È la misura del punto 2.

**Perché preferisco comunque la v4 come prima scelta:** costa 4,5 giorni in più di B e 0 €; il suo core è già scritto e provato, quello di B no; è l'unica che
porta a V = 2. **Il rischio vero è il clock:** può bastare che la v4 perda il 7 % di clock e il vantaggio sparisce (§5), e la v4 non è mai stata sintetizzata.

**Dove non cambia niente:** chip che stanno in una FPGA sola (PicoRV32, Rocket piccolo).

## 2. Cosa ha verificato / cosa NON ha verificato
- **Verificato:** conti di `conti-d4/conti_d4.py`, rifatti in un altro modo in `conti_d4.awk` (stesse righe, `conti-d4/risultato.txt`). Gli ingressi sono
  misure e stime già nel repository; niente è stato rimisurato. MISURATI: VCPL (compilatore, A2), scambio dentro la macchina 380-787 cicli
  (RTL v4 in Verilator), latenze e bande di una FPGA (3a).
- **NON misurati, e decidono fra B e C:** in che punto del calcolo parte l'ultimo valore per le altre FPGA (**q**); in che punto serve il primo valore
  ricevuto (**d**, la scadenza); **quanto cresce VCPL** con le regole della v4 (qui: solo 28 istruzioni in più per core). Si misurano gratis (§6).
- **NON verificato, serve la sintesi:** area e clock di tutti e tre. I numeri di velocità sono a 96 core per FPGA, la sintesi in corso è a 64.
- **B è solo un conto:** il suo circuito non esiste. Il contratto di oggi lo permette (`contratti/ISA.md` §5: un `XSEND` può partire in qualunque ciclo; la
  consegna si fa fra due cicli del chip).
- **lr10 è STIMATO:** il suo FNX-IR non c'è. Scambi del 64 core × 3,32, VCPL del 64 core con lo stesso carico per core. Con gli `XSEND` sparsi la tabella della
  raccolta (4.096 passi) per lr10 non basta: 4.281-4.792 passi (conto dei revisori con il caricatore). Va ingrandita, o si raggruppano gli `XSEND`.
- **NON verificato:** 8 FPGA insieme; il trasporto (3,56-7,51 µs) è STIMATO da una FPGA. Che la sintesi in corso sia partita lo dice il coordinatore (DICHIARATO).
- I giorni sono da senior e STIMATI. I lavori simili fatti finora sono finiti molto prima (core v4: 18 g stimati, mezza giornata), per tutte e tre le strade.

## 3. La velocità
**Rocket 64 core, 8 FPGA, 250 MHz, a pari compilatore (STIMATO).** q è il punto del calcolo (VCPL) in cui parte l'ultimo valore, d quello in cui serve il primo.

| | q 40 % | q 60 % | q 80 % | q 100 % |
| --- | --- | --- | --- | --- |
| B contro A | 1,17-1,48 | 1,17-1,35 | 1,14-1,18 | 1,00 |
| C contro A, d = 0 | 1,25-1,59 | 1,25-1,35 | 1,14-1,18 | 1,00 |
| **C contro B, d = 0** | **1,07-1,08** | **1,00-1,08** | **1,00-1,01** | **1,00** |
| **C contro B, d = 20 %** | **1,07-1,08** | **1,07-1,19** | **1,07-1,17** | **1,14-1,18** |
| C contro B, d = 40 % | 1,07-1,08 | 1,07-1,19 | 1,07-1,39 | 1,25-1,35 |
| C contro B, d = 0 e VCPL della v4 più alto del 10 % | 0,97-0,98 | 0,95-0,98 | 0,93-0,94 | 0,92-0,94 |
| C contro B, d = 0 e lo scambio contato con il limite prudente del caricatore | 0,98-1,08 | 0,92-1,08 | 0,93-0,96 | 0,94-0,95 |

Quindi la v4 **può anche andare più piano** di B (fino all'8 %), se VCPL cresce o se il compilatore conta lo scambio troppo lungo e i valori servono subito.

**lr10**, margine sull'obiettivo di 27,81 kHz, 250 MHz (STIMATO, limiti di §2):

| | A | B, q 60 % | C, q 60 %, d 0 | C, q 60 %, d 20 % |
| --- | --- | --- | --- | --- |
| A2 toglie scambi come sul 64 core, 320 core per FPGA, leggero | 1,15-1,25 | 1,45-1,61 | 1,55-1,65 | 1,77-1,97 |
| lo stesso, **pesante** | **0,86-0,91** | 1,06-1,11 | 1,06-1,11 | 1,20-1,24 |
| 266 core per FPGA, pesante | 0,80-0,86 | 1,01-1,07 | 1,01-1,06 | 1,16-1,21 |
| A2 non toglie niente, leggero | 0,94-1,00 | 1,18-1,24 | 1,18-1,24 | 1,36-1,41 |
| A2 non toglie niente, **pesante** | 0,68-0,71 | 0,80-0,83 | 0,80-0,83 | 0,88-0,90 |

Il salto grosso è da A a B o C. Nell'ultima riga nessuna strada con un ciclo in volo arriva a 1: lì servono V = 2, un clock più alto o meno scambi.

## 4. Cosa manca, lavoro per lavoro (giorni da senior, STIMATI)
| Lavoro | A | B | C | Motivo |
| --- | --- | --- | --- | --- |
| Misura di q, d e VCPL | 0 | 1,5 | 1,5 | §6, passo 1 |
| Scambio avviato dalla FPGA nella CL (PCIM) | 5 | 5 | 5 | serve a tutti e non esiste: la CL di oggi passa solo da XDMA e BAR4. L'attacco alla shell già fatto, simile, era stimato 3,75 g; qui ci sono in più bandierine, crediti e la memoria dell'host nella shell finta |
| Scambio veloce dentro il core di oggi | 5 | 5 | 0 | nella v4 c'è già. Si riusano raccolta e consegna della v4: 1 + 1,5 di adattamento, 1 di controllo, 1,5 di prove e revisione. Oggi leggere i buffer costa circa 2,1 ms per ciclo del chip (STIMATO, `contratti/CL.md` §6): meno di 0,5 kHz |
| Attacco del core alla shell | 0 | 0 | 2 | stessa CL: cambiano la mappa e i registri della corsa |
| Compilatore per 8 FPGA | 3 | 6 | 10 | registri con più FPGA 1 (oggi `compila_v2.py` fa solo una FPGA); tabelle dei lotti 1 (A), con l'ordine degli invii 3 (B); prove 1 (A), 2 (B). Per la v4 `PROGETTO-core-v4.md` §4 |
| Programma host | 11,5 | 11,5 | 14,5 | 10,5 del piano (fase 4) + 1 di "corri da solo". Per la v4 in più: lotti 0,5, posti che cambiano a ogni ciclo 0,5, caricatore in C 1, prove 1 |
| Comandi AWS da rifare | 0,5 | 0,5 | 1 | il circuito cambia in tutti e tre i casi |
| **Totale** | **25** | **29,5** | **34** | |

**I due numeri di D4:**
- **cambiare core** (da B a C): 4,5 giorni in più, 0 €;
- **sintesi da rifare** se si fanno le 30 sul core di oggi così com'è: 299 € (9,97 € l'una a 11 ore; 163 € se durano 6 ore, 435 € se ne durano 16) e altri 14
  giorni del piano, qualunque strada si scelga dopo. Con le 20 della fase 4 altri 199 €.

Le sintesi già approvate (5, circa 75 €) non sono perse: ALU, banco dei registri e rete sono gli stessi in A, B e C.

## 5. Cosa può cambiare la risposta: i numeri della sintesi in corso
È sul core di oggi, 64 core (`P10-kit-sintesi-piano.md`, righe `FNX|tempi`, `FNX|percorso`, `FNX|util_cl`).

| Numero | Cosa si guarda | Cosa cambia |
| --- | --- | --- |
| **Il percorso peggiore**: conta più di tutti | in ALU, banco o rete | niente fra B e C: la correzione vale per tutti |
| | nella parte che emette le istruzioni | **contro la v4**: lì la v4 aggiunge il segnale che ferma tutti i core e le zone doppie |
| | nel buffer degli `XSEND` | a favore della v4, che ha una coda 8 volte più piccola |
| **Il clock** | quanto è lontano da 250 MHz | poco fra B e C: a 125-375 MHz il rapporto resta 1,00-1,19 |
| **Dove finiscono i buffer degli `XSEND`** (4.096 posti per core) | nelle BRAM (4 per core) | la v4 usa **104 BRAM in meno** a 64 core e 200 in meno a 96: se ci sta il core di oggi, per le BRAM ci sta anche lei |
| | nelle LUT, come fa Yosys (`stima-yosys.txt`: 20 BRAM per core, buffer non compresi) | la v4 vuole fino a 152 BRAM **in più** a 64 core e libera circa 2.560 LUT per core |
| **Ore di una sintesi** | 6, 11 o 16 | più sono lente, più conviene non farle su un core che cambierà |

**Il numero che può ribaltare la scelta fra B e C non è in questa sintesi: è il clock della v4.** Sotto questi valori vince B, se B fa 250 MHz:

| | q 40 % | q 60 % | q 80 % | q 100 % |
| --- | --- | --- | --- | --- |
| d = 0 | 232-234 MHz | 232-251 | 246-251 | 251 |
| d = 20 % | 232-234 | 209-234 | 199-234 | 205-209 |

## 6. Cosa fare, in ordine
1. **Misurare q, d e la crescita di VCPL** sul Rocket a 64 core, con il compilatore di oggi e un ordine che mette prima i valori per le altre FPGA: 1-2 giorni,
   0 €. **Regola scritta prima:** con quei numeri nel conto, se C contro B è almeno **1,10** si va con la v4 (può perdere almeno il 9 % di clock e restare
   davanti). Sotto, si va con B.
2. **Subito, insieme al passo 1:** lo scambio PCIM nella CL. Serve in ogni caso: 5 giorni, 0 €.
3. Se v4: attacco alla shell (2 giorni, 0 €) e **una sintesi**, circa 10 €, dentro le 5 già approvate; il comando lo lancia Mirco. Se il clock sta sopra la
   soglia di §5, compilatore v4. Se no, B.
4. Se B: scambio veloce nel core di oggi (5 giorni), poi le sintesi.

**Piano B:** le strade si coprono a vicenda. Se la v4 non tiene il clock si passa a B, riusando la sua raccolta e la sua consegna: si perdono 2 giorni e una sintesi. Se
B non basta per lr10 si passa alla v4, che è già scritta.
