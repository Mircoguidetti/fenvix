# plan-ceo-review sulle correzioni del giro 9 (giro 10, 19/12/2026)

- **Skill:** gstack `plan-ceo-review` 1.111.7.0 (`/root/.claude/skills/gstack/plan-ceo-review/SKILL.md`, non
  modificata), letta per intero con `sections/preamble.md`, `sections/checklist.md` e `sections/review-sections.md`
  (1.933 righe). Istanza nuova; la stessa istanza ha poi fatto la `review` (`20-review-giro10.md`).
- **Modo:** HOLD SCOPE (deciso da Claude, da rivedere: è una correzione di testo, non una capacità nuova). Profondità
  "strategia e correttezza dei numeri" (strategy-only: documento, non codice di prodotto). Le domande della skill
  (design doc, /office-hours, learnings fra progetti, TODO, voce esterna, prossimo passo) hanno preso la raccomandazione
  o il salto previsto per le sessioni lanciate da un altro agente: deciso da Claude, da rivedere.
- **Bersaglio:** `git diff e083c4d HEAD -- docs/rtl-fpga/mercato lab/rtl-fpga/mercato` (HEAD 2f1fdf1): 5 file, tutti dal
  commit 6300eef: `MERCATO.md` (+9 −7), `RICONTROLLO.md` (+15 −5), i rapporti 17 e 18 del giro 9 e
  `revisore-esterno.md` (+9). Nessun programma e nessun dato del mercato cambiato. Il ramo ha anche merge di altri
  thread (ISA v2, n4-memoria, Vivado): fuori dal compito, non letti. Domanda principale del chiamante: ci sono, nei due
  documenti **interi** e non solo nel diff, frasi che contraddicono quelle nuove su "minimo/almeno", sull'incasso
  0,80-2,4 M$, sulla S di fase 2 e il prezzo medio (soglia S 2,203), su Loongson e la Entity List, sulla soglia 27?
- **Non lanciati, per vincolo del chiamante:** `gstack-skill-start` (preambolo), telemetria, `gstack-*-log`, Codex,
  `git commit/push/fetch`, `gstack-ceo-mode-handoff` (scrive registri). Lanciati in sola lettura in un clone locale
  `/tmp/g10/clone` fermo a 2f1fdf1: `gstack-plan-reality rows --phase ceo`, `gstack-decision-search` (nessuna
  decisione salvata), `gstack-tasks prior --phase ceo-review` (`PRIOR_TASKS: none`), `gstack-review-read`
  (`NO_REVIEWS`), `gstack-state-matrix detect`, `gstack-diff-scope`. Rete: Federal Register 2023-04558 (govinfo.gov),
  AWS Customer Agreement, una ricerca sulla Entity List.
- Nessun file del repo cambiato tranne questo e `20-review-giro10.md`. Prove in `/tmp/g10/`: copia di HEAD in
  `/tmp/g10/repo` (`git archive`), uscite rifatte in `/tmp/g10/out`, conti di controllo in `/tmp/g10/conti.py` (uscita
  `/tmp/g10/out/conti.txt`).

## Esito

**PULITO: 0 CRITICO, 0 ALTO, 0 MEDIO, 4 BASSO.**

Le quattro correzioni del giro 9 sono fatte dove il giro 9 le chiedeva, e i numeri tornano con le uscite (24 uscite su
24 uguali byte per byte; 280 aziende nello stesso gruppo in tre modi). Cercando nei due documenti interi restano
quattro punti piccoli, tre dello stesso tipo di ogni giro (corretto in un punto, rimasto vecchio in un altro): la storia
dei giri 2 e 3 in `RICONTROLLO.md` dice ancora "ora" con le soglie e il 13,4 di prima di R3 (rilievo 1); le due frasi sulla
soglia 27 non dicono la stessa cosa (rilievo 2); i due "In breve" danno l'incasso senza dire che è al netto del 3% ad
AWS e contando anche Loongson, cose che ora §7 dice (rilievo 3); la nota del giro 9 elenca come rilievo una correzione
("al netto del 3%") che nessun rapporto del giro 9 contiene (rilievo 4). Nessuno cambia un numero o la conclusione.

