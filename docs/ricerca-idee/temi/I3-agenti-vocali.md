# I3 – Candidato H3-A: software che migliora ogni giorno gli agenti vocali già in uso, pagato a percentuale dei minuti tolti agli operatori

Ricercatore: giro 4, prefisso I3, 13/12/2026 sera. Regole: `istruzioni-giro4.md` + `istruzioni-ricercatori.md`.
Scheda di partenza: `temi/H3-mercati-ai-nuovi.md`, sezione A (letta per intero, con tutte le fonti che cita).

## Cosa ho verificato / cosa NON ho verificato

- **Verificato su pagine lette:** cosa fanno davvero Retell, Vapi, Decagon, Sierra, ElevenLabs, LiveKit, Cekura,
  Coval, Roark, Bluejay, Hamming, Leaping, Parloa, Aloware sul "ciclo di miglioramento" e come si fanno pagare;
  costo del lavoro di un operatore (USA da BLS via Retell; Italia dal decreto del Ministero del Lavoro); regole
  di accesso ai dati (Retell, GDPR); come si misura il risultato (holdout, metriche di guardia, finestra di
  ricontatto).
- **Calcolo:** `calcoli/I3_valore_trasferimento.py` (uscita in `.out`), rifatto in modo indipendente con
  `calcoli/I3_valore_trasferimento.awk` (ricostruisce i totali pubblicati da Retell): stesso risultato.
- **NON verificato (dato non pubblico):** il prezzo di Vapi Agent Loop (non ancora pubblicato, GA "early next
  year"); quanto i clienti usano davvero queste funzioni; la distribuzione dei volumi dei clienti Retell (ho solo
  la media); se un cliente pagherebbe il 20% per sempre. Nessun contatto con aziende (vietato).

## Pagine

**Ricerche WebSearch usate: 24 su 40.**

**Lette per intero, nuove (43):** I3001, I3003, I3004, I3005, I3006, I3007, I3008, I3009, I3010, I3011, I3013,
I3015, I3016, I3017, I3018, I3019, I3020, I3021, I3022, I3023, I3025, I3026, I3028, I3030, I3031, I3032, I3033,
I3034, I3035, I3036, I3037, I3038, I3040, I3041, I3042, I3044 (non pertinente: è un audio del Garante), I3045
(decreto: prime tre tabelle riga per riga, ultime tre solo le righe di totale), I3046, I3047, I3048, I3049,
I3051, I3053, I3055, I3056.
**Rilette per intero dalla scheda H3 (11):** H3005, H3006, H3033, H3034, H3037, H3047, H3048, H3051, H3052,
H3053, H3055.
**Bloccate o vuote (7):** I3002 e I3014 (runtimewire, solo l'attacco, poi registrazione), I3012 (404, Homebrew su
Bluejay), I3024 (404, dev.to), I3027 (vuota, forum Retell GDPR), I3039 (vuota, Ipsoa), I3043 (403, Towards Data
Science).
**Scaricate e NON lette (non citate):** I3029 (DPA di Retell), I3050 (Vapi Series B, uso I3051), I3052 (Bland
GDPR, uso I3053), I3054 (Fini).

---

## Cosa vendiamo e a chi (una riga)

A un'azienda che ha già un agente vocale su Retell/Vapi/ElevenLabs, un programma che legge le chiamate, trova
dove l'agente fallisce o passa all'operatore, prova correzioni e le propone; pilot a prezzo fisso, poi una quota
del risparmio sui trasferimenti all'operatore evitati.

## Sintesi in 5 righe

1. **Il prodotto descritto esiste già, dentro le piattaforme su cui dovrebbe stare.** Nel 2026 Sierra, Decagon,
   Retell, ElevenLabs, Vapi e LiveKit hanno lanciato ognuna il proprio ciclo "leggi chiamate → trova errori →
   proponi correzione → prova → manda su una parte del traffico → misura". Vapi lo chiama "Agent Loop" ed è
   proprio il nostro candidato, quasi parola per parola.
2. **La scheda H3 diceva "Retell non lo fa perché non vuole squadre di ingegneri": è superata.** Retell lo fa
   nel prodotto (Conductor, giugno 2026). E la pagina prezzi di Vapi citata da H3 (H3005) aveva già in alto il
   banner "Recursive self-improvement is here. Get early access to Agent Loop".
