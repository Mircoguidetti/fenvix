# A2, piano v6: `plan-eng-review` del giro 6 (revisore, 21/12/2026)

Oggetto (fisso): `docs/rtl-fpga/fase3a/a2/PIANO-A2.md` v6 e la regola del verdetto scritta come programma,
`lab/rtl-fpga/fase3a/a2/verdetto.py`, con la sua prova `lab/rtl-fpga/fase3a/a2/prova_verdetto.sh` (commit `08f3436b`,
HEAD `ead813e4`). Le righe "r." sono del piano v6, "v." di `verdetto.py`, "p." di `prova_verdetto.sh`.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato con prove eseguite** (programmi e ingressi in `/tmp/a2-rev6/`, comandi in fondo):
  - `bash a2/prova_verdetto.sh` → `PROVA VERDETTO: OK`, uscita 0;
  - tutti i rilievi del giro 5 (`05-...` e `05b-...`) uno per uno, sul diff `9123e917..HEAD`;
  - `verdetto.py` su 8 ingressi miei (i controesempi del giro 5, i numeri dei prototipi, "solo A2 (b) passa", NaN,
    oggi (a) con 3 VCPL uguali, rumore piccolissimo e rumore enorme);
  - due mutanti di `verdetto.py` contro la prova (`/tmp/a2-rev6/mut/`);
  - la probabilità di "passa" per caso: quella del programma, quella esatta con 11 valori indipendenti, e quella con
    il rumore fatto come lo descrive il piano (`nullo.py`, `punto.py`, 200.000 prove per riga);
  - nel codice: `dividi_fpga(..., seme=1, ..., fissa=None)` (`dividi_fpga.py` r. 58), `compila_fpga` (r. 193),
    l'ordine dei registri in `compila_fpga.py` (`for i, r in g.regs.items()`, r. 57, 60, 70, 237), il ciclo di
    `otto.py` (`periodo = 1e6 / voci['obiettivo_hz']`, r. 178), `obiettivo_hz 27810` in `fase2/numeri/dati.txt` r. 3;
  - i tempi di compilazione della fase 2 (`t8-64core-k80-sposta.txt`, `t8-64core-k96-sposta.txt`) e dei revisori
    (`02b`, r. 15-16).
- **NON verificato:** nessuna compilazione (il compito dice che non servono); se cambiare solo l'ordine dei registri
  cambia il VCPL (aperto 1, sotto: servono due compilazioni da 15-20 min); k 80; B2-B4.

## Esito: PULITO

Rilievi provati: **CRITICO 0, ALTO 0, MEDIO 1, BASSO 4.**

**Risposte alle domande.**
- **I rilievi del giro 5 sono chiusi?** Sì, tutti e dieci (tabella sotto). Resta aperto solo un "aperto" del
  revisore esterno (rumore dell'ordine), che non era un rilievo.
- **Il programma fa quello che dice, con un solo esito per ogni ingresso?** Sì. Il programma non ha niente di
  casuale fuori dal "per caso" (seme fisso), le parità sono tutte risolte e "meglio" e "peggio" non possono uscire
  insieme. L'unico ingresso che passa i controlli e dà un esito senza senso è un `nan` (BASSO 2).
- **"Basta una delle due divisioni di A2" è giusto per il compilatore?** Sì. Le due strade si possono costruire tutte
  e due con quello che c'è, e (a) è proprio "dividere prima di impacchettare". Il prezzo della scelta (due tentativi
  invece di uno) entra nel numero "per caso": 2,8 % con una sola divisione, 5,2 % con "basta una".
- **La simulazione "per caso" è sensata?** In parte. Conta bene la scelta e i due tentativi, ma il numero che stampa
  è quasi una costante (circa 5,2 %, qualunque siano i numeri). Con il rumore fatto come lo descrive il piano
  viene dal 5,3 al 9,5 %. Se l'ordine dei registri non fa rumore, viene il 18 % (MEDIO 1 e aperto 1).
- **Il resto del piano regge?** Sì: quattro BASSI di scrittura e di prova, nessun errore nei numeri.

## Rilievi del giro 5: chiusi

