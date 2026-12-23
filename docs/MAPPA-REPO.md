# Mappa del repository fenvix

Scritta il 14/12/2026 sera, sul ramo `claude/agenti` al commit `a88b622`. In italiano semplice.

**Aggiornamento del 23/12/2026:** i file del progetto precedente (agenti AI) e delle ricerche su altre idee sono stati
tolti dal ramo, insieme alle loro voci in questa mappa (sezione 5) e in `docs/mappa-repo/`. Restano le voci su FPGA, Java
e altri rami. Conteggi, cronologia, storia, errori e domande (sezioni 2, 3, 4 e da 6 a 9) fotografano il 14/12 e citano anche file
tolti. La mappa intera e quei file si leggono al commit `1060073e` (per esempio `git show 1060073e:docs/MAPPA-REPO.md`).

## 1. Come è stata fatta

- Il ramo `claude/agenti` ha **6.919 file** (circa 190 MB). Li ho divisi in tre tipi:
  - **1.273 file scritti da noi** (memo, piani, risultati, codice Go, script Python/awk/shell, piccole uscite dei calcoli): **letti per intero, riga per riga**, da 17 lettori in parallelo. Ogni lettore ha scritto una voce per ogni file.
  - **725 file di dati grezzi** (log lunghi, misure, JSON grandi, archivi .gz, immagini): **catalogati con un programma** (righe, inizio, fine, conteggi). Non letti riga per riga.
  - **4.921 pagine web scaricate come fonti** (`docs/ricerca-idee/fonti/`, 118 MB): **catalogate con un programma**: per ognuna URL, data di download, esito HTTP, titolo e quali file del repo la citano. Non lette riga per riga.
- Gli **altri 7 rami** hanno **3.021 file che non esistono su `claude/agenti`** (contando ogni contenuto una sola volta): 1.111 file scritti, **letti per intero** da altri 9 lettori; 632 file di dati, catalogati; 1.278 fonti web, catalogate.
- Regola delle etichette per i numeri: **MISURATO** = misurato da noi con un programma; **STIMATO** = calcolo nostro con ipotesi; **DICHIARATO** = detto da un venditore; **RIPORTATO** = preso da una fonte terza. Quando il file non metteva l'etichetta, il lettore l'ha scelta e ha scritto "(etichetta mia)".

### Dove sta cosa

| File | Cosa contiene |
|---|---|
| `docs/MAPPA-REPO.md` (questo) | Conteggi, cronologia, sintesi di ogni parte, storia del prodotto FPGA, altri rami, errori trovati, domande aperte |
| `docs/mappa-repo/01-*.md`, `01b-*.md`, `16-*.md` | Ramo `claude/agenti`, file FPGA e Java, **file per file**: cosa contiene, decisioni con data, numeri con etichetta, domande aperte, collegamenti |
| `docs/mappa-repo/01b-storia-fpga.md` | Storia del prodotto FPGA con citazioni `percorso:riga` (copiata anche nella sezione 6) |
| `docs/mappa-repo/20-…28-*.md` | File che esistono **solo sugli altri rami**, file per file |
| `docs/mappa-repo/fonti-altri-rami.md` | Catalogo delle 1.278 fonti web che esistono solo su altri rami |

## 2. Conteggio finale

| Dove | File | Letti per intero | Catalogati con programma | Non letti |
|---|---|---|---|---|
| `claude/agenti`, file scritti | 1.273 | 1.273 | – | 0 |
| `claude/agenti`, dati grezzi | 725 | – | 725 | 0 |
| `claude/agenti`, fonti web | 4.921 | – | 4.921 (intestazione e titolo) | 0 |
| **Totale `claude/agenti`** | **6.919** | **1.273** | **5.646** | **0** |
| Altri rami, file scritti solo lì | 1.111 | 1.111 | – | 0 |
| Altri rami, dati solo lì | 632 | – | 632 | 0 |
| Altri rami, fonti solo lì | 1.278 | – | 1.278 | 0 |

Limiti dichiarati dai lettori (onestà):
- Alcuni file quasi uguali tra loro (es. `prova.py` di exp4/exp6 rispetto a exp3, `prova_v.py`, le versioni v1-v4 dei memo Java sugli altri rami) sono stati letti come "file base intero + tutte le righe diverse" con `diff`.
- Nella cartella `lab/exp19-teraheap/` le righe `total_*` di circa 23 file `memory.stat.fine` e, sugli altri rami, 53 log ripetitivi di `pool-misura` sono stati controllati con un programma invece che letti a occhio.
- Due lettori hanno eseguito script che leggono soltanto (`lab/exp0-agenti/script/analyze.py`, `verifica_awk.sh`, i 4 awk di `lab/rtl-fpga`): nessun file scritto, stessi numeri salvati nel repo.
- Le fonti web e i dati grezzi **non** sono stati letti riga per riga: leggerli tutti vuol dire circa 50 milioni di parole. Se serve una fonte precisa, si apre quella.

## 3. Attenzione: tre cose da sapere prima di tutto

1. **Qual è "l'idea attiva" dipende dal file che leggi.**
   - `CLAUDE.md` su `claude/agenti` (riga 18, ultimo cambio 13/12): "Idea attiva: agenti AI. Prodotto: `fenvixd`…".
   - `CLAUDE.md` sui rami vecchi (`memo-e-laboratorio`, `gyetav`, `festive-planck`): "Idea attiva: Java (JVM con oggetti caldi/freddi separati). Prossimo passo: traguardo 2 sul NameNode". Alcuni lettori hanno scritto per errore che il CLAUDE.md "di oggi" dice Java: **su `claude/agenti` non è così**, l'ho controllato (`grep -n "Idea attiva" CLAUDE.md`).
   - Le istruzioni attuali del progetto (fuori dal repo) dicono: lavorare sulla simulazione dei chip su FPGA, Java "in riserva" (`lab/exp19-teraheap/RISULTATI.md`).
   - Nessun file del repo registra il passaggio a FPGA come idea attiva: `docs/rtl-fpga/HANDOFF.md` parla di "progetto nuovo".
