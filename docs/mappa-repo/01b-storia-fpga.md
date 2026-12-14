# Storia del prodotto "simulazione di chip su FPGA" (RTL su FPGA)

Fonti: repository `/home/claude/fenvix`, ramo `claude/agenti` (tutti i file), più `git log --all` e, in sola lettura
con `git show`, il ramo remoto `origin/claude/project-thread-mg53jk` (unico altro ramo che contiene file RTL/FPGA).
Citazioni nel formato `percorso:riga`. Per il ramo remoto: `mg53jk:percorso:riga`.

## 0. Come ho cercato (e cosa NON c'è)

- `grep -ril` su fpga, verilator, manticore, parendi, wafersim, verifire, firesim, palladium, zebu, cerebras,
  systemverilog, `\bRTL\b`, emulazione, "simulazione chip", risc-v, olix, EDA, progettazione chip, in tutto il working
  tree, compresi `docs/ricerca-idee/temi`, `fonti`, `registro.md`, `istruzioni-giro*.md`, `docs/memos`, `docs/mercato`.
- Risultato: i termini specifici (verilator, manticore, parendi, wafersim, verifire, firesim, palladium, zebu)
  compaiono **solo** nei file RTL del 14/12 (`docs/memos/rtl-fpga-*`, `docs/rtl-fpga/*`, `lab/rtl-fpga/*`). "FPGA" e
  "RTL" compaiono anche in circa 60 file di fonti, ma sempre fuori tema (menu del sito AMD "Adaptive SoCs, FPGAs",
  controller FPGA nel kernel, prove DRAM con piattaforme FPGA, "RTL text" = testo da destra a sinistra nei changelog,
  CSS `direction:rtl`, il dominio rtl.nl). Una startup YC di "RTL design flow" compare in
  `docs/ricerca-idee/fonti/H044-yc-s2025.txt` (elenco grezzo YC, mai usato in un memo).
- `docs/ricerca-idee/registro.md` (175 righe): **nessuna voce** su RTL, FPGA o simulazione di chip.
- `docs/ricerca-idee/temi/*`: **nessuna scheda** su RTL/FPGA.
- Unica menzione vicina ma diversa: `docs/memos/angolo-servito-male-gpu-14-12.md:275` parla di runner CI RISC-V
  ("RISE lo dà gratis ai progetti open source ... nessuno paga, fuori"): è CI per software RISC-V, non simulazione RTL.
- La revisione CEO lo conferma: "Nel repo: niente su RTL o FPGA (`grep -ril "fpga\|verilator\|manticore" docs` trova
  solo file di fonti non correlati)" (`docs/memos/rtl-fpga-verifica-14-12-revisione-ceo.md:21-22`).
- Commit (`git log --all | grep -iE 'fpga|rtl|chip|...'`): 6 commit, tutti del 14/12/2026 (sezione 1).
- **Non c'è nel repo**: chi ha proposto l'idea per primo e con quali parole (né un messaggio di Mirco né un memo di
  scelta); il messaggio del coordinatore che la lancia; una voce di registro. Le decisioni di Mirco sono "riferite dal
  coordinatore" nei file.

## 1. Cronologia

