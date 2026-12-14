# Un angolo nel mondo Blacksmith e Ubicloud (14/12/2026)

## Cosa ho verificato / cosa NON ho verificato

**Verificato:**
- Ho letto prima i memo `copia-prodotto-angolo-14-12.md` e `confronto-blacksmith-proxmox-14-12.md` e le schede
  `W4-blacksmith.md`, `Y1-blacksmith-gitlab.md`, `Y3-blacksmith-angolo-github.md`. Non rifaccio il loro lavoro: GitLab,
  UE, Mac in UE, GPU, Windows e giochi, Bazel, ARM, agenti, BYOC e GHES sono già lì.
- Fonti nuove scaricate e salvate in `docs/ricerca-idee/fonti/` (ID `BU001`-`BU025`). Le righe citate le ho rilette
  io nei file. `BU011` (pagina Atlassian costruita in JavaScript) è salvata solo in parte: l'ho letta per intero con lo
  strumento web, ma le righe non si possono citare.
- Calcoli: `docs/ricerca-idee/calcoli/BU_calcoli.py` (uscita `BU_calcoli.out`), rifatti in modo diverso in
  `BU_calcoli.awk` (uscita `BU_calcoli_awk.out`). I numeri coincidono.
- Ho controllato che l'API pubblica di Azure DevOps risponda senza chiave su un progetto pubblico (`dnceng-public`):
  risponde. Serve alla prova della sezione 5. Non ho fatto la prova.
- Metodo con gstack `office-hours` (modo memo: nessun cliente, nessuna prova fatta); revisione con revisore esterno
  (sezione "Revisione").

**NON verificato:**
- Quante organizzazioni usano Azure DevOps e quanto spendono in agenti: Microsoft non lo dichiara. Ho solo quote da
  sondaggi (JetBrains) e un caso singolo.
- Perché Blacksmith, Depot, Namespace e gli altri non servono Azure DevOps: nessuna fonte lo dice. Le ragioni nella
  sezione 2 sono mie deduzioni.
- Che non esista un "Blacksmith per Azure DevOps": non l'ho trovato in un elenco di 40 venditori [BU001] e in 3
  ricerche. Non è una prova che non esista.
- Il valore in dollari dell'angolo: è una proporzione (sezione 2, punto 6), non una misura.
- Nessun cliente contattato (regola di Mirko). Nessuna prova pratica fatta.

**Cosa vendiamo e a chi (una riga):** agenti di build veloci (CPU veloce, cache calda accanto, macchine noleggiate da
Hetzner), pagati al minuto, a organizzazioni che usano Azure DevOps Pipelines e oggi pagano gli agenti di Microsoft o
mantengono agenti propri. Ogni numero fuori da questa riga non conta.

## 1. Risposta breve

**La mia scelta: "Blacksmith per Azure DevOps".** Deciso da Claude, da rivedere. Non è "stile Olix" (sezione 2,
punto 9).

- **È lo stesso prodotto di Blacksmith, per un cliente che Blacksmith non serve.** Blacksmith è solo per GitHub
  [W4004 r.104]. In un elenco di 40 servizi di runner, per Azure DevOps ci sono solo Microsoft stessa e due prodotti
  per Mac sul ferro del cliente (Anka, Orka); nessun servizio ospitato tipo Blacksmith [BU001 r.83-84, r.226].
- **Il cliente c'è ed è grande:** tra gli sviluppatori che usano la CI al lavoro, Azure DevOps è all'11,7%, contro il
  38,1% di GitHub Actions e il 4,2% di Bitbucket [BU005 r.370-371, State of Developer Ecosystem 2026]. Nel sondaggio sulle
  organizzazioni (n=827) la voce è "Azure DevOps Server" al 15%, contro il 47% di GitHub Actions e il 6% di Bitbucket
  [BU005 r.236]: ma "Server" è la versione installata in casa, dove gli agenti di Microsoft non esistono e gli agenti
  propri non si pagano [BU024 r.118]. Quanti abbiano risposto "Server" intendendo il servizio cloud non lo so: per
  questo il numero principale è l'11,7%.
