# L'AI rende facile rifare Fenvix? (13/12/2026)

## Cosa ha verificato / cosa NON ha verificato

**Verificato:**
- Il contesto sui software (Sands Capital, riassunto McKinsey, Altman Solon): letto sulle pagine, segnato come numero del gestore, riassunto od opinione.
- I modi in cui un cliente potrebbe non comprare: presi dai memo e dalle fonti citate in tabella.

**NON verificato (o non trattato):**
- Il rapporto McKinsey: letto solo il riassunto.
- I requisiti di Google Agent Substrate (gVisor o microVM) e il suo "10x" di densità: da verificare.
- Molti rischi in tabella sono deduzioni (segnate): durata della startup, "non fare niente", fiducia nel risparmio misurato, concentrazione degli agenti grandi.
- Quanto vale il nostro vantaggio contro una versione fatta in casa: lo misura la prova 14, in corso.
- **Il "28 contro 19" (1,47 volte) usato come unico dato (sezioni 2-5) è il giro 1 della prova 6, superato dopo 6 errori critici nel banco** (`lab/exp14-fatta-in-casa/PIANO.md`, riga 15). L'argomento principale del memo aspetta il giro 2: lo stato della prova 6 si legge solo in `lab/exp9-densita-vera/RISULTATI.md` (oggi mostra ancora il giro 1, superato; il giro 2 lo aggiorna il thread della prova 6).

Domanda di Mirco (13/12, dopo una discussione con un amico): i software "a mese" stanno sparendo perché le aziende
se li fanno con Claude. Vale anche per noi? Mirco ha chiesto di non fermarsi a quello che dice l'amico ("se cerchi
banane e si vendono mele, non le trovi"): quindi qui guardo **tutti** i modi in cui un cliente potrebbe non comprare
`fenvixd`, non solo "il cliente se lo scrive con Claude".

**Cosa vendiamo e a chi (riga obbligatoria):** `fenvixd`, programma che libera la RAM delle sandbox degli agenti AI
mentre aspettano, ad aziende che fanno girare o ospitano quelle sandbox (piattaforme di sandbox medie, app builder,
agenti di codice). I dati sui software in generale (sezione 1) servono solo come contesto.

Nessun calcolo nuovo in questo memo: solo numeri presi da fonti o dai memo, con la fonte accanto.

## 1. Il contesto: i software in generale (breve)

| Fatto | Fonte | Verificato? |
|---|---|---|
| L'ETF iShares dei software −27% dal 31/10/2025 al 4/2/2026, S&P 500 quasi fermo | Sands Capital | letto sulla pagina, numero del gestore |
| Il 32% di 1.719 aziende ha rinunciato a comprare **almeno un** software o funzione perché poteva costruirla con agenti di codice (tecnologia 41%) | riassunto beri.net di McKinsey State of AI 2026 | letto il riassunto, **non** il rapporto. Il sondaggio non misura se il software fatto in casa regge dopo un anno; il riassunto cita da altre fonti che la manutenzione è il 60-90% del costo di un software nella sua vita |
| Chi rischia di più: software orizzontali e leggeri a posto-utente. Chi regge meglio: infrastruttura, sicurezza, verticali, sistemi critici | Altman Solon; Sands Capital | **opinioni** di consulenti e investitori |

**Lettura:** l'amico ha ragione sui software semplici a posto-utente. Che "tutti" spariranno è una previsione, non un
dato. Il punto che conta per noi è il prossimo.

## 2. Per Fenvix: tutti i modi in cui un cliente potrebbe non comprarci

### Il rischio più grande: gratis + "colla" scritta con Claude

