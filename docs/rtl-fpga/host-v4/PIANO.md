# Piano H1: il programma host per il core v4 (24/12/2026)

Lavoro H1; incarico, trappole e prove di chiusura in `docs/rtl-fpga/lavori-lanciabili/CONTROLLO-24-12-e2.md` §3. Aggiorna il disegno `runtime-host/DOPO-parte-v4.md` allo scambio vero.
Codice, in inglese: `lab/rtl-fpga/host-v4/`. Costo 0 €, nessun server acceso, nessuna sintesi. File degli altri letti al commit b1b6b9a1, mai cambiati. Le scelte sono "decise da Claude, da rivedere".

**Che cosa si fa:** il programma in C che carica un chip compilato nelle FPGA, lo fa correre con gli ingressi del banco, riceve le uscite e fa ripartire tutto dopo un errore.
**Che cosa non si fa:** memorie riempite da file, stampe, fine del test, accendere AWS, reset del clock (E3; solo se la prova 8 lo trova sul ramo).

Parole: **nucleo** è la libreria già fatta in `runtime-host/` (nomi, fotografie, banco); **CL** è la parte nostra dentro la FPGA; **lotto** è un gruppo di parole che viaggia insieme; **credito** è il permesso di mandare un'altra copia di un lotto; **cassetta** è la memoria del core dove arrivano i valori da fuori; **guasto** è un errore messo apposta per vedere se le prove lo trovano.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato leggendo il codice:** `fnx_backend.h`, `run.c` e `state.c` del nucleo; `carica4.py`, `modello_v4.py`, `motore4.cpp`; `fnx4_macchina.sv`, `fnx4_cl.sv`, `fnx_cl_f2.sv`; `fnxs_host.h`, `exchange_platform.c`, `fnx_host.c`; i banchi `real_cores.cpp`, `cl_cores.py`, `cl_patches.py`, `piattaforma_cl.cpp`; ISA v4 §2.6, §5, §6; `SCAMBIO.md` §1-7; `cl-v4-exchange/RISULTATI.md` §3.
- **NON verificabile gratis:** la shell vera (tempi, ordine fra scritture e letture dei registri), la F2.
- **Che cosa è già provato** del codice lo dicono i rapporti in `gstack/` (dal 03 in poi) e, alla fine, `RISULTATI.md`: qui non si copia.
- **Corsa sul modello, primo giro** (`gstack/04-*`, `04b-*`): 0 critici, 1 alto, 6 medi e 2 bassi in due rapporti, tutti con prova. L'alto: una maschera su un programma senza lotto di fermata veniva accettata. Corretti nel codice, nelle prove e qui (§3, §4.1, §4.6).
- **Caricatore** (`gstack/03-*`, `03b-*`): pulito in tutti e due, 0 critici e 0 alti; 1 medio (la prova non vedeva 7 guasti) e i bassi corretti. Le correzioni le rilegge il revisore del pezzo dopo.
- **Secondo giro** (`gstack/02-*`, `02b-*`), revisori nuovi: **pulito in tutti e due**, 0 critici, 0 alti, 1 medio (lo stesso in tutti e due), 7 bassi. Hanno scritto la corsa del §4 alla lettera e l'hanno fatta girare sui core e sullo scambio veri in Verilator: più di 2.500 corse uguali al modello, 0 blocchi. Il medio e i bassi sono corretti qui sotto; le correzioni le rilegge il revisore del primo pezzo di codice.
- **Primo giro** (`gstack/01-*`, `01b-*`): 0 critici, 2 alti, 6 medi, 11 bassi in due rapporti, tutti con prova; corretti qui sotto. I due alti erano nella corsa (§4): la fine non aspettava le uscite in viaggio, e un ciclo si poteva consegnare prima di averne chiesto gli ingressi.

