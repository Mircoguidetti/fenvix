# plan-ceo-review sulle correzioni del giro 7 (giro 8, 19/12/2026)

- **Skill:** gstack `plan-ceo-review` 1.111.7.0 (`/root/.claude/skills/gstack/plan-ceo-review/SKILL.md`, non
  modificata), letta per intero con `sections/preamble.md`, `sections/review-sections.md` (1.933 righe) e
  `sections/checklist.md`. Istanza nuova e separata.
- **Modo:** HOLD SCOPE (deciso da Claude, da rivedere: è una correzione, non una capacità nuova). Profondità
  "strategia e correttezza dei numeri" (strategy-only: è un documento, non codice di prodotto). Le altre domande della
  skill (design doc, /office-hours, learnings fra progetti, TODO, voce esterna, prossimo passo) hanno preso la
  raccomandazione o il salto previsto per le sessioni lanciate da un altro agente: deciso da Claude, da rivedere.
- **Bersaglio:** commit 65913c7 contro la base 1320013, `git diff 1320013 65913c7` (6 file, +461 −16): testo di
  `MERCATO.md` (+16 −9) e `RICONTROLLO.md` (+28 −7), una riga nuova in `ricontrollo/fonti-verificate.csv`, i rapporti del
  giro 7. Domande: le correzioni dei rilievi del giro 7 dicono il vero? Ogni numero nuovo o riscritto torna con i dati?
- **Non lanciati, per vincolo del chiamante:** `gstack-skill-start` (preambolo), telemetria, `gstack-*-log`
  (registri di review, decisioni, learnings), Codex, `git commit/push/fetch`. Lanciati solo in sola lettura:
  `gstack-plan-reality rows --phase ceo`, `gstack-decision-search` (nessuna decisione salvata), `gstack-state-matrix
  detect`, `gstack-diff-scope`. Rete: WebFetch di due annunci di furiosa.ai e della PR 797 di bsg_manycore.
- Nessun file del repo cambiato tranne questo e `16-review-giro8.md`. Prove in `/tmp/g8/` (fuori dal repo): copia del
  commit in `/tmp/g8/repo` (`git archive 65913c7`), uscite dei programmi di `ricontrollo/` in `/tmp/g8/out`, prova per
  mutazione in `/tmp/g8/mut`, clone locale al commit in `/tmp/g8/clone` (per gli strumenti di gstack).

## Esito

**PULITO: 0 CRITICO, 0 ALTO, 1 MEDIO, 4 BASSO.**

Le correzioni del giro 7 sono fatte e dicono il vero nei numeri: 24 (non 25), 15 comandi in §9, BSG PR 797 più recente
(26/11/2026) e meno favorevole (39,6), mutazione dopo R3 59 e 82, secondo annuncio di FuriosaAI con indirizzo (pagina
letta: UVM, Python, squadra "Emulation", niente Verilator), "C1 fuori: 81" spiegato, FuriosaAI detta in §10-bis. Tutti
i conti rifatti su una copia danno uscite uguali byte per byte. La correzione dell'ALTO del giro 7 ("il mercato è troppo
piccolo" → "quello che si vede è piccolo, è un minimo") è giusta nella direzione, ma ha trasformato 18 aziende e
0,80-2,4 M$ in un **minimo** ("almeno ... con il problema"), mentre lo stesso documento dice che per 7 delle 15 aziende
fuori dalla Cina la prova non mostra il problema (rilievo 1, MEDIO). La conclusione non cambia: il mercato visibile dei
soli test Verilator è piccolo, anzi lo è di più; il Piano B resta la strada.

## Conti rifatti

Copia del commit in `/tmp/g8/repo` (`git archive 65913c7 | tar -x`), comandi lanciati da `lab/rtl-fpga/mercato`.

