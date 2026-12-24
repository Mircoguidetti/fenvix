# Contratto `SCAMBIO.md` v1: lo scambio fra FPGA avviato dalle FPGA (PCIM), 23/12/2026

Padrone: questo lavoro (fase 3, passo 3 di `PIANO-v4.md`), finché il pezzo non entra nella CL. Il codice che lo segue: `lab/rtl-fpga/scambio-pcim/`
(`rtl/fnxs_exchange.sv` la parte FPGA, `host/fnxs_host.h` la parte host). Come è fatto dentro e come è provato: `PROGETTO-scambio.md`.
Vale per il core v4 e per la strada B (il core di oggi che manda mentre calcola): §6.

**Parole di questo contratto e nomi nel codice**, che dal 24/12/2026 è in inglese (il formato e i numeri non cambiano; tutti i nomi in `NOMI-inglese.md`): anello = `ring`, campanello = `bell`, `coda` = `tail`, `letto` = `head`,
`segno` = `FNXS_MAGIC`, `sessione` = `session`, `righe` = `lines`, `lotto` = `lot`, `corsa` = `run`, `acceso` = `on` (`FNXS_ON`), `fermo` = `stopped` (`FNXS_STOPPED`), niente da mandare = `idle` (`FNXS_IDLE`), rilettura = `reread`, sguardo = `poll`.
Le porte verso il core (`tx_*`, `rx_*`, `cr_*`, `cred_*`) tengono i nomi del core v4.

## 1. L'idea in breve
Ogni coppia ordinata (chi manda, chi riceve) ha un **anello** di righe da 64 B nella memoria dell'host. Chi manda ci scrive **messaggi**: una riga di testata più
le righe del lotto. Poi suona il **campanello** di chi riceve: 8 byte che dicono fin dove ha scritto. Chi riceve guarda di continuo la sua riga di
campanelli (una sola riga da 64 B per tutti i mittenti), legge i messaggi nuovi, li controlla e passa le righe alla macchina. I crediti
viaggiano dentro le testate dei messaggi che vanno dall'altra parte. **L'host è un partecipante come gli altri:** ingressi, uscite e parole della fermata
passano dagli stessi anelli.

I partecipanti sono le FPGA 0-7 e l'host, che nelle porte della macchina è il numero 255.

## 2. Il messaggio
Numeri little-endian. Una riga ha 32 parole da 16 bit: la parola i sta nei byte 2i e 2i + 1, cioè nei bit 16i..16i + 15 del bus.

**Testata** (una riga):

| Byte | Campo | Cosa |
| --- | --- | --- |
| 0-1 | `segno` | `0x5846`: testata, versione 1 del formato |
| 2-3 | `sessione` | numero scelto dall'host a ogni accensione dello scambio |
| 4-6 | `pos` | numero della riga nell'anello, 24 bit, conta sempre (non gira con l'anello) |
| 7 | `da` | chi manda: 0-7, o 255 l'host |
| 8-9 | `lotto` | numero del lotto **per chi riceve** (`tx_lotto`) |
| 10-11 | `corsa` | numero della corsa |
| 12-15 | `k` | numero del Vcycle, 32 bit |
| 16 | `righe` | righe del lotto che seguono, 1-255; 0 = messaggio di soli crediti (`lotto`, `corsa` e `k` a 0) |
| 17 | `crediti` | quanti crediti porta, 0-16 |
| 18-19 | — | 0 |
| 20-23 | `crc` | CRC-32C (Castagnoli) dei byte delle righe del lotto, in ordine, seguite dalla testata con `crc` = 0. Partenza `0xFFFFFFFF`, inversione di tutti i bit alla fine; di "123456789" dà `0xE3069283`. L'istruzione `crc32` dei processori x86 fa la parte in mezzo |
| 24-31 | — | 0, liberi per dopo |
| 32-63 | `cr[16]` | 16 numeri di lotto da 16 bit: di ognuno chi riceve questo messaggio può mandare una copia in più. Il numero è quello **per chi riceve il credito** (`cr_lotto`). Lo stesso numero può comparire più volte. Oltre `crediti`: 0 |

