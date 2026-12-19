# plan-ceo-review sulle correzioni del giro 8 (giro 9, 19/12/2026)

- **Skill:** gstack `plan-ceo-review` 1.111.7.0 (`/root/.claude/skills/gstack/plan-ceo-review/SKILL.md`, non
  modificata), letta per intero con `sections/preamble.md`, `sections/checklist.md` e `sections/review-sections.md`
  (1.933 righe). Istanza nuova; la stessa istanza ha poi fatto la `review` (`18-review-giro9.md`).
- **Modo:** HOLD SCOPE (deciso da Claude, da rivedere: è una correzione di testo, non una capacità nuova). Profondità
  "strategia e correttezza dei numeri" (strategy-only: documento, non codice di prodotto). Le domande della skill
  (design doc, /office-hours, learnings fra progetti, TODO, voce esterna, prossimo passo) hanno preso la raccomandazione
  o il salto previsto per le sessioni lanciate da un altro agente: deciso da Claude, da rivedere.
- **Bersaglio:** commit e083c4d contro la base 65913c7. `git diff 65913c7 e083c4d` ha 17 file perché contiene il merge
  50df4e1 (lavoro "prova licenza Vivado", rivisto nei suoi giri); il commit e083c4d da solo (`git show --stat`) ha 5
  file: `MERCATO.md` (+15 −12), `RICONTROLLO.md` (+13 −3), i rapporti 15 e 16 del giro 8 e `revisore-esterno.md`.
  Bersaglio di questa skill: `MERCATO.md` e `RICONTROLLO.md` (richiesta del chiamante). Domande: ogni frase nuova o
  riscritta è vera e coerente con il resto dei due documenti? Ogni numero nuovo torna con i dati?
- **Non lanciati, per vincolo del chiamante:** `gstack-skill-start` (preambolo), telemetria, `gstack-*-log`, Codex,
  `git commit/push/fetch`, `gstack-ceo-mode-handoff` (scrive registri). Lanciati solo in sola lettura, in un clone locale
  `/tmp/g9/clone` fermo a e083c4d: `gstack-plan-reality rows --phase ceo`, `gstack-decision-search` (nessuna decisione
  salvata), `gstack-state-matrix detect`, `gstack-diff-scope`. Rete: Federal Register 2023-04558 (govinfo.gov), eCFR
  (Entity List attuale), AWS Customer Agreement, una ricerca su F2 nelle regioni AWS in Cina.
- Nessun file del repo cambiato tranne questo e `18-review-giro9.md`. Prove in `/tmp/g9/`: copia del commit in
  `/tmp/g9/repo` (`git archive e083c4d`), uscite rifatte in `/tmp/g9/out`.

## Esito

**PULITO: 0 CRITICO, 0 ALTO, 1 MEDIO, 2 BASSO.**

Le correzioni del giro 8 sono fatte e i numeri nuovi tornano: 17 × 44.620 = 758.540 e 17 × 133.860 = 2.275.620
(0,76-2,28 M$); 44.620 = 23 $/h × 2.000 h × 0,97 (PREZZI.md §4.2, dopo il 3% ad AWS); soglia 27 (2x − y > 52) e 12,7%
(15/118) come `ricontrollo/uscita_estrapola.txt`; senza sponsor A 6 e B 10; rimandi §1, §3 e `RICONTROLLO.md` §4 giusti;
Loongson è nella Entity List (Federal Register 2023-04558) e il contratto AWS §11.6 nomina la Entity List. Tre cose non
tornano: la formula che il giro 8 ha tolto ("è un minimo", "almeno 18") è rimasta in tre punti fuori dal diff (rilievo 1,
MEDIO); la frase nuova sulla S di fase 2 è vera solo per metà dell'intervallo (rilievo 2); la data della Entity List è
quella di pubblicazione, non quella di effetto (rilievo 3). La conclusione non cambia.

## Conti rifatti