3. **Il valore c'è:** un trasferimento evitato vale circa $4,8 negli USA e €2,6 in Italia; per il cliente medio
   Retell e -5 punti di trasferimenti, il 20% fa circa $1.200 al mese (USA) o €650 (Italia).
4. **Ma la parte software costa quasi zero al cliente** (Conductor: 30 messaggi gratis al giorno; Cekura e Coval
   $500/mese; la "skill" di Cekura è pubblica su GitHub e gira con Claude) **e il modello a percentuale è
   contestato** proprio in questo mercato (Decagon: quasi tutti i clienti scelgono di non pagare a risultato).
5. **Verdetto: cade nella forma H3-A**, con le prove sotto. Restano due spunti stretti (sezione 7), non
   candidati.

---

## 1. Chi lo vende già (pagine lette)

### Le piattaforme di agenti: il ciclo è già una funzione inclusa

| Chi | Cosa fa davvero (dalla pagina) | Da quando | Prezzo |
|---|---|---|---|
| **Vapi – Agent Loop** | "It builds the agent, scores every call against your goal, finds the ones that missed, drafts a fix, tests it, ships it to a slice of live traffic, and measures whether the number moved." Se il numero scende "it rolls back automatically" [fonte: I3001] | Early access 11/11/2026, "GA planned for early next year" [I3001] | Non pubblicato. Pezzi già nel cruscotto: simulazioni e traffic splitting [I3001, I3030] |
| **Retell – Conductor** | "When a call goes wrong... It analyzes what happened, turns the call into a test case, suggests a fix, and reruns simulations" [I3003]; da settembre legge Call History, Analytics, AI QA [I3011]. Limite dichiarato: non programma lavori; "Continuous improvement is a longer-term direction for the product" [I3011] | 23/06/2026 [I3003]; 15/09/2026 [I3011] | "30 free credits per user and 200 per workspace, every day; $0.20 per credit after that" [H3006]; AI QA $0,10/min [H3006] |
| **Decagon – Duet Autopilot** | "translating signals from production conversations directly into validated agent updates, ready for human review" [I3006]; misura ogni modifica "against baseline CSAT and deflection values recorded before the change shipped" [I3007]; un cliente: "we consistently accept almost 100% of Autopilot's suggestions" [I3007] | 9/06/2026 [I3006, I3010] | Non pubblicato [I3010] |
| **Sierra – Ghostwriter** | "in the improve stage it watches conversations, metrics and releases against your goals and proposes the next change" [I3019] | 25/03/2026 [I3019] | Non pubblicato; Sierra vende a risultato [I3018] |
| **ElevenLabs – Spotlight + Experiments** | Spotlight "reviews every conversation... and then suggests the next improvement" [I3031]; Experiments: A/B su traffico reale con containment, costo per risoluzione [I3032] | Experiments 19/02/2026 [I3032]; Spotlight 9/07/2026 [I3031] | Incluso nella piattaforma (non letto un prezzo a parte) |
| **LiveKit – agent improvement loop** | Il ciclo lo fa il tuo agente di codice (Claude Code, Codex): "analyze what's failing, improve your agent's code, simulate the change, and ship it as a pull request" [I3009] | 10/12/2026 [I3009] | Gratis con il framework open source; si paga il modello |

### Gli strumenti di test: anche loro ora propongono la correzione

