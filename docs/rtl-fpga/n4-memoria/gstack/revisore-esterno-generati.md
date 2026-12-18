# Revisore esterno: FIRRTL e Verilog già generati (commit 5f1a398)

Data: 18/12/2026. Revisore: un'altra istanza di Claude, che ha ricevuto solo i file e la domanda.
Rivisti: `lab/rtl-fpga/n4-memoria/generati/` (LEGGIMI.md, SHA256SUMS, versione-firtool.txt, 6 file .xz) e
`lab/rtl-fpga/n4-memoria/salva_generati.sh`.
Domanda: la richiesta di Mirco è soddisfatta e quello che è scritto è vero?

## Esito: PULITO

0 CRITICO, 0 ALTO, 1 MEDIO, 2 BASSO (tutti provati qui sotto).

La richiesta è soddisfatta nel contenuto: i Verilog (e i FIRRTL da cui vengono) di Rocket a 64 core e di Gemmini 16×16
sono nel repo, compressi, con le versioni degli strumenti, e si usano senza Maven/mill. Le affermazioni controllate sono
vere, salvo la parola "tutti" del rilievo 1.
Nota di stato (non è un rilievo): il commit è sul ramo locale `claude/agenti` ma non ancora su GitHub
(`git status -sb` → `## claude/agenti...origin/claude/agenti [ahead 1, behind 15]`). Le altre sessioni lo vedono solo dopo
il push, e prima del push va unito il ramo remoto (15 commit indietro).

## Cosa ho controllato e con quale risultato

Tutti i file decompressi sono stati scritti solo in `/tmp/revgen-e/` e cancellati alla fine.

1. **Decompressione e impronte.** `xz -t` e `xz -dc` su tutti e 6 i .xz, poi `sha256sum -c SHA256SUMS`:
   6 righe `OK`. Dimensioni non compresse: 743 300 152, 6 391 204, 16 588 719, 41 538 895, 151 132, 16 073 275 byte:
   tornano con la tabella del LEGGIMI (743 MB, 6,4 MB, 16,6 MB, 41,5 MB, 0,15 MB, 16,1 MB).
2. **I .sv corrispondono ai .fir.** Rifatti da me con firtool (`source /home/claude/strumenti/ambiente.sh`, opzioni di
   `comando_firtool` + `opzioni_annotazioni(..., True)` di `fase1/fnxir/converti.py` r. 699-720:
   `--annotation-file X.anno.json --disable-annotation-unknown --lowering-options=disallowPackedArrays -o X.sv`):
   - gemmini16: sha256 `fc8668fe55fe…e01e8f374`, uguale a SHA256SUMS (10 s);
   - rocket64: sha256 `92a7849771b9…89c170298`, uguale a SHA256SUMS (71 s).
   `firtool --version` → `CIRCT firtool-1.165.0`, come in `versione-firtool.txt`.
3. **I .sv sono Verilog valido.** `/home/claude/strumenti/inst/bin/verilator --lint-only -Wno-fatal -Wno-lint -Wno-style
   --top-module FnxRocketTop`: uscita 0, 0 righe `%Error`, 0 `%Warning`, su tutti e due (rocket64 94 s, gemmini16 13 s).
   Moduli (`grep -c '^module '`): 208 in rocket64.sv, 351 in gemmini16.sv, come scritto. Nessun `$readmem` né `` `include ``:
   i file bastano da soli.
4. **FNX-IR.** Con il convertitore del repo sui file decompressi:
   - `fase1/fnxir/converti.py firrtl rocket64.fir --annotazioni rocket64.anno.json --ignora-annotazioni-sconosciute`
     → sha256 `cc58e7341675cf68bb8eda42…8d2b54de` (154 s, uscita 0). Vero.
   - Lo stesso con `--mappa-istanze` → `8c776d27000c6f7c…`, e la mappa è identica byte per byte (`cmp`) a
     `/tmp/n4/c64/rocket.ist.json` di N4. Vero.
   - `gemmini/converti_gemmini.py firrtl gemmini16.fir … --mappa-istanze …` → `028ab908a756c89e…` (27 s), mappa identica
     (`cmp`) a `/tmp/n4/gem/serie.ist.json`. Vero.
   - `cc58e7341675cf68` è davvero il FNX-IR della fase 2: compare in 17 file di `lab/rtl-fpga/fase2/risultati/`
     (es. `fpga-lenta.txt` r. 1: `# /tmp/c0/64/rocket.fnx (sha cc58e7341675cf68), F 8, k 256 per FPGA`), sempre come
     `/tmp/c0/64/rocket.fnx`. Ma non di "tutti" i risultati: vedi rilievo 1.
5. **Versioni.** Confrontate con gli script e con quello che c'è installato:
   - rocket-chip `052ab7b5bfc4…` (installa-rocket.sh r. 39; `git -C src-rocket/rc rev-parse HEAD` uguale), jar
     `out/rocketchip/6.7.0` presente;
   - Gemmini `25809f78323a…` (installa-gemmini.sh r. 27; HEAD di `src-gemmini/g` uguale);
   - JDK Temurin 17.0.13+11 (installa-rocket.sh r. 23-27), mill 0.11.1 (r. 30-33, `mill/mill-0.11.1` presente),
     dtc 1.7.2 (commit `2d10aa2a…` r. 55; `git describe` → `v1.7.2`, `dtc --version` → `DTC 1.7.2`);
   - CIRCT firtool-1.165.0 (installa.sh r. 15-16), Verilator 5.054 (installa.sh r. 44-48, commit `bbb60a40…` uguale,
     `verilator --version` → `Verilator 5.054 2026-11-01`).
   Tutte giuste.
