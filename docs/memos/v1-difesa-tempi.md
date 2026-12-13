# La v1 finita è difendibile, o un'azienda se la rifà con open source e Claude? (13/12/2026)

## Cosa ha verificato / cosa NON ha verificato

**Verificato:**
- Le fonti su ScaleOps (TechCrunch: 130 M$ a 800 M$, clienti nominati), Karpenter e VPA, lette e ricontrollate da due revisori.
- La cronologia git usata per i tempi (`lab/exp15-tempi/tempi.py`) e la stima calcolata in due modi (`stima.py`).

**NON verificato (o non trattato):**
- Che le aziende comprerebbero da noi: ScaleOps è solo un segnale debole (piattaforma più ampia della nostra).
- Le durate: stime, da rifare dopo T0.
- Se Google Agent Substrate copre già le microVM: se sì, quella difesa si indebolisce.
- Quanto vale il nostro vantaggio contro una versione fatta in casa: lo dirà la prova 14.

Domanda di Mirco (18:16 e 18:18): se per la v1 servono 2-4 mesi, è una difesa contro chi usa open source e Claude?
Oppure ci mettiamo mesi per un lavoro di pochi giorni? La domanda riguarda il prodotto finito, non il prototipo.

Cosa vendiamo e a chi: `fenvixd` v1, un programma per i nodi Kubernetes che libera la RAM delle sandbox degli
agenti AI mentre aspettano. Lo vendiamo alle aziende che fanno girare quelle sandbox.

**Risposta breve.**
- **No: i mesi di lavoro, da soli, non sono una difesa.** Il codice rientra nel "circolo" dell'amico: un team con
  Claude lo scrive in pochi giorni, come noi.
- **Il prodotto finito rientra molto meno.** Per andare live bisogna provarlo su nodi veri, nei casi in cui si rompe,
  misurarlo e tenerlo aggiornato. Questo è il grosso del lavoro. Un team in casa ha meno da provare di noi (un solo
  cluster, un solo runtime), ma deve trovare da solo i casi che si rompono.
- **Un segnale debole ma vero: le aziende comprano questo tipo di software anche quando l'open source c'è.**
  ScaleOps ha clienti come Adobe e Salesforce anche se esistono strumenti gratuiti (sezione 3).
- **La stima va stretta, ma non di molto:** con due macchine in parallelo, circa **6,5-10,5 settimane fino al pilot**
  e **9,5-15,5 settimane fino al prodotto finito con le microVM**, invece di 8-12 più 5-9 una dopo l'altra. È una stima,
  con il calcolo nella sezione 2, da rifare dopo la prima tappa (T0).
- **La difesa non sono le settimane.** Sono le microVM, i segnali degli agenti e le misure (sezione 3).

## 1. "Non vale più": cosa vuol dire

Il giro 1 della prova 6 è stato rifatto. La revisione ha trovato 6 errori critici
nel banco di prova (`lab/exp14-fatta-in-casa/PIANO.md:15`; scostamenti in `lab/exp9-densita-vera/PIANO.md:157-164`).
Il giro 2 usa il codice corretto (semi 0, 1, 2, commit 2a9b991 delle 18:15 italiane). Gira sulla macchina del
thread della prova 6, non su questa, e dovrebbe finire stanotte, verso l'1-2 italiana
(`lab/exp14-fatta-in-casa/PIANO.md:100`). I risultati arriveranno in `lab/exp9-densita-vera/RISULTATI.md`. Il numero da usare sarà quello del giro 2.
Il "28 contro 19" non si cita finché il giro 2 non lo conferma o lo corregge.

## 2. Dove va il tempo nella stima (6,5-10,5 settimane fino al pilot)

Il codice si scrive in fretta. L'ho misurato dalla cronologia git (`lab/exp15-tempi/tempi.py`, dati in `tempi.json`;
seconda verifica con `git log`):
- Il prototipo del demone (`fenvixd.py`, oggi 324 righe di Python) e il banco della prova 6 (381 righe) entrano
  nella cronologia il 13/12 alle 07:46 italiane (commit fb56c62). Sono costruiti sopra gli esperimenti exp3-exp8,
  fatti dall'11/12. Una data di commit non è il tempo di lavoro, e il prototipo non è la v1 in Go.
- Alle 13:34 la prima griglia di misura era finita (commit 03afab4), ma era il giro 1, quello con 6 errori critici.
  Il ciclo valido è un altro: dal codice (07:46) a 8 giri di revisione fino al commit del giro 2 (2a9b991, 18:15),
  più 7-8 ore di griglia. Fanno circa 18 ore o più, e non è ancora finito. Il codice si scrive in ore; renderlo
  giusto e misurarlo richiede il resto.
