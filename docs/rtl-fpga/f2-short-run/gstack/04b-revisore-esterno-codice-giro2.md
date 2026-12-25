# Revisione esterna, giro 2: kit della seconda corsa breve (commit 2927d7a1)

**Verdetto: NON PULITO.** 0 critici, 1 alto, 2 medi, 2 bassi.

Non ho trovato nessuna strada che lasci una macchina accesa o faccia pagare oltre il massimo scritto. Il difetto alto riguarda il giudizio sull'allarme: può uscire sbagliato, e poi non si ricalcola più.

## ALTO 1. Due `collect.sh` insieme: l'allarme funziona, ma l'esito scritto è "NON FATTA"
**Dove:** `aws/collect.sh:165-176` (`main`: niente impedisce due copie insieme), `aws/collect.sh:83-86`, `aws/judge.py:62-63`.

**Che cosa succede**
1. La pagina A aspetta la fine della corsa (fino a 10 minuti) o la prima misura di CPU (fino a 15).
2. La pagina si chiude. Mirco ne apre un'altra (B) e incolla lo stesso comando, come dice `collect.sh:75`.
3. A continua a girare. Fa scattare l'allarme e aspetta che la macchina si spenga: sulla F2 ci vogliono minuti (il 21/12 almeno 6 e mezzo).
4. Al giro dopo, B vede lo scatto di A e lo prende per uno scatto vecchio. Scrive "NON FATTA: l'allarme è già scattato prima della prova" e termina la macchina.
5. A trova l'esito già scritto e non lo può cambiare.