6. **Script.** `salva_generati.sh` copia `$N4/c64/el/FnxRocketTop.*` e `src-gemmini/gen-serie/p.*`, che sono i file da
   cui `esegui.sh` (passi 2 e 3) fa i FNX-IR: coerente. L'orario "ultimo FIRRTL scritto alle 09:43:29" torna con
   `ls --full-time /tmp/n4/c64/el/FnxRocketTop.fir` (09:43:29.18). Il Gemmini salvato è `p.fir` (dopo `prepara_fir.py`),
   come dice il LEGGIMI.
7. **Segreti e dati personali.** Ricerca di chiavi e token (`ghp_`, `github_pat_`, `sk-ant-`, `AKIA…`, `BEGIN … PRIVATE`,
   `xox[bp]-`, `AIza…`) e di nomi/email su tutti i file decompressi e sui file di testo: nessun risultato. Nei file
   generati ci sono solo percorsi di macchina generici (`/home/user/fenvix`, `/home/claude/strumenti`, `/tmp/n4/c64`).
   Il LEGGIMI cita "Mirco", nome già presente nel `CLAUDE.md` del repo: niente di nuovo.

## Rilievi provati

### 1. MEDIO: "lo stesso FNX-IR di tutti i risultati della fase 2" non è vero

LEGGIMI, sezione "Controlli fatti": `→ sha256 cc58e7341675cf68…, lo stesso FNX-IR di tutti i risultati della fase 2`.
Prova: in `lab/rtl-fpga/fase2/risultati/` ci sono altri FNX-IR, anche del Rocket a 64 core:
```
grep -oh '/tmp/[^ ]*\.fnx (sha [0-9a-f]*)' lab/rtl-fpga/fase2/risultati/* | sort | uniq -c
     18 /tmp/c0/64/rocket.fnx (sha cc58e7341675cf68)
      4 /tmp/c0/grande.fnx (sha 1a8dfeee7b60d3bd)
      4 /tmp/c0/rocket2/rocket.fnx (sha 4041872d83d8be5f)
     10 /tmp/esterno2/g_new.fnx (sha 1a8dfeee7b60d3bd)
      3 /tmp/esterno2/p_new.fnx (sha 4041872d83d8be5f)
      2 /tmp/misura_core/64/rocket.fnx (sha 0875822c8ec822c9)
```
In particolare `copia-fpga.txt` r. 9 e `fra-fpga.txt` r. 113 usano un Rocket a 64 core con sha `0875822c8ec822c9`
(1 517 711 operazioni, di prima di C0), che dal file salvato con il convertitore di oggi non esce (esce `cc58…`, 1 470 854
operazioni secondo `rigenera.txt`). Una sessione che volesse rifare quelle righe ne avrebbe un altro.
Correzione proposta: "lo stesso FNX-IR dei risultati della fase 2 sul Rocket a 64 core dopo C0 (`/tmp/c0/64/rocket.fnx`,
17 file, per esempio …); non quello di prima di C0 (`0875822c…`, `copia-fpga.txt`, `fra-fpga.txt`)".

### 2. BASSO: le istruzioni "Come si usano" fanno decomprimere dentro il repo, e i file non sono ignorati da git

Il LEGGIMI dice `xz -dk lab/rtl-fpga/n4-memoria/generati/rocket64.sv.xz` e `cd …/generati && sha256sum -c SHA256SUMS
# dopo aver decompresso tutti i file`: cioè 743 MB + 82 MB dentro il repo. Prova che git non li ignora:
`git check-ignore -v lab/rtl-fpga/n4-memoria/generati/rocket64.fir` → nessuna regola (stesso per `rocket64.sv`,
`gemmini16.fir`). Un `git add -A` li prenderebbe (e GitHub rifiuta file sopra 100 MB). L'avviso in fondo c'è, ma le
istruzioni lo contraddicono. Esiste un modo che funziona fuori dal repo (provato da me):
`mkdir /tmp/g && cd /tmp/g && for f in …/generati/*.xz; do xz -dc $f > $(basename $f .xz); done && sha256sum -c …/generati/SHA256SUMS`
→ 6 `OK`. Correzione proposta: mettere questo nelle istruzioni, oppure una riga `.gitignore` in `generati/` per
`*.fir *.sv *.anno.json`.

### 3. BASSO: "Tutto si rifà con ../esegui.sh (passi 0-3)": lo script non ha un modo per fermarsi al passo 3

`esegui.sh` non legge argomenti (`grep -n '\$1\|getopts' esegui.sh` → niente) e lancia tutti i passi 0-7; il passo 4
scrive in `n4-memoria/risultati/` del repo e dura circa 26 minuti (1546 s, `rigenera.txt`). Chi lo lancia per rifare solo
i FIRRTL riscrive anche i risultati. Correzione proposta: "le righe dei passi 0-3 di `../esegui.sh`" oppure un argomento
per fermarsi.

## Note (non sono rilievi)

- Le versioni scritte sono quelle degli strumenti; non è scritto il commit del repo da cui vengono le nostre sorgenti
  Scala (`fase1/rocket/FnxRocket.scala`, `gemmini/scala/FnxGemmini.scala`), il programma delle ROM e `prepara_fir.py`.
  Per riusare i file non serve; per rifarli sì (oggi è il commit 5f1a398 o il suo genitore).
- Gemmini è compilato anche con Scala 2.13.12 e chisel-plugin 6.7.0 (installa-gemmini.sh r. 19-20), fissati di fatto da
  rocket-chip; il LEGGIMI non li elenca.
- `git fetch origin claude/agenti` lanciato da me ha solo aggiornato i riferimenti remoti; nessun file del repo è stato
  toccato oltre a questo rapporto.