| Cosa | Comando | Esito |
|---|---|---|
| 11 comandi di conto di `MERCATO.md` §9 (righe 388-398) | quelli scritti in §9, da `lab/rtl-fpga/mercato` della copia | uscita 0; `cmp` con il repo: 12 file su 12 **uguali byte per byte** |
| Programmi di `ricontrollo/` | `c1_dettagli.py/.awk`, `c1_emulatore.awk \| sort`, `campione.py`, `conta_d1_github.py/.awk`, `costo_terzo.py`, `estrapola.py/.awk`, `intervalli.py`, `terzo_modo.py` e `--senza-sponsor` | 12 uscite su 12 **uguali**; `--per-azienda`: 280 su 280 nello stesso gruppo |
| 0,76-2,28 M$ con 17 aziende (`MERCATO.md` 345, `RICONTROLLO.md` 210) | `python3 -c "print(17*44620, 17*133860)"` | 758540 2275620: giusto |
| "1-3 macchine a 23 $/h per 2.000 ore", 0,80-2,4 M$ (`MERCATO.md` 70-71, 338-339) | `studi/prezzi/PREZZI.md` righe 49 e 258-265; 23 × 2.000 × 0,97 = 44.620 | giusto (l'incasso è dopo il 3% ad AWS, come in PREZZI.md) |
| Soglia 27 e 12,7% (`MERCATO.md` 74-75) | `uscita_estrapola.txt`: "2x - y > 52 ... il minimo è x = 27"; 15/118 = 12,7% | giusto; "solo se" è una condizione necessaria (con y = 0) |
| "senza la pagina degli sponsor A 6 e B 10" (`MERCATO.md` 336, `RICONTROLLO.md` 207) | `uscita_gruppi_senza_sponsor.txt`: `A;3;3;6`, `B;10;0;10` | giusto |
| Rimandi "§1, §3 e `RICONTROLLO.md` §4" (`MERCATO.md` 73) | §1 righe 97-100 (campione dei nomi noti), §3 righe 164-167 (peso di D), `RICONTROLLO.md` §4 (gruppo D) | giusti |
| "GEM è il più recente fra queste tre" (`MERCATO.md` 194-195) | tabella riga 183-186: GEM DAC 2025, ESSENT e Snyder 2020, BSG 26/11/2026 | giusto |
| Riga 8 della tabella dei giri (`RICONTROLLO.md` 151) | `15-…` "0 CRITICO, 0 ALTO, 1 MEDIO, 4 BASSO"; `16-…` "C 0 / A 0 / M 1 / B 3"; `revisore-esterno.md` giro 8 "0, 0, 1, 1" | giusta |
| "8 giri" (`RICONTROLLO.md` 224) | 8 righe in tabella | giusto |
| Loongson nella Entity List (`MERCATO.md` 343-344) | WebFetch di govinfo.gov `FR-2023-03-06/html/2023-04558.htm`: voce "Loongson Technology", Beijing, "For all items subject to the EAR"; DATES: "This rule is effective March 2, 2023"; pubblicata il 6/3/2023 | la voce c'è; la data "dal 6/3/2023" no (rilievo 3) |
| AWS Customer Agreement §11.6 (`MERCATO.md` 344) | WebFetch di aws.amazon.com/agreement (aggiornato 29/10/2026): §11.6 "Trade Compliance", il cliente dichiara di non essere "designated on any list of prohibited or restricted parties", e nomina la Entity List del Department of Commerce | giusto |

## Rilievi

### 1. MEDIO: la formula tolta dal giro 8 ("è un minimo", "almeno 18") è rimasta in tre punti

- **Dove:** `MERCATO.md` riga 434 (§10-bis): "La conclusione regge (il mercato dei soli test Verilator che si vede oggi
  è piccolo, **ma è un minimo**: un massimo non lo abbiamo)". Fratelli: `RICONTROLLO.md` righe 193-196 (rilievi del
  giro 7 "corretti in questa versione": "ora `MERCATO.md` 'In breve' punto 4, §7 e qui 'In breve' dicono '... **almeno
  18 aziende e almeno 0,80-2,4 M$** ...'"); `MERCATO.md` riga 43, "almeno 18 usano Verilator".