## Conti rifatti

| Cosa | Comando | Esito |
|---|---|---|
| 11 comandi di conto di `MERCATO.md` §9 (righe 390-400) | quelli scritti in §9, da `lab/rtl-fpga/mercato` della copia | uscita 0; `cmp`: 12 file su 12 **uguali byte per byte** |
| Programmi di `ricontrollo/` | `c1_dettagli.py/.awk`, `c1_emulatore.awk \| sort`, `campione.py`, `conta_d1_github.py/.awk`, `costo_terzo.py`, `estrapola.py/.awk`, `intervalli.py`, `terzo_modo.py` e `--senza-sponsor` | 12 uscite su 12 **uguali**; `--per-azienda`: 280 su 280 nello stesso gruppo |
| 0,80-2,4 M$ (`MERCATO.md` 71, 340; `RICONTROLLO.md` 16) | `uscita_piccoli.txt`: "18 x 44620 = 803160 $", "18 x 133860 = 2409480 $" | giusto, ed è **al netto** del 3%: lordo 18 × 23 × 2.000 = 828.000 $ (`conti.txt`); PREZZI.md righe 49 e 258 "dopo il 3% ad AWS" (rilievo 3) |
| 0,76-2,28 M$ con 17 (`MERCATO.md` 347, `RICONTROLLO.md` 212) | 17 × 44.620 = 758.540; 17 × 133.860 = 2.275.620 | giusto |
| Soglia S 2,203 (`MERCATO.md` 53, 243, 341) | `uscita_piccoli.txt`: "S minimo al prezzo 23, w 0,25: 2.203"; tabella §6 righe 238-239: 15,13 a S 1,94, 26,50 a S 2,32 | giusto; "sotto S 2,2" (riga 341) è giusto con w 0,25, il w di riferimento |
| Soglia 27 e 68 (`MERCATO.md` 74; `RICONTROLLO.md` 103-104) | `uscita_estrapola.txt`: "2x - y > 52 ... il minimo è x = 27"; "x - y > 67 ... x = 68" | giusto; con le classi senza sponsor (A+B 13, C1 83) la soglia sarebbe 2x − y > 57, x ≥ 29 (`conti.txt`): "solo se almeno 27" resta vero, "con le classi di oggi" è prudente |
| 12,7% e 12,6 (`MERCATO.md` 75; `RICONTROLLO.md` 104) | 15/118 = 12,7%; 99 × 15/118 = 12,58 | giusto |
| Loongson nella Entity List dal 2/3/2023, pubblicata il 6/3/2023 (`MERCATO.md` 345-346; `RICONTROLLO.md` 211-212, 223) | WebFetch govinfo.gov `FR-2023-03-06/html/2023-04558.htm`: DATES "This rule is effective March 2, 2023"; "Federal Register Volume 88, Number 43 (Monday, March 6, 2023)"; voce "Loongson Technology ... Beijing ... For all items subject to the EAR" | giusto |
| AWS Customer Agreement §11.6 | WebFetch aws.amazon.com/agreement ("Last Updated" 29/10/2026): §11.6 Trade Compliance, il cliente dichiara di non essere in liste di parti vietate o ristrette | giusto |
| Riga 9 della tabella dei giri (`RICONTROLLO.md` 152) | `17-…` "0 CRITICO, 0 ALTO, 1 MEDIO, 2 BASSO"; `18-…` "C 0 / A 0 / M 1 / B 2"; `revisore-esterno.md` giro 9 "0, 0, 0, 4" | giusta |
| "9 giri" (`RICONTROLLO.md` 234) | 9 righe in tabella | giusto |
| "18 nominano Verilator" (`MERCATO.md` 43) | tabella §2 riga 118: 15 + 3; `uscita_gruppi.txt` | giusto |