- **Paga già, con prezzi pubblici:** 40 $ al mese per ogni job parallelo sugli agenti di Microsoft; 15 $ al mese per
  ogni job parallelo sugli agenti propri [BU004 r.231]. Un caso letto: un'organizzazione con 20 job paralleli ospitati
  (760 $ al mese, tolto il primo gratis [BU004 r.230]) ha avuto 48 pipeline ferme in coda per ore, ripartite dopo
  circa 9 ore [BU006 r.16-20]; nella stessa pagina un altro utente riporta blocchi di 5-9 ore in cinque date tra
  giugno 2024 e maggio 2025 [BU006, risposta di Henrik Larsen].
- **È esattamente il tipo di angolo che Mirko chiede ("non riescono a dare velocità per il tipo di macchina"):** gli
  agenti normali di Microsoft sono macchine da 2 core, 7 GB di RAM e 14 GB di disco, nuove a ogni job [BU003 r.36, r.158]. Una cache
  c'è (il passo "Cache@2"), ma va configurata e riscarica i file dalla rete a ogni esecuzione [BU025 r.32]. Un sondaggio (non scientifico, 422 voti) dà il 30% di chi si fa gli agenti da solo
  [BU007 r.61]; che lo facciano perché quelli di Microsoft sono lenti è un'ipotesi dell'autore, non un risultato
  ("I guess" [BU007 r.61]) [non verificato].
- **Il fatto nuovo che restringe il buco:** dal 1° ottobre 2026 Microsoft vende anche in Azure DevOps i
  "GitHub-hosted agents" pagati al minuto [BU023 r.62-70; BU018 r.32-44]. Le macchine Linux e Windows da 8 e 16 core
  sono ancora in prova pubblica [BU023 r.74]; le taglie sono elencate in BU018 r.183-241. Quindi oggi Azure DevOps è nella
  stessa situazione di GitHub prima di Blacksmith: macchine grandi di Microsoft, al minuto, macchina rifatta dopo ogni
  job [BU018] e cache solo come file da riscaricare [BU025 r.32], Mac solo negli USA [BU018]. Su GitHub, in quella stessa
  situazione, Blacksmith è arrivata a decine di milioni (50 M$, stima Sacra [W4001 r.80]; crescita 17 volte [W4012 r.54]). Questo non chiude l'idea: dice che il motivo per
  essere scelti deve essere la velocità e la cache, non le macchine grandi.

**Attenzione:** scegliere quale idea portare avanti, e il modo di farsi pagare, sono decisioni di Mirko
(CLAUDE.md, Autorizzazione punto 3). Blacksmith fa pagare al minuto; la regola del progetto è "pilot a prezzo fisso,
poi percentuale del risparmio". Qui il risparmio è soprattutto tempo delle persone, non bolletta: va deciso come
misurarlo.

**Le tre idee, in ordine:**

| # | Idea | Perché in questo posto |
|---|---|---|
| 1 | Blacksmith per Azure DevOps | cliente grande (11,7% degli sviluppatori che usano la CI al lavoro), prezzi pagati pubblici, nessun venditore tipo Blacksmith trovato |
| 2 | Blacksmith per Bitbucket Pipelines | nessun venditore trovato e 1 miliardo di minuti al mese, ma cliente piccolo (6%) e Atlassian sta già dando macchine fino a 64 core |
| 3 | Angoli "tipo di macchina" (GPU, Mac, Android, giochi, test su hardware vero) | controllati uno per uno: nessuno regge, per motivi diversi (sezione 4) |

## 2. Idea 1: Blacksmith per Azure DevOps, le 12 domande

