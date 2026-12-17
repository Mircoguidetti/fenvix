# plan-eng-review: PIANO-GEMMINI.md (17/12/2026)

Obiettivo della revisione: `docs/rtl-fpga/gemmini/PIANO-GEMMINI.md` (nominato da chi ha chiesto, niente domanda di
scelta). Skill gstack `plan-eng-review`, eseguita senza domande a Mirko: ai punti di decisione ho scelto la
raccomandazione, segnata "deciso da Claude, da rivedere" (regola di CLAUDE.md, passo già autorizzato da Mirko il
17/12 alle 12:39 UTC; nessuna scelta rientra nei casi 1-5 di "Autorizzazione").

## Step 0: Scope Challenge

- Cosa c'è già: il banco di Rocket (`fase1/prova_rocket.py`: firtool, convertitore, interprete, due Verilator, confronto
  ciclo per ciclo, controllo in MMIO, elenco dei nomi mai stretti), il modulo principale `FnxRocketTop`, la ROM di
  prova, `due_rocket.misura` per il compilatore. Il piano li usa tutti da fuori.
- Modifiche minime: file nuovi solo nella cartella `lab/rtl-fpga/gemmini/` (2 file Scala, 3 Python, 1 test, 1 script
  di installazione, il programma C) e `docs/rtl-fpga/gemmini/`. Nessuna classe o servizio nuovo nel motore.
- Complessità: circa 9-10 file nuovi, nessuna classe nuova nel motore. Sopra la soglia di 8 file della skill, ma tutti
  piccoli e in una cartella: struttura confermata così com'è (deciso da Claude, da rivedere). Una disposizione più
  piccola (tutto in un solo file Python) mescolerebbe il formato del FIRRTL, l'MLIR e il banco, che hanno ingressi e
  test diversi.
- Ricerca: il comportamento di `hw.array_concat` verificato con CIRCT stesso (sotto), non sul web.
- TODOS.md: non c'è nel repo.
- Esito: scope accettato così com'è.

Righe di realtà:
- REALITY: premise-table pass — 7 premesse del piano, tutte con prova (corse del 17/12 in `/tmp/gp/l/risultato.txt`,
  log di elaborazione, compilazione scalac senza errori); unverified=0 sulle premesse, i "NON verificato" sono scritti.
- REALITY: already-done pass — `git log origin/claude/agenti --grep=gemmini -i`: nessun commit.
- REALITY: surface-check pass — opzioni di `prova_rocket.py` lette nel codice (`--controllo`, `--mai-stretti-permessi`,
  `--cicli`, `--lavoro`, `prova_rocket.py:92-106`).
- REALITY: binding-decisions pass — decisioni di Mirko del 17/12 (knock-out in riserva, Gemmini prima) e regole del
  coordinatore (solo la cartella, git pull) rispettate dal piano.
- REALITY: numbers finding→corretto — le stime avevano il motivo ma non il tetto dei cicli del confronto lungo:
  aggiunto (sotto 15.000 cicli, circa 2,5 ore di macchina, da 3,3 cicli/s MISURATO).
- REALITY: deferred-asks pass — il coordinatore chiede: passaggio con risultato uguale a Verilator (L2-L5), quali idee
  rimisurare (L7), stima per lavori (tabella), piano B (sezione), 0 €, cartella propria, git pull, gstack: tutti nel piano.
- REALITY: pr-count n/a come numero di PR (nessuna PR, solo push sul ramo) — 0 PR.

## 1. Architecture review

- [INFORMATIONAL] (confidence: 9/10) `fase1/prova_rocket.py:146-152` — "atteso = controllo_atteso() ^ (controllo_fpu()
  if a.fpu else 0)": il controllo del banco è fisso sul programma di Rocket. Il piano non diceva come controllare il
  programma di Gemmini. Rimedio: `prova_gemmini.py` sostituisce `controllo_atteso` da fuori con il calcolo Python di
  Gemmini (come fa già con `mlir_da_firrtl`). Accettato (deciso da Claude, da rivedere).