- **Prova:** la correzione del giro 8 dice il contrario. `RICONTROLLO.md` righe 206-209: "'almeno 18 aziende' e
  'almeno 0,80-2,4 M$' non sono un minimo ... (ora: 'ordine di grandezza, non un minimo né un massimo')"; `MERCATO.md`
  righe 71-72: "è un ordine di grandezza, non un minimo né un massimo"; `RICONTROLLO.md` righe 16-17 uguale. `git blame`
  nel clone: la riga 434 viene da 65913c7 (giro 7) e il commit e083c4d non l'ha toccata; `grep -n "minimo\|almeno"` sui
  due file trova la formula solo in queste righe e nelle righe che la smentiscono. Le righe 193-196 dicono che i tre
  punti "ora dicono" "almeno 18 ... almeno 0,80-2,4 M$": in questa versione nessuno dei tre lo dice più. La riga 43 dice
  "usano" al presente anche per Marvell e Western Digital, la cui sola prova è la pagina degli sponsor **passati**
  (`RICONTROLLO.md` riga 61; `MERCATO.md` riga 46 "sponsor passato").
- **Effetto:** nessun numero cambia; chi legge §10-bis o la storia del giro 7 trova la formula che il giro 8 ha giudicato
  sbagliata, in contraddizione con "In breve". È lo stesso tipo di errore dei giri 7 e 8 (corretto in un punto, rimasto
  in un altro).
