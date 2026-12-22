# A2, giro 8c: revisione del codice dei passi 2-5 (gstack `review`, full review, `--all-specialists`)

Revisore indipendente. Diff: `git diff ead813e4 9572a363 -- lab/rtl-fpga/fase3a/a2/ lab/rtl-fpga/fase3a/conto/`.
Piano di riferimento: `docs/rtl-fpga/fase3a/a2/PIANO-A2.md` v8, sez. 2, 3 e 4 (passi 2-5). Non ho letto i file
`gstack/08*.md` (come chiesto). Non ho cambiato nessun file del repo tranne questo; temporanei in `/tmp/a2-rev8c/`.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (comandi eseguiti, uscite in `/tmp/a2-rev8c/`):**
  - le 4 prove del diff passano: `prova_impacchetta.py` (anche con il 64 core), `prova_verdetto.sh` (85 s),
    `prova_otto.sh`, `prova_righe.sh`, tutte con uscita 0;
  - `impacchetta.py` sul 64 core vero (`/tmp/a2/c64/rocket.fnx`, sha256 `cc58e7341675cf68`, solo letto): 2.048
    contatori in 128 registri (mbus) e 192 in 12 (sbus), 2 lasciati come sono, operazioni +2.380 (= 2.240 `extract`
    + 140 `concat`); `uguali.py --solo-struttura` dice uguale (1.548.772 nodi abbinati);
  - `uguali.struttura` con 4.000 mutanti a caso del caso a mano (argomenti, interi, next, scritture, uscite, valori
    iniziali, ognuno riletto da `fnx.py`): **nessun FNX-IR diverso passa**. 2.463 presi; i 236 che passano sono
    tutti uguali al testo di partenza (il cambio a caso aveva rimesso lo stesso valore);
  - l'abbinamento dei registri `anticipa/<n>` per ordine (divisione (a)) sul 64 core vero: oggi e A2 hanno tutti e
    due 1.457 letture anticipabili dopo `catene_mux`, e nello stesso ordine hanno la stessa memoria e lo stesso
    cono dell'indirizzo (impronta del cono, con `extract` del registro nuovo letto come il suo contatore): 0 diverse;
  - `misura.py` sul caso a mano (22 compilazioni, pochi secondi), con una divisione di oggi in cui i 16 contatori
    di un gruppo hanno lo stesso padrone: tutte le 22 escono con 0; A2 (a) ha 2 registri nuovi e la stessa km1 in
    a0, a1, a2; in (b) il secondo k riusa la divisione salvata (`metodo fissa (divisione riusata da div-A2-s1.pkl)`,
    stessa km1 e stessa matrice fra k 96 e k 80); `parole_conto_mio` = `parole_scambiate` in tutte; con la divisione
    vera del caso a mano (contatori in FPGA diverse) A2 (a) si ferma con `MISURA SI FERMA ... [4, 6, 7]`;
  - catena intera sul caso a mano: 22 uscite di `misura.py` → `righe.py` (22 righe, uscita 0) → `verdetto.py`
    (uscita 0, verdetto stampato);
  - `otto.py --matrice` su un'uscita vera di `misura.py`: scrittore 256 B, lettore più carico 192 B, medio 72 B,
    uguali al mio conto fatto da capo con i blocchi da 64 B;
  - `otto.py` e `otto.awk` **senza** `--matrice`, contro la versione di `ead813e4` sulla corsa vera: awk identico;
    python con gli stessi numeri, cambiano solo il testo della riga "Byte per ciclo" e la riga nuova `TX_NS`;
  - due mutanti miei di `verdetto.py` presi dalla prova (rumore del seme con `abs`; t_x minimo sul pesante invece
    che sul leggero); uno sfugge (rilievo B1);
  - le prime uscite vere della serie in corso (`risultati/a2-misura/`, solo lette): oggi k 96 (a) a0 dà 34.865
    parole e VCPL 5.376 → 5.135, come la fase 2; A2 k 96 (a) a0 dà 20.165 parole (la stima) e `vcpl_senza_sposta`
    5.058 (come il prototipo del revisore del giro 2), con `5.058` preso dalla FPGA 3 spostata e tenuta.
