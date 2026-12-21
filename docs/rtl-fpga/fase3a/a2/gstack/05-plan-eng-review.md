# A2, piano v5: `plan-eng-review` del giro 5 (revisore, 21/12/2026)

Oggetto (fisso): `docs/rtl-fpga/fase3a/a2/PIANO-A2.md` v5 (commit `0882f2d4` e `9ff2c90f`), con le risposte ai rilievi
di `gstack/04-plan-eng-review.md` e `gstack/04b-revisore-esterno.md`. Le righe citate "r." sono del piano v5.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato con prove eseguite** (programmi in `/tmp/a2-rev5/`, comandi in fondo):
  - la matrice vera di oggi e di A2 (a) a k 96, dai pickle del revisore del giro 2 (`/tmp/a2-est2/*.pkl`): parole
    34.865 e 20.165, scrittore più carico 35.840 B e 8.960 B, lettore più carico 9.792 B e 5.632 B (FPGA 1), lettore
    medio a blocchi 8.960 B e 5.312 B (`matrici.py`);
  - gli ingressi di `otto.py` sulla corsa vera (`python3 -I conto/otto.py risultati/corsa-21-12.txt`: L_r 1.152 ns,
    L_w 208 ns, B_r 12,60, B_w 14,31);
  - la regola del verdetto v5, scritta in Python riga per riga (`scelta.py`, `numeri.py`, `giro4.py`), con i due
    controesempi del giro 4 e con controesempi nuovi;
  - la probabilità di "meglio" per caso con la regola v5 (`caso15.py`, 4 semi da 400.000 prove);
  - le righe citate di `compila_fpga.py` (236, 240, 279, 288), `vcpl_prima` in `sposta.py` (r. 134), i modi
    `tabella` e `generato` dell'interprete, `dividi_fpga(..., fissa=None)` (r. 58), la struttura di `fnx.py`
    (`registro` r. 69-75, `op` r. 85-114, `prossimo`, `scrivi`, `uscita` r. 140-157).
- **NON verificato:** nessuna compilazione rifatta (non serviva a provare un rilievo); che `oggi (a)` con l'ordine di
  oggi e `oggi (b)` con il seme 1 diano davvero la stessa compilazione (il piano lo assume, r. 112-114 e 177-178);
  k 80; i tempi del passo 4 (presi dal giro 4); B2-B4 oltre a quello che serve a B1.

## Esito: PULITO

Rilievi provati: **CRITICO 0, ALTO 0, MEDIO 1, BASSO 4.**

**Risposta alla domanda centrale.** Sì: la regola del verdetto, così com'è scritta alle r. 108-118, dà un solo esito
per ogni insieme di margini. Ho provato a romperla in sei modi (sotto, "Confermati" punto 1). Non ci sono riuscito
dentro la regola. Ci sono riuscito in tre punti che stanno **intorno** alla regola:
- dopo un "piano B", il passo B1 può dare due esiti diversi con gli stessi numeri (MEDIO 1);
- il piano non dice quale lettore entra nel caso leggero (BASSO 2);
- il piano non dice con quante cifre si confrontano i margini (BASSO 3).

In tutti e tre ho trovato numeri plausibili che cambiano l'esito. Per i BASSI la finestra è stretta (0,15 % e 0,4 %
del margine).

## Confermati (con la prova)

1. **Il verdetto v5 è univoco.** `giro4.py` rifà i due controesempi del giro 4 con la regola v5:
   - R1 del giro 4 → scelte oggi (b), A2 (a); pesante "meglio", leggero "meglio" → **A2 tiene**. Ora è l'unica lettura,
     perché la r. 115 dice "solo le divisioni scelte, con lo spostamento", e la r. 117-118 dice che gli altri casi si
     stampano soltanto;
   - R2 del giro 4 (parità) → a parità di punto più basso vince il punto più alto più alto (r. 112): oggi prende (b),
     il pesante esce "uguale" → **piano B**, un solo esito.
   - Gli altri modi in cui ho provato a romperla, senza riuscirci:
     - parità anche del punto più alto: la r. 113 dice "(a)";
     - k diversi: la scelta si fa per ogni k (r. 111);
     - 250 o 375 MHz: i margini si moltiplicano tutti per 1,5 (`otto.py` r. 187), quindi le scelte e i giudizi non cambiano;
     - campi che si toccano in un punto: la r. 106 dice "uguale".
