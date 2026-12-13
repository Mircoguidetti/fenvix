# H1 – Mercati emergenti guardando dove vanno i soldi (2025-2026)

Ricercatore H1, 13/12/2026 sera. Istruzioni: `istruzioni-giro3.md` + `istruzioni-ricercatori.md`.
Non passato da gstack né dal revisore esterno: non vale come risultato finché non ci passa.

## Pagine

**Lette per intero (37):** H001 Menlo 2025, H002 YC Requests for Startups (Winter 2027), H003 Ramp AI Index,
H004 Bessemer State of AI 2025, H005 indice Atlas Bessemer (solo menu), H006 home Crunchbase News, H007 a16z CIO 2025,
H008 Sequoia AI in 2025, H009 indice rapporti Dealroom (solo titoli), H010 Ramp Economics Lab, H011 Menlo 2026,
H019 Crunchbase settori raddoppiati 2026, H020 Crunchbase acquisizioni 2026, H021 Crunchbase previsioni M&A 2027,
H022 Crunchbase Lenora Health, H023 Crunchbase Europa Q2 2026, H024 Crunchbase difesa 2026, H025 Bessemer AI 100,
H026 Bessemer/Bain sanità ROI 2026, H027 Crunchbase fintech 2027, H028 Crunchbase biotech 2026, H029 Crunchbase
ContextPath, H030 Crunchbase quantum, H031 Ramp Top SaaS nov 2026, H032 Ramp "No sign of autonomous AI",
H046 Graphide, H047 Blacksmith, H048 Blacksmith prezzi, H049 Quotient Labs, H050 SuperPenguin (Carrot Labs),
H051 Orchestra, H052 Condor Energy, H053 Emerald AI, H054 Mentlio, H055 Codag, H056 Agent37, H057 Superserve.

Nota di metodo: le pagine Crunchbase (H006, H019-H030) le ho lette togliendo solo le righe di menu ripetute uguali in
tutte le pagine del sito (script `/tmp/dedup.py`, non salvato nel repo); il testo dell'articolo è letto tutto.

**Lette ma la pagina mostra solo una parte (1):** H017 Forbes AI 50 2026 (si caricano solo 4 aziende su 50: il resto
arriva con JavaScript).

**Analizzate con un programma, non lette a occhio (8):** H038-H041 (lotti YC W/X/S/F 2026) e H042-H045 (lotti YC
2025), copia pubblica della directory YC (yc-oss). Programmi: `calcoli/H1_yc_lotti.py`, `calcoli/H1_yc_elenco.py`,
uscite in `calcoli/H1_yc_*.out`. Le descrizioni delle aziende citate le ho lette (stampate dal programma).

**Bloccate o vuote (7):** H013 Bessemer State of the Cloud 2026 (404), H014 Bessemer State of AI 2026 (404),
H015 directory YC (vuota, solo JavaScript), H016 Forbes Next Billion-Dollar (404), H033 Ramp "Busting myths" (404),
H034 Ramp AI Spend Management (404), H035 YC Launches (JSON non utile).
**Scaricate e non lette (non contano):** H012 Menlo sanità 2026, H018 a16z top 100 consumer, H036-H037 liste unicorni
Crunchbase (solo nomi e valori, nessun settore).

**Limite incontrato:** il budget di WebSearch della sessione era già finito alla mia prima ricerca (200 ricerche,
condiviso tra tutti gli agenti). La regola dello strumento vieta di aggirarlo interrogando motori di ricerca con curl,
quindi NON ho usato `cerca.py` (interroga Bing). Ho scaricato solo pagine di cui conoscevo l'indirizzo o di cui ho
trovato il link dentro pagine già scaricate. Per questo mancano: Lightspeed, Index, Accel, Balderton, PitchBook,
CB Insights, Dealroom con numeri, Stripe. Vedi "Cosa non ho potuto verificare".

Calcoli: `calcoli/H1_calcoli.py` (ogni conto fatto in due modi, uscita `H1_calcoli.out`).

---

## Il quadro: dove vanno i soldi

- **La spesa AI delle aziende esplode.** Spesa per usare l'AI: da $33 mld a $176,8 mld (settembre 2026), "up 5.4x"
  [fonte: H011]. Le aziende "spent 4.7x their 2025 levels against a planned 1.9x—roughly 2.5x what they budgeted"
  [fonte: H011]. Adozione AI tra le aziende USA su Ramp: 57,8% a novembre 2026, +13,5 punti in un anno [fonte: H003].
