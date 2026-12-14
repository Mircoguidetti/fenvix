# Confronto: Blacksmith per GitLab contro "DRS/ScaleOps" per chi passa da VMware a Proxmox (14/12/2026)

## Cosa ha verificato / cosa NON ha verificato

**Verificato:**
- 3 ricercatori (istanze di Claude) con le regole di `docs/ricerca-idee/istruzioni-giroY.md` e
  `istruzioni-ricercatori.md`. Schede: `docs/ricerca-idee/temi/Y1-blacksmith-gitlab.md` (44 pagine nuove lette
  intere), `Y2-drs-proxmox.md` (38 intere, 3 in parte), `Y3-blacksmith-angolo-github.md` (35 intere). Tutte le pagine
  sono salvate in `docs/ricerca-idee/fonti/` (ID `Y1xxx`, `Y2xxx`, `Y3xxx`). Dopo il giro 1 del revisore ho scaricato io `Y4001`-`Y4005` (Turbonomic e DRS); letta per le parti citate `Y4005` (recensioni PeerSpot, r.100-160 e r.430-480); `Y4001` e `Y4002` sono la stessa pagina IBM (reindirizzata), non citate.
- Le frasi su cui poggia il verdetto le ho rilette io nelle fonti: W1023 r.67-84, Y2021 r.1498-1504 e r.1574-1582,
  O1005 r.744, Y2046 r.157-161 e r.1051, Y2051 r.127 e r.137, Y2004 r.58-64, Y1024 r.167, Y1032 r.147, Y3009
  r.210-217, W4009 r.56.
- Calcoli: `docs/ricerca-idee/calcoli/Y1_calcoli.*`, `Y2_valore_mercato.*`, `Y3_calcoli.*`, `Y_confronto.*`, ognuno
  in Python e rifatto in awk con le uscite `.out`; i numeri coincidono.
- Metodo scelto con gstack `office-hours` (registro in `istruzioni-giroY.md`).

**NON verificato (cercato, non trovato):**
- Quanto spendono in totale i team GitLab in minuti di runner: GitLab non lo dichiara (letti per intero comunicato e
  discorso agli analisti [Y1032, Y1033]).
- Quante aziende Proxmox hanno cluster da 20 host o più: nessuna fonte trovata.
- Se qualcuno incassa oggi per il bilanciamento su Proxmox: ProxLB "never generated any income" [Y2004 r.60-63],
  PegaProx 19.732 $ di donazioni in tutto [Y2019]; ProxCenter vende un'edizione Enterprise con DRS a prezzo "Custom" e cita "Partners and customers who run ProxCenter every day" [Y2028 r.113, r.190-206], senza numeri di clienti paganti né ricavi.
- La percentuale di host liberabili (10-33%) è un'ipotesi: Y2045 è un caso solo e misura −33% di CPU e RAM usate, non host [Y2045 r.33]; il 10% non ha fonte; Y2046 riporta risparmi sugli host anche maggiori [Y2046 r.450-477]. Non misurata su Proxmox.
- I tempi della prima versione sono stime dei ricercatori e mie [stima].
- Nessun cliente contattato (escluso). Nessuna prova pratica fatta.

**Cosa vendiamo e a chi (una riga), per ciascun candidato:**
- **A:** runner CI veloci (microVM per job, cache calda accanto) a team su GitLab; variante: lo stesso software sui
  server del cliente, per aziende su GitHub che non possono mandare il codice fuori.
- **B:** software che bilancia il carico e gestisce la memoria (overcommit sicuro, quanti host servono davvero) nei
  cluster Proxmox di aziende con decine-centinaia di host uscite da VMware; pagato sugli host non comprati.

## 1. Risposta breve

**Scelgo B, di misura: "DRS/ScaleOps" per chi passa da VMware a Proxmox.** Deciso da Claude, da rivedere.

**Attenzione:** B è fuori dall'idea attiva (agenti, `fenvixd`). Cambiare idea è una decisione di Mirko, non mia
(CLAUDE.md, "Autorizzazione" punto 3). Questo memo dice quale dei due candidati è più forte; non lo avvia.

