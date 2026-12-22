# Revisione `plan-eng-review` (gstack, completa) del piano `PIANO-PACCHI.md`, giro 2: revisore indipendente, 22/12/2026

Bersaglio: `docs/rtl-fpga/fase3a/pacchi/PIANO-PACCHI.md` (106 righe, ramo `claude/agenti`, commit `67a10ff8`).
Revisore: un'altra istanza di Claude, che ha avuto solo i file e le domande. Ho letto i rilievi del giro 1 (`01b-*.md`,
`01c-*.md`) ma non `02-correzioni-piano-giro1.md`. L'unico file del repo che cambio è questo rapporto. Le prove sono in
`/tmp/rev03c.Pl7Y/`, fuori dal repo: `rev.py`, `giro.py`, `giro2.py`, `mutanti.py`, `caso_a.py`, `caso_catena.py`,
`c64.py`, `imp_fpga.py`. `imp_fpga.py` è `a2/impacchetta.py` copiato, con `dove` ed `escludi` aggiunti a `gruppi`.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato, leggendo il codice:**
  - `anticipa.py`: `anticipabili` alle r. 27-49, con la catena di letture alle r. 44-45; in `stella` il registro
    diventa il suo `next` alle r. 109-110 e la lettura in catena il `next` del suo D alla r. 113.
  - `dividi_fpga.py`: vertici uniti per memoria letta alle r. 96-110; `fissa` alle r. 184-191.
  - `compila_fpga.py`: la divisione data alle r. 212-221; X1 voce B (`solo_tagliate`) alle r. 223-229; `unisci`,
    con `padrone` dei registri (r. 130) e `fpga` delle memorie (r. 135) nel `doc`.
  - `catene_mux.py` e `test/test_compila_fpga.py`.
  - `a2/impacchetta.py`: controlli alle r. 79-95, `concat` dei `next` alla r. 140.
  - `a2/misura.py`: `padroni_pacchi` alle r. 62-73, `fissa_per` alle r. 76-97.
  - `a2/uguali.py`: `attesi` alle r. 43-61.
- **Verificato, MISURATO con i comandi eseguiti su questa macchina:**
  - **Prova a caso con il generatore del revisore** (`giro.py`). Il generatore mette letture in catena, contatori negli
    indirizzi e `next` di contatori che leggono memorie. I parametri: F 2, 3, 4, 8; `catene` acceso e spento;
    `solo_tagliate` acceso e spento; metà KaHyPar e metà divisione a caso.
    - Su 4.000 circuiti validi (con `pacchi=False` compilano tutti con la stessa `d0`), il piano con l'esclusione ha
      compilato 4.000 su 4.000: 4.000 uguali all'interprete, 0 fermate, 0 FPGA diverse da `d0`.
    - Lo stesso flusso senza l'esclusione si è fermato 87 volte (`ErroreDividiFpga`).
    - In 3.859 circuiti almeno un bus era diviso fra FPGA. In 1.015 circuiti la seconda divisione aveva letture non
      tagliate.
    - Seguire o no la catena delle letture non ha cambiato l'insieme degli esclusi: 0 casi su 4.000.
  - **Casi fatti apposta.**
    - Il caso di 01c (`diretto.py`), con l'esclusione del piano: compila ed è giusto; senza l'esclusione si ferma.
    - Un caso con catena (`caso_catena.py`): c0 è nell'indirizzo di R2, e l'indirizzo di R1 è il dato di R2. In tutte
      e quattro le combinazioni di `solo_tagliate` e `catene` compila ed è giusto con l'esclusione; senza
      l'esclusione si ferma su `('r', 'anticipa/6')`, anche con `solo_tagliate` acceso e 0 letture anticipate alla fine.
  - **64 core** (`/tmp/a2/c64/rocket.fnx`, sha256 `cc58e7341675cf68...`, lo stesso di `div-oggi.pkl`): 1.457 letture
    anticipabili e 21.487 registri negli indirizzi, ma **0 contatori**, con e senza catene. L'esclusione non cambia il
    64 core. Ci sono 2.240 contatori da 1 bit. Picco di memoria: 2,6 GB.
  - **Mutanti** (`mutanti.py`, 600 circuiti):
    - M1, cioè "`dove` ignorato" con `padroni_pacchi`: si ferma 581 volte su `ErroreMisura`.
    - M2, cioè `dove` ignorato e il pacco nella FPGA del suo primo contatore: 219 compilati a cavallo, **219 presi**
      dalla prova della FPGA giusta.
    - M3, cioè il registro nuovo sempre nella FPGA 0: **329 su 329 presi**.
  - **Regola fine** (`giro2.py`, 3.000 circuiti), una variante del revisore: un contatore si esclude solo se il D che lo
    ha nell'indirizzo sta in un'altra FPGA di `d0`. Risultato: 0 fermate e 3.000 giusti, con 5.584 esclusi contro i
    9.680 del piano. Ha scambiato meno parole in 661 circuiti su 3.000 e più parole in nessuno: 42.549 parole contro
    43.356 (−1,9 %).
  - `git log --since=2026-12-18 -- lab/rtl-fpga/fase2/compilatore`: vuoto.