- **I soldi delle app vanno per il 76% su due mercati.** "Coding ($34.0B, up 7.7x) and enterprise chatbots ($25.0B,
  up 3.0x) accounted for 76% of the $77.3B market" [fonte: H011]. Calcolo: 59,0/77,3 = 76,3% (H1_calcoli).
- **Sopra le app, l'infrastruttura degli agenti.** "Code sandboxes rose from 11% to 40% of builders, search from 5% to
  30%, and browser infrastructure from 4% to 14%" [fonte: H011].
- **I fondi spostano i soldi su fisico e hardware.** Crunchbase: raddoppiati nel 2026 i finanziamenti a laboratori AI
  ($325 mld), robotica, aerospazio, droni, difesa, semiconduttori, inferenza, data center [fonte: H019]. Difesa:
  "$38.6 billion in 2026, more than triple the record set just a year earlier", 237 round [fonte: H024]. Biotech:
  ">$45 billion", AI+biotech "about $15 billion", più del doppio [fonte: H028]. Quantum: "just over $6.5 billion",
  +60% [fonte: H030]. Europa: H1 2026 $42 mld, +50% [fonte: H023].
- **YC conferma lo spostamento.** Nei lotti 2026 rispetto ai 2025 (etichette YC): Robotics 4,3% → 8,0%,
  Hard Tech 2,9% → 6,6%, Energy 0,6% → 2,8%, Defense 1,0% → 2,8%, sottosettore Infrastructure 6,4% → 10,3%;
  Developer Tools scende 12,4% → 8,4% [fonte: H038-H045, calcolo H1_yc_lotti.out]. Con le parole chiave nel testo,
  "data center/energia" passa da 1-3% nei lotti 2025 al 9% in S26 e F26 (stesso file).
- **Le Request for Startups YC (Winter 2027)** chiedono: data center supply chain, AI per città, AI "air-gapped",
  "Own Your Intelligence", finanza per l'infrastruttura fisica, robot fatti in USA, modelli verticali, "Plaid for
  government benefits", "$15-an-hour expert" [fonte: H002].
- **Comprare invece di costruire in casa.** 2025: "76% of AI use cases are purchased rather than built internally"
  [fonte: H001]. Sanità 2026: "<50% of internally developed solutions are maintained and in use today" [fonte: H026].
  M&A: EY-Parthenon "AI has rewritten the build-versus-buy math" [fonte: H021].
- **Un dato contro.** Ramp: "Agentic versions of AI have not, in our dataset, yielded the 'software factories'": l'uso
  di token cala nel weekend come le spese normali (domenica 6,3% nel Q3 2026) [fonte: H032]. Menlo invece dice che gli
  agenti fanno l'80% dei token su OpenRouter [fonte: H011]. Le due fonti misurano popolazioni diverse (aziende su Ramp
  contro sviluppatori su OpenRouter, lo dice H011 stesso) [deduzione]. Non è risolto.
- **Un rischio per il nostro modo di vendere.** a16z (2025): "Buyers struggle with outcome-based pricing ... most CIOs
  still prefer paying by usage" [fonte: H007]. Però ci sono già venditori che fanno pagare a percentuale del risparmio:
  Quotient Labs "10% metered. Pay just 10% of what you saved" [fonte: H049]; Lenora Health "gets a share of the savings
  only after it delivers the savings" [fonte: H022].

---

## Tabella dei mercati trovati

Legenda ultima colonna: **Sì** = un prodotto solo software costruito da Claude ci entra; **Difficile** = ci entra solo
con vincoli pesanti; **No** = serve hardware, licenze, personale clinico o capitale.

