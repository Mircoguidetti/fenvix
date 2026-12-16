# gstack plan-eng-review: legalizzazione (`fase2/LEGALIZZAZIONE.md`, PROGETTO-fase2 T3 passo 1)

- Skill: gstack `plan-eng-review` 1.111.7.0, 16/12/2026 (sessione `409-1797390451-0568b841`), scritto **prima** del
  codice. Bersaglio fisso: `docs/rtl-fpga/fase2/LEGALIZZAZIONE.md` (scelta C, percorso nominato).
- Già deciso: PROGETTO-fase2 T3 (passi del compilatore), contratti `FNX-IR.md` v0 e `ISA.md` v1.
- Contesto gstack: brain non raggiungibile; nessun design doc per il ramo (offerta di `/office-hours` saltata,
  *deciso da Claude, da rivedere*); nessun learning; Aside non c'è; nessun TODOS.md; `git log` su `fase2/`: nessun
  revert.
- Approvazioni dentro la skill: ogni scelta è la raccomandazione, **deciso da Claude, da rivedere** (CLAUDE.md;
  Mirco non vuole domande tecniche); nessuna rientra nei casi 1-5.

## Step 0: Scope Challenge
- **Cosa c'è già:** `fase1/fnxir/fnx.py` (lettore), `ops.py` (semantica di riferimento, usata dalle prove e per
  piegare le costanti), `interprete.py` (riferimento a ogni ciclo); `fase2/motore/modello_rif.py` (esegue le
  istruzioni: la prova lo usa invece di un secondo valutatore, DL3).
- **Minimo:** `compilatore/legalizza.py` (regole L1-L14), `compilatore/in_fila.py` (ordinatore solo per le prove),
  prove. File proposti 4-5, nessun servizio: sotto la soglia di complessità, domande di B saltate.
- **Completezza:** ogni operazione × 16 larghezze, valori di bordo e casuali, registri, memorie, guasti.
- Risultato: **scope accepted as-is**.

### Reality rows
| Riga | Esito | Prova |
|---|---|---|
| premise-table | pass, unverified=0 | conteggi delle operazioni MISURATI con `fnx.leggi_testo` (§1 del piano); "spostamenti tutti con quantità variabile": conteggio con il tipo dell'argomento (0 costanti su 165 / 253) |
| already-done | pass | nessun `compilatore/` in `lab/rtl-fpga/fase2/` |
| surface-check | pass | solo Python 3 e i moduli della fase 1 |
| binding-decisions | pass | PROGETTO-fase2 T3, ISA.md D1-D5 rispettati |
| numbers | pass | ogni numero del piano con etichetta |
| deferred-asks | pass | nessuna issue |
| pr-count | pass | nessuna PR |

REALITY: premise-table pass unverified=0, conteggi MISURATI docs/rtl-fpga/fase2/LEGALIZZAZIONE.md:8
REALITY: already-done pass nessun compilatore nel repo docs/rtl-fpga/fase2/PROGETTO-fase2.md:116
REALITY: surface-check pass solo Python 3 docs/rtl-fpga/fase2/LEGALIZZAZIONE.md:1
REALITY: binding-decisions pass T3 e D1-D5 rispettati docs/rtl-fpga/fase2/PROGETTO-fase2.md:116
REALITY: numbers pass etichette su ogni numero docs/rtl-fpga/fase2/LEGALIZZAZIONE.md:20
REALITY: deferred-asks pass nessuna issue docs/rtl-fpga/fase2/PROGETTO-fase2.md:1
REALITY: pr-count pass nessuna PR docs/rtl-fpga/REGISTRO-GSTACK.md:1

## 1. Architecture review
Due forme (design-twice):
- **A (scelta, DL1):** FNX-W con i nomi delle istruzioni dell'ISA e valori al posto dei registri.
- **B:** una IR di parole astratta e una selezione delle istruzioni dopo la divisione.
- A ha un passo in meno e i costi (istruzioni per operazione) si vedono subito, prima della divisione; B servirebbe
  solo con più ISA da servire (non è il caso: una ISA, contratto v1).