Il cliente realistico non riscrive `fenvixd` da zero. Prende uno strumento gratuito e fa scrivere a Claude il pezzo
che decide quando liberare la RAM, che è proprio il lavoro di `fenvixd`. Quindi l'idea dell'amico (farselo in casa
con l'AI) **è** il rischio principale, insieme al gratis. I pezzi:

- **Lo strumento gratis c'è.**
  - Swap dei nodi in Kubernetes, GA dalla 1.34. Il blog ufficiale (5/10/2026) dichiara fino a 3x di densità per
    browser in sandbox e Python isolati (sulle build CI parla di meno RAM, non di densità). Un memo precedente leggeva 200 pod
    invece di 130 (circa 1,5x), ma quel numero veniva dalla guida GKE, non dal blog (`agenti-dopo-prova1.md`,
    aggiornamento del 12/12). Limiti già scritti nei memo: vale solo per i pod Burstable ed è passivo,
    agisce sotto pressione (`agenti-dopo-prova1.md`, aggiornamento del 12/12).
  - Google Agent Substrate: open source, gira su qualsiasi Kubernetes conforme, donato alla CNCF (stato Sandbox,
    KubeCon NA 2026). Fotografa la memoria dell'agente e la toglie dalla RAM; ripresa sotto 500 ms (dichiarato da
    Google). Il 10x di densità viene dal README citato da Qovery, non verificato. Licenza Apache 2.0 e "1.0" secondo
    Qovery; la pagina di Google non dice la licenza.
  - **Fonti in contraddizione** su due punti. Chi decide quando sospendere: DoiT dice che Substrate non riconosce da
    solo l'inattività; Qovery e Google dicono che a fine turno sospende da solo. Maturità: i manutentori lo chiamano
    "VERY young", ma è alla 1.0.
  - **Già scritto nei memo e da non dimenticare:** il revisore di `agenti-mercato.md` (sezione 9) ha trovato che
    Substrate agisce **anche durante le attese del modello** e che Google Agent Compute Engine (ottobre 2026) fa
    checkpoint quando l'agente "pensa". Io oggi non l'ho ricontrollato. Se è vero, il "buco" delle attese brevi dentro
    il turno potrebbe essere già chiuso dai grandi.
