# Decisione D4: core di oggi (ISA v2) o core v4, prima delle 30 sintesi (22/12/2026)

Richiesta: `PIANO-v4.md` §11, D4 ("prima delle 30 sintesi si confrontano due numeri, costo del cambio del core e costo delle sintesi in
più"). **Decide Mirco.** Etichette: MISURATO, STIMATO, DICHIARATO, RIPORTATO.

## 1. La risposta
**Domanda per Mirco: passiamo al core v4 e gli diamo una delle 5 sintesi già approvate (10-15 €)? Io consiglio sì.**

- **Se il clock della v4 è almeno il 94 % di quello del core di oggi, si va avanti con la v4.** Se è più basso, si vede §6.
- **Le 30 sintesi sul core di oggi così com'è non si fanno.** Con 8 FPGA non sa scambiare in fretta, e il pezzo che manca cambia il circuito: andrebbero rifatte.

Le strade per 8 FPGA sono tre:

| | A: core di oggi, prima calcola e poi scambia | B: core di oggi, manda i valori mentre calcola | C: core v4, manda e riceve mentre calcola |
| --- | --- | --- | --- |
| Rocket 64 core, velocità al massimo (STIMATO) | 32-44 kHz | 46-52 kHz | 49-56 kHz |
| lr10, il chip dell'obiettivo, caso pesante (STIMATO): sopra 1 arriva al 3× | 0,86-0,91 | 0,95-1,24 | 0,95-1,42 |
| lo stesso, se il taglio degli scambi (A2) su lr10 non funziona | 0,43-0,44 | 0,45-0,50 | 0,45-0,50; ci arriva solo con due cicli in volo e scambio raddoppiato (1,21-1,42) |
| Lavoro che manca (giorni da senior, STIMATI) | 25 | 29,5 | 34 |
| Soldi | 30 sintesi, 299 € | uguale | uguale |
| Dopo | si ferma lì | si ferma lì | può avere due cicli del chip in volo: lr10 pesante a 1,71-2,01 (altri 7 giorni di compilatore, più il core) |

**La verità sul guadagno.** Contro A la v4 va al massimo 1,25-1,59 volte più veloce, ma gran parte viene dal mandare i valori presto, e quello può farlo anche B.
**Contro B la v4 da sola vale poco:** su lr10 pesante è pari se i valori ricevuti servono subito, 1,10-1,14 volte se servono dopo il 20 % del ciclo.

**Perché la consiglio lo stesso:**
1. Costa 4,5 giorni più di B e 0 € in più. Il suo core è già scritto e provato; il circuito di B no.
2. Per arrivare all'obiettivo nel caso pesante B vuole un clock di almeno 179-229 MHz (con i valori mandati entro il 40-60 % del calcolo), e non ha un passo dopo.
   La v4 con due cicli in volo ne vuole 125-141.
3. La scelta regge: con lo stesso clock la v4 è pari a B o meglio in tutti i casi provati, e al peggio perde il 5 % se il suo programma si allunga del 10 % (§3).

**Il rischio vero è il clock della v4,** mai sintetizzata. Per questo la sintesi viene prima del compilatore.

**Le parole:** *VCPL* = cicli di clock che servono per calcolare un ciclo del chip. *A2* = modifica del compilatore che toglie scambi fra FPGA. *CL* = la parte
nostra dentro la FPGA di AWS. *PCIM* = la via con cui una FPGA scrive da sola nella memoria dell'host. *`XSEND`* = istruzione che manda un valore a un'altra FPGA.
*BRAM, LUT* = memorie e logica della FPGA. *Leggero, pesante* = caso migliore e peggiore del trasporto fra FPGA.

## 2. Cosa ha verificato / cosa NON ha verificato
- **Verificato:** conti di `conti-d4/conti_d4.py`, rifatti in un altro modo in `conti_d4.awk` (stesse righe, `conti-d4/risultato.txt`). Gli ingressi sono
  misure e stime già nel repository. MISURATI: VCPL (compilatore, A2); scambio dentro la macchina 380-787 cicli (RTL v4 in Verilator); latenze e bande di una
  FPGA (3a). Una misura nuova, perché mancava: lo stesso scambio con la matrice di prima di A2, 3.167 cicli (`conti-d4/scambio_oggi.txt`).
- **NON misurati:** in che punto del calcolo parte l'ultimo valore per le altre FPGA (**q**); in che punto serve il primo ricevuto (**d**, la scadenza); **quanto
  cresce VCPL** con le regole della v4 (qui: 28 istruzioni in più per core). Con lo stesso clock non cambiano la scelta (§3); si misurano nel compilatore.
- **NON verificato, serve la sintesi:** area e clock dei tre. VCPL è a 96 core per FPGA (per lr10 lo stesso carico per core, a 320), la sintesi in corso è a 64.
- **B è solo un conto:** il suo circuito non esiste. Il contratto di oggi lo permette per gli scambi (`contratti/ISA.md` §5).
- **lr10 è STIMATO:** il suo FNX-IR non c'è. Scambi del 64 core × 3,32. Con gli `XSEND` sparsi la tabella della raccolta (4.096 passi) non basta: ne servono
  4.257-4.723 (`scambio_oggi.txt`). Si raddoppia la tabella (24 BRAM in più, STIMATO) o si raggruppano gli `XSEND`.
- **NON verificato:** 8 FPGA insieme; il trasporto è STIMATO da una FPGA. Che la sintesi in corso sia partita lo dice il coordinatore (DICHIARATO).
- I giorni sono da senior e STIMATI. I lavori simili sono finiti molto prima (core v4: 18 g stimati, mezza giornata), ma vale per tutte e tre le strade.

## 3. La velocità
**La regola guarda un caso solo:** lr10, 320 core per FPGA, caso pesante, A2 che funziona, il più basso fra i due VCPL. È il caso in cui l'obiettivo è più a rischio.
**R = velocità di C diviso velocità di B** (STIMATO):

| Dove servono i valori ricevuti | VCPL uguale | VCPL della v4 +5 % | +10 % |
| --- | --- | --- | --- |
| subito (d = 0) | 1,00 | 0,97-0,98 | 0,95-0,97 |
| dopo il 20 % del calcolo | 1,10-1,14 | 1,07-1,13 | 1,05-1,12 |
| dopo il 40 % | 1,22-1,32 | 1,20-1,32 | 1,18-1,32 |

Gli intervalli sono per q dal 40 al 100 %. **La v4 si sceglie con R da 0,95 in su:** si accetta fino al 5 % in meno oggi in cambio dei due cicli in volo.
R scende sotto 0,95 solo con un clock più basso, o se il compilatore conta lo scambio con il limite prudente del caricatore (0,83-0,94): deve contarlo con
quello misurato. Il contratto lo permette: se uno scambio tarda, la macchina aspetta e il risultato non cambia (`ISA-v4.md` §5.4).

**lr10**, margine sull'obiettivo di 27,81 kHz, 250 MHz, q 60 % (STIMATO):

| | A | B | C, d = 0 | C, d = 20 % |
| --- | --- | --- | --- | --- |
| 320 core, leggero | 1,15-1,25 | 1,45-1,60 | 1,55-1,65 | 1,77-1,97 |
| 320 core, **pesante** | **0,86-0,91** | 1,06-1,11 | 1,06-1,11 | 1,20-1,24 |
| 266 core, pesante | 0,80-0,86 | 1,01-1,07 | 1,01-1,06 | 1,16-1,21 |

**Se A2 su lr10 non toglie niente** nessuna strada arriva con un ciclo in volo, e nemmeno la v4 con due (0,89-1,01): la FPGA più carica manda 59.054 parole
e, a 8 per passo, il tetto è 1,22 per tutti. **Soluzione:** due cicli in volo e raccolta e consegna da 16 parole per passo: 1,21-1,42. Esiste solo sulla v4.

**Rocket 64 core, 8 FPGA, 250 MHz** (STIMATO), dal caso leggero al pesante:

| | q 40 % | q 60 % | q 80 % | q 100 % |
| --- | --- | --- | --- | --- |
| B contro A | 1,17-1,48 | 1,17-1,35 | 1,14-1,18 | 1,00 |
| C contro A, d = 0 | 1,25-1,59 | 1,25-1,35 | 1,14-1,18 | 1,00 |
| C contro B, d = 0 | 1,07-1,08 | 1,00-1,08 | 1,00-1,01 | 1,00 |
| C contro B, d = 20 % | 1,07-1,08 | 1,07-1,20 | 1,07-1,17 | 1,14-1,18 |
| C contro B, d = 20 %, VCPL +10 % | 0,97-0,98 | 0,97-1,09 | 0,97-1,12 | 1,08-1,10 |
| C contro B, d = 0, VCPL +10 % | 0,97-0,98 | 0,95-0,98 | 0,93-0,94 | 0,92-0,94 |
| il peggio: anche con il limite prudente del caricatore | 0,95-0,98 | 0,88-0,98 | 0,88-0,90 | 0,88-0,89 |

**Chip che stanno in una FPGA sola:** la v4 non li fa calcolare più in fretta. Ha però già la corsa di N cicli senza passare dall'host; nel core di oggi è un lavoro a
parte (8-13 ore, `PIANO-v4.md` fase 3, "corri da solo"), non contato qui.

## 4. Cosa manca, lavoro per lavoro (giorni da senior, STIMATI)
| Lavoro | A | B | C | Motivo |
| --- | --- | --- | --- | --- |
| Misura di q, d e VCPL | 0 | 1,5 | 1,5 | dentro il compilatore, all'inizio |
| Scambio avviato dalla FPGA nella CL (PCIM) | 5 | 5 | 5 | serve a tutti e non esiste: la CL di oggi passa solo da XDMA e BAR4. L'attacco alla shell già fatto, simile, era stimato 3,75 g; qui ci sono in più bandierine, crediti e la memoria dell'host nella shell finta |
| Scambio veloce dentro il core di oggi | 5 | 5 | 0 | nella v4 c'è già. Si riusano raccolta e consegna della v4: 1 + 1,5 di adattamento, con il buffer degli `XSEND` rimpicciolito; 1 di controllo, 1,5 di prove e revisione. Oggi leggere i buffer costa circa 2,1 ms per ciclo del chip (STIMATO, `contratti/CL.md` §6): meno di 0,5 kHz |
| Attacco del core alla shell | 0 | 0 | 2 | stessa CL: cambiano la mappa e i registri della corsa |
| Compilatore per 8 FPGA | 3 | 6 | 10 | registri con più FPGA 1 (oggi `compila_v2.py` fa solo una FPGA); tabelle dei lotti 1 (A), con l'ordine degli invii 3 (B); prove 1 (A), 2 (B). Per la v4 `PROGETTO-core-v4.md` §4 |
| Programma host | 11,5 | 11,5 | 14,5 | 10,5 del piano (fase 4) + 1 di "corri da solo", regola degli ingressi compresa. La v4 ha 3 giorni in più: lotti 0,5, posti che cambiano a ogni ciclo 0,5, caricatore in C 1, prove 1. Sono i 6 di `ISA-v4.md` §10 meno la parte che c'è già nei 10,5 |
| Comandi AWS da rifare | 0,5 | 0,5 | 1 | il circuito cambia in tutti e tre i casi |
| **Totale** | **25** | **29,5** | **34** | |

**I due numeri di D4:**
- **cambiare core:** 9 giorni in più di A, 4,5 in più di B, 0 €;
- **sintesi da rifare** se si fanno le 30 sul core di oggi così com'è: 299 € (9,97 € l'una a 11 ore; 163 € se durano 6 ore, 435 € se ne durano 16) e altri 14
  giorni del piano, qualunque strada si scelga dopo. Con le 20 della fase 4 altri 199 €.