## 1. I pezzi
```
banco di prova ─► nucleo (runtime-host, non cambia) ─► fnx_backend ─► image.c + places.c + run.c ─► fnx_port ─┬─► cl.c ─► CL vera (OCL, DMA, anelli)
                                                                     (questo lavoro)                          └─► model.cpp ─► modello C++ (solo prove)
```
| File | Che cosa fa |
| --- | --- |
| `include/fnx_v4.h` | come si usa: aprire la CL, avere il `fnx_backend` per `fnxrt_open`, chiudere |
| `include/fnx_port.h` | la porta: le sole cose che `run.c` e il caricatore chiedono alla macchina |
| `include/fnx_v4_map.h` | la mappa dei registri della v4, tutta qui. `fnx_cl_mappa.h` della fase 3 non si tocca e non si include |
| `src/isa.c` + `src/isa_table.h` | decodifica delle istruzioni; la tabella la scrive `make_isa_table.py` da `isa-v4.csv`, e una prova dice se è vecchia |
| `src/check.c` | i controlli di `modello_v4.Programma` per V = 1 |
| `src/image.c` | le tabelle di `carica4.py` e le scritture del caricamento |
| `src/places.c` | posti alternati: registro fisico, posti nelle cassette, uscite che arrivano |
| `src/run.c` | corsa, lotti, crediti, tempo massimo |
| `src/cl.c` | la porta verso la CL vera: OCL, DMA, scambio, `reset` |
| `src/aws.c` | le poche chiamate di sistema: BAR0 con l'SDK di AWS, `/dev/xdma*`, orologio (vedi §5) |
| `machines/model.cpp`, `machines/cl.cpp` | le due macchine di prova |
| `tests/` | prove, guasti |

**Il nucleo non cambia.** Se servisse un cambio, si consegna pronto e non si applica.

## 2. La porta, aggiornata allo scambio vero
Il disegno aveva nove funzioni. Con `SCAMBIO.md` diventano queste (tutte tornano 0 o un errore con il testo):

| Funzione | Nella CL vera |
| --- | --- |
| `write`, `read`: n parole da 64 bit in fila | un registro 0-15 della macchina con l'OCL, tutto il resto con il DMA, anche una parola sola, al più 8 KB per chiamata e mai a cavallo di due spazi: solo così si conta se sono arrivate (§5) |
| `send`: un lotto; dice "partito" o "non c'è posto" | `fnxs_send` |
| `receive`: un lotto, se c'è | `fnxs_receive` |
| `give_back`, `take_credit`: crediti, per numero di lotto | `fnxs_give_back`, `fnxs_take_credit` |
| `flush`: **nuova.** Fa partire i crediti che nessun lotto ha portato | `fnxs_flush`, a ogni giro |
| `check`: **nuova.** Gli errori del trasporto | 0x08 della CL, registro 4 dello scambio, `error` e `register_errors` dell'host |
| `reset`: macchine e trasporto insieme | la sequenza del §5 |
| `now`, `relax`: orologio e attesa | `CLOCK_MONOTONIC`; uno solo per tutte le FPGA |

Le misure (core, posti, lotti, corsie) **si leggono dai registri 18-20 e dalla memoria di ogni core** quando si apre il programma, e sono i limiti con cui si fanno le tabelle. Così K1 ed E3 non obbligano a cambiare niente. **Le misure del core che nessun registro dice** stanno in un posto solo, nella mappa: R = 2.048, Rn = 256, Q al più 4, 64 lotti e 255 righe per lotto, Vcycle al più 65.535, 4 cicli di margine della coda degli `XSEND`, 4 cicli per aprire un lotto, 32 parole per riga. La prova 6 le guarda sul circuito.

## 3. Il caricatore
- **Controlli:** gli stessi di `modello_v4.Programma` per la parte che il nucleo non fa già. Programma sbagliato = `EPROGRAM`; programma giusto ma non per questo core (`NonAdatto`) = `EUNSUITABLE`. In più, come chiede il disegno: padrone, copie e cassette devono partire uguali. sha256 e chiavi ripetute li controlla già il nucleo.
- **Avvisi:** quelli di `carica4.py` (un ingresso che nessun core usa, pause di continuo) escono da `warnings`, e la prova 1 li confronta.
- **Tabelle:** agenda, raccolta e consegna con le stesse scelte di `carica4.py`, passo per passo. Il confronto è bit per bit.
- **Ordine del caricamento:** (1) se è la prima volta, **se il programma è un altro**, o se l'ultima azione è finita male: `reset`. Con un altro programma serve sempre: dopo un programma che non manda lotti il core tiene un conto (`rel`, `fnx4_raccolta.sv`) che farebbe partire la raccolta di quello nuovo mentre lo si carica (MISURATO dal revisore, `gstack/04b` M1); (2) se no si svuota: si prendono e rendono i lotti, e si aspetta che le copie in viaggio siano 0 nel conto dell'host e in quello di ogni FPGA (zona 5), con il tempo massimo del §4; se scade, `reset`; (3) si rileggono le misure: devono essere quelle dell'apertura; (4) si scrive tutto; (5) si rileggono gli errori della macchina e del trasporto. Se non sono 0 si riparte dal punto 1, **al più 3 volte**, poi errore. Dopo un `reset` gli errori letti prima finiscono nel testo, se poi va male.
- **Parole arrivate:** dopo ogni scrittura con il DMA il contatore 0x0C deve essere salito di tante parole quante ne sono partite.
- **La regola dell'host reattivo** (ISA §5.5) con V = 1 vale sempre: i controlli statici vogliono già ogni `XSEND` finito entro il periodo. Quindi niente corse da N = 1; una prova conta che sia vero su tutti i programmi.

