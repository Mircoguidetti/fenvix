# Prova formale dello scambio fra FPGA: risultati (24-25/12/2026)

**No, nello scambio non ho trovato errori. Sì, nella consegna del core (`fnx4_consegna`) ce ne sono due veri, tutti e due di gravità BASSA**: un reset troppo corto e un allarme che in un caso non si accende (qui sotto, in "Errori"). I quattro moduli dello scambio sono provati per sempre, cioè per qualunque numero di cicli, con le ipotesi scritte sotto. Anche i tre moduli del core (`fnx4_raccolta`, `fnx4_consegna`, `fnx4_passo`) sono provati per sempre, ma su misure piccole (2 core, 2 lotti). Due altri limiti da sapere subito: `fnxs_receive` è provato con 8 letture in volo invece di 24; "non si blocca" di `fnxs_send` e `fnxs_receive` è solo simulato.

Codice provato: commit 48655716, file originali mai toccati. Contratto: `scambio-pcim/SCAMBIO.md`. Prove e comandi: `lab/rtl-fpga/extra-exchange-formal/`. Spesa: 0 €. Tutti i numeri qui sotto sono MISURATI.

## Stato
| Modulo | Che cosa è provato | Esito | Profondità | File |
| --- | --- | --- | --- | --- |
| `exchange_skid` | niente perso, doppio o fuori ordine; dati fermi finché non sono presi; al più 2 posti; non si ferma senza motivo | provato | per sempre (larghezze 8 e 577 bit) | originale |
| `exchange_ocl_tap` | ogni accesso ha una risposta sola e giusta e va dalla parte giusta; una lettura non passa davanti alle scritture già viste | provato | per sempre | originale |
| `exchange_ocl_tap` | non si blocca: se fuori si aspetta al più 2 cicli, una scrittura ha risposta entro 18 cicli e una lettura entro 36 | provato | per sempre | originale |
| `fnxs_exchange` da solo | registri, errori, contatori, accendere e spegnere; righe e crediti verso sé stessa; unione delle due uscite | provato | per sempre | originale; i due moduli dentro sono sostituiti da uscite libere |
| tabella del CRC (`fnxs_crc.svh`) | uguale alla definizione di CRC-32C per ogni riga e ogni registro | provato | tutti i casi | originale |
| `fnxs_send` | regole del bus, posti nell'anello, testate, campanelli, righe, crediti, CRC | provato: 213 proprietà su 213, in un giro unico da zero sul file finale | per sempre | originale, misure vere |
| `fnxs_send` | ogni campanello attivo si ripete: al più 512 cicli per ogni partecipante attivo, più 11 | provato | per sempre | originale |
| `fnxs_send` | errore 1 per ogni risposta di scrittura non buona; contatori di righe e campanelli; `letto` si chiede di ridirlo quando è passato un quarto d'anello | provato | per sempre | originale, misure vere |
| `fnxs_send` | regola AXI4: il primo dato si offre anche se il bus non prende mai l'indirizzo (provato sul primo campanello dopo l'accensione) | nessuna violazione | 30 cicli dal reset | originale, misure vere |
| `fnxs_receive` | regole del bus, letture, campanelli, righe, crediti, CRC | provato: 170 proprietà su 170, in un giro unico da zero sul file finale | per sempre | originale, con **8 letture in volo invece di 24** (parametro `NID` del modulo) |
| `fnxs_receive` | nessuna riga esce due volte; crediti dati quanti ne dice la testata e non di più; errori 2, 5 e 6 segnalati quando servono; contatori | provato: 15 proprietà su 15 | per sempre | come sopra |
| `fnxs_receive` | le stesse, con le 24 letture vere | prova iniziata e non finita: 103 blocchi di proprietà passano (`results/induction/recv-ind-partial.tsv`), ne restano centinaia | non provato | originale, misure vere |
| `fnxs_send` | non si blocca: 1-3 lotti da 1-3 righe e 2 crediti verso 2 partecipanti, con un anello da 4 righe che si riempie; tutto esce e viene annunciato entro 122 cicli | 200.000 corse a caso in Verilator, tutte in tempo (la più lenta: ciclo 119) | non è una prova formale | originale |
| `fnxs_receive` | non si blocca: 0-2 messaggi da 0-2 righe da 2 partecipanti, visibili in momenti qualunque nei primi 31 cicli, con riletture; tutto esce entro 101 cicli | 200.000 corse a caso in Verilator, tutte in tempo (la più lenta: ciclo 85) | non è una prova formale | originale, 24 letture vere |
| `fnx4_raccolta` | parole giuste al posto giusto; lotti interi, in ordine, una volta sola; numero di corsa e di Vcycle giusti | provato | per sempre | originale, misure piccole, DT = 2 come nella macchina vera |
| `fnx4_raccolta` | non si blocca: un passo parte appena può; il lotto è completo 2 DT + 2 cicli dopo il suo ultimo passo; con la porta libera non passano due cicli senza una riga; dice "ho finito" (`vuota`) esattamente quando sono atterrati solo periodi interi e tutti i loro passi sono fatti | provato | per sempre | come sopra |
| `fnx4_consegna` | righe nuove dentro, vecchie buttate; parole, fermata e crediti giusti; solo le scritture dovute; da ferma non scrive | provato (con reset di 3 cicli) | per sempre | originale, misure piccole, DT = 2 |
| `fnx4_consegna` | non si blocca: un lotto che può uscire esce entro 16 cicli dall'ultimo cambio di stato o di j; un credito dovuto aspetta al più 2 cicli in cui la porta è libera | provato | per sempre | come sopra (con 64 lotti l'attesa è più lunga) |
| `fnx4_passo` | cicli in ordine, scadenze, crediti, pausa, fermata, fine; si ferma solo con tutto lo stato entrato, e appena c'è; aspetta solo per ciò che ha la scadenza nel ciclo da emettere o prima, e a fine corsa solo la parola della fermata; inizio e fine della preparazione, ritardi verso i core e la raccolta, conti per l'host | provato | per sempre, con corse fino a 100 Vcycle | originale, misure piccole; DP = 3 come nella macchina vera; con L = 3 e con L = 14 |
| `fnx4_raccolta`, `fnx4_consegna`, `fnx4_passo` | caricamento delle tabelle: quello che l'host scrive in un posto resta lì, e i contatori del lotto ripartono da zero | provato, senza ipotesi sull'ambiente | per sempre | originale, misure piccole |