- L'aggancio all'SDK (263 righe) è un solo commit, il 13/12 alle 13:33.
- Il ramo `claude/agenti` ha 71 commit, dal 12/12 alle 15:16 al 13/12 alle 19:17 italiane (39 citano una
  revisione). Su tutti i rami sono 94 commit dall'11/12 alle 17:36. Il primo commit del ramo importa 228 file di
  lavoro fatto prima.

Quindi le settimane del piano (`fenvixd-v1-piano.md`, sezione 3) non sono tempo di scrittura del codice. Vanno a
quattro cose:

| Dove va il tempo | Perché non si comprime scrivendo più in fretta |
|---|---|
| Macchine vere: un nodo Kubernetes con cgroup v2 e swap (T0) e KVM per le microVM (T7) | Su questa macchina non ci sono né cgroup v2 né KVM. Serve un server, quindi serve il sì alla spesa. |
| Misure: una griglia con 3 semi dura circa 7-8 ore. Il giro 2 è partito dopo le 18:15 e dovrebbe finire verso l'1-2 | M1-M8 su due cluster sono molte griglie, con ripetizioni. |
| Casi difficili e sicurezza: risveglio con il nodo pieno, OOM, demone che muore, convivenza con altri controller, disinstallazione sicura | Ognuno va provato rompendo le cose apposta (prove di caos M8). |
| Revisioni: gstack completo e revisore esterno a ogni passo | Ogni giro trova difetti veri. Il giro 1 della prova 6 ne aveva 6 critici. Oggi la seconda revisione del banco della prova 14 ha trovato altri difetti, alcuni critici, che cambierebbero il risultato. |

**La stima va ridotta?** Sì, ma poco. Il codice si scrive in giorni; il tempo va nelle prove e nelle misure, e
dipende da quante macchine abbiamo in parallelo. Il calcolo è fatto da un programma in due modi indipendenti
(`lab/exp15-tempi/stima.py`, risultato in `stima.txt`: somma della fila più lunga, e cammino più lungo sul grafo
delle dipendenze; danno lo stesso numero). Con due macchine e due sessioni di Claude che lavorano insieme (come oggi,
gratis):

| Tappa | Settimane | Perché |
|---|---|---|
| T0 prove sul nodo vero | 1-2 | va prima di tutto: T1-T3 dipendono da quello che dice |
| T1 demone in Go | 1,5-2,5 | più grande del prototipo (cgroup v1 e v2, cane da guardia, metriche): qualche giorno di codice, poi 1-2 settimane di prove portate dal banco della prova 6 |
| T2 chi è fermo e segnali | 1-1,5 | |
| T3 controller della memoria riservata, picchi, guasti | 1,5-2 | |
| T4a Helm, installazione per EKS/AKS/GKE, air-gapped, immagini firmate | 1,5-2,5 | sulla seconda macchina, in parallelo a T3 |
| T4b `kubectl fenvix stima` | 0,5 | usa la modalità osserva di T3, quindi dopo T3 |
| T5 misure finali su due cluster, prima prova microVM | 1-2 | in parallelo la Demo (1-2) |
| **Fino al pilot** | **6,5-10,5** | |
| T7 microVM da prodotto | 3-5 | T6 (gVisor) e T8 (scelta automatica) in parallelo su una seconda macchina (costo D in `lab/exp16-costo-cluster`) |
| **Fino al prodotto finito** | **9,5-15,5** | |

La stima si rifà dopo T0, quando sapremo cosa fa davvero un nodo vero. Costi, IVA esclusa
(`lab/exp16-costo-cluster`, calcolati in due modi):
- due server Hetzner fino al pilot: 259-418 €;
- cluster GKE di T5, con il nodo per le microVM e i dischi: 85-203 $;
- server dedicato con KVM per T7: 129-182 € (il tetto mensile di Hetzner è per mese di calendario);
- seconda macchina per T6 e T8 in parallelo a T7: 60-100 €;
- **totale fino al prodotto finito: 447-700 € più 85-203 $.**

Sono spese: serve il sì di Mirco.

## 3. Un'azienda se la rifà in casa?

**Il codice, sì.** Un team con Claude scrive un demone come il nostro in pochi giorni, come noi. Il team in casa dovrebbe però rifare anche tutta la parte della sezione 2:
- provarlo su centinaia di nodi senza far morire gli agenti;
- misurare il risparmio;
- tenerlo in piedi a ogni nuova versione del kernel e di Kubernetes.

Il suo lavoro è più piccolo del nostro: un solo cluster e un solo runtime. Ma deve trovare da solo i casi che si
rompono, e pagarli in produzione. Noi li troviamo una volta e li portiamo a tutti i clienti.