- **Verificato leggendo il codice:** `compila_fpga.py` (r. 210-230, 237-241, 276-288), `dividi_fpga.py` (fissa,
  seme di serie 1, `blocco_pozzo` per nome), `anticipa.py` (nomi `anticipa/<id>`), `catene_mux.py` (rinumera:
  per questo serve l'abbinamento per ordine), `sposta.py` e `test_sposta.py` r. 324-325 (`vcpl_prima`),
  `interprete.py` e `ops.py` (`concat` con il primo argomento ai bit alti, `extract` dal bit `interi[0]`).
- **NON verificato:**
  - `uguali.py` completo sul 64 core (10 min): non l'ho rilanciato; c'è l'uscita salvata
    `risultati/a2-uguali-64core.txt` (20 semi × 20 cicli, uguale);
  - `misura.py`, `corse.sh` e `compila_fpga` sul 64 core (come chiesto); che una FPGA con lo spostamento tenuto dia
    `vcpl_senza_sposta` giusto l'ho visto solo nell'uscita vera di A2 a0, non con una prova mia;
  - `mutanti_verdetto.py` intero (30 min): ho letto l'uscita salvata (62 su 62, con la prova sul programma vero
    prima dei mutanti) e ne ho rifatti 4 a mano;
  - la skill non ha girato come vuole lei: in questa istanza **non c'è lo strumento Agent**, quindi i 10 specialisti
    e la revisione dei casi limite li ho fatti io, nello stesso contesto, uno dopo l'altro (non sono indipendenti);
    Codex non è installato (`CODEX_MODE: not_installed`). Secondo le regole della skill la revisione è quindi
    "incompleta" (`completed:false` nel registro). Il revisore esterno lo deve lanciare chi mi ha chiamato.

## Esito: PULITO

| Voto | Rilievi |
| --- | --- |
| CRITICO | 0 |
| ALTO | 0 |
| MEDIO | 0 |
| BASSO | 4 (B1, B2, B3, B4) |

Nota sul voto di B2: con le parole della skill gstack è "CRITICAL" (contratto della riga di comando rotto: il
commento promette uscita 2, il programma esce con 1). Con la scala del progetto è BASSO, perché l'unico
utilizzatore (`righe.py` r. 46) si ferma con qualsiasi uscita diversa da 0 e nessun numero sbagliato arriva al
verdetto. `gstack-review-precision gate` l'ha tenuto (confidenza 9/10). Lo scrivo così perché chi legge possa
decidere.

## Risposte alle domande principali

1. **`impacchetta.py` fa la trasformazione del piano senza cambiare il circuito? Sì.** Nomi, gruppi (in ordine di
   indice, 16 per volta, i larghi esclusi dopo il controllo degli indici), bit j = contatore 16 n + j, valore
   iniziale, `concat` con il bit alto per primo, una lettura → `extract` del suo bit, i 6 controlli che fermano
   (tutti provati dal caso a mano). Sul 64 core: 140 registri nuovi e struttura uguale; la simulazione salvata dà
   uguale.
2. **`uguali.py` prenderebbe ogni trasformazione sbagliata? Sì, non ho trovato un FNX-IR sbagliato che passa.**
   La mappa vecchio → nuovo è unica nei due versi, parte da tutte le radici (next per nome, ogni bit del `concat`,
   scritture nel loro ordine, uscite nel loro ordine), confronta operazione, larghezza, interi e argomenti, e ogni
   coppia abbinata ha la stessa larghezza (ingressi e registri per nome, con larghezza controllata nelle
   dichiarazioni). Le dichiarazioni sono confrontate tutte (registri non contatori, memorie, registri nuovi, niente
   in più). Prova: 4.000 mutanti a caso, nessuno diverso passa; i 15 mutanti del piano sono tutti presi.
3. **`misura.py` misura quello che dice il piano? Sì.**
   - (a): divisione di oggi (KaHyPar seme 1 su `anticipa(catene_mux(f))`) fissata per nome; registri nuovi nella
     FPGA dei loro contatori, con fermata se sono in FPGA diverse; `anticipa/<n>` abbinati per ordine (provato
     giusto sul 64 core, 1.457 su 1.457); a1/a2 mescolano l'ordine e cambiano i nomi giusti (contatori in oggi,
     registri nuovi in A2) e `fissa_per` torna al nome vecchio;
   - (b): seme 1/2/3 di KaHyPar, la divisione del primo k salvata e riusata dal secondo (provato);
   - parole: lo stesso conto del compilatore, con il controllo `ATTENZIONE`; matrice = `info['coppie']` con la riga
     dello scrittore; VCPL con lo spostamento = `info['vcpl']`, senza = per ogni FPGA `vcpl_prima` se lo spostamento
     è tenuto, se no il VCPL di prima (giusto anche quando una FPGA è provata e non tenuta);
   - oggi (a) a0 = oggi (b) seme 1: stesso FNX-IR, stesso seme, stesso `alfa`; l'uscita vera lo conferma (34.865 e
     5.376 come la fase 2).