| Cosa | Comando | Esito |
|---|---|---|
| 11 comandi di conto di `MERCATO.md` §9 (righe 381-391; tolte le 2 ricerche GitHub, la prova UVM e la prova slang, come chiesto) | quelli scritti in §9 | uscita 0 per tutti; `cmp` con il repo: 12 file su 12 **uguali byte per byte** (`aziende-tutte.csv`, `prove.csv`, `gruppi-per-azienda.csv`, `uscita_gruppi*.txt` ×3, `uscita_velocita*.txt` ×2, `uscita_costo*.txt` ×2, `uscita_piccoli*.txt` ×2) |
| Programmi di `ricontrollo/` (comando in testa a ogni file) | `c1_dettagli.py/.awk`, `c1_emulatore.awk \| sort`, `campione.py`, `conta_d1_github.py/.awk`, `costo_terzo.py`, `estrapola.py/.awk`, `intervalli.py` (e la riga awk del commento), `terzo_modo.py` e `--senza-sponsor` | uscita 0; 12 uscite su 12 **uguali byte per byte**; awk dell'intervallo: 73.5 |
| Terzo modo per azienda | `terzo_modo.py --per-azienda` contro `dati/gruppi-per-azienda.csv` | 280 su 280 nello stesso gruppo |
| Mutazione dopo R3 (`RICONTROLLO.md` riga 36) | in una copia, `prove.py` riga 60 ridotta a `('1',)`, poi `gruppi.py` e `terzo_modo.py` | `gruppi.py` → `C1;59;1;60`; `terzo_modo.py` → `C1;82;1;83`: **59 e 82, giusto**. Prima di R3 58 e 81 (`03-plan-ceo-review-giro2.md` riga 40: "C1 fuori 58", "C1 81"): giusto |
| "§9 ha 15 comandi" (`RICONTROLLO.md` riga 27) | righe 381-395 di `MERCATO.md` | 15 righe: 11 di conto + 2 GitHub + UVM + slang: giusto |
| "pyslang non è installato su questa macchina" (riga 28) | `ls /home/claude/venv-slang/bin/python`, `python3 -c "import pyslang"` | non esiste, `ModuleNotFoundError`: giusto |
| "VCS & co. 24" (`MERCATO.md` riga 312) | `uscita_gruppi.txt` `sim_comm;24;0;116;3` | giusto |
| "83 più di 4 volte 18" (riga 72) | 83/18 = 4,61 | giusto nel campione |
| 0,80 / 2,4 / 4,8 M$ (righe 69, 334-335) | `uscita_piccoli.txt`: 803.160, 2.409.480, 4.818.960 | giusti |
| BSG PR 797 "più recente e meno favorevole, 39,6" (righe 59-60) | `uscita_velocita.txt` `39.611`; `tempi-commerciale-verilator.csv` 713 s / 18 s; WebFetch della PR: aperta il 26/11/2026, "713 s instead of 18 s"; GEM è DAC 2025, ESSENT e Snyder 2020 | giusto |
| "C1 fuori: 81" (`RICONTROLLO.md` righe 72-74) | `campione.py` righe 9-11 tolgono FuriosaAI; `git log --follow` di `uscita_campione.txt`: un solo commit (6835746), mai cambiata | giusto |
| Secondo annuncio di FuriosaAI (`RICONTROLLO.md` righe 66-69, `fonti-verificate.csv` riga 39) | WebFetch di `.../hardware-design-verification-engineer-4005782201`: "SystemVerilog/UVM based methodologies", "Strong Python programming skills", "Design, Model, Emulation and Silicon validation teams"; "Verilator" e "cocotb" assenti. Annuncio "senior": UVM, "such as cocotb", "Emulation"; Verilator assente | citazioni giuste; "nominano UVM, cocotb ed emulazione" vale per i due insieme |
| Riga nuova del CSV | `csv.reader` e `awk -F';'` | 39 righe da 6 campi, anche la nuova (virgolette raddoppiate giuste) |
| "altre 8 righe" con `;` nella citazione (`RICONTROLLO.md` riga 201) | `awk -F';'` su `github-esito.csv` | 8 righe da 10 campi, 9 con più di 10 (FuriosaAI + 8): giusto; `terzo_modo.py` riga 81 riattacca i pezzi: giusto |
| Riga 7 della tabella dei giri (`RICONTROLLO.md` riga 149) | `13-…giro7.md` "0 CRITICO, 0 ALTO, 1 MEDIO, 2 BASSO"; `14-…giro7.md` "C 0 / A 0 / M 1 / B 3"; `revisore-esterno.md` "0, 1, 0, 3" | giusta |
| Elenco "Rilievi del giro 7, corretti" (righe 191-202) | rilievi di `13-…`, `14-…` e `revisore-esterno.md` giro 7 | tutti presenti (25, mutazione, secondo annuncio, 81, §10-bis, `;` motivato, A1, B2, B3) |
| "175 cercate, 16 con un sì" (`MERCATO.md` riga 105) dopo R3 | righe di `github-esito.csv` con almeno un 1 | 16 (FuriosaAI tiene cocotb): giusto |