- [INFORMATIONAL] (confidence: 9/10) `fase1/prova_rocket.py:139` — "banco = BancoReset(a.reset, a.cicli // 2)": il
  reset torna alto a metà prova, quindi il programma gira due volte e deve finire in meno di metà dei cicli.
  Rimedio: regola su `--cicli` scritta nel piano. Accettato (deciso da Claude, da rivedere).
- [INFORMATIONAL] (confidence: 6/10, da verificare) — Gemmini traduce gli indirizzi con il suo TLB; in modalità M si
  aspetta indirizzi fisici, ma non l'ho provato. Rimedio: guardarlo in L3 con Verilator da solo, piano B scritto.
  Accettato (deciso da Claude, da rivedere).
- Il passo nostro davanti al convertitore funziona davvero da fuori: `prova_rocket.py:121` chiama
  `converti.mlir_da_firrtl` al momento della corsa, e la prova del 17/12 ha stampato "array_concat riscritti: 1".
- Due forme (design-twice): non serve, il piano non crea un modulo o un confine nuovo del motore; i passi nostri sono
  funzioni pure sul testo (FIRRTL, annotazioni, MLIR).
- Guasto realistico per il passo nuovo: una riscrittura sbagliata di `array_concat` darebbe un circuito diverso solo
  dal nostro lato; il confronto ciclo per ciclo con Verilator (che legge il Verilog di firtool, senza il passo) lo
  trova. In più il test contro `circt-opt --canonicalize`.

Disposizioni: 3 accettate.

## 2. Code quality review

- [INFORMATIONAL] (confidence: 8/10) `lab/rtl-fpga/gemmini/togli_plusarg.py` e `prepara_fir.py` (prove rapide) —
  due file per un passo solo; `prepara_fir.py` importa `sostituisci`. Va bene (una funzione per formato), ma lo
  script di installazione deve chiamare solo `prepara_fir.py`. Accettato (deciso da Claude, da rivedere).
- Gestione degli errori: i passi si fermano su forme non attese (`SystemExit`, `ErroreConcat`): giusto per un banco
  di prova.
- Nessun codice condiviso nuovo con fase 1: si importa, non si copia.

Disposizioni: 1 accettata.

## 3. Test review

Framework: test in Python semplici (`test_*.py` che stampano "tutto giusto"), come `test_risveglio.py`.

```
CODE PATHS                                         FLUSSI
[+] prepara_fir.py / togli_plusarg.py              [+] FIRRTL di Gemmini -> FNX e Verilator
  ├── plusarg -> modulo con DEFAULT   [GAP]          ├── [★★ PROVATO a mano] Gemmini fermo, 3.000 cicli uguali
  ├── forma non attesa -> fermata     [GAP]          ├── [GAP] Gemmini che lavora fino alla fine (L4)
  └── filtro annotazioni              [GAP]          └── [GAP] Gemmini di serie (L5)
[+] array_concat.py
  ├── create + create, ordine         [GAP] (contro circt-opt)
  ├── aggregate_constant true/false   [GAP] (contro circt-opt)
  └── operando di forma non attesa    [GAP]
[+] prova_gemmini.py
  └── controllo sostituito            [GAP] (provato dalla corsa L4 stessa: segno e valore)
COVERAGE: 1/9 (solo la prova a mano)
```

Test proposti (accettati, deciso da Claude, da rivedere), in `lab/rtl-fpga/gemmini/test_gemmini.py`:
- plusarg: Value: protects=plusarg diventa costante DEFAULT con la larghezza giusta; fails_when=larghezza o valore
  sbagliati; why_new=nessun test; seam=none; no_claim=altri moduli esterni.
- array_concat contro circt-opt: Value: protects=ordine degli elementi; fails_when=ordine invertito; why_new=nel
  circuito vero la costante è tutta false e non lo vedrebbe; seam=none; no_claim=forme di array diverse.
- fermate: Value: protects=nessuna conversione silenziosa sbagliata; fails_when=una forma nuova passa senza errore;
  why_new=nessun test; seam=none; no_claim=none beyond protects.
- La corsa L4 con `--controllo` e `--mai-stretti-permessi` è il test di fine (programma giusto e interprete uguale a
  Verilator).

## 4. Performance review

