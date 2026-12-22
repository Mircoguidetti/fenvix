# Banco UVM con N agenti: revisione gstack `review`, giro 6 (22/12/2026)

**Bersaglio:** le correzioni dopo il giro 5, `git diff 47e76e88 72f31847 -- lab/rtl-fpga/g0-u0/agenti` (4 file, +34
−8: `RISULTATI.md`, `alterna_agenti.sh`, `analisi_alterna.py`, `analisi_alterna.awk`). L'ho letto insieme ai file
interi di `lab/rtl-fpga/g0-u0/agenti/` e ai dati in `risultati/`. Ho letto anche i rapporti dei giri prima, da
`17-review-agenti-giro1.md` a `26-revisore-esterno-agenti-giro5.md`. La cartella di lavoro è uguale a `72f31847`.

**Domande:**
1. Le correzioni risolvono i rilievi del giro 5 (`25-review-agenti-giro5.md`, `26-revisore-esterno-agenti-giro5.md`)?
2. Ogni numero nuovo è vero (rifatto dai CSV) e ha l'etichetta giusta?
3. Il codice cambiato in `analisi_alterna.py` e `analisi_alterna.awk` è giusto e rifà i file salvati?
4. Ci sono errori nuovi?

## Esito: PULITO

**0 CRITICO, 0 ALTO, 0 MEDIO, 2 BASSO** (scala del progetto).

- **BASSO 1** (`RISULTATI.md` r. 34-35 e 57): il BASSO 1 esterno del giro 5 è corretto solo in "Cosa resta NON
  verificato". Nella risposta in breve restano "43-58%", "18-21 µs con un agente, 63-68 con 8", "6,5-6,8 µs per
  agente", e in "Su un'altra CPU" resta "con 1 copia 1,15 volte". Sono tutti numeri di una sola sessione. Con l'altra
  sessione salvata fanno 29-66%, 18-24 e 59-68 µs, 5,1-6,8 µs per agente e 1,15-1,42 volte.
- **BASSO 2** (`RISULTATI.md` r. 81-84 e 230-232): i tre numeri nuovi che reggono "uguali entro il rumore" non escono
  da nessun programma salvato in `agenti/`. Sono "5 ripetizioni su 10", "0,6-0,8%" e l'intervallo al 95% "da circa
  −4% a +13%". Vengono dai programmi dei revisori in `/tmp/rev25/calc/c1.py` e `/tmp/rev26/calc/s.py`, che sono
  file temporanei. La regola del progetto chiede un programma salvato con i dati. I numeri sono giusti: li ho rifatti
  io.