## Rilievi

### 1. MEDIO: "almeno 18 aziende con il problema" e "almeno 0,80-2,4 M$" non sono un minimo con i dati del documento

- **Dove:** `MERCATO.md` righe 68-70 ("almeno 18 aziende con il problema ... prendendole tutte, almeno 0,80-2,4 M$
  l'anno"; "È un minimo"); `RICONTROLLO.md` righe 15-16 ("almeno 18 aziende e almeno 0,80-2,4 M$ l'anno; è un
  minimo"). Fratelli: `MERCATO.md` riga 335 "(almeno questo)"; `RICONTROLLO.md` riga 192-193 (la descrizione della
  correzione).
- **Prova:** il problema è definito a `MERCATO.md` riga 309: "il test RTL lungo su Verilator è lento e l'ingegnere
  aspetta". Lo stesso documento, righe 133-136: per 7 delle 15 aziende fuori dalla Cina il "sì" "dice che qualcuno
  nell'azienda usa Verilator, non che il gruppo che fa il chip lo usa per i suoi test". Controesempio con i numeri del
  repo: con la sola variante che il documento stesso calcola (`calcoli/uscita_gruppi_senza_sponsor.txt`, rifatta: A 6,
  B 10) le aziende sono **16**, e l'incasso è 0,71-2,14 M$; togliendo tutte e 7 le prove deboli restano **11** (8 fuori
  dalla Cina + 3 in Cina), 0,49-1,47 M$ (Python e awk: 16 × 44.620 = 713.920, 16 × 133.860 = 2.141.760; 11 × 44.620 =
  490.820, 11 × 133.860 = 1.472.460). Quindi 18 è il numero delle aziende che **nominano** Verilator nelle fonti (un
  minimo rispetto al gruppo D, giusto), non un minimo di aziende **con il problema**.
- **Effetto:** la conclusione non cambia (il mercato visibile è ancora più piccolo); è un'affermazione sbagliata nel
  punto che Mirco legge per primo. Le riserve sono scritte altrove (punto 1, §2, §3, §7 riga 337), ma non qui.
- **Correzione proposta:** "18 aziende nominano Verilator (per 7 delle 15 fuori dalla Cina la prova è debole, §2): il
  gruppo D può aggiungerne, le prove deboli toglierne; un massimo non lo abbiamo"; per l'incasso "0,80-2,4 M$ se tutte
  e 18 comprano (0,49-1,47 M$ senza le 7 prove deboli)".

### 2. BASSO: "Quello che i dati dicono con sicurezza è il rapporto" senza il limite del gruppo D

- **Dove:** `MERCATO.md` righe 71-72.
- **Prova:** `RICONTROLLO.md` righe 101-106 (e `ricontrollo/uscita_estrapola.txt`, rifatta): il rapporto C1/(A+B)
  scende sotto 2 se almeno 27 delle 99 D1 fuori dalla Cina usano Verilator, e "27 è possibile". La frase è vera alla
  lettera ("nel campione"), ma "con sicurezza" dice di più di quello che vale fuori dal campione; in più, un "Verilator
  non nominato" in un annuncio non vuol dire "non usato" (riga 36-37), quindi anche C1 e A+B si contano con prove di
  tipo diverso.