1. **Chi lo fa già, quanti, quanto incassano.**
   - Microsoft: agenti normali (2 core, 40 $ per job parallelo al mese, minuti illimitati [BU003 r.158; BU004
     r.231]); "GitHub-hosted agents" da 8-16 core al minuto, senza minuti gratis [BU018 r.42-44, r.183-241];
     "Managed DevOps Pools", cioè agenti su macchine Azure del cliente, 15 $ per job parallelo più il costo delle VM
     [BU001 r.83; BU002]. Ricavi non dichiarati.
   - Agenti fatti in casa: 30% nel sondaggio di BU007 (422 voti, non scientifico; il motivo non è chiesto) [BU007 r.61].
   - Venditori tipo Blacksmith: nessuno trovato [BU001; 3 ricerche]. Anka e Orka fanno solo Mac sul ferro del
     cliente [BU001 r.226].
   - Concorrenti: 0 come noi, 3 offerte di Microsoft. Per Mirko un campo senza concorrenti è sospetto: qui il
     mercato è provato da chi paga Microsoft, non da altri startup.
2. **C'è un mercato, chi paga, prova.** Sì. Pagano le organizzazioni su Azure DevOps: listino pubblico [BU004 r.231]
   e un caso da 20 job paralleli, 760 $ al mese tolto il primo gratis (9.120 $ l'anno, `BU_calcoli.out` §2)
   [BU006 r.18; BU004 r.230]. Per confronto
   l'azienda media di Blacksmith vale 5.000 $ l'anno (50 M$ / 10.000 aziende, `BU_calcoli.out` §1; tutte e due le
   cifre sono stime o arrotondamenti delle fonti, e di date diverse: ARR di luglio 2026, aziende di ottobre 2026
   [W4001 r.80-81; W4012 r.43, r.52]). Che Microsoft abbia costruito due prodotti in più
   (Managed DevOps Pools, GitHub-hosted agents) per avere agenti più grandi fa pensare che i clienti li chiedano
   [deduzione, non verificato: nessuna fonte lo dice]. A favore dell'idea: anche chi sposta il codice su GitHub,
   secondo Microsoft, continua a usare "Azure Boards and Pipelines" [BU008 r.70].
3. **Perché i concorrenti non ci vanno.** Non verificato: nessuna fonte. Le mie deduzioni:
   (a) Microsoft spinge a spostare il codice su GitHub [BU008 r.70, r.92] e Azure DevOps nei progetti personali scende
   (5,4% → 4,1% [BU005]): per una startup che cresce sugli agenti di coding conviene GitHub;
   (b) i clienti Azure DevOps sono aziende, spesso Windows e .NET, e Windows su Blacksmith è ancora in beta [W4006
   r.69-77]. Il rischio vero è il contrario: Blacksmith può aprire ad Azure DevOps quando vuole. Oggi non c'è nulla
   che lo dica.
4. **Perché comprare da noi.** Build più veloci con cache calda accanto alle macchine, senza configurarla (Microsoft
   rifà la macchina a ogni job [BU003 r.36; BU018] e la sua cache va messa a mano e si riscarica [BU025 r.32]); niente code di ore del pool condiviso [BU006]; niente macchine Azure da gestire come con
   i Managed DevOps Pools. Il cliente cambia il nome del pool nel file della pipeline.
5. **Cosa facciamo di diverso (non il prezzo).** Il metodo di Blacksmith portato dove non c'è: CPU veloce, cache
   accanto alle macchine, macchine calde. Rispetto a Microsoft è un modo diverso, ma non "cache contro nessuna
   cache": Microsoft ha una cache da configurare che riscarica i file dalla rete [BU025 r.32]; la differenza è la
   cache calda, vicina alle macchine e senza configurazione. Anche su GitHub c'è una cache simile e Blacksmith vende
   lo stesso [W4012 r.54]. Rispetto a Blacksmith non è diverso: è lo stesso modo per un cliente diverso. Questa è la debolezza
   principale, detta chiara. Sul prezzo: il cliente che usa agenti esterni paga comunque a Microsoft 15 $ per job
   parallelo [BU004 r.231]. Sotto 6.250 minuti al mese per slot spende meno che con l'agente da 40 $; sopra spende di
   più (`BU_calcoli.out` §2). Quindi il prezzo non è il nostro motivo: lo è la velocità.
6. **Chi c'è davvero nell'angolo, con numeri.** 11,7% degli sviluppatori che usano la CI al lavoro [BU005 r.370-371];
   nelle organizzazioni la voce è "Azure DevOps Server" al 15% [BU005 r.236], che comprende anche chi installa in casa
   e non paga gli agenti propri [BU024 r.118] (per loro l'argomento dei 15-40 $ per slot non vale). Il numero di organizzazioni non l'ho trovato. Se un "Blacksmith per Azure DevOps" avesse la stessa
   penetrazione che Blacksmith ha su GitHub, varrebbe circa 15 M$ l'anno con la quota degli sviluppatori (16 M$ con quella delle organizzazioni, che però conta
   anche "Server") (`BU_calcoli.out` §1, rifatto in awk)
   [stima: proporzione, non misura; parte da un ARR di Blacksmith che è una stima di Sacra]. Limite: anche l'11,7%
   non separa il servizio cloud dalla versione in casa, e nello stesso sondaggio il 30,5% degli sviluppatori fa
   girare il proprio strumento di CI in casa [BU005 r.211]; quindi anche questo numero comprende chi non paga gli
   agenti.
7. **E se se lo fanno in casa con Claude Code?** Un agente proprio su una macchina Hetzner si accende in un giorno: è
   un comando [BU006, risposta del moderatore]. Costo: la macchina (~286 $ al mese per un AX102 [W4042 r.204-210;
   `BU_calcoli.out` §3]) più la manutenzione: immagini con gli strumenti aggiornati, sicurezza, scalare su e giù,
   pulizia tra un job e l'altro. Il 30% lo fa già [BU007 r.61]. È lo stesso status quo che c'è su GitHub (ARC gratis),
   dove le aziende pagano Blacksmith lo stesso [W4012 r.54]. Per Azure DevOps la prova che paghino pur potendo farlo
   da soli è solo indiretta: pagano 40 $ per slot a Microsoft invece di 15 $ per un agente proprio [BU004].
8. **Se funziona, diventa difficile da copiare?** Sì, come Blacksmith, ma solo crescendo: più clienti riempiono
   meglio le macchine e abbassano il costo [W4017 r.39, r.64-69]; la cache e le immagini Windows e Linux sono
   manutenzione continua; le aziende comprano da chi ha già certificazioni e storia. All'inizio no: si copia in
   settimane (regola 3 di Mirko: non è un motivo per scartarla).
9. **Stile Olix?** No. Il mercato è validato e il metodo è diverso da quello di Microsoft, ma non c'è scarsità, il
   mercato Azure DevOps non cresce (11,7% degli sviluppatori contro 11,3% nel 2025 [BU005 r.370-371]) e la tecnica non è "impossibile": è il metodo di
   Blacksmith.
10. **La prova più piccola che dà un numero (0 €, nessun cliente).** Sezione 5.
11. **Coerente con quello detto prima?** Sì, con un fatto nuovo dichiarato. I memo precedenti avevano scelto GitLab e
    poi Proxmox; Azure DevOps non era stato guardato (W4 e Y3 cercavano solo dentro GitHub e GitLab). Non cambio
    posizione su GitLab: lì ci sono già RocketRunner, Stackhero e AWS CodeBuild [Y1027, Y1015]; su Azure DevOps no
    [BU001]. Il memo Proxmox resta l'altra strada (fuori dal mondo Blacksmith, che Mirko ha escluso oggi).
12. **Fonti lette per intero.** BU001-BU010, BU012-BU025 (salvate); BU011 letta con lo strumento web; più le fonti dei
    memo precedenti citate con il loro ID.

## 3. Idea 2: Blacksmith per Bitbucket Pipelines (più breve)

1. **Chi lo fa:** solo Atlassian (macchine dalla 1x alla 32x, fino a 64 core e 128 GB [BU012 r.129-130], 10 $ ogni
   1.000 minuti [BU014]). L'elenco dei 40 [BU001] non tratta Bitbucket per niente, quindi non prova nulla; in 2
   ricerche web non ho trovato un venditore esterno [non è una prova che non esista].
2. **Mercato:** 15 milioni di sviluppatori, oltre 1 miliardo di minuti di build al mese [BU009 r.124]; 6% delle
   organizzazioni [BU005]. Molti minuti sono quelli inclusi nei piani (2.500-3.500 al mese [BU014]): quanto si paga
   davvero non è dichiarato.
3. **Perché non ci vanno:** cliente piccolo e Atlassian che investe (nuovo motore, taglie grandi) [BU012]. Deduzione.
4. **Perché comprare da noi:** build più veloci con la cache calda tra un job e l'altro e CPU veloce, come nell'idea 1.
5. **Cosa di diverso (non il prezzo):** il metodo di Blacksmith; ma le macchine grandi Atlassian le dà già [BU012],
   quindi resta solo la cache calda e la CPU veloce.
6. **Numeri:** circa 5,5-6,4 M$ con la stessa penetrazione di Blacksmith (`BU_calcoli.out` §1) [stima].
7. **In casa:** fino a 100 agenti propri gratis [BU010 r.126]. Quando Atlassian ha provato a farli pagare, i clienti si
   sono ribellati e Atlassian ha fatto marcia indietro [BU011]: segnale che questi clienti non amano pagare per la CI.
8. **Difficile da copiare crescendo:** come l'idea 1.
9. **Stile Olix:** no.
10. **Prova:** la stessa della sezione 5, sui progetti pubblici di Bitbucket: l'API delle pipeline risponde senza chiave (controllato oggi su un progetto pubblico di Atlassian, `atlassian/atlassian-plugins`).
11. **Coerente:** W4 la metteva al 4° posto con "pochi dati" [W4 classifica]; con i dati nuovi resta sotto Azure DevOps.
12. **Fonti:** BU009-BU014.

## 4. Idea 3: gli angoli "tipo di macchina" chiesti da Mirko

Mirko ha chiesto un angolo dove Blacksmith e Ubicloud non riescono a dare velocità per il tipo di macchina. Li ho
controllati tutti; nessuno regge con le prove lette. Non rispondo alle 12 domande per ognuno perché ognuno cade già a
una delle prime (domanda 1: è già servito; domanda 2: spesa non trovata; regola 5: la macchina non si noleggia); le
risposte complete per GPU, Mac, Windows e giochi sono nelle schede `W4-blacksmith.md` e `Y3-blacksmith-angolo-github.md`:

| Angolo | Blacksmith lo serve? | Perché non regge |
|---|---|---|
| GPU (test di modelli, build CUDA) | No, niente GPU [W4006] | La spesa trovata è piccola (scikit-learn: meno di 50 $ al mese [Y3027]); GitHub ha già runner GPU [W4022]. La scarsità di GPU c'è, ma riguarda l'addestramento, non i test |
| Mac/iOS | Sì, M4, solo USA [W4008] | Bitrise ha già Mac in USA e UE con blocco per regione [Y3036, Y3038]; e le macchine Mac non si noleggiano da Hetzner (regola 5) |
| Emulatori Android | Sì, KVM su x64 [W4006, W4051] | servito anche da Namespace, con KVM [BU021 r.16-18] |
| Giochi (Unreal, Unity) | Male: Windows in beta, 130 GB di disco [W4006 r.69-77] | i clienti stanno su Jenkins e Perforce, fuori da GitHub [Y3025] (memo Y3, angolo C). Parte di questo angolo rientra nell'idea 1: Azure DevOps è forte proprio su Windows |
| Test su hardware vero (embedded, auto) | No | serve l'hardware fisico del cliente, non si noleggia da Hetzner (regola 5); i nuovi venditori sono agli inizi, senza prezzi né clienti dichiarati [BU020] |

**Il lato Ubicloud:** Ubicloud fa poco (~2 M$ l'anno, stima GetLatka di giugno 2024 [BU022 r.15-19]; l'azienda non pubblica i ricavi) e nel 2026 ha alzato i prezzi del 26%
perché i suoi costi da Hetzner e simili sono saliti del 35% in due anni e mezzo, la RAM in più costa 5 volte tanto
[BU015 r.109-117]. È un avviso per noi: chi vive di macchine noleggiate subisce i prezzi del noleggiatore (Hetzner ha
alzato tre volte nel 2026 [BU016]). Non ho trovato un angolo dove copiare Ubicloud valga più che copiare Blacksmith.

## 5. La prova più piccola che dà un numero (0 €, nessun cliente)

**Prova AD-0.** L'API di Azure DevOps risponde senza chiave sui progetti pubblici (controllato oggi su
`dnceng-public`). Su 20-50 progetti pubblici attivi:
1. contare quanti job girano sugli agenti di Microsoft e quanti su agenti propri, e quanti su Windows;
2. per i job sugli agenti di Microsoft, misurare dai registri dei passi quanto tempo va in coda, nello scaricare
   dipendenze e nel ricostruire cose già fatte al job prima: è il tempo che la cache calda toglie.

