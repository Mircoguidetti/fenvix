# Decision memo: qualcuno pagherebbe Fenvix? (verifica di mercato, 12 dicembre 2026)

## Cosa ha verificato / cosa NON ha verificato

**Verificato:**
- Il problema esiste: paper (Ambar, TideSand, AWS) e pagine di Vercel, Lovable e Cursor rilette sulla pagina (sezioni 1 e 6).
- Chi paga la RAM riservata non risparmia: confermato dal secondo revisore su Vercel, Daytona, Cloudflare, Blaxel (sezione 9).
- Il tetto di mercato: calcolato da due programmi (`docs/mercato/calcolo/`, Python e awk).

**NON verificato (o non trattato):**
- **Se i clienti della sezione 5 liberano già la RAM in casa:** il verdetto per cliente si basa su pagine pubbliche, non su chi lo fa davvero dentro (vedi `clienti-con-nomi.md` per i nomi controllati uno per uno).
- I ricavi delle piattaforme (Modal, E2B, Daytona) e quindi il tetto di 1-20 M$: numeri dichiarati dalle aziende o da terzi.
- La parte liberabile "in più" del 40%: ipotesi, da misurare (soglia 37% nel KILL/CONTINUE).
- DSec e i prezzi di Modal: letti ma non riletti sulla pagina.
- Che qualcuno paghi per la funzione agenti in particolare: ScaleOps la presenta dal 26/11/2026 (sezione 9), ma che i suoi clienti paghino proprio questa funzione non è verificato.
- "Almeno 8 piattaforme mettono in pausa" ("La risposta", punto 2): conteggio senza fonte accanto nel punto, non riletto pagina per pagina. "Margini 30-60%" (sezione 2): stima di terzi [terzi].
- Il segmento "ambienti di sviluppo aziendali" e i browser per agenti: non verificati.
- Il memo è del 12/12 e parla del metodo di allora (spegnere i programmi ricostruibili), poi superato.

Generato con /office-hours (gstack), modalità Startup, sessione memo; rivisto con /plan-ceo-review (gstack) e con un
revisore esterno indipendente (sezione 8). Ramo: claude/agenti. Stato: da rivedere con Mirko.
Mandato di Mirko (12/12): "voglio che fai una verifica molto molto deep [...] il problema esiste, willingness to pay
esiste [...] Non voglio partire senza una convinzione reale." Solo ricerca, niente codice del prodotto.
Le scelte segnate "deciso da Claude, da rivedere" vanno riviste con Mirko.

Etichette: [docs] documentazione o pagina prezzi ufficiale; [vendor] numero dichiarato dall'azienda; [stampa];
[paper]; [terzi]; [calcolo] programma salvato e rifatto in un secondo modo; [ricontrollato] citazione riletta da me
sulla pagina originale il 12/12; [non verificato].

Materiale completo: `docs/mercato/ricerca/` (4 rapporti, circa 120 fonti con citazioni e URL) e
`docs/mercato/calcolo/` (programmi in Python e in awk, con i risultati).

## Cosa vendiamo e a chi (una riga)

Un componente software che libera la RAM delle sandbox degli agenti AI mentre l'agente aspetta il modello, venduto a
chi possiede quella RAM o la paga a consumo. Ogni numero fuori da questa riga è stato buttato (per esempio i report sul
"sandboxing" di cybersicurezza, e Bolt, che fa girare tutto nel browser).

## La risposta

**No: oggi non c'è la convinzione che chiedi, cioè "se lo costruiamo lo vendiamo".** Non è una chiusura dell'idea
agenti: nessun dato dice che il metodo non funziona. È un no a "costruire per vendere adesso", per tre motivi:

1. **Il problema esiste, ma la torta è piccola.** Se tutte le piattaforme di sandbox con ricavi pubblici ci
   comprassero (quota 100%), incasseremmo tra **1 e 20 milioni di dollari l'anno**, con il valore più probabile
   intorno a 5-10. Con una quota realistica per una startup (10-20%) sono 0,5-2 milioni l'anno. [calcolo]
2. **Chi ha il problema lo sta già risolvendo da solo, spesso gratis per i clienti.** Almeno 8 piattaforme mettono in
   pausa l'intera sandbox quando è ferma, e Google ha donato alla CNCF un progetto open source che lo fa a fine turno.
   Nessuno fa il nostro metodo preciso (spegnere solo i programmi ricostruibili), ma un risultato grezzo c'è già.