| Data e ora (UTC, commit) | Cosa | Dove |
|---|---|---|
| 12/12/2026 | Nessuna idea RTL. Nascono le regole di Mirco che poi motivano la scelta: modello "stile Olix" e "I concorrenti sono un buon segno" | `docs/handoff.md:27-30`, `:132-133` |
| 13/12/2026 | Nessuna idea RTL. Idea attiva: agenti AI (`fenvixd`), tabella di marcia con ScaleOps | `CLAUDE.md:18-19`, `docs/memos/tabella-di-marcia.md:17-19` |
| 14/12 fino alle 17:26 | Molte ricerche su altre idee (giri 15-16, Z, Blacksmith, Java, RAM); nessuna su RTL | `docs/ricerca-idee/registro.md:154-175` |
| **14/12 18:01** (d48eb76) | **Prima comparsa.** "Simulazione chip su FPGA: fase 1 verifica, conti e revisione": memo di verifica, revisione CEO con 5 giri di revisore esterno, 22 file in `lab/rtl-fpga/` | `docs/memos/rtl-fpga-verifica-14-12.md`, `...-revisione-ceo.md` |
| 14/12 18:12 (0785c31) | Piano di costruzione in 6 fasi, revisione (office-hours, plan-ceo-review, plan-eng-review), passaggio di consegne "per un progetto nuovo" | `docs/rtl-fpga/PIANO.md`, `PIANO-revisione.md`, `HANDOFF.md` |
| 14/12 18:43 (c281884) | "Piano RTL su FPGA: regola di Mirko, prima tutto gratis" | commit; `docs/rtl-fpga/PIANO.md:15-20` |
| 14/12 18:47 (a52a87f) | "fase 1 a 0 euro, totali allineati, revisione pulita" | commit; `PIANO-revisione.md:99-107` |
| 14/12 21:38 (efa8baa, solo ramo `project-thread-mg53jk`, altra sessione) | "dove vanno i mesi e i soldi" | `mg53jk:docs/rtl-fpga/MESI-E-SOLDI.md` |
| 14/12 21:51 (0d798ea, stesso ramo) | prezzi dal listino ufficiale AWS; "le 8 FPGA si parlano direttamente? No" | `mg53jk:docs/rtl-fpga/VERIFICHE-PIANO.md` |

Tutto il lavoro RTL è nato e si è fermato in circa 4 ore il 14/12 (18:01-21:51). Nessun codice compilato, nessuna
spesa, nessun cliente sentito.

## 2. Da dove viene e perché è stata scelta

- **Da un articolo.** "OGGI: idea da un articolo (WaferSim)" (`docs/memos/rtl-fpga-verifica-14-12-revisione-ceo.md:27-29`).
  WaferSim è "articolo dell'8/12/2026", Toronto, registri su 850.000 core Cerebras WSE-2, e "tutti i risultati vengono
  dal simulatore del WSE-2, non da hardware vero" (`docs/memos/rtl-fpga-verifica-14-12.md:57`).
- **Stile Olix.** "Il metodo ("stile Olix", come dice Mirko): invece di simulare il chip un pezzo dopo l'altro su una
  CPU, lo si divide su centinaia o migliaia di piccoli processori che lavorano insieme, dentro FPGA affittate su AWS
  (istanze F2)" (`docs/rtl-fpga/HANDOFF.md:31-32`). Olix nel glossario: "un mercato già validato, attaccato in un modo
  diverso da quello dei grandi, come Olix rispetto a Nvidia" (`docs/handoff.md:27-29`).
- **Scelta di Mirko.** Nella revisione del piano: "Raccomandazione: A, perché è l'idea scelta da Mirko e la fase 2 la
  mette alla prova gratis" (`docs/rtl-fpga/PIANO-revisione.md:44`).
- **Concorrenti = buon segno.** "Il servizio ha già concorrenti che lo vendono: VeriFire ... Per la regola di Mirko è
  un buon segno" (`docs/memos/rtl-fpga-verifica-14-12.md:27-28`), regola nata il 12/12: "I concorrenti sono un buon
  segno. Vuole un mercato già validato" (`docs/handoff.md:132`).
- **Il problema.** "le startup di chip aspettano giorni per le simulazioni con Verilator e non comprano emulatori da
  milioni" (`...-revisione-ceo.md:17-18`).
- **Cosa vendiamo e a chi.** "un servizio cloud che fa girare più veloce la simulazione RTL ... dentro la CI di chi
  progetta chip. Cliente: startup di chip (RISC-V, AI) che oggi usano Verilator, gratis ma lento, e non comprano
  emulatori da milioni" (`docs/memos/rtl-fpga-verifica-14-12.md:16-18`); nel piano: "startup di chip (RISC-V, AI,
  auto) da 10 a 200 ingegneri ... Chi decide: il responsabile della verifica" (`docs/rtl-fpga/PIANO.md:24-26`).
