# Giro 4: rilettura delle correzioni del commit d2d7dd1 (18/12/2026)

Revisore esterno indipendente (istanza di Claude separata, solo file e domanda) che esegue a mano la skill gstack
`plan-ceo-review` in modo HOLD SCOPE (testo in `/tmp/gstack/plan-ceo-review/SKILL.md` e `sections/`, letti:
SKILL.md, preamble, checklist, e di `review-sections.md` le parti System Audit, 0A-0I, sezioni 1-11, uscite richieste,
Completion Summary e report). Gli script `bin` (gstack-skill-start, gstack-plan-reality, gstack-ceo-mode-handoff,
telemetria, log di revisione) non sono installati: **saltati**. Nessun file modificato tranne questo.

Bersaglio: solo le correzioni di `git show d2d7dd1` elencate in `10-correzioni-giro3.md`, contro i rilievi di
`08-plan-ceo-review-giro3.md` e `09-revisore-esterno-giro3.md`.

## Esito: PULITO (0 CRITICO, 0 ALTO, 0 MEDIO, 3 BASSO)

## Cosa ho rifatto (comandi e risultati)

- Conto 8,90 €: `python3 -c "print(4*1.98/1.0855*1.22)"` → 8.9013; `awk 'BEGIN{printf "%.4f",4*1.98/1.0855*1.22}'` →
  8.9013. Prezzo: `lab/rtl-fpga/dati/listino-14-12/prezzi_price_list_api.csv` r. 5 `f2.6xlarge,1.9800000000`. Cambio
  e IVA: `PIANO-v3.md` r. 63 e `lab/rtl-fpga/piano-v4/costi_v4.py` r. 18 (`CAMBIO, IVA = 1.0855, 1.22`). Torna.
  `PIANO-v4.md` r. 191 (uguale al commit 924dc4a e oggi): "4 h, 8,90 €". Torna.
- Calendario, caso alto (`lab/rtl-fpga/controllo-piano/`): `calendario.py` → F6.2 85,0-92,0; N2 85,0-92,5;
  fine_progetto 92,5. `calendario_awk.sh` → fine_progetto 92,5. Uscita uguale a `risultato_calendario.txt` (`cmp`).
- Caso basso (`minimo/`): F6.2 82,5-89,5; N2 82,5-88,0; fine 89,5, uguale nei due modi e al file salvato.
- Base del piano (`lab/rtl-fpga/piano-v4/calendario.py`): F6.2 e fine 86,5. Quindi fine della fase 6 +3,0 / +5,5 g;
  N2 a 92,5 nel caso alto (+0,5 dopo F6.2). Torna con CONTROLLO r. 46-47 e PIANO r. 635.
- Nessun lavoro dipende da N2: `awk -F, 'NR>1 && $4 ~ /(^| )N2( |$)/'` sui due `lavori.csv` → nessuna riga. Torna con
  CONTROLLO r. 49.
- Caso senza N2 e N7 (copie in `/tmp/rilettura4/.` e `/tmp/rilettura4/minimo`, tolte le righe N2, N7, N7f e i loro
  nomi da `dipende_da` di F4.4 e N8): `calendario.py` e `calendario_awk.sh` → 91,0 (alto) e 89,0 (basso), F6.2 è
  l'ultimo lavoro. Quindi +2,5 / +4,5. Torna con CONTROLLO r. 51-52.
- N4 e N6a: alto 0,0-1,5 e 1,5-2,0; basso 0,0-1,0 e 1,0-1,5 (16-17/12). Il documento è del 18/12. Torna con r. 52-53.
- Citazioni nuove o cambiate: `contratti/ISA.md` r. 46 = "1. **Caricamento (una volta):**" (giusta; nessun cambio del
  file da 924dc4a); memo r. 67 = "in FNX-IR non esistono X e Z" (giusta); `CONCORRENTI-16-12.md` r. 18-21 = le due
  strade e "va stimata e approvata da Mirco" (giusta; r. 20 di r. 313 resta giusta); `parendi_tab3.csv` r. 24
  `lr10,0.45,9.27,0.37,6.27,...`, intestazione "tab. 3" (giusta).
- Tabella dei giri (CONTROLLO §4): numeri uguali a `01-`/`03-`/`04-` (giro 1), `05-`/`06-` (giro 2), `08-`/`09-`
  (giro 3). Torna.
- `grep -rn "8,92\|3-6 g"` su `docs/rtl-fpga` e `lab/rtl-fpga` fuori da `gstack/`: resta solo PIANO r. 621, che è la
  storia della correzione ("8,92 → 8,90 €"), giusta così.

