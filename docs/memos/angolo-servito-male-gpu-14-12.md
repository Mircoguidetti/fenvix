# Un angolo servito male da Blacksmith e Ubicloud, cercato da zero (14/12/2026)

## Cosa ho verificato / cosa NON ho verificato

**Verificato:**
- Ricerca rifatta da zero, senza partire dalle conclusioni dei memo precedenti. Fonti nuove scaricate in
  `docs/ricerca-idee/fonti/` con ID `AN001`-`AN076`. Le frasi su cui poggia la scelta le ho rilette nei file, con le
  righe citate (r.).
- Calcoli: `docs/ricerca-idee/calcoli/AN_calcoli.py` (uscita `AN_calcoli.out`), rifatti in un altro modo (all'ora e per
  GB di memoria GPU) in `AN_calcoli.awk` (uscita `AN_calcoli_awk.out`). I numeri coincidono.
- Ho controllato che la pagina pubblica della CI di vLLM su Buildkite risponda senza chiave (HTTP 200, con gli id
  dei job visibili, salvato in `AN076`). Serve alla prova della sezione 6. Non ho fatto la prova.
- Metodo con gstack `office-hours` (registro in `docs/ricerca-idee/temi/AN-office-hours.md`), revisione con revisore
  esterno (sezione "Revisione").

**NON verificato:**
- Quanto spendono in totale le aziende per la CI su GPU. Nessuna fonte lo dice. Ho solo prezzi pubblici, venditori
  nuovi con clienti nominati, e un progetto grande (vLLM) che usa macchine regalate.
- Che nessun venditore faccia già "GPU a fette + pesi dei modelli già pronti": non l'ho trovato in 8 venditori letti
  (sezione 2, domanda 1). Non è una prova che non esista.
- Quanto costa la licenza vGPU di NVIDIA che serve per dare fette della stessa GPU a clienti diversi in macchine
  virtuali separate (sezione 2, domanda 7): cercata, non trovata pubblicata. Verificato invece che la scheda che
  noleggia Hetzner non è nell'elenco vGPU di NVIDIA [AN072].
- Non tutte le fonti le ho lette per intero. Lette per intero: AN001-AN004, AN009, AN010, AN012-AN014, AN016-AN018,
  AN020, AN021, AN023, AN025, AN047, AN060. Lette solo nelle parti citate: AN005-AN007, AN011, AN015, AN024,
  AN027-AN029, AN033-AN035, AN037, AN041-AN045, AN049, AN051, AN055, AN056, AN062-AN066, AN068-AN075. AN067
  e AN076 sono controlli brevi (cambio BCE, raggiungibilità di Buildkite). Bloccate
  (403/404/410/429): AN019, AN022, AN026, AN031, AN032, AN036, AN038, AN050, AN052, AN053, AN057-AN059, AN061.
  Scaricate ma non lette: AN030, AN039 (Mac), AN040 (CodSpeed), AN048 (guida GPU di Depot), AN054 (macchine di
  Buildkite). AN046 letta solo per il titolo e la chiusura di Cirrus. AN008 letta dopo la revisione solo nelle righe
  sulle GPU: Cirrus Runners aveva runner GPU Linux (r.364), ma non accetta clienti nuovi e chiude con la fine dei contratti [AN046 r.301]; Actuated dichiara "GPU
  support" (r.472) sul ferro del cliente; Cirun (r.242) è già tra i concorrenti; runmyjob.io offre "GPU support" nel piano Enterprise (r.463). Nessuno offre fette o pesi comuni. Le pagine di Scaleway e OVH erano bloccate: i loro prezzi GPU non
  sono verificati.
- Nessun cliente contattato (regola 4). Nessuna prova pratica fatta.

**Cosa vendiamo e a chi (una riga):** macchine con GPU per la CI (i test automatici a ogni modifica del codice),
con i pesi dei modelli pubblici già pronti accanto (e, dove serve, divise a fette), pagate al minuto, a team che scrivono software di
intelligenza artificiale su GitHub e devono provare il codice su una GPU vera. Ogni numero fuori da questa riga non
conta. Le idee 2 e 3 hanno la loro riga nelle sezioni 3 e 4.

## 1. Risposta breve

**La mia scelta: la CI su GPU, con una condizione.** Deciso da Claude, da rivedere. L'angolo è vero (tipo di
macchina che nessuno dei due serve, gente che paga, macchina scarsa). Il motivo per essere scelti invece NON è
ancora provato: le fette MIG su Hetzner non fanno risparmiare (costano il 17% in più di una GPU intera da 24 GB,
`AN_calcoli.out` §6) e per la GPU da 96 GB machine.dev vende già a meno di noi (§7; sulle GPU da 24 GB la GEX45 di Hetzner costa meno di loro). Resta da provare un solo vantaggio: i
pesi dei modelli pubblici già pronti per tutti, senza configurazione. La prova G-0 (sezione 6) lo decide: se non
regge, per la regola 2 l'idea 1 diventa "stesso prodotto, stesso cliente, stesso modo" e la risposta è "non c'è".
Le idee 2 e 3 sono più deboli (sezioni 3 e 4).

