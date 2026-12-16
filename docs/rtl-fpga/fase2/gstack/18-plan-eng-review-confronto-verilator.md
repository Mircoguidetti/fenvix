# gstack plan-eng-review: T5, confronto diretto del modello C++ con Verilator

- Skill: gstack `plan-eng-review` 1.111.7.0 completa (SKILL.md, sections), in un agente, 16/12/2026, sul piano
  `fase2/CONFRONTO-VERILATOR.md` (commit 83178df). Il registro `gstack-review-log --start` rifiuta un piano senza
  diff ("cannot capture a diff review without a working-tree fingerprint"): l'esito è scritto qui e in REGISTRO-GSTACK.
- Approvazioni dentro la skill (*deciso da Claude, da rivedere*): niente aggiornamento di gstack; /office-hours
  saltato; solo i learnings di questo progetto. Nessuna rientra nei casi 1-5.
- Revisore esterno nuovo (istanza di Claude, solo file e domanda).

## Giro 1
plan-eng-review: **PULITO** (1 MEDIO, 2 BASSI). Revisore esterno: **PULITO** (1 MEDIO, 1 consiglio BASSO). Il
revisore esterno ha provato il piano: adattatore in /tmp sopra `veloce.Macchina`, PicoRV32 contro i due Verilator della
fase 1, 20.000 cicli uguali, hash al ciclo 19.999 uguale a quello della fase 1 (`c682fbf812f528dc`); un bit di
`reg_pc` cambiato al ciclo 299: preso.

| # | Fonte | Voto | Rilievo | Azione |
|---|---|---|---|---|
| 1 | entrambi | MEDIO | la parola cambiata nel file scritto si ferma al caricamento (sha256 del binario), non nel confronto | il guasto cambia il `Programma` dopo `da_file` e chiede una `Differenza` |
| 2 | plan-eng-review | BASSO | nessun controllo di copertura delle uscite (due uscite di PicoRV32 sono già mai strette) | `valuta()` controlla le uscite; guasto (e) |
| 3 | plan-eng-review, esterno | BASSO | i guasti (a), (b) non dicono quale bit: un bit X o un ciclo di reset passerebbero | bit stretti scelti e scritti; la prova controlla nome e ciclo nel messaggio |
| 4 | esterno | BASSO (consiglio) | `valuta()` due volte farebbe due Vcycle | l'adattatore si ferma; guasto (c) |

## Rilettura delle correzioni (revisore esterno nuovo)
**PULITO** (2 BASSI). Ha rifatto con un adattatore in /tmp: (a) `reg_pc` al ciclo 299 preso con 3 bit; (b) `trap` e
`mem_addr` presi, `pcpi_insn` no (giusto escluderla); controllo delle uscite necessario (`confronta` legge solo le
uscite date). Rilievi: il `Programma` tiene le istruzioni decodificate in `p.core[fc]['prog']` e `Macchina` le esporta
nel suo `__init__` (scritto in S5); una parola a caso non sempre dà una differenza (14 su 30): la prova ora usa 30
parole con seme fisso e chiede almeno 10 `Differenza`.

## Seconda rilettura (revisore esterno nuovo)
**PULITO** (1 MEDIO, 2 BASSI): la prova si può fare e prende un modello che ignora le istruzioni cambiate (il
cambio dopo `da_file` arriva al C++). Corretti nel piano: corse da 400 cicli (MEDIO: con 150 cicli 9 differenze);
solo istruzioni non NOP e primo campo nell'ordine v, k, b, a; soglia al 70% del numero misurato nella prima corsa con
Verilator, scritto con il seme. Queste ultime correzioni le rilegge il revisore della revisione del codice (piano
contro codice).