- **Relazione con l'idea attiva.** Il lavoro sta sul ramo degli agenti ma è separato: "Il resto del ramo riguarda
  un'altra idea (agenti AI, `fenvixd`): non toccarlo" (`docs/rtl-fpga/HANDOFF.md:20-22`); il passaggio è "per chi
  riprende il lavoro in un progetto nuovo, da zero" (`HANDOFF.md:8`). `CLAUDE.md` del ramo non è stato cambiato e dice
  ancora "Idea attiva: agenti AI" (`CLAUDE.md:18`). Non c'è nel repo una decisione scritta di cambio di idea attiva.

## 3. Difficoltà dette nei file

**Tecniche**
- Capacità della FPGA: "Sui SoC grandi (lr10, sr15) Manticore così com'è non sta in nessuna F2: servono da 7,8 a 32,2
  milioni di istruzioni per ciclo, ne tiene da 0,92 a 13 milioni" (`rtl-fpga-verifica-14-12.md:45-46`); "La domanda
  aperta è la capacità della FPGA" (`:183-184`); VU47P circa 89 volte meno memoria interna di 4 IPU (`:184-186`).
- Efficienza del compilatore: "la differenza tra 1,71 e 6,29 cicli per istruzione decide tutto" (`:213`).
- Comunicazione tra 8 FPGA: "margine del 28%, che la comunicazione tra FPGA può mangiare" (`:209-210`); nel piano
  rischio 1: "se passa solo dalla CPU, un ciclo RTL costa almeno un viaggio PCIe e il tetto di 47 kHz scende molto.
  NON VERIFICATO" (`docs/rtl-fpga/PIANO.md:134-135`). **Poi verificato la sera** (altro ramo): "No, non in modo
  supportato ... 'F2 does not support peer to peer PCIe traffic directly between FPGAs'" e "in fase 4 ogni scambio tra
  FPGA passa dalla memoria della CPU. È il caso 'rischio 1' del piano" (`mg53jk:docs/rtl-fpga/VERIFICHE-PIANO.md:28-38`).
- Linguaggio e testbench: "Manticore non legge SystemVerilog vero e ha un solo clock: il compilatore resta il lavoro
  più grosso" (`rtl-fpga-verifica-14-12.md:174`); Parendi "supports only a Verilog test driver" mentre "Chipyard's
  default simulation flow heavily uses DPI calls" (`:154-156`); "Rischio di sottostima più grande: il supporto ai
  testbench reali (fase 5) e il DPI. Lì le aziende grandi hanno messo anni" (`PIANO.md:106-107`).
- Compilazione: Manticore "fino a 16 minuti contro meno di 1 di Verilator" (`rtl-fpga-verifica-14-12.md:169-170`);
  il vantaggio di compilazione è stato tolto dal verdetto (revisione CEO, giro 1 ALTO 2, `...-revisione-ceo.md:92-93`).
- Hardware AWS: clock della shell 250 MHz "letta dal revisore, non da me"; i tetti usano 475 MHz "sono ottimisti"
  (`PIANO.md:149-151`); licenza Vivado per VU47P "da verificare" (`PIANO.md:152`); Parendi dipende dall'SDK Graphcore
  Poplar 3.3 su Ubuntu 20.04, Docker spento e avviarlo chiede il sì (`PIANO.md:73-74, 85`; `HANDOFF.md:66-67`).
- Questa macchina: 4 core e 15 GB, mentre i SoC grandi chiedono fino a 55 GiB (Parendi) e 1.043 GiB (Verilator)
  (`PIANO-revisione.md:72-73`).