| Rilievo | Dove si chiude | Prova |
| --- | --- | --- |
| 05 MEDIO 1 (B1 con due letture) | r. 118-120; v. 110-120 ("almeno una") | p. caso 4 = il controesempio del giro 5: "passa, con la divisione (a)" |
| 05 BASSO 1 (1 su 15) | r. 123-125 ("circa il 5 %"), v. 123-143 | il programma stampa 5,2 %; ma vedi MEDIO 1 |
| 05 BASSO 2 (quale lettore) | r. 108-110; docstring v. 8-10 | scritto |
| 05 BASSO 3 (cifre) | r. 111; v. 87, nessun arrotondamento | p. caso 5: 1,06915 contro 1,06905 → "meglio" |
| 05 BASSO 4 (valore iniziale) | r. 157-159 | scritto, anche nel controllo nodo per nodo |
| 05 aperto: next degli altri, memorie, uscite, interi | r. 156-157 | scritto, con "le scritture di memoria nel loro ordine" |
| 05 aperto: compilazione che fallisce | r. 161-162 | "ci si ferma" |
| 05b R1 ALTO (oggi (b) con 3 o 5 punti) | r. 112-113; v. 36-37, 82-83 | p. caso 3: "divisione di oggi (b)", "piano B"; p. caso 7: `oggi 96 b s1` → uscita 2 |
| 05b R2-R4 BASSI | r. 111, 123-125, 155-159 | scritti |
| 05b R5 BASSO (142, tempi) | r. 170, 186-189 | la spiegazione del 142 è tolta; i tempi ora dicono "la differenza viene dalla divisione" (1.151-1.331 s in tutto, `t8-*`) |
| 05b aperto 2 (`R` e non `stato()`) | r. 145-146 | scritto |

## Confermati (con la prova)

1. **La prova passa:** `bash lab/rtl-fpga/fase3a/a2/prova_verdetto.sh` → `PROVA VERDETTO: OK`, `exit=0`.
2. **Un solo esito per ogni ingresso.**
   - Le righe vanno in un dizionario per chiave (v. 64-72), quindi l'ordine delle righe del file non conta.
     L'ordine dentro un insieme è fisso (v. 36-37, 82).
   - Le parità: v. 103-107 (minimo, poi massimo, poi (a)); se passano tutte e due le divisioni di A2, v. 118-119.
   - "meglio" e "peggio" insieme non possono esistere: servirebbe min(A2) > max(oggi) ≥ min(oggi) > max(A2) ≥
     min(A2), che è impossibile.
   - L'ingresso incompleto, doppio, con `s1` in oggi (b), o con t_x leggero sopra il pesante esce con 2 (p. caso 7).
3. **I margini sono quelli di `otto.py`:** 250 × (ciclo − t_x) / VCPL (v. 87), ciclo = 1e9 / 27.810 ns = 35,958 µs
   (v. 45-50), come `otto.py` r. 178. Il clock moltiplica tutti i margini, quindi non cambia nessun confronto.
4. **Il caso "solo A2 (b) passa" funziona** (non è nella prova, vedi BASSO 1): ingresso `solob.txt`, A2 (a) "peggio",
   A2 (b) "meglio" e "meglio" → `passa, con la divisione (b)`, `VERDETTO: A2 tiene`.
5. **"Basta una" è giusto per il compilatore.**
   - (a) = dividere con KaHyPar il FNX-IR non impacchettato, poi impacchettare: la divisione è quella di oggi, ed è
     quello che fa la misura con `dividi_fpga(..., fissa=...)` (`dividi_fpga.py` r. 58).
   - (b) = impacchettare, poi dividere: è il compilatore di oggi sul FNX-IR nuovo.
   - Tutte e due si costruiscono con pezzi che ci sono, e la divisione non dipende da k (r. 185), quindi il
     compilatore può anche provarle tutte e due e tenere la migliore.
   - Il vantaggio di avere due tentativi è contato: con 11 valori indipendenti, "passa" per caso è 2,83 % con una
     sola divisione di A2 e 5,23 % con "basta una" (400.000 prove, `verdetto.scegli/passa/giudizio`).
   - Una condizione, già scritta nel piano: nel 64 core i 16 contatori di un gruppo hanno sempre lo stesso padrone
     (r. 59-61). Per un chip nuovo, (a) vuol dire impacchettare dentro ogni FPGA (r. 199-201).
6. **Conto delle corse:** 11 compilazioni per k (3 + 2 + 3 + 3), 22 in tutto; 6 divisioni di KaHyPar (oggi s1-s3,
   A2 s1-s3). Tempi: 22 × 545-923 s + 6 × 345-405 s = 3,9-6,3 h (le compilazioni (a) non hanno divisione); il
   giro 4 aveva 4,8-7,2 h con circa 140 s in più per compilazione. "5-7 h" (r. 189) è dentro questi due conti.
7. **L'ordine dei registri entra nel compilatore:** `compila_fpga.py` costruisce le FPGA girando `g.regs.items()` in
   ordine (r. 57, 60, 70, 237). Quindi cambiare l'ordine **può** cambiare la compilazione. Se lo fa davvero, non
   l'ho provato (aperto 1).