2. **R3 del giro 4 è chiuso.** Le r. 146-151 mettono il controllo nodo per nodo su tutti gli `extract` e su tutti i
   posti del `concat`, e la r. 154-155 il mutante nella foglia dell'albero. In `fnx.py` un nodo è
   `(nome, w, args, interi)` (r. 112): "operazione, larghezza, argomenti" più il bit dell'`extract` coprono il
   mutante del giro 4.
3. **R5 del giro 4 è chiuso, e `9ff2c90f` ha i conti giusti.** Indici 0-3 da 1 bit, 4 da 4 bit, 5-17 da 1 bit:
   4 + 13 = 17 contatori da 1 bit, 18 contatori in tutto, indici da 0 a 17 completi. Quindi 2 registri nuovi (16 + 1)
   e il contatore da 4 bit in mezzo: il caso prende l'errore "indice del nome al posto del posto fra quelli da 1 bit".
4. **R6 del giro 4 è chiuso.** `grep -n`: `caselle = ...` r. 236, `range(-(-r['larghezza'] // 16))` r. 240,
   `coppie = collections.Counter()` r. 279, `'coppie': dict(coppie)` r. 288. Il piano cita r. 236-241 e 279-288.
5. **"Lettore medio" del giro 4 (aperto) è scritto** (r. 135): media delle colonne, a blocchi. Resta da scrivere
   dove entra (BASSO 2).
6. **Numeri del piano rifatti:** 20.165 parole e 8.960 B dello scrittore più carico con A2 (a) (`matrici.py`); 9.792 B
   del lettore più carico di oggi (FPGA 1); 2.048 = 128 × 16 e 192 = 12 × 16; 22 compilazioni.

## Rilievi

### MEDIO 1 — La scelta guarda solo il caso pesante: può scartare la divisione con cui A2 passa, e poi B1 ha due letture

Il piano dice:
- r. 111-112: per ogni circuito si sceglie la divisione "con il punto più basso più alto nel caso pesante";
- r. 116-117: poi si guarda anche il caso leggero, ma solo con quella divisione;
- r. 186-187: "B1, se con la divisione rifatta il VCPL della FPGA padrona dei contatori sale e i margini scendono: si
  usa la divisione (a)".

Prova (`python3 -I /tmp/a2-rev5/scelta.py`). Numeri a k 96 con lo spostamento:
- t_x vengono da `otto.py` con la matrice vera: oggi 5,728 / 10,823 µs, A2 3,560 / 7,510 µs (leggero / pesante);
- per A2 (b) uso lo stesso t_x di A2 (a), perché le parole sono quasi uguali: 20.220-20.252 contro 20.165, giro 1.

| | VCPL | pesante | leggero |
| --- | --- | --- | --- |
| oggi (a) | 5.135 / 5.100 / 5.150 | 1,2202-1,2321 | 1,4675-1,4819 |
| oggi (b) | 5.135 / 5.300 / 5.350 | 1,1746-1,2237 | 1,4126-1,4718 |
| A2 (a) | 5.300 / 5.420 / 5.560 | 1,2792-1,3419 | 1,4568-1,5282 |
| A2 (b) | 5.520 / 5.535 / 5.550 | 1,2815-1,2884 | 1,4594-1,4673 |

Uscita:
- regola v5: scelte oggi (a), A2 (b); pesante "meglio", leggero "peggio" → **piano B**;
- la stessa regola con A2 (a): pesante "meglio", leggero "uguale" → **A2 tiene**.