**Mercato**
- "Quanto pagano i clienti non è pubblico: NON VERIFICATO che una startup paghi per questo" (`rtl-fpga-verifica-14-12.md:28-29`).
- Dimensione 786 M$ (2025) → 3,26 mld (2032), "le sue somme regionali non tornano ... NON VERIFICATO" (`:72-73`).
- "80 startup di chip hanno raccolto soldi nel solo terzo trimestre 2026 ... Non dice quante simulano RTL con
  Verilator" (`:76-77`).
- Nessun cliente sentito: "Il rischio è costruire per un bisogno sbagliato; lo riducono le soglie di stop sui numeri,
  non sulla domanda" (`PIANO.md:147-148`).

**Costi**
- Fasi 3-6 circa 1.184,98 $ (900-1.600 $) (`PIANO.md:94-95, 122`); "Perché le fasi 3-6 non si possono fare gratis:
  servono una FPGA VU47P vera (solo su F2, nessuna offerta gratuita trovata finora)" (`PIANO.md:124-125`).
- "I prezzi sono solidi; le ore e le settimane no" e "Ore di macchina inventate senza misura" (`mg53jk:docs/rtl-fpga/MESI-E-SOLDI.md:65-67`).
- Costi non contati: dominio, S3, dischi, rete, licenza Vivado (`mg53jk:...MESI-E-SOLDI.md:71-72`).

**Tempi**
- "Totale: circa 5-6 mesi" (21-28 settimane), primo numero 6-8 settimane a 0 € (`PIANO.md:92-93`).
- "Manticore ha impiegato un dottorato" (`PIANO.md:99`); "ogni sintesi dura ore" (`PIANO.md:103`).
- "21-28 settimane sono circa 4,8-6,5 mesi ... il caso peggiore è più vicino a 6 mesi e mezzo" (`mg53jk:...MESI-E-SOLDI.md:21`).

**Concorrenti**
- VeriFire (SilverLining EDA): emulazione su FPGA AWS come servizio, "il primo Verification-as-a-Service",
  "tipicamente 10×", prezzo non pubblico (`rtl-fpga-verifica-14-12.md:67-69`); numeri del venditore "in
  contraddizione tra loro" (`:175-176`).
- Tre grandi (Synopsys ZeBu, Cadence, Siemens) circa 80% del mercato (`:70-71`); FireSim gratuito (`:59`).
- "GEM è l'alternativa più pericolosa: stesso cliente, hardware più comune" (`PIANO.md:144-145`).
- Ricerca: Manticore (MIT, fermo dal 29/01/2024), Parendi (LGPL, prototipo), WaferSim (solo simulato)
  (`rtl-fpga-verifica-14-12.md:56-58`).

## 4. Cosa hanno detto le revisioni

**Revisione CEO del memo** (`docs/memos/rtl-fpga-verifica-14-12-revisione-ceo.md`, gstack `plan-ceo-review`, HOLD
SCOPE, solo strategia, r.9-10):
- Alternative: A) fase 2 sul SoC grande (raccomandata); B) fermarsi, "scartata: per la regola di Mirko non si chiude
  senza dati"; C) affittare subito una F2, scartata. "Deciso da Claude, da rivedere" (r.34-36).
- "Il rischio principale è il design che non sta nella FPGA" (r.74-75); il servizio riceverebbe "il progetto del chip,
  il bene più prezioso di una startup" (r.76-77); "se la fase 2 dà il pareggio sui SoC grandi, il lavoro grosso è il
  compilatore SystemVerilog" (r.84).