Le sintesi già approvate (5, circa 75 €) non sono perse: ALU, banco dei registri e rete sono gli stessi in A, B e C.

## 5. Cosa può cambiare la risposta: i numeri della sintesi in corso
È sul core di oggi, 64 core (`P10-kit-sintesi-piano.md`).

| Numero | Cosa si guarda | Cosa cambia |
| --- | --- | --- |
| **Il percorso peggiore**: conta più di tutti | in ALU, banco o rete | niente fra B e C: la correzione vale per tutti |
| | nella parte che emette le istruzioni | **contro la v4**: lì la v4 aggiunge il segnale che ferma tutti i core e le zone doppie. Si correggono prima della sua sintesi |
| | nel buffer degli `XSEND` | a favore della v4, che ha una coda 8 volte più piccola |
| **Il clock** | è il 100 % su cui si misura il 94 % della v4 | dice se B può bastare: per lr10 pesante gli servono 179-188 MHz con q 40 %, 215-229 con q 60 %, 251-270 con q 80 %. Sotto, resta solo la v4 con due cicli in volo (125-141 MHz) |
| **Dove finiscono i buffer degli `XSEND`** (4.096 posti per core) | nelle BRAM (4 per core) | la v4 usa 104 BRAM in meno a 64 core e 200 in meno a 96 |
| | nelle LUT, come fa Yosys (`stima-yosys.txt`: 20 BRAM per core, buffer non compresi) | la v4 vuole fino a 152 BRAM in più a 64 core e libera circa 2.560 LUT per core |
| **Ore di una sintesi** | 6, 11 o 16 | più sono lente, più conviene non farle su un core che cambierà |