## Rilievi

### MEDIO 1 — Il numero "per caso" è quasi una costante e non è un limite: con il rumore del piano può essere quasi il doppio

Il piano dice (r. 123-125): "il programma stampa anche quanto spesso A2 'passerebbe' per caso ... con numeri come
quelli dei prototipi viene circa il 5 % per k: un 'passa' di poco va scritto con questo limite". Il docstring
(v. 26-27) dice "rumore preso dalle compilazioni di oggi".

**Prova 1: il numero non dipende dai numeri.** In `per_caso` (v. 123-143) le 11 compilazioni sono pescate tutte
dalla stessa legge, indipendenti. Allora la probabilità dipende solo dall'ordine dei valori, non da quanto sono
lontani. Ho lanciato `verdetto.py` su ingressi molto diversi:

| Ingresso | Rumore di oggi | "passa" per caso stampato |
| --- | --- | --- |
| `piccolo.txt` | VCPL 5.000-5.004 (0,1 %) | 5,2 % |
| `grande.txt` | VCPL 3.000-7.000 (±40 %) | 5,3 % |
| `c05.txt` (giro 5) | 5.100-5.350 | 5,2 % |
| `proto.txt` (prototipi) | 5.058-5.965 | 5,3 % |
| `txdiv.txt` (t_x diversi in (b)) | 5.135-5.350 | 4,9 % |
| `punto.txt` (oggi (a) con 3 VCPL uguali) | 0 in (a) | 5,2 % |

Il valore esatto con 11 valori indipendenti è 5,23 %. Quindi il programma stampa sempre circa questo numero.

**Prova 2: con il rumore come lo descrive il piano, il numero vero è più alto.** Il piano dice che (r. 100-104):
- in (a) la divisione è una sola (quella di oggi, seme 1), e il rumore viene da ordine e nomi;
- in (b) cambia la divisione (3 semi).

Anche A2 (a) usa la divisione di oggi (r. 180-182). Quindi oggi (a) e A2 (a) hanno la stessa divisione, mentre
A2 (b) ha divisioni nuove. Ho scritto questo modello in `nullo.py`, con A2 che non cambia niente:
- qualità di un seme di KaHyPar: rumore sb;
- ordine e nomi: rumore sa = 2 %;
- `scegli` e `passa` di `verdetto.py`.

| sb / sa | "passa" per caso | di cui con (a) | di cui con (b) |
| --- | --- | --- | --- |
| 0 | 5,3 % | 2,9 % | 2,9 % |
| 0,5 | 5,7 % | 2,8 % | 3,3 % |
| 1 | 6,5 % | 2,8 % | 4,1 % |
| 2 | 7,9 % | 2,8 % | 5,4 % |
| 4 | 9,5 % | 3,0 % | 6,9 % |

Perché succede: quando oggi sceglie (a), il suo campo è stretto intorno a una divisione sola. Le 3 divisioni nuove
di A2 (b) lo superano tutte più spesso di quanto dice il modello "tutti uguali".

Quanto vale sb/sa non si sa (nessuno ha misurato due semi di KaHyPar sul 64 core). Le misure che ci sono fanno pensare
a più di 1:
- ordine e nomi: +4,8 % (5.058 contro 5.314, r. 18-19);
- divisione rifatta: 5.838-5.965 contro 5.314-5.376 (r. 16-17), cioè circa il 10 %.

Quindi il "circa il 5 %" sta dalla parte **non** prudente: può essere il 6-8 %, fino al 9,5 % con sb = 4 sa.
Se l'ordine da solo non fa rumore, viene il 18 % (aperto 1).

Perché MEDIO e non ALTO: il verdetto non cambia, perché il numero si stampa soltanto (r. 123-125). Però è la sola
difesa contro un "passa" per caso, e un "A2 tiene" va a Mirco con questo numero accanto.

Come si sistema (una delle due):
- (i) simulare con i due rumori presi dai dati: sa dai 3 VCPL di oggi (a), sb dai 3 di oggi (b), con A2 (a) sulla
  stessa divisione di oggi (a) e A2 (b) su divisioni nuove (come `nullo.py`). Poi correggere la r. 123-125;
- (ii) stampare un intervallo, per esempio "dal 5 al 10 %", e scrivere che il numero non è misurato.

### BASSO 1 — La prova non ha un caso in cui passa solo A2 (b): due mutanti passano

`prova_verdetto.sh` ha 6 casi con l'esito. In nessuno passa solo la divisione (b), e in nessuno passano tutte e due
con (b) nominata. Ho fatto due mutanti di `verdetto.py` (`/tmp/a2-rev6/mut/a2/`):
- m1: `ok = [d for d in 'a' if ...]`, cioè guarda solo la divisione (a) e dimentica "basta una";
- m2: `return True, 'a', g`, cioè nomina sempre (a).