- **Correzione proposta:** "nel campione C1 (83) è più di 4 volte A+B (18); resta più grande di A+B a meno che almeno 68
  delle 99 D1 usino Verilator (sotto 2 con 27, possibile: `RICONTROLLO.md` §4)".

### 3. BASSO: rimandi sbagliati "§2 e §4" nel punto 4 di "In breve"

- **Dove:** `MERCATO.md` riga 71: "il gruppo D e le aziende fuori dall'elenco possono contenere altre aziende con
  Verilator, §2 e §4".
- **Prova:** `grep -n "^## " MERCATO.md`: §2 riga 99 "Dove ho cercato gli strumenti", §4 riga 171 "Velocità". Il peso di
  D e "A e B sono un minimo" sono in §3 (righe 161-164); "campione dei nomi noti" in §1 (righe 94-97); il gruppo D del
  ricontrollo in `RICONTROLLO.md` §4.
- **Correzione proposta:** "§1 e §3 (e `ricontrollo/RICONTROLLO.md` §4)".

### 4. BASSO: §4 dice ancora "GEM è il più recente" (correzione B3 del giro 7 fatta in un posto solo)

- **Dove:** `MERCATO.md` righe 191-192: "(GEM 3,20; ESSENT 0,28; Snyder 0,23-0,42). GEM è il più recente e usa design
  grandi".
- **Prova:** la tabella subito sopra (riga 183) ha BSG PR 797 del 26/11/2026 (WebFetch: aperta il 26/11/2026), più
  recente di GEM (DAC 2025). Il giro 7 (B3 del revisore esterno) ha corretto la stessa frase solo nel punto 3 di "In
  breve" (righe 59-60, "fra GEM, ESSENT e Snyder"). Qui il contesto (le tre fonti fra parentesi) la rende quasi giusta,
  ma senza "fra queste tre" è la stessa frase corretta altrove.
- **Correzione proposta:** "GEM è il più recente dei tre".

### 5. BASSO: `RICONTROLLO.md` §8 dice "6 giri" mentre la tabella ne ha ora 7

- **Dove:** `RICONTROLLO.md` riga 212: "La revisione da capo che la regola chiede è stata fatta: 6 giri".
- **Prova:** il diff aggiunge la riga 7 alla tabella (riga 149); `git show 1320013:.../RICONTROLLO.md` riga 191 diceva
  già "6 giri" con 6 righe in tabella: la frase è rimasta indietro di un giro.
- **Correzione proposta:** "7 giri" (o "un giro per riga della tabella di §7", che non invecchia).

### Osservazioni (non sono rilievi)

1. `docs/rtl-fpga/piano-b-uvm/STIMA.md` righe 14 e 29 scrivono ancora la conclusione come "mercato ... troppo piccolo".
   È la stima scritta prima del ricontrollo (descrive cosa controllare), non un risultato: non va corretta per forza,
   ma chi la legge da sola trova la formula che il giro 7 ha tolto.
2. `MERCATO.md` §10 (righe 400-419) e la sua tabella si fermano al giro 5 dello studio; i giri del ricontrollo sono in
   `RICONTROLLO.md` §7, e §10-bis rimanda lì. Coerente, nessun numero sbagliato.

## Parte strategica (sezioni della skill, HOLD SCOPE)

- **Audit di sistema:** `git log` ultimi 30 commit: i giri 1-7 del ricontrollo e, dopo 65913c7, un merge con il lavoro
  "prova licenza Vivado" (50df4e1), che non tocca `docs/rtl-fpga/mercato` né `lab/rtl-fpga/mercato` (`git diff 65913c7
  HEAD --stat` su quelle cartelle: vuoto). Nessuno stash, albero pulito. Nessun `TODOS.md`, nessun design doc gstack
  per il ramo. Retrospettiva: il tipo di errore che ritorna da 7 giri è sempre lo stesso, un numero o una frase corretti
  in un punto e rimasti vecchi in un altro (25 → 24 al giro 7, "più recente" e "6 giri" qui). Interfaccia: nessuna
  (Sezione 11 saltata).