## 4. La corsa
"Ogni FPGA" qui vuol dire ogni FPGA **del programma**: una aperta in più resta a j = 0.
1. **Partenza:** una maschera diversa da 0 in un programma senza lotto di fermata è un errore (ISA §2.6), perché la corsa non si fermerebbe mai. N, maschera e modo in ogni FPGA, poi l'avvio con il numero di corsa. Gli ingressi fermi si scrivono prima, nelle due copie di ogni posto.
2. **A ogni giro:** (a) si svuotano gli anelli di tutte le FPGA e si prendono i crediti; (b) si consegnano i cicli completi, in ordine; (c) si mandano i gruppi finché ogni lotto ha meno di Q copie in viaggio e c'è posto; un gruppo partito a metà si finisce prima di chiedere il dopo; (d) `flush`. Un gruppo si chiede solo se il suo ciclo è **meno di 64 oltre l'ultimo consegnato**: senza lotti di ingresso niente altro lo fermerebbe. Con il banco reattivo il gruppo k si chiede solo dopo avere consegnato k − 1; con gli ingressi fermi non se ne chiede nessuno.
3. **Un ciclo si consegna** quando sono arrivati tutti i suoi lotti per l'host **e, se gli ingressi non sono fermi, il suo gruppo è già stato chiesto al banco**: un'uscita può partire prima che la FPGA legga gli ingressi di quel ciclo. Se il programma non manda niente all'host, il ciclo è completo quando il j di tutte le FPGA l'ha passato.
   **Il credito torna all'arrivo**, se il ciclo è meno di 16 oltre l'ultimo consegnato; se no aspetta che lo diventi. Così l'host ha bisogno al più di 16 + Q posti per lotto, e una FPGA avanti non resta ferma per una indietro. Tenerlo fino al ciclo completo, come diceva il disegno, costa: +29 % con Q = 2 e periodo di 1.000 cicli (MISURATO dal revisore, `gstack/01` §4). Non blocca: chi aspetta quel credito è almeno 16 cicli avanti a chi manca, che non aspetta niente da lui (ISA §5.4).
4. **Fine:** l'host sa qual è l'ultimo ciclo (N, o la parola della fermata in AND con la maschera). La corsa è finita quando **tutti i cicli sono consegnati**, il j di ogni FPGA è quello **e poi**, letto dopo, il suo stato è fermo. Le FPGA si fermano anche con uscite ancora in viaggio; e guardare solo lo stato non basta, perché un avvio non ancora arrivato sembra una corsa finita. Poi gli errori della macchina e del trasporto devono essere 0.
5. **Niente di vecchio:** finita una corsa, tutto quello che andava all'host è arrivato. Quindi un lotto con un altro numero di corsa, un ciclo fuori dai 16 + Q aperti, un doppione, un credito di troppo sono **errori**, non cose da buttare. È anche quello che fa vedere un `reset` fatto male.
6. **Tempo massimo:** scatta se per `wait_ns` non arriva un lotto né un credito **e** in nessuna FPGA cambiano stato, j o ciclo t. Il tempo passato nelle funzioni del banco non conta. Il testo dell'errore dice stato, j, t ed errori di ogni FPGA. I registri si guardano quando niente si muove da 10 volte `poll_ns`, o subito quando i cicli sono tutti consegnati o il programma non manda niente all'host; e mai più spesso di ogni `poll_ns`. Una lettura costa circa 1 µs (STIMATO), e con 8 FPGA guardarli al primo silenzio allungava la corsa fino al 90 % a flusso e al 159 % reattiva (SIMULATO dal revisore, `gstack/04` M1). Scaduto il tempo si aspetta di nuovo tutto il tempo, e solo alla seconda volta è un errore (quindi dopo due volte `wait_ns`): può essere stato fermo il processo dell'host, e quello che è arrivato intanto è negli anelli.
7. **Riletture:** la somma dei contatori delle riletture (registro 22 di ogni FPGA e quello dell'host) si legge prima di ogni `reset` (non di quello dell'apertura: lì c'è il conto di chi c'era prima) e alla chiusura, e chi usa il programma la può chiedere: `SCAMBIO.md` §7 la vuole accanto a ogni risultato.
8. **Conti:** cicli a 64 bit nell'host, i 32 bassi nella macchina; numero di corsa a 16 bit, sempre avanti, scritto anche da caricamento e ripristino.