- **Correzione proposta:** §10-bis: "il mercato ... è piccolo; un massimo non lo abbiamo, e 0,80-2,4 M$ è un ordine di
  grandezza"; `RICONTROLLO.md` 193-196: "allora dicevano ... (il giro 8 l'ha cambiato in 'ordine di grandezza')"; riga
  43: "18 nominano Verilator" (come il punto 4).

### 2. BASSO: "con la S stimata in fase 2 il prezzo che il cliente può pagare è sotto quello medio" vale solo sotto S 2,2

- **Dove:** `MERCATO.md` righe 339-340 (frase nuova del giro 8).
- **Prova:** la tabella di §6, riga 238: S 2,32 (fase 2, alto), w 0,25 → **26,50 $/h**, sopra il prezzo medio di 23.
  Lo stesso documento, righe 52-53 e 241-242: "il prezzo medio regge solo da S 2,2 (2,203)" (`uscita_piccoli.txt`: "S
  minimo al prezzo 23, w 0,25: 2.203"). Quindi con la S di fase 2 il prezzo è sotto il medio per S 1,94-2,2 e sopra per
  S 2,2-2,32.
- **Perché BASSO e non MEDIO:** la frase sostiene "non è un minimo", che resta vera già solo con le regressioni (w = 0,
  prezzo massimo negativo, riga 234-239) e con la parte bassa della fase 2; manca una parola, il numero non cambia.
- **Correzione proposta:** "con la S stimata in fase 2 può essere sotto (sotto S 2,2, §6)".

### 3. BASSO: Loongson è nella Entity List dal 2/3/2023, non dal 6/3/2023

- **Dove:** `MERCATO.md` riga 343 "dal 6/3/2023"; `RICONTROLLO.md` righe 209-210 "dal 6/3/2023".
- **Prova:** Federal Register 2023-04558 (govinfo.gov, Vol. 88 n. 43, lunedì 6/3/2023, pagine 13673-13686), sezione
  DATES: "This rule is effective March 2, 2023". Il 6/3 è la data di pubblicazione.
- **Correzione proposta:** "dal 2/3/2023 (regola pubblicata il 6/3/2023)".

### Osservazioni (non sono rilievi)

1. `MERCATO.md` riga 75 dice che 27 delle 99 D1 è "possibile, ma lontano dal 12,7%"; `RICONTROLLO.md` riga 107 dice
   "27 è possibile, 68 è lontano dai dati di oggi". Non è un errore (27,3% è poco più del doppio di 12,7%), ma le due
   frasi usano "lontano" per cose diverse.
2. Che Loongson sia ancora nella lista oggi non l'ho riletto: la pagina eCFR (aggiornata al 23/10/2026) si ferma, per la
   lunghezza, prima delle voci cinesi con la L. Non c'è nessuna fonte che dica che è stata tolta.
3. Le regioni AWS in Cina sono gestite da Sinnet e NWCD con un contratto loro; se lì ci sia la f2.48xlarge non l'ho
   trovato (ricerca: solo F1 in anteprima nel 2018). La riga di riferimento è la f2 in Virginia, quindi "su AWS non può
   essere nostra cliente" vale dentro la riga.
4. `MERCATO.md` riga 167 "i gruppi A e B sono un **minimo**, non una stima" è detto del gruppo D (frase prima: "D è quasi
   metà"): giusto in quel senso; la riga 335 ha la riserva sulle prove deboli. Non è un fratello del rilievo 1.

## Parte strategica (sezioni della skill, HOLD SCOPE)

- **Audit di sistema:** `git log --oneline -30`: i giri 1-8 del ricontrollo e il lavoro Vivado (merge 50df4e1, 1ce374e).
  `git diff 65913c7 e083c4d --stat -- lab/rtl-fpga/mercato docs/rtl-fpga/mercato`: solo i 5 file del commit; nessun
  programma o dato del mercato cambiato. Nessuno stash, albero pulito, nessun `TODOS.md`, nessun `docs/designs/`, nessun
  design doc gstack. Retrospettiva: il rilievo 1 è la quarta volta (giri 6, 7, 8, 9) che una formula corretta in un punto
  resta vecchia in un altro.
- **Landscape:** nessuna ricerca nuova di mercato (HOLD SCOPE, correzione); le sole fonti di fuori lette sono quelle
  citate dalle frasi nuove (Federal Register, contratto AWS).
- **Prior learnings / brain:** non lanciati (registri di gstack, vincolo del chiamante).
- **0A Premessa:** il problema vero resta "il testo dice il vero e non si contraddice?". Le correzioni del giro 8 vanno
  nella direzione giusta (meno sicurezza su un numero che non è un minimo). Costo di non fare nulla sui rilievi: Mirco
  troverebbe in §10-bis la formula vecchia; nessuna decisione cambia.
- **0B Cosa c'è già:** programmi e dati bastano; le correzioni sono parole. Nessun codice nuovo.
- **0C Dove porta:**
  ```
  OGGI (e083c4d)                        CON I RILIEVI 1-3                   TRA 12 MESI
  In breve: "ordine di grandezza" --->  stessa formula in §10-bis,  --->   D1 cercato, G e q1 misurati:
  §10-bis: "è un minimo" (vecchio)      nella storia del giro 7 e         un minimo e un massimo veri
  "S fase 2 sotto il medio"             al punto 1; "sotto S 2,2";
  "dal 6/3/2023"                        "dal 2/3/2023"
  ```
- **0D / 0E:** nessuna scelta nuova di approccio ("No new approach decision was needed"). Modo: HOLD SCOPE, chiesto dal
  chiamante (deciso da Claude, da rivedere). Handoff non lanciato (scrive registri): "Mode: HOLD SCOPE; approved
  decisions: none. Solo correzioni ai documenti, nessuna aggiunta."
- **0G HOLD:** 2 documenti (5 file nel commit), nessuna classe o servizio nuovo. Le correzioni proposte sono parole in
  5 punti; nessuna va rinviata.
- **0I (ora per ora):** ora 1: chi corregge deve cercare la formula in tutti e due i documenti, anche nelle parti
  storiche (§7 di `RICONTROLLO.md`); ore 2-3: decidere se la storia dei giri si riscrive o si annota ("allora diceva");
  ore 4-5: rifare i `cmp` dei conti (fatto qui: uguali); ore 6+: nessuna.
- **Sezione 1 (Architettura):**
  ```
  fonti pubbliche -> dati/*.csv -> calcoli/*.py + *.awk -> uscite -> numeri e frasi scritti a mano nei due .md
                                       \-> ricontrollo/*.py + *.awk (terzo modo) -/      ^ rilievi 1-3 nascono qui
  fonti esterne nuove (Federal Register, contratto AWS) ------------------------------------/
  ```
  Punto debole: le frasi scritte a mano non hanno controllo contro le uscite né fra loro. Rilievi 1, 2.
- **Sezione 2 (Errori):** tabella per capacità sotto. Lacuna: nessun controllo fra frasi.
- **Sezione 3 (Sicurezza):** solo indirizzi e citazioni pubbliche; `grep` del diff per chiavi e token (`AKIA`, `ghp_`,
  `sk-`, `password`, `token`): nessuno. Nessun rilievo.
- **Sezione 4 (Dati e casi limite):** nessun dato cambiato. Caso limite del conto Loongson: 17 aziende vale per l'incasso
  ma il "raddoppiando ... 4,8 M$" usa ancora 36 = 2 × 18 (riga 340): coerente perché dice "con lo stesso conto" solo
  per 17; non è un errore. Nessun rilievo.
- **Sezione 5 (Qualità):** rilievi 1 e 2 (frasi rimaste vecchie, frase troppo larga).
- **Sezione 6 (Prove):** ogni numero ha due o tre modi che coincidono (rifatti). `no_claim`: le uscite uguali non provano
  che il testo le citi giuste né che le frasi siano coerenti fra loro; è il posto dove nascono i rilievi di ogni giro.
- **Sezione 7 (Prestazioni):** nessun programma cambiato. Nessun rilievo.
- **Sezione 8 (Osservabilità):** la tabella dei giri e i rapporti in `gstack/` sono la traccia; la storia dei giri dice
  "ora dicono" per testo che non c'è più (rilievo 1).
- **Sezione 9 (Rilascio):** solo documenti; si torna indietro con git. Nessun rilievo.
- **Sezione 10 (Futuro):** reversibilità 5/5. Debito: il controllo fra frasi fatto a mano a ogni giro.
- **Sezione 11 (Design):** SALTATA (nessuna interfaccia).

**Mappa dei guasti (capacità):**

| Capacità | Cosa può andare storto | Salvato? | Prova? | Chi lo vede |
|---|---|---|---|---|
| Conti dai dati | errore di programma | sì: due o tre modi | sì: `cmp` | uscite diverse |
| Frasi scritte a mano | una resta vecchia dopo una correzione | no | no | rilievo 1 |
| Frasi nuove su §6 | dicono più di quello che dice la tabella | no | no | rilievo 2 |
| Fonti esterne nuove | data o voce letta male | no | WebFetch | rilievo 3 |

0 lacune critiche (ogni riga la vede il giro di revisione).

**Righe di realtà** (`gstack-plan-reality rows --phase ceo`, 7 righe di livello 1):
- REALITY: premise-table finding 16 affermazioni controllate (tabella "Conti rifatti" e rilievi), 13 giuste, 3 da correggere (rilievi 1-3), unverified=0 docs/rtl-fpga/mercato/MERCATO.md:434
- REALITY: already-done pass senza `git fetch` (vietato), sui ref locali: `git log e083c4d..HEAD` vuoto, nessun lavoro successivo che faccia già queste correzioni docs/rtl-fpga/mercato/ricontrollo/RICONTROLLO.md:206
- REALITY: surface-check pass gli 11 comandi di conto di §9 e i 13 comandi di `ricontrollo/` girano con uscita 0 sulla copia docs/rtl-fpga/mercato/MERCATO.md:388
- REALITY: binding-decisions pass `gstack-decision-search --scope branch --recent 50`: nessuna decisione salvata docs/rtl-fpga/mercato/MERCATO.md:68
- REALITY: numbers finding numeri nuovi rifatti (0,76/2,28, 44.620, 27, 12,7%, A 6/B 10); "S di fase 2 sotto il medio" non vale sopra S 2,2 (rilievo 2) docs/rtl-fpga/mercato/MERCATO.md:339
- REALITY: deferred-asks pass nessuna issue collegata; i rilievi del giro 8 sono tutti corretti o motivati (STIMA.md) docs/rtl-fpga/mercato/ricontrollo/RICONTROLLO.md:213
- REALITY: pr-count pass nessun `.gstack/ship-policy.json`; lavoro sul ramo `claude/agenti` senza PR docs/rtl-fpga/mercato/ricontrollo/RICONTROLLO.md:1

`gstack-plan-reality check` non lanciato su questo file (scrive solo l'esito a schermo, ma la skill lo chiede dopo il
salvataggio del rapporto; le 7 righe sono presenti, 0 unverified).

## NOT in scope

- Cercare le 99 D1 o rifare lo studio: lavoro nuovo (punto 5 di `MERCATO.md` §7, serve il sì di Mirco).
- Un controllo automatico fra frasi e uscite: proposta fuori da HOLD SCOPE, non aggiunta.

## Cosa c'è già

Programmi a due o tre modi, uscite salvate, `fonti-verificate.csv`, i rapporti dei giri. Nessun riuso mancato.

## Registro errori e guasti

Error & Rescue (capacità): "frasi scritte a mano" → nessun salvataggio automatico; chi verifica: il revisore di ogni
giro (deve cercare ogni formula corretta in tutti e due i documenti). Failure Modes: 4 righe sopra, 0 CRITICAL GAPS.

## Voce esterna

Non lanciata da questa istanza: Codex non installato (`command -v codex`: assente) e vietato dal chiamante; la riserva
della skill (agente `Plan` in background con timer e `TaskStop`) non è fra gli strumenti di questa istanza.
OUTSIDE_VOICE_UNAVAILABLE: copertura esterna mancante, non "pulita". Il revisore esterno nuovo lo lancia il chiamante.

## Completion Summary

```
  +====================================================================+
  |            MEGA PLAN REVIEW — COMPLETION SUMMARY                   |
  +====================================================================+
  | Mode selected        | HOLD SCOPE                                  |
  | System Audit         | albero pulito; quarta volta che una formula |
  |                      | corretta resta vecchia altrove              |
  | Step 0               | HOLD SCOPE, nessuna decisione nuova         |
  | Section 1  (Arch)    | 1 issue (frasi senza controllo: rilievi)    |
  | Section 2  (Errors)  | 4 capacità mappate, 0 GAPS critici          |
  | Section 3  (Security)| 0 issues, 0 High                            |
  | Section 4  (Data/UX) | 1 caso limite (17 contro 36) mappato, 0     |
  | Section 5  (Quality) | 2 issues (rilievi 1, 2)                     |
  | Section 6  (Tests)   | diagramma fatto, 1 gap (frasi/uscite)       |
  | Section 7  (Perf)    | 0 issues                                    |
  | Section 8  (Observ)  | 1 gap (storia "ora dicono", rilievo 1)      |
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
  | Outside voice        | codex: unavailable (non installato/vietato) |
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
| CEO Review | `/plan-ceo-review` | Scope & strategy | 9 | CLEAR (PULITO: 0 C, 0 A, 1 M, 2 B) | mode: HOLD_SCOPE, 0 critical gaps |
| Outside Review | non lanciato (Codex non installato e vietato; riserva nativa non disponibile) | Independent 2nd opinion | 0 | unavailable | no completed external review |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 0 | — | — |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | — | — |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | — | — |

- **OUTSIDE COVERAGE:** codex, plan-review, non lanciato (vincolo del chiamante, non installato); nessuna revisione
  esterna completata da questa istanza.
- **Registro:** `gstack-review-log` e `gstack-decision-log` non lanciati (vincolo del chiamante): not persisted. Campi:
  status clean, unresolved 0, critical_gaps 0, mode HOLD_SCOPE, scope 0/0/0, commit e083c4d.
- **VERDICT:** CEO CLEARED (PULITO, 0 critici e 0 alti; 1 medio e 2 bassi da correggere); eng review required (il
  chiamante usa `review` sui file: `18-review-giro9.md`).

NO UNRESOLVED DECISIONS