| Chi | Soldi | Cosa fa | Prezzo |
|---|---|---|---|
| **Coval** | "$28m Series A", totale "$31m"; "More than 60 organisations", tra cui Zoom e Deepgram [I3015] | "Recursive loops for agent improvement" [H3052] | Starter $100/mese, Growth $500/mese, Enterprise "Starting at $4,500/month" [I3034] |
| **Cekura** | YC; "60K+ voice AI calls evaluated daily" [I3008] | Skill `cekura-self-improving-agent`: diagnostica, modifica prompt su Vapi/Retell, rilancia i test "until the full validation set hits 100%" [I3008]. Enterprise: "Self-improvement loop", "KPI improvement from production calls", "AI forward-deployed engineering program" [I3033] | $0,25/min test; Startup $500/mese [I3033] |
| **Roark** | YC W25; ">10M minutes of calls" in 6 mesi [I3013] | "failed calls automatically become repeatable tests" [I3013] | $0,15/min simulato [I3035] |
| **Bluejay** | YC X25; "Raised $4M" (titolo di notizia sulla pagina YC [I3021]; il comunicato Homebrew è 404 [I3012]); il CTO si descrive come "the first quality assurance agency for voice AI" [I3021] | "We tell you what went wrong with production calls, and how to fix it" [I3021] | Growth $500/mese [I3035] |
| **Hamming** | Non trovato | Diventato "the security layer"; "One click turns a production failure into a regression test" [H3051] | Non pubblicato [H3055] |
| **Tuner, Cyara Botium** | — | Monitoraggio e test [I3035] | Tuner da $39/mese [I3035] |

### Chi già vende "agente che migliora da solo" + prezzo a risultato

- **Leaping AI** (YC W25; "Raised $4.7 Million", titolo di notizia sulla pagina YC [I3017]): "the agent autonomously performs post-call
  analysis, changes itself and runs A/B tests... day-on-day improvement on the rate of call transfers to humans"
  [I3017]; "with some clients we have outcome-based pricing" [I3016]. È una piattaforma intera, non uno strato
  sopra Retell.
- **Aloware**: prezzo a risultato e "A team of voice engineers monitors your agent's performance weekly and ships
  prompt, voice, and routing updates" [I3056]; consiglia il risultato solo sopra "10,000+ ... calls per month"
  [I3056].
- **CallHippo**: agente gestito pagato "only when a demo books" [I3020].
- **Sierra** a risultato [I3018]; **Parloa** a consumo, risultato "supported when it makes sense" [I3037],
  budget minimo stimato da terzi "around $300,000 per year" [I3038].

### Le agenzie (lavoro a mano)

Retell descrive quattro modelli di prezzo delle agenzie, tra cui "per outcome" [I3022]; dice che il margine
muore per il supporto non pagato e che gli strumenti di QA servono a fare "an hour a week" invece di "a day a
week" per cliente [I3022]. Vapi: "Today our forward-deployed engineers run that loop by hand for customers. The
only alternative is a professional services contract... at a tremendous fee" [I3001].

## 2. I clienti se lo fanno in casa?

Sì, ed è la via che le piattaforme spingono:
- Vapi: "Nearly every customer we talked to in discovery this year had built their own version: a monitoring
  dashboard, a simulation harness, a script that reads transcripts and flags what broke" [I3001].
- Retell: "Across the platform, 80% of production minutes run through agents customers build and manage
  themselves" [I3022, I3023]; Asbury (157 concessionarie, 3,1M minuti/anno) gestisce gli agenti con i propri
  sviluppatori [H3033].
- Cekura pubblica il ciclo come skill per Claude: "/plugin marketplace add cekura-ai/cekura-skills" [I3008].
- LiveKit lo fa fare a Claude Code sul codice del cliente [I3009].

## 3. Chi paga, chi firma, quanto vale

**Chi firma.** Il responsabile del servizio clienti / operazioni: ElevenLabs scrive "For a VP of CX or Head of
Operations" [I3031]; il proprietario operativo è "One named person on your side", il "CX automation engineer"
[H3048]. I responsabili del servizio mettono in AI una mediana del 12% del budget 2025, ma "only 24% showed
positive financial returns" [H3037].

**Quanto vale un minuto/una chiamata tolta all'operatore.**
- USA: salario mediano $21,53/h, salario = 70% del costo totale → circa $0,51 per minuto pagato; con
  l'ipotesi Retell di 60% di tempo in chiamata e 6 minuti di gestione, una chiamata costa circa $5,13 di lavoro
  [I3025].
- Italia (fonte ufficiale): costo medio "al minuto di effettiva prestazione", dicembre 2026, da €0,3699
  (livello 1) a €0,5864 (livello 5s); livello 3 €0,4908 [I3045]. Solo lavoro, senza supervisione, sistemi,
  locali.
- Gartner 2019: canali assistiti $8,01 a contatto [I3025, citazione di Retell].