3. **Non ho trovato nessuna prova pubblica che qualcuno pagherebbe un fornitore esterno per *questo componente*.** La
   prova più vicina è indiretta: i laboratori AI e le aziende pagano già fornitori esterni per le sandbox intere
   (Daytona, E2B, Modal). Per la parte "memoria" chi sente il costo lo costruisce in casa (Lovable, Modal, Google,
   AWS, DeepSeek, Meta).

## 1. Il problema esiste (provato)

| Prova | Fonte |
|---|---|
| Le sandbox di addestramento e valutazione aspettano il modello il 72% e l'81% del tempo | Ambar, Meta + UT Austin, arXiv 2611.35212 [paper, ricontrollato] |
| Vercel: la CPU non si paga durante "AI model calls", ma "4 GB of provisioned memory counts as 4 GB-hours, including idle time". Nei suoi esempi la RAM è il 77% del conto | vercel.com/docs/sandbox/pricing [docs, ricontrollato] |
| Lovable: "we run around a million sandboxes a day"; il nuovo dev server OJ usa "roughly 6.5x less memory"; "the low memory footprint is what makes running thousands of them at the same time affordable" | lovable.dev/blog/faster-previews-oj [vendor, ricontrollato] |
| Berkeley (gruppo Stoica): CPU e memoria valgono "16.4%, 33.5%, and 74.2% of total cost" su Terminal-Bench; i prezzi dei token calano, il costo delle sandbox no | TideSand, arXiv 2611.31118 [paper, ricontrollato] |
| AWS: gli agenti aspettano in mediana 2,7 s e calcolano 5-40 ms; "A service runs out of environments long before it runs out of processing power" | arXiv 2611.26480 [paper, ricontrollato] |
| DeepSeek: la memoria "may remain pinned long after the CPU becomes idle"; recuperano il 21,2% | DSec, arXiv 2609.22978 [paper] |

## 2. Chi paga davvero la RAM ferma (il punto che cambia tutto)

Liberare RAM dentro una sandbox fa risparmiare soldi **solo a chi possiede la RAM o la paga a consumo**:
- **Piattaforme di sandbox** (E2B, Daytona, Modal, Vercel, Blaxel, Upstash...): più agenti sullo stesso server =
  più margine. Margini stimati 30-60% [terzi]. Upstash regala la RAM ai clienti e la paga lei [docs]. Daytona
  "hardware-constrained" [terzi, non verificato alla fonte].
- **Chi ospita in casa**: Lovable, Replit, Cursor, laboratori AI con flotte proprie, aziende con ambienti di sviluppo
  sui propri server (Coder, Ona).
- **Chi paga la RAM usata**: Modal senza richiesta di risorse fattura `max(request, actual)` [docs], AWS AgentCore V2,
  Fly Sprites, Sailboxes. Qui il conto del cliente scende davvero. Lovable sta su Modal [vendor, case study 2025 non
  letto per intero], quindi il suo conto scenderebbe.
- **Chi paga la RAM riservata** (E2B, Daytona, Vercel, Cloudflare, Render, GitHub): il conto **non scende**, anche
  se dentro la sandbox liberiamo tutto. Il cliente risparmia solo se rimpicciolisce la sandbox, ma il picco durante
  i tool resta. [docs; il ragionamento sul picco è una deduzione mia]

Quindi un app builder che sta su E2B o Vercel non è un cliente: il nostro prodotto non abbassa la sua bolletta.

## 3. Quanto è grande la torta (la bolletta)

Programmi: `docs/mercato/calcolo/tetto_mercato_v2.py`, rifatto in awk in `tetto_mercato_v2.awk`, stessi risultati.
La versione 1 (`tetto_mercato.py`) resta per confronto: il revisore ha trovato due errori (sezione 8).

Cosa si conta: quanto incasseremmo all'anno con "percentuale del risparmio" (17,5%, come Cast AI [docs]) se tutte le
piattaforme di sandbox con ricavi pubblici ci comprassero. Base dei ricavi: Modal 300 M$ [vendor] + E2B 120 M$
[vendor] + Daytona 100 M$ [terzi]. È un minimo: Vercel, Cloudflare, Blaxel e altri non pubblicano i ricavi.
Attese al 72% [paper]. Parte liberabile **in più** rispetto a quello che la piattaforma fa già: 40% (da misurare).