## Ogni correzione risolve il suo rilievo?

| Rilievo | Correzione | Risolto? | Prova |
| --- | --- | --- | --- |
| CEO M1, esterno M1 (8,92 €) | 8,90 € in 6 punti, con il conto dal listino | Sì | conto sopra; CONTROLLO r. 44, 175, 222, 228; D6; PIANO r. 632 |
| Esterno M2 (strada b di Lotus tolta) | in D6 come scelta di Mirco | Sì (vedi B2) | CONTROLLO r. 314, r. 363; `CONCORRENTI-16-12.md` r. 18-21 |
| CEO B1, esterno B3 ("+6 g", N2 critico) | fine della fase 6 +3-5,5; N2 a 92,5; nessun lavoro dipende da N2 | Sì | calendario sopra |
| CEO B2, esterno B4 (riga 57) | tab. 3 dal file; "deciso da Claude, da rivedere" | Sì | `parendi_tab3.csv` r. 24; CONTROLLO r. 160 e r. 382 |
| CEO B3 (no a D6) | +2,5-4,5 senza N2 e N7; cosa succede senza N2 | Sì, in CONTROLLO (vedi B1, B3) | copia in /tmp sopra |
| Esterno B1, B2 (ISA r. 46, memo r. 67) | corrette | Sì | `sed -n` sopra |
| Esterno B5 (N4 e N6a prima di oggi) | scritto | Sì (vedi B3) | calendario sopra |

## Rilievi

### B1. BASSO: il numero 89,0-91,0 non ha un programma salvato e nel testo non è rifatto da chi scrive

- CONTROLLO r. 52: "(89,0-91,0, rifatto dal revisore del giro 3 togliendo quelle righe)". Il conto viene da `08-`
  r. 130-131 (copia in `/tmp/d6`, solo `calendario_awk.sh`), che non è nel repo.
- `CLAUDE.md`, Calcoli: "Ogni calcolo: [...] fatto da un programma salvato con i dati, rifatto in un secondo modo
  indipendente". Qui non c'è né il `lavori.csv` senza le tre righe né l'uscita salvata.
- Il numero è giusto: rifatto oggi nei due modi (sopra), 89,0 e 91,0. Effetto: nessuno sui numeri, solo la regola.
- Correzione: salvare i due `lavori.csv` senza N2, N7, N7f (per esempio `controllo-piano/senza-d6/`) con le uscite di
  python e awk, e citarli.

### B2. BASSO: la strada (b) di Lotus ha due regole diverse in due punti

- CONTROLLO r. 314: "La strada (b) [...] la propongo dopo la (a)" (cioè: dopo, comunque).
- CONTROLLO r. 363, D6, raccomandazione: "la (b) solo se la (a) non si può fare" (cioè: solo se la (a) fallisce).
- La decisione resta a Mirco in tutti e due i punti, quindi non è una decisione presa da Claude; ma sono due
  raccomandazioni diverse. Correzione: la stessa frase in r. 314 e in D6.

### B3. BASSO: il §11 del piano non ha le due note chieste da CEO B1 e B3

- `08-` B1 e B3 chiedevano, anche in PIANO r. 636, che nel caso alto N2 finisce mezza giornata dopo (92,5) e che
  "+3-5,5" vale con il sì a D6 (senza N2 e N7: +2,5-4,5). PIANO r. 634-637 oggi dice solo "spostano la fine della fase 6
  di 3-5,5 giorni".
- Non è sbagliato (parla della fase 6 e rimanda a CONTROLLO.md, dove le due note ci sono, r. 47 e r. 51-52), ma chi
  legge solo il piano non vede che la 5b può finire a 92,5 né che il numero dipende da D6.
- Nota a margine, senza voto: CONTROLLO r. 53 "si fanno adesso, prima del core" per N4 e N6a si legge come una partenza.
  Per `CLAUDE.md` (Autorizzazione, punto 5) un lavoro che non è il seguito di un piano già approvato da Mirco chiede il
  suo sì; le aggiunte N1-N9 sono una proposta del controllo. Meglio "si fanno appena le aggiunte sono approvate, prima
  del core".

## Cosa non ho trovato

- Nessuna citazione file:riga sbagliata fra quelle introdotte o cambiate da d2d7dd1.
- Nessun numero che non torna: 8,90; 89,5-92,0; 92,5; 89,0-91,0; +3-5,5; +2,5-4,5; tabella dei giri.
- Nessuna contraddizione con PIANO §9 (non nomina N2 e N7: le decisioni sono in §11 e in CONTROLLO §3) e §11 (stessi
  numeri, stesse voci N1-N9, "sì di Mirco" su N2 e N7).
