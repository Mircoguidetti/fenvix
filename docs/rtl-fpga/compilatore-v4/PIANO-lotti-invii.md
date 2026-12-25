# Compilatore v4, seconda parte, primo pezzo: lotti e ordine degli invii

**Che cosa fa.** Oggi il compilatore ordina il lavoro come se i valori per le altre FPGA potessero partire tutti all'ultimo ciclo. Con questo pezzo li fa partire presto, dice in quali gruppi viaggiano (i lotti) e in che ordine,
e sceglie fra i programmi quello con il **periodo** più corto, cioè calcolo più scambio che resta scoperto, non quello con il solo calcolo più corto.
**Serve a tutte e due le strade:** al core v4 e alla strada B (il core di oggi che manda mentre calcola). Quindi non aspetta la sintesi.
**Quanto vale:** sul Rocket a 64 core, con lo scambio più lento, il periodo scende da 6.269 a circa 5.645 cicli (−10 %, MISURATO dal revisore del giro 1 sui pezzi veri, un seme).
**Che cosa non fa:** `XRCV`, scadenze e formato v4. Quelli aspettano il risultato della sintesi (ordine del coordinatore, 23/12). **Superato il 24/12:** la sintesi è fatta e il core v4 è scelto; che cosa aspettano ora è in `PASSAGGIO.md` §2.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato, leggendo il codice e i risultati sul ramo:** quello che c'è già (§1); la regola del periodo (`ISA-v4.md` §5.4, `conti-d4/conti_d4.py`); i limiti della raccolta e dei lotti (`PROGETTO-core-v4.md` §2.1 e §2.3, `carica4.py`).
  Dai due revisori, sui pezzi veri: la regola 2 dà i periodi attesi e nessun rimedio dei registri parte.
- **NON verificato:** X, cioè quanto dura lo scambio. È STIMATO (trasporto) più quello che succede dentro la macchina: per il trasporto vero fra FPGA serve la quota AWS. Per questo è un parametro. I tre semi e tutte le FPGA di lr10 con X: li fa la misura del §5.

## 1. Cosa esiste già, e come si usa
| Pezzo | Dove | Si usa |
| --- | --- | --- |
| Calendario che sa far partire presto un `XSEND` (`coda` = L + X) | `quota-scambio/lista.cpp`, già usato dalla prima parte in `tempi.py` | così com'è: si cambia solo la coda data agli `XSEND` |
| Divisione in due passi, prima il lavoro urgente | prima parte, `dividi4.py` | così com'è: non dipende da X, quindi non si rifà |
| Passi di raccolta e di consegna, code degli `XSEND`, limiti | `core-v4/modello/carica4.py` | da fuori, nelle prove e nella misura |
| Periodi della strada B sul Rocket a 64 core | `quota-scambio/RISULTATI.md` §4 | è il termine di paragone: **non si rimisura** |

`quota-scambio/scambio.py` taglia i lotti contando le scadenze ma non il tempo sulla linea: qui serve il contrario, quindi il calcolo dei tagli è nuovo. Cercato anche in `divisione-urgenti/`, `fase3a/`, `scambio-pcim/`, `runtime-host/` e nel `git log`.