## 5. La CL vera (`cl.c`)
**Apertura:** `xs_open` per primo, prima di prendere altra memoria (blocca in RAM tutto quello che il programma ha). Per questo la CL si apre prima di `fnxrt_open`. Poi identità, versione e il `reset` intero: un programma appena partito non sa che cosa ha lasciato quello di prima.

**La FPGA numero i** è lo slot `slot[i]` di `xs_open`, per i registri, per il DMA e per lo scambio: `xs_open` salta gli slot vuoti o senza scambio, `piattaforma_vera.c` no, e insieme caricherebbero una scheda e ne accenderebbero un'altra. Il DMA ha un numero suo, `/dev/xdma<N>_*`, che **non è sempre lo slot** (`XDMA_Install.md` di AWS, r. 89): lo dice `fpga_pci_get_dma_device_num` dell'SDK. Nel banco i due numeri sono diversi apposta. La lunghezza degli anelli (A, 9-11) la sceglie chi apre; di suo 11.

**`reset`, nell'ordine di E2:**
1. `fnxs_turn_off`: scambio spento e `fermo` da tutte;
2. in ogni FPGA 1 in 0x30 e riletto, poi 0 e riletto;
3. in ogni FPGA si legge 0x08 e si segna, si scrive 0x1F, si rilegge 0. Gli errori non si spengono mai da soli;
4. 1 ms, poi `fnxs_turn_on`, che azzera gli anelli e dà una sessione nuova. `register_errors` dell'host non torna mai a 0: da qui in poi si guarda se cresce;
5. il caricamento lo fa chi chiama (§3).

**Accessi che la CL non risponde in tempo.** La shell li chiude da sola e nessuno lo dice: una scrittura è buttata, una lettura torna tutta a 1 (specifica della shell di AWS, r. 239; `How_To_Detect_Shell_Timeout.md`). Visto da tutti e due i revisori del giro 2 (`gstack/06-*`, `06b-*`). Quindi:
- un registro scritto si rilegge, al più 8 volte (se una lettura può superare una scrittura AWS non lo scrive). Non l'avvio: se si perde, la corsa non si muove e scatta il tempo massimo;
- le parole dei core vanno tutte con il DMA, e si guarda che 0x0C sia salito di tante quante ne sono partite. Costa una chiamata al driver per ogni deposito piccolo e per ogni ingresso fermo;
- i registri dello scambio li scrive `fnxs_host.h`, che non li rilegge: la scrittura passa da `cl.c`, che rilegge, e **non accende lo scambio** se uno è sbagliato. Con un indirizzo perso la FPGA scriverebbe a caso nella memoria del computer;
- **le letture si credono in un punto solo**: un registro tutto a 1 non si crede mai, nemmeno se torna uguale molte volte: si rilegge al più 8 volte e poi è un errore ("load its AFI again"). Un registro della macchina che vale davvero 32 bit a 1 si legge con il DMA, che lo dà con 32 zeri sopra; 64 bit a 1 nei core non esistono, quindi sono un errore. Se il blocco farebbe finire il conto 0x0C proprio su tutti 1 (una volta ogni 2^32 parole), parte anche una parola innocua in più, uno 0 nel registro degli errori, che lo scavalca. Resta un caso: se il conto è **già** a tutti 1 quando il programma apre la scheda, il caricamento dà l'errore anche se la scheda è sana, e ricaricare l'AFI lo toglie. Può lasciarlo così solo un programma che non è questo, o un blocco andato perso in parte. Il conto delle riletture, se una scheda non ha risposto, è "non si sa" fino alla chiusura, non un numero più basso. La sessione letta da `fnxs_turn_on` resta fuori: se è persa, la sessione nuova è 1, e gli anelli sono già azzerati con lo scambio fermo;
- durante un DMA i segnali aspettano: se ne arriva uno, il driver ferma il motore a metà e dice ETIMEDOUT (`libxdma.c`).

