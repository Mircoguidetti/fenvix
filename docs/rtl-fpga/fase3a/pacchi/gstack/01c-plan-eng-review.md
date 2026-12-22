# Revisione `plan-eng-review` (gstack, completa) del piano `PIANO-PACCHI.md` — revisore indipendente, 22/12/2026

Bersaglio fisso: `docs/rtl-fpga/fase3a/pacchi/PIANO-PACCHI.md` (78 righe, ramo `claude/agenti`, HEAD `15cc9aea`).
Revisore: istanza di Claude separata, con solo i file e le domande. Nessun file del repo cambiato oltre a questo
rapporto. Tutte le prove sono in `/tmp/rev-pacchi.ZHBar1/` (prototipo del piano fatto fuori dal repo).

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (letto il codice):** `compila_fpga.py` r. 193-229 (divisione data, impronta, X1 voce B con
  `fissa=d.blocco_pozzo` r. 228-229), `dividi_fpga.py` (vertici uniti per memoria letta r. 104-110, `fissa` r. 184-191),
  `anticipa.py` (nomi `anticipa/<id>` r. 88, `stella` r. 102-123), `catene_mux.py`, `test/test_compila_fpga.py`,
  `a2/impacchetta.py`, `a2/misura.py` (`padroni_pacchi`, `fissa_per`, `divisione_oggi`), `a2/uguali.py`.
- **Verificato (MISURATO, comandi eseguiti su questa macchina):**
  - un prototipo del piano (passi 1-3, con `impacchetta(dove=...)` fatto come dice il passo 2, `padroni_pacchi` e
    `fissa_per` di `misura.py` com'è) su 950 circuiti a caso con contatori (2 bus, 3-40 contatori, il 10 % da 2 bit,
    F 2/4/8, metà divisioni a caso): **949 programmi uguali all'interprete, 0 sbagliati, 1 fermato** (rilievo R1);
  - il caso fatto apposta del rilievo R1: senza pacchi compila e va bene, con i pacchi si ferma;
  - `uguali.struttura` sul FNX-IR impacchettato per FPGA: DIVERSO su 393 casi su 399 (tutti quelli con un bus diviso);
  - un mutante "pacchi a cavallo di due FPGA": 40 su 40 passano interprete e `uguali.py` (rilievo R3);
  - passo 4 del piano (senza contatori, sha256 uguale a `pacchi=False`): 60 su 60 nel prototipo;
  - sha256 di `impacchetta.py` sul 64 core rifatto oggi: `a451a2f9bd10dbab...` (= `/tmp/a2/pk/a2.fnx`);
    `a2/prova_impacchetta.py`: OK;
  - divisione di oggi salvata (`/tmp/a2/div/div-oggi.pkl`, stesso sha del 64 core `cc58e734...`): mbus 2.048
    contatori tutti in FPGA 3, sbus 194 tutti in FPGA 6; l'impacchettamento per FPGA del prototipo su quella
    divisione dà lo stesso sha256 `a451a2f9bd10dbab...` e 140 registri nuovi;
  - `dividi_fpga(..., fissa=...)` con una chiave tolta: `KeyError ('r', 'r0')` (rilievo R4);
  - `git log --since=2026-12-18 -- lab/rtl-fpga/fase2/compilatore`: vuoto; i chiamanti esterni di `compila_fpga`
    elencati dal piano esistono (grep).
- **NON verificato:**
  - la prova 5 (64 core, k 96 e k 80) non è stata rifatta (circa 40 minuti): che ridia 4.605 e 5.266 segue dallo
    stesso FNX-IR (sha uguale, misurato) e dalla stessa divisione, ma il VCPL non è stato ricompilato;
  - il modello C++ (`DOPPIO`) e i casi della fase 1 (`--fase1`) col prototipo;
  - la correzione proposta per R1 è provata solo sul mio generatore (400 su 400) e sul caso fatto apposta; non è una
    prova completa;
  - la frequenza di R1 su circuiti veri diversi dal 64 core (sul 64 core: 0 contatori negli indirizzi, misurato).

## Esito: **NON PULITO** (1 ALTO, 4 MEDI, 1 BASSO; 0 CRITICI)

Risposte brevi:
1. **I passi danno programmi giusti?** Sì, sempre quando compilano (949 su 949, 0 sbagliati). Un pacco **non** può
   finire a cavallo di due FPGA con il passo 2 com'è scritto (0 fermate di `padroni_pacchi` in 950 corse). Ma la
   divisione fissata **non regge sempre**: l'impacchettamento allarga i coni delle letture anticipate e può unire in un
   vertice pozzi che `d0` ha messo in FPGA diverse; allora la compilazione si ferma (R1). Succede anche con un bus
   tutto in una FPGA, quindi il "NON verificato" del piano e il piano B non lo coprono.