| Mercato | Prova che cresce | Prova di carenza | Nuovi attori e soldi 2025-26 | Chi paga e quanto | Per noi |
|---|---|---|---|---|---|
| **1. Spesa AI degli agenti di codice** | Codice $34,0 mld, 7,7x [H011]; Claude Code+Codex da ~$1 mld a $24 mld [H011] | Spesa 2,5x sopra il piano [H011]; top 1% delle aziende $9.656 per dipendente al mese contro $16,10 della mediana [H003] | YC 2026: almeno 6 (Quotient, Carrot/SuperPenguin, Mentlio, Codag, Reason, Orchestra) [H038-H041]; Ramp ha "AI Spend Management" e "Router" [H003] | Capo ingegneria/CFO. Quotient: $20/mese o 10% del risparmio [H049]; Codag $499/mese team [H055] | Sì (ma affollato) |
| **2. CI e test per il codice scritto dagli agenti** | "Enterprise code activity is up 5x" [H011]; Blacksmith "Series C led by Sequoia at a $1B valuation", 12.000 organizzazioni [H047] | "Agents now write a pull request in five minutes, then sit idle for hours waiting on test suites" [H041/Graphide] | Blacksmith, Graphide (YC F26, "$9,450 MRR, doubling every week") [H041], Harness, Greptile [H011] | Ingegneria. Caso Graphide: bolletta CI da $10.000 a $1.500 al mese (-85%, numero del venditore) [H041] | Sì |
| **3. Modelli propri al posto dei modelli di punta ("Own your intelligence")** | Open source 19% dei token ma 4% della spesa [H011]; Fireworks e Modal >$1 mld di ricavi annui [H011] | "91% of those who post-train" usano partner esterni [H011]; YC RFS: "big gap between downloading an open model and owning intelligence" [H002] | Orchestra (YC), Applied Compute, Trajectory, Mercor [H011, H025]; AI 100: Fireworks #9, Together #23, Baseten #11 [H025] | Chi ha app AI in produzione. Caso Cedar: costi modello -83% ("CRM updates fell from $76.69 to $1.96 per 1,000 calls", venditore) [H051] | Sì |
| **4. Infrastruttura per agenti (sandbox, browser, VM)** | Sandbox dall'11% al 40% dei costruttori [H011] | Costo: "sandboxes today are too expensive to run at that scale" [H041/Agent37] | YC 2026: Agent37, Superserve, Replicas, Limrun, Click, Ardent, Tilion, herdr [H039-H041] | Piattaforme di agenti. Guerra di prezzo: Agent37 $0,37/mese contro E2B $9,44 per lo stesso uso (25,5x, prezzi del venditore) [H056] | È il mercato di Fenvix: lo tratta G1-G4 |
| **5. Elettricità per i data center AI** | YC: data center/energia 9% dei lotti S26-F26 [H1_yc_lotti.out]; RFS "Data Center Supply Chain" [H002] | Trasformatori "three-year lead time" [H002]; rete satura: "delaying AI infrastructure by years" [H053] | Emerald AI "$150M Series A at $1.05B Valuation" [H053]; YC: Condor, Squid, Ryhla, Evardi, Contour, Invertix [H038-H041] | Operatori di data center, utility, grandi consumatori. Condor: taglio della bolletta elettrica [H052] | Sì per il software; lo tratta il tema C |
| **6. Sanità USA: back office (rimborsi, rifiuti, codifica)** | Sanità $3,7 mld, prima verticale [H011]; ciclo dei ricavi ROI 4,0x [H026] | Rifiuti e ricorsi: dolore n.1 per il 78% dei fornitori; carenza di codificatori ~30% [H026] | Abridge, SmarterDx, Qventus [H026]; Codoxo [H027]; Lenora $7,5M [H022] | Ospedali e assicurazioni. ~$1.000 mld/anno in amministrazione, $260 mld spreco [H026] | Difficile (HIPAA, integrazioni EHR, solo USA) |
| **7. Pubblica amministrazione (permessi, sussidi)** | Governo $350 mln di spesa AI nel 2025 [H001]; YC: governo 4% di S26-F26 [H1_yc_lotti.out] | 19.000 città fanno "all this by hand" [H002]; dal 2027 Medicaid va ricontrollato ogni sei mesi [H002] | YC "several companies selling AI to government" [H002] | Comuni, stati. Pagamento a percentuale del risparmio poco adatto [deduzione] | Difficile |
| **8. Sicurezza e identità degli agenti** | Crunchbase: "The Emerging M&A Map For AI Agent Security" (solo titolo) [H021] | Ramp elenca Descope e Cloudflare tra i fornitori in crescita [H031] | YC 2026: OneCLI, Tolmo, Caution [H039-H040] | Sicurezza IT. Non ho trovato prezzi | Sì, ma risparmio non misurabile [deduzione] |
| **9. Valutazioni e osservabilità AI** | Bessemer: "evals ... will become a critical catalyst" [H004] | "Most every company still struggles to assess whether a model performs reliably" [H004] | Braintrust, LangChain, Judgment Labs [H001, H004]; YC 3-6% dei lotti [H1_yc_lotti.out] | Ingegneria AI. Prezzi non letti | Sì, ma non a percentuale del risparmio [deduzione] |
| **10. Difesa, robotica, spazio, quantum, biotech** | Difesa $38,6 mld 3x [H024]; robotica e aerospazio oltre il doppio [H019]; quantum $6,5 mld [H030]; biotech $45 mld [H028] | Magneti, motori, trasformatori [H002] | Anduril, Shield AI, Skild, Isomorphic [H019, H028] | Governi, industria | No (hardware, capitale, licenze) |

