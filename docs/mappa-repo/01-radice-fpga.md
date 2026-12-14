## Gruppo 01-radice-fpga

Sintesi. Il gruppo contiene due cose diverse che stanno sullo stesso ramo `claude/agenti`:
1. I file "radice" del progetto (`.gitignore`, `CLAUDE.md`, `README.md`, `docs/handoff.md`) e la tabella di marcia del
   13/12 con la sua revisione CEO: raccontano l'idea attiva ufficiale, gli **agenti AI** (`fenvixd`, liberare la RAM
   delle sandbox mentre l'agente aspetta). `README.md` e `docs/handoff.md` sono del 12/12 e superati (metodo
   "ricalcolare invece di conservare"); `CLAUDE.md` (ultimo commit 13/12 18:50) dice "Idea attiva: agenti AI", stato
   13/12: prove 1-5 chiuse, prova 6 in corso, poi `fenvixd` v1 in Go. La tabella di marcia v4 (13/12 sera) mette
   ScaleOps come concorrente di riferimento ("v1 fa almeno quello che fa ScaleOps e va oltre"), 6,5-10,5 settimane al
   pilot, spese Hetzner/GKE da approvare.
2. Un progetto nuovo del 14/12: **simulazione dei chip (RTL) su FPGA affittate su AWS F2**, metodo "spaziale" (il chip
   diviso su centinaia di piccoli processori, come Manticore/Parendi/WaferSim). Commit dalle 18:01 alle 18:47 del
   14/12. Memo di verifica con 5 giri di revisore esterno (ultimo NON pulito), piano in 6 fasi (5-6 mesi, circa
   1.185 $ di AWS nelle fasi 3-6, 3 giri, ultimo pulito), passaggio di consegne per un "progetto nuovo".
   Conclusioni: con dati pubblicati il metodo spaziale costa già meno della CPU sui SoC grandi (Parendi su IPU, lr10
   0,52 volte la CPU), ma Manticore così com'è non contiene i SoC grandi; un motore nuovo su 8 FPGA passerebbe la
   soglia di costo (47 contro 36,7 kHz) solo con stime ottimiste e senza contare la comunicazione tra FPGA.
   Verdetto: "sì, si continua, ma non copiando Manticore". Nessun cliente sentito, nessun prezzo dei concorrenti noto,
   nessun codice compilato. Decisioni di Mirco del 14/12: prima tutto gratis, AWS solo se dimostrato impossibile
   gratis; clienti solo con il prodotto in mano; un giro di revisore per fase.
   Nota: su un altro ramo (`origin/claude/project-thread-mg53jk`, fuori da questo elenco) ci sono due file in più del
   14/12 sera (`MESI-E-SOLDI.md`, `VERIFICHE-PIANO.md`), raccontati in `docs/mappa-repo/01b-storia-fpga.md`: dicono che le
   8 FPGA di F2 NON si parlano direttamente (rischio 1 del piano che si avvera).
Controllo fatto da me: ho rieseguito i 4 script awk del lab (solo lettura dei CSV): danno esattamente i file risultato
salvati; i conti chiave (0,909 $/h, 10,2×, 4,58 kHz, 36,67 kHz, 27,8 kHz, 41%, 112.000, 1.184,98 $) tornano con awk.

---

### `.gitignore` (2 righe) — LETTO TUTTO
- Cosa contiene: ignora `node_modules/` e `__pycache__/`.
- Decisioni con data: nessuna. Primo commit 12/12/2026 (76aad83), ultimo 13/12 (454ad88).
- Numeri: nessuno.
- Domande aperte: nessuna.
- Collegamenti: nessuno.

### `CLAUDE.md` (67 righe) — LETTO TUTTO
- Cosa contiene: regole di lavoro con il fondatore (nel file "Mirko"; nelle righe datate "Mirco"): verifica, posizioni,
  revisori, autorizzazione (cosa si fa da soli e cosa chiede il sì), calcoli e mercato, gstack e revisore esterno a
  ogni passo, vincoli (niente esperti pagati, solo software, niente licenze), comunicazione.
- Decisioni con data:
  - (Mirco, 13/12/2026) "non l'ho verificato" non si scrive se la verifica si poteva fare (r.7); non dire "non si può"
    senza aver provato a lungo (r.8); ogni memo ha in cima "Cosa ha verificato / cosa NON ha verificato" (r.10).
  - Idea attiva: agenti AI, prodotto `fenvixd` (varianti F e S); metodo "ricalcolare" superato (r.18).
  - Stato 13/12: prove 1-5 chiuse, prova 6 in corso, poi `fenvixd` v1 in Go "concordato con Mirko nel progetto il
    13/12" (r.19).
  - Autorizzazione "deciso con Mirko il 13/12/2026": gratis e reversibile si fa da soli; soldi, cose irreversibili,
    lavori nuovi, decisioni grandi, toccare la macchina: chiedere il sì (r.27-43).
  - (Mirco, 13/12/2026) un lavoro è finito solo con revisore esterno "pulito"; massimo 5 giri poi stop (r.56).
  - Primo commit 12/12 (76aad83), ultimo 13/12 18:50 (614eb81). Non parla di RTL/FPGA.
- Numeri: memoria sotto l'80% del tetto della sessione (r.30); massimo 5 giri di revisione (r.56).
- Domande aperte: `fenvixd` v1 "non ancora scritto in un memo né pianificato" (r.19).
- Collegamenti: `docs/memos/agenti-ricalcolo.md`, `agenti-dopo-prova1.md`, `lab/exp9-densita-vera/`,
  `lab/exp10-valore/`, `lab/exp8-tracce/RISULTATI.md`, `agenti-revisione-ceo-13-12.md`,
  `agenti-installazione-vendita.md`, `docs/handoff.md`.