2. **Le prove bastano?** No: ne manca una. Il controllo "ogni registro nuovo sta in una sola FPGA" è sempre vero, e
   un mutante che impacchetta a cavallo di due FPGA passa tutte le prove 1-5 (R3). La prova 3 con `uguali.py` com'è
   boccia i programmi giusti (R2). Manca anche un caso fatto apposta per R1.
3. **La stima è credibile?** No per le revisioni: 3 ore "come per A2", ma A2 ha fatto 13 giri sul piano e 9 sui
   risultati (R5). Il resto (circa 6 ore di lavoro) è credibile, più i lavori nuovi di R1-R3.

## Rilievi

### Corretti (il piano dice una cosa che i dati smentiscono)

**R1 — ALTO** `[CRITICAL] (confidence: 9/10)` — passo 3 (PIANO-PACCHI.md:39-40) e sez. "NON verificato"
(PIANO-PACCHI.md:15-16): la divisione `d0` fissata con `fissa_per` può non stare sul FNX-IR impacchettato.
- Perché: in `anticipa.py:109-111` `stella` sostituisce un registro con il suo `next` (`copia[y] = dopo[y]`). Se
  l'indirizzo di una lettura anticipabile legge un contatore `c`, oggi il cono del registro D contiene solo `next(c)`;
  dopo l'impacchettamento legge `extract(P)` e il cono contiene `next(P)`, che è il `concat` dei `next` di **tutti** i
  contatori del pacco (`impacchetta.py:140`). Se uno di quei `next` legge una memoria con indirizzo da un ingresso
  (non anticipabile), `dividi_fpga.py:104-110` unisce D a quella memoria, e se `d0` li aveva in FPGA diverse
  `dividi_fpga.py:189-190` si ferma: `pozzi dello stesso vertice in due FPGA`.
- Prova 1 (caso fatto apposta, `/tmp/rev-pacchi.ZHBar1/diretto.py`; due contatori dello stesso bus, tutti e due
  in FPGA 1; D e la sua memoria in FPGA 0):
  ```
  senza pacchi: compila, giusto = True
  con pacchi: si ferma con ErroreDividiFpga pozzi dello stesso vertice in due FPGA: ('r', 'anticipa/7')
  ```
- Prova 2 (a caso, KaHyPar, nessuna divisione data: `giro.py 400 0.6`, seme 274, F 2, k 4): senza pacchi
  `compila_fpga` compila e il programma è uguale all'interprete; con i pacchi si ferma in `compila_fpga.py:215` con lo
  stesso errore su `('r', 'anticipa/43')`.
- Perché è ALTO: il bus del caso sta tutto in una FPGA, quindi né il "NON verificato" (che parla solo di bus divisi)
  né il piano B (seconda riga: "si usa solo dove ogni bus sta in una FPGA") lo coprono; la prova 3 a caso lo vede
  raramente (1 su 550 corse col mio generatore), quindi può restare nascosto fino a un circuito vero.
- Correzione provata (deciso dal revisore, da rivedere): non impacchettare i contatori letti, attraverso sole
  operazioni, dall'indirizzo di una lettura anticipabile (`anticipa.anticipabili`); restano bit per bit. Col prototipo
  (`esclusi.py`): 400 su 400 giusti, nessuna fermata (seme 274 compreso), il caso fatto apposta compila ed è giusto;
  sul 64 core quei contatori sono **0** (misurato), quindi la prova 5 e lo sha `a451a2f9...` non cambiano. In più un
  caso fatto apposta come `diretto.py` va nelle prove.

**R2 — MEDIO** `[INFORMATIONAL] (confidence: 9/10)` — prova 3 (PIANO-PACCHI.md:54-55): "`uguali.py` sul FNX-IR
impacchettato" boccia i programmi giusti quando un bus è diviso fra FPGA.
- Perché: `uguali.py:56-59` ricava i gruppi da capo con `pos // 16` su tutto il bus, senza FPGA; il passo 2 li fa
  per FPGA.
- Prova (`giro.py 400 0.6`): `uguali_DIVERSO` 393, tutti e soli i 393 casi con un bus diviso; nei 6 con i bus interi
  `uguali_ok` 6; gli stessi 399 programmi sono giusti all'interprete. Esempio:
  `registro nuovo b0/tl2axi4/count_pacco_0: larghezza 12 (attesa 16) o interno`.
