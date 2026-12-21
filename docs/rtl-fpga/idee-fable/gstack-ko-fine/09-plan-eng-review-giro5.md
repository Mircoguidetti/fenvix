# Revisione gstack `plan-eng-review` del piano del knock-out fine, giro 5 (21/12/2026)

Bersaglio (scelto dalla sessione che mi ha lanciato, non chiesto): `docs/rtl-fpga/idee-fable/PIANO-KO-FINE.md`
(170 righe), dopo le correzioni dei giri 1-4 (rapporti `01`-`08` in questa cartella).
Skill: gstack `plan-eng-review`, repo garrytan/gstack commit a7273c0, copia in `/home/claude/gstack/src/plan-eng-review/`
(`SKILL.md`, `sections/checklist.md`, indice e sezioni 1-4 di `sections/review-sections.md`), seguita a mano.
Nessun file del repo modificato tranne questo rapporto. Nessuna misura sul chip (i `.fnx` non ci sono): lettura del
codice, dei sorgenti dei carichi e di Rocket, conti sui JSON salvati e tre piccole prove Python fuori dal repo
(`/tmp/kofine5/b1_giro5.py`, `/tmp/kofine5/loo.py`, `/tmp/kofine5/bench.py`, lanciate con `python3 -I`; la prima usa
`knockout.py` così com'è).

## Come è stata eseguita la skill (e cosa è stato saltato)

- Scope gate: eccezione 2 (bersaglio nominato con il percorso).
- Script `bin` di gstack non installati: saltati `gstack-skill-load`, `gstack-slug`, `gstack-brain-cache`,
  `gstack-design-doc-find`, `gstack-plan-reality`, learnings, Review Log, telemetria. Righe REALITY scritte a mano.
- Voce esterna (Outside Voice): non disponibile in questo processo; il revisore esterno va lanciato dalla sessione madre.
- Ricerca web: non usata (tutto è codice del repo e sorgenti di Rocket in `/home/claude/strumenti/src-rocket`).
- Domande: questo processo non può chiedere. Ogni scelta è **deciso da Claude, da rivedere**.

## Step 0: Scope Challenge

Lavoro nuovo: `ko_fine.py`, il suo test, `ko_fine_conto.sh` (3 file, 0 classi): sotto la soglia, scope accettato.

- REALITY: already-done pass nessun `ko_fine*` in `lab/rtl-fpga/idee-fable/` PIANO-KO-FINE.md:14-15
- REALITY: surface-check pass `knockout.py`, `risveglio.py`, `due_rocket.py`, `base_stesso_compilatore.py` ci sono e sono uguali nel commit `559e3dca` (`git diff --stat 559e3dca HEAD` vuoto): la copia a parte del passo 1 funziona PIANO-KO-FINE.md:36-40
- REALITY: numbers pass 12 x 49 = 588 compilazioni (M1 9-32: 24 k; M2 16-40: 25 k), 4-11,5 s l'una (`risveglio-base.json`: min 3,7, max 11,5, media 7,3 s su 124) PIANO-KO-FINE.md:72, 116
- REALITY: binding-decisions pass D2 con data e ora PIANO-KO-FINE.md:3-4
- REALITY: premise finding la scelta "provato" è fatta a istanza, la condizione di VIVA a segnale (R1) PIANO-KO-FINE.md:84-85, 95-97, 130-133

## Controllo delle correzioni del giro 4

| rilievo giro 4 | dove nel piano | esito |
| --- | --- | --- |
| 07-R1 ALTO: B1 "su tutto il chip" rimandava all'host logica fuori da S' | r. 126-130 | corretto nel senso; la regola però si può eseguire in due modi e quello letterale si ferma con errore sull'esempio del giro 4 (R2) |
| 07-R2 / 08-1 MEDIO: B1 senza "provato/tutto", fuori dai passi 4-5 | r. 67, 72, 130-133 | corretto nel testo; la divisione "provato" a istanza non basta: R1 |
| 07-R3 / 08-4 BASSO: "contro S'" in due letture | r. 94-95 | corretto ("contro l'intero") |
| 07-R4 BASSO: "circa 300 compilazioni" | r. 72, 116 | corretto (588) |
| 08-2 BASSO: controllo fermato dalle `const` | r. 62-64 | corretto |
| 08-3 BASSO: tempi | r. 116-119 | corretto: 132 confronti x 100-110 s / 4 = 55-60 min; 588 x 7,3 s / 4 = circa 18 min |

Ricontrollati anche i rilievi dei giri 1-3 che restano nel testo: `memr` mai a costante (r. 45-47), `memr` al posto
della memoria fra gli ingressi (r. 57-58), lascia-uno-fuori istanza per istanza (r. 83), F-provato e F-tutto nei passi
4-5 (r. 67, 72), conti senza `const` (r. 88-90), 11 carichi (r. 81): giusti. Numeri di r. 12-13 uguali a
`risveglio-base.json` (`soglia_1_15`: 41.323, obiettivo 39.360, tetto 3.245; 1,0954 con C = 266).

## Sezione 1: Architettura

### R1 — MEDIO — La scelta "provato" è a istanza, ma la condizione di VIVA è "zero rotture" a segnale: con questi carichi né F-provato né B1-provato possono uscire VIVA, e per F-provato ≥ 1,15 con rotture il verdetto non è scritto

PIANO-KO-FINE.md:95-97: "≥ 1,15 VIVA ... solo se il lascia-uno-fuori ha zero rotture nelle 11 istanze di F-provato
(il metodo a istanza ne ha zero per costruzione: ognuna è svegliata da almeno 2 carichi)". R. 130-133: B1-provato
"senza costanti nelle 5 istanze di W svegliate da un solo carico", VIVA "solo con zero rotture ... nelle istanze dove
mette costanti, se no tetto".

1. **La parentesi vale a istanza, non a segnale.** Un'istanza svegliata da 2 carichi può avere un segnale mosso solo
   dal primo e un altro solo dal secondo. Prova `/tmp/kofine5/loo.py` (lascia-uno-fuori come r. 80-83):
   ```
   istanza P svegliata da ['C2', 'C3']
   rotture a istanza: []
   rotture a segnale: [('C2', 'P/s1'), ('C3', 'P/s2')]
   ```
2. **Nel Rocket ci sono segnali così, per come sono fatti i carichi** (sorgenti letti; non misurato: i `.fnx` non ci
   sono). C1-C5 sono scritti apposta per fare ognuno una cosa che gli altri non fanno (`PIANO-RISVEGLIO.md` r. 45-53).
   - F-provato, istanza `dcache/tlb_pmp` (svegliata da tutti e 9 i C): `PMP.scala` r. 164
     `val ignore = default && !pmp.cfg.l` è calcolato dentro `PMPChecker`. Il bit L della regione 0 è 1 solo in C4
     (`casi/risveglio/main.c` r. 85: `pmpcfg0 = 0x9d`, "L, NAPOT, R, X"); C3 scrive `0x1f`, senza L
     (`start.S` r. 88); gli altri non toccano `pmpcfg0`. Quindi `!cfg.l` vale 1 in A, B, C0-C3, C5-C8 e diventa 0 in
     C4 dopo il ciclo della scrittura (dopo il salto in RAM, ben oltre K_S = 89): rottura di C4. Lo stesso per
     `default = io.prv > PRV.S` (r. 156): vale 0 solo in C3, l'unico carico in modo S. `RISULTATI-RISVEGLIO.md`
     r. 56 lo dice a istanza: "C4 non sveglia niente di nuovo: le porte del PMP della dcache sono già sveglie dal
     salto in RAM", cioè proprio il caso che il conto a istanza nasconde.
   - B1-provato mette costanti anche fuori da W. `test3-knockout.json` `A_su_B_sveglie` (MISURATO): `fpuOpt/divSqrt`,
     `divSqrt_1`, `sfma`, `ifpu`, `fpiu`, `dfma`, `fp_decoder` sono spente in A e si svegliano in B. B fa
     `xd / ...`, `__builtin_sqrt`, `yf / ...`, `__builtin_sqrtf` (`fase1/rocket/prova/main.c` r. 51-55); nessun
     carico C fa divisioni o radici in virgola mobile (`grep` su `casi/risveglio/main.c` e `start.S`: solo C1, con
     `fmul.d`, `fadd.d`, `fcvt`). In `FPU.scala` r. 1015-1029 `divSqrt` si muove solo con
     `divSqrt_inValid = mem_reg_valid && (mem_ctrl.div || mem_ctrl.sqrt) && ...`. Quindi i registri di `divSqrt` e
     `divSqrt_1` sono fermi in A e C0-C8 e cambiano solo in B: lasciando fuori B si imparano costanti e B le rompe.
   Conclusione: con la regola scritta il verdetto possibile è solo "tetto", per F-provato come per B1-provato, prima
   ancora della misura. Non è un numero sbagliato (la regola è prudente), ma la corsa da 5-5,5 h non può rispondere
   "VIVA" alla domanda del piano. È lo stesso difetto che il giro 4 ha trovato per B1 (07-R2, 08-1), corretto solo a
   istanza.
3. **Caso non scritto.** Per F-provato ≥ 1,15 con rotture > 0 il piano non dice il verdetto (r. 95-101 coprono VIVA,
   "F-tutto sì e F-provato no", 1,06-1,15 e < 1,06). Per B1 c'è ("se no tetto", r. 133); per F-provato no. Una regola
   scritta prima della misura deve coprire ogni esito.

Correzione (deciso da Claude, da rivedere):
- Scrivere il caso mancante: "F-provato ≥ 1,15 con rotture: tetto, da provare con carichi nuovi", come per B1.
- Nell'"Attesa scritta prima della misura" aggiungere (STIMATO, dai sorgenti): rotture attese in `tlb_pmp` da C3 e C4
  (F-provato e B1-provato) e in `divSqrt`/`divSqrt_1` da B (B1-provato), perché C1-C5 sono fatti apposta per essere
  unici; quindi con questi 11 carichi VIVA è improbabile per costruzione.
- Nel lascia-uno-fuori scrivere per ogni rottura il segnale, l'istanza e il carico che la causa, e quante costanti di
  F-provato (quelle imparate da A, B, C0-C7) sono davvero toccate. Così, se esce "tetto", il passo dopo è mirato:
  carichi nuovi tenuti fuori, scritti prima e non usati per imparare, per le funzioni che rompono (0 €), oppure il
  conto con il ritorno all'intero (`guadagno_ritorno`, già in `risveglio.py`) per i carichi che rompono. Non si
  cambia la soglia 1,15 e non si chiude niente.

## Sezione 2: Qualità del codice e casi limite

### R2 — BASSO — La regola di B1 eseguita alla lettera si ferma con errore proprio sull'esempio del giro 4

PIANO-KO-FINE.md:127-129: "Logica tolta in B1 = quella di S' e W più solo quello che muore per le costanti di B1
rispetto a S'; ... gli ingressi per l'host seguono la stessa regola di `ingressi_di` ... e si ripete". Il piano non
dice da quali radici parte la variante B1. Se parte senza radici in più (come S' nel passo 3), un'operazione fuori da
S' letta solo da S' (l'`add` %3 dell'esempio del giro 4) è viva in S' (lì è un ingresso per l'host) e morta in B1,
quindi entra nella logica tolta. Non diventa mai un ingresso, perché è già "tolta". Il controllo "nel cono di una
costante" la trova e si ferma con errore. Prova `/tmp/kofine5/b1_giro5.py` (`knockout.py` così com'è):

```
S': ingressi [3] vivi [1, 2, 3, 5, 6]
B1, lettera (B1 costruito da zero): tolta [3, 4, 5] ingressi [1, 2] op tolte fuori [3] -> controllo: ERRORE su [3] | 3 sul chip: False
B1, B1 costruito con gli ingressi di S' come radici: tolta [4, 5] ingressi [3] op tolte fuori [] -> controllo: ok | 3 sul chip: True
```

Nel Rocket S ha 319 valori di ingresso per l'host (`test3-knockout.json` `A_misura.ingressi_host_valori`). Quelli
che sono operazioni lette solo da S' fermerebbero B1 allo stesso modo. Il numero non esce sbagliato: la corsa si
ferma. Correzione: "la variante B1 si costruisce con gli ingressi di S' (regola nuova) già fra le radici, poi si
ripete come al passo 3"; nel test piccolo l'esempio sopra deve dare `ok` con %3 sul chip.

### R3 — BASSO — La traccia del passo 2 copre solo W, ma B1 e il suo lascia-uno-fuori servono su tutto il chip fuori da S'

PIANO-KO-FINE.md:42 "tutti i valori nati in W"; r. 126 B1 "stessa traccia"; r. 80 lascia-uno-fuori "dalle tracce
salvate, senza nuove corse". Per B1 serve la traccia di tutti i valori fuori da S' (circa 25.000-32.565 operazioni e
1.917 registri nell'intero, `test3-knockout.json` `riferimento`), non solo di W (circa 7% delle istruzioni:
3.245 / 45.501). Il tempo: solo il conto dei cambi in `knockout.traccia` (r. 94-110), senza l'interprete, costa
0,34 ms a ciclo con 2.500 segnali e 6,97 ms con 27.000 (`/tmp/kofine5/bench.py`). C7 ha 205.209 cicli
(`risveglio.json`): circa 24 min solo per questo, più la corsa (267 s). Sta ancora nella stima se i carichi lunghi
vanno in processi separati (r. 135), ma il passo 2 va scritto per tutto il chip fuori da S'. Correzione: "passo 2:
valori nati fuori da S' (banco e `memr` esclusi); W è un sottoinsieme", e nella stima "tracce di tutto il chip,
C7 circa 30 min da solo (STIMATO)".