## Rilievi

### 1. BASSO: la storia dei giri 2 e 3 dice "ora" con le soglie e il 13,4 di prima di R3

- **Dove:** `RICONTROLLO.md` righe 162-164 (rilievi del giro 2, "corretti in questa versione"): "(ora 2x − y > 49 e
  x − y > 65)"; riga 171 (giro 3): "13,5 → 13,4".
- **Prova:** il testo di oggi, `RICONTROLLO.md` righe 103-104, dice "2x − y > 52 ... x − y > 67 ... sarebbero 12,6 delle
  99", come `uscita_estrapola.txt`. I numeri della storia sono quelli di prima di R3 (A+B 16, C1 81 fuori dalla Cina):
  81 − 32 = 49, 81 − 16 = 65, 99 × 16/118 = 13,42 (`/tmp/g10/out/conti.txt`). È lo stesso tipo di frase che il giro 9 ha
  corretto per il giro 7 ("ora ... dicono" diventato "allora ... cambiato al giro 8").
- **Perché BASSO e non MEDIO:** è solo la storia; nella stessa lista il giro 6 (riga 187) dice "soglie 27 e 68", e
  nessuna frase del testo principale è sbagliata. Fratelli in `revisore-esterno.md` righe 21 ("ora 2x − y > 49") e 34
  ("13,5 → 13,4"): lì è un registro diviso per giro, quindi "ora" vuol dire "a quel giro"; non vanno corretti.
- **Correzione proposta:** "(allora 2x − y > 49 e x − y > 65; dopo R3, giro 6, 52 e 67)" e "13,5 → 13,4 (dopo R3: 12,6)".

### 2. BASSO: i due documenti non dicono la stessa cosa sulla soglia 27

- **Dove:** `MERCATO.md` riga 75: 27 delle 99 D1 è "possibile, ma lontano dal 12,7% di chi ha una fonte";
  `RICONTROLLO.md` riga 107: "27 è possibile, 68 è lontano dai dati di oggi", che riserva "lontano" a 68.
- **Prova:** 27/99 = 27,3%, sopra il limite alto (20,1%) dell'intervallo al 95% a due code di 15/118 (Clopper-Pearson);
  con il tasso di oggi la probabilità di 27 o più su 99 è 8,05 × 10⁻⁵ (`/tmp/g10/conti.py`). Quindi anche 27 è lontano
  dai dati di oggi, come dice `MERCATO.md`; la frase di `RICONTROLLO.md` fa pensare il contrario. Le due righe vengono da
  giri diversi (la riga 75 è stata ritoccata al giro 9, "con le classi di oggi"; la 107 no). Era un'osservazione dei
  rapporti 17 e 18 del giro 9; il calcolo qui la rende un rilievo provato.
- **Perché BASSO:** nessun numero sbagliato, e tutte e due dicono "possibile" (i tassi di D1 possono essere diversi,
  riga 105).
- **Correzione proposta:** `RICONTROLLO.md` 107: "27 è possibile ma lontano dai dati di oggi (più del doppio del 12,7%);
  68 lo è molto di più".

### 3. BASSO: i due "In breve" danno l'incasso senza le due cose che ora dice §7