- **Il prodotto da copiare incassa davvero.** Blacksmith: valutata 1 miliardo, oltre 10.000 aziende, ricavi "in the
  tens of millions", cresciuti 17 volte da gennaio, clienti oltre 1 M$ l'anno [AN001 r.49-54]. Sacra stima 50 M$
  annui a luglio 2026 [AN002 r.80-82]. Ubicloud è molto più piccola: GetLatka stima circa 2 M$ l'anno, dato di
  giugno 2024 [AN065 r.44]. Questi numeri servono solo alla regola 1 (copiare un prodotto che incassa): sono CI su
  CPU e non entrano in nessun conto del mercato GPU.
- **La GPU è il tipo di macchina che nessuno dei due serve.** Blacksmith vende Linux x64 e ARM da 2 a 32 vCPU, Windows
  in prova e Mac M4: niente GPU [AN003 r.41-131]. Ubicloud vende solo Linux, fino a 30 vCPU, in Germania; la pagina
  delle sue GPU per la CI oggi dà 404 [AN020 r.17-30; AN025 r.24; AN019]. Un confronto di settembre 2026 lo dice
  chiaro: in un sondaggio di aprile Blacksmith, Namespace, WarpBuild e Depot non offrivano GPU, e una flotta di sole
  CPU su Hetzner non può dare una GPU (parafrasi, la fonte è in spagnolo) [AN060 r.181]. Precisazione: Depot dal 2024 collega le GPU che il cliente ha già nel
  suo AWS [AN047 r.9], ma non ne vende di proprie.
- **GitHub stesso serve male questo cliente.** Ha una sola GPU per la CI: una Tesla T4 del 2018 con 16 GB, a 0,052 $
  al minuto, solo per i piani a pagamento [AN004 r.252; AN005 r.360; AN016 r.30-52].
- **La gente paga già.** GitHub vende la sua T4 [AN004]. Depot scrive che una delle funzioni più richieste è far
  girare i job su GPU che i clienti hanno già prenotato per conto loro [AN047 r.9]: prova di domanda, non di spesa
  verso un venditore di CI. Ci sono venditori di CI su GPU con clienti nominati (quando siano nati NON VERIFICATO; StarSling ha raccolto 3 M$ il 22/9/2026 [AN066 r.12]): machine.dev (Polybee) [AN017 r.54-61],
  StarSling (Partcl, attesa della GPU scesa da 16 minuti a 1) [AN018 r.42-60], SuperCI, RunsOn [AN016; AN015]; anche
  Hugging Face ora vende i suoi Jobs come macchine per la CI su GPU [AN041]. Quanto spendano in totale NON è
  verificato.
- **La macchina scarseggia; che la CI su GPU cresca NON è verificato.** Un segnale indiretto, fuori dalla riga di cosa
  vendiamo (è CI su CPU, non su GPU): Pydantic è passata da 3.990 $ a 18.200 $ al mese di CI in due mesi (4,56 volte,
  `AN_calcoli.out` §4) [AN029 r.41-49]; non l'ho usato in nessun conto di mercato. Le GPU nel 2026 costano di più:
  Nebius +17-21% il 1° ottobre, AWS tre rincari, H100 da 2,99 a 3,99 $ l'ora [AN056 r.83-84].
