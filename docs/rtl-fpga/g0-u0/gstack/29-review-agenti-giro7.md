# Banco UVM con N agenti: revisione gstack `review`, giro 7 (22/12/2026)

**Bersaglio:** le correzioni dopo il giro 6, `git diff 72f31847 aac19990 -- lab/rtl-fpga/g0-u0/agenti` (7 file, +65
−26: `RISULTATI.md`, `analisi_alterna.py`, `analisi_alterna.awk` e i quattro `risultati/analisi_alterna*.txt`). L'ho
letto insieme ai file interi di `lab/rtl-fpga/g0-u0/agenti/` e ai dati in `risultati/`. Ho letto anche i rapporti dei
giri prima, da `17-review-agenti-giro1.md` a `28-revisore-esterno-agenti-giro6.md` (in particolare 27 e 28).

**Domande:**
1. Le correzioni risolvono i rilievi del giro 6 (`27-review-agenti-giro6.md`, `28-revisore-esterno-agenti-giro6.md`)?
2. Il codice nuovo di `analisi_alterna.py` e `analisi_alterna.awk` (conteggio, guadagno, bootstrap) è giusto e rifà i
   file salvati?
3. Ogni numero nuovo della relazione è vero (rifatto dai CSV) e ha l'etichetta giusta?
4. Ci sono errori nuovi?

## Esito: PULITO

**0 CRITICO, 0 ALTO, 1 MEDIO, 0 BASSO** (scala del progetto).

- **MEDIO 1** (`analisi_alterna.awk` r. 5 e 39-40; `RISULTATI.md` r. 236): il bootstrap di awk non si può rifare.
  `srand(1)` non fissa niente: l'awk della macchina è mawk 1.3.4, compilato con `arc4random`, e lì il seme non conta.
  Ogni corsa dà un intervallo un po' diverso. Così `risultati/analisi_alterna2_awk.txt` non si rifà uguale (5 corse
  danno 5 file diversi, nessuno uguale a quello salvato). E la relazione scrive "+9,5%" dove il file salvato dice
  "+9.4%". La conclusione non cambia: in 30 corse l'intervallo resta fra −3,6 e −4,4% in basso e fra +9,2 e +13,0% in
  alto, cioè "circa −4% a +13%".

**Nella scala di gstack** questo rilievo è un CRITICAL. È un difetto verificato: il programma promette un seme fisso, e
un test "rifai e confronta con il file salvato" fallisce. Per la regola della skill ho passato il rilievo da
`gstack-review-precision gate`, che lo conferma ("1 critical, confidence 10/10, blocking: yes"). Nella scala del
progetto lo metto MEDIO, per tre motivi:
- i numeri che la relazione usa vengono da `analisi_alterna.py`, che è deterministico e rifà i suoi file;
- nel conto di awk cambia solo l'ultima cifra dell'intervallo (al massimo 0,4 punti);
- nessuna frase della relazione cambia senso.

**Rilievi del giro 6:** sono risolti, tranne la parte di awk del MEDIO esterno (lo stesso del BASSO 2 gstack). Quella
parte è il MEDIO 1 di questo giro (tabella sotto).

Ho rifatto ogni numero nuovo con un conto mio (`/tmp/rev29/calc/c.py`) e tornano tutti:
- con un CSV letto con `csv.reader`, mediane scritte a mano;
- con un bootstrap a coppie con un generatore mio (Park-Miller, 200.000 ricampionamenti);
- con 5 ripetizioni, con l'enumerazione esatta delle 3.125 scelte.

## Come ho seguito la skill

Ho seguito a mano `/root/.claude/skills/gstack/review/SKILL.md` in modalità full con `--all-specialists`. Ho letto
questi file:
- `sections/preamble.md` e `sections/full-workflow.md` (passi 3-5.8). La revisione è in sola lettura: niente Fix-First,
  nessuna modifica ai file rivisti.
- `sections/plan-completion.md`. Nessun piano è legato al ramo. L'intento viene dai rilievi del giro 6 e dal messaggio
  del commit `aac19990`.