**I rilievi del giro 5 sono risolti**, tranne una parte del BASSO 1 esterno, che è il BASSO 1 di questo giro (tabella
sotto). Il MEDIO (lo stesso per gstack e per l'esterno) è risolto.

Ho rifatto ogni numero nuovo con un conto mio (`/tmp/rev27/calc/c.py`), e tornano tutti: 28,6-30,3%; 5 su 10; 0,988
e 0,991; 0,6-0,8%; da −4% a +13%; dispari 0,950 e 0,935 e pari 1,078 e 1,012; 29-66%; 14%; 1,15 e 1,42; 3,0 e 0,87
minuti. Le due analisi cambiate rifanno i quattro file salvati. Con i CSV rotti saltano l'N senza ripetizioni valide e
lo scrivono.

## Come ho seguito la skill

Ho seguito a mano `/root/.claude/skills/gstack/review/SKILL.md` in modalità full con `--all-specialists`. Ho letto
questi file:
- `sections/preamble.md` e `sections/full-workflow.md` (passi 3-5.8). La revisione è in sola lettura, quindi niente
  Fix-First e nessuna modifica.
- `sections/plan-completion.md`. Nessun piano è legato al ramo, quindi l'intento viene dai rilievi del giro 5 e dal
  messaggio del commit `72f31847`.
- `sections/review-army.md`, `sections/edge-case-audit.md` e le liste degli specialisti in `specialists/`.
- `../qa/sections/scope.md`, `exploratory.md` e `system-functional.md`. La superficie è "funzionale": script a riga di
  comando e analisi.

Come checklist ho usato quella attiva stampata da `gstack-review-precision select`, con 9 voci.

**Binari di gstack lanciati.** Li ho lanciati in un clone, `/tmp/rev27/repo`. Il ramo `base` è su `47e76e88`. Il ramo
`bersaglio` è `base` più `lab/rtl-fpga/g0-u0/agenti` preso da `72f31847`. `git diff base --stat` dà 4 file, +34 −8,
uguale al bersaglio.
- `gstack-skill-start`: `SKILL_START_PROTO: 1`, `SESSION_KIND: interactive`, `TELEMETRY: off`.
- `gstack-contributor-mode detect`: off (`CONTRIBUTOR_SOURCE_UNAVAILABLE`).
- `gstack-review-log --start review` e `--start edge-case-audit`, poi `--finish` per tutti e due. L'edge-case ha
  `source: in-host`.
- `gstack-review-precision select --all-specialists --markers`:
  - `REVIEW_MODE: multi-agent (--all-specialists)`, `DIFF_LINES: 42`;
  - riga degli specialisti: "Dispatching 10 specialists: security, data-migration, api-contract, design, performance,
    state-machines, testing, maintainability, simplification, cross-cutting.";
  - con meno di 50 righe la skill di solito salta gli specialisti, ma `--all-specialists` li forza.
- `gstack-gate-diff base`: `listed=0 eligible=0 inspected=0 unread=0 tagged={} unmatched=4`.
- `gstack-banned-terms check`: `none`.
- `gstack-approval-classes check`: non ha controllato niente (`APPROVAL_SOURCE_UNAVAILABLE`: nel clone non c'è
  `origin/base`). Il diff non tocca nessun file `.gstack/`.
- `gstack-codex-probe preflight`: `CODEX_MODE: not_installed`. Per la regola del progetto, la voce esterna del passo
  4.8 è un'altra istanza di Claude, e la lancia chi mi ha lanciato.
- `gstack-learnings-search`: nessuna voce.
- `gstack-review-precision gate`: non serve, perché nella scala di gstack non c'è nessun CRITICAL.
- `gstack-qa-evidence capture`: 4 prove, in `/tmp/rev27/qa/.qa-evidence/001-004`. Tutte finiscono con uscita 0.
- `gstack-skill-end`: `outcome=success`.

**Cose fatte a mano:**
- **Sotto-agenti:** in questa sessione non ho lo strumento Agent. I 10 specialisti e l'audit dei casi limite li ho
  fatti io, uno dopo l'altro (tabella in fondo).
- **QA (passo 4.7):** prove a riga di comando:
  - ho rifatto le due analisi sui due CSV;
  - ho fatto un conto mio, con il bootstrap (`/tmp/rev27/calc/c.py`);
  - ho dato alle analisi quattro CSV rotti (`/tmp/rev27/calc/r_*.csv`).
- Non ho lanciato `alterna_agenti.sh`, perché è cambiato solo un commento. `bash -n` passa.

**Dove ho lavorato:**
- Ho lavorato solo in `/tmp/rev27`: il clone, i conti in `calc/` e le prove in `qa/`.
- Nessuna corsa di misura. `/home/claude/agw` non l'ho toccato.
- Nel repo ho scritto solo questo file, senza commit né push.

## Rilievi

### BASSO 1. La risposta in breve e "Su un'altra CPU" danno ancora i numeri di una sola sessione della seconda CPU

**Dove:**
- `agenti/RISULTATI.md` r. 34-35: "Sulla seconda CPU (paragrafo qui sotto) costa il 43-58% in più: 18-21 µs con un
  agente, 63-68 con 8, 6,5-6,8 µs per agente in più (dai due punti, N = 1 e 8)".
- La r. 57: "(rtl-base con 8 copie 6,506 contro 4,464 µs per ciclo, 1,46 volte; con 1 copia 1,15 volte, MISURATO)".

**Prova.**
- **Cosa chiedeva il rilievo.** Il BASSO 1 esterno del giro 5 (`26-*.md`) dava come "Dove" proprio la risposta in
  breve e "Cosa resta NON verificato". Aggiungeva: "Lo stesso per 'con 1 copia 1,15 volte' (rtl-base) in 'Su
  un'altra CPU'". La correzione ha cambiato solo "Cosa resta NON verificato" (r. 242-245). `git diff 47e76e88 72f31847`
  non tocca le r. 34-35 e 57.
- **I numeri dell'altra sessione.** Conto mio sui due CSV della seconda CPU (`/tmp/rev27/calc/c.py`), con le mediane
  del modo 1 di `analisi_alterna*.txt` e i valori della prima CPU della relazione (11,29 / 14,41 e 42,89 / 46,26):

  | | giro 4 (`misure_alterna2.csv`) | giro 3 (`misure_alterna.csv`) | insieme |
  | --- | --- | --- | --- |
  | B con 1 agente, UVM 2017 / 2020 | 17,86 / 20,57 | 18,77 / 23,91 | 18-24 µs |
  | B con 8 agenti | 63,04 / 68,40 | 59,46 / 59,76 | 59-68 µs |
  | in più contro la prima CPU | 43-58% | 29-66% | 29-66% |
  | µs per agente in più, (B8 − B1) / 7 | 6,45 / 6,83 | 5,81 / 5,12 | 5,1-6,8 |
  | rtl-base con 1 copia contro la prima CPU (0,814) | 0,935 → 1,148 | 1,158 → 1,423 | 1,15-1,42 |

- **Le due parti della relazione non sono d'accordo.** La r. 242-245 dice che B cambia fino al 14% fra due sessioni,
  e che rtl-base con 1 copia è "1,15 o 1,42 volte più lento secondo la sessione". La risposta in breve, che si legge
  per prima, dà invece un solo intervallo stretto. Anche le "Correzioni del giro 5" (r. 357) dicono "ora c'è anche il
  29-66% del giro 3", ma questo vale per un solo punto.

È BASSO perché la velocità non cambia: la r. 59 dà già 1,7-1,9×, e con le B del giro 3 il modo 1 dà 1,75×, dentro
quell'intervallo. È lo stesso rilievo del giro 5, corretto a metà.

**Come si sistema:**
- Alle r. 34-35 scrivere "costa il 29-66% in più (due sessioni: 43-58% e 29-66%): 18-24 µs con un agente, 59-68 con
  8, 5,1-6,8 µs per agente in più".
- Alla r. 57 scrivere "con 1 copia 1,15-1,42 volte secondo la sessione".

### BASSO 2. I numeri che reggono "uguali entro il rumore" non escono da nessun programma salvato

**Dove:** `agenti/RISULTATI.md`:
- r. 81-84: "con 8 agenti il modo 3 costa meno in 5 ripetizioni su 10; la mediana dei rapporti per ripetizione, 0,988
  e 0,991, vale 0,6-0,8% sulla velocità; intervallo al 95% del guadagno di velocità da circa −4% a +13%, bootstrap
  sulle ripetizioni dei revisori del giro 5";
- r. 230-232: lo stesso, nella "Conclusione".

**Prova.**
- **Nessun programma del lavoro li calcola.** `grep -n -i "bootstrap\|sotto 1\|random"` su `agenti/*.py` e
  `agenti/*.awk` non trova niente. `analisi_alterna.py` e `.awk` stampano la mediana dei rapporti, il minimo e il
  massimo. Non stampano quanti rapporti sono sotto 1, il guadagno di velocità con la mediana dei rapporti, né un
  intervallo.
- **Dove sono i programmi.** Sono in `/tmp/rev25/calc/c1.py` e `/tmp/rev26/calc/s.py`: ci sono ancora, ma in `/tmp`,
  fuori dal repo. La relazione li cita solo come "dei revisori del giro 5".
- **La regola.** `CLAUDE.md`, "Calcoli e mercato": "Ogni calcolo: scritto cosa si conta, fatto da un programma salvato
  con i dati, rifatto in un secondo modo indipendente". Il secondo modo c'è, perché i due revisori hanno fatto il conto
  ognuno per conto suo. Il programma salvato con i dati invece manca.
- **I numeri sono giusti.** Li ho rifatti io (`/tmp/rev27/calc/c.py`, 20.000 ricampionamenti delle 10 ripetizioni,
  seme 1):

  | 8 agenti | sotto 1 | mediana dei rapporti | guadagno con la mediana dei rapporti, RT 0 | guadagno con il rapporto delle mediane, intervallo al 95% |
  | --- | --- | --- | --- | --- |
  | UVM 2017 | 5 su 10 | 0,988 | +0,78% | da −3,8% a +9,4% |
  | UVM 2020 | 5 su 10 | 0,991 | +0,62% | da −3,7% a +12,8% |

È BASSO perché i numeri tornano e la conclusione non cambia. Manca solo il modo di rifarli dal repo.

**Come si sistema:** aggiungere ad `analisi_alterna.py` tre cose:
- quanti rapporti sono sotto 1;
- il guadagno di velocità con la mediana dei rapporti;
- il bootstrap con un seme fisso.

Poi rifare `risultati/analisi_alterna*.txt`. In `analisi_alterna.awk` aggiungere almeno il conto sotto 1 e il
guadagno. Nella relazione citare il file salvato al posto di "dei revisori del giro 5".

## Rilievi del giro 5: esito

| Rilievo del giro 5 | Cosa c'è ora | Prova | Esito |
| --- | --- | --- | --- |
| MEDIO (gstack ed esterno, lo stesso): "usare il modo 1 è un po' prudente (2-6%)" non dimostrato | r. 81-84 e 230-235: "modo 1 e modo 3 sono uguali entro il rumore", con 5 su 10, 0,988 e 0,991, 0,6-0,8% e da −4% a +13%. Il 2-6% è scritto come "non dimostrato". C'è anche l'effetto della posizione: dispari 0,950 e 0,935, pari 1,078 e 1,012, con il segno opposto al giro 4. `grep "po' prudente"` lo trova solo nella storia delle correzioni (r. 352) | 5 su 10 con tutte e due le versioni; +0,78% e +0,62%; da −3,8% a +9,4% e da −3,7% a +12,8%; dispari e pari come in `analisi_alterna2.txt`. Il segno opposto è vero: nel giro 4 l'ordine inverso dava 0,892 e 0,907 (più basso, `23-*.md` r. 123-124), oggi le pari (inverso) danno il valore più alto | **corretto** (sul programma che manca: BASSO 2, nuovo) |
| BASSO 1 (gstack): la quota del 36,9-38,8% tiene fisso T_VER | r. 66-67: "con il tempo di Verilator tenuto fisso (28,6-30,3%, come sulla prima, se Verilator rallenta come rtl-base)" | 63,04 / (107,87 × 1,4576 + 63,04) = 28,62%; 68,40 / (157,23 + 68,40) = 30,32%; prima CPU 28,45% e 30,01% | corretto |
| BASSO 2 (gstack ed esterno): minuti in `alterna_agenti.sh` | r. 6: "circa 3,0 min per ripetizione con 8 copie, 0,87 con 1" | somma dei `secondi` di `misure_alterna2.csv`: 3,019 e 0,865 minuti per ripetizione | corretto |
| BASSO 3 (gstack): un N con tutte le ripetizioni tolte | Python r. 26 cicla su `righe` e r. 32-34 scrive "nessuna ripetizione con tutte le 6 corse valide: N saltato"; awk r. 21-22 conta le ripetizioni che restano e salta l'N | 4 CSV rotti (sotto): l'N rotto viene scritto e saltato, senza numeri falsi, e gli altri N non cambiano | corretto |
| BASSO 1 (esterno): 43-58% da una sola sessione | r. 242-245: c'è il 29-66% del giro 3, il "fino al 14%" e "1,15 o 1,42 volte" | 29-66%: 18,77 / 11,29 = 1,663, 23,91 / 14,41 = 1,659, 59,46 / 42,89 = 1,386, 59,76 / 46,26 = 1,292; 14%: 68,40 / 59,76 = 1,145 e 20,57 / 23,91 = 0,860; 1,423 | **corretto a metà**: le r. 34-35 e 57 non cambiano (BASSO 1) |
| BASSO 2 (esterno): minuti in `alterna_agenti.sh` | come sopra | come sopra | corretto |

## Confermati (con la prova)

| Cosa | Prova | Esito |
| --- | --- | --- |
| Le due analisi rifanno i file salvati | `python3 -I analisi_alterna.py` e `awk -F, -f analisi_alterna.awk`, con `misure_alterna.csv` e con `misure_alterna2.csv`, sempre con `misure_agenti.csv` come secondo file: `diff` vuoto con tutti e quattro i file `analisi_alterna*.txt` | vero |
| CSV e file di analisi non cambiano nel diff | `git diff base -- risultati`: vuoto | vero |
| Tabella dei giri (r. 291) | riga 5: `47e76e88`, gstack 0/0/1/3 PULITO, esterno 0/0/1/2 PULITO, come in `25-*.md` e `26-*.md` | vero |
| "Correzioni del giro 5" (r. 351-359) | ogni voce corrisponde a un rilievo dei rapporti 25 e 26, con il voto giusto | vero (la voce del 29-66%: BASSO 1) |
| Sezione in cima "Cosa ha verificato" | non cita nessuno dei numeri cambiati (2-6%, 43-58%, quote), quindi non andava aggiornata | vero |
| Altri file che citano i numeri cambiati | `grep -rn` di "po' prudente", "2-6%", "43-58", "6,5-6,8" e "1,15 volte" nei `.md` del repo (tolti i rapporti gstack): solo `agenti/RISULTATI.md` (gli altri due risultati sono di altri lavori) | vero |
| Segreti nel diff | `git diff base` passato con `grep -iE "api[_-]?key\|token\|secret\|password\|PRIVATE"`: niente | vero |

**Prove con CSV rotti** (`/tmp/rev27/calc/`):

| CSV | Python | awk |
| --- | --- | --- |
| `r_tutto1`: tutte le corse con 1 agente ERRORE | "60 corse valide su 120", "N=1: ATTENZIONE, ... tolte: [1 … 10]", "N=1: ATTENZIONE, nessuna ripetizione ...: N saltato", N=8 uguale al file salvato | 10 righe "tolta", "N=1: nessuna ripetizione ..., N saltato", N=8 uguale |
| `r_var8`: rip-uvm17 con 8 agenti sempre ERRORE | N=8 saltato con l'avviso, N=1 uguale | lo stesso |
| `r_uno`: una sola corsa ERRORE (8, rtl-base, 4) | ripetizione 4 tolta, 9 ripetizioni: 61,93 / 59,73 e 67,08 / 62,85 | lo stesso, con gli stessi valori |
| `r_senza1`: righe con 1 agente tolte | "60 corse valide su 60", solo N=8, uguale | solo N=8, uguale |

Tutte le prove escono con 0.

## Note (non contate come rilievi)

- **"Circa ±10%" per la posizione** (r. 233): oggi pari e dispari sono distanti l'8-13% (1,078 / 0,950 = 1,135 e
  1,012 / 0,935 = 1,082), cioè ±4-7% intorno al centro. Nel giro 4 la distanza era del 14-27%. "±10%" sta in mezzo,
  quindi non è sbagliato, ma conviene scrivere "pari e dispari distanti l'8-13%".