- Nota: la versione di `CLAUDE.md` data a me nel prompt dice "Idea attiva: Java"; quella del ramo dice "agenti AI".
  Il memo `docs/memos/java-12-domande-14-12.md:25-26` dice che "Idea attiva: Java" è del CLAUDE.md più vecchio.

### `README.md` (16 righe) — LETTO TUTTO
- Cosa contiene: presentazione del repo: liberare la RAM delle sandbox degli agenti; stato pre-prodotto; metodo
  "ricalcolare invece di conservare" (prime misure 12/12/2026); elenco dei memo e di `lab/exp0-agenti/`.
- Decisioni con data: "Nessun codice del prodotto senza il sì del fondatore" (12/12, commit 76aad83, unico commit).
- Numeri: nessuno. Prezzo MEXT citato come "non verificato".
- Domande aperte: nessuna scritta. Superato (CLAUDE.md r.18 dice che il metodo ricalcolo è stato superato).
- Collegamenti: `docs/handoff.md`, `agenti-ricalcolo.md`, `agenti-modo-diverso.md`, `agenti-pulizia-runtime.md`,
  `lab/exp0-agenti/`, `lab/confronto-pagine/prezzo_mext.py`.

### `docs/handoff.md` (147 righe) — LETTO TUTTO
- Cosa contiene: passaggio di consegne del 12/12/2026 sugli agenti AI: cosa si vende e a chi, metodo "ricalcolare
  invece di conservare", misure dell'esperimento 0, cosa non è dimostrato, prova 1 e regola KILL/CONTINUE, come
  lavorare con Mirko (molte regole del 12/12 sera), testo da incollare nel Project. Glossario con **Olix** (r.27-30):
  il modello "stile Olix" di Mirko (mercato validato attaccato in modo diverso).
- Decisioni con data (12/12): nessun passo nuovo autorizzato, prova 1 aspetta il sì (r.7-8); KILL/CONTINUE entro il
  31/01/2027 (r.90-94); regole di Mirko della sera del 12/12: mai ritirarsi, una prova non basta, non dargli ragione
  senza verificare, "wow" da sospettare, concorrenti = buon segno, niente idee legate a un linguaggio (r.122-140).
- Numeri (etichette del file, [misurato]): memoria nelle attese 377,6 MB senza prodotto; 181,3 MB solo compressione
  (−52%); 81,2 MB ricalcolo + compressione (−78,5%), lavoro −0,2%, CPU +36% (r.68-72) → MISURATO. Language server
  2 ms dopo riavvio (r.74, un solo calcolo). Soglie: ≥25% ricostruibile, ≥20% meno memoria, ≤5% rallentamento
  (r.90-93) → STIMATO (soglie decise).
- Domande aperte: prova 1 (chiave API o tracce registrate); scelte "deciso da Claude, da rivedere"; pulizia su
  Python non provata (r.102-106).
- Collegamenti: `CLAUDE.md`, `agenti-ricalcolo.md`, `agenti-modo-diverso.md`, `agenti-pulizia-runtime.md`,
  `lab/exp0-agenti/README.md`, `run_ricalcolo2.sh`, `verifica_awk.sh`. Fonti Olix (siliconangle, uktech.news).
  Superato in parte (CLAUDE.md r.19).

### `docs/memos/rtl-fpga-verifica-14-12-revisione-ceo.md` (154 righe) — LETTO TUTTO
- Cosa contiene: log della revisione gstack `plan-ceo-review` (HOLD SCOPE, solo strategia) del memo di verifica
  RTL su FPGA: Step 0 (premessa, cosa esiste, stato a 12 mesi, alternative), righe di realtà, sezioni 1-10, 5 giri
  del revisore esterno con ogni rilievo accettato/respinto.
- Decisioni con data (14/12, commit d48eb76 18:01):
  - "Per decisione di Mirko sulla velocità (riferita dal coordinatore) si fa un giro di revisore per fase" (r.11-12).
  - Alternative 0D: A) fase 2 sul SoC grande (raccomandata, gratis), B) fermarsi (scartata), C) affittare subito F2
    (scartata) — "Deciso da Claude, da rivedere" (r.34-36).
  - HOLD SCOPE: allargare ad altri motori "è una scelta di prodotto di Mirko" (r.38).
  - Giro 5: verdetto "si continua con un motore nuovo, non con la copia di Manticore" (r.148-150).
  - Stop dopo 5 giri: giro 5 non pulito; sesto giro "parte solo con il suo sì" (r.152-154).
- Numeri: velocità Manticore 2,06× (articolo 2,07×) e 1,58× (r.50) RIPORTATO+STIMATO; tetti lr10 3,3-12,2 kHz
  contro soglia "4,59" (r.51, nei dati è 4,58: piccola differenza di arrotondamento, controllata da me con awk:
  4,583) STIMATO; pareggio 10,2× (r.54) STIMATO; Parendi lr10 0,52 (r.55) STIMATO; Parendi lr2 0,67× → lr10 5,02×
  (r.56) RIPORTATO; prezzi F2 1,98 $ e 2,475 $ (r.53) RIPORTATO (listino). Giri: rilievi CRITICO/ALTO 0/5, 0/3, 0/1,
  0/1, 0/2 (r.152). Pareggio caso B passato da 22,2× a 10,2× (r.105-106).
- Domande aperte: prezzi dei concorrenti e se una startup paga (`unverified=1`, r.58-60); sicurezza del progetto
  del cliente (r.76-77); giro 6 di rilettura non fatto.
