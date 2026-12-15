# gstack plan-eng-review: correzione dopo il revisore esterno, giro 7

- Skill: gstack `plan-eng-review`, bersaglio: regole delle porte con maschera (H1, J1, resto di K1). Decisioni
  "deciso da Claude, da rivedere".
- Revisore giro 7: **NON PULITO**, 1 ALTO: H1 (parola rimessa insieme) e K1 (una scrittura per corsia) si
  contraddicevano; K1 con `memw` a parola intera sbaglia in silenzio (provato: Verilator `aabb`/`aadd`, K1 `aa22`).

## Difesa

K1 nasceva per il caso di più scrittori, ora rifiutato da L1: con un solo scrittore la forma H1 coincide con Verilator
(prova del revisore). Nessuna difesa per tenere K1: accettato.

## Sezione 1. Architettura

Due forme: (A) campo maschera dentro `memw`; (B, scelta) parola rimessa insieme fuori da `memw` con `mux` per corsia.
B tiene il formato più piccolo (una sola regola di scrittura) e il costo è una lettura a inizio ciclo in più, già
presente in H1. A resta possibile in fase 2 se l'hardware lo chiede (versione nuova del contratto FNX-IR).

## Sezioni 2-4

Qualità: tolta la regola doppia. Test: memoria con maschera 11 e 01 contro Verilator (valori del revisore).
Prestazioni: invariate.

## Completion summary

1 correzione (M1). Unresolved: 0. Va a un revisore nuovo (giro 8, rilettura).
