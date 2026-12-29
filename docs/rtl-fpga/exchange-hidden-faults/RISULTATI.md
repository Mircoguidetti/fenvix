# I 106 guasti che la prova dello scambio non vedeva: risultati (29/12/2026)

**Sì: adesso ognuno dei 106 ha una classe decisa da una corsa, e ogni guasto che sbaglia in silenzio, o che tace, ha una prova che lo vede con una sola FPGA vera. Fanno eccezione 5 che tacciono e che su una scheda nessun programma può provocare o notare.** Le prove nuove sono 84 e usano una sola FPGA "vera" fra FPGA finte, come si farà sulla scheda. Qui la FPGA "vera" è ancora simulata: nessuna prova è mai girata su una scheda. Spesa 0 €, nessuna macchina GitHub.

| classe | guasti | |
|---|---|---|
| valore sbagliato in silenzio | 36 | tutti con una prova nuova |
| tace quando dovrebbe dare un errore | 38 | tutti con una prova nuova, tranne 5 eccezioni spiegate sotto |
| si blocca o accende un errore | 18 | tutti con una prova nuova che lo vede |
| cambia solo i tempi | 12 | 6 con una prova che misura i tempi, 6 solo con una ragione |
| non cambia niente che si possa vedere | 2 | solo con una ragione |
| totale | 106 | |

Uno per uno, con la corsa e quello che si vede: [`TABELLA.md`](TABELLA.md).

**La cosa più importante trovata: l'orologio dei core.** Due guasti non fanno danni se core e scambio hanno lo stesso orologio, come nella prova di oggi, che quindi non poteva accorgersene:
- "`rx_pronto` ignorato": con i core a 4/5 dell'orologio dello scambio (200 MHz contro 250; `small-cl` prevede 210) **perde righe e dà valori sbagliati in silenzio**;
- "coda verso sé stessa senza margine": a 4/5 non succede niente, a metà (125 contro 250) **un valore sbagliato entra nei core in silenzio**, con la corsa che finisce senza errori.

Per tutti e due c'è una prova apposta (`clocks_...`): va usata ogni volta che i due orologi sono diversi, e la seconda ogni volta che il rapporto scende.

**Una cosa da sapere sulla macchina.** Non controlla che un lotto abbia tutte le sue righe: guarda solo l'ultima. Oggi non è un difetto, perché il CRC protegge tutto quello che passa sul bus e le righe verso sé stessa hanno la loro coda con il margine. Ma se una riga si perde dopo il controllo del CRC, nessuno lo dice.

**Nel circuito giusto non ho trovato errori.** Passa tutte le prove nuove, con ogni FPGA al posto di quella vera e da tutte e due le partenze.