I numeri sono plausibili:
- A2 (b) sta a +7,5-8,1 % su 5.135; i prototipi con la divisione rifatta erano a +8,6-11 % (r. 16-17);
- il campo di A2 (a) è largo il 4,9 %; il rumore misurato nella divisione fissata è il 4,8 % (r. 18-19).

Poi B1 non si decide con questi numeri:
- il pesante di (b) sale rispetto ad (a): 1,2815 contro 1,2792 come punto più basso;
- il leggero di (b) scende: 1,4673 contro 1,5282 come punto più alto;
- il VCPL di (b) sale come mediana (5.535 contro 5.420) e scende come massimo (5.550 contro 5.560).

Quindi una lettura applica B1 e A2 passa con la divisione (a). L'altra non lo applica e va a B2/B3, cioè +1 giorno
ciascuno (r. 197 e 200), e poi a B4, che vuole il sì di Mirco.

Perché MEDIO e non ALTO: il verdetto in sé ha un solo esito. Nessuna lettura ferma A2, perché fermarsi è l'ultima
opzione (r. 205). Il danno è tempo perso, oppure A2 portato a Mirco come "non tiene" quando una divisione già
misurata lo fa tenere.

Come si sistema (una delle due):
- (i) scrivere B1 nei numeri del verdetto: "se A2 non tiene con la divisione scelta, si rifà la stessa regola con
  l'altra divisione di A2; se tiene, A2 tiene con B1". Con un'altra scelta in più, va riscritto anche il limite "per
  caso" della r. 120-122;
- (ii) scegliere la divisione guardando tutti e due i casi.

### BASSO 1 — "1 volta su 15" non vale più con la regola di parità aggiunta in questo giro

La r. 120-122 dice 6,7 %, cioè circa 1 su 15. Quel numero viene da `/tmp/a2-est4/caso.py`, che a parità prende
sempre (a). La regola v5 a parità prende invece il punto più alto più alto (r. 112).

Prova: `python3 -I /tmp/a2-rev5/caso15.py`, con la regola v5 e A2 uguale a oggi:
- 0,0518; con altri 3 semi 0,0523, 0,0531 e 0,0523;
- la stessa simulazione con "a parità (a)" dà 0,0671 (`caso15_vecchia.py`), cioè il numero del giro 4.

Quindi il numero vero è circa il 5,2 % (1 su 19). Il piano sbaglia dalla parte prudente, quindi non cambia nessuna
decisione. Va scritto il numero giusto. Se si sistema il MEDIO 1, il numero va rifatto con la regola nuova.

### BASSO 2 — Il piano non dice quale lettore entra nel caso leggero e quale nel pesante

Le parole "pesante" e "leggero" compaiono solo alle r. 112-117 e non sono definite nel piano. Vengono da `otto.py`
r. 136-137:
- leggero = `R_MIN`, che il commento della r. 20 chiama "lettore più carico almeno la media";
- pesante = `R_MAX`.

La r. 135 dà tre numeri della matrice vera (scrittore più carico, lettore più carico, lettore medio), ma non dice
quale va dove. Le due letture ci sono già state:
- il giro 2 ha usato il lettore più carico in tutti e due i casi (`02b`, r. 51-52 e 129);
- il giro 4 ha usato la media nel caso leggero (`/tmp/a2-est4/caso.py`).

Prova: `python3 -I /tmp/a2-rev5/numeri.py`, riga "1)". Divisioni scelte: oggi 5.135 / 5.150 / 5.170, A2
5.545 / 5.570 / 5.600:
- leggero con il lettore medio: leggero "peggio" → **piano B**;
- leggero con il lettore più carico: leggero "uguale" → **A2 tiene**.

