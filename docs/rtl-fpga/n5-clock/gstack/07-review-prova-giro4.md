# Revisione gstack `review`, giro 4 (full review, `--all-specialists`) della prova N5 passo 1 (18/12/2026)

- **Skill:** gstack `review`, file in `/tmp/gstack/review/` (gstack commit `c2a5f2a`, non installato in `~/.claude`),
  eseguita a mano. Modo "full review" con `--all-specialists`. Letti: `SKILL.md`, `sections/` (preamble,
  full-workflow, review-army, edge-case-audit), `checklist.md`, `references/` (blocker-gate, secondary-flows,
  specialist-dispatch), l'elenco di `specialists/`.
- **Bersaglio:** ramo `claude/agenti`, `git diff 3f567d0 HEAD` (un commit, `a2727f4`): 9 file, 457 righe cambiate
  (342 sono i rapporti 05 e 06). In più lo stato finale di `docs/rtl-fpga/n5-clock/PROVA-DIVISORE.md` e di
  `lab/rtl-fpga/n5-clock/prova-divisore/controesempi/`. Rapporti del giro 3 letti: `gstack/05-*.md`, `gstack/06-*.md`.
  Nessun altro file di `gstack/` letto oltre 01-06.
- **Regola rispettata:** nessun file del repo cambiato tranne questo rapporto. Tutto compilato in `/tmp/g4r`,
  `/tmp/g4j`, `/tmp/g4c` (copia del convertitore); miei programmi e file Verilog in `/tmp/g4s/`. Nessun commit.

## Cosa ho verificato (rifatto da me, Verilator 5.054)

1. **Tabella del buco di Q5 (r. 121-126):** convertitore di oggi su `q.v`, `q2.v`, `qf.v`, `qc.v`: tutti accettati
   (exit 0), e `prova_q.py` dà **5.061 / 5.092 / 5.006** su tutti e quattro (semi 7, 11, 23). Uguale a
   `risultato_q.txt` e `risultato_q2_qf.txt`. Su `qc.v` anche il seme 23 (5.006), che il documento non scrive.
2. **`rsD.v`** (r. 107-108): `prova_rs0.py` dà **5.199 / 5.795 / 5.162**. In un secondo modo (copia del convertitore
   in `/tmp/g4c` con il controllo S8c-bis tolto, `if False:` alla riga 996, più l'interprete FNX-IR vero,
   `/tmp/g4s/interp_rs.py`): **5.199 / 5.795 / 5.162**. Uguale.
3. **`rp.v`** (r. 108-109): mio modello S8c-bis (`/tmp/g4s/modello_rp.py`): **1.409 / 1.214 / 1.797**; copia del
   convertitore più interprete vero: **1.409 / 1.214 / 1.797**. Uguale, in due modi.
4. **"Il convertitore di oggi ferma tutti e quattro per S8c-bis" (r. 110):** `g.v`, `rsC.v`, `rsD.v`, `rp.v` (e
   `rs.v`): tutti fermati con `reset asincrono non preso direttamente da un ingresso di 1 bit ... (S8c-bis)`, exit 2.
   Vero (MISURATO su tutti, non solo su due; vedi rilievo 3).
5. **"Sui sorgenti di PicoRV32 questa forma più stretta trova 0 casi" (r. 130-131):** mio programma indipendente
   (`/tmp/g4s/scan.py`, albero finale di `verilator --json-only` su
   `/home/claude/strumenti/src-picorv32/picorv32.v`, top `picorv32`): 9 blocchi con fronte, 7 variabili scritte con
   `=` in un blocco con fronte, **0 nominate fuori dal loro blocco**. Lo stesso programma trova `r2` in `q.v`,
   `q2.v`, `qf.v`, `qc.v` e `r1` in `rsD.v`, quindi non è un controllo che non vede niente. Vero.