### R4 — BASSO — Un k migliore sul bordo basso non si vede

PIANO-KO-FINE.md:72: M1 a k = 9-32. In `risveglio-base.json` S sta già a k = 10 (38.084 istruzioni), S' a k = 11,
e a k = 10 S' supera 4.096 parole per poco (4.248 al massimo). B1 può togliere più di S; se una variante sta a k = 9
non si sa se starebbe a k = 8 (266 // 8 = 33 copie contro 29). Il guadagno uscirebbe più basso del vero, solo per
B1-tutto e B1-provato. Correzione: "se il k migliore di una variante è il più basso provato, si prova anche k - 1
finché non sta più".

### R5 — BASSO — Il file nuovo `ko_fine_conto.sh` non è nell'elenco dei file nuovi

PIANO-KO-FINE.md:5-7 "codice nuovo solo in `lab/rtl-fpga/idee-fable/ko_fine.py` (e il suo test)" contro r. 87
(`ko_fine_conto.sh`). Correzione: aggiungerlo a r. 6.

## Sezione 3: Test

```
codice nuovo                prova nel piano                         manca
regola degli ingressi S'/F  controllo r. 61-64 (zona S'+W)          -
regola di B1                controllo r. 127-129                    radici di partenza + esempio del giro 4 (R2)
pulizia F2                  confronta da 0 di intero-F2 (r. 69)     -
F-provato / B1-provato      confronta + LOO per istanza             caso "≥ 1,15 con rotture", rotture per segnale (R1)
traccia per B1              nessuna (passo 2 solo W)                 traccia fuori da S' (R3)
secondo conto               awk e ko_fine senza const                -
```

## Sezione 4: Prestazioni

R3 (traccia di tutto il chip) e R4 (k sul bordo). Il resto della stima torna (tabella sopra).

## Cose controllate e giuste (senza rilievo)

- Con la regola corretta di B1, un'operazione Y fuori da S' e W che serve solo alla costante C di B1 e a S' finisce
  giustamente sull'host (i suoi due lettori sono sull'host) e sta nel cono di C: il controllo passa.