- Nessuna decisione di Mirco presa da Claude: D6 (N2, N7, strada a/b) resta a Mirco; la tolta di N10 è segnata "deciso
  da Claude, da rivedere" (r. 160 e r. 382).

---

## Passi della skill (HOLD SCOPE, fatti a mano)

**System audit.** `git show d2d7dd1 --stat`: 5 file (PIANO 4 righe, CONTROLLO 46, tre rapporti nuovi). Letti
`CLAUDE.md`, i rapporti 08, 09, 10. Nessun TODOS.md per questo lavoro; nessun design doc di office-hours per il
controllo (script `gstack-design-doc-find` saltato).

**0A Premessa.** Il problema vero: il controllo deve dare a Mirco numeri e citazioni giuste e lasciargli le sue
decisioni. Le correzioni toccano proprio questo. Costo di non farle: un numero diverso dal piano (8,92) e una scelta
tolta a Mirco (strada b).

**0B Cosa esiste già.** Programmi `calendario.py`, `calendario_awk.sh`, `costi_v4.py`, listino salvato: riusati,
nessun programma nuovo serviva, tranne per il caso "no a D6" (B1).

REALITY (righe fatte a mano, script `gstack-plan-reality` saltato):
- REALITY: premise-table pass unverified=0 (ogni numero rifatto) `10-correzioni-giro3.md:5-13`
- REALITY: already-done pass le 7 correzioni sono nel commit `CONTROLLO.md:44-53`
- REALITY: surface-check pass solo testo, nessun codice `git show d2d7dd1 --stat`
- REALITY: binding-decisions pass D6 resta a Mirco `CONTROLLO.md:363`
- REALITY: numbers finding 89,0-91,0 giusto ma senza programma salvato (B1) `CONTROLLO.md:52`
- REALITY: deferred-asks pass nessun issue collegato
- REALITY: pr-count pass un commit, nessuna PR
- PLAN_REALITY: non eseguito (script saltato); 7/7 righe scritte a mano.

**0C Stato ideale.** Oggi: controllo con numeri giusti e decisioni a Mirco. Questo commit: chiude i rilievi del
giro 3. Fra 12 mesi: piano e controllo che si aggiornano con un programma solo. Il commit va in quella direzione.

**0D Alternative.** Nessuna scelta aperta: ogni rilievo aveva una correzione di una riga.

**0E Modo.** HOLD SCOPE, come chiesto. Script `gstack-ceo-mode-handoff` saltato.

**0F, 0H.** Non si applicano (solo per i modi di espansione).

**0G HOLD.** 5 file, nessuna classe: sotto la soglia di complessità. La correzione più piccola per ogni rilievo è una
riga di testo: fatta così. Nessuna aggiunta oltre i rilievi.

**0I Ore.** Ora 1: salvare il caso senza D6 (B1). Ora 2: una frase per la strada (b) (B2) e due note nel §11 (B3).

## Sezioni 1-11

1. **Architettura.** Il calendario ha due fini (fase 6 e 5b): ora il testo le separa. Nessun rilievo.
2. **Errori e rimedi.** Il percorso "Mirco dice no" a D6 ora ha un esito scritto (D6) e un numero (r. 51-52). Rilievo B1.
3. **Sicurezza.** Nessuna spesa avviata: 8,90 € "da chiedere con la 5b"; strada (b) con ore r7i solo col sì. Nessun rilievo.
4. **Dati e casi limite.** Caso basso / alto / senza D6: tutti e tre rifatti. Nessun altro rilievo.
5. **Qualità.** Due raccomandazioni diverse per la strada (b): B2.
6. **Prove.** Ogni numero rifatto in due modi, tranne il caso senza D6 nel repo (B1).
7. **Prestazioni.** Non si applica.
8. **Osservabilità.** Uscite salvate e confrontabili con `cmp`, tranne il caso senza D6 (B1).
9. **Rilascio.** `git revert d2d7dd1` riporta indietro senza effetti su altri file. Nessun rilievo.
10. **Futuro.** Reversibilità 5/5; debito: B1, B3.
11. **Design.** SKIPPED (nessuna interfaccia).

## Registri

NOT in scope: tutto il resto di CONTROLLO.md e del piano non toccato da d2d7dd1 (già riletto nei giri 1-3).

What already exists: calendario e costi del piano (riusati).

Error & Rescue Registry (capacità):