## Cosa ha verificato / cosa NON ha verificato
**Verificato, con programmi che si possono rilanciare:**
- la classe di ogni guasto: `TABELLA.md`, scritta da `check.py`, con la corsa, il seme e quello che si vede;
- la regola dell'incarico: `check.py` si ferma se manca un guasto, se una classe non viene da una corsa salvata, se un guasto silenzioso non ha una prova, se il circuito giusto non passa;
- il controllo di ogni prova: senza il suo ingrediente non vede più il guasto;
- nessun guasto fa di peggio della sua classe in una delle prove degli altri guasti (4.843 corse incrociate; restano fuori le prove lunghe e quelle con due orologi; in 1 la prova non è arrivata al suo momento e non dice niente), né in corse a caso che nessuno ha scelto guardando un guasto (1.278, `storm.py`: programmi, traffico, tempi e spegnimenti presi a sorte, sempre dentro il contratto, tranne l'attesa di 1 ms prima di riaccendere, qui molto più corta). Anche il circuito giusto le passa tutte;
- la velocità della memoria: tutte le prove sono rifatte anche con la memoria e i registri lenti come misurati sulla scheda nella fase 3a (letture da 288 a 416 cicli, un registro circa 240). Il circuito giusto le passa, e ogni guasto silenzioso o che tace, tolte le eccezioni, si vede ancora;
- i valori attesi delle prove: uguali a quelli del modello C++ del core (`drills_test.py`, 229 programmi, 2,1 milioni di parole).

**NON verificato:**
- niente su una FPGA vera. Manca anche il collegamento fra queste prove (in Python) e la scheda: il banco usa solo cose che sulla scheda si possono fare, ma il programma che lo fa là non è scritto;
- la corsa di `small-cl` che poteva togliere qualche guasto dai 106 (51953681777, righe `STALE`) è stata annullata il 27/12 prima di finire: non c'è niente da leggere;
- la forma vera del circuito: le prove girano su 3 x 3 core. Ogni prova dice nel codice (`needs`) quali misure le servono;
- le prove con due orologi usano la coda vera fra i due lati, ma con un orologio solo: è il passaggio delle righe verso i core e dai core che si ferma un ciclo su cinque, oppure uno su due. I core calcolano a ogni ciclo;
- che cosa fa davvero il guscio di AWS quando si violano le sue regole (due letture con lo stesso numero, indirizzo che non è il primo byte scritto): AWS non lo scrive. Qui si suppone un rifiuto o una risposta persa.

## Le eccezioni: guasti che su una FPGA vera nessuno può provocare
Cinque guasti "tacciono", ma un programma su una FPGA vera non può provocarli o accorgersene. Quattro chiedono al guscio di AWS un comportamento che un programma non può chiedere; il quinto dice il falso per poche decine di cicli, meno di quanto dura una lettura. I primi quattro li vede una prova simulata; il quinto si vede solo confrontando ciclo per ciclo con il circuito giusto:

- exchange, a poll with SLVERR believed: solo il guscio può rispondere SLVERR con dati giusti;
- exchange, a header with SLVERR believed: solo il guscio può rispondere SLVERR con dati giusti;
- exchange, a line with SLVERR believed: solo il guscio può rispondere SLVERR con dati giusti;
- exchange, writes in flight without a limit: serve che il guscio tenga in sospeso 64 scritture senza confermarle;
- exchange, `idle` with lines queued for itself: il falso dura poche decine di cicli, e una lettura sulla scheda circa 240: quando la risposta arriva è già vero; si vede solo confrontando ciclo per ciclo con il circuito giusto (`clocks_half_status_while_lines_for_itself_wait`).

Altri quattro si fermano o si segnalano solo con il guscio di mezzo: più di 8 letture dei campanelli insieme, letture dei campanelli sempre davanti alle righe, indirizzo del campanello, e in parte `WLAST`.

## I nove che non si vedono
Per ognuno c'è la ragione, letta nel circuito, e prove fatte apposta per smentirla (25, `refute.py`), con lo stesso stimolo sul circuito giusto e su quello guasto, confrontati ciclo per ciclo. Le nove di oggi hanno resistito; una decima, scritta all'inizio per la coda verso sé stessa, è stata smentita durante le revisioni e il guasto adesso ha la sua prova. Due ragioni valgono solo per la forma di oggi: `DT = 2`, per due guasti del core.

**Anche le prove matematiche** del ramo `claude/extra-exchange-formal`, rifatte con il guasto dentro (`formal.py`), per i primi 12-22 cicli dopo il reset. Valgono come argomento in più, non come dimostrazione. Prima, il circuito giusto: passa in quattro moduli su cinque (consegna, raccolta, passo, scambio); per il quinto, quello che spedisce, vedi la riga di `stopped`.

| guasto | con il guasto dentro |
|---|---|
| `idle` con righe per sé stessa in coda | passa ancora |
| consegna: ferma non guarda i registri verso i core | passa ancora |
| righe alla macchina da spento | si rompono tre proprietà interne: una dice proprio che da spento non deve uscire niente |
| apertura prima del tempo | si rompe la proprietà che dice in che ciclo deve arrivare l'apertura |
| raccolta: vuota con un passo in viaggio | il programma trova un caso contrario, ma si ferma per un errore suo prima di dire quale proprietà si rompe |
| consegna: decide coi confronti di prima (j), e (j, ingressi) | come sopra |
| `stopped` con scritture a metà | si rompe la proprietà che dice che da fermo nessun indirizzo sta uscendo (ciclo 5): è il primo ciclo dopo lo spegnimento, quello che la ragione già ammette. Il circuito giusto passa quel ciclo, ma la sua prova intera non finisce in 15 minuti (lanciata a parte, non da `formal.py`) |
| host: fermo un ciclo prima dei core | non provato: quel ramo non ha una prova per quel modulo |

Una proprietà rotta non vuol dire un danno: parlano di ogni segnale in ogni ciclo, e il guasto cambia proprio quel segnale. Dice però che per quei guasti la matematica non aiuta, e restano la ragione e le prove fatte per smentirla.

## Limiti delle prove
- **La classe è la peggiore che ho visto, non la peggiore possibile.** Durante le revisioni una quindicina di guasti è passata da "si blocca", "tace" o "niente" a "sbaglia in silenzio", con un programma diverso. Per questo ho aggiunto le corse incrociate e quelle a caso; un programma ancora diverso potrebbe spostarne altri, fra quelli che tacciono e fra quelli che bloccano. La regola resta coperta: anche questi hanno una prova che li vede.
- **Scritture in volo senza limite.** Si vede solo se le conferme del guscio tardano più di 200-300 cicli; il banco di oggi le dà dopo 52 cicli circa. Se sulla scheda tardassero così, il guasto si vedrebbe anche là.
- **Registri letti piano.** Quasi metà delle corse delle prove legge i registri con 240 cicli di attesa, come una scheda vera; così anche due terzi delle corse a caso (quelle con 8 FPGA tutte, e solo dalla partenza 65527). Le corse incrociate e quelle di `refute.py` leggono senza attesa.
- **A tentativi.** Le prove `timing_...` hanno bisogno di un ciclo preciso, che dal computer non si può scegliere: ci arrivano provando più volte. La tabella dice in quante corse su quante hanno visto il guasto. Sulla scheda i tentativi necessari possono essere diversi.
- **FPGA finte che mentono.** Alcune prove vogliono che un'altra FPGA o l'host violi il contratto (messaggi sbagliati, crediti falsi, tabelle riscritte in corsa). Dicono che il circuito si difende, non che un programma normale ci arriverebbe.
- **Più di 8 letture dei campanelli.** Il guasto si ferma o dà un errore finché il guscio tiene in sospeso al massimo 32 letture, come AWS dichiara. Oltre, anche `stopped` potrebbe dire il falso: non provato.
- **Un guasto per volta.** Due guasti insieme non sono provati.

## Per chi usa queste prove
- `small-cl`: la forma sta in `shape.py`, e `needs` in `drills.py` dice che cosa chiede ogni prova. `not_shown.txt` non è stato toccato.
- Quando cambia il circuito: `check.py` rifiuta le corse salvate con un circuito diverso, quindi non si può citare per sbaglio una tabella vecchia.
- L'innesto in `f2-exchange-prep` è un lavoro a parte.

## Revisioni
Ogni giro: skill gstack `review` completa, con tutti gli specialisti, e un revisore esterno nuovo (un'altra istanza di Claude, con solo i file e la domanda; Codex non è installato). Rilievi provati: critici / alti / medi / bassi.

| giro | gstack | revisore esterno |
|---|---|---|
| 1 | 0 / 2 / 3 / 1 | 0 / 1 / 0 / 2 |
| 2 | 0 / 2 / 3 / 3 | 0 / 2 / 1 / 2 |
| 3 | 0 / 3 / 3 / 0 | 0 / 3 / 1 / 1 |
| 4 | 0 / 1 / 1 / 5 | 0 / 1 / 0 / 2 |
| 5 | 0 / 2 / 1 / 1 | pulito: 0 / 0 / 0 / 2 |
| 6 | 0 / 1 / 2 / 1 | 0 / 1 / 0 / 1 |
| 7 | 0 / 2 / 1 / 1 | 0 / 1 / 0 / 1 |
| 8 | **pulito: 0 / 0 / 0 / 1** | **pulito: 0 / 0 / 0 / 2** |
| 9, solo risultati e ultime modifiche | **pulito: 0 / 0 / 1 / 2** | **pulito: 0 / 0 / 1 / 4** |

Tutti corretti o scritti nei limiti. Il metodo è cambiato tre volte, quando tornava lo stesso tipo di problema: corse incrociate (dopo il giro 2), corse a sorte (dopo il 4), tempi misurati sulla scheda (dopo il 5 e il 6). Le correzioni del giro 9 sono state rilette da un revisore nuovo: pulito, 0 / 0 / 0 / 2, e i due bassi sono corretti.