## 2. Le regole
1. **X.** Opzione `--exchange X`, in cicli: quanto passa fra l'arrivo dell'ultimo `XSEND` (emissione + L) e il momento in cui l'altra FPGA può cominciare il Vcycle dopo: raccolta, trasporto e consegna. Se si dà anche il costo per riga (regola 5), X si dà **senza il tempo in cui chi manda scrive le righe**: se no si conta due volte.
   Di serie 0: **tutto uguale a oggi, istruzione per istruzione**: con X = 0 si sceglie sempre come oggi, qualunque siano costo e K, e i nomi dei file restano quelli di oggi (per l'ISA v4 X vale almeno 1: con 0 il file dei lotti descrive il programma di oggi).
2. **Tempi.** Un `XSEND` conta come se finisse L + X cicli dopo la sua emissione. Il resto non cambia. Vale anche nei giri dei rimedi dei registri e nello spostamento di alberi.
3. **Periodo** di una FPGA: il più grande fra VCPL e `arrivo + X`, dove `arrivo` è la fine dell'ultimo lotto (regola 5) + L. Una FPGA che non manda niente ha periodo VCPL. Il periodo della macchina è il più grande fra le FPGA: vale se partono tutte insieme, ed è il numero su cui si sceglie.
   Il rapporto scrive anche il periodo di quando ognuna riparte appena ha i suoi lotti (strada B, `SCAMBIO.md` §6): la media più alta fra i giri di FPGA che si aspettano, con l'arco da o a g che pesa la fine dell'ultimo lotto di quella coppia + L + X e quello da una FPGA a sé stessa il suo VCPL. Non è mai più lungo dell'altro. Non conta la linea ancora occupata dal Vcycle prima: sui chip veri non succede (235 cicli di righe contro un VCPL di 3.842).
   VCPL e periodo restano due numeri separati: il VCPL scritto nel programma è quello del calcolo, ed è con quello che gira la macchina di oggi. Con X > 0 può essere più lungo di prima (Rocket, X 2.666: quello della macchina passa da 3.603 a 3.882, sulla FPGA 0): è il prezzo di far partire presto gli invii, e su una macchina che non manda mentre calcola si compila con X = 0.
4. **Scelta.** Per ogni divisione (seme, uno o due passi) i candidati sono due: il calendario con la coda della regola 2 e **quello di oggi** (X = 0). Con X piccolo il primo può essere peggiore (FPGA 7 del Rocket, X 300: 3.535 contro 3.386, MISURATO dai revisori). Costa 3-8 secondi per candidato. Per ogni FPGA vince il periodo più corto;
   a parità l'ordine di oggi (VCPL, ultimo `XSEND`, due passi, seme), poi il calendario di oggi. Se il calendario di oggi non sta perché un core è troppo pieno, si riprova con le memorie sistemate in un altro modo (prima parte, §3.4) anche quando quello con X ci sta: se no il programma di oggi non sarebbe fra i candidati.
   **Con `--sposta`** si fanno due strade intere: quella con X, dove lo spostamento lavora sulla FPGA con il periodo più lungo, guarda il periodo e rifà i tempi con la coda del candidato da cui parte; e quella di oggi, scelta e spostamento con X = 0. Si tiene il programma con il periodo della macchina più corto, a parità quello di oggi. Senza,
   il programma con X può uscire più lungo (6 circuiti su 529 e 1 su 434, contati dai revisori). `sposta.py` decide sul campo `vcpl`: gli si passa il periodo sotto quel nome, e il candidato tiene i due numeri separati. Con X > 0 i file dei candidati hanno nel nome anche la coda usata e la strada: se no due candidati della stessa divisione si coprono.
5. **Lotti.** Ogni parola mandata sta in un solo lotto per ogni FPGA che la riceve. Al più K lotti per coppia di FPGA (`--batches K`, di serie 2, deciso dalla misura del §5, al più 7: 7 × 7 = 49 lotti di stato più 9 di fermata e 1 di uscite stanno nei 64 per verso del core v4).
   - **La linea è una per FPGA che manda** (`SCAMBIO.md` §5): i lotti di tutte le coppie passano uno dietro l'altro. Un lotto occupa la linea per una riga di testata più una riga ogni 32 parole, ognuna `--row-cost` cicli (di serie 0; decimale, al più 9 cifre dopo la virgola e 1.000 cicli, ma i conti si fanno con frazioni esatte, se no i pareggi dipendono dall'arrotondamento).
   - Si tagliano **tutte le coppie negli stessi istanti**: i tagli sono al più K − 1 cicli T1 < T2 < …, e il lotto i di ogni coppia prende le sue parole emesse fra T(i−1) e T(i). I lotti dello stesso gruppo vanno in fila per numero di FPGA che riceve.
     `fine(i) = max(fine(i − 1), ultimo XSEND del gruppo i) + righe del gruppo i · costo`. Si scelgono i tagli con la fine più bassa; a parità, meno lotti. Con costo 0 esce un lotto per coppia. Un lotto non supera 255 righe (8.160 parole) se con K lotti se ne può fare a meno; con costo 0 si taglia solo per questo, all'ultimo ciclo possibile: i gruppi sono i meno possibili, i lotti non sempre. Si cerca la fine più bassa anche quando il periodo di quella FPGA lo decide il VCPL: chi riceve può partire prima, e conta nel periodo di quando ognuna riparte appena può.
   - **Perché serve:** con un lotto solo tutte le parole aspettano l'ultima. Sulla FPGA 3 del Rocket la scrittura occupa la linea 157-235 cicli (8.960 B a 14,31 GB/s, e una volta e mezza; STIMATO). La lettura di chi riceve (altri 105-168) è di un'altra FPGA e resta dentro X. Nel caso pesante (X 2.431 più 235 cicli di righe) il periodo è 5.645 con un lotto, 5.459 con due, 5.435 con tre (contato da due revisori, seme 3).
   - Quanto manca al meglio si vede senza cercarlo: nessun taglio può finire prima dell'ultimo `XSEND` più due righe. Il rapporto scrive la distanza.
