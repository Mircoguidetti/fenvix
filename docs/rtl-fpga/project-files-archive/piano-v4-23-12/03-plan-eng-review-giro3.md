# plan-eng-review, giro 3: modifica del 23/12 a PIANO-v4.md (D4, corsia, margine di lr10)

**Bersaglio:** `docs/rtl-fpga/PIANO-v4.md`, modifica non salvata in git sopra il commit `e4584ddb` (`git diff` uguale a `/tmp/rev/modifica3.diff`). "PIANO r." = riga del file con la modifica.
**Esito: NON PULITO. Critici 0, alti 0, medi 1, bassi 4.**

I numeri del piano sono giusti. Il medio è una parentesi aggiunta nelle ultime correzioni (PIANO r. 736).

## Come è stata fatta
- Skill gstack `plan-eng-review` 1.113.3.0, dal clone `/tmp/gs/gstack`: SKILL, preamble e review-sections letti; fatte tutte le sezioni.
- Saltati: telemetria, aggiornamento, configurazione, registri salvati di gstack. Voce esterna non eseguita (niente altri agenti). Nessun design doc e nessun `TODOS.md`. Nessuna ricerca web: le fonti sono tutte nel repository.
- I rapporti dei giri 1 e 2 sono stati letti solo dopo aver scelto i rilievi.
- Nessun file del repository è cambiato.

## Da correggere

### MEDIO 1. La fotografia di G3 va rifatta anche con il core v4 scelto, non solo con due cicli in volo
`[INFORMATIONAL] (confidence: 9/10) PIANO-v4.md:735-736`
- **Piano:** "la fotografia di G3 va rifatta su quella forma: come, è in `isa-v4/ISA-v4.md` §6.4 e §11 (**vale con due cicli in volo; il core v4 scelto ne fa uno alla volta**)". Chi legge capisce che con il core scelto non c'è niente da rifare.
- **Prova 1, le fonti:**
  - `ISA-v4.md` §3: `XRCV` legge "la copia (j mod 2) del posto della cassetta", senza condizioni sul numero di cicli in volo. §6.4 (fotografia e ripristino) non ha quella condizione.
  - `CONFRONTO-D4-stime.md` §4: la v4 a un ciclo ha 0,5 g di host in più per "posti che cambiano a ogni ciclo".
  - `lab/rtl-fpga/core-v4/prove4.py`, `caso_partenza`: il core a un ciclo si prova già con il ripristino che scrive j.
- **Prova 2, eseguita** (modello di riferimento `isa-v4/modello_v4.py`, **V = 1**, 120 circuiti a caso, 119 compilati; script `/tmp/rv3/g3_v1.py`). Si fa quello che fa G3: fotografia, un ciclo di prova, ripristino, poi 4 cicli confrontati con l'interprete.

  | Ripristino | Stato giusto | Stato sbagliato |
  | --- | --- | --- |
  | intero, come §6.4 | 119 | 0 |
  | solo registri e memorie, senza il numero j e le cassette | 88 | **31, senza nessun errore segnalato** |

- **Effetto:** si toglie un lavoro che serve, proprio nella parte che il piano chiama "la parte dove si sbaglia in silenzio" (r. 622).
- **Correzione:** "Con il core v4 la fotografia di G3 va rifatta, anche con un ciclo alla volta: si salva e si rimette anche il numero del ciclo, e i valori ricevuti hanno due copie. Come: `isa-v4/ISA-v4.md` §6.4. Con due cicli in volo si aggiungono i registri in doppia copia."

### BASSO 1. La riga sulla fermata non serve nemmeno alla strada B
`[INFORMATIONAL] (confidence: 9/10) PIANO-v4.md:555-556`
- **Piano:** "La regola nell'ISA (`isa` = 3), la parte 2, **la riga sulla fermata** e il piano B qui sotto servono solo se si fa la strada B".
- **Prova:** la riga (r. 553) comincia con "Con lo scambio sovrapposto (ISA v4, **due cicli in volo**)". La B è il core di oggi e non ha due cicli in volo: `CONFRONTO-D4.md` §1, "due cicli del chip in volo [...] che A e B non hanno". Con la v4 la risposta è in `ISA-v4.md` §11: "non serve tornare indietro".
- **Correzione:** "La regola nell'ISA, la parte 2 e il piano B qui sotto servono solo con la strada B. La riga sulla fermata non serve più in nessuna strada: `ISA-v4.md` §11."

