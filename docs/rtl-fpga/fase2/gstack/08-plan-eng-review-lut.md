# gstack plan-eng-review: LUT (C5) e letture di array ad albero (C0) (`fase2/COMPILATORE.md`)

- Skill: gstack `plan-eng-review` 1.111.7.0, 16/12/2026 (sessione `409-1797399011-3c879943`), scritta **prima** del
  codice. Bersaglio fisso, nominato: sezione C5 di `docs/rtl-fpga/fase2/COMPILATORE.md`, con la misura
  `lab/rtl-fpga/fase2/risultati/misura-lut.txt`. La review ha fatto nascere C0 (stesso file).
- Contesto gstack: brain non raggiungibile; nessun design doc né piano CEO per il ramo (offerta di `/office-hours`
  saltata, *deciso da Claude, da rivedere*); nessun learning; Aside non c'è; Codex non è installato (voce esterna:
  istanza di Claude di tipo Plan, nativa, con il timer di 5 minuti della skill: ha risposto prima del timer); nessun
  TODOS.md; `git log --grep=revert` su `fase2/`: nessun revert.
- Approvazioni dentro la skill: ogni scelta è la raccomandazione, **deciso da Claude, da rivedere** (CLAUDE.md);
  nessuna rientra nei casi 1-5 di "Autorizzazione" (C0 cambia codice nostro della fase 1, non uno strumento esterno;
  niente spese).

## Step 0: Scope Challenge
- **Cosa c'è già:** `legalizza.py` (FNX-W, L12, L13, `togli_inutili`), `compila.py` (campo `tabella` a 0),
  `modello_rif.py` (semantica di `LUT`, riga 410), `isa.csv` (riga `LUT`, codici 30-31), `mgen.py` (`cammino`).
- **Minimo:** un file nuovo (`lut.py`), un argomento in `compila.py` e `mgen.py`, prove. Sotto la soglia (meno di 8
  file, nessun servizio): domande di B saltate.
- **Ricerca:** Aside non c'è; schema standard (mappatura in LUT a coni, come FlowMap e ABC, conosciuto): [Layer 1].
- Risultato: **scope accepted as-is** per C5; C0 aggiunto dopo la voce esterna (sotto).

### Reality rows
| Riga | Esito | Prova |
|---|---|---|
| premise-table | finding → corretto, unverified=0 | "la LUT accorcia il VCPL" era una premessa non misurata: ora `misura_lut.py` misura anche il cammino critico (rilievo V1) |
| already-done | pass | `git log -- lab/rtl-fpga/fase2/compilatore`: nessun `lut.py`; `compila.py:119` scrive `'tabella': [0] * 32` |
| surface-check | pass | `LUT rd, a, b, c, d, #f` in `isa.csv:27`; `modello_rif.py:410-418` legge `p.core[fc]['tabella'][v['f']]` |
| binding-decisions | pass | ISA §1 (32 voci per core) rispettata con una tabella sola; L12 e L13 non toccati |
| numbers | finding → corretto | i numeri delle classi venivano da una regola delle foglie diversa da quella del piano (V3): misura rifatta con la regola del piano |
| deferred-asks | pass | nessuna issue |
| pr-count | pass | nessuna PR (si lavora sul ramo) |

REALITY: premise-table finding corretto COMPILATORE.md (C5)
REALITY: already-done pass lab/rtl-fpga/fase2/compilatore/compila.py:119
REALITY: surface-check pass docs/rtl-fpga/contratti/isa.csv:27
REALITY: binding-decisions pass docs/rtl-fpga/contratti/ISA.md (§1)
REALITY: numbers finding corretto lab/rtl-fpga/fase2/analisi/misura_lut.py
REALITY: deferred-asks pass -
REALITY: pr-count pass -

