# Tabella di marcia fino al lancio (aggiornata il 26/12/2026)

**Date nuove del 26/12, mattina (tutte STIMATE).** Il prodotto è pronto il **9 marzo** se va liscio, il **20 aprile** con intoppi: 9 e 13 giorni prima di quanto scritto ieri sera. Due motivi: Mirco ha detto sì al circuito della corsia il 26/12, e il compilatore nuovo è già finito.

| | Controllo sulla carta | Numero su 8 FPGA vere | Prodotto pronto |
| --- | --- | --- | --- |
| Tutto liscio | 07/01/2027 | 13/02 | **09/03** |
| Con intoppi | 16/01 | 16/03 | **20/04** |

**La velocità sulla carta** (cicli MISURATI su programmi interi di lr10, clock STIMATO, `../multi-fpga/RISULTATI.md`):

| lr10 su 8 FPGA, core a 5 stadi | A 250 MHz | A 229,9 MHz, il massimo visto finora | Clock che serve per 5,5× |
| --- | --- | --- | --- |
| Con la corsia, 306 core | **6,1×** (5,8× se lo scambio è lento) | 5,6× (5,4×) | 227 MHz (236) |
| Senza corsia, 324 core | 5,6× (5,6×) | 5,2× (5,2×) | 245 MHz (246) |

- **Il 16 aprile** (i 4 mesi della regola di Mirco): il numero ci sta in tutti e due i casi. Il prodotto ci sta se va liscio, con 38 giorni liberi; con intoppi lo passa di 4. La regola dice di non fermarsi prima, non di lanciare entro quel giorno, e l'esame sui chip non si salta per stare nella data.
- **Il margine è cresciuto:** a 250 MHz con la corsia c'è il 10% sopra il 5,5×, prima era il 2%.
- **Da che cosa dipendono queste date:**

| Da che cosa dipende | Se va bene | Se va male |
| --- | --- | --- |
| **Il clock con la FPGA piena** (lo dice la sintesi di lr10, da lanciare il 05/01). 229,9 MHz viene da 64 core a 14 stadi; il core a 5 stadi non è mai stato sintetizzato | con la corsia bastano 227 MHz, 236 se lo scambio è lento. Da 236 in su si va avanti a spendere e valgono le date qui sopra. Fra 227 e 236 MHz si aspetta lo scambio misurato su 8 FPGA, e il prodotto slitta: con il sì alle 32 vCPU il 28/12 va al 10/03, con intoppi 28/04; con il sì il 02/01 al 15/03, con intoppi 03/05 (`works-mid-clock-yes-*.csv`) | sotto 227 si lavora ancora sul clock, o sulle istruzioni più ricche. **Nessuna data** |
| **Il circuito della corsia** (partito il 26/12, 8 giorni). Nei primi due giorni si misura se rallenta il core e se ci sta | date qui sopra | si ferma dopo due giorni e si va senza: servono 245 MHz. Numero 10/02, con intoppi 13/03; prodotto 06/03, con intoppi 17/04. Sono 3 giorni **prima**, ma con un clock più difficile (`works-no-lane.csv`). Anche i sì vanno anticipati: 32 vCPU entro il 30/12, sintesi di lr10 il 02/01, 192 vCPU entro il 23/01, stampa e RISC-V entro il 29/01, Vivado entro l'11/02 |
| **Le 32 vCPU** (il sì di Mirco, §4) | con un sì entro il 02/01, e un clock da 236 MHz in su, le date non cambiano, e la prova su una FPGA vera finisce prima delle 30 sintesi | se si usano solo nella tappa 5: numero 17/02, con intoppi 03/04; prodotto 13/03, con intoppi 08/05 |

- **Servono anche altri sì:** lanciare la sintesi di lr10 con la corsia (9-20 €, verso il 05/01, con intoppi 11/01); riaprire stampa, fine del test e prove RISC-V (entro il 01/02); la prova nel simulatore di Vivado (entro il 14/02); poi i soldi delle tappe 5-8, quando ci si arriva. Da AWS servono le 192 vCPU entro il 26/01. Per i soldi il conto liscio non mette attese: ogni giorno di attesa sposta il lancio di un giorno.
- **Quanto possono tardare gli altri lavori senza spostare il lancio** (`slack.txt`, liscio e con intoppi): il core a 5 stadi 5 e 7 giorni; lr10 dal reset alla fine 7 e 11; il traduttore 26 e 16; il circuito della corsia **zero**; il programma host per la corsia 1 giorno, perché lr10 deve passare dal caricatore vero, in simulazione, prima della sintesi. **Se la corsia si ferma** (`slack-no-lane.txt`) il core a 5 stadi non ha margine, lr10 ne ha 4 e 8, il traduttore 23 e 13: per questo il lavoro sui 5 stadi conviene farlo partire subito.
- **I percorsi lenti del core dopo la corsia** sono contati 2 giorni, la fonte dice 2-4. Con 4 il numero va al 15/02 e il prodotto all'11/03.
- **Giorni messi da me, che nessuno ha ancora stimato:** i percorsi lenti fuori dalla corsia (2), il programma host per la corsia (2) e per le memorie da file e grandi (3), gli ultimi giorni del guscio con più clock e del controllo dei pacchetti (1 e 1), e tutti i loro intoppi, con quelli delle altre divisioni di lr10 (1) e dei pacchetti UVM su lr10 intero (3).
- **Come sono fatte:** `works.csv`, rifatte in due modi. Gli intoppi sono sommati tutti insieme, quindi è il caso duro, non il più probabile.

**Obiettivo (deciso da Mirco, non si ridiscute):** 5,5 volte Verilator, misurato su FPGA vere. Se ci arriva si va live, sotto no.
**Cosa vendiamo e a chi:** ore di simulazione di chip più veloci, ad aziende con chip grandi. Due clienti: chi oggi usa Verilator, e chi ha test UVM lunghi e paga VCS, che è il concorrente (Mirco, 24/12).

Questo documento mette in fila i lavori di `PIANO-v4.md` e dice chi li fa. Non cambia il piano: dove propone qualcosa di diverso c'è scritto **proposta**.