**Quanti minuti fanno i clienti tipo.** Media Retell: 100M chiamate/mese su 4.000 clienti = 25.000 chiamate al
mese per cliente [deduzione da H3033; è una media, la mediana è probabilmente molto più bassa: non verificato].
Asbury: 3,1M minuti/anno [H3033]. Leaping: Hawesko ">1.000 calls per day", un BPO ">5.000 calls a day" [I3017].
Vapi: Ring manda "100% of our inbound volume" su Vapi [I3051].

**Calcolo** (`calcoli/I3_valore_trasferimento.py`, rifatto in `.awk`):

| Caso | Trasferimenti evitati/mese | Risparmio USA/mese | Quota 20% USA | Quota 20% Italia |
|---|---|---|---|---|
| Cliente medio Retell (25.000 chiamate), -2 punti | 500 | $2.413 | $483 | €258 |
| Cliente medio Retell, -5 punti | 1.250 | $6.033 | $1.207 | €646 |
| Cliente medio Retell, -10 punti | 2.500 | $12.065 | $2.413 | €1.292 |
| Cliente grande tipo Asbury (86.111 chiamate), -5 punti | 4.306 | $20.779 | $4.156 | €2.226 |

Valore di un trasferimento evitato: $4,83 (USA) e €2,58 (Italia), sottraendo 3 minuti AI in più per chiudere la
chiamata [ipotesi]. Il secondo metodo ricostruisce i totali Retell ($2.476 e $1.433 per 1.000 chiamate contro
$2.478 e $1.434 scritti [I3025]) e dà $5,22 senza minuti AI extra, $4,83 con: coincide.
Perché il 20% valga quanto un abbonamento Cekura/Coval da $500, servono 518 trasferimenti evitati al mese.

**Lettura [deduzione]:** il risparmio è vero ma per cliente è piccolo (centinaia o poche migliaia di dollari al
mese). Le piattaforme lo danno quasi gratis, quindi la nostra quota dovrebbe valere più del loro strumento
gratuito, ogni mese, su un numero che la piattaforma stessa misura.

## 4. Difendibile contro "lo rifaccio con Claude e open source"?

**No, con prove.** Non è un'ipotesi: è quello che i venditori stessi distribuiscono.
- Cekura: la skill completa è pubblica ("The full skill lives at cekura-self-improving-agent on GitHub") e
  modifica direttamente gli agenti Vapi via PATCH [I3008].
- LiveKit: "schedule Claude Code or Codex to run the agent improvement loop every morning" [I3009].
- I pezzi difficili (simulazione, traffico diviso, versioni, rollback) sono funzioni native: Retell A/B per
  percentuale [I3036], Vapi traffic splitting con "stickiness" del chiamante [I3030], ElevenLabs Experiments
  [I3032].
- Quello che la scheda H3 indicava come non copiabile: (a) la misura onesta con gruppo di controllo → ora
  nativa (Decagon misura contro la base [I3007]; Vapi Experiments "call the winner" [I3001]); (b) la libreria
  di errori che cresce con i clienti → Retell "2000+ pieces of deployment best practices" da migliaia di agenti
  [I3003], Vapi "over a billion calls" [I3001]: hanno molti più dati di noi; (c) il rischio spostato su di noi →
  resta l'unico punto vero (vedi 5).

## 5. Domande da investitore

**Perché un'azienda compra noi e non il concorrente?** Con quello che ho letto, non trovo una risposta
difendibile:
- Contro la piattaforma: la piattaforma vede tutte le chiamate, possiede le versioni, il traffico diviso e il
  rollback, e dà il ciclo come funzione inclusa [I3001, I3003, I3006]. Noi lavoreremmo con una chiave API
  sopra il loro sistema.
- Contro Cekura/Coval: costano $500/mese con prezzo pubblico [I3033, I3034]; Cekura offre già il servizio
  "forward-deployed" in Enterprise [I3033].
- Contro un'agenzia: l'agenzia usa gli stessi strumenti gratuiti e può già prezzare "per outcome" [I3022].

**Il "metodo diverso" stile Olix era il prezzo a risultato.** Le prove dicono che in questo mercato è il punto
debole, non quello forte:
- Decagon: "the vast majority of its customers choose per-conversation pricing, because costs scale with usage
  and nobody argues over what counts as a resolution" [H3047].