La finestra è stretta: le due soglie sono 1,0717 e 1,0732 (`letture.py`). Come si sistema: una riga nella sez. 3 o al
passo 5, per esempio "leggero = lettore medio, pesante = lettore più carico; lo scrittore più carico in tutti e due".

### BASSO 3 — Il piano non dice con quante cifre si confrontano i campi

`otto.py` stampa i margini con 2 decimali (r. 188 e 220). Il piano non dice se il verdetto si legge da quella stampa
o si calcola con tutte le cifre.

Prova: `numeri.py`, riga "2b)". Oggi 5.135 / 5.170 / 5.200, A2 5.560 / 5.700 / 5.808, cioè +4,5 % di campo:
- con tutte le cifre: pesante "meglio" (A2 da 1,22454, oggi fino a 1,22375), leggero "uguale" → **A2 tiene**;
- a 2 decimali: pesante 1,22 contro 1,22, i campi si toccano → "uguale" → **piano B**.

Come si sistema: "il verdetto lo calcola `otto.py` con tutte le cifre e lo stampa in una riga".

### BASSO 4 — La prova di uguaglianza non guarda il valore iniziale dei registri nuovi

- La r. 65 dice che il valore iniziale del registro nuovo è fatto dai 16 valori iniziali.
- La simulazione parte da uno stato a caso (r. 139), quindi il valore iniziale non si usa mai.
- Il controllo nodo per nodo (r. 146-151) guarda i nodi e il `next`. In `fnx.py` il valore iniziale sta in `regs[i]['init']`
  (r. 72), fuori dai nodi.

Quindi un errore nell'ordine dei bit del valore iniziale passa tutte e due le prove. Nel 64 core non cambia niente,
perché tutti i contatori partono da 0 (`03b`, punto 2) e ogni ordine dà 0. Conta per un chip nuovo, cioè quando la
trasformazione passa al compilatore (r. 216-217).

Come si sistema:
- aggiungere al controllo diretto "valore iniziale bit per bit";
- nel caso a mano, contatori con valori iniziali diversi da 0.

## Aperti (non provati, da guardare)

- Il controllo nodo per nodo (r. 148-151) nomina i nodi e il `next` dei registri nuovi. Non nomina il `next` degli
  altri registri, le scritture di memoria e le uscite, che in `fnx.py` stanno fuori dai nodi (`regs`, `mems[..]['scritture']`,
  `uscite`, r. 140-157). La simulazione con lo stato a caso probabilmente li prende. Non ho costruito un mutante che
  passi tutte e due le prove. Scriverlo costa una riga.
- "Gli stessi argomenti" (r. 149): in `fnx.py` gli interi (`interi`: costanti, posizioni degli `extract`) stanno a parte
  dagli `args`. Conviene scrivere che si confrontano anche quelli.
- `oggi (a)` con l'ordine di oggi uguale a `oggi (b)` con il seme 1 (r. 112-114 e 177-178): il giro 4 l'ha
  controllato solo con il km1 di KaHyPar (113.539). Che la strada con `fissa=` dia la stessa compilazione non l'ha
  provato nessuno. Se non è così, il punto in comune non c'è e le 22 compilazioni diventano 23. Si controlla nel
  passo 4 confrontando i due VCPL.
- Se una delle 22 compilazioni fallisce, la regola non dice cosa fare con un campo da 2 punti.

## Come ho seguito la skill

Skill usata: gstack → `plan-eng-review`. L'ho letta da `~/.claude/skills/gstack/plan-eng-review/SKILL.md`, perché lo
strumento Skill non la apre direttamente. Poi ho letto `sections/preamble.md` e tutte le 1.788 righe di
`sections/review-sections.md`.

- **Inizio:** ho lanciato `gstack-skill-start` (`SESSION_ID 408-1797882402-2b1712a2`).
- **Due domande dell'avvio,** aggiornamento di gstack (1.111.7.0 → 1.113.1.0) e telemetria: **deciso da Claude, da
  rivedere:** non ho aggiornato e non ho cambiato niente. Cambiano la macchina, e il compito dice di non modificare
  altri file.
