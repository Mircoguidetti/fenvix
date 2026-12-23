# Giro 1: plan-eng-review di `PIANO.md` (test RISC-V del PicoRV32 sul modello)

Bersaglio: `docs/rtl-fpga/fase5/riscv-tests-pico/PIANO.md`, letto il 23/12/2026 al commit `83607f9c` (file non ancora
nel commit). Skill gstack `plan-eng-review`, sessione senza persona: ogni scelta è "deciso da Claude, da rivedere".
Il piano non è stato modificato: qui ci sono le correzioni proposte.

**Esito: NON PULITO.** 0 CRITICI, 1 ALTO, 3 MEDI, 4 BASSI.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato con prove vere in `/tmp/rev-eng-pico`** (copia di `fase1/`, `fase2/` e `contratti/`; codice di prova usa e
  getta, non è `prova.py`): compilazione dei 45 programmi, conversione dei chip, confronto con due Verilator 5.054, corsa
  S5, ricetta dei 40 guasti.
- **NON verificato:** `prova.py`, `guasti.py` e `chip_muldiv.v` del lavoro, che non esistono ancora; la corsa a quattro
  processi; il controllo del commit di S1.

## Il piano regge? Sì, con la correzione R1
| Prova (MISURATO, 23/12) | Risultato |
|---|---|
| 45 programmi compilati con `avvio.S` | 45 su 45, da 236 a 1.748 byte: come dice il piano |
| `base`, contro due Verilator | 37 su 37 con `OK`, 0x600D e nessuna `Differenza`; gli 8 M in `trap` senza `OK` in tutti e due; 56.788 cicli in 99 s |
| `muldiv` con `ENABLE_FAST_MUL` + `ENABLE_DIV` e la correzione R1 | 45 su 45 con `OK`, nessuna `Differenza`; 66.699 cicli in 116 s |
| S5 (banco guidato dal solo modello) | testo, fine, cicli e accessi uguali in tutte le 90 corse |
| Guasto 1 (`add.S` con un valore sbagliato) | `add..ERROR\n`, modello e Verilator uguali |

## Rilievi

### R1. ALTO: il confronto di `muldiv` non parte, e il piano non ha un piano B per questo
`[CRITICAL] (confidence: 10/10) PIANO.md:30` "`confronta` della fase 1 e `ModelloComeInterprete` della fase 2, usati così come sono".
- **Prova:** chip convertito (`ENABLE_FAST_MUL` + `ENABLE_DIV`), poi `confronta` così com'è: 45 programmi su 45 fermi prima
  del primo ciclo con `Differenza: copertura dei nomi sotto il 100% (H5): mancano in Verilator
  ['cpu/genblk1.pcpi_mul/rs1', ..., 'cpu/genblk2.pcpi_div/quotient', ...]`.
- **Causa:** in `picorv32.v` (righe 272-323) moltiplicatore e divisore stanno dentro blocchi `generate`.
  `fase1/banco/vlib.cpp:109` scende solo con `vpi_iterate(vpiModule, ...)` e non li visita. Il limite è già scritto in
  `FNX-IR.md:155` ("registri dentro blocchi `generate` si fermano al banco").
- **Perché la catena di S3 non basta:** scatta solo se si ferma il convertitore; qui si ferma il banco. Anche "solo DIV" e
  "solo MUL" hanno il loro blocco `generate`.
- **Correzione (provata, 45 su 45):** in `prova.py` una sottoclasse di `ModelloVerilator` che in `stato_grezzo` legge per nome,
  con `vl_leggi("TOP.chip_muldiv.cpu.genblk1.pcpi_mul.rs1")`, i registri del FNX-IR che mancano, e ne scrive le cifre in
  `self.cifre`. Se il nome non esiste resta mancante e H5 ferma la corsa come prima. `fase1/` e `fase2/` non cambiano.
  S4 va riscritta: "usati così come sono, più la lettura per nome dei registri nei blocchi `generate`".