- `sections/review-army.md`, `sections/edge-case-audit.md`, `sections/shared-code-reuse.md`, `checklist.md` e le
  liste degli specialisti in `specialists/` (compresa `reliability.md`, che chiede la riproducibilità).
- `../qa/sections/exploratory.md`, `scope.md` e `system-functional.md`. La superficie è "funzionale": script di analisi
  a riga di comando.

**Binari di gstack lanciati.** Li ho lanciati in un clone, `/tmp/rev29/repo`. Il ramo `base` è su `72f31847`. Il ramo
`bersaglio` è `base` più `lab/rtl-fpga/g0-u0/agenti` preso da `aac19990`. `git diff base --stat` dà 7 file, +65 −26,
uguale al bersaglio.
- `gstack-skill-start`:
  - stampa `SKILL_START_PROTO: 1`, `SESSION_KIND: interactive` e `TELEMETRY: off`;
  - ha mandato il blocco `telemetry-prompt` (la domanda sulla telemetria);
  - non l'ho seguito: da sotto-agente non posso fare domande a Mirco, e rispondere manderebbe dati fuori;
  - la telemetria resta spenta, e il file segnaposto non l'ho creato.
- `gstack-contributor-mode detect`: off (`CONTRIBUTOR_SOURCE_UNAVAILABLE`).
- `gstack-review-log --start review` e `--start edge-case-audit`, poi `--finish` per tutti e due. L'edge-case ha
  `source: in-host`.
- `gstack-review-precision select --all-specialists --markers`:
  - `DIFF_LINES: 91`, `PR_TYPE: application`, `SCOPE_STATE_MACHINE=false`;
  - riga degli specialisti: "Dispatching 10 specialists: security, data-migration, api-contract, design, performance,
    state-machines, testing, maintainability, simplification, cross-cutting.";
  - checklist attiva con 8 voci.
- `gstack-gate-diff base`: `listed=0 eligible=0 inspected=0 unread=0 tagged={} unmatched=7`.
- `gstack-banned-terms check`: `none`.
- `gstack-approval-classes check`: non ha controllato niente (`APPROVAL_SOURCE_UNAVAILABLE`, nel clone non c'è
  `origin/base`). Il diff non tocca file `.gstack/`.
- `gstack-codex-probe preflight`: `CODEX_MODE: not_installed`. Per la regola del progetto, la voce esterna del passo
  4.8 è un'altra istanza di Claude, e la lancia chi mi ha lanciato.
- Altri:
  - `gstack-learnings-search`: nessuna voce.
  - Aside: non c'è. Non ho fatto ricerche sul web, perché il rilievo si prova con comandi sulla macchina.
- `gstack-review-precision gate`: lanciato, perché nella scala di gstack c'è un CRITICAL (sopra).
- `gstack-qa-evidence capture`: 5 prove in `/tmp/rev29/qa/.qa-evidence/001-005`, con le note di checkpoint 002-005.
  Tutte finiscono con uscita 0.
- `gstack-skill-end`: `outcome=success`.

**Cose fatte a mano:**
- **Sotto-agenti:** in questa sessione non ho lo strumento Agent. I 10 specialisti e l'audit dei casi limite li ho fatti
  io, uno dopo l'altro (tabella in fondo).
- **QA (passo 4.7):** prove a riga di comando:
  - ho rifatto le due analisi sui due CSV;
  - ho lanciato awk 30 volte;
  - ho fatto il mio conto indipendente;
  - ho dato alle analisi quattro CSV rotti (`/tmp/rev29/calc/r_*.csv`).

**Dove ho lavorato:**
- Ho lavorato solo in `/tmp/rev29`.
- Nessuna corsa di misura. `/home/claude/agw` non l'ho toccato.
- Nel repo ho scritto solo questo file, senza commit né push.

## Rilievi

### MEDIO 1. Il bootstrap di `analisi_alterna.awk` cambia a ogni corsa: `srand(1)` non fissa il generatore