- **NON verificato:**
  - la prova 5 (64 core, k 96 e k 80, VCPL 4.605 e 5.266): non l'ho ricompilata;
  - la prova 2 (sha256 `a451a2f9...`): non l'ho rifatta, l'aveva già rifatta 01c;
  - il modello C++ (`DOPPIO`) e i casi `--fase1`;
  - la regola fine è provata solo sul mio generatore; non è una proposta da prendere senza il suo giro di prove;
  - nessun FNX-IR di chip veri diversi dal 64 core.

## Esito: **PULITO**, 0 CRITICI, 0 ALTI, 0 MEDI, 5 BASSI

### Risposte alle domande

1. **Le correzioni chiudono i rilievi del giro 1?** Sì, tutti; il dettaglio è sotto, in "Confermati".
2. **La regola di esclusione basta a evitare le fermate, e non toglie contatori senza motivo?**
   - Per il meccanismo di R1, sì: non ho trovato nessun controesempio, né a caso (4.000 su 4.000), né con le catene,
     né con `solo_tagliate`. Il motivo è spiegato in C1.
   - Contatori tolti senza motivo: sì, qualcuno. Se il D sta nella stessa FPGA del contatore, l'esclusione non serve e
     costa parole (rilievo N1, BASSO). Sul 64 core non cambia niente, perché lì gli esclusi sono 0.
   - Resta un'altra fermata su circuiti validi, che non viene dall'esclusione: i controlli di `impacchetta` ereditati da
     A2 (rilievo N5, BASSO, voluta dal passo 5).
3. **Le prove scritte prendono un pacco a cavallo di due FPGA?** Sì. La prova della FPGA giusta (r. 69-71) ha preso
   219 casi su 219 del mutante che arriva a compilare. Ma il mutante scritto nel piano, "`dove` ignorato", viene fermato
   prima da `padroni_pacchi` e non arriva mai a quella prova (rilievo N2, BASSO).

## Confermati: il piano dice il vero, controllato

- **C1. Chiude R1 di 01b e di 01c (ALTO), cioè le fermate.** L'impacchettamento allarga un cono in un solo punto:
  `stella` (`anticipa.py:109-110`). Lì un registro impacchettato P, nell'indirizzo di una lettura anticipabile, diventa
  `next(P)`, cioè il `concat` dei `next` di tutto il pacco.
  - Con l'esclusione nessun P è in quegli indirizzi.
  - Il pozzo di P unisce solo vertici che `d0` ha già nella stessa FPGA. Il `next` di un contatore che legge una memoria
    lo mette nel vertice di quella memoria già in `g0` (`dividi_fpga.py:104-110`), e i contatori di un pacco hanno
    tutti la stessa FPGA.
  - Le catene sono già coperte. Una lettura nella catena di una lettura anticipabile è anticipabile anche lei
    (`anticipa.py:44-45`), quindi i contatori del suo indirizzo sono già esclusi: lo dice anche la misura (0 casi su
    4.000 con insiemi diversi).
  - Anche la seconda divisione di X1 voce B è coperta (`compila_fpga.py:223-229`). Chi leggeva un D non tagliato sta
    per definizione nella FPGA di quel D (r. 226-227), che è la FPGA della sua memoria.
  - Misurato: 4.000 su 4.000 compilati e giusti, contro 87 fermate senza l'esclusione; il caso fatto apposta e il caso
    con catena compilano.
  - Il Piano B (r. 97-104) non usa più `fissa` parziale; alla r. 99 dice perché.