- **Il metodo diverso esiste e un cliente grande se lo è fatto da solo; che valga come motivo per comprare da noi
  NON è provato.** vLLM (la libreria di
  inferenza più usata) a giugno 2026 ha fatto 13 milioni di minuti di CI, con 1.400 macchine insieme al picco
  [AN021 r.64]. Per farcela: taglia le GPU grandi in fette (MIG: una H200 diventa 7 fette, 7 job insieme), tiene i pesi
  dei modelli già scaricati su un disco condiviso e i kernel CUDA già compilati in una cache [AN021 r.132-153]. Lo
  fanno a mano, su macchine in gran parte regalate da partner ("a donated fleet worth millions of dollars a year"
  [AN021 r.129]) e in parte noleggiate a ore [AN021 r.136]. I venditori che ho letto danno una GPU intera per job.
  Per i pesi, il più avanti è RunsOn: un disco "sticky" o un'immagine propria tengono i pesi sul disco, ma dentro il
  conto AWS del cliente, da attivare e configurare per ogni cliente [AN015 r.396-404]; machine.dev ha una cache di
  25 GB per repository nella regione del job [AN017 r.170-176]; Hugging Face Jobs, che ospita i pesi dei modelli
  pubblici, permette di montarli come volume dentro la CI [AN041 r.323-325]. Quindi i "pesi pronti" li offrono già,
  in parte e da configurare. Nessuno dei venditori letti offre le fette MIG della stessa GPU (cercato "MIG",
  "slice", "fraction", "share" nelle loro pagine: nessun risultato parla di dividere una GPU; "share" compare solo in altri sensi, AN017 r.149 e AN018 r.109). Ma le fette non sono un vantaggio di costo: su
  Hetzner una fetta da 24 GB della RTX PRO 6000 costa 0,00639 $/min, una GPU intera da 24 GB (GEX45, RTX PRO 4000)
  0,00547 $/min, cioè la fetta costa il 17% in più a parità di memoria e quasi uguale a parità di potenza
  (`AN_calcoli.out` §6, rifatto in awk) [AN028 r.170-195, r.287-288]. E machine.dev vende già una RTX 6000 da 96 GB
  spot a 0,01614 $/min [AN017 r.210-213], meno dei 0,02555 che costa a noi la GPU intera da Hetzner (§7). Quello che
  resta di diverso: i pesi pubblici già pronti senza configurazione, e le fette come flessibilità (lo stesso server
  fa un job da 96 GB o quattro da 24 GB che leggono gli stessi pesi dalla RAM o dal disco del server). Quanto
  valgano tutte e due è NON VERIFICATO: lo misura la prova G-0.

**Attenzione:** scegliere quale idea portare avanti è una decisione di Mirco (CLAUDE.md, Autorizzazione). Questo memo
dice quale angolo è più forte; non lo avvia. Blacksmith fa pagare al minuto; la regola del progetto è "pilot a prezzo
fisso, poi percentuale del risparmio": va deciso come misurare il risparmio (tempo di attesa o bolletta).

**Le tre idee, in ordine:**

| # | Idea | Perché in questo posto |
|---|---|---|
| 1 | CI su GPU con i pesi dei modelli pubblici già pronti (e fette MIG come flessibilità) | nessuno dei due la serve, la gente paga già, la macchina scarseggia; ma il motivo per sceglierci non è provato: le fette su Hetzner costano più di una GPU intera da 24 GB, machine.dev vende già la GPU da 96 GB a meno (sulle 24 GB Hetzner costa meno di loro), i pesi pronti li offrono già, da configurare, RunsOn e Hugging Face. Decide la prova G-0 |
| 2 | Blacksmith per Azure DevOps | stesso prodotto, cliente diverso, nessun venditore trovato; ma Microsoft dal 1° ottobre 2026 vende già macchine grandi e Mac al minuto |
| 3 | Mac per le aziende su GitHub con "residenza dei dati" (UE, Giappone, Australia) | GitHub non dà Mac lì; ma quante aziende siano non si sa, e i Mac li vendono già in tanti |

## 2. Idea 1: CI su GPU con i pesi dei modelli già pronti, le 12 domande

1. **Concorrenti e incassi, cloud compresi.**
   - GitHub: T4 16 GB, 0,052 $/min Linux, 0,102 $/min Windows, solo piani Team ed Enterprise [AN004 r.252-256;
     AN016 r.30-52]. Ricavi non dichiarati.
   - machine.dev: macchine su AWS, dalla T4G spot a 0,0036 $/min fino a 8 RTX 6000, abbonamenti 25-300 $ al mese
     [AN017 r.31, r.182-210, r.226-257]. Ricavi non trovati.
   - StarSling: RTX PRO 6000 a 0,06422 $/min, RTX 5090 a 0,03022, RTX 4090 a 0,02522, H100 "coming soon" [AN018
     r.77-92]; 3 M$ raccolti a settembre 2026 [AN066].
   - Sul cloud del cliente (il cliente paga AWS): RunsOn (T4 spot da 0,0037 $/min più licenza) [AN015], SuperCI (AWS o
     Modal) [AN016], Depot Managed [AN047], Cirun.
   - Hugging Face Jobs come macchine per la CI [AN041].
   - Blacksmith, Ubicloud, Namespace, WarpBuild: niente GPU [AN003; AN020; AN060 r.181]. Depot non ha GPU proprie:
     dal 2024 collega le GPU che il cliente ha già nel suo AWS [AN047 r.9].
   - Nessun venditore letto dice di dividere una GPU tra più job o di tenere i pesi dei modelli pronti per tutti i
     clienti senza configurazione. RunsOn li tiene sul disco del singolo cliente, nel suo AWS, se il cliente lo
     configura [AN015 r.396-404]; machine.dev ha la cache nella regione del job, 25 GB per repository [AN017
     r.170-176]; Hugging Face Jobs permette di montare i pesi come volume [AN041 r.323-325]; StarSling dedica la GPU
     intera al job [AN018].
