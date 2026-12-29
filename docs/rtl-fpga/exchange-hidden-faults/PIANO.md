# I 106 guasti che lo scambio nasconde: piano corto (26/12/2026)

**Che cosa si fa:** per ognuno dei 106 guasti dello scambio e del core che i 24 programmi di `f2-exchange-prep` non mostrano, si dice con una corsa che danno fa; poi si scrivono prove nuove che li vedano con **una sola FPGA vera** fra FPGA finte. Costo 0 €, nessuna macchina GitHub finora. Incarico: `../lavori-lanciabili/CONTROLLO-26-12-scambio-host.md`, §1.

**Cosa vendiamo e a chi:** ore di simulazione di chip più veloci di Verilator, a startup di chip. Qui nessun numero di mercato.

## Cosa ha verificato / cosa NON ha verificato
- Verificato (letto): il circuito (`core-v4/rtl`, `scambio-pcim/rtl`), i 106 nomi e le modifiche, la ripetizione di oggi, il contratto `SCAMBIO.md`, il documento del guscio AWS (commit c0671419: errori SLVERR, limiti).
- Non verificato finché non gira: tutte le previsioni del §3. La classe di ogni guasto la decide la corsa, non questa tabella.
- Mai verificabile qui: una FPGA vera. Le prove girano su un'FPGA simulata (Verilator) messa al posto di quella vera.

## 1. Il banco
`board.py` e `bench/board.cpp`, nella cartella nuova `lab/rtl-fpga/exchange-hidden-faults/`. Il banco C++ include quello di `f2-exchange-prep` senza cambiarlo e aggiunge solo quello che un programma sul computer della scheda può fare davvero:

| cosa | sulla scheda vera |
|---|---|
| leggere e scrivere la porta dell'host del core, anche in corsa | registri attraverso il guscio |
| leggere e scrivere i registri dello scambio, anche accesi | registri attraverso il guscio |
| scrivere e leggere righe e campanelli nelle pagine | memoria del computer |
| aspettare; reset dei core; spegnere e riaccendere | come oggi |

Le FPGA finte sono in Python (`party.py`): dicono la verità, oppure sbagliano in un modo scelto (intestazioni, campanelli, crediti, testa tenuta indietro). Le prove non guardano mai dentro il circuito. Quando serve qualcosa che solo il guscio può dare (SLVERR, attese del bus) la prova lo dice nel nome: `bus_...`.

Il testo dei guasti viene sempre da `all_faults()`. Gli attesi vengono dal modello C++ del core, con `Recorded` di `f2-exchange-prep`.

**Limite da scrivere nei risultati:** le stesse prove si possono portare sulla scheda, ma il collegamento con la scheda vera qui non si scrive.

## 2. Come si decide la classe
Ogni prova (`drill`) finisce in uno di questi modi, deciso dal programma:
- **silenzioso**: un valore, un numero di lotto o lo stato finale è diverso dall'atteso e nessun registro d'errore è acceso;
- **tace**: l'FPGA doveva accendere un errore, rifiutare un comando o dire "non ho finito", e non lo fa;
- **si ferma o segnala**: la corsa si blocca o si accende un errore;
  Un contatore o un registro di stato che dice il falso è "tace", non "silenzioso".
- **tempi**: valori e ordine giusti, cambia quando succede;
- **niente**: nemmeno i segnali in uscita cambiano, ciclo per ciclo (confronto con il circuito giusto, stesso seme).

Un guasto prende la classe **peggiore** vista in una corsa. Per "tempi" e "niente" servono la ragione dal circuito e una prova fatta apposta per smentirla; se una delle due manca si scrive **dubbio**. Dove si può, il guasto si mette anche nelle prove matematiche del ramo `claude/extra-exchange-formal` (copiate, non unite): argomento forte, da solo non basta.

## 3. Le prove nuove, per ingrediente
I nomi dei guasti che ogni prova deve vedere stanno nel codice (`drills.py`, campo `sees`), e `check.py --plan` si ferma se uno dei 106 non è in nessuna prova: così la copertura si controlla dal primo giorno e non a mano.

| prova | che cosa fa | attesi |
|---|---|---|
| comandi in corsa | scritture e letture proibite, errori spenti uno a uno, registri riletti, memoria dichiarata da un core che non l'ha | contratto della porta: una scrittura è fatta, oppure rifiutata con un errore |
| programmi sbagliati | scontri x e y, due arrivi, coda vuota, piena, a secco, NOP oltre la fine, lotto oltre Q | il bit d'errore del contratto (come `caso_errori` del core) |
| partenze strane | j dispari, j vicino a 2^32, ingressi fermi, 65.541 Vcycle, parola di fermata riletta | modello del core, con j spostato: i valori non dipendono da j |
| messaggi sbagliati con CRC giusto | firma, mittente, 17 crediti, più lungo del campanello, campanello di altra sessione, testa e coda impossibili | contratto: non si prende niente; poi arriva quello giusto |
| registri proibiti | scritti da acceso; riacceso prima di `stopped`; partecipante spento, assente o se stesso; indirizzo del campanello di chi non c'è verso una pagina di guardia | errore 0 o 3, pagina intatta |
| anello pieno | la finta legge ma non restituisce la testa: messaggi, crediti, buffer e copie oltre Q al limite | modello |
| lotti rotti a metà | macchina ferma a metà lotto, tabella delle partenze riscritta, scambio spento e riacceso, crediti falsi che fanno girare la coda, lotto da 256 righe | errore 4, e il lotto dopo giusto |
| ripartenza subito | l'host scrive l'avvio alla cieca, più volte, mentre la macchina si ferma, con consegne, raccolta e crediti ancora in giro | modello |
| `idle` e `stopped` | si legge lo stato mentre qualcosa è ancora in giro; si spegne quando dice `idle` e si conta | contratto |
| periodi corti | migliaia di Vcycle corti con arrivi a fasi diverse; code che finiscono a ogni distanza dalla fine | modello |
| contatori e tempi | registri 19 e 23, cadenza e attesa a 65.535 contro l'orologio, un lotto bloccato non ferma i crediti degli altri | contratto e orologio |
| errore 6 | messaggio sbagliato per più di 3 × 2^18 cicli (786.432, più margine), e uno rimesso a posto seguito da altrettanto silenzio | errore 6 acceso, oppure spento |
| giro lungo | più di 65.536 righe verso un lettore | valori |
| `bus_...` | SLVERR, WLAST, scritture senza limite, campanello allineato a 64 byte | contratto del bus |