- **Scope gate:** l'oggetto l'ha dato chi mi ha lanciato (il percorso del piano), quindi caso 2, senza domanda.
- **Brain context:** "brain unreachable; no cache available".
- **Design doc check:** "No design doc found", "No CEO plan found".
- **Prerequisite Skill Offer** (`/office-hours`): **deciso da Claude, da rivedere:** B, salto, perché è il giro 5 di un
  piano già rivisto.
- **Prior learnings:** 3. Il più vicino è `prova-otto-p99-uguale-p50` (8/10, 21/12): "un caso a mano con due numeri
  uguali non prende chi legge quello sbagliato". È la stessa forma del BASSO 2, applicata ai lettori della matrice.
  **Prior learning applied: prova-otto-p99-uguale-p50 (confidence 8/10, from 2026-12-21).**
- **`cross_project_learnings` non impostato:** **deciso da Claude, da rivedere:** lasciato com'è.
- **Retrospettiva:** `git log` sul piano dà 5 versioni (v1-v5) e nessun revert.
- **Ricerca web** (Aside o WebSearch): non serve. Il piano non porta un'architettura nuova: è una trasformazione del
  FNX-IR e un conto.

### Step 0, Scope Challenge
- **A:**
  - cosa c'è già: `fnx.py`, `interprete.py`, `compila_fpga`, `dividi_fpga(fissa=)`, `sposta.py` (`vcpl_prima`),
    `otto.py`/`otto.awk`/`prova_otto.sh`, `albero.py`, `stima.py`;
  - lavoro minimo: `impacchetta.py`, `uguali.py`, `misura.py`, le due opzioni del conto;
  - conto della complessità: 3 file nuovi e 3 cambiati (`otto.py`, `otto.awk`, `prova_otto.sh`), 0 classi o servizi
    nuovi;
  - `TODOS.md`: nessuna voce su A2;
  - distribuzione: non serve, perché sono strumenti di misura.
- **B:** meno di 8 file e meno di 2 classi nuove, quindi saltato, come dice la skill.
- **C:** rilievi dello Step 0: nessuno. Esito: **scope accepted as-is**.
- **Reality rows** (`gstack-plan-reality rows --phase eng`):

| Premessa | Fonte | Esito |
| --- | --- | --- |
| R1-R6 del giro 4 chiusi | piano r. 111-122, 146-159; `compila_fpga.py` r. 236-288 | sì, con BASSO 1 nato dalla correzione di R2 |
| verdetto univoco | `giro4.py`, `scelta.py`, `numeri.py` | sì dentro la regola; fuori no (MEDIO 1, BASSI 2-3) |
| 20.165 parole, 8.960 B, 9.792 B | `matrici.py` | vero |
| 1 su 15 | `caso15.py` | superato: 5,2 % (BASSO 1) |
| `vcpl_prima`, `fissa=`, `tabella`/`generato` | `sposta.py` r. 134, `dividi_fpga.py` r. 58, `interprete.py` r. 4-5 | vero |
| oggi (a) = oggi (b) seme 1 | solo km1 (giro 4) | unverified |

REALITY: premise-table finding 6 premesse, 1 superata (BASSO 1), unverified=1 docs/rtl-fpga/fase3a/a2/PIANO-A2.md:112
REALITY: already-done pass nessun codice A2 oltre `albero.py` e `stima.py` (`ls lab/rtl-fpga/fase3a/a2/`; ultimo commit sul piano 9ff2c90f) docs/rtl-fpga/fase3a/a2/PIANO-A2.md:131
REALITY: surface-check pass funzioni e opzioni citate esistono lab/rtl-fpga/fase2/compilatore/sposta.py:134
REALITY: binding-decisions pass `gstack-decision-search` vuoto; regole di CLAUDE.md rispettate (piano B prima di fermarsi) docs/rtl-fpga/fase3a/a2/PIANO-A2.md:205
REALITY: numbers finding 1 numero superato (BASSO 1) docs/rtl-fpga/fase3a/a2/PIANO-A2.md:120
REALITY: deferred-asks pass nessuna issue collegata docs/rtl-fpga/fase3a/a2/PIANO-A2.md:1
REALITY: pr-count pass nessuna PR, solo commit su `claude/agenti` docs/rtl-fpga/fase3a/a2/PIANO-A2.md:208