**Dove:**
- `agenti/analisi_alterna.awk` r. 5: "(20.000 ricampionamenti, srand(1), generatore di awk: ...)".
- Le r. 39-40: `srand(1); for (b = 1; b <= 20000; b++) { ... j = int(rand() * nq) + 1; ...`.
- `agenti/risultati/analisi_alterna2_awk.txt`, il file salvato.
- `agenti/RISULTATI.md`:
  - r. 235-236: "rifatti in `analisi_alterna2_awk.txt` (bootstrap con un altro generatore: da −4,1% a +9,5% e da −3,6%
    a +12,8%)";
  - r. 85: "e, rifatti, in `analisi_alterna2_awk.txt`";
  - r. 367-369, nelle correzioni del giro 6.

**Prova.**
- **Quale awk.** `awk` → `/etc/alternatives/awk` → `/usr/bin/mawk`. `mawk -W version` stampa "mawk 1.3.4 20240123" e
  "random-funcs: arc4random_stir/arc4random".
- **Il seme non conta.** `mawk 'BEGIN{srand(1); print rand()}'` lanciato tre volte stampa 0,803397, 0,831058 e
  0,263597. Nella prova 005 stampa 0,761903, 0,898993 e 0,481029.
- **Il file salvato non si rifà.** Prova 004: 5 corse di `awk -F, -f analisi_alterna.awk misure_alterna2.csv
  misure_agenti.csv` danno 5 md5 diversi (`5628ca7a…`, `0dd8b22d…`, `81953031…`, `ade3a3a6…`, `bf4ef0b8…`). Nessuno è
  uguale a quello del file salvato (`24c994db…`).
- **Quanto cambia, in 30 corse:**

  | | limite basso | limite alto | nel file salvato |
  | --- | --- | --- | --- |
  | N=8, UVM 2017 | da −3,6% a −4,4% | da +9,2% a +9,6% | −4,1% / +9,4% |
  | N=8, UVM 2020 | da −3,6% a −3,8% | da +12,7% a +13,0% | −3,6% / +12,8% |
  | N=1, UVM 2017 | da −3,7% a −3,8% | da +4,5% a +4,7% | −3,8% / +4,6% |
  | N=1, UVM 2020 | da −3,0% a −3,2% | da +5,0% a +5,3% | −3,0% / +5,3% |

- **La relazione non è uguale al file.** La r. 236 dice "+9,5%" per UVM 2017. Il file salvato dice "al 95% da -4.1% a
  +9.4%". In 30 corse "−4,1% / +9,5%" esce 3 volte e "−4,1% / +9,4%" 8 volte. Vuol dire che il numero della relazione e
  il file vengono da due corse diverse.
- **Dove invece torna tutto.** Con le 5 ripetizioni del giro 3 il file awk si rifà uguale (prova 003). Lì i quantili
  cadono su pochi valori possibili, quindi il rumore del generatore non si vede.
- **Python è a posto.** `random.Random(1)` è deterministico: le prove 001 e 002 rifanno uguali `analisi_alterna2.txt` e
  `analisi_alterna.txt`.
- **Regola del progetto** (`CLAUDE.md`, "Calcoli e mercato"): "fatto da un programma salvato con i dati, rifatto in un
  secondo modo indipendente". Il secondo modo c'è, ma il suo file salvato non si può rifare, e il commento promette un
  seme che non funziona.

**Perché MEDIO e non ALTO:**
- i numeri citati per primi (r. 84 e 233-235) vengono da Python e tornano;
- il conto di awk cambia al massimo di 0,4 punti;
- "circa −4% a +13%" e "uguali entro il rumore" restano veri in tutte le 30 corse.

**Come si sistema** (provato in `/tmp/rev29/calc/pm.awk`):
- In `analisi_alterna.awk` sostituire `srand(1)` e `rand()` con un generatore scritto nel file. Basta Park-Miller:
  `SEME = 1` prima del ciclo, poi a ogni estrazione `SEME = (16807 * SEME) % 2147483647; j = int(SEME / 2147483647 *
  nq) + 1`. I prodotti stanno sotto 2^53, quindi sono esatti in awk.