Rilievi (miei):
- [CRITICAL] (confidence: 8/10) LEGALIZZAZIONE.md L4 — `ADDC` legge `C` di un altro registro e `SEND` porta solo `V`
  (ISA.md §4: C = 0 all'arrivo): se la divisione mette `ADD` e `ADDC` in due core il riporto si perde. Rimedio:
  legame di riporto scritto in FNX-W (L14, DL5).
- [CRITICAL] (confidence: 8/10) L11 — `memr` legge lo stato di inizio ciclo, ma un `LLD` emesso dopo che un `LST`
  è visibile legge il valore nuovo. Rimedio: legame `LLD → LST` per memoria (L14).
- [INFORMATIONAL] (confidence: 8/10) L12 — letture del valore vecchio di un registro prima del `next`: legame
  lettura → `next` (L14).

## 2. Code quality review
- [INFORMATIONAL] (confidence: 7/10) L13 — le costanti piegate devono usare `ops.py` (una sola semantica), non
  formule nuove: scritto nel piano.

## 3. Test review
```
CODE PATHS (proposti)
[+] compilatore/legalizza.py
  ├── L2-L10 ogni operazione × 16 larghezze      [GAP] contro ops.py, bordi e casuali, nel modello di riferimento
  ├── L7 spostamenti, s largo, s ≥ w, con segno   [GAP]
  ├── L11 memr/memw, fuori misura, ordine         [GAP] più cicli contro l'interprete
  ├── L12 registri, uscite = stato, next = stato  [GAP] catena, scambio, uscita registro
  └── L14 legami consegnati                       [GAP] l'ordinatore in fila li rispetta; guasto "next prima della lettura"
[+] compilatore/in_fila.py                         [GAP] usato solo dalle prove
COVERAGE: 0/6 (codice non ancora scritto) | GAPS: 6, tutti nel piano delle prove (§3 del piano)
```
Prova delle prove: guasti messi apposta (§3 del piano), ognuno deve far fallire una prova.

## 4. Performance review
- Il passo è lineare nelle operazioni; l'unica crescita è il numero di istruzioni (STIMATO 1,5-2,5 × le operazioni,
  §4 del piano): si MISURA sui due Rocket e si scrive in `fase2/risultati/`.

## Outside voice (revisore esterno di CLAUDE.md, giro 1)
Codex non installato: riserva nativa, agente `Plan` (timer di 5 minuti; il rapporto è arrivato prima). Ha ricevuto
solo il piano, i contratti, `ops.py` e la domanda. 9 rilievi, tutti con un controesempio:

| # | Voto | Rilievo | Azione |
|---|---|---|---|
| 1 | ALTO | `shrs` con il segno esteso accende bit sopra w (w = 17, x = 0x10000, s = 0: parola alta 0xFFFF invece di 1) | L1: maschera anche dopo `shrs` |
| 2 | ALTO | `LST` con A ≥ P: predicato 0 ma l'indirizzo è controllato dal modello e apre la finestra in volo (può cadere in un'altra memoria) | L11: indirizzo portato a 0 anche per `LST` |
| 3 | ALTO | uscita = parola di stato: le uscite si leggono a fine Vcycle, dopo il `next` | L12: copia prima del `next` |
| 4 | ALTO | `next` = parola di un altro stato: catene e scambi A ↔ B (ciclo di legami) | L12: copia prima delle scritture |
| 5 | MEDIO | memorie più grandi della memoria locale o base oltre 15 bit | L11-bis: errore |
| 6 | MEDIO | le prove non prendono 3 e 4 | §3: prove e guasti nuovi |
| 7 | BASSO | `const` va mascherata (v mod 2^w) | L2 |
| 8 | BASSO | `extract` sull'ultima parola: la parola sopra non c'è | L10: `SHR` |
| 9 | BASSO | `ule` scritto senza lo scambio degli argomenti | L8 riscritto |

Esito del giro 1: **NON PULITO** (4 ALTI). Le correzioni vanno a un revisore nuovo (giro 2).

## Revisore esterno, giro 2 (istanza nuova, solo i file e la domanda)
**PULITO**: 0 CRITICI, 0 ALTI, 1 MEDIO, 2 BASSI. Ha simulato la regola L7 parola per parola contro `ops.py`:
0 differenze su 153.000 casi (w da 1 a 256, s fino a 20 bit; MISURATO da lui, programma in `/tmp`).