- Retell: "The right one follows responsibility: when customers control the agent, usage-based pricing offers
  transparency" [H3034]. CallHippo: "Outcome-based pricing only works if the vendor is responsible for the
  outcome" [I3020]. Noi non controlleremmo né la piattaforma né le decisioni del cliente.
- TechTarget: "Outcome-based pricing is real, but it is being sold ahead of any agreed way to score it"; "the
  party choosing the stand-in is the party sending the invoice"; il passaggio a metà (AI che prepara, umano che
  chiude) "has not resolved how to price" [I3047].
- Parloa (concorrente che vende a consumo, quindi di parte) elenca le clausole che fanno litigare: "no
  escalation", finestra di ricontatto, completamento confermato, chiamate abbandonate [I3046].

Dove il prezzo a risultato funziona davvero è quando il risultato si conta da solo in un sistema esterno
(appuntamento prenotato, lead qualificato, pagamento incassato) e il venditore gestisce tutto l'agente: Aloware
[I3056], CallHippo [I3020], Leaping [I3016]. Non è il nostro caso (noi saremmo uno strato sopra l'agente di un
altro).

## Domande specifiche dell'incarico

**Perché Retell/Vapi non lo fanno (e se stanno per farlo)?** Lo fanno già. Retell: Conductor dal 23/06/2026,
con il miglioramento continuo dichiarato come direzione [I3003, I3011]. Vapi: Agent Loop in early access dall'
11/11/2026, GA "early next year" [I3001]. Decagon, Sierra, ElevenLabs, LiveKit pure (tabella 1). Nessuno di loro
vende il servizio a percentuale: Retell perché vuole che il cliente resti padrone ("Every customer should be able
to review voice agent conversations, decide what needs to change, test it, and deploy it themselves" [H3033]);
Vapi perché vuole togliere il lavoro a mano degli FDE con il software [I3001].

**Cosa serve per accedere alle chiamate.**
- Tecnico: una chiave API dello spazio di lavoro del cliente; in Retell ogni workspace ha "its own agents, API
  keys, members, webhooks" [I3023]. Gli strumenti esistenti si collegano in minuti [H3051].
- Legale (UE): il cliente è titolare, noi saremmo responsabili del trattamento: serve un DPA art. 28 con elenco
  dei sub-responsabili e regole di trasferimento fuori UE [I3053]. Retell: "we do not currently operate services
  within the European Union" [I3028]. Registrazione: Italia consenso di una sola parte (art. 615-bis c.p.),
  Germania, Austria, Francia, Belgio, Polonia tutte le parti con sanzioni penali; il GDPR vale comunque [I3053].
  USA sanità: BAA HIPAA [I3028, I3053].
- Fiducia: tutti i concorrenti espongono SOC 2 Type II, HIPAA, GDPR, redazione dei dati personali [H3051,
  I3033, I3034, I3035]; Cekura lavora su una copia ("clone before you optimize") e redige i dati prima dei test
  [I3042]. Un fondatore da solo senza SOC 2 parte dietro [deduzione].

**Come si misura in modo onesto il "minuto tolto".**
1. Gruppo di controllo contemporaneo, non prima/dopo: "Before-after analysis gives you correlation... A holdout
   study gives you causation" [I3048]. In Retell/Vapi/ElevenLabs si fa con la divisione del traffico per
   percentuale [I3036, I3030, I3032], con il chiamante che resta sulla stessa versione [I3030].
2. Metrica principale + metrica di guardia: il contenimento può salire "because more people wore out, not
   because more people actually got helped" [I3049].
3. Contare la risoluzione, non il contenimento: finestra di ricontatto (es. 7 giorni) su tutti i canali, che il
   venditore dell'agente non vede da solo [I3025, I3046].
4. Volume: con 180 conversazioni a settimana un test richiede circa 12 settimane [I3049]. Quindi la misura
   onesta funziona solo sui clienti grandi.
5. Costo: usare il costo al minuto del cliente (USA $0,51/min pagato [I3025]; Italia tabelle ministeriali
   [I3045]).
Tutto questo è possibile, ma i punti 1-2 sono già nelle piattaforme e il punto 3 richiede i dati del contact
center del cliente: chi possiede quei dati è il cliente, non noi [deduzione].

## 6. Cosa va testato (gratis o quasi) per confermare o smentire

1. **Prova del "meglio del gratis".** Account Retell ($10 di crediti, H3047) o Vapi ($5, H3005; richiede un sì
   di Mirko perché usa quote gratuite di un account): un agente da modello, 20 scenari di test con errori noti.
   Confrontare: Conductor / skill Cekura (pubblica) / il nostro ciclo scritto con Claude. Se il nostro non
   chiude almeno chiaramente più errori senza regressioni, il verdetto "cade" è confermato.
2. **Prezzo di Vapi Agent Loop** alla GA (inizio 2027): se fosse caro o limitato all'Enterprise, si riapre uno
   spazio per i clienti piccoli. Da ricontrollare la pagina a gennaio-febbraio.
3. **Distribuzione dei clienti:** quanti clienti Retell/Vapi superano ~10.000 chiamate/mese (sotto questa soglia
   Aloware sconsiglia il prezzo a risultato [I3056] e il test A/B dura mesi [I3049]). Dato non pubblico.

## 7. Verdetto

**Cade, nella forma H3-A** (software che migliora gli agenti vocali sopra Retell/Vapi, pagato a percentuale dei
minuti tolti). Non per la presenza di concorrenti, ma per tre fatti provati:
1. **La parte software è diventata una funzione inclusa nelle piattaforme su cui dovrebbe girare** (Vapi Agent
   Loop, Retell Conductor, Decagon Autopilot, Sierra Ghostwriter, ElevenLabs Spotlight, LiveKit) [I3001, I3003,
   I3006, I3019, I3031, I3009], con prezzo quasi zero (Conductor 30 messaggi gratis al giorno [H3006]) o $500/
   mese per gli strumenti indipendenti [I3033, I3034]. È lo stesso motivo per cui H3 aveva scartato le migrazioni
   di codice (AWS le regala).
2. **Non è difendibile contro "Claude + open source":** la versione di Cekura è pubblica e LiveKit dice di farla
   fare a Claude Code [I3008, I3009].
3. **Il metodo diverso (percentuale del risparmio) è il punto più contestato di questo mercato** e lo sarebbe
   ancora di più per uno strato esterno che non controlla l'agente: Decagon, Retell, Parloa, TechTarget [H3047,
   H3034, I3046, I3047].