- Correzione: dare a `uguali.attesi` la FPGA di ogni contatore presa da `d0` (per nome) e rifare la regola da capo
  con quella; non darle la `mappa` di `impacchetta`, se no `uguali.py` non è più indipendente.

**R4 — MEDIO** `[INFORMATIONAL] (confidence: 9/10)` — piano B, prima riga (PIANO-PACCHI.md:75-76): "`fissa`
parziale" non esiste.
- Perché: `dividi_fpga.py:188` `b = fissa[chiave(g, t, i)]` vuole tutte le chiavi.
- Prova: `dividi_fpga(g, 2, fissa=blocco_pozzo senza una chiave)` → `KeyError ('r', 'r0')`.
- Darla vuol dire cambiare `dividi_fpga.py`, che il vincolo vieta. Il piano B va riscritto (per esempio: la
  correzione di R1, oppure un errore chiaro col nome del pozzo e del contatore).

**R5 — MEDIO** `[INFORMATIONAL] (confidence: 8/10)` — stima (PIANO-PACCHI.md:70): "revisioni 2-4 giri, 3 ore,
come per A2".
- Prova: `docs/rtl-fpga/fase3a/a2/gstack/` ha i giri 01-13 sul piano e sul codice e 14-22 sui risultati;
  `git log` di A2: giri del piano dal 21/12 16:57 al 22/12 00:25 (7,5 ore), giri dei risultati dal 22/12 06:16 alle
  10:23 (4,1 ore). Sono 22 giri in circa 11,6 ore (correzioni comprese), non 2-4 giri in 3 ore.
- Stima nuova (STIMATA): lavoro 6 ore + R1-R3 circa 1,5 ore + revisioni 4-8 ore = **circa 12-16 ore**, non 9.

### Corretti — prove

**R3 — MEDIO** `[INFORMATIONAL] (confidence: 9/10)` — prove 3 e 6 (PIANO-PACCHI.md:53, 59-60): il controllo
"ogni registro nuovo sta in una sola FPGA" è sempre vero, e il mutante "pacchi a cavallo di due FPGA" passa.
- Perché: ogni registro ha un solo padrone (`dividi_fpga.py:226` `d.fpga_reg[i] = b`), e il programma è giusto con
  **qualsiasi** divisione (è il contratto di `compila_fpga`), quindi l'interprete non vede un pacco messo male: si
  perde solo il guadagno, in silenzio.
- Prova (`mutante.py`: `impacchetta` senza `dove`, pacco nella FPGA del suo primo contatore): 40 circuiti, 37 con
  pacchi a cavallo, `interprete_giusto` 40, `uguali_ok` 40. La prova 5 non lo vede: sul 64 core ogni bus sta in una
  FPGA (misurato), quindi il mutante lì dà lo stesso FNX-IR.
- Prova che manca: leggere la FPGA del padrone di ogni registro dal `doc` (`compila_fpga.py:130`: `padrone` =
  `[p, core, posto]`) e controllare che (a) ogni `count_pacco_*` sia nella FPGA di `d0` di **ognuno** dei suoi
  contatori e (b) ogni altro registro, memoria e uscita sia nella FPGA di `d0`. È la frase del piano "ogni registro
  nuovo nella FPGA dei suoi contatori, tutto il resto dove era" (PIANO-PACCHI.md:39-40) messa in prova.
- Prior learning applied: `prova-otto-p99-uguale-p50` (confidence 8/10, dal 21/12): un caso di prova degenere (qui:
  bus mai divisi nel 64 core) lascia passare un mutante.

**R6 — BASSO** `[INFORMATIONAL] (confidence: 9/10)` — passo 1 (PIANO-PACCHI.md:33-34): "`d0 = divisione(g0)`".
`compila_fpga` accetta anche una `DivisioneFpga` già fatta (`compila_fpga.py:216-217`, provata in
`test_compila_fpga.py:140-146`); la classe non è chiamabile (`dividi_fpga.py:28-41`), quindi con "gli stessi
argomenti di `compila_fpga`" (PIANO-PACCHI.md:24-25) quella strada darebbe `TypeError`. Basta trattarla come fa
`compila_fpga` (r. 214-217).

### Confermati (il piano dice il vero, controllato)

- `compila_fpga` accetta una divisione data, r. 193-229; `misura.py` usa quella porta con `fissa_per`; nessun commit
  sul compilatore dal 18/12; i chiamanti esterni esistono.
