# K1, piano: gstack `plan-eng-review`, giro 1 (23/12/2026)

Bersaglio: `docs/rtl-fpga/cocotb-k1/PIANO.md` (righe citate come r. N). gstack 1.113.3.0, sessione non interattiva.
**Esito: NON PULITO. 0 CRITICI, 1 ALTO, 3 MEDI, 4 BASSI.** Le correzioni sono di poche righe: l'idea del piano regge.
Scelte: "deciso da Claude, da rivedere".

## Cosa ha verificato / cosa NON ha verificato

- **Verificato con corse vere** (`/tmp/rev-k1-piano-gstack/`, guscio al commit 6db27969, cocotb 2.0.1, test scritti da me
  sopra `banco.py` di K0): Q1-Q8, Q10-Q12 danno quello che il piano si aspetta; Q9 no. In più: due test nello stesso
  processo, lettura subito dopo il fronte, un risveglio alla discesa, guscio sotto un modulo che lo contiene, onde.
- **NON verificato:** `rifai.sh` e il codice di K1 (non esistono ancora); il rilancio su un commit vero dopo G3 o G4.
- Codex non è installato: **la voce esterna della skill non è disponibile**; il revisore esterno lo lancia chi mi ha chiamato.
- Non fatto: telemetria, onboarding, registro di gstack, file separato con il piano di prova.

## Che cosa ho misurato

| Corsa | Esito |
| --- | --- |
| `porte`: chip, guscio, guscio 2 FPGA, guscio con variabile a 0, guscio dal Makefile | tutti i valori di r. 49-51; i 4 gusci 621.533 Vcycle |
| `avvio_alto` su chip e guscio | tutti i valori; guscio **621.534** Vcycle (c'è un fronte in più al tempo 0) |
| `FNXG_RITARDO` | "nessun trap in 1000000 cicli; accessi 326412, scritture 683, impronta 7b7be821e2cf026e" (come in K0) |
| `FNXG_ROTTO` | firmware uguale, `tutto` 5ecfc5aeca77d195, `altre` uguale |
| `dut.reg_pc` | chip: si legge; guscio: `AttributeError: picorv32 contains no child object named reg_pc` |
| `mem_la_read` in 2.000 cicli, senza programma | chip 2, guscio **0 in silenzio** |
| due test nello stesso processo | chip e guscio uguali; al secondo test `tutto` = d6e43b1c7b3555ed, 1.243.066 Vcycle |

## Rilievi

**A1. ALTO (fiducia 10/10). Q9 non può tornare: l'atteso è sbagliato.** r. 64: "il guscio si ferma con «l'uscita
mem_valid e' stata scritta da fuori»".
- Prova: `dut.mem_valid.value = 0` quando vale 1, scritto alla discesa, alla salita o 2 ns dopo la discesa, poi con
  `Immediate` e con `Force`, con la variabile a 1 e a 0: 10 corse sul chip e 10 sul guscio. Si legge sempre 1, anche subito
  dopo la scrittura, il test passa e il guscio non si ferma. Lo stesso con `mem_addr` ed `eoi`.
- Perché: con `picorv32` come modulo principale la scrittura non arriva al registro dentro il modulo. Chip e guscio fanno la
  stessa cosa, quindi **non è un difetto del guscio**. Ma r. 13 e r. 19-20 porterebbero a un "no" e a un rilievo falso a UVM.
- Rimedio, provato: un modulo piccolo che contiene `picorv32 u(...)`, e il test scrive `dut.u.mem_valid`. Il chip va avanti
  (legge 0), il guscio si ferma al fronte dopo con il messaggio atteso. Tenere anche il caso di oggi, con atteso "la
  scrittura non ha effetto, su chip e guscio".
- Attenzione: in quel caso `results.xml` dice solo "SimFailure Simulator shut down prematurely". Il messaggio del guscio sta
  nel log: la regola di r. 72-73 deve cercarlo lì, come fa K0 in P9.

**M1. MEDIO (10/10). Q5 passa anche se il guscio perde il primo fronte, che è proprio quello che vuole vedere.** r. 60:
"Un guscio può sbagliare proprio qui"; r. 69 pretende la riga dei Vcycle solo da "Q2-Q4 e Q6".
- Controesempio: copia del guscio che salta il fronte al tempo 0 (`if ($time != 0)`). `avvio_alto` passa con **tutti** i
  valori, `tutto` e `altre` compresi: in quel momento il chip è in reset e sulle porte non si vede niente.
- Cambia solo il conto: 621.533 Vcycle invece di 621.534. Il chip il fronte lo vede: al tempo 0 `cpu_state` è già 0x40.
- Rimedio: Q5 sul guscio pretende 621.534 Vcycle, e sul chip che la riga non ci sia.

**M2. MEDIO (9/10). Il rilancio può dare un falso errore su Q8.** r. 36: "i valori attesi sono del chip, quindi non cambiano".
- Non è vero per Q8: `5ecfc5aeca77d195` è del guscio rotto. Il bit si inverte nell'uscita a registro più larga
  (`guscio_comune.cpp`, blocco `FNXG_ROTTO`), e quale sia dipende dal convertitore.
- È già successo: `g1-g2/RISULTATI.md` r. 474-477. Con il convertitore di prima il bit cadeva in `trace_data`: `tutto`
  restava uguale e cambiava `altre` (ee8cbafef9e9b8f5). Q8 avrebbe detto "non torna" con un guscio giusto.
- Rimedio: Q8 pretende firmware uguale e **almeno una** fra `tutto` e `altre` diversa dal chip (come `prova_pico.sh`). Il
  valore fisso vale solo al commit 6db27969. Il resto del rilancio (cartella nuova, tutto da zero) è giusto sulla carta.

**M3. MEDIO (9/10). Manca il caso più normale: più test nello stesso file, uno dopo l'altro nella stessa simulazione.**
r. 72: "Un solo `testcase` non saltato". cocotb di serie li esegue in fila sullo stesso chip, senza ripartire da zero.
- Per il guscio è un caso diverso: il motore resta aperto con lo stato del test prima, il clock riparte, il reset torna a 0 a
  metà corsa. Nessuna di Q1-Q12 rimette il reset dopo la partenza.
- Oggi funziona (tabella sopra, anche con `Clock(...).start()`: 1.243.067 Vcycle). Va solo aggiunto.
- Rimedio: Q13, due test in fila su chip e guscio. Firmware giusto in tutti e due; `tutto` del secondo d6e43b1c7b3555ed,
  `altre` 232cf090af3908ad, 1.243.066 Vcycle. Per Q13 la regola diventa "esattamente i due nomi chiesti, in ordine".

**B1. BASSO (10/10). Q11 sul guscio non può fallire.** r. 66: "si registra che cosa si legge". Il valore ora si sa: 0 in
silenzio, dove il chip dà più di 0. Scriverlo come atteso: se cambia (per esempio dopo G3) il rilancio lo dice.

**B2. BASSO (10/10). Q3 non prova che nell'eseguibile ci sia il guscio a 2 FPGA.** r. 58: "scambi > 0 nel resoconto". Il
resoconto è un file della generazione, e le corse a 1 e 2 FPGA stampano le stesse righe: collegare per sbaglio la cartella
sbagliata passerebbe. Rimedio: l'eseguibile di Q3 contiene lo sha256 del `.fnxm` di `gen2` (provato con `strings`:
1972ca48... contro 924658ef...).