| Metodo | Incasso all'anno (quota 100%) |
|---|---|
| M1a: dai ricavi → costo dei server → parte che dipende dalla RAM | 10,8 M$ |
| M1b: RAM liberata rivenduta a prezzo di listino; RAM = 25% / 40% / 77% del ricavo | 6,6 / 10,5 / 20,2 M$ |
| M2: dal basso, ore di sandbox E2B coerenti con i suoi 120 M$ (taglia base 2 vCPU + 0,5 GiB, vita media 5,5 minuti), poi scalato a tutto il mercato | 0,9-2,0 M$ |
| Un piccolo app builder (RapidNative, 700-1.250 $/mese di sandbox [vendor]), solo se paga la RAM a consumo | 27-49 $ al mese |

Perché M1 e M2 sono così lontani (5-10 volte): M1 suppone che la RAM decida il numero di server; M2 parte dalla
sandbox base di E2B, dove la RAM è piccola (0,5 GiB) e la CPU pesa di più. La verità sta in mezzo, e dipende da un
numero che non è pubblico: quanta parte del ricavo delle piattaforme viene dalla RAM.

**Crescita:** E2B è cresciuta 15 volte in un anno [stampa], Daytona 37 volte nel 2026 [terzi]. Se il mercato triplica
entro il 2028, il tetto triplica. Anche così, nel caso centrale, resta sotto i 30-60 M$ con il 100% del mercato.

**Flotte dei laboratori (segmento B).** Solo DeepSeek ha 380.000 sandbox accese insieme [paper]: con le stesse ipotesi
vale circa 1,3 M$ l'anno di incasso. Dieci laboratori simili farebbero circa 13 M$ [stima, non verificato]. Però
costruiscono in casa (DSec, Ambar di Meta, Sandman di Amazon), e la parte che il nostro metodo aggiunge è piccola
proprio in quelle sandbox: Ambar misura che i processi del compito sono solo il 2,5-6% della RAM [paper].

## 4. Quanto è affollato (la mappa)

La metafora di Mirko: Milano con 0 pizzerie o con 1000. La risposta è un caso a parte: **la nostra pizza precisa non
la fa nessuno, ma una trentina di ristoranti regala già una pizza semplice con il menù, e i clienti grossi la pizza se
la fanno in casa.**