- Con il passo 2 nessun pacco finisce a cavallo di due FPGA: `padroni_pacchi` non si è mai fermato in 950 corse.
- `fissa_per` regge ai cambi di **nodi, catene e letture anticipate**: il numero e l'ordine dei registri
  `anticipa/<n>` restano gli stessi (gli extract vanno prima delle operazioni e i concat dopo, `impacchetta.py:127-141`;
  `catene_mux` e `anticipa` tengono l'ordine; il `next` di un contatore ha una lettura sola prima e dopo); 0
  `ErroreMisura` in 950 corse. Il problema vero è un altro: i vertici (R1).
- I programmi che compilano sono giusti: 949 su 949 uguali all'interprete a ogni ciclo, stato compreso (ogni
  contatore letto dal suo bit).
- Passo 4 (senza contatori stesso programma): 60 su 60 nel prototipo.
- Prova 2 (sha `a451a2f9bd10dbab...`): rifatta, uguale; `prova_impacchetta.py`: OK.
- Prova 5: il 64 core impacchettato per FPGA sulla divisione di oggi è lo stesso FNX-IR di A2 a0 (stesso sha); il
  tempo "15-20 min per k" torna con le uscite di A2 (603 e 714 secondi di compilazione più 6-7 minuti per `d0`);
  picco 6,7 GB, sotto l'80 % dei 15 GB della macchina.
- Lasciare fuori dal compilatore il codice nuovo rispetta il vincolo (nessun file della fase 2 cambia).

### Aperti

- Prova 5 non rifatta (VCPL non ricompilato): da fare nel lavoro, come dice il piano.
- Spostare `fissa_per` "in un modulo comune": `prova_misura.py:80-97` la usa come `MS.fissa_per`; va lasciato un
  nome in `misura.py` o cambiata la prova. Non è un errore, è un passo da non dimenticare.
- Seconda divisione dentro `compila_fpga` (X1 voce B, r. 228-229): con meno letture anticipate restano più `memr` e i
  vertici possono unirsi ancora; con la correzione di R1 non l'ho visto succedere (400 su 400), ma non l'ho provato a
  parte.

## Procedura della skill (riassunto delle sezioni)

- **Scope gate:** bersaglio nominato dal chiamante (il file del piano). Aggiornamento di gstack e domanda sulla
  telemetria saltati: niente rete e niente cambi di configurazione (deciso dal revisore). Nessun design doc:
  `/office-hours` saltato (B, deciso dal revisore). Learnings fra progetti: lasciati al solo progetto, configurazione
  non toccata (deciso dal revisore). Learnings del progetto: 4 caricati, 1 applicato (R3).
- **Step 0, Scope Challenge.** Cosa c'è già: `compila_fpga(divisione=...)`, `dividi_fpga(fissa=...)`,
  `misura.fissa_per`, `misura.padroni_pacchi`, `impacchetta`, `uguali`, `test_compila_fpga.confronta` e `sha`.
  Minimo: un file nuovo (`compila_pacchi.py`), `dove` in `impacchetta.py`, un modulo comune per `fissa_per` (o
  import da `misura.py`), una prova. File toccati circa 5, classi nuove 0: sotto la soglia (8 file, 2 classi), domande
  di complessità saltate. Ricerca sul web: nessun pattern nuovo (niente rete, conoscenza interna). TODOS.md: non c'è.
  Distribuzione: nessun artefatto da pubblicare. Esito: **scope accettato com'è** (FULL_REVIEW).
- **Reality rows:**
  - `REALITY: premise-table finding 9 premesse, 7 vere, 1 falsa (solo bus divisi = rischio unico, R1), 1 non rifatta (prova 5); unverified=1 PIANO-PACCHI.md:15`
  - `REALITY: already-done pass nessun commit sul compilatore dal 18/12, nessun compila_pacchi.py esistente PIANO-PACCHI.md:12`
  - `REALITY: surface-check finding dividi_fpga non ha fissa parziale (KeyError) dividi_fpga.py:188`
  - `REALITY: binding-decisions pass vincolo "file della fase 2 non si toccano" rispettato; decisione A2 v8 (21/12) non contraddetta PIANO-PACCHI.md:20-22`
  - `REALITY: numbers finding 3 ore di revisione contro 22 giri di A2; VCPL 4.605/5.266 = file di A2 (misurato) PIANO-PACCHI.md:70`
  - `REALITY: deferred-asks pass nessun issue collegato; la richiesta del coordinatore (opzione dentro il compilatore) è spiegata e rimandata a Mirco PIANO-PACCHI.md:27-28`
  - `REALITY: pr-count pass nessuna PR: ramo claude/agenti, nessun .gstack/ship-policy.json PIANO-PACCHI.md:1`
