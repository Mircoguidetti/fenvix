# gstack review (full, --all-specialists): compilatore (`fase2/compilatore/`)

- Skill: gstack `review` 1.111.7.0, "full review" con `--all-specialists`, 16/12/2026 (sessione
  `409-1797396131-141637f0`, log `5981b0d0-7217-4af7-a97a-3e20b4bfbaf1`). Diff `24b6735..ad0c263` (codice
  `dividi.py`, `calendario.py`, `compila.py`, `mgen.py`, prove, piano `COMPILATORE.md` e risultati).
- Specialisti in due agenti: A (correttezza, tempi dell'ISA, testing), B (qualità, prestazioni, API, documenti).
  Codex non installato: il revisore esterno di CLAUDE.md è un'istanza nuova di Claude (solo file e domanda).
- Approvazioni dentro la skill: *deciso da Claude, da rivedere*; nessuna rientra nei casi 1-5.

## Giro 1
Pre-Landing Review: **0 CRITICAL** (A: 3 INFORMATIONAL; B: 2 INFORMATIONAL; circuiti avversari dei revisori, k fino
a 64, tutti uguali all'interprete). Revisore esterno: **PULITO**, 0 CRITICI, 0 ALTI, 0 MEDI, 1 BASSO.

| # | Fonte | Rilievo | Azione |
|---|---|---|---|
| 1 | specialisti | `mgen.py --k N` si fermava con `KeyError: 'scartati'` (la chiave c'è solo quando k si sceglie da solo) | `info.get("scartati", "nessuno: k dato")`; provato con `--k 16` |
| 2 | esterno (BASSO) | `test_compila_fase1.py` contava male: la riga diceva 267 compilazioni uguali | contatore `uguali` a parte; le righe di `F_LARGO` che non stanno a 16 e 32 core vanno in `non_stanno`; ora 266 uguali e 10 che non stanno (264 + 2 di `F_LARGO` a 64 core) |
| 3 | specialisti | memoria per core fissa a 16.384 parole, mentre T1 dice 1 o 2 URAM: una memoria da 32.768 parole (Rocket grande) non si compilava | `parole_per_core(W)` = la memoria più grande arrotondata a URAM, al più 32.768; prova `prova_memoria_da_due_uram` (k = 1 e 2) e guasto "memoria più grande di una URAM rifiutata", preso |
| 4 | specialisti | la scelta di k (`compila(k=None)`) e i limiti R = 2.048 registri e P = 4.096 parole non avevano prova né guasto | prova `prova_scelta_di_k` (4.000 `XOR` in catena con L = 14: k = 1 scartato per parole; 2.200 parole di stato lette tutte: un k scartato per registri) e due guasti ("limite dei registri largo", "limite delle parole largo"), presi |
| 5 | specialisti | il testo di C1 in `COMPILATORE.md` descriveva ancora il filtro "più di P / 2" | testo di C1 riscritto (media > P); stima vecchia dei `NOP` segnata come superata; il cambio della memoria aggiunto ai "Cambi" |

Dopo le correzioni (MISURATO, `fase2/risultati/compilatore.txt` e `m-gen.txt`): 11 prove passate, 29 guasti tutti
presi, 34 casi della fase 1 (266 compilazioni uguali, 10 di `F_LARGO` che non stanno, attese); M-GEN invariato
(k = 8, VCPL 7.729, 300 cicli uguali). Le correzioni vanno a un revisore nuovo (giro 2).
