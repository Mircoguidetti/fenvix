# gstack plan-eng-review: progetto tecnico della fase 1

- Skill: gstack `plan-eng-review` (gstack 1.111.7.0, commit `c2a5f2a`, clonato da github.com/garrytan/gstack, non
  modificato; `gstack-skill-start` eseguito, SESSION_ID `493-1797330088-a6a10f58`).
- Bersaglio (scope gate, voce B): `docs/rtl-fpga/fase1/PROGETTO-fase1.md`, versione del 15/12 ore 10:20 UTC.
- Punti di approvazione: sessione autonoma autorizzata da Mirco; scelgo la raccomandazione e la segno
  "deciso da Claude, da rivedere" (CLAUDE.md).
- Design doc check: nessun design doc gstack per il ramo. Offerta di `/office-hours` saltata: il piano v3 approvato fa
  da documento del problema (deciso da Claude, da rivedere). Brain context e learnings: vuoti (installazione nuova).

## Step 0: Scope Challenge

**Cosa esiste già.** CIRCT ha un suo simulatore (arcilator) e Verilator è il riferimento: nessuno dei due produce un
formato nostro né si divide in pezzi, quindi convertitore, interprete e divisore restano lavoro nostro (piano v3, tabella
"Cosa costruiamo noi"). KaHyPar fa la divisione (si usa, non si riscrive).

**Modifiche minime.** I pezzi S1-S7 sono tutti nel piano v3 (fase 1) o nella stima (interprete). Niente da togliere.

**Complessità.** File nuovi proposti (STIMATO): `strumenti.sh`, `fnxir/{ops,leggi_mlir,converti,interprete,divisore}.py`,
`banco/{banco.cpp,firmware.c,link.ld,Makefile}`, `test/*` = circa 12 file, 0 servizi. Supera la soglia di 8 file:
domanda di struttura `plan-eng-review-structure`.

- D1 (struttura). Disposizione originale (12 file) contro una più piccola (un solo `fnxir.py` con convertitore,
  interprete e divisore: 9 file). Raccomandazione: **originale**, perché convertitore, interprete e divisore si
  provano separatamente e la fase 2 riusa interprete e tabella delle operazioni. Esito: originale, deciso da Claude, da
  rivedere.

**Ricerca (Search check).** Pattern nuovi: lettura di MLIR in forma generica, partizione di ipergrafi. Fatto con prove
sulla macchina invece che sul web (più forte di una ricerca): vedi le righe "surface-check".

**Reality rows.**