Risultato: `m1: PROVA VERDETTO: OK`, `m2: PROVA VERDETTO: OK`. Sull'ingresso `solob.txt` il programma vero dice
`VERDETTO: A2 tiene` e m1 dice `VERDETTO: piano B`.

È la regola nuova di questo giro, quindi è il ramo che conviene provare.
**Prior learning applied: prova-otto-p99-uguale-p50 (confidence 8/10, from 2026-12-21)**: anche lì un caso a mano
non distingueva le due letture.

Come si sistema: aggiungere alla prova il caso `solob.txt` ("passa, con la divisione (b)" e "A2 tiene"), e un caso
in cui passano tutte e due e vince (b).

### BASSO 2 — Un `nan` passa i controlli e dà un verdetto senza dire niente

`leggi` (v. 66-71) accetta qualsiasi `float`. `float('nan')` non è `<= 0` e non è `>`, quindi passa.

Prova: in `nan.txt` il VCPL di `oggi a0` è `nan`. Il programma esce con 0 e dice `VERDETTO: A2 tiene`:
- `min` e `max` di Python saltano il `nan` quando non è il primo della lista;
- quindi a0 sparisce da oggi (b), e oggi (b) diventa un campo di 2 punti, che la regola non permette (v. 15-16).

Come si sistema: `math.isfinite` su tutti e tre i numeri, poi uscita 2. È facile che una compilazione fallita venga
scritta come `nan`, e la r. 161-162 dice che lì ci si ferma.

### BASSO 3 — B1 è rimasto come prima, ma adesso è già dentro il verdetto

La r. 198-201 dice: "B1, se con la divisione rifatta il VCPL della FPGA padrona dei contatori sale e i margini
scendono: si usa la divisione (a) ... Costa 0 ... Va scritto come passo del compilatore".

Con la v6 il verdetto prova già (a) (r. 118-120, v. 113-115). Quindi:
- se esce "piano B", (a) ha già perso, e B1 non può cambiare niente;
- se esce "A2 tiene, con la divisione (a)", la nota sul compilatore ("si divide prima di impacchettare") serve, ma
  sta sotto il piano B, che in quel caso non si legge.

Come si sistema: togliere B1 dal piano B e scrivere in sez. 3 o 6: "se `verdetto.py` nomina (a), al thread del
compilatore si passa 'si divide prima di impacchettare, poi si impacchetta dentro ogni FPGA'".

### BASSO 4 — Il piano non dice chi scrive l'ingresso di `verdetto.py`, e il passo 5 rifà i campi in un altro programma

- `verdetto.py` compare solo alla r. 105. Nessun passo dice chi scrive il file da 7 colonne (v. 4-10).
- Il passo 5 (r. 139) dice che `otto.py` e `otto.awk` "rifanno t_x, margini, campi del rumore e lr10".
- Quindi i campi si calcolano in due posti (`otto.py` e `verdetto.py` v. 81-93), e il piano dice che, se non sono
  d'accordo, vale il programma (r. 106-107). Il rapporto per Mirco può mostrare campi diversi da quelli del verdetto.

Come si sistema: al passo 5, `otto.py` scrive l'ingresso di `verdetto.py` (una riga per compilazione) e non rifà i
campi. Oppure la prova del passo 5 controlla che i campi stampati da tutti e due siano uguali.

## Aperti (non provati come errori)

1. **L'ordine dei registri da solo può non fare rumore** (era l'aperto 1 del giro 5, `05b`, non toccato in v6).
   - Oggi (a) cambia solo l'ordine; A2 (a) cambia ordine e nomi (r. 101-103).
   - Il compilatore gira i registri in ordine (`compila_fpga.py` r. 57-70), quindi può cambiare. Spostare tutti gli
     id di 1 non cambia niente (`02b` r. 15), ma quello non cambia l'ordine relativo.
   - Se l'ordine non fa rumore, oggi (a) è un punto solo (3 VCPL uguali). Allora "passa" per caso, con A2 uguale a
     oggi, è il **18 %** per k (`punto.py`: 18,2 / 18,4 / 18,1 / 17,6 % per sb/sa = 0 / 0,5 / 1 / 2), e il programma
     stampa sempre 5,2 % (`punto.txt`).
   - Costa poco difendersi: `verdetto.py` può dire "attenzione" quando un insieme ha i 3 VCPL uguali; oppure il piano
     cambia i nomi anche in oggi (per esempio rinominare i contatori, che non cambia il circuito).
   - Non l'ho provato perché servono due compilazioni da 15-20 min, e il compito dice di non farle.
