# review (full, tutti gli specialisti) su EMULATORI.md e conti (19/12/2026)

- **Skill:** gstack `review` versione 1.0.0 (contratto v1, preambolo condiviso `e9d45b034bd7`), modalità "full review"
  con `--all-specialists`.
- **File della skill letti per intero:** `/root/.claude/skills/gstack/review/SKILL.md`, `checklist.md`,
  `references/blocker-gate.md`, `references/secondary-flows.md`, `references/specialist-dispatch.md`,
  `sections/preamble.md`, `sections/plan-completion.md`, `sections/full-workflow.md`, `sections/review-army.md`,
  `sections/edge-case-audit.md`, `sections/shared-code-reuse.md`, `sections/manifest.json`, e i 12 file di
  `specialists/` (api-contract, cross-cutting, data-migration, maintainability, performance, reliability, security,
  simplification, state-machines, targeted, testing, testing-reliability).
- **Bersaglio:** commit `ea2bb190` (`git show ea2bb190 --stat`): 5 file, 290 righe aggiunte:
  `docs/rtl-fpga/mercato/emulatori/EMULATORI.md` (149), `lab/rtl-fpga/mercato/emulatori/conti.py` (44), `conti.awk` (35),
  `uscita.txt` (31), `uscita_awk.txt` (31). Base del diff: il genitore `ea2bb190^` (non `origin/main`: il compito chiede
  quel commit).
- **NON lanciato, e perché:** `gstack-skill-start`, telemetria, `gstack-review-log --start/--finish`,
  `gstack-learnings-log`, Codex (`gstack-outside-voice`, `gstack-codex-probe`), `git fetch` (vietati dal compito);
  `gstack-gate-diff`, `gstack-review-precision`, `gstack-banned-terms`, `gstack-specialist-stats`,
  `gstack-next-version` (non lanciati: possono scrivere file di stato; il compito permette di scrivere solo i due
  rapporti). Agent tool non disponibile in questa istanza: gli specialisti sono stati applicati **in linea**, uno per
  uno, nello stesso thread (non in sotto-agenti separati): copertura indipendente degli specialisti **mancante**.
  QA esplorativa (Step 4.7): non pertinente (nessuna app), al suo posto eseguiti i comandi del documento.
  Domande interattive saltate: raccomandazione scelta, **deciso da Claude, da rivedere**.
  **Revisore esterno di CLAUDE.md: non lanciato da questa istanza** (non ho l'Agent tool): va lanciato da chi ha
  avviato questo lavoro.
- **Esito: NON PULITO. 0 CRITICO, 3 ALTO, 3 MEDIO, 1 BASSO** (stesse cause del rapporto `01-plan-ceo-review.md`,
  qui ritrovate dalla revisione del diff; nessun rilievo in più solo sul codice).

## Step 1.5 — Scope Check

```
Scope Check: CLEAN
Intent: verificare la tesi "emulatori sempre occupati" con fonti e conti (messaggio del commit ea2bb190)
Plan: nessun piano legato al ramo (nessun docs/designs/ cambiato); intento preso dal commit
Delivered: un documento di mercato e due programmi di conto con le loro uscite
Plan items: n/a
Diff read: full (5 file, 5 blocchi)
Undeclared behavior changes: none (nessun codice di prodotto toccato)
```

PR type: **mixed** (Markdown sotto `docs/` + Python/awk sotto `lab/` = application). Quindi tutte le categorie della
checklist girano.

## Step 4 — Passata critica (checklist)

Comandi eseguiti:
```
$ cd lab/rtl-fpga/mercato/emulatori
$ python3 conti.py > /tmp/gs1/a.txt; awk -f conti.awk > /tmp/gs1/b.txt
$ diff /tmp/gs1/a.txt uscita.txt      -> vuoto
$ diff /tmp/gs1/b.txt uscita_awk.txt  -> vuoto
$ diff /tmp/gs1/a.txt /tmp/gs1/b.txt  -> vuoto
```
I due programmi danno lo stesso risultato e coincidono con le uscite salvate. La mediana è presa giusta in tutti e due
(`ric[len(ric)//2]` su 9 valori = 5º; `r[int(k/2)+1]` = 5º). I 9 ingressi della tabella DVCon coincidono con la
fonte (tabella I letta con WebFetch).

Pass 1: SQL, concorrenza, uscita di LLM, shell injection (Python senza `subprocess`/`eval`), completezza di enum,
gate (nessun test, CI, soglia toccata): **non applicabile**, nessun rilievo. Pass 2: nessun async, nessun ORM, nessun
frontend, nessuna CI. **Completeness Gaps:** il conto che regge la conclusione del §1 punto 3 manca (rilievo R1).
**Repo Conventions:** coppia `.py` + `.awk` con uscite salvate: è la convenzione del repo (MERCATO.md, ANALISI.md).

## Step 4.5 — Specialisti (in linea, vedi sopra)

| Specialista | Esito |
|---|---|
| testing / testing-reliability | 1 rilievo: il conto per test che il documento usa a parole non è nei programmi (R1) |
| maintainability | 1 rilievo: commento e riga di `conti.py:40-41` ("sviluppatori per emulatore") presentano un'ipotesi come dato (R2) |
| reliability | 3 rilievi sulla correttezza delle conclusioni e delle citazioni (R1, R3, R4/R5) |
| security | NO FINDINGS (nessun segreto: `grep -niE "key|token|secret|password"` sui 5 file non dà nulla di sensibile) |
| performance, data-migration, api-contract, state-machines, design | NO FINDINGS (nessun soggetto nel diff) |
| simplification | NO FINDINGS (programmi di 35-44 righe, nessuna struttura in più) |
| targeted (money/gate/auth/secret) | NO FINDINGS (nessun codice che paga o fa da cancello) |
| cross-cutting | 1 rilievo: fonte citata che non contiene la frase (R7) |

Shared-code: nessuna proposta (i due programmi sono il "secondo modo" voluto da CLAUDE.md, non un duplicato da unire).

## Step 4.8 — EDGE-CASE AUDIT (inline)

Caso limite cercato: "che cosa succede alla conclusione quando l'unità di misura cambia (ora → test; sistema intero →
blocco di capacità)". Trovato R1. Caso "fonte ambigua letta come certa": trovato R2. Caso "una sola misura" contro "tre
misure": trovato R3. Codex: non lanciato (vietato) → copertura esterna mancante, non "pulito".