- **Revisore esterno, 5 giri** (r.88-154), rilievi CRITICO/ALTO per giro: 0/5, 0/3, 0/1, 0/1, 0/2. Cosa ha cambiato:
  - giro 1: soglia CI sbagliata (pareggio a 22,2×), compilazione tolta dal verdetto, verdetto diventato "non ancora
    sostenuto" (r.89-101); "sui chip grandi va meglio" respinto in parte con la tab. 3 di Parendi (r.94-96);
  - giro 2: i 12 core host di F2 tolti dal prezzo, pareggio 10,2×, "Il verdetto cambia a favore dell'idea" (r.105-106);
    fase 2 non rimisura Verilator (r.109-110);
  - giro 3: Parendi solo test Verilog senza DPI "accettato come limite, non come smentita" (r.118-121);
  - giro 4: "la fase 2 non poteva dire di no" → aggiunti tetto di calcolo e memoria istruzioni (r.130-133);
  - giro 5: tetto HBM rifatto (2,14 kHz, sotto la soglia), "3984 core" era 398: "Errore mio di lettura" (r.143-146);
    "Verdetto aggiornato: si continua con un motore nuovo, non con la copia di Manticore" (r.150).
  - Stato: "Il giro 5 non è pulito ... mi fermo e lo dico a Mirko; un sesto giro di rilettura parte solo con il suo
    sì" (r.152-154). **Il memo di verifica non ha mai avuto un giro pulito.**

**Revisione del piano** (`docs/rtl-fpga/PIANO-revisione.md`):
- office-hours: domanda reale "nessun cliente sentito ... Nessuna prova che qualcuno paghi: NON VERIFICATO" (r.18-19);
  cuneo più stretto "il test lungo su un SoC grande" (r.24-25).
- plan-ceo-review: alternative A spaziale su FPGA, B GPU da GEM (ripiego), C chip direttamente su FPGA come VeriFire
  (r.41-45).
- plan-eng-review: punti deboli n.1 comunicazione tra FPGA, n.2 fork di Verilator legato all'SDK Graphcore (r.54-56).
- Revisore esterno 3 giri: 0/1, 0/1, 0/0; giro 3 "VERDICT CLEAN" (r.99); "Queste ultime tre correzioni sono di testo
  e non sono state rilette" (r.105). Il giro 1 ha osservato "soglia 3× raggiungibile solo se la comunicazione mangia
  meno del 41%" (r.70-71).

**Ramo `project-thread-mg53jk` (sera del 14/12)**:
- `MESI-E-SOLDI.md`: "gstack non è installato su questa macchina, quindi la skill `plan-ceo-review` non è stata
  usata" (r.79); revisore esterno 3 giri, "Esito finale: pulito dopo 3 giri" (r.80-82).
- `VERIFICHE-PIANO.md`: "Ancora non rivisto da gstack né dal revisore esterno" (r.8).

## 5. Numeri principali con etichetta