**L'orologio dei core (E3, sul ramo comune dal 25/12/2026).** Il ponte e i core hanno un orologio loro, diverso da quello delle porte (`contratti/CL.md` §2). Il circuito non chiede all'host di togliere un reset, ma chiede queste cose:
- quando si apre, si legge 0x34 finché l'orologio c'è, al più 1 ms. Se due FPGA dicono frequenze diverse è un errore: non hanno la stessa immagine;
- dopo ogni lettura con il DMA si legge 0x34. Dopo una scrittura si legge già il conto 0x0C, che sta dalla parte dei core;
- senza orologio il ponte risponde `0xBAADC1DF` a ogni registro. Un registro che dà quel numero si crede solo se 0x34 dice che l'orologio c'è;
- se si è perso, l'errore dice quale FPGA è e di ricaricare la sua immagine. Lo scambio ha l'orologio delle porte, quindi la chiusura lo spegne lo stesso.

Il circuito di E2, che ha un orologio solo, dà 0 in 0x34: per l'host vuol dire "niente da guardare". Un orologio che si ferma con il generatore ancora agganciato in 0x34 non si vede: le letture scadono e danno tutti 1, che è un errore.

Vale per **tutte** le FPGA con lo scambio, anche quelle che il programma non usa. Le FPGA aperte possono essere più di quelle del programma, non meno.

**Se `fermo` non arriva** entro 1 s: errore che dice di ricaricare l'AFI. Non lo fa questo programma.

## 6. Le macchine di prova
- **Modello:** `motore4.cpp`, incluso da fuori. Tiene l'immagine scritta dal caricatore e si rifiuta di partire se non è quella di `carica4.py`; lotti e crediti con ritardi e ordine a caso fra FPGA diverse; ogni FPGA si ferma e parte in momenti diversi; rifiuta quello che la macchina vera rifiuta (comandi in corsa, più di Q copie). Può mandare le uscite di un ciclo prima di averne gli ingressi, quando non ne dipendono. Serve per il numero di prove.
- **CL intera:** il top `fnx_cl_f2` di E2 in Verilator con le porte di AWS, 1-3 FPGA. Riusa da fuori la shell finta della fase 3 e la memoria finta con l'arbitro del bus di `scambio-pcim`; le funzioni AWS finte sono come quelle di `exchange-shell`, con in più gli slot saltati. `cl.c`, `aws.c` ed `exchange_platform.c` girano come sono: non sanno di essere in una prova. L'orologio è uno solo, quello della simulazione. L'elenco dei file viene da `cl-v4-exchange/sources.txt`.