## Rilievi

### R1 — ALTO — `EMULATORI.md:59-61`, `:40` (e manca in `conti.py`): costo per ora usato come costo per test
- **Prova (comando eseguito):** `/tmp/gs1/costo_test.py` e `/tmp/gs1/costo_test.awk` (stesse uscite):
  ```
  solo f2: emulatore/noi per test, solo software = 0.29-1.67
  solo f2: emulatore/noi per test, software+hardware = 0.34-5.00
  f2 + prezzo medio 23: emulatore/noi per test, solo software = 0.12-0.68
  f2 + prezzo medio 23: emulatore/noi per test, software+hardware = 0.14-2.04
  ```
  Ingressi: 228-571 $/h (documento §2), velocità emulatore 21,6-50,4 volte il nostro traguardo (`ANALISI.md:50`, citato
  dal documento a `:57`), 15,84 $/h e prezzo medio 23 $/h (PREZZI.md), capacità 2,5-50 M$ (documento §2) ammortizzata in
  5-7 anni (SemiAnalysis: "5-7 year depreciation"). Per lo stesso test l'emulatore non costa "molto di più": con il solo
  software e il nostro prezzo medio costa meno (0,12-0,68 volte noi). Inoltre Palladium Cloud vende capacità "a blocchi
  di 32 M porte" (PREZZI.md §2.3, DICHIARATO): l'ora di sistema intero non è l'unità giusta per un sottosistema.
- **Correzione:** aggiungere il punto 7 "costo per test" a `conti.py` e `conti.awk`; nel §1 punto 3 sostituire "la
  differenza di costo è grande" con "per test, con i numeri pubblici, l'emulatore costa 0,12-2 volte noi (STIMATO): la
  porta è il tempo d'accesso (coda, compilazione, banco), non il costo".

### R2 — ALTO — `EMULATORI.md:41`, `:94`, `conti.py:40-41`: "Sbagliato" e "2,5 sviluppatori per emulatore" non seguono dalla fonte
- **Prova:** Synopsys (WebFetch, testo esatto dato dallo strumento): "Etched deployed 16 units of ZeBu Server 5 for
  complete Sohu chip emulation"; "enabling 40 software developers to use the ZeBu hardware". La fonte non dice 16
  emulatori separati; `ANALISI.md:84` nel repo lo legge "Etched usa 16 emulatori per Sohu intero". Dividere 40 per 16
  presuppone 16 posti indipendenti, che nessuna fonte letta dice.