3. separare i job che usano già la cache di Microsoft (Cache@2 [BU025]) da quelli che non la usano: il tempo di
   scaricamento che il cliente toglie già da solo non conta come guadagno nostro.

Numero che esce: la parte del tempo dei job che il nostro metodo può togliere. Limiti: (a) i progetti pubblici sono
open source e non sono i clienti paganti, e hanno job paralleli gratis [BU024 r.117]; serve a sapere se il guadagno è
grande, non se qualcuno paga; (b) Microsoft ha chiuso i progetti pubblici: non se ne creano di nuovi e dal 2027 quelli
esistenti diventano privati [BU024 r.35, r.117]. Il campione si restringe: la prova va fatta prima del 2027.

**KILL/CONTINUE (proposta; le soglie le decide Mirko):** si continua se, sui job degli agenti di Microsoft, almeno il
30% del tempo è coda, scaricamento di dipendenze o lavoro ripetuto. Sotto il 15%, il motivo "velocità" è debole e si
passa all'idea 2 o al memo Proxmox.

**Serve il sì di Mirko per partire** (CLAUDE.md, Autorizzazione).

## 6. Cosa lo chiude

- La prova AD-0 dà meno del 15%.
- Microsoft mette la cache calda negli agenti al minuto (oggi la macchina si rifà dopo ogni job [BU018]).
- Blacksmith, Depot o Namespace aprono ad Azure DevOps prima di noi. Da solo non chiude (regola 2), ma toglie il
  motivo "nessuno lo fa": resterebbe solo l'esecuzione.
