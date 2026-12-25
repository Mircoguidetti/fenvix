# Revisore esterno sul codice della seconda corsa breve (commit 58f4ad39, 25/12/2026)

**Verdetto: NON PULITO.** Critici 0, **alti 1**, medi 2, bassi 1.

Non ho trovato nessun caso in cui resta accesa una macchina o si spende oltre il tetto. L'alto riguarda l'esito della prova dell'allarme: un allarme sano può essere scritto come "NON RIUSCITA", per sempre. Si corregge con due righe in `judge.py`; la correzione l'ho provata in una mia copia.

## Rilievi

### 1. ALTO: se la macchina impiega più di 10 minuti a spegnersi, un allarme che funziona risulta "NON RIUSCITA"
**Dove:** `aws/judge.py:100-101` (e 104), con `JUDGE_MIN=10` in `aws/limits.sh`.

**Che cosa succede.** L'allarme scatta, l'azione riesce e la macchina passa a `shutting-down` (si sta spegnendo). Dopo 10 minuti `judge.py` tratta `shutting-down` come "ancora accesa" e dà l'esito finale. L'esito scritto non si ricalcola, quindi rilanciare non lo corregge.

**Prova (eseguita).** In una copia ho fatto durare lo spegnimento 11 minuti nell'AWS finto, con l'allarme buono. `collect.sh` stampa:
```
PROVA DELL'ALLARME: NON RIUSCITA: AWS dice che l'azione è riuscita, ma la macchina è shutting-down
STORIA ... Terminate EC2 Instance ... action completed successfully {"actionState": "Succeeded", ...}
MACCHINA shutting-down {'Code': 'Client.UserInitiatedShutdown'} User initiated (2026-12-25 11:55:33 GMT)
Non resta niente acceso.
```
**Perché le prove non lo vedono:** `tests/fake_aws.py`, funzione `off`, passa da accesa a `terminated` in un istante. AWS vero no.