**Righe del lotto:** `righe` righe, le parole nell'ordine di `voci` (ISA v4 §5.1). Le parole oltre l'ultima voce non hanno un valore che conta.

Perché una riga in più e non bit rubati ai dati: le 32 parole riempiono la riga, e con lotto, corsa e k dentro ogni riga le parole scenderebbero a 28, a 24 con
`pos` e `crc`, e i crediti non ci starebbero. Una testata per lotto costa una riga in più per lotto.

## 3. Anelli e campanelli
- **Anello:** 2^A righe, A da 9 a 15 (32 KiB-2 MiB), uguale per tutti. Sta in memoria fisica contigua, allineato alla sua lunghezza. La riga `pos` sta
  nel posto `pos` mod 2^A. Un messaggio occupa 1 + `righe` posti di fila, e può girare dalla fine all'inizio dell'anello.
- **Campanelli di un partecipante:** una riga da 64 B allineata. Otto posti da 8 byte: il posto i lo scrive solo la FPGA i. Per la FPGA n il posto n (il suo) lo scrive l'host.
- **Un campanello** (8 byte, scritti in un colpo solo): byte 0-2 `coda`, byte 3-5 `letto`, byte 6-7 `sessione`.
  - `coda`: chi lo scrive ha scritto nell'anello verso di te tutte le righe con `pos` < `coda`. Sta **sempre alla fine di un messaggio intero**;
  - `letto`: chi lo scrive ha finito di leggere, dal tuo anello verso di lui, tutte le righe con `pos` < `letto`: quei posti sono liberi.
- Tutti i numeri partono da 0 all'accensione e si confrontano per differenza modulo 2^24. **Vale solo il campanello con la sessione giusta, e solo se va avanti:** due
  letture possono tornare in ordine diverso da come sono partite, quindi un valore più vecchio si ignora.
- **Posti liberi:** chi manda non occupa più di 2^A posti: `coda` − `letto` ≤ 2^A. Se manca posto aspetta; intanto può sempre suonare i campanelli.
- Chi riceve ridà `letto` almeno ogni 2^A / 4 righe lette, e in ogni campanello che suona per altri motivi.
- **Ogni FPGA ripete l'ultimo campanello** di ogni partecipante attivo, uno ogni 512 cicli a giro, anche se non è cambiato niente. Sono al più 8 (sé stessa esclusa): un campanello coperto da uno più vecchio si aggiusta da solo in circa 4.096 cicli.
  L'host non ne ha bisogno: scrive nella sua memoria, in ordine.
- **Dove mettere gli anelli:** nella memoria del processore a cui è attaccato chi **legge** (il viaggio lungo lo fanno le scritture, che nessuno aspetta).
  Una disposizione che va bene, con A = 11: una pagina da 2 MiB per lettore, l'anello del mittente i a i × 128 KiB (per la FPGA n l'anello n è quello dell'host), i campanelli a 1 MiB.

## 4. Regole
1. **Ordine:** i messaggi di una coppia si leggono e si consegnano nell'ordine di `pos`. È più di quanto chiede ISA v4 §5.1 (una coda per mittente).
2. **Chi manda** scrive prima le righe del messaggio, poi il campanello. Una FPGA usa sempre lo stesso `AWID`. L'host mette una barriera di
   scrittura (`release`) fra le righe e il campanello.
3. **Chi riceve non si fida del campanello:** controlla `segno`, `sessione`, `pos`, `da`, che il messaggio non superi la fine del tratto chiesto (la `coda` vista quando sono partite quelle letture), `crediti` ≤ 16, e il `crc`.
   Se qualcosa non torna, la memoria non ha ancora tutte le righe: butta il messaggio e quelli dopo dello stesso mittente, e **rilegge** da lì. Le riletture si contano.
   Così il risultato non dipende da un ordine fra scritture che AWS non scrive da nessuna parte (§7).