- Il ripetere "ingressi -> radici" del passo 3 si ferma: le radici nuove sono già vive, quindi al giro dopo l'insieme
  vivo non cresce più.
- `memr` come radice tiene vivi la memoria e l'indirizzo (`fnx.py` r. 95-101: `memr` ha come argomenti memoria e
  indirizzo): giusto, solo meno logica tolta.
- `confronta` con K = 0 (intero-F2 da 0) funziona: il primo ciclo non gira, lo stato si copia dall'inizio.
- F-provato: le 11 istanze sono svegliate da 2-9 carichi (`risveglio.json`), quindi la parentesi di r. 96-97 è vera
  a istanza (il problema è solo che la condizione è a segnale, R1).

## NOT in scope

Costo dei controlli sull'host; FPGA vera; suite ISA RISC-V; carichi nuovi; memoria dei 4 processi con 12 varianti
(non verificata: i `.fnx` non ci sono).

## Failure modes

| percorso | guasto | coperto? | si vede? |
| --- | --- | --- | --- |
| verdetto F-provato / B1-provato | sempre "tetto" per segnali mossi da un solo carico (R1) | no | sì, a corsa finita |
| verdetto F-provato | ≥ 1,15 con rotture senza regola (R1) | no | sì |
| B1 | regola alla lettera: errore e corsa ferma (R2) | sì (errore) | sì |
| B1 | traccia mancante fuori da W (R3) | no | sì, al passo 3 |
| compilazione | k migliore sotto 9 non provato (R4) | no | no |