| Capacità | Come può sbagliare | Rimedio | Chi verifica |
| --- | --- | --- | --- |
| Fine del calendario | lavori.csv non aggiornato | due programmi e `cmp` con i file salvati | chi cambia lavori.csv |
| Caso senza D6 | numero non riproducibile dal repo | rifatto in /tmp, giusto | B1: salvarlo |
| Costo N2 | prezzo arrotondato | conto dal listino | fatto |

Failure Modes Registry:

```
  CAPACITÀ         | GUASTO                 | RIMEDIO? | PROVA? | SI VEDE? | SCRITTO?
  -----------------|------------------------|----------|--------|----------|---------
  fine fase 6/5b   | due fini confuse       | Sì       | Sì     | Sì       | Sì
  caso no a D6     | numero senza programma | Sì       | No(repo)| Sì      | Sì
  strada (b)       | due regole diverse     | Sì (Mirco decide) | n/a | Sì | Sì
```

Nessuna riga con RIMEDIO=N, PROVA=N e silenziosa: zero CRITICAL GAP.

Diagramma (decisione D6 e fine):

```
  D6 sì  -> N2 (5b) e N7/N7f (fase 4) -> fine fase 6: 89,5-92,0 ; fine 5b: 88,0 / 92,5
  D6 no  -> niente N2, N7, N7f        -> fine fase 6 = fine: 89,0-91,0
  N7 strada (a) prima; (b) decide Mirco (r. 314 e D6 da allineare: B2)
```

Stale diagram audit: nessun diagramma ASCII nei file toccati.

## Riepilogo

```
  +====================================================================+
  |            MEGA PLAN REVIEW — COMPLETION SUMMARY                   |
  +====================================================================+
  | Mode selected        | HOLD SCOPE                                  |
  | System Audit         | 5 file, solo testo                          |
  | Step 0               | HOLD; nessuna scelta aperta                 |
  | Section 1  (Arch)    | 0 issues found                              |
  | Section 2  (Errors)  | 3 error paths mapped, 0 GAPS (B1 basso)     |
  | Section 3  (Security)| 0 issues found, 0 High severity             |
  | Section 4  (Data/UX) | 3 edge cases mapped, 0 unhandled            |
  | Section 5  (Quality) | 1 issue found (B2)                          |
  | Section 6  (Tests)   | Diagram produced, 1 gap (B1)                |
  | Section 7  (Perf)    | 0 issues found                              |
  | Section 8  (Observ)  | 1 gap found (B1)                            |
  | Section 9  (Deploy)  | 0 risks flagged                             |
  | Section 10 (Future)  | Reversibility: 5/5, debt items: 2           |
  | Section 11 (Design)  | SKIPPED (no UI scope)                       |
  +--------------------------------------------------------------------+
  | NOT in scope         | written (1 item)                            |
  | What already exists  | written                                     |
  | Dream state delta    | written                                     |
  | Error/rescue registry| 3 rows, 0 CRITICAL GAPS                     |
  | Failure modes        | 3 total, 0 CRITICAL GAPS                    |
  | TODOS.md updates     | 0 items proposed                            |
  | Scope proposals      | 0 proposed (HOLD)                           |
  | CEO plan             | skipped by mode                             |
  | Outside voice        | questo rapporto è la voce esterna           |
  | Lake Score           | N/A                                         |
  | Diagrams produced    | 1 (decisione D6)                            |
  | Stale diagrams found | 0                                           |
  | Unresolved decisions | 0 nuove (D1-D6 restano di Mirco)            |
  | Reality rows         | 7/7 a mano (PLAN_REALITY non eseguito)      |
  +====================================================================+
```

Rilievi: 0 CRITICO, 0 ALTO, 0 MEDIO, 3 BASSO. **Esito: PULITO.** Log di revisione, cruscotto e telemetria: non
salvati (script saltati).

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` (a mano) | Scope & strategy | 4 (questa rilettura) | CLEAR (0 CRITICO, 0 ALTO) | 3 BASSO; mode: HOLD_SCOPE, 0 critical gaps |
| Outside Review | istanza di Claude separata | Independent 2nd opinion | 1 | completata | stessa istanza di questo rapporto |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 1 (giro 1, `02-`) | non rifatta su d2d7dd1 | - |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | skipped (no UI) | - |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | skipped | - |

- **OUTSIDE COVERAGE:** revisore esterno = questa istanza; ha coperto solo le correzioni di d2d7dd1.
- **VERDICT:** CEO CLEARED sulle correzioni del giro 3. eng review required (non rifatta su questo commit).

NO UNRESOLVED DECISIONS
