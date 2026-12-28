# I 106 guasti che la prova dello scambio non vedeva: risultati (26/12/2026)

**Sì: adesso ognuno dei 106 ha una classe decisa da una corsa, e nessun guasto che sbaglia in silenzio, o che tace, resta senza una prova.** Le prove nuove sono 84 e usano una sola FPGA "vera" fra FPGA finte, come si farà sulla scheda. Qui la FPGA "vera" è ancora simulata: nessuna prova è mai girata su una scheda. Spesa 0 €, nessuna macchina GitHub.

@TABLE@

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
- nessun guasto fa di peggio della sua classe in una delle prove degli altri guasti (@CROSS@ corse incrociate; restano fuori le prove lunghe e quelle con due orologi), né in corse a caso che nessuno ha scelto guardando un guasto (@STORMS@, `storm.py`: programmi, traffico, tempi e spegnimenti presi a sorte, sempre dentro il contratto, tranne l'attesa di 1 ms prima di riaccendere, qui molto più corta). Anche il circuito giusto le passa tutte;
- la velocità della memoria: tutte le prove sono rifatte anche con la memoria e i registri lenti come misurati sulla scheda nella fase 3a (letture da 288 a 416 cicli, un registro circa 240). Il circuito giusto le passa, e ogni guasto silenzioso o che tace, tolte le eccezioni, si vede ancora;
- i valori attesi delle prove: uguali a quelli del modello C++ del core (`drills_test.py`).

**NON verificato:**
- niente su una FPGA vera. Manca anche il collegamento fra queste prove (in Python) e la scheda: il banco usa solo cose che sulla scheda si possono fare, ma il programma che lo fa là non è scritto;
- la corsa di `small-cl` che poteva togliere qualche guasto dai 106 (51953681777, righe `STALE`) è stata annullata il 27/12 prima di finire: non c'è niente da leggere;
- la forma vera del circuito: le prove girano su 3 x 3 core. Ogni prova dice nel codice (`needs`) quali misure le servono;
- le prove con due orologi usano la coda vera fra i due lati, ma con un orologio solo: è il passaggio delle righe verso i core e dai core che si ferma un ciclo su cinque, oppure uno su due. I core calcolano a ogni ciclo;
- che cosa fa davvero il guscio di AWS quando si violano le sue regole (due letture con lo stesso numero, indirizzo che non è il primo byte scritto): AWS non lo scrive. Qui si suppone un rifiuto o una risposta persa.

## Le eccezioni: guasti che su una FPGA vera nessuno può provocare
Cinque guasti "tacciono", ma un programma su una FPGA vera non può provocarli o accorgersene. Quattro chiedono al guscio di AWS un comportamento che un programma non può chiedere; il quinto dice il falso per poche decine di cicli, meno di quanto dura una lettura. I primi quattro li vede una prova simulata; il quinto si vede solo confrontando ciclo per ciclo con il circuito giusto:

@EXCEPTIONS@

Altri quattro si fermano o si segnalano solo con il guscio di mezzo: più di 8 letture dei campanelli insieme, letture dei campanelli sempre davanti alle righe, indirizzo del campanello, e in parte `WLAST`.

## I nove che non si vedono
Per ognuno c'è la ragione, letta nel circuito, e prove fatte apposta per smentirla (25, `refute.py`), con lo stesso stimolo sul circuito giusto e su quello guasto, confrontati ciclo per ciclo. Le nove di oggi hanno resistito; una decima, scritta all'inizio per la coda verso sé stessa, è stata smentita durante le revisioni e il guasto adesso ha la sua prova. Due ragioni valgono solo per la forma di oggi: `DT = 2`, per due guasti del core.

@FORMAL@

## Limiti delle prove
- **La classe è la peggiore che ho visto, non la peggiore possibile.** Durante le revisioni una quindicina di guasti è passata da "si blocca", "tace" o "niente" a "sbaglia in silenzio", con un programma diverso. Per questo ho aggiunto le corse incrociate e quelle a caso; un programma ancora diverso potrebbe spostarne altri, fra quelli che tacciono e fra quelli che bloccano. La regola resta coperta: anche questi hanno una prova che li vede.
- **Scritture in volo senza limite.** Si vede solo se le conferme del guscio tardano più di 100-200 cicli; il banco di oggi le dà dopo 52 cicli circa. Se sulla scheda tardassero così, il guasto si vedrebbe anche là.
- **Registri letti piano.** Quasi metà delle corse delle prove legge i registri con 240 cicli di attesa, come una scheda vera; così anche metà delle corse a caso. Le corse incrociate e quelle di `refute.py` leggono senza attesa.
- **A tentativi.** Le prove `timing_...` hanno bisogno di un ciclo preciso, che dal computer non si può scegliere: ci arrivano provando più volte. La tabella dice in quante corse su quante hanno visto il guasto. Sulla scheda i tentativi necessari possono essere diversi.
- **FPGA finte che mentono.** Alcune prove vogliono che un'altra FPGA o l'host violi il contratto (messaggi sbagliati, crediti falsi, tabelle riscritte in corsa). Dicono che il circuito si difende, non che un programma normale ci arriverebbe.
- **Più di 8 letture dei campanelli.** Il guasto si ferma o dà un errore finché il guscio tiene in sospeso al massimo 32 letture, come AWS dichiara. Oltre, anche `stopped` potrebbe dire il falso: non provato.
- **Un guasto per volta.** Due guasti insieme non sono provati.

## Per chi usa queste prove
- `small-cl`: la forma sta in `shape.py`, e `needs` in `drills.py` dice che cosa chiede ogni prova. `not_shown.txt` non è stato toccato.
- Quando cambia il circuito: `check.py` rifiuta le corse salvate con un circuito diverso, quindi non si può citare per sbaglio una tabella vecchia.
- L'innesto in `f2-exchange-prep` è un lavoro a parte.

## Revisioni
@REVIEWS@
