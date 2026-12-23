# 05: plan-eng-review sul piano di K0 (cocotb), giro 3 (23/12/2026)
- **Skill:** gstack `plan-eng-review` 1.113.3.0, non modificata. Revisore nuovo. **Voce esterna della skill: non disponibile** (Codex non c'è).
- **Bersaglio (fisso):** `docs/rtl-fpga/cocotb-k0/PIANO.md`, sha256 `1bfffb43…666c`, non ancora nel ramo (HEAD 8db71281).
- **Prove:** letti il piano, il codice a 7e39d9e0, cocotb 2.0.1 e i log dei revisori di prima. Nessuna simulazione mia.
  Rifatti solo i conti sui loro dati. Nessun file cambiato tranne questo rapporto.
## Esito: PULITO. Critici 0, alti 0, medi 0, bassi 1
I dieci rilievi del giro 2 sono corretti. Le correzioni aprono un solo errore piccolo, in una frase di spiegazione.
### B1. BASSO (sicurezza 9/10): due serie diverse nella stessa frase sul modo 2
- **Righe 114-115:** "i revisori hanno visto 20-30 µs in più del modo 1 […] quasi tutto il di più è fuori dal motore (+13,4 µs […])".
- **Prova (conto rifatto su `scomp.txt`, `scomp2.txt`):** i 20-30 µs sono del giro 1. Nella serie del giro 2, da cui viene
  il 13,4, "modo 2 − modo 1" è circa **14 µs**: 67,3 (`gus` con cocotb − `gus-base`) − 54,9 (`rtl` con cocotb) + 1,4-2,0
  (`rtl-base`, preso dalle serie del giro 1). Chi legge confronta 13,4 con 20-30 e "quasi tutto" non torna.
- **Effetto:** nessuno sul numero di K0 (modo 1) né sulle prove. "Causa non dimostrata" resta giusto.
- **Correzione:** "da 14 a 30 µs secondo la serie; nella serie del giro 2 (circa 14 µs, corse da 100.000 cicli) quasi tutto è fuori".
## I rilievi del giro 2 sono corretti davvero?
| Rilievo | Adesso | Come l'ho controllato |
| --- | --- | --- |
| gstack M1 (causa del modo 2) | sì, resta B1 | conti rifatti: motore +1,5 (5 su, 3 giù), fuori +13,4 (8 su 8) |
| gstack M2 (valore di serie) | sì | `runner.py` r. 1076, 1219, 1460: 1 solo per GHDL, NVC, Verilator. Con 0 il clock è `py` e `banco` dà ancora 621.533 e `68aff4b0567ced7e` (log del giro 1) |
| gstack B1, esterno 4 (`gus-solo_clock`) | sì | la formula è "modo 2 − modo 1" con `solo_clock` al posto di `banco`: l'avvio si toglie da solo |
| gstack B2 (attesa) | sì | dopo una corsa: 90 s per scendere a 0,50. Partendo da 4: circa 2 minuti (STIMATO), sotto i 5 |
| gstack B3, esterno 2 (P9) | sì | il messaggio è a r. 45 di `guscio_pico.sv` ed è in tre log dei revisori. Il chip non lo può scrivere |
| gstack B4 (file letti) | sì | i tre file ci sono a 7e39d9e0 (`velocita.py` sotto `lab/`, `STIMA.md` sotto `docs/`) |
| esterno 1 (P7) | sì | log su chip e guscio: `sonda` 307.385 e 0, `sonda_tardi` 0 e 307.385. La sonda sbagliata adesso fallisce |
| esterno 3 (corse sparse) | sì | `rtl-solo_clock` dura 2-3,5 s, quindi rientra in "oltre 1 s" |

**Limiti del controllo:** rispettati (solo K0, cartelle nuove, commit fissato, cocotb 2.0.1, solo 6 uscite).
## Note per il codice (non sono rilievi)
- `runner.py` r. 236-237: le variabili già nell'ambiente **vincono** su `extra_env`. Se la
  variabile è già lì, per `rtl-banco_ts0` va cambiata anche in `os.environ`. Se si sbaglia, ferma tutto il controllo su `Clock.impl`.
- `sonda_tardi` è in P7 ma non nella tabella dei test: va scritto anche lui in `test_pico.py`.
- **Non verificato:** la causa del modo 2; i tempi a macchina libera; altri simulatori; il codice di K0, che non c'è ancora.
## Come ho seguito la skill
- Bersaglio già nominato, sessione lanciata da un altro agente: niente menu, `/office-hours` saltato. Script di avvio e fine non
  lanciati (niente telemetria/onboarding). Lezioni e documenti di prima: nessuno. Ricerca web: non serve, basta il codice installato.
- Ambito tenuto com'è (8 file, deciso nel giro 1). **Architettura:** 0. **Qualità del codice:** 1 (B1). **Test:** 0. **Prestazioni:** 0.
- Forma breve: decisioni, piano di test e compiti solo qui; registro della skill non salvato.
```
chip / guscio -> cocotb -> banco.py -> esito   [★★★ P1-P7]  corsa vuota [★★ P8]  chip al posto del guscio [★★ P9]
misure -> misure.csv -> analisi .py / .awk     [★★] doppio conto, formule scritte     COPERTURA: 5 su 5, buchi critici 0
```
REALITY: premise-table finding 11 premesse controllate, unverified=1 (causa del modo 2) docs/rtl-fpga/cocotb-k0/PIANO.md:114
REALITY: already-done pass nessun test cocotb nel ramo docs/rtl-fpga/cocotb-k0/PIANO.md:27
REALITY: surface-check pass variabile, `Clock.impl` e messaggio di P9 esistono docs/rtl-fpga/cocotb-k0/PIANO.md:91
REALITY: binding-decisions pass solo K0, limiti sui file rispettati docs/rtl-fpga/cocotb-k0/PIANO.md:3
REALITY: numbers finding 13,4 e 20-30 sono di serie diverse (B1) docs/rtl-fpga/cocotb-k0/PIANO.md:115
REALITY: deferred-asks pass K1 e K2 fuori, detto nel piano docs/rtl-fpga/cocotb-k0/PIANO.md:3
REALITY: pr-count pass un lavoro solo docs/rtl-fpga/cocotb-k0/PIANO.md:35

**Decisione ("deciso da Claude, da rivedere"):** B1, correggere la frase. Approval readiness: PASS. **Fuori:** K1, K2, altri simulatori.
## GSTACK REVIEW REPORT
| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| Outside Review | Codex | Independent 2nd opinion | 0 | unavailable | - |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 3 | ISSUES OPEN (not persisted) | 1 issues, 0 critical gaps |

- **VERDICT:** pulito per la regola del progetto (resta 1 basso). Per la skill "ISSUES OPEN": 1 correzione di testo; eng review required. CEO, Design, DX: non fatte.

NO UNRESOLVED DECISIONS