2. **C'è un mercato, chi paga, prove che paga.** Sì, ma piccolo per ora e non misurato. Pagano: chi usa la T4 di
   GitHub (scikit-learn: sotto 50 $ al mese [AN023]); i clienti nominati di machine.dev e StarSling [AN017; AN018];
   i grandi progetti di inferenza pagano con macchine regalate (vLLM: "millions of dollars a year" [AN021 r.129]).
   NON VERIFICATO: quanto valga in tutto. Come ordine di grandezza (solo illustrazione, non stima di mercato): i 13
   milioni di minuti di vLLM, se fossero tutti al prezzo della T4 di GitHub, varrebbero 676.000 $ al mese; al prezzo
   spot più basso di machine.dev 46.800 $ (`AN_calcoli.out` §3). Non tutti quei minuti sono su GPU.
3. **Perché i concorrenti non ci vanno.** Nessuna fonte lo dice; le mie deduzioni (NON VERIFICATO): Blacksmith e
   Namespace comprano il loro hardware [AN001 r.56; AN051 r.89] e una GPU costa molto più di una CPU da gioco; le GPU
   sono scarse e rincarate nel 2026 [AN056 r.83-84]; la CI su GPU è una piccola parte dei job, quindi le macchine
   restano ferme a lungo. Namespace scrive che il suo limite è "il tipo di macchina" [AN051 r.89].
4. **Perché comprare da noi.** Il job parte subito invece di aspettare la GPU (StarSling misura proprio l'attesa:
   16 minuti contro 1 [AN018 r.42-47]); non riscarica ogni volta modelli da decine di GB né ricompila i kernel, senza
   configurare nulla; si cambia una riga del file della pipeline, come con Blacksmith [AN003 r.17-21]. Le GPU più
   nuove e con più memoria della T4 di GitHub [AN016 r.51-52] NON sono un motivo per noi: machine.dev e StarSling le
   vendono già [AN017 r.182-213; AN018 r.77-92]. L'attesa breve non è nostra: StarSling la offre già. NON
   VERIFICATO quanto pesi il "senza configurare" rispetto a RunsOn e Hugging Face.
5. **Cosa facciamo di diverso (non il prezzo).** Il modo di vLLM venduto come servizio: (a) una GPU grande divisa in
   fette isolate dall'hardware: la RTX PRO 6000 noleggiata da Hetzner si divide in 4 fette da 24 GB [AN069 r.382-412;
   AN028 r.285]; (b) i pesi dei modelli pubblici già sul disco o in RAM accanto alle GPU, comuni a tutti i clienti;
   (c) i kernel compilati in una cache. I test che non stanno in 24 GB vanno su una GPU intera. Le fette (a) non
   sono un vantaggio di costo: su Hetzner costano il 17% in più di una GPU intera da 24 GB (`AN_calcoli.out` §6);
   servono come flessibilità (un server, job da 96 GB o da 24 GB, stessi pesi in RAM). La differenza sui pesi (b) è
   stretta: RunsOn li tiene sul disco del singolo cliente, da configurare [AN015 r.396-404]; Hugging Face li fa
   montare come volume [AN041 r.323-325]; da noi sarebbero già pronti, senza configurazione. Quindi la differenza
   oggi è sottile e NON provata; la misura la sezione 6. Se regge è "stesso cliente, metodo diverso" (regola 2); se
   non regge è "stesso prodotto, stesso cliente, stesso modo", e per la regola 2 l'idea 1 non ha un motivo.
6. **Chi c'è nell'angolo, con i numeri.** Numeri deboli. Quante aziende abbiano codice che va provato su GPU non
   l'ho trovato (cercato nei sondaggi JetBrains [AN062] e nei siti dei venditori). Casi letti: vLLM
   (13 milioni di minuti al mese [AN021 r.64]), scikit-learn [AN023], Trackio di Hugging Face [AN041], Polybee
   [AN017], Partcl [AN018]. NON VERIFICATO: il numero di aziende paganti nell'angolo.