- **C2. Chiude R2 di 01b e R3 di 01c (MEDI), cioè la prova vuota.** La prova 3 ora controlla che la FPGA del padrone
  nel `doc` sia, per ogni pacco, la FPGA di `d0` di tutti i suoi contatori, e per il resto la FPGA di `d0` (r. 69-71).
  - Il `doc` porta `padrone = [p, core, posto]` (`compila_fpga.py:130`) e `fpga` delle memorie (r. 135).
  - Misurato: M2 preso in 219 casi su 219 e M3 in 329 su 329. Gli unici non presi sono i casi in cui il mutante dà
    lo stesso circuito: 19 non a cavallo per M2, 4 con tutto nella FPGA 0 per M3.
- **C3. Chiude R3 di 01b e R2 di 01c (MEDI), cioè `uguali.py`.** `uguali.py` ora prende le FPGA da `d0` per nome e gli
  esclusi, e senza argomenti resta com'è (r. 72-74). Sull'ordine dei nomi vedi N3.
- **C4. Chiude R4 di 01b e R6 di 01c (BASSI), cioè la divisione data come oggetto.** La r. 53-54 la tratta come
  `compila_fpga` (`compila_fpga.py:214-218`), con il controllo dell'impronta su `g0`.
- **C5. Chiude R5 di 01c (MEDIO), cioè la stima.** Ora è 13,5 ore, di cui 6 di revisioni (r. 94-95); la somma
  1 + 1,5 + 1 + 3 + 1 + 6 = 13,5 torna, e sta nella forbice 12-16 di 01c.
- **C6.** Il numero di sopra "sul 64 core quei contatori sono 0" (r. 20) l'ho rimisurato: è 0, sia sullo stesso FNX-IR
  sia con le catene.
- **C7.** Il caso fatto apposta della prova 3 (r. 75-76) è proprio quello che serve: senza l'esclusione si ferma, con
  l'esclusione compila ed è giusto (misurato).

## Rilievi (tutti BASSI)

**N1 — BASSO** `[INFORMATIONAL] (confidence: 9/10)`. Passo 2, r. 45-50: l'esclusione toglie dai pacchi anche contatori
che non creano nessuna fermata.
- **Perché.** La fermata di R1 c'è solo se il D di quella lettura sta in una FPGA di `d0` diversa da quella del
  contatore. Se è la stessa, le memorie unite stanno tutte in quella FPGA e le operazioni condivise non si copiano.
- **Controesempio** (`caso_a.py`): 16 contatori in FPGA 0, c0 nell'indirizzo di `memr MA`, D e MA in FPGA 0, il `next`
  di c1 che legge `MB[i]`, e un'uscita in FPGA 1 che legge tutti i contatori.

  | Caso | Risultato | Esclusi | Parole scambiate |
  | --- | --- | --- | --- |
  | `pacchi=False` | giusto | — | 16 |
  | Piano | giusto | c0 | 2 |
  | Senza esclusione | giusto | nessuno | 1 |

- **A caso** (`giro2.py`, 3.000 circuiti): la regola fine esclude il 42 % in meno e scambia l'1,9 % di parole in meno
  (in 661 circuiti meno parole, in nessuno di più), con 0 fermate.