| Gruppo | Chi | Cosa fanno | Distanza dal nostro metodo |
|---|---|---|---|
| Pausa dell'intera sandbox | Blaxel (Baseten) dopo ~15 s, ripresa in 25 ms; Fly Sprites ~30 s; Lambda MicroVMs ≥60 s; DigitalOcean 5 min; Azure Sandboxes; Tensorlake; Freestyle; Morph; Unikraft (ms); CodeSandbox (5 min, compressa lz4); E2B (4 s per GiB, solo a timeout); Koyeb | Fotografano tutta la VM e la tolgono dalla RAM | Simile per attese lunghe. Per attese di pochi secondi, con l'agente dentro la sandbox, non è provato che funzionino [non verificato] |
| Recupero delle pagine libere | AWS AgentCore V2 (minuti), Firecracker / Cloud Hypervisor / Kata (balloon), DeepSeek DSec (−21%), Sailboxes | Restituiscono solo la memoria che i programmi hanno già liberato | Non toccano un dev server vivo |
| Open source e servizi dei grandi | Google Agent Substrate (CNCF: "Because agents spend most of their lives waiting on models, tools, or humans, Substrate snapshots idle actors out of memory"), Google Agent Compute Engine (ott. 2026: checkpoint quando l'agente "pensa"), GKE Agent Sandbox + Pod snapshots ("up to 75% lower per-agent cost") | Pausa a fine turno, gratis | Il concorrente più pericoloso: gratis e di Google |
| Ricerca (2026) | Ambar (Meta), TideSand (Berkeley, codice Apache-2.0), Tide (SJTU), AgentZip (HKUST, fino a 8,7x), TenonAgent, SpecBox, Uvac (Stanford), Yucca, Crab, AgentCgroup, MemMux, SandWeaver, BunshinRL, TimeTravelContainer (NVIDIA), Sandman (Amazon), Aries | Pagine, compressione, previsione, sandbox intere | Nessuno spegne i programmi ricostruibili; TideSand usa già l'annuncio del tool |
| Strumenti che spengono programmi | aft (language server dopo 60 min, attivo di default), lspmux (5 min), Serena #2250 (proposta), drey (condivide), devsnooze (dev server dopo 20 min, risveglio 12 s), wakeman, herdr-sleep, agentbox | Spengono a timer, sul computer dello sviluppatore | Stesso "cosa", tempi di minuti, non nelle sandbox |
| Dev server più leggeri | Lovable OJ (Rust, licenza MIT secondo il README, 6,5x meno memoria, riavvio 39 ms) | Riducono la memoria da liberare | Tolgono risparmio; rendono però quasi gratis spegnere e riaccendere |
| Ambienti di sviluppo aziendali | Coder ("Automatically stop idle workspaces"), Ona (ex Gitpod), Codespaces | Spengono l'ambiente quando nessuno lo usa | Tempi di minuti o ore |
| Ottimizzazione infrastruttura | **ScaleOps** (130 M$ raccolti, clienti paganti): dal 26/11/2026 "Agentic Workload Optimization", sposta in swap la memoria inutilizzata degli agenti e delle sandbox ferme e abbassa la richiesta di memoria; Cast AI (migrazione live dei container), MEXT (AMD), Zesty, Sedai | ScaleOps fa già la metà "comprimi il resto" per agenti e sandbox | **Concorrente diretto sulla metà "comprimi"**, con i clienti già in mano (trovato dalla seconda revisione) |

Elenco completo, con circa 40 piattaforme e tutte le fonti: `docs/mercato/ricerca/piattaforme.md` e
`ricerca_opensource.md`. Ho cercato anche le piattaforme nuove del 2025-2026 (sandbox.watch, engine.build, YC, Show
HN): circa 25 nomi minori li ho visti solo in elenchi di terzi [non verificato].

Cosa può ancora sbucare, e perché: progetti interni di Meta, Google o AWS non pubblicati; uno spin-off del gruppo di
Berkeley (TideSand); la proposta E2B #3823 "inference-/idle-aware auto-pause" (visto solo il titolo: GitHub era
bloccato da qui). Non posso escludere un concorrente non pubblico; posso dire che tra quelli pubblici il metodo
preciso non c'è.

## 5. Verdetto per tipo di cliente

