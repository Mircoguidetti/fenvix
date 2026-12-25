# gstack `plan-eng-review` su PIANO-97-CORE.md (25/12/2026)

**NON PULITO: 0 critici, 1 alto, 2 medi, 1 basso.** Il numero di prima è protetto e il massimo non si alza. Manca nel piano la chiusura dei comandi vecchi, che possono far pagare due volte. Si sistema con poche righe.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato:** il piano contro il paragrafo 2 della richiesta, contro `bench.sh`, `choose.py` e `aws/` al commit 57d59a27 e contro i dati di `lr10-all-cores/`; la regola del §3 rifatta in un programma; il lancio vecchio provato con un AWS finto.
- **NON verificato:** il codice nuovo, che si sta scrivendo (non l'ho letto), e le velocità sul server.
- **Saltati per incarico:** telemetria, aggiornamenti, commit, domande all'utente, revisore esterno della skill (va lanciato a parte).

## Rilievi
### 1. ALTO: i comandi vecchi restano senza freno, e il piano non dice di toglierli
- **Piano, §5:** "Ci sono in giro i comandi vecchi. Il lancio **nuovo** si ferma da solo". L'unico limite scritto è quello della regione.
- **Richiesta, paragrafo 2, trappole:** il messaggio nuovo e `COME-SI-LANCIA.md` cominciano con "se hai già lanciato i comandi vecchi, non lanciare questi", e si corregge il messaggio vecchio "così ne resta uno". Nel piano non c'è: la ricerca di "già lanciato" non trova niente, né nei paragrafi né nelle prove.
- **Prova:** ho eseguito il `launch.sh` vecchio (commit 6adb4a37, quello di `COME-SI-LANCIA.md`) con una misura già presente in `$HOME/fnx-vl-20261225-100000/machine.txt` e un AWS finto. Non si ferma: arriva a "2. account" e chiama `sts get-caller-identity`.
- **Che cosa può succedere:** comandi nuovi, raccolta, poi si incollano per sbaglio i vecchi. La prima macchina è spenta, quindi parte la seconda: fino ad altri 22,39 €.
- **Correzione:** nel §5 scrivere che il freno non vale per i comandi vecchi; che `COME-SI-LANCIA.md` avrà solo i nuovi, con quella frase in cima; che il messaggio vecchio si corregge; che prima di dare i comandi si ricontrolla se la misura è partita. Nel §6 una prova: nelle istruzioni resta un solo commit.

### 2. MEDIO: la "prova della regola" del §3 è sbagliata
- **Piano:** "anche con una quinta uguale uscirebbe 'non deciso'".
- **Controesempio:** 1,108 1,099 1,014 1,021 più una quinta uguale alla prima (1,108) o alla seconda (1,099). La mediana diventa 1,099 e dista 0,099 da 1; la distanza fra i rapporti resta 0,094. Quindi esce **"cambia davvero"**. Con 1,014, 1,021 o 1,060 esce "non deciso".
- **La regola è buona:** senza nessun effetto vero dice "cambia davvero" circa 6 volte su 1.000 (100.000 casi a caso per ognuno di 5 livelli di rumore, da 0,2% a 10% per corsa). È sbagliata solo la frase.
- **Correzione:** "con 4 coppie non c'è esito; con una quinta l'esito dipende da quella". La regola non si tocca.

### 3. MEDIO: non è scritto che cosa vale dopo un risultato sbagliato nella tappa nuova
- **Regola di prima (`PIANO.md` §3, punti 6 e 10):** una corsa sbagliata elimina il programma compilato, e la sua mediana "non conta mai".
- **Piano nuovo, §3:** per il 5,5× valgono le mediane "ognuna con almeno 3 corse", senza quella condizione. Tre corse B giuste e la quarta con impronta sbagliata: la mediana delle tre conterebbe.
- **Secondo caso:** sbaglia una corsa di **A** con l'eseguibile di `NUMBER`. Il §6.2 fa scrivere che "manca solo il caso con tutti i core", ma quell'eseguibile ha appena sbagliato il programma del numero. Prova con `choose.py`: 5 finali giuste danno `NUMBER|10.0000`; se lo stesso errore capita nella tappa di prima, dà `NUMBER|none`.
- **Perché non è alto:** il numero vecchio non deve cambiare, per richiesta, e l'errore esce comunque sulla console.
- **Correzione:** una mediana non conta se quell'eseguibile ha dato un risultato sbagliato (fuori tempo invece sì, come prima); se sbaglia A, una riga `ALLCORES` avvisa che anche `NUMBER` va ricontrollato. Un caso in più nella prova 2.

### 4. BASSO: non è scritto come arriva il programma nuovo sul server
La richiesta dice di salvarlo già pronto nel repository, con la sua impronta, perché sul server mancano i programmi per costruirlo. Il piano parla solo di "file nuovi" (§2). Oggi `on_machine.sh` si ferma se i file non sono 6 (`[ $N = 6 ] || ... end files`), quindi i file nuovi vanno in un elenco a parte. **Correzione:** una riga nel §2.

## Le sezioni della skill
| Sezione | Esito |
| --- | --- |
| Step 0, portata | giusta: una tappa in più, riusa `run`, `placement` e gli eseguibili già compilati. Niente da togliere |
| Architettura | file a parte, righe `ALLCORES` e rapporto stampato prima: `choose.py` legge solo righe `RUN` e `PLAN` del suo file, quindi il numero non può cambiare. Rilievi 1, 3, 4 |
| Qualità | rilievo 2 |
| Prove | 6 delle 7 prove richieste sono nel §6 o nel §3; della settima mancano le istruzioni (rilievo 1). Da aggiungere i casi dei rilievi 1 e 3 |
| Tempi e soldi | rifatti in due modi: 18,6 minuti, 1,21 €, fine al minuto 199, massimo 22,39 €. Il minuto 283 è prima dell'ora limite per raccogliere (290) e del tetto (330) |
| Guasti possibili | file mancante, programma caduto, tempo finito: previsti e con prova. Nessun guasto silenzioso, tranne il caso di A nel rilievo 3, che oggi avrebbe un testo fuorviante |

**Strada dei dati:** `final` → rapporto di prima sulla console → tappa nuova (file a parte) → righe `ALLCORES` → `END`.

**Fuori portata:** cambiare `choose.py`, il tetto o i freni; far girare tutti i core nelle tappe di scelta.

**Da fare, in ordine:** rilievo 1 (blocca), poi 2, 3 e 4 insieme. Lavoro in sequenza, nessuna parte da fare in parallelo.

NON PULITO