2. **Il "per caso" è per k, non per il verdetto.** Il verdetto vuole il "passa" a k 80 e a k 96, che usano le stesse
   divisioni (b) e gli stessi FNX-IR (a), quindi non sono indipendenti. Il numero del verdetto sta fra p² e p. Il
   piano lo dice "per k" (r. 124), quindi non è sbagliato; può valere la pena stampare tutti e due.

## Come ho seguito la skill

Skill usata: gstack → `plan-eng-review`. Lo strumento Skill apre il router `gstack`; la skill l'ho letta da
`~/.claude/skills/gstack/plan-eng-review/SKILL.md`, poi `sections/preamble.md` e tutte le 1.789 righe di
`sections/review-sections.md`.

- **Inizio:** `gstack-skill-start --skill plan-eng-review` (`SESSION_ID 408-1797883606-b711645c`).
- **Due domande dell'avvio,** aggiornamento di gstack (1.111.7.0 → 1.113.1.0) e telemetria: **deciso da Claude, da
  rivedere:** non aggiornato e non cambiato niente, perché cambiano la macchina e il compito dice di non modificare
  altri file.
- **Scope gate:** l'oggetto è nel compito (percorso del piano), quindi caso 2, senza domanda.
- **Brain context:** "brain unreachable; no cache available" (tutti e due i digest).
- **Ricerca web:** `NEEDS_ASIDE: Linux`. Non serve: il piano non porta un'architettura nuova.
- **Design doc check:** "No design doc found", "No CEO plan found".
- **Prerequisite Skill Offer** (`/office-hours`): **deciso da Claude, da rivedere:** B, salto (giro 6 di un piano già
  rivisto).
- **Prior learnings:** 3 caricati; applicato `prova-otto-p99-uguale-p50` (BASSO 1). `cross_project_learnings` non
  impostato: **deciso da Claude, da rivedere:** lasciato com'è.
- **Retrospettiva:** `git log` sul piano e su `lab/rtl-fpga/fase3a/a2`: 7 commit (v1-v6), nessun revert.

### Step 0, Scope Challenge
- **A:**
  - cosa c'è già: `fnx.py`, `interprete.py`, `compila_fpga` (r. 193), `dividi_fpga(fissa=)` (r. 58), `sposta.py`,
    `otto.py`/`otto.awk`/`prova_otto.sh`, `albero.py`, `stima.py`, e ora `verdetto.py` + `prova_verdetto.sh`;
  - lavoro minimo: `impacchetta.py`, `uguali.py`, `misura.py`, le due opzioni del conto;
  - complessità: 3 file nuovi da scrivere, 3 da cambiare, 0 classi o servizi nuovi;
  - `TODOS.md`: non esiste;
  - distribuzione: non serve (strumenti di misura).
- **B:** meno di 8 file e meno di 2 classi nuove: saltato, come dice la skill.
- **C:** nessun rilievo dello Step 0. Esito: **scope accepted as-is**.
- **Reality rows** (`gstack-plan-reality rows --phase eng`):

| Premessa | Fonte | Esito |
| --- | --- | --- |
| rilievi del giro 5 chiusi | tabella sopra | sì |
| verdetto univoco | v. 64-120; prova OK; ingressi miei | sì (tranne `nan`, BASSO 2) |
| "circa il 5 % per k" | `verdetto.py` stampa 5,2 %; `nullo.py` | è il valore con rumori tutti uguali; con il rumore del piano 5,3-9,5 % (MEDIO 1) |
| (a) e (b) tutte e due usabili dal compilatore | `dividi_fpga.py` r. 58; `compila_fpga.py` r. 193 | sì |
| 22 compilazioni, 6 divisioni, 5-7 h | conto sopra | sì |
| l'ordine dei registri fa rumore | `compila_fpga.py` r. 57-70 (può); nessuna misura | unverified |