7. **Costo per farlo in casa con Claude Code.** Il software di base è quello dei runner per GitHub (già fatto da molti:
   Ubicloud è open source [AN006]) più la parte GPU: driver, fette MIG, cache dei pesi. Le macchine si noleggiano:
   Hetzner GEX63 con RTX PRO 6000 a 999 € al mese più 999 € di attivazione, anche a ore (1,60 € l'ora) [AN028
   r.200-209]. Una fetta da 24 GB costa 0,0064 $ al minuto se la macchina lavora sempre (`AN_calcoli.out` §1, rifatto
   in awk; attivazione divisa su 24 mesi, cambio BCE 1,0754 [AN067 r.13]; conta solo il noleggio della macchina, non
   il software, il disco per i pesi, la banda e la licenza vGPU). Si va in pari al 12% di uso vendendola al prezzo della T4 di GitHub, al 21% al prezzo della RTX 5090 di
   StarSling; al prezzo spot di machine.dev servirebbe l'80% (§2). Una GPU intera da 24 GB di Hetzner (GEX45) costa
   meno della fetta: 0,00547 $/min, pareggio al 41% al prezzo A10G di machine.dev e al 69% al prezzo L4 (§6-§7);
   la RTX PRO 6000 intera al prezzo della RTX 6000 di machine.dev non va mai in pari (158%, §7). Quindi il prezzo
   non è il nostro motivo, e conviene partire dalla GEX45 a ore, non dalle fette. **Rischio
   tecnico principale, verificato:** dare fette della stessa GPU a clienti diversi, ognuno nella sua macchina
   virtuale, richiede il software vGPU di NVIDIA [AN070]. L'elenco NVIDIA delle schede che supportano la vGPU contiene
   la RTX PRO 6000 "Server Edition" ma non la "Max-Q" [AN072 r.52-59], che è quella che noleggia Hetzner [AN027]. La
   Max-Q fa le fette MIG [AN068 r.88-93], ma senza macchine virtuali separate. Anche gVisor (l'isolamento leggero di
   Google) non supporta i file che servono alle fette MIG [AN074 r.464] e non aggiunge isolamento hardware [AN074
   r.672]. Le fette MIG funzionano invece con i container normali sul server [AN071 r.99], e Google le usa così,
   fino a 7 container per GPU con isolamento hardware della GPU [AN075 r.330-336]. Scelta mia (deciso da Claude, da
   rivedere): codice di clienti diversi va in macchine virtuali separate, come fa Blacksmith con le microVM
   Firecracker [AN003 r.25], perché i container condividono il kernel del server. Quindi sulla scheda di Hetzner
   restano: (a) fette condivise solo tra job dello stesso cliente; (b) noleggiare altrove schede che supportano la
   vGPU (la "Server Edition" o le GPU da data center), con il costo della licenza vGPU, che NON ho trovato
   pubblicato; (c) container con fette MIG anche tra clienti diversi, come GKE: se basti per codice di sconosciuti è
   NON VERIFICATO. Cosa ho cercato: elenco GPU vGPU di NVIDIA, documentazione MIG e
   gVisor.
8. **Se crescendo diventa difficile da copiare.** Sì, più di Blacksmith: (a) i pesi dei modelli pubblici sono gli
   stessi per tutti, quindi più clienti vuol dire più modelli già pronti per il prossimo (NON VERIFICATO quanto si
   sovrappongano); (b) più clienti riempiono meglio GPU care, come Blacksmith fa con le CPU [AN002 r.89]; (c) con la
   scarsità, chi ha già contratti di noleggio GPU ha un vantaggio. All'inizio si copia in settimane (regola 3: non
   conta).
9. **Se è stile Olix.** Sì, in parte. Scarsità: sì (GPU rincarate nel 2026 [AN056 r.83-84]). Mercato in crescita:
   NON VERIFICATO per la CI su GPU; segnali indiretti sulla CI in generale (Blacksmith 17 volte [AN001 r.54]). Metodo
   diverso: debole e non ancora provato (pesi pubblici comuni senza configurazione, contro pesi del singolo cliente
   da configurare; le fette non fanno risparmiare). Tecnologia che sembra impossibile: no, le fette MIG sono uno
   strumento standard di NVIDIA. Quindi "stile Olix" solo se la prova G-0 regge.
10. **La prova più piccola a 0 € che dà un numero, senza clienti.** Sezione 6.
11. **Coerenza con quanto detto prima.** Cambio posizione rispetto ai memo precedenti, con fatti nuovi. Il memo
    `angolo-blacksmith-ubicloud-14-12.md` scartava la GPU perché "la spesa trovata è piccola (scikit-learn)" e
    "GitHub ha già runner GPU". Fatti nuovi: (a) vLLM, 13 milioni di minuti al mese e flotta da milioni l'anno
    [AN021]; (b) venditori di CI su GPU con clienti nominati [AN017; AN018] (la data di nascita NON VERIFICATA; StarSling ha raccolto 3 M$ a settembre 2026 [AN066 r.12]), segno che la gente
    paga; (c) il metodo a fette con i pesi pronti, fatto a mano da vLLM [AN021 r.132-153], che nessun venditore letto
    offre tutto insieme (ma le fette non fanno risparmiare su Hetzner, §6, e i pesi pronti esistono in parte); (d) GitHub ha solo una T4 del 2018 [AN016 r.51-52]. Non cambio il giudizio su GitLab e Bitbucket: non li ho
    riverificati in questo giro.