## 1. In breve
- **Prima condizione per andare live, la più importante (confermata da Mirco il 24/12):** zero differenze non segnalate rispetto a Verilator, su chip veri e test UVM veri. Finché il prodotto può dare un risultato sbagliato senza dirlo non si vende, neanche a 5,5×.
- **Condizione 2 (Mirco, 24/12): la prova su chip diversi** (tappa 7b, `PROVA-300-CHIP.md`). Prima solo 25; gli altri dopo il controllo di gennaio sul 5,5×; esame e FPGA dopo il 5,5× misurato. In tutto 150 per correggere e un esame su 60 mai visti, medi e grandi: zero risultati sbagliati e al massimo 1 che si ferma, da correggere prima di vendere. Se non passa non si vende.
- **Poi servono due prove, tutte e due:** il motore fa almeno 5,5 volte Verilator su 8 FPGA vere (tappa 6), e un banco UVM vero ci gira sopra, con lo stesso esito e almeno 4 volte più veloce del miglior Verilator (tappa 7). La seconda c'è perché Mirco dice che senza UVM si può buttare tutto (24/12).
- **Il 5,5× si prova in un punto solo: la tappa 6.** Prima ci sono solo stime e controlli che evitano di spendere per niente.
- **Sulla carta oggi il motore ci arriva, se il clock regge:** per il 5,5× servono 109,8 kHz, cioè a 250 MHz al massimo 2.277 cicli del motore per un ciclo del chip. I programmi interi di lr10 ne costano 2.064 con la corsia e 2.228 senza (MISURATO, 26/12); il 25/12 erano 3.546. Vale se 306 core con la corsia stanno in ogni FPGA e reggono il clock, se lo scambio fra le 8 FPGA dura quanto stimato e se il chip gira da solo. **Con un banco che risponde a ogni ciclo si fanno circa 2,5 volte:** è un lavoro da studiare.
- **Con un banco UVM il cliente vede meno velocità del motore da solo** (§3): con un motore da 5,5× e i pacchetti UVM, circa 4 volte se il banco pesa il 20% del tempo, circa 2,8 se pesa il 50% (STIMATO, meno se i viaggi fra computer e FPGA sono lenti). **Deciso da Mirco il 24/12:** il 5,5× vale per il motore da solo. **Con UVM (Mirco, 24/12 sera, al posto del 2,45×):** il concorrente è VCS. Per andare da un cliente almeno **4×** il miglior Verilator, banco compreso, misurato da noi; per vendere sul chip grande almeno **5× VCS**, banco compreso (`../obiettivo-uvm/VELOCITA-SIMULATORI-A-PAGAMENTO.md`). Con un motore da 5,5× e pacchetti che alleggeriscono il banco 4 volte (ipotesi), il 4× si raggiunge solo se il banco pesa al massimo il 9-27% del tempo (STIMATO, rifatto con Verilator a 19,96 kHz; il numero basso è con viaggi lenti).
- **Quando:** vedi in cima. Il prodotto pronto non è venduto: sul chip grande si vende solo dopo il 5× contro VCS provato dal primo cliente. Quella prova non ha ancora una data. Il caso con intoppi conta un secondo esame sui chip, e per quello oggi non ci sono con sicurezza abbastanza chip grandi.
- **La quota AWS per 8 FPGA:** AWS ha dato 32 vCPU il 19/12, e per averne 192 prima bisogna usare le 32 (lo dice Mirco: risposta chiusa, non si chiede più). 32 vCPU sono una FPGA. Quindi le usiamo **prima possibile, con lavoro che serve comunque**: una corsa breve, poi il nostro motore piccolo su una FPGA vera, e si richiedono le 192. Il kit è pronto e serve il sì di Mirco. Con le date nuove il sì può arrivare fino al 2 gennaio senza spostare niente, se il clock è da 236 MHz in su; usandole solo nella tappa 5 il prodotto arriva 4 giorni dopo, 18 con gli intoppi. Strada, costi e alternative in `QUOTA-AWS.md`.

## 2. Le tappe
Ogni tappa finisce con una prova. Se la prova non passa non si va avanti a spendere: si usa la riga "se va male".