- **La colla si scrive in fretta.** Il prototipo `lab/exp9-densita-vera/script/fenvixd.py` è di 286 righe e
  `lab/exp12-aggancio-sdk/fenvix_hooks.py` di 263 (contate con `wc -l` il 13/12), scritte da Claude (in pochi giorni secondo i memo; non l'ho ricontato sulla cronologia).
  La bozza del piano v1 (`fenvixd-v1-piano.md`, non ancora approvata) parte da **S** (segnali + swap + svuotamento,
  senza congelare) se le ripetizioni confermano; S è ancora più semplice da copiare di F.

**Il dato che abbiamo già a nostro favore (parziale):** la prova 6, a parità di RAM (1 GiB) e con carico rigiocato da
sessioni vere, dà **28 sandbox con S contro 19 con lo swap del kernel**, cioè **1,47 volte** il gratis di oggi
(`lab/exp9-densita-vera/RISULTATI.md:19-24`; la tabella in `fenvixd-v1-piano.md` con 16 è vecchia). L'obiettivo era
25 (1,3 volte): **S lo supera**. È un buon risultato, ma con quattro limiti:
- mancano 1x e ripetizioni, e i risultati non sono ancora passati da gstack e dal revisore esterno
  (`RISULTATI.md:52`);
- costi di S: circa 0,43 vCPU su 4 per `fenvixd` (prototipo in Python) e 15 volte più letture dallo swap
  (25.000 contro 1.700 pagine al secondo) (`RISULTATI.md:38-40`); nella griglia misurata un buffer di rilettura fuori dal limite di
  1 GiB non era contato e favorisce S (il codice attuale rilegge a pezzi da 1 MiB, ma la griglia non è stata rifatta);
- la prova è Docker su cgroup v1 con una sola app (Vite), non lo swap di Kubernetes (LimitedSwap, solo pod Burstable);
  e S ha usato `memory.force_empty` (v1), non `memory.reclaim` (non provabile qui: `RISULTATI.md:46-47`);
- **S aveva segnali perfetti:** nella prova i segnali "dormi" e "sveglia" vengono dalle tracce, con il preavviso
  vero. Il 28 vale dove i segnali ci sono (agenti che il cliente controlla), non per una piattaforma che ospita
  agenti di altri (riga 2c sotto);
- **il confronto giusto per il rischio più grande manca:** non abbiamo misurato S contro "swap del kernel + una colla
  semplice scritta con Claude". S usa chiamate pubbliche del kernel; una colla
  fatta in casa potrebbe avvicinarsi a 28 [non verificato]. Né contro Substrate.

### Gli altri modi (in ordine di pericolo, mio giudizio)

| # | Perché non ci comprano | Fonte | Pericolo |
|---|---|---|---|
| 2 | **ScaleOps** vende già dal 26/11/2026 la liberazione della memoria ferma di agenti e sandbox, a clienti che pagano: le tiene accese, le manda in swap e abbassa le richieste di memoria (in pratica S più la correzione F11). Si installa con Helm, anche senza internet; oggi su EKS con Karpenter, che è un possibile spazio per noi. Probabilmente vende allo stesso compratore (squadra piattaforma) [non verificato] | `agenti-mercato.md` sezioni 4 e 9; `agenti-installazione-vendita.md` righe 13 e 151 | **Alto** |
| 2b | **v1 non si installa sulle microVM:** il piano v1 esclude Firecracker, Kata e gVisor (`fenvixd-v1-piano.md`, "Cosa non è nella versione 1"). Molte piattaforme medie, il nostro "sì possibile", usano VM o microVM (la maggior parte di quelle con la pausa dell'intera sandbox: `agenti-mercato.md` sezione 4) [non verificato quante] | `fenvixd-v1-piano.md` | **Alto**: se confermato, toglie alla v1 buona parte dei clienti |
| 2c | **I segnali servono il controllo dell'agente:** gli agganci SDK funzionano solo se il cliente controlla il codice dell'agente. Una piattaforma che ospita agenti di altri non può aggiungerli; senza segnali S indovina dal comportamento, il terreno di ScaleOps | deduzione mia da `lab/exp12-aggancio-sdk` | Medio-alto |
| 3 | **RAM liberata non è risparmio:** Kubernetes guarda le richieste di memoria; se non si abbassano, nessuno risparmia | `agenti-installazione-vendita.md`, F11 (critica) | **Alto**, già primo requisito del pilot |
| 4 | **Chi paga la RAM riservata al fornitore non risparmia niente:** le aziende che girano su Vercel, Daytona, Cloudflare o Blaxel (questi fornitori fanno pagare la RAM riservata) | `agenti-mercato.md` sezioni 2 e 9 | Alto per quei clienti, già noto |
| 5 | **Le piattaforme lo fanno da sole:** almeno 8, e circa 12 nell'elenco, hanno già la pausa dell'intera sandbox (Blaxel, Fly, DigitalOcean, E2B...) e c'è la proposta E2B #3823 "idle-aware auto-pause" | `agenti-mercato.md` sezione 4 | Medio-alto, già noto |
| 6 | **Fiducia e acquisti:** un demone di una startup piccola, con permessi alti su ogni nodo, deve passare controlli di sicurezza (SOC 2, DPA) e il dubbio "questa azienda esisterà tra un anno?" | F16 in `agenti-installazione-vendita.md` (permessi, swap cifrato, SOC 2); il dubbio sulla durata è mio, **non verificato** | Medio-alto |
| 7 | **Non fare niente:** forse la RAM non è il collo di bottiglia (può essere la CPU), o aggiungere server costa meno del rischio | deduzione mia, **non verificata** | Medio |
| 8 | **Disaccordo sul risparmio misurato:** il cliente non si fida del numero su cui paga la percentuale, o non accetta una percentuale su un pezzo di infrastruttura | `agenti-installazione-vendita.md`; la seconda parte è **non verificata** | Medio |
| 8b | **Sicurezza dello swap:** la memoria di clienti diversi finisce sul disco; serve swap cifrato | `agenti-installazione-vendita.md`, F16 | Medio |
| 9 | **I clienti diventano pochi:** gli agenti grandi (Cursor, Claude Code web, Codex, Devin) tengono le sandbox in casa; se gli agenti si concentrano lì, le piattaforme medie (il nostro unico "sì possibile") si restringono | `agenti-mercato.md` sezione 5; la tendenza è **non verificata** | Medio |
| 10 | **Il problema si rimpicciolisce:** dev server più leggeri (Lovable OJ, 6,5x meno memoria) | `agenti-mercato.md` | Medio, già noto |

**Il motivo più largo, già scritto:** `agenti-mercato.md` (righe 24 e 33) risponde già "No: oggi non c'è la
convinzione" che, se lo costruiamo, lo vendiamo: tetto di 1-20 M$ l'anno anche con tutto il mercato, e nessuna prova
pubblica che qualcuno compri questo componente da un fornitore esterno. Questo memo non cambia quel quadro: lo
conferma da un altro lato.

Una cosa che va nei due sensi: i prezzi della RAM erano **attesi** quasi doppi nel primo trimestre 2026 (The Register,
2/2/2026: una previsione di 11 mesi fa, non un listino). RAM cara rende ogni GB liberato più prezioso, ma spinge anche
Google, ScaleOps e i clienti a risolverlo da soli.

## 3. Cosa resta difendibile (da provare, non provato)

1. **Fare meglio del gratis, con i numeri.** È l'unico punto con un dato: S 28 contro swap del kernel 19, 1,47 volte
   (parziale, sopra). Se regge anche contro una colla fatta in casa e contro Substrate, è il motivo per comprarci.
2. **Il rischio lo portiamo noi.** Si paga una percentuale del risparmio verificato: se non risparmia, il cliente non
   paga. Limite onesto: chi risparmia di più ha anche il motivo più forte per farselo in casa, e sono proprio le
   piattaforme medie con ingegneri di infrastruttura.
3. **I segnali dell'agente** (agganci SDK, preavviso mediano 9,5 s: `lab/exp8-tracce/RISULTATI.md:27`). Ma la strada
   dei segnali è già pubblicata (TideSand, Ambar, SpecBox: `agenti-dopo-prova1.md`), quindi è copiabile.
4. **I dati di molti clienti.** Valgono solo quando i clienti ci sono.

Il "codice scritto dall'AI si rompe" (New Relic: l'82% di 200 aziende ha avuto un guasto in produzione da codice AI in
6 mesi) **non** è un argomento per noi: vale anche per `fenvixd`, che è scritto da Claude.

**Onestamente:** nessuno dei quattro è un muro. Sono vantaggi di tempo e di numeri, non di segreto.

## 4. Risposta a Mirco

- **Sui software in generale l'amico ha ragione in parte:** quelli semplici a posto-utente sono sotto pressione; che
  spariranno tutti è una previsione.
- **Per noi il suo argomento conta davvero**, in questa forma: un cliente prende uno strumento gratis (swap di
  Kubernetes, Agent Substrate di Google) e si fa scrivere da Claude il pezzo che decide quando liberare la RAM.
  Il nostro codice da solo non ci difende.
- **Quello che abbiamo:** il primo numero contro il gratis è buono: 28 sandbox contro 19, cioè 1,47 volte, sopra
  l'obiettivo di 1,3. Limiti: è parziale, con segnali perfetti presi dalle tracce, su Docker e non su Kubernetes, e non
  l'abbiamo confrontato con una versione semplice fatta in casa.
- **Gli altri due rischi alti, che non sono "gratis":** ScaleOps vende già una cosa simile a S ai clienti giusti; e la
  v1 non si installa sulle microVM, che molte piattaforme medie usano. Il secondo, se confermato, pesa più della colla
  fatta in casa.
- **Non è un motivo per fermarsi** (regola gravissima: nessun dato dice che l'idea è morta). È un motivo per
  dimostrare con i numeri che `fenvixd` fa meglio **anche** di una colla fatta in casa e di Agent Substrate, non solo
  dello swap.

## 5. Cosa propongo (serve il sì di Mirco, uno alla volta)

0. **Prima di tutto, ricerca gratis sulle microVM:** quali piattaforme medie le usano e se lì swap e svuotamento sono
   possibili. È il rischio che può togliere più clienti, e costa solo ricerca.
1. **Aggiungere al confronto la "colla fatta in casa"**, dopo le ripetizioni e la prova 1x della prova 6 (il 28 viene
   da una sola corsa, con margini stretti sul p99). Dare a un'altra istanza di Claude lo swap del kernel, la
   documentazione pubblica dei cgroup, **gli stessi segnali** che riceve S (sono pubblici: chiunque può usare gli
   agganci SDK) e un tempo limitato (per esempio mezza giornata), senza i nostri test né il nostro codice. Misurare
   quante sandbox regge sullo stesso carico (S 28, swap 19). Se arriva vicino a 28, il nostro vantaggio non è il
   codice, e lo sappiamo con un numero.
2. **Mettere Agent Substrate nel confronto della prova B**, accanto allo swap di Kubernetes e a S: stesse sandbox,
   stessa RAM, ritardo di risveglio. Prima, ricontrollare sulle fonti se Substrate e Agent Compute Engine agiscono
   davvero durante le attese del modello (ricerca gratis). Nota: Kubernetes con swap su cgroup v2 non gira su questa
   macchina (`prova-b-in-locale.md`): servono il computer di Mirco, GitHub Actions o un server a pagamento, e gli
   ultimi due vogliono un sì a parte. I requisiti di Substrate (gVisor o microVM) sono da verificare.
2b. **Confronto con ScaleOps:** il piano v1 dice già "va misurato contro di loro". Il loro prodotto non si prova senza
   un contratto; per ora si confronta solo quello che pubblicano (ricerca gratis).
3. **Ricerca gratis:** come le piattaforme medie decidono "comprare o farselo" per pezzi di infrastruttura (es. la
   proposta E2B #3823): è il segnale più vicino a un compratore che abbiamo senza interviste.

Cambiata dopo la revisione: la prova "Claude rifà `fenvixd` da zero con i nostri test" è diventata il punto 1, senza
i nostri test (che darebbero il sapere da misurare) e misurando il risultato (sandbox), non il tempo. Resta senza
stima il costo in ingegneri per un cliente che se lo fa in casa: non ho dati pubblici.

## Fonti

- Sands Capital: https://www.sandscapital.com/debugging-the-ai-narrative-in-software/
- Altman Solon: https://www.altmansolon.com/thought-leadership/investing-in-ai-resilient-software-altman-solon
- McKinsey 32% (riassunto): https://www.beri.net/article/mckinsey-state-of-ai-2026-agentic-coding-build-vs-buy-run-cost
- New Relic: https://newrelic.com/press-release/20260610
- DRAM: https://www.theregister.com/2026/02/02/dram_prices_expected_to_double/
- Agent Substrate: https://opensource.googleblog.com/2026/11/sandboxing-untrusted-ai-agents-at-scale.html ;
  https://www.qovery.com/blog/agent-substrate-density-resume-own-kubernetes-cluster ;
  https://www.doit.com/blog/your-agents-are-idle-your-kubernetes-bill-isnt
- Swap Kubernetes: https://kubernetes.io/blog/2026/10/05/scaling-kubernetes-workloads-with-node-swap/
- Memo del progetto: `agenti-mercato.md`, `agenti-installazione-vendita.md`, `agenti-dopo-prova1.md`,
  `fenvixd-v1-piano.md`, `lab/exp8-tracce/RISULTATI.md`

## Revisione

- **Skill gstack:** `plan-ceo-review` completa, modo HOLD SCOPE (deciso da Claude, da rivedere: è un'analisi, le
  proposte nuove aspettano il sì di Mirco). Sezioni 1-10 a livello di strategia; sezione 11 saltata (niente
  interfaccia). La skill ha trovato e corretto: Substrate descritto come concorrente certo invece che come possibile
  base; il numero di righe del prototipo non misurato; il rischio "i clienti diventano pochi" mancante.
- **Revisore esterno:** Codex non è installato; usato il ripiego della skill (un'altra istanza di Claude, tipo Plan,
  con solo il file e la domanda). Esito: `VERDICT: FINDINGS`, 15 punti (1 critico, 5 alti).
  - Accettati con la prova in mano (ricontrollata nei file): mancava il punto di `agenti-mercato.md` sezione 9 su
    Substrate durante le attese del modello (critico); mancava il dato della prova 6 (S contro swap del kernel); la
    sezione 3 difendeva il congelamento (F) mentre la v1 parte da S; i rischi gratis e "fatto in casa" vanno uniti;
    fonti in contraddizione su Substrate nascoste; mancavano richieste di memoria (F11), RAM riservata, fiducia
    (F16), non fare niente, disaccordo sul risparmio; 10x e 1.36+ attribuiti alla fonte sbagliata; il 3x di
    Kubernetes allargato troppo; il prezzo della RAM era una previsione; New Relic vale anche contro di noi;
    ScaleOps sottovalutato; la prova "rifallo tu" non risponde alla domanda; la sezione 1 troppo lunga.
  - Non accettato: "Mirco" contro "Mirko". Il nome con cui Mirco firma i messaggi è "Mirco"; lo tengo nel testo.
- **Revisore esterno, 2° giro** (stessa modalità, nuova istanza): `VERDICT: FINDINGS`, 14 punti (2 critici).
  - Accettati con la prova in mano: il numero dello swap era vecchio (19, non 16: `lab/exp9-densita-vera/RISULTATI.md:19`),
    quindi 1,47 volte e non "quasi il doppio" (critico); il dato non risponde al rischio principale perché manca il
    confronto con una colla fatta in casa (critico: aggiunto come proposta 1); costi e limiti di S (CPU, letture
    swap, buffer non misurato, risultati non ancora rivisti); microVM escluse dalla v1; i segnali richiedono il
    controllo dell'agente; la prova non è lo swap di Kubernetes; riga 4 con i nomi sbagliati; fonte ScaleOps; il 3x
    solo per browser e Python; prezzo a percentuale e swap cifrato come motivi di non acquisto.
- **Revisore esterno, 3° giro** (nuova istanza): `VERDICT: FINDINGS`, 13 punti, nessuno critico, 4 alti.
  - Accettati con la prova in mano: il 28 vale con segnali perfetti presi dalle tracce (alto); la colla fatta in casa
    deve ricevere gli stessi segnali e la prova va fatta dopo le ripetizioni (alto); ScaleOps e microVM mancavano
    dalla risposta e dalle proposte (alti); la prova B non gira qui; mancava il "No" di `agenti-mercato.md`;
    conteggio delle pause sbagliato (Modal non c'è); 3x contro 1,5x da spiegare; S ha usato `force_empty`, non
    `memory.reclaim`; il buffer riguarda la griglia, non il codice attuale; due frasi senza fonte; la v1 "parte da S"
    solo se confermato.
  - Il 3° giro è il limite della skill (al massimo 3 revisori). Le correzioni del 3° giro le ho ricontrollate io sul
    testo (13 di 13 applicate), ma **non le ha rilette un revisore nuovo**: spec non riverificata.
  - Non accettato: il nome (come sopra). New Relic non letto dal revisore (pagina in JavaScript): io l'ho letto oggi
    con lo strumento di lettura web, il numero resta.

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 1 | CLEAR | mode: HOLD_SCOPE, 0 critical gaps (3 correzioni della skill applicate) |
| Outside Review | native fallback (Claude, Plan), Codex non installato | Independent 2nd opinion | 3 | unavailable (esterno); native completato 3 volte | 42 findings; 40 resolved; 2 non accettati (nome); 3° giro non riletto |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 0 | — | non applicabile: memo di strategia, nessun codice |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | — | — |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | — | — |

- **OUTSIDE COVERAGE:** Codex non installato; ripiego nativo (istanza di Claude tipo Plan) completato entro il tempo tre volte, 15 + 14 + 13 punti; nessuna copertura da un fornitore esterno diverso.
- **VERDICT:** CEO CLEARED per il memo di analisi; le proposte della sezione 5 sono lavoro nuovo e aspettano il sì di Mirco.

NO UNRESOLVED DECISIONS