- **Dove:** `MERCATO.md` righe 70-71 ("Loongson non può comprare su AWS, vedi §7). Se tutte e 18 comprassero 1-3
  macchine a 23 $/h per 2.000 ore l'anno, l'incasso sarebbe 0,80-2,4 M$"); `RICONTROLLO.md` righe 16-17 ("se tutte
  comprassero al prezzo medio, 0,80-2,4 M$").
- **Prova:** (a) 18 × 23 × 2.000 = 828.000 $, non 0,80 M$: 803.160 $ è dopo il 3% ad AWS (`uscita_piccoli.txt`,
  PREZZI.md riga 49); il giro 9 lo ha scritto solo in §7 (`MERCATO.md` riga 342, "il conto è già al netto del 3% ad
  AWS"). Chi rifà il conto dall'"In breve" trova 0,83. (b) Il punto 4 dice che Loongson non può comprare e nella frase
  dopo conta tutte e 18; §7 (riga 347) dà il conto giusto per chi può comprare: 17 aziende, 0,76-2,28 M$.
- **Perché BASSO:** la differenza è del 3-6%, dentro "ordine di grandezza" che il testo stesso dichiara; il "se" rende la
  frase un'ipotesi, non un errore di conto.
- **Correzione proposta:** `MERCATO.md` 70-71: "... l'incasso, dopo il 3% ad AWS, sarebbe 0,80-2,4 M$ l'anno (0,76-2,28
  senza Loongson, §7)"; `RICONTROLLO.md` 16: stessa aggiunta.

### 4. BASSO: la nota del giro 9 elenca un rilievo che nessun rapporto del giro 9 contiene

- **Dove:** `RICONTROLLO.md` righe 221-224, "Rilievi del giro 9 ... Bassi: ...; il conto dell'incasso è al netto del 3%
  ad AWS (ora detto)".
- **Prova:** `grep -n "3%\|netto\|0,97"` su `17-plan-ceo-review-giro9.md`, `18-review-giro9.md` e `revisore-esterno.md`:
  il 3% c'è solo nelle tabelle dei conti, con esito "giusto" (17 riga 42, 18 riga 82); nessun rilievo lo chiede (17:
  rilievi 1-3; 18: rilievi 1-3; revisore giro 9: B1-B4). È un'aggiunta di chi ha corretto, presentata come rilievo.
- **Correzione proposta:** spostarla fuori dall'elenco dei rilievi: "Aggiunto anche, senza rilievo: il conto
  dell'incasso è al netto del 3% ad AWS".

### Osservazioni (non sono rilievi)

1. `MERCATO.md` riga 243: "serve S ≥ 2,2 (2,203)": a S 2,20 il prezzo massimo è appena sotto 23 (il prezzo cresce con S e
   arriva a 23 a 2,203). Arrotondamento già dichiarato fra parentesi.
2. "sotto S 2,2" (riga 341) e "vale solo sotto S 2,2" (`RICONTROLLO.md` 222) valgono con w = 0,25 (con w 0,1 la S di fase
   2 è sotto il prezzo medio anche a 2,32: 5,07 $/h, riga 239). w 0,25 è il riferimento del documento (riga 230): non è
   un errore.
3. `RICONTROLLO.md` riga 221 dice che dopo il `grep` "minimo" resta solo in §3; resta anche in §7 riga 336, che però
   diceva già "minimo rispetto al gruppo D". Frase incompleta, non sbagliata.
4. `revisore-esterno.md` riga 74 (giro 7) "Corretto: '... almeno 18 aziende e almeno 0,80-2,4 M$ ...'": registro per giro,
   cambiato al giro 8 (righe 85-86). Non da correggere.
5. Loongson ancora nella lista oggi: nessuna fonte trovata che dica che è stata tolta (ricerca del 19/12; risultati solo
   del 2023 e aggiunte del 2025-2026). L'elenco eCFR intero non l'ho letto.
6. "raddoppiando ... circa 4,8 M$" (riga 342) usa 36 = 2 × 18, con Loongson; con 17 sarebbe 4,55. Il giro 9 l'ha
   giudicato coerente perché "con lo stesso conto" è detto solo per 17; d'accordo.

## Parte strategica (sezioni della skill, HOLD SCOPE)