12. **Fonti lette per intero.** Vedi l'elenco in testa: per questa idea AN001-AN004, AN016-AN018, AN021, AN023,
    AN047, AN060 lette per intero; AN015, AN028, AN029, AN056, AN068-AN070 nelle parti citate.

**Dove si affitta la GPU (tutti i posti trovati):**

| Dove | Cosa | Prezzo letto | Fonte |
|---|---|---|---|
| Hetzner (Germania, Finlandia) | RTX PRO 4000 24 GB; RTX PRO 6000 96 GB (con fette MIG); 4 RTX PRO 6000 | 214 €/mese o 0,34 €/ora; 999 €/mese o 1,60 €/ora; 3.599 €/mese; più attivazione | AN028 r.170-255 |
| AWS | T4, L4, A10G, L40S, A100, H100, H200; quote GPU a zero nei conti nuovi | T4 0,53 $/ora, L40S 1,86 $/ora on-demand; spot meno | AN016; AN015; AN056 |
| Modal | T4, L4, A10G, L40S, A100, H100, H200, B200 | T4 0,59 $/ora, L40S 1,95 $/ora | AN016 |
| RunPod | RTX 4090/5090, L40S, A100, RTX PRO 6000, H100, H200, B200 | L40S 1,09 $/ora, RTX PRO 6000 2,49 $/ora | AN056 r.108-130 |
| Vast.ai (mercato) | GPU di privati e data center | RTX 4090 da 0,30 $/ora, H100 2,14 $/ora | AN056 |
| Lambda, Nebius, CoreWeave, Crusoe, Together, Hyperbolic | GPU per l'IA | H100 4-6 $/ora | AN056 r.78, r.152 |
| Google Cloud, Azure, Oracle | GPU grandi, spesso a 8 per macchina | H100 7-12 $/ora | AN056 r.78, r.150 |
| Hugging Face Jobs | CPU e GPU a job | prezzo non letto | AN041 |
| Scaleway, OVH | L4, L40S, H100 | pagine bloccate: NON VERIFICATO | AN053 |

## 3. Idea 2: Blacksmith per Azure DevOps (più breve)

**Cosa vendiamo e a chi (una riga):** agenti per Azure Pipelines su macchine noleggiate con la cache accanto, pagati
al minuto, alle aziende che usano Azure DevOps (servizio o Server). I numeri sotto (15%, 72,8%) sono di sondaggi
sulla CI in generale: dicono chi usa lo strumento, non chi pagherebbe agenti esterni.

1. **Concorrenti:** solo Microsoft. Dal 1° ottobre 2026 Azure Pipelines vende anche i "GitHub-hosted agents" al
   minuto, con Mac Apple Silicon e macchine Linux e Windows più grandi (queste ancora in prova) [AN055]. In una ricerca
   nuova non ho trovato venditori esterni (non è una prova).
2. **Mercato:** "Azure DevOps Server" è usato dal 15% delle organizzazioni nel sondaggio JetBrains [AN062 r.235]; è la
   versione installata in casa, dove gli agenti si gestiscono da soli. Il 72,8% degli sviluppatori ospita da sé il suo
   strumento di CI [AN062 r.87]. NON VERIFICATO quanto si spenda in agenti.
3. **Perché i concorrenti non ci vanno:** NON VERIFICATO; i clienti sono grandi aziende che ospitano da sé.
4. **Perché comprare da noi:** cache calda accanto alle macchine; Microsoft rifà la macchina a ogni job [AN055].
5. **Diverso:** stesso metodo di Blacksmith, cliente diverso (regola 2: va bene).
6. **Numeri:** solo il 15% sopra, che comprende chi non paga gli agenti.
7. **In casa:** come idea 1 senza la GPU; un agente proprio su una macchina noleggiata è un comando.
8. **Difficile da copiare crescendo:** come Blacksmith, per la scala.
9. **Stile Olix:** no. Niente scarsità, mercato fermo, metodo non nuovo.
10. **Prova:** contare sui progetti pubblici di Azure DevOps il tempo perso in scaricamenti e coda (come il memo
    precedente, prova AD-0).
11. **Coerenza:** il memo precedente la metteva prima. Fatto nuovo che la abbassa: Microsoft ora dà macchine grandi e
    Mac al minuto [AN055], e il 72,8% ospita la CI da sé [AN062 r.87].
12. **Fonti:** AN055, AN062 (parti citate).

## 4. Idea 3: Mac per le aziende con residenza dei dati (più breve)

**Cosa vendiamo e a chi (una riga):** macchine Mac per la CI nella stessa regione dei dati (UE, Giappone,
Australia), pagate al minuto, alle aziende su GitHub Enterprise con residenza dei dati (GHE.com). Nessun numero di
mercato trovato.

