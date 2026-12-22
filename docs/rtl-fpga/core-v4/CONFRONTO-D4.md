# Decisione D4: core di oggi (ISA v2) o core v4, prima delle 30 sintesi (22/12/2026)

Richiesta: `PIANO-v4.md` §11, D4 ("prima delle 30 sintesi si confrontano due numeri, costo del cambio del core e costo delle sintesi in
più"). **Decide Mirco.** Etichette: MISURATO, STIMATO, DICHIARATO, RIPORTATO.

## 1. La risposta
**Domanda per Mirco: passiamo al core v4 e gli diamo una delle 5 sintesi già approvate (di solito 9-15 €, al massimo 20)? Io consiglio sì.**

- **Le 30 sintesi sul core di oggi così com'è non si fanno.** Con 8 FPGA non sa scambiare in fretta, e il pezzo che manca cambia il circuito: andrebbero rifatte.
- **La scelta si conferma con R** (velocità della v4 diviso velocità della strada B, §3), rifatto con i valori misurati in sei casi prima di scrivere il
  compilatore. **R da 0,95 in su: v4. Sotto: B.** Se i sei casi non sono d'accordo, o se la strada scelta non arriva all'obiettivo, decide Mirco prima di andare avanti (§6).

Le strade per 8 FPGA sono tre:

| | A: core di oggi, prima calcola e poi scambia | B: core di oggi, manda i valori mentre calcola | C: core v4, manda e riceve mentre calcola |
| --- | --- | --- | --- |
| Rocket 64 core, velocità al massimo (STIMATO) | 32-44 kHz | 46-52 kHz | 48-54 kHz |
| lr10, il chip dell'obiettivo, caso pesante (STIMATO): sopra 1 arriva all'obiettivo | 0,80-0,91 | da 0,80-0,91 (valori mandati tardi) a 1,16-1,24 (mandati entro il 40 % del calcolo) | da 0,79-0,89 a 1,35-1,41 (se in più quelli ricevuti servono dopo il 20 %) |
| Lavoro che manca (giorni da senior, STIMATI) | 26 | 30,5 | 35 |
| Soldi | 30 sintesi, 299 € | uguale | uguale |
| Passo dopo | nessuno | nessuno | due cicli del chip in volo: lr10 pesante a 1,43 senza dover mandare i valori presto (altri 14 giorni; solo se il banco di prova non interviene a ogni ciclo) |

**La verità sul guadagno.** Contro A la v4 va al massimo 1,21-1,53 volte più veloce sul Rocket a 64 core e 1,58-1,79 su lr10 pesante, ma gran parte viene dal mandare i valori presto, e quello può farlo anche B.
**Contro B la v4 vale poco:** su lr10 pesante perde l'1-2 % se i valori ricevuti servono subito, vince dell'8-13 % se servono dopo il 20 % del calcolo.

**Perché la consiglio lo stesso:**
1. Costa 4,5 giorni più di B e 0 € in più. Il suo core è già scritto e provato; il circuito di B no.
2. Ha un passo dopo, se il primo non basta. Con due cicli in volo lr10 pesante arriva a 1,43 anche se i valori partono tardi; B ci si avvicina (1,30-1,38) solo se li manda
   **tutti** entro il 20 % del calcolo. Costa altri 14 giorni (§4), e si fa solo se serve.
3. Con lo stesso clock perde al massimo il 2 % su lr10 pesante e il 4 % sul Rocket a 64 core. Il suo programma è già contato più lungo del 3-4 % (MISURATO, §2); se si allunga di un
   altro 10 % può perdere fino al 7 % e all'11 % (15 % se il compilatore conta lo scambio troppo lungo), e allora la regola dice B.

**Il rischio vero è il clock della v4,** mai sintetizzata. Per questo la sintesi viene prima del compilatore.

**Se il taglio degli scambi (A2) su lr10 non funziona, nessuna delle tre arriva all'obiettivo nel caso pesante** (al massimo 0,53). Cosa si farebbe: §3.

**Le parole:** *obiettivo* = lr10 tre volte più veloce che con Verilator, cioè 27,81 kHz (`PIANO-v4.md` §2). *VCPL* = cicli di clock che servono per calcolare un ciclo del chip. *A2* = modifica del compilatore che toglie scambi fra FPGA. *CL* = la parte
nostra dentro la FPGA di AWS. *PCIM* = la via con cui una FPGA scrive da sola nella memoria dell'host. *`XSEND`* = istruzione che manda un valore a un'altra FPGA.
*BRAM, LUT* = memorie e logica della FPGA. *Leggero, pesante* = caso migliore e peggiore del trasporto fra FPGA.
*Clock* = la frequenza che il circuito regge davvero, ricavata dal margine sui tempi (WNS) della sintesi, fino ai 250 MHz chiesti.

## 2. Cosa ha verificato / cosa NON ha verificato
- **Verificato:** conti di `conti-d4/conti_d4.py`, rifatti in un altro modo in `conti_d4.awk` (stesse righe, `conti-d4/risultato.txt`). Gli ingressi sono
  misure e stime già nel repository. MISURATI: VCPL (compilatore, A2); scambio dentro la macchina 380-787 cicli (RTL v4 in Verilator); latenze e bande di una
  FPGA (3a). Due misure nuove, perché mancavano: lo stesso scambio con la matrice di prima di A2, 3.167 cicli (`conti-d4/scambio_oggi.txt`), e il programma della v4, qui sotto.
- **Il programma della v4 è più lungo del 3,3-4,3 %** (MISURATO sul Rocket a 64 core, `conti-d4/xrcv.txt`; tutti i conti lo comprendono). Ogni valore ricevuto costa un'istruzione,
  `XRCV`. In media sono 28 per core, ma servono a pochi core: in ogni FPGA il più carico ne avrebbe 341-542, e la cassetta costruita ha 256 posti. Rimedio provato: al più 192 per core, gli
  altri valori entrano da un altro core e girano sulla rete.
  - In 5 ordini su 6 è 3,3-4,3 %. Nel sesto (a0, 80 core) è 15 %, perché lì il passo del compilatore che sposta il lavoro fuori dal core più lento non riesce più; con al più 128 per
    core riesce, e la crescita è 2,5 %. Quindi si provano due tetti e si tiene il migliore (§6, passo 3).
  - **Non ancora a posto:** i registri della rete sono 256 per core, e in qualche core ne servono di più (fino a 332 con 192 per core, 391 con 64). Il compilatore v4 deve mandare quei
    valori più tardi. È dentro i suoi 10 giorni (STIMATO); se non basta, si alza il tetto delle `XRCV` verso 256.
- **NON misurati:** in che punto del calcolo parte l'ultimo valore per le altre FPGA (**q**); in che punto serve il primo ricevuto (**d**, la scadenza); **quanto
  cresce VCPL** con gli ordini che mandano prima i valori e li usano dopo. Entrano in R e si misurano prima di scegliere (§6, passo 3).
- **La catena:** un valore ricevuto serve a calcolarne uno mandato, quindi nessuna strada scende sotto catena + scambio, nemmeno con due cicli in volo
  (`ISA-v4.md` §5.4). Qui 798 cicli, da Rocket grande (`sovrapposizione/RISULTATO.md`), più 14 nella v4; su lr10 non è misurata. È la media di
  due tratti: con il più lungo (1.078) R scende al massimo di 0,05, e con il programma di oggi resta 1,08 o più se d è almeno il 20 %.
- **NON verificato, serve la sintesi:** area e clock dei tre. VCPL è a 96 core per FPGA (per lr10 lo stesso carico per core, a 320), la sintesi in corso è a 64: il suo clock
  è un **limite alto** per lr10, che riempie molto di più la FPGA (§5).
- **B è solo un conto:** il suo circuito non esiste. Il contratto di oggi lo permette per gli scambi (`contratti/ISA.md` §5).
- **lr10 è STIMATO:** il suo FNX-IR non c'è. Scambi del 64 core × 3,32. Con gli `XSEND` sparsi la tabella della raccolta (4.096 passi) non basta: ne servono
  4.257-4.723 (`scambio_oggi.txt`). Si raddoppia la tabella (24 BRAM in più, per B e per C, STIMATO) o si raggruppano gli `XSEND`.
- **NON verificato:** 8 FPGA insieme; il trasporto è STIMATO da una FPGA. Che la sintesi in corso sia partita lo dice il coordinatore (DICHIARATO).
- I giorni sono da senior e STIMATI. I lavori simili sono finiti molto prima (core v4: 18 g stimati, mezza giornata), ma vale per tutte e tre le strade.

## 3. La velocità
**La regola guarda sempre lr10, caso pesante, con A2 che funziona:** è dove l'obiettivo è più a rischio. Con i valori misurati si calcola sei volte (§6, passo 4).
**R = velocità di C diviso velocità di B** (STIMATO, stesso clock; qui il più basso fra 320 e 266 core per FPGA):

| Dove servono i valori ricevuti | programma della v4 com'è misurato (§2) | altro +5 % | altro +10 % |
| --- | --- | --- | --- |
| subito (d = 0) | 0,98-0,99 | 0,96-0,97 | **0,93-0,96: qui la scelta può passare a B** |
| dopo il 20 % del calcolo | 1,08-1,13 | 1,06-1,12 | 1,04-1,12 |
| dopo il 40 % | 1,15-1,27 | 1,15-1,26 | 1,15-1,25 |

Gli intervalli sono per q dal 40 al 100 %. **Perché 0,95 e non 1:** si accetta fino al 5 % in meno oggi in cambio del passo dopo, che B non ha.
Il compilatore deve contare lo scambio con il valore misurato, non con il limite prudente del caricatore: con quello R scende a 0,82-0,93. Il contratto lo permette: se
uno scambio tarda, la macchina aspetta e il risultato non cambia (`ISA-v4.md` §5.4).

**lr10**, margine sull'obiettivo di 27,81 kHz, 250 MHz, q 60 % (STIMATO):

| | A | B | C, d = 0 | C, d = 20 % |
| --- | --- | --- | --- | --- |
| 320 core, leggero | 1,15-1,25 | 1,45-1,61 | 1,52-1,61 | 1,72-1,93 |
| 320 core, **pesante** | **0,86-0,91** | 1,06-1,11 | 1,05-1,09 | 1,19-1,23 |
| 266 core, pesante | 0,80-0,86 | 1,01-1,07 | 1,00-1,05 | 1,15-1,20 |

`RISULTATI-A2.md` §3 dava a lr10 con A2 1,34-1,63 per la strada A: contava solo il trasporto, senza lo scambio dentro la macchina (circa 2.600 cicli su lr10 pesante), misurato dopo.

**Se A2 su lr10 non toglie niente** (caso pesante, 320 core, con il VCPL di A2): A 0,43-0,44, B 0,47-0,50, C al massimo 0,53. **Cosa si farebbe:** nella raccolta leggere una volta sola
il valore che va a tutte le altre FPGA (sul 64 core la FPGA più carica manda circa 2.540 parole a ognuna; qui si suppone che siano le stesse) e portare raccolta e consegna da 8 a 16 parole per
passo. Con tutte e due B arriva a 0,84-0,95 (valori mandati entro il 60-40 %) e a 1,03 se manda tutto entro il 20 %; la v4 con un ciclo in volo fa 0,83-0,94 con d = 0 e 0,92-1,04 con
d = 20 %; con due arriva a 1,06. Al meglio appena sopra, STIMATO, non disegnato. Non si fa adesso: prima serve il FNX-IR di lr10, che dice se A2 basta.

**Rocket 64 core, 8 FPGA, 250 MHz** (STIMATO), dal caso leggero al pesante:

| | q 40 % | q 60 % | q 80 % | q 100 % |
| --- | --- | --- | --- | --- |
| B contro A | 1,17-1,48 | 1,17-1,35 | 1,14-1,18 | 1,00 |
| C contro A, d = 0 | 1,21-1,53 | 1,21-1,32 | 1,11-1,15 | 0,96-0,97 |
| C contro B, d = 0 | 1,04 | 0,98-1,04 | 0,97-0,99 | 0,96-0,97 |
| C contro B, d = 20 % | 1,04 | 1,04-1,15 | 1,04-1,15 | 1,11-1,15 |
| C contro B, d = 20 %, altro +10 % | 0,94 | 0,94-1,05 | 0,94-1,09 | 1,05-1,07 |
| C contro B, d = 0, altro +10 % | 0,94 | 0,93-0,94 | 0,90-0,92 | 0,89-0,91 |
| il peggio: anche con il limite prudente del caricatore | 0,93-0,94 | 0,87-0,94 | 0,85-0,87 | 0,85-0,87 |

**Chip che stanno in una FPGA sola:** la v4 non li fa calcolare più in fretta. Ha però già la corsa di N cicli senza passare dall'host; nel core di oggi è un lavoro a
parte (8-13 ore, `PIANO-v4.md` fase 3, "corri da solo"), non contato qui.

## 4. Cosa manca, lavoro per lavoro (giorni da senior, STIMATI)
| Lavoro | A | B | C | Motivo |
| --- | --- | --- | --- | --- |
| Misura di q, d e VCPL | 0 | 1,5 | 1,5 | con il compilatore di oggi (§6, passo 3) |
| Scambio avviato dalla FPGA nella CL (PCIM) | 5 | 5 | 5 | serve a tutti e non esiste: la CL di oggi passa solo da XDMA e BAR4. L'attacco alla shell già fatto, simile, era stimato 3,75 g; qui ci sono in più bandierine, crediti e la memoria dell'host nella shell finta |
| Scambio veloce dentro il core di oggi | 5 | 5 | 0 | nella v4 c'è già. Si riusano raccolta e consegna della v4: 1 + 1,5 di adattamento, con il buffer degli `XSEND` rimpicciolito; 1 di controllo, 1,5 di prove e revisione. Oggi leggere i buffer costa circa 2,1 ms per ciclo del chip (STIMATO, `contratti/CL.md` §6): meno di 0,5 kHz |
| Attacco del core alla shell | 0 | 0 | 2 | stessa CL: cambiano la mappa e i registri della corsa |
| Compilatore per 8 FPGA | 3 | 6 | 10 | registri con più FPGA 1 (oggi `compila_v2.py` fa solo una FPGA); tabelle dei lotti 1 (A), con l'ordine degli invii 3 (B); prove 1 (A), 2 (B). Per la v4 `PROGETTO-core-v4.md` §4 |
| Programma host | 11,5 | 11,5 | 14,5 | 10,5 del piano (fase 4) + 1 di "corri da solo", regola degli ingressi compresa. La v4 ha 3 giorni in più: lotti 0,5, posti che cambiano a ogni ciclo 0,5, caricatore in C 1, prove 1. Sono i 6 di `ISA-v4.md` §10 meno la parte che c'è già nei 10,5 |
| Comandi AWS da rifare | 0,5 | 0,5 | 1 | il circuito cambia in tutti e tre i casi |
| Programma e memoria nelle URAM | 1 | 1 | 1 | solo per la taglia di lr10; stima di P10 §7 |
| **Totale** | **26** | **30,5** | **35** | |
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
| **Il clock** | serve per R, come clock di B (§6, passo 4) | dice se B può bastare: per lr10 pesante gli servono 179-200 MHz con q 40 %, 215-246 con q 60 %, 251-293 con q 80 %. La v4 con due cicli in volo ne vuole 140-166 |
| **Dove finiscono i buffer degli `XSEND`** (4.096 posti per core) | nelle BRAM (4 per core) | la v4 usa 104 BRAM in meno a 64 core e 200 in meno a 96 |
| | nelle LUT, come fa Yosys (`stima-yosys.txt`: 20 BRAM per core, buffer non compresi) | la v4 vuole fino a 152 BRAM in più a 64 core e libera circa 2.560 LUT per core |
| **Ore di una sintesi** | 6, 11 o 16 | più sono lente, più conviene non farle su un core che cambierà |

**Per lr10** (266-320 core per FPGA, programma e memoria nelle URAM) il core di oggi con il buffer nelle BRAM non ci sta: 2.128-2.560 su 2.016. B con il buffer piccolo e la v4 sì, ma
strette: 1.285-1.528 e 1.418-1.688. Con la shell (`capacita/CAPACITA.md` §2) lo spazio sicuro è per **266 core**:
le URAM libere sono circa 800 e ne servono 3 per core. A 320 core serve anche tenere le memorie solo in alcuni core (O8, lavoro a parte), e la v4 supera di 8 le 1.680 BRAM libere: se ne
recuperano 16 con la tabella della consegna da 2.048 posti, e solo raggruppando gli `XSEND`. Le LUT a 320 core sarebbero circa 945.000 su 1.303.680, il 72 % (numeri di Yosys e di P10, buffer escluso; shell e pezzi nuovi della v4 non contati).

**Il numero che decide fra B e C non è in questa sintesi: è il clock della v4.** Per avere un'idea, clock minimo della v4, in % di quello di B, perché R resti 0,95 (colonne come in §3):

| | com'è misurato | altro +5 % | altro +10 % |
| --- | --- | --- | --- |
| d = 0 | 94-96 % | 96-99 % | 99-103 % |
| d = 20 % | 75-84 % | 77-86 % | 80-89 % |

## 6. Cosa fare, in ordine
1. **Subito, 0 €:** attacco della v4 alla shell, comandi AWS e stima dell'area con Yosys (3 giorni), con i rapporti che stampano il percorso peggiore **pezzo per pezzo** (oggi
   `rapporti.tcl` stampa solo il peggiore di tutti); scambio PCIM nella CL (5 giorni, serve in ogni caso).