### Sezione 1, Architettura
- `[INFORMATIONAL] (confidence: 8/10) docs/rtl-fpga/fase3a/a2/PIANO-A2.md:111-117,186-187` — MEDIO 1. Testo: "quella
  con il punto più basso più alto nel caso pesante" / "B1, se con la divisione rifatta il VCPL della FPGA padrona dei
  contatori sale e i margini scendono".
- `[INFORMATIONAL] (confidence: 8/10) docs/rtl-fpga/fase3a/a2/PIANO-A2.md:115-117` — BASSO 2 e BASSO 3.
- Due forme (design-twice): il piano non porta un modulo nuovo con un'interfaccia pubblica. `impacchetta.py` è un
  filtro FNX-IR → FNX-IR, quindi questa parte non si applica. Le otto bandiere: nessuna. La regola delle caselle sta in
  un posto solo (`compila_fpga.py`); `dividi_fpga._parole` la ripete solo per i pesi (r. 9-11 del piano, già scritto).
- Dispositions: MEDIO 1 → D1; BASSO 2 → D3; BASSO 3 → D4.

### Sezione 2, Qualità
- `[INFORMATIONAL] (confidence: 9/10) docs/rtl-fpga/fase3a/a2/PIANO-A2.md:120-122` — BASSO 1. Testo: "circa 1 volta
  su 15 per k (6,7 %, revisore del giro 4 ...)".
- Codice in comune: nessuna proposta (rubrica: servono due chiamanti veri; qui non ci sono).
- Dispositions: BASSO 1 → D2.

### Sezione 3, Prove
Non c'è un framework di prove: le prove del progetto sono script (`prova_otto.sh`, `prove.sh`). Lo dice anche il
learning `gate-diff-misses-italian-test-names`.

```
CODE PATHS                                                   DECISIONE
[+] a2/impacchetta.py                                        [+] verdetto (sez. 3)
  ├── [PIANO ★★★] gruppi, indici, buchi, doppi (r. 53-58)      ├── [PIANO ★★★] scelta e parità (r. 111-113)
  ├── [PIANO ★★★] 6 casi che fermano (r. 160-162)              ├── [PIANO ★★ ] solo divisioni scelte (r. 115-118)
  └── [GAP] valore iniziale (BASSO 4)                         ├── [GAP] lettore del caso leggero (BASSO 2)
[+] a2/uguali.py                                              ├── [GAP] cifre del confronto (BASSO 3)
  ├── [PIANO ★★★] nodo per nodo + 2 mutanti (r. 146-155)       └── [GAP] B1 dopo un "piano B" (MEDIO 1)
  ├── [PIANO ★★ ] 20 semi × 20 cicli (r. 139-145)
  └── [GAP] init, next degli altri, scritture, uscite (BASSO 4, aperto)
[+] a2/misura.py: [PIANO ★★] due padroni → si ferma (r. 162)
[+] conto/otto.py + otto.awk: [PIANO ★★★] caso a mano con W, R max e R medio diversi (r. 135)
COPERTURA: 15 strade, 11 con prova nel piano, 4 buchi (MEDIO 1, BASSI 2-4)
```

