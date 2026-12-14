# Un "Blacksmith uguale": come i runner CI piccoli hanno trovato i clienti, e se c'è margine (14/12/2026)

## Cosa ho verificato / cosa NON ho verificato

**Verificato:**
- Pagine nuove scaricate per intero con `docs/ricerca-idee/strumenti/prendi.py` e salvate in `docs/ricerca-idee/fonti/`
  (ID `CL001`-`CL028`; `CL009` e `CL013` bloccate, `CL011` non trovata, `CL021` scartata perché parlava d'altro).
  Compreso l'annuncio originale di chiusura di BuildJet [CL028] e il suo blog [CL027].
  Le frasi citate le ho rilette nei file, con le righe.
- Riusate fonti già lette nei memo del 14/12: `W4017` (economia di Blacksmith), `W4022` (prezzi GitHub), `AN025` e
  `BU015` (prezzi Ubicloud), `Y3009` (RunsOn), `W4053` (cambio).
- Calcoli: `docs/ricerca-idee/calcoli/CL_calcoli.py` (uscita `CL_calcoli.out`), rifatti in modo diverso (per vCPU-ora
  invece che per slot-minuto) in `CL_calcoli.awk` (uscita `CL_calcoli_awk.out`). I numeri coincidono.
- Metodo: gstack `office-hours` in modo memo (nessun cliente, nessuna prova); revisione con revisore esterno
  (sezione "Revisione").

**NON verificato:**
- I ricavi di Depot, Namespace, WarpBuild, Ubicloud, RunsOn: nessuno li pubblica. Depot ha detto "un po' più di
  1 milione di ARR" a voce in un podcast [CL005].
- Quanto è pieno in media il parco macchine di un nuovo arrivato con pochi clienti: nessuna fonte. È il numero che
  decide il margine (sezione 3).
- Perché BuildJet abbia chiuso oltre il motivo scritto nel suo annuncio [CL028 r.161]: quanti clienti e quanti ricavi
  avesse non è pubblico (cercato nel suo sito, blog e annuncio).
- Nessun cliente o azienda contattata (regola di Mirko).

**Cosa vendiamo e a chi (una riga):** runner per GitHub Actions ospitati su macchine noleggiate (Hetzner), pagati al
minuto, a team che oggi usano i runner di GitHub e li trovano lenti o cari. Ogni numero fuori da questa riga non conta.

## 1. Risposta breve

**Verdetto: la copia uguale, per noi, oggi: No.** Me ne prendo la responsabilità. Non è un "no" ai runner CI: è un
"no" alla copia **identica** (ospitata, su macchine noleggiate, venduta come "più veloce e più economica di GitHub"),
fatta da un fondatore solo, senza budget e senza contattare clienti. Tre motivi, con i dati:

1. **Il mercato regge più copie, ma non tutte: due sono morte nel 2026.** Sul punto generale di Mirko (stile Booking
   ed Expedia) i dati sono d'accordo: vivono insieme Blacksmith (10.000+ aziende [CL003 r.34]), Namespace (1.000+ aziende
   [CL023]), Depot, WarpBuild, Ubicloud, RunsOn, e ne nascono ancora (Luxor Agent Cloud, la pagina oggi servita da tenki.cloud, con 100 $ di
   crediti gratis [CL022 r.5, r.367]). Però la copia più simile a quella che faremmo noi, **BuildJet** ("Change 1 line, get 2x faster and
   cheaper builds" [CL017]), ha chiuso: annuncio il 6 febbraio 2026, stop il 31 marzo [CL028 r.26]. Motivo scritto da BuildJet:
   GitHub ha aggiunto "faster hardware, larger runner options, and native ARM runner support. The gap we set out
   to fill has largely closed" [CL028 r.161]. L'ultimo articolo prima della chiusura è del maggio 2023 [CL027]. Anche Cirrus CI ha chiuso [CL024 r.25]. E a gennaio 2026 GitHub ha tagliato i prezzi dei suoi
   runner fino al 39% [CL023 r.95]. Chi vive non vende "solo più economico": vende cache, Mac, Docker, sandbox per agenti.
2. **I primi clienti di chi ce l'ha fatta sono arrivati da canali che noi non abbiamo.** Blacksmith: i primi 200
   clienti "came from personal outbound to CTOs and platform engineers" [CL008 r.42], più Y Combinator (compagni di corso
   e il lancio ufficiale [CL002]). Il contatto diretto è vietato da Mirko e YC non l'abbiamo. Depot: due fondatori,
   prima Hacker News e contenuti tecnici, poi YC [CL004, CL005]. RunsOn (un fondatore solo): il primo utente era un
   suo cliente da freelance, OpenProject; il secondo, Alan, l'ha anche sponsorizzato [CL001 r.51-56, r.77-81].
3. **Il margine su macchine noleggiate c'è solo se le macchine sono piene, e un nuovo arrivato con pochi clienti
   difficilmente le riempie** (NON VERIFICATO: è una deduzione dalla frase di Blacksmith qui sotto, non una misura). Il
   prezzo-pavimento lo fa già **Ubicloud sulle stesse macchine Hetzner**: 0,002 $/min per 2 vCPU [AN025], la metà di
   Blacksmith e un terzo di GitHub. A quel prezzo una Hetzner AX102 va in pareggio solo se è usata al **20,3%**
   (`CL_calcoli.out` §1). Blacksmith stessa dice che con un cliente solo "We'd be bleeding money" e che il parco si
   riempie solo con molti clienti [W4017 r.64-65].

**Cosa invece funziona per un fondatore solo (provato):** il modello RunsOn. Nessuna macchina nostra: il software
lancia i runner nell'account AWS del cliente, che paga una licenza fissa da 300 a 3.600 € l'anno [CL026 r.45-72].
Un fondatore solo, senza investitori, "since 2023" [CL025], 1.200+ aziende [Y3009 r.250], 1,36 milioni di job in un
giorno [CL018]. Non è una copia uguale di Blacksmith, ed è stato già valutato nel memo
`confronto-blacksmith-proxmox-14-12.md` (vale poco per cliente: ~549 $ l'anno, `Y3_calcoli.out` §6). Attenzione:
RunsOn vende **licenze**, e la regola di Mirko è "niente licenze: pilot a prezzo fisso, poi percentuale del risparmio"
(`CLAUDE.md`, Vincoli). Copiarlo così com'è vuol dire cambiare quella regola: è una decisione di Mirko.

**Cosa NON dice questo verdetto:** non chiude i runner CI né l'idea attiva (agenti, `fenvixd`). Dice solo che la
copia identica, fatta oggi da noi in queste condizioni, non ha una strada provata per trovare clienti né un margine
sicuro. Le condizioni che lo farebbero cambiare sono nella sezione 6.

## 2. Come hanno trovato i clienti (fonti lette per intero)

| Azienda | Squadra e soldi | Primi clienti (come) | Tempi e numeri pubblici |
|---|---|---|---|
| **Blacksmith** | 3 fondatori, YC W24, 125 M$ raccolti [CL003 r.40]; all'inizio server noleggiati in Germania [CL008 r.40] | compagni di corso YC; lancio YC con "total strangers" che si iscrivono; un tweet di uno sviluppatore famoso [CL002 r.82-94]; **primi 200 da contatto diretto a CTO** [CL008 r.42] | idea fine 2023; "several customers" a fine YC (marzo 2024) [CL002 r.82]; ~700 a settembre 2025, 5.000 ad agosto 2026, 10.000+ a ottobre 2026 [CL003 r.34, r.103, r.151]; 1 M$ ARR a marzo 2025, ~50 M$ ad agosto 2026 [CL003 r.28, r.58] |
| **Depot** | 2 fondatori + 1 ingegnere fino a luglio 2025; 14,1 M$ raccolti [CL004] | progetto nato da un loro problema; lancio pubblico luglio 2022; Hacker News; primi clienti prima di YC (gennaio 2023) [CL004 r.73, CL005] | "un po' più di un milione di ARR" in tre persone (a voce, non verificabile) [CL005]; canale principale: articoli tecnici, "don't market to developers, educate developers" [CL005] |
| **RunsOn** | **1 fondatore, niente investitori** [CL001, CL025] | il cliente per cui lavorava da freelance (OpenProject); poi Alan; codice visibile; pagine di confronto "vs Blacksmith, vs WarpBuild..."; benchmark; strumenti gratis [CL001 r.51-81, r.182-200] | dal 2023 [CL025 r.125]; 1.200+ aziende [Y3009]; prezzo 0-3.600 € l'anno [CL026] |
| **Namespace** | fondatore ex Google, 65 M$ raccolti [CL023] | non trovato nelle pagine lette | 1.000+ aziende, ricavi ×8 in un anno (ottobre 2026) [CL023 r.73] |
| **WarpBuild** | YC [CL015] | lancio YC [CL015] | numeri non pubblici |
| **BuildJet** | — | — | attiva dal 2021 [CL027]; **chiusa** il 31/3/2026 [CL028]; prodotto "essentially unchanged for over 2.5 years" (lo dice un concorrente [CL006 r.122]; il blog di BuildJet non ha articoli tra maggio 2023 e la chiusura [CL027]) |

**Cosa si ripete:**
- Tutti partono da **un problema loro** (CI lenta al lavoro) e da **una rete loro** (YC, clienti da freelance,
  ex colleghi).
- Il prodotto si prova **cambiando una riga** e con minuti gratis: è lo stesso per tutti, quindi non distingue.
- Senza contatto diretto, i canali usati sono: Hacker News e Product Hunt, articoli tecnici, pagine di confronto,
  benchmark pubblici, strumenti gratis, codice aperto. Funzionano, ma sono **gli stessi per tutti i concorrenti** e
  servono mesi o anni (Depot: luglio 2022 → ~1 M$ ARR nel 2025 [CL004, CL005]).
- Un canale nuovo e gratis: **quando un concorrente chiude**. Alla chiusura di BuildJet, WarpBuild, RunsOn e Tenki
  hanno pubblicato subito pagine di migrazione [CL006, CL007, CL022]. Chi arriva quel giorno con la pagina pronta
  prende i clienti rimasti senza runner.

## 3. Margine con macchine noleggiate (`CL_calcoli.out`, rifatto in awk)

Macchina: Hetzner AX102, Ryzen 9 7950X3D, 32 thread, 128 GB, **259 € al mese**, 0,415 € l'ora, 129 € di attivazione
(pagina letta oggi [CL014]; Hetzner ha alzato i prezzi tre volte nel 2026 [CL012], ma il listino di oggi è questo).
16 posti da 2 vCPU e 8 GB. Cambio 1,0820 [W4053].

| Prezzo di vendita (2 vCPU) | Pareggio (uso medio) | Margine al 20% d'uso | al 35% |
|---|---|---|---|
| GitHub 0,006 $/min [W4022] | 6,8% | 66% | 81% |
| Blacksmith 0,004 $/min [CL003 r.95] | 10,1% | 49% | 71% |
| **Ubicloud premium 0,002 $/min** [AN025] (il prezzo che un cliente attento confronta) | **20,3%** | **−1%** | 42% |

Solo macchina: niente cache, banda, persone, macchine di riserva. Il margine vero è più basso.

**La differenza con Blacksmith:** Blacksmith all'inizio **noleggiava** anche lei ("we lease these machines for a
fixed period" [W4017 r.62]) e dichiara 35% di margine già al 10% d'uso [W4017 r.73]; noi, al listino Hetzner, **allo stesso
prezzo (0,004 $/min) e allo stesso 10% d'uso**, siamo a −1,4% (`CL_calcoli.out` §1): 36 punti in meno, quindi i suoi
macchinari noleggiati costavano meno del listino Hetzner. Quindi il noleggio da solo non è il problema: il problema è **riempire le macchine**. Il
cliente-esempio di Blacksmith vuole 2.500 vCPU al picco [W4017 r.55]: con macchine AX102 sono circa 78-79 macchine (Blacksmith dice "around 80" [W4017 r.64]),
circa 22.000 $ al mese fissi (`CL_calcoli.out` §5), che restano quasi vuote finché non arrivano altri clienti [W4017 r.63-65].
Noleggiare a ore aiuta poco: il pareggio contro Ubicloud sale al 23,4% (§2) e ogni macchina ha 129 € di attivazione.

NON VERIFICATO: che un nuovo arrivato resti sotto il 20% d'uso per mesi. È una deduzione dalla frase di Blacksmith,
non una misura.

## 4. Cosa può fare un fondatore solo, senza budget e senza contatti diretti

Ordinate dalla più provata alla meno provata:

1. **Il modello RunsOn (software nel cloud del cliente):** provato da un fondatore solo, senza macchine nostre e senza
   rischio sull'uso. Canali: codice aperto, confronti, benchmark, strumenti gratis [CL001]. Limite: vale poco per
   cliente e il posto è già preso su AWS (RunsOn, WarpBuild BYOC, Cirun).
2. **Contenuti tecnici e benchmark pubblici** (il canale di Depot e RunsOn): gratis, ma lenti (anni) e uguali per tutti.
3. **Pagine di migrazione pronte** per il giorno in cui un concorrente chiude (BuildJet, Cirrus). Gratis, ma dipende da
   eventi che non controlliamo.
4. **Un angolo che i grandi non servono** (GitLab, Azure DevOps, rete isolata): già studiato nei memo
   `copia-prodotto-angolo-14-12.md`, `confronto-blacksmith-proxmox-14-12.md`, `angolo-blacksmith-ubicloud-14-12.md`.
   Lì "trovarsi" è più facile perché c'è meno concorrenza da battere sulle ricerche.

## 5. La risposta a Booking ed Expedia

Sono d'accordo a metà. Sì: in un mercato che cresce più copie vivono insieme, e i runner CI lo provano (sezione 1).
No: in un mercato di copie conta chi si fa trovare (per Booking ed Expedia NON VERIFICATO: non ho letto fonti sulla
loro spesa). Nei runner succede lo stesso:
Blacksmith 125 M$, Namespace 65 M$, Depot 14 M$ [CL003, CL023, CL004]. BuildJet, che vendeva solo "più veloce e più economico", ha chiuso quando GitHub ha
chiuso il divario [CL028 r.161]; quanti soldi avesse non è pubblico. La copia uguale vince solo con la distribuzione, e la distribuzione noi oggi non l'abbiamo.

## 6. KILL/CONTINUE di questo verdetto

Il verdetto cambia se una di queste cose risulta vera con una fonte: (a) un runner ospitato su macchine noleggiate,
partito da un fondatore solo senza investitori e senza contatto diretto, che ha superato 100 clienti paganti; (b) un
fornitore che dà macchine a meno della metà del listino Hetzner (pareggio sotto il 10% contro Ubicloud). Da cercare
entro il 31/12/2026, se Mirko dice sì.

## Revisione

- Skill gstack: `office-hours` (modo memo) per il metodo, `plan-ceo-review` (HOLD SCOPE) sul memo. Dal CEO review:
  aggiunti l'avviso che RunsOn vende licenze (contro la regola di Mirko) e il paragrafo "Cosa NON dice questo
  verdetto".
- Revisore esterno (altra istanza di Claude, solo file e domanda): **1 giro**, come deciso da Mirko il 14/12 alle
  18:06 (un solo giro sul risultato finale). Ha controllato 25 citazioni (tutte giuste) e rieseguito i due calcoli
  (uscite identiche). Rilievi: 0 critici, 0 alti, 2 medi, 3 bassi. **Esito: PULITO.**
- Corretti tutti e 5: "un nuovo arrivato non le riempie" ora marcato NON VERIFICATO; tolta la frase senza fonte su
  BuildJet "senza soldi" e su Booking/Expedia; confronto con Blacksmith a parità di prezzo e d'uso (−1,4% contro
  35%); 78-79 macchine; riga r.151 per i 5.000 clienti. Le correzioni non sono ripassate da un revisore nuovo
  (un solo giro, decisione di Mirko).