- Collegamenti: `docs/memos/rtl-fpga-verifica-14-12.md`, `lab/rtl-fpga/dati/*`, `lab/rtl-fpga/script/*`, articoli
  2612.14096 (WaferSim), 2403.04714 (Parendi), `CLAUDE.md`.

### `docs/memos/rtl-fpga-verifica-14-12.md` (222 righe) — LETTO TUTTO
- Cosa contiene: "fase 1, verifica" dell'idea simulazione di chip su FPGA: pezzi pubblici (Manticore, WaferSim,
  Parendi, FireSim, GEM, ESSENT/RepCut/GSIM), concorrenti e mercato, prezzi AWS F2, costo per test (caso A test lungo,
  caso B regressione CI), Parendi sui SoC Rocket grandi, cosa potrebbe essere sbagliato, fase 2 proposta con i tetti.
- Decisioni con data (14/12, commit d48eb76): verdetto "sì, si continua, ma non copiando Manticore" (r.45);
  "Non si affitta niente senza il sì di Mirko" (r.89); fase 2 gratis senza FPGA, Verilator non si rimisura qui
  (r.182-183); soglia per passare alla prova vera su F2 "[deciso da Claude, da rivedere]" (r.220-222).
- Numeri:
  - Cosa vendiamo: servizio cloud per simulazione RTL in CI, cliente startup di chip (r.16-18).
  - Mercato verifica assistita da hardware 786 M$ 2025 → 3,26 mld 2032 (r.72-73) RIPORTATO (rapporto commerciale,
    "NON VERIFICATO", somme che non tornano 3,05 vs 3,26); tre grandi circa 80% (r.70-71) RIPORTATO; contratto
    Synopsys mediano 28.000 $/anno su 47 acquisti (Vendr) (r.74) RIPORTATO; 80 startup di chip, 8,5 mld $ nel T3
    2026 (r.76) RIPORTATO.
  - VeriFire "typically 10x" (2025) e "up to 125 MHz" (2024) (r.42-43, 175) DICHIARATO; GEM 5-40× (r.60) DICHIARATO.
  - Prezzi AWS: f2.6xlarge 1,98 $/h (USA), 2,475 (Francoforte); f2.12xlarge 3,96/4,95; f2.48xlarge 15,84/19,80;
    c7i.4xlarge 0,714/0,8148 (r.81-86) RIPORTATO (listino). Un giorno f2.6xlarge 47,52 $ / 59,40 $ (r.89) STIMATO.
  - Caso A: Manticore / miglior Verilator: mm 5,96×, mc 3,33×, ... jpeg 0,05×; media 1,58× (2,06× contro MT EPYC)
    (r.99-112) STIMATO da dati RIPORTATI.
  - Caso B: costo netto FPGA 0,909 $/h, pareggio 10,2×; costo FPGA/CPU mm 0,79, mc 0,82, noc 1,44, vta 1,51 ...
    jpeg 201,89 (r.114-130) STIMATO.
  - Parendi (5.888 core IPU): pareggio 44,4× un core; lr10 85,0× e 0,52; sr15 73,7× e 0,60; sr9 1,03; lr8 0,84; sr2
    0,5× e 85,87 (r.135-149) STIMATO da dati RIPORTATI. Prezzi IPU-POD4 2,13 $/h, core Azure 0,048 $/h (r.139)
    RIPORTATO (dall'articolo, 2024, non ritrovato oggi).
  - WaferSim: Fmax 207-3.826× Verilator 1 thread (r.41) RIPORTATO; 11,2× → 29,4× con 4 copie (r.166-167) RIPORTATO.
  - Compilazione: Manticore fino a 16 min vs <1 min Verilator; Parendi 26 s-40 min, fino a 55 GB; Verilator 3 s-8 h,
    fino a 1.043 GB (r.169-173) RIPORTATO; VeriFire 30 min su F2 DICHIARATO.
  - Memoria VU47P 70,9 Mb BRAM + 270,0 Mb URAM = 340,9 Mb (42,6 MB), HBM 16 GB a 460 GB/s (r.184-186) RIPORTATO.
  - Tetti fase 2 (lr10): efficienza 1,71 (migliore) - 6,29 (media) cicli per istruzione x86; 1 FPGA soglia 4,58 kHz,
    tetti 3,32/12,23 (225 core), 5,87/21,63 (398 core), HBM 2,14/16,84; 8 FPGA soglia 36,67, tetto 47,00/173,03;
    istruzioni per ciclo 32,2 M / 8,7 M contro 0,92-13,04 M che Manticore tiene; margine 28% (r.188-210) STIMATO
    (ottimista).
  - Costo prova: un giorno f2.6xlarge 47,52 $, f2.48xlarge 380,16 $ (r.220-221) STIMATO.
- Domande aperte: se una startup paga e quanto (r.29, 75); prezzi VeriFire/ZeBu/Palladium (r.12-14); quante startup
  usano Verilator; velocità vere su F2 (r.163-164); efficienza vera su SoC grande; comunicazione tra le 8 FPGA;
  confronto con il "chip su FPGA" non fatto (r.44); test solo Verilog vs DPI (r.177-178); nessun codice compilato.
- Collegamenti: `docs/handoff.md` (etichette), tutti gli script e dati di `lab/rtl-fpga/`; articoli arXiv
  2301.09413, 2612.14096, 2403.04714; github Manticore, Parendi, FireSim, GEM; blog AWS HPC; MarketsandMarkets;
  Vendr; Semiconductor Engineering; guida AMD UltraScale+.

### `docs/memos/tabella-di-marcia-revisione-ceo.md` (158 righe) — LETTO TUTTO
- Cosa contiene: revisione gstack `plan-ceo-review` completa (HOLD SCOPE, strategia) della tabella di marcia
  agenti/`fenvixd` del 13/12 mattina (versione 2): audit, Step 0, sezioni 1-11, tre giri del revisore esterno.
- Decisioni con data (13/12): 0D alternativa A (lavori paralleli B + A, niente scheletro Go) "deciso da Claude, da
  rivedere" (r.51-58); demo con il prototipo "deciso da Claude, da rivedere" (r.142, 156); interruttore per sandbox
  nel pilot (r.122); telemetria gstack spenta (r.20); decisioni di Mirko rispettate: prodotto e cliente fissi, niente
  interviste, niente brevetti, v1 in Go dopo la prova 6 (r.37). Il nome "Mirco" resta perché "è quello con cui firma
  nel progetto" (r.153).
- Numeri: prova 6 parziali F 8, K 16, S 28 (r.29, 38) RIPORTATO (non ricalcolati); soglia 21 = 1,3 × 16 (r.38)
  STIMATO; 31% → 38,5-55,7% (r.147) MISURATO (da `lab/exp8-tracce/RISULTATI.md`); stime 8-11 / 6-9 settimane (r.150)
  STIMATO; B 1-2 settimane, A 1 settimana (r.153) STIMATO. Revisore: 10, 6, 4 obiezioni.
- Domande aperte: `unverified=6`; spesa di B da approvare; calcolo del valore da correggere; numeri prova 6 non
  rivisti (r.157-158); abbassare la memoria di un pod acceso (GAP, r.91).
- Collegamenti: `docs/memos/tabella-di-marcia.md`, `lab/exp9-densita-vera/PIANO.md`, `fenvixd.py`,
  `lab/exp8-tracce/RISULTATI.md`, `valore.py`, `review-sections.md` (gstack).

### `docs/memos/tabella-di-marcia.md` (83 righe) — LETTO TUTTO
- Cosa contiene: tabella di marcia di Fenvix (agenti), versione 4 del 13/12 sera: cosa è stato fatto il 13/12, tappe
  0 → T8, pilot, demo, investitori; "pari a ScaleOps, poi oltre"; rischi con la strada; cosa chiedere a Mirko.
- Decisioni con data: direzione di Mirco del 13/12 ore 17:56: "il concorrente di riferimento è ScaleOps sugli
  agenti; la v1 fa almeno quello che fa ScaleOps e va oltre; le microVM sono un obiettivo; ogni rischio arriva con la
  strada per superarlo" (r.17-19). Primo commit 13/12 10:39 (6c485a6), ultimo 18:50.
- Numeri: prova A 34 su 34 (r.31) MISURATO; congelamento v2 sotto il millisecondo (r.32) MISURATO; Hetzner circa
  20 €/settimana (r.33) RIPORTATO; prova 6 primo giro S 28 contro 19 superato (r.28) MISURATO (poi superato); stime
  6,5-10,5 settimane al pilot, 9,5-15,5 al prodotto (r.15) STIMATO; spese T0-T5 259-418 € + IVA, T5 GKE 85-203 $,
  T7 129-182 € + 60-100 €, totale 447-700 € più 85-203 $ (r.43-76) STIMATO.
- Domande aperte: sì al piano v1, sì alle spese (r.71-77); giro 4 di rilettura dopo il cambio delle spese (r.81-83);
  LimitedSwap e memoria riservata (r.61-64); quanto vale il segnale (M3).
- Collegamenti: `fenvixd-v1-piano.md`, `scaleops-agenti.md`, `microvm-fenvixd.md`, `concorrenti-microvm.md`,
  `lab/exp14-fatta-in-casa/PIANO.md`, `lab/exp12-aggancio-sdk`, `lab/exp13-freeze-v2`, `lab/exp11-costo-macchina`,
  `lab/exp16-costo-cluster`, pagina artifact per Mirko.

### `docs/rtl-fpga/HANDOFF.md` (81 righe) — LETTO TUTTO
- Cosa contiene: passaggio di consegne del 14/12/2026 per riprendere il simulatore "spaziale" su FPGA "in un progetto
  nuovo, da zero": regola sulle spese in testa, dove lavorare, l'idea in breve, cosa si sa, piano in 6 fasi, stato,
  come lavorare con Mirko.
- Decisioni con data (14/12; primo commit 0785c31 18:12, ultimo a52a87f 18:47):
  - "Regola di Mirko sulle spese, sopra a tutto (14/12/2026)": gratis prima, AWS solo se dimostrato impossibile
    gratis, primo passo verificare crediti gratuiti (AWS Activate) (r.3-6).
  - Il metodo "stile Olix, come dice Mirko" (r.31).
  - Non toccare il resto del ramo (agenti) (r.20-22).
  - "Mirko parla con i clienti solo con il prodotto in mano: niente contatti esterni" (r.81).
  - Avviare Docker chiede il sì di Mirko (r.66-67).
- Numeri: Parendi lr10 85× un core, 4,13× il miglior multithread, 0,52 (r.38-39) STIMATO da RIPORTATO; Manticore
  1,58×, max 398 core (r.40-41) RIPORTATO; 8 FPGA 15,84 $/h, tetto 47 kHz contro 27,8 kHz per il 3× (r.42-43)
  STIMATO; GEM 5-40× DICHIARATO; fasi: 2 sett. 0 €, 4-6 sett. 0 €, 5-7 sett. 264 $, 4-6 sett. 604 $, 3-4 sett.
  158 $, 3 sett. 158 $; totale 5-6 mesi e circa 1.185 $ (r.50-59) STIMATO.
- Domande aperte: se un cliente paga; collegamento tra le FPGA di f2.48xlarge; licenza Vivado per VU47P; se Parendi si
  compila senza SDK Graphcore; durate (r.15-16); correzioni del giro 5 del memo non rilette; tre correzioni del piano
  non rilette (r.65-66).
- Collegamenti: `CLAUDE.md`, `docs/rtl-fpga/PIANO.md`, `PIANO-revisione.md`, memo di verifica e sua revisione,
  `lab/rtl-fpga/script/tetti_fase2.py`.

### `docs/rtl-fpga/PIANO-revisione.md` (107 righe) — LETTO TUTTO
- Cosa contiene: revisione del piano con tre skill gstack (`office-hours` modo startup, `plan-ceo-review` HOLD SCOPE,
  `plan-eng-review`) e 3 giri del revisore esterno.
- Decisioni con data (14/12):
  - "Per decisione di Mirko (14/12, riferita dal coordinatore con il suo messaggio allegato): un solo giro di revisore
    esterno sul piano finale" (r.13-14); poi "Mirko ha chiesto di far passare dai revisori anche il piano aggiornato"
    (r.86-87).
  - 0D: A) motore spaziale su FPGA "perché è l'idea scelta da Mirko"; B) GPU (GEM) ripiego se la fase 4 fallisce;
    C) chip su FPGA come VeriFire scartato — "[deciso da Claude, da rivedere]" (r.41-45).
  - Regola di Mirko sulle spese (14/12) cambia la correzione dell'ALTO del giro 1: fasi 1-2 a 0 € (r.73-75).
  - Office-hours: cliente nessuno sentito, "per scelta di Mirko (clienti solo con il prodotto in mano)" (r.26).