Test Plan Artifact (**non salvato**: il compito permette di scrivere solo questo file):
- **Edge Cases:**
  - caso a mano con valori iniziali diversi da 0.
    Value: protects=init del registro nuovo bit per bit; fails_when=bit dell'init in ordine sbagliato; why_new=stato a caso e
    nodo per nodo non lo guardano; seam=none; no_claim=effetto sul 64 core (init tutti 0)
  - verdetto su numeri finti in cui scelta e leggero si contraddicono (`scelta.py`).
    Value: protects=B1 scritto nei numeri; fails_when=B1 non riprova l'altra divisione; why_new=nessuna prova del verdetto
    nel piano; seam=none; no_claim=numeri veri
- **Critical Paths:**
  - `otto.py` stampa il verdetto con tutte le cifre, e `prova_otto.sh` ha un caso a 2 decimali dalla parte sbagliata.
    Value: protects=verdetto univoco; fails_when=confronto sui numeri stampati; why_new=otto.py stampa .2f (r. 188);
    seam=none; no_claim=nessuno oltre protects
- **Tests to Retire:** none.
- **Pending Decisions:** none (D1-D5 decise da Claude, da rivedere).
- Dispositions: BASSO 4 → D5.

### Sezione 4, Prestazioni
- Nessun rilievo nuovo. La memoria (`tabella` 1,2 GB; `generato` 8,8 GB, uno alla volta) e i tempi (5-7 h) sono quelli
  controllati al giro 4. Questo giro non li cambia.

### Outside Voice
- Preflight: `codex` non c'è (`command -v codex` vuoto) e `codex_reviews` non è impostato. Il ramo è quindi la riserva
  nativa, cioè un'altra istanza di Claude.
- Io non posso lanciare un'altra istanza: non ho lo strumento Agent. Copertura esterna: **unavailable** in questa
  skill.
- Per `CLAUDE.md` il revisore esterno lo lancia chi mi ha lanciato: è un'istanza nuova, che riceve solo i file e la
  domanda (`05b-...`). Questo rapporto non lo sostituisce.

### Decisioni (ai punti di approvazione: **deciso da Claude, da rivedere**)

| ID | Rilievo | Scelta | Stato |
| --- | --- | --- | --- |
| D1 | MEDIO 1 | A) scrivere B1 nei numeri del verdetto (riprova con l'altra divisione di A2) e rifare il limite "per caso" | approvato (auto) |
| D2 | BASSO 1 | A) scrivere il numero giusto, circa 5,2 % (1 su 19), o quello della regola dopo D1 | approvato (auto) |
| D3 | BASSO 2 | A) una riga: leggero = lettore medio, pesante = lettore più carico, scrittore più carico in tutti e due | approvato (auto) |
| D4 | BASSO 3 | A) verdetto calcolato da `otto.py` con tutte le cifre, stampato in una riga | approvato (auto) |
| D5 | BASSO 4 | A) init bit per bit nel controllo diretto e caso a mano con init diversi da 0 | approvato (auto) |

Approval readiness: PASS (D1-D5, auto, da rivedere). TODOS.md: nessuna voce proposta.

### Uscite richieste
- **NOT in scope:** k 80 misurato, lr10 con il suo FNX-IR, B2-B4 (sono del piano B), il compilatore vero.
- **What already exists:** la sez. A dello Step 0.
- **Failure modes:**
  - verdetto letto da numeri a 2 decimali: silenzioso (BASSO 3);
  - B1 non applicato: silenzioso (MEDIO 1);
  - init sbagliato: silenzioso, ma senza effetto sul 64 core (BASSO 4).
  - Nessun buco critico: tutti hanno una correzione da una riga.
- **Parallelizzazione:** sequenziale; non c'è niente da fare in parallelo.
- **Implementation Tasks** (P2, solo testo del piano, circa 15 min ciascuno):
  - T1: D1 B1 nei numeri;
  - T2: D2 numero "per caso";
  - T3: D3 lettori dei due casi;
  - T4: D4 cifre;
  - T5: D5 init.
  - `gstack-tasks prior`: nessuna lista precedente.
  - Il JSONL e `gstack-tasks add` **non sono scritti**: il compito permette di scrivere solo questo file.