**C'è già un pezzo open source pronto.** Google Agent Substrate (open source, donato alla CNCF; licenza Apache 2.0 secondo Qovery, la pagina di Google non la dice) fotografa la memoria dell'agente e la toglie
dalla RAM (`rischio-ai-rifare-software.md`, sezione 2). Un team in casa partirebbe da lì, non da zero. Su questo le
fonti si contraddicono: non è chiaro se Substrate riconosca da solo quando l'agente è fermo. La strada per superarlo:
- Substrate è open source, quindi si può misurare sullo stesso banco della prova 6, come la prova 14 fa con le
  versioni fatte in casa.
- È un lavoro nuovo: serve il sì di Mirco (caso 5).

**Le aziende in questo mercato comprano invece di costruire, anche quando l'open source c'è.** Fatti pubblici,
verificati il 13/12:
- ScaleOps ha raccolto **130 milioni di dollari a una valutazione di 800 milioni** a marzo 2026, quando scrivere
  codice con l'AI era già diffuso. Tra i clienti nominati ci sono Adobe, Wiz, DocuSign, Salesforce e Coupa. La
  crescita dichiarata è "oltre il 450% in un anno", un numero dell'azienda.
  Fonte: [TechCrunch, 30/3/2026](https://techcrunch.com/2026/03/30/scaleops-130m-series-c-kubernetes-efficiency-ai-demand-funding).
- Eppure una parte dello stesso lavoro si fa con strumenti gratuiti:
  - il [Vertical Pod Autoscaler](https://kubernetes.io/docs/concepts/workloads/autoscaling/vertical-pod-autoscale/),
    open source dentro Kubernetes ([codice](https://github.com/kubernetes/autoscaler/blob/170cf0f2aa7610afb133422decfb85261e53a162/vertical-pod-autoscaler/README.md));
  - Karpenter, open source, versione 1.0 ad agosto 2024 ([Sacra](https://sacra.com/c/scaleops/)).
- Cast AI, un altro concorrente, dichiara 2.100 clienti. È un numero dell'azienda, riportato da Sacra con una data che la pagina non indica.

È un segnale debole. Quasi tutti quei clienti hanno firmato prima del 2026. ScaleOps vende una piattaforma ampia,
mentre noi vendiamo un pezzo stretto, e un pezzo stretto è più facile da rifare in casa. Questo non prova che
compreranno da noi. Prova che le aziende pagano per questo tipo di software anche quando
potrebbero farselo, perché un errore in produzione costa più di quello che pagano.

**Quanto è forte questa difesa: media, non alta.** Il punto debole è che un cliente grande può farselo in casa.
Quanto pesa, lo misura la prova 14 ("versione fatta in casa"): due team simulati con Claude costruiscono il loro
demone, e lo misuriamo contro il nostro sullo stesso banco. Il risultato dice quante sandbox in più per nodo vale
il nostro vantaggio.

La difesa più forte che possiamo costruire, in ordine:
1. **Le microVM** (T7). Google Agent Compute Engine (in anteprima) e AWS AgentCore liberano la memoria dentro le
   loro VM, ma solo per i propri clienti. Nelle ricerche non ho trovato nessuno che venda questo pezzo ad altre
   aziende (`concorrenti-microvm.md:30`). Le pagine di ScaleOps non nominano né microVM né gVisor
   (`scaleops-agenti.md:31`). Attenzione: se Substrate funziona già con gVisor o le microVM
   (`rischio-ai-rifare-software.md:146`, ancora da verificare), un team in casa avrebbe questo pezzo gratis, e
   questa difesa si indebolisce. Misurare Substrate sul banco lo dice.
2. **I segnali degli agenti.** Noi sappiamo prima quando un agente aspetta; ScaleOps lo capisce dal comportamento
   (`scaleops-agenti.md:46`). Quanto valga questa differenza non l'ha ancora misurato nessuno, noi compresi.
3. **Le misure.** Il risparmio misurato, con una demo ripetibile in 10 minuti. La demo non esiste ancora: è
   prevista con T5 (`tabella-di-marcia.md`, riga "Demo").

## 4. "Prima di 4 mesi non si cerca un cliente"

Mirco ha deciso il 13/12 (18:48): non si contattano clienti adesso, e la costruzione della v1 non si blocca. Il
pilot resta quindi dopo T5, come nel piano e nella tabella di marcia. Il tempo fino al pilot è quello della sezione 2:
6,5-10,5 settimane con due macchine.

## Revisione

- **Skill gstack:** `plan-ceo-review` completa, modalità HOLD SCOPE (deciso da Claude, da rivedere). Il memo
  risponde a una domanda; ogni aggiunta di lavoro è un lavoro nuovo e aspetta il sì di Mirco (caso 5).
- **Controllo dei fatti (15 affermazioni):** 11 confermate con git, file o fonti; 4 corrette.
  - Una griglia non dura "una notte". Il giro 1 è durato circa 6 ore tra codice e misura; il giro 2 dura 7-8 ore.
  - Il "5 difetti" non era preciso: ora c'è "altri difetti, alcuni critici".
  - "Nessuno lo fa nelle microVM" era troppo forte: Google e AWS lo fanno, ma per sé. "ScaleOps non lo fa"
    diventa "le sue pagine non lo nominano".
  - La regola "niente licenze" di CLAUDE.md riguarda il prezzo, non le licenze del software: la licenza di Substrate resta citata.
- **Aggiunte:**
  - la risposta breve in cima;
  - Google Agent Substrate come pezzo open source da cui partirebbe un team in casa, con la sua strada (misurarlo, con il
    sì di Mirco);
  - la spesa per le due macchine dietro la stima (ora 6,5-10,5 settimane al pilot, vedi sezione 2);
  - la fonte del Vertical Pod Autoscaler, verificata.
- **Decisioni prese da me, da rivedere:** la modalità HOLD SCOPE, e Substrate scritto come proposta, non come
  lavoro accettato.
- **Aperte per Mirco:** il sì alle due macchine (spesa); il sì a misurare Substrate (lavoro nuovo); a chi proporre i
  primi pilot (cliente).
- **Revisore esterno, giro 1** (istanza di Claude tipo Plan, solo file e domanda; Codex non installato): direzione
  giusta, onestà "media", 10 rilievi (4 alti). Applicati tutti e 10: risposta "No" in cima; "scritto in un giorno"
  corretto (sopra exp3-exp8, una data di commit non è il tempo di lavoro); conteggio commit per ramo e per tutti i
  rami; calcolo della stima mostrato con le dipendenze; il team in casa ha meno da
  provare di noi; ScaleOps come segnale debole; data del numero di Cast AI; dove gira il giro 2; ritiro esplicito
  del "pilot dopo T5" (poi annullato dalla decisione di Mirco delle 18:48, sezione 4); demo segnata come prevista. Fonti web confermate dal revisore.
- *Storia (i numeri di questi due giri sono superati dai giri successivi).*
- **Revisore esterno, giro 2** (nuova istanza, solo file e domanda): risposta di fondo giusta, 10 rilievi (1 alto).
  Applicati tutti: le "6 ore" erano il giro 1 sbagliato, ora il ciclo valido (18 ore o più); T1 con la sua durata
  (1,5-2,5 settimane) e stima rifatta da un programma in due modi (`lab/exp15-tempi/stima.py`): 6-10 settimane al
  pilot, 9-15 al prodotto finito con le microVM; costo del cluster GKE; rischio Substrate sulle microVM; data di
  Cast AI tolta; nota sulla licenza corretta; "28 contro 19" tolto; orario 13:34.

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 1 | ISSUES OPEN | mode: HOLD_SCOPE, 0 critical gaps; 4 fatti corretti, 4 aggiunte |
| Outside Review | Claude subagent (native fallback) | Independent 2nd opinion | 5 | clean | vedi la tabella "Giri di revisione" sotto |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 0 | — | non applicabile: memo senza codice |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | — | nessuna interfaccia |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | — | non applicabile |

- **OUTSIDE COVERAGE:** ripiego nativo (istanza di Claude tipo Plan), 5 giri.
- **VERDICT:** CEO fatta; ultimo giro del revisore esterno (5) PULITO. I conteggi dei commit sono una fotografia fino alle 19:17 italiane del 13/12.

**UNRESOLVED DECISIONS:**
- Sì di Mirco alle due macchine in parallelo (spesa, caso 1)
- Sì di Mirco a misurare Google Agent Substrate sul banco (lavoro nuovo, caso 5)
- A chi proporre i primi pilot (cliente, caso 3): non ora, Mirco ha deciso il 13/12 alle 18:48 di non contattare clienti

## Giri di revisione (metodo di CLAUDE.md del 13/12: finito solo con un giro pulito, zero critici e zero alti)

| Giro | Chi | Critici | Alti | Medi | Bassi | Esito |
|---|---|---|---|---|---|---|
| 1 | plan-ceo-review + revisore esterno | 0 | 4 | 5 | 1 | corretti tutti |
| 2 | revisore esterno nuovo | 0 | 1 | 5 | 4 | corretti tutti |
| 3 | revisori esterni del piano v1 (che leggono anche questo memo) | 0 | 0 | 2 | 1 | intestazione 6-10; T6 e T8 con il loro costo; storia segnata. **Pulito** |

| 4 | revisore esterno nuovo, con la regola degli errori provati | 0 | 0 | 1 | 0 | pilot ora come in tabella e piano (dopo T5, decisione di Mirco delle 18:48). **Pulito** |
| 5 | revisore esterno nuovo, sulla correzione del giro 4 | 0 | 0 | 1 | 4 | conteggi del giro 3 corretti (2 medi, 1 basso), righe vecchie segnate, riga della Demo corretta. **Pulito**; le correzioni ripassano nel giro 6 insieme al piano |