Per lr10 (266-320 core per FPGA, 2.016 BRAM) il core di oggi con il buffer nelle BRAM non ci sta: 2.128-2.560. La v4 sì: 1.418-1.688. B deve rimpicciolirlo (1.197-1.440).

**Il numero che decide fra B e C non è in questa sintesi: è il clock della v4.** Clock minimo della v4, in % di quello del core di oggi, perché R resti almeno 0,95 (uguale
con il core di oggi a 200 o a 250 MHz, a meno di 1 punto):

| | q 40 % | q 60 % | q 80 % | q 100 % |
| --- | --- | --- | --- | --- |
| d = 0 | 92-93 % | 93 % | 93-94 % | 94 % |
| d = 20 % | 74 % | 77-78 % | 80 % | 82 % |

Quindi **94 % o più: v4 qualunque siano q e d**; **sotto il 74 %: B**, se d non supera il 20 %; in mezzo si misurano q e d e si guarda R.

## 6. Cosa fare, in ordine
1. **Subito, 0 €:** attacco della v4 alla shell e stima dell'area con Yosys (2 giorni); scambio PCIM nella CL (5 giorni, serve in ogni caso).
2. **Una sintesi della v4**, 64 core come quella in corso, 10-15 €, dentro le 5 già approvate. Il comando lo lancia Mirco.
3. **Clock almeno il 94 % di quello del core di oggi:** compilatore v4. Il suo primo pezzo misura q, d e VCPL; se VCPL cresce più del 10 % si rifà R prima di andare avanti.
4. **Clock più basso:** prima un registro in più sul percorso peggiore (1-2 giorni e una sintesi, come nel piano B di P10). Se non basta si misurano q, d e VCPL con il
   compilatore di oggi (1,5 giorni) e R decide: da 0,95 in su v4, sotto B, a meno che il clock
   del core di oggi non basti a B per l'obiettivo (§5): allora resta la v4, con due cicli in volo.
