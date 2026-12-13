# Decision memo: il modo diverso per gli agenti è "ricalcolare invece di conservare"

## Cosa ha verificato / cosa NON ha verificato

**Verificato:**
- Le misure dell'esperimento 0 sul metodo "ricalcolare" (spegnere e riaccendere i programmi ricostruibili), calcoli rifatti con awk.
- Le citazioni di Ambar, Serena #2250, aft #1179 e degli altri strumenti, lette sulle fonti.

**NON verificato (o non trattato):**
- **Il metodo di questo memo è superato** dalle prove 1, 2 e dalla stima C0 (`agenti-dopo-prova1.md`): non va usato come stato attuale.
- Tutto il "Cosa non è dimostrato" (sezione dedicata): agente simulato, progetto piccolo, annuncio del tool a 1,5 s ipotizzato, confronto solo con la compressione semplice.
- Che nessuno lo faccia oltre le ricerche del 12/12.

Generato con /office-hours (gstack) il 12 dicembre 2026, sessione memo, modalità Discovery.
Branch: claude/agenti. Stato: da rivedere con Mirko.
Mandato di Mirko: "devi trovare quello che stavamo cercando adesso. Cosa fa e come lo facciamo in modo diverso stile Olix?".
Le scelte segnate "deciso da Claude, da rivedere" vanno riviste da Mirko.

Etichette:
- [misurato] = nostro esperimento;
- [calcolo] = programma salvato e rifatto con awk;
- [fonte] = letto sul testo originale;
- [venditore] = numero dichiarato da un'azienda;
- [non verificato].

## Cosa vendiamo e a chi (una riga)

Vendiamo un componente software che libera la RAM delle sandbox degli agenti AI mentre l'agente aspetta il modello.

Il primo cliente sono gli app builder e gli agenti che scrivono codice. Ogni loro sandbox tiene accesi dev server,
language server e test watcher. Il secondo cliente sono le piattaforme che ospitano quelle sandbox (E2B, Daytona, Modal).

Il prezzo segue la regola fissata da Mirko: pilot a prezzo fisso, poi una percentuale della RAM risparmiata verificata.

## Cosa abbiamo imparato