| # | Tappa | Fine (STIMATO) | Prova che la chiude | Se va male | Chi |
| --- | --- | --- | --- | --- | --- |
| 1 | **Chiudere i lavori aperti.** Chiusi: scambio (24/12), prima parte e lotti del compilatore, UVM fino a G4 (25/12). Resta il traduttore, che va avanti in un altro account | traduttore: vedi il suo ramo | revisione pulita: zero errori critici o alti | si continua; se due giri trovano lo stesso tipo di errore si cambia metodo | Claude |
| 2 | **Sintesi di prova del core v4** | **fatta il 24/12** | **229,9 MHz** con 64 core (il minimo era 140): si tiene il core v4. Numeri letti da schermate; il file intero deve ancora arrivare (`../lavori-lanciabili/SINTESI-V4-24-12.md`) | – | fatta da Mirco, letta da Claude |
| 3 | **Motore completo sulla carta:** scambio collegato, programma host, compilatore finale, lr10 con la sua memoria e un programma vero dentro il motore (**questo pezzo è fatto dal 25/12**, nel modello; anche il programma host). Ritardi permessi e corsia sono nel compilatore dal 26/12. Mancano il circuito della corsia, i 5 stadi nei file veri e lr10 dal reset con i programmi nuovi | 05/01, con intoppi 11/01 | lr10 dal reset dà gli stessi risultati di Verilator, e sta nei limiti del core | altri semi. Se non ci sta ancora, **decide Mirco** (per esempio meno core) | Claude |
| 4 | **Cancello del 5,5× sulla carta:** sintesi alla taglia di lr10, e Verilator misurato da noi (§3) | **07/01**, con intoppi 16/01 | clock vero × programma vero ≥ 5,5 volte Verilator, cioè 109,8 kHz | **sulla carta siamo a 6,1 volte a 250 MHz, ma il clock non è provato: finché la sintesi non lo dà il cancello è chiuso** e le 30 sintesi non partono. **Regola (decisa da Claude, da rivedere), con la corsia:** da 236 MHz in su si va avanti; fra 227 e 236 si fanno solo le prime 10 sintesi e si aspetta lo scambio misurato; sotto 227 ci si ferma. Senza corsia le soglie sono 246 e 245. Se non passa: istruzioni più ricche; se non basta **decide Mirco** | **Mirco lancia** (Verilator: fatto il 25/12; le sintesi in §4), Claude fa il conto |
| 4b | **Usare le 32 vCPU, poi richiedere le 192** (`QUOTA-AWS.md`) | con il sì adesso: uso 30/12, risposta verso il 06/01, scambio su 8 FPGA 10/01. Un sì entro il 02/01 non sposta il lancio, se il clock è da 236 MHz in su | il motore piccolo e lo scambio girano su una F2 vera, e AWS dà le 192 | 48 vCPU (due FPGA), Oregon, supporto AWS, e più uso con la tappa 5 | **sì alle ore da Mirco**, che manda anche la domanda. Claude prepara tutto |
| 5 | **Una FPGA vera:** 30 sintesi a blocchi, poi PicoRV32 e Rocket sulla scheda | 30/01, con intoppi 09/02 | stessi risultati di Verilator a ogni ciclo | catena della fase 3 | **sì alla spesa e accesso AWS da Mirco** |
| 6 | **Otto FPGA: IL NUMERO** | **13/02**, con intoppi 16/03; revisioni 15/02, 18/03 | **≥ 5,5×, misurato come in §3** | si lavora sul compilatore e si rimisura, fino al 16/04. Poi decide Mirco | **quota 192, sì alla spesa e accesso AWS da Mirco** |
| 7 | **UVM sul motore vero** | 25/02, con intoppi 28/03 | stesso esito del banco con Verilator e con le FPGA; banco compreso, almeno **4×** il miglior Verilator e costo più basso, sul test di riferimento (8 ore, chip come lr10: è l'obiettivo 2 del piano). Il **5× contro VCS** si prova dopo, con il primo cliente che ha la licenza, prima di vendergli | si alleggeriscono ancora i pacchetti, o si parte dai test con il banco leggero. Sotto 4× **decide Mirco** | **sì alla spesa e accesso AWS da Mirco** |
| 7b | **Prova su chip diversi** (`PROVA-300-CHIP.md`): 25 appena il traduttore è pulito, fino a 150 dopo la tappa 4, tutto sul modello e gratis; sulle FPGA solo dopo la tappa 6 | primi 25: 06/01, con intoppi 14/01; esame 02/03, con intoppi 12/04 | esame su 60 chip mai visti, 12 grandi: 0 sbagliati, al massimo 1 fermo | si corregge la causa, si rifà tutto, secondo esame con altri 60 chip, se i grandi bastano | Claude; **sì ai soldi da Mirco** |
| 8 | **Prodotto e lancio:** riga di comando, CI, prova di un estraneo, sito, vendita | **09/03**, con intoppi 20/04 | un estraneo lo usa senza aiuto | si corregge dove si è fermato, e si riprova | Claude prepara, **Mirco dice "live"** |

Le tappe 1-4 si sovrappongono: per questo la 3 e la 4 chiudono quasi insieme (la sintesi parte appena il circuito nuovo e lr10 compilato per quel circuito sono pronti). Dalla 5 in poi vanno in fila, tranne la 7b: i primi 25 chip partono appena il traduttore è pulito, gli altri dopo la tappa 4.

**Aggiornamento del 25/12, mattina (le date che cita sono quelle di prima, superate da quelle in cima)** (`../lavori-lanciabili/CONTROLLO-25-12-lr10-97-core.md` e `CONTROLLO-25-12-memorie.md`):
- **Finiti:** lr10 con memoria e programma dentro il motore, con tutti i 97 core al lavoro, uguale a Verilator nel modello (M1, era previsto il 29/12); il riporto dello scambio e delle memorie URAM nei file veri (EB); la coda degli invii nelle LUT (K1); le memorie riempite da file, in copia (MF).
- **Partiti:** le memorie oltre 64 KiB in copia (BM), senza più aspettare il compilatore; i guasti di lr10 che nessuna prova vede (LF), da chiudere prima di compilare lr10 nella forma finale (L1). Stima 2-3 giorni, 6 con intoppi: fino a 8 non sposta il lancio.
- **Le memorie da file entrano nei file veri in tre volte (GA, GB, GC), con un thread solo.** La prima va prima dell'ultimo pezzo del compilatore (A3) e può farlo aspettare **un giorno al massimo**. Quel giorno è sulla strada più lunga: per questo **il lancio passa dal 6 al 7 marzo** e il numero dal 10 all'11 febbraio. Se l'innesto si fa lo stesso giorno in cui chiude il compilatore, tornano il 6 marzo e il 10 febbraio.
- **Con intoppi va meglio:** lr10 già finito non fa più aspettare la misura di Verilator e la prova su una FPGA vera, che nel conto con intoppi erano sulla strada più lunga. Il lancio passa dal 21 al **15 aprile**, un giorno dentro i 4 mesi.
- **Prima della sintesi di lr10** manca lr10 compilato nella forma finale, dopo la strada nuova. L'orologio nei file veri e la misura di Verilator sono fatti.

**Aggiornamento del 25/12, mezzogiorno:**
- **Verilator misurato da noi su lr10: 19,96 kHz** (V1). La misura è costata fra 3,63 e 5,67 € (STIMATO dal tempo di accensione). Non va rilanciata: il sì era per una misura sola.
- **Chiusi anche, tutti a 0 €:** i lotti e gli invii anticipati del compilatore (A1, A2); la prima volta delle memorie da file nei file veri (GA); l'orologio scelto per i core nei file veri (E3, EG); UVM fino a G4 (U1, U2); le prove più severe per lr10 (LF).

**Aggiornamento del 26/12, mattina:**
- **Finiti, a 0 €:** ritardi permessi e corsia nel compilatore, con i programmi interi di lr10 per 8 FPGA; la prova su più divisioni (la corsia fa il 7,4% in più sulla divisione migliore: la regola del 5% è passata; il 3,7% se lo scambio è lento); le memorie oltre 64 KiB nei file veri; registri interni e casi difficili di UVM.
- **Partito:** il circuito della corsia, con il sì di Mirco.
- **Pronti a partire, a 0 €:** cinque lavori scelti con gstack, `../lavori-lanciabili/CONTROLLO-26-12.md`.
- **Il lavoro A3 del compilatore** non è più nel conto: la parte grande, i programmi per più FPGA, l'ha scritta il lavoro della corsia. Se manca qualcosa lo mostra lr10 dal reset alla fine, che ha 7 giorni di margine.

**Aggiornamento del 25/12, sera (date e ordine superati da quelli in cima):**
- **Chiusi anche, a 0 €:** programma host, provato in simulazione; meno Block RAM; memorie da file, seconda volta; memorie oltre 64 KiB, in copia; pacchetti UVM attaccati al motore, nel modello; banco UVM di riferimento.
- **Partiti:** ritardi permessi e corsia nel compilatore (sì di Mirco). Il circuito piccolo per una FPGA è quasi finito.
- **Ordine nuovo:** compilatore, prova su tre divisioni, circuito della corsia **se Mirco dice sì**, clock, innesto nei file veri, sintesi di lr10. La corsia non è più in fondo alla lista (§6).
- **Il lavoro A3 del compilatore** (5 giorni) aspetta la corsia nel compilatore e gira accanto al circuito: può arrivare 7 giorni tardi senza spostare il lancio. Il traduttore ne ha 35, 29 con intoppi (`slack.txt`).

**SOSPESA: la sintesi a 324 core proposta per il 31/12** (`../lavori-lanciabili/CONTROLLO-25-12-k1-sintesi.md`). Il circuito cambia con i 5 stadi e la corsia: si aspettano quelli, e la sostituisce la sintesi di lr10, da lanciare verso il 05/01. Adesso non c'è niente da lanciare. Quello che segue è la proposta com'era, con i conti sul Verilator vecchio.
- **Che cosa ci dice:** se 324 core stanno nella FPGA e a che clock. È la risposta che manca di più: per il 5,5× sulla carta servono 190-198 MHz con 324 core, se i programmi mandano i dati presto; se li mandano alla fine 244-251. Se Verilator va il 6% più veloce (non confermato) servono 201-210 invece di 190-198: per questo la sintesi chiede 210 (STIMATI).
- **Prima servono:** la misura di Verilator finita; l'orologio più lento nei file veri (29/12) e un lavoro nuovo a 0 €, partito il 25/12, che riduce le Block RAM, le memorie piccole della FPGA: a 324 core dal 95% all'85%, con la logica dall'81% all'86-88% (Yosys, STIMATO per Vivado). In copia 27/12, o 28/12; nei file veri 30/12.
- **Quando:** verso il 31/12, o il 02/01 (STIMATO). La seconda data conta due giorni di ritardo: uno perché Verilator finisce tardi, uno nella sintesi. Non conta un secondo lancio. La lancia Mirco; i comandi non ci sono ancora, li prepara quel lavoro.
- **Costo:** tipico 8,43 €, massimo 17,40 € (STIMATI), dentro le 5 sintesi e i 75 € già approvati. Usa la sintesi di riserva: rilanciarla, o rifare quella di lr10 dopo un intoppo, chiede un altro sì.
- **Cambia l'ordine del piano:** `PIANO-v4.md` compila prima lr10. Se poi taglia e circuito restano quelli, vale anche come sintesi di lr10 e se ne paga una in meno: allora il lancio potrebbe tornare al 6 marzo (STIMATO). Se cambiano, per esempio perché scegli la corsia (§6), se ne paga una in più.
- **Le date non cambiano:** 7 marzo, e 15 aprile con intoppi, con il sì e con il no. Il lancio si sposta solo se il risultato arriva dopo il 3 gennaio.

**Nella tappa 8, prima della vendita e non prima (deciso da Mirco il 24/12):**
- rendere privati motore e compilatore; fino al lancio il repository resta pubblico;
- sostituire KaHyPar (GPL 3, rischio alla consegna al cliente), dopo aver provato Mt-KaHyPar (MIT).

**UVM corre accanto al motore da oggi, non dopo.** È gratis fino alla tappa 7:

| Passo UVM | Fine (STIMATO) | Perché |
| --- | --- | --- |
| G1-G4, il guscio che collega il banco al motore | **fatto il 25/12** | il pezzo senza cui UVM non gira |
| P0 e P1, dentro G4 | **fatti il 25/12** | il guscio resta adatto anche a VCS, Xcelium e Questa (Piano B, deciso da Mirco il 19/12) |
| P2, prova nel simulatore di Vivado | 1 o 2 giorni dopo il sì | primo simulatore diverso da Verilator. Serve un sì (§4) |
| Guscio con reset asincrono e più clock | 26/12, o 27/12: è alle ultime revisioni | oggi il guscio si ferma lì, e quasi tutti i chip veri li hanno |
| Banco UVM di riferimento per lr10 | **fatto il 25/12** | scelto e fatto girare sul nostro guscio, in Verilator. Non ancora sul motore vero |
| U3-U5b, registri interni e casi difficili | **fatto il 25/12** | i banchi veri li usano |
| U5, banchi UVM pubblici sul modello gratis | 05/01, o 14/01: aspetta il traduttore | la prima prova vera, **prima** di chiedere i soldi della tappa 6. Oggi dei tre banchi provati solo uno passa il convertitore |
| **Pacchetti UVM** | **attaccati al motore il 25/12, nel modello** | alzano la velocità che vede il cliente. Per il 4× con 22 agenti serve un motore da almeno 5,40×, con un agente 4,89× (STIMATO, `../uvm-attach/`) |
| **Memorie riempite da file** (sì di Mirco, 24/12), prima in copia e poi nei file veri | **in copia: fatte il 25/12**; nei file veri in tre volte: prima e seconda **fatte il 25/12**, la terza 03/01, o 10/01 | molti chip leggono il loro programma da un file all'accensione. La prima volta (contratti, compilatore, modelli) dopo i lotti del compilatore; la seconda (UVM, core, host) dopo UVM G4, programma host e orologio; la terza (traduttore) per ultima |
| **Memorie più grandi di 64 KiB divise fra più core** | **in copia: fatte il 25/12**; **nei file veri: fatte il 25/12** | un core del motore tiene al massimo 64 KiB, e il compilatore divide quelle più grandi. Il programma host ancora le rifiuta, come quelle riempite da file: è un lavoro nuovo a 0 €, 07/01 o 16/01, che serve prima dei chip sulla FPGA vera. Serve a OpenTitan e ai chip grandi. È chiuso quando una memoria da 131.072 × 76 bit con un'immagine è uguale a Verilator dal ciclo 0, con 1 e con 2 FPGA, leggendo e scrivendo ai due lati di ogni confine fra i pezzi. Il limite di `legalizza.py` resta: alzarlo da solo fa perdere i bit alti dell'indirizzo senza avviso. Quanto rallenta il chip è misurato in `../big-memories/RISULTATI.md` |
| Stampa, fine del test, prove RISC-V sul modello | 14 giorni dopo il tuo sì | i test veri le usano. Quel lavoro l'hai fermato tu il 22/12: per questi serve ancora il tuo sì |
| Pacchetti UVM su lr10 intero, con il compilatore nuovo | 29/12, o 02/01 | dice se con il lavoro in più dei pacchetti il motore resta sopra 5,40× |
| Guscio sulla FPGA vera | 18/02, o 21/03 | collega il banco alle 8 schede, dentro la tappa 7 |
| **OpenTitan come misura contro VCS** (`../opentitan/PIANO.md`), da O1a a O3 sul modello | **O1a fatta il 24/12:** Verilator fa al meglio 24,6 kHz (`../opentitan/RISULTATI-O1a.md`). O1b aspetta il traduttore con meno memoria; O2 dopo la tappa 1, le memorie da file e le memorie grandi; O3 dopo la tappa 3 | chip vero con le ore di VCS già pubblicate: dice se siamo nell'ordine di grandezza giusto, non prova il 5×. Contro Verilator la soglia su questo chip va da 2,1× se sta in una FPGA a 4,3× se ne servono otto (STIMATO, test da 4 ore); la nostra velocità lì non è ancora stimata. Il 5,5× deciso da Mirco non cambia: vale per il motore da solo su lr10 con 8 FPGA. O4, sulle FPGA, dopo la tappa 5 o 6 e solo con un sì di Mirco |
| P3, prova con VCS, Xcelium o Questa | da decidere | serve una licenza: costo e sì a parte |

Perché il Piano B conta: su 280 aziende guardate, 18 nominano Verilator e 83 nominano UVM o un simulatore a pagamento senza Verilator (`mercato/MERCATO.md`). Il Piano B è la strada per arrivarci, ma **non è provato**: se le licenze del cliente si possono usare su AWS non è verificato, e quante aziende pagherebbero non si sa. Quindi le 83 non sono ancora il nostro mercato.

## 3. Dove e come si prova il 5,5×
| Momento | Che cosa dice davvero | Prova il 5,5×? |
| --- | --- | --- |
| Oggi | sulla carta 6,1 volte a 250 MHz con la corsia e 306 core, 5,6 senza e 324 core (cicli MISURATI, clock STIMATO, contro Verilator misurato da noi) | no |
| Tappa 2, sintesi del 24/12 | **229,9 MHz** con 64 core. Se il clock restasse questo si farebbero 5,6 volte con la corsia e 5,2 senza (STIMATO, programmi del 26/12) | no |
| Tappa 4, sintesi di lr10 | clock vero con il numero vero di core; lo scambio fra FPGA è ancora stimato | no, ma dice se vale la pena spendere |
| Tappa 5, una FPGA | che i risultati sono giusti sulla scheda | no |
| **Tappa 6, otto FPGA** | **la velocità misurata** | **sì, è l'unica** |

**Quanto clock serve per 5,5×:** con i programmi del 26/12, 227 MHz con la corsia e 245 senza; 236 e 246 se lo scambio è lento. **Prima, con i programmi del 25/12** (superati; STIMATO, `lab/rtl-fpga/tabella-di-marcia/clock55.txt`, rifatto il 25/12 con Verilator a 19,96 kHz; conto senza la memoria di lr10. Sono minimi: sopra i 250 MHz lo scambio pesa di più):

| Programma di lr10 | Clock per 5,5× | A 140 MHz faremmo |
| --- | --- | --- |
| nuovo, manda i dati prima | almeno 282-381 MHz | 2,0-2,7× |
| nuovo, manda i dati alla fine | almeno 429-566 MHz | 1,4-1,8× |

Il motore non passa i 250 MHz: con quei programmi il 5,5× non c'era in nessuna riga. Per questo si è costruita la strada nuova.

**Proposta: per far partire le 30 sintesi conta il 5,5×, non i 140 MHz del 3×.** Con 140 MHz si farebbero al massimo 3,4 volte. Il conto si rifà con il clock vero della sintesi di lr10.

**Rischio da sapere prima di pagare la tappa 5:** le 30 sintesi partono verso l'08/01. Se il sì alle 32 vCPU arriva entro il 02/01, a quel punto si sa già come va lo scambio su **una** FPGA vera. Il freno resta: dopo 10 sintesi (circa 100 €) ci si ferma e si guarda quella misura. Se va male, le altre 20 non partono. Lo scambio su **8** FPGA si guarda anche, se c'è già: per averlo in tempo senza aspettare il sì deve arrivare entro il 27/12 circa.

**Come si misura nella tappa 6** (deciso da Claude, da rivedere):
- chip lr10 (97 core), acceso dal reset con un programma vero, su una f2.48xlarge;
- a ogni ciclo le uscite sono uguali a quelle di Verilator, se no il numero non vale. Il controllo si fa in una corsa a parte, con lo stesso programma; nella corsa a tempo si confronta lo stato finale, così il controllo non rallenta il motore;
- almeno 3 corse, si prende quella di mezzo. Il tempo di compilazione si scrive accanto, non dentro;
- il confronto è con **il più veloce fra il Verilator misurato da noi (19,96 kHz) e quello dell'articolo di Parendi (9,27)**: vale quindi 19,96, e il 5,5× è **109,8 kHz**.

**Il numero di Verilator l'abbiamo misurato noi il 25/12:** 19,96 kHz su lr10, con 64 thread su un server AMD da 64 core (c8a.16xlarge). È 2,15 volte quello dell'articolo, che era su un server Xeon del 2021 con una versione vecchia di Verilator. Quanto pesa ogni causa non è stabilito (`../verilator-lr10/RISULTATI-MISURA.md`).

**Primo dato misurato (24/12 sera, `../uvm-packets/RISULTATI.md`):** con 22 agenti il banco di oggi, corretto, costa 17,1 µs per ciclo; con i pacchetti il lavoro di UVM costa 0,8-1,8 µs (da circa 10 a 20 volte meno), o 10,5 con la regola prudente (1,6 volte meno). Il conto di quel lavoro sul 4× contro Verilator usava i 9,27 kHz e **va rifatto**: con un Verilator più veloce il banco e i viaggi pesano di più. Il banco è misurato in Verilator e portato su lr10 come stima, senza il motore vero.

**Che cosa vede un cliente con UVM** (STIMATO, `uvm55.txt`, rifatto il 25/12 con Verilator a 19,96 kHz; contro Verilator con gli stessi pacchetti, il confronto più duro. I pacchetti sono contati come banco 4 volte più leggero, un'ipotesi. Il numero basso è con viaggi lenti fra computer e FPGA):

| Motore | Banco che pesa il 20%: senza pacchetti, con | Banco che pesa il 50%: senza, con |
| --- | --- | --- |
| 3× (circa quello del 25/12 sulla carta) | 1,6-2,1×, 2,4-2,7× | 1,3-1,5×, 2,0-2,1× |
| 5,5× | 2,0-2,9×, 3,6-4,3× | 1,4-1,7×, 2,6-2,9× |
| 7,8× | 2,2-3,3×, 4,4-5,6× | 1,5-1,8×, 2,9-3,3× |

Il motivo: il banco UVM gira sulla CPU, e quella parte non la accelera nessuna FPGA. Per dare 5,5× **anche con UVM** servirebbe un motore da 7,65-12,38× con il banco al 20%; con il banco al 50% non ci si arriva con nessun motore.
**Deciso da Mirco il 24/12:** il 5,5× vale per il motore da solo; con UVM valgono 4× il miglior Verilator, misurato da noi, per andare da un cliente, e 5× VCS per vendere sul chip grande (prima era 2,45× Verilator, che era solo un pareggio). I numeri si scrivono sempre insieme.

## 4. Chi decide cosa
**Claude va avanti da solo, senza chiedere:**
- codice, prove, correzioni, revisioni, misure gratis, documenti, commit sul ramo `claude/agenti`;
- il passaggio da una tappa gratis alla successiva quando la prova è passata. **Quale lavoro può partire lo dice sempre una sessione gstack**, e se qualcosa può girare si fa girare (regole di Mirco del 24/12);
- la scelta fra core v4 e strada B, con la regola già scritta;
- le alternative gratis di ogni fase, tranne quelle elencate sotto;
- l'innesto del traduttore nel convertitore, dopo una revisione pulita e quando UVM ha finito (**proposta:** prima chiedeva un tuo sì. È gratis e si annulla);
- le bozze delle pagine del sito, una alla volta.

Ogni scelta fatta così è scritta come "deciso da Claude, da rivedere": puoi cambiarla quando vuoi.

**Serve Mirco.** Quello che si paga dopo il cancello (tappe 5-8) non parte finché sulla carta non c'è il 5,5×:

| Quando | Cosa | Costo STIMATO, tetto |
| --- | --- | --- |
| Aperta, **entro il 02/01** | sì a usare le 32 vCPU: corsa breve e circa 20 ore su una FPGA (`QUOTA-AWS.md`) | circa 48 €, tetto 73 €. Le 20 ore si tolgono dalla tappa 5; la sintesi che serve (9-20 €) è dentro le 5 già approvate; ne resta una di riserva |
| Finite le 20 ore, verso il 30/12 se il sì è adesso | mandare ad AWS il testo pronto per le 192 | 0 € |
| Se AWS dice ancora no | sì a chiedere 48, poi l'Oregon, poi un mese di supporto AWS | 0 € la domanda; misura con 2 FPGA 17,80 €; supporto 33 € |
| Fatto il 24/12 | sintesi di prova del core v4 lanciata e raccolta. Il riporto nei file veri, che doveva venire prima di un'altra sintesi, è chiuso dal 25/12 | dentro le 5 già approvate |
| Quando puoi | mandare il file intero della sintesi, che è sul tuo computer: dice qual è il filo più lento | 0 € |
| Fatto il 25/12 | misura di Verilator su lr10: 19,96 kHz. **Non va rilanciata** | spesi fra 3,63 e 5,67 € (STIMATO dal tempo di accensione; tetto 22,39 €). Nei totali qui sotto ne conto ancora 19 |
| Sospesa | sintesi a 324 core prima di compilare lr10 (§2): il circuito cambia, la sostituisce quella di lr10 | 0 € |
| Fine dicembre | sì a P2: un account AMD gratis, oppure AWS | 0 €, oppure 4-7 €, tetto 12 € |
| Entro il 01/02 | sì a riaprire stampa, fine del test e prove RISC-V sul modello | 0 € |
| Fatto | circuito della corsia: **sì di Mirco, 26/12** | 0 € |
| Verso il 05/01, con intoppi 11/01 | lanciare la sintesi di lr10 | 9-20 €, dentro le 5 da 75 € in tutto. Con la corsia dentro chiede un altro sì (`PIANO-v4.md`): lo chiedo quando il circuito è pronto. Se i 75 € finiscono, o serve una sesta sintesi, un altro ancora |
| Se capita | lr10 non sta nella FPGA, o il clock non basta | da vedere |
| Dopo il cancello (tappa 4) | sì alla fase 3: 30 sintesi e una FPGA. Con il sì, un accesso AWS limitato per Claude, **oppure** i comandi li incolli tu | 442 €, tetto 714 € |
| Quando arriva la quota | sì del giorno alla misura dello scambio su 8 FPGA | 78 €, tetto 129 €. Approvata, si riconferma il giorno stesso |
| Entro il 30/01, con intoppi 09/02 | sì alla fase 4: otto FPGA | 876 €, tetto 1.436 € |
| Solo se il numero è sotto 5,5× | sì a rimisurare dopo il lavoro sul compilatore | 267 €, dalla riserva |
| Metà febbraio | sì alla prova UVM sulle FPGA. I 178 € coprono solo 5 ore di 8 FPGA: tre corse del test da 8 ore ne vogliono circa 10, più Verilator. Sono circa 110 € in più, da confermare allora | 178 € + circa 110 €, tetto 294 € più quelle ore |
| Fatto | preparare i primi 25 chip: sì di Mirco, 24/12; pronti dal 25/12. Passarli dal traduttore è gratis e già nel piano | 0 € |
| Fatto | riaprire le memorie riempite da file: **sì di Mirco, 24/12**. In copia sono fatte dal 25/12 | 0 € |
| Metà febbraio | sì a far girare i chip sulle FPGA vere (tappa 7b) | 246 €, tetto 591 € |
| Fine febbraio | sì alla prova di un estraneo, e chi è | 178 €, tetto 294 € |
| Con il primo cliente, dopo il 4× | sì alla prova del 5× contro VCS, e chi paga le ore delle FPGA | 17,80 € l'ora per 8 FPGA; ore da stimare. Fuori dal totale |
| Solo con il permesso scritto del venditore | P3: licenza di VCS, Xcelium o Questa. Con le condizioni lette il confronto è vietato (`../obiettivo-uvm/VELOCITA-SIMULATORI-A-PAGAMENTO.md`) | da chiedere |
| Metà febbraio | prova in CI con i minuti gratis di GitHub Actions: non serve un sì (regola del 24/12) | 0 € |
| Prima del lancio | prezzo, chi firma le vendite (AWS Marketplace), "live" | – |

Totale stimato delle fasi: 1.752 € con IVA, più le 5 sintesi (fino a 75 €) e Verilator (19 €). Con i circa 110 € in più della prova UVM, la corsa breve sulle 32 vCPU (2,30 €, tetto 5,10 €) e la prova sui chip (246 €, tetto 591 €) fa circa 2.204 €. Il tetto con tutte le riserve è circa 4.618 € (i 110 € sono una stima, non un tetto). Restano fuori P2 su AWS (tetto 12 €), il supporto AWS (33 €) e le voci "da vedere" e "da chiedere" (`PIANO-v4.md` §7).
**Per disturbarti meno (proposta):** un sì per fase copre tutta la fase fino al suo tetto; se il tetto si avvicina mi fermo. E le 30 sintesi vanno a blocchi da 5: se il core è già a posto dopo 10, le altre non si pagano.
Restano sempre tue: toccare un thread che sta lavorando (messaggi, interruzioni, riavvii), cancellazioni, messaggi a persone o aziende, pagine pubbliche, `main`, cambio di prodotto o di cliente.

## 5. gstack, fase per fase
gstack ha un giro fisso. Ogni tappa lo fa tutto, e in più passa da un revisore esterno nuovo che vede solo i file.

| Fase di gstack | Comando | Da noi |
| --- | --- | --- |
| 1. Idea | `/office-hours` | già fatta (memo del 14/12). Si rifà solo per un'idea nuova |
| 2. Piano | `/plan-ceo-review`, `/plan-eng-review`, `/plan-design-review` per le pagine | prima di ogni tappa: si scrive la prova che la chiude, poi si costruisce |
| 3. Costruzione | – | codice in inglese, un lavoro per cartella |
| 4. Revisione | `/review` completa | giri finché non ci sono errori critici o alti |
| 5. Prova | `/qa` per sito e riga di comando; per il motore il confronto con Verilator a ogni ciclo | zero differenze |
| 6. Consegna | `/ship` | commit sul ramo. Pull request e `main` solo con il sì di Mirco |
| 7. Lancio | `/land-and-deploy`, `/canary` | solo tappa 8, con il "live" di Mirco |
| Se un lavoro finisce con problemi | la skill adatta, per esempio `/investigate` per un errore, `/plan-ceo-review` per una scelta di prodotto | prima gstack, poi si decide (regola di Mirco del 24/12) |
| 8. Bilancio | `/retro` | a fine tappa: cosa è cambiato, date e soldi rifatti, questa tabella aggiornata |

gstack qui non è installato: si leggono le sue istruzioni e si seguono (versione 1.114.1.0).

## 6. Lavori che non accorciano la strada
Restano nel piano, ma non devono rubare tempo alle tappe 1-7:
- la **corsia** (core speciale) **non è più qui**: è nella strada in cima, il circuito è partito il 26/12 con il sì di Mirco. La regola del 5% è passata: 7,4% in più sulla divisione migliore;
- i due viaggi in volo e la lettura senza campanello (idee 2 e 3 di `../speed-ideas/`): su lr10 oggi darebbero quasi niente. Restano in riserva per lo scambio lento e per i banchi che rispondono a ogni ciclo;
- cocotb, debug sulla FPGA, Dhrystone e CoreMark, confronto con Lotus: dopo il numero;
- due pezzi piccoli stanno dentro le tappe: il tempo "da modifica a test finito" nella 6 (N8), il pacchetto chiuso che non chiama casa nella 8 (N9).

## 7. Cosa ho verificato / cosa NON ho verificato
- **MISURATO:** Verilator su lr10, 19,96 kHz (25/12); i cicli dei programmi interi di lr10 per 8 FPGA (26/12, `../multi-fpga/RISULTATI.md`).
- **Verificato nei file del ramo:** stato dei 4 lavori, regole della sintesi, costi, dipendenze. Date e clock rifatti in due modi, con lo stesso risultato (`lab/rtl-fpga/tabella-di-marcia/`).
- **STIMATO:** tutte le date. Vengono dalle durate di `PIANO-v4.md` e di `RISULTATO-MENO-STADI-25-12.md`; alcune, che lì non ci sono, sono mie: quelle elencate in cima, gli intoppi della corsia, l'innesto della strada nuova (1 giorno), gli ultimi giorni del circuito piccolo, gli innesti delle memorie, il traduttore, l'attesa dei tuoi sì. Finora il lavoro sul motore è andato molto più veloce del piano, UVM più lento.
- **NON verificato:** il clock vero del core a 5 stadi, se 306 core con la corsia ci stanno, il circuito della corsia (non esiste ancora: i suoi programmi girano nell'interprete), quando finisce il traduttore nell'altro account (sul suo ramo dice che non è finito), lo scambio con 8 FPGA, lr10 dal reset alla fine con i programmi nuovi (oggi sono provati da stati a caso, per 30-100 cicli), un banco UVM vero sul nostro motore, quanto alleggeriscono i pacchetti con il motore vero (misurato solo in Verilator, §3), la velocità di Verilator su lr10 con più di 64 core, quanto uso delle 32 vCPU basta ad AWS per darne 192.
- **Le date non contano** le istruzioni più ricche, una fase bloccata a lungo, né il passaggio alla strada B (circa 5 giorni in più per lo scambio veloce).

## 8. Revisioni
gstack 1.114.1.0 (commit 225af30), letto e seguito a mano; revisore esterno = un'altra istanza di Claude con solo i file e la domanda. Critici / alti / medi / bassi.

| Giro | plan-ceo-review | plan-eng-review | Revisore esterno | Dopo |
| --- | --- | --- | --- | --- |
| 1 | 0 / 2 / 3 / 0 (`gstack/01`) | 0 / 2 / 3 / 2 (`gstack/02`) | 0 / 1 / 4 / 2 (`gstack/03`) | corretti tutti: memoria e programma di lr10, scambio nel cancello e prima delle 20 sintesi, Verilator il più veloce dei due, decisioni di Mirco rimesse a lui, corsia prima della sintesi, coda nelle LUT, quota normale, accesso AWS, tetto, orari. Aggiunta la condizione UVM di Mirco |
| 2 | 0 / 2 / 1 / 1 (`gstack/04`) | – | 0 / 1 / 2 / 2 (`gstack/05`) | corretti tutti: conti UVM rifatti con la formula di `soglie.py`; obiettivo 2 (2,45×) dentro la tappa 7; aggiunti banco di riferimento, U5, reset asincrono e più clock; alternative per la quota; sì mancanti |
| 3 | – | 0 / 0 / 2 / 4 **PULITO** (`gstack/06`) | 0 / 0 / 4 / 1 **PULITO** (`gstack/07`) | corretti tutti: due date per la quota, chip che gira da solo, viaggi lenti, guscio su FPGA, Verilator e sintesi mai insieme, ore vere della tappa 7, lavoro fermato da Mirco, Piano B non provato |
| 4, solo correzioni | – | – | 0 / 0 / 1 / 2 **PULITO** (`gstack/08`) | corretti tutti: totale con i 110 €, una cella UVM, una virgola. Aggiunte le regole di Mirco del 24/12 su thread, gstack e lavori da far partire |
| 5, versione breve | – | – | 0 / 1 / 2 / 1 (`gstack/09`) | corretti tutti in `SINTESI.md`: domanda aperta sul 5,5× con UVM, condizioni del 7,8-10,5×, misura dello scambio e altri sì, costo più basso |
| 6, versione breve | – | – | 0 / 0 / 0 / 1 **PULITO** (`gstack/10`) | corretto: accesso AWS per le tappe 5-8 |
| 7, quota AWS | – | 0 / 1 / 5 / 3 (`gstack/11`) | 0 / 1 / 1 / 4 (`gstack/12`) | corretti tutti: freno sulle 30 sintesi spostato a Q2, immagine FPGA e S3, ordine dei lavori, confronto con l'uso tardi rifatto, sintesi senza riserva, totali |
| 8, quota AWS | – | – | 0 / 0 / 0 / 1 **PULITO** (`gstack/13`) | corretto: aspettare lo scambio su 8 FPGA costa 10 giorni, non 14 |
| 9, prova su 300 chip | 0 / 3 / 3 / 3 (`gstack/14`) | – | 0 / 0 / 4 / 4 (`gstack/15`) | corretti tutti: cancello prima dell'esame, 500 chip, 10 UVM tenuti per l'esame, 100 esiti veri, tempi per i chip grandi, costi del secondo esame, memorie da file |
| 10, prova su 300 chip | – | – | 0 / 0 / 2 / 2 **PULITO** (`gstack/16`) | corretti: UVM anche nella riserva, ondata in più dichiarata, sì alle memorie da file, condizione sul 21 aprile |
| 11, prova sui chip, seconda versione | 0 / 1 / 8 / 1 (`gstack/17`) | – | 0 / 1 / 5 / 3 (`gstack/18`) | corretti tutti: grandi contati per nome e pochi per un secondo esame, soglie, banchi UVM ridotti a 25, scorta, giorni dei primi 25, reset, frasi per il cliente |
| 12, prova sui chip, seconda versione | – | – | 0 / 0 / 3 / 5 **PULITO** (`gstack/19`) | corretti tutti: soglia dei medi misurata, scorta di grandi, frasi dopo il secondo esame |
| 13, prova sui chip, rilettura finale | – | – | 0 / 0 / 0 / 0 **PULITO** (`gstack/20`) | niente da correggere |
| 14, condizione con UVM contro VCS | 0 / 1 / 5 / 4 (`gstack/21`) | – | 0 / 0 / 2 / 4 **PULITO** | corretti tutti: motore che serve per il 4×, due passaggi separati, prova del 5× senza data né costo, P3 solo con il permesso del venditore |
| 15, memorie da file e memorie grandi | – | 0 / 0 / 3 / 2 **PULITO** (`gstack/22`) | 0 / 0 / 0 / 2 **PULITO** | corretti tutti: prova di chiusura, velocità da misurare, l'innesto delle memorie grandi insieme a quelle da file, margini 11 e 33 giorni. Rilettura con un revisore nuovo: 0 / 0 / 0 / 2 **PULITO**, corretti |
| 16, sintesi fatta e riporto di E2 | – | 0 / 0 / 1 / 5 **PULITO** (`gstack/23`) | 0 / 0 / 2 / 2 **PULITO** | corretti tutti: la velocità sulla carta conta anche la memoria di lr10, date superate, nessuna sintesi prima del riporto |
| 17, aggiornamento del 25/12 | – | 0 / 0 / 1 / 4 **PULITO** (`gstack/24`) | 0 / 0 / 1 / 3 **PULITO** | corretti tutti: il sì a Verilator c'è già, che cosa manca prima della sintesi di lr10, margine delle memorie grandi 42 giorni |
| 18, proposta della sintesi a 324 core | – | 0 / 0 / 1 / 3 **PULITO** (`gstack/25`) | 0 / 0 / 2 / 2, riletto 0 / 0 / 0 / 3 **PULITO** | corretti tutti: un lancio solo contato, condizione dei 190-198 MHz, comandi nuovi di Verilator, quando le date si spostano |
| 19, Verilator misurato e date sospese | – | 0 / 0 / 4 / 2 **PULITO** (`gstack/26`) | 0 / 2 / 2 / 1, riletto 0 / 0 / 0 / 3 **PULITO** | corretti tutti: i due alti erano in `PIANO-v4.md`, clock per il 3× e margine rifatti con 19,96 kHz; i clock sopra 250 MHz sono minimi |
| 20, date nuove con la strada del 5,6× | 0 / 1 / 6 / 6 (`gstack/27`, con dentro anche `review`) | (stesso rapporto) | 0 / 1 / 4 / 2, riletto 0 / 0 / 2 / 0 **PULITO** | corretti tutti. I due alti: l'ordine fra A3 e la corsia, tenuto con il motivo e con le date se fosse al contrario; il sì alla sintesi con la corsia, rimesso. Fra i medi: altri sì con le loro scadenze, regola del 5% in cima, UVM con più clock dopo U3, scadenze per la corsia anticipata. Ultima rilettura 0 / 0 / 0 / 1 **PULITO**: aggiunti Vivado e il via ad A3. `compilatore-v4/PASSAGGIO.md` non è toccato: il sì di Mirco copre ritardi e corsia, non tutto A3 |
| 21, corsia partita e compilatore finito | 0 / 2 / 4 / 4 (`gstack/28`, con dentro anche `review`) | (stesso rapporto) | 0 / 1 / 1 / 2, riletto 0 / 0 / 2 / 1 **PULITO**, riletto 0 / 0 / 1 / 2 **PULITO**, riletto 0 / 0 / 0 / 2 **PULITO** | corretti tutti. I due alti: una data vecchia in `PROVA-300-CHIP.md`, e il lavoro che mancava sul programma host per le memorie da file e grandi. Fra i medi: regola del cancello fra 227 e 236 MHz con le date che slittano, scadenze e margini se la corsia si ferma, U5 dopo il traduttore |