I tre moduli `fnx4_*` hanno rispettivamente 136, 92 e 79 proprietà provate, comprese quelle di dentro (`results/induction/{raccolta,consegna,passo}-ind.tsv`).

Guasti messi apposta: 225 visti su 225, più i 2 che bloccano (visti in simulazione). Non sono tutti visti allo stesso modo:
- 159: una corsa vera, dal reset, arriva a violare proprio la proprietà pensata per quel guasto (8 `exchange_skid`, 22 `exchange_ocl_tap`, 33 `fnxs_exchange`, 20 `fnxs_send`, 76 `fnx4_*`);
- 30 (8 di `fnxs_send`, 22 di `fnxs_receive`): la prova di quella proprietà non passa più;
- 36 (15 di `fnxs_send`, 21 di `fnxs_receive`): la prova si rompe in un'altra proprietà, quasi sempre una di dentro su cui quella si appoggia. La prova intera quindi vede il guasto, ma non è dimostrato che la proprietà pensata lo vedrebbe da sola. L'elenco è in `results/step-faults.tsv`.

**Le prove non sono vuote.** Un'ipotesi sbagliata può rendere vera qualunque cosa. Due controlli:
- Per `fnxs_send` e `fnxs_receive`: due FPGA vere (file originali, 24 letture in volo) si parlano attraverso una memoria simulata in Verilator, con le mie prove intorno. La memoria fa tutto quello che il contratto permette: scritture che si vedono tardi e non in ordine, letture mescolate, righe rovinate, spegnimenti con dati in viaggio, e alla fine errori apposta. In 403 corse e 1,2 milioni di cicli (150.480 righe, 19.630 crediti, 3.989 riletture) **nessuna ipotesi e nessuna proprietà è stata violata, e tutti i 19 casi interessanti sono successi**. Ho provato a far infrangere alla memoria una regola (l'ultimo dato di una lettura segnato male): un'ipotesi lo segnala. È una prova a caso, non formale. Prima avevo provato a far trovare quei casi al risolutore: ci metteva troppo o finiva la memoria.
- Per gli altri moduli i casi interessanti li ha trovati il risolutore, tutti.
- Per i tre moduli `fnx4_*`: ho scritto le mie ipotesi come 37 regole e le ho messe dentro la macchina intera (`fnx4_macchina`, misure vere) mentre girano le prove a caso che il core ha già (226 prove, 23.328 corse). È il controllo che ha trovato le ipotesi troppo strette (sotto, "Cambio di metodo"). Con quelle di adesso nessuna delle 37 è violata (`results/core-env.tsv`). Fuori dalle regole restano la durata del reset (sotto, in "Ipotesi") e il fatto che tabelle, passi e numero di copie non cambiano fra una corsa e l'altra.
- `lint.sh` controlla che nessun segnale delle mie prove sia rimasto scollegato. L'ho aggiunto dopo aver trovato il difetto di `fnx4_passo` qui sotto.

**Come leggere "per sempre".** Due pezzi: (1) la prova controlla i primi 3 cicli dall'accensione (per `fnx4_consegna` sono tutti di reset, e una prova a parte, con DT = 1, ne controlla 12); (2) da qualunque stato in cui valgono tutte le proprietà, valgono anche al ciclo dopo. Insieme fanno una prova per qualunque numero di cicli. Per il pezzo 2 servono anche proprietà "di dentro" (nomi `i_…`), che guardano i registri del modulo. Quelle che contano per chi sta fuori si chiamano `a_…`.

## Ipotesi sull'ambiente
Se una di queste non è vera nella macchina reale, la prova non vale per quel caso.
- **Tutti:** reset solo all'inizio (3 cicli per `fnx4_consegna`: con meno c'è l'errore 1; i banchi della macchina intera ne danno sempre 1 o 2, 750 volte su 750, quindi lì questa ipotesi non vale e l'errore 1 può succedere); dopo lo spegnimento si riaccende solo quando il modulo dice `quiet`; numero della FPGA, anello, sessione, partecipanti e indirizzi non cambiano mai; anelli da 512 a 32.768 righe; una FPGA non è fra i propri partecipanti.
- **`fnxs_send`:** nessun credito verso sé stessa alla porta del modulo (lo garantisce `fnxs_exchange`, provato); la risposta di scrittura arriva solo dopo l'indirizzo e l'ultimo dato; chi legge dice di aver letto solo righe già scritte; dall'altro anello non arrivano più righe di quante ne stanno oltre l'ultima testa detta.
- **`fnxs_receive`:** la memoria può rispondere in qualunque ordine, con qualunque ritardo, mescolando le letture, con **qualunque contenuto** (vecchio, sbagliato, scritto a metà) e con errori di lettura (per controllare che testa e coda vengano da un campanello vero si scelgono due valori qualunque e si suppone che nessun campanello li porti: vale per ogni coppia di valori); il mittente della stessa FPGA avanza al più di 256 righe per ciclo e mai oltre un anello (queste due cose sono proprietà di `fnxs_send`).
- **`fnxs_exchange`:** dei due moduli dentro si usano solo proprietà provate su di loro.
- **`fnx4_*`:** misure piccole (2 core, 2 lotti, 4 passi o voci, 8 righe); ritardi DP = 3 e DT = 2 come nella macchina vera nelle prove per sempre, DT = 1 nei guasti e nei casi interessanti di `raccolta` e `consegna`; tabelle già caricate e ben fatte (il caricamento ha una prova a parte, con tutto libero). Le tabelle dei lotti che nessuno usa possono contenere qualunque cosa. `raccolta`: più corse di fila, la nuova parte quando i passi di quella prima sono finiti (anche con le sue righe ancora in uscita); anche una FPGA senza lotti da mandare; non più passi che cicli; un lotto riparte solo se ha una copia libera; il valore in testa a una coda è fermo solo da quando parte il primo passo che lo legge. `consegna`: le righe di un lotto arrivano in ordine, quelle di lotti diversi si possono mescolare, e chi manda non ha mai più copie in giro del permesso. Il numero di corsa cambia da ferma: con l'avvio, oppure da solo (caricamento e ripristino, ISA §5.6) quando non ci sono lotti dentro o in viaggio. Se il contratto non fosse rispettato e ci fosse un lotto in viaggio, un cambio nel ciclo esatto in cui la consegna decide lo farebbe buttare se il numero torna indietro o fa un salto di 32.768 o più; con numeri vicini che vanno avanti no (controllato per 13 cicli dal revisore del giro 3). `passo`: agenda in ordine di ciclo, periodo di almeno L cicli (L è la latenza, 3); le parole della fermata arrivano in ordine, quella del Vcycle k dal periodo k − 1 in poi (ISA §5.2); tutte le FPGA finiscono allo stesso Vcycle (ISA §2.6), quindi mentre la corsa si chiude non entra uno stato di un Vcycle dopo l'ultimo; la raccolta non dice "vuota" se un lotto già atterrato non è partito; corse fino a 100 Vcycle; numero di Vcycle, maschera e ingressi fermi possono cambiare fra una corsa e l'altra, programma e numero di copie no.