- Con questa modifica tre corse danno lo stesso md5 (`6f8c3db1…`). Il file del giro 3 resta uguale a quello salvato.
  Con il giro 4 gli intervalli sono da −4,2% a +9,5% (UVM 2017, 8 agenti) e da −3,6% a +12,8% (UVM 2020).
- Poi rifare `risultati/analisi_alterna2_awk.txt` (e per controllo `analisi_alterna_awk.txt`), e copiare nella r. 236 i
  numeri del file nuovo.
- Correggere il commento della r. 5, che oggi dice `srand(1)`.

**Altri file con lo stesso schema (fuori dal bersaglio, non contati):** `grep -rln "srand("` sui `.awk` del repo trova
anche `lab/exp5-densita/densita.awk` (r. 6, `srand(7)`). È un altro lavoro: se il suo file salvato deve rifarsi uguale,
ha lo stesso problema.

## Rilievi del giro 6: esito

| Rilievo del giro 6 | Cosa c'è ora | Prova | Esito |
| --- | --- | --- | --- |
| MEDIO (esterno) = BASSO 2 (gstack): "5 su 10", 0,6-0,8% e intervallo al 95% senza un programma salvato | `analisi_alterna.py` r. 50-59 e `analisi_alterna.awk` r. 37-44 stampano il conteggio sotto 1, il guadagno con la mediana dei rapporti e con le mediane, e l'intervallo con il bootstrap; i 4 file in `risultati/` sono rifatti; la relazione cita i file (r. 85, 233-236) | Python rifà i suoi due file (prove 001-002); il mio conto dà 5 su 10, +0,78% e +0,62%, +2,79% e +5,89%; con 200.000 ricampionamenti da −4,06% a +9,37% e da −3,69% a +12,83% | **corretto a metà**: Python sì; awk non si rifà (MEDIO 1) |
| BASSO 1 (gstack) = BASSO 1 (esterno): risposta in breve e "Su un'altra CPU" con i numeri di una sola sessione | r. 34-36: "29-66% in più secondo la sessione … 18-24 µs con un agente, 59-68 con 8, 5,1-6,8 µs per agente"; r. 58: "con 1 copia 1,15 o 1,42 volte secondo la sessione" | 18,77 / 11,29 = 1,663, 23,91 / 14,41 = 1,659, 59,46 / 42,89 = 1,386, 59,76 / 46,26 = 1,292; il giro 4 dà 43-58%; (B8 − B1) / 7 = 6,45, 6,83, 5,81 e 5,12; 0,935 / 0,814 = 1,148 e 1,158 / 0,814 = 1,423 | corretto |
| Nota (tutti e due): "circa ±10%" per la posizione | r. 236-237: "dispari e pari differiscono dell'8-13%" | 1,078 / 0,950 = 1,135 e 1,012 / 0,935 = 1,082 | corretto |
| Nota (gstack): 0,6-0,8% vale con RT 0 | r. 84: "0,6-0,8% sulla velocità con RT 0" | +0,78% e +0,62% con RT 0 | corretto |

## Numeri nuovi rifatti (conto mio, `/tmp/rev29/calc/c.py`)