6. **Ordine delle voci.** Dentro un lotto le voci stanno nell'ordine di emissione dei loro `XSEND`; a parità di ciclo per numero di core. Senza, la raccolta può passare 4.096 passi (`PROGETTO-core-v4.md` §2.1 punto 5).
7. **Uscita.** `NOME.batches.json`: X, costo, K, i due periodi, e `lotti` con i nomi di `ISA-v4.md` §8 (`tipo`, `da`, `a`, `voci` con `casella`, `stato`, `posti`). I `posti` sono quelli del programma di oggi: [core, registro]. **Senza `scadenza`:** la mette `XRCV`, che rivedrà anche i tagli (con le scadenze quelli in ordine di emissione
   non sono sempre i migliori). Il programma `.fnxp` non cambia formato, quindi caricatore, modello e core di oggi non se ne accorgono. Con F = 1, o senza parole da mandare, la lista è vuota. `togli_vecchi` toglie anche questo file all'inizio, e lo si scrive solo dopo il controllo: se la compilazione si ferma non resta quello di prima.
8. **Controllo del programma finito**, scritto a parte (`check_batches.py`) e fatto a ogni compilazione, come quello della prima parte. Legge le istruzioni finite, non il calendario: ogni destinazione degli `scambi` sta in un lotto solo, da e verso le FPGA giuste, con la parola giusta; niente di più; ordine uguale a quello di emissione;
   al più K lotti per coppia; al più 255 righe per lotto e 1.024 righe per verso contando Q = 2 copie; i due periodi rifatti dalle istruzioni; passi di raccolta al più 4.096 e al più il periodo **della macchina** (non quello della singola FPGA: fermerebbe programmi giusti); coda di un core al più 512. Un errore ferma la compilazione, anche con X = 0. I limiti del solo core v4 (righe, passi, code) **avvisano e basta** con X = 0, perché il programma di oggi non li ha. Con X > 0, se il programma scelto supera solo questi limiti, prima di rifiutare si prova quello che uscirebbe con X = 0.

## 3. Il codice (in inglese)
| File | Cosa |
| --- | --- |
| `batches.py`, nuovo | tagli, ordine, periodi, uscita |
| `check_batches.py`, nuovo | il controllo del §2.8 |
| `test_batches.py`, nuovo | le prove del §4 e i guasti |
| `measure_exchange.py`, nuovo | la misura del §5: riparte dalle divisioni salvate e scrive altrove (`compila4.py` cancellerebbe quei file) |
| `tempi.py`, `registri4.py`, `compila4.py` | la coda degli `XSEND`, il periodo, le opzioni: poche righe |
| `coverage_check.py`, `golden.py` | i moduli nuovi nell'elenco, un secondo file di regole (`rules_batches.txt`, legato al §2 di questo piano), guasti ed errori cercati anche nei file nuovi |

Le prove nascono **insieme** al codice: ogni regola del §2 ha un guasto prima della prima revisione. È la lezione dei sette giri della prima parte.