| Cliente | Verdetto | Perché (prove) |
|---|---|---|
| Piccoli app builder (RapidNative e simili) | **No** | Spesa di sandbox 700-1.250 $/mese [vendor]: incasseremmo 27-49 $/mese. Su RAM riservata il loro conto non scende [docs] |
| Lovable | **No, oggi** | È tra i pochi grandi il cui conto scenderebbe davvero (Modal fattura la RAM usata). Ma lo risolve già da sola (OJ, MIT, 6,5x meno memoria) e il valore per noi è piccolo: circa 0,2 M$ l'anno [stima del revisore, non verificata] |
| v0 (Vercel), Replit | **No, oggi** | v0 sta su Vercel Sandbox, cioè sul fornitore stesso [docs]. Replit ha infrastruttura propria e margini guidati dai costi del modello [terzi] |
| Bolt | **Fuori** | Tutto gira nel browser dell'utente [vendor] |
| Agenti di codice (Cursor, Claude Code web, Devin...) | **No, oggi** | Cursor: "There's no separate VM, compute, or memory charge for Cloud Agents" [ricontrollato]. È una scelta di prezzo, non prova che il costo sia piccolo; ma il costo è loro e lo gestiscono in casa. Prove sul peso della sandbox contraddittorie (dall'1% al 74% del costo) |
| Piattaforme medie (E2B, Daytona, Upstash, Freestyle, Tensorlake, Render, DigitalOcean) | **Unico sì possibile, condizionato** | Hanno il dolore (densità = margine) e meno squadre di ricerca di Google o AWS. Ma: nessuna prova pubblica che comprino da fuori questo tipo di componente, e molte hanno già la pausa dell'intera VM |
| Laboratori AI con flotte per addestramento e valutazione | **No, oggi** | Le attese più lunghe (72-81%) stanno qui, e pagano già fornitori di sandbox (clienti di Daytona: Anthropic, OpenAI, Meta [stampa]). Ma i più grandi costruiscono in casa, e qui i processi ricostruibili pesano poco (2,5-6% [paper]) |
| Ambienti di sviluppo aziendali con agenti (Coder, Ona, Codespaces sui propri server) | **Da verificare** | Segmento trovato dal revisore e mancante nella prima versione. Chi compra possiede la RAM e compra già risparmio da fuori (Cast AI, ScaleOps). Ma non ho trovato prove di quanta RAM ci sia ferma durante le attese del modello, né del dolore [non verificato] |
| Sandbox per agenti nel browser (Browserbase, Steel, Hyperbrowser) | **Fuori, probabilmente** | Un browser con le sessioni aperte non si ricostruisce dai file [deduzione mia, non verificata] |
| Piattaforme grandi (Google, AWS, Modal, Vercel, Blaxel/Baseten) | **No** | Lo costruiscono da sole e in parte lo regalano |

## 6. Cosa è verificato e cosa è dedotto

- **Verificato** (citazioni rilette da me sulla pagina): attese al 72-81% (Ambar); Vercel fa pagare la RAM durante
  l'attesa; Lovable un milione di sandbox al giorno e OJ 6,5x; TideSand 16,4-74,2% del costo; Cursor non fa pagare la
  VM; AgentCore V2 recupera la RAM dopo 120 s; Modal sandbox 300 M$; Blaxel standby dopo ~15 s; E2B pausa 4 s per GiB;
  Coder spegne gli ambienti inattivi; Daytona 100 M$ di run rate (pagina di arr.club, che cita la fonte).
- **Dichiarato dalle aziende, non verificabile**: tutti i ricavi (Modal, E2B, Daytona, Lovable...), i volumi di sandbox.
- **Dedotto da me**: che chi paga la RAM riservata non risparmi niente (dal testo delle docs, non da un test); quanta
  parte del costo dei server dipende dalla RAM (50-100%); la parte liberabile in più (40%, da misurare); che le pause
  dell'intera VM non funzionino bene sulle attese di pochi secondi.
- **Non trovato**: nessuna frase pubblica di un compratore che dica "pagheremmo per questo componente". Si verifica
  solo con un cliente o con un'offerta concreta. Mirko non vuole farlo ora: resta un buco dichiarato.

## 7. Le alternative (Fase 4) e la scelta

- **A) Prova 1 piccola, con la soglia corretta.** Misurare la parte liberabile **in più** rispetto alla pausa
  dell'intera VM e alla sola compressione, sulle tracce OpenHands già scaricate nei file del progetto. Pochi giorni.
- **B) Prima un dimensionamento a tavolino dei due segmenti mancanti** (laboratori e ambienti aziendali), poi A.
  Consigliato dal revisore.
- **C) Fermare la costruzione per la vendita** e tornare alla lista delle idee nei memo, tenendo questa verifica come
  base.

**Raccomandazione: B poi A (deciso da Claude, da rivedere).** Il revisore ha ragione su un punto che ho verificato con
i numeri: con la soglia della prima versione (25%) la prova 1 non poteva cambiare la decisione, perché anche al 25%
il tetto restava sotto 10 M$. Con la soglia corretta (37%, sotto) la prova 1 diventa un vero bivio. Il dimensionamento
a tavolino costa poco e può allargare la torta prima di misurare.

## L'unica azione

