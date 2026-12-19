# Revisione gstack `review` (modalità full, tutti gli specialisti), giro 7, del ricontrollo di mercato

Data: 19/12/2026. Istanza separata, nuova. Skill: gstack `review` 1.111.7.0 (`/root/.claude/skills/gstack/review`, non
modificata). Letti: `SKILL.md`, `checklist.md`, `references/blocker-gate.md`, `references/secondary-flows.md`,
`references/specialist-dispatch.md`, `sections/preamble.md` (comune), `sections/plan-completion.md`,
`sections/full-workflow.md`, `sections/review-army.md`, `sections/edge-case-audit.md`, `sections/shared-code-reuse.md`
e i 12 file in `specialists/`.

Bersaglio: le correzioni del giro 6, commit 1320013 (HEAD, ramo `claude/agenti`, albero uguale al commit),
`git diff 483ed91 1320013 -- docs/rtl-fpga/mercato docs/rtl-fpga/piano-b-uvm lab/rtl-fpga/mercato`: 23 file, +541 −103.
Cambi ai dati: `dati/github-esito.csv` riga 3 (FuriosaAI: verilator e sim_comm da 1 a `n`, resta cocotb), di
conseguenza `dati/prove.csv` (−2 righe), `dati/gruppi-per-azienda.csv` (FuriosaAI B → C1), `dati/github-controllo.md`,
`ricontrollo/fonti-verificate.csv` (2 righe cambiate, 1 nuova); un programma cambiato (`ricontrollo/campione.py`);
10 uscite salvate rifatte; testo in `MERCATO.md`, `RICONTROLLO.md`, `piano-b-uvm/STIMA.md`.

Vincoli rispettati: cambiato solo questo file (e `13-plan-ceo-review-giro7.md`, l'altro rapporto). Non lanciati
telemetria, `gstack-skill-start`, `gstack-*-log`, Codex, `git commit/push/fetch`. Lanciati in sola lettura:
`gstack-review-precision select`, `gstack-gate-diff` (scrive solo il suo elenco in `/root/.gstack/projects/.../gate-diff/`,
fuori dal repo), `gstack-banned-terms`, `gstack-state-matrix detect`, `gstack-diff-scope`. Prove in `/tmp/g7/`.

## Scelte della skill (deciso da Claude, da rivedere)

- Base: 483ed91 (data dal chiamante); niente `git fetch` (vincolo). Base coverage: locale.
- Fix-First: solo rapporto, nessuna correzione (il compito lo vieta).
- Codex / voce esterna: non lanciata per vincolo del chiamante. **Copertura esterna mancante**, non "pulita".
- Specialisti: `gstack-review-precision select --all-specialists` → "Dispatching 10 specialists: security,
  data-migration, api-contract, design, performance, state-machines, testing, maintainability, simplification,
  cross-cutting." Questa istanza non ha lo strumento per lanciare sotto-agenti: li ho eseguiti io, uno dopo l'altro, sul
  diff intero. Anche l'audit dei casi limite è fatto in linea. (Il selettore conta 1.171 righe perché guarda tutto il
  repo da 483ed91; nelle tre cartelle del compito sono 644.)
- Piano (Step 1.5): "Plan completion audit: not run (no plan is bound to this branch and no docs/designs/ file
  matches)". Intento preso dal messaggio del commit 1674534 e dai rilievi del giro 6 (`11-…`, `12-…`,
  `revisore-esterno.md` giro 6).
- Gravità come ai giri 1-6: CRITICO/ALTO = cambia un gruppo, un numero che regge la conclusione o la conclusione, **senza
  che il testo lo dica**; MEDIO = numero o affermazione sbagliata, o file in contraddizione fra loro; BASSO =
  tracciabilità, riproducibilità o parole. Nel metro di gstack sono tutti INFORMATIONAL: nessun difetto di codice.

PR type: mixed (Markdown, CSV e un programma Python).

Not applicable (PR type: mixed, nessun soggetto nel diff): SQL & Data Safety, Race Conditions, LLM Output Trust
Boundary, Shell Injection (nessun `subprocess`/`os.system`), Async/Sync Mixing, Column/Field Name Safety, LLM Prompt
Issues, Time Window Safety, Timing-Dependent Tests, Keyboard-Count Test Loops, Type Coercion, View/Frontend,
Distribution & CI/CD, Approval Classes. Enum Completeness: il valore nuovo è un gruppo che cambia (B → C1), non un
valore nuovo; i consumatori di `gruppo` (`piccoli.py`/`.awk`, `estrapola.py`/`.awk`, `c1_*`, `campione.py`) rifatti:
uscite uguali a quelle salvate.

