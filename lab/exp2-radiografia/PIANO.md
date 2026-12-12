# Esperimento 2: radiografia della memoria in sandbox vere di agenti

Blocco 1, passo 2. Autorizzato da Mirco il 12/12/2026 ("Si" al blocco 1 senza chiave API).
Scelte segnate (DC) = "deciso da Claude, da rivedere".

## Domanda
Durante le attese del modello, quanta della memoria di una sandbox vera di agente sta in programmi ricostruibili
dai file (che si possono spegnere e riaccendere senza perdere lavoro)? Soglia del memo `docs/memos/agenti-ricalcolo.md`:
almeno il 25%. Sotto soglia non si chiude niente: si cambia o si aggiunge metodo (premessa 5 della sessione del 12/12).

## Cosa vendiamo e a chi (regola di CLAUDE.md)
Un componente che libera la RAM delle sandbox degli agenti mentre aspettano il modello, per app builder e agenti di
codice che pagano la memoria usata o hanno server propri.

## Sandbox
1. **OpenHands**: immagine Docker del compito + server dell'harness di OpenHands dentro (`action_execution_server`,
   dal pacchetto `openhands-ai` su PyPI), come nelle loro valutazioni.
2. **SWE-agent**: immagine Docker del compito + SWE-ReX (`swe-rex` su PyPI), il server che SWE-agent mette nella
   sandbox.
3. **App builder**: l'app di Open Lovable dell'esperimento 1, con un'app generata piu' grande (DC: scritta da script,
   non da un modello).
Immagini dei compiti: SWE-rebench V2 (nebius), se i nomi delle immagini sono nei metadati; si scaricano da
`mirror.gcr.io` (Docker Hub diretto risponde 429). Se mancano: SWE-bench Verified, immagini `swebench/sweb.eval.*`
(una scaricata con successo il 12/12).

## Tracce
Archivio pubblico NVIDIA Open-SWE-Traces (CC BY 4.0), in `/mnt/project-files/agenti/tracce/`: messaggi completi con
le chiamate ai tool e i loro argomenti. Non ci sono i tempi.
- Riesecuzione: le chiamate ai tool registrate, in ordine, mandate al server dell'harness nella sandbox.
- Attesa del modello tra due chiamate: stimata come token della risposta registrata (ragionamento + testo +
  argomenti) / velocita' di uscita pubblicata del modello + tempo al primo token pubblicato (DC; fonte da citare).
- Se l'ambiente diverge dalla traccia (comando che fallisce in modo diverso), si continua: la misura e' la memoria,
  non la riuscita del compito. Si conta quante chiamate divergono.

## Misura
Ogni secondo, per la sandbox (cgroup v1 del container): memoria totale, cache dei file, e per ogni processo PSS e RSS
con nome e riga di comando. Le attese sono marcate dallo script di riesecuzione.

## Regola "ricostruibile" (scritta prima di guardare i dati)
Ricostruibile = il suo stato viene dai file su disco e si ricrea riavviandolo: language server, dev server, test
watcher, demoni di build (gradle, bazel, tsc --watch), server di documentazione.
Non ricostruibile: server dell'harness, shell e suoi figli in corso, kernel Jupyter/IPython, processi di cui non si sa.
Nel dubbio: non ricostruibile (sfavorisce noi). Lista dei nomi e classificazione salvate con i dati.

## Campione (DC)
- 2 agenti x 3 linguaggi (Python, TypeScript/JavaScript, Go) x 3 tracce = 18 riesecuzioni, piu' 3 app builder.
- Attese: in 6 riesecuzioni con i tempi stimati veri; nelle altre accorciate a un decimo (la memoria residente nelle
  attese si controlla confrontando i due gruppi).

## Numeri da produrre
Per sandbox e in totale: memoria media nelle attese, parte ricostruibile (MiB e %), parte "ambiente" (harness,
shell, kernel), cache dei file. Programma salvato + secondo modo indipendente (awk sui campioni grezzi).

## Cosa non dira'
Senza modello vero: tempi delle attese stimati. Tracce di modelli open (DeepSeek, Qwen, MiniMax), non Claude o GPT.
Le sandbox di OpenHands e SWE-agent in produzione possono avere programmi in piu' (browser, plugin) che qui mancano.

## Revisione con gstack (plan-eng-review + revisore esterno, 12/12/2026) e piano corretto
Problemi gravi trovati e verificati:
1. Nelle sandbox di tipo SWE (OpenHands su SWE-rebench/Scale-SWE) quasi nessun programma resta acceso durante le
   attese: su 10.000 traiettorie, comandi in sottofondo 0,67%, language server 0,07%, dev server 0,22%
   (`risultati/classifica_tracce.txt`, rifatto dal revisore su altri 7.500: stesso risultato). Unica eccezione: il
   demone Gradle, in 103 traiettorie Java su 646 (16%). Questo dice che il nostro metodo non serve a quelle sandbox:
   conferma che il primo cliente sono gli app builder (dev server sempre acceso) e gli agenti che usano language
   server. Non chiude niente.
2. Il pacchetto `openhands-ai` attuale non contiene piu' il server della sandbox (revisore, verificato sul pacchetto 1.11.0).
3. Le tracce di SWE-agent non sono arrivate (cartelle vuote).
4. Il denominatore va fissato prima: memoria anonima del cgroup (`total_rss` di memory.stat) come base, cache dei file a
   parte, `drop_caches` prima di ogni prova, PSS e non RSS per i processi.
5. Campione scelto a caso con seme scritto, non a mano.
Piano corretto (DC):
- A. Fatto: conto delle tracce (sopra).
- B. App builder, il pezzo principale: app vere generate da app builder e pubblicate su GitHub, di dimensioni realistiche,
  sul template di Open Lovable; misura della memoria del dev server sulla memoria anonima della sandbox.
- C. Una prova Java con demone Gradle, da una traccia scelta a caso.
- D. Memoria a riposo del server dell'harness (swerex-remote), una volta, per la parte "ambiente".