6. **"Rocket passa dalla strada FIRRTL":** `prova_rocket.py` r. 121-122 usa `mlir_da_firrtl` e
   `converti_testo(testo, "firrtl")`; il controllo Q5 è chiamato solo nella strada Verilog (`converti.py` r. 258).
   Vero. "FIRRTL non ha `=`": vero. La specifica FIRRTL (Berkeley EECS-2016-9, §13.2 grammatica e §5.3.1,
   https://www2.eecs.berkeley.edu/Pubs/TechRpts/2016/Archive/EECS-2016-9.pdf) ha come istruzioni solo `wire`, `reg`,
   `mem`, `inst`, `node`, collegamento `<=`, collegamento parziale `<-`, `is invalid`, `when`, `stop`, `printf`,
   `skip`; "later connect ... statements always take priority" vale nell'elaborazione, non è un'assegnazione
   bloccante nel tempo di simulazione. Letta la versione 2016 della specifica (non l'ultima).
7. **Citazioni:** `CONTROLLO.md` r. 273 ("fase 1 chiusa: passa a questo lavoro") e r. 283-284: giuste. Contratto
   FNX-IR §5 (`FNX-IR.md` r. 126): giusto.
8. **Rilievi del giro 3 contro il documento finale** (tabella sotto).

## Cosa NON ho verificato

- L'ultima versione della specifica FIRRTL (letta la 2016, punto 6).
- La parte del documento fuori dal diff (casi 1 e 2, durata): solo letta.
- Che la soluzione rovesciata, scritta davvero nel convertitore, non fermi i test della fase 1: il controllo non
  esiste ancora (il documento lo dice: "da verificare").
- Strade di lettura diverse da filo, `always @*`, funzione e porta (per esempio `task`, nomi gerarchici): non cercate.

## Rilievi del giro 3: sono corretti davvero?

| Rilievo del giro 3 | Esito nel documento finale |
|---|---|
| 05, ALTO: `always @*` (`rsD.v`, `q2.v`) aggira regola e soluzione di Q5 | **Corretto.** Regola tolta dalla v1 (r. 104-112); `q2.v` e `rsD.v` nel repo, numeri rifatti |
| 05, MEDIO: frase "ferma tutti questi casi" sotto `q.v` | **Corretto.** Ora sta nella decisione sul reset (r. 110) e dice il vero (punto 4); piccolo errore di nomi (rilievo 3) |
| 05, BASSO: righe di `CONTROLLO.md` | **Corretto** (r. 151: "r. 283-284", giusto) |
| 06, ALTO R1: `rp.v` | **Corretto.** Regola tolta; `rp.v` nel repo, numeri rifatti in due modi |
| 06, ALTO R2: funzione, `always @*` e porta aggirano la soluzione di Q5 | **In parte.** Soluzione rovesciata e onesta ("non ancora provata"). Ma il caso della porta non è nel repo e la riga di `qc.v` lo descrive male (rilievo 1); i file di prova non distinguono le strade (rilievo 2) |
| 06, BASSO R3: stessa frase del medio 05 | **Corretto** |

**Onestà della soluzione per Q5 (domanda del chiamante):** sì, è presentata onestamente. È detta "non ancora
provata", ha la fonte (i due revisori del giro 3), dice cosa va verificato (test della fase 1 e `.fnx` di PicoRV32
prima e dopo) e ha un piano B. Il dato su PicoRV32 è giusto (punto 5). I due difetti sotto riguardano i file di
prova che il documento indica, non il modo in cui la soluzione è presentata.

## Passi della skill fatti

`~/.claude/skills/gstack/bin/` non esiste (`ls`: "No such file or directory"): **script assente** per ogni
`gstack-*`; ogni passo fatto a mano. Strumento Agent non disponibile: specialisti fatti da me in fila.

| Passo | Cosa dice la skill | Cosa ho fatto |
|---|---|---|
| Preambolo | `gstack-skill-load`, `gstack-skill-start` | script assente; modo degradato (interattivo, niente telemetria) |
| Step 0-1 base e ramo | `gh pr view`, fetch, `gstack-review-log`, `gstack-review-precision select`, `gstack-gate-diff` | base data dal chiamante `3f567d0`; script assenti; diff non vuoto, nessun file non tracciato |
| Step 1.5 piano | `plan-completion.md` | nessun piano legato né `TODOS.md`: "Plan completion audit: not run". Intento dal commit `a2727f4` |
| Step 2 checklist | `checklist.md`, `references/` | letti. **PR type: mixed** (Markdown + `.v` + `.txt`) |
| Step 2.5 bot | `greptile-triage.md` | nessuna PR: saltato |
| Step 3 diff e scansioni | `git diff`, `gstack-gate-diff`, `gstack-banned-terms`, learnings, ricerca web | diff letto tutto. Gate a mano: nessun test, CI o soglia toccati. Script assenti. Ricerca web non servita |
| Step 4 passo critico | checklist passo 1 e 2 | Passo 1: SQL, corse, LLM, shell, enum: non applicabili (nessun codice eseguibile nuovo, solo `.v` e testo); gate integrity: niente allentato. Passo 2: completezza (rilievi 1 e 2), documentazione (rilievi 3 e 4) |
| Step 4.5 specialisti | `gstack-review-precision select --all-specialists`, Agent | script assente; DIFF_LINES = 457 > 200, quindi anche cross-cutting; in fila (sotto) |
| Step 4.7 QA | prove funzionali | fatte a mano: punti 1-5 e prove dei rilievi |
| Step 4.8 casi limite | `gstack-codex-probe`, voce esterna | `command -v codex` vuoto: `CODEX_MODE: not_installed`, voce esterna non disponibile (copertura mancante). Audit Claude inline (sotto) |
| Calibrazione | `gstack-review-precision gate` se CRITICAL ≥ 1 | 0 critici: non serve; rilievi verificati a mano (riga, testo, prova) |
| Step 5 / 5.8 | Fix-First, registro | sola lettura: nessuna correzione; il registro è questo file |

### Specialisti (`--all-specialists`, in fila)

| Specialista | Esito |
|---|---|
| testing | rilievi 1 e 2 (i file di prova non provano le strade che dichiarano) |
| maintainability | rilievi 3 e 4 (nomi di file e descrizione di Q5) |
| security, performance, data-migration, api-contract, state-machines, simplification | NO FINDINGS (nessun programma nuovo; solo `.v` di 8-15 righe e testo) |
| design | non applicabile (niente interfaccia) |
| cross-cutting | stesso rilievo 2: il piano B ("ognuna con un test") con questi file passerebbe anche con il solo controllo sui fili |

### Audit dei casi limite (inline)

- Le uscite `r_o` dei file di prova escono da `r2`, cioè dalla stessa variabile del buco: questo fa scattare un
  controllo sui fili in tutti i file (rilievo 2).
- Variante della porta con valore iniziale sulla porta del sotto-modulo: il convertitore la ferma per Q2; spostato il
  valore nel corpo, passa (rilievo 1).

## Rilievi

### 1. MEDIO — r. 126: `qc.v` è descritto come "porta di un sotto-modulo", ma è un `always @*`; il caso della porta non è nel repo

Testo: `| controesempi/qc.v | porta di un sotto-modulo | 5.061 / 5.092 (semi 7 / 11) | RIPORTATO, revisore esterno giro 3 |`.

Prova: `controesempi/qc.v` r. 6 è `always @* t = r2;` e r. 7 `always @(posedge clk) y <= t;`: è la stessa forma di
`q2.v` (r. 4 `always @* rr = r2;`). Nel rapporto 06 (tabella di R2) `qc.v` è proprio "`always @* t = r2;` poi
`y <= t`"; la porta di un sotto-modulo era `qi.v`, che non è stato copiato nel repo. Ho rifatto il caso della porta
(`/tmp/g4s/qi.v`: `r2` collegato alla porta `d` di un sotto-modulo che lo registra): il convertitore di oggi lo
accetta (exit 0) e dà **5.061 / 5.092 / 5.006** differenze. Quindi il buco della porta è vero, ma nel repo non c'è
un file che lo mostra, e "i test su questi quattro file" (r. 133) provano due volte `always @*` e mai la porta.

Correzione: riga di `qc.v` → "`always @*` in un blocco a parte (stessa forma di `q2.v`)"; aggiungere un file con la
porta (come `/tmp/g4s/qi.v`) e il suo risultato.

### 2. MEDIO — r. 133 e 135-136: i quattro file di prova fanno scattare anche un controllo sui soli fili, quindi non provano le strade che dichiarano

Prova: tutti e quattro i file hanno `assign r_o = r2;` (`q.v` r. 7, `q2.v` r. 8, `qf.v` r. 7, `qc.v` r. 8). Un
controllo che guarda solo i fili (`/tmp/g4s/scan_fili.py`: variabili scritte con `=` in un blocco con fronte e
lette da un `assign`, cioè la proposta del giro 2 che il documento stesso ha scartato) trova `r2` in **tutti e
quattro**. Tolta solo quella riga (`assign r_o = r1;`, file `/tmp/g4s/q2n.v`, `qfn.v`, `qin.v`), il controllo sui
fili non trova **niente**, mentre il convertitore di oggi li accetta e dà ancora **5.061 / 5.092 / 5.006** differenze
(MISURATO su tutti e tre). Il controllo rovesciato (`/tmp/g4s/scan.py`) li trova tutti.

Conseguenza: con questi file un controllo incompleto passa tutti i test. In particolare il piano B (r. 135-136,
"elenco esplicito delle forme di lettura ... ognuna con un test") scritto con il solo filo passerebbe i test di
`always @*`, funzione e porta e lascerebbe il risultato sbagliato in silenzio su `q2n.v`. Non lo voto ALTO perché il
documento presenta la soluzione come "non ancora provata" e da progettare con plan-eng-review: è un difetto del piano
di prova, non un risultato sbagliato già accettato.

Correzione: nei file di prova far uscire `r_o` da `r1` (o toglierlo), così ogni file legge `r2` da una sola strada;
tenere anche i file di oggi.

### 3. BASSO — r. 110-111: "MISURATO su `rs.v` e `rsC.v`" nomina un file che non è fra i quattro

I quattro modi sono `g.v`, `rsC.v`, `rsD.v`, `rp.v` (r. 106-109); `rs.v` non è fra questi. La frase è vera lo stesso:
ho misurato che il convertitore di oggi ferma tutti e quattro per S8c-bis (punto 4), quindi si può scrivere
"MISURATO su tutti e quattro". Nota senza voto: il rapporto 06 (R2, `rf.v`: funzione che legge `r1` scritto con `=`,
5.199 / 5.795 / 5.162) è un quinto modo; "quattro" lo conta come parte di un altro. Non cambia la decisione.

### 4. BASSO — r. 116-117: la descrizione di Q5 dice "letta da un altro blocco", ma il controllo guarda solo i blocchi con fronte

Codice: `converti.py` r. 311-313 ("nominata in un altro blocco con fronte") e r. 315-317 (`con_fronte`). Con la
frase del documento, `q2.v` e `qc.v` (letti da un altro blocco, `always @*`) sembrerebbero fermati, mentre la
tabella subito sotto dice che passano. Correzione: "letta da un altro blocco con fronte". Nella stessa frase "Il
revisore esterno del giro 2 ha trovato ... dei buchi": il giro 2 ha trovato `q.v`; `q2.v`, `qf.v` e la porta sono
del giro 3.

## Esito

```
Pre-Landing Review: 4 issues (0 critical, 4 informational)
  CRITICO 0, ALTO 0, MEDIO 2 (rilievi 1 e 2), BASSO 2 (rilievi 3 e 4)
Gate edits: none detected (0 listed, 0 read; a mano, gstack-gate-diff assente)
Voce esterna (Codex): non disponibile (not_installed): copertura mancante
```

**PULITO** (zero critici, zero alti). I rilievi del giro 3 sono corretti: la regola del reset da registro è fuori
dalla v1, `q2.v`, `qf.v`, `rsD.v`, `rp.v` sono nel repo e tutti i numeri escono uguali rifacendo le prove (`rsD.v` e
`rp.v` in due modi), la frase spostata e le righe sono giuste, il dato su PicoRV32 è vero. La soluzione per Q5 è
presentata onestamente come non provata. Restano due medi sui file di prova: `qc.v` descritto come porta ma è
`always @*` (il caso della porta, vero, manca nel repo), e tutti i file di prova escono anche da un filo, quindi non
distinguono un controllo incompleto da quello rovesciato.