## Scope Check

```
Scope Check: REQUIREMENTS MISSING
Intent: applicare la regola "esempi non contano" a FuriosaAI (B -> C1), rifare tutti i conti, correggere i rilievi del giro 6
Delivered: github-esito.csv cambiato, prove/gruppi/uscite rifatte, MERCATO.md e RICONTROLLO.md aggiornati, fonti spostate nel file di lab/, campione.py, STIMA.md
Plan items (da fonti di ripiego): 8 DONE (R3 applicata; conti rifatti; 7 delle 15; file delle fonti spostato e corretto; §8 sulla prova UVM; 4-8 minuti e 08:40; totale di STIMA.md; "C1 82" ora scritto come totale di prima), 1 PARTIAL ("MERCATO.md aggiornato in ogni numero": resta il 25, rilievo 1), 1 NOT DONE (secondo annuncio di FuriosaAI senza indirizzo, rilievo 4)
Diff read: full (23 file, tutti i blocchi)
Undeclared behavior changes: campione.py stampa ora "C1 fuori: 81" mentre i dati hanno 82 C1 fuori dalla Cina (voluto, ma spiegato solo nel codice: rilievo 3)
```

Gate edits: none detected (0 listed, 0 read; patterns: RH-1,RH-3,RH-4,RH-12,RH-13,RH-14,RH-15,RH-16; unlisted idioms:
none). Banned terms: none (nessun elenco nel repo).

## Controlli chiesti dal chiamante

### Gli 11 comandi di `MERCATO.md` §9 (tranne la ricerca GitHub)

Copia del commit in `/tmp/g7/repo` (`git archive 1320013`), comandi di §9 righe 376-386 lanciati da
`lab/rtl-fpga/mercato` della copia, uscita 0 per tutti, poi `cmp` con i file del repo:

| File rifatto | Esito |
|---|---|
| `dati/aziende-tutte.csv`, `dati/prove.csv`, `dati/gruppi-per-azienda.csv` | uguali byte per byte |
| `calcoli/uscita_gruppi.txt`, `uscita_gruppi_senza_sponsor.txt`, `uscita_gruppi_awk.txt` | uguali |
| `calcoli/uscita_velocita.txt`, `uscita_velocita_awk.txt` | uguali |
| `calcoli/uscita_costo.txt`, `uscita_costo_awk.txt` | uguali |
| `calcoli/uscita_piccoli.txt`, `uscita_piccoli_awk.txt` | uguali |

### I programmi di `ricontrollo/` (comandi scritti in testa a ogni file)

| Comando | Esito |
|---|---|
| `python3 -I ricontrollo/c1_dettagli.py` | uguale a `uscita_c1_dettagli.txt` |
| `awk -F';' -f ricontrollo/c1_dettagli.awk dati/gruppi-per-azienda.csv dati/prove.csv` | uguale a `uscita_c1_dettagli_awk.txt` |
| `awk -F';' -f ricontrollo/c1_emulatore.awk dati/gruppi-per-azienda.csv \| sort` | uguale a `uscita_c1_emulatore.txt` (46 e 36) |
| `python3 -I ricontrollo/campione.py` | uguale a `uscita_campione.txt` (stesso campione del 19/12: la riga che toglie FuriosaAI funziona) |
| `python3 -I ricontrollo/conta_d1_github.py` e `conta_d1_github.awk` | uguali (70 e 7) |
| `python3 -I ricontrollo/costo_terzo.py` | uguale |
| `python3 -I ricontrollo/estrapola.py` e `estrapola.awk` | uguali (15, 27,6, 82, 150,8, 52, 27, 67, 68) |
| `python3 -I ricontrollo/intervalli.py` e la riga awk del commento | 73,5% tutti e due |
| `python3 -I ricontrollo/terzo_modo.py` e `--senza-sponsor` | uguali; `--per-azienda`: 280 su 280 nello stesso gruppo di `gruppi-per-azienda.csv` |

In più: `gruppi.awk -v SENZA_SPONSOR=1` dà A 6, B 10, C1 84, C2 18, come `gruppi.py --senza-sponsor`.

