# gstack plan-eng-review: confronto dei provider di FPGA (15/12/2026)

- Skill: gstack `plan-eng-review` (SKILL.md + `sections/review-sections.md` letti per intero, più `preamble.md` e
  `checklist.md`). Sessione lanciata da un'altra (spawned): nessuna domanda all'utente; ai punti di approvazione ho
  scelto la raccomandazione, segnata "deciso da Claude, da rivedere".
- Target (scelta C, file specifico): `docs/rtl-fpga/provider/CONFRONTO-PROVIDER-FPGA.md` (commit `348d679`, ramo
  `claude/agenti`), con i programmi `lab/rtl-fpga/provider/`. Il documento NON è stato modificato; nessun altro file
  toccato, nessun commit.
- Inizio 14:37:31 UTC, fine 14:44:15 UTC del 15/12/2026 (MISURATO da `date -u`).
- Domanda tecnica: il documento confronta le cose giuste per il motore (memoria interna per le istruzioni, latenza
  dello scambio per ciclo, HBM, licenze Vivado, compatibilità del codice se si cambia piattaforma, rischio di rifare
  shell/DMA)? I numeri sono giusti ed etichettati? Le fonti dicono quello che il documento dice? Raccomandazione e
  piani B sono fondati?

## Cosa ho fatto a mano (script gstack mancanti o non adatti)

- `gstack-skill-start`: eseguito (protocollo 1). Ha creato due file-segno in `~/.gstack` (`.feature-prompted-model-overlay`,
  `.completeness-intro-seen`) come chiede il suo blocco di istruzioni; nient'altro.
- Design doc / piano CEO (`gstack-design-doc-find`, `gstack-ceo-plan-find`): nessuno trovato. Offerta di
  `/office-hours` saltata (sessione spawned, come prevede la skill).
- Brain context: "brain unreachable; no cache available". Learnings: nessuno. Aside: non installato → ricerche con
  WebSearch/WebFetch (solo termini tecnici pubblici, nessun nome del progetto).
- `gstack-plan-reality rows --phase eng`: eseguito, righe lavorate sotto. `gstack-plan-reality check`, `gstack-review-log`,
  `gstack-decision-log`, `gstack-tasks add`, piano di test in `~/.gstack/projects/...`: **non eseguiti / non salvati**,
  perché il compito dice "solo il rapporto, nessun altro file". I loro contenuti sono in questo rapporto, marcati
  "non salvato" (uscita "Report-back" della skill).
- Voce esterna (Outside Voice): Codex non installato; il ripiego nativo della skill chiede lo strumento Agent con
  sottotipo "Plan" e TaskStop, che questa sessione non ha. **Voce esterna non disponibile qui**: per `CLAUDE.md` il
  revisore esterno (altra istanza di Claude, solo file e domanda) va lanciato dalla sessione che mi ha creato.

## Fatti verificati (tabella delle premesse, fonti aperte oggi con WebFetch)