REALITY: premise-table finding 6 premesse, 1 non prudente (MEDIO 1), unverified=1 docs/rtl-fpga/fase3a/a2/PIANO-A2.md:101
REALITY: already-done pass nessun codice A2 oltre `albero.py`, `stima.py`, `verdetto.py`, `prova_verdetto.sh` (`git log` locale; niente `git fetch`, che cambia `.git`) docs/rtl-fpga/fase3a/a2/PIANO-A2.md:131
REALITY: surface-check pass `dividi_fpga(fissa=)`, `compila_fpga`, `obiettivo_hz` esistono lab/rtl-fpga/fase2/compilatore/dividi_fpga.py:58
REALITY: binding-decisions pass `gstack-decision-search` vuoto; regole di CLAUDE.md rispettate (piano B prima di fermarsi, r. 217) docs/rtl-fpga/fase3a/a2/PIANO-A2.md:217
REALITY: numbers finding il 5 % per k vale solo con rumori uguali lab/rtl-fpga/fase3a/a2/verdetto.py:123-143; con il rumore del piano 5,3-9,5 % docs/rtl-fpga/fase3a/a2/PIANO-A2.md:124
REALITY: deferred-asks pass nessuna issue collegata docs/rtl-fpga/fase3a/a2/PIANO-A2.md:1
REALITY: pr-count pass nessuna PR, solo commit su `claude/agenti` docs/rtl-fpga/fase3a/a2/PIANO-A2.md:222

### Sezione 1, Architettura
- `[INFORMATIONAL] (confidence: 8/10) lab/rtl-fpga/fase3a/a2/verdetto.py:123-143` — MEDIO 1. Testo: "Si pescano 11
  compilazioni (5 di oggi, 6 di A2) dalla stessa legge".
- `[INFORMATIONAL] (confidence: 9/10) docs/rtl-fpga/fase3a/a2/PIANO-A2.md:198-201` — BASSO 3. Testo: "B1, se con la
  divisione rifatta ... si usa la divisione (a)".
- `[INFORMATIONAL] (confidence: 8/10) docs/rtl-fpga/fase3a/a2/PIANO-A2.md:139` — BASSO 4. Testo: "rifanno t_x,
  margini, campi del rumore e lr10".
- Due forme (design-twice): `verdetto.py` è un modulo nuovo con un'interfaccia (il file da 7 colonne). Seconda forma:
  il verdetto dentro `otto.py`, che ha già i t_x. La forma scelta (programma a parte, che riceve solo VCPL e t_x)
  nasconde di più dietro meno: la regola sta in 170 righe senza dipendere dal conto. La tengo. Bandiere: la n. 6
  ("due modi per lo stesso lavoro": i campi in `otto.py` e in `verdetto.py`) → BASSO 4. Le altre sette: nessuna.
- Dispositions: MEDIO 1 → D1; BASSO 3 → D4; BASSO 4 → D5.

### Sezione 2, Qualità
- `[INFORMATIONAL] (confidence: 9/10) lab/rtl-fpga/fase3a/a2/verdetto.py:66-71` — BASSO 2. Testo:
  `v = [float(x) for x in r[4:]]` / `if v[0] <= 0 or v[1] > v[2]:`.
- Codice in comune: nessuna proposta (la rubrica vuole due chiamanti veri; il margine è una riga in `otto.py` r. 178
  e in `verdetto.py` v. 87, ma con ingressi diversi; il rischio vero è BASSO 4, non la riga).
- Dispositions: BASSO 2 → D3.

### Sezione 3, Prove
Nessun framework: le prove del progetto sono script (`prova_otto.sh`, `prova_verdetto.sh`), come dice il learning
`gate-diff-misses-italian-test-names`.

```
CODE PATHS (verdetto.py)                                  ALTRE PARTI
[+] leggi()                                               [+] a2/impacchetta.py (da scrivere)
  ├── [★★★ TESTED] riga mancante, doppia, s1, tl>tp  p.55-63 ├── [PIANO ★★★] gruppi, indici, 6 casi che fermano
  └── [GAP]        nan / inf                (BASSO 2)        [+] a2/uguali.py (da scrivere)
[+] scegli()                                                 ├── [PIANO ★★★] nodo per nodo, init, 2 mutanti
  ├── [★★★ TESTED] (a) e (b) per oggi        p.30-43         └── [PIANO ★★ ] 20 semi × 20 cicli
  └── [★   TESTED] parità                    (nessun caso)   [+] conto (passo 5)
[+] passa()                                                  └── [GAP] chi scrive l'ingresso (BASSO 4)
  ├── [★★★ TESTED] solo (a) passa            p.40-43
  ├── [★★  TESTED] tutte e due, nomina (a)   p.22-25
  ├── [GAP]        solo (b) passa            (BASSO 1)
  └── [GAP]        tutte e due, nomina (b)   (BASSO 1)
[+] per_caso()
  └── [GAP]        legge il rumore vero      (MEDIO 1)
[+] main(): [★★★ TESTED] un k basta per il piano B  p.50-54; precisione piena p.44-49
COPERTURA: 13 strade, 8 con prova, 5 buchi (MEDIO 1, BASSI 1, 2, 4; parità senza caso)
```