### BASSO 2. La sezione 9 non dice che la sintesi di prova aspetta quella in corso
`[INFORMATIONAL] (confidence: 9/10) PIANO-v4.md:880`
- **Piano:** voce 12: "lanciare la sintesi di prova della v4 **quando i comandi sono pronti**".
- **Prova:** PIANO r. 125 aspetta anche il "**risultato della sintesi in corso sul core di oggi**", e dice perché: "se no si pagano due sintesi della v4 invece di una" (9-20 €). Il passo 1 (r. 470) dice lo stesso. La voce 12 è quella che legge Mirco, che lancia il comando.
- **Correzione:** "quando i comandi sono pronti **e la sintesi in corso sul core di oggi ha dato il risultato**".

### BASSO 3. La soglia del 5 % per la corsia non dice con quale trasporto, e non è la regola della misura
`[INFORMATIONAL] (confidence: 9/10) PIANO-v4.md:518-519`
- **Piano:** "il guadagno di velocità, scambio dentro la macchina compreso, è almeno del 5 % come mediana [...] (la regola già usata nella misura)".
- **Prova:** `corsia-lr10/PIANO.md`, "Regola per decidere": "Tutto sulla **velocità con t_x 2,74** (quella con 6,38 si riporta accanto)". E lì lo scambio dentro la macchina non era contato.
- **Controesempio** con la formula di PIANO r. 487: da 2.400 a 2.200 cicli il guadagno è 1,056 con t = 685 (passa) e 1,044 con t = 1.595 (non passa).
- **Correzione:** "[...] almeno del 5 % come mediana **con il trasporto leggero (t_x 2,74 µs), con quello pesante scritto accanto** [...] (la regola della misura, con in più lo scambio dentro la macchina)". *Deciso da Claude, da rivedere: il leggero, perché è quello della misura.*

### BASSO 4. L'avviso sui VCPL vecchi con la corsia nomina solo il Rocket piccolo
`[INFORMATIONAL] (confidence: 9/10) PIANO-v4.md:512-514`
- **Piano:** "I calendari già pubblicati di **Rocket piccolo** con la corsia hanno riporti spezzati (DICHIARATO dal thread della corsia, nota in revisione, non ancora sul ramo): i loro VCPL non si usano per decidere finché C5a non li rimisura".
- **Prova:** la nota è uscita mentre facevo questa revisione (messaggio del thread della corsia, 23/12 08:00 UTC, commit `3d4126f5`; copia in `/mnt/project-files/riporti-corsia/RISULTATI.md`). Il suo §2 dice che sono colpiti anche **Rocket grande e Rocket a 6 core** (in parte), e che il Rocket a 64 core non è contato. PicoRV32 k 16 invece è a posto. C5a rimisura solo PicoRV32 e Rocket piccolo, quindi gli altri due restano senza avviso e senza rimisura.
- **Effetto limitato:** ho cercato nel piano i VCPL colpiti: non ne usa nessuno.
- **Correzione:** "I calendari già pubblicati di Rocket piccolo, e in parte di Rocket grande e a 6 core, con la corsia hanno riporti spezzati (MISURATO, `riporti-corsia/RISULTATI.md` §2, con l'elenco): quei VCPL non si usano per decidere finché non sono rimisurati con le catene intere". Prima si porta sul ramo locale il commit con la nota. Qui non ne riporto i numeri, come chiesto.

## Confermati
**Correzioni del giro 2, tutte rilette:**