**Quanto è plausibile:**
- il 21/12, sullo stesso tipo di macchina, lo spegnimento è partito al più verso le 15:28:30 e verso le 15:35 la macchina era ancora "in spegnimento" (`fase3a/RISULTATI.md` r. 32-35, ora DICHIARATA): circa 6 minuti e mezzo dei 10 concessi;
- AWS scrive che lo stato può durare più di "a few minutes" e che interviene da sola solo dopo "several hours" ([guida EC2](https://docs.aws.amazon.com/AWSEC2/latest/WindowsGuide/TroubleshootingInstancesShuttingDown.html));
- un utente riporta "about 10 mins in shutting-down" su macchine con GPU ([re:Post](https://repost.aws/questions/QUWP0KsYA2SIG8E3LFl0g6Gg/expensive-gpu-ec2-instances-consistently-take-a-long-time-to-terminate-after-power-down)).

Non ho una misura sopra i 10 minuti su una F2. L'errore va dalla parte prudente (non promuove un allarme morto), ma è la risposta sbagliata alla domanda per cui si paga la prova.

**Correzione minima**, prima della riga 100:
```
    if state == 'shutting-down':
        return 4, 'la macchina si sta ancora spegnendo'
```
Così non si scrive nessun esito e si chiede di rilanciare. Aspettare non costa: AWS non fa pagare l'uso in `shutting-down` (stessa guida). Provata: primo lancio senza esito, secondo lancio "RIUSCITA", e le altre 14 prove `alarm_*` e `page_closed` passano. Serve anche una prova con lo spegnimento lento. Il messaggio di `collect.sh:116` ("AWS non ha detto com'è andata") andrebbe adattato.

### 2. MEDIO: l'unico esempio pubblico di storia vera ha un testo diverso da quello dell'AWS finto, e con quello un allarme sano dà "DA LEGGERE"
**Dove:** `aws/judge.py:43`; `tests/fake_aws.py`, `SetAlarmState`.

**Che cosa succede.** `judge.py` riconosce l'azione solo se dentro c'è `arn:aws:automate:us-east-1:ec2:terminate`. L'AWS finto scrive proprio quello. Nella pagina [re:Post](https://repost.aws/questions/QUVb5AEuaeTeeUyD80JtQ8jg/cloudwatch-action-says-successful-but-not-actioned) citata dal piano, invece, `notificationResource` è `arn:aws:swf:ap-southeast-2:…:action/actions/AWS_EC2.InstanceId.Stop/1.0`.

**Prova (eseguita).** Stesso giro con quel formato (`…InstanceId.Terminate/1.0`), allarme buono, macchina terminata subito:
```
VERDICT: DA LEGGERE: macchina terminata (Client.UserInitiatedShutdown), ma l'azione è scritta in un modo che non conosco: Terminate EC2 Instance '…' action completed successfully
```
In più aspetta tutti i 10 minuti prima di dirlo.

**Perché non è alto:** l'esito non è falso e la storia resta salvata. L'esempio è di un'azione "stop" su un altro allarme: con il nostro il testo potrebbe essere quello atteso, e non si può sapere prima. `RISULTATI.md` prevede "DA LEGGERE" solo per il motivo dello spegnimento, non per questo.

**Correzione minima:** accettare anche `AWS_EC2.InstanceId.Terminate`, con una prova; aggiungere il caso in `RISULTATI.md`.

### 3. MEDIO: il file con le prove salvate dice "FAILED", il documento dice che passano tutte
**Dove:** `results/tests.txt`, ultime due righe; `docs/.../RISULTATI.md` §3, riga "83 casi".

**Prova.** Il documento rimanda a `results/` e scrive: "83 casi. Con l'allarme buono l'esito è sempre RIUSCITA, con quello rotto mai, e non resta mai niente acceso". Il file nello stesso commit dice:
```
FAIL  sweep: collect.sh stopped, or answered with an error, at each call: 83 cases, 1 wrong
47 tests and the sweep: FAILED 1
```
**Quanto pesa.** Ho rifatto gli 83 casi tre volte sul commit: 0 sbagliati ogni volta. `tests.txt` è delle 11:34:49 e `fake_aws.py` è stato cambiato alle 11:35:11: sembra un risultato vecchio, salvato prima di una correzione alle prove. È una deduzione dagli orari: il file non dice quale caso era sbagliato. Per questo è medio e non alto.

**Correzione minima:** rifare `run_tests.py --sweep --network --save` sul codice finale, e salvare anche il testo dei casi sbagliati (oggi va solo a schermo).

### 4. BASSO: con un disco rimasto, `collect.sh` dice lo stesso "Non resta niente acceso" ed esce con successo
**Dove:** `aws/collect.sh:180-182`.

**Prova (eseguita)**, con un disco in più con la nostra etichetta:
```
macchine nostre: 0   allarmi: 0   dischi: 1
Non resta niente acceso.
```
Un disco costa anche da solo: 300 GB × 0,08 $ = 24 $ al mese, circa 27 € con IVA. Il numero si vede, ma chi non è esperto legge la frase dopo. È improbabile: il disco ha `DeleteOnTermination` e il 21/12 ne sono rimasti 0.

**Correzione minima:** se i dischi non sono 0, scriverlo e chiedere di rilanciare fra 2 minuti.

## Che cosa ho verificato e regge
- **AWS CLI v2**, quella di CloudShell; le prove usano la 1.46.3. Ho scaricato la 2.44.8 e l'ho puntata a un server finto locale. Accetta i comandi provati: accensione a secco, `put-metric-alarm`, `set-alarm-state`, misure, console, stato, ruolo. Gli errori hanno ancora la forma `(InvalidInstanceID.NotFound)`, `(NoSuchEntity)`, `(DryRunOperation)`, che i comandi cercano.
- **Le misure del 21/12:** ho confrontato riga per riga `on_machine.sh` con `fase3a/aws/sulla_macchina.sh`: stesso ordine e stessi argomenti. Cambiano i tempi massimi, `stdbuf` e il fatto che un passo fallito non ferma i seguenti.
- **Freni:** spegnimento a 120 minuti, secondo freno, allarme, 90 minuti dopo la fine e mai oltre il tetto.
- **`compare.py`** con le righe nel formato nuovo (`START`/`END`) dà 37 su 37 e la barriera.
- **Costo:** 2,27 € e 5,10 € tornano nella prova `static` salvata; formule rilette.

## Che cosa NON ho verificato
- AWS vero, la FPGA vera, il motivo di spegnimento che lascia un allarme.
- La compilazione con il gcc 8.5 di Rocky 8: qui non c'è. Se fallisce, la macchina lo scrive come errore e le altre misure restano.
- Le risposte buone di CloudWatch con la CLI v2: il server finto locale rispondeva solo con errori, quindi ho controllato i comandi e non la lettura delle risposte.
- L'intera serie delle 47 prove: ho eseguito gli 83 casi, `alarm_*` e `page_closed`. Non ho eseguito i guasti di `run_faults.py`.

## Verdetto
**NON PULITO**: 0 critici, 1 alto, 2 medi, 1 basso. Con la correzione del rilievo 1 e una prova con lo spegnimento lento, non resta nessun alto provato.