4. **`otto --matrice` e `righe.py` danno i numeri giusti all'ingresso del verdetto? Sì.** Blocchi da 64 B per
   coppia, scrittore = riga più pesante, lettore più carico = colonna più pesante, medio = media delle 8 colonne;
   `lo` con il medio, `hi` con il più carico; `TX_NS` a precisione piena; python e awk uguali (prova); `righe.py`
   prende il VCPL con lo spostamento e i due t_x, controlla l'intestazione, `ATTENZIONE` e le 22 compilazioni.

## Rilievi del giro precedente sul verdetto: chiusi

| Rilievo | Chiuso? | Prova |
| --- | --- | --- |
| 07c R1: i mutanti senza la prova sul programma vero | Sì | `mutanti_verdetto.py` r. 88-92; uscita salvata: "programma vero: PROVA VERDETTO: OK" |
| 07c R2: `abs`, avviso sempre, k sconosciuto | Sì | casi 19, 21, 23 di `prova_verdetto.sh`; mutanti M17f, M36b, M38b presi; il mio `abs` preso (`sbneg.txt`) |
| 07c R3: avviso e "18 %" | Sì | avviso solo per gli insiemi (a) (r. 210-213); il "per caso" usa il rumore d'ordine di ogni circuito: caso 20 dà 16,61 % |
| 07c R4: non UTF-8, VCPL subnormale | Sì | r. 56-59, 77-80 e 118-119; casi 23 (`1e-310`, byte `\xff`) |
| 07b MEDIO 1: "18 %" sbagliato | Sì | commento r. 29-31 ora "17-23 %" solo per il caso "rumore d'ordine solo in A2"; con tutti e due a 0 il programma dà 10,02 % (mia corsa sul caso a mano), come il conto a mano del giro 7 |
| 07b MEDIO 2: chi stampa 375 MHz, senza spostamento, lr10 | Sì | piano sez. 3 e passo 5: `otto.py`; `otto.py --matrice` li stampa (vedi però B4 per lr10) |
| 07b BASSO 1-5 | Sì | casi 18, 21, 22, 23 e `TX_MIN_NS`; mutanti M14b-e, M17g, M17h, M36c, M39, M40, M41, M42 presi |

## Confermati (provati giusti)

1. Ordine dei bit e posti: `concat` con `reversed(ids)` (impacchetta r. 140) e `nodo[2][len(cs) - 1 - j]` (uguali
   r. 117) contro `ops._concat` (primo argomento = bit alti) e `extract` r. 113 di `ops.py`.
2. Id nuovi dopo tutti gli id vecchi (impacchetta r. 99), ordine topologico riletto da `fnx.leggi_testo` (r. 161).
3. Il caso a mano del piano (17 da 1 bit e uno da 4 bit in mezzo) dà 2 registri (16 e 1 bit), `count_5` al bit 4,
   `count_17` al bit 0 del secondo.
4. `uguali.struttura` non ha buchi sui mutanti a caso (sopra) e prende i 15 mutanti del piano e i 2 del 64 core.
5. Abbinamento `anticipa/<n>` per ordine giusto sul 64 core (sopra). Con a1/a2 gli id delle operazioni non cambiano
   (`catene_mux` numera prima ingressi, registri e memorie, poi le operazioni), quindi i nomi `anticipa/<n>` sono
   gli stessi di a0.