**B3. BASSO (9/10). `porte` prova un solo modo di leggere, e il conto dei Vcycle si fissa da solo.** r. 70: "si fissa alla
prima corsa". Così la prima corsa approva sé stessa: scrivere già 621.533. E K0 ha provato la lettura subito dopo
`RisingEdge` (la più comune) e quella alla discesa solo sul guscio a mano. Sul guscio generato le ho fatte: tutti i valori
giusti. Basta aggiungerle.

**B4. BASSO (9/10). Un limite misurato manca a r. 90-91: il reset va dato.** Con `resetn` a 1 dal tempo 0 il chip in Verilator
resta fermo (tutto 0 per 24 cicli) e il guscio parte (`mem_valid` a 1 dal ciclo dopo). Causa probabile, non dimostrata: i 26
`full_case` tenuti, che il guscio stesso segnala in testa. Un test normale dà il reset: basta scriverlo fra i limiti.

## Le quattro sezioni della skill

- **Portata:** 4 file, nessuna dipendenza nuova: accettata così com'è. Non è già stato fatto (`git grep cocotb` a 6db27969:
  nessun codice cocotb).
- **Architettura:** un problema, M2. `COMPILE_ARGS` invece di `EXTRA_ARGS` è giusto (Makefile di cocotb letto e provato).
- **Prove:** A1, M1, M3, B1-B4.
- **Codice e prestazioni:** nessun problema; `banco.py` si riusa così com'è. Ogni corsa intera è durata 57-155 s con altre accanto: i 5-7 minuti di r. 43 sono credibili.

```
test cocotb -> porte -> guscio -> motore
  ├── [★★★] valori a ogni ciclo, 1 e 2 FPGA, 2 modi di scrivere, Makefile   Q1-Q4, Q6
  ├── [★★ ] clock che parte da 1                                            Q5   (M1: manca il conto)
  ├── [★★★] guscio rotto preso, nome interno, test inesistente              Q7, Q8 (M2 nel rilancio), Q10, Q12
  ├── [GAP] scrittura su un'uscita                                          Q9   (A1: atteso sbagliato)
  ├── [GAP] secondo test nella stessa simulazione                           M3
  └── [★  ] mem_la_*                                                        Q11  (B1: senza atteso)
```

**Guasti silenziosi:** il primo fronte perso (M1) e `mem_la_*` a 0 (B1, dichiarato). **Fuori da K1:** `mem_la_*` giuste e
attese di fronte (G3, K2); segnali interni (G5); chip senza reset. Il lavoro è in fila, niente da dividere.

## Cose da fare

- [ ] T1: Q9 con il modulo che contiene il chip, messaggio cercato nel log (A1).
- [ ] T2: Q5 vuole 621.534 Vcycle (M1); Q8 "almeno una impronta diversa" (M2); Q13 due test in fila (M3).
- [ ] T3: atteso di Q11, sha di `gen2` in Q3, 621.533 scritto subito, letture `subito` e `discesa` (B1-B3); il limite sul reset (B4).

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 1 | ISSUES OPEN (non registrata) | 8: 1 alto, 3 medi, 4 bassi; 0 critical gaps |
| Outside Review | Codex | Independent 2nd opinion | 0 | unavailable | – |

- **OUTSIDE COVERAGE:** Codex non disponibile. **VERDICT:** NOT CLEARED, eng review required: correggere A1 e M1-M3, poi giro 2.

NO UNRESOLVED DECISIONS