**Un difetto della mia prova, trovato da un guasto apposta e corretto.** Per `fnxs_receive` avevo scritto un'ipotesi ("quello che ho scritto e non è ancora letto sta in un anello") usando la testa che il modulo dà in quello stesso ciclo. Così una testa sbagliata veniva scartata come "impossibile" invece di essere segnalata: il guasto `head-to` non si vedeva. Ora l'ipotesi usa la testa del ciclo prima, ed è esattamente ciò che è provato per `fnxs_send` (`a_tail_room`). Il guasto adesso si vede. Ho riletto tutte le altre ipotesi delle prove cercando lo stesso difetto: nessun'altra lo ha.

**Un secondo difetto della mia prova, trovato dal controllo "non è vuota" e corretto.** In `fnx4_passo` avevo lasciato scollegato il segnale che sceglie il posto della parola della fermata: per il risolutore quella parola non arrivava mai, e una parte delle proprietà era vera per niente. Avevo anche supposto che la parola arrivi solo a periodo finito, mentre il contratto le permette di arrivare prima: la mia prima correzione era ancora troppo stretta (l'ha vista il revisore del giro 2), adesso l'ipotesi è quella del contratto. Rifatto tutto: prove, casi interessanti e guasti.

**Che cosa ha trovato il revisore esterno (giro 1): niente di sbagliato nei moduli, sei cose nella mia prova o nel testo, tutte corrette.**
- ALTO: "nessuna riga esce due volte" non era provato per `fnxs_receive`. Un guasto che ripete l'ultima riga (81 righe invece di 2) passava. Ho aggiunto le proprietà: il modulo originale le rispetta, il guasto ora si vede.
- MEDIO: in `fnxs_exchange` un'ipotesi (nessun credito preso nel primo ciclo dopo l'accensione) non era vera. Tolta: le 37 proprietà si provano lo stesso.
- MEDIO: errori 1, 2, 5 e 6, `letto` ogni quarto d'anello e "i dati non aspettano l'indirizzo" non erano controllati né dichiarati. Aggiunti e provati, con le profondità scritte in tabella.
- MEDIO: la memoria dei risultati di `ind.py` non teneva conto di quali ipotesi usa ogni proprietà; in teoria poteva unire due prove che si appoggiano l'una all'altra. Corretto; i risultati scritti qui non ne erano toccati.
- BASSO: un'ipotesi non dichiarata e una prova di "non vuoto" non scritta. Ora ci sono ("Le prove non sono vuote", sopra).