- Numeri: Parendi 0,67× → 5,02× (r.28) RIPORTATO; 4,13× (r.82) STIMATO; r7i.8xlarge 60 h 127 $ (r.73) STIMATO;
  5,3 M istruzioni su 1 FPGA, 1,82× al massimo (r.76-77) STIMATO; core × MHz ≥ 112.000 (r.79) STIMATO; 1.184,98 $
  (r.91, 100) STIMATO; 1.311,98 $ prima della correzione (r.95); 300 × 373 = 111.900 → 375 MHz (r.104); 545 LUT per
  core (r.7) RIPORTATO.
- Domande aperte: collegamento diretto tra FPGA, licenza Vivado, Parendi senza SDK Graphcore, durate (r.8-9); tre
  correzioni di testo non rilette (r.105).
- Collegamenti: `docs/rtl-fpga/PIANO.md`, `HANDOFF.md`, `costi_piano.py`, `costi_piano_awk.sh`, `CLAUDE.md`.

### `docs/rtl-fpga/PIANO.md` (163 righe) — LETTO TUTTO
- Cosa contiene: piano di costruzione del simulatore spaziale su FPGA affittate: regola spese, cosa si vende, criterio
  di successo (test lungo e regressione), architettura in 5 blocchi (frontend Parendi o circt-verilog, compilatore
  nostro, motore su VU47P, runtime, servizio CI), 7 fasi (0-6) con traguardi e soglie di stop, perché le durate,
  costi, 8 rischi, cosa non fa.