| Dove | Numero | Conto mio | Esito |
| --- | --- | --- | --- |
| r. 83 | 5 ripetizioni su 10 sotto 1, con 8 agenti | 5 e 5 (UVM 2017 e 2020) | vero |
| r. 83-84 | 0,988 e 0,991, cioè 0,6-0,8% con RT 0 | 0,988 → +0,78%, 0,991 → +0,62% | vero |
| r. 84, 233 | intervallo al 95% da circa −4% a +13% | da −4,06% a +9,37% e da −3,69% a +12,83% | vero |
| r. 232 | 2-6% dal rapporto delle mediane | +2,79% e +5,89% | vero |
| r. 234 | Python: da −3,8% a +9,4% e da −3,8% a +12,8% | uguale a `analisi_alterna2.txt` (prova 001) | vero, è l'uscita del programma |
| r. 235 | Python, 1 agente: da −3,8% a +4,6% e da −3,0% a +5,3% | uguale al file; il mio conto dà da −3,78% a +4,56% e da −3,03% a +5,28% | vero |
| r. 236 | awk: da −4,1% a +9,5% e da −3,6% a +12,8% | il file salvato dice +9,4%; ogni corsa dà un valore diverso | **MEDIO 1** |
| r. 237 | 8-13%, dispari 0,950 e 0,935, pari 1,078 e 1,012 | 1,135 e 1,082; valori uguali al file | vero |
| r. 34-36, 58 | 29-66%, 18-24, 59-68, 5,1-6,8, 1,15 o 1,42 | tabella sopra | vero |
| `analisi_alterna.txt` (giro 3, nuove colonne) | sotto 1: 2, 3, 5 e 1 su 5; intervalli da −8,1% a +7,6%, da −8,6% a +0,8%, da +2,0% a +7,3% e da −12,4% a +4,5% | enumerazione esatta: da −8,12% a +7,64%, da −8,56% a +0,77%, da +1,98% a +7,31% e da −12,40% a +4,47% | vero (la relazione non li cita) |
| r. 296 | riga 6 della tabella dei giri | `27-*`: 0/0/0/2 PULITO; `28-*`: 0/0/1/1 PULITO | vero |
| r. 366-372 | correzioni del giro 6 | ogni voce corrisponde a un rilievo dei rapporti 27 e 28, con il voto giusto | vero (la parte su awk: MEDIO 1) |

## Il codice nuovo (domanda 2)

**`analisi_alterna.py` r. 50-59:**
- **conteggio:** `x < 1` sui rapporti per ripetizione;
- **guadagno:** v3 / v1 − 1 = (T_NOI + B1) / (T_NOI + B3) − 1, perché T_VER si toglie. È giusto: con le mediane
  (T_NOI + 63,04) / (T_NOI + 60,35) = 1,0279, e la tabella dà 1,77 / 1,73;
- **bootstrap:** a coppie. Usa lo stesso indice `ii` per `b1` e `b3`, quindi prende per ogni ripetizione le due misure
  insieme;
- **quantili:** `gb[499]` e `gb[19499]`, cioè il 500° e il 19.500° valore su 20.000 (2,5% e 97,5%);
- **riproducibilità:** il seme è fisso. Con 20 semi diversi il limite basso con 8 agenti e UVM 2017 va da −4,3% a −3,8%.
  Con il seme 1 esce −3,8%, ma la relazione scrive "circa −4%", quindi va bene (nota sotto).

**`analisi_alterna.awk` r. 10-12 e 37-44:**
- **coppie:** `s1`, `s3` e `sq` si costruiscono nello stesso ciclo, quindi `X1[j]`, `X3[j]` e `QQ[j]` sono della stessa
  ripetizione;
- **ordinamento:** il quicksort `ordina` (Hoare, perno nel mezzo) ordina giusto. I quantili tornano con Python con 5
  ripetizioni (prova 003) e anche con 1 e 2 ripetizioni, dove tutti i valori sono uguali o quasi;
- **variabili globali:** `i`, `j` e `b` sono globali nel blocco END, ma i cicli esterni usano `a`, `k` e `q`, quindi non
  si toccano;
- **difetto:** l'unico è il generatore (MEDIO 1).

## Note (non contate come rilievi)

- **Ultima cifra dell'intervallo di Python.** Con 20.000 ricampionamenti il limite basso con 8 agenti e UVM 2017 cambia
  di ±0,3 punti secondo il seme (da −4,3% a −3,8% con i semi 1-20; −4,06% con 200.000). "−3,8%" alla r. 234 è l'uscita
  giusta del programma, ma la cifra dopo la virgola non è precisa. "Circa −4%" va bene.