2. **Una sintesi della v4**, 64 core come quella in corso, dentro le 5 già approvate. Il comando lo lancia Mirco. **Raccolta e consegna devono essere collegate** (al PCIM, o fra loro con un
   giro di registri): con le porte ferme a zero, come sono oggi nella CL, il sintetizzatore ne toglie gran parte e il clock esce troppo bello. Se il clock è sotto quello del core di
   oggi per un percorso solo, un registro in più su quel percorso (1-2 giorni e un'altra delle 5 sintesi, come il piano B di P10).
3. **Intanto, 0 €** (1,5 giorni): si compila il Rocket a 64 core con ordini nuovi, a 80 e a 96 core per FPGA e con tre ordini di partenza ciascuno: 30 ordini, compilato una volta
   per B e due per la v4 (`conti-d4/xrcv.py`, al più 192 e 128 `XRCV` per core: si tiene il VCPL più basso). Sono 90 compilazioni, circa 10 ore di computer:
   - l'ordine "per B", con i valori per le altre FPGA prima di tutto;
   - quattro ordini "per la v4", in cui in più i valori ricevuti si usano non prima dello 0, 10, 20 e 40 % del calcolo. Il compilatore di oggi da solo li usa subito, e il vantaggio della
     v4 non si vedrebbe.

   Da ogni compilazione per B si leggono VCPL e l'**ultimo invio** (in % di VCPL); da quella per la v4 VCPL, i registri della rete e la
   **distanza** = ultimo invio di un lotto meno la sua scadenza (la prima `XRCV` che lo legge), in % di VCPL. Esempio: parte al 60 % e
   serve al 20 % del ciclo dopo, distanza 40; è negativa se serve più tardi di quanto parte. Vale la più alta fra i lotti (prudente).
4. **Si calcola R, prima di scrivere il compilatore,** una volta per ognuno dei sei casi (tre ordini di partenza, 80 e 96 core):
   `python3 conti_d4.py <clock v4> <clock B> <VCPL di B> <ultimo invio di B %> <VCPL della v4> <distanza della v4 %>`. Il comando dice la scelta:
   - Tutti e cinque gli ordini valgono per tutte e due le strade. In ogni caso ognuna si tiene **quello che le dà il margine più alto stampato dal comando** (per la v4, quello con un
     ciclo in volo o, se nessun ordine arriva a 1, quello con due; a pari margine, il VCPL più basso), e con quei due si legge R.
   - **R da 0,95 in su: v4. Sotto: B.** Se i sei casi non danno tutti la stessa scelta, **decide Mirco**: io consiglio la v4.
   - Se la v4 arriva all'obiettivo solo con due cicli in volo lo scrive (14 giorni in più); se in quel caso B ci arriva già, **decide Mirco**.
   - Se la strada scelta non arriva all'obiettivo, **decide Mirco**: gli si porta il conto con le soluzioni (un registro sul percorso peggiore, un ordine migliore degli invii, la v4
     con due cicli in volo anche se R diceva B).

   **Clock di B** (il suo circuito non c'è, quindi STIMATO): il più basso fra il percorso peggiore del core di oggi fuori dal buffer degli `XSEND`, e quello della v4 nei pezzi che B
   riusa (ALU, banco, rete, raccolta, consegna, CL). Se del core di oggi si conosce solo il peggiore e sta nel buffer, si usa il secondo.
   Se una sintesi non dà un clock (non sta, o supera 16 ore) si segue `P10` §7; se manca quello del core di oggi, si usano i pezzi della v4.
5. **Prima delle 30 sintesi** se ne fa una della strada scelta alla taglia di lr10, cioè **266 core** (320 solo con O8), dentro le 5 approvate; se sono finite, o se sono finiti i 75 €, serve un sì di Mirco
   (9-20 €). Il clock vero di lr10 è quello. La scelta non cambia più: si rifà solo il controllo dell'obiettivo.

**Piano B, e quanto costa cambiare idea:**
- **dalla v4 a B** dopo la sintesi: si perdono 3 giorni e una sintesi (9-20 €), due se si prova il registro; raccolta e consegna della v4 si riusano;
- **da B alla v4** più tardi: si perdono i 5 giorni dello scambio veloce e, a sintesi fatte, 299 € e 14 giorni.

**Se Mirco dice no alla v4:** si va con B, non con A, e il passo 1 parte lo stesso con il solo PCIM.

## 7. Revisione
Un giro = skill gstack 1.113.1.0 `plan-ceo-review` su questa carta, skill `review` completa (`--all-specialists`) su conti e contratto 4.1, e un revisore esterno
(un'altra istanza di Claude, nuova a ogni giro, con solo i file e la domanda). Voti: critici / alti / medi / bassi, solo con la prova. Rapporti: `gstack/29`-`58`.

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