- **1. Architettura.** Due forme: (A, il piano) un involucro `compila_fpga_pacchi` che divide, impacchetta per FPGA e
  ricompila con la divisione fissata; (B) impacchettare dopo la divisione dentro ogni pezzo (`pezzo` di X3): non si
  può senza toccare `compila_fpga.py`. Scelta A, l'unica nel vincolo; interfaccia stretta (un argomento `pacchi`).
  Segnali rossi: "due modi per una cosa" (`fissa_per` in `misura.py` e nel modulo comune: va tenuta una sola copia,
  il piano lo dice); "lista a mano" (la regola dei nomi in `impacchetta.py` e rifatta in `uguali.py`: voluta, per
  l'indipendenza, R2). Rilievo: R1.
- **2. Qualità del codice.** R4, R6; errori: il passo 5 chiede un errore chiaro, ma l'errore di R1 viene da dentro
  `dividi_fpga` (`ErroreDividiFpga`), non da `impacchetta` o `fissa_per`: va preso e riscritto col nome del contatore.
- **3. Prove.** Diagramma:

```
CODE PATHS (proposti)                                   PROVE DEL PIANO
[+] compila_pacchi.compila_fpga_pacchi(f, F, pacchi, **kw)
  ├── pacchi=False -> compila_fpga(f, F, **kw)           [★★★ prova 1: sha su casuali + casi di prova]
  ├── pacchi=True
  │   ├── g0 = anticipa(catene_mux(f)) / anticipa(f)    [★★ prova 3 (catene=False non citato)]
  │   ├── d0 = divisione(g0) | oggetto | dividi_fpga    [GAP] oggetto DivisioneFpga (R6)
  │   ├── impacchetta(f, dove) per FPGA                  [★★ prova 2 (dove=None); GAP uguali.py con dove (R2)]
  │   ├── padroni_pacchi / fissa_per                     [GAP] pacco nella FPGA giusta e resto fermo (R3)
  │   ├── compila_fpga(h, F, divisione=fissa)            [★★ prova 3 interprete; GAP caso di R1 fatto apposta]
  │   │   └── ErroreDividiFpga (vertici uniti)          [GAP] nessuna prova, nessuna regola (R1)
  │   ├── senza contatori -> uguale a pacchi=False      [★★★ prova 4]
  │   └── F = 1                                          [GAP] non detto (compila_fpga ignora la divisione)
  └── 64 core k 96 / k 80                                [★★ prova 5 (bus mai divisi: non vede R3)]
COPERTURA: 6/11 rami con prova (55 %) | GAP: 5
```

  Prove da aggiungere (proposte, con valore):
  - caso R1 fatto apposta (come `diretto.py`): `Value: protects=pacchi=True compila dove compila pacchi=False; fails_when=contatori negli indirizzi impacchettati; why_new=1 caso su 550 a caso; seam=none; no_claim=solo F 2`
  - controllo FPGA dal `doc` (R3): `Value: protects=pacco nella FPGA dei suoi contatori, resto come d0; fails_when=dove ignorato o FPGA del primo contatore; why_new=interprete e uguali passano (40/40); seam=none; no_claim=non misura il guadagno`
  - `uguali.attesi` con le FPGA di `d0` (R2): `Value: protects=struttura del FNX-IR per FPGA; fails_when=bit o gruppo sbagliati; why_new=oggi boccia 393/399 giusti; seam=none; no_claim=non prova la divisione`
  - Test Plan Artifact e lista JSONL di gstack: non scritti nello stato di gstack (presentati qui, non salvati).
- **4. Prestazioni.** Con R1 corretto il cono di D non cresce. Senza correzione, sui circuiti dove compila, il cono
  di una lettura anticipata con indirizzo da un contatore copia i `next` di 16 contatori (copie in più); sul 64 core
  non succede (0 contatori negli indirizzi, misurato). Prova 5: 6,7 GB, una compilazione alla volta.
- **Revisore esterno della skill (outside voice):** Codex non installato (`command -v codex`: niente), e questa
  istanza non ha lo strumento per lanciare un sotto-agente: **outside voice non disponibile**
  (OUTSIDE_VOICE_UNAVAILABLE). Questo rapporto è già la seconda opinione indipendente chiesta dal chiamante.
- **NOT in scope:** spostare l'opzione dentro `compila_fpga` (va chiesto a Mirco, il piano lo dice); impacchettare
  registri diversi dai contatori `tl2axi4/count*`.
- **Failure modes:** R1 (si ferma, errore poco chiaro: da riscrivere), R3 (guadagno perso **in silenzio**: nessuna
  prova e nessun errore → **critical gap** finché non c'è la prova di R3).
- **Parallelizzazione:** lavoro sequenziale, un modulo, nessun parallelo utile.

## Decision ledger (punti dove la skill chiederebbe: deciso dal revisore)

| ID | Scelta | Deciso dal revisore | Perché |
| --- | --- | --- | --- |
| D1 | R1: correggere o fermarsi | A) non impacchettare i contatori negli indirizzi delle letture anticipabili, più caso fatto apposta e errore chiaro di riserva | provata 400/400 e sul caso; non cambia il 64 core |
| D2 | R2: `uguali.py` | A) FPGA di `d0` per nome dentro `attesi`, regola rifatta da capo | tiene l'indipendenza |
| D3 | R3: prova mancante | A) controllo dal `doc` di pacchi e resto contro `d0`, e mutante relativo | è la proprietà per cui esiste l'opzione |
| D4 | R4: piano B | A) riscriverlo senza `fissa` parziale | il vincolo vieta di cambiare `dividi_fpga.py` |
| D5 | R5: stima | A) 12-16 ore | storia dei giri di A2 |
| D6 | R6: oggetto `DivisioneFpga` | A) come `compila_fpga` r. 214-217 | stessi argomenti |