---

## Le schede dei mercati migliori per noi

Criterio di scelta: soldi veri e in crescita, prodotto solo software, risparmio misurabile (per il pilot fisso e poi
la percentuale), concorrenti che provano la domanda. Ho escluso 4 (Fenvix, già in G1-G4) e 5 (già nel tema C) dalle
schede, ma restano nella tabella e NON sono scartati.

### H1-A. Modelli propri al posto dei modelli di punta, pagato sul risparmio

**Cosa vendiamo e a chi:** a un'azienda con un'app AI in produzione che fa sempre lo stesso lavoro (estrazione,
classificazione, risposte, passi di un agente), prendiamo le sue chiamate registrate, addestriamo un modello aperto
piccolo su quel lavoro, lo mettiamo in produzione solo se passa le prove, e ci facciamo pagare una parte del risparmio.

**Perché qui ci sono i soldi.** Il prezzo medio di un token aperto è $0,13 per milione contro $0,70 dei modelli chiusi
[fonte: H011]: 5,4 volte (H1_calcoli). Gli acquirenti "trading up" verso i modelli di punta, Opus 5.5 a $4/$20 e
GPT-6 Astra a $10/$60 [fonte: H011]. YC lo chiede esplicitamente: "Someone has to turn workflows into evals, expertise
into training data, production failures into improvements, and carry all of it forward with each new base model"
[fonte: H002].

**(1) Chi lo vende già e quanto bene.**
- Orchestra (YC S26): "captures your AI work traces, train smaller models, and automatically deploy them (only when
  they outperform...)" [fonte: H040]. Caso Cedar: -83% sui costi del modello, -71% il primo giorno su un'estrazione
  (numeri del venditore) [fonte: H051]. Prezzi non pubblici.
- Fornitori di inferenza e post-training: Fireworks, Modal, Applied Compute, Trajectory, Mercor [fonte: H011].
- Il tema E aveva già trovato CoreWeave Model Distillation e il "pilota automatico del cambio di modello" (E-7, candidato
  debole) [fonte: E038, E-7 in `temi/E-spesa-llm.md`].
**(2) I clienti se lo fanno in casa?** Pochi: il post-training è passato dal 6% al 10% dei costruttori, e "91% of those
who post-train" usano partner esterni [fonte: H011]. Motivi scritti: "specialized models need constant updates ...
and most application companies lack the expertise" [fonte: H011].
**(3) Chi paga e quanto.** Il responsabile tecnico o il CEO di un'azienda AI con margini bassi: Cedar "were basically
margin negative" con Opus [fonte: H051]. Bessemer: le startup "Supernova" hanno margini lordi medi del 25% [fonte: H004].
Quanto spende il singolo cliente: non letto [non verificato].
**(4) Difendibile contro "lo rifaccio con Claude e open source"?** Medio. La parte copiabile è la tecnica (librerie di
addestramento aperte). Non si copia facilmente: la suite di prove costruita sul traffico del cliente, il lavoro di
rifarla a ogni modello nuovo, e il rischio (chi risponde se il modello piccolo sbaglia) [deduzione]. H026 dice lo
stesso in sanità: "An internal team can produce a working MVP. Fewer can operate it at production reliability"
[fonte: H026].
**Il modo diverso (stile Olix).** Orchestra è un'"inference cloud": vende i propri server [fonte: H051]. Noi: nessun
server nostro, il modello piccolo gira dove vuole il cliente (suo cloud, Fireworks, Modal), e noi prendiamo solo la
percentuale del risparmio provato. Vantaggio: neutrali, niente conflitto sul prezzo dei token [deduzione].
**Cosa andrebbe testato:** su un dataset pubblico di un compito ripetitivo (es. estrazione), quanto del traffico un
modello aperto piccolo addestrato da noi copre con la stessa qualità, e quanto costa l'addestramento contro il
risparmio mensile. Serve una GPU in affitto: è una spesa, va chiesta a Mirko.
**Esito: candidato forte** (tra quelli di questo giro). Rischio principale: Fireworks/Together lo regalano per vendere
inferenza [deduzione, non verificato].

