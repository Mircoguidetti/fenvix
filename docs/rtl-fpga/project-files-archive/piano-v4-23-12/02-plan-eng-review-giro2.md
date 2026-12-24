# plan-eng-review, giro 2: modifica del 23/12 a PIANO-v4.md (D4, corsia, margine di lr10)

**Bersaglio:** `docs/rtl-fpga/PIANO-v4.md`, modifica non salvata in git sopra il commit `e4584ddb` (uguale a `/tmp/rev/modifica2.diff`, controllato con `cmp` all'inizio e alla fine). "PIANO r." = riga del file con la modifica.
**Esito: PULITO. Critici 0, alti 0, medi 0, bassi 7.**

## Come è stata fatta
- Skill gstack `plan-eng-review` da `/tmp/gs/gstack`: Scope Challenge, architettura, qualità, prove, prestazioni, uscite richieste. Applicata a mano a un piano di testo.
- Non fatti, per ordine di chi ha chiesto il lavoro: setup, telemetria, registri di gstack, voce esterna (niente altri agenti).
- Nessun file del repository è cambiato.
- **Non verificato:** le frasi e l'ora delle due schede di Mirco; la nota sui riporti spezzati e la prima parte del compilatore v4, che non sono sul ramo (`git ls-remote`: il ramo è ancora a `e4584ddb`). Il piano le dà come DICHIARATE.

## I rilievi del giro 1

| Rilievo | Corretto? | Dove |
| --- | --- | --- |
| ALTO 1, circuito della corsia | sì | C7, r. 502; dipendenza r. 128-129; giorni nella domanda r. 515-516 e §9 voce 12 |
| ALTO 2, dipendenza in cerchio | sì | r. 132 e 568. Rifatto il giro delle dipendenze: nessun cerchio (schema sotto) |
| MEDIO 1, C5 diviso | sì | r. 126-127, 498-499; la "prima parte" è definita in r. 472 |
| MEDIO 2, strada B | sì nel principale; resta un pezzo | r. 517, 522-523; vedi BASSO 2 |
| MEDIO 3, lr10 prima della sintesi | sì | r. 129 e 473 |
| MEDIO 4, soglia da rifare | sì | r. 474 |
| MEDIO 5, stato morto e convertitore | sì | r. 52-54 e 472 |
| MEDIO 6, runtime host | sì | r. 131 |
| MEDIO 7, effetto sul calendario | sì | r. 19-20, 186-188, 839-840: "non è calcolato", detto in tutti e tre i posti |
| BASSO 1, 2, 3, 5, 6 | sì | r. 517-518; 125; 397-399; 567; 23-24 |
| BASSO 4, "corri da solo" | in parte | r. 554-555; vedi BASSO 4 |

## Rilievi nuovi

### BASSO 1. C5b non dice contro cosa si misura il guadagno (fiducia 8/10)
- **Piano:** r. 499: "Il calendario di lr10 **con la corsia** e il compilatore della strada scelta, 3 semi". Da qui viene il 5 % che decide la domanda a Mirco (r. 517).
- **Prova:** `corsia-lr10/PIANO.md` r. 63: la corsia serve se batte "il 331 senza corsia **con la priorità corretta**"; r. 38-39: "Senza questo confronto si darebbe alla corsia un merito che è del calendario". Nei numeri di oggi il confronto giusto è 2.549 / 2.814 / 2.555 (`RISULTATI.md`, In breve 1), non il 2.570 di PIANO r. 485. Oggi cambia poco (1,12 contro 1,13); con la v4 non si sa.
- **Correzione:** in C5b: "e lo stesso senza corsia a 331 core, con la stessa priorità corretta".

### BASSO 2. Se vince la B non cambiano solo C1 e C2 (fiducia 8/10)
- **Piano:** r. 522: "C1 e C2 si portano sull'ISA v2".
- **Prova:** C3 è l'interprete e C5a è il programma eseguito: "Un file v2 non gira come v4: ingressi e scambi vanno ricompilati" (`isa-v4/ISA-v4.md` §8). Quindi la prova contro Verilator fatta con la v4 non vale per la B. C7 (r. 502) comprende la "pausa della v4", che la B non ha.
- **Correzione:** "C1, C2 e C3 si portano sull'ISA v2, C5a si rifà, e C7 si ristima".

### BASSO 3. Nella tabella 3 manca il pezzo della strada B (fiducia 8/10)
- **Piano:** r. 129, cosa aspetta la sintesi alla taglia di lr10: non c'è lo scambio veloce dentro il core.
- **Prova:** `CONFRONTO-D4.md` §4: "Scambio veloce dentro il core di oggi", 5 g per la B; §1: il suo circuito è "da scrivere un pezzo". PIANO r. 472 lo dice nel passo 3, la tabella 3 no.
- **Correzione:** in r. 129 aggiungere "con la B, anche lo scambio veloce dentro il core (5 g)".

### BASSO 4. Altre righe parlano ancora della v4 come se fosse da scrivere, o a due cicli (fiducia 8/10)
- **r. 552:** la fermata al ciclo k+1 è "da stimare con l'ISA v4". **Prova del contrario:** `isa-v4/ISA-v4.md` §11: "non serve tornare indietro"; e PIANO r. 397 dice che le risposte ci sono.
- **r. 734-735:** "Con lo scambio sovrapposto (ISA v4) lo stato è in doppia copia: la fotografia di G3 va rifatta [...] (da stimare con l'ISA v4)". Il core scelto fa un ciclo alla volta (PIANO r. 400), e §11 dell'ISA dà la risposta: per nome, costo dentro N1 del runtime.
- **r. 549 e 641-642:** la regola nell'ISA (`isa` = 3, 2-3 h) e la parte 2 (6-10 h) sono contate sul cammino critico. Con la v4 non servono: "se si adotta la v4, la v3 non serve come versione a sé" (`ISA-v4.md` r. 285-286). PIANO r. 554 lo dice solo per la parte 2 e il piano B.
- **Correzione:** allargare r. 554: "con la v4 non servono nemmeno la regola `isa` = 3 e la riga sulla fermata (`ISA-v4.md` §5.5 e §11)"; in r. 735: "vale solo con due cicli in volo; risposta in `ISA-v4.md` §11".

### BASSO 5. La base della stima di C7 cita male la fonte (fiducia 9/10)
- **Piano:** r. 502: "la raccolta e la consegna della v4 erano stimate 3 g, **le loro prove altri 3** (`isa-v4/ISA-v4.md` §10)".
- **Prova:** in §10 (r. 456) i 3 g sono "Banco Verilator: RTL contro modello v4, generatore a caso, guasti", cioè le prove di **tutto** il core v4.
- **Correzione:** "le prove di tutto il core v4 altri 3". I giorni di C7 possono restare.

### BASSO 6. "5-6 ore di macchina la volta scorsa" era la previsione, non la misura (fiducia 9/10)
- **Piano:** r. 499.
- **Prova:** `corsia-lr10/RISULTATI.md` r. 134: "dalle 02:05 alle 07:01 [...] **Il piano diceva** 5-6 ore di macchina". In tutto sono state meno di 5 ore, revisioni comprese. Somma dei `secondi` delle ricerche nei `risultati/p*.json`: 1,8 h a 315 core e 1,4 h a 420 (non conta il ricontrollo né la preparazione).
- **Correzione:** "(la volta scorsa meno di 5 ore in tutto, revisioni comprese)".

### BASSO 7. La corsia sta fuori o dentro il compilatore? (fiducia 7/10)
- **Piano:** r. 126: "il compilatore con la corsia usa quello della v4 **da fuori**". r. 495 (C2): "La corsia **nel** compilatore, con un'opzione spenta per difetto".
- **Prova:** sono due modi diversi. Da fuori non si tocca nessun file (così ha fatto `corsia-lr10`, `PIANO.md` r. 29-33); un'opzione spenta cambia i file del thread del compilatore v4, e per la regola di PIANO §5 serve un accordo.
- **Correzione:** dirne uno solo. *Deciso da Claude, da rivedere: da fuori per la prova gratis; l'opzione nel compilatore solo dopo il sì di Mirco.*

## Controllato e giusto
| Cosa | Fonte |
| --- | --- |
| C1-C6 = 13 g; C7 = 4 + 3 + 1 = 8 g; v4 35,5 g; B 31 g | somme rifatte |
| 131 MHz a 3.164; 138 con il programma più lungo del 7 %; formula (VCPL + 707) / 29,6 | rifatto: 130,8 e 138,3 |
| 1.743 BRAM a 331 core | 331 × 5 + 88 |
| 1,10-1,13 | rifatto: 1,097 (t_x 6,38) e 1,128 (t_x 2,74) |
| 4,9-8,6×; margini 0,19-0,25, 2,34-2,70, 2,84-3,19 | `CONFRONTO-D4.md` §3, `RISULTATI-LR10.md` §4 |
| 1,33-1,57 e 1,06-1,09; 2.009 casi, 0 errori; 29 giri | `CONFRONTO-D4.md` §3 e §6, `RISULTATI-core-v4.md` |
| regola del 95 %, 250 MHz al massimo, un tentativo solo di correzione | `CONFRONTO-D4.md` §5; il piano dice che il tentativo non era sulla scheda |
| lr10 compilato qui sotto 10,7 GB, 0 € | `RISULTATI-LR10.md` §5 |
| 253 su 256 registri della rete; 314 e 309 core | `corsia-lr10/RISULTATI.md` §4 |
| 14 g per i due cicli in volo | `CONFRONTO-D4-stime.md` §4: 7 + 4 + 1,5 + 0,5 + 1 |
| `ADDC`, `SUBB` e `GETC` sono tutte le istruzioni che leggono un riporto | `contratti/ISA.md` r. 100-102, `ricontrolla.py` r. 120 |
| con due gruppi `assegna_separati` può spezzare la catena | `calendario_corsia.py` r. 117 e seguenti |
| nessun numero della nota sui riporti è riportato; il margine vecchio resta solo come nota storica | PIANO r. 511-513 e 87-88 |
| le 5 sintesi, circa 75 €; quella con la corsia chiede un altro sì, detto uguale in 4 posti | P10 §4; PIANO r. 473, 515, 823, 879-881 |

**Fuori dal bersaglio, non contato:** `obiettivo-uvm/OBIETTIVO.md` r. 119-121 dà ancora il margine 0,56-1,63, e PIANO r. 67 rimanda a quel file per i conti.

## Uscite della skill
**Scope Challenge:** modifica accettata com'è (un file di testo, nessuna classe).

**Realtà:**
- REALITY: premise-table finding due basi citate male, unverified=2 dichiarate (BASSO 5, BASSO 6) PIANO-v4.md:502
- REALITY: already-done finding risposte già scritte nell'ISA v4 (BASSO 4) PIANO-v4.md:552
- REALITY: surface-check pass file e funzioni citati esistono PIANO-v4.md:495
- REALITY: binding-decisions pass le due scelte di Mirco sono riportate come nella richiesta PIANO-v4.md:941
- REALITY: numbers pass numeri rifatti, tranne le ore di macchina (BASSO 6) PIANO-v4.md:474
- REALITY: deferred-asks pass i tre cambi chiesti ci sono PIANO-v4.md:49
- REALITY: pr-count pass una modifica sola PIANO-v4.md:1

**1. Architettura:** BASSO 2, 3, 7. Ordine scritto nel piano, senza cerchi:
```
attacco v4 (3 g) -> sintesi di prova -> v4 o B ----------------+
compilatore v4, prima parte + nota -> C1-C5a (1 FPGA) ---------+-> C5b -> domanda a Mirco -> sì: C7 --+
compilatore per 8 FPGA + stato morto --------------------------+-> lr10 sta nei limiti? (0 €) --------+-> sintesi taglia lr10 -> 30 sintesi
PCIM, URAM, O8 ---------------------------------------------------------------------------------------+
```
Due forme (corsia dentro l'ISA v4, o contratto a parte per v2 e v4): resta quella del piano. *Deciso da Claude, da rivedere.*

**2. Qualità del testo:** BASSO 4, 5, 6.

**3. Prove:** BASSO 1. Il controllo dei riporti ha regola, guasti e valori che accendono il riporto; il circuito (C7) ha prove contro l'interprete e guasti.

**4. Prestazioni:** nessun rilievo.

**Modi di fallire:** riporto spezzato, lr10 oltre i 256 registri, clock basso, corsia sotto i 250 MHz, vittoria della B: tutti coperti. Nessun buco critico.

**Cosa c'è già:** `togli_morti.py`, `con_catene`, `ricontrolla.py`, `corsia.v`, core v4 e `chip4.py`: riusati.

**Fuori da questo giro:** scelta fra v4 e B, forma della corsia, prezzo: già decisi o di Mirco.

**Lavori:** T1 (P3) i 7 bassi, tutti di testo nello stesso file. Sequential implementation, no parallelization opportunity.

**Voce esterna:** non eseguita (niente altri agenti); la copertura manca.

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scopo e strategia | 0 | non eseguita | - |
| Outside Review | - | Secondo parere | 0 | unavailable | esclusa dalla richiesta |
| Eng Review | `/plan-eng-review` | Architettura e prove | 2 | CLEAR (non registrata) | giro 2: 7 rilievi, tutti bassi |
| Design Review | `/plan-design-review` | Interfaccia | 0 | non serve | - |
| DX Review | `/plan-devex-review` | Uso da sviluppatori | 0 | non serve | - |

- **OUTSIDE COVERAGE:** nessuna, esclusa dalla richiesta.
- **VERDICT:** ENG CLEARED, con 7 bassi da correggere.

**UNRESOLVED DECISIONS:**
- BASSO 7: corsia da fuori o con un'opzione nel compilatore (deciso da Claude, da rivedere: da fuori per la prova gratis)