- **0,6-0,8% vale con RT 0.** Con RT 10 µs fa 0,5-0,7%. Il testo non dice l'RT.
- **"2-6%"** (r. 231): con RT 0 è 2,8-5,9%, con RT 10 è 2,5-5,4%. C'era già nei giri prima.
- **Note del giro 5 ancora aperte:**
  - 0,9147 arrotondato a 0,92 (r. 77 e 228);
  - "come il nostro banco" alla r. 60, dove si parla di rtl-base;
  - il comando per rifare le analisi (con `misure_agenti.csv` come secondo argomento) non è scritto nella relazione.
- **Python, N tutto rotto:** stampa due righe ATTENZIONE, prima la lista delle ripetizioni tolte e poi "N saltato".
  Si capisce lo stesso.
- **B modo 1 = 0:** le due analisi si fermerebbero (divisione per zero). Con le corse vere non succede, ed era già così
  prima del diff.

## Specialisti e audit dei casi limite (fatti da me, uno dopo l'altro)

| Specialista | Cosa ho guardato | Rilievi |
| --- | --- | --- |
| security | nessun segreto nel diff; nessun nuovo input esterno; il comando cambiato in `alterna_agenti.sh` è solo un commento | nessuno |
| data-migration | i CSV e i file di analisi salvati non cambiano; le analisi li rifanno uguali | nessuno |
| api-contract | argomenti e formato delle uscite delle analisi uguali; riga nuova solo quando un N è saltato; uscita 0 | nessuno |
| design | non c'è interfaccia grafica | n/a |
| performance | il ciclo in più in awk (r. 21) scorre le chiavi una volta per N: poche centinaia di righe | nessuno |
| state-machines | non ci sono stati | n/a |
| testing | analisi rifatte; 4 CSV rotti; `bash -n alterna_agenti.sh` | nessuno |
| maintainability (consiglio) | la stessa regola di scarto c'è in Python e in awk: è voluto, perché sono due conti indipendenti | nessuno |
| simplification (consiglio) | niente da togliere | nessuno |
| cross-cutting | relazione contro CSV, file di analisi, rapporti dei giri 4 e 5, `CLAUDE.md` | BASSO 1, BASSO 2 |
| audit dei casi limite (in-host) | N tutto rotto, una variante sempre rotta, una corsa rotta, un N assente, CSV con sola intestazione (Python: "0 corse valide su 0"; awk: niente), una sola ripetizione rimasta (`med` dà quel valore), una sola parità rimasta (dispari / pari non stampati) | nessuno |

