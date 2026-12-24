# plan-eng-review, giro 4: modifica del 23/12 a PIANO-v4.md (D4, corsia, margine di lr10)

**Bersaglio:** `docs/rtl-fpga/PIANO-v4.md`, modifica non salvata in git sopra il commit `22287801`. "PIANO r." = riga del file con la modifica.
**Esito: PULITO. Critici 0, alti 0, medi 0, bassi 3.**

Il MEDIO del giro 3 (fotografia di G3) è corretto e la correzione è giusta. I numeri del piano tornano con le fonti.

## Come è stata fatta
- Skill gstack `plan-eng-review` 1.113.3.0, dal clone `/tmp/gs/gstack`: tutte le sezioni.
- Saltati: telemetria, aggiornamento, configurazione, registri salvati di gstack (non è installato).
- Voce esterna non eseguita (la fa un revisore a parte). Nessun design doc, nessun `TODOS.md`. Nessuna ricerca web: le fonti sono nel repository.
- I rapporti dei giri 1-3 sono stati letti, quindi questa revisione non è alla cieca. Conti e fonti sono stati rifatti.
- `git diff` è uguale a `/tmp/rev/modifica4.diff` (confrontati).
- Nessun file del repository è cambiato.

## Da correggere

### BASSO 1. La regola del 5 % si presenta come "la regola della misura", ma ne manca un pezzo (frase nuova)
`[INFORMATIONAL] (confidence: 9/10) PIANO-v4.md:518-521`
- **Piano:** la domanda va a Mirco se il guadagno è "almeno del 5 % come mediana e la corsia è più veloce in tutti e tre i semi. **È la regola della misura** (`corsia-lr10/PIANO.md`)".
- **Prova:** `corsia-lr10/PIANO.md`, "Regola per decidere", ha anche il punto 3: "**Altrimenti si aggiungono i semi 4, 5 e 6** [...] serve con mediana almeno 5% e almeno 5 semi su 6 sopra 1".
- **Controesempio:** 1,12, 1,10 e 0,99. Mediana 1,10, un seme sotto 1. Con la regola della misura si provano altri tre semi. Con il piano la domanda a Mirco non parte e non è scritto cosa si fa. I semi cambiano davvero così: da 331 a 420 core senza corsia hanno dato 0,960, 1,042 e 1,025 (`corsia-lr10/RISULTATI.md` §2).
- **Effetto limitato:** con i numeri di oggi la condizione è rispettata (rifatto: 1,099, 1,171, 1,098).
- **Correzione:** aggiungere "Se i tre semi non sono d'accordo se ne provano altri tre, come nel punto 3 di quella regola."

### BASSO 2. "Finché C5a non li rimisura": C5a non rimisura tutti i calendari colpiti, e l'elenco non è completo (frase nuova)
`[INFORMATIONAL] (confidence: 9/10) PIANO-v4.md:512-515`
- **Piano:** sono colpiti Rocket piccolo, Rocket grande "e, con Lf 2, il Rocket a 6 core. PicoRV32 k 16 ne ha 0. **Quei VCPL non si usano per decidere finché C5a non li rimisura**".
- **Prova 1:** C5a (r. 499) rimisura solo "la forma scelta (un gruppo, **Lf 4**)". I numeri del Rocket a 6 core **con Lf 2** (1.885, 1.902, 1.831) non li rifà. `riporti-corsia/RISULTATI.md` §4 lo dice: "Lf 2, 16 posti, core separati e due gruppi da 4 non servono a nessuna decisione aperta: basta la nota che sono colpiti".
- **Prova 2:** mancano due casi della stessa fonte. PicoRV32 **k 4** ha 1 legame spezzato su 16 (§1). Il **Rocket a 64 core** è "non contato" (§2), e i suoi VCPL con la corsia sono pubblicati (1.926-2.242, `corsia-calendario/registri/RISULTATI.md` r. 82).
- **Effetto limitato:** cercati nel piano 1.831, 1.902, 1.885, 668, 674, 666, 737 e 789: non ne usa nessuno.
- **Correzione:** "PicoRV32 k 16 ne ha 0, k 4 ne ha 1; il Rocket a 64 core non è contato. Questi VCPL non si usano per decidere. C5a rifà solo la forma scelta (Lf 4); gli altri restano segnati come colpiti."

### BASSO 3. Un "se no" che si legge al contrario
`[INFORMATIONAL] (confidence: 8/10) PIANO-v4.md:125`
- **Piano:** "**se è nella parte che emette le istruzioni si corregge prima, se no si pagano due sintesi** della v4 invece di una". Alla lettera: se il percorso peggiore è in un altro punto, si pagano due sintesi.
- **Prova:** `CONFRONTO-D4.md` §5 (r. 121): se è nella parte che emette le istruzioni "va corretto prima della sua sintesi"; "Se è in ALU, banco o rete non cambia niente fra le strade". La seconda sintesi si rischia solo se il punto è lì e non lo si corregge.
- **Correzione:** "se è nella parte che emette le istruzioni si corregge prima di lanciare: senza correggerlo si rischia di pagare due sintesi della v4 invece di una".