**Giro 2 (revisore nuovo): pulito, cioè 0 critici e 0 alti.** Nessun errore nuovo nei moduli. Quattro rilievi, corretti:
- MEDIO: in `fnx4_passo` l'ipotesi sulla parola della fermata era più stretta del contratto (qui sopra). Nessuna violazione con l'ipotesi giusta.
- BASSO: ipotesi delle prove `fnx4_*` non dichiarate (ora in "Ipotesi"); due esiti senza file (ora `results/induction/recv-more.tsv` e `results/crc-table.txt`); righe vecchie in `results/checks.tsv` e `results/faults.tsv` (tolte o rifatte).

**Giro 3 (un altro revisore nuovo): pulito, 0 critici e 0 alti.** Nessun errore nuovo nei moduli. Quattro rilievi, corretti:
- MEDIO: in `fnx4_passo` avevo supposto che nessun lotto di ingresso finisca di entrare mentre la corsa si chiude. Nella macchina succede. Ipotesi tolta; prove, casi interessanti e guasti rifatti.
- BASSO: maschera e numero di Vcycle erano fissi fra una corsa e l'altra (ora possono cambiare); una frase troppo generale sul numero di corsa; tre misure senza un file salvato (due ora ce l'hanno; per quella sulla macchina intera è scritto che non c'è).