**Pre-Landing Review: 2 issues (0 critical, 2 informational)** nella scala di gstack. Nella scala del progetto sono 2
BASSO.

**Gate edits: none detected (0 listed, 0 read; patterns: RH-1,RH-3,RH-4,RH-12,RH-13,RH-14,RH-15,RH-16; unlisted
idioms: none).** Il diff non tocca test, soglie o CI.

## Exploratory QA and Verification Results

| Campo | Valore |
| --- | --- |
| Superficie | funzionale (script di analisi a riga di comando) |
| Revisione | clone `/tmp/rev27/repo`, ramo `bersaglio` (= `72f31847` per `agenti/`) |
| Prove | `/tmp/rev27/qa/.qa-evidence/001-004` (checkpoint 002-004) e i conti in `/tmp/rev27/calc/` |
| Esito | tutte passano; nessuna bloccata, nessuna non fatta tra quelle richieste |
| Limiti | `alterna_agenti.sh` non lanciato (cambia solo un commento) |

## Riepilogo dei giri

| Giro | CRITICO | ALTO | MEDIO | BASSO | Esito |
| --- | --- | --- | --- | --- | --- |
| 1 (gstack) | 0 | 1 | 2 | 2 | NON PULITO |
| 1 (revisore esterno) | 0 | 0 | 2 | 5 | PULITO |
| 2 (gstack) | 0 | 0 | 1 | 2 | PULITO |
| 2 (revisore esterno) | 0 | 1 | 0 | 3 | NON PULITO |
| 3 (gstack) | 0 | 0 | 0 | 5 | PULITO |
| 3 (revisore esterno) | 0 | 0 | 1 | 2 | PULITO |
| 4 (gstack) | 0 | 0 | 1 | 4 | PULITO |
| 4 (revisore esterno) | 0 | 0 | 1 | 2 | PULITO |
| 5 (gstack) | 0 | 0 | 1 | 3 | PULITO |
| 5 (revisore esterno) | 0 | 0 | 1 | 2 | PULITO |
| 6 (gstack, questo) | 0 | 0 | 0 | 2 | **PULITO** |

Restano aperti i BASSI 1 e 2. Per la regola del progetto vanno corretti, oppure scritti con il motivo, e la correzione
ripassa da un revisore nuovo. Sono correzioni di testo e di codice di analisi, senza corse nuove.