**Perché B passa adesso, se nel memo `copia-prodotto-angolo-14-12.md` la coppia 4 "Turbonomic + Proxmox" era
scartata** (r.46, r.93: "Proxmox 9.2 dà gratis il bilanciamento"): (1) la regola è cambiata: il filtro "si copia in
poche settimane" è sostituito dalla regola a 4 punti di Mirko; (2) il prodotto non è il bilanciamento, che Proxmox dà
gratis, ma la memoria e il numero di host su tutto il cluster. Proxmox fa già l'overcommit **sul singolo host** (KSM e
ballooning: "KSM and Auto-Ballooning enables sophisticated and economic configurations for physical RAM utilization"
[J1006 r.49]). Quello che non fa, e non ha nel programma letto [Y2021 r.1574-1582; O1005 r.740-750], è coordinare
l'overcommit con il bilanciamento su tutto il cluster e calcolare quanti host servono davvero.

Tutti e due passano i punti 1-3 **sul prodotto originale**. La differenza sta nell'angolo:
- **A, angolo GitLab:** il buco nel leader c'è. Il 70% dei ricavi di GitLab viene da clienti che si installano
  GitLab in casa [Y1032 r.147] e i runner ospitati da GitLab sono solo per GitLab.com e Dedicated [Y1024 r.75-76]:
  quei clienti partono senza runner ("A self-managed GitLab ships with no runners" [Y1027 r.25]). È un angolo servito
  male dal leader, e un servizio ospitato li può raggiungere: RocketRunner lo vende già "on GitLab.com or your own
  self-hosted instance" [Y1027 r.18], AWS CodeBuild anche per GitLab self-managed [Y1015 r.25-29]. I punti deboli
  provati sono altri: le due grandi aziende GitLab trovate i runner se li sono fatti in casa (Booking, SeatGeek
  [Y1010, Y1041]), la spesa totale non è provata, e nell'angolo ci sono già concorrenti (RocketRunner, Stackhero,
  CodeBuild). (Correzione del giro 5: la versione precedente diceva "pubblico sbagliato"; le fonti non lo reggono.)
- **A, angolo dentro GitHub** (il "ferro del cliente": GHES, rete isolata, cloud non AWS): il buco di Blacksmith è
  provato ("on our own bare-metal hardware" [W4009 r.56]) e i clienti si contano (RunsOn, 1.200+ aziende lo usano [Y3009 r.250]; quante paghino non è dichiarato, le licenze personali e non profit sono gratis [Y3013 r.89]). Ma vale poco per cliente: circa 549 $ l'anno, 9-18 volte meno di Blacksmith, perché i server li
  paga il cliente e a noi resta la licenza (`Y3_calcoli.out` §6).
- **B:** il leader (Turbonomic) incassa da qualche centinaio di migliaia a oltre 1 M$ l'anno per cliente [Y2046
  r.157-161] e **non supporta Proxmox** ("RHV and KVM are not being considered" [W1023 r.84], agosto 2024; da giugno 2025 supporta OpenShift Virtualization, che usa KVM [W1023 r.75-77; W1024 r.227]; elenco attuale: vCenter, Nutanix AHV, Hyper-V, OpenShift Virtualization [W3042 r.49], Proxmox assente). Chi lascia VMware per OpenShift o Nutanix trova Turbonomic già pronto; chi va su Proxmox no. Proxmox
  stesso bilancia solo le VM in alta disponibilità, una alla volta [Y2021 r.1501-1502]; fa l'overcommit di memoria
  solo host per host (KSM, ballooning [J1006 r.49]) e non calcola quanti host servono. Un cliente da 50 host
  varrebbe 7.500-24.750 $ l'anno [ipotesi: 10-33% di host liberabili, 25% del risparmio]: da 1,8 a 45 volte i
  riferimenti più vicini dell'angolo GitHub (`Y_confronto.out`, sezione 3).