- **Peso.** Sul 64 core vale 0, perché lì gli esclusi sono 0: per questo è BASSO.
- **Correzione** (deciso dal revisore, da rivedere): scrivere nel piano che la regola è prudente e che sui chip con
  contatori negli indirizzi perde un po' di guadagno. In alternativa, usare la regola fine (esclusione solo se la FPGA
  di `d0` del D è diversa da quella del contatore), con il suo giro di prove.

**N2 — BASSO** `[INFORMATIONAL] (confidence: 9/10)`. Prova 6, r. 81-83: il mutante "`dove` ignorato", come è scritto,
non può essere preso dalla prova della FPGA giusta, come il piano chiede.
- **Perché.** Il passo 3 usa `padroni_pacchi`, che si ferma quando i contatori di un pacco hanno FPGA diverse
  (`misura.py:70-72`). Misurato (M1): 581 fermate `ErroreMisura` su 600, e 0 pacchi a cavallo arrivati alla
  compilazione. Il mutante viene preso, ma da quella fermata, e la prova della FPGA giusta resta senza un mutante che la
  metta alla prova. Il caso degenere lascia la prova senza verifica.
- Prior learning applied: `prova-otto-p99-uguale-p50` (confidence 8/10, from 2026-12-21).
- **Correzione:** definire il mutante come M2 (il pacco va nella FPGA del primo contatore, senza `padroni_pacchi`) e
  aggiungere M3 (registro nuovo nella FPGA sbagliata). Misurati: 219 su 219 e 329 su 329 presi.

**N3 — BASSO** `[INFORMATIONAL] (confidence: 8/10)`. Passo 2, r. 42-43, con la prova 3 alle r. 72-74: l'ordine dei
nomi `count_pacco_<n>` fra FPGA diverse non è fissato, eppure `uguali.py` deve rifarlo da capo.
- **Controesempio:** un bus con c0 in FPGA 1, c1 in FPGA 0 e c2 in FPGA 1.
  - In ordine di numero di FPGA: `count_pacco_0 = [c1]` e `count_pacco_1 = [c0, c2]`, come fa `imp_fpga.py`.
  - In ordine del primo indice: `count_pacco_0 = [c0, c2]` e `count_pacco_1 = [c1]`.
  - Le due letture sono tutte e due compatibili con "in ordine di indice ... di seguito nel bus". `uguali.struttura`
    boccerebbe un FNX-IR giusto (`uguali.py:90-91`, larghezza).
- **Correzione:** scrivere la regola, per esempio "gruppi in ordine di FPGA, poi di indice".

**N4 — BASSO** `[INFORMATIONAL] (confidence: 9/10)`. Due righe del piano si contraddicono.
- La stima, r. 89, dice "modulo comune per `fissa_per`".
- Il passo 3, r. 51-52, dice "`fissa_per` e `padroni_pacchi` di `misura.py`, importati da lì com'è".
- `prova_misura.py:80-97` li usa come `MS.fissa_per`.
- **Correzione:** tenere una sola delle due righe, quella del passo 3.

**N5 — BASSO** `[INFORMATIONAL] (confidence: 9/10)`. Passo 5, r. 56: con `pacchi=True` la compilazione si ferma su un
circuito valido anche per i controlli di `impacchetta` ereditati da A2 (`impacchetta.py:79-91`): contatore `interno`,
contatore che è il `next` diretto di un registro, contatore che è un'uscita, contatore dentro una scrittura.
- **Prova:** con il contatore `count_1` messo direttamente su un'uscita, `pacchi=False` compila ed è giusto; il piano dà
  `ErroreA2 b0/tl2axi4/count_1: è l'uscita o`.
- Il piano lo vuole (un errore chiaro, mai un programma sbagliato), e sul 64 core A2 non si è fermato: per questo è
  BASSO.
- **Correzione suggerita** (deciso dal revisore, non obbligatoria): trattare quei contatori come gli esclusi del passo 2,
  cioè lasciarli da 1 bit, invece di fermare tutta l'opzione.

### Aperti