## Sezioni 1-4
| # | Sezione | Voto | Rilievo | Azione |
|---|---|---|---|---|
| A1 | Architettura | INFORMATIONAL (8/10) | il piano sceglieva le 32 funzioni per tavola, ma cercava poi una voce "con le foglie in un altro ordine": due regole diverse | classi (tavola più piccola fra i 24 ordini); si scelgono le 32 classi |
| A2 | Architettura | INFORMATIONAL (7/10) | un valore letto come riporto (`dividi.py:50-53`: `c` di `ADDC`/`SUBB`, `a` di `GETC`) non deve finire dentro un cono | escluso dal passo, con prova diretta |
| A3 | Architettura | INFORMATIONAL (8/10) | `compila` riceve `W` da chi chiama (`test_compila.py:24-25`, `mgen.py`), che lo usa dopo: il passo non deve cambiarlo | `lut.fondi(W)` dà un FNX-W nuovo; prova che quello di chi chiama non cambia |
| Q1 | Qualità e prestazioni | INFORMATIONAL (7/10) | ricalcolare il cono per ognuno dei 24 ordini costa 24 volte | tavola calcolata una volta, gli altri ordini spostando i bit |
| T1 | Prove | INFORMATIONAL (8/10) | mancava l'interruttore nelle prove a caso | `lut` a turno con k e L nei 1.500 circuiti; guasti nuovi |
| P1 | Prestazioni | nessun rilievo | il passo è lineare nelle istruzioni (coni al più 4 foglie) | — |

Diagramma delle prove (rami del passo e prova che li copre, tutti nuovi):
```
lut.fondi(W)
 ├── radice AND/OR/XOR ............ [prova] cono con 4 foglie, con meno di 4
 ├── figlio usato 1 volta .......... [prova] figlio usato due volte non preso; figlio che è next/uscita non preso
 ├── figlio letto come riporto ..... [prova] non preso (A2)
 ├── foglie <= 4 ................... [guasto] più di 4 foglie
 ├── tavola (a + 2b + 4c + 8d) ..... [guasto] bit nell'ordine sbagliato; [prova] costante, foglia ripetuta
 ├── classe e ordine delle foglie .. [prova] cono asimmetrico (V4); [guasto] ordine della classe / rovesciato
 ├── 32 classi ..................... [prova] più di 32 classi; [guasto] limite tolto
 └── uscita: W nuovo, tabella ...... [prova] W di chi chiama uguale; [guasto] tabella non scritta
```