## Confermati
**Frasi nuove di `giro4.diff`, tutte rilette:**

| Frase | Esito |
| --- | --- |
| r. 126: la nota sui riporti c'è già | giusta: commit `3d4126f5` sul ramo |
| r. 136: "corri da solo", parte 1, solo con la B | giusta: `ISA-v4.md` §5.5 (ingressi fermi) e §10 |
| r. 499: C5a, tre chip, circa 36 minuti, anche prima e da fuori | giusta: 6 + 9 + 21 (`riporti-corsia/RISULTATI.md` §4) |
| r. 512-515: 6 legami su 108, 26 cicli su 200 | numeri giusti; elenco incompleto, BASSO 2 |
| r. 515: la scelta della corsia non cambia | giusta (§ "In breve", punto 7) |
| r. 518-521: soglia, trasporto leggero, scambio dentro la macchina | giusta tranne il pezzo che manca, BASSO 1 |
| r. 530: con due gruppi resta 1 legame spezzato | giusta: `con_catene` dà 1 in `sr1_k64_Lf2_s2-gruppi2-n4.json`; i due gruppi usano `assegna_separati` |
| r. 557-559: la riga sulla fermata non serve più | giusta: `ISA-v4.md` §11; la B non ha due cicli in volo (`CONFRONTO-D4.md` §1) |
| r. 739-740: G3 anche con il core v4 | **giusta, il MEDIO del giro 3 è chiuso** (sotto) |
| r. 884-885 e 947: la sintesi della v4 aspetta quella in corso | giuste, uguali a r. 125 e al passo 1 |

**G3, rifatto** (script del giro 3, `/tmp/rv3/g3_v1.py`, modello con V = 1, 120 circuiti, 119 compilati): fotografia, un ciclo di prova, ripristino, poi 4 cicli contro l'interprete. Con il ripristino intero 119 giusti e 0 sbagliati. Senza il numero del ciclo e le cassette 88 giusti e 31 sbagliati. Il rimando a `ISA-v4.md` §6, punti 3 e 4, è giusto.

**Numeri rifatti:**

| Cosa | Conto o fonte |
| --- | --- |
| 4,9-8,6× | tutto lo scambio dopo il calcolo: da 4,93 a 6,04 per la A; il resto letto in `CONFRONTO-D4.md` §3 |
| 131-138 e 140 MHz | (3.164 + 707) / 29,6 = 130,8; con il 7 % in più 138,3 |
| margini | 2,34-2,70 a 266 core; 2,84-3,19 a 320; 0,19-0,25 in `RISULTATI-LR10.md` §4 |
| corsia 1,10-1,13 e 1,08-1,10 | 1,097 e 1,128; con lo scambio dentro la macchina 1,082 e 1,103 |
| 2.570 e 2.200 | mediane di 3 semi: `RISULTATI-O8.md` r. 83 (2.570, 2.570, 2.568); 2.194, 2.200, 2.202 |
| 35,5, 31 e 28 g | 10+2+2+5+14,5+2; 6+2+5+5+11,5+1,5; 3+2+5+5+11,5+1,5 |
| 13 g e 8 g | 2+5+2+0,5+1+0,5+2; 4+3+1 |
| 14 g dei due cicli in volo | 7+4+1,5+0,5+1 |
| 1.743 BRAM; 299 € | 331 × 5 + 88; 30 × 9,97 |
| 2.009 casi; 253 e 331 registri; 314 e 309 core | uguali alle fonti |

**Altro:**
- Le etichette MISURATO, STIMATO e DICHIARATO corrispondono alle fonti.
- Nessuna dipendenza in cerchio. §3, §6, §7, §9 e §11 dicono lo stesso ordine.
- La regola del 95 %, il tetto di 250 MHz e il tentativo solo sono quelli di `CONFRONTO-D4.md` §5.
- La voce `riporto` di `ricontrolla.py` fa quello che dice il piano. I file citati esistono.