| Affermazione del documento (riga) | Fonte aperta | Esito |
| --- | --- | --- |
| F2: nessun collegamento diretto, "stage it through host memory" (64) | github.com/aws/aws-fpga/issues/819 (TrahStevAmz, 28-29/10/2026) | GIUSTA, citazione esatta |
| F2: niente PCIe peer-to-peer (64) | repost.aws, risposta accettata: "F2 does not support peer to peer PCIe traffic directly between FPGAs, which is why we recommend DPDK" | GIUSTA |
| Azure NP: chiusura 31/05/2027, "Avoid deploying new NP-series VMs", U250 (65) | learn.microsoft.com, np-family | GIUSTA |
| Azure: QSFP "not connected directly to the network" (65), citato come "Microsoft Q&A" | learn.microsoft.com/answers/1842885 | Frase giusta, ma l'autore è un **moderatore volontario**, non Microsoft (rilievo 9) |
| Alibaba f3: fino a 16 VU9P, 600 Gb/s nella scheda, 400 Gb/s ottico, niente HBM (66) | blog Alibaba 2018 | GIUSTA ("64 GB DDR per FPGA") |
| ETH HACC: 10 server U55C, server misti U250/U280/VCK5000, 2 porte da 100 Gb/s "connected to a switch" (71) | amd-haccs.io/ethz.html | GIUSTA. In più la pagina elenca 3 server con 2 U55C ciascuno e 4 server con 4 U50 |
| HACC: "Researchers from academic and industry are invited to apply" (71) | amd-haccs.io/get-started.html | GIUSTA. Nessuna regola d'uso scritta (né sì né no al commerciale) |
| ETH: "account ETH per 1 anno" (71) | amd-haccs.io/get-started.html, ethz.html | **NON trovata** nelle fonti citate (rilievo 10) |
| UIUC: switch 100 Gb/s, "down at the moment" (72) | xilinx-center.csl.illinois.edu | GIUSTA |
| Paderborn: 3 U280 per nodo, Calient S320, 100 Gb/s, "researchers from all over the world can also apply" (73) | PDF Noctua 2 (ris.uni-paderborn.de) | GIUSTA. "48 FPGA" è dedotto (80 schede = 48 U280 + 32 Intel), la pagina non lo scrive |
| Paderborn: < 3 µs, 2,5-5 µs via switch, > 120 µs host+MPI (73) | arXiv 2403.18374, sez. 3.4, fig. 4 | Numeri GIUSTI. Ma: 2,5-5 µs e > 120 µs sono per **64 byte tra 2 FPGA su 2 nodi**; > 120 µs passa da MPI su **InfiniBand** tra due host; < 3 µs è con il collegamento ottico diretto, dimensione del messaggio non scritta (rilievo 6) |
| EPCC: "each FPGA is interconnected via 100Gbps QSFP28" (74) | fpga.epcc.ed.ac.uk/overview/hardware.html | GIUSTA |
| EPCC: "free for scientific and engineering workloads", email con affiliazione (74) | è su `docs/applying_for_access.html`, non sulla pagina linkata | Frase GIUSTA, link sbagliato (rilievo 11) |
| OCT: 8 U280 (16 in arrivo), 2 × 100 Gb/s per FPGA (75) | par.nsf.gov 10341388 | GIUSTA |
| OCT: si accede tramite CloudLab (75) | stesso articolo: "The nodes that host the FPGAs are allocated via the CloudLab framework" | GIUSTA (octestbed.org non lo dice, l'articolo sì) |
| CloudLab: "should not be used for any illegal or commercial activities" (75) | cloudlab.us/aup | GIUSTA, citazione esatta |
| Licenza Alveo gratuita, schede elencate V80, U55C, U45N, X3522PV, U50, VCK5000 (79-82) | amd.com vivado-for-alveo | GIUSTA; U280 e U250 **non** compaiono; serve email aziendale e verifica |
| U280: 2.016 BRAM, 960 URAM (93) | DS963 | GIUSTA (la pagina dà i conteggi; i Mb li calcola il programma) |
| U55C: memoria interna "non letta" (94) | amd.com scheda U55C: "Internal SRAM Capacity: 43 MB", 1.304K LUT, 460 GB/s HBM | **Si poteva leggere** (rilievo 3) |
| V80: 132 + 541 Mb, 2,6 M LUT, 32 GB HBM (95-97) | DS1013 tab. 1 e amd.com scheda V80 (anche "820 GB/s", "4x QSFP56") | GIUSTA |

Conteggio premesse: 20 controllate, 16 giuste, 4 con un problema (rilievi 3, 9, 10, 11); `unverified=0` tra quelle
del documento che ho aperto. Non riaperte da me: prezzi Azure su cloudprice.net, pagine Huawei, VMAccel, S2C, InoNet,
FABRIC, Chameleon, sparecores (dati secondari, non cambiano la raccomandazione).

**Conti rifatti (MISURATO, 15/12/2026):**
```
python3 -I lab/rtl-fpga/provider/fpga_confronto.py   → U280 340,9 Mb = 42,6 MB; V80 673,0 Mb = 84,1 MB (1,97×);
                                                       1,98 $/FPGA-ora su f2.6x/12x/48xlarge; 1,65 Azure NP10s
sh lab/rtl-fpga/provider/fpga_confronto_awk.sh       → stessi numeri
diff con risultato.txt e risultato_awk.txt           → identici
python3 -I lab/rtl-fpga/piano-v4/costi_v4.py | grep 3a → "3a,78.46,129.46"
4 h × 15,84 $ / 1,0855 × 1,22                         → 71,21 € (solo la f2.48xlarge)
FPGA minime per lr10 (32,2 M istruzioni × 8 byte = 257,6 MB, memo tab. sez. 7):
  da 42,6 MB → 7 FPGA;  V80 da 84,1 MB → 2 = 168,2 MB, 3 = 252,3 MB, 4 = 336,4 MB → servono 4  (python e awk, stesso esito)
```

## Step 0: Scope Challenge

**A. Valutazione.**
- Cosa esiste già: il piano v4 ha la catena della 3a (righe 288-291: B regressione in parallelo, C 4 FPGA dello stesso
  socket, D scambi compressi, E OCT, F f2.12xlarge, G si continua) e il conto dei tetti (`script/tetti_fase2.py`) e del
  budget di scambio (`soglia_fase3.py`, 14,68 µs). Il documento riusa giustamente questi numeri.
- Lavoro minimo: un documento di confronto e una correzione proposta al piano (voce E). Il documento non propone
  codice. Niente da tagliare.
- Complessità: 4 file nel target (1 documento, 2 programmi, 1 CSV), 0 classi o servizi nuovi → sotto la soglia
  (8 file / 2 servizi): domande B saltate, come prevede la skill.
- Ricerca di "pattern nuovi": il cambio di piattaforma implica una pila di rete FPGA-FPGA; esiste già **ACCL**
  (Xilinx/AMD, github.com/Xilinx/ACCL): "a Vitis kernel and associated XRT drivers", con pile TCP/UDP per Alveo
  [Layer 1, da riusare]. Il documento non lo nomina come pezzo da riusare (vedi rilievo 2).
- TODOS.md: non esiste nel repo.
- Distribuzione: non applicabile (nessun artefatto nuovo).

**B.** Saltata (sotto soglia). **C.** Rilievi sotto; esito: **scope accettato com'è** (modo FULL_REVIEW).

**Righe di realtà** (`gstack-plan-reality rows --phase eng`, lavorate a mano; il controllo `check` non eseguito per
non scrivere file):
```
REALITY: premise-table pass 20 premesse, 4 con problema (rilievi 3,9,10,11) CONFRONTO-PROVIDER-FPGA.md:64-97
REALITY: already-done pass unico commit sul documento (348d679); nessun revert; nessun rapporto gstack precedente nella cartella provider/ git log -- docs/rtl-fpga/provider
REALITY: surface-check pass comandi citati (python3, sh) eseguiti; nessuna CLI o flag esterno da verificare CONFRONTO-PROVIDER-FPGA.md:86-88
REALITY: binding-decisions finding la regola "catena dalla meno cara alla più cara" (CLAUDE.md, PIANO-v4.md:288-291) è contraddetta dall'ordine in §4 (rilievo 1) CONFRONTO-PROVIDER-FPGA.md:107-113
REALITY: numbers finding conti del programma giusti; 78,46 € attribuito alle sole 4 h (rilievo 12); "2-4 V80" non basta a 2 e 3 (rilievo 5) CONFRONTO-PROVIDER-FPGA.md:55,112
REALITY: deferred-asks pass la richiesta del thread (scegliere il provider) ha risposta, alternativa e piani B CONFRONTO-PROVIDER-FPGA.md:36-39
REALITY: pr-count pass nessuna PR; un solo documento CONFRONTO-PROVIDER-FPGA.md:1
```

## Rilievi (voto, prova, correzione)

Formato gstack tra parentesi: ALTO = [CRITICAL], gli altri = [INFORMATIONAL]; confidenza 1-10.

### 1. ALTO — Ordine della catena sbagliato e in contraddizione con se stesso (conf. 9/10)
- Righe 107-113: "Se la misura 3a è lenta ... domanda ad AMD HACC"; poi "Piano B ... Paderborn ... EPCC. **Piano C:**
  la catena già scritta nel piano v4 (regressione in parallelo, 4 FPGA dello stesso socket, scambi compressi)".
- Riga 104-106: "la voce E ... va sostituita con AMD HACC" (cioè resta **dopo** B, C, D).
- Prova: `CLAUDE.md`: "Ogni fase ha una catena di alternative B, C, D... dalla meno cara alla più cara".
  PIANO-v4.md:288-291: B 0 € +0 g; C 0 € +2 g; D 0 € +14 g; E (OCT) +21-28 g. HACC costa più tempo di B e C
  (attesa fino a 3 settimane, riga 110, più il passaggio di piattaforma, rilievo 2). Mettere HACC prima di B-D
  rompe la regola e contraddice il punto 2 dello stesso documento.
- Correzione: §4 punto 3 → "se la 3a è lenta: prima B, C, D del piano v4 (0 €, sulle stesse F2); poi E = HACC ETH →
  Paderborn → EPCC; poi F f2.12xlarge; Piano D InoNet (spesa grande) per ultimo prima di fermarsi". Facoltativo:
  la domanda ad AMD può partire **in parallelo** a B-D, per non perdere le 3 settimane di attesa (chiede il sì di Mirco:
  contatto esterno).

### 2. ALTO — Manca il costo di cambiare piattaforma: shell, DMA, rete, flusso di sintesi (conf. 8/10)
- Righe 107-108: "Lì il motore usa le porte a 100 Gb/s tra le FPGA." Nessuna stima in giorni, nessun elenco di cosa
  si rifà. La voce E del v4 aveva "+21-28 g"; la sostituta non ha né tempo né costo.
- Prova: il piano v4 è scritto sul kit AWS (PIANO-v4.md fase 3: "Integrazione con la shell F2: CL, DMA, caricamento
  delle istruzioni", 3 g; 3a: circuito di misura con "il modello della shell AWS"). Le porte a 100 Gb/s delle Alveo si
  usano con una pila di rete; quella misurata da Paderborn è ACCL, che è "a Vitis kernel and associated XRT drivers"
  (github.com/Xilinx/ACCL): un'altra shell, un altro runtime host, un altro flusso di build. La V80 (Piano D) è Versal:
  architettura e flusso diversi ancora. Cosa invece si porta senza cambi (MISURATO con grep): il codice di fase 1
  (`lab/rtl-fpga/fase1`: compilatore, FNX-IR, banco, 14 file .py, 1 .cpp, 1 .scala) non contiene riferimenti ad AWS,
  XDMA o XRT; il core RTL non esiste ancora.
- Correzione: aggiungere una riga "Passaggio da F2 ad Alveo": riusabile = compilatore, FNX-IR, modello software, core
  RTL (se scritto senza legarlo alla shell); da rifare = interfaccia con la shell (Vitis/XRT invece della CL AWS),
  runtime host, DMA, pila di rete (riusare ACCL, non scriverla), vincoli e sintesi; stima in giorni (STIMATO) e
  scrivere nella voce E "+X g". Regola utile per la fase 3: tenere il core separato dalla shell con un'interfaccia
  nostra, così il passaggio costa solo lo strato esterno.

### 3. MEDIO — Memoria interna della U55C "non letta", ma è pubblica (conf. 9/10)
- Riga 94: "U55C | ETH HACC, VMAccel | non letta".
- Prova: scheda AMD U55C (amd.com, a-u55c-p00g-pq-g): "Internal SRAM Capacity: 43 MB", "1,304K" LUT, HBM "16 GB",
  "460 GB/s" (DICHIARATO da AMD). È la FPGA della prima alternativa raccomandata, quindi la riga più importante della
  tabella è vuota. `CLAUDE.md` (13/12): "non l'ho verificato" non si scrive quando la verifica si poteva fare.
- Correzione: riempire la riga (43 MB DICHIARATO; stessi LUT della U280 e della VU47P) e aggiungere la U55C al CSV e
  ai due programmi.

### 4. MEDIO — La colonna HBM mostra la capacità; per il motore conta la banda (conf. 8/10)
- Righe 90-95: "HBM | 16 GB / 8 GB / 16 GB / 32 GB".
- Prova: memo `rtl-fpga-verifica-14-12.md`, sez. 7: su 1 FPGA "la banda HBM lo ferma a 2,14 kHz" (tetto HBM = banda /
  byte di istruzioni fuori dalla memoria interna). lr10 ha 257,6 MB di istruzioni: 8 GB della U280 non sono mai un
  limite. Bande: VU47P, U280, U55C 460 GB/s (memo; DS963; scheda U55C); V80 "820 GB/s peak" (scheda AMD V80).
- Correzione: aggiungere la colonna "banda HBM" e una riga di lettura: "a parità di banda (460 GB/s) U280/U55C e VU47P
  hanno lo stesso tetto HBM; la V80 ha 1,78 volte la banda" (820/460, da far calcolare al programma).

### 5. MEDIO — Manca "quante FPGA servono insieme"; il Piano D con 2-3 V80 non contiene lr10 (conf. 8/10)
- Riga 112: "comprare un server con 2-4 V80". La tabella non dice quante FPGA si possono prenotare insieme.
- Prova (calcolo sopra, python e awk): lr10 con efficienza media = 257,6 MB di istruzioni → servono almeno **7** FPGA
  da 42,6 MB (VU47P, U280) e almeno **4** V80 (2 = 168,2 MB; 3 = 252,3 MB < 257,6). Il conto del memo (47 kHz) è
  fatto con 8 FPGA.
- Correzione: colonna "FPGA prenotabili insieme" (Paderborn 48 U280; ETH almeno 10 server U55C più 3 server con 2 U55C,
  regole di prenotazione da chiedere; EPCC non scritto; OCT 8); Piano D → "4 V80 (2-3 solo per SoC medi)".

### 6. MEDIO — "< 3 µs" contro "14,68 µs per ciclo" confronta due cose diverse (conf. 8/10)
- Righe 46-48 e 73.
- Prova: arXiv 2403.18374 sez. 3.4: "< 3 µs" è un messaggio tra **2** FPGA con collegamento ottico diretto (dimensione
  non scritta); con lo switch Ethernet "2.5 to 5 µs for small 64 Byte messages". Il budget 14,68 µs (PIANO-v3 "Vincolo
  F2") è per **tutto** lo scambio di un ciclo tra 8 FPGA. A ETH le porte vanno "to a switch" (amd-haccs.io/ethz.html):
  il numero giusto lì è 2,5-5 µs, non < 3. Inoltre "> 120 µs passando dagli host con MPI" è MPI su InfiniBand tra due
  nodi: non dice nulla del percorso di F2 (stesso host, PCIe), e chi legge la tabella può pensarlo.
- Correzione: "un messaggio da 64 byte tra 2 FPGA: < 3 µs diretto, 2,5-5 µs via switch (RIPORTATO); lo scambio
  completo tra 8 FPGA per ciclo non è misurato (STIMATO: sotto i 14,68 µs se i messaggi partono in parallelo)";
  accanto a "> 120 µs" scrivere "MPI tra due nodi via InfiniBand, non confrontabile con F2".
- Nota a favore del documento: il piano v3 mostra che con uno scambio di 2-10 µs il traguardo di efficienza passa
  solo da ≤ 4,81 a ≤ 4,22; quindi la scelta "restare su F2 e misurare prima" è tecnicamente fondata.

### 7. BASSO — Licenza: "a differenza della VU47P di F2" è impreciso (conf. 8/10)
- Righe 81-82, contro la riga 64 dello stesso documento ("Vivado con licenza VU47P nell'AMI, senza costo in più").
- Prova: anche la licenza VU47P è gratis; la differenza vera è **dove** si usa: quella AWS solo sulle macchine AWS
  (a pagamento: m7i nella 3a e in fase 3, PIANO-v4), quella Alveo su qualsiasi macchina, dopo verifica dell'email
  aziendale. U280 e U250 non sono nell'elenco AMD: per Paderborn ed EPCC gli strumenti vengono dal cluster.
- Correzione: riscrivere così, e dire per quali schede vale.

### 8. BASSO — Rapporto LUT della V80 non fatto dal programma (conf. 7/10)
- Riga 97: "il doppio dei LUT (2,6 milioni contro 1,3)". Il conto (2.600/1.304 = 1,99) non è nel programma;
  `CLAUDE.md`: ogni calcolo da un programma salvato e rifatto. Correzione: aggiungere LUT al CSV e ai due programmi.

### 9. BASSO — La fonte Azure è un moderatore volontario, non Microsoft (conf. 9/10)
- Riga 65: "([Microsoft Q&A, 2024] ...)". Prova: la pagina indica l'autore come "Volunteer Moderator". Correzione:
  "risposta di un moderatore volontario su Microsoft Q&A (non ufficiale)". Non cambia l'esclusione di Azure (chiude il
  31/05/2027, fonte ufficiale).

### 10. BASSO — "account ETH per 1 anno" non è nelle fonti citate (conf. 6/10)
- Riga 71. Prova: amd-haccs.io/get-started.html ed ethz.html non parlano di durata (letti oggi; cercato anche con
  WebSearch). Correzione: citare la fonte o togliere "per 1 anno".

### 11. BASSO — EPCC: la frase sull'accesso gratuito sta su un'altra pagina (conf. 9/10)
- Riga 74. "free for scientific and engineering workloads" e "email con affiliazione" sono su
  `fpga.epcc.ed.ac.uk/docs/applying_for_access.html`, non sulla pagina hardware linkata. Correzione: aggiungere quel link.

### 12. BASSO — "4 h di f2.48xlarge, 78,46 €" (conf. 9/10)
- Riga 55. Prova: `costi_v4.py` → 3a = 78,46 € per tutta la fase (simulazione e sintesi su m7i comprese); le sole 4 h
  di f2.48xlarge sono 71,21 € (4 × 15,84 / 1,0855 × 1,22). Correzione: "fase 3a, 78,46 € stimati, di cui 71,21 € per
  4 h di f2.48xlarge".

Rilievi soppressi (confidenza ≤ 4, solo appendice): nessuno.

## Sezione 1. Architettura

Rilievi: 1 (ALTO), 2 (ALTO), 5 (MEDIO). Il documento non introduce un modulo o un confine nuovo: il "progetta due
volte" non si applica, salvo la regola proposta nel rilievo 2 (core separato dalla shell con un'interfaccia nostra).

Flusso della decisione come dovrebbe essere dopo le correzioni:
```
 fase 3a su F2 (f2.48xlarge, 4 h) ── scambio 8 FPGA per ciclo ≤ 14,68 µs? ──sì──► fase 3-4 su F2 (piano v4)
                                        │no
                                        ▼
        B regressione in parallelo (0 €, +0 g) ─► C 4 FPGA stesso socket (0 €, +2 g) ─► D scambi compressi (0 €, +14 g)
                                        │ancora no
                                        ▼
        E HACC ETH (U55C, switch 100G, ACCL su XRT; +attesa ≤ 3 sett. + passaggio di piattaforma, giorni da stimare)
            └─ no / niente risposta ─► Paderborn (U280, ottico) ─► EPCC
                                        ▼
        F f2.12xlarge (17,80 €)  ─►  Piano D: 4 V80 da comprare (decisione grande di Mirco)  ─►  G si continua (4 mesi)
 (domanda ad AMD facoltativa in parallelo a B-D, con il sì di Mirco)
```
Guasto realistico nuovo: la piattaforma di ricerca dà la misura buona ma non ospita il prodotto (rischio 2 del
documento, scritto bene). Coperto come rischio, non come test.

Disposizioni: 1 e 2 → correzione raccomandata (deciso da Claude, da rivedere); 5 → idem.

## Sezione 2. Qualità

Rilievi: 3, 7, 8, 9, 10, 11, 12 (MEDIO e BASSI). Etichette: quasi tutte presenti e corrette; "MISURATO dal listino"
segue la convenzione del piano v3 (Price List API = MISURATO), non è un errore. Struttura chiara: risposta prima,
tabella, rischi. Disposizioni: tutte → correggere il testo (deciso da Claude, da rivedere).

## Sezione 3. Test (qui: controlli dei numeri e delle fonti)

```
CONTROLLI                                         ESITO
[+] fpga_confronto.py / _awk.sh
  ├── [★★★ TESTED] U280, V80 memoria, $/FPGA-ora   rilanciati, identici ai file salvati
  ├── [GAP]        U55C assente dal CSV              (rilievo 3)
  ├── [GAP]        LUT e banda HBM assenti           (rilievi 4, 8)
  └── [GAP]        FPGA minime per lr10              (rilievo 5; conto fatto qui in python e awk)
[+] Fonti
  ├── [★★★ TESTED] 20 affermazioni aperte oggi       16 giuste, 4 da correggere
  └── [GAP]        prezzi e pagine secondarie        non riaperte (Huawei, VMAccel, S2C, InoNet, cloudprice)
COPERTURA: 2/6 controlli completi
```
Piano di test (non salvato in `~/.gstack`, per il vincolo "solo il rapporto"): aggiungere al CSV le righe U55C
(43 MB DICHIARATO, LUT 1.304K, 460 GB/s), VU47P (dal memo), LUT e banda HBM per ogni chip; far stampare ai due
programmi rapporto LUT, rapporto banda e FPGA minime per 257,6 MB; il secondo modo (awk) deve dare gli stessi numeri.
Valore: protegge i numeri delle righe 90-97 e del Piano D; fallisce se una riga del CSV cambia senza aggiornare il testo.

## Sezione 4. Prestazioni

Rilievi 4 (banda HBM) e 6 (latenza per ciclo). Scala: scambio per ciclo di 8 FPGA, budget 14,68 µs (STIMATO, v3);
messaggi da 64 byte 2,5-5 µs via switch (RIPORTATO). La quantità di dati per FPGA per ciclo su lr10 non è nota
(dipende dalla divisione del grafo, fase 2): segnato come sconosciuto, non inventato.

## Voce esterna

Non disponibile in questa sessione (Codex non installato; strumenti Agent/TaskStop assenti). Nessuna copertura
esterna, nessun "pulito" registrato. Da lanciare dalla sessione madre, come vuole `CLAUDE.md`.

## Registro delle decisioni (deciso da Claude, da rivedere)

| ID | Rilievo | Scelta | Stato |
| --- | --- | --- | --- |
| R1 | 1 | Riordinare la catena (B, C, D prima di HACC); domanda ad AMD in parallelo solo con il sì di Mirco | approvata dalla regola spawned, da rivedere |
| R2 | 2 | Aggiungere la riga "passaggio di piattaforma" con giorni STIMATI e riuso di ACCL | idem |
| R3 | 3, 4, 5, 8 | Completare CSV e programmi (U55C, LUT, banda HBM, FPGA minime) | idem |
| R4 | 6 | Riscrivere il confronto delle latenze | idem |
| R5 | 7, 9, 10, 11, 12 | Correzioni di testo e link | idem |

Approval readiness: PASS (R1-R5, decisioni automatiche della sessione spawned). Il contatto con AMD in R1 resta
fuori: è un contatto esterno (caso 2 di `CLAUDE.md`), chiede il sì di Mirco.

## NON nello scope
- Riaprire prezzi e pagine dei provider secondari (Huawei, VMAccel, S2C, InoNet, FABRIC, Chameleon): non cambiano la raccomandazione.
- Stimare i giorni del passaggio di piattaforma: lo fa chi corregge il documento (rilievo 2).
- Il prodotto su piattaforme collegate (rischio 2 del documento): decisione di prodotto, non di questo confronto.

## Cosa esiste già
- `lab/rtl-fpga/script/tetti_fase2.py`, `soglia_fase3.py`, `lab/rtl-fpga/piano-v4/costi_v4.py`: riusati dal
  documento, corretti. ACCL (Xilinx, XRT/Vitis): da riusare per la rete, non da riscrivere.

## Modi di guasto
- Si chiede ad AMD prima di provare B-D → settimane perse (rilievo 1): oggi non coperto, visibile solo dopo.
- Si sceglie HACC senza contare il passaggio di shell → la fase 4 slitta senza che il piano lo dica (rilievo 2):
  **lacuna critica** (nessuna stima, nessun controllo, si vedrebbe solo in ritardo).
- Si comprano 2-3 V80 → lr10 non entra (rilievo 5).

## Parallelizzazione
Lavoro sequenziale su un solo documento: nessuna opportunità di parallelizzazione.

## Compiti (non salvati come JSONL)
- [ ] T1 (P1, umano ~1 h / CC ~10 min) — riordinare §4 (R1). Verifica: rileggere contro PIANO-v4.md:288-291.
- [ ] T2 (P1, umano ~3 h / CC ~30 min) — riga "passaggio di piattaforma" con stima (R2).
- [ ] T3 (P2, umano ~1 h / CC ~15 min) — CSV e programmi (R3). Verifica: `python3 -I fpga_confronto.py` = awk.
- [ ] T4 (P2, umano ~30 min / CC ~5 min) — latenze (R4).
- [ ] T5 (P3, umano ~30 min / CC ~5 min) — testo e link (R5).

## Decisioni non risolte
Nessuna dentro questa revisione. Fuori: il sì di Mirco per contattare AMD (se si vuole farlo in parallelo).

## Riepilogo
- Step 0: scope accettato com'è. Righe di realtà: 7/7 scritte, 0 premesse non verificate.
- Architettura: 3 rilievi. Qualità: 7. Test: diagramma fatto, 4 lacune. Prestazioni: 2 (4 e 6, contati anche sopra).
- Per voto: **0 CRITICI, 2 ALTI, 4 MEDI, 6 BASSI.**
- Modi di guasto: 1 lacuna critica. Voce esterna: non disponibile. Parallelizzazione: nessuna.
- Raccomandazione del documento ("restare su F2, misurare prima, togliere OCT"): **tecnicamente fondata** e con fonti
  giuste; da correggere l'ordine dei piani B e il costo del cambio di piattaforma prima di proporla al piano.

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 0 (non registrata qui) | — | — |
| Outside Review | nessuno | Independent 2nd opinion | 0 | unavailable | — |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 1 (non salvata nel registro gstack) | ISSUES OPEN | 12 rilievi (2 ALTI), 1 lacuna critica |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | — | — |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | — | — |

**OUTSIDE COVERAGE:** nessun fornitore; fase plan-review; non disponibile (Codex assente, Agent/TaskStop assenti); nessun rilievo.

**VERDICT:** nessuna revisione CLEAR — eng review required (dopo le correzioni, con revisore esterno nuovo).

NO UNRESOLVED DECISIONS