1. **Concorrenti:** i Mac per la CI li vendono Blacksmith (M4) [AN003 r.106-131], Namespace [AN051], Bitrise [AN035],
   WarpBuild, Luxor e altri; Cirrus ha chiuso [AN046 titolo]. Ma su GitHub con residenza dei dati (GHE.com: UE,
   Australia, USA, Giappone [AN043]) i Mac di GitHub "Currently unavailable" [AN042 r.217-218]. Blacksmith supporta
   GHE.com [AN014 r.17], con macchine solo in USA ed Europa [AN003 r.32].
2. **Mercato:** NON VERIFICATO quante aziende siano su GHE.com in Giappone e Australia.
3. **Perché non ci vanno:** NON VERIFICATO; i Mac scarseggiano (Bitrise parla di "Apple Mac chip supply shortages"
   [AN035 r.462]; Namespace raccoglie soldi per comprare più Mac [AN051 r.72]).
4. **Perché da noi:** Mac nella stessa regione dei dati.
5. **Diverso:** solo il posto, non il metodo. Debole.
6. **Numeri:** nessuno.
7. **In casa:** i Mac si noleggiano (AWS, Scaleway, MacStadium; prezzi NON VERIFICATI: pagina Scaleway bloccata
   [AN036]).
8. **Difficile da copiare:** no, chiunque può mettere Mac in Giappone.
9. **Stile Olix:** scarsità sì, il resto no.
10. **Prova:** nessuna a 0 € che dia il numero di clienti.
11. **Coerenza:** nuova, non c'era nei memo precedenti.
12. **Fonti:** AN003, AN014, AN035, AN042, AN043, AN051 (parti citate).

## 5. Gli altri angoli controllati (tutti, con il motivo)

| Angolo | Blacksmith / Ubicloud lo servono? | Esito |
|---|---|---|
| GPU | no / no [AN003; AN020] | **idea 1** |
| Mac | sì (M4) / no | servito da molti; resta solo l'idea 3 |
| Windows e giochi (Unreal) | in prova, 130 GB di disco, niente container Linux [AN003 r.69-77, r.149] / no | servito da WarpBuild, Namespace, GitHub; gli studi usano Perforce e Horde, non ho trovato prove di spesa: fuori |
| Macchine molto grandi (64-192 vCPU) | no, max 32 / no, max 30 | GitHub arriva a 96 core [AN004 r.175], Bitrise a 192 vCPU [AN035]: servito |
| ARM | sì / sì | servito |
| Emulatori Android (KVM) | sì su x64 [AN003 r.187-189] / no | servito (anche WarpBuild [AN049]) |
| Benchmark su ferro dedicato | no | CodSpeed li vende già a 0,064 $/min e ha un'aggiunta per le GPU [AN033 r.54-72; AN034 r.78]: può diventare una funzione dell'idea 1 (vLLM ha dovuto fare due patch d'urgenza per regressioni non viste [AN021]) |
| RISC-V | no / no | RISE lo dà gratis ai progetti open source [AN037 r.34-39]: nessuno paga, fuori |
| Jenkins | no | il 28% delle organizzazioni [AN062 r.235]; c'è già un plugin non ufficiale per Namespace [AN064 r.15]; chi usa Jenkins vuole tenere tutto in casa [AN063]: debole |
| Azure DevOps | no | **idea 2** |
| GitLab, Bitbucket | no | non riverificati in questo giro |
| Residenza dei dati (GHE.com) | Blacksmith sì ma solo macchine USA/UE | **idea 3** |
| Ubicloud in generale | — | piccola (~2 M$ stimati nel 2024 [AN065]), solo Linux in Germania [AN025 r.24]: copiarla vale meno che copiare Blacksmith |

## 6. La prova più piccola a 0 € (idea 1), senza contattare clienti

**Prova G-0.** La CI di vLLM su Buildkite è pubblica (la pagina risponde senza chiave, controllato oggi). Su 200 job
GPU recenti di vLLM, e sui job GPU pubblici di 10-20 progetti su GitHub (scikit-learn, Trackio e altri trovati con la
ricerca):
1. dai registri, separare il tempo in: attesa della GPU, scaricamento di immagini e pesi dei modelli, compilazione dei
   kernel, test veri; il confronto giusto è con un cliente che usa già il disco con i pesi di RunsOn [AN015], quindi
   conta soprattutto quanti modelli pubblici diversi usano i progetti (se pochi, i pesi comuni a tutti valgono di più);
2. dove il registro lo dice, quanta memoria GPU usano i test: quanti job starebbero in una fetta da 24 GB.

Numeri che escono: (a) la parte del tempo GPU che il nostro metodo toglie; (b) la parte dei job che sta in una fetta.
Questa prova misura il valore del metodo, non quanto la gente paga: una prova a 0 € sulla spesa, senza contattare
clienti, non l'ho trovata. La prova che si paga resta indiretta (prezzi pubblici, venditori nuovi con clienti nominati).
Limite: vLLM usa già una cache dei pesi e dei kernel [AN021 r.152], quindi su vLLM il guadagno misurato sarà più
basso; vale di più sui progetti senza cache.

**KILL/CONTINUE (proposta; le soglie le decide Mirco), entro il 31 gennaio 2027:** si continua se, sui progetti senza
cache, almeno il 30% del tempo GPU è attesa, scaricamenti o compilazione, e almeno metà dei job sta in 24 GB. Sotto il
15%, il metodo "pesi pronti" non vale e l'idea resta solo "GPU più nuove", come i venditori che già ci sono: per
la regola 2 l'idea 1 non avrebbe un motivo per essere scelta, e proporrei a Mirco "non c'è" con i numeri in mano.

**Serve il sì di Mirco per partire** (CLAUDE.md, Autorizzazione).

## 7. Cosa la chiude, e i rischi

- La prova G-0 sotto il 15%.
- Le fette MIG non abbassano il costo su Hetzner (verificato, `AN_calcoli.out` §6): non chiude l'idea, ma toglie alle fette il ruolo
  di vantaggio; restano solo flessibilità.
- Le fette per clienti diversi sulla scheda di Hetzner non si possono isolare in macchine virtuali (verificato,
  domanda 7). Non chiude l'idea: restano le fette dentro lo stesso cliente (vale per chi ha tanti job GPU, come
  vLLM) e le schede con vGPU noleggiate altrove. Chiude solo se anche la licenza vGPU risulta troppo cara per il
  margine, conto da fare quando si trova il prezzo.