- **Correzione:** verdetto "Non deciso dalla fonte"; in `conti.py` punto 5 scrivere "per unità, solo se le unità
  lavorano separate (non detto dalla fonte)".

### R3 — ALTO — `EMULATORI.md:62-65` e `:139` contro `:141`: "una sola misura, S_c, decide da sola"
- **Prova:** il documento stesso (`:141`) rimanda il "posto in mezzo" alle "tre misure di ANALISI.md punto 3";
  `ANALISI.md:79-81`: "Nessuna delle tre cose è dimostrata". S_c ne copre una; R1 mostra che il costo non segue da S_c.
- **Correzione:** "S_c più le tre misure di ANALISI.md §1 punto 3 e un prezzo di affitto dell'emulatore".

### R4 — MEDIO — `EMULATORI.md:64`: soglia 2,2 è di S, non di S_c
- **Prova:** `MERCATO.md:251` (paragrafo "Gruppi A e B", Verilator): "serve S ≥ 2,2"; `MERCATO.md:293`: "pareggio ...
  S_c = 1,58 a prezzo 0 e a S_c = 2,43 al prezzo medio".
- **Correzione:** "S_c sopra 2,43 (1,58 a prezzo 0)".

### R5 — MEDIO — `EMULATORI.md:53`: S_c "da 1,3 a 11,5" taglia la parte bassa della fonte
- **Prova:** `MERCATO.md:281` "0,76-0,83", `:287` "S_c 0,90-0,91", e le righe G 2,30 "1,20-1,66".
- **Correzione:** "da 0,76 a 11,5 (1,3-11,5 con G = 20,6)".

### R6 — MEDIO — `EMULATORI.md:38` e tabella §2 riga 1: "50 M$ ... da un cliente" è un esempio ipotetico
- **Prova:** SemiAnalysis (testo esatto dato dallo strumento): "Once a customer installs $50M of Palladium systems,
  four forces lock them in for the life of the hardware."
- **Correzione:** togliere la riga o scrivere "esempio della fonte"; "costano milioni" resta vero con "$2-3M in annual
  software licensing" e "$3-5M annual software/maintenance fees per system".

### R7 — BASSO — `EMULATORI.md:111-113`: la pagina Wilson 2024 linkata non contiene le frasi
- **Prova:** WebFetch della pagina: "It doesn't call UVM 'the predominant standard' ... says nothing about emulation
  adoption for designs above 1 billion gates" (è solo l'indice del rapporto).
- **Correzione:** citare il PDF con la pagina, o etichettare "di seconda mano, non letto".

## Verifica delle citazioni (quelle che tornano)

5,55 (`MERCATO.md:252`); 21,6-50,4 (`ANALISI.md:50`); 800 M$ Etched (`ANALISI.md:42`); 15,84 (`PREZZI.md:79`);
2,40 $/h (`PREZZI.md:116`); 15 su 19 e 1,4-2,1× (`STIMA.md:19,30`); C8 non verificato e §3.2 (`REVISIONE.md:104-110,172`);
P3 in `PIANO-v4.md` §9 voce 10; DSim fino al 1/9/2026 (`MERCATO.md:378`). Fonti web che tornano: Cadence (frase su
Palladium Cloud, "tens of thousands", 59% del 2016, stampato 08/19), arXiv 2604.15073 (3 frasi, Università della
Florida, 16/04/2026), Rizzatti, Mentor/SemiEngineering 2016, Synopsys 2024 ("3X more capacity"), webinar startup,
ESNUG 522 e 580, Altair-Metrics 1/7/2024, tabella DVCon (9 righe; 128× di Face Recognition non torna, come dice il
documento).

## Pre-Landing Review

```
Pre-Landing Review: 7 issues (0 critical, 7 informational nella scala gstack)
Voti del progetto: 0 CRITICO, 3 ALTO (R1, R2, R3), 3 MEDIO (R4, R5, R6), 1 BASSO (R7)
NEEDS INPUT: R1-R7, correzioni proposte sopra, non applicate (il compito vieta di toccare EMULATORI.md e i conti)
Gate edits: none: nessun test, CI o soglia nel diff (gstack-gate-diff non lanciato, vedi intestazione)
```
Nella scala gstack nessun rilievo è CRITICAL (non rompe un test né la produzione); nella scala del progetto R1-R3 sono
ALTO perché cambiano una conclusione data al fondatore. Stato: **NON PULITO, revisione completa in linea; copertura
esterna (Codex, revisore esterno) mancante**.