4. **Chi riceve non si ferma mai per colpa di chi manda, e viceversa:** leggere non aspetta mai di poter scrivere. Per questo non può bloccarsi (`PROGETTO-scambio.md` §3).
5. **L'host** legge sempre i suoi anelli e ridà i crediti e `letto`, anche mentre aspetta di mandare (ISA v4 §5.5).
6. **Me stesso non è un partecipante.** Righe e crediti che una FPGA manda a sé stessa (la fermata, ISA v4 §5.1) tornano sempre indietro dentro il modulo. Il suo +6 (§5) si ignora, e il modulo
   non scrive e non suona mai a sé stesso: nella sua riga di campanelli il posto n è dell'host.
7. **Accendere e spegnere, in quest'ordine.** Ogni accensione usa una sessione nuova.
   1. Spegnere tutte le FPGA **della macchina**, anche quelle che questo programma non usa e che uno di prima può aver lasciato accese (registro 2 a 0; nella parte host il campo `all`), e aspettare `fermo` da tutte (registro 3 uguale a 2: se la CL non risponde la shell può dare `0xFFFFFFFF`, come fa sul BAR4, spec r. 219, e non vuol dire ferma; per l'OCL non è scritto). Da spento `tx_pronto`, `cr_pronto`, `rx_v` e `cred_v` sono 0, e il modulo butta quello che ha dentro.
   2. Se il trasporto non era vuoto (ISA v4 §5.6: di ogni lotto, **compresi quelli mandati dall'host**, sono tornati tutti i crediti), lotti e crediti in viaggio **si sono persi**: `rst` a **tutti** i core, prima di riaccendere. Il `rst` del core è **separato**
      da quello del modulo, che non si azzera mai con letture o scritture in volo.
   3. Aspettare 1 ms (una scrittura potrebbe vedersi dopo `BRESP`, §7). Solo adesso la memoria si può azzerare o liberare.
   4. **Azzerare sempre anelli e campanelli,** anche se il file c'era già: dentro ci sono i messaggi di prima.
   5. Scrivere i registri e la sessione, la stessa in tutte.
   6. Accenderle una dopo l'altra, in qualunque ordine: l'accensione azzera errori e contatori. Poi, se i core hanno avuto `rst`, caricarli da capo.
8. **La memoria non si libera finché una FPGA è accesa:** da accesa legge e scrive di continuo a indirizzi fisici, anche a macchina ferma. L'host la libera solo dopo i punti 1 e 3 della regola 7. **Un programma host appena partito
   fa i punti 1-3, poi chiede la memoria e fa i punti 4-6, e dà sempre `rst` e caricamento a tutti i core,** anche se i conti nelle FPGA sono a zero: lì si vedono solo i lotti partiti dalle FPGA, e un ingresso mandato dal programma
   di prima può essere ancora nella consegna. La sessione nuova è la più alta letta nei registri 6 delle FPGA, più 1. Da sola non basta: dopo una ricarica dell'AFI i registri ripartono da 0, quindi l'azzeramento serve sempre. Gli anelli stanno in un file di pagine grandi, che resta al suo posto se il programma cade.
9. **Dopo un errore 1, 2, 3, 4 o 6 la corsa non vale:** l'host rifà la regola 7 dal punto 1, con `rst` e caricamento. Una riga persa (errore 1) non torna: chi legge la rilegge finché non si spegne. Se `fermo` non arriva entro 1 s
   il bus è scaduto e si ricarica l'AFI (spec della shell r. 304).

## 5. Il modulo `fnxs_exchange`
Un solo clock, lo stesso della CL (`clk_main_a0`); `rst` attivo alto.

| Gruppo | Segnali | Note |
| --- | --- | --- |
| Dalla macchina | `tx_v`, `tx_pronto`, `tx_a[7:0]`, `tx_lotto[15:0]`, `tx_corsa[15:0]`, `tx_k[31:0]`, `tx_riga[7:0]`, `tx_ultima`, `tx_d[511:0]` | gli stessi nomi di `fnx4_macchina.sv` r. 39-47. **Le righe di un lotto arrivano una dietro l'altra, senza righe di altri lotti in mezzo,** `tx_riga` da 0 |
| | `cr_v`, `cr_pronto`, `cr_a[7:0]`, `cr_lotto[15:0]` | un credito da ridare |
| Alla macchina | `rx_v`, **`rx_pronto`**, `rx_lotto`, `rx_corsa`, `rx_k`, `rx_riga`, `rx_ultima`, `rx_d` | le righe di un lotto arrivano in ordine; righe di lotti diversi si possono mescolare. `rx_pronto` in più: la v4 non lo ha e si lega a 1. **Può restare basso solo per un numero di cicli limitato, che non dipende dall'arrivo di altri lotti né dal motore:** il buffer è uno per tutti i mittenti, e fermarlo ferma tutti |
| | `cred_v`, `cred_lotto[15:0]` | sempre accettato |
| Registri | `c_req`, `c_we`, `c_addr[6:0]`, `c_wd[31:0]`, `c_rd[31:0]` | una richiesta per ciclo, risposta al ciclo dopo. La CL li mette dove vuole nell'OCL |
| Shell | AXI4 a 512 bit, nomi `m_aw…`, `m_w…`, `m_b…`, `m_ar…`, `m_r…` | si collegano a `cl_sh_pcim_*` / `sh_cl_pcim_*` |

**Registri** (32 bit; indirizzo in parole):

| `c_addr` | Registro |
| --- | --- |
| 0 | identità `0x464E5853` ("FNXS"), sola lettura |
| 1 | versione del formato (1), sola lettura |
| 2 | comando: bit 0 `acceso`. Da 0 a 1 fa ripartire tutto da `pos` 0. Vale solo da `fermo` |
| 3 | stato: bit 0 acceso; bit 1 `fermo` (niente in volo sul bus: solo da spento); bit 2 niente da mandare: righe, crediti e campanelli nuovi sono già stati dati al bus, cioè `AWVALID` si è alzato (quelli ripetuti non contano). Con un registro fra il modulo e la shell (`exchange_shell`) vuol dire "dati al registro": alla shell `AWVALID` può alzarsi un po' dopo. Nessuna regola di questo contratto ci si appoggia |
| 4 | errori (i bit scritti a 1 si spengono): 0 registro scritto da acceso (tranne 2, 4 e 7, che si possono sempre scrivere; 1 nel registro 2 da acceso non fa niente), o accensione prima di `fermo`: la scrittura si ignora; 1 `BRESP` diverso da 0; 2 `RRESP` diverso da 0; 3 riga o credito per un partecipante non attivo (buttati); 4 lotto uscito male dalla macchina (righe non in ordine o mescolate, o più di 255: **il lotto si butta tutto**, fino al primo `tx_ultima` compreso; di un lotto per sé stessa si buttano la riga sbagliata e quelle dopo); 5 campanello impossibile (`coda` o `letto` oltre l'anello: ignorato); 6 un partecipante che rilegge da 2-3 ms senza andare avanti (più del ritardo ammesso al §7) |
| 5 | bit 2-0 numero di questa FPGA; bit 11-8 A |
| 6 | sessione (16 bit) |
| 7 | bit 15-0 cicli fra uno sguardo ai campanelli e il prossimo (almeno 1; di partenza 48); bit 31-16 cicli che un credito aspetta un messaggio su cui salire (di partenza 64) |
| 8, 9 | indirizzo fisico della mia riga di campanelli, parte bassa e alta |
| 16-23 | contatori, dall'accensione: messaggi mandati, righe di lotto mandate, messaggi di soli crediti mandati, campanelli suonati, messaggi ricevuti buoni, righe di lotto ricevute, riletture, cicli con un messaggio pronto e senza posto nell'anello |
| 32 + 8p | partecipante p (0-7 le FPGA, 8 l'host): +0/+1 anello dove gli scrivo; +2/+3 anello dove lo leggo; +4/+5 la **sua** riga di campanelli (il mio posto lo sceglie il modulo); +6 bit 0 attivo |

**Regole del bus** (spec della shell r. 245-304 ed `AWS_Shell_ERRATA.md`, RIPORTATO), rispettate dal modulo:
- raffiche `INCR` da 64 B per battuta, mai oltre un confine di 4 KB; `WSTRB` tutto a 1 per le righe;
- **un campanello** è una battuta sola: `AWADDR` = riga dei campanelli + 8 × posto, cioè l'indirizzo vero del primo byte scritto (ERRATA r. 10; AWS fa così in `sde_wb.sv` r. 480 e 655), `AWLEN` = 0, `AWSIZE` = 6, `WSTRB` = 0xFF << (8 × posto);
- **mai due letture in volo con lo stesso `ARID`, e al più 32 in volo** (ERRATA): il modulo usa `ARID` 0-23 per le righe e 24-31 per i campanelli, e accetta le risposte in
  qualunque ordine, anche mescolate;
- `RREADY` e `BREADY` sempre alti: una lettura parte solo se il suo posto nel buffer c'è già. `WVALID` si alza pochi cicli dopo `AWVALID`, **senza aspettare `AWREADY`** (AXI4, IHI0022K A3.5.1: chi manda non può aspettarlo, chi riceve può aspettare `WVALID`): i dati sono già nel modulo. Questo vale alle porte `m_*` del modulo: con un registro per canale in mezzo (`exchange_shell`) il dato può arrivare alla shell prima del suo indirizzo, e AXI4 lo permette. Quindi il limite di 8 µs dipende solo dalla shell.

## 6. La strada B
Il formato non dice niente su come il core fa le righe. Per la strada B, che riceve a motore fermo:
- un lotto per coppia di FPGA con tutte le parole di un ciclo, in ordine fisso (quello di `voci`); `k` è il numero del ciclo, `corsa` 0 se non serve;
- raccoglie le righe nella sua memoria di uscita e manda un lotto solo quando è intero, una riga dietro l'altra: è quello che fa già `fnx4_raccolta`, che la B riusa. Mandare mentre calcola vuol dire più
  lotti per coppia (numeri diversi, stesso k), ognuno appena è completo;
- la FPGA riparte quando ha i lotti di k da tutte le altre. Un credito per ogni lotto scritto nei registri, con 2 posti per lotto **in una memoria di arrivo sua** (quella di
  `fnx4_consegna`): chi è avanti può mandare k + 1 prima che chi riceve abbia finito k;
- `rx_pronto` serve solo se la sua memoria di arrivo non prende una riga per ciclo. **Non serve ad aspettare il motore:** con i posti tenuti nel buffer del modulo la macchina si blocca (provato dal revisore del giro 1:
  300 corse su 300 con ritardi fino a 6.000 cicli, `gstack/01` M1), come dice ISA v4 §5.1 per una coda unica.

La strada A è lo stesso caso con tutti i valori mandati alla fine. **Con due cicli in volo (V = 2)** non cambia niente: k distingue le due raccolte.

## 7. Cosa non si sa della shell vera
Non scritto nei documenti di AWS e non provato (serve la F2): in che ordine un'altra FPGA vede due scritture della stessa FPGA; se 8 byte e 64 B allineati arrivano
interi; quanto dopo `BRESP` una scrittura si vede. Il contratto non ne dipende per i dati (regola 3), né per l'ordine fra due campanelli (si ripetono, §3). Ne dipende per due cose. La prima: dopo `BRESP` una scrittura si vede entro 1 ms
(conta per riaccendere e per liberare la memoria, regole 7 e 8, e per l'errore 6). La seconda: **gli 8 byte allineati di un campanello devono arrivare interi**. Se arrivassero a metà, un `letto` sbagliato potrebbe far riscrivere un posto non ancora letto. PCIe e i processori x86 trattano 8 byte allineati come un pezzo
solo (è la base di ogni coda fra scheda e processore), quindi è un'ipotesi piccola, ma resta un'ipotesi.

**Quanto vale il controllo.** Una riga vecchia dietro una testata nuova la ferma solo il CRC: a ogni controllo fallito resta 1 possibilità su 2^32 di prenderla per buona. Se le riletture sono poche non conta;
se fossero 1 lotto su 1.000 sul Rocket a 64 core sarebbe un valore sbagliato ogni 18 giorni circa (STIMATO). Quindi l'host scrive sempre il contatore delle riletture (registro 22) accanto al risultato.