### Formati

| File | Controllo | Risultato |
|---|---|---|
| `dati/prove.csv`, `dati/gruppi-per-azienda.csv`, `ricontrollo/fonti-verificate.csv` | `csv.reader` con `;` | 769 × 6, 281 × 11, 38 × 6: tutte le righe uguali |
| `dati/github-esito.csv` | `csv.reader` e `awk -F';'` | 8 righe da 10 campi, 7 da 11, 2 da 12; la riga 3 (FuriosaAI) passa da 10 a 11 campi per un `;` nuovo nella citazione (osservazione 1) |
| `RICONTROLLO.md` §7, tabella dei giri | `awk -F'\|'` | 6 righe, 6 campi tutte |
| `docs/rtl-fpga/mercato/ricontrollo/fonti-verificate.csv` (il file sbagliato del giro 5) | `ls` | cancellato: giusto |
| Segreti nel diff | `grep` di token, chiavi, password | nessuno |

### Coerenza fra file

| Cosa | Dove | Risultato |
|---|---|---|
| Gruppi | `MERCATO.md` §3 righe 142-150 contro `uscita_gruppi.txt` | uguali (A 7, B 11, C1 83, C2 17, D1 156, D2 6) |
| Strumenti | `MERCATO.md` §2 righe 112-117 contro `uscita_gruppi.txt` righe 12-18 | uguali (Verilator 15, VCS & co. 24) |
| VCS & co. in §7 | `MERCATO.md` riga 309 "per nome lo nominano 25" contro `uscita_gruppi.txt` riga 16 `sim_comm;24` | **diversi** (rilievo 1) |
| UVM in A e B | `MERCATO.md` riga 308 "9 di queste" | 9 (awk): giusto |
| Incasso | `MERCATO.md` righe 68, 330-331 contro `uscita_piccoli.txt` | 0,80 / 2,4 / 4,8 M$: giusti |
| Elenco di B | `MERCATO.md` righe 156-157 contro `uscita_gruppi.txt` ultima riga | stesse 11 aziende |
| Soglie e tassi | `RICONTROLLO.md` righe 92-99 contro `uscita_estrapola.txt` | uguali |
| C1 senza emulatore | `RICONTROLLO.md` righe 106-116 contro `uscita_c1_emulatore.txt` e `uscita_c1_dettagli.txt` | uguali (82, 36, 46, 37, 7, 29, 34) |
| Prova per mutazione | `RICONTROLLO.md` riga 32 "C1 58 ... resta a 81" | oggi 59 e 82 (rilievo 2) |
| Campione | `uscita_campione.txt` riga 1 "C1 fuori: 81" contro `uscita_gruppi.txt` "C1;82" | diversi, voluto ma non detto nell'uscita (rilievo 3) |
| FuriosaAI nei file di dati | `github-esito.csv` riga 3, `github-controllo.md` riga 18, `fonti-verificate.csv` righe 21 e 38, `prove.csv` | tutti dicono "Verilator no / non conta", resta cocotb: coerenti |
| Esiti del giro 6 | `RICONTROLLO.md` riga 141 contro `11-…`, `12-…`, `revisore-esterno.md` | uguali (0/0/3/3, 0/0/3/4, 0/0/1/4) |
| Totale di `STIMA.md` | righe 10-24 | 17,5-27,5 h: giusto |

### Da dove esce ogni numero nuovo

| Numero | Fonte | Esito |
|---|---|---|
| 18, 15, B 11, C1 83 / 82, 24 | `uscita_gruppi.txt` (Python e awk) e `uscita_terzo_modo.txt` | giusti, tre modi |
| 7 su 15 | elenco di A+B fuori dalla Cina da `gruppi-per-azienda.csv` | giusto |
| 0,80-2,4 M$, 4,8 M$ | `uscita_piccoli.txt` e `_awk.txt`; a mano 18 × 44.620 e 18 × 133.860 | giusti |
| 27,6, 150,8, 12,7%, 12,6, 27, 68 | `uscita_estrapola.txt` e `_awk.txt`; a mano (vedi `13-plan-ceo-review-giro7.md`) | giusti |
| 46 | `uscita_c1_emulatore.txt` | giusto |
| "nessuna altra prova di Verilator" per FuriosaAI | `gh search code verilator --owner furiosa-ai`: 32 risultati, tutti negli esempi di `cocotbext-fcov` o nel repo DVCon che li usa; WebFetch dell'annuncio "senior": Verilator non nominato | giusto |

