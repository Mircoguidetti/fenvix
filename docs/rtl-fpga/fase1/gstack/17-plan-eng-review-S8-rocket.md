# gstack plan-eng-review: S8, come generare Rocket (fase 1)

- Skill: gstack `plan-eng-review` 1.111.7.0 (sezioni architettura, qualità, test, prestazioni), 15/12/2026, scritta
  **prima** di installare qualcosa. Revisore esterno: altra istanza di Claude (registro).
- Domanda (PROGETTO-fase1 S8): Chipyard completo, o rocket-chip da solo con il firtool che abbiamo?

## Fatti (MISURATI su questa macchina, 15/12/2026)
- Macchina: 4 core, 15 GB di RAM, 55 GB liberi su disco. Java: OpenJDK 21.0.13. Niente sbt, niente mill.
- Rete: repo1.maven.org e i rilasci di GitHub rispondono (HTTP 200 dal proxy).
- rocket-chip (`github.com/chipsalliance/rocket-chip`, commit `052ab7b` del 24/11/2026, scaricato senza
  sottomoduli): costruzione con **mill 0.11.1** (versione fissata in `overlay.nix`, file unico scaricabile dai rilasci
  di mill), **Chisel 6.7.0** da Maven (`build.sc`), Scala 2.13.12. Sottomoduli: hardfloat, cde, diplomacy, chisel
  (chisel serve solo per la variante "source", non per 6.7.0).
- Il passo `emulator[TestHarness, CONFIG].generator.elaborate` scrive il FIRRTL (`.fir`) e le annotazioni
  (`.anno.json`); dopo, rocket-chip chiama `firtool` con le sue opzioni. Configurazioni pronte: `TinyConfig`
  (piccola), `DefaultConfig`, `DefaultBufferlessConfig`, `DefaultSmallConfig`.
- Chipyard (RIPORTATO dalla sua documentazione, non provato qui): conda, decine di sottomoduli, catene di
  compilatori RISC-V; l'installazione completa è di ore e decine di GB.

## Decisione S8 (deciso da Claude, da rivedere)
- **rocket-chip da solo**: mill 0.11.1 (file fissato con la sua sha256 di `overlay.nix`), Chisel 6.7.0 da Maven,
  in `/home/claude/strumenti/src-rocket` e `/home/claude/strumenti/mill`; strumenti non modificati. Si usa solo
  l'elaborazione (Chisel → `.fir` + `.anno.json`); il resto lo fa la nostra strada FIRRTL di sempre
  (`firtool 1.165 --ir-hw --lowering-options=disallowPackedArrays`, `circt-opt --hw-flatten-modules`, converti.py),
  e Verilator riceve il Verilog dello stesso firtool (come in S9 per i casi `F_*`).
- Rocket piccolo = `TinyConfig`; Rocket grande = `DefaultConfig` (o la più grande che entra in 15 GB, misurata).
- Cosa si confronta: il modulo del chip senza il banco di rocket-chip (`ExampleRocketSystem`, le porte sono il bus
  verso la memoria e le interruzioni), con ingressi casuali ciclo per ciclo, come il banco generico. Un programma
  vero che gira su Rocket (come il firmware di PicoRV32) è il passo dopo, con un modello di memoria sul bus.

## Rischi e cosa si fa (piano B, dal meno caro)
1. Chisel 6.7.0 scrive un FIRRTL che firtool 1.165 non legge → B: provare la variante "source" (Chisel dal
   sottomodulo); C: un rocket-chip più vecchio con la stessa versione di FIRRTL; D: Chipyard.
2. Registri con reset asincrono (rocket-chip ha `AsyncResetReg` nelle parti di debug e interruzioni): oggi il
   convertitore si ferma. B: una configurazione senza quelle parti; C: estendere FNX-IR (reset asincrono che cambia solo
   ai fronti del clock nel banco), con una decisione gstack sua.
3. Più clock (domini) nel chip: oggi errore. B: configurazione a un solo clock (TinyConfig ne ha uno, da misurare).
4. Moduli esterni (`extmodule`, per esempio `plusarg_reader`, `EICG_wrapper`): oggi errore. B: lasciare fuori il
   banco di rocket-chip (si prende `ExampleRocketSystem`); C: un modello nostro per il modulo esterno, dichiarato.
5. Memoria o tempo: elaborazione Scala lenta (STIMATO: 10-30 min la prima volta); se un design non entra in 15 GB
   scatta la voce E del piano (con il sì di Mirco).

## Test e misure
- Si registrano: versioni, tempi e memoria massima (MISURATI) di mill, elaborazione, firtool, conversione, Verilator.
- Rocket piccolo: confronto FNX-IR (generato e tabella) contro i due Verilator per N cicli con ingressi casuali,
  stessi controlli di `test_memorie` (copertura dei nomi 100%, `mai_stretti` dichiarati).