**Cambio di metodo dopo il giro 3.** I giri 2 e 3 avevano trovato lo stesso tipo di problema: una mia ipotesi sul core più stretta della realtà. Invece di un altro giro uguale ho fatto un controllo automatico (`sim/core_env.sv`, `sim/run_core_env.py`): le ipotesi diventano regole contate dentro la macchina intera. Prima volta: le 12 di `fnx4_passo` tutte vere; 7 delle 17 di `fnx4_raccolta` e `fnx4_consegna` no. Nessuna era un errore del progetto. Quelle troppo strette erano: una corsa sola; almeno un lotto da mandare; tabelle ben fatte anche per i lotti che non si usano; il valore in testa alla coda fermo da prima che arrivi; il numero di corsa scritto solo insieme all'avvio. Le ho allargate, ho aggiunto una proprietà (chi non ha passi non manda niente e dice subito che ha finito) e 2 guasti, e ho rifatto prove, casi interessanti e guasti.

**Giro 4 (revisore nuovo): NON pulito, 1 alto, 4 medi, 1 basso.** Nessun errore nei moduli: tutti sulle mie prove. Corretti:
- ALTO: `fnx4_passo` violava la proprietà della fine corsa, e il testo diceva "nessuna violazione" (la prova era ancora in corso). Era un falso allarme: la mia ipotesi permetteva uno stato di un Vcycle che nessuna FPGA calcola. Per questo anche un guasto non contava. Ipotesi corretta, e i guasti sono rifatti: 16 su 16.
- MEDIO: in `fnx4_passo` il segnale "raccolta vuota" era del tutto libero, e questo dava un secondo falso allarme al ciclo 27. Ora segue ciò che fa la raccolta.
- MEDIO: le prove usavano ritardi (DP e DT) più corti di quelli veri senza dirlo. Ora le prove usano DP = 3 e DT = 2.
- MEDIO: "non si blocca" non era controllato per `raccolta` e `consegna`, e non era scritto. Ora è provato, con 5 guasti apposta.
- MEDIO: "da ferma non scrive" era più debole del contratto. Ora è quello del contratto, e il modulo lo rispetta.
- BASSO: tre ipotesi di `raccolta` non erano nel controllo automatico. Aggiunte: le regole sono 37 e nella macchina intera nessuna è violata.

**Secondo cambio di metodo.** Il falso allarme del giro 4 stava al ciclo 21, e la prova di allora arrivava solo al 18: per questi moduli "pochi cicli" era troppo poco. Ho scritto le proprietà di dentro anche per loro, e adesso tutti e tre sono provati per sempre.

**Giro 5 (revisore nuovo): pulito, 0 critici e 0 alti.** Ha rifatto le tre prove per sempre e ha provato nove guasti suoi: cinque visti, quattro no. Nessun errore nei moduli. Corretti:
- MEDIO: nessuna proprietà controllava quale lotto la raccolta dichiara completo. Aggiunta; il modulo è giusto.
- MEDIO: "`fnx4_passo` non aspetta senza motivo" era più debole di come suonava: un motore che aspetta gli ingressi del periodo dopo, o che non si ferma mai, passava. Ora la proprietà guarda solo le scadenze del contratto, e ce n'è una sulla fine. Il modulo le rispetta.
- BASSO: i segnali di preparazione verso i core e i conti per l'host non erano controllati (aggiunti); due frasi imprecise sul reset (corrette).
I quattro guasti che non si vedevano ora sono fra quelli della prova, e si vedono.

**Giro 6 (revisore nuovo, sulle aggiunte): pulito, 0 critici e 0 alti.** Nessun errore nei moduli. Corretti:
- MEDIO: `fnx4_passo` poteva aspettare a fine corsa un ingresso di un Vcycle che non esiste senza che la prova se ne accorgesse. La proprietà ora copre anche la fine; il modulo è giusto.
- MEDIO: un guasto della `consegna` era contato come visto, ma lo strumento si era fermato con un errore. Rifatto con un altro risolutore: visto.
- BASSO: la preparazione era controllata come "al più 4 cicli" invece di "4"; un ritardo DT = 1 non dichiarato.