- **Alternativa, non provata:** `ENABLE_PCPI=1` e i due moduli istanziati da noi fuori dal `generate`. Peggiore: il
  collegamento sarebbe nostro e non quello del PicoRV32.

### R2. MEDIO: `ENABLE_MUL=1` non si converte; la prima scelta di S3 è già persa
`[INFORMATIONAL] (confidence: 10/10) PIANO.md:27` "con `ENABLE_MUL=1` e `ENABLE_DIV=1`"; `PIANO.md:17` "NON verificato".
- **Prova:** `converti.mlir_da_verilog` → `ErroreConversione: ... scrittura con indice variabile fuori misura, H6-bis ...
  4 bit scritti, vettore di 64 bit`. Tolto quel controllo si ferma lo stesso: `ciclo (for/while) in un processo ...
  "picorv32.v":2249:2 (Q4)`. Uguale con il solo MUL. `ENABLE_FAST_MUL` + `ENABLE_DIV` si converte (2.362 operazioni, 168
  registri, VCPL 731 con k = 4); il solo DIV anche (2.279 operazioni).
- **Correzione:** `muldiv` nasce con `ENABLE_FAST_MUL=1` e `ENABLE_DIV=1`; la riga 17 diventa "Verificato"; in
  `RISULTATI.md` si dichiara che il moltiplicatore lento `picorv32_pcpi_mul` non è coperto, con il costrutto che lo ferma.

### R3. MEDIO: la prova 4 dei guasti non dice cosa fare di `ErroreModello`
`[INFORMATIONAL] (confidence: 10/10) PIANO.md:48-51`: tre classi (presa dal confronto, presa dal testo, non presa).
- **Prova:** ricetta della fase 2 (seme 1), 40 istruzioni, 4 programmi, contro Verilator, 185 s: 23 prese con `Differenza`, 14 non
  prese, **3 con `ErroreModello`** in tutti e due i giri. La fase 2 le conta a parte (14 / 6 / 10). Senza una classe, la corsa
  finisce con un'eccezione, oppure le 3 contano come "testo sbagliato e confronto no" e la prova fallisce da sola.
- **Correzione:** quarta classe "fermata dal modello (`ErroreModello`)", contata a parte e mai come "il confronto no".

### R4. MEDIO: nessun guasto prova i registri del moltiplicatore e del divisore
`[INFORMATIONAL] (confidence: 9/10) PIANO.md:48` "ognuna corre su 4 programmi (`add`, `lb`, `sh`, `bge`)".
- **Prova:** il disassemblato dei 4 programmi ha 0 istruzioni M. Con R1 quei registri arrivano da codice nuovo, che nessuna
  prova del piano controlla.