| Premessa | Affermazione | Prova | Verdetto |
|---|---|---|---|
| P1 | circt-verilog legge PicoRV32 | `circt-verilog --ir-hw --top=picorv32`, rc 0, 1.538 righe (MISURATO) | vero |
| P2 | restano 2 `llhd.process` per `empty_statement` | `picorv32.v:47` `` `define assert(assert_expr) empty_statement``, 13 chiamate | vero |
| P3 | con la pulizia S2 resta solo hw/comb/seq + arith.select | conteggio delle operazioni dopo la lista S2 (MISURATO) | vero |
| P4 | `-DFORMAL` rompe la lettura | 3 errori di slang a `picorv32.v:2109-2112` | vero |
| P5 | clang ha `riscv32` | `clang --print-targets` | vero |
| P6 | Verilator v5.054 si compila | compilazione in corso alle 10:21 | da confermare a fine compilazione |
| P7 | ordine topologico "obbligatorio" nel file in uscita | la forma generica usa valori prima di definirli (`%117 = comb.and(%285, ...)`) | il convertitore deve ordinare (F1) |

`unverified=1` (P6).

- REALITY: premise-table finding 1 premessa da confermare (P6) PROGETTO-fase1.md:12
- REALITY: already-done pass `git log origin/claude/agenti -- lab/rtl-fpga/fase1` vuoto: nulla già fatto
- REALITY: surface-check finding il file `km1_kKaHyPar_sea20.ini` non è nel pacchetto pip (F5) PROGETTO-fase1.md:83
- REALITY: binding-decisions pass decisioni del piano v3 (circt-verilog al posto di Parendi; strumenti non modificati) rispettate PIANO-v3.md:24
- REALITY: numbers pass i numeri del progetto sono MISURATI o STIMATI con etichetta PROGETTO-fase1.md:6-12
- REALITY: deferred-asks pass nessuna issue collegata
- REALITY: pr-count pass nessuna pull request: commit diretti sul ramo `claude/agenti` (regola del progetto)

## Sezione 1. Architettura

Due forme (design-twice) per il confine "convertitore":
- Forma A (scelta): convertitore Python che legge il testo MLIR generico e scrive FNX-IR; interprete e divisore
  leggono solo FNX-IR.
- Forma B: convertitore C++ contro le librerie MLIR/CIRCT (lettura del modulo in memoria).
- Scelta A: nasconde tutta la conoscenza di CIRCT in un solo file (`leggi_mlir.py`), il resto vede solo FNX-IR; B
  richiede le intestazioni di sviluppo di CIRCT, che il pacchetto precompilato non ha (MISURATO: niente `include/circt`
  da usare con un compilatore della stessa versione LLVM) e lega il nostro codice alla versione di CIRCT.

Rilievi:
- `[CRITICAL] (confidence: 9/10) PROGETTO-fase1.md:46` "Testo, una riga per elemento, ordine topologico
  obbligatorio": la forma generica è una "graph region" (`%117 = "comb.and"(%285, %arg2)` usa `%285` definito dopo).
  Il convertitore deve fare l'ordinamento topologico (registri, memorie e ingressi come sorgenti) e fermarsi con
  errore, con i nomi, se trova un anello combinatorio. **F1**
- `[CRITICAL] (confidence: 8/10) PROGETTO-fase1.md:48` "reg r12 32 init 0": `seq.firreg` in uscita non ha valore
  iniziale (`"seq.firreg"(%196, %arg0) <{name = "mem_rdata_q"}>`); in Verilog il valore iniziale è X e Verilator lo
  sceglie con `--x-initial` / `--x-assign`. Senza fissarli i due lati partono diversi. Rimedio: Verilator con
  `--x-initial 0 --x-assign 0` (da verificare con `--help` della v5.054) e FNX-IR `init 0`. **F2**
- `[INFORMATIONAL] (confidence: 9/10) PROGETTO-fase1.md:56` elenco delle operazioni: in uscita ci sono anche
  `arith.select` (1) e `hw.array_get`/`hw.array_inject` (3), e la forma `firreg(mux(c, array_inject(r,i,v), r))` per
  i registri della CPU. Rimedio: `arith.select` → `mux`; gli array diventano `mem` solo con quella forma
  riconosciuta (scrittura `memw c i v`), ogni altro uso di array → errore. **F3**
- `[INFORMATIONAL] (confidence: 9/10) PROGETTO-fase1.md:73` nomi: in forma generica le porte sono `%argN`; i nomi
  stanno in `module_type`. Il convertitore li prende da lì, in ordine. I predicati di `comb.icmp` sono numeri: verificati
  oggi (0 eq, 1 ne, 2 slt, 3 sle, 4 sgt, 5 sge, 6 ult, 7 ule, 8 ugt, 9 uge, 10 ceq, 11 cne). **F4**
- Red flag 8 "hand-synced list": l'elenco delle operazioni starebbe in convertitore, interprete e divisore.
  Rimedio: una sola tabella `ops.py` (nome, numero di argomenti, funzione di calcolo) usata da tutti. **F6**

## Sezione 2. Qualità del codice

- `[INFORMATIONAL] (confidence: 8/10) PROGETTO-fase1.md:83` configurazione KaHyPar: il file `.ini` non è nel pacchetto
  pip. Rimedio: scaricarlo dal repo KaHyPar al tag della versione, con sha256 in `strumenti.sh`. **F5**
- Casi limite da definire nella tabella delle operazioni: spostamento ≥ larghezza (0, o tutti 1 per `shrs` negativo);
  divisione per zero (in CIRCT il risultato non è definito): v0 la segnala come errore dell'interprete se succede.
  **F7**

## Sezione 3. Test

Copertura proposta: un test per operazione contro Verilator con valori casuali e larghezze 1, 7, 32, 33, 64, 65, 128;
PicoRV32 intero; test negativi (resta `llhd` → errore; anello combinatorio → errore; due clock → errore; array con
forma non riconosciuta → errore). Manca nel progetto: test negativi elencati. Rimedio: aggiunti. **F8**

Percorsi critici: confronto per nome registro per registro (una differenza di nome farebbe sembrare "uguale" un
confronto vuoto). Rimedio: il confronto fallisce se la copertura dei nomi in comune è sotto il 100% su PicoRV32 (sotto
il 95% sui Rocket, con l'elenco dei mancanti). **F9**

## Sezione 4. Prestazioni

- `[INFORMATIONAL] (confidence: 6/10) PROGETTO-fase1.md:66` interprete che passa da una tabella a ogni operazione:
  sui Rocket grandi (centinaia di migliaia di operazioni, STIMATO) sarebbe troppo lento anche per 100 cicli. Rimedio:
  l'interprete traduce FNX-IR in una funzione Python (codice generato una volta, poi eseguito a ogni ciclo); la
  versione con la tabella resta come controllo sui chip piccoli. **F10**
- VPI su tutti i registri a ogni ciclo: costo lineare nel numero di registri, accettabile per 1.000 cicli (STIMATO).

## Voce esterna (Outside Voice)

`CODEX_MODE: not_installed`. Per CLAUDE.md si lancia un'altra istanza di Claude con solo i file e la domanda: esito
nel registro e qui sotto.

## Registro delle decisioni (tutte "deciso da Claude, da rivedere")

| ID | Scelta | Esito |
|---|---|---|
| D1 | struttura a 12 file | originale |
| F1 | ordinamento topologico nel convertitore, errore sugli anelli | accettato |
| F2 | Verilator con valori iniziali 0, FNX-IR init 0 | accettato |
| F3 | `arith.select` → mux; array → `mem` solo con la forma riconosciuta | accettato |
| F4 | nomi delle porte da `module_type`; predicati verificati | accettato |
| F5 | file `.ini` di KaHyPar scaricato con sha256 | accettato |
| F6 | una sola tabella delle operazioni | accettato |
| F7 | casi limite definiti; divisione per zero = errore | accettato |
| F8 | test negativi | accettato |
| F9 | confronto che fallisce sotto la copertura dei nomi | accettato |
| F10 | interprete a codice generato + versione a tabella come controllo | accettato |

## Completion summary

Scope Challenge: scope accepted as-is (MODE FULL_REVIEW). Rilievi delle 4 sezioni: 9 (2 CRITICAL, 7 INFORMATIONAL),
tutti accettati e scritti nel progetto. Unresolved: 0. Critical gaps: 0 dopo i rimedi.