| Correzione | Esito |
| --- | --- |
| r. 125: la sintesi di prova aspetta quella in corso | giusta (`CONFRONTO-D4.md` §5); manca in §9, BASSO 2 |
| r. 129: scambio veloce, 5 g, con la B | giusta (§4 della stessa carta) |
| r. 470: correggere prima il percorso peggiore; senza clock valgono solo i pezzi della v4 | giusta |
| r. 473: 253 su lr10, 331 sul Rocket a 64 core | giusta (`corsia-lr10/RISULTATI.md` §4; `divisione-urgenti/RISULTATI.md`) |
| r. 486-487: 1,08-1,10 con lo scambio dentro la macchina | giusta: rifatto, 1,082 e 1,103 |
| r. 496, 500, 503: file separati; confronto a 331 core; base della stima di C7 | giuste |
| r. 517-518: soglia del 5 % | incompleta, BASSO 3 |
| r. 523-524: C1-C3, C5a e C7 con la B | giusta (`ISA-v4.md` §8) |
| r. 555-556: "corri da solo" | giusta tranne la fermata, BASSO 1 |
| r. 735-736: fotografia di G3 | **sbagliata, MEDIO 1** |
| r. 822-824 e 880-883: le 5 sintesi, chi le lancia | giuste, tranne BASSO 2 |

**Numeri rifatti:**

| Cosa | Conto o fonte |
| --- | --- |
| 4,9-8,6× | rifatto con tutto lo scambio dopo il calcolo (q 100 %): da 4,87 a 5,94; il massimo 8,6 letto in `conti-d4/lr10_vero.txt` |
| 131, 138 e 140 MHz | (3.164 + 707) / 29,6 = 130,8; con il 7 % in più 138,3 |
| margini 2,34-2,70 | 250 × (35,96 − t_x) / VCPL: da 2,34 a 2,70 |
| 0,19-0,25 e 2,84-3,19 | `RISULTATI-LR10.md` §4 |
| 1,10-1,13 | 1,097 e 1,128 |
| 35,5 g | 10 + 2 + 2 + 5 + 14,5 + 2; B 31, A 28 |
| 13 g e 8 g della corsia | 2 + 5 + 2 + 0,5 + 1 + 0,5 + 2; 4 + 3 + 1 |
| 14 g dei due cicli in volo | 7 + 4 + 1,5 + 0,5 + 1 |
| 1.743 BRAM | 331 × 5 + 88 |
| 299 € | 30 × 9,97 |
| 2.009 casi, 0 errori; 29 giri; 314 e 309 core; 9-20 €; 5 sintesi, 75 € | uguali alle fonti |

**Altro:**
- Le etichette MISURATO, STIMATO e DICHIARATO corrispondono alle fonti.
- Nessuna dipendenza in cerchio. §3 e §6 dicono lo stesso ordine; §7 e §11 non li contraddicono.
- La regola del 95 %, il tetto di 250 MHz e il tentativo solo sono quelli di `CONFRONTO-D4.md` §5.
- `con_catene`, la voce `riporto` e `assegna_separati` fanno quello che dice il piano (codice letto).
- Il margine vecchio 0,56-1,63 resta solo come nota storica. Nessun numero della nota sui riporti è riportato.
- I file citati esistono.
- Le due schede di Mirco: ora 07:28 UTC del 23/12 confermata nei due thread. Domanda e risposta di D4 lette nella scheda ("Sì, core v4 con sintesi di prova", con la soglia del 95 %). Per la corsia, domanda e risposta sono riportate dal suo thread.

## Aperti (senza voto)
- Il commit `3d4126f5` (nota sui riporti) non c'è nella copia locale, e non potevo fare fetch: ho letto la copia in `/mnt/project-files`.
- La prima parte del compilatore v4 non è sul ramo locale. Il piano la dà come DICHIARATA.
- Clock, 8 FPGA insieme, corsia insieme ai core, guadagno della corsia con la v4: il piano li dichiara non misurati.
- `obiettivo-uvm/OBIETTIVO.md` §4 ha ancora il margine 0,56-1,63. È fuori dalla modifica; quel file dice che, se i due testi non sono d'accordo, vale il piano.

## Uscite della skill
**Scope Challenge:** accettata com'è (un file di testo, nessuna classe).

REALITY: premise-table finding una premessa falsa (MEDIO 1), unverified=2 dichiarate PIANO-v4.md:736
REALITY: already-done pass nessun commit sul ramo locale ha già questa modifica PIANO-v4.md:461
REALITY: surface-check pass file e funzioni citati esistono PIANO-v4.md:509
REALITY: binding-decisions pass D4 e corsia riportate come nella richiesta PIANO-v4.md:943
REALITY: numbers pass conti rifatti, nessuna differenza PIANO-v4.md:487
REALITY: deferred-asks pass i tre cambi chiesti ci sono PIANO-v4.md:49
REALITY: pr-count pass una modifica sola PIANO-v4.md:1