Approval readiness: PASS per la revisione (D1-D6 decisi dal revisore, da rivedere dall'autore del piano).

## Implementation Tasks

- [ ] **T1 (P1, CC ~30 min)** — `compila_pacchi.py`/`impacchetta.py` — escludere i contatori negli indirizzi delle
  letture anticipabili; caso fatto apposta come `diretto.py`; `ErroreDividiFpga` ripreso con un messaggio chiaro.
  Surfaced by: R1. Verify: caso fatto apposta compila ed è uguale all'interprete.
- [ ] **T2 (P1, CC ~20 min)** — prova 3 — controllo dal `doc` delle FPGA (pacchi e resto) e mutante "a cavallo"
  preso. Surfaced by: R3.
- [ ] **T3 (P2, CC ~20 min)** — `a2/uguali.py` — `attesi` con le FPGA di `d0`; `prova_impacchetta.py` passa com'è.
  Surfaced by: R2.
- [ ] **T4 (P2, CC ~5 min)** — piano — piano B senza `fissa` parziale; stima 12-16 ore; oggetto `DivisioneFpga`.
  Surfaced by: R4, R5, R6.

## Completion summary

- Step 0: Scope Challenge — scope accepted as-is
- Reality rows: 7/7 emitted, 1 unverified premise
- Architecture Review: 1 issue (R1)
- Code Quality Review: 2 issues (R4, R6)
- Test Review: diagram produced, 5 gaps identified (R1, R2, R3, R6, F = 1)
- Performance Review: 0 issues
- NOT in scope: written
- What already exists: written (Step 0)
- TODOS.md updates: 0 items proposed
- Failure modes: 1 critical gap flagged (R3)
- Unresolved decisions: 0 in this review (D1-D6 decisi dal revisore)
- Outside voice: codex non installato, nessun sotto-agente possibile — unavailable
- Parallelization: 1 lane, 0 parallel / 1 sequential
- Lake Score: N/A (Y = 0)
- Giri: 1; rilievi: CRITICO 0, ALTO 1, MEDIO 4, BASSO 1; esito: **NON PULITO**

## Copia del piano revisionato (com'era al momento della revisione)

Il piano è in `docs/rtl-fpga/fase3a/pacchi/PIANO-PACCHI.md` (78 righe, non cambiato da questa revisione).

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 0 | — | — |
| Outside Review | codex (non installato) | Independent 2nd opinion | 0 | unavailable | — |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 1 | ISSUES OPEN | 8 issues, 1 critical gap |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | — | — |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | — | — |

- **OUTSIDE COVERAGE:** codex, plan-review, unavailable (non installato; nessun sotto-agente in questa istanza).
- **VERDICT:** nessuna revisione CLEAR — NON PULITO (1 ALTO: R1) — eng review required

NO UNRESOLVED DECISIONS
