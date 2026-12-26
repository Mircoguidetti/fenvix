# I 106 guasti che la prova dello scambio non vedeva: risultati (26/12/2026)

**Sì: adesso ognuno dei 106 ha una classe decisa da una corsa, e nessun guasto che sbaglia in silenzio, o che tace, resta senza una prova.** Le prove nuove sono 73 e usano una sola FPGA "vera" fra FPGA finte, come si farà sulla scheda. Qui la FPGA "vera" è ancora simulata: nessuna prova è mai girata su una scheda. Spesa 0 €, nessuna macchina GitHub.

@TABLE@

**La cosa più importante trovata.** Il guasto "`rx_pronto` ignorato" non fa niente se core e scambio hanno lo stesso orologio. Se i core sono più lenti (200 MHz contro 250, com'è previsto con `CROSSING = 1`) fa **perdere righe e dà valori sbagliati in silenzio**. La prova di oggi ha un orologio solo e non poteva accorgersene. C'è una prova apposta (`clocks_more_lines_than_the_queue_holds`): va usata ogni volta che i due orologi sono diversi.

**Nel circuito giusto non ho trovato errori.** Passa tutte le prove nuove, con ogni FPGA al posto di quella vera e da tutte e due le partenze.

## Cosa ha verificato / cosa NON ha verificato
**Verificato, con programmi che si possono rilanciare:**
- la classe di ogni guasto: `TABELLA.md`, scritta da `check.py`, con la corsa, il seme e quello che si vede;
- la regola dell'incarico: `check.py` si ferma se manca un guasto, se una classe non viene da una corsa salvata, se un guasto silenzioso non ha una prova, se il circuito giusto non passa;
- il controllo di ogni prova: senza il suo ingrediente non vede più il guasto;
- i valori attesi delle prove: uguali a quelli del modello C++ del core (`drills_test.py`).

**NON verificato:**
- niente su una FPGA vera. Manca anche il collegamento fra queste prove (in Python) e la scheda: il banco usa solo cose che sulla scheda si possono fare, ma il programma che lo fa là non è scritto;
- la forma vera del circuito: le prove girano su 3 x 3 core. Ogni prova dice nel codice (`needs`) quali misure le servono;
- le prove con due orologi usano la coda vera fra i due lati, ma con un orologio solo che per i core salta un ciclo su cinque;
- che cosa fa davvero il guscio di AWS quando si violano le sue regole (due letture con lo stesso numero, indirizzo che non è il primo byte scritto): AWS non lo scrive. Qui si suppone un rifiuto o una risposta persa.

## Le eccezioni: guasti che su una FPGA vera nessuno può provocare
Cinque guasti "tacciono", ma solo se il guscio di AWS si comporta in un modo che un programma non può chiedere. Li vede una prova simulata (nome `bus_...`):

@EXCEPTIONS@

Altri quattro si fermano o si segnalano solo con il guscio di mezzo: più di 8 letture dei campanelli insieme, letture dei campanelli sempre davanti alle righe, indirizzo del campanello, e in parte `WLAST`.

## I dieci che non si vedono
Per ognuno c'è la ragione, letta nel circuito, e prove fatte apposta per smentirla (21 in tutto, `refute.py`), con lo stesso stimolo sul circuito giusto e su quello guasto, confrontati ciclo per ciclo. Nessuna ragione è stata smentita. Tre ragioni valgono solo per la forma di oggi: `DT = 2` per due guasti del core, e un orologio solo (oppure 4 cicli su 5) per la coda verso sé stessa.

@FORMAL@

## Limiti delle prove
- **A tentativi.** Le prove `timing_...` hanno bisogno di un ciclo preciso, che dal computer non si può scegliere: ci arrivano provando più volte. La tabella dice in quante corse su quante hanno visto il guasto. Sulla scheda i tentativi necessari possono essere diversi.
- **FPGA finte che mentono.** Alcune prove vogliono che un'altra FPGA o l'host violi il contratto (messaggi sbagliati, crediti falsi, tabelle riscritte in corsa). Dicono che il circuito si difende, non che un programma normale ci arriverebbe.
- **Un guasto per volta.** Due guasti insieme non sono provati.

## Per chi usa queste prove
- `small-cl`: la forma sta in `shape.py`, e `needs` in `drills.py` dice che cosa chiede ogni prova. `not_shown.txt` non è stato toccato.
- Quando cambia il circuito: `check.py` rifiuta le corse salvate con un circuito diverso, quindi non si può citare per sbaglio una tabella vecchia.
- L'innesto in `f2-exchange-prep` è un lavoro a parte.

## Revisioni
@REVIEWS@