- **Il problema c'è e costa.** I dati vengono da paper, da utenti e da un venditore:
  - Ambar (Meta e UT Austin): "memory reservations approach full capacity while more than 90% of CPU cores remain idle" [fonte].
  - Un utente di Serena: "Five idle sessions like this hold about 30 GB of language-server memory" [fonte, issue #2250].
  - La PR #1179 di aft: "34 idle TypeScript servers holding 31.5 GB of swap" [fonte].
  - Vercel fa pagare la memoria anche durante le attese [venditore].
- **I concorrenti conservano.** MEXT (AMD), TideSand, Ambar e AgentZip spostano o comprimono le pagine di memoria, senza
  sapere cosa c'è dentro [fonte]. Nella nostra prova la sola compressione toglie il 52-53% [misurato].
- **Il pezzo che manca è ricalcolare.** Una parte della memoria della sandbox è fatta di programmi che si ricostruiscono
  dai file su disco: language server, test watcher, dev server. Spegnerli e riaccenderli costa CPU, e sui server degli
  agenti la CPU è quasi tutta ferma.
- **Cosa fanno già gli altri** [fonte]:

  | Chi | Cosa fa | Cosa manca rispetto a noi |
  |---|---|---|
  | aft (strumento per agenti) | spegne i language server dopo minuti di inattività | non segue le attese del modello |
  | Serena | stessa cosa, proposta accettata | non seguono le attese del modello |
  | TenonAgent | butta via l'intera sandbox | rifiuta se dentro girano programmi in background |
  | SpecBox | prepara sandbox intere leggendo il testo del modello | lavora su sandbox intere, non sui programmi dentro una sandbox |
  | drey | un solo language server per cartella, condiviso | lavora tra persone sulla stessa cartella |

  La combinazione nostra non l'abbiamo trovata: spegnere ad ogni attesa del modello, riaccendere all'annuncio del tool,
  solo i programmi che servono a quel tool.
- **La pulizia dentro i programmi (garbage collector) non ha funzionato su Node.** Su Node la memoria cambia dello
  0-1% [misurato, sezione "Misura della pulizia" di `lab/exp0-agenti/README.md`]. È stata tolta dalla lista per Node.
  Su Python non è provata.

## Il metodo

1. Il componente riconosce nella sandbox i programmi ricostruibili dai file: language server, test watcher, dev server.
2. Quando l'agente aspetta il modello, li spegne. La loro memoria sparisce, invece di essere compressa o spostata.
3. Il resto della memoria si comprime come fanno i concorrenti.
4. Quando il modello, mentre scrive la risposta, annuncia il tool, il componente riaccende solo i programmi che servono
   a quel tool, già "scaldati".
5. Se il modello chiama un programma spento, il programma si riaccende da solo. È più lento, ma non si rompe niente.

Funziona per qualsiasi linguaggio: lavora sui programmi interi, non dentro di loro.

## Le misure

Fonte: due giri di prove sullo stesso banco dell'esperimento 0 (agente simulato, progetto date-fns), 3 prove per tipo,
alternate, sulla stessa macchina [misurato; calcolo rifatto con `lab/exp0-agenti/script/verifica_awk.sh`]. "MB" = MiB.
Programma: `lab/exp0-agenti/script/analyze_ricalcolo.py`. Dati: `lab/exp0-agenti/risultati_ricalcolo/`.

| | Memoria durante le attese | Lavoro | CPU |
|---|---|---|---|
| Nessun prodotto | 377,6 MB | 12.529 ms | 44,5 s |
| Solo compressione (il metodo dei concorrenti, in versione semplice) | 181,3 MB (−52,0%) | −3,7% | +1,0% |
| **Ricalcolo + compressione, versione 2** | **81,2 MB (−78,5%)** | −0,2% | +35,7% |

La versione 1 (language server riacceso freddo, watcher che rifaceva tutti i test) aveva un suo giro: nessun prodotto
384,7 MB, solo compressione 180,9 MB, ricalcolo 120,7 MB (−68,6%), lavoro +5,3%, CPU +146,8%. Le percentuali sono
sempre rispetto al "nessun prodotto" dello stesso giro.

Lettura dei numeri:
- La versione 2 usa il 55,2% di memoria in meno della sola compressione, in relativo: 81,2 MB invece di 181,3 MB.
- Il tempo di lavoro non cambia oltre il rumore tra una prova e l'altra.
- Il language server risponde in 2 ms (mediana, su 9 richieste per gruppo; numero senza secondo modo di calcolo).
- Il costo è la CPU: circa 0,06 core in più in media.

## Cosa non è dimostrato

Un risultato così grande dopo poche misure va sospettato. Mirko lo ha detto chiaro, e i motivi concreti sono questi:
1. **L'ambiente l'abbiamo costruito noi.** L'agente è simulato, il progetto è piccolo e i programmi da spegnere li
   abbiamo scelti noi. Nelle sandbox vere la parte ricostruibile può essere molto più piccola. Ambar, sui container,
   misura che "the task's own processes hold only 2.5–6% of the memory". Il resto è ambiente (40-46%), harness
   dell'agente (28%) e piattaforma (24-27%) [fonte].
2. **Ricostruire costa poco solo su un progetto piccolo.** Qui il language server è pronto in 0,6 s. Su un monorepo può
   metterci minuti [non verificato].
3. **Il confronto è contro la compressione semplice.** Non abbiamo confrontato la versione migliore dei concorrenti
   (previsione delle pagine di Ambar, codec di AgentZip). Non abbiamo confrontato nemmeno lo spegnimento a timer.
4. **L'annuncio del tool 1,5 s prima è un'ipotesi.** Non l'abbiamo misurato su un modello vero.
5. **Nelle prove senza prodotto il language server non viene scaldato all'avvio.** Per questo il confronto sui tempi
   di risposta ci favorisce.
6. **L'annuncio è sempre giusto.** L'agente simulato sceglie il tool prima dell'attesa: con un modello vero l'annuncio
   può sbagliare. La riaccensione di emergenza (passo 5 del metodo) non è mai scattata: non è provata.
7. **Il tempo di lavoro non contiene l'attesa del language server.** Il tool `lsp` dell'agente simulato non aspetta la
   risposta. Il tempo di risposta è misurato a parte, su sole 3 richieste per prova.
8. **La versione 2 cambia due cose insieme** (scaldamento e watcher che non rifà i test): non si sa quanto vale ciascuna.

## La decisione

**Si lavora su questo metodo** (deciso da Claude, da rivedere).

Diventerà un risultato serio solo con mesi di prove fuori dal nostro laboratorio. Il primo passo è la prova 1 qui
sotto. Un'estensione possibile, da provare se la parte ricostruibile della singola sandbox risulta piccola: "un language
server caldo per progetto, condiviso da tanti agenti" invece di uno per agente. Per agenti che modificano i file in modo
diverso non l'abbiamo trovato fatto da nessuno [non verificato oltre le ricerche del 12 dicembre].

## Le prove da fare (in ordine)

1. **Misura della parte ricostruibile in sandbox vere.** Prendere tre sandbox open source: quella di OpenHands, quella di
   SWE-agent e un template di app builder con dev server (da scegliere e scrivere nel risultato). Farle lavorare su un
   compito vero e misurare, durante le attese del modello:
   - la memoria di ogni processo (RSS) e la cache dei file, separate;
   - quali processi sono "ricostruibili": si possono spegnere e riavviare senza perdere lavoro, perché il loro stato
     viene dai file su disco (language server, dev server, watcher, demoni di build). L'agente stesso, la shell con il
     suo stato e i kernel Jupyter non lo sono.

   Serve un modello vero, quindi una chiave API e un budget, oppure tracce registrate: da chiedere a Mirko.
   Senza questo numero il resto non conta.
2. **Costo di riaccensione su progetti grandi.** Language server e dev server su monorepo veri (TypeScript, Python, Go).
3. **Confronto con i concorrenti migliori.** Spegnimento a timer (come aft), TideSand (open source) e compressione con
   previsione delle pagine.
4. **Annuncio del tool su un modello vero.** Quanto prima, nel testo del modello, si capisce quale tool arriva.
5. **Tante sandbox sullo stesso server.** Quanti agenti in più ci stanno, con la CPU in più che il metodo richiede.

## L'unica azione

Entro il 31 dicembre 2026, se Mirko dice "sì": la prova 1 su almeno 3 sandbox vere (open source).

Il numero da ottenere: quanta della memoria durante le attese sta in programmi ricostruibili. La soglia per continuare
è almeno il 25%.

## KILL/CONTINUE

Entro il 31 gennaio 2027:
- **CONTINUE** se nelle sandbox vere la parte ricostruibile è almeno il 25% della memoria nelle attese, e il metodo usa
  almeno il 20% di memoria in meno (in relativo: per esempio 80 MB invece di 100) sia della sola compressione sia dello
  spegnimento a timer, senza rallentare il lavoro più del 5%. Il tempo di lavoro deve comprendere l'attesa delle
  risposte dei programmi riaccesi.
- Se la parte ricostruibile è piccola, si passa all'idea del language server condiviso, che non dipende da quanto pesa
  nella singola sandbox ma da quanti agenti lavorano sullo stesso progetto. Non si chiude l'idea agenti senza aver
  provato anche quella.

## Cosa ho notato di come pensa Mirko

- "se mi porti un risultato wow dopo un paio di misure, molto probabilmente c'è qualcosa che non va": per questo la
  sezione "Cosa non è dimostrato" viene prima della decisione.
- "Non voglio trovare l'idea che nessuno fa, voglio ... farla in modo diverso": il mercato è validato dai concorrenti.
  La differenza sta nel ricalcolare invece di conservare.
- "stiamo sempre allacciati al linguaggio di programmazione": per questo il metodo lavora sui programmi interi.

## Fonti

- Ambar (Meta e UT Austin), arXiv 2611.35212: https://arxiv.org/abs/2611.35212 (sezioni 1, 3.1, 3.2).
- TideSand: https://arxiv.org/abs/2611.31118 · AgentZip: https://arxiv.org/abs/2609.11294 ·
  TenonAgent: https://arxiv.org/abs/2611.00051 (sezione 3.3 e appendice D.1) · SpecBox: https://arxiv.org/abs/2607.23933
- Serena, issue #2250 "Optional idle shutdown of language servers": https://github.com/oraios/serena/issues/2250
- aft, PR #1179 (spegnimento dei language server inattivi): https://github.com/cortexkit/aft/pull/1179
- drey (un language server per cartella, condiviso): https://github.com/mario/drey
- Vercel Sandbox, prezzi: https://vercel.com/docs/sandbox/pricing
- Claude Code, language server nei plugin: https://code.claude.com/docs/en/plugins/code-intelligence
- MEXT (AMD) e gli altri strumenti a pagine: `docs/memos/agenti-modo-diverso.md`, sezione delle fonti.

Le citazioni di Serena, aft, drey e della documentazione di Claude Code sono state ricontrollate parola per parola sulle
pagine il 12 dicembre. Le citazioni dei paper vengono da letture complete fatte da agenti di ricerca, con un secondo
controllo sulle frasi principali.

Glossario:
- **app builder**: servizi che costruiscono un'app web da una richiesta in linguaggio naturale. Ogni progetto
  dell'utente gira in una sandbox con un dev server per l'anteprima.
- **sandbox**: il computer isolato (container o macchina virtuale) dove l'agente esegue i comandi.
- **harness**: il programma che fa girare l'agente (chiama il modello, esegue i tool).
- **language server (LSP)**: il programma che dà all'editor o all'agente errori, definizioni e completamenti di un
  linguaggio.
- **zram**: memoria compressa dentro la RAM, usata come swap.
- **cgroup**: il meccanismo di Linux che misura e limita la memoria di un gruppo di processi.
- **evento `soon`**: nella simulazione, il momento in cui il modello annuncia il tool, 1,5 s prima della fine
  dell'attesa.
