# Revisore esterno, secondo giro sul piano della seconda corsa breve (25/12/2026)

**Verdetto: PULITO.** Critici 0, alti 0, **medi 2, bassi 1**.

Le correzioni del primo giro ci sono e reggono, con un buco rimasto nella prova dell'allarme (rilievo 1). I numeri tornano. Il piano copre l'incarico, tranne le parole "entro pochi minuti" della prova 3 (sempre rilievo 1). I due medi si correggono con poche righe, meglio prima di chiudere `collect.sh` e `judge.py`.

## Cosa ha verificato / cosa NON ha verificato
**Verificato rifacendo i conti:**
- `otto.py` e `otto.awk` con la matrice di lr10: strada diretta da 2,74 a 6,38 µs, uguali nei due modi. Anche con i p99 di M1 e M2 (6,78 µs) ci sta.
- Soglie a 5,5 volte, rifatte da capo: periodo 19,614 µs. Restano 9,19 µs a 250 MHz e 8,27 a 229,9. Barriera massima 6,63 e 5,34 µs, poi 5,72 e 4,43. Il piano scrive 9,18, 6,64 e 4,42: sono arrotondamenti, non errori.
- Costo: `costo.py` dà 2,27 € a 60 minuti e 5,10 € a 135. "Circa 3,60 €" corrisponde a 95 minuti; con 10 minuti prima della fine sono 3,78 €.
- 37 numeri; −12,4% / +18,0%; 1,06%; 13,5%; i p99 di M6.

**Verificato con le fonti:**
- [SetAlarmState](https://docs.aws.amazon.com/AmazonCloudWatch/latest/APIReference/API_SetAlarmState.html): l'azione parte se lo stato cambia, e l'allarme torna indietro spesso in pochi secondi.
- [CloudShell](https://docs.aws.amazon.com/cloudshell/latest/userguide/limits.html): chiude dopo 20-30 minuti senza tasti, e un programma che gira non conta come tasto. La cartella resta, ma è una per regione.

**Verificato a mano:** otto sequenze di eventi, con la regola del §3 trascritta in un piccolo programma (non salvato).

**NON verificato:**
- il codice, che si sta ancora scrivendo e che non ho guardato;
- AWS vero, il testo vero della storia e il motivo che lascia un allarme;
- quanto tarda la storia dell'allarme ad aggiornarsi;
- la somma dei tempi massimi: il piano la affida a una prova e non scrive i numeri.

## Le correzioni del primo giro
| Rilievo | Esito |
| --- | --- |
| gstack, alto 1: rilancio dopo la nostra terminazione | **risolto**: l'esito è scritto prima di terminare e non si ricalcola. Resta il caso del rilievo 1 qui sotto |
| gstack, alto 2, ed esterno, medio 2: soglie a 3 volte e con un altro chip | **risolto**: lr10, 5,5 volte, due frequenze |
| gstack, medio 3, ed esterno, medio 1: tempo raddoppiato "dentro" | **risolto**: secondo limite su M6, conto rifatto |
| gstack, medi 4-7 (numeri mancanti, barriera, `aws`, 90 minuti) | **risolti** |
| gstack, bassi 8-10 (cartelle, un processore solo, attese) | **risolti** |

## Rilievi

### 1. MEDIO: al rilancio, una macchina terminata tardi da qualcun altro risulta "RIUSCITA" (§3, passo 5 e "Se la pagina si chiude")
L'incarico chiede che la macchina risulti terminata "**entro pochi minuti**, con quel motivo". Il piano guarda per 10 minuti, ma al rilancio "giudica quella prova" senza chiedere **quando** è stata terminata.

**Prova (controesempio), con l'allarme che non spegne:**
1. minuto 0: `set-alarm-state`. La storia dice `Succeeded`, ma la macchina resta accesa. È il caso re:Post citato dal piano;
2. minuto 3: la pagina si chiude, nessun esito scritto;
3. minuto 25: Mirco vede la macchina accesa e la termina dalla console di AWS;
4. minuto 30: rilancia `collect.sh`. Codice nella storia, `Succeeded`, `terminated`, `Client.UserInitiatedShutdown`: la regola dà **RIUSCITA**.

**Perché non è alto:** servono insieme l'anomalia di AWS, la pagina chiusa e una terminazione a mano. I nostri comandi, da soli, non ci arrivano più.

**Correzione:**
- "RIUSCITA" solo se la terminazione è entro 10 minuti dall'ora scritta sul file. L'ora si legge in `StateTransitionReason`, che per una chiamata AWS contiene la data, per esempio `User initiated (2022-03-06 12:24:00 GMT)` ([esempio pubblico](https://dev.classmethod.jp/articles/ec2-describe-starttime-stoptime/), su macchine fermate e non terminate);
- se l'ora manca o è più tarda: "DA LEGGERE";
- `launch.sh` e `collect.sh` dicono di non terminare a mano durante la prova;
- un guasto in più nelle prove: questa sequenza.

### 2. MEDIO: "non ho letto la risposta" non è distinto da "la risposta è no" (§3, passi 5-6 e "Se la pagina si chiude")
Il piano non dice che cosa fare se una lettura da AWS fallisce, e un esito scritto non si corregge più.

**Prova (due controesempi), con l'allarme sano:**
- **storia non letta:** l'allarme ha già spento la macchina e la pagina si è chiusa. Al rilancio `describe-alarm-history` va in errore una volta. Il codice "non è nella storia", quindi per il piano "la prova non era partita e si rifà". Ma la macchina non c'è più: la prova non si può rifare e quella buona è persa;
- **stato non letto:** `describe-instances` va in errore per i 10 minuti del passo 5. La macchina non risulta `terminated`, quindi l'esito non è "Riuscita", e resta scritto così.

**Perché non è alto:** l'errore va dalla parte prudente. Nessun allarme morto passa per buono; si rischia di ripetere una corsa da circa 2,27 €.

**Correzione:**
- una lettura fallita è "NON LETTO": non si scrive nessun esito, non si termina, si chiede di rilanciare;
- "la prova non era partita" vale solo se la storia è stata letta davvero, il codice non c'è **e** la macchina è ancora accesa;
- due guasti in più nelle prove, uno per caso.

### 3. BASSO: "il conto a 8 FPGA si rifà sempre, con qualunque esito" non è vero se mancano M1, M2, M3 o M4 (§4)
**Prova.** Con la corsa del 21/12 senza le righe M3, `otto.py --matrice ...` stampa `MANCA: M3 in_volo=32 indirizzo=cresce` ed esce con 2. Quindi con "INCOMPLETO" il conto può non esserci.

**Correzione:** scrivere "sempre, se ci sono M1, M2, M3 e M4; altrimenti si scrive NON CALCOLATO e che cosa manca". Mai completare con i numeri del 21/12 senza dirlo.

## Altre sequenze provate, con l'esito giusto
| Sequenza | Esito del piano |
| --- | --- |
| allarme morto, pagina chiusa, la macchina si spegne da sola | NON RIUSCITA |
| allarme morto, terminiamo noi, pagina chiusa, rilancio | NON RIUSCITA, già scritto |
| pagina chiusa fra il file e il comando | la prova si rifà |
| risposta di `set-alarm-state` persa, ma comando arrivato | il codice è nella storia: si giudica |
| azione `Failed`, poi terminata a mano | DA LEGGERE |
