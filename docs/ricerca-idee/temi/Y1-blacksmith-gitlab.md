# Y1 — Blacksmith per GitLab (giro Y, 14/12/2026)

Metodo: `istruzioni-giroY.md` + `istruzioni-ricercatori.md`. Pagine scaricate intere con `strumenti/prendi.py` e lette
tutte a blocchi (niente WebFetch). WebSearch usate: 22 su 35. Riusate senza rifarle le fonti `W4xxx` e `W5xxx` del
memo `docs/memos/copia-prodotto-angolo-14-12.md`.
Calcoli: `calcoli/Y1_calcoli.py` → `Y1_calcoli.out`; rifatti in `calcoli/Y1_calcoli.awk` → `Y1_calcoli_awk.out`
(altra strada: giorni invece di mesi, prezzo per vCPU-minuto invece che per vCPU-mese; stessi risultati).

## ID letti per intero (44 nuovi)

Y1001 bs-outage-jul2026, Y1002 bs-reliability (pagina di stato), Y1003 bs-storage-join, Y1006 devto-onelinechange
(airCloset), Y1007 depot-2025-recap, Y1008 sacra-depot (versione di oggi), Y1009 bs-finch, Y1010 srecon-beganovic
(Booking.com, PDF), Y1011 namespace-warp, Y1012 depot-seriesA, Y1013 gitlab-docker-autoscaler, Y1014 gitlab-fleeting,
Y1015 aws-codebuild-gitlab, Y1016 jetbrains-cicd-2025, Y1017 jetbrains-cicd-2026, Y1018 warpbuild-runners,
Y1020 runson-solo-founder, Y1021 runson-2130k, Y1022 gitlab-dedicated-hosted-blog, Y1023 gitlab-hosted-direction
(porta a "What's new" 19.6, come W4047), Y1024 gitlab-hosted-runners-docs, Y1025 bs-blog-index, Y1026 bs-ceph-sticky,
Y1027 rocketrunner-home, Y1028 bs-uswest-postmortem, Y1029 bs-mac-3weeks, Y1030 bs-careers, Y1031 bs-job-talking,
Y1032 gitlab-q4fy26-remarks (PDF), Y1033 gitlab-q4fy26-pr (PDF), Y1034 stackhero-gitlab-pricing,
Y1035 warpbuild-buildjet-shutdown, Y1036 runson-buildjet-shutdown, Y1037 gitlab-job-router, Y1038 gitlab-runner-controllers,
Y1039 techeu-namespace-seriesB, Y1041 seatgeek-ci-runner, Y1042 devto-selfhost-gitlab-runners, Y1044 actuated-faq,
Y1045 actuated-roadmap, Y1046 gitlab-issue-isolation (#578317), Y1047 gitlab-pir-small-amd64 (incidente aprile 2026),
Y1049 gitlab-runbook-ci-runners, Y1050 gitlab-jobs-api (letta la parte sull'elenco dei job e i campi della risposta; il
resto sono esempi JSON ripetuti).

**Totale: 44 nuove** + riuso di W4001, W4004, W4012, W4016, W4017, W4020, W4023, W4025, W4033, W4034, W4042, W4046, W4053,
W5001, W5002, W5005 (citate con le righe lette nel giro W).

**Bloccate (4):** Y1004 pagina di stato Blacksmith (404), Y1005 caso DFINITY di Namespace (404), Y1040 quasa.io
Namespace "ricavi 8 volte" (403), Y1048 forum GitLab "Job queue times" (solo menu). Scaricate e cancellate perché 404
o doppioni, senza leggerle: Blacksmith /about, prima URL del post Ceph, trascrizione AOL della call GitLab, roadmap FY26
hosted runners nel handbook GitLab, post RunsOn "true cost of self-hosted", Y1019 (identica a W5001).

---

## 1. Cosa vendiamo e a chi

Runner CI veloci (una microVM nuova per ogni job, cache calda nello stesso data center, cambio di una riga `tags:`)
su server noleggiati, a team che usano **GitLab CI** e oggi pagano minuti dei runner ospitati da GitLab o mantengono
runner propri. Ogni numero fuori da questa riga non è contato.

## 2. Punto 1 — il mercato paga

**Esito: passa per il prodotto originale; per l'angolo GitLab nessun ricavo dimostrato di nessuno.**

- Blacksmith: ARR "tens of millions", +17 volte da gennaio 2026, clienti oltre 1 M$/anno [W4012 r.54, W4020 r.48];
  50 M$ a luglio 2026 è stima di Sacra, non dell'azienda [W4001 r.80]. Ricavo medio implicito 5.000-10.000 $/anno per
  cliente (`Y1_calcoli.out` §4).
- RunsOn: un fondatore solo, "Bootstrapped and self-funded: no VC, just paying customers" [Y1020 r.108, r.165];
  2,13 milioni di job in un giorno a luglio 2026 [Y1021 r.42]. Ricavi non pubblicati.
- Depot: "thousands of teams" [Y1012 r.98], 100 milioni di build nel 2025 [Y1007 r.107]; ricavi non pubblicati.
- Namespace: 42 M$ di Series B, clienti tra cui SpaceXAI, Ramp, ElevenLabs, Vanta [Y1039 r.94, r.114]; ricavi non
  pubblicati (la pagina che parlava di "ricavi 8 volte" era bloccata, Y1040).
- GitLab: ricavi FY26 955 M$, 10.682 clienti con ARR ≥ 5.000 $ [Y1033 r.89]. **I ricavi dei minuti di compute non
  sono dichiarati**: ho letto per intero comunicato e discorso agli analisti, non c'è un numero [Y1032, Y1033].
- Nell'angolo GitLab (RocketRunner, Stackhero, Actuated) nessuna pagina letta dà ricavi o numero di clienti.

## 3. Punto 2 — il prodotto vero richiede mesi o anni

**Esito: passa. Il prodotto vero ha richiesto quasi 3 anni e ~40 persone; ma la prima versione che incassava è
arrivata in 13 mesi con 4 persone.** Le due cose sono vere insieme e vanno lette insieme.

Tempi e squadre (`Y1_calcoli.out` §1, rifatto in awk):

| Fatto | Mesi dalla fondazione | Persone | Fonte |
|---|---|---|---|
| Blacksmith fondata | gen 2024 (YC W24) | 3 fondatori | W4016 r.79, r.87 |
| Cache persistente ("sticky disk") in produzione | 10 (nov 2024) | — | Y1026 r.87 |
| 1 M$ di ARR | 13 (feb 2025) | 4 | W4016 r.78 |
| 3,5 M$ ARR, >700 clienti | 20 (set 2025) | 8 | W4016 r.78 |
| ~40 dipendenti, piano 75 a fine anno; 18 posizioni aperte oggi, tra cui "Head of Capacity" | 33 (ott 2026) | ~40 | W4012 r.55; Y1030 r.147, r.177 |
| Depot: dal lancio (lug 2022) ai runner GitHub Actions (entro ago 2024) | 25 | — | Y1008 r.73-74 |

Le cose difficili, dai blog di ingegneria (non dal marketing):
- **Storage/cache**: ogni giorno ~2,5 milioni di volumi per job, picchi di ~1.000 VM nuove al minuto, ~2 PB scritti al
  giorno e il 95% buttato [Y1003 r.51, r.67]. La cache su Ceph partita a nov 2024 è diventata cara: 1,3 milioni di
  cloni al giorno, arretrato di pulizia oltre 100 miliardi di oggetti, 59% dei byte occupati da storia inutile; hanno
  dovuto riscrivere il percorso delle scritture [Y1026 r.102, r.105, r.110]. La cache tenuta tra un job e l'altro dà
  10-30 volte sulle build Docker [Y1026 r.52].
- **Condividere senza fidarsi dei job**: "Sharing is the whole game, and the jobs don't trust each other": una voce di
  cache corrotta si propaga a migliaia di build [Y1003 r.76]. Osservare e filtrare la rete dei job senza toccare la
  VM: eBPF sul host, proxy DNS [Y1031].
- **Affidabilità**: 21/7/2026 il piano di controllo non prendeva i job per ~5,5 ore (Redis saturo, raffica di webhook
  di GitHub) [Y1001 r.41]; da maggio "re-architecting core subsystems across networking, storage, and job assignment"
  [Y1001 r.72]. 13/8/2026 un data center perde il raffreddamento: ~2.400 host giù, 62.300 job in coda, attese fino a
  3 ore in Germania [Y1028 r.48, r.53, r.59].
- **Il sistema esterno**: Depot ha dovuto costruire un suo piano di controllo perché GitHub non garantisce la consegna
  dei webhook [Y1007 r.127].
- **Le versioni semplici muoiono**: BuildJet ("runner GitHub, ma più economici") ha chiuso il 31/3/2026: "The gap we
  set out to fill has largely closed" [Y1036 r.52, Y1035 r.67]; prodotto "essentially unchanged for over 2.5 years"
  [Y1035 r.122]. RunsOn: "'hosted runners, but a bit cheaper' stopped being enough" [Y1036].
- **Anche chi lo fa in casa ci mette una squadra**: Booking.com (GitLab, ~3.000 sviluppatori, 10M+ job al mese, 70
  host) ha costruito runner con una microVM per job: 36% dei periodi CPU strozzati prima, −17% di compute dopo,
  +1,4 s per job, e "You now operate guest kernel + hypervisor, CPU placement, VM networking" [Y1010 r.32-38, r.222,
  r.528-542, r.638].

[deduzione] Il mestiere vero è la cache condivisa e l'affidabilità a scala, non far partire una VM. Blacksmith stessa
ha fatto i runner Mac in 3 settimane solo perché la piattaforma esisteva già (Windows: 3 mesi) [Y1029 r.52-54].

## 4. Punto 3 — il cliente non se lo fa in casa

**Esito: passa su GitHub; su GitLab non provato, con due controprove (le grandi aziende GitLab lette se lo fanno in
casa).**

Prove che si paga pur avendo i runner propri gratis:
- Blacksmith: 12.000+ aziende (oggi), 6.000 a marzo-agosto 2026 [W4023 r.44], mentre i runner self-hosted di GitHub
  restano gratis (la tassa da 0,002 $/min è rinviata [W4025 r.33]).
- Finch (50 sviluppatori) ha lasciato i runner self-hosted su Kubernetes: "paged multiple times during the night",
  job non presi e attese di 30 minuti; dichiarano −70% di costo CI (numero del venditore) [Y1009 r.37-57].
- airCloset (CTO): ha valutato i runner propri su AWS spot e li ha scartati per l'avvio di ogni istanza; è passato a
  Blacksmith e poi a Namespace [Y1006 r.87]. Warp: "old intern laptops" come runner, poi Namespace [Y1011].
- RunsOn: un fondatore solo, clienti paganti; ma è software che gira **nel cloud del cliente** [Y1021, Y1036].

Controprove sull'angolo GitLab:
- Booking.com (GitLab, 3.000 sviluppatori) e SeatGeek (GitLab, 600+ repository, ~80 host nei giorni feriali) si sono
  fatti i runner in casa [Y1010 r.32; Y1041 r.26-28].
- JetBrains 2026: il 72,8% degli sviluppatori ospita in proprio lo strumento CI principale [Y1017 r.87]. Attenzione:
  la domanda riguarda il server CI, non i runner [deduzione].
- RocketRunner e Stackhero vendono runner GitLab dedicati (vivi oggi [Y1027, Y1034]) ma senza numeri di clienti.

[deduzione] Su GitHub il "se lo fanno in casa" è smentito da 12.000 clienti. Su GitLab manca una prova uguale: non
esiste ancora un Blacksmith per GitLab da contare, quindi l'assenza di prova non è una prova contraria. Le due aziende
GitLab lette sono grandi (centinaia-migliaia di sviluppatori), cioè proprio il tipo che Blacksmith dice di servire
("teams of 500 engineers or more" [W4016 r.86]).

## 5. Punto 4 — l'angolo

**Esito: l'angolo esiste ed è servito male dal leader (GitLab); la spesa totale non è provata.**

**Chi è il cliente:** team su GitLab.com (o GitLab self-managed) con pipeline lunghe e picchi, che pagano minuti o
mantengono runner. GitLab CI è usato dal 32% delle organizzazioni (2° dopo GitHub Actions 47%) [Y1017 r.171-173];
10.682 clienti GitLab pagano ≥ 5.000 $/anno [Y1033 r.89]; il 70% dei ricavi GitLab viene da self-managed [Y1032 r.147].

**Prova che il leader lo serve male (pagine di GitLab):**
- Obiettivo dichiarato: il 90% dei job parte entro **120 secondi** [Y1024 r.167]. Cache dei runner ospitati: archivio
  in un bucket GCS, massimo 5 GB compressi [Y1024 r.143-148] (è il modello "scarica tutto e ricarica tutto" che
  Blacksmith descrive come lento [Y1026]).
- Incidente 20/4/2026: coda a ~24.000 job sulla taglia small, "at least the 5th firing" dello stesso allarme sulla
  stessa taglia; lo shard scala "past 16K machines" ed è ancora su docker-machine [Y1047 r.13, r.33, r.42].
- Runner ospitati gestiti per regione solo per i clienti **Dedicated** (add-on, prezzo non pubblico) [Y1022].
- I vendor veloci non servono GitLab: Blacksmith "limited to GitHub organizations" [W4004 r.104]; WarpBuild solo
  GitHub Actions [Y1018 r.16-17]; Depot runner su GitHub [Y1008]; Namespace ha annunciato GitLab "Early Access" il
  1/12/2025 [W5005 r.735-736], oggi la pagina GitLab porta alla home [W5001] e il menu prodotti nomina solo GitHub
  Actions, Bazel, Devbox [Y1011 r.24-28].

**Quanti sono e quanto spendono oggi:** non provato. GitLab non dichiara i ricavi da minuti [Y1032, Y1033]; i
progetti pubblici non pagano minuti (fattore 0.0, tabella "WIP") [Y1049]; i runner propri non consumano minuti
[W4033 r.626]. Tetto solo illustrativo [ipotesi su quota e spesa]: dall'1% al 10% dei 10.682 clienti GitLab che
spendono come un cliente medio Blacksmith (5-10 mila $/anno) = 0,5-10,7 M$/anno (`Y1_calcoli.out` §4). Il prezzo
GitLab per vCPU usata al 100% è ~24 volte il costo di un thread Hetzner AX102 (cambio BCE [W4053 r.15]) (`Y1_calcoli_awk.out` §3).

**Chi c'è già nell'angolo e cosa fa davvero:**
| Chi | Cosa fa | Fonte |
|---|---|---|
| RocketRunner | una VM dedicata per cliente, cache Docker persistente, 5 sedi UE+USA, da 0,020 $/ora, tetto 14,58 $/mese (2 vCPU) | Y1027 r.18, r.66-95 |
| Stackhero | una istanza dedicata, fino a 32 vCPU / 40 job insieme, 19-399 £/mese, monitoraggio 24/7, azienda UE | Y1034 r.139-230 |
| Actuated (OpenFaaS Ltd) | microVM Firecracker per job **sui server del cliente**, piano di controllo SaaS; GitLab self-managed "available" / tech preview | Y1044 r.232; Y1045 r.118, r.142 |
| AWS CodeBuild | runner GitLab ospitati da AWS, anche per GitLab self-managed, tutte le regioni CodeBuild | Y1015 r.28-40 |
| GitLab stesso | hosted (USA), Dedicated hosted runners; sta lavorando a microVM native ("without requiring any third-party tool") e a "suspend/resume" degli ambienti (esperimento 19.4) | Y1024; Y1022; Y1046 r.39; Y1013 r.586-603 |

**Il modo diverso (non il prezzo):** l'unione che nessuno nell'angolo offre oggi, secondo le pagine lette: flotta
condivisa che assorbe i picchi (niente coda) **più** microVM per job **più** cache calda a blocchi accanto ai job
(sticky disk), con cambio di una riga `tags:`. RocketRunner/Stackhero hanno la cache ma una macchina sola per cliente;
GitLab regge i picchi (con incidenti) ma con cache remota da 5 GB e partenza entro 120 s al 90%; Actuated ha le
microVM ma sui server del cliente. Che i clienti GitLab paghino per questa unione **non è provato**.
Tecnicamente si aggancia: un runner registrato per cliente/gruppo con i suoi tag, autoscaling con fleeting (plugin
ufficiali solo AWS/GCP/Azure, gli altri della comunità) [Y1014 r.74]; il job router (Ultimate, beta) e i runner
controller (esperimento) non servono per partire [Y1037 r.70-75, Y1038].

## 6. Prima versione vendibile

[stima, mia] **4-6 mesi, il fondatore + Claude**, una regione UE su Hetzner. Contenuto: runner manager per cliente
(token GitLab, tag), microVM Firecracker per job con immagine compatibile con quella di GitLab, cache Docker e
dipendenze su disco locale con un solo scrittore per chiave, misure di coda e durata per job, fatturazione. Base: la
versione semplice di Blacksmith incassava a 13 mesi con 4 persone [W4016 r.78]; RunsOn la regge un fondatore solo.

- **Server:** 4 AX102 (3 per i job, 1 per cache) = 1.036 €/mese + 516 € di attivazione, IVA esclusa; si pareggia il
  solo server al 5,41% d'uso al listino GitLab small (`Y1_calcoli.out` §5). Mancano banda, persone, riserva.
- **Rischi:**
  1. *Servizio 24/7 con codice di altri*: Blacksmith con ~40 persone ha avuto ~5,5 ore senza job e un data center
     spento per un giorno [Y1001, Y1028]; con una persona sola è il rischio più grande. RunsOn lo riduce facendo
     girare tutto nel cloud del cliente [Y1021], Actuated sui server del cliente [Y1044].
  2. *Hetzner*: RunsOn ha lasciato Hetzner perché "could not be trusted to boot quickly" e 10+ VM insieme davano
     quote e avvii falliti [Y1020 r.69, r.85]. Con microVM su server fissi il problema si sposta sulla capacità
     comprata [deduzione].
  3. *GitLab lo fa da sé*: issue #578317 (microVM native) e ambienti sospendibili [Y1046, Y1013].
  4. *La scala*: il vantaggio di costo di Blacksmith viene dall'uso alto della flotta condivisa [W4017]; all'inizio
     non c'è.
- **Modello "pilot a prezzo fisso, poi percentuale del risparmio":** si adatta a chi paga minuti GitLab (risparmio =
  bolletta minuti prima/dopo, misurabile; GitLab Orbit ora mostra tempo e spesa per tag runner [Y1023]). Per chi ha
  runner propri il risparmio è server + ore di persone: più difficile da verificare [deduzione]. Il valore principale
  (tempo degli sviluppatori in attesa) non è "risparmio in bolletta".

## 7. La prova più piccola che dà un numero vero (senza clienti)

1. **Prova A (0 €):** API pubblica di GitLab.com su qualche centinaio di progetti pubblici attivi: quota di job sui
   runner GitLab contro runner propri, durata e attesa in coda. Verificato: l'API dei job dà per ogni job
   `duration`, `queued_duration`, `tag_list` e `runner.is_shared` [Y1050 r.297, r.388, r.430-453].
2. **Prova B ridotta (76-199 € + IVA):** 1 Hetzner AX42 o AX102 a ore per una settimana [W4042 r.186-210;
   `Y1_calcoli.out` §6]; 3-5 progetti open source GitLab copiati: stessa pipeline sui runner GitLab (gratis per i
   progetti pubblici [Y1049]) e su microVM con cache locale. Numeri: minuti per pipeline, attesa in coda, minuti a
   cache calda contro fredda. Non misura i picchi multi-cliente (serve più di una macchina).

## 8. Cosa lo chiude / cosa non ho potuto verificare

**Cosa lo chiude (con dati, non opinioni):** (a) la prova A mostra che i progetti GitLab attivi girano quasi tutti
su runner propri e senza code; (b) la prova B non dà almeno ~2 volte sulla pipeline a cache calda; (c) Blacksmith o
Namespace aprono GitLab in pieno; (d) GitLab rilascia microVM e ambienti sospendibili sui runner ospitati.
Un concorrente (RocketRunner, Stackhero, Actuated, CodeBuild) da solo non chiude l'idea.

**Non verificato:** spesa totale dei team GitLab in minuti o runner (GitLab non la dichiara); numero di clienti di
RocketRunner, Stackhero, Actuated, Namespace, WarpBuild, RunsOn; se Namespace vende ancora GitLab; data e stato reale
di "Actuated for GitLab" (pagina con copyright 2023); il −70% di Finch e i tempi di airCloset/Warp sono numeri dei
clienti nelle pagine dei venditori o di un blog; la stima 4-6 mesi è mia. Cambi: BCE 11/12/2026, EUR/USD 1,0820 e EUR/GBP 0,83505 [W4053 r.15, r.19].