- **Bootstrap non diviso per posizione.** Il disegno è bilanciato: ordine diretto nelle ripetizioni dispari, inverso
  nelle pari. Il bootstrap ricampiona tutte e 10 le ripetizioni insieme, quindi può prendere solo dispari o solo pari.
  Con un bootstrap che ricampiona le 5 dispari e le 5 pari ognuna per conto suo (`/tmp/rev29/calc/strat.py`), con 8
  agenti l'intervallo è più stretto ma contiene ancora lo 0:
  - guadagno con le mediane: da −2,6% a +9,0% e da −2,5% a +12,7%;
  - con la mediana dei rapporti: da −1,4% a +1,3% e da −3,3% a +13,6%.

  Quindi "uguali entro il rumore" regge anche così.
- **Etichetta dell'intervallo nelle uscite.** La riga stampa "intervallo al 95% da …" subito dopo "+2.8% con le
  mediane", senza dire che l'intervallo è quello del guadagno con le mediane. Il commento di Python (r. 7-8) e la
  relazione (r. 232-233) lo fanno capire.
- **Conti delle r. 34-36 e 58.** Sono divisioni fra mediane già nei file salvati e i numeri della tabella della prima
  CPU, rifatte nei rapporti 27, 28 e qui. Nessun programma del repo le stampa, come per il 43-58% dei giri prima.
- **awk arrotonda a 6 cifre** i valori messi nelle stringhe (`CONVFMT`). Un rapporto fra 0,9999995 e 1 verrebbe contato
  come 1. Nei dati non c'è.
- **Note dei giri 5 e 6 ancora aperte:**
  - 0,9147 arrotondato a 0,92;
  - "come il nostro banco" alla r. 61;
  - il comando per rifare le analisi con `misure_agenti.csv` come secondo argomento è scritto negli script, ma non nella
    relazione.

## Confermati (con la prova)

| Cosa | Prova | Esito |
| --- | --- | --- |
| Python rifà i suoi file | prove 001 e 002: `diff` vuoto con `analisi_alterna2.txt` e `analisi_alterna.txt` | vero |
| awk rifà il file del giro 3 | prova 003: `diff` vuoto con `analisi_alterna_awk.txt` | vero |
| awk rifà il file del giro 4 | prova 004: 5 md5 diversi fra loro e da quello salvato | **falso** (MEDIO 1) |
| CSV non cambiati | `git diff base -- risultati/*.csv`: vuoto | vero |
| Le parti dei file salvati che il diff non tocca | prima del punto e virgola nuovo le righe sono uguali a quelle di `72f31847` (`git diff` mostra solo i pezzi aggiunti) | vero |
| Segreti nel diff | `git diff base`, `grep -iE "api[_-]?key\|token\|secret\|password\|PRIVATE\|BEGIN .*KEY"`: niente | vero |
| Numeri vecchi rimasti altrove | `grep -rn` di "43-58", "6,5-6,8", "18-21 µs", "1,15 volte", "circa ±10%" e "revisori del giro 5" nei `.md` (tolti i rapporti gstack) | solo nella r. 246, che ora dà anche il 29-66% e lo spiega, e nella storia delle correzioni |
| Sezione in cima "Cosa ha verificato" | non cita nessuno dei numeri cambiati | non andava aggiornata |

**Prove con CSV rotti** (`/tmp/rev29/calc/`):

| CSV | Python | awk |
| --- | --- | --- |
| `r_una_rip`: una sola ripetizione | 1 ripetizione per N; intervallo degenere (da +5,1% a +5,1%); uscita 0 | lo stesso, nessun errore nel quicksort |
| `r_due_rip`: due ripetizioni | intervalli giusti (per esempio da −3,5% a +18,6%), uguali ad awk | uguali a Python |
| `r_err`: una corsa ERRORE (8, rip-uvm20, 4) | ripetizione 4 tolta e scritta; 9 ripetizioni: 5 su 9 e 4 su 9 | lo stesso; l'intervallo cambia di più fra le corse (da −3,5% a +8,7% contro −4,1% e +9,7% di Python) |
| `r_n1`: tutto N=1 ERRORE | "N=1: ATTENZIONE … N saltato", N=8 uguale al file | 10 righe "tolta" e "N saltato", N=8 come sopra |

