# Tabella di marcia Fenvix (13/12/2026)

Deciso da Claude, da rivedere. Le durate sono **stime mie** [stima], non misure. Revisione: `docs/memos/tabella-di-marcia-revisione-ceo.md`.
Pagina per Mirko: https://claude.ai/artifact/La1ZDY87GVCEysyXqYSuAs (aggiornata da questo file; il confronto riga per riga non l'ho fatto).

**Cosa vendiamo e a chi:** `fenvixd`, un programma su ogni server del cliente che libera la RAM delle sandbox degli agenti AI mentre aspettano (il modello o l'utente), per aziende che fanno girare quelle sandbox sui propri server o su Kubernetes. Pilot a prezzo fisso, poi percentuale del risparmio verificato. Il cervello (apprendimento tra clienti, misura del risparmio) sta nel cloud Fenvix (`docs/memos/agenti-installazione-vendita.md`, sezione 4). Niente brevetti: deciso da Mirko nel progetto il 13/12, non scritto in altri memo.

## Risposta in una riga
Ora si finisce la prova 6. In parallelo **propongo** due lavori che non la toccano (B e A, sotto): partono solo con il "sì" di Mirko (`CLAUDE.md`, Autorizzazione), e B anche con il suo sì alla spesa. Scheletro Go e contatti aspettano.

## Tappa 0, adesso (thread della prova 6: non toccare)
- Prova 6 (`lab/exp9-densita-vera/`): numeri parziali **non rivisti**: swap del kernel K regge 16, variante S 28, variante F 8 (prova a 12 in corso) [fonte: checklist del thread della prova 6, 13/12 ore 10:08]. Il controllo `gstack review` del codice ha trovato un errore nel confronto con K, in correzione: i numeri possono cambiare [fonte: coordinatore, 13/12 ore 10:19; non verificato da me].
- Soglia scritta prima: F (o la variante vincente) vale se regge almeno 1,3 × Kmax (`lab/exp9-densita-vera/PIANO.md`, "Regola"). Con K = 16 è 1,3 × 16 = 20,8, cioè 21. La griglia era a passi di 4 e K non regge 20, quindi il vero Kmax sta tra 16 e 19 finché non si rifinisce a passo 1 (PIANO.md, punto 10): la soglia sta tra 21 e 1,3 × 19 = 24,7, cioè 25 [calcolo a mano]. La regola era scritta per F: applicarla a S è una scelta presa dopo i risultati, va dichiarata.
- Se vince S il prodotto diventa "segnali + swap + svuotamento, senza congelare", più vicino a ScaleOps (`agenti-installazione-vendita.md`, fonte 2). La differenza va riscritta dopo la revisione. Non si chiude F prima di capire perché perde (per esempio il limite di 2 riletture insieme, `lab/exp9-densita-vera/script/fenvixd.py`, `threading.Semaphore(2)`).
- I numeri di S non vanno usati per niente (scelta della variante, calcolo del valore) finché non reggono alla correzione di K e al punto rifatto a velocità vera. Il buffer di rilettura non misurato favorisce S e F (`PIANO.md`, scostamenti, punto 2).
- Poi: analisi in due modi, `plan-eng-review` del piano e revisore esterno; calcolo del valore del risparmio con dati pubblici (`lab/exp10-valore/valore.py`, bozza); aggiornare `docs/handoff.md`.
- Il calcolo del valore in bozza non rispetta ancora la regola dei due metodi indipendenti: il metodo 2 riusa le sandbox medie del metodo 1, `64 / 2 * (K / K)` vale sempre 32, il `RISULTATI.md` citato non esiste ancora, e 32 sandbox da 1 vCPU su un server da 8 vCPU ignorano la CPU. Da segnalare al thread della prova 6 prima di mostrare il numero.
- Stima: 3-4 giorni.

## Tappa 1: piano di fenvixd v1 in Go
`plan-eng-review` + `plan-ceo-review` + revisore esterno, sulla variante vincente. **Si fa solo dopo B:** la prova 6 gira su cgroup v1 con `force_empty`, che butta anche la cache dei file condivisi (`PIANO.md`); il prodotto userà cgroup v2 e `memory.reclaim`, mai provati. La variante va confermata anche su v2. Stima: 1 giorno.

## Tappa 2: fenvixd v1 in Go (8-11 settimane se in fila, 6-9 se B e A sono già fatti; stima mia)
Necessario per il primo pilot:
1. segnali dall'SDK di Claude (1 settimana);
2. memoria prenotata più bassa su Kubernetes: senza questo niente risparmio in soldi, `agenti-installazione-vendita.md` sezione 4 punto 1 (1-2 settimane);
3. verifica che l'agente dia lo stesso risultato prima e dopo, su app reali (1 settimana);
4. cane da guardia che, se fenvixd si blocca, risveglia le sandbox **a poco a poco**, entro un limite di memoria, mai tutte insieme (F14); limite ai risvegli in massa (1 settimana);
5. swap cifrato; sonde di salute di Kubernetes su container congelati; swap del kubelet; sfratti (1-2 settimane);
6. risparmio ricontrollabile dal cliente con i suoi strumenti (cgroup, Prometheus) e misura del risparmio nel cloud Fenvix per la fattura (1 settimana);
7. pacchetto Helm/DaemonSet e aggiornamenti; immagini firmate; elenco pubblico dei campi che escono; contratto sui dati (GDPR) (`agenti-installazione-vendita.md`, sezione 4) (1 settimana);
8. interruttore per sandbox (etichetta Kubernetes): si attiva su poche sandbox e si spegne subito (meno di 1 settimana, dentro il punto 7).

Somma: 7-10 settimane di lavoro + circa 1 settimana per mettere in piedi le macchine = 8-11 se in fila; 6-9 se B (macchine) e A (punto 1) sono già fatti.

Dopo il primo pilot (sotto la linea di taglio):
- segnali da OpenHands (1 settimana);
- risveglio anticipato dallo stream del modello: serve soprattutto se vince F (preavviso di almeno 1,5 s dopo uno strumento nel 38,5-55,7% dei casi su Claude, `lab/exp8-tracce/RISULTATI.md`, correzioni) (1 settimana);
- microVM e gVisor; modalità senza internet.

Il collo di bottiglia è l'infrastruttura (macchine cgroup v2, cluster Kubernetes con swap), non il codice.

## Tappa 2b: primo pilot
Chi (azienda che fa girare sandbox sui propri Kubernetes), su quale cluster, prezzo fisso del pilot, come si misura il risparmio per la fattura. Senza questa tappa il piano consegna codice ma nessuna fattura. Come trovare il primo cliente senza interviste: da decidere con Mirko.

## Tappa 3: demo (1-2 settimane, stima)
Una prima demo si può fare prima della v1, con il prototipo Python sul cluster di B (deciso da Claude, da rivedere): anticipa la strada verso gli investitori senza toccare la decisione sul Go. La demo finale gira sullo stesso cluster della tappa 2: N sandbox con e senza fenvixd, sandbox per server, risparmio in dollari. Ripetibile in 10 minuti.

## Tappa 4: acceleratori e investitori
Dopo la demo. Decide Mirko.

## In parallelo adesso
**B (prima). Prova cgroup v2 + Kubernetes.** Il pezzo più incerto: la macchina della prova 6 e questa sono cgroup v1 (verificato qui: `/sys/fs/cgroup` è tmpfs con controller separati). `memory.reclaim` e freezer v2 mai provati. Lo swap dei nodi Kubernetes richiede cgroup v2 [fonte: documentazione Kubernetes sullo swap, non riletta oggi]. Ridimensionare la memoria di un pod senza riavvio è stabile da Kubernetes 1.35 [fonte: https://kubernetes.io/blog/2025/12/19/kubernetes-v1-35-in-place-pod-resize-ga/]; se si possa **abbassare** la memoria di un pod acceso non l'ho verificato. Da provare: `memory.reclaim`, freezer v2, swap del nodo, abbassare la richiesta di memoria e risvegliare con il server pieno (rischio OOM). Se abbassare la memoria di un pod acceso non è possibile, il risparmio in soldi va cercato in un altro modo (per esempio meno nodi, come fa ScaleOps con Karpenter): va scoperto qui, prima del Go. Serve una VM con cgroup v2: costo da calcolare con prezzi pubblici e da approvare da Mirko prima di spendere. Stima: 1-2 settimane dopo il sì alla macchina [stima mia].

**A. Aggancio all'SDK di Claude, poi OpenHands.** Serve a ogni variante. Se l'agente gira dentro la sandbox (OpenHands V1, `agenti-dopo-prova1.md`), il segnale deve uscire dalla sandbox verso un programma privilegiato sul nodo: va autenticato, e una sandbox non deve poter congelare o svegliare le vicine. Il socket del prototipo è fatto per il rigiocatore sull'host, non per questo. Verificato sulle fonti:
- SDK di Claude: hook `PreToolUse`, `PostToolUse`, `PostToolBatch` ("once per batch before the next model call", cioè l'inizio dell'attesa del modello), `Stop`, `Notification` [fonte: https://code.claude.com/docs/en/agent-sdk/hooks].
- OpenHands SDK: `ConversationStateUpdateEvent` mandato via websocket a ogni cambio di stato, `TokenEvent` per lo stream [fonte: https://docs.openhands.dev/sdk/api-reference/openhands.sdk.event.md]. I valori di stato ("in attesa") non sono nella pagina: da leggere nel codice.
- Vincolo: l'aggancio manda a fenvixd solo tipo di evento e orario, mai argomenti, codice o prompt.
- Alternativa senza integrazione: capire l'attesa dal traffico verso la sandbox, come fa il proxy dell'anteprima della prova 6. Toglierebbe al cliente la "riga da aggiungere".
- Stima: 1 settimana (è il punto 1 della tappa 2, anticipato) [stima mia].

**Non adesso:** scheletro Go (dipende dalla variante e da B), demo (serve almeno B), contatti con acceleratori (servono demo e numeri rivisti).

**Regole per non disturbare la prova 6:** i lavori paralleli girano su un'altra macchina, in cartelle nuove sul ramo `claude/agenti`, e non toccano `lab/exp9-densita-vera/`.

## Rischio dichiarato, non coperto
Che un cliente accetti un programma con privilegi alti sul server e una riga di integrazione non è verificato. Mirko ha deciso: niente interviste. Lo si riduce con l'alternativa senza integrazione (A) e leggendo la documentazione pubblica delle piattaforme.

## Decisione grande per Mirko
La spesa per la macchina cgroup v2 / cluster Kubernetes di B (importo da calcolare).