- Le organizzazioni lasciano Azure DevOps per GitHub più in fretta di quanto crescono i nostri clienti [BU008].

**Rischi che non chiudono l'idea ma vanno pagati (trovati nella revisione gstack):**
- **Windows.** I clienti Azure DevOps sono spesso su Windows e .NET. Su macchine noleggiate Windows ha un costo di
  licenza che `BU_calcoli` non conta. La prova AD-0 misura quanti job sono su Windows: se sono la maggioranza, il
  conto del pareggio (10,3% di uso) va rifatto con la licenza.
- **Codice di altri, acceso 24 ore su 24.** Come per il memo GitLab: serve isolamento serio (una microVM per job) e
  qualcuno che risponda di notte. In più qui il cliente ci affida il token che collega gli agenti alla sua
  organizzazione Azure DevOps: se viene rubato, è un accesso al suo codice. Con un fondatore solo è il rischio
  pratico più grande.
- **Prezzi del noleggio.** Hetzner ha alzato i prezzi tre volte nel 2026 [BU016] e Ubicloud ha dovuto alzare i suoi
  del 26% [BU015]: il margine dipende da un fornitore che non controlliamo.

## Revisione

- Metodo: gstack `office-hours` in modo memo (premesse e alternative in `docs/ricerca-idee/temi/BU-revisione-ceo.md`).
- Memo: gstack `plan-ceo-review`, modo HOLD SCOPE, profondità solo strategia (stesso file). Rilievi propri: 0
  critici, 1 alto (servizio 24 ore su 24 con codice di altri, come rischio), 2 medi (token del cliente, Windows non
  contato), 1 basso (prezzo al minuto contro la regola del progetto). Aggiunti in "Rischi" e "Attenzione".