## Specialisti (eseguiti in linea, uno per uno)

| Specialista | Esito |
|---|---|
| security | NO FINDINGS: solo indirizzi pubblici e citazioni, nessun segreto; `campione.py` legge solo file del repo |
| data-migration | 1 rilievo: la traccia del secondo annuncio manca nel file delle fonti (rilievo 4); il cambio di `github-esito.csv` è propagato a tutti i file derivati (rifatti: uguali) |
| api-contract | NO FINDINGS: nessuna interfaccia; formato di `github-esito.csv` invariato nelle colonne lette (osservazione 1) |
| design | NO FINDINGS: nessuna interfaccia grafica |
| performance | NO FINDINGS: programmi su file di centinaia di righe |
| state-machines | NO FINDINGS: `gstack-state-matrix detect` → `SCOPE_STATE_MACHINE=false` |
| testing | 1 rilievo: la prova per mutazione citata non è rifatta sui dati nuovi (rilievo 2); i due modi di ogni conto girano e coincidono |
| maintainability (consiglio) | 2 rilievi: numero vecchio in `MERCATO.md` §7 (rilievo 1); uscita di `campione.py` con un'etichetta che non dice più il vero (rilievo 3) |
| simplification (consiglio) | NO FINDINGS: la modifica a `campione.py` è una condizione in più su una riga |
| cross-cutting | nessun rilievo nuovo oltre ai 4 (cercati: altri file che citano i numeri vecchi; solo righe datate "prima di R3" e `STIMA.md` riga 13, la stima scritta prima) |

Audit dei casi limite (in linea, "defensive-security and chaos engineer"): `campione.py` toglie FuriosaAI per nome; se
il nome cambiasse in `gruppi-per-azienda.csv`, il filtro non toglierebbe nulla e il campione cambierebbe. Oggi il
`cmp` con l'uscita salvata se ne accorge, quindi non è un guasto silenzioso: osservazione 2, non rilievo. Il `;` nuovo
in `github-esito.csv`: nessun programma perde dati (osservazione 1). Codex: non lanciato (vincolo del chiamante);
copertura esterna mancante.

## Rilievi

Pre-Landing Review: 4 issues (0 critical, 4 informational). Nel metro del progetto: 0 CRITICO, 0 ALTO, 1 MEDIO, 3 BASSO.

### 1. MEDIO (INFORMATIONAL, confidenza 9/10) `MERCATO.md:309` — "per nome lo nominano 25", il dato è 24

- Cosa dice: righe 308-309, "fuori dalla Cina 89 aziende su 116 con fonte nominano UVM (9 di queste sono anche nei
  gruppi A e B), che in pratica gira su un simulatore a pagamento (STIMATO; per nome lo nominano 25)".
- Prova: `lab/rtl-fpga/mercato/calcoli/uscita_gruppi.txt` riga 16 `sim_comm;24;0;116;3` (rifatto: uguale);
  `MERCATO.md` riga 115 "24 / 116"; `RICONTROLLO.md` riga 127 "VCS & co. nominati 24". Il diff del giro 6 ha cambiato
  la riga 308 ("10" → "9") ma non la 309. `RICONTROLLO.md` righe 175-176 dice "`MERCATO.md` aggiornato in ogni numero".
- Effetto: nessuno sulla conclusione; due numeri diversi per la stessa cosa nello stesso documento, e una frase di
  `RICONTROLLO.md` non vera.
- Correzione proposta: riga 309 "per nome lo nominano 24".

### 2. BASSO (INFORMATIONAL, 8/10) `RICONTROLLO.md:32` — la prova per mutazione ha i numeri di prima di R3

- Cosa dice: "rotta la regola UVM in una copia di `prove.py`, `gruppi.py` scende a C1 58, `terzo_modo.py` resta a 81".
- Prova: stessa mutazione del giro 2 (`03-plan-ceo-review-giro2.md` riga 40, `prove.py` riga 60 ridotta a `('1',)`)
  rifatta in `/tmp/g7/mut` sui dati di oggi: `gruppi.py` → `C1;59;1;60`, `terzo_modo.py` → `C1;82;1;83`.