- **Audit di sistema:** `git log --oneline -30`: giri 1-9 del ricontrollo; in mezzo merge di altri thread (ISA v2,
  n4-memoria, Vivado). `git diff e083c4d HEAD --stat -- lab/rtl-fpga/mercato docs/rtl-fpga/mercato`: solo i 5 file del
  commit 6300eef. Nessuno stash, albero pulito (`---DIRTY--- false`), nessun `TODOS.md`, nessun `docs/designs/`,
  nessun design doc gstack. Retrospettiva: rilievi 1 e 3 sono la quinta volta (giri 6-10) che una correzione fatta in
  un punto resta vecchia in un altro.
- **Landscape:** nessuna ricerca nuova di mercato (HOLD SCOPE, correzione); lette solo le fonti citate dalle frasi
  nuove (Federal Register, contratto AWS) e una ricerca sulla Entity List.
- **Prior learnings / brain:** non lanciati (registri di gstack, vincolo del chiamante).
- **0A Premessa:** il problema vero resta "il testo dice il vero e non si contraddice?". Le correzioni del giro 9 vanno
  nella direzione giusta. Costo di non fare nulla sui rilievi: Mirco, leggendo l'"In breve", rifarebbe 18 × 23 × 2.000
  e troverebbe 0,83 invece di 0,80; nessuna decisione cambia.
- **0B Cosa c'è già:** programmi e dati bastano; le correzioni sono parole. Nessun codice nuovo.
- **0C Dove porta:**
  ```
  OGGI (6300eef)                          CON I RILIEVI 1-4                  TRA 12 MESI
  §7: incasso netto, 17 senza Loongson -> stessa cosa negli "In breve";  -> D1 cercato, G e q1 misurati:
  storia giri 2-3: "ora 49", "13,4"       storia con "allora"; soglia 27    un minimo e un massimo veri
  soglia 27: due parole diverse           detta uguale; nota del giro 9     del mercato
                                          senza il rilievo che non c'era
  ```
- **0D / 0E:** nessuna scelta nuova di approccio ("No new approach decision was needed"). Modo: HOLD SCOPE, chiesto dal
  chiamante (deciso da Claude, da rivedere). Handoff non lanciato (scrive registri): "Mode: HOLD SCOPE; approved
  decisions: none. Solo correzioni ai documenti, nessuna aggiunta."
- **0G HOLD:** 2 documenti (5 file nel diff), nessuna classe o servizio nuovo. Le correzioni proposte sono parole in 6
  punti; nessuna va rinviata.
- **0I (ora per ora):** ora 1: chi corregge cerca ogni frase sull'incasso, sulla soglia e sui numeri di prima di R3 in
  tutti e due i documenti, anche nella storia (§7 di `RICONTROLLO.md`); ore 2-3: decidere una regola sola per la storia
  ("allora ..., ora ..."); ore 4-5: rifare i `cmp` (fatto qui: uguali); ore 6+: nessuna.
- **Sezione 1 (Architettura):**
  ```
  fonti pubbliche -> dati/*.csv -> calcoli/*.py + *.awk -> uscite -> numeri e frasi scritti a mano nei due .md
                                       \-> ricontrollo/*.py + *.awk (terzo modo) -/      ^ rilievi 1-4 nascono qui
  fonti esterne (Federal Register, contratto AWS) -----------------------------------------/
  ```
  Punto debole: le frasi scritte a mano non hanno controllo contro le uscite né fra loro. Rilievi 1-3.
- **Sezione 2 (Errori):** tabella per capacità sotto. Lacuna: nessun controllo fra frasi (lo fa il giro di revisione).
- **Sezione 3 (Sicurezza):** solo indirizzi e citazioni pubbliche; `grep` del diff per chiavi e token (`AKIA`, `ghp_`,
  `sk-`, `password`, `secret`, `token`, chiavi private): solo le righe dei rapporti che dicono di averli cercati.
  Nessun rilievo.