5. **Le 30 sintesi** si fanno sul core scelto, quando ha tutto quello che serve per 8 FPGA.

**Piano B, e quanto costa cambiare idea:**
- **dalla v4 a B** dopo la sintesi: si perdono 2 giorni e 10-30 €; raccolta e consegna della v4 si riusano;
- **da B alla v4** più tardi: si perdono i 5 giorni dello scambio veloce e, a sintesi fatte, 299 € e 14 giorni. Quindi, se si sceglie B, prima delle 30 sintesi si rifà il
  conto di lr10 con il clock vero.

**Se Mirco dice no alla v4:** si va con B, non con A, e il punto 1 parte lo stesso con il solo PCIM.

## 7. Revisione
Un giro = skill gstack 1.113.1.0 `plan-ceo-review` su questa carta, skill `review` completa (`--all-specialists`) su conti e contratto 4.1, e un revisore esterno
(un'altra istanza di Claude, nuova a ogni giro, con solo i file e la domanda). Voti: critici / alti / medi / bassi, solo con la prova. Rapporti: `gstack/29`-`34`.

| Giro | `plan-ceo-review` | `review` conti e ISA 4.1 | Revisore esterno | Dopo |
| --- | --- | --- | --- | --- |
| 1 | 0 / 1 / 4 / 3 | 0 / 0 / 2 / 4 PULITO | 0 / 1 / 1 / 3 | aggiunta la terza strada (B), conti rifatti |
| 2 | 0 / 1 / 6 / 3 | 0 / 0 / 1 / 4 PULITO | 0 / 2 / 2 / 2 | una regola sola, su lr10 pesante; scambio di lr10 senza A2 misurato |
