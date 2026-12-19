# Revisione gstack `review` (modalità full, tutti gli specialisti), giro 5, del ricontrollo di mercato

Data: 19/12/2026. Istanza separata, nuova. Skill: gstack `review` 1.111.7.0 (`/root/.claude/skills/gstack/review`, non
modificata). Letti: `SKILL.md`, `checklist.md`, `references/blocker-gate.md`, `references/secondary-flows.md`,
`references/specialist-dispatch.md`, `sections/preamble.md` (comune), `sections/full-workflow.md`,
`sections/review-army.md`, `sections/edge-case-audit.md` (prima parte: dimensione del diff, Codex, audit Claude) e i 12
file in `specialists/`.

Bersaglio: `lab/rtl-fpga/mercato/ricontrollo/c1_dettagli.awk`, l'unico file di programma cambiato dal giro 4
(`git diff ffc61c0 bcdaa54 -- lab/rtl-fpga/mercato`: 1 file, +3 −1), confrontato con
`ricontrollo/uscita_c1_dettagli_awk.txt`, con `python3 -I ricontrollo/c1_dettagli.py` e con quello che ne dice
`RICONTROLLO.md`. HEAD = `bcdaa54`, albero pulito.

Vincoli rispettati: cambiato solo questo file (e `09-plan-ceo-review-giro5.md`, l'altro rapporto). Non lanciati
telemetria, `gstack-skill-start`, `gstack-*-log`, Codex, `git commit/push/fetch`, né gli altri programmi gstack
(`gstack-gate-diff`, `gstack-review-precision`, `gstack-diff-scope`): i loro passi li ho fatti a mano. Niente rete. Prove
in `/tmp/g5/` (fuori dal repo).

## Scelte della skill (deciso da Claude, da rivedere)

- Fix-First: solo rapporto, nessuna correzione (il compito lo vieta).
- Codex / voce esterna: `CODEX_MODE: disabled` per vincolo del chiamante. **Copertura esterna mancante**, non "pulita".
- Specialisti: tutti forzati (`--all-specialists`, richiesto dal chiamante, anche se il diff è di 4 righe). Questa
  istanza non ha lo strumento per lanciare sotto-agenti: li ho eseguiti io, uno dopo l'altro.
- Piano (Step 1.5): nessun piano legato al ramo; intento preso da `08-review-giro4.md` (rilievo 1) e da `RICONTROLLO.md`
  §7: "ordine della lista in `c1_dettagli.awk`".
- Gate edits: `none`: il diff non tocca test, CI o soglie di controllo.
- Gravità come ai giri 1-4: CRITICO/ALTO = cambia un gruppo, un numero che regge la conclusione o la conclusione; MEDIO =
  numero o affermazione sbagliata, senza effetto sui gruppi; BASSO = tracciabilità, riproducibilità o parole.

PR type: scripts/tooling (awk).

## Il cambio

`c1_dettagli.awk` righe 11-13 (prima una riga sola, `for (a in scelta) ... else piu = piu (piu ? ", " : "") a`):
```
# lista ordinata (il for-in di awk non fissa l'ordine): ordinamento per inserzione, senza programmi esterni
for (a in scelta) if (nf[a] == 1) una++; else { k = ++np; v[k] = a; while (k > 1 && v[k-1] > v[k]) { t = v[k]; v[k] = v[k-1]; v[k-1] = t; k-- } }
for (i = 1; i <= np; i++) piu = piu (i > 1 ? ", " : "") v[i]
```
Correzione richiesta dal giro 4 ("ordinare la lista nell'awk, oppure ... `sort`"): fatta con la prima strada.

## Comandi lanciati (da `lab/rtl-fpga/mercato`, Python 3, mawk 1.3.4 20240123)

| Comando | Uscita | Confronto |
|---|---|---|
| `awk -F';' -f ricontrollo/c1_dettagli.awk dati/gruppi-per-azienda.csv dati/prove.csv` | 0 | `diff` con `uscita_c1_dettagli_awk.txt`: uguale |
| `python3 -I ricontrollo/c1_dettagli.py` | 0 | `diff` con `uscita_c1_dettagli.txt`: uguale; `diff` fra l'uscita Python e quella awk: uguali byte per byte |
| Prova con dati cambiati 1: copia dei dati in `/tmp/g5/mut`, una fonte in più a 12 delle 36 (una ogni tre) | 0 e 0 | awk = Python: 22 con una fonte, 14 con più fonti, stessi 14 nomi nello stesso ordine (compresi "femtoAI (ex Femtosense)", minuscola, in fondo come in Python) |
| Prova con dati cambiati 2: una fonte in più a tutte le 36, aggiunte in ordine inverso | 0 e 0 | awk = Python: 0 e 36, stessa lista ordinata di 36 nomi |
| La stessa prova 2 con l'awk di prima (`git show ffc61c0:.../c1_dettagli.awk`) | 0 | diversa da Python (ordine del `for-in`): la prova vede il difetto corretto |
| Prova 2 con `LC_ALL` C, en_US.UTF-8, it_IT.UTF-8 | 0 | uguale a Python; ma su questa macchina ci sono solo i locale C, C.utf8 e POSIX (`locale -a`), quindi en_US e it_IT ricadono su C: la prova non dice nulla sui locale diversi |

Righe e numeri del documento: 36, 7, 29, 34, 2 (EdgeCortix, Quadric), 37 in `RICONTROLLO.md` righe 96-104 e in
`MERCATO.md` §10-bis: uguali alle uscite.

## Specialisti eseguiti

| Specialista | Esito |
|---|---|
| testing (+ testing-reliability) | NO FINDINGS: l'awk ha il suo secondo modo (Python) e le due prove con dati cambiati sopra mostrano che il nuovo codice ordina come Python e che il vecchio no |
| reliability | NO FINDINGS; note sotto (confronto fra stringhe, casi che oggi non succedono) |
| maintainability | NO FINDINGS: il commento di riga 11 descrive il codice; `k` è riusato (riga 8 e riga 12) ma in blocchi che non si toccano (regola e `END`) |
| security | NO FINDINGS (legge solo due file locali; niente rete, comandi o segreti) |
| performance | NO FINDINGS (ordinamento per inserzione su al massimo 36 nomi) |
| simplification | NO FINDINGS: 2 righe in più per non dipendere da `sort`, scelta detta nel commento; lean already |
| cross-cutting (programma contro documento) | NO FINDINGS sul programma; la frase di `RICONTROLLO.md` che descrive questa correzione è sbagliata ("con `sort`"): è il rilievo 2 di `09-plan-ceo-review-giro5.md`, contato lì e non qui |
| targeted (money, gate, auth, secret) | NO FINDINGS: niente spese, controlli, accessi o segreti |
| data-migration, api-contract, design, state-machines | non applicabili: niente migrazioni, API, interfaccia, macchine a stati |
| edge-case audit inline ("defensive-security and chaos engineer") | note sotto, nessun rilievo |

Checklist, prima e seconda passata: SQL, concorrenza, uscite di LLM, shell injection, enum, gate integrity: non
applicabili o puliti. Completeness Gaps: nessuno (il caso "nessuna azienda con più fonti" stampa "()" come Python).
Repo Conventions: awk come gli altri secondi modi del repo. Controlli prima di "pulito": nessun valore speciale, nessun
effetto collaterale (variabili nuove `v`, `t`, `np` solo in `END`), ordine delle chiamate invariato, nessuna condizione
allargata (il ramo `nf[a] == 1` è lo stesso di prima).

## Rilievi

Nessuno.

## Note senza rilievo

- Il confronto `v[k-1] > v[k]` è fra stringhe (i valori vengono dalle chiavi dell'array). La norma POSIX dice che awk
  confronta le stringhe con l'ordine del locale; Python usa i codici dei caratteri. Con un awk che segue il locale e un
  locale come en_US, nomi con la minuscola (per esempio "femtoAI") potrebbero finire in un altro posto rispetto a Python.
  Oggi non cambia nulla: la lista vera ha 2 nomi, tutti e due con la maiuscola (EdgeCortix, Quadric), e ogni ordine li
  mette uguali. Non ho potuto provarlo: su questa macchina c'è solo mawk e nessun locale oltre C/C.utf8/POSIX.
- Restano le note del giro 4, che il cambio non tocca: un'azienda senza fonte valida finirebbe fra quelle "con più fonti"
  (ora almeno compare per nome nella lista); un file vuoto farebbe slittare il contatore `f`. Oggi nessuno dei due casi
  succede (controllato al giro 4 e di nuovo qui: 36 aziende, tutte con almeno una fonte).
- L'uscita salvata `uscita_c1_dettagli_awk.txt` non è cambiata nel commit: giusto, perché la lista era già "EdgeCortix,
  Quadric".

## Esito

```
PR type: scripts/tooling
Pre-Landing Review: No issues found.
Gate edits: none detected (0 listed, 0 read; a mano, gstack-gate-diff non lanciato)
Codex: disabled (vincolo del chiamante) — copertura esterna mancante
EDGE-CASE AUDIT (inline): NO FINDINGS (note sopra)
SPECIALIST REVIEW: 0 findings (0 critical, 0 informational) from 10 specialisti eseguiti inline
PR Quality Score: 10/10
Simplification: lean already — nothing to cut.
```

**PULITO** sul metro richiesto (0 CRITICO, 0 ALTO). Conteggio **C 0 / A 0 / M 0 / B 0**.
La correzione del giro 4 è giusta: l'awk rifà byte per byte l'uscita salvata, è uguale a Python, e con dati cambiati
(14 e 36 nomi) ordina come Python mentre la versione di prima no. L'unico difetto trovato è nella frase che descrive la
correzione in `RICONTROLLO.md` (dice `sort`), contato nel rapporto `09`.
