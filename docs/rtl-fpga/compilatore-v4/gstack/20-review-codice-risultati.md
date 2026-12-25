# Review delle correzioni del giro 9 (compilatore v4, giro 10, 24/12/2026)

Skill gstack `review` completa (v1.114.1.0, `225af300`), "full review" con `--all-specialists`, su `git diff a5e90ee0 53cc8cdd` di `lab/rtl-fpga/compilatore-v4` e
`docs/rtl-fpga/compilatore-v4`. In questa versione della skill lo specialista è uno solo, `cross-cutting`: l'ha fatto un'altra istanza di Claude, che non ha scritto il codice.
Il passo principale l'ha fatto chi ha scritto le correzioni. Codex non è installato: al suo posto il revisore esterno (`20b-revisore-esterno.md`). La skill è stata letta dai file: niente installato, niente telemetria.

**Esito: PULITO. Critici 0, alti 0, medi 0, bassi 0.** Il revisore esterno dello stesso giro ha trovato 2 alti che questa review non ha visto: vale il suo NON PULITO.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato:** `golden.py` (560 uguali), `coverage_check.py rules`; 147 chip a caso dello specialista (112 compilati e uguali all'interprete, 35 che non ci stanno davvero) e circa 780 di chi scrive (nessun programma sbagliato,
  nessun rifiuto ingiusto per le parole); le prove rifatte e i 352 cambiamenti a macchina su `dividi4` (`risultati/`).
- **NON verificato:** la divisione fra le FPGA quando le memorie non ci stanno, e la lunghezza del programma quando tante memorie piccole finiscono nello stesso core. I nostri chip a caso avevano poche istruzioni per memoria e
  memorie poche per FPGA: è per questo che i due alti del revisore esterno sono passati.