## Voce esterna (istanza di Claude, nativa, solo file e domanda): VERDICT FINDINGS
| # | Voto | Rilievo | Azione |
|---|---|---|---|
| V1 | ALTO | la LUT toglie istruzioni, ma il VCPL di M-GEN è il cammino critico (7.729 contro 7.658) e i core sono fermi per circa il 64% del Vcycle: togliere istruzioni non cambia né il VCPL né k; misurare il cammino prima di scrivere codice | **giusto, MISURATO:** con il Rocket di oggi la LUT porta il cammino da 547 a 541. Il cammino è una catena di 511 `MUX` (`misura_cammino.py`) fatta da `converti.py:1251-1260` per leggere un `hw.array_create` di 512 elementi. Fatta ad albero (C0, nuova): 267 e 219; poi la LUT: 128 e 133. Il piano ora fa C0 prima di C5 |
| V2 | ALTO | la regola "niente copie di L12" e il suo guasto non possono far fallire nessuna prova | giusto (`legalizza.py:455-464`): la regola resta come spiegazione, il guasto è tolto |
| V3 | MEDIO | la misura metteva le foglie ripetute in un posto diverso da quello del piano | `misura_lut.py` riscritto con la regola del piano; classi 50 e 57 (prima 52 e 60) |
| V4 | MEDIO | nessuna prova prende un ordine delle foglie rovesciato: AND, OR, XOR di 4 sono simmetriche | prova con un cono asimmetrico `(a & b) ^ c`; guasto "ordine rovesciato" |
| V5 | MEDIO | il piano non diceva di rifare `W.origine`; la mappa dei nomi perde i valori presi nei coni | scritto: si rifà come in `togli_inutili`; la mappa resta per stato, ingressi, uscite e memorie (quello che serve all'opzione A del debug) |
| V6 | BASSO | stima della sezione 4 vecchia; il minimo 547 × L non vale dopo la LUT; il costo della tabella unica non era scritto | corretti tutti e tre |

Tensione fra i due revisori: nessuna; V1 ha cambiato l'ordine del lavoro (C0 prima di C5).

## Decision ledger
- A1-A3, Q1, T1, V1-V6: applicati al piano. Tutti **deciso da Claude, da rivedere**; nessuno rientra nei casi 1-5.
- C0 nel convertitore della fase 1 invece di un passo nuovo sull'FNX-IR: **deciso da Claude, da rivedere**
  (15 righe al posto giusto, la catena nasce lì; il passo generale resta la voce B di C0).
Approval readiness: PASS (auto-decisioni autorizzate da CLAUDE.md, "ai punti di approvazione ... scelgo la
raccomandazione").

## NOT in scope
- Passo generale sull'FNX-IR per catene `mux(eq(x, k), ...)` scritte a mano: voce B di C0.
- Coni scelti per il cammino critico, `MUX` dentro i coni: voci B e C di C5.

## Completion summary
- Step 0: scope accepted as-is; Reality rows 7/7 (2 finding corretti), unverified=0; Architecture 3; Code quality 1;
  Test 1 (diagramma, 8 rami); Performance 0; voce esterna FINDINGS (2 ALTI, 3 MEDI, 1 BASSO), tutti applicati;
  failure modes critici: 0; decisioni aperte: 0.

## Giro 2: revisore esterno nuovo sul piano corretto (solo file e domanda): NON PULITO
0 CRITICI, 1 ALTO, 2 MEDI, 3 BASSI. Rifatti da lui: tutte le uscite di `misura_lut.py` e `misura_cammino.py` (uguali al
file), riconversione con e senza albero (sha uguali), 3.000 cicli uguali nell'interprete, array da 512 × 64 bit con
indice a 9 bit, tutte le citazioni di codice.

| # | Voto | Rilievo | Azione |
|---|---|---|---|
| E1 | ALTO | `misura_bilancia.py` prendeva il massimo anche sui nodi tolti dal bilanciamento: 246 e 200 sono sbagliati, il vero è 88 e 125, meglio della LUT; la ragione scritta per la LUT ("fa di più") era rovesciata | script corretto (solo nodi che restano, con un controllo che nessuno legga un nodo tolto): 88 e 125, MISURATO. Il piano ha una voce nuova C5a (alberi bilanciati) prima della LUT; la LUT resta per il 16% di istruzioni in meno |
| E2 | MEDIO | a k = 8, dopo C0 e LUT, il limite sono le istruzioni per core (almeno 1.998 cicli), non il cammino × L (1.792): la voce B di C5 puntava male | scritto in C5a: dopo C0 + C5a il limite a k = 8 è 2.367 cicli per core; scelta di k rifatta sul VCPL; voce B di C5 cambiata |
| E3 | MEDIO | la stima nuova (22 h) esce dalla fascia 10-18 h e il testo non lo dice | scritto il tempo vero (circa 1 h 20 min contro 14,5 h): fuori fascia dall'altra parte; revisione da capo del compilatore contro il piano; stime nuove sul ritmo misurato |
| E4 | BASSO | `XOR x, 0xFFFF` (il `NOT`) non lo piega L13: 80 su Rocket piccolo | il `NOT` va nella tavola della LUT |
| E5 | BASSO | "519 `MUX` di una sola catena": la catena è di 512-513, gli altri no | testo corretto |
| E6 | BASSO | fra le prove di C0 `test_misura.py` non usa `converti.py`, `test_divisore.py` sì | elenco corretto |

## Giro 3: revisore esterno nuovo: 0 CRITICI, 0 ALTI, 1 MEDIO, 3 BASSI (PULITO per la regola: zero critici e alti)
Rifatti da lui: tutte le misure (diff vuoto con il file), il bilanciamento costruito davvero e compilato (k da 8 a 128,
tutti uguali all'interprete), 500 cicli uguali fra Rocket vecchio e con l'albero, le citazioni.

| # | Voto | Rilievo | Azione |
|---|---|---|---|
| G1 | MEDIO | dopo C0 + C5a il VCPL misurato (k = 8: 2.827; 16: 2.130; 32: 1.673; 64: 1.687; 128: 1.631) resta a circa 1,33 volte cammino × L da k = 32: il limite non sono né le istruzioni né il cammino, la regola di k ("10% dal cammino × L") non si raggiunge mai, e la ragione della LUT valeva solo a k = 8 | misura rifatta da Claude (`analisi/misura_bilancia_k.py`, stessi numeri per k = 8-64); C5a: tabella, diagnosi (invii sul cammino, voci C e D della sezione 5), regola di k nuova (il più piccolo entro 1,05 del VCPL migliore); C5: valore della LUT = meno core per lo stesso VCPL |
| G2 | BASSO | 874 scritture del padrone era sbagliato: sono 876 (`mgen.py` le conta tutte, anche quelle con `next` costante) | 876 e 18.933 |
| G3 | BASSO | "non più dell'1%": 547 → 541 è l'1,1% | "circa l'1%" |
| G4 | BASSO | legalizzazione "50 min" contata dal commit del piano, il compilatore dall'inizio del piano | tutte e due dall'inizio del piano: 62 e 81 min |

Le correzioni vanno al giro 4 (revisore nuovo).

## Giro 4: revisore esterno nuovo: PULITO (0 CRITICI, 0 ALTI, 1 MEDIO, 1 BASSO)
Rifatti da lui: la tabella di C5a (k = 8-64), i conti delle istruzioni, gli 80 `NOT`, tutte le citazioni (anche il memo
del debug e il registro gstack).

| # | Voto | Rilievo | Azione |
|---|---|---|---|
| H1 | MEDIO | il 36% sopra il cammino × L non viene soprattutto dagli invii: limite con dipendenze e rete 1.397 a k = 32 (VCPL 1.673), quindi 276 cicli persi dal calendario a lista (la parte della rete, 165, l'ha corretta il giro 5 in 151) | rifatto da Claude con lo script del revisore (`analisi/misura_limite_rete.py`, stessi numeri, anche k = 64: 1.516 e 1.687); C5a corretto: il pezzo grande è la voce C della sezione 5 |
| H2 | BASSO | un'uscita che è un ingresso in `c0` costa anche una scrittura dell'host a ogni ciclo, non solo un registro | C2 corretto |
| — | nota | "4,6 volte" confronta k = 32 con k = 8 | scritto anche il confronto a parità di core (k = 8: 2,7 volte) |

Le correzioni vanno al giro 5 (revisore nuovo).

## Giro 5: revisore esterno nuovo: PULITO (0 CRITICI, 0 ALTI, 1 MEDIO)
Rifatti da lui: `misura_limite_rete.py` per k = 8, 32, 64 (limiti 1.284, 1.397, 1.516, nessun arco violato), i conti, ISA
§6 per C2. Lo script misura davvero il cammino più lungo del grafo del calendario con le latenze di `calendario.py`.

| # | Voto | Rilievo | Azione |
|---|---|---|---|
| J1 | MEDIO | "165 cicli di invii" e "1.232 senza rete" sbagliati: lo stesso grafo con invii a costo zero dà 1.246 (il cammino finisce su una scrittura del padrone, +14); la rete fa 151 cicli a k = 32 (270 a k = 64) | rifatto da Claude con lo script del revisore (`analisi/misura_senza_rete.py`: 1.246, fine su `scrivi`, 1.232 sugli `op`); C5a corretto: 151 rete, 14 padrone, 276 calendario |

Le correzioni vanno al giro 6 (revisore nuovo).

## Giro 6: revisore esterno nuovo: PULITO, 0 rilievi
Rifatti: `misura_limite_rete.py` e `misura_senza_rete.py` per k = 8, 32, 64 (1.284 / 1.397 / 1.516; 1.246 per tutti;
fine su `scrivi`; 1.232 sugli `op`); controllato su `calendario.py:92-102` che lo script tolga solo il costo della
rete. **Piano chiuso:** si scrive il codice di C0, poi C5a, poi C5.

## GSTACK REVIEW REPORT
| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 0 | — | — |
| Outside Review | voce esterna nativa (Claude, Plan) | Independent 2nd opinion | 1 | unavailable (Codex) / nativa completata | 6 rilievi, tutti applicati |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 1 | ISSUES OPEN → applicati | 5 issues, 0 critical gaps |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | — | — |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | — | — |

- **OUTSIDE COVERAGE:** Codex non installato; voce nativa (Claude) completata con VERDICT FINDINGS.
- **VERDICT:** ENG applicata; piano corretto e riletto da revisori nuovi in 5 giri, l'ultimo (giro 6) senza rilievi.

NO UNRESOLVED DECISIONS