**Il punto debole di B, detto chiaro:** su Proxmox oggi nessuno paga per questo (punto 3 non provato nell'angolo), e
Proxmox ha in programma di bilanciare anche le VM fuori dall'alta disponibilità [O1005 r.744]. La memoria nel programma
c'è, ma per altro: modifica in blocco di memoria e balloon, viste dei maggiori consumatori, avvisi sulle configurazioni
in "oversubscription" [O1005 r.757, r.769, r.789]; dalla 9.3 il bilanciatore conta la memoria reale usata dagli host
[O1005 r.1242]. Non ci sono l'overcommit coordinato con il bilanciamento su tutto il cluster né il calcolo di quanti
host servono. La prima prova serve proprio a dire se quella parte vale
abbastanza (sezione 5).

## 2. I quattro punti, uno accanto all'altro

| Punto | A: Blacksmith per GitLab (e dentro GitHub) | B: DRS/ScaleOps per Proxmox |
|---|---|---|
| 1. Il mercato paga | **Sì** per Blacksmith: "tens of millions" di ARR [W4012 r.54], 12.000+ team che la usano ("Trusted by 12,000+ world-class teams" [W4002 r.39]; "more than 10,000 companies now use its platform" [W4012 r.52]); quanti paghino non è dichiarato (3.000 minuti gratis al mese [W4002 r.181]). Nell'angolo GitLab nessun ricavo dimostrato (GitLab non dichiara i minuti [Y1032, Y1033]); nell'angolo GitHub RunsOn ~0,36-0,61 M€ l'anno, stima dal listino [Y3013; `Y3_calcoli.out` §1] | **Sì** per il prodotto originale: Turbonomic comprata da IBM per 1,5-2 G$ [W1018 r.306], 135 $ per VM l'anno [Y2046 r.1051], clienti da centinaia di migliaia a oltre 1 M$ l'anno [Y2046 r.157-161]; DRS nel 2006 si vendeva anche a parte a 2.000 $ per server [Y2051 r.137]. Su Proxmox nessun ricavo dimostrato: ProxLB e PegaProx gratis [Y2004, Y2019]; ProxCenter vende un'edizione Enterprise con "DRS - Automatic load balancing" a prezzo "Custom" [Y2028 r.190-206], incassi non pubblici |
| 2. Richiede mesi o anni | **Sì**: Blacksmith 33 mesi e ~40 persone, cache Ceph riscritta, 5,5 ore senza job, un data center spento [Y1026, Y1001, Y1028]. BuildJet, la versione "solo più economica", ha chiuso [Y1036]. Ma la prima versione che incassava è arrivata in 13 mesi con 4 persone [W4016 r.78] | **Sì**: DRS circa tre anni di prove [Y2051 r.127]; Turbonomic dal 2009 al 2021 [Y2023]; Proxmox ci ha messo almeno 4 anni (aprile 2022 "built-in load balancing is already being worked on" [Y2015 r.40, r.104]; 9.2 a maggio 2026 [W1025 r.78-81]) per un bilanciatore ancora solo per le VM in alta disponibilità [Y2021 r.1501-1502]. La versione base gratis esiste già (ProxLB, PegaProx): non va proposta |
| 3. Il cliente non se lo fa in casa | **Sì su GitHub** (12.000+ team la usano [W4002 r.39], quanti paghino non è dichiarato; i clienti oltre 1 M$ l'anno [W4012 r.54] pagano, pur avendo i runner propri gratis; Finch li ha lasciati [Y1009 r.53-57], airCloset li ha valutati su AWS spot e scartati [Y1006 r.86-87]). **Su GitLab no prova, due controprove** (Booking, SeatGeek [Y1010, Y1041]) | **Sì su VMware**: clienti VMware comprano Turbonomic pur avendo DRS: "We started using Turbonomic as a replacement for VMware DRS" (assicurazione, 10.001+ dipendenti), "VMware's DRS didn't seem to balance our clusters very evenly", "DRS - Built-in tool didn't provide adequate migrations" [Y4005 r.123, r.140, r.442, r.446; recensioni di utenti su PeerSpot, non verificabili una per una]. Caso Denver (40 host, −33% di CPU e RAM usate [Y2045 r.13, r.33]): l'hypervisor non è nominato. **Su Proxmox non provato**: chi vuole bilanciare usa il gratis. Prova solo indiretta: 60.000 aziende pagano il supporto Proxmox per un software gratis [O2072 r.219] |
| 4. Angolo servito male, modo diverso | GitLab: obiettivo 90% dei job partiti entro 120 s [Y1024 r.167], cache remota da 5 GB, coda a 24.000 job ad aprile 2026 [Y1047]; ma il 70% dei ricavi è self-managed [Y1032 r.147]. GitHub: Blacksmith solo sulle sue macchine [W4009 r.56], RunsOn solo AWS e non senza internet [Y3009 r.211-217]; valore dell'angolo non provato, riferimenti 549-4.200 $ per cliente (sezione 3) | Turbonomic non fa Proxmox (fa vCenter, Nutanix AHV, Hyper-V, OpenShift Virtualization [W3042 r.49]; KVM generico "not being considered" [W1023 r.84]); Proxmox bilancia solo VM in HA, in sequenza, carico = media di CPU e RAM [Y2021 r.1501-1502, r.1580]; overcommit solo host per host (KSM, ballooning [J1006 r.49]), non coordinato con il bilanciamento; nessun calcolo degli host. Modo diverso: rapporto in sola lettura "quanti host e quanta RAM puoi liberare", poi automazione su tutte le VM con memoria e bilanciamento insieme; si paga sugli host non comprati |

## 3. Perché B e non A (non è una scelta di prezzo)

1. **Soldi per cliente** (è quanto incassiamo noi, non lo sconto che diamo al cliente: il motivo per cui il cliente ci
   sceglie resta il modo diverso del punto 4). B: 7.500-24.750 $ l'anno per un cliente da 50 host [ipotesi]; per 1 M$
   l'anno bastano 40-133 clienti. A dentro GitHub: per l'angolo vero (GHES, rete isolata, non AWS) **non c'è un valore
   provato**. I riferimenti più vicini sono 549 $ (licenza media RunsOn, ma i suoi clienti sono solo su AWS, quindi
   fuori dall'angolo [Y3009 r.211-217]), 2.340 $ (30% del risparmio di un team, stesso modello di B [Y3 §7]) e 4.200 $ (livello Enterprise di RunsOn, "3,600€ / $4,200 per year" [Y3013 r.78]). Con un cliente da 50 host B vale da 1,8 a 45 volte questi numeri. Con un cluster da 20 host (3.000-9.900 $) va da
   0,7 a 18 volte: contro il livello Enterprise di RunsOn (un cliente grande, oltre 500.000 avvii al mese [Y3013]) B
   piccolo può valere **meno** di A. Il vantaggio di B regge quindi per clienti da qualche decina di host in su. Servono 238-1.821
   clienti A per 1 M$. A su GitLab: 5.000-10.000 $ solo se i clienti GitLab spendessero come la media di Blacksmith,
   cosa non provata (`Y_confronto.out`, rifatto in `Y_confronto_awk.out`).
2. **Il modello di pagamento del progetto.** "Pilot a prezzo fisso, poi percentuale del risparmio" si legge
   direttamente in B (host e RAM non comprati). In A il valore principale è il tempo degli sviluppatori, che non è un
   risparmio in bolletta [Y1 §6].
3. **Cosa serve per partire.** A ospitato è un servizio acceso 24 ore su 24 che esegue codice di altri, con una flotta
   di server da pagare (4 server Hetzner: 1.036 €/mese più 516 € di attivazione [`Y1_calcoli.out` §5]); Blacksmith con
   40 persone ha avuto incidenti di ore [Y1001, Y1028]. B è software installato dal cliente, e la prima prova costa 0 €.
4. **Quello che sappiamo già.** Il progetto ha già lavorato su memoria e overcommit in KVM/Proxmox (schede J1, O1, P1,
   R2 in `docs/ricerca-idee/registro.md`): primi clienti probabili, misure del kernel, costi di un cluster di prova.

**Cosa direbbe il contrario:** A ha il punto 3 più forte (12.000+ team la usano e clienti oltre 1 M$ l'anno pagano, pur avendo i runner propri gratis; RunsOn è usato da 1.200+ aziende [Y3009 r.250]); B ha il punto 3 non
provato nell'angolo. In più, Granulate (ottimizzazione delle risorse fuori da Kubernetes) è stata chiusa da Intel dopo
aver cercato un compratore senza trovarlo [W1012 r.71-75]: è un segnale contrario per chi vende ottimizzazione fuori da
Kubernetes, e la fonte non dice perché. Scelgo B **di misura**: in A l'angolo dentro GitHub vale poco per cliente (riferimenti 549-4.200 $), e per
l'angolo GitLab la spesa non è provata e ci sono controprove (Booking, SeatGeek); B ha un valore per cliente più alto
da qualche decina di host in su [ipotesi], si adatta al modello di pagamento del progetto, non richiede una flotta
accesa 24 ore su 24 e ha una prima prova a 0 €. Nessuno dei due ha il punto 3 provato nel proprio angolo. Se la prova di B (sezione 5) dà pochi host liberabili, il secondo candidato resta
A dentro GitHub sul ferro del cliente.

## 4. Prima versione vendibile [stima]

| | A (GitLab ospitato / GitHub sul ferro del cliente) | B (Proxmox) |
|---|---|---|
| Mesi | 4-6 / 5-8 [Y1 §6, Y3 §7] | 6-9 per sola lettura + automazione su un cluster pilota; 12-18 per cluster da centinaia di host [Y2 §6] |
| Persone | fondatore + Claude | fondatore + Claude |
| Server | flotta propria da ~1.036 €/mese / solo test | solo test: cluster annidato a noleggio, 40-185 $ a settimana [registro P1] |
| Rischio più grande | servizio 24/7 con codice di altri / vendita lenta a banche ed enti | migrazioni live nella produzione del cliente (fiducia); Proxmox che chiude il buco gratis |

## 5. La prova più piccola che dà un numero vero (B, senza clienti)

**Prova B0 (0 €):** simulatore di Proxmox (`pve-ha-simulator`, gira senza cluster [Y2021, sezione "HA Simulator"])
più tracce di carico pubbliche di VM. Si misura quanti host servono con il bilanciatore di Proxmox 9.3 e quanti con un
bilanciatore che usa la RAM vera e l'overcommit. Numero che esce: percentuale di host liberabili. Il confronto si fa contro due cose, non una: il bilanciatore di Proxmox 9.3 (che conta già la memoria reale
degli host [O1005 r.1242], quindi il guadagno non va attribuito al solo "usare la RAM vera") e un semplice "riempi gli host" (bin packing) senza overcommit, così il guadagno non viene da un confronto
debole. Si conta anche la memoria negata alle VM (pagine mancate, OOM), non solo gli host: l'overcommit può far male
[Y2034 r.46-55]. Regole di confronto scritte prima di guardare i numeri.
Le tracce pubbliche adatte non sono ancora state cercate: è la prima cosa da fare.

**Prova B1 (40-185 $ a settimana, serve il sì per la spesa):** cluster di 3-5 nodi annidati su un server a noleggio,
stesse VM e stesso carico, host necessari a parità di prestazioni.

**KILL/CONTINUE (proposta, le soglie le decide Mirko):** si continua se la prova B0 mostra almeno il 10% di host
liberabili in più rispetto al bilanciatore di Proxmox 9.3 (sotto, a noi resterebbero meno di 150 $ per host l'anno
[Y2 §6]).

## 6. Cosa lo chiude

- B0/B1 mostrano meno del 10% di host liberabili rispetto al bilanciatore di Proxmox.
- Proxmox rilascia gratis bilanciamento di tutte le VM **e** overcommit gestito prima di noi (oggi solo il primo è in
  programma [O1005 r.744]).
- Le aziende Proxmox medio-grandi non accettano software di terzi che sposta VM in produzione.
Un concorrente gratis da solo non chiude l'idea: su VMware si compra Turbonomic pur avendo DRS [Y4005 r.123, r.442].

## Revisione

- Metodo: gstack `office-hours` (registro in `docs/ricerca-idee/istruzioni-giroY.md`).
- Memo: gstack `plan-ceo-review`, modo HOLD SCOPE, profondità solo strategia (registro in
  `docs/ricerca-idee/temi/Y-revisione-ceo.md`). Rilievi propri: 1 alto (cambiare idea è decisione di Mirko), 2 medi
  (perché B passa ora; confronto debole in B0), 2 bassi (memoria negata; punto 3 indiretto e Granulate). Corretti.
- Revisore esterno (istanza nuova di Claude, solo file e domanda; Codex non è installato):
  - giro 1: 0 critici, 3 alti, 1 medio, 0 bassi; **non pulito**. Alti: (1) "si compra Turbonomic pur avendo DRS"
    senza fonte: difeso con una fonte nuova (Y4005, recensioni PeerSpot di clienti VMware passati da DRS a
    Turbonomic); (2) "Proxmox non gestisce l'overcommit" smentito da J1006 (KSM e ballooning): corretto, il buco è
    l'overcommit coordinato sul cluster e il calcolo degli host; (3) "14-45 volte" confrontava una licenza di clienti
    fuori dall'angolo con una quota di risparmio: corretto con tre riferimenti, 1,9-45 volte. Medio: "12.000 aziende
    pagano" non provato (le usano; 3.000 minuti gratis): corretto. Le correzioni vanno al giro 2.
  - giro 2: 0 critici, 0 alti, 2 medi, 2 bassi; **pulito**. Medi: (1) "Turbonomic non supporta KVM" troppo largo
    (supporta OpenShift Virtualization, che usa KVM): corretto in "non supporta Proxmox", con l'elenco attuale;
    (2) "RunsOn, 1.200+ aziende pagano" non provato (le usano; licenze gratuite): corretto. Bassi: livello Enterprise
    RunsOn in dollari dalla fonte (4.200 $, rapporto minimo 1,8 invece di 1,9; 238 clienti invece di 257): corretto
    nei calcoli; "su Proxmox nessuno incassa" scritto come fatto (ProxCenter vende un DRS a pagamento, incassi
    ignoti): corretto; attribuzione del 10-33%: precisata. Le correzioni vanno al giro 3.
  - giro 3: 0 critici, 0 alti, 1 medio, 1 basso; **pulito**. Medio: airCloset non aveva runner propri, li aveva solo
    valutati [Y1006 r.47-49, r.86-87]: corretto. Basso: per il bilanciatore Proxmox "circa 3 anni" erano almeno 4
    [Y2015 r.40; W1025 r.78-81]: corretto. Le correzioni vanno al giro 4.
  - giro 4: 0 critici, 0 alti, 1 medio, 1 basso; **pulito**. Medio: il "caso peggiore per B" usava sempre 50 host;
    con 20 host B può valere meno del livello Enterprise di RunsOn (0,7 volte): aggiunto il caso al calcolo e scritto.
    Basso: "la memoria non è nel programma" troppo largo (il programma ha voci sulla memoria, e la 9.3 conta la memoria
    reale degli host [O1005 r.757-789, r.1242]): ristretto e aggiunto alla prova B0. Le correzioni vanno al giro 5.
  - giro 5: 0 critici, 1 alto, 0 medi, 1 basso; **non pulito**. Alto: "GitLab ha il pubblico sbagliato" non regge
    (RocketRunner e CodeBuild servono già GitLab self-managed [Y1027 r.18, r.25; Y1015 r.25-29]; i runner ospitati solo
    per GitLab.com sono un angolo servito male, non un motivo per scartarlo): corretto, il verdetto è ora "B di misura".
    Basso: "prima versione che incassava a 13 mesi" era 1 M$ di ARR a 13 mesi [W4016 r.77-78]: corretto.
  - **Esito dell'ultimo giro: non pulito.** Dopo 5 giri mi fermo, come da CLAUDE.md: le correzioni del giro 5 sono
    scritte ma **non rilette da un revisore**. Un sesto giro parte solo con il sì di Mirko.
