# Review gstack del commit 5f1a398: FIRRTL e Verilog già generati (18/12/2026)

Skill: gstack `review`, "full review" con `--all-specialists`. Revisore: istanza di Claude separata, che non ha scritto
il commit. Il repo e il commit non sono stati modificati (questo file è l'unico scritto nel repo).

**Esito: PULITO.** Zero CRITICO, zero ALTO, zero MEDIO, 2 BASSO (frasi del LEGGIMI, non toccano l'uso dei file).

## Cosa è stato rivisto

`git show --stat 5f1a398`: `lab/rtl-fpga/n4-memoria/salva_generati.sh` (23 righe), `generati/LEGGIMI.md`, `SHA256SUMS`,
`versione-firtool.txt` e 6 file `.xz` (FIRRTL, annotazioni e Verilog di Rocket a 64 core e di Gemmini 16×16).
Base del diff: `5f1a398^` (= 5210207). Scopo: le altre sessioni usano questi file invece di rifare l'elaborazione Scala.

## Controlli eseguiti (comandi rifatti dal revisore, tutto sotto /tmp/revgen-g/)

| # | Controllo | Comando | Risultato |
| --- | --- | --- | --- |
| 1 | I `.xz` sono integri | `xz -t` sui 6 file | tutti ok |
| 2 | Decompressi tornano con `SHA256SUMS` | `xz -dc` in /tmp/revgen-g, poi `sha256sum -c SHA256SUMS` | 6 × `OK` |
| 3 | Sono gli stessi file usati da N4 | `sha256sum` di `/tmp/n4/c64/el/FnxRocketTop.{fir,anno.json}` e `$S/src-gemmini/gen-serie/p.{fir,anno.json}` | uguali a `SHA256SUMS` (0c328460…, 6cad039e…, 7dc94e89…, 9ad28a2a…) |
| 4 | Dimensioni del LEGGIMI | `ls -l` dei decompressi | 743 300 152, 6 391 204, 16 588 719, 41 538 895, 151 132, 16 073 275 byte: uguali a 743 / 6,4 / 16,6 / 41,5 / 0,15 / 16,1 MB |
| 5 | Numero di moduli | `grep -c '^module '` e `grep -c '^endmodule'` | rocket64.sv 208, gemmini16.sv 351 (come il LEGGIMI). Nessun `extmodule` nei FIRRTL, nessun `` `include `` o file separato (`8< -----`) nei `.sv`: il Verilog è completo in un file |
| 6 | Opzioni di firtool uguali a `comando_firtool` | lettura di `fase1/fnxir/converti.py:699-720` | `--annotation-file X --disable-annotation-unknown --lowering-options=disallowPackedArrays`: uguali a `salva_generati.sh:15-16` e al LEGGIMI |
| 7 | firtool rifatto dal FIRRTL salvato dà lo stesso `.sv` | `firtool <fir> --annotation-file … -o …` su i file decompressi | sha256 fc8668fe… (Gemmini, 14 s) e 92a78497… (Rocket, 93 s): uguali a `SHA256SUMS` |
| 8 | Verilator lint | `verilator --lint-only -Wno-fatal -Wno-lint -Wno-style --top-module FnxRocketTop` | uscita 0, 0 `%Error` su tutti e due (15 s Gemmini, 106 s Rocket) |
| 9 | FNX-IR del Rocket senza mappa | `converti.py firrtl rocket64.fir --annotazioni … --ignora-annotazioni-sconosciute` | sha256 `cc58e7341675cf68…`, 1470854 operazioni, 78173 registri, 945 memorie |
| 10 | FNX-IR del Rocket con mappa | idem con `--mappa-istanze` | sha256 `8c776d27000c6f7c…`; la mappa è uguale byte per byte a `/tmp/n4/c64/rocket.ist.json` (d3deea33…) |
| 11 | FNX-IR di Gemmini | `converti_gemmini.py firrtl gemmini16.fir … --mappa-istanze …` | sha256 `028ab908a756c89e…`; mappa uguale a `/tmp/n4/gem/serie.ist.json` (42681055…) |
| 12 | Versioni nel LEGGIMI | grep negli script e negli strumenti installati | rocket-chip 052ab7b5… (`installa-rocket.sh:39`, `git rev-parse` uguale), Gemmini 25809f78… (`gemmini/installa-gemmini.sh:27`, uguale), JDK 17.0.13+11 e mill 0.11.1 (`installa-rocket.sh:23-33`), jar `rocketchip[6.7.0].assembly` (r. 48-49), dtc commit 2d10aa2a (r. 55, `git describe` = `v1.7.2`), firtool-1.165.0 (`installa.sh:16`; `firtool --version` = `CIRCT firtool-1.165.0`), Verilator v5.054 (`installa.sh:47`; `verilator --version` = 5.054) |
| 13 | Lo script rifà gli stessi file | copia dello script in /tmp/revgen-g/s, `N4=/tmp/revgen-g/n4` (link a `/tmp/n4/c64/el`) | uscita 0 in 123 s; i 6 `.xz`, `SHA256SUMS` e `versione-firtool.txt` usciti sono **uguali byte per byte** a quelli del commit |
| 14 | Lo script scrive solo nella sua cartella e in /tmp | lettura di `salva_generati.sh:8-23` e prova 13 | scrive solo in `$QUI/generati` e `$N4/generati` (predefinito /tmp/n4/generati); legge da `$S` e `$N4/c64/el`. Nella prova 13 `/tmp/n4/generati` non è cambiato (orari 13:02) e `git status` del repo non mostra file dello script |
| 15 | Segreti e dati personali | grep di email, chiavi AWS/GitHub/OpenAI/Slack/Google, `PRIVATE KEY`, password/token/api key, percorsi `/home`, `/Users`, `/root` nei 6 file decompressi e nei file di testo del commit | nessuna chiave, nessun token, nessuna email. Unico percorso: `/home/claude/strumenti/src-gemmini/gen-serie` in `gemmini16.anno.json` (`TargetDirAnnotation`): `claude` è l'utente della macchina, non una persona. In `rocket64.anno.json` c'è `/tmp/n4/c64/el`. Nei `.sv` e `.fir` nessun percorso assoluto. Il LEGGIMI cita "Mirco" come chi ha chiesto il lavoro: il nome compare già in 216 file di `docs/` e `lab/`, non è un dato nuovo |

## Rilievi (solo provati)

1. **BASSO** `lab/rtl-fpga/n4-memoria/generati/LEGGIMI.md:37`: "lo stesso FNX-IR di **tutti** i risultati della fase 2"
   non è vero alla lettera. Prova: `fase2/risultati/copia-fpga.txt:9` usa un altro FNX-IR del Rocket a 64 core
   ("`/tmp/misura_core/64/rocket.fnx (sha 0875822c8ec822c9), forma compatta`", 1517711 operazioni, quello di prima di C0
   come dice `n4-memoria/risultati/rigenera.txt:8`); anche i risultati sul Rocket piccolo e grande della fase 2 usano altri
   FNX-IR (4041872d…, 1a8dfeee…, 2c58738f…). Correzione: "lo stesso FNX-IR dei risultati della fase 2 sul 64 core dopo C0
   (per esempio …)". Non cambia l'uso dei file: lo sha cc58e734 torna (controllo 9).
2. **BASSO** `lab/rtl-fpga/n4-memoria/generati/LEGGIMI.md:4-5`: il tempo risparmiato "installazione di JDK, mill,
   rocket-chip e Gemmini più l'elaborazione Scala: dalle 09:30 alle 09:43" comprende anche `installa.sh`, che non installa
   JDK, mill, rocket-chip o Gemmini (installa CIRCT, KaHyPar, flex, Verilator, PicoRV32: `installa.sh:15-52`). Prova:
   `n4-memoria/risultati/rigenera.txt:3` "installa.sh 09:30:41-09:35:37 UTC, installa-rocket.sh fino alle 09:41:43,
   installa-gemmini.sh fino alle 09:42:28". La parte che i file salvati evitano va dalle 09:35:37 alle 09:43:29 (circa
   8 minuti, non 13); `installa.sh` serve ancora a chi converte il FIRRTL in FNX-IR (firtool, circt-opt).

## Passi della skill

- Preambolo: `gstack-skill-start` eseguito (SKILL_START_PROTO 1). Domanda sulla telemetria **saltata**: è un cambio di
  configurazione di gstack, escluso dal compito.
- Step 1: base `5f1a398^`; contributor mode off (nessuna PR); `gstack-review-log --start` per review e edge-case-audit.
- Step 1.5 (deriva dallo scopo): la richiesta (salvare i Verilog di Gemmini e Rocket con le versioni degli strumenti, in
  una cartella propria) è coperta; FIRRTL e annotazioni in più servono al convertitore (controlli 9-11). Nessun file fuori
  dallo scopo, nessun requisito mancante.
- Step 2: checklist attiva di `gstack-review-precision select` (state-data-preservation, boundaries-contracts,
  enum-callers-sideways, concurrency-safety, gate-integrity, approval-classes-repairs, ci-scripts, calibration): applicata.
- Step 2.5 (commenti dei bot sulla PR): **saltato**, non c'è PR.
- Step 3.5: `gstack-gate-diff`: `listed=0 eligible=0` (i 6 `.xz` sono binari, non letti dallo strumento; coperti dai
  controlli 1-13). Gate edits: none (nessun test, soglia o CI cambiato). Banned terms: nessuna lista nel repo.
  Slop scan: non disponibile (`bun run slop:diff` non c'è in questo repo).
- Step 3.6: ricerca sul web non necessaria (nessuna correzione da proporre su librerie); Aside non usato.
- Step 4: passaggio principale sopra. Sideways sweep: le opzioni di firtool sono state confrontate con `comando_firtool`
  e con `opzioni_annotazioni`; i percorsi con `esegui.sh` passi 2-3 e `installa-gemmini.sh:47-57`.
- Step 4.5, specialisti: `Dispatching 10 specialists: security, data-migration, api-contract, design, performance,
  state-machines, testing, maintainability, simplification, cross-cutting.` Non ho lo strumento per lanciare sotto-agenti
  in questa sessione: **fatti in linea**, uno per uno, sullo stesso diff.
  - security: NO FINDINGS (controllo 15; lo script non prende ingressi esterni oltre a `FNX_STRUMENTI` e `N4`, che sono
    dell'operatore).
  - data-migration: NO FINDINGS (nessuno schema o dato migrato).
  - api-contract: NO FINDINGS (l'unico contratto è nomi dei file + `SHA256SUMS`, verificato nei controlli 2 e 13).
  - design: NO FINDINGS (nessuna interfaccia grafica).
  - performance: NO FINDINGS (xz -9 -T4: 123 s per tutto lo script; decompressione dei 6 file in meno di 1 s).
  - state-machines: NO FINDINGS (`SCOPE_STATE_MACHINE=false`, nessuna macchina a stati).
  - testing: NO FINDINGS bloccanti; `SHA256SUMS` fa da controllo e la rigenerazione è stata provata (controllo 13).
  - maintainability (solo consiglio): NO FINDINGS.
  - simplification (solo consiglio): NO FINDINGS.
  - cross-cutting: i due rilievi BASSO sopra; nient'altro.
- Step 4.7 (QA esplorativa, solo funzionale): i controlli 1-14 sono le prove; tutte passate.
- Step 4.8: `gstack-codex-probe preflight` → `CODEX_MODE: not_installed`: passaggi Codex e outside voice **saltati**
  (Codex non installato). EDGE-CASE AUDIT (inline): NO FINDINGS oltre a quelli sopra. Casi guardati: file di partenza
  mancanti (`cp` fallisce con `set -e` prima di scrivere in `generati/`), firtool diverso nel PATH (la versione è scritta
  in `versione-firtool.txt`, quindi si vede), percorsi con spazi (le variabili non sono tra virgolette, ma i percorsi
  predefiniti non hanno spazi: nessun errore provato), file decompressi dentro il repo (il LEGGIMI avverte; nessun
  `.gitignore` li esclude: è un consiglio, non un errore provato).
- Confidence gate (`gstack-review-precision gate`): non serve, zero CRITICO.
- Step 5 (correzioni): **saltato**, il compito vieta di modificare il repo.
- Step 5.8: esito scritto nel registro di gstack (`gstack-review-log`, fuori dal repo).

Pre-Landing Review: 2 issues (0 critical, 2 informational)
- [INFORMATIONAL] (9/10) lab/rtl-fpga/n4-memoria/generati/LEGGIMI.md:37 — "tutti i risultati della fase 2": copia-fpga.txt:9 usa un altro FNX-IR del 64 core
- [INFORMATIONAL] (9/10) lab/rtl-fpga/n4-memoria/generati/LEGGIMI.md:4-5 — l'intervallo 09:30-09:43 comprende installa.sh, che non è JDK/mill/rocket-chip/Gemmini
Gate edits: none: nessun test, soglia o CI nel diff.

## Pulizia

I file decompressi (compreso il FIRRTL da 743 MB), le copie dello script e le uscite delle prove sono stati cancellati
insieme a `/tmp/revgen-g/` alla fine della revisione.