Test Plan Artifact (**non salvato**: il compito permette di scrivere solo questo file):
- **Edge Cases:**
  - solo A2 (b) passa (`solob.txt`) → "passa, con la divisione (b)", "A2 tiene".
    Value: protects=regola "basta una" per (b); fails_when=passa() guarda solo (a) (mutante m1); why_new=nessun caso
    della prova ha (b) da sola; seam=none; no_claim=numeri veri
  - VCPL `nan` → uscita 2.
    Value: protects=campi da 3 punti; fails_when=nan accettato (oggi); why_new=p. 55-63 non lo prova; seam=none;
    no_claim=nessuno oltre protects
- **Critical Paths:**
  - "per caso" con il rumore di (a) e di (b) presi dai dati: un ingresso con (b) molto più largo di (a) deve dare un
    numero più alto di uno con (a) e (b) uguali.
    Value: protects=limite "per caso" onesto; fails_when=numero costante (oggi); why_new=nessuna prova di per_caso;
    seam=none; no_claim=la legge vera del rumore
- **Tests to Retire:** none.
- **Pending Decisions:** none (D1-D5 decise da Claude, da rivedere).
- Dispositions: BASSO 1 → D2.

### Sezione 4, Prestazioni
- Nessun rilievo. `per_caso` fa 100.000 prove per k in meno di un secondo; i tempi delle corse sono quelli del
  conto sopra (3,9-6,3 h più le divisioni, dentro "5-7 h").

### Outside Voice
- Preflight: `codex` non c'è (`command -v codex` vuoto), `codex_reviews` non impostato → riserva nativa.
- La riserva nativa vuole lo strumento Agent (tipo Plan) e io non ce l'ho. Copertura esterna: **unavailable** in
  questa skill (OUTSIDE_VOICE_UNAVAILABLE: nessun Agent).
- Per `CLAUDE.md` il revisore esterno nuovo lo lancia chi mi ha lanciato, con solo i file e la domanda. Questo
  rapporto non lo sostituisce.

## Decision ledger

Ai punti di approvazione: **deciso da Claude, da rivedere** (nessun caso 1-5 di `CLAUDE.md`: solo testo del piano e
codice di misura gratuito e reversibile).

| ID | Rilievo | Scelta | Stato |
| --- | --- | --- | --- |
| D1 | MEDIO 1 | A) simulare con sa e sb presi da oggi (a) e oggi (b), A2 (a) sulla divisione di oggi; correggere r. 123-125; avviso se un insieme ha 3 VCPL uguali | approvato (auto) |
| D2 | BASSO 1 | A) aggiungere alla prova i casi "solo (b)" e "tutte e due, vince (b)" | approvato (auto) |
| D3 | BASSO 2 | A) `math.isfinite` in `leggi`, con un caso nella prova | approvato (auto) |
| D4 | BASSO 3 | A) togliere B1 dal piano B; la nota per il compilatore va dove il verdetto nomina (a) | approvato (auto) |
| D5 | BASSO 4 | A) il passo 5 scrive l'ingresso di `verdetto.py` e non rifà i campi | approvato (auto) |

Approval readiness: PASS (D1-D5, auto, da rivedere). TODOS.md: non esiste, nessuna voce proposta.

## Uscite richieste

- **NOT in scope:** k 80 misurato, lr10 con il suo FNX-IR, B2-B4, il compilatore vero, le compilazioni per l'aperto 1.
- **What already exists:** Step 0, A.
- **Diagramma del verdetto:**

```
righe (7 colonne) ──leggi()──> margini per insieme ──scegli()──> divisione di oggi
                                   │                                  │
                                   └──── A2 (a), A2 (b) ──passa()─────┘──> per k: passa / non passa
                                                                         └─> k 80 E k 96 → "A2 tiene" / "piano B"
oggi, 5 compilazioni ──per_caso()──> "passa per caso" (solo stampa)
```

- **Failure modes:**
  - `nan` nell'ingresso: verdetto silenzioso su un campo da 2 punti (BASSO 2);
  - "per caso" troppo basso: silenzioso, ma non cambia il verdetto (MEDIO 1);
  - regressione su "basta una": la prova non la vede (BASSO 1).
  - Nessun buco critico: tutti hanno una correzione piccola e nessuno cambia il verdetto di oggi.
- **Parallelizzazione:** sequenziale, niente da fare in parallelo.
- **Implementation Tasks** (P2, circa 15-30 min ciascuno; `gstack-tasks prior`: `PRIOR_TASKS: none`):
  - T1: D1, `per_caso` con i due rumori e r. 123-125;
  - T2: D2, due casi nella prova;
  - T3: D3, `isfinite`;
  - T4: D4, B1;
  - T5: D5, passo 5.
  - Il JSONL e `gstack-tasks add` **non sono scritti**: il compito permette di scrivere solo questo file.