- **Sezione 4 (Dati e casi limite):** nessun dato cambiato. Casi limite controllati: soglia 27 con le classi senza
  sponsor (diventa 29: la frase "solo se almeno 27" regge); S 2,2 contro 2,203 (osservazione 1); w diverso da 0,25
  (osservazione 2); 17 contro 36 nel "raddoppiando" (osservazione 6). Nessun rilievo nuovo oltre a 2 e 3.
- **Sezione 5 (Qualità):** rilievi 1-4 (frasi rimaste vecchie, parole diverse sullo stesso numero, elenco dei rilievi
  non tracciabile).
- **Sezione 6 (Prove):** ogni numero ha due o tre modi che coincidono (rifatti). `no_claim`: le uscite uguali non
  provano che il testo le citi giuste né che le frasi siano coerenti fra loro; è il posto dove nascono i rilievi.
- **Sezione 7 (Prestazioni):** nessun programma cambiato. No issues found.
- **Sezione 8 (Osservabilità):** la tabella dei giri e i rapporti in `gstack/` sono la traccia; la storia dice "ora" per
  numeri che non ci sono più (rilievo 1) e un rilievo che non c'era (rilievo 4).
- **Sezione 9 (Rilascio):** solo documenti; si torna indietro con git. No issues found.
- **Sezione 10 (Futuro):** reversibilità 5/5. Debito: il controllo fra frasi fatto a mano a ogni giro.
- **Sezione 11 (Design):** SKIPPED (no UI scope).

**Mappa dei guasti (capacità):**

| Capacità | Cosa può andare storto | Salvato? | Prova? | Chi lo vede |
|---|---|---|---|---|
| Conti dai dati | errore di programma | sì: due o tre modi | sì: `cmp` | uscite diverse |
| Frasi scritte a mano | una resta vecchia dopo una correzione | no | no | rilievi 1, 3 |
| Due frasi sullo stesso numero | parole diverse | no | no | rilievo 2 |
| Storia dei giri | rilievo elencato senza fonte | no | `grep` nei rapporti | rilievo 4 |
| Fonti esterne | data o voce letta male | no | WebFetch | nessun rilievo a questo giro |

0 lacune critiche (ogni riga la vede il giro di revisione, non in silenzio).

## Reality rows

`gstack-plan-reality rows --phase ceo` (7 righe di livello 1):
- REALITY: premise-table finding 22 affermazioni controllate (tabella "Conti rifatti" e rilievi), 18 giuste, 4 da correggere (rilievi 1-4), unverified=0 docs/rtl-fpga/mercato/ricontrollo/RICONTROLLO.md:164
- REALITY: already-done pass senza `git fetch` (vietato), sui ref locali: nessun commit dopo 6300eef tocca `docs/rtl-fpga/mercato` (`git log 6300eef..HEAD -- docs/rtl-fpga/mercato`: vuoto; `git diff 6300eef HEAD --stat` sulle due cartelle: vuoto) docs/rtl-fpga/mercato/MERCATO.md:70
- REALITY: surface-check pass gli 11 comandi di conto di §9 e i 13 comandi di `ricontrollo/` girano con uscita 0 sulla copia docs/rtl-fpga/mercato/MERCATO.md:390
- REALITY: binding-decisions pass `gstack-decision-search --scope branch --recent 50`: nessuna decisione salvata docs/rtl-fpga/mercato/MERCATO.md:74
- REALITY: numbers finding numeri rifatti (0,80/2,4 netti, 0,76/2,28, 2,203, 27/68, 12,7%/12,6); lordo 0,83 non detto negli "In breve" (rilievo 3) e soglie di prima di R3 nella storia (rilievo 1) docs/rtl-fpga/mercato/MERCATO.md:71
- REALITY: deferred-asks pass nessuna issue collegata; i rilievi del giro 9 sono tutti corretti docs/rtl-fpga/mercato/ricontrollo/RICONTROLLO.md:218
- REALITY: pr-count pass nessun `.gstack/ship-policy.json`; lavoro sul ramo `claude/agenti` senza PR docs/rtl-fpga/mercato/ricontrollo/RICONTROLLO.md:1