## Decisioni non risolte (tutte "deciso da Claude, da rivedere")

- R1: scrivere il caso "F-provato ≥ 1,15 con rotture = tetto"; attesa scritta prima (rotture da C3, C4, B); rotture
  per segnale e per carico; strada dopo: carichi nuovi tenuti fuori o conto con il ritorno all'intero.
- R2: B1 costruito partendo dagli ingressi di S' come radici; esempio del giro 4 nel test piccolo.
- R3: traccia del passo 2 su tutto il chip fuori da S'; stima del tempo.
- R4: k - 1 se il migliore è sul bordo.
- R5: `ko_fine_conto.sh` fra i file nuovi.

## Riassunto

- Correzioni del giro 4: giuste nel testo (zona di B1, B1 nei passi 4-5, "contro l'intero", `const`, tempi).
- Nuovo: la scelta "provato" è a istanza e la condizione di VIVA è a segnale; con carichi fatti apposta per essere
  unici, VIVA non è raggiungibile (MEDIO, la regola è prudente: il numero non esce gonfiato).
- Esito: **PULITO** (0 CRITICI, 0 ALTI; 1 MEDIO, 4 BASSI).

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 0 | — | — |
| Outside Review | non disponibile | Independent 2nd opinion | 0 | unavailable | — |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 5 (not persisted: niente Review Log) | CLEAR (0 critical/high) | 5 issues (1 medium, 4 low) |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | — | — |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | — | — |

- **OUTSIDE COVERAGE:** nessun fornitore esterno in questo processo; il revisore esterno va lanciato dalla sessione madre.
- **VERDICT:** Eng review senza CRITICI né ALTI; il MEDIO R1 conviene correggerlo prima della corsa.