- **Ricerca di contesto (Landscape):** non fatta come ricerca nuova; l'unica cosa di fuori che serve qui sono le fonti
  citate, rilette in rete (furiosa.ai ×2, PR 797).
- **0A Premessa:** il problema vero resta "il lavoro veloce ha saltato qualcosa che cambia il giudizio sul Piano B?". La
  correzione del giro 7 risponde a un rilievo giusto (il mercato visibile è un minimo rispetto a D). Costo di non fare
  nulla sui rilievi di questo giro: Mirco leggerebbe "almeno 18 con il problema", un minimo che i dati non reggono;
  nessuna decisione cambia (anzi il mercato dei soli test Verilator è più piccolo).
- **0B Cosa c'è già:** programmi e dati bastano; le correzioni sono parole. Nessun codice nuovo.
- **0C Dove porta:**
  ```
  OGGI (65913c7)                          CON I RILIEVI 1-5                    TRA 12 MESI
  "almeno 18 con il problema" ------>  "18 nominano Verilator; 7 deboli; --->  misure sui banchi C1 (G, q1,
  rapporto "con sicurezza"             D può aggiungerne"; soglia 27/68       licenze) e D1 cercato: un
  §4 "GEM più recente", "6 giri"       scritta; rimandi giusti                minimo e un massimo veri
  ```