PLAN_REALITY: `gstack-plan-reality check` non lanciato (la skill lo chiede dopo il salvataggio; le 7 righe sono
presenti, 0 unverified).

## NOT in scope

- Cercare le 99 D1 o rifare lo studio: lavoro nuovo (punto 5 di `MERCATO.md` §7, serve il sì di Mirco).
- Un controllo automatico fra frasi e uscite: proposta fuori da HOLD SCOPE, non aggiunta.

## Cosa c'è già

Programmi a due o tre modi, uscite salvate, `fonti-verificate.csv`, i rapporti dei giri. Nessun riuso mancato.

## Dream state delta

Con le correzioni 1-4 i due documenti dicono la stessa cosa in ogni punto sui numeri toccati dai giri 6-9; restano
aperti, come prima, D1, G e q1 (§8 di `MERCATO.md`).

## Registro errori e guasti

Error & Rescue (capacità): "frasi scritte a mano" → nessun salvataggio automatico; chi verifica: il revisore di ogni
giro (deve cercare ogni frase corretta in tutti e due i documenti, storia compresa). Failure Modes: 5 righe sopra, 0
CRITICAL GAPS. Stale Diagram Audit: nei due documenti non ci sono diagrammi ASCII; 0.

## Implementation Tasks

- [ ] **T1 (P2, human: ~10min / CC: ~2min)** — `RICONTROLLO.md` §7 — storia dei giri 2 e 3 con "allora" e i numeri dopo R3
  - Surfaced by: rilievo 1 — righe 162-164 e 171
  - Files: docs/rtl-fpga/mercato/ricontrollo/RICONTROLLO.md
  - Verify: `grep -n "> 49\|13,4" RICONTROLLO.md` trova solo righe con "allora"
- [ ] **T2 (P2, human: ~5min / CC: ~1min)** — `RICONTROLLO.md` §4 — "27 è possibile ma lontano"
  - Surfaced by: rilievo 2 — riga 107 contro `MERCATO.md` 75
  - Files: docs/rtl-fpga/mercato/ricontrollo/RICONTROLLO.md
  - Verify: lettura delle due righe
- [ ] **T3 (P2, human: ~10min / CC: ~2min)** — "In breve" dei due documenti — incasso "dopo il 3% ad AWS" e "0,76-2,28 senza Loongson"
  - Surfaced by: rilievo 3 — `MERCATO.md` 70-71, `RICONTROLLO.md` 16-17
  - Files: docs/rtl-fpga/mercato/MERCATO.md, docs/rtl-fpga/mercato/ricontrollo/RICONTROLLO.md
  - Verify: `grep -n "0,80" MERCATO.md RICONTROLLO.md`: ogni riga dice netto o rimanda a §7
- [ ] **T4 (P3, human: ~5min / CC: ~1min)** — nota del giro 9 — "al netto del 3%" fuori dall'elenco dei rilievi
  - Surfaced by: rilievo 4 — `RICONTROLLO.md` 221-224
  - Files: docs/rtl-fpga/mercato/ricontrollo/RICONTROLLO.md
  - Verify: ogni rilievo dell'elenco si trova in `17-`, `18-` o `revisore-esterno.md` giro 9

JSONL dei task: non scritto (vincolo del chiamante: solo due file nuovi): not persisted.

## Voce esterna

`CODEX_MODE: not_installed` (`command -v codex`: assente; `codex_reviews` = enabled) e Codex vietato dal chiamante.
Riserva nativa della skill (agente `Plan` in background con timer e `TaskStop`): lo strumento Agent non è fra quelli di
questa istanza. Outside voice unavailable: Agent/Plan non offerto. Fix: lanciarlo da un'istanza che ha Agent.
(OUTSIDE_VOICE_UNAVAILABLE). Copertura esterna mancante, non "pulita": il revisore esterno nuovo (solo file e domanda)
lo lancia il chiamante, come chiede `CLAUDE.md`.