| # | Voto | Rilievo | Azione |
|---|---|---|---|
| 1 | MEDIO | L14 non diceva che uscite e stato tengono il loro registro fino a fine Vcycle (riuso del registro di un'uscita: valore sbagliato) | L14: vincolo "vita dei registri" |
| 2 | BASSO | maschera `#w = 0` quando w è multiplo di 16 (errore dell'assemblatore) | L1: nessuna maschera |
| 3 | BASSO | "parole alte di s non 0" sbagliato per w > 65.536 | L7: "bit di s dalla posizione ⌈log2 w⌉ in su" |
| nota | — | il confronto A < P con P ridotto alla larghezza di A darebbe sempre 0 | L11: P su abbastanza parole |

Le correzioni (testo) vanno al revisore del passo dopo (codice della legalizzazione), che rilegge anche il piano.

## Decision ledger
Tutte: **deciso da Claude, da rivedere**; nessuna rientra nei casi 1-5.

| ID | Scelta | Opzioni | Scelta fatta | Motivo |
|---|---|---|---|---|
| DL1 | forma d'uscita | A) FNX-W con le istruzioni; B) IR astratta | A | un passo in meno, costi visibili subito |
| DL2 | divisione | A) errore in v1 con piano B scritto; B) divisione a passi subito | A | 0 divisioni nei chip (MISURATO); nessun risultato sbagliato in silenzio |
| DL3 | prova | A) esecuzione nel modello di riferimento; B) valutatore FNX-W a parte | A | una sola semantica delle istruzioni, già provata |
| DL4 | indirizzi fuori misura | A) portati a 0 con `MUX` (`LLD` e `LST`); B) memoria allargata | A | la memoria locale è il tetto; B non regge P × n = W |
| DL5 | riporto fra core | A) legame di riporto; B) `GETC` e somma in più | A | B costa circa 2 istruzioni per parola di ogni somma larga |

Approval readiness: PASS (decisioni automatiche autorizzate da CLAUDE.md, segnate da rivedere).

## NOT in scope
- Funzioni a 4 ingressi, divisione, ordine, registri, invii (passi 2-6 di T3).
- Divisione e resto (DL2, piano B scritto).

## What already exists
- `fase1/fnxir/` (lettore, `ops.py`, interprete), `fase2/motore/modello_rif.py` (esecutore delle prove).

## Failure modes
| Percorso | Guasto realistico | Coperto da | Visibile? |
|---|---|---|---|
| L1 | maschera dimenticata | errore "sopra la larghezza" del modello (D3) + confronto | sì |
| L4 | riporto perso fra core | legame L14; confronto a ogni ciclo (T5) | sì |
| L11 | lettura dopo la scrittura | legame L14; confronto | sì |
| L12 | uscita letta dopo il `next` | copia; prova "uscita = registro" | sì |
Nessun buco critico.

## Worktree parallelization strategy
Sequential implementation, no parallelization opportunity.

## Implementation Tasks
- [ ] **T1 (P1, human: ~2g / CC: ~3h)** — `compilatore/legalizza.py` — regole L1-L14
  - Files: `lab/rtl-fpga/fase2/compilatore/legalizza.py`. Verify: `python3 compilatore/test/test_legalizza.py`
- [ ] **T2 (P1, human: ~4h / CC: ~1h)** — `compilatore/in_fila.py` e prove con guasti
  - Files: `lab/rtl-fpga/fase2/compilatore/`. Verify: ogni guasto fa fallire una prova.
- [ ] **T3 (P2, CC: ~15 min)** — conteggio delle istruzioni sui due Rocket in `fase2/risultati/`.

## Completion summary
- Step 0: scope accepted as-is; Reality rows 7/7, 0 unverified
- Architecture Review: 3 issues; Code Quality: 1; Test Review: 6 gaps; Performance: 0
- Outside voice: Claude subagent (Plan, nativo), 9 rilievi (4 ALTI, 2 MEDI, 3 BASSI), tutti accettati
- Unresolved decisions: 0; Lake Score: 5/5
