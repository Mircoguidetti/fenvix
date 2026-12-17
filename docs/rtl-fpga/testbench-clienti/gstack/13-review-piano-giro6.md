# Review gstack, giro 6: correzioni dei bassi del giro 5 (diff `987b851..b2f7122`)

Skill: gstack `review` (gstack 1.111.7.0, non aggiornato: l'avviso 1.112.1.0 è stato ignorato come chiesto), modalità
"full review" con `--all-specialists`, non interattiva. Ramo `claude/agenti`, commit rivisto `b2f7122`, base `987b851`.
Data 17/12/2026. Ai punti di scelta: raccomandazione presa, *deciso da Claude, da rivedere* (domande su telemetria e
learnings fra progetti saltate: avrebbero cambiato la configurazione di gstack, vietato).

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (rilanciato in `/tmp/g6`):** `costo_parte2.py` e `costo_parte2.awk` danno le stesse due righe di
  `risultato_costo_parte2.txt`; `calendario_tre_passi.py` e `.awk` danno lo stesso `risultato_calendario_tre_passi.txt`;
  la regola della riserva in `lab/rtl-fpga/piano-v4/costi_v4.py` (catene: `eur(p*h)`, 16 h a sintesi, senza `* 1.10`);
  la somma non arrotondata (3.818,1621 + 29,0022 = 3.847,1643 €); il calendario di `piano-v4/calendario.py` con F4.1
  allungata di 0 / 3 / 3,5 / 10 / 10,5 giorni; ISA.md righe 1-6 e 175, il controllo di versione nel modello di
  riferimento; ricerca degli stessi numeri vecchi (3.850,06, 31,90, "3 g di margine di F4.1") in tutto il repo.
- **NON verificato:** il revisore esterno (un'altra istanza di Claude) e i 10 specialisti in agenti separati non sono
  partiti da qui: in questa sessione non c'è lo strumento Agent e il comando `claude` del container non è autenticato
  ("Claude Code isn't signed in inside this container"). Codex non è installato. Gli specialisti li ho applicati io
  nello stesso passaggio (vedi sotto): non sono indipendenti. Il revisore esterno va lanciato da chi mi ha chiamato.

## Step 0-1.5: base e ambito

- Base: `987b851` (data nel compito). `DIFF_LINES: 361` (330 sono il rapporto del giro 5, `12-plan-eng-review-piano-giro5.md`).
- `REVIEW_MODE: multi-agent (--all-specialists)`. `Dispatching 10 specialists: security, data-migration, api-contract,
  design, performance, state-machines, testing, maintainability, simplification, cross-cutting.` Lancio in agenti:
  **non possibile** (sopra); eseguiti in linea.
- Piano legato al ramo: nessuno (niente PR, niente `docs/designs/`). Plan completion audit: not run (no plan is bound
  to this branch and no docs/designs/ file matches). Intento preso dal messaggio del commit e dal rapporto del giro 5.

```
Scope Check: CLEAN
Intent: correggere i 4 bassi del giro 5 (costo piano B parte 2, voci fuori tetto, nome ISA v2, margine di F4.1)
Delivered: 3 frasi del piano cambiate, programma del costo in Python e awk con risultato salvato, etichetta del calendario
Diff read: full (8 file, 10 hunk)
Undeclared behavior changes: none
```

## Step 3.5: scansioni

- `GATE_SUMMARY: listed=0 eligible=0 inspected=0 unread=0 tagged={} unmatched=8` → nessun file di test o CI.
- Termini vietati: nessuna lista. Classi di approvazione: non controllate (`origin/987b851` non risolvibile, il repo
  non ha `.gstack/approval-classes.json`). Commenti di bot: nessuna PR.
- Controllo segreti sul diff (chiavi, token, `.env`, credenziali): nulla.

## Step 4: controllo delle quattro correzioni

PR type: mixed (doc + script Python/awk).

1. **Costo del piano B della parte 2 — giusto.** `costi_v4.py` conta le catene come `eur(p[i]*h)` con 16 h a sintesi e
   senza il `* 1.10` dei tetti di fase (righe 36-43). `costo_parte2.py` fa lo stesso: 0,8064 $/h × 16 h / 1,0855 × 1,22
   = 14,50 € a sintesi, 29,00 € per due; tetto 3.818,16 → 3.847,16 € (anche senza arrotondare: 3.847,1643). Controprova
   con un dato già nel piano: 72,51 € per 5 sintesi / 5 = 14,50 €. Prima era 31,90 € (= 29,00 × 1,10), cioè il +10%
   dei tetti; il vecchio 3.850,06 non resta in nessun file. "Nel caso peggiore no" resta vero: 713,80 € è già il caso
   peggiore della fase 3, una sintesi in più lo supera.
2. **Voci fuori tetto — giusto.** Le prove su FPGA della 5b sono "da chiedere con la 5b" (PIANO r. 494) e le ore in
   più di C6 "con il sì di Mirco" (r. 456): nessuna delle due è nella tabella della sezione 7. La frase nuova lo dice.
3. **Nome della versione ISA — giusto nella sostanza, con un basso (rilievo B1).** ISA.md r. 3-5: dal primo
   utilizzatore (fase 3) ogni cambio alza la versione; la fase 3 parte al giorno 17,5 e la regola serve alla parte 2 in
   F3.1 (giorno 18-28,5), quindi il cambio alza davvero la versione. La frase nuova toglie il doppio uso di "ISA v2".
4. **Margine di F4.1 — giusto.** Prova con `calendario.py` e F4.1 allungata: +3 g → F4.2 resta a 47,0; +3,5 g → F4.2
   parte a 47,5, fine del progetto ferma a 86,5; +10 g → fine 86,5; +10,5 g → fine 87,0. Quindi 3 g prima di spostare
   F4.2 e 10 g prima di spostare la fine, come scrive il piano e l'etichetta nuova del calendario.

Sideways sweep: nessun altro file cita i numeri vecchi; il commento di `calendario_tre_passi.py` r. 7 ("3 g di margine
verso F4.2") era già esatto.

### Rilievi

**B1 — BASSO (confidenza 8/10) `docs/rtl-fpga/PIANO-v4.md:394` — "v1.1" non è una versione che il contratto può
scrivere.**
Prova: ISA.md r. 5 dice che la versione è il campo `isa` del JSON del programma; ISA.md r. 175: "`isa` (= 1)"; il
modello di riferimento accetta solo interi:

```
lab/rtl-fpga/fase2/motore/modello_rif.py:59
        if type(doc.get('isa')) is not int or doc['isa'] != 1:
```

e i tre compilatori scrivono `'isa': 1` (`in_fila.py:110`, `compila_fpga.py:147`, `compila.py:151`). Una versione
"1.1" quindi non esiste nel campo: il cambio "corri da solo" diventerà `isa` = 2, cioè proprio il numero che il piano
usa come nome ("ISA v2") per lo scambio sovrapposto. Inoltre la frase rimanda alla "sezione 5", che dice solo "ogni
modifica alza la versione" e non parla di 1.1. La frase nuova ("ISA v2 resta il nome... prende il numero dopo")
evita l'errore di lettura, quindi niente costo né calendario cambia: per questo è BASSO.
Correzione proposta: "Il cambio alza la versione (campo `isa` = 2, ISA.md r. 5); nel piano "ISA v2" resta il nome
dell'ISA dello scambio sovrapposto, che quando arriva prende il numero dopo (`isa` = 3)".

Nient'altro di provato. Note senza voto (non sono errori): `costo_parte2.py` e `.awk` ripetono a mano il tetto 3818.16
e il cambio invece di leggerli da `costi_v4.py` (se il tetto cambia, vanno rifatti insieme; oggi i valori sono uguali);
l'awk legge una colonna diversa per nome ma usa la stessa formula, come gli altri gemelli awk del repo.

## Step 4.5: specialisti (in linea, non in agenti separati)

| Specialista | Esito |
| --- | --- |
| security | NO FINDINGS (nessun segreto, nessun input esterno; i programmi leggono solo il listino nel repo) |
| data-migration | NO FINDINGS (nessuno schema) |
| api-contract | NO FINDINGS (nessuna API) |
| design | NO FINDINGS (nessuna interfaccia) |
| performance | NO FINDINGS (due file da poche righe) |
| state-machines | NO FINDINGS (`gstack-state-matrix detect`: SCOPE_STATE_MACHINE=false) |
| testing | NO FINDINGS (il secondo modo in awk fa da controllo; rilanciato, uguale) |
| maintainability | NO FINDINGS da difetto; nota sul 3818.16 ripetuto (sopra) |
| simplification | Simplification: lean already — nothing to cut. |
| cross-cutting | B1 (stesso rilievo del passaggio principale) |

SPECIALIST REVIEW: 1 finding (0 critical, 1 informational) from 10 specialists (in linea). PR Quality Score: 9,5/10.

## Step 4.7: QA esplorativa (smoke)

| Prova | Comando | Atteso | Esito |
| --- | --- | --- | --- |
| 001 | `python3 costo_parte2.py` | uguale a `risultato_costo_parte2.txt` | pass |
| 002 | `awk -F, -f costo_parte2.awk ../dati/listino-14-12/prezzi_price_list_api.csv` | stesse righe | pass |
| 003 | `python3 calendario_tre_passi.py` | uguale al risultato salvato, etichetta nuova | pass |
| a mano | `calendario.py` con F4.1 +0/+3/+3,5/+10/+10,5 g | 3 g verso F4.2, 10 g verso la fine | pass |
| a mano | somma non arrotondata da `costi_v4.py` | 3.847,16 € | pass |

Prove registrate con `gstack-qa-evidence` in `/tmp/g6/qa` (verdetto `pass`, nessuna aperta).

## Step 4.8: audit dei casi limite

EDGE-CASE AUDIT (inline): NO FINDINGS da difetto. Unico caso trovato: se la riga `m7i.4xlarge` mancasse dal listino,
l'awk stamperebbe 0,00 senza errore (il Python invece si ferma con KeyError); il listino è un file fisso nel repo e la
riga c'è (riga 3), quindi non succede: non è un rilievo. L'audit in un agente separato (richiesto da
`--all-specialists`) non è partito per lo stesso motivo degli specialisti.
CODEX_MODE: not_installed — Codex not installed; outside coverage unavailable.

## Pre-Landing Review

Pre-Landing Review: 1 issue (0 critical, 1 informational) — INCOMPLETE per gstack (specialisti e audit non in agenti
separati, nessuna voce esterna).

- [INFORMATIONAL] (confidence: 8/10) docs/rtl-fpga/PIANO-v4.md:394 — "v1.1" non esprimibile nel campo intero `isa`;
  rimando alla sezione 5 che non lo dice (B1, voto BASSO). Fix proposto sopra; non applicato (compito: solo rapporto).

Gate edits: none detected (0 listed, 0 read; patterns: RH-1,RH-3,RH-4,RH-12,RH-13,RH-14,RH-15,RH-16; unlisted idioms: none)

## Esito del giro 6

- Rilievi per voto: CRITICO 0, ALTO 0, MEDIO 0, BASSO 1 (B1).
- Le quattro correzioni del giro 5 sono giuste e non rompono altro (programmi rilanciati, numeri e calendario
  controllati contro `costi_v4.py`, `risultato_calendario.txt`, ISA.md).
- **Esito: PULITO** (zero critici e alti provati). Il basso B1 va corretto o scritto con il motivo, e la correzione
  ripassa da un revisore nuovo.
- Revisore esterno: **non lanciato da questa sessione** (niente Agent, `claude` non autenticato, niente Codex). Per la
  regola di CLAUDE.md il giro non è finito finché il chiamante non fa girare un'altra istanza di Claude con solo i file e
  la domanda.