Se Mirko dice "sì": entro il 31 dicembre 2026, (1) dimensionamento a tavolino dei laboratori e degli ambienti
aziendali; (2) prova 1 su almeno 3 sandbox vere. Numero da ottenere: la RAM che il metodo libera **in più** rispetto a
quello che le piattaforme fanno già (pausa dell'intera sandbox o compressione), durante le attese brevi.

## KILL/CONTINUE

Entro il 31 gennaio 2027:
- **CONTINUE** verso la vendita se la parte liberabile in più è **almeno il 37%** (è il valore che porta il caso
  centrale M1a a 10 M$ l'anno di incasso possibile con il 100% del mercato: `tetto_mercato_v2.py`), **oppure** se il
  dimensionamento dei segmenti mancanti porta il tetto centrale sopra 10 M$ anche con un valore più basso.
- Altrimenti si ferma la costruzione per la vendita alle piattaforme e si passa a C, con i dati mostrati prima.
- In ogni caso la vendita resta da provare con un cliente: nessuna misura sostituisce una prova di pagamento.

## 8. Revisione esterna (seconda opinione indipendente) e mie risposte

Il revisore (un'altra istanza di Claude, senza questa conversazione) ha dato "FINDINGS". Come da regola di Mirko, prima
ho cercato di difendere il memo; ho dato ragione solo con il dato in mano.

| Obiezione | Gravità | Mia risposta |
|---|---|---|
| La soglia 25% e il tetto 10 M$ non stanno insieme: la prova 1 poteva solo dire "fermati" | Critica | **Ha ragione**, verificato: al 25% M1 dava 5,5 M$. Soglia corretta al 37% con il programma v2 |
| Il tetto usa una base minima e una foto ferma; Daytona andava nel caso centrale | Critica | **Ha ragione in parte.** Daytona ora è nel centrale (100 M$, pagina arr.club letta). Crescita aggiunta come sensibilità. Il punto resta: anche triplicando, il tetto centrale con il 100% del mercato è 30-60 M$ |
| Il valore va misurato anche come RAM rivenduta a listino | Alta | **Accettata come seconda misura** (M1b: 6,6-20,2 M$). Vale solo per piattaforme con i server pieni, e "hardware-constrained" di Daytona non è verificato alla fonte |
| M2 dava a E2B più ricavi del vero | Alta | **Ha ragione**, verificato: 33 M avvii × 10 min × 2 vCPU a listino ≈ 235 M$ contro 120 M$. M2 corretto: 0,9-2,0 M$. L'errore mi favoriva, quindi il tetto vero è più basso, non più alto |
| Escludere le flotte interne è una scelta, non una regola | Alta | **Ha ragione.** Aggiunto il segmento B con una stima; resta "No, oggi" per i motivi in tabella |
| Manca il segmento degli ambienti di sviluppo aziendali; mancano i browser per agenti | Alta | **Accettata** per gli ambienti aziendali (ora "da verificare"). Per i browser difendo l'esclusione: le sessioni aperte non si ricostruiscono dai file (deduzione, non verificata) |
| Il verdetto su Lovable ragionava al contrario | Media | **Ha ragione**: stare su Modal fa scendere il suo conto. Il verdetto resta "No, oggi" per OJ e per la dimensione |
| Citazioni usate oltre quello che dicono (Daytona, Lovable su Modal, Cursor, le 8 pause) | Media | **Accettata**: corrette le etichette e le frasi |

## Cosa ho notato di come pensa Mirko

- "il cervello deve rimanere a casa nostra": con le piattaforme come clienti, il componente gira nei loro server.
  Un "cervello nel nostro cloud" è possibile, ma una piattaforma accetta a fatica un servizio esterno nel percorso
  critico di ogni sandbox [non verificato].
- "se a Milano ci sono 1000 pizzerie [...] fai la fame": qui le pizzerie con la nostra ricetta sono zero, ma il
  quartiere è piccolo e i clienti grandi cucinano da soli.
- "Non voglio partire senza una convinzione reale": per questo la risposta è no adesso, con la condizione precisa per
  cambiarla.

## 9. Seconda revisione indipendente (chiesta da Mirco, 12/12 sera)

Un revisore nuovo ha ricontrollato da zero, sulle pagine originali, i tre fatti su cui si regge il "No".
Risultato: **CONCLUSION: HOLDS.**
- Fatto 1 (chi paga la RAM riservata non risparmia): confermato su Vercel, Daytona, Cloudflare, Blaxel. Per E2B la
  pagina non dice in modo esplicito se fattura la RAM allocata o usata.
- Fatto 2 (i grandi lo fanno in casa o lo regalano): confermato, e più forte: Google Agent Substrate agisce anche
  durante le attese del modello; Google Agent Compute Engine (ottobre 2026) fa checkpoint quando l'agente "pensa".
- Fatto 3 (nessun compratore di un fornitore esterno): in parte sbagliato in senso peggiore per noi. ScaleOps vende
  dal 26/11/2026 la liberazione della memoria degli agenti e delle sandbox ferme, a clienti che già pagano.
- Tetto: stima del revisore 10-25 M$ l'anno con il 100% del mercato, dentro la forchetta del memo (1-20).
- La frase AgentCore "after 120 seconds" è sulla pagina prezzi AWS (riletta da me il 12/12).