- **0D / 0E:** nessuna scelta nuova di approccio ("No new approach decision was needed"). Modo: HOLD SCOPE (deciso da
  Claude, da rivedere; il chiamante l'ha chiesto). Handoff `gstack-ceo-mode-handoff` non lanciato: scrive registri di
  gstack, vietati dal chiamante. "Mode: HOLD SCOPE; approved decisions: none. Solo correzioni ai documenti, nessuna
  aggiunta."
- **0G HOLD:** 6 file nel diff, nessuna classe o servizio nuovo; lo scopo minimo è giusto. Le correzioni proposte sono
  parole in 4 punti; nessuna va rinviata.
- **0I (ora per ora):** ora 1: chi corregge deve sapere che "minimo" vale per il gruppo D e non per le prove deboli;
  ore 2-3: cercare in tutto `MERCATO.md` e `RICONTROLLO.md` (anche fuori dal diff) ogni frase uguale a quella corretta,
  non solo la prima; ore 4-5: rifare `cmp` dei conti dopo ogni cambio (fatto qui); ore 6+: nessuna.
- **Sezione 1 (Architettura):** documento → dati → programmi, senza parti nuove. Diagramma:
  ```
  fonti pubbliche -> dati/*.csv -> calcoli/*.py + *.awk -> uscite -> numeri scritti a mano in MERCATO.md / RICONTROLLO.md
                                       \-> ricontrollo/*.py + *.awk (terzo modo) -/            ^ qui nascono i rilievi
  ```
  Punto debole: l'ultimo passaggio (numeri e frasi scritti a mano) non ha controllo automatico. Rilievi 1, 3, 4, 5.
- **Sezione 2 (Errori):** tabella a livello di capacità sotto. Lacuna: nessun controllo fra testo e uscite.
- **Sezione 3 (Sicurezza):** solo indirizzi pubblici e citazioni; nessun segreto nel diff (`grep` di chiavi e token:
  nessuno). Nessun rilievo.
- **Sezione 4 (Dati e casi limite):** `fonti-verificate.csv` riga nuova con `"` raddoppiate: letta bene da `csv` e da
  `awk` (6 campi); nessun programma legge quel file. Nessun rilievo.
- **Sezione 5 (Qualità):** rilievi 3, 4, 5 (rimandi e frasi rimaste vecchie).
- **Sezione 6 (Prove):** ogni numero ha due o tre modi che girano e coincidono; la mutazione rifatta (59/82) mostra che
  il terzo modo coglie un errore di `prove.py`. Non c'è una prova che confronti i numeri del testo con le uscite: è il
  posto dove nascono i rilievi di ogni giro. `no_claim`: le uscite uguali non provano che il testo le citi giuste.
- **Sezione 7 (Prestazioni):** file di centinaia di righe, programmi da secondi. Nessun rilievo.
- **Sezione 8 (Osservabilità):** i rapporti dei giri in `gstack/` e la tabella di §7 sono la traccia; rilievo 5.
- **Sezione 9 (Rilascio):** solo documenti; si torna indietro con git. Nessun rilievo.
- **Sezione 10 (Futuro):** reversibilità 5/5. Debito: il controllo testo/uscite fatto a mano a ogni giro.
- **Sezione 11 (Design):** SALTATA (nessuna interfaccia).

**Mappa dei guasti (capacità):**

| Capacità | Cosa può andare storto | Salvato? | Prova? | Chi lo vede |
|---|---|---|---|---|
| Conti dai dati | errore di programma | sì: due o tre modi | sì: `cmp` e mutazione | uscite diverse |
| Numeri e frasi scritti a mano | uno resta vecchio dopo una correzione | no | no | rilievi 4, 5 |
| Parole su minimo e massimo | "minimo" detto di una cosa che non lo è | no | no | rilievo 1 |
| Traccia delle fonti | annuncio senza indirizzo | sì ora (riga 39 del CSV) | WebFetch | nessun rilievo |

Nessuna riga con "salvato no, prova no, nessuno lo vede": i rilievi li vede il giro di revisione. 0 lacune critiche.

**Righe di realtà** (`gstack-plan-reality rows --phase ceo`, 7 righe di livello 1):
- REALITY: premise-table finding 19 affermazioni controllate (tabella "Conti rifatti"), 17 giuste, 2 da correggere (rilievi 1 e 2), unverified=0 docs/rtl-fpga/mercato/MERCATO.md:68
- REALITY: already-done pass senza `git fetch` (vietato dal chiamante), sui ref locali: `git log 65913c7..HEAD -- docs/rtl-fpga/mercato lab/rtl-fpga/mercato` vuoto, nessun lavoro successivo sugli stessi file che faccia già queste correzioni docs/rtl-fpga/mercato/ricontrollo/RICONTROLLO.md:191
- REALITY: surface-check pass i 11 comandi di conto di §9 e i 13 comandi di `ricontrollo/` girano con uscita 0 sulla copia docs/rtl-fpga/mercato/MERCATO.md:381
- REALITY: binding-decisions pass `gstack-decision-search`: nessuna decisione salvata; la regola "esempi non contano" resta applicata (R3) docs/rtl-fpga/mercato/MERCATO.md:105
- REALITY: numbers finding tutti i numeri nuovi rifatti (24, 15, 39,6, 59/82, 4,61, 0,80/2,4/4,8); "almeno 18" non è un minimo (rilievo 1) docs/rtl-fpga/mercato/MERCATO.md:68
- REALITY: deferred-asks pass nessuna issue collegata; tutti i rilievi del giro 7 corretti o motivati docs/rtl-fpga/mercato/ricontrollo/RICONTROLLO.md:191
- REALITY: pr-count pass nessun `.gstack/ship-policy.json` (valore di base: una PR per ondata); il lavoro va sul ramo `claude/agenti` senza PR, nessuna divisione docs/rtl-fpga/mercato/ricontrollo/RICONTROLLO.md:1

`gstack-plan-reality check --phase ceo` su questo file: `PLAN_REALITY: phase=ceo rows=7/7 missing=none unverified=0
verdict=complete`.

## NOT in scope

- Riscrivere lo studio o cercare le 99 D1: è il punto 5 di `MERCATO.md` §7, lavoro nuovo (serve il sì di Mirco).
- Un controllo automatico testo/uscite: proposta fuori da HOLD SCOPE, non chiesta; non aggiunta.

## Cosa c'è già

Programmi a due o tre modi, uscite salvate, `fonti-verificate.csv`, i rapporti dei giri. Nessun riuso mancato.

## Registro errori e guasti

Error & Rescue (capacità): "numeri scritti a mano" → nessun salvataggio automatico; chi verifica: il revisore di ogni
giro. Failure Modes: 4 righe sopra, 0 CRITICAL GAPS.

## Voce esterna

Non lanciata da questa istanza: Codex vietato dal chiamante e non installato; la riserva della skill (agente `Plan` in
background con `TaskStop`) non è fra i miei strumenti. OUTSIDE_VOICE_UNAVAILABLE: copertura esterna mancante, non
"pulita". Il revisore esterno nuovo lo lancia il chiamante.

## Completion Summary

```
  +====================================================================+
  |            MEGA PLAN REVIEW — COMPLETION SUMMARY                   |
  +====================================================================+
  | Mode selected        | HOLD SCOPE                                  |
  | System Audit         | albero pulito; errore ricorrente: frasi     |
  |                      | corrette in un punto e vecchie in un altro  |
  | Step 0               | HOLD SCOPE, nessuna decisione nuova         |
  | Section 1  (Arch)    | 1 issue (testo senza controllo: rilievi)    |
  | Section 2  (Errors)  | 4 capacità mappate, 0 GAPS critici          |
  | Section 3  (Security)| 0 issues, 0 High                            |
  | Section 4  (Data/UX) | 1 edge case (CSV) mappato, 0 unhandled      |
  | Section 5  (Quality) | 3 issues (rilievi 3, 4, 5)                  |
  | Section 6  (Tests)   | diagramma fatto, 1 gap (testo/uscite)       |
  | Section 7  (Perf)    | 0 issues                                    |
  | Section 8  (Observ)  | 1 gap (rilievo 5)                           |
  | Section 9  (Deploy)  | 0 risks                                     |
  | Section 10 (Future)  | Reversibility: 5/5, debt items: 1           |
  | Section 11 (Design)  | SKIPPED (no UI scope)                       |
  +--------------------------------------------------------------------+
  | NOT in scope         | written (2 items)                           |
  | What already exists  | written                                     |
  | Dream state delta    | written (0C)                                |
  | Error/rescue registry| 4 rows, 0 CRITICAL GAPS                     |
  | Failure modes        | 4 total, 0 CRITICAL GAPS                    |
  | TODOS.md updates     | 0 items proposed                            |
  | Scope proposals      | 0 proposed, 0 accepted (HOLD)               |
  | CEO plan             | skipped by mode                             |
  | Outside voice        | codex: unavailable (vietato/non installato) |
  | Lake Score           | N/A                                         |
  | Diagrams produced    | 2 (architettura, dove porta)                |
  | Stale diagrams found | 0                                           |
  | Unresolved decisions | 0                                           |
  | Reality rows         | 7/7 rows, 0 unverified                      |
  +====================================================================+
```

Approval readiness: PASS (nessuna riga di decisione aperta; nessuna modifica approvata o applicata: solo rapporto).

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 8 | CLEAR (PULITO: 0 C, 0 A, 1 M, 4 B) | mode: HOLD_SCOPE, 0 critical gaps |
| Outside Review | non lanciato (Codex vietato e non installato; riserva nativa non disponibile) | Independent 2nd opinion | 0 | unavailable | no completed external review |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 0 | — | — |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | — | — |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | — | — |

- **OUTSIDE COVERAGE:** codex, plan-review, non lanciato (vincolo del chiamante, non installato); nessuna revisione
  esterna completata da questa istanza.
- **Registro:** `gstack-review-log` e `gstack-decision-log` non lanciati (vincolo del chiamante): righe non salvate
  (not persisted). Campi: status clean, unresolved 0, critical_gaps 0, mode HOLD_SCOPE, scope 0/0/0, commit 65913c7.
- **VERDICT:** CEO CLEARED (PULITO, 0 critici e 0 alti; 1 medio e 4 bassi da correggere); eng review required (il
  chiamante usa `review` sui file: `16-review-giro8.md`).

NO UNRESOLVED DECISIONS