- Revisore esterno (istanza nuova di Claude, solo file e domanda; Codex non è installato):
  - giro 1: 0 critici, 0 alti, 2 medi, 2 bassi; **pulito**. Medi: (1) il 15% delle organizzazioni è "Azure DevOps
    Server", la versione in casa, dove gli agenti propri non si pagano [BU005 r.236; BU024 r.118]: ora il numero
    principale è l'11,7% degli sviluppatori; (2) il motivo "perché sono lenti" in BU007 è un'ipotesi dell'autore:
    scritto come non verificato. Bassi: (3) il caso BU006 mescolava due utenti e non toglieva il job gratis (760 $,
    non 800 $): corretto anche nei calcoli; (4) la data dei "GitHub-hosted agents" è il 1° ottobre 2026 e le macchine
    Linux e Windows grandi sono in prova pubblica [BU023]: corretto. Le correzioni vanno al giro 2.
  - giro 2: 0 critici, 0 alti, 0 medi, 4 bassi; **pulito**. Bassi: tabella della sezione 1 ancora col 15%;
    "è la prova che i clienti li chiedono" era una deduzione; BU008 dice anche che le Pipelines restano (a favore);
    un refuso. Tutti corretti; le correzioni vanno al giro 3.
  - giro 3: 0 critici, 0 alti, 1 medio, 3 bassi; **pulito**. Medio: per Bitbucket citavo l'elenco dei 40 [BU001], che
    non tratta Bitbucket: corretto. Bassi: idea 3 senza le 12 domande (scritto il motivo), domande 4 e 5 unite
    nell'idea 2 (separate), media per azienda di Blacksmith con date diverse (scritto), riga citata di BU005
    (corretta). Le correzioni vanno al giro 4.
  - giro 4: 0 critici, 0 alti, 2 medi, 1 basso; **pulito**. Medi: (1) i progetti pubblici di Azure DevOps diventano
    privati dal 2027 [BU024 r.35]: scritto tra i limiti della prova AD-0; (2) Azure Pipelines ha già una cache da
    configurare (Cache@2 [BU025 r.32]): corrette le frasi "senza cache" e la prova AD-0 separa i job che la usano.
    Basso: anche l'11,7% comprende chi usa la versione in casa [BU005 r.211]: scritto come limite. Le correzioni
    vanno al giro 5.
  - giro 5: 0 critici, 0 alti, 0 medi, 2 bassi; **pulito**. Bassi: due citazioni da precisare (cifra di Blacksmith da
    W4001, non W4012; "prova pubblica" solo in BU023). Corrette dopo l'ultimo giro e **non rilette da un revisore**:
    dopo 5 giri mi fermo, come da CLAUDE.md.
- **Esito dell'ultimo giro: pulito.** Giri: 5 (critici/alti/medi/bassi: giro 1 0/0/2/2, giro 2 0/0/0/4, giro 3
  0/0/1/3, giro 4 0/0/2/1, giro 5 0/0/0/2).