6. Riuso della divisione (b) fra i k: stessa km1 e stessa matrice (caso a mano).
7. `vcpl_senza_sposta`: logica giusta (r. 192-193) e coerente con l'uscita vera di A2 a0 (`3:5058->tenuto
   2:4605->no` → 5.058).
8. `otto.py --matrice`: numeri uguali al mio conto; senza l'opzione i numeri di oggi restano gli stessi.
9. `righe.py`: righe = VCPL + `TX_NS` di `otto.py` (prova e mia catena intera); si ferma se manca un file, se
   l'intestazione è sbagliata o se c'è `ATTENZIONE`.
10. Verdetto: prova e mutanti come sopra; la mia catena intera sul caso a mano dà un verdetto stampato.
11. Sicurezza: nessun `shell=True`; `subprocess.run` con lista; i `pickle` letti sono file della misura stessa.

## Rilievi

### B1 — BASSO. La prova del verdetto lascia passare un errore nel "per caso" di A2 (b)

- Dove: `a2/prova_verdetto.sh` r. 157, `percaso $T/asim.txt 16.0 17.5` (tolleranza larga).
- Prova: mutante X3 in `verdetto.py` r. 185, A2 (b) con il rumore d'ordine di oggi invece di quello di A2:
  `a2b = [mg(r.gauss(0, sb) + r.gauss(0, sa)) ...]`. `prova_verdetto.sh` sul mutante esce con 0 (`X3 SFUGGE`).
  Sull'ingresso `asim` il programma stampa **16,61 %**, il mutante **17,38 %**: tutti e due dentro 16,0-17,5.
  (Era già scritto come trappola nelle learnings di gstack, `a2-percaso-tolleranza-asim`.)
- Effetto: solo il numero "per caso" (STIMATO), non il verdetto.
- Correzione: fissare il valore a 2 decimali come nel caso 18 (`attesod $T/asim.txt "non cambiasse niente: 16.61 %"`)
  e aggiungere X3 a `mutanti_verdetto.py`.

### B2 — BASSO (gstack: CRITICAL, contratto della riga di comando). `otto.py --matrice` esce con 1 e una traccia Python, non con 2 e `MANCA`

- Dove: `conto/otto.py` r. 125, `vcpl = {'con lo spostamento': int(v['vcpl'][0]), 'senza spostamento':
  int(v['vcpl_senza_sposta'][0])}`; il commento in cima (r. 12) dice "Esce con 2 se manca una misura che serve".
- Prova: un'uscita di `misura.py` senza la riga `vcpl_senza_sposta` → `KeyError: 'vcpl_senza_sposta'`, uscita 1;
  con un numero sbagliato in una riga `coppie_da_2` → `ValueError`, uscita 1. Lo stesso file con `otto.awk -v
  matrice=` esce con 2 e `MANCA` (r. 44 dell'awk), quindi i due modi non fanno la stessa cosa.
- Effetto: nessun numero sbagliato. `righe.py` r. 46 si ferma con qualsiasi uscita diversa da 0.
- Correzione: in `matrice()` controllare che `vcpl` e `vcpl_senza_sposta` ci siano e che tutti i campi siano interi,
  con `MANCA` e uscita 2, e un caso in `prova_otto.sh` (oggi la prova toglie solo una riga `coppie_da_`).

### B3 — BASSO. `corse.sh` non si ferma quando una compilazione fallisce

- Dove: `a2/corse.sh` r. 13: `|| { echo "FALLITA: ..."; tail -5 "$f.log"; }` e il ciclo va avanti.
- Il piano, sez. 4 r. 185: "Se una compilazione fallisce: ci si ferma, si scrive l'errore nel file dei risultati".
  Lo script continua con le altre e l'errore resta solo nel `.log`.
- Effetto: nessun numero sbagliato (`righe.py` si ferma se manca un file; rilanciare salta quelle fatte). Si possono
  perdere ore di macchina su compilazioni che falliscono tutte per la stessa causa.
- Correzione: `exit 1` dopo il messaggio, oppure scrivere nel piano che si va avanti.

### B4 — BASSO. L'intervallo di lr10 con A2 non lo stampa nessun programma, per la parte dei margini

- Piano sez. 3 r. 145-147: "lr10 si stampa, come intervallo ... da 'A2 non toglie niente in lr10' (byte di lr10 di
  oggi) a 'A2 toglie la stessa parte del 64 core'"; passo 5: `otto.py` dà "t_x `lo` e `hi` per ogni compilazione, e
  lr10".
- Prova: `otto.py --matrice FILE` prende byte e VCPL dallo stesso file (r. 125, r. 216-217, r. 238 e r. 251-258).
  Su un'uscita di A2 dà solo il capo "A2 toglie la stessa parte"; su un'uscita di oggi dà i byte di oggi con il
  VCPL di oggi. Il capo "A2 non toglie niente" con il VCPL di A2 (byte di oggi, VCPL di A2) non lo calcola nessun
  file del diff (`grep -n lr10 a2/*.py a2/*.sh`: nessuna riga).
- I due capi del t_x di lr10 invece ci sono già (uno da ogni file). Non entra nel verdetto.
- Correzione: un'opzione in `otto.py` per i byte di un file e il VCPL di un altro, oppure scrivere in
  `RISULTATI-A2.md` come si mette insieme l'intervallo a mano.

## Aperti (non provati come errori; cosa li deciderebbe)

1. **Divisioni salvate senza impronta del FNX-IR.** `divisione_oggi()` (r. 104-105) e la divisione (b) (r. 172-174)
   riusano un `pkl` se esiste, senza guardare da quale FNX-IR viene. Nel flusso del piano il FNX-IR è uno solo, quindi
   oggi non sbaglia niente; con un FNX-IR nuovo che ha gli stessi nomi la divisione vecchia passerebbe in silenzio
   (`metodo fissa` in tutti e due i casi). Lo deciderebbe una prova: due FNX-IR con gli stessi nomi e lo stesso
   `--divisione-oggi`. Correzione possibile: salvare `sha256` del file e controllarlo.
2. **Parti di `misura.py` senza prova nel repo:** `fissa_per`, `rimescola`, il riuso fra i k e `vcpl_senza_sposta`
   sono provati solo da me in `/tmp` (sopra) e dalle uscite vere; nel repo c'è solo la prova di `padroni_pacchi`. Il
   piano non chiede altro. Una prova piccola sul caso a mano (come la mia) li fisserebbe.
3. **Controlli di `impacchetta.py` senza caso di prova:** "zeri davanti", "nome fuori regola", "nome nuovo esiste
   già". Non sono tra i 6 del piano; il terzo per i registri non scatta mai, perché un registro `.../count_pacco_N`
   si ferma prima su "nome fuori regola" (scatta solo con una memoria con quel nome).

## Come ha girato la skill gstack

- Skill: `gstack` → `review`, modalità full review con `--all-specialists`. `REVIEW_MODE: multi-agent` (10
  specialisti selezionati da `gstack-review-precision select`: security, data-migration, api-contract, design,
  performance, state-machines, testing, maintainability, simplification, cross-cutting).
- Lo strumento Agent non c'è in questa istanza: **0 specialisti lanciati come agenti**. Ho applicato io le loro
  liste, nello stesso contesto:
  - testing → B1 e aperti 2-3;
  - api-contract → B2;
  - reliability e cross-cutting → B3 e aperto 1;
  - completezza rispetto al piano → B4;
  - security, performance, data-migration, design, state-machines, simplification, maintainability → nessun rilievo.
- Revisione dei casi limite (4.8): fatta in linea (doveva essere un agente). Codex: `CODEX_MODE: not_installed`, voce
  esterna non disponibile.
- Gate scan: `GATE_SUMMARY: listed=10 eligible=7 inspected=7 unread=0 tagged={RH-13:4}`. Nel perimetro della
  revisione i 4 RH-13 sono `# noqa: E402` sugli `import` dopo `sys.path.insert` (impacchetta, misura,
  prova_impacchetta, uguali), lo stesso schema di `compila_fpga.py` (8 volte), `anticipa.py` e `fnx.py`; il repo non
  ha configurazione di flake8. Gate edits: 4 listed, 4 read, 4 findings — 4 kept (B, giustificato: lo stesso schema
  del compilatore, verificato), 0 restored, 0 open; deciso da Claude, da rivedere. Gli altri 3 hunk sono in
  `fase3/banco/test_n1.py`, fuori dal perimetro.
- Banned terms: nessuna lista nel repo. Learnings: 4, una usata (B1).
- Registro gstack: `review` con `completed:false` (specialisti e voce esterna mancanti), `edge-case-audit` in-host.
- Ai punti di approvazione della skill (Fix-First, gate): nessuna correzione fatta, come chiesto; scelta la
  raccomandazione, "deciso da Claude, da rivedere".

`Pre-Landing Review: 4 issues (1 critical, 3 informational)` con le etichette gstack — INCOMPLETE per le regole della
skill (specialisti come agenti e voce esterna mancanti). Con la scala del progetto: 0 CRITICO, 0 ALTO, 0 MEDIO,
4 BASSO.