- **Review Log e dashboard:** **non salvati**, per lo stesso motivo. Campi: skill plan-eng-review, status issues_found,
  unresolved 0, critical_gaps 0, commit `9ff2c90f`.
- **Completion summary:**
  - Step 0: scope accepted as-is;
  - Reality rows: 7/7 righe (`PLAN_REALITY: phase=eng rows=7/7 missing=none unverified=1 verdict=complete`), 1 premessa non verificata;
  - Architettura: 3 rilievi (MEDIO 1, BASSI 2-3);
  - Qualità: 1 (BASSO 1);
  - Prove: diagramma fatto, 4 buchi;
  - Prestazioni: 0;
  - TODOS: 0;
  - failure modes critici: 0;
  - decisioni aperte: 0;
  - Outside voice: unavailable (nessuno strumento Agent; il revisore esterno lo lancia chi mi ha lanciato);
  - Lake Score: 5/5.
- **Telemetria di fine:** non lanciata, perché la telemetria è spenta (`TELEMETRY: off`) e scrive nello stato di gstack.

## Suppressed findings (appendice)
- r. 18-19: "+4,8 %" fra 5.058 e 5.314. Viene da (5.314 − 5.058) / 5.314. Contato da 5.058 sarebbe +5,1 %. È solo una
  scelta di base e non cambia niente (confidence 3/10 che sia un errore).

## Giri

- Giro 1: `01` 2 ALTO, 3 MEDIO, 6 BASSO; `01b` 1 ALTO, 3 MEDIO, 4 BASSO.
- Giro 2: `02` 0 ALTO, 2 MEDIO, 6 BASSO; `02b` 1 ALTO, 0 MEDIO, 4 BASSO.
- Giro 3: `03` 0 ALTO, 1 MEDIO, 4 BASSO; `03b` 0 ALTO, 1 MEDIO, 4 BASSO.
- Giro 4: `04` 0 ALTO, 1 MEDIO, 1 BASSO; `04b` 1 ALTO, 2 MEDIO, 3 BASSO.
- Giro 5, questo: **CRITICO 0, ALTO 0, MEDIO 1, BASSO 4 → PULITO** per questa skill. Il MEDIO e i BASSI vanno corretti o
  scritti con il motivo, e la correzione ripassa da un revisore nuovo. Manca il revisore esterno del giro 5.

## Comandi

```
cd /tmp/a2-rev5
python3 -I matrici.py        # matrice vera di oggi e A2 (a), k 96 (pickle del giro 2)
python3 -I letture.py        # soglie dei casi leggero (2 letture) e pesante
python3 -I giro4.py          # controesempi del giro 4 con la regola v5: un solo esito
python3 -I scelta.py         # MEDIO 1
python3 -I caso15.py         # BASSO 1 (regola v5: 0,0518); caso15_vecchia.py: 0,0671; c1-c3.py: altri semi
python3 -I numeri.py         # BASSO 2 (riga 1) e BASSO 3 (riga 2b)
cd /home/claude/fenvix/lab/rtl-fpga/fase3a && python3 -I conto/otto.py risultati/corsa-21-12.txt   # ingressi
```

## GSTACK REVIEW REPORT

| Review | Trigger | Runs | Status | Findings |
| --- | --- | --- | --- | --- |
| Eng Review | `/plan-eng-review` | 1 (giro 5) | issues_found (PULITO per CLAUDE.md) | CRITICO 0, ALTO 0, MEDIO 1, BASSO 4 |
| Outside Voice | nativa | 0 | unavailable | il revisore esterno lo lancia chi mi ha lanciato |

- **UNRESOLVED:** 0. D1-D5 sono decise da Claude e da rivedere.
- **VERDICT:** ENG CLEARED, cioè 0 CRITICO e 0 ALTO. Le correzioni D1-D5 ripassano da un revisore nuovo.
