# 03: plan-eng-review sul piano di K0 (cocotb), giro 2 (23/12/2026)

- **Skill:** gstack `plan-eng-review` 1.113.3.0, non modificata (`SKILL.md`, `sections/review-sections.md`). Revisore nuovo.
- **Bersaglio (fisso):** `docs/rtl-fpga/cocotb-k0/PIANO.md`, sha256 `b200ff47…7204`, non ancora nel ramo (HEAD 8db71281).
- **Prove mie:** `/tmp/rev-piano2-gstack/`, un processo alla volta, con gli eseguibili del giro 1. cocotb 2.0.1.
  Nessun file del repository cambiato tranne questo rapporto. Niente commit.

## Esito: PULITO

| Critici | Alti | Medi | Bassi |
| --- | --- | --- | --- |
| 0 | 0 | 2 | 4 |

Le prove e la formula scritte rispondono alle due domande. I due medi sono frasi che finirebbero sbagliate nei risultati:
non cambiano il numero di K0.
## Rilievi
### M1. MEDIO (sicurezza 8/10): "modo 2 − modo 1" non è il nostro modello che rallenta
- **Riga 112-113:** "La differenza "modo 2 − modo 1" si scrive a parte: quanto rallenta il nostro **modello software**
  quando gli gira accanto Python". Il giro 1 diceva "causa: non l'ho dimostrata". Il piano l'ha scritta come un fatto.
- **Prova (MISURATO):** ho cronometrato il motore da dentro (`pre2.c`: dalla prima scrittura degli ingressi all'ultima
  lettura delle uscite), 100.000 cicli, 8 coppie a ordine alternato (`scomp.txt`, `scomp2.txt`, `conti.py`).

| Per ciclo | Senza cocotb al guscio | Con cocotb al guscio | Differenza |
| --- | --- | --- | --- |
| dentro il motore | 61,8 µs (`gus-base`) | 63,3 µs | +1,5 µs, segno misto (5 su, 3 giù) |
| fuori dal motore | 54,9 µs (cocotb sul chip) | 68,3 µs | **+13,4 µs, 8 volte su 8** |

- Quindi rallenta soprattutto quello che sta **fuori** dal motore: cocotb, Python e il resto del simulatore. È il contrario
  della frase. Il perché (forse la cache del processore) **non l'ho verificato**; i tempi assoluti ballano, il segno no.
- **Effetto:** `RISULTATI.md` direbbe la causa sbagliata. Resta giusto non mettere il modo 2 su lr10.
- **Correzione:** scrivere "quanto costa in più la stessa corsa quando accanto c'è il nostro modello software; nelle prove
  del giro 2 l'aumento è quasi tutto fuori dal motore, causa non dimostrata".
### M2. MEDIO (10/10): "quello che un cliente ha di serie" vale solo con Verilator, GHDL e NVC
- **Riga 118-119:** "si usa quello che un cliente ha di serie con il runner di cocotb, cioè `COCOTB_TRUST_INERTIAL_WRITES=1`
  e clock in C++".
- **Prova nel codice:** `runner.py` mette 1 solo nelle classi `Ghdl` (r. 1076), `Nvc` (r. 1219) e `Verilator` (r. 1460).
  `Icarus`, `Questa`, `Riviera`, `Xcelium`, `Vcs` e `Dsim` no. `Makefile.inc` r. 135-139 fa lo stesso: per gli altri `?= 0`.
  Con 0 il clock è in Python (`clock.py`, `"gpi" if _trust_inertial else "py"`).
- **Quanto conta (MISURATO, 3 coppie da 100.000 cicli sul chip, chip compreso):** con 1: 42 / 61 / 62 µs; con 0:
  109 / 135 / 130 µs. Medie 55 e 125 µs. Con la formula di lr10, viaggio 0: **1,79 contro 1,45**.