- La prova 5 non è ancora rifatta. Con 0 esclusi sul 64 core (misurato) e i bus mai divisi (misurato da 01c), il FNX-IR
  dovrebbe restare `a451a2f9...`; va ricompilato nel lavoro, come dice il piano.
- Il "Piano B, prima riga" (ricalcolare i vertici da fuori): con l'esclusione non è mai servito, 0 casi su 4.000. Resta
  una riserva non provata.

## Procedura della skill

- **Scope gate.** Il bersaglio l'ha nominato il chiamante. Ho saltato l'aggiornamento di gstack e la domanda sulla
  telemetria: niente rete e nessun cambio di configurazione (deciso dal revisore). Non c'è un design doc né un piano CEO:
  `/office-hours` saltato (B, deciso dal revisore). Learnings fra progetti: lasciati non impostati, perché non tocco la
  configurazione (deciso dal revisore). Learnings del progetto: 4 caricati, 1 applicato (N2).
- **Step 0, Scope Challenge.**
  - Cosa c'è già: `compila_fpga(divisione=...)`, `fissa_per`, `padroni_pacchi`, `impacchetta`, `uguali`,
    `anticipabili`.
  - Il lavoro: 1 file nuovo (`compila_pacchi.py`) e 2 file di A2 cambiati (`impacchetta.py`, `uguali.py`), più le
    prove; nessuna classe nuova. Sotto la soglia (8 file, 2 classi): domande di complessità saltate.
  - Ricerca sul web: nessun pattern nuovo (e niente rete). TODOS.md non c'è. Nessun artefatto da distribuire.
  - Esito: **scope accettato com'è**.
- **Reality rows:**
  - `REALITY: premise-table pass 8 premesse controllate (r. 9-20, 45-50, 53-54), tutte vere; unverified=1 (prova 5) PIANO-PACCHI.md:21`
  - `REALITY: already-done pass nessun commit sul compilatore dal 18/12 (git log vuoto); lab/rtl-fpga/fase3a/pacchi non esiste ancora PIANO-PACCHI.md:12`
  - `REALITY: surface-check pass dividi_fpga(fissa=) completa (r. 188), compila_fpga divisione funzione/oggetto (r. 214-218), anticipabili (r. 27) esistono PIANO-PACCHI.md:46`
  - `REALITY: binding-decisions pass i file della fase 2 non si toccano, rispettato; decisione A2 v8 non contraddetta PIANO-PACCHI.md:26-28`
  - `REALITY: numbers pass 13,5 ore = somma della tabella; 0 contatori negli indirizzi del 64 core [misurato: c64.py]; 400/400 di 01c ripreso [misurato da 01c] PIANO-PACCHI.md:20,95`
  - `REALITY: deferred-asks pass la richiesta del coordinatore (opzione dentro il compilatore) è spiegata e rimandata a Mirco PIANO-PACCHI.md:33-34`
  - `REALITY: pr-count pass nessuna PR (ramo claude/agenti, nessuna ship-policy) PIANO-PACCHI.md:1`
- **1. Architettura.**
  - Le due forme sono quelle di 01c: (A) un involucro fuori dal compilatore, oppure (B) impacchettare dentro `pezzo`,
    che però vuol dire cambiare `compila_fpga.py`. Scelgo A, l'unica dentro il vincolo.
  - Segnali rossi: la regola dei nomi sta in due posti, ma voluto per l'indipendenza; va però scritta senza ambiguità
    (N3).
  - Guasto realistico: l'impacchettamento allarga il cono di un D che sta in un'altra FPGA. È coperto dall'esclusione
    (C1).
- **2. Qualità.** N4 (due righe che si contraddicono), N5 (errori).
- **3. Prove.**