La scheda H3 aveva valutato "candidato forte" perché le sue fonti non includevano Conductor e Agent Loop (H3
non aveva potuto fare ricerche web). Il valore economico che H3 aveva calcolato resta vero e confermato da due
metodi (sezione 3).

Ritirare l'idea è una decisione di Mirko: questo è il verdetto della ricerca, con le prove sopra.

### Spunti che restano (NON candidati, non verificati come mercato)

- **Correzioni fuori dalla piattaforma** (nuovi strumenti sulle API del cliente, dati, base di conoscenza):
  LiveKit dice che l'assistente della piattaforma "can only change what the platform exposes... It can't write
  new code against your own APIs" [I3009]. Ma è lavoro su misura per cliente (agenzia) e LiveKit lo dà già agli
  agenti di codice.
- **Arbitro indipendente dei contratti a risultato** (contare risoluzioni vere su tutti i canali): il problema è
  documentato [I3047, I3046], ma è la scheda B di H3, già giudicata debole per mancanza di prove sui soldi.

## Cosa non ho potuto verificare

- Prezzo di Vapi Agent Loop e di Decagon Duet; quanto funzionano davvero (DuetBench è di Decagon stessa [I3010];
  "85% of changes... still represented 30 days later" è un dato del venditore [I3007]).
- La mediana dei volumi dei clienti Retell/Vapi (ho solo la media, H3033).
- Il costo AI al minuto in Italia (€0,12 nel calcolo è un'ipotesi).
- Soldi raccolti da Cekura, Roark, Bluejay, Leaping: solo da titoli o pagine YC, non da comunicati letti.
- Il costo di gestione di una chiamata in Italia oltre al lavoro (supervisione, sistemi, locali): non trovato.