| Numero | Etichetta | Dove |
|---|---|---|
| Manticore 1,58× il miglior Verilator (media, 9 design piccoli); 2,06× contro MT EPYC (articolo 2,07) | STIMATO da dati RIPORTATI | `rtl-fpga-verifica-14-12.md:111`, `lab/rtl-fpga/dati/risultato_costo.txt:10-11` |
| Caso B: costo netto F2 0,909 $/h, pareggio 10,2× un core; mm 0,79, mc 0,82, noc 1,44, vta 1,51 | STIMATO | `rtl-fpga-verifica-14-12.md:117-130` |
| Parendi lr10: 85,0× un core, 4,13× il miglior MT, costo 0,52 volte la CPU; pareggio 44,4× | STIMATO da RIPORTATO | `rtl-fpga-verifica-14-12.md:139-149`, `PIANO.md:43` |
| Parendi lr2 0,67× → lr10 5,02× (media tra due macchine) | RIPORTATO | `...-revisione-ceo.md:56`, `PIANO-revisione.md:82` |
| WaferSim Fmax 207-3.826× Verilator 1t; 11,2× → 29,4× con 4 copie | RIPORTATO | `rtl-fpga-verifica-14-12.md:41, 166-167` |
| VeriFire "typically 10x" e "up to 125 MHz" | DICHIARATO | `rtl-fpga-verifica-14-12.md:42-43` |
| GEM 5-40× | DICHIARATO | `rtl-fpga-verifica-14-12.md:60` |
| Mercato 786 M$ (2025) → 3,26 mld $ (2032) | RIPORTATO, non verificato | `rtl-fpga-verifica-14-12.md:72-73` |
| Contratto Synopsys mediano 28.000 $/anno (Vendr) | RIPORTATO | `rtl-fpga-verifica-14-12.md:74` |
| 80 startup di chip, 8,5 mld $ nel T3 2026 | RIPORTATO | `rtl-fpga-verifica-14-12.md:76` |
| f2.6xlarge 1,98 $/h, f2.48xlarge 15,84 $/h, c7i.4xlarge 0,714 $/h (USA) | RIPORTATO (listino AWS; ricontrollato con la Price List API la sera) | `rtl-fpga-verifica-14-12.md:81-86`, `mg53jk:VERIFICHE-PIANO.md:16-24` |
| Memoria VU47P 340,9 Mb (42,6 MB), HBM 460 GB/s | RIPORTATO | `rtl-fpga-verifica-14-12.md:184-186` |
| Tetti lr10: 1 FPGA soglia 4,58 kHz, tetti 3,32-21,63; 8 FPGA soglia 36,67 kHz, tetto 47,00 (media) | STIMATO, "ottimisti" | `rtl-fpga-verifica-14-12.md:195-202` |
| Obiettivo 3× = 27,8 kHz su lr10; perdite tollerate < 41% | STIMATO, "deciso da Claude, da rivedere" | `PIANO.md:42-46` |
| Soglia fase 3: core × MHz ≥ 112.000 | STIMATO | `PIANO.md:87` |
| Durata 21-28 settimane (5-6 mesi; in realtà 4,8-6,5) | STIMATO | `PIANO.md:92`, `mg53jk:MESI-E-SOLDI.md:21` |
| Spesa AWS 1.184,98 $ (900-1.600 $), di cui 60% f2.48xlarge (712,80 $), 23% sintesi (274,18 $), 17% f2.6xlarge (198 $) | STIMATO (ore), prezzi RIPORTATI | `PIANO.md:122`, `mg53jk:MESI-E-SOLDI.md:18` |
| Prova di un giorno: f2.6xlarge 47,52 $, f2.48xlarge 380,16 $ | STIMATO | `rtl-fpga-verifica-14-12.md:220-221` |

Nessun numero MISURATO da noi con un esperimento: niente è stato compilato o fatto girare ("Nessun codice ancora
compilato qui", `rtl-fpga-verifica-14-12.md:14`). Ho rieseguito io i 4 script awk del lab sui CSV: danno esattamente
i file risultato salvati. Piccola incoerenza: la revisione CEO scrive soglia "4,59" (`...-revisione-ceo.md:51, 132`),
i dati e il mio conto danno 4,58 (4,583).

## 6. Decisioni di Mirco (con data)

Tutte riferite nei file, quasi sempre "dal coordinatore"; nessun messaggio di Mirco è salvato nel repo.
1. **14/12: scelta dell'idea** — "è l'idea scelta da Mirko" (`PIANO-revisione.md:44`); metodo "stile Olix, come dice
   Mirko" (`HANDOFF.md:31`). Ora esatta non scritta.
2. **14/12: velocità delle revisioni** — "Per decisione di Mirko sulla velocità (riferita dal coordinatore) si fa un
   giro di revisore per fase" (`...-revisione-ceo.md:11-12`); poi "un solo giro di revisore esterno sul piano finale"
   (`PIANO-revisione.md:13-14`); poi "Mirko ha chiesto di far passare dai revisori anche il piano aggiornato"
   (`PIANO-revisione.md:86-87`).
3. **14/12 (commit 18:43): regola sulle spese, "sopra a tutto"** — "tutto quello che si può fare gratis non si fa su
   AWS. AWS o qualsiasi spesa solo quando un passo è dimostrato impossibile gratis ... Primo passo del progetto nuovo,
   prima di ogni spesa: verificare i crediti gratuiti" (`HANDOFF.md:3-6`; `PIANO.md:15-20`).
4. **Clienti solo con il prodotto in mano** (data non scritta, citata il 14/12) — "Mirko parla con i clienti solo con
   il prodotto in mano: niente contatti esterni" (`HANDOFF.md:81`; `PIANO.md:147, 157`; `PIANO-revisione.md:26`).
5. **Restano a Mirko** (non ancora prese): allargare ad altri motori (GPU, chip direttamente su FPGA) "è una scelta di
   prodotto di Mirko" (`...-revisione-ceo.md:38`); il prezzo di vendita "dopo i numeri della fase 4"
   (`PIANO.md:159`); lo stop alle soglie delle fasi 1, 2, 4 è "decisione di Mirko" (`PIANO.md:85-88`); ogni spesa
   (264 $, 604 $, ...) "da approvare" (`PIANO.md:87-88`); avviare Docker (`HANDOFF.md:66-67`); il sesto giro di
   rilettura del memo (`...-revisione-ceo.md:153-154`).
- Non è di Mirco: "il cliente compra velocità" è una proposta del coordinatore, accolta "a metà" (`PIANO.md:30-31`).
- Non c'è nel repo: un sì di Mirco al piano (la fase 0 ha traguardo "piano approvato", `PIANO.md:84`, ma nessun file
  dice che sia stato approvato); un sì a qualsiasi spesa AWS.