## 7. Prove (i numeri sono quelli dell'incarico)
| # | Prova |
| --- | --- |
| 1 | **Caricatore:** le scritture catturate alla porta sono quelle di `Caricatore.scritture`, ognuna una volta. Programmi: i generatori di `prove4.py`, `genera_v4.py`, `specchio.py`, `full_program`, PicoRV32 (nella prova 5), e programmi con registri derivati (`genera_v4.anticipa`: un traduttore nelle prove li porta nella forma di ISA §8, quella che vuole il nucleo; il modello Python ne vuole un'altra). Programmi rotti (un campo per volta, a caso e a mano, almeno uno per ogni `esige` e ogni `chiede`; un conto dice quali non sono mai scattati) accettati e rifiutati insieme, con lo stesso tipo di errore. Le differenze volute stanno in un elenco. Una misura alla volta diversa |
| 2 | **Sequenze a caso** (corse nei tre modi, depositi, fotografie, ripristini, caricamenti, anche di un altro programma), 1-3 FPGA, sul modello. Dopo ogni azione: tutto lo stato per nome, le uscite, la parola, e i registri fisici, contro `motore4.Macchina` guidata da Python. Per i circuiti di `genera_v4.py` anche contro il suo interprete, che non conosce l'ISA. Casi apposta: j vicino a 2^32 e numero di corsa vicino a 2^16, programma senza lotti di ingresso, senza lotti per l'host, registri derivati con deposito e ricalcolo, uscita tolta dai lotti. **Almeno 1.000 sequenze** |
| 3 | **Le stesse sulla CL intera**, solo dalle porte della shell, 1-3 FPGA: host svelto e lento, un altro programma dopo una fermata e dopo un errore a metà corsa, **un accesso a caso che si perde durante ogni azione, e uno in ogni punto dell'apertura**, un programma host che muore e uno nuovo che riparte, più FPGA aperte di quelle usate, uno slot senza scambio davanti, un'uscita mandata prima che si leggano gli ingressi, tempo massimo scattato con il suo testo, tre caricamenti andati male di fila, conto delle riletture. **Almeno 200 sequenze.** Si misura quanto rallenta il credito |
| 4 | **`reset` con lo scambio pieno** (`full_program`: l'anello verso l'host pieno in ogni FPGA, contato con il registro 23; anelli da 512 righe, con quelli di serie non si riempie) e un errore di 0x08 acceso apposta, poi caricamento e corsa uguali al modello. Senza l'attesa di `fermo`, senza `rst`, senza azzerare gli anelli, senza pulire 0x08: ognuna da sola deve far fallire la prova, o si scrive perché lì non fa danno. Dell'attesa di 1 ms si guarda solo che ci sia |
| 5 | **PicoRV32** con una FPGA: nomi, larghezze, memorie; il firmware intero sul modello, un pezzo sulla CL |
| 6 | **Mappa:** ogni numero di `fnx_v4_map.h` provato sul circuito simulato (si scrive, si legge, si guarda che cosa succede), non letto da un documento. Ogni numero cambiato apposta deve essere visto |
| 7 | AddressSanitizer e UBSan sulle prove 1, 2 e un pezzo della 3. **Guasti:** una riga cambiata per volta in ogni file, su una copia; tutti visti, o scritto perché non cambiano niente |
| 8 | Prima di chiudere: 3, 4 e 6 rifatte sul circuito che sta sul ramo quel giorno. Se c'è già E3 si usa il suo banco a due orologi, e se il circuito chiede all'host di togliere un reset quel passo entra qui |
| 9 | gstack e revisore esterno, a ogni pezzo |

Ogni prova guarda quello che fa il circuito costruito o la libreria costruita, mai il testo di un file.

## 8. Ordine
1. Questo piano, rivisto.
2. Mappa, porta, caricatore: prova 1. Revisione, salvataggio.
3. Posti alternati, corsa e lotti sul modello: prova 2, PicoRV32 sul modello. Revisione, salvataggio.
4. `cl.c` e CL intera: prove 3, 4, 5, 6. Revisione, salvataggio.
5. Guasti, sanitizer, prova 8, `RISULTATI.md`, revisione finale.

Le prove corte nel container. Le lunghe, se lì si finisce prima, su GitHub Actions: al più 6 macchine gratuite, `.github/workflows/host-v4.yml`, partenza da un push sul ramo di questo lavoro.

## 9. Rischi
| Rischio | Che cosa si fa |
| --- | --- |
| Il caricatore in C sceglie diverso da Python in un caso raro | il confronto è bit per bit su migliaia di programmi, anche generati per i casi limite; se scappa, il controllo dell'immagine del modello lo ferma |
| Tenere un credito blocca la macchina | prova 3 con host lento, Q = 1 e una FPGA molto indietro |
| La CL in Verilator è lenta | sequenze corte e molte, in parallelo; il numero grosso lo fa il modello |
| E3 o K1 cambiano il circuito mentre si lavora | misure lette dai registri; elenco dei file da `sources.txt`; prova 8 |
| La shell vera non tiene l'ordine fra una scrittura e una lettura sull'OCL | la corsa non se ne fida (§4.4); per il resto vale quello che `CL.md` dichiara non verificabile |
