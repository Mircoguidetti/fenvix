# gstack plan-eng-review: T9, istruzioni x86 di Verilator per ciclo RTL

- Skill: gstack `plan-eng-review` 1.111.7.0 completa, in un agente, 16/12/2026, sul piano `fase2/ISTRUZIONI-VERILATOR.md`
  (commit 7c9cd22). Revisore esterno nuovo. Approvazioni (*deciso da Claude, da rivedere*): niente aggiornamento,
  office-hours saltato, learnings come sono.

## Giro 1
plan-eng-review: **NON PULITO** (1 ALTO, 1 MEDIO, 4 BASSI). Revisore esterno: **PULITO** (3 MEDI, 2 BASSI). Il revisore
della skill ha fatto un prototipo: Rocket piccolo 15.438 istruzioni per ciclo, PicoRV32 1.965, MMIO letta da `rootp`.

| # | Fonte | Voto | Rilievo | Azione |
|---|---|---|---|---|
| 1 | skill | ALTO | S2 non controllava il binario misurato; "non si può senza VPI" falso (la memoria si legge da `rootp`) | controllo nello stesso binario, da `rootp` |
| 2 | esterno | MEDIO | la linearità non prende un modello che non gira | prova 1 = impronta uguale con e senza callgrind; linearità solo informazione |
| 3 | esterno | MEDIO | controllo 0xC0FFEE01 mai provato sul 64 core (stessa pila per 64 hart) | controllo del 64 core = hash dei 300 cicli della fase 1 o confronto P1 |
| 4 | esterno | MEDIO | confronto con lr10 non onesto ("come Parendi" oltre la fonte, maglia, versioni) | S5: per core e ordine di grandezza, differenze scritte, scelte X nostre |
| 5 | skill, esterno | MEDIO/BASSO | forchetta di S3 sbagliata (11,2 × 10^9 misurato) | forchetta dalla CPU, indicativa |
| 6 | skill | BASSO | finestra che contiene la fine del programma | N2 = 10.000 per i Rocket a 1 core |
| 7 | skill | BASSO | "-O3" ambiguo (Verilator e C++) | due opzioni scritte |
| 8 | skill | BASSO | nel PicoRV32 conta anche il banco (2,2%) | due numeri: processo e sola `eval` |
| 9 | esterno | BASSO | reset a metà del banco della fase 1 non fatto | scritto con il motivo |

## Giro 2
plan-eng-review: **NON PULITO** (1 ALTO, 1 MEDIO). Revisore esterno nuovo: **NON PULITO** (1 ALTO, lo stesso).

| # | Fonte | Voto | Rilievo | Azione |
|---|---|---|---|---|
| 1 | entrambi | ALTO | il controllo del 64 core con l'hash della fase 1 non si può fare (reset a metà, maschere di due modelli, nomi FNX-IR, FNX-IR prima di C0); l'impronta della sola MMIO non distingue un `main` senza clock | impronta con i registri di ogni core da `rootp`, confrontata con un solo modello VPI della fase 1 per 1.200 cicli; guasto senza clock anche sul 64 core |
| 2 | skill | MEDIO | memoria del confronto P1 sul 64 core (9,75 GB in fase 1) | un solo modello VPI, da solo; memoria scritta e misurata |
Verificato dal revisore: finestra 2.000-10.000 dentro il programma (fine fra 10.700 e 10.800 sul piccolo, 11.815 sul grande).

## Giro 3
plan-eng-review: **PULITO** (1 MEDIO, 2 BASSI). Revisore esterno nuovo: **PULITO** (2 BASSI). Provato dal revisore della
skill: registri del Rocket piccolo da `rootp` al ciclo 1.200 identici a quelli via VPI del modello della fase 1; senza
clock tutti 0; 64 core: modello VPI da solo 139 MB, header `-O3` con i 64 `wb_reg_pc`.
Corretti: nomi anche negli header del ripiego B e conteggio dei core (MEDIO); Verilog di PicoRV32; titolo; impronta
anche al ciclo 1.200; "2 eval per ciclo". Queste correzioni le rilegge il revisore della review del codice di T9.