## 7. Domande aperte (al 14/12 sera)

1. Una startup paga? Quanto? Prezzi di VeriFire, ZeBu, Palladium non pubblici (`rtl-fpga-verifica-14-12.md:12-14, 28-29`).
2. Efficienza vera del compilatore su un SoC grande: 1,71 o 6,29 cicli per istruzione (`:213-215`).
3. Costo della comunicazione tra le 8 FPGA: ora si sa che passa dalla memoria della CPU (`mg53jk:VERIFICHE-PIANO.md:28-38`);
   "Quanto costa in tempo per ciclo RTL va misurato o ricavato da fonti (prossimo passo)" (`:37-38`). Se è alto, il
   ripiego su 1 FPGA "non raggiunge l'obiettivo su lr10" (`PIANO.md:136-138`).
4. Licenza Vivado per la VU47P sull'AMI AWS (`PIANO.md:12-13, 152`).
5. Parendi si compila senza l'SDK Graphcore? Poplar 3.3 ancora scaricabile? (`HANDOFF.md:16`; `PIANO.md:73-74`).
6. Confronto vero con il "chip messo direttamente sulla FPGA" (VeriFire/FireSim) e con GEM su GPU: "non ancora fatto"
   (`rtl-fpga-verifica-14-12.md:44`; `PIANO.md:145-146`).
7. Testbench C++/DPI dei clienti: chiedere test sintetizzabili o portare il DPI sulla FPGA (`rtl-fpga-verifica-14-12.md:177-178`).
8. Crediti gratuiti (AWS Activate e simili): primo passo, non ancora fatto (`HANDOFF.md:68`; `mg53jk:MESI-E-SOLDI.md:73`).
9. Clock e risorse lasciate dalla shell AWS (250 MHz) (`PIANO.md:12, 149-151`).
10. Ogni quanto AWS Budgets ricalcola la spesa (`mg53jk:VERIFICHE-PIANO.md:44`).
11. Revisioni non chiuse: memo con giro 5 non riletto; tre correzioni del piano non rilette; `VERIFICHE-PIANO.md`
    senza revisione (`HANDOFF.md:65-66`; `PIANO-revisione.md:105`; `mg53jk:VERIFICHE-PIANO.md:8`).
12. Rapporto con l'idea attiva: `CLAUDE.md` dice ancora "agenti AI" (`CLAUDE.md:18`); il passaggio RTL parla di
    "progetto nuovo". Nessun file dice se l'idea RTL sostituisce o affianca gli agenti (o Java).