- Correzione proposta: dire che è la prova del giro 2 (prima di R3) e aggiungere i numeri di oggi (59 contro 82).

### 3. BASSO (INFORMATIONAL, 8/10) `lab/rtl-fpga/mercato/ricontrollo/uscita_campione.txt:1` — "C1 fuori: 81" mentre i dati ne hanno 82

- Cosa dice: l'uscita salvata stampa `C1 fuori: 81; D1 fuori: 99`; `campione.py` riga 11 toglie FuriosaAI e la riga 13
  stampa `len(c1)` con l'etichetta "C1 fuori".
- Prova: `uscita_gruppi.txt` riga 4 `C1;82;1;83`; `RICONTROLLO.md` §5 "delle 82 C1 fuori dalla Cina". Il motivo (rifare
  lo stesso campione estratto dalle 81 C1 del 19/12) è scritto solo nel commento di `campione.py` righe 9-10 e in
  `RICONTROLLO.md` riga 181, non nell'uscita né in §3 riga 67, dove il campione è descritto.
- Effetto: nessuno sui numeri (il campione è lo stesso, `cmp` uguale); chi legge solo l'uscita vede 81 contro 82.
- Correzione proposta: stampare "C1 fuori al 19/12 (senza FuriosaAI): 81" e rifare `uscita_campione.txt`, oppure una
  frase in §3 riga 67.

### 4. BASSO (INFORMATIONAL, 8/10) `RICONTROLLO.md:62` — il secondo annuncio di FuriosaAI non ha indirizzo nei file (rilievo 6 del giro 6, non corretto né motivato)

- Cosa dice: righe 61-64, "gli annunci di FuriosaAI (furiosa.ai, 'Design Verification Engineer' e 'Senior Design
  Verification Engineer', https://...-4005781201) nominano UVM, cocotb ed emulazione, non Verilator".
- Prova: `grep -rn "4005782201" docs lab` fuori da `gstack/`: nessuna riga; `ricontrollo/fonti-verificate.csv` riga 38
  ha solo l'annuncio "senior", con UVM e cocotb, senza la squadra "Emulation". Il rilievo 6 di `11-…` e di `12-…` non è
  nell'elenco "Rilievi del giro 6, corretti" (`RICONTROLLO.md` righe 174-181) e non ha un motivo scritto.
- Il contenuto è giusto: WebFetch della pagina "senior" oggi: UVM, cocotb, "Emulation"; Verilator non c'è.
- Correzione proposta: una riga in `fonti-verificate.csv` per `https://furiosa.ai/career/hardware-design-verification-engineer-4005782201`
  e "squadra Emulation" nella riga 38; oppure scrivere in §7 perché no.

### Osservazioni (non sono rilievi)

1. `dati/github-esito.csv` riga 3: il `;` in "non contano; resta cocotb" non è fra virgolette, quindi la riga ha un
   campo in più. Nessun effetto: `prove.py` (righe 68-78) legge solo le colonne degli strumenti, `fonte` e `data`;
   `terzo_modo.py` riga 81 riattacca i campi in più alla citazione. Altre 8 righe del file erano già così. Volendo, `,`
   al posto di `;`.
2. `campione.py` toglie FuriosaAI per nome: dipende dal nome scritto in `gruppi-per-azienda.csv`. Il confronto con
   l'uscita salvata se ne accorgerebbe. Un'alternativa più solida è salvare l'elenco del campione (c'è già in
   `fonti-verificate.csv` e `campione-d1.csv`).

## Esito

**PULITO** sul metro richiesto (0 CRITICO, 0 ALTO). Conteggio **C 0 / A 0 / M 1 / B 3**.

I dati e i programmi sono giusti: i 12 file dei comandi di §9 e le 12 uscite di `ricontrollo/` escono uguali byte per
byte su una copia; i gruppi sono uguali in tre modi per tutte le 280 aziende; la correzione di FuriosaAI è propagata in
ogni file di dati. Restano un numero vecchio nel testo (rilievo 1) e tre dettagli di tracciabilità (rilievi 2-4).

Step 5.8: `gstack-review-log` non lanciato (vincolo del chiamante): risultato non salvato nel registro di gstack
(not persisted). Record che sarebbe stato scritto: status `issues_found`, critical 0, informational 4, completed false
(specialisti eseguiti in linea, non come sotto-agenti; voce esterna mancante), converged true (nessuna modifica),
cycles 0.