### H1-B. Test e CI per il codice scritto dagli agenti, pagato sui minuti risparmiati

**Cosa vendiamo e a chi:** un programma che gira sulle macchine CI che il cliente ha già (GitHub Actions, runner propri)
e fa girare solo i test toccati dalla modifica, riusa i risultati già noti e divide i test sui core; si paga una parte
della bolletta CI risparmiata.

**Perché qui ci sono i soldi.** Più codice: "Enterprise code activity is up 5x year over year" e Lovable "adds more
repos in a month (+32M) than all of GitHub (+24M)" [fonte: H011]. "More code is also creating demand for the tools
that review, deploy, and maintain it", con Blacksmith citato [fonte: H011]. Blacksmith vale $1 mld [fonte: H047].
**(1) Chi lo vende già e quanto bene.**
- Blacksmith: "costs 60% less than GitHub runners", "12,000+ Organizations", "120M+ Jobs processed weekly"; Clerk e
  VEED "cutting GitHub Actions costs by 70%" [fonte: H047]. Prezzo $0,004/min Ubuntu 2 vCPU, risparmio dichiarato 67%
  [fonte: H048].
- Graphide (YC F26): "10x faster than GitHub, 70% cheaper"; "$0.0005 per effective vCPU minute" contro $0,0030 di
  GitHub; "Optional test caching ... cutting up to 50% off your bill on average" [fonte: H046]. Un cliente da Blacksmith
  a Graphide: da $10K a $1,5K al mese [fonte: H041].
- Tutti e due vendono **macchine** (microVM su bare metal) [fonte: H046, H047].
**(2) I clienti se lo fanno in casa?** Blacksmith ha una pagina "Self-hosting: When to move to managed CI" e dice che il
costo operativo del self-hosted è "High" [fonte: H047]. Quanti lo fanno: non verificato.
**(3) Chi paga e quanto.** Capo ingegneria/piattaforma. Esempio letto: $10.000 al mese di CI per un cliente [fonte:
H041]. Upbound: "The amount we pay an engineer per minute is far higher than any CI minute" [fonte: H048]: il valore
vero è il tempo, non solo la bolletta [deduzione].
**(4) Difendibile?** Medio-basso. La selezione dei test è un algoritmo noto; ciò che non si copia è la precisione su
molti linguaggi e la fiducia di non saltare un test che avrebbe trovato un bug [deduzione].
**Il modo diverso.** Blacksmith e Graphide chiedono di spostare i job sulle loro macchine. Noi: niente macchine nostre,
il programma resta nei runner del cliente (anche in aziende che non possono mandare codice fuori), pagato sulla
percentuale dei minuti risparmiati. Il segmento: chi ha runner propri o non può usare un CI esterno [deduzione: non ho
dati su quanti siano].
**Cosa andrebbe testato:** su 3-5 repository open source grandi con storico CI pubblico, quanti minuti si risparmiano
facendo girare solo i test toccati, e quanti fallimenti veri si sarebbero persi.
**Esito: candidato debole-medio.** Mercato provato e in crescita; manca la prova che il segmento "runner propri" paghi.

### H1-C. Spesa degli agenti di codice (Claude Code, Codex, Cursor), pagato sul risparmio

**Cosa vendiamo e a chi:** un prodotto che riduce i token degli agenti di codice di un'azienda e si paga a percentuale
del risparmio.