- **Review Log e dashboard:** **non salvati**, per lo stesso motivo (Report-back). Campi: skill plan-eng-review,
  status issues_open, unresolved 0, critical_gaps 0, issues_found 5, mode FULL_REVIEW, commit `ead813e4`.
- **Completion summary:**
  - Step 0: scope accepted as-is;
  - Reality rows: 7/7 (`PLAN_REALITY: phase=eng rows=7/7 missing=none unverified=1 verdict=complete`), 1 premessa non verificata;
  - Architettura: 3 (MEDIO 1, BASSI 3-4); Qualità: 1 (BASSO 2); Prove: diagramma fatto, 5 buchi (BASSO 1 tra
    questi); Prestazioni: 0;
  - NOT in scope e What already exists: scritti; TODOS: 0; failure modes critici: 0; decisioni aperte: 0;
  - Outside voice: unavailable (nessun Agent; il revisore esterno lo lancia chi mi ha lanciato);
  - Parallelizzazione: 1 corsia, sequenziale; Lake Score: 5/5.
- **Telemetria di fine:** non lanciata (`TELEMETRY: off`, e scrive nello stato di gstack).

## Suppressed findings (appendice)

- `scegli` a parità non ha un caso nella prova (confidence 4/10 che serva: il codice v. 103-107 è di 5 righe e l'ho
  letto).
- `per_caso` usa il seme 1 per tutti e due i k, quindi stampa due volte quasi lo stesso numero: è voluto (confidence
  3/10 che sia un errore).

## Giri

- Giro 1: `01` 2 ALTO, 3 MEDIO, 6 BASSO; `01b` 1 ALTO, 3 MEDIO, 4 BASSO.
- Giro 2: `02` 0 ALTO, 2 MEDIO, 6 BASSO; `02b` 1 ALTO, 0 MEDIO, 4 BASSO.
- Giro 3: `03` 0 ALTO, 1 MEDIO, 4 BASSO; `03b` 0 ALTO, 1 MEDIO, 4 BASSO.
- Giro 4: `04` 0 ALTO, 1 MEDIO, 1 BASSO; `04b` 1 ALTO, 2 MEDIO, 3 BASSO.
- Giro 5: `05` 0 ALTO, 1 MEDIO, 4 BASSO; `05b` 1 ALTO, 0 MEDIO, 4 BASSO.
- Giro 6, questo: **CRITICO 0, ALTO 0, MEDIO 1, BASSO 4 → PULITO** per questa skill. Il MEDIO e i BASSI vanno
  corretti o scritti con il motivo, e la correzione ripassa da un revisore nuovo. Manca il revisore esterno del giro 6.

## Comandi

```
cd /home/claude/fenvix/lab/rtl-fpga/fase3a && bash a2/prova_verdetto.sh       # PROVA VERDETTO: OK
cd /tmp/a2-rev6
V="python3 -I /home/claude/fenvix/lab/rtl-fpga/fase3a/a2/verdetto.py"
$V c05.txt; $V proto.txt; $V piccolo.txt; $V grande.txt; $V txdiv.txt; $V punto.txt; $V nan.txt; $V solob.txt
python3 -I nullo.py          # MEDIO 1: 5,3-9,5 %
python3 -I punto.py          # aperto 1: circa 18 %
cd mut/a2 && for m in m1 m2; do cp verdetto.py orig.py; cp $m.py verdetto.py; bash prova_verdetto.sh; cp orig.py verdetto.py; done   # BASSO 1
```

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
| --- | --- | --- | --- | --- | --- |
| CEO Review | `/plan-ceo-review` | Scope & strategy | 0 | — | — |
| Outside Review | nativa (Claude, Plan) | Independent 2nd opinion | 0 | unavailable | nessuno strumento Agent; il revisore esterno lo lancia chi mi ha lanciato |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 1 (giro 6), non salvato nel log | issues_open (PULITO per CLAUDE.md) | 5 issues, 0 critical gaps (MEDIO 1, BASSO 4) |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | — | — |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | — | — |

- **OUTSIDE COVERAGE:** provider nativo, fase plan-review, unavailable (manca lo strumento Agent), 0 rilievi.
- **VERDICT:** nessuna revisione CLEAR nel senso di gstack (5 rilievi aperti da correggere); per `CLAUDE.md`
  PULITO, cioè 0 CRITICO e 0 ALTO. eng review required (le correzioni D1-D5 ripassano da un revisore nuovo).

NO UNRESOLVED DECISIONS