## Aperti (senza voto)
- La prima parte del compilatore v4 non è sul ramo locale: il piano la dà come DICHIARATA.
- Clock, 8 FPGA insieme, corsia insieme ai core, guadagno della corsia con la v4: il piano li dichiara non misurati. Come si calcola la velocità di lr10 con la corsia sulla v4, dove lo scambio si nasconde in parte, non è scritto: la formula di r. 487 vale per lo scambio in coda.
- Righe U3 e C6 della fase 5 (fuori dalla modifica): su FPGA il ripristino resta fermo "finché il padrone dell'ISA non aggiunge la scrittura dello stato". `ISA-v4.md` §6 la aggiunge. La condizione resta vera, ma se si adotta la v4 le due righe si possono aggiornare.
- `obiettivo-uvm/OBIETTIVO.md` §4 ha ancora il margine 0,56-1,63 (fuori dalla modifica).

## Uscite della skill
**Scope Challenge:** accettata com'è (un file di testo, nessuna classe).

REALITY: premise-table pass premesse controllate con le fonti, unverified=2 dichiarate nel piano PIANO-v4.md:126
REALITY: already-done pass nessun commit sul ramo locale ha già questa modifica PIANO-v4.md:461
REALITY: surface-check pass file e funzioni citati esistono PIANO-v4.md:509
REALITY: binding-decisions pass D4 e corsia riportate come nella richiesta PIANO-v4.md:947
REALITY: numbers pass conti rifatti, nessuna differenza PIANO-v4.md:487
REALITY: deferred-asks pass i tre cambi chiesti ci sono PIANO-v4.md:49
REALITY: pr-count pass una modifica sola PIANO-v4.md:1

**1. Architettura:** No issues found. Nessun modulo nuovo nel testo rispetto al giro 3, quindi niente seconda forma. Dispositions: nessuna.
```
sintesi in corso (core di oggi) --+
attacco v4 (3 g) -----------------+-> sintesi di prova -> v4 o B --+
compilatore v4, prima parte -> C1-C5a (1 FPGA) --------------------+-> C5b -> Mirco -> C7 --+
compilatore per 8 FPGA + stato morto ------------------------------+-> lr10 ci sta? --------+-> sintesi taglia lr10 -> 30 sintesi
PCIM, URAM, O8 -----------------------------------------------------------------------------+
```
**2. Qualità del testo:** BASSO 2, BASSO 3. Dispositions: correzione accettata (deciso da Claude, da rivedere).

**3. Prove:** BASSO 1. Dispositions: correzione accettata (deciso da Claude, da rivedere).
```
[GAP]      regola della corsia quando i tre semi non sono d'accordo (BASSO 1)
[COPERTO]  riporti spezzati: regola, guasti messi apposta, valori che accendono il riporto (C4)
[COPERTO]  calendari con le catene intere, forma scelta, tre chip (C5a)
[COPERTO]  G3: hash per ciclo uguale a Verilator (G4), da rifare quando il guscio usa il core v4
[COPERTO]  lr10 nei limiti del core prima della sintesi (passo 4)
```
**4. Prestazioni:** No issues found.

**NOT in scope:** scelta fra v4 e B, forma della corsia, prezzo (già decisi o di Mirco).
**What already exists:** `con_catene`, `ricontrolla.py` e il ripristino di `modello_v4.py`: il piano li riusa.
**Failure modes:** riporti spezzati e ripristino di G3 sono i due errori in silenzio; per tutti e due il piano ha una prova. Critical gaps: 0.
**TODOS.md:** None. **Parallelization:** Sequential implementation, no parallelization opportunity.
**Test plan e task JSONL:** not persisted.

## Implementation Tasks
- [ ] **T1 (P2, human: ~15min / CC: ~2min)** — PIANO-v4.md — correggere i tre bassi
  - Surfaced by: sezioni 2 e 3 (r. 521, 512-515, 125)
  - Files: `docs/rtl-fpga/PIANO-v4.md`
  - Verify: rilettura delle tre frasi contro le fonti citate sopra

**Completion summary:** scope accepted as-is; realtà 7/7, 2 premesse non verificate; architettura 0, qualità 2, prove 1 (1 buco), prestazioni 0; buchi critici 0; decisioni aperte 0; voce esterna non eseguita; Lake Score N/A.

**Decisione presa:** correggere i tre bassi come proposto (deciso da Claude, da rivedere).

**Suppressed findings:** nessuno.

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scopo e strategia | 0 | non eseguita | - |
| Outside Review | - | Secondo parere | 0 | skipped | esclusa dalla richiesta |
| Eng Review | `/plan-eng-review` | Architettura e prove | 4 | CLEAR (non registrata) | 0 critici, 0 alti, 0 medi, 3 bassi |
| Design Review | `/plan-design-review` | Interfaccia | 0 | non serve | - |
| DX Review | `/plan-devex-review` | Uso da sviluppatori | 0 | non serve | - |

- **OUTSIDE COVERAGE:** nessuna in questo rapporto, esclusa dalla richiesta.
- **VERDICT:** ENG CLEARED (PULITO, solo bassi).

NO UNRESOLVED DECISIONS