**Il momento.** Una lettura di registro sulla scheda dura circa 1 µs (0,97 misurato nella fase 3a), cioè circa 240 cicli: l'host non può scegliere il ciclo. Quindi: tutti i comandi passano da una funzione che tiene acceso il bus e ha una distanza minima dichiarata fra due scritture; le prove che hanno bisogno di un ciclo preciso (`timing_...`) ci arrivano a tentativi, e il risultato dice quanti tentativi su quanti hanno preso il guasto. Se un momento non si può prendere nemmeno a tentativi, il guasto va nei limiti.

**Eccezioni previste** (nessuno può provocarle su una FPGA vera): i tre SLVERR "creduti", perché chi risponde SLVERR con dati giusti può essere solo il guscio. BRESP e RRESP ignorati invece si possono provocare: per il documento AWS (`AWS_Shell_Interface_Specification.md`, "AXI4 Error Handling") il guscio risponde SLVERR anche a un indirizzo impossibile, e gli indirizzi li scrive l'host nei registri. Non provato su una FPGA vera.

## 4. Controlli
1. Ogni prova passa sul circuito giusto, con ogni FPGA al posto di quella vera e partendo dalle corse 65.527 e 32.759.
2. Ogni prova ha un ingrediente che si può togliere; senza, il guasto non si deve più vedere. Uno per gruppo.
3. `check.py` si ferma se un guasto dei 106 non ha riga, se la classe non viene da una corsa salvata (con il seme), o se un guasto "silenzioso" o "tace" non ha una prova valida su una FPGA vera. Una prova `bus_...` da sola **non** vale. L'unica eccezione ammessa è "nessuno può provocarlo su una FPGA vera", scritta con la prova simulata che lo vede; va anche nei limiti.
4. Alla fine tutto rifatto sul circuito che c'è allora su `claude/agenti`.
5. Per ogni programma nuovo è scritto di che misure ha bisogno (`needs`), così small-cl può rifarlo.

6. Quando la corsa 51953681777 di small-cl finisce si leggono le sue righe `STALE`.

## 5. Ordine
Banco; prove sui valori silenziosi; errori muti; il resto; tabella; controlli; revisioni; `RISULTATI.md`. Si salva sul ramo dopo ogni gruppo. `not_shown.txt` non si tocca. Se si trova un difetto vero del circuito: si riproduce, si scrive e si dice subito, senza correggerlo qui.

## Revisione del piano
Giro 1: skill gstack `plan-eng-review` (non pulito: 1 alto, 4 medi, 2 bassi) e revisore esterno (pulito: 3 medi, 1 basso), tutti e due solo con i file. Corretti tutti: il momento dei comandi (alto), la copertura per nome, la durata dell'errore 6, la regola delle eccezioni, gli attesi per riga, BRESP e RRESP, seme, prove matematiche, `STALE`.

**Dopo il giro 2 dei risultati si è cambiato metodo.** Due giri di fila hanno trovato lo stesso tipo di problema: guasti messi in una classe troppo leggera. Adesso non si aspetta più che li trovi un revisore: ogni guasto che non sbaglia già in silenzio passa anche su tutte le prove degli altri (`run_drills.py --cross`), e per ognuno di quelli che bloccano è scritto perché non dovrebbe poter sbagliare senza dirlo (`LOUD` in `check.py`); per ognuno di quelli che cambiano solo i tempi c'è la ragione e prove fatte per smentirla (`refute.py`). `check.py` si ferma se manca una di queste cose. Il giro 3 ha smentito due di quelle ragioni (`scolo` e `header of another one`): sono ragioni lette nel circuito, non dimostrazioni.

**Dopo il giro 4 si è aggiunto un altro metodo.** Anche quel giro ha trovato due classi troppo leggere e un'eccezione che non lo era. Le corse incrociate usano prove scritte guardando altri guasti; `storm.py` invece prende a sorte programma, traffico, tempi, anelli pieni e spegnimenti, sempre dentro il contratto, e li fa girare sul circuito giusto e su ogni guasto che non sbaglia già in silenzio. `check.py` si ferma se una di queste corse fa peggio della tabella.

**Dopo il giro 5** (revisore esterno pulito; gstack 2 alti) si è aggiunta la passata con la memoria misurata sulla scheda: due prove contavano su una memoria più veloce. Adesso `check.py` chiede che il circuito giusto passi e che ogni guasto dannoso si veda anche con quei tempi. Il giro 6 ha chiesto memoria lenta e registri lenti **insieme**: è quello che fa adesso `--measured`. Il giro 7 ha smentito un'eccezione (`idle` con un campanello ancora da suonare): con 8 FPGA il falso dura più di una lettura, e adesso il guasto ha la sua prova. Per questo le corse a sorte hanno anche 8 FPGA e messaggi senza lotti. `check.py --plan` conta le prove di oggi: i numeri scritti sopra sono quelli della partenza.