Tutte le prove escono con 0. Tempi: Python circa 1 s, awk 0,4-1,4 s.

## Specialisti e audit dei casi limite (fatti da me, uno dopo l'altro)

| Specialista | Cosa ho guardato | Rilievi |
| --- | --- | --- |
| security | nessun segreto; nessun input nuovo da fuori; nessun comando di shell costruito con i dati | nessuno |
| data-migration | i CSV non cambiano; i file di analisi cambiano solo con le colonne nuove in fondo alla riga | nessuno |
| api-contract | argomenti uguali; la riga d'uscita si allunga dopo un punto e virgola, al posto giusto; uscita 0 | nessuno |
| design | non c'è interfaccia grafica | n/a |
| performance | 20.000 × N ripetizioni mediane per riga: Python circa 1 s, awk sotto 1,5 s | nessuno |
| state-machines | non ci sono stati (`SCOPE_STATE_MACHINE=false`) | n/a |
| testing | analisi rifatte; 4 CSV rotti; awk lanciato 30 volte; prova della correzione con Park-Miller | MEDIO 1 |
| maintainability (consiglio) | il commento della r. 5 di awk promette un seme che non funziona (dentro il MEDIO 1) | nessuno in più |
| simplification (consiglio) | il quicksort scritto a mano serve, perché mawk non ha `asort` | nessuno |
| cross-cutting (con `reliability.md`) | riproducibilità fra piattaforme; il gemello che deve dare gli stessi numeri (awk contro Python); relazione contro file salvati | MEDIO 1 |
| audit dei casi limite (in-host) | una o due ripetizioni, una corsa rotta, un N tutto rotto, rapporti vicini a 1 (arrotondamento di awk), tutti i valori del bootstrap uguali (quicksort), B modo 1 = 0 (divisione per zero, c'era già prima del diff e non succede con le corse vere) | nessuno in più |

**Pre-Landing Review: 1 issues (1 critical, 0 informational)** nella scala di gstack (confermato da
`gstack-review-precision gate`, `blocking: yes`). Nella scala del progetto è 1 MEDIO, per i motivi scritti nel rilievo.

**Gate edits: none detected (0 listed, 0 read; patterns: RH-1,RH-3,RH-4,RH-12,RH-13,RH-14,RH-15,RH-16; unlisted
idioms: none).** Il diff non tocca test, soglie o CI.

## Exploratory QA and Verification Results

| Campo | Valore |
| --- | --- |
| Superficie | funzionale (script di analisi a riga di comando) |
| Revisione | clone `/tmp/rev29/repo`, ramo `bersaglio` (uguale ad `aac19990` per `agenti/`) |
| Prove | `/tmp/rev29/qa/.qa-evidence/001-005` (checkpoint 002-005); conti in `/tmp/rev29/calc/` (`c.py`, `semi.py`, `strat.py`, `pm.awk`, `r_*.csv`) |
| Esito | 001, 002 e 003 passano; 004 mostra il difetto (MEDIO 1); 005 ne mostra la causa |
| Limiti | `gawk` non è installato, quindi non ho provato se con gawk `srand(1)` fissa il generatore. Non serve: il comando scritto nel file usa `awk`, che qui è mawk |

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
| 6 (gstack) | 0 | 0 | 0 | 2 | PULITO |
| 6 (revisore esterno) | 0 | 0 | 1 | 1 | PULITO |
| 7 (gstack, questo) | 0 | 0 | 1 | 0 | **PULITO** |

Resta aperto il MEDIO 1. Per la regola del progetto va corretto, oppure scritto con il motivo, e la correzione ripassa
da un revisore nuovo. È una correzione di codice di analisi e di una cifra nella relazione, senza corse di misura.