```
CODE PATHS (proposti)                                   PROVE DEL PIANO
[+] compila_fpga_pacchi(f, F, pacchi, **kw)
  ├── pacchi=False -> compila_fpga                       [★★★ prova 1]
  ├── d0: funzione | oggetto (impronta) | dividi_fpga    [★★ prova 3 / mutante "oggetto ignorato" (prova 6)]
  ├── esclusione (indirizzi di letture anticipabili)     [★★★ prova 3 caso fatto apposta + mutante "esclusione tolta"]
  ├── impacchetta(dove) per (bus, FPGA)                  [★★ prova 2 (dove=None); ★★★ uguali per FPGA; GAP ordine nomi (N3)]
  ├── padroni_pacchi + fissa_per                         [★★★ FPGA giusta; GAP mutante che la esercita (N2)]
  ├── compila_fpga(h, divisione=fissata)                 [★★★ prova 3 interprete, anche con solo_tagliate]
  ├── ErroreA2 dei controlli di impacchetta              [GAP: nessuna prova del messaggio (N5)]
  ├── senza contatori -> = pacchi=False                  [★★★ prova 4]
  └── 64 core k 96 / k 80                                [★★ prova 5]
COPERTURA: 7/9 rami con prova ★★ o più | GAP: 2 (N2, N3), 1 BASSO (N5)
```

  - Prove da aggiungere:
    - mutanti M2 e M3 (N2): `Value: protects=pacco nella FPGA dei suoi contatori; fails_when=padroni_pacchi o fissa_per sbagliano FPGA; why_new=M1 si ferma prima; seam=none; no_claim=non misura il guadagno`
    - una riga di `uguali` con un bus diviso in ordine "scambiato" (N3).
  - Test Plan Artifact e lista JSONL di gstack: presentati qui, non salvati nello stato di gstack.
- **4. Prestazioni.** Con l'esclusione i coni non crescono. L'esclusione costa parole solo dove ci sono contatori negli
  indirizzi (N1): −1,9 % di parole sul mio generatore, 0 sul 64 core.
- **Outside voice:** Codex non è installato (`command -v codex`: assente), e questa istanza non ha lo strumento per
  lanciare un sotto-agente: **non disponibile**. Questo rapporto è già la seconda opinione indipendente che il chiamante
  ha chiesto.
- **NOT in scope:** l'opzione dentro `compila_fpga` (va chiesto a Mirko); impacchettare registri che non sono i
  contatori.
- **Failure modes:** nessun programma sbagliato trovato (4.000 + 3.000 + 600 corse); nessuna fermata da R1 con
  l'esclusione; resta la fermata voluta di N5.
- **Parallelizzazione:** un solo filone, in sequenza.

## Decision ledger (punti dove la skill chiederebbe: deciso dal revisore)

| ID | Scelta | Deciso dal revisore | Perché |
| --- | --- | --- | --- |
| D1 | N1: regola dell'esclusione | tenere la regola del piano e scrivere che è prudente; la regola fine solo con il suo giro di prove | sul 64 core sono uguali; la regola semplice è già provata |
| D2 | N2: mutante "a cavallo" | M2 + M3 al posto di "`dove` ignorato" | M1 non arriva mai alla prova |
| D3 | N3: ordine dei nomi | "in ordine di FPGA, poi di indice" scritto nel piano | una sola lettura per due programmi indipendenti |
| D4 | N4 | tenere il passo 3 (import da `misura.py`) | lo usa già `prova_misura.py` |
| D5 | N5 | facoltativo: escludere al posto di fermarsi | il piano oggi si ferma con un errore chiaro, accettabile |

## Completion summary

- Step 0: scope accepted as-is
- Reality rows: 7/7, unverified=1 (prova 5)
- Architecture: 0 rilievi seri; Code Quality: N4, N5; Test: N2, N3; Performance: N1
- Outside voice: non disponibile (Codex assente, nessun sotto-agente)
- Giro 2: CRITICO 0, ALTO 0, MEDIO 0, BASSO 5. Esito: **PULITO**

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 2 | CLEAR (solo bassi) | 5 bassi |
| Outside Review | codex (non installato) | Independent 2nd opinion | 0 | unavailable | — |

- **VERDICT:** PULITO (0 CRITICI, 0 ALTI). I 5 bassi vanno corretti o scritti con il motivo.