## Completion Summary

```
  +====================================================================+
  |            MEGA PLAN REVIEW — COMPLETION SUMMARY                   |
  +====================================================================+
  | Mode selected        | HOLD SCOPE                                  |
  | System Audit         | albero pulito; quinta volta che una         |
  |                      | correzione resta vecchia altrove            |
  | Step 0               | HOLD SCOPE, nessuna decisione nuova         |
  | Section 1  (Arch)    | 1 issue (frasi senza controllo: rilievi)    |
  | Section 2  (Errors)  | 5 capacità mappate, 0 GAPS critici          |
  | Section 3  (Security)| 0 issues, 0 High                            |
  | Section 4  (Data/UX) | 4 casi limite mappati, 0 unhandled          |
  | Section 5  (Quality) | 4 issues (rilievi 1-4)                      |
  | Section 6  (Tests)   | diagramma fatto, 1 gap (frasi/uscite)       |
  | Section 7  (Perf)    | 0 issues                                    |
  | Section 8  (Observ)  | 2 gaps (storia: rilievi 1 e 4)              |
  | Section 9  (Deploy)  | 0 risks                                     |
  | Section 10 (Future)  | Reversibility: 5/5, debt items: 1           |
  | Section 11 (Design)  | SKIPPED (no UI scope)                       |
  +--------------------------------------------------------------------+
  | NOT in scope         | written (2 items)                           |
  | What already exists  | written                                     |
  | Dream state delta    | written                                     |
  | Error/rescue registry| 5 rows, 0 CRITICAL GAPS                     |
  | Failure modes        | 5 total, 0 CRITICAL GAPS                    |
  | TODOS.md updates     | 0 items proposed                            |
  | Scope proposals      | 0 proposed, 0 accepted (HOLD)               |
  | CEO plan             | skipped by mode                             |
  | Outside voice        | codex: unavailable (non installato/vietato; |
  |                      | riserva Agent non disponibile)              |
  | Lake Score           | N/A                                         |
  | Diagrams produced    | 2 (architettura, dove porta)                |
  | Stale diagrams found | 0                                           |
  | Unresolved decisions | 0                                           |
  | Reality rows         | 7/7 rows, 0 unverified                      |
  +====================================================================+
```

Approval readiness: PASS (nessuna riga di decisione aperta; nessuna modifica approvata o applicata: solo rapporto).

Review Log: `gstack-review-log` e `gstack-decision-log` non lanciati (vincolo del chiamante): not persisted. Campi:
status clean, unresolved 0, critical_gaps 0, mode HOLD_SCOPE, scope 0/0/0, commit 2f1fdf1. Dashboard
(`gstack-review-read`): `NO_REVIEWS`. Prossimo passo: la `review` (fatta, `20-review-giro10.md`); `/plan-eng-review`
non serve (nessun piano tecnico). Learnings: non registrati (vincolo).

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 10 | CLEAR (PULITO: 0 C, 0 A, 0 M, 4 B) | mode: HOLD_SCOPE, 0 critical gaps |
| Outside Review | non lanciato (Codex non installato e vietato; riserva nativa non disponibile) | Independent 2nd opinion | 0 | unavailable | no completed external review |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 0 | — | — |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | — | — |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | — | — |

- **OUTSIDE COVERAGE:** codex, plan-review, non lanciato (vincolo del chiamante, non installato); nessuna revisione
  esterna completata da questa istanza.
- **VERDICT:** CEO CLEARED (PULITO, 0 critici e 0 alti; 4 bassi da correggere); eng review required (il chiamante usa
  `review` sui file: `20-review-giro10.md`).

NO UNRESOLVED DECISIONS