**Terzo cambio di metodo: guasti automatici.** Nei giri 5 e 6 il revisore aveva trovato lo stesso tipo di problema: un guasto messo da lui che le mie prove non vedevano. Invece di un altro giro uguale, un programma (`mutants.py`) rompe da solo, uno alla volta, gli operatori e le costanti più comuni dei tre moduli `fnx4_*` (l'elenco è `SWAP`, in cima al file; restano fuori gli estremi dei cicli, il controllo dei parametri e le righe che caricano le tabelle, che hanno una prova loro): 416 guasti (`results/mutants-*.tsv`). Di questi 6 non si traducono nemmeno (cambiano la larghezza dei registri). Degli altri 410 la prova per sempre ne vede 377.
- **Un buco vero nella mia prova, chiuso.** Tre guasti sul segnale `vuota` di `fnx4_raccolta` ("ho finito") non li vedeva nessuna proprietà: con due la macchina non si sarebbe mai fermata, con il terzo poteva fermarsi troppo presto. Ora una proprietà dice esattamente quando `vuota` deve essere acceso. **Il modulo la rispetta**, per sempre; i tre guasti sono fra quelli della prova e si vedono.
- **Il caricamento delle tabelle** non era guardato da nessuna prova (due guasti della `consegna`). Ora ha la sua, con tutti gli ingressi liberi, e passa: vede anche quei due. Ho aggiunto anche i valori dopo il reset di `fnx4_passo`.
- **Gli altri 31 guasti non visti li ho guardati uno per uno: nessuno viola una regola del contratto.**
  - 25 non cambiano niente di ciò che si vede. In `passo` 17: valori riscritti dalla preparazione prima di essere usati, e tre conti che con queste misure danno lo stesso numero. In `consegna` 5: da quale lotto comincia il giro, dati di un registro segnato non valido, la riga della parola di fermata (quei lotti hanno 0 passi). In `raccolta` 3: un core che non esiste, vietato nelle tabelle; parole di posti che nessuno scrive; un conto che con 2 core dà lo stesso numero.
  - 6 cambiano solo i tempi (misure in Verilator dei revisori dei giri 7 e 9, senza un file salvato). In `passo` 4: la corsa parte qualche ciclo prima o dopo, al più 6 nei casi provati, oppure la durata minima di ogni pausa cresce di 2 cicli (4 invece di 2 nel caso misurato; il contratto dice "almeno"); le pause già più lunghe non cambiano. In `consegna` 2: un lotto che aspetta viene riguardato di continuo; con 62 lotti in attesa su 64, un lotto buono entra dopo 83 cicli invece di 11 (misurato per uno dei due, l'altro è dello stesso tipo). La prova, che ha 2 lotti, non lo vede: vedi "Che cosa non è provato".
- **Visti da dentro o da fuori?** Dei primi 394, 257 rompono per prima una proprietà di dentro (`i_…` o senza nome). Li ho ridati alle sole proprietà che contano da fuori, dal reset e per un numero limitato di cicli (`results/mutants-*-outside.tsv`): 227 visti anche così (`raccolta` 51 su 51, `passo` 88 su 101, `consegna` 88 su 105). Gli altri 30 non hanno avuto risposta in 200 secondi l'uno: per quelli so solo che la prova intera si rompe, non che una proprietà vista da fuori li prenderebbe da sola. Servono corse lunghe (la fine di una corsa, tre copie di fila) e il risolutore non ci arriva.

**Giro 7 (revisore nuovo): pulito, 0 critici e 0 alti.** Ha riguardato anche i 27 guasti non visti. Corretti:
- MEDIO: il numero di Vcycle da cui si parte, scritto dall'host (caricamento e ripristino), non era controllato: `mutants.py` saltava quella riga e il testo diceva "ogni operatore e ogni costante". Aggiunta la proprietà, con 2 guasti; il modulo è giusto. Ora il programma guarda anche quella riga.
- MEDIO: avevo scritto che i guasti non visti "non cambiano quello che il modulo fa". Per alcuni non è vero: cambiano i tempi. Ora è scritto quali (qui sopra).
- BASSO: l'allarme `e_arrivo` della `consegna` in un caso non si accende: è l'errore 2, qui sotto. Un numero superato e una frase troppo forte su `vuota`, corretti.

**Giro 8 (revisore nuovo, sulle correzioni): pulito, 0 critici, 0 alti, 0 medi, 1 basso.** Nessun errore nuovo nei moduli.
- BASSO: `mutants.py` saltava anche le righe delle costanti (`localparam`), e il testo non lo diceva. Ora le guarda (12 guasti in più: 6 non si traducono, 3 visti, 3 non cambiano il risultato o allungano solo la pausa) e il testo dice che cosa resta fuori.

**Giro 9 (revisore nuovo, sulle ultime correzioni): pulito, 0 critici, 0 alti, 0 medi, 2 bassi**, tutti e due sulla stessa frase del testo (che cosa fa un guasto alle pause, e chi l'ha misurato). Corretta, e riletta da un altro revisore ancora: pulito, 1 basso sulla stessa frase, ora scritta con le sue parole. Mi fermo qui: due riletture di fila hanno trovato solo dettagli di quella frase.

## Errori
**1. BASSO: `fnx4_consegna` scrive ancora per 1 o 2 cicli dopo un reset corto dato durante una consegna.**
- **Che cosa succede** (MISURATO in Verilator sul file originale):

| Cicli di reset | Cicli con una scrittura dopo il reset |
| --- | --- |
| 1 | 2 |
| 2 | 1 |
| 3 o 4 | 0 |

- **Perché:** `e2_cv` ed `e3_cv` (righe 240 e 247) non hanno `rst`, mentre i registri accanto sì; l'uscita (righe 256-257) guarda solo `e3_cv`. Una scrittura può portare fino a 8 parole.
- **Quanto conta:** poco. Nella macchina intera (2×2 core) la scrittura tardiva arriva nelle cassette solo se il comando di partenza arriva nel ciclo subito dopo il reset; senza partenza, 0 (misurato il 24/12, ma il banco non è salvato nel repository). Il contratto chiede di ricaricare tutto dopo `rst`, e il caricamento riscrive le cassette. Provato con una sola tabella e un solo momento del reset, non con tutti i casi.
- **Perché sistemarlo adesso:** il bit di comando per il `rst` dei soli core non è ancora costruito (`exchange-shell/RISULTATI.md`), e nessun documento dice quanto deve durare. I banchi esistenti usano spesso 2 cicli.
- **Soluzione:** mettere `rst` a quei due registri. In una copia di prova dà 0 scritture con ogni durata provata, da 1 a 4 cicli (`replay/run.sh consegna_reset fixed`, risultato in `results/consegna-reset.txt`); non ho rifatto con quella copia le altre prove del core. Oppure scrivere nel contratto "almeno 3 cicli" e farlo garantire dal nuovo comando.
- **Come rifarlo:** `replay/run.sh consegna_reset`. Rifatto da un controllo indipendente, con altri tre banchi suoi, e di nuovo dai revisori dei giri 2 e 3.

**2. BASSO: l'allarme di `fnx4_consegna` "più copie del permesso" (`e_arrivo`, errore 7) in un caso non si accende.** L'ha trovato il revisore del giro 7.
- **Quando:** solo se chi manda viola la regola dei crediti. Se la rispetta non succede niente: la prova dice che nessuna parola si rovina.
- **Che cosa succede** (MISURATO in Verilator sul file originale, Q = 1, una seconda copia mandata prima del credito della prima):

| La prima copia, quando arriva la seconda | `e_arrivo` | Parole della prima copia |
| --- | --- | --- |
| aspetta il suo Vcycle | si accende | nessuna consegnata |
| si sta consegnando | **non si accende** | 16 su 16 sbagliate (sono quelle della seconda) |

- **Perché:** la riga 117 confronta `quanti`, che scende quando la consegna comincia (riga 109), mentre il posto è libero solo alla fine, quando nasce il credito (riga 291).
- **Quanto conta:** poco, perché serve un altro errore prima (un mittente che non rispetta i crediti, e quello di `fnx4_passo` è provato). Ma quell'allarme esiste proprio per quel caso: così i dati si rovinano in silenzio.
- **Soluzione:** contare i posti occupati fino al credito e guardare ogni riga che arriva (3 righe di codice, in `replay/run.sh`). Su una copia l'allarme si accende in tutti e due i casi; con un mittente corretto non si accende mai nei primi 12 cicli dal reset (`consegna-bmc` sulla copia); la prova per sempre sulla copia l'ha rifatta il revisore del giro 8, e passa (96 proprietà su 96, 2 lotti): non è salvata nel repository.
- **Come rifarlo:** `replay/run.sh consegna_overrun`, e con `fixed` la copia corretta (`results/consegna-overrun.txt`). Rifatto da un controllo indipendente con un banco suo: stesso risultato, e con i crediti rispettati 0 allarmi e 0 parole sbagliate su 3.000 lotti per ogni caso (misura sua, senza un file salvato).

## Osservazioni (BASSO, non sono errori)
1. `fnxs_send.idle` ("niente da mandare") resta acceso per un ciclo dopo che un credito è stato preso. Nessuna regola del contratto usa `idle` per decidere, ma chi lo legge da fuori deve guardarlo due volte. Soluzione, se serve: aggiungere `!cr_v` alla riga di `idle`, come c'è già `!tx_v`.
2. `fnxs_receive`: il parametro `NID` deve essere un multiplo di 8, perché i sondaggi si liberano con i 3 bit bassi del numero di lettura. Il solo valore usato, 24, va bene. Soluzione: una riga di controllo nel modulo che si ferma con un messaggio.
3. I registri di configurazione scritti dopo lo spegnimento ma prima di `stopped` sono accettati, mentre sul bus possono ancora uscire campanelli che usano numero e sessione. L'ordine della regola 7 del contratto lo evita già. Soluzione, se si vuole più sicurezza: rifiutare la scrittura finché `stopped` è 0.

## Che cosa non è provato
- **`fnxs_receive` con le 24 letture vere.** La prova passa con 8 (il codice è lo stesso, cambia un parametro). Con 24 le domande sono centinaia in più e non è finita. Con 24 il modulo è solo simulato (1,2 milioni di cicli, nessuna violazione). Come arrivarci: `ind.py recv-ind`, da lasciare girare da solo per molte ore; riparte da dov'era se resta sulla stessa macchina.
- I due moduli insieme, con la memoria in mezzo: ognuno è provato da solo, e le ipotesi dell'uno sono proprietà dell'altro, ma non c'è una prova formale unica di tutta la catena. Insieme sono solo simulati ("Le prove non sono vuote").
- Il guscio `exchange_shell` intero, il collegamento vero con AWS, i tempi del circuito.
- Il CRC non prende tutti gli errori possibili (32 bit): è provato che è calcolato e controllato bene, non che nessuna riga sbagliata possa mai avere lo stesso CRC.
- **"Non si blocca" per `fnxs_send` e `fnxs_receive` non è provato in modo formale**: anche con un messaggio solo il risolutore finiva la memoria (16 GB) o il tempo. Al suo posto ci sono 400.000 corse a caso su casi piccoli, tutte finite in tempo; due guasti che bloccano il modulo sono visti. Come arrivarci: una macchina con più memoria, oppure proprietà di avanzamento provate per induzione come le altre.
- `fnx4_raccolta`, `fnx4_consegna` e `fnx4_passo` con le misure vere (64 lotti, tabelle da 4096 passi, 256 voci di agenda): il codice è lo stesso, cambiano i parametri, ma la prova è con 2 lotti e 4 passi o voci. Con le misure vere sono solo simulati (226 prove a caso della macchina intera). `fnx4_passo` è provato per corse fino a 100 Vcycle.
- **La velocità di `fnx4_consegna` con tanti lotti.** È provato che non si blocca con 2 lotti, non quanto aspetta un lotto quando ce ne sono 64. Nel caso misurato dal revisore il modulo di oggi va bene (11 cicli con 62 lotti in attesa), ma la prova non si accorgerebbe se una modifica lo rallentasse. Come arrivarci: una prova a caso in Verilator, con le misure vere, che conta i cicli.

## Come rifarlo
Serve OSS CAD Suite 2026-12-23 nel PATH; per `sim/`, `replay/` e `lint.sh` serve anche Verilator. Tutto da `lab/rtl-fpga/extra-exchange-formal/`:
- `run.py` fa le prove e i casi interessanti, `run.py --faults` i guasti, `run.py NOME` una sola; `ind.py NOME -k 1 -s yices` le prove per sempre di `passo-ind`, `passo-ind-big`, `raccolta-ind` e `consegna-ind` (da pochi secondi a 2 minuti); `step_faults.py NOME` i guasti delle prove per sempre di `fnxs_send` e `fnxs_receive`;
- `mutants.py passo|raccolta|consegna`: i guasti automatici, 5-10 minuti l'uno; con `--outside` (e poi `--deep`) li chiede solo alle proprietà che contano da fuori;
- `sim/run_core_env.py`: le ipotesi sul core controllate nella macchina intera, circa 12 minuti;
- `sim/run_pair.py`: le due FPGA in Verilator, circa 2 minuti; `replay/run.sh consegna_reset` e `replay/run.sh consegna_overrun`: gli errori 1 e 2; `lint.sh`: segnali scollegati.