- **Correzione (provata):** due guasti in `guasti.py`, un bit di `cpu/genblk1.pcpi_mul/rd` (programma `mul`) e di
  `cpu/genblk2.pcpi_div/quotient` (programma `div`) cambiato al ciclo 700: tutti e due danno `Differenza` con nome e ciclo
  giusti. In più un nome inventato nella lettura per nome: deve fermarsi con H5 (questo non l'ho provato).

### R5. BASSO: `chip_muldiv.v` senza `` `timescale `` ferma circt-verilog
`[INFORMATIONAL] (confidence: 10/10) PIANO.md:26`. **Prova:** `error: design element does not have a time scale defined but
others in the design do`. **Correzione:** prima riga `` `timescale 1 ns / 1 ps ``, come `picorv32.v:25`.

### R6. BASSO: manca il comando, e con il Python di sistema non parte
`[INFORMATIONAL] (confidence: 10/10) PIANO.md:31` "F = 1 e k = 4". **Prova:** con `python3` di sistema
`ModuleNotFoundError: No module named 'kahypar'` (serve anche con F = 1, perché k = 4). **Correzione:** scrivere nel piano
`source $DEST/ambiente.sh` e `venv/bin/python -I prova.py`.

### R7. BASSO: l'elenco dei nomi mai stretti di `base` è più largo del vero
`[INFORMATIONAL] (confidence: 9/10) PIANO.md:39`. **Prova:** nelle 45 corse `base` i nomi mai stretti sono solo `uscita
pcpi_insn` e `uscita trace_data`; `current_pc` non c'è nel FNX-IR di oggi (0 righe). La fase 2 ne dichiara già due.
In `muldiv` è uno solo, `uscita trace_data` (`ENABLE_TRACE=0`). **Correzione:** elenchi esatti, 2 per `base` e 1 per `muldiv`.

### R8. BASSO: la soglia di 14 su 40 è troppo bassa
`[INFORMATIONAL] (confidence: 9/10) PIANO.md:50`. **Prova:** le `Differenza` misurate sono 23 su 40; la fase 2 mette la soglia
al 70% del misurato (`SOGLIA = 10` su 14). Con 14 un confronto che ne perde 9 passa. **Correzione:** 16 (70% di 23).

## Step 0. Scope Challenge
- **Cosa esiste già:** `confronta`, `BancoPico`, `ModelloComeInterprete`, `compila_programma`, `link.ld`: il piano li riusa, bene.
  `prepara_pico` ha il firmware e il top fissi, quindi un preparatore nostro serve.
- **Complessità:** circa 4 file nuovi (`avvio.S`, `chip_muldiv.v`, `prova.py`, `guasti.py`), nessun servizio: sotto la soglia, niente
  domande. Scope accettato così com'è.
- **Ricerca web:** saltata, nessuna architettura nuova. **TODOS.md:** non esiste. **Distribuzione:** nessun artefatto.

REALITY: premise-table pass premesse 45 programmi, byte, 8 M, (rifatte); 621.533 cicli e 872 cicli/s (lette in confronto-verilator-oggi.txt), unverified=0 docs/rtl-fpga/fase5/riscv-tests-pico/PIANO.md:5
REALITY: already-done pass nessuna misura riscv-tests nel repo, solo righe di piano (git grep; niente git fetch, vietato) docs/rtl-fpga/fase5/riscv-tests-pico/PIANO.md:7
REALITY: surface-check finding ENABLE_MUL non si converte (R2), kahypar serve anche con F = 1 (R6) docs/rtl-fpga/fase5/riscv-tests-pico/PIANO.md:27
REALITY: binding-decisions pass Rocket e benchmark rimandati, dichiarato docs/rtl-fpga/fase5/riscv-tests-pico/PIANO.md:4
REALITY: numbers finding soglia 14 su 40 contro 23 misurate (R8) docs/rtl-fpga/fase5/riscv-tests-pico/PIANO.md:50
REALITY: deferred-asks pass nessuna issue collegata docs/rtl-fpga/fase5/riscv-tests-pico/PIANO.md:3
REALITY: pr-count pass nessuna PR in questo lavoro docs/rtl-fpga/fase5/riscv-tests-pico/PIANO.md:1

## 1. Architettura
R1, R2. Un solo disegno: nessuna superficie pubblica nuova, quindi niente "due forme".
```
tests/*.S + avvio.S -> clang/lld -> .bin --+--> BancoPico <- uscite Verilator -> confronta (S4) --+
picorv32.v / chip_muldiv.v -> FNX-IR -> Macchina --+                                             +-> S6
                           -> Verilator x0, x1 ----+--> BancoPico <- uscite modello (S5) ---------+
                                  ^ R1: i registri nei generate si leggono per nome
```
## 2. Qualità del codice
R5, R6, R7. S1 e S2 vanno bene: `avvio.S` è corretto (45 su 45 compilano, 37 e 45 passano).

## 3. Test
Nessun framework: programmi Python che escono con 1, come nelle fasi 1 e 2.
```
prova.py   [★★★] 37 base e 45 muldiv, stato + testo + fine + trap + S5
           [★★★] elenco esatto dei nomi, tetto di cicli (guasti 3)
           [GAP]  lettura per nome dei registri nei generate (R1, R4)
guasti.py  [★★★] valore atteso sbagliato, 8 M su base
           [GAP]  classe ErroreModello (R3)
           [GAP]  soglia (R8)
```
Value: protects=i registri di pcpi_mul e pcpi_div sono confrontati; fails_when=la lettura per nome torna un valore fisso o
salta un nome; why_new=i 4 programmi dei guasti non hanno istruzioni M; seam=none; no_claim=moltiplicatore lento.

## 4. Prestazioni
Nessun rilievo. 123.487 cicli in tutto, 99 s + 116 s con due processi (S5 compresa); 40 guasti in 185 s. "Pochi minuti" è giusto.

## Modi di guasto
Nessun buco silenzioso: R1, R2, R5 e R6 si fermano con un errore chiaro. Critical gaps: 0.

## NOT in scope
Rocket, `$display`, `$finish`, benchmark (rimandati nel piano); moltiplicatore lento (R2); cambiare `vlib.cpp` in `fase1/`.

## Implementation Tasks
- [ ] **T1 (P1)** `prova.py`: lettura per nome dei registri nei `generate`, S4 aggiornata (R1). Verifica: 45 su 45 in `muldiv`.
- [ ] **T2 (P2)** `PIANO.md`, `chip_muldiv.v`: `ENABLE_FAST_MUL`, `timescale`, limite dichiarato (R2, R5).
- [ ] **T3 (P2)** `guasti.py`: classe `ErroreModello`, guasti su `pcpi_mul/rd` e `pcpi_div/quotient`, soglia 16 (R3, R4, R8).
- [ ] **T4 (P3)** `PIANO.md`: comando e elenchi esatti dei nomi (R6, R7).

Parallelismo: Sequential implementation, no parallelization opportunity.

## Decision ledger (deciso da Claude, da rivedere)
Raccomandata la correzione scritta in ogni rilievo, R1-R8. Nessuna è applicata al piano: lo decide chi lo tiene.
Approval readiness: PASS come raccomandazioni; restano da accettare dall'autore del piano.

## Passi saltati, con il motivo
- Revisore esterno (Outside Voice): lo lancia un altro, per consegna. Copertura mancante in questo rapporto.
- Domande, offerta di `/office-hours`, scelta della skill dopo, aggiornamento di gstack, avvisi di primo uso: sessione senza persona.
- `git fetch` di `already-done`: vietato dalla consegna. Contesto "brain": non raggiungibile. Aside: non c'è.
- File separati (piano di test per `/qa`, JSONL dei compiti), appunti in `gstack-learnings-log`: non scritti.
- Gli script `gstack-*` provati hanno funzionato (bun c'è): `gstack-skill-start`, `gstack-slug`, `gstack-plan-reality` (rows e check), `gstack-review-log`.
- Rilievi soppressi per poca fiducia: nessuno.

## Completion summary
Scope accettato così com'è; Reality 7 righe su 7, 0 premesse non verificate; Architettura 2; Qualità 3; Test 3 buchi;
Prestazioni 0; critical gaps 0; TODO 0; Outside Voice saltato (lo lancia un altro); Lake Score N/A.

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 0 | — | — |
| Outside Review | lanciato a parte | Independent 2nd opinion | 0 | skipped | — |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 1 | ISSUES OPEN | 8 issues, 0 critical gaps |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | — | — |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | — | — |

- **OUTSIDE COVERAGE:** plan-review, skipped in questa sessione: il revisore esterno lo lancia un altro.
- **VERDICT:** NON PULITO, eng review required dopo le correzioni (R1 ALTO aperto).

**UNRESOLVED DECISIONS:**
- R1-R8: correzioni raccomandate, da accettare e scrivere in `PIANO.md`.