## 4. Prove
| # | Prova | Passa se |
| --- | --- | --- |
| L1 | X = 0 contro la prima parte | in tutti i casi fissati della prima parte (542 quando si è scritto il piano, 563 oggi) l'impronta del programma e quella delle risposte sono uguali; quella di rapporto e file è uguale dopo aver tolto un elenco **scritto** di cose nuove (il file dei lotti, i campi delle opzioni e dei periodi). `golden.txt` non si riscrive prima di averlo visto. Una parte dei casi si rifà con X = 0 e **costo e K a caso**: stessa impronta del programma |
| L2 | 1.000 circuiti a caso, F 2-8, **R e Rn piccoli e a caso** (se no i rimedi non partono), eseguiti sul modello v2; metà con X fra 0 e il VCPL del circuito (se X è molto più lungo l'ordine non cambia più), metà fino a 3.000 | uguali all'interprete a ogni ciclo; il controllo del §2.8 dice 0 errori; si scrive in quanti il calendario è diverso da quello di X = 0 e in quanti è partito un rimedio con X > 0: nessuno dei due può essere zero. Una parte passa da `compila_su_disco`, con `--sposta` |
| L3 | Gli stessi, ricostruendo gli scambi **solo dai lotti** | stesse destinazioni degli `scambi` del programma |
| L4 | Tagli contro **tutti** i tagli possibili negli stessi istanti (1-3 coppie, al più 10 istanti, in due casi su 40 da 20 a 40; K 1-7, costo a caso) | stessa fine e stesso numero di lotti (con costo 0: di gruppi, e i tagli più tardi possibili). In più, contro tutti i tagli diversi da coppia a coppia: si scrive quanto si perde |
| L5 | Periodo della macchina (FPGA che partono insieme) contro quello del programma compilato con X = 0, sugli stessi circuiti e X | mai più lungo, con e senza `--sposta`, con K da 1 a 7 e costo a caso, e con F = 1. Dell'altro periodo, che non è quello su cui si sceglie, si scrive in quanti casi cresce e di quanto |
| L6 | Raccolta: `_raccolta` del caricatore v4 sui lotti veri | stessi passi e stesse code del controllo; mai oltre i limiti |
| L7 | Il periodo di chi riparte appena può, contro una simulazione: la più alta fra le crescite del tempo di ogni singola FPGA in 840 Vcycle, dopo i primi 200 (840 è multiplo di ogni giro da 1 a 8 FPGA), con gli stessi archi della regola 3 | uguale |
| L8 | Guasti messi apposta, almeno uno per regola; `coverage_check.py` sui file nuovi | tutti presi; ogni istruzione cambiata a macchina è vista o ha il motivo scritto |

## 5. La misura
Rocket a 64 core (caso a0 di A2) e lr10, 8 FPGA, 3 semi, dalle divisioni già fatte nella prima parte.

| Chip | X con i dati dentro (costo 0, un lotto) | X senza i dati, più costo per riga |
| --- | --- | --- |
| Rocket | 1.700 e 2.666 (`quota-scambio/RISULTATI.md`) | 1.543 e 2.431: tolti i 157 e 235 cicli di scrittura della FPGA più carica (`conti_d4.py`, `RIGHE`, prima parte; 250 MHz, STIMATI). Costo per riga = 157 e 235 diviso le righe che quella FPGA manda con un lotto per coppia, testate comprese |
| lr10 | 1.378 e 2.288: trasporto 2,74 e 6,38 µs a 250 MHz più 693 dentro la macchina (`conti-d4/lr10_vero.py`; quelli di `conti_d4.py` per lr10 sono superati) | stesso costo per riga del Rocket, togliendo da X la scrittura della FPGA di lr10 più carica |

Si scrive: VCPL, ultimo `XSEND` e i due periodi prima e dopo; K 1, 2, 3 e 6; passi di raccolta. X contiene già la consegna, come in `quota-scambio`.
La strada B vera ha in più che la consegna si fa a motore fermo. La misura scrive accanto anche quel numero, con la forma di `conti_d4.py` (funzione `b`) ma FPGA per FPGA: 4 + il più grande fra VCPL + passi di consegna + 28 e ultimo `XSEND` + L + X, con un lotto per coppia, e il più alto fra le FPGA. I passi si contano con `_consegna` di `carica4.py` sui lotti appena fatti:
quelli già misurati (378 e 147) sono di programmi con le voci in un altro ordine e non valgono qui (un revisore ne ha contati 580-1.090 sul Rocket). Se a decidere è la consegna, la misura lo dice: l'ordine delle voci che aiuta chi riceve è lavoro di `XRCV` o della strada B, non di questo pezzo. È un conto della misura, non un'opzione del compilatore.
- **Regola:** sul Rocket, con un lotto per coppia e costo 0, il periodo deve stare al più l'1 % sopra i 5.643 (X 2.666) e 4.677 cicli (X 1.700) con le FPGA che partono insieme, e sopra 5.080 e 4.114 se ognuna parte appena può (`quota-scambio/RISULTATI.md` §4, a0). Era il 5 %: l'abbiamo stretta perché i revisori del piano, con un seme e un prototipo loro, hanno già trovato 5.645 e 4.679, e 5.050-5.060 e 4.084. Quindi qui non è una scommessa, è il controllo che il codice vero dia gli stessi numeri. **Se è più alto** si guarda la FPGA peggiore, e il piano B è
  il calendario di quella misura.
- **K di serie:** il più piccolo che sta entro l'1 % del periodo della macchina migliore, su tutti e due i chip e con tutte le X con il costo per riga (sul Rocket, FPGA 3, un seme, basta già 2).

**Dove gira:** su questa macchina. Rifare un candidato dura 3-4 s sul Rocket e 6-8 s su lr10 (MISURATO dal revisore): in tutto meno di mezz'ora. I pezzi sono già qui e non sono nel repo (stanno in `/tmp/v4`; se si perdono si rifanno in circa 80 minuti, tempi della prima parte). Sono cicli e conteggi: non dipendono dalla macchina. L2 e L8 girano qui come le prove della prima parte.

## 6. Stima (giorni da senior, STIMATO)
Tempi, periodo e scelta 0,5; lotti, ordine e uscita 0,75; controllo a parte 0,5; prove e guasti 0,5; allargare `coverage_check.py` 0,25; misura 0,25; revisioni 0,75. **Totale 3,5 g, 0 €.**
**Piano B:** se la coda degli `XSEND` fa uscire i registri di rete dai 256, il rimedio (a) della prima parte li ritarda già; se non basta resta il candidato con il calendario di oggi (§2.4), che ci sta.

## 7. Dopo: quello che manca di O8
Contato sul ramo. O8 = memorie solo in 1 core su N.
| Pezzo | Stato |
| --- | --- |
| Compilatore: memorie nei core giusti, sempre gli stessi, con il controllo | **fatto** nella prima parte (N parametro, N 4 misurato su Rocket e lr10) |
| Core v4 senza memoria in alcuni core, e collegato alla shell | **fatto** (`SENZA_MEM` in `core-v4/rtl/fnx4_macchina.sv`, `MEM_MASK` in `core-v4-shell/rtl/fnx4_per_cl.sv`), con le sue prove |
| Rifiuto di un programma che usa una memoria che il core costruito non ha | **fatto** (`carica4.py`, `controlla_misure`) |
| La maschera per la sintesi | **manca**: oggi `MEM_MASK` è tutta a 1 (memoria in tutti i core) e nessuno le dà quella di N = 4. Si fa un programmino che la stampa da `dividi4.posti_memoria`, la stessa funzione del compilatore, e una prova che la confronta con `controlla_misure`. Metterla nei comandi della sintesi tocca a chi ha la CL: si passa al coordinatore |

Restano circa 0,5 g (STIMATO) dei 2,5-3 previsti.

## 8. Revisione
| Giro | gstack `plan-eng-review` | Revisore esterno | Dopo |
| --- | --- | --- | --- |
| 1 | 0 / 2 / 7 / 5 NON PULITO (`gstack/21`) | 0 / 2 / 3 / 4 NON PULITO (`gstack/21b`) | X di lr10 presi dal file giusto; una linea per FPGA e non per coppia, con testata e righe; dati contati una volta sola; il calendario di oggi resta un candidato; K al più 7; scadenze tolte da questo pezzo; consegna della strada B; righe per lotto e per verso; `coverage_check.py` nella stima; O8: quello che manca è la maschera per la sintesi |
| 2 | 0 / 0 / 3 / 2 NON PULITO (`gstack/22`) | 0 / 0 / 3 / 4 NON PULITO (`gstack/22b`) | costo della linea: solo la scrittura di chi manda; con `--sposta` si fa anche la strada di oggi; L1 divisa fra programma e resto, L7 con la crescita; la consegna della B cresce con i lotti; periodo di una FPGA che non manda; soglia del §5 stretta all'1 % |
| 3 | 0 / 0 / 3 / 3 NON PULITO (`gstack/23`) | 0 / 0 / 4 / 4 NON PULITO (`gstack/23b`) | tolta l'opzione della consegna a motore fermo, da cui venivano quasi tutti i rilievi dei giri 2 e 3: per la strada B basta un conto nella misura. Numeri dei lotti sul Rocket rifatti; L5 dice quale periodo; L7 guarda ogni FPGA; L2 con registri piccoli; frazioni esatte; nomi dei file dei candidati |
| 4 | 0 / 0 / 0 / 2 PULITO (`gstack/24`) | 0 / 0 / 1 / 6 NON PULITO (`gstack/24b`) | il medio è nella misura e non nel compilatore: i passi di consegna della strada B si contano sui lotti fatti qui. Bassi: con X = 0 si sceglie sempre come oggi e i nomi non cambiano; il VCPL con X > 0 può crescere, detto; secondi per candidato; perché si accettano lotti in più |
| 5 | 0 / 0 / 0 / 3 **PULITO** (`gstack/25`) | 0 / 0 / 0 / 6 **PULITO** (`gstack/25b`) | solo bassi, corretti: il piano è chiuso. FPGA giusta nel numero del VCPL; il file dei lotti vecchio si toglie; L1 anche con costo e K a caso; di quale periodo parla il limite della raccolta |