- [INFORMATIONAL] (confidence: 9/10) `/tmp/gp/l/risultato.txt` — "3.31 cicli/s per i tre simulatori insieme" con
  83.694 operazioni: un programma lungo costa ore. Rimedio: tetto di circa 15.000 cicli per il confronto lungo, il
  resto solo con Verilator. Accettato (deciso da Claude, da rivedere).
- Memoria: picco non misurato nella prova (la macchina ha 15 GB; Rocket a 64 core, 1,5 milioni di operazioni, ci
  stava). Gemmini di serie va misurato in L5.

Disposizioni: 1 accettata.

## NOT in scope

Knock-out fine (in riserva per decisione di Mirko); altre idee; Gemmini con l'host vero (Linux, ONNX): troppo lungo
per l'interprete; FireSim.

## What already exists

`prova_rocket.py`, `FnxRocketTop`, `due_rocket.misura`, `installa-rocket.sh` (modello per `installa-gemmini.sh`).

## Failure modes

- Programma che non finisce (Gemmini bloccato): Verilator da solo in L3 lo mostra; il banco non ha un tetto proprio,
  ma `--cicli` lo è. Non silenzioso: il controllo di fine fallisce.
- Riscrittura MLIR sbagliata: trovata dal confronto con Verilator. Nessun guasto silenzioso senza test.

## Worktree

Lavoro in sequenza, nessuna parallelizzazione.

## Implementation Tasks

- [ ] T1 (P1) — gemmini — test_gemmini.py (plusarg, annotazioni, array_concat contro circt-opt, fermate)
- [ ] T2 (P1) — gemmini — prova_gemmini.py: controllo atteso da Python di Gemmini, regola sui cicli
- [ ] T3 (P1) — gemmini — file dei nomi mai stretti permessi, con motivo per nome

## Outside voice

Codex non è installato: revisore esterno = un'altra istanza di Claude (agente Plan, sola lettura), con il piano, i
file e la domanda, senza le mie conclusioni. Giro 1: PULITO (0 CRITICI, 0 ALTI, 3 MEDI, 1 BASSO), tutti provati:
- MEDIO: il rischio di L3 era sul meccanismo sbagliato. Il guaio vero è la PMP spenta con il TLB di Gemmini in modo U
  (`DMA.scala:234`, `PMP.scala:156`), che alza l'interruzione di RoCC e rende il `wfi` finale dipendente da X.
  Corretto: PMP aperta all'avvio, `mie` azzerato, controllo in L3.
- MEDIO: L6 confrontava basi diverse (bus a 128 bit solo con Gemmini). Corretto: Rocket grande con bus a 128 bit e
  conteggio sotto `gemmini/`.
- MEDIO: la soglia sui nomi di Gemmini non era misurabile (3.084 nomi di reservation station, 413 di unità non
  usate). Corretto: soglia per unità usate più gruppi dichiarati con motivo, occupazione misurata.
- BASSO: `gemmini.h` non si compila senza libc e manca `xcustom.h`; i due file `Custom*Configs` vanno esclusi.
  Corretto nel testo di L1, L2 e del piano B.
Rilettura delle correzioni (revisore nuovo, agente Plan): PULITO (0 CRITICI, 0 ALTI, 0 MEDI, 3 BASSI). Confermato con
il codice che la PMP aperta (`pmpaddr0` tutti 1, `pmpcfg0` = 0x1F) copre tutta la memoria anche in modo U e che `mie`
= 0 basta per il `wfi`. BASSI corretti nel testo: i due `Custom*Configs` sono commentati (nessuna esclusione serve);
`gemmini.h` dà solo funct e campi, non l'opcode; `io_prv` è U salvo nel ciclo di risposta del PTW. Aggiunti i nomi
`gemmini/mod`, `gemmini/mod_1` e i 32 di `gemmini/tlb`. Esito finale: 2 giri, PULITO.

## Completion summary

- Step 0: scope accettato così com'è
- Righe di realtà: 7/7, 0 premesse non verificate
- Architecture: 3 rilievi; Code quality: 1; Test: diagramma, 8 vuoti; Performance: 1
- NOT in scope e What already exists: scritti
- TODOS.md: nessuno
- Failure modes: 0 vuoti critici
- Decisioni non risolte: 0 (tutte "decise da Claude, da rivedere")