2. **Il lavoro FPGA è tutto di una sera**: 14/12, dalle 18:01 alle 21:51 UTC. Niente codice compilato, niente misure nostre, nessun cliente sentito, nessuna spesa (sezione 6).
3. **Altri due file FPGA stanno solo sul ramo `claude/project-thread-mg53jk`** (l'altro thread che sta completando il piano): `docs/rtl-fpga/MESI-E-SOLDI.md` e `docs/rtl-fpga/VERIFICHE-PIANO.md`. Il secondo dice che **le 8 FPGA di una F2 non si parlano direttamente** ("F2 does not support peer to peer PCIe traffic directly between FPGAs"): il rischio 1 del piano si avvera. Non è ancora stato rivisto.

## 4. Cronologia in breve (10-14 dicembre 2026)

| Data | Cosa succede | Dove |
|---|---|---|
| 10/12 | Tre idee "stile Olix" (Olix = un mercato già validato attaccato in modo diverso). Scelta iniziale: togliere DRAM dagli ambienti degli agenti | `festive-planck:docs/memos/idee-stile-olix-2026-12-10.md` |
| 11/12 | Idea **Java**: JVM (ZGC) che separa oggetti caldi e freddi. Memo per investitori v1-v3, tre giri di revisione. Errori nostri trovati: dati di prova quasi tutti zeri, zram non contata (risparmi gonfiati circa 2 volte). Esperimento 1 (pageout) ed esperimento 2b (NameNode) | rami `festive-planck`, `memo-e-laboratorio`, `gyetav` |
| 12/12 | Traguardo 2 NameNode: freddo 21-27% della RAM (caso Yahoo 21,3%, MISURATO), ma serve risolvere il freddo che punta al caldo (R6). Sera: Mirco chiede "il modo diverso" sugli agenti. Esperimento 0 (−66% con compressione), pulizia GC (niente), ricalcolo (−78,5% su agente simulato). Memo mercato agenti: "No, oggi non c'è la convinzione". Prove 1-3 (exp3, exp4, exp6) | `lab/exp0-agenti`, `lab/exp3…exp6`, `docs/memos/agenti-*`, `docs/mercato` |
| 13/12 | Idea attiva diventa **agenti / `fenvixd`**. Vince la variante F (congela + swap + svuota: 8 MiB in attesa, 585 sandbox per server). Prove 4-6, tabella di marcia contro ScaleOps, piano v1 in Go (6,5-10,5 settimane, 447-700 € + 85-203 $ di macchine da approvare), codice Go `fenvix/`. Mirco ferma le misure alle 20:09. Notte: ricerca idee a giri 1-13 (2.933 fonti) | `docs/memos/fenvixd-*`, `tabella-di-marcia*`, `lab/exp7…exp9`, `fenvix/`, `docs/ricerca-idee` |
| 14/12 mattina | Sul ramo `festive-planck`: giro "OLIX" notturno, pool di memoria tra server; Mirco: "Blocca tutto a parte pool" | `festive-planck:docs/ricerca-idee/notte-14-12.md` |
| 14/12 pomeriggio | Filtro nuovo di Mirco (13:47, poi 14:06-14:16 a 4 punti). Giri W, X, Y, Z, 15, 16. Memo su runner CI (Blacksmith, gVisor, CI su GPU, lavoro rifatto 6,6-11,1%). Java: memo red flag e 12 domande; **prova TeraHeap** (16:18-18:54): con metà RAM 1,03 volte il tempo, risparmio 33% (MISURATO, ma fragile) | `docs/memos/*-14-12.md`, `lab/exp19-teraheap` |
| 14/12 18:01-21:51 | **Simulazione chip su FPGA**: memo di verifica, piano in 6 fasi, regola "prima tutto gratis", passaggio di consegne. Sera, sull'altro ramo: prezzi AWS ufficiali e verifica collegamento FPGA | `docs/memos/rtl-fpga-*`, `docs/rtl-fpga/`, `lab/rtl-fpga/`, ramo `mg53jk` |

## 5. Cosa racconta ogni parte del ramo claude/agenti

Una sintesi per gruppo, scritta da chi ha letto i file. Il dettaglio file per file (cosa contiene, decisioni con data, numeri con etichetta, domande aperte) è nel file indicato.

### File radice, piano e memo RTL su FPGA, lab/rtl-fpga

Dettaglio file per file: [`docs/mappa-repo/01-radice-fpga.md`](mappa-repo/01-radice-fpga.md)

Sintesi. Il gruppo contiene due cose diverse che stanno sullo stesso ramo `claude/agenti`:
1. I file "radice" com'erano la sera del 14/12, quando parlavano dell'idea agenti.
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

### lab/exp19-teraheap

Dettaglio file per file: [`docs/mappa-repo/16-teraheap.md`](mappa-repo/16-teraheap.md)

Sintesi (tutto il gruppo è la cartella `lab/exp19-teraheap/`, tutto datato 14/12/2026, 4 commit fra 16:57 e 18:54 UTC: 94b623f piano, a1c8747 passo 1 e script, d6fc9a4 misure e calcoli, a88b622 rilievi del revisore).
- Domanda (PIANO.md): con metà della RAM, TeraHeap (JVM di ricerca che sposta gli oggetti "freddi" della cache di Spark in un file mappato H2) fa girare un lavoro Spark entro +10% del tempo del Java normale (G1) con tutta la RAM, mentre G1 a metà RAM no? È la prova dell'idea allora attiva "Java con oggetti caldi/freddi separati".
- Autorizzata da Mirco il 14/12 alle 16:18 ("avvia", €0); Azul tolto perché Mirco ha detto no alla richiesta di prova (16:24); cgroup di memoria approvato (16:23). Piano rivisto con gstack plan-eng-review + 5 giri di revisore esterno (Claude, tipo Plan), l'ultimo pulito.
- Montaggio: una sola macchina (4 CPU, 15 GiB, niente swap, disco virtuale non NVMe, cgroup v1), Spark 3.3.0 standalone degli autori di TeraHeap, ogni giro in un cgroup nuovo con tetto T. JVM TeraHeap compilata con gcc 13 (gli autori chiedono ≤ 8.5) e allocatore modificato `MAX_PARTITIONS = 32` (necessario per H2 da 16 GiB + 32 MiB).
- Passo 1: i test degli autori passano con la JVM gcc 13 (16/17 al primo giro, 17/17 dopo correzioni) e l'H2 viene davvero usato.
- Passo 3: dati scelti = grafo PageRank da 100.000 nodi (177 MB); 300.000 nodi non finiva nemmeno con G1 a 6 GiB. Differenza dal piano: G1 a metà RAM finisce comunque, la differenza è nel tempo.
- Misure: 56 giri in 5 campagne (51 finiti, somma ranghi 100000,000000 identica in tutti). A (G1, 6 GiB, heap 4,5 GB) mediana 28,782 s su 5 giri, rumore max/min 1,149.
- Risultato (MISURATO): TeraHeap a 3,0 GiB (metà) = 1,030 × A (3/3 giri); G1 a 3,0 GiB al meglio 1,128 ×; RAM minima entro +10%: G1 4,5 GiB, TeraHeap 3,0 GiB → risparmio 33,3% (calcolato in Python e in awk, stesso numero).
- Punti deboli dichiarati nel file: G1 a 3,375 GiB = 1,104 × (un soffio sopra la soglia: se dentro il risparmio sarebbe 11%); G1 a 3,75 GiB un solo giro (1,139 ×; se dentro 20%); rumore della macchina grande quanto la soglia; 3 ripetizioni invece delle 5 chieste dal piano; un solo carico (regressione logistica non fatta); dati piccoli.
- Esito con la regola fissata prima (coordinatore, vista da Mirco): "Java vive" → sì, 1,03 ×; il numero va confermato su dati più grandi e macchina più stabile prima di usarlo con un cliente.
- Mirco (14/12, 17:17) ha deciso un solo giro di revisore esterno sul risultato e nessuna revisione esterna sul codice degli script dopo il terzo giro; revisore: 0 critici, 0 alti, 2 medi, 3 bassi, "pulito".
- Osservazione mia dai dati grezzi (non scritta in RISULTATI.md): i giri G1 falliti sono executor uccisi dal tetto 7-8 volte (fino a 9 PID di executor per giro), con molti ricaricamenti di pagine (workingset_refault_file 360-416 mila contro < 30 mila nei giri buoni). TeraHeap a 3 GiB tocca il tetto e scrive ~1 GB su disco (pagine H2 sporche fino a ~640-735 MiB), ma non viene ucciso.

### Memo e calcoli Java

Dettaglio file per file: [`docs/mappa-repo/16-teraheap.md`](mappa-repo/16-teraheap.md)

- 14/12: idea Java (JVM con oggetti freddi fuori dal GC): "va avanti con l'angolo cambiato" (Spark con cache nell'heap;
  NameNode solo banco di prova, vale 1.900-6.500 $/anno); il "red flag nessuno lo vende" non uccide l'idea, ma Azul
  diventa concorrente diretto. La prova TeraHeap, ferma quando fu scritto il memo, è stata fatta il 14/12 (qui sopra).
- Idea Java (oggi in riserva): sul cluster Hadoop più grande pubblicato (LinkedIn) la RAM liberabile delle NameNode vale per noi (quota 30%) 4.381-6.491 $/anno nel modo 1 e 1.865-4.352 $/anno nel modo 2; massimo 12.981 $/anno con quota fredda raddoppiata. La quota fredda 21,3% è MISURATA in laboratorio (lab/exp2b, caso Yahoo). Databricks ha il 49-77% delle organizzazioni Spark (dove cambiare la JVM è più difficile). Correzioni del 14/12 dopo i giri 1 e 4 del revisore esterno (dai commit).

## 6. Storia del prodotto "simulazione di chip su FPGA" (RTL su FPGA)

Fonti: repository `/home/claude/fenvix`, ramo `claude/agenti` (tutti i file), più `git log --all` e, in sola lettura
con `git show`, il ramo remoto `origin/claude/project-thread-mg53jk` (unico altro ramo che contiene file RTL/FPGA).
Citazioni nel formato `percorso:riga`. Per il ramo remoto: `mg53jk:percorso:riga`.

### 6.0 Come ho cercato (e cosa NON c'è)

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

### 6.1 Cronologia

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

### 6.2 Da dove viene e perché è stata scelta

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

### 6.3 Difficoltà dette nei file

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

### 6.4 Cosa hanno detto le revisioni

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

### 6.5 Numeri principali con etichetta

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

### 6.6 Decisioni di Mirco (con data)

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

### 6.7 Domande aperte (al 14/12 sera)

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


## 7. Gli altri rami

| Ramo | File | Primo e ultimo commit | Rispetto a `claude/agenti` |
|---|---|---|---|
| `claude/agenti` | 6.919 | – → 14/12 18:54 | Ramo di lavoro: idea agenti (`fenvixd`), ricerca idee, Java/TeraHeap, FPGA |
| `claude/project-thread-mg53jk` | 6.923 | 12/12 → 14/12 21:51 | È `claude/agenti` + 2 commit dell'altro thread FPGA: `docs/rtl-fpga/MESI-E-SOLDI.md`, `docs/rtl-fpga/VERIFICHE-PIANO.md`, `lab/rtl-fpga/dati/prezzi_aws_ufficiali_14-12.txt`, `lab/rtl-fpga/script/prezzi_aws_ufficiali.py` |
| `claude/festive-planck-nqs3n9` | 3.238 | 11/12 → 14/12 10:40 | Storia separata (nessun antenato comune). 3.008 file che non ci sono su `agenti`: tutta la linea **Java** (memo stile Olix v1-v4, memo per investitori v1-v4, exp1 pageout, exp2b NameNode, exp3 Spark), la **ricerca notturna del 14/12** (giri Q, S, T, U, V, W, Y con 30 revisioni e risposte), **pool di memoria** (`lab/pool-misura`, workflow GitHub Actions), `lab/gto-picco` (gruppi GTO olandesi), 1.282 fonti in più. 9 file con lo stesso nome ma diversi (CLAUDE.md, README, handoff, 3 memo agenti, exp0 README) |
| `claude/memo-e-laboratorio` | 893 | 11/12 → 12/12 14:05 | Storia separata. Stato del 12/12 pomeriggio: Java + primi esperimenti agenti. Tutto il suo contenuto diverso da `agenti` si ritrova anche su `festive-planck` |
| `claude/project-thread-gyetav` | 697 | 11/12 → 12/12 09:50 | Storia separata. Solo Java: NameNode, Spark, `lab/passo0-r7` (verifica della protezione in scrittura e riferimenti uscenti a 8 milioni di file) |
| `claude/project-thread-q3seng` | 258 | 12/12 → 12/12 16:13 | Parte da `agenti` vecchio (commit `76aad83`). 30 file in più: `lab/exp1-devserver` (spegnere il dev server) e `lab/exp2-radiografia` (prima misura su un'app Lovable vera, Cripry/p-5833). CLAUDE.md e 3 memo agenti in versione precedente |
| `claude/project-thread-2z5wz8` | 233 | 12/12 → 12/12 15:16 | Parte da `76aad83`. 5 file: `lab/tracce/` (scaricare e verificare le tracce Open-SWE-Traces) |
| `claude/project-thread-g23i87` | 234 | 12/12 → 12/12 15:42 | Parte da `76aad83`. 6 file: `lab/tracce/` versione corretta, con `sha256_240.txt` |

Tutti i file scritti che esistono solo su questi rami sono stati letti per intero: dettaglio in `docs/mappa-repo/20-…28-*.md`.

### 7.1 Cosa c'è solo sugli altri rami (sintesi per gruppo)

#### Gruppo 20-altri-rami1

Dettaglio: [`docs/mappa-repo/20-altri-rami1.md`](mappa-repo/20-altri-rami1.md)

File letti da tre rami remoti, NON presenti (o diversi) su `claude/agenti`: `origin/claude/festive-planck-nqs3n9` (il ramo più ricco: storia completa della linea Java + prima linea agenti + workflow di GitHub Actions del 14/12), `origin/claude/project-thread-q3seng` (stato del 12/12 sera, già orientato agli agenti) e `origin/claude/project-thread-gyetav` (stato Java puro del 12/12). Letti solo con `git show`, senza checkout.

Sintesi della storia (10-14 dicembre 2026):
- **10/12** (`idee-stile-olix-2026-12-10.md`): tre idee software "stile Olix" (Olix = chip senza HBM). Scelta: togliere la DRAM dagli ambienti degli agenti; nessuna idea scartata (Mirko).
- **11/12** (`idee-stile-olix-2026-12-11-v1..v4`, `prodotto-per-investitori-v1..v3`): si passa alla **JVM che separa caldi e freddi** (HotSpot JDK 21, ZGC generazionale). Il fondatore approva R1-R4 (ZGC, verifica a tre livelli, pagine fredde chiuse/aperte, rilettura per pagina). Tre giri di revisione esterna (un'altra AI): KEEP condizionato → KEEP non investibile → "prove 1/10, servono misure". Regola di Mirko: niente codice finché il revisore non riesce più a demolire il documento. Corretto un errore di calcolo (AWS 6-7,5%, non 10-15%); abbandonati il cloud nostro, il "cervello segreto" e la stima di mercato dall'alto (1-4 G$/anno). **Errori nostri dichiarati**: dati di prova quasi tutti zeri e zram non conteggiata → i primi risparmi erano ottimistici (circa 2×). Esperimento 1: Linux comprime davvero la memoria di ZGC (−37% netto con caldi separati e dati comprimibili, −4% con dati casuali, 0% dopo un GC completo).
- **12/12** (`idee-stile-olix.md` finale, handoff gyetav): **traguardo 2 sulla NameNode**: il freddo vale 21-27% della RSS; caso Yahoo 21,3% (disco) e 20,1% (compressione per oggetti), margini di soli 69 MB e 3,6 MB. Ma quasi tutto il freddo è "aperto" (punta a blocchi caldi): senza soluzione R6 si scende a 7-9% o 17-22%. Seconda opinione: saltare la marcatura non basta (colori a 2 bit, scritture del GC, classi/Reference). R5-R7 "decise da Claude, da rivedere". Niente esperto pagato. Obiettivo: risposta verificata a R6 entro il 31/12/2026.
- **12/12 sera** (handoff e README festive, memo agenti, `confronto-java-pagine.md`): Mirko chiede il "modo diverso" sugli agenti. Percorso: idea "pagine" (MEXT/AMD, Java resta prima) → concorrenti (TideSand, Ambar, AgentZip, SpecBox: il segnale del modello non è nuovo) → "pulizia GC" su Node: nessun guadagno (188,0 vs 190,7 MB) → **"ricalcolare invece di conservare"** (spegnere language server/watcher/dev server nelle attese): 377,6 → 81,2 MB (−78,5%, −55% vs sola compressione), CPU +36%, su ambiente simulato da noi. Regole di Mirko della sera: mai ritirarsi, una prova non basta, risultati "wow" vanno sospettati, i concorrenti sono un buon segno. Due linee aperte, nessun passo nuovo autorizzato.
- **q3seng** (12/12): CLAUDE.md già con "Idea attiva: agenti", prossimo passo prova 1. **agenti** (13/12, fuori gruppo) supera tutto: `fenvixd`, regole nuove, memo con "Cosa ha verificato/NON".
- **14/12** (festive): workflow GitHub Actions `pool-misura` (Redis/memcached in VM con swap su disco/NVMe-TCP/zswap, giro 4) e `verifica-kvm`: una linea "pool di memoria" che nei file di questo gruppo non ha memo né risultati.

Conclusioni principali: (1) la linea Java non è mai stata chiusa, si è fermata al passo 0 di R7 in attesa del "sì"; (2) il metodo "ricalcolo" degli agenti è nato qui ed è dichiarato superato su `claude/agenti`; (3) diverse decisioni (R5, R6, R7, premesse v5, scelte nei memo agenti) restano "deciso da Claude, da rivedere".

#### Gruppo 21-altri-rami2

Dettaglio: [`docs/mappa-repo/21-altri-rami2.md`](mappa-repo/21-altri-rami2.md)

Tutti i 130 file stanno sul ramo remoto `origin/claude/festive-planck-nqs3n9` (letti con `git show`, nessun checkout). Nessuno esiste su `claude/agenti`, quindi non ci sono differenze da descrivere. Il memo è in `docs/memos/`. Gli altri 129 file sono in `docs/ricerca-idee/calcoli/`: sotto sono scritti col solo nome.

**Sintesi.**
- **Memo per investitori (versione 4, 11-12/12/2026).** Descrive l'idea Java: ZGC modificato che separa gli oggetti caldi da quelli freddi e fa comprimere le pagine fredde.
  - Dichiara due errori delle prove di prima: dati quasi tutti zeri e memoria di zram non contata. Per questo i vecchi risparmi sono ottimistici.
  - Riporta il "traguardo 2" misurato su NameNode HDFS e Spark: 20-27% di RAM liberata sulla NameNode, 14-26% su Spark RDD. Sono calcoli fatti da misure: il prodotto non esiste ancora. Condizione: gestire anche i dati freddi che puntano a dati caldi, altrimenti si scende al 7-22%.
  - Risponde alla seconda valutazione del revisore ("KEEP, pre-seed non investibile"). Fissa il traguardo 1 al 31/01/2027 (≥80% del risparmio della classificazione nota, se no ci si ferma) e il traguardo 2 al 15/03/2027.
- **129 file di calcolo, tutti del 14/12/2026 ("giro OLIX" notturno).** Ogni calcolo è fatto in Python e rifatto in awk, come chiede la regola dei "due modi".
  - **Q1-Q5:** temi di ricerca idee. Spark accelerato, acquedotti, commissioni carte/ospedali/AP, inferenza disaggregata su GPU diverse, Spark motore veloce.
  - **REV_*:** verifiche dei revisori sui temi U, V, W2. GTO nei parchi d'impresa olandesi, drawback doganale USA, passkey/SMS, EHUB/CONAI, IVA estera, condoni e MDR. Secondo i messaggi di commit tutti questi temi escono "deboli" o "NON PULITO".
  - **S1-S3, R3, R8, RF, RG, RVY:** candidato "memoria a livelli DRAM+NVMe per provider KVM", più il pool di RAM tra server. Conclusioni: il pool aggiunge poco (da 2,8 a 75 volte meno dei livelli). Il risultato dipende soprattutto dalla latenza NVMe D del provider. Con le quote davvero spostate da Google/Meta (4-19%) il valore a noi scende a circa 10-50 k€/anno per 100 server, contro 88,7 k€ con il 30% del memo.
  - **T1/T2:** GPU e memoria. KV cache, GPU come cache dei modelli, SAP HANA, parco GPU misto, inferenza che segue la potenza, CI. La "regola unica" per le GPU proprie dice: a domanda ferma valgono solo l'energia, cioè 292-875 $/anno per GPU spenta. Con offload veloce la ritenzione della KV vale circa 0.
- **Collegamento con l'idea attiva (Java).** I file S2/RVY/RG mostrano che i provider VPS valgono poco per noi. Il commit "Ricerca W1" dice che la ricerca libera è arrivata da sola all'idea JVM a due heap. Le date dei file non indicano decisioni di Mirko: le decisioni scritte sono di Claude e dei revisori.

#### Gruppo 22-altri-rami3

Dettaglio: [`docs/mappa-repo/22-altri-rami3.md`](mappa-repo/22-altri-rami3.md)

Ramo letto: `origin/claude/festive-planck-nqs3n9` (solo con `git show`, nessun checkout). Nessuno dei 193 percorsi esiste sul ramo `claude/agenti` (controllato con `git cat-file -e`): nessun diff da riportare. Tutti i file sono stati aggiunti il 2026-12-14 (primo commit di ognuno, `git log --diff-filter=A`).

Sintesi. Il gruppo è il "laboratorio dei conti" della notte del 14/12/2026 (lavoro autonomo autorizzato da Mirko, registro `notte-14-12.md`). Ogni idea dei giri T, U, V, W, X, Y ha un programma Python (metodo 1) e un programma awk (metodo 2, "indipendente" o, spesso, dichiarato solo controllo aritmetico), con le due uscite salvate. Le idee contate:
- T3 (giro OLIX "libera"): Snowflake→DuckDB per dashboard, uscita da Oracle Java, pentest continui. Esito: valori per cliente piccoli (Snowflake configurato: spesso 0-500 $/anno a noi per dashboard interne).
- U1 (scarsità): software di coordinamento per gruppi GTO olandesi (tetto di potenza di gruppo). Simulazione su dati veri KIT (50 aziende tedesche, 15 min). Fee scesa da 10,8-28 M€ (vecchia stima) a 0,3-1,3 M€/anno sulla sola tariffa: "debole con condizioni". Più PJM PLC e rapporto prezzo RAM/NVMe.
- U2 (architetture storiche): drawback dazi USA (la forma "prepariamo noi + firma il broker a percentuale" è vietata; restano varianti software V1a/V2), deduzioni retailer, EDI/VAN, audit trasporti.
- U3 (pedaggi): passkey al posto degli SMS OTP, App Store web, licenze per core SQL Server/VMware. Deboli.
- V1 (soglie che crollano): rimborso IVA estera UE per PMI; V2 (colli fisici): allacci di gruppo/energy hub NL e studi EHUB; V3 (obblighi UE): CONAI export, EUDR, trasparenza retributiva. Tutte deboli.
- W1 (shock della RAM): valore di 1 GB di RAM tolto netto NVMe, JVM a due heap (idea Java) "candidato forte da provare"; W2 (esperti scarsi): pratiche edilizie/RTI pre-rogito, MDR, farmacovigilanza, studi di rete.
- X2: chi paga per software che libera risorse fisiche (depositi camion, colocation, sale operatorie, frigo).
- Y1-Y3 + "modello unico" (pool/tiering della memoria per provider VPS, concorrente AMD MEXT 3,99 $/GB/anno): RAM allocata ma non usata MISURATA su tracce Google 2011 (49%) e Alibaba 2018 (23%); valore per 100 server 1.399-26.988 $/anno (tetto) con il modello di prezzo unico.
- Le tre revisioni esterne S (pool di memoria tra server) giro 1-3: sempre NON PULITO, nessun verdetto ribaltato; si arriva a "S3 dipende da tre misure (latenza di rete per pagina su KVM, RAM bloccata reale, latenza NVMe del provider)".
- Le istruzioni dei giri Q (prodotti da 5-6 mesi anche con Claude), OLIX e OLIX da zero.
Conclusione che attraversa il gruppo: nessun candidato forte nei giri T, U, V; W1 (JVM a due heap per Spark, 1,3-4,6x meno DRAM, numeri del paper) è l'unico "forte da provare", ed è l'idea Java che Mirko aveva detto di non seguire (poi diventata l'idea attiva nel CLAUDE.md). Mirko la mattina del 14/12 ha fermato tutto tranne il pool.

Nota sulle etichette: i file usano "venditore/dichiarato", "IPOTESI", "[deduzione]", "misurato". Le riporto come DICHIARATO / STIMATO / MISURATO / RIPORTATO; dove la scelta è mia scrivo "(etichetta mia)".

#### Gruppo 23-altri-rami4

Dettaglio: [`docs/mappa-repo/23-altri-rami4.md`](mappa-repo/23-altri-rami4.md)

Sintesi. Tutti i 17 file stanno sul ramo `origin/claude/festive-planck-nqs3n9`, cartella `docs/ricerca-idee/`; nessuno esiste su `claude/agenti`. Primo commit: 2026-12-14 per tutti. Sono **revisioni esterne** scritte il 14/12/2026 da istanze di Claude che fanno da revisore severo ("trovare errori, non confermare") delle schede di idee dei giri S, T, U, V, W, Y (giro "OLIX" e "OLIX da zero"). Ogni revisione rilancia i calcoli (python3 -I e awk: quasi sempre uscite identiche), controlla numeri e frasi contro la fonte con file e riga, scarica fonti nuove con `prendi.py`, scrive un calcolo proprio in due modi, e chiude con un verdetto. **Tutte e 17 finiscono "NON PULITO"**, ma nessuna chiude un'idea senza prova: la regola "un concorrente prova la domanda, non scarta" è applicata ovunque.
- **S (pool di memoria tra server, giri 4-5):** S1 "debole, non scartato", S2 "fattibile con condizioni", S3 "dipende da tre misure" tutti sostenuti. Errori solo di lettura: X del TCP in VM 55-59 µs (non 41-55); Graph500 non prova la rete; la "quota fredda" 32-35% non è la "quota spostata" (Google ~6,4%, Meta 7-19%, 20-32% con sidecar).
- **T (giri 1-4):** "nessun candidato forte" regge. T1-A (KV cache, cuneo pause agenti) diventa più debole: Nvidia Dynamo ha già priorità/eviction per agenti; vLLM ricarica la KV in parallelo di default (ramo 0%); resta "governare la RAM dell'offload piena" (+23-51% req/s in RD002). T3-1 Snowflake→DuckDB più debole (result cache, interactive warehouse). T3-5 pentest: pagamento a percentuale senza base.
- **U1/U3 (giri 1-2):** U1-A GTO olandese da "candidato forte" a "debole con condizioni" (fee 5-13 volte troppo alta: il risparmio arriva firmando il GTO; fattore 1,21 tolto dall'ACM). Fatto utile per l'idea Java attiva: il rapporto prezzo RAM/SSD è salito (1,29-1,87×) e **rafforza** l'idea Java.
- **U2 (giri 1-3):** drawback dazi USA da "candidato forte" a "scartato nella forma scritta" (ha ragione J3: preparare per altri è riservato ai broker, decisioni CBP 1998, 2001, 2010, 2023); restano varianti deboli V1a, V2, V4 che solo un ruling CBP decide (serve il "sì" di Mirko).
- **V (giri 1-2):** V2-1 dossier GTO/EHUB da "forte" a "debole con condizioni" (consulenza una tantum ~13 M€ per giro; due rilievi del giro 2 a favore: la scan EHUB paga soprattutto strumenti di calcolo). V1 IVA estera e V3 obblighi UE restano deboli.
- **W1 (shock RAM):** l'idea A **JVM a due heap (TeraHeap) = idea Java attiva resta "candidato principale"**, etichetta proposta "candidato forte da provare"; ma il 2-8× è misurato contro Spark-SD (slide: 4,6×), bersaglio Spark (non Elasticsearch), licenza GPLv2 + parti senza licenza → modello servizio; JDK 17 verificato solo con Parallel GC; prova che decide su Spark (G1 DRAM piena vs TeraHeap metà DRAM vs G1+zswap).
- **W2 (esperti scarsi, giri 1-2):** pratiche edilizie da "forte" a "debole da riformulare"; B-progettisti (relazione tecnica integrata per i rogiti, prassi dei notai di Bologna dal 2017, non obbligo di legge) resta "il più promettente" del tema.
- **Y (MEXT/AMD, RAM ferma, prezzo RAM VPS):** errore critico: due modelli di prezzo diversi per "il 25%"; l'idea non si chiude, servono pilot e "sì" di Mirko.

#### Gruppo 24-altri-rami5

Dettaglio: [`docs/mappa-repo/24-altri-rami5.md`](mappa-repo/24-altri-rami5.md)

Sintesi. Tutti i 25 file stanno solo sul ramo `origin/claude/festive-planck-nqs3n9` (nessuno esiste su `claude/agenti`) e sono stati aggiunti tutti lo stesso giorno, 14/12/2026 (notte, circa 01:00-03:00 UTC). Raccontano il lavoro di molti sotto-agenti Claude in quella notte, con revisori esterni a giri ripetuti. Regola seguita ovunque: prima difendere, poi dare ragione al revisore solo con file e riga; nessuna idea chiusa senza prova; ogni passo con soldi, contatti o test chiede il "sì" di Mirko.
- Pool di memoria tra server (schede S1, S2, S3 + 4 giri di risposta): da "il pool aggiunge poco" a "dipende da tre misure" (D = lettura 4 KiB dell'NVMe del provider, 5-120 µs; X = rete per pagina; page fault completo). S1 candidato A "debole, NON scartato"; S2 "fattibile con condizioni" come livello veloce sopra l'NVMe, non come risparmio sul disco (costa 0-0,08 €/GB-mese contro DRAM 0,78-1,86). Unica misura TCP del kernel in VM (R8001, 2020): X ≈ 55-59 µs, 84-88 µs per fault contro 127-142 dello swap su SSD. Rischio brevetti Kove (rivendicazioni 18-19 toccano anche il candidato 1). Il valore del candidato 1 dipende anche da D e dal rallentamento accettato dal provider (88.720 €/anno caso 1; 24.400-111.469 €/anno caso 2, 100 server).
- Idea Java (W1): TeraHeap "candidato forte da provare": 1,3-4,6x meno DRAM su Spark (paper pubblicato), solo Parallel GC, JVM sotto GPLv2; Elasticsearch tolto dal bersaglio. ScaleOps (lettura di 68 testi): vende già gestione parametri JVM, ma non separa oggetti caldi e freddi.
- Giro Q (Q1-Q5): Spark con motore nativo (Gluten/Comet) acceso solo dove il risultato è identico = "candidato forte" (segmento Spark OSS gestito da sé: a noi ~21-155 k$/anno per cliente medio; EMR e Dataproc "oggi non regge", da misurare); SAS "forte sotto A"; pompe acquedotti "forte"; commissioni carte "forte con condizione"; capo linea GPU (Q4) debole perché già T2-A.
- Giro OLIX da zero: T1-T3 tutte deboli (nessun candidato forte; T1-A cuneo agenti quasi già configurazione gratuita Nvidia); U1-A GTO olandese da "forte" a "debole, regge con condizioni" (fee 0,29-0,66 M€/anno su 250 hub); U2 drawback USA: resta solo V1a, decisa da un ruling CBP (bozza scritta, NON inviata); U3-C SMS→passkey debole; V2 idea 1 da "forte" a "debole con condizioni"; V1/V3 deboli; W2 edilizia "debole, il più promettente del tema"; Y pool VPS "debole-medio, NON scartato" (modello unico di prezzo 1,20-1,32 $/GB liberato/anno, Δ da misurare in lab/pool-misura).
- Correzioni di Claude a se stesso: E2B ~120 M$ ARR scartato per errore (fonte G2005 esiste); "1,87 confermato" (RAM/SSD) ritirato; FluidMem-RAMCloud non era prova "senza RDMA" né in VM; difesa del tetto EHUB 42.000 € sbagliata.

#### Gruppo 25-altri-rami6

Dettaglio: [`docs/mappa-repo/25-altri-rami6.md`](mappa-repo/25-altri-rami6.md)

Sintesi. I 10 file stanno tutti sul ramo `origin/claude/festive-planck-nqs3n9`, cartella `docs/ricerca-idee/temi/`. Nessuno esiste su `claude/agenti` (nessun diff da fare). Tutti hanno primo commit il 14/12/2026 e sono stati scritti e corretti lo stesso giorno da istanze di Claude (ricercatori/sottoagenti), dopo 2-5 giri di revisione esterna ciascuno (`revisione-*-giroN.md` con risposte punto per punto).
- Tre famiglie di schede: **S3** (pool di RAM tra server KVM, legato al "candidato 1" memoria a livelli); **T1-T3** (giro "OLIX": architetture alternative in memoria/dati, calcolo/energia, ricerca libera, con il registro idee letto); **U1-U3 e V1-V3** (giro "OLIX da zero", senza leggere memo e registro: scarsità, architetture storiche/soglie, pedaggi, soglie per agenti, colli fisici, obblighi UE).
- Metodo comune: "5 caratteristiche OLIX", "regola severa" (se basta una configurazione del software che il cliente ha già, l'idea cade), avvocato del diavolo poi difensore, calcoli in Python + secondo modo in awk (spesso dichiarato "non indipendente" dopo la revisione), etichette fonte/deduzione/non verificato.
- Esito complessivo: **nessun candidato forte** in nessuna scheda. Nei giri di revisione quasi tutti i verdetti sono scesi o rimasti uguali: U1-A e V2-1 (energiehub/GTO olandesi) da "candidato forte" a "debole, regge con condizioni"; T3 idea 1 perde "il migliore del tema"; U3-C (passkey) perde "il migliore del giro". Nessuna idea è stata chiusa senza prova.
- Idee rimaste "deboli ma aperte": S3 pool di memoria come **modulo del candidato 1** (verdetto "dipende da tre misure": latenza 4 KiB su KVM, RAM bloccata reale di un provider medio, lettura NVMe del provider + rallentamento accettato); T1-A cuneo KV-cache per pause degli agenti; T1-B/C; T2-A parco GPU misto, T2-B inferenza che segue la potenza; T3 Snowflake→DuckDB, migrazioni con agenti, pentest; U1-A c-EMS per GTO; U2-A drawback USA forma V1a (la decide un **ruling CBP**, serve il sì di Mirko); U3-C passkey, U3-D licenze DB; V1 recupero IVA estera UE; V2 dossier GTO; V3-D recupero CONAI export.
- Collegamenti interni: U1-A e V2-1 sono quasi la stessa idea (GTO olandesi); T1/T2 condividono la "regola unica" GPU proprie (min(g,k) + energia tetto); U1-E e S3 danno dati a favore dell'idea Java/memoria a livelli (RAM salita 1,3-1,9 volte più del disco; candidato 1 VPS 88.720 €/anno a noi nel caso 1, molto meno nel caso 2).
- Tutte le prove decisive che richiedono contatti, spese, GPU o ruling sono rimandate al "sì" di Mirko.

#### Gruppo 26-altri-rami7

Dettaglio: [`docs/mappa-repo/26-altri-rami7.md`](mappa-repo/26-altri-rami7.md)

Sintesi. Questo gruppo raccoglie file che stanno solo su tre rami remoti (festive-planck-nqs3n9, project-thread-q3seng, project-thread-mg53jk), scritti tra l'11 e il 14 dicembre 2026. Raccontano tre filoni:
- **Filone Java/NameNode (11-12/12, ramo festive-planck):** esperimenti di laboratorio sull'idea attiva "JVM con oggetti caldi/freddi separati". (a) CacheService (G1, limite cgroup): con metà memoria il p999 peggiora 25-50 volte se caldi e freddi sono mescolati; separandoli (ordinati o fuori heap) torna a pochi ms, ma il p99 resta ~10-20 volte la base. (b) Esperimento 1 pageout (11/12): Linux comprime l'heap di ZGC in zram, ma senza separazione non si risparmia (+16/+28%) e un GC completo annulla tutto (0%): "la modifica al GC serve"; con dati testuali separati −37%. (c) Esperimento 2b (11-12/12): NameNode Hadoop 3.5.0 vera, 4 M file; dal 15,3% dell'esperimento 2 si arriva al 23,0% (zstd) e 27,2% (disco) con JVM regolata (SoftMaxHeapSize + MALLOC_ARENA_MAX=2); nel caso Yahoo (8 M file, 30% caldi, fonte GreenHDFS) disco 21,3%, compressione "per oggetti" 20,1% (MISURATO + calcolo). Il "44%" contro la JVM non regolata "non è il numero da vendere". Prossimo passo dichiarato: prototipo (traguardo 2).
- **Filone agenti/app builder (10-12/12):** esperimento 0 (zram nelle attese: −66% di memoria; "ricalcolo" −78,5%), esperimento 1 dev server (spegnere Vite non rompe l'anteprima finché l'utente non apre parti nuove o ricarica; riaccensione 0,5-0,7 s; RAM ~155 MiB PSS), esperimento 2 radiografia (nelle sandbox SWE quasi nessun programma resta acceso: language server 0,07%, dev server 0,22% su 10.000 traiettorie → primo cliente = app builder; app vera Lovable ~382 MiB PSS di dev server). Autorizzati da Mirco il 12/12 ("Si" al blocco 1).
- **Filone ricerca idee "OLIX da zero" (14/12):** schede W1 (shock della RAM: idea A JVM a due heap tipo TeraHeap "candidato forte da provare", prova non autorizzata; RAM non più cara dell'SSD in rapporto, ritirato l'1,87), W2 (esperti scarsi: pratiche edilizie/RTI "debole, il più promettente", MDR, condoni, rete elettrica, farmacovigilanza; fuori dal filone Java), Y1-Y3 (tiering memoria VM per provider VPS contro AMD MEXT: "candidato debole-medio, NON scartato"; modello di prezzo unico 25% del risparmio = 1,20-1,32 $/GB liberato/anno; MEXT 3,0-33 volte più caro per GB liberato; valore del Δ rispetto a zswap/DAMON/Senpai non ancora misurato).
- **Filone FPGA (14/12, ramo mg53jk):** piano di simulazione RTL su FPGA AWS F2: 21-28 settimane, 1.184,98 $; verificato che le 8 FPGA di f2.48xlarge non si parlano direttamente (rischio fase 4).
Nessuna idea viene chiusa in questi file; più volte è scritto "non chiude niente" o "NON scartato". Due file (`prezzo_mext.py`, `exp0-agenti/README.md`) esistono anche su claude/agenti con differenze di una frase.

#### Gruppo 27-altri-rami8

Dettaglio: [`docs/mappa-repo/27-altri-rami8.md`](mappa-repo/27-altri-rami8.md)

Sintesi. Tutti i 293 file stanno solo sul ramo `origin/claude/festive-planck-nqs3n9` e raccontano tre lavori diversi, tutti di Claude, dall'11 al 14 dicembre 2026:
1. **Esperimento 2b NameNode (11-12/12)**: solo gli script e la configurazione Hadoop (i risultati non sono in questo gruppo). La cartella `conf/` è la configurazione standard di Hadoop 3.5.0 copiata senza modifiche (solo `workers = localhost`). Gli script generano un fsimage sintetico (4 milioni di file, poi 8 milioni con 30% caldi "come lo studio Yahoo"), provano SoftMaxHeapSize e MALLOC_ARENA_MAX come alternative gratuite, fanno l'istantanea dell'heap, la compressione "per oggetti" (objcomp.py, commit "caso Yahoo al 20,1%") e il livello "disco" (swap su NVMe).
2. **Esperimento 3 Spark (prove l'11/12 sera, commit 12/12)**: executor Spark 4.3.0 con cache nell'heap (RDD di oggetti Java e DataFrame colonnare), ZGC generazionale, heap 6 GB. Risultato principale (README): la soglia del 20% di RSS liberata c'è solo per la cache RDD con il 10% letto (23,7% / 26,3%, due metodi); RDD al 40% 14-16%, DataFrame 7-10%. Le pagine fredde dopo l'espulsione restano fuori (0,00-0,12% tornate per RDD) e le pagine miste quasi non esistono (al contrario della NameNode, 67%); il confine freddo-caldo ha 360 riferimenti (NameNode 9 milioni). Con ZGC normale la cache RDD torna tutta in RAM al primo GC completo (serve il prodotto); la cache DataFrame resta fuori anche senza prodotto (Linux basta). Alternative gratuite misurate: SoftMaxHeapSize toglie 25-45% della RSS con poca CPU in più; l'off-heap di Spark toglie 43-45% ma costa circa 3 volte la CPU per query. Prodotto + SoftMax stimato −48% (RDD) e −55% (DF). Proiezione a 64 GB: RDD10 27-30%, 37-41% con SoftMax.
3. **Due lavori del 14/12 non legati a Java**: (a) `gha-kvm`: un runner GitHub Actions ha KVM funzionante, 2 CPU, 7,9 GB, NVMe con 5.627 IOPS e 176 µs di latenza 4k; (b) `gto-picco`: idea "gruppo GTO" (parco di aziende olandesi con contratto di trasporto di gruppo). Parte 1: senza coordinamento il picco di 20 PMI (dati KIT, 15 min) è il 70,8% della somma dei picchi, 75,5% in bolletta; il 60% della scheda non si raggiunge mai da solo. Aggiornamento verificato: l'ACM ha tolto il fattore 1,21, quindi il vantaggio naturale va al gruppo senza di noi. Parte 2: il software di coordinamento realistico porta il gruppo da 20 a 0,646 (futuro noto 0,568); valore stimato per un hub 20 x 200 kW 9.300-33.500 €/anno, a noi 2.300-8.400 €/anno; la batteria non si ripaga sulla sola tariffa.
Ogni calcolo ha un secondo metodo indipendente (exp3: hprof+zram vs Spark+lz4; GTO: awk vs Python, differenze 10⁻⁶-10⁻⁸). Nessuna decisione di Mirko è scritta nei file; tutte le scelte sono di Claude. Domande aperte principali: dati veri di un cliente (Spark), velocità del prodotto sulle partizioni fredde, quota di carico spostabile nelle PMI olandesi, disponibilità a pagare il 25%.


Nota generale: tutti i 293 file stanno SOLO sul ramo `origin/claude/festive-planck-nqs3n9` (nessuno esiste su `claude/agenti`, controllato con git cat-file). Date dei commit: script exp2b 2026-12-11/12, exp3-spark 2026-12-12, gha-kvm e gto-picco 2026-12-14.

#### A. Esperimento 2b NameNode: configurazione Hadoop e script (`lab/exp2b-namenode-20/script/`)

#### Gruppo 28-altri-rami9

Dettaglio: [`docs/mappa-repo/28-altri-rami9.md`](mappa-repo/28-altri-rami9.md)

Sintesi (872 file da 5 rami remoti, tutti letti con `git show`, senza checkout):
- **Java, NameNode (ramo project-thread-gyetav, 12-12-2026, "Passo 0 R7").** Tre note + script + risultati sull'idea attiva (JVM con oggetti caldi/freddi separati). A: nel codice di ZGC (jdk21u) la difesa "pagine fredde in sola lettura + gestore SIGSEGV" si può fare ma servono due regole: chiudere solo pagine con remembered set vuoto e ripassare tutta ogni pagina riaperta. B: la lista dei riferimenti uscenti costa 8,4 MB (ordinata) e il 96,1% delle pagine dell'heap contiene un bersaglio (rischio per R6-A); scoperto un doppio conteggio di 39,2 MB di nomi. C: rimisurata la compressione per oggetti senza doppioni: caso Yahoo 19,32% liberato, 19,16% con la lista, 19,80% togliendo il remembered set (stima): **mancano 10,4 MB (0,2% della RSS) per la soglia del 20%**; il disco fa 20,41%.
- **Pool di memoria per VM (ramo festive-planck-nqs3n9, 14-12-2026).** Misure vere su GitHub Actions: fault da RAM remota NVMe/TCP ~24 µs contro ~200 µs del disco, ma in Redis/memcached in VM la configurazione Linux gratuita (swap + memory.high) sposta già 32-42% entro il 5% di rallentamento e 56-73% a regime; la RAM remota non dà vantaggio misurabile → nel modello unico Δ = 0 per "RAM di altri server" (decisione di Claude con dati, 14-12). Ho trovato che i fault/s del README sono il doppio del vero (diviso per 30 invece di 60 s): la conclusione ne esce rafforzata.
- **Prova Java "cache" su zram (ramo festive, 11-12-2026).** 36 prove: con metà memoria l'app normale ha p99.9 55-110 ms e max fino a 211 ms; con il freddo fuori dall'heap (emulazione di una JVM che separa caldo/freddo) p99.9 2,7-14 ms e metà dei fault, ma p99 un po' più alto. `headroom.py` riduce il massimo ma alza il p99.
- **Picco elettrico (festive, 14-12).** gto-picco: controlli awk dei valori in EUR/kW per coordinare 8 o 20 utenze (batteria o spostamento carico); "solo il passato" vale circa metà di "conosce il futuro". X2 deposito EV Leeds: ricarica programmata riduce il picco del 19-66% a 7,4 kW e 52-91% a 22 kW nei siti con più sessioni.
- **Altro:** prezzi AWS ufficiali (f2 FPGA, m7i, r7i) dell'11-12 (ramo mg53jk); tracce Open-SWE-Traces (564 mila traiettorie, 30,5 GiB, senza tempi) e script di download (rami 2z5wz8 e g23i87, 12-12); script di download log Loghub (X1).
- Nessuno di questi percorsi esiste sul ramo claude/agenti (controllato con git cat-file per tutti gli 872), quindi nessun diff da riportare; le due versioni dei file in `lab/tracce/` sono confrontate tra loro.
- Metodo di lettura per i log ripetuti di pool-misura: `log.txt` e `uscita.txt` ripetono riga per riga `livelli.csv`; ho stampato le righe diverse e contato con grep che le altre fossero identiche al CSV (tutte). Per `sistema.txt` ho stampato solo le righe diverse da un modello comune (data, CPU, memoria, kernel, swap): il resto è identico.

## 8. Errori e contraddizioni trovati durante la lettura

Trovati dai lettori leggendo i file; non li ho corretti nei file originali (non era il compito).

1. **`CLAUDE.md` e idea attiva**: vedi sezione 3. Le schede `docs/ricerca-idee/temi/W1-costi-cloud.md`, `V1-*` e le revisioni Y/Z dicono cose diverse su quale sia l'idea attiva.
2. **exp0, prova `n_clf2`** (`lab/exp0-agenti/risultati_pulizia/`): il language server è morto durante il turno 17 e il README non lo dice; la media "pulizia completa" 190,7 MB è un po' favorita. La conclusione ("la pulizia non aiuta") resta. Inoltre in tutti i `watch.out` 68 file di test falliscono con `ReferenceError: Temporal is not defined`.
3. **exp9 (prova 6)**: nei log ci sono ripetizioni che `RISULTATI.md` non riporta (tratto 1: K 16, S 24; a 1x: S 25 regge, K 19 no). Il "28 contro 19" (1,47 volte) è dichiarato superato nei memo del 13/12 per 6 errori critici del banco.
4. **CVE del kernel**: `docs/ricerca-idee/calcoli/O3_*` misura 11.097 CVE in 12 mesi, quasi il doppio delle 4.600-5.840 usate in I5 e K5, che non sono state aggiornate.
5. **Calcoli rifatti in due modi che non coincidono**: I1 (clienti piccoli), J_namenode (596 GB contro 421 GiB), K1 (manca il programma awk, c'è solo l'uscita), R1_vm_in_piu, V3, Z9 (spiegati nelle voci).
6. **Revisione CEO FPGA**: scrive soglia 4,59 kHz; i dati e il ricalcolo danno 4,58 (4,583).
7. **Registro della ricerca** (`docs/ricerca-idee/registro.md`): mancano gli esiti dei giri 7, 14, W, X, Y; del giro 7 non esiste nessun file.
8. **Ramo `festive-planck`, `lab/pool-misura`**: nel README i fault al secondo sono il doppio del vero (divisi per 30 s invece di 60). Corretto, il risultato del pool viene ancora più forte a favore di swap + memory.high gratis.
9. **Nome del fondatore**: i file scrivono a volte "Mirko", a volte "Mirco".

## 9. Domande aperte più importanti (trasversali)

1. **Qualcuno paga?** In nessuna idea (agenti, Java, memoria a livelli, CI, FPGA) c'è la prova che un cliente paghi. È il buco ricorrente di tutti i memo.
2. **FPGA**: comunicazione tra le 8 FPGA (passa dalla CPU), efficienza del compilatore su un SoC grande (1,71 o 6,29 cicli per istruzione), licenza Vivado, Parendi senza SDK Graphcore, crediti gratuiti AWS. Dettaglio in 6.7.
3. **Java**: il 33% di TeraHeap regge su dati più grandi e una macchina più stabile? Il rumore della macchina (1,149) è grande quanto la soglia del 10%.
4. **Agenti / `fenvixd`**: prova 6 giro 2 mai fatta (fermata da Mirco il 13/12); prova 18 solo codice; prova "fatta in casa" (exp14) approvata ma senza risultati.
5. **Revisioni non chiuse**: memo FPGA (giro 5 non pulito), gVisor, strumenti agenti, confronto Blacksmith/Proxmox, G-0, tutte le revisioni S/T/U/V/W/Y sul ramo `festive-planck` ("NON PULITO").