**Perché qui ci sono i soldi.** È il mercato più grande di tutte le app AI ($34 mld) e cresce di più (7,7x) [fonte:
H011]. Le aziende spendono 2,5 volte il budget [fonte: H011, calcolo H1_calcoli].
**(1) Chi lo vende già e quanto bene.** Quotient Labs: "Cut your Claude Code bill by 34–51%", media 47% su 15 sessioni
(benchmark del venditore), prezzo "$20/mo" o "10% metered" del risparmio [fonte: H049]. SuperPenguin (Carrot Labs):
biglietti con il risparmio mensile stimato, "Free up to $2,000 of managed AI spend a month" [fonte: H050]. Mentlio:
"~30%" con instradamento e compressione [fonte: H038-H041], "24.90% lower cost on Terminal-Bench 2.1" [fonte: H054].
Codag: "reduces token spend by 20-30%", $499/mese il piano team [fonte: H055]. Orchestra "cost per merged PR"
[fonte: H051]. Ramp ha "AI Spend Management" [fonte: H003].
**(2) I clienti se lo fanno in casa?** Il tema E ha trovato strumenti gratis con molte stelle (rtk, caveman) e Anthropic
che dà consigli in `/usage` [fonte: E008, E033 in `temi/E-spesa-llm.md`].
**(3) Chi paga e quanto.** Il CTO o il CFO. Top 1% delle aziende su Ramp: $9.656 per dipendente al mese; 10% delle
aziende più spendaccione: $739,87 [fonte: H003].
**(4) Difendibile?** Basso: il tema E l'aveva scartato (E-3) perché lo fanno i fornitori degli agenti e l'open source.
**Dato nuovo rispetto al tema E:** il tema E scriveva "Non ne ho trovata nessuna con nome e pagina di prezzi" a
percentuale del risparmio. Quotient Labs lo fa ("Pay just 10% of what you saved") [fonte: H049]. Il nostro modello di
prezzo è quindi già accettato in questo mercato. Questo non cambia la difendibilità.
**Il modo diverso:** non trovato con prove. Un'ipotesi: misurare il costo per lavoro finito (per PR fusa) invece del
costo per token, come fa Orchestra [fonte: H051], ma è già venduto.
**Esito: candidato debole.** Soldi e domanda enormi e provati; manca un modo diverso difendibile.

### H1-D. Sanità USA, back office (rifiuti dei rimborsi e ricorsi) – fuori dai nostri vincoli oggi

**Cosa vendiamo e a chi:** agenti che preparano i ricorsi sui rimborsi rifiutati, pagati su quanto recuperano, a
ospedali e studi medici USA.
**Prove:** ROI realizzato del ciclo dei ricavi 4,0x, "two-thirds of provider revenue cycle respondents running semi-
or fully autonomous agents" [fonte: H026]; "Denial and appeals management is the single largest pain point that
providers report at 78%" [fonte: H026]; carenza di codificatori ~30% (AMA citata da Bessemer) [fonte: H026].
**(1) Chi lo vende:** SmarterDx, Qventus, grandi fornitori HCIT ("Large HCIT was up 7 p.p.") [fonte: H026]; Codoxo
lato assicurazioni [fonte: H027].
**(2) In casa?** In calo: "<50% of internally developed solutions are maintained" [fonte: H026].
**(3) Chi paga:** ospedali; spreco amministrativo stimato $260 mld/anno [fonte: H026]. Pagamento sul risparmio:
Lenora lo fa per i piani sanitari [fonte: H022].
**(4) Difendibile:** sì (integrazioni, dati, fiducia), ma proprio per questo un fondatore solo con Claude, fuori dagli
USA, senza conformità HIPAA, non ci entra [deduzione].
**Esito: candidato debole per noi** (mercato forte, vincoli nostri contro). Non scartato.

---

## Cosa non ho potuto verificare

- **Ricerche sul web finite:** non ho potuto cercare Lightspeed, Index, Accel/Balderton, PitchBook, CB Insights, i dati
  di Stripe, i numeri di Dealroom. Le pagine di Bessemer "State of the Cloud 2026" e "State of AI 2026" e Forbes "Next
  Billion-Dollar" danno 404 all'indirizzo che conoscevo.
- **Forbes AI 50 2026:** solo 4 aziende visibili su 50 (H017).
- **Composizione YC:** etichette e parole chiave sono un'approssimazione; un'azienda può cadere in più temi e alcune
  non hanno etichette.
- **Tutti i risparmi dei venditori** (Graphide -85%, Quotient -47%, Cedar -83%, Agent37 25x, Blacksmith 67%) sono
  numeri dei venditori, non verificati da me.
- **H1-A:** costo dell'addestramento per cliente e quanto spende un cliente tipico in token: non letto. Se Fireworks o
  Together regalano lo stesso servizio: non verificato.
- **H1-B:** quante aziende usano runner CI propri e quanto spendono; chi vende già la selezione dei test sui runner
  del cliente (non ho potuto cercarlo).
- **Contraddizione Ramp/Menlo** sugli agenti autonomi (H032 contro H011): non risolta.
- **"Anthropic went public, raising more than $100 billion"** [fonte: H019] e "SpaceX's $60 billion purchase of ...
  Cursor" [fonte: H020]: riportati da Crunchbase, non controllati con una seconda fonte.