**Prova che i due comandi possono girare insieme (documentazione AWS)**
- [CloudShell, "Session restore"](https://docs.aws.amazon.com/cloudshell/latest/userguide/welcome.html): "If you refresh or reopen recently closed browser tabs, this functionality resumes the session until the shell is stopped because of inactive session", e "also restores the latest terminal output and running processes in each terminal tabs".
- [Limiti](https://docs.aws.amazon.com/cloudshell/latest/userguide/limits.html): la sessione finisce dopo 20-30 minuti senza tasti; "You can run up to 10 shells at the same time in each AWS Region". La cartella `$HOME` è la stessa.

**Prova eseguita.** AWS finto dei test; due `collect.sh` veri partiti a 1,5 secondi l'uno dall'altro; la misura di CPU arriva dopo; spegnimento di 7 minuti (`/tmp/rev2-lab/two.py`). Allarme **buono**:
```
A:  RIUSCITA: l'allarme ha terminato la macchina in 0 secondi (Client.UserInitiatedShutdown)
A:  PROVA DELL'ALLARME: NON FATTA: l'allarme è già scattato prima della prova
B:  l'allarme è già scattato prima della prova
B:  termino la macchina
file verdict: NON FATTA: l'allarme è già scattato prima della prova      firings 1
```
Stessa prova con l'allarme **rotto** che dice "Succeeded" ma non spegne (il caso raccontato su re:Post). La macchina la termina B, e A stampa a schermo:
```
A:  azione: Succeeded, macchina: running
A:  RIUSCITA: l'allarme ha terminato la macchina in 16 secondi (Client.UserInitiatedShutdown)
```
È falso. Il file dell'esito resta "NON FATTA", quindi un "RIUSCITA" falso si vede a schermo ma non viene salvato.

**Perché è alto.** È una delle domande per cui si paga la corsa. Ci si arriva seguendo l'istruzione stampata, e l'esito non si ricalcola. Resta la storia dell'allarme nel testo da incollare: chi la sa leggere si accorge dell'errore.
**Limite.** Serve che tutte e due le copie siano prima dello scatto. Se la seconda parte dopo, trova `fired` e giudica bene.

**Correzione minima.** Una riga in `main`, prima di `ours`:
`exec 8> "$HOME/.fnx-short.lock"; flock -n 8 || { echo "collect.sh gira già in un'altra pagina: aspetta che finisca, poi rilancia"; exit 1; }`
Provata in una copia: B si ferma, A scrive "RIUSCITA", 1 scatto, nessuna terminazione nostra. Serve anche una prova con due copie insieme, che oggi manca.

## MEDIO 1. CloudShell riaperto in un'altra regione: esito falso, senza storia
**Dove:** `aws/common.sh:10`, `aws/collect.sh:117-124` e `:152`. Nessun messaggio dice di restare nella stessa regione.

**Che cosa succede.** `$HOME` è diversa per ogni regione ([limiti](https://docs.aws.amazon.com/cloudshell/latest/userguide/limits.html): "persistent storage of 1 GB for each AWS Region"). Il codice della prova (`fired`) sta solo lì. Se la pagina si chiude dopo lo scatto e si riapre in un'altra regione, il comando non sa che la prova è stata fatta.

**Prova** (`/tmp/rev2-lab/three.py`: allarme buono, pagina chiusa su `SetAlarmState`, `$HOME` vuota):
- dopo 2 minuti: `PROVA DELL'ALLARME: NON FATTA: la macchina non è più accesa`. Non c'è nessuna riga STORIA, perché si stampa solo se c'è `fired`: chi legge non può accorgersene;
- dopo 20 minuti: `nessuna macchina da raccogliere`, e l'allarme viene cancellato.

La prova `collect_other_cloudshell` copre solo il caso prima dello scatto.

**Correzione minima.** Stampare la storia ogni volta che AWS la dà, non solo se c'è `fired`. Nei due comandi scrivere "apri CloudShell sempre nella stessa regione (N. Virginia)", o fermarsi se la regione di partenza è un'altra.

## MEDIO 2. Se nella storia manca la riga dell'azione, un allarme buono diventa "NON RIUSCITA"
**Dove:** `aws/judge.py:108`.

**Prova.** Storia con il nostro scatto ma senza una riga di tipo `Action`; macchina `terminated`, `Client.UserInitiatedShutdown`, 4 secondi dopo lo scatto (`/tmp/rev2-lab/j.sh`):
```
NON RIUSCITA: l'allarme è scattato, azione: nessuna, macchina: terminated      rc=0
```
La macchina è stata spenta da una chiamata AWS pochi secondi dopo lo scatto. "NON RIUSCITA" è una conclusione che i dati non danno, e contraddice `RISULTATI.md`: se le parole della storia "sono diverse da quelle note l'esito è DA LEGGERE".
**Limite.** Non ho prove che AWS ometta quella riga: su re:Post si vede. Per questo non è alto.

**Correzione minima.** A riga 106 togliere `after and`, così ogni macchina `terminated` arrivata lì dà "DA LEGGERE", con "nessuna azione nella storia" quando la riga manca.

## BASSO 1. "83 casi" è un numero vecchio
**Dove:** `docs/rtl-fpga/f2-short-run/RISULTATI.md:56`.
**Prova.** `results/tests.txt:55`, nello stesso commit: `117 cases, 0 wrong`. Ricontato qui: 19 chiamate × 3 + 41 + 19 = 117.
**Correzione.** Scrivere 117.

## BASSO 2. A raccolta finita il testo da incollare non si ristampa più
**Dove:** `aws/collect.sh:40`, `:173-175`.
**Prova.** Secondo lancio dopo una raccolta riuscita: `nessuna macchina da raccogliere. Le raccolte già fatte sono in .../fnx-short-*`, senza risultati né esito. Se la pagina si chiude dopo la fine e prima della copia, chi non è esperto resta senza testo. I dati non si perdono: sono nei file.
**Correzione minima.** Quando non c'è niente da raccogliere, ristampare l'ultima raccolta, o la riga `cat` esatta da incollare.

## Che cosa ho controllato senza trovare errori provati
- **Soldi:** freni nei dati utente messi prima di tutto; pagina chiusa fra accensione e allarme; risposta persa con lo stesso token; allarme rifiutato; spegnimento oltre 10 minuti; macchina dimenticata da AWS. I costi 2,27 / 5,10 / 3,60 € tornano.
- **Misure:** stesse chiamate e stesso ordine del 21/12. La corsa del 21/12 confrontata con sé stessa dà 37 su 37. Le tabelle del piano (9,19 / 8,27 / 6,64 / 5,34 / 5,72 / 4,42 µs) tornano.
- **Fatti AWS:** ruolo di servizio, CloudShell che chiude dopo 20-30 minuti, console `--latest` solo su macchine Nitro.

**Prove eseguite nella mia copia:** tutte le `launch_*` e `collect_*` (19), più `whole_turn`, `alarm_works`, `alarm_slow_machine`, le tre `page_closed*`, `static` e `compare` (8): tutte passate.

**Non fatto:**
- le prove `machine_*`, `user_data_size` e le altre `alarm_*`: fermate dal limite di 2 minuti con la macchina carica, quindi nessun esito;
- il giro completo dei 117 casi e `run_faults.py`;
- la compilazione con il gcc 8.5 di Rocky 8, che qui non c'è;
- tutto quello che riguarda AWS vero.

La pagina "Session restore" l'ho letta con lo strumento web, non scaricata: da qui il sito è chiuso.

## Verdetto
**NON PULITO**: 0 critici, 1 alto, 2 medi, 2 bassi.
