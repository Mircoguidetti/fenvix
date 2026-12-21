# Revisione gstack `plan-eng-review` del piano del knock-out fine, giro 4 (21/12/2026)

Bersaglio (scelto dalla sessione che mi ha lanciato, non chiesto): `docs/rtl-fpga/idee-fable/PIANO-KO-FINE.md`
(158 righe), dopo le correzioni dei giri 1-3 (rapporti `01`-`06` in questa cartella).
Skill: gstack `plan-eng-review`, repo garrytan/gstack commit a7273c0, copia in `/home/claude/gstack/src/plan-eng-review/`
(`SKILL.md`, `sections/preamble.md`, `sections/checklist.md`, indice di `sections/review-sections.md`), seguita a mano.
Nessun file del repo modificato tranne questo rapporto. Nessuna misura sul chip (i `.fnx` non ci sono): lettura del
codice, conti su `risultati/risveglio.json` e una piccola prova Python fuori dal repo (`/tmp/kofine4/b1.py`, lanciata
con `python3 -I`, usa `knockout.py` così com'è).

## Come è stata eseguita la skill (e cosa è stato saltato)

- Scope gate: eccezione 2 (bersaglio nominato con il percorso).
- Script `bin` di gstack non installati: saltati `gstack-skill-start` (modo degradato), `gstack-slug`,
  `gstack-design-doc-find`, `gstack-plan-reality`, learnings, Review Log, telemetria. Righe REALITY scritte a mano.
- Voce esterna: non disponibile in questo processo; il revisore esterno va lanciato a parte dalla sessione madre.
- Ricerca web: non usata (tutto è codice del repo).
- Domande: questo processo non può chiedere. Ogni scelta è **deciso da Claude, da rivedere**.

## Step 0: Scope Challenge

Lavoro nuovo: `ko_fine.py`, il suo test, `ko_fine_conto.sh` (3 file, 0 classi): sotto la soglia, scope accettato.

- REALITY: already-done pass nessun `ko_fine*` in `lab/rtl-fpga/idee-fable/` PIANO-KO-FINE.md:14-15
- REALITY: surface-check pass `knockout.py` r. 21-22 carica compilatore e interprete dalla propria cartella; r. 211 salta le radici costanti, r. 258 non esporta le costanti; `ingressi_di` è a r. 173-195 PIANO-KO-FINE.md:37-38, 45-47, 54-55
- REALITY: numbers pass 8 varianti x 49 k (M1 9-32: 24; M2 16-40: 25) = 392 ≈ "circa 390" PIANO-KO-FINE.md:71; finding: la tabella della stima dice ancora "circa 300" PIANO-KO-FINE.md:115 (R4)
- REALITY: binding-decisions pass D2 con data e ora PIANO-KO-FINE.md:3-4
- REALITY: premise finding B1 "stessa regola di ingressi" con la logica tolta allargata a tutto il chip rifà il rilievo ALTO del giro 3 (R1) PIANO-KO-FINE.md:124-127

## Controllo delle correzioni del giro 3

| rilievo giro 3 | dove nel piano | esito |
| --- | --- | --- |
| 05-R1 ALTO / 06-2 MEDIO: lascia-uno-fuori per carico | r. 81-82, 95-96 | corretto. Verificato su `risveglio.json`: le 11 istanze di F-provato sono svegliate da 2-9 carichi (code MMIO da C2, C3, C5; `Queue8_BundleMap_16` da C3, C7, C8; le altre 6 da C0-C8), quindi il metodo a istanza ha zero rotture su di esse per costruzione, come scritto |
| 06-1 ALTO: la regola nuova sposta sull'host logica fuori da S' | r. 55-63, 93-94 | corretto per S', F1, F2 (zona = S' e W, controllo nel codice, verdetto contro S' con la stessa regola). **Non corretto in B1**, che allarga di nuovo la zona (R1 sotto) |
| 05-R2 MEDIO: F-provato/F-tutto nei passi 4-5 | r. 65-66, 71 | corretto nei passi 4-5 e nell'attesa (r. 101-104); la tabella della stima no (R4); B1 non c'è (R2) |
| 05-R3 BASSO: conto senza `const` nei due lati | r. 87 | corretto |
| 05-R4 / 06-3 BASSO: riga doppia | r. 99-100 | corretto |

## Sezione 1: Architettura

### R1 — ALTO — In B1 la logica tolta "si allarga a tutto il chip": torna il buco del giro 3 (logica fuori da S' che serve solo a S' passa all'host e si conta come guadagno)

PIANO-KO-FINE.md:124-126: "stessa regola di traccia e di ingressi (la logica tolta si allarga a tutto il chip, e lo
si scrive)". La correzione del giro 3 (r. 55-61) ha chiuso il rilievo 06-1 proprio limitando la logica tolta alle
istanze di S' e W. B1 toglie quel limite.