- **Effetto:** per un cliente con Questa, VCS o Xcelium la riga lr10 sarebbe probabilmente troppo buona (il costo con 0
  l'ho misurato in Verilator, non lì). Con Verilator il numero di K0 è giusto.
- **Correzione:** scrivere "di serie con Verilator (e GHDL, NVC); con gli altri simulatori il valore è 0 e il costo più che
  raddoppia", e metterlo nei limiti. Consigliata una corsa di contorno sul chip con 0: circa 1-2 minuti (STIMATO).
### B1. BASSO (9/10): `gus-solo_clock` non ha una formula
- **Riga 113-114:** "`gus-solo_clock` dice quanta ne resta senza Python a ogni ciclo", senza dire che cosa si toglie.
- **Correzione:** (`gus-solo_clock` − `gus-base`) − (`rtl-solo_clock` − `rtl-base`), diviso 621.533. Si può fare anche se lì il
  chip è fermo in reset: il motore costa uguale (67,3 µs in reset, 67,4 al lavoro, 4 corse per parte, MISURATO).
### B2. BASSO (9/10): `misura.py` si ferma da solo se parte subito dopo le prove
- **Riga 53:** "`misura.py` non parte se il carico della macchina è sopra 0,5". Il carico è una media che scende piano.
- **Prova (MISURATO, `carico-fermo.txt`):** dopo una mia sola corsa per volta era 1,62 e ci ha messo circa 90 s a scendere a
  0,50. Dopo 4 prove insieme servono circa 2 minuti (STIMATO). Se `rifai.sh` fa prove e poi misure, si ferma sempre.
- Il carico scritto "prima di ogni corsa" conta la corsa precedente: mentre lanciavo solo i miei processi leggevo 1,2-2,0.
- **Correzione:** aspettare (al massimo 5 minuti) invece di fermarsi. Per i disturbi c'è già la regola del 15%.
### B3. BASSO (9/10): P9 accetta qualunque fallimento
- **Riga 89:** "fallisce: prova che l'eseguibile "guscio" non è il chip". La regola sul messaggio (r. 94) nomina solo P3 e P4.
- **Controesempio (MISURATO):** il **chip**, lanciato con il firmware mancante, fallisce anche lui (`FileNotFoundError`): P9
  andrebbe bene con il chip davanti. Per il guscio `results.xml` dice solo "Simulator shut down prematurely".
- **Correzione:** P9 vale solo se nel log c'è "guscio: manca +FNXM".
### B4. BASSO (10/10): l'elenco "Legge" è incompleto
- **Riga 37-38:** mancano file che il piano usa: `lab/rtl-fpga/testbench-clienti/velocita.py`, `STIMA.md` e
  `g0-u0/risultati/traccia.txt`. Ci sono tutti al commit 7e39d9e0, quindi basta aggiungerli.

## I rilievi del giro 1 sono corretti davvero?

| Rilievo | Nel piano adesso |
| --- | --- |
| gstack A1, esterno 2 (quale modo vale) | sì: modo 1. La spiegazione aggiunta è sbagliata (M1) |
| gstack M1, esterno 1 (`get_results`) | sì: un solo `testcase` senza `<skipped>`, più P8 |
| gstack M2 (sonda) | sì: 307.385, riletto nei log del giro 1 su chip e guscio (vecchio 307.385, nuovo 0) |
| gstack M3, esterno 4 (`solo_clock`) | sì: `Timer` unico, `resetn` a 0, formula |
| esterno 3 (impostazione) | sì, fissata e controllata. La ragione scritta è troppo larga (M2) |
| gstack B1, esterno 7 (`banco_discesa`) | sì. Provato anche **sul guscio**, che mancava: tutti i valori giusti |
| gstack B2, B3, esterno 5, 6, 8 | sì. Restano B2 e B3 di questo giro |

**Limiti del controllo:** rispettati (solo K0, cartelle nuove, commit fissato, versione 2.0.1, solo 6 uscite).
**Non verificato:** la causa di M1; i tempi interi a macchina libera; altri simulatori; il codice di K0, che non c'è ancora.
## Come ho seguito la skill
- Bersaglio già nominato: niente menu. Sessione `spawned`, telemetria spenta. Lezioni e documenti di prima: nessuno.
  `/office-hours` saltato (regola `spawned`). Ricerca web non fatta: basta il codice installato.
  **Voce esterna della skill: non disponibile** (Codex non c'è).
- Scope Challenge: ambito tenuto com'è (8 file, deciso nel giro 1). **1. Architettura:** M1. Forma tenuta: `picorv32` come
  modulo principale, invece di un modulo `tb` attorno. **2. Qualità del codice:** B1, B4. **3. Test:** B3. **4. Prestazioni:** M2, B2.
- Scostamenti: registro delle decisioni in forma breve; piano di test e lista JSONL non salvati, contenuto qui.

```
chip / guscio -> cocotb -> banco.py -> esito   [★★★ P1-P7] valori giusti e gusci rotti   [★★ P8] corsa vuota
                                               [GAP B3] P9 non guarda il motivo
misure -> misure.csv -> analisi .py/.awk       [★★] doppio conto   [GAP B1] formula di gus-solo_clock
COPERTURA: 4 strade su 6, 2 buchi. Buchi critici: 0 (nessuno cambia in silenzio il numero di K0)
```

REALITY: premise-table finding 8 premesse controllate, unverified=1 (causa del modo 2) docs/rtl-fpga/cocotb-k0/PIANO.md:113
REALITY: already-done pass nessun test cocotb nel ramo docs/rtl-fpga/cocotb-k0/PIANO.md:26
REALITY: surface-check finding il valore di serie dipende dal simulatore docs/rtl-fpga/cocotb-k0/PIANO.md:119
REALITY: binding-decisions pass solo K0, limiti sui file rispettati docs/rtl-fpga/cocotb-k0/PIANO.md:3
REALITY: numbers pass modo 1 e valori attesi tornano docs/rtl-fpga/cocotb-k0/PIANO.md:108
REALITY: deferred-asks pass K1 e K2 fuori, detto nel piano docs/rtl-fpga/cocotb-k0/PIANO.md:3
REALITY: pr-count pass un lavoro solo docs/rtl-fpga/cocotb-k0/PIANO.md:35

**Decisioni e compiti ("deciso da Claude, da rivedere"):** M1, M2, B1, B4: correggere il testo del piano. B2: `misura.py` aspetta.
B3: `prove.py` guarda il messaggio. Tutto prima del codice, circa 5 minuti (STIMATO). Approval readiness: PASS.
**Fuori:** K1, K2, altri simulatori. **Riusato:** guscio, banco, gusci rotti di G0. **TODOS:** nessuno. **In parallelo:** no.

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 0 | - | - |
| Outside Review | Codex | Independent 2nd opinion | 0 | unavailable | - |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 2 | ISSUES OPEN | 6 issues, 0 critical gaps |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | - | - |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | - | - |

- **OUTSIDE COVERAGE:** Codex non disponibile, nessuna copertura esterna qui.
- **VERDICT:** pulito per la regola del progetto (0 critici, 0 alti). Per la skill "ISSUES OPEN": 6 correzioni piccole; eng review required.

NO UNRESOLVED DECISIONS