**1. Architettura:** BASSO 2. Nessun modulo nuovo nel testo rispetto al giro 2, quindi niente seconda forma. Dispositions: BASSO 2 in attesa.
```
sintesi in corso (core di oggi) --+
attacco v4 (3 g) -----------------+-> sintesi di prova -> v4 o B --+
compilatore v4, prima parte + nota -> C1-C5a (1 FPGA) -------------+-> C5b -> Mirco -> C7 --+
compilatore per 8 FPGA + stato morto ------------------------------+-> lr10 ci sta? --------+-> sintesi taglia lr10 -> 30 sintesi
PCIM, URAM, O8 -----------------------------------------------------------------------------+
```
**2. Qualità del testo:** BASSO 1, BASSO 4. Dispositions: in attesa.

**3. Prove:** MEDIO 1, BASSO 3. Dispositions: in attesa.
```
[GAP]      G3 con il core v4: fotografia, un ciclo, ripristino con j e cassette (MEDIO 1)
[COPERTO]  riporti spezzati: regola, guasti messi apposta, valori che accendono il riporto (C4)
[COPERTO]  lr10 nei limiti del core prima della sintesi (passo 4)
[COPERTO]  circuito della corsia contro l'interprete, con guasti (C7)
```
Prova da aggiungere a G4/U5b, quando il guscio usa il core v4: dopo fotografia, ciclo e ripristino lo stato resta uguale a Verilator, su 1 e su più FPGA.
Value: protects=stato giusto dopo il ripristino di G3; fails_when=si rimettono solo registri e memorie; why_new=il piano non elenca una prova del guscio con il core v4; seam=none; no_claim=FPGA vera

**4. Prestazioni:** No issues found.

**NOT in scope:** scelta fra v4 e B, forma della corsia, prezzo (già decisi o di Mirco).
**What already exists:** ripristino di §6.4 in `modello_v4.py` e `prove4.py`: si riusa per G3.
**Failure modes:** ripristino sbagliato di G3 in silenzio (MEDIO 1): lo prenderebbe il confronto G4 solo se rifatto con il core v4. Nessun altro buco.
**TODOS.md:** None. **Parallelization:** Sequential implementation, no parallelization opportunity.

## Implementation Tasks
- [ ] **T1 (P1, human: ~10min / CC: ~2min)** — PIANO-v4.md — correggere la parentesi su G3 (MEDIO 1)
  - Files: `docs/rtl-fpga/PIANO-v4.md` r. 735-736
  - Verify: un revisore nuovo rilegge la frase contro `ISA-v4.md` §3 e §6.4
- [ ] **T2 (P2, human: ~20min / CC: ~3min)** — PIANO-v4.md — i quattro bassi (r. 555, 880, 518, 512); per il 512 prima unire il commit della nota
  - Files: `docs/rtl-fpga/PIANO-v4.md`
  - Verify: rilettura

**Completion summary:** scope accepted as-is; realtà 7/7, 2 premesse non verificate; architettura 1, qualità 2, prove 2 (1 buco), prestazioni 0; decisioni aperte 1; voce esterna non eseguita; Lake Score N/A.

**Suppressed findings:** nessuno.

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scopo e strategia | 0 | non eseguita | - |
| Outside Review | - | Secondo parere | 0 | skipped | esclusa dalla richiesta |
| Eng Review | `/plan-eng-review` | Architettura e prove | 3 | ISSUES OPEN (non registrata) | 0 critici, 0 alti, 1 medio, 4 bassi |
| Design Review | `/plan-design-review` | Interfaccia | 0 | non serve | - |
| DX Review | `/plan-devex-review` | Uso da sviluppatori | 0 | non serve | - |

- **OUTSIDE COVERAGE:** nessuna in questo rapporto, esclusa dalla richiesta.
- **VERDICT:** NON PULITO. ENG non è CLEAR finché il MEDIO 1 non è corretto e riletto.

**UNRESOLVED DECISIONS:**
- BASSO 3: quale trasporto decide la soglia del 5 % (deciso da Claude, da rivedere: quello leggero)