- Blacksmith o GitHub aggiungono GPU moderne con pesi pronti. Da solo non chiude (regola 2), ma toglie il metodo.
- **Rischi che non chiudono ma vanno pagati:** GPU care e prezzi che salgono [AN056]: con il noleggio mensile il
  margine dipende dal fornitore; codice di altri su GPU condivise: serve isolamento serio; una fetta ha un quarto della
  potenza della scheda, quindi un test lungo può andare più piano che su una GPU intera.

## Revisione

Skill gstack usate per intero: `office-hours` (modo Startup, flusso Pivot e memo; registro in
`docs/ricerca-idee/temi/AN-office-hours.md`) e `plan-ceo-review` (HOLD SCOPE, solo strategia; registro in
`docs/ricerca-idee/temi/AN-revisione-ceo.md`). Codex non è installato: come revisore esterno ho usato ogni volta
un'istanza nuova di Claude, che riceveva solo i file e la domanda, non le mie conclusioni.

| Giro | Esito | Critici | Alti | Medi | Bassi | Rilievo principale |
|---|---|---|---|---|---|---|
| 1 | non pulito | 0 | 1 | 2 | 1 | "i venditori ripartono da zero" smentito: RunsOn tiene i pesi sul disco [AN015] |
| 2 | non pulito | 0 | 1 | 2 | 4 | Hugging Face Jobs monta i pesi come volume [AN041] |
| 3 | non pulito | 0 | 1 | 2 | 2 | su Hetzner la fetta MIG costa il 17% in più di una GPU intera da 24 GB; machine.dev vende già la 96 GB a meno |
| 4 | **pulito** | 0 | 0 | 1 | 2 | "nati nel 2026" senza fonte; "zero risultati" non letterale; righe spostate |
| 5 | **pulito** | 0 | 0 | 0 | 3 | righe dei TOPS; elenco fonti incompleto; frase su machine.dev troppo larga |
| 6 (rilettura) | **pulito** | 0 | 0 | 0 | 3 | frase su machine.dev ancora nella tabella; runmyjob.io mancante; esito mancante |
| 7 (rilettura) | **pulito** | 0 | 0 | 0 | 1 | la tabella dei giri arrivava solo al giro 5 |

Tutti i rilievi sono stati corretti nel memo e nei calcoli. Le correzioni dei giri 1-4 sono state rilette dal giro
successivo. Le correzioni del giro 5 (tre bassi) sono state rilette da un revisore nuovo (giro 6): **pulito**, 0 critici, 0 alti, 0 medi, 3 bassi (una frase su
machine.dev rimasta nella tabella della sezione 1, runmyjob.io mancante dall'elenco di AN008, questo esito mancante).
I tre bassi sono corretti; la loro rilettura è scritta qui sotto.

Esito della rilettura del giro 7: **pulito**, 0 critici, 0 alti, 0 medi, 1 basso (righe 6 e 7 mancanti in questa
tabella), corretto aggiungendo le due righe. Quest'ultima aggiunta riporta solo gli esiti dei revisori e non è stata
riletta di nuovo. Esito finale: **pulito**.