- Decisioni con data (14/12): regola di Mirko sulle spese "sopra a tutto il resto" (r.15-20); criterio di successo
  diviso in due "Sono d'accordo a metà" con il coordinatore ("il cliente compra velocità") (r.30-31); obiettivo
  almeno 3× il miglior Verilator MT e costo non oltre 2× la CPU "[deciso da Claude, da rivedere]" (r.42-46); base A
  Parendi, base B circt-verilog "[deciso da Claude, da rivedere]" (r.70-75); prezzo di vendita: decisione di Mirko
  dopo la fase 4 (r.159); niente contatti con clienti (r.157).
- Numeri: cliente startup da 10 a 200 ingegneri (r.25) STIMATO; Parendi lr10 20,6× con 28 thread (r.33-34) RIPORTATO;
  Parendi 4,13× (38,24 contro 9,27 kHz), 3× = 27,8 kHz, tetto 47 kHz, perdite < 41% (r.43-45) STIMATO; memoria
  interna 42,6 MB (r.62) RIPORTATO; durate fasi 2, 4-6, 5-7, 4-6, 3-4, 3 settimane, totale 21-28 settimane, primo
  numero 6-8 settimane (r.85-93) STIMATO; costi 263,95 $, 604,22 $, 158,40 $, 158,40 $, totale 1.184,98 $
  (900-1.600 $) (r.115-122) STIMATO; prezzi m7i.4xlarge 0,8064 $/h, r7i.8xlarge 2,1168 $/h (r.111, 117) RIPORTATO;
  soglia fase 3 core × MHz ≥ 112.000 (es. 300 core a 375 MHz) (r.87) STIMATO; 545 LUT per core (r.102) RIPORTATO;
  ripiego 1 FPGA 5,3 M istruzioni, 16,84 kHz = 1,82×, 2,14 kHz (r.135-138) STIMATO; clock shell AWS 250 MHz (r.149-150)
  RIPORTATO (letto dal revisore, non dall'autore).
- Domande aperte: le 8 FPGA si parlano direttamente? (r.10-11, 134-135); clock e risorse della shell; licenza Vivado
  per VU47P (r.12-13, 152); efficienza del compilatore (r.139-140); testbench DPI (r.141-142); GEM come concorrente più
  pericoloso (r.143-146); nessun cliente sentito per 5-6 mesi (r.147-148); SDK Poplar 3.3 ancora scaricabile? (r.73-74).
- Collegamenti: memo di verifica, `tetti_fase2.py`, `costi_piano.py`, `costi_piano_awk.sh`, `PIANO-revisione.md`;
  fonti awsdocs-fpga-f2, guida AWS F2.

### `lab/rtl-fpga/dati/fase2_ingressi.csv` (15 righe) — LETTO TUTTO
- Cosa contiene: ingressi del calcolo dei tetti della fase 2: per i 9 design Manticore migliaia di istruzioni x86 per
  ciclo RTL e kHz a 225 core/475 MHz; per lr10 e sr15 milioni di istruzioni x86 per ciclo e MiB del binario Verilator.
  Fonti in commento (Manticore tab. 3 e sez. 8; Parendi tab. 3; AMD guida e pagina HBM).
- Decisioni con data: nessuna. Commit 14/12 (d48eb76).
- Numeri (RIPORTATO): es. vta 169 / 278,1 kHz; mm 74 / 567,5; jpeg 3 / 214,2; lr10 5,12 M istruzioni e 74,0 MiB;
  sr15 4,58 M e 75,6 MiB; VU47P 70,9 + 270,0 Mb; HBM 460 GB/s.
- Domande aperte: nessuna scritta.
- Collegamenti: `script/tetti_fase2.py`, `script/tetti_fase2_awk.sh`.

### `lab/rtl-fpga/dati/parendi_tab3.csv` (24 righe) — LETTO TUTTO
- Cosa contiene: tabella 3 di Parendi (arXiv 2403.04714): per 14 SoC sr2-sr15 e 9 SoC lr2-lr10 i kHz di Verilator 1
  thread e multithread su due server (ix3, ae4), di Parendi e i tile usati. Prezzi della sez. 6.4 in commento.
- Decisioni con data: nessuna. Commit 14/12 (d48eb76).
- Numeri (RIPORTATO): lr10 Verilator 1t 0,45/0,37 kHz, MT 9,27/6,27, Parendi 38,24 kHz su 5.888 tile; sr15 0,43/0,33,
  MT 9,22/6,51, Parendi 31,69; sr2 1t 123,40/176,49, Parendi 91,20. IPU-POD4 2,13 $/h, Azure Dv4 0,048 $/h per core.
- Domande aperte: prezzo GCore del 2024 non ritrovato oggi (memo r.157-158).
- Collegamenti: `script/parendi.py`, `script/parendi_awk.sh`.

### `lab/rtl-fpga/dati/prezzi.csv` (9 righe) — LETTO TUTTO
- Cosa contiene: prezzi on-demand Linux di f2.6xlarge, f2.12xlarge, f2.48xlarge, c7i.4xlarge in us-east-1 ed
  eu-central-1, fonte listino AWS letto il 14/12/2026 (URL in commento).
- Decisioni con data: nessuna. Commit 14/12.
- Numeri (RIPORTATO): 1,98 / 2,475; 0,714 / 0,8148; 3,96 (manca f2.12xlarge Francoforte qui); 15,84 / 19,80 $/h.
- Domande aperte: nessuna.
- Collegamenti: `script/prezzi_aws.sh`, `prezzi_aws_14-12.txt`.

### `lab/rtl-fpga/dati/prezzi_aws_14-12.txt` (8 righe) — LETTO TUTTO
- Cosa contiene: uscita di `prezzi_aws.sh`: 8 righe regione / istanza / prezzo.
- Decisioni con data: nessuna. Commit 14/12.
- Numeri (RIPORTATO, listino AWS): uguali a `prezzi.csv` più f2.12xlarge Francoforte 4,95 $/h.
- Domande aperte: nessuna.
- Collegamenti: `script/prezzi_aws.sh`; citato in memo r.88 e revisione CEO r.53.

### `lab/rtl-fpga/dati/risultato_awk.txt` (20 righe) — LETTO TUTTO
- Cosa contiene: uscita del secondo modo (`verifica_awk.sh`): caso A (rapporto Manticore/miglior Verilator), caso B
  (rapporto per core e costo FPGA/CPU), medie geometriche Manticore e WaferSim.
- Decisioni con data: nessuna. Commit 14/12.
- Numeri (STIMATO): media 1,58 contro il migliore, 2,06 contro MT EPYC; costi B mm 0,79, mc 0,82, ...; WaferSim 5,10
  su 4. Rieseguito da me: uscita identica.
- Domande aperte: nessuna.
- Collegamenti: `script/verifica_awk.sh`, `risultato_costo.txt`, `risultato_regressione.txt`.

### `lab/rtl-fpga/dati/risultato_costi_piano.txt` (6 righe) — LETTO TUTTO
- Cosa contiene: uscita di `costi_piano.py`: costo per fase 3-6 e totale, più la riga fuori totale per r7i.8xlarge.
- Decisioni con data: nessuna. Commit 14/12 (0785c31, aggiornato a52a87f).
- Numeri (STIMATO): 263,95; 604,22; 158,40; 158,40; totale 1.184,98 $; fuori totale 127,01 $.
- Domande aperte: ore stimate senza misura.
- Collegamenti: `script/costi_piano.py`, `PIANO.md` sez. 6.

### `lab/rtl-fpga/dati/risultato_costi_piano_awk.txt` (5 righe) — LETTO TUTTO
- Cosa contiene: secondo modo dei costi del piano (righe 1-4 e totale).
- Decisioni con data: nessuna. Commit 14/12.
- Numeri (STIMATO): stessi valori, totale 1.184,98. Rieseguito da me: identico.
- Domande aperte: nessuna.
- Collegamenti: `script/costi_piano_awk.sh`.

### `lab/rtl-fpga/dati/risultato_costo.txt` (18 righe) — LETTO TUTTO
- Cosa contiene: uscita di `costo.py` (caso A): Manticore per design contro il miglior Verilator, medie; WaferSim
  spaziale e "fpga diretta (Fmax)" contro Verilator.
- Decisioni con data: nessuna. Commit 14/12.
- Numeri (STIMATO da RIPORTATO): Manticore media 1,58× (2,06× contro MT EPYC; articolo 2,07); WaferSim bitcoin 2,79×,
  conv2d 3,35×, fft 3,91×, montecarlo 18,53×, media 5,10×; Fmax/Verilator 207×, 974×, 531×, 3826×.
- Domande aperte: Fmax non è una misura dei prodotti con i loro test (memo r.41-42).
- Collegamenti: `script/costo.py`, `velocita.csv`.

### `lab/rtl-fpga/dati/risultato_parendi.txt` (24 righe) — LETTO TUTTO
- Cosa contiene: uscita di `parendi.py`: pareggio 44,4× un core; per ogni SoC Parendi/1 core e costo IPU/CPU per test.
- Decisioni con data: nessuna. Commit 14/12.
- Numeri (STIMATO): lr10 85,0× e 0,52; lr9 65,9× e 0,67; lr8 52,7× e 0,84; sr15 73,7× e 0,60; sr9 42,9× e 1,03;
  sr2 0,5× e 85,87; lr2 0,5× e 84,90.
- Domande aperte: nessuna scritta.
- Collegamenti: `script/parendi.py`, `parendi_tab3.csv`.

### `lab/rtl-fpga/dati/risultato_parendi_awk.txt` (23 righe) — LETTO TUTTO
- Cosa contiene: secondo modo del costo IPU/CPU per test, un valore per SoC.
- Decisioni con data: nessuna. Commit 14/12.
- Numeri (STIMATO): identici a `risultato_parendi.txt` (lr10 0,52 ...). Rieseguito da me: identico.
- Domande aperte: nessuna.
- Collegamenti: `script/parendi_awk.sh`.

### `lab/rtl-fpga/dati/risultato_regressione.txt` (10 righe) — LETTO TUTTO
- Cosa contiene: uscita di `regressione.py` (caso B): costo netto FPGA e pareggio, poi per design rapporto per core e
  costo FPGA/CPU.
- Decisioni con data: nessuna. Commit 14/12.
- Numeri (STIMATO): 0,909 $/h, pareggio 10,2×; mm 12,93× e 0,79; mc 12,48× e 0,82; noc 1,44; vta 1,51; jpeg 201,89.
- Domande aperte: velocità misurate su U200/EPYC, non su F2/c7i.
- Collegamenti: `script/regressione.py`.

### `lab/rtl-fpga/dati/risultato_tetti_fase2.txt` (13 righe) — LETTO TUTTO
- Cosa contiene: uscita di `tetti_fase2.py`: efficienza (1,71 migliore, 6,29 media) e, per lr10 e sr15, 3
  configurazioni × 2 efficienze: soglia, tetto di calcolo, tetto HBM, istruzioni, capacità di Manticore com'è, esito.
- Decisioni con data: nessuna. Commit 14/12.
- Numeri (STIMATO, ottimisti): lr10 vedi memo; sr15 1 FPGA soglia 4,38 kHz, tetti 3,71/13,67 (225), 6,57/24,18 (398),
  HBM 2,45/23,07; 8 FPGA soglia 35,04, tetti 52,54/193,43; istruzioni 28,8 M / 7,8 M. "NO" in 4 righe su 12 (media su
  1 FPGA).
- Domande aperte: comunicazione tra FPGA e stato del chip non contati.
- Collegamenti: `script/tetti_fase2.py`, `fase2_ingressi.csv`.

### `lab/rtl-fpga/dati/risultato_tetti_fase2_awk.txt` (12 righe) — LETTO TUTTO
- Cosa contiene: secondo modo dei tetti (stesse 12 righe, HBM "non serve" scritto −1,00).
- Decisioni con data: nessuna. Commit 14/12.
- Numeri (STIMATO): identici. Rieseguito da me: identico.
- Domande aperte: nessuna.
- Collegamenti: `script/tetti_fase2_awk.sh`.

### `lab/rtl-fpga/dati/velocita.csv` (80 righe) — LETTO TUTTO
- Cosa contiene: velocità in kHz copiate dagli articoli: Manticore tab. 3 (Verilator 5.006 MT e 1 thread su EPYC
  7V73X, i7-9700K, Xeon 8272CL; Manticore 225 core 475 MHz su Alveo U200) per 9 design; WaferSim tab. I (Verilator 1
  thread su Xeon Gold 6146; WSE-2 solo simulato; Fmax del design sintetizzato su Virtex US+) per 4 design.
- Decisioni con data: nessuna. Commit 14/12.
- Numeri (RIPORTATO): es. mm spaziale 567,5 kHz, Verilator MT EPYC 95,2, 1t EPYC 31,6; jpeg spaziale 214,2 vs 1t i7
  4246; WaferSim montecarlo 29,3 kHz Verilator vs 542,9 WSE-2 simulato vs 112.100 FPGA diretta.
- Domande aperte: WSE-2 solo simulato.
- Collegamenti: `script/costo.py`, `regressione.py`, `verifica_awk.sh`.

### `lab/rtl-fpga/script/costi_piano.py` (16 righe) — LETTO TUTTO
- Cosa contiene: calcola il costo delle fasi 3-6 del piano: ore stimate × prezzi AWS (m7i.4xlarge sintesi, f2.6xlarge,
  f2.48xlarge), e la riga fuori totale r7i.8xlarge 60 h.
- Decisioni con data: fasi 1-2 a 0 € per "regola di Mirko del 14/12/2026" (r.1). Commit 14/12 (0785c31, a52a87f).
- Numeri: prezzi 2,1168 / 0,8064 / 1,98 / 15,84 $/h RIPORTATO; ore (30×6, 60, 20×8, 30, 40, 5, 10) STIMATO ("stime mie").
- Domande aperte: ore senza misura.
- Collegamenti: `PIANO.md`, `risultato_costi_piano.txt`.

### `lab/rtl-fpga/script/costi_piano_awk.sh` (3 righe) — LETTO TUTTO
- Cosa contiene: secondo modo dei costi del piano con coppie "risorsa ore" sommate in awk.
- Decisioni con data: nessuna. Commit 14/12.
- Numeri: stessi prezzi e ore.
- Domande aperte: nessuna.
- Collegamenti: `costi_piano.py`.

### `lab/rtl-fpga/script/costo.py` (25 righe) — LETTO TUTTO
- Cosa contiene: caso A: velocità spaziale contro il miglior Verilator dello stesso articolo (tra 1 thread e MT su
  i7, Xeon, EPYC), media geometrica, media contro MT EPYC (per confronto con l'articolo, 2,07), e Fmax della FPGA
  diretta per WaferSim.
- Decisioni con data: nessuna. Commit 14/12.
- Numeri: nessuno scritto dentro (legge `velocita.csv`).
- Domande aperte: nessuna.
- Collegamenti: `dati/velocita.csv`, `script/regressione.py`.

### `lab/rtl-fpga/script/parendi.py` (9 righe) — LETTO TUTTO
- Cosa contiene: caso regressione sui SoC Rocket: Parendi contro il miglior Verilator 1 thread e costo per test
  IPU/CPU con prezzi dell'articolo.
- Decisioni con data: nessuna. Commit 14/12.
- Numeri: IPU 2,13 $/h, core 0,048 $/h RIPORTATO.
- Domande aperte: nessuna.
- Collegamenti: `dati/parendi_tab3.csv`.

### `lab/rtl-fpga/script/parendi_awk.sh` (3 righe) — LETTO TUTTO
- Cosa contiene: secondo modo: costo = (2,13 × miglior 1t) / (0,048 × Parendi kHz).
- Decisioni con data: nessuna. Commit 14/12.
- Numeri: stessi prezzi.
- Domande aperte: nessuna.
- Collegamenti: `parendi.py`.

### `lab/rtl-fpga/script/prezzi_aws.sh` (10 righe) — LETTO TUTTO
- Cosa contiene: scarica il listino pubblico AWS (b0.p.awsstatic.com) per Virginia e Francoforte e stampa i prezzi di
  f2.6/12/48xlarge e c7i.4xlarge (con `python3 -I`).
- Decisioni con data: nessuna. Commit 14/12. (Non rieseguito da me: farebbe un download.)
- Numeri: nessuno scritto dentro.
- Domande aperte: nessuna.
- Collegamenti: `dati/prezzi_aws_14-12.txt`.

### `lab/rtl-fpga/script/regressione.py` (17 righe) — LETTO TUTTO
- Cosa contiene: caso B: un test per core con Verilator 1 thread (miglior macchina), c7i.4xlarge 0,714 $/h su 8 core
  fisici = 0,08925 $/h per test; alla FPGA si addebita 1,98 − 12 × 0,08925 = 0,909 $/h.
- Decisioni con data: togliere i 12 core host di F2 dal prezzo (dal giro 2 del revisore, 14/12). Commit 14/12.
- Numeri: 0,714 $/h, 8 core, 1,98 $/h, 24 vCPU = 12 core RIPORTATO; 0,909 $/h STIMATO.
- Domande aperte: nessuna.
- Collegamenti: `dati/velocita.csv`, `verifica_awk.sh`.

### `lab/rtl-fpga/script/tetti_fase2.py` (34 righe) — LETTO TUTTO
- Cosa contiene: tetti d'ordine di grandezza per un motore stile Manticore su F2: efficienza dai 9 design, istruzioni
  per ciclo di un SoC, 8 byte l'una, 225 o 398 core a 475 MHz, memoria 340,9 Mb, HBM 460 GB/s; tetto di calcolo, tetto
  HBM, soglia di pareggio; capacità "Manticore com'è" (4096 istruzioni per core) e "tutta dentro".
- Decisioni con data: nessuna. Commit 14/12. Dichiara: "I tetti sono ottimisti" (r.12).
- Numeri: 225/398 core, 475 MHz, 340,9 Mb, 460 GB/s RIPORTATO; host 12 e 96 core, 1,98 e 15,84 $/h RIPORTATO; velocità
  1 core lr10 0,45, sr15 0,43 kHz RIPORTATO.
- Domande aperte: stato del chip e comunicazione non contati; scaling perfetto assunto.
- Collegamenti: `dati/fase2_ingressi.csv`.

### `lab/rtl-fpga/script/tetti_fase2_awk.sh` (13 righe) — LETTO TUTTO
- Cosa contiene: secondo modo dei tetti, con logaritmi decimali e soglia scritta come prezzo netto per kHz.
- Decisioni con data: nessuna. Commit 14/12.
- Numeri: stessi ingressi.
- Domande aperte: nessuna.
- Collegamenti: `tetti_fase2.py`.

### `lab/rtl-fpga/script/verifica_awk.sh` (20 righe) — LETTO TUTTO
- Cosa contiene: secondo modo dei casi A e B (filtri esatti per 1 thread/MT, i 12 core host tolti) e media WaferSim.
- Decisioni con data: nessuna. Commit 14/12 (filtri corretti dopo il giro 2 del revisore).
- Numeri: 1,98 $/h, 12 core, 0,714/8 RIPORTATO.
- Domande aperte: nessuna.
- Collegamenti: `dati/velocita.csv`, `dati/risultato_awk.txt`.

---

Conteggio: 35 file LEGGI letti per intero su 35; 0 file DATI catalogati su 0; non letti: nessuno.
