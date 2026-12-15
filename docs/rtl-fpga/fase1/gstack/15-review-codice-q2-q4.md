# gstack review (completa, --all-specialists): correzioni Q2c-Q4 della fase 1

- Skill: gstack `review` 1.111.7.0, modalità "full review" con `--all-specialists` (regola di CLAUDE.md), 15/12/2026
  circa 13:00 UTC. Bersaglio: `git diff 967cd71 72360d8 -- lab/rtl-fpga/fase1 docs/rtl-fpga/contratti` (correzioni
  Q2c, Q2d, Q2e, Q2e-bis, Q4 dopo il rapporto 13). DIFF_LINES 612, PROD 472, TEST 140 (MISURATO,
  `gstack-review-precision select --all-specialists`); REVIEW_MODE multi-agent.
- Perché: le correzioni Q2c-Q4 erano passate solo da `plan-eng-review` e dai revisori esterni, non da `review`
  (lo ha fatto notare il revisore della nota sulla stima). CLAUDE.md chiede `review` completa per ogni modifica al
  codice: questo rapporto colma il buco.
- Revisore esterno della skill (Codex): non installato; la seconda opinione è un'altra istanza di Claude (sotto).

Dispatching 10 specialists: security, data-migration, api-contract, design, performance, state-machines, testing,
maintainability, simplification, cross-cutting. Più l'audit dei casi limite (defensive-security and chaos engineer).
Nota: cross-cutting, per la skill, parte dopo gli altri: lanciato dopo le correzioni Q2f sul diff intero
(`967cd71..447916a`): NO FINDINGS.

| specialista | esito | rilievi |
|---|---|---|
| security | NO FINDINGS (test letti in sintesi) | 0 |
| cross-cutting | NO FINDINGS (sul diff con le correzioni) | 0 |
| design | NO FINDINGS (niente interfaccia) | 0 |
| state-machines | NO FINDINGS | 0 |
| simplification | NO FINDINGS | 0 |
| data-migration | 1 CRITICAL | macro predefinite di Verilator (`verilator`, `SYSTEMVERILOG`, ...) che circt-verilog non ha: un valore iniziale perso in un ramo `ifdef` passa (provato) |
| performance | 1 CRITICAL, 1 INFO | `RecursionError` sulla visita dell'albero con 600 `else if` (regressione, provato); `_riferimenti` per ogni locale: 1000 locali 29 s |
| audit casi limite | 1 CRITICAL, 2 INFO | due cartelle con lo stesso include: Verilator e circt-verilog leggono file diversi (provato); stesse macro di data-migration; `cf.switch` su più righe non letto (latente) |
| api-contract, testing, maintainability | 7 INFO | conteggi dei casi vecchi nel contratto; `while`/`repeat` non provati; ramo "fuori dal suo blocco" mai provato; cartelle di inclusione calcolate due volte; etichetta del riepilogo dei test |

Giudizio del capo: nessun rilievo scartato. Mio, durante la correzione: `circt-opt` ripassa `--llhd-deseq` sui
processi rimasti e Q4 non lo guardava.

## Correzioni (decisione Q2f, `12-plan-eng-review-test-memorie.md`, scritta prima del codice)

1. Un solo testo: Verilator legge il testo del preprocessore di circt-verilog (`circt-verilog -E`, stessi `-I`,
   `--isystem`, `-D`); macro e include risolti come li risolve circt-verilog. `_argomenti_circt_verilog` dà gli
   stessi argomenti al preprocessore e alla conversione (cartelle calcolate una volta).
2. Visita dell'albero senza ricorsione; riferimenti contati una volta (totali, per blocco, per istruzione).
   1000 funzioni con una locale: 0,3 s (MISURATO).
3. Q4 anche sul `circt-opt` (stampa prima di `llhd-deseq`, forma generica di MLIR letta); operazioni su più righe
   unite prima di leggere i salti (`cf.switch`).
4. Test: `test_errori.py` 43 casi (nuovi: macro `verilator`, `SYSTEMVERILOG`, due cartelle con lo stesso include,
   1000 `else if` validi, `while`, `repeat`, locale letta da un altro blocco); contratto con i conteggi giusti.

Revisore esterno sulle correzioni (giro 9): **PULITO** (0 CRITICO, 0 ALTO, 1 MEDIO). Il medio: `circt-verilog -E`
toglie `` `begin_keywords ``, e Verilator rifiutava un file Verilog-2005 valido che usa `logic` come nome (falso
errore a voce alta, non silenzioso). Corretto (Q2f-bis): la versione scritta nei file va a Verilator con
`--default-language`; versioni diverse nello stesso design fermano la conversione. Anche la ricerca dei cicli è
ora senza ricorsione (nota del revisore, non rilievo). `test_errori.py`: 44 su 44. PicoRV32: 621.533 cicli uguali,
`'ok\n'` (MISURATO, codice Q2f; la conversione di PicoRV32 riprovata anche dopo Q2f-bis).