Prova (`/tmp/kofine4/b1.py`): lo stesso esempio del revisore giro 3 (due registri `x/a`, `x/b` fuori da S', un `add`
in `x` letto solo dal registro `w/r` dentro S') più un registro fermo `x/q` fuori da S' che B1 mette a costante. La
regola del passo 3 applicata con le due zone:

```
S' (zona S'+W):         tolta [4], ingressi [3], 8 bit, op sul chip 2, op fuori morte []
B1 (zona tutto il chip): tolta [3, 4, 5], ingressi [1, 2], 16 bit, op sul chip 1, op fuori morte [3]
```

L'`add` (%3) in B1 sparisce dal chip e va all'host, ma non per una costante: solo perché il suo unico lettore è in
S'. Il guadagno di B1 contro S' conta quell'operazione. È il rilievo 06-1, identico. In più il controllo nel codice di
r. 61-63 ("ogni operazione viva nell'intero e nata fuori da S' e W deve essere viva anche nella variante, se no
errore") in B1 o si ferma con errore (%3) o va allargato e allora non controlla più niente. Il piano non dice quale.

Peso: B1 è la strada su cui il piano conta (r. 101-104: F-provato "probabilmente non arriva a 1,15"; r. 124 "misurato
nella stessa corsa") e r. 126-127 la ammette come VIVA.

Correzione (deciso da Claude, da rivedere): in B1 la logica tolta è la logica di S' e W come ora **più** la logica
nata fuori da S' e W che è viva in S' (stessa regola, stessa pulizia) e non è viva in B1, cioè quella che muore per le
costanti di B1. Controllo nel codice: ogni operazione nata fuori da S' e W, viva in S' e morta in B1, deve stare nel
cono di una costante di B1 (se no errore). Nel test piccolo: l'esempio sopra deve lasciare %3 nel chip.

## Sezione 2: Qualità del codice e casi limite

### R2 — MEDIO — B1 non ha la divisione "provato / tutto" e non è nei passi 4-5: come è scritto non può mai dare VIVA, e non ha la prova di correttezza

PIANO-KO-FINE.md:124-127 contro r. 65-66, 71, 83-84.

1. B1 mette costanti su "tutto il chip fuori da S'", quindi anche nelle 5 istanze di W svegliate da un solo carico.
   Da `risveglio.json` (`carichi.*.sveglie`): `wrapped_error_device` solo C5, `intsource` solo C2,
   `TLBroadcastTracker_1` solo C7, `fpmu` solo C1, `ptw` solo C3. "Sveglia" in `risveglio.corsa` (r. 117-127) vuol
   dire che una porta con valore **nato dentro l'istanza** (`costanti_di`, `knockout.py` r. 153-156) è diversa dalla
   sua costante da K_S in poi; negli altri 10 carichi quella porta è sempre uguale alla costante. Quindi nel
   lascia-uno-fuori, lasciando fuori il carico che la sveglia, quel valore è imparato costante dagli altri 10 e il
   carico lo rompe: almeno una rottura in ognuna delle 5 istanze, a meno che tutte le porte svegliate di un'istanza
   siano `memr` (escluse; non verificabile senza `.fnx`). Con la regola di r. 126 ("VIVA solo con zero rotture nelle
   istanze dove mette costanti") B1 resta quindi un tetto, sempre: è lo stesso motivo per cui il giro 3 ha separato
   F-provato da F-tutto, non portato in B1.
2. Il passo 4 (prova di correttezza) e il passo 5 (compilazioni, "le 8 varianti") non contano B1: una variante che
   può dare il verdetto non passa da `confronta`.

Correzione (deciso da Claude, da rivedere): B1-provato (costanti fuori da S' ma non nelle 5 istanze svegliate da un
solo carico, che restano intere come in S') e B1-tutto (tetto), ognuno con F1 e F2; tutte e 4 nel passo 4 e nel
passo 5 (+4 x 49 = 196 compilazioni, circa 4-8 min in 4 processi a 5-10 s); verdetto di B1 deciso con B1-provato
contro S' con la stessa regola, come F-provato.

### R3 — BASSO — "F-provato contro S'" si può leggere in due modi, e uno rende VIVA impossibile

PIANO-KO-FINE.md:93-94: "il verdetto si decide con F-provato contro S' con la stessa regola ... ≥ 1,15 VIVA".
Lettura A (quella di r. 73-74 e del revisore giro 3): guadagno di F-provato contro l'intero ≥ 1,15, con S' (stessa
regola) come base da cui si ricalcola la soglia in istruzioni. Lettura B: velocità di F-provato contro S' ≥ 1,15.
Conto (python): con la lettura B, S' (41.323 istruzioni a M1 k = 11) dovrebbe scendere a 41.323 / 1,15 = 35.933,
cioè 5.390 istruzioni in meno, più delle 3.245 di tutto W: impossibile per costruzione. Non cambia la misura, ma la
regola è scritta prima della misura e deve avere un solo senso.
Correzione: "guadagno di F-provato contro l'intero (stessa regola degli ingressi e stessa pulizia di S') ≥ 1,15; si
scrive anche il guadagno di F-provato contro S' con la stessa regola".

### R4 — BASSO — La tabella della stima dice ancora "circa 300 compilazioni"

PIANO-KO-FINE.md:115 contro r. 71 ("circa 390"): 8 x 49 = 392 (più 196 con R2). Il tempo cambia di pochi minuti
(392 x 5-10 s / 4 = 8-16 min, dentro i 25 min scritti). Correzione: "circa 390 (590 con B1)".

## Sezione 3: Test

```
codice nuovo                prova nel piano                         manca
regola degli ingressi       controllo r. 61-63 (zona S'+W)          versione per B1 (R1) + esempio b1.py
F-provato / F-tutto         confronta (passo 4), LOO per istanza     -
B1                          nessuna                                 confronta, divisione provato/tutto (R2)
secondo conto               awk e ko_fine senza const                -
```

## Sezione 4: Prestazioni

Nessun rilievo oltre al conto delle compilazioni (R4).

## Cose controllate e giuste (senza rilievo)

- Le costanti di W fanno entrare il loro cono nella logica tolta e i valori letti da quel cono vanno all'host: è
  giusto, perché l'host deve far girare quella logica per controllare che le costanti tengano (variante "con
  controllo", `knockout.py` r. 199); non è un errore di conto.
- Il controllo di r. 61-63 non scatta a torto in F1/F2: un'operazione fuori da S' e W letta solo dal cono di una
  costante di W è letta dalla logica tolta, quindi diventa ingresso, radice e resta viva.
- Numeri di r. 12-13 (1,095; 41.323; circa 39.400; 1.960; 60% di 3.245): uguali a `risveglio-base.json` come già
  ricontrollato dal revisore giro 3.

## NOT in scope

Costo dei controlli sull'host; FPGA vera; suite ISA RISC-V; carichi nuovi per le 5 funzioni.

## Failure modes

| percorso | guasto | coperto? | si vede? |
| --- | --- | --- | --- |
| B1 | logica fuori da S' spostata all'host contata come guadagno (R1) | no | no, silenzioso se il controllo viene allargato |
| B1 | sempre "tetto" per le 5 istanze con un solo carico (R2) | no | sì, a corsa finita |
| B1 | nessun `confronta` (R2) | no | no |
| verdetto | doppia lettura di "contro S'" (R3) | no | sì |

## Decisioni non risolte (tutte "deciso da Claude, da rivedere")

- R1: logica tolta di B1 = S' e W più ciò che muore per le costanti di B1 rispetto a S'; controllo nel codice.
- R2: B1-provato e B1-tutto, F1 e F2, nei passi 4-5; verdetto con B1-provato.
- R3: verdetto scritto come guadagno contro l'intero.
- R4: stima "circa 390 (590 con B1)".

## Riassunto

- Correzioni del giro 3: tutte giuste per F-provato, F-tutto, S'; il limite della zona non è stato portato in B1.
- Esito: **NON PULITO** (0 CRITICI, 1 ALTO, 1 MEDIO, 2 BASSI).

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 0 | — | — |
| Outside Review | non disponibile | Independent 2nd opinion | 0 | unavailable | — |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 4 (not persisted: niente Review Log) | ISSUES OPEN | 4 issues, 1 critical gap |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | — | — |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | — | — |

- **OUTSIDE COVERAGE:** nessun fornitore esterno in questo processo; il revisore esterno va lanciato dalla sessione madre.
- **VERDICT:** nessuna revisione CLEAR; eng review required.
