# plan-ceo-review (HOLD SCOPE), giro 2: le correzioni del commit 49cac9f (18/12/2026)

Revisore: istanza di Claude nuova, con solo i file e la domanda. Skill seguita a mano da
`/tmp/gstack/plan-ceo-review/SKILL.md` e `sections/review-sections.md` (letta per intero). Nessun file toccato tranne
questo.

Bersaglio: `git show 49cac9f`: `docs/rtl-fpga/controllo-piano/CONTROLLO.md`, sezione 11 e note nelle catene di
`docs/rtl-fpga/PIANO-v4.md`, programmi in `lab/rtl-fpga/controllo-piano/`. Elenco delle correzioni:
`gstack/04-correzioni-giro1.md`; rilievi di partenza: `01-`, `02-`, `03-`.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (comando, rifatto oggi):** `calendario.py` e `calendario_awk.sh` in `controllo-piano/` e in
  `minimo/`: uscite identiche ai file `risultato_calendario*.txt` salvati (`diff` vuoto); fine 92,0 (alto) e 89,5
  (basso), picco di thread 3, margine della fase 5 15,0 e 14,0 g. `somma.py` = `risultato_somma.txt` (24,0 e 35,2);
  `somma.awk` dà lo stesso solo se si passano i due file nell'ordine `minimo/lavori.csv lavori.csv` (con un solo file
  stampa 35,2 e 0,0: va scritto come si lancia). `conta_stati.py CONTROLLO.md` e `conta_stati.awk CONTROLLO.md`:
  uguali ai file salvati (PIANO 9, FATTO 7, SUPERATO 4, FUORI 17, MANCA 19, APERTO 4, totale 60).
- **Verificato (letto, riga per riga):** tutte le righe cambiate da 49cac9f in CONTROLLO.md e PIANO-v4.md; le
  citazioni nuove: PIANO r. 41, 63, 69, 76, 117, 282-298, 310-318, 344, 434, 445, 471, 476-481, 492-496, 505-506, 533
  (al commit `924dc4a` e oggi: uguali nelle righe citate); `studi/prezzi/PREZZI.md` r. 60-66 e 229-239;
  `vendita/COME-VENDERE.md` r. 190 e 227-232; `capacita/CAPACITA.md` r. 279-282; `idee-fable/RISULTATI-RISVEGLIO.md`
  r. 11, 19, 25-29, 102-108; `esecuzione-selettiva/RISULTATO.md` r. 255; `contratti/ISA.md` r. 45;
  `debug-e-luce/memo-debug-v4.md` r. 143-147; `verilator-veloce/RISULTATI.md` r. 1-53; `fase2/NUMERI.md` r. 158;
  `lab/rtl-fpga/dati/parendi_tab3.csv`; `lab/rtl-fpga/piano-v4/lavori.csv` (nessuna fase 5b nel calendario del piano).
- **Verificato (fonte):** Parendi, arXiv 2403.04714 (versione HTML), tabella 2: le macchine di Verilator sono `ix3` =
  Intel Xeon 6348 (2 socket, 28 core per socket, 2021) e `ae4` = AMD EPYC 9554 (2022). Letto con WebFetch, riassunto
  dallo strumento, non la tabella originale a occhio.
- **Verificato (prova a parte, in una cartella temporanea, file del repo non toccati):** calendario con N2 = 7,5 g.
- **NON verificato:** il contenuto delle 18 immagini (solo contate: 18); lo spazio di GitHub Actions; le durate
  (sono stime); le porte delle URAM e i sorgenti di Lotus (come dichiarato dal documento).
- **Saltato (script gstack non installati, `~/.claude/skills/gstack/bin` non esiste):** `gstack-skill-start`,
  `gstack-skill-load`, `gstack-plan-reality`, `gstack-ceo-mode-handoff`, `gstack-review-log`, `gstack-review-read`,
  `gstack-decision-log`, `gstack-learnings-*`, `gstack-brain-cache`, `gstack-tasks`, telemetria, ricerca Aside.
  Nessuna domanda all'utente (sessione di revisione senza utente: le scelte restano a chi corregge).

## Ogni correzione contro il suo rilievo

| Rilievo | Risolto? | Prova |
| --- | --- | --- |
| CEO A1, eng 1 (N2 nel margine della fase 5) | Sì | N2 nel thread 5b dopo F5.3; `margine_S5_g` 15,0 (alto) e 14,0 (basso) contro guscio e UVM 12,08-12,50 e 8,88 g: c'è posto. Ma vedi M2 e B1 |
| CEO A2 (D4 contro r. 63) | Sì | D4 ora: core su ISA v1 (regola r. 63 rispettata), scelta prima delle sintesi; la colonna dati scrive "almeno 8 g" (0,5 + 2,5 + 5, PIANO r. 291-293: torna) |
| CEO A3, esterno M1 (O5, O8; sito) | Sì | D5 in §3; riga 58 APERTO; conteggio APERTO 4 rifatto dai programmi |
| CEO A4 (regressioni a 3×) | Sì | riga 59; note in PIANO r. 271, 346, 419; PREZZI r. 60-66 dice proprio questo |
| CEO M1 (BatchSim) | Sì | riga 60, leva R8 |
| CEO M2, eng 8 (N5 dopo la fase 1) | Sì | `N5,U6,11.5,F2.7`; N5 giorni 33-44,5; picco 3 (vedi B4) |
| CEO M3, eng 6 (C6 doppio) | Sì | in PIANO-v4.md nessun altro `N0-N10` fuori da r. 641-650 (`grep -o -w "N[0-9]+"`) |
| eng 2 (N7 prima delle sintesi) | Sì | `N7f` dipende da F4.3, F4.4 da N7f; N8 dopo N7 |
| eng 3, 4 (N5) | Sì | limite scritto (CONTROLLO r. 276-282), riga del guscio 0,5-1,5 g, totale 8,5-11,5 = CSV |
| eng 9, eng 3-nota (N1 e ISA v2; ISA r. 45) | Sì | CONTROLLO r. 199-206 |
| esterno M2 (Verilator di oggi) | In parte | riga 57 MANCA e N10 aggiunti, ma il motivo di N10 è sbagliato: M1 sotto |
| esterno M3, CEO B3, eng 7 (1,095; 1,0001) | In parte | "In breve" e D1-D2 corretti; la riga 3 della tabella dice ancora "1,00 (STIMATO ...)": B2 sotto |
| BASSI di somme (N6, N7) | Sì, con un errore nuovo | N6 1-1,5 e N7 2-3,75 tornano; ma vedi M3 (0,5 g persi) e B3 (35,2) |
| CEO B2 (piani B) | Sì | N4 (O5, O8), N6a, N8 hanno il piano B |
| CEO B4, B5 | Sì | immagini dichiarate (18, contate); N7 "STIMATO: simile" |
| esterno B2 (prova gratuita) | Sì | N0 e PIANO §9 voce 8 (COME-VENDERE r. 227-232: torna) |
| esterno B3 (memo r. 146) | No | B5 sotto |

## Rilievi (errori nuovi o correzioni che non chiudono)

### M1 (MEDIO). N10 poggia su un fatto sbagliato: il 9,27 kHz di Parendi non è "su un Xeon vecchio", e "la macchina vecchia" del rapporto 1,62-1,85 è la nostra, non quella di Parendi

- CONTROLLO r. 156 (riga 57) e r. 332-335 (N10): "Verilator multithread misurato da Parendi su un Xeon vecchio
  (`PIANO-v4.md` r. 41). Su una macchina GitHub di oggi Verilator a un thread va 1,62-1,85 volte la macchina vecchia".
- PIANO r. 41 non dice nulla della macchina ("RIPORTATO da Parendi tab. 3, riga lr10").
- La "macchina vecchia (Xeon 2,3 GHz)" di `verilator-veloce/RISULTATI.md` r. 30 è la nostra macchina virtuale:
  `fase2/NUMERI.md` r. 158 "questa CPU è lenta: Xeon a 2,3 GHz in macchina virtuale". Il rapporto 1,62-1,85 è GitHub
  contro la nostra macchina, non contro quella di Parendi.
- La macchina di Parendi per il 9,27 kHz (colonna `verilator_mt_ix3_khz`, `dati/parendi_tab3.csv` riga lr10) è un
  Intel Xeon 6348 a 2 socket, 56 core (arXiv 2403.04714, tabella 2). Sulla stessa riga la macchina AMD più nuova
  (`ae4`, EPYC 9554, 2022) dà Verilator multithread **6,27 kHz**, cioè meno di 9,27: il dato della fonte va contro
  l'idea che "il miglior Verilator di oggi va di più".
- In più la misura proposta (2 e 4 thread su una macchina GitHub da 4 vCPU, sul Rocket a 64 core) non si confronta
  con un numero preso su 56 core e su lr10: non risponde alla domanda che la motiva.
- Perché conta: è un'aggiunta nuova con un motivo che il repo e la fonte smentiscono, e tocca il traguardo 3× (la
  frase "il 3× si sposta" arriva a Mirco). Correzione: riscrivere il motivo con i due numeri di Parendi (9,27 Xeon
  6348, 6,27 EPYC 9554) e dire cosa misura davvero N10 (scala di Verilator a 2-4 thread su una CPU di oggi), oppure
  rimettere la riga 57 FUORI con questo motivo.

### M2 (MEDIO). N2 spostato nella 5b ora ha una spesa, ma il documento dice ancora "0 €" in quattro punti, uno in contraddizione con la riga accanto

- CONTROLLO r. 225-227 (nuovo): "Le ore su FPGA (2-4 h di f2.6xlarge) non sono più dentro le 40 h della prova finale:
  fino a 8,90 € (2,23 €/h, r. 471), da chiedere con la 5b".
- Stessa voce, tabella r. 217: "2-4 h di f2.6xlarge dentro le 40 h già previste (r. 434)", e r. 219 "**5-7 g, 0 € in
  più**": contraddice la frase sotto.
- CONTROLLO r. 44 ("Le aggiunte costano 0 €"), r. 171 ("Tutte 0 €") e PIANO r. 632 ("## 11. Controllo del
  18/12/2026: aggiunte (0 €)"): non più vero.
- Conto: 4 h × 2,23 €/h = 8,92 €, non 8,90 (`python3 -c "print(4*2.23)"`).
- Perché conta: una spesa chiede il sì di Mirco (`CLAUDE.md`, Autorizzazione caso 1); un titolo "0 €" la nasconde.
  Correzione: riga della tabella e totale di N2 a "fino a 8,92 € (2-4 h), con il sì di Mirco"; "0 €, tranne N2 (fino
  a 8,92 €)" in "In breve", in §2 e nel titolo della sezione 11.

### M3 (MEDIO). Il comando `debug` (0,5 g) è uscito da N9 ma non è entrato in N2: mezzo giorno sparito, e la fine del caso alto è sbagliata di 0,5 g

- Prima (commit 151a420): C9 "1,5-2,5 g" con "comando `debug` che usa C2 (0,5 g)"; C2 prima riga 1,5-2 g, totale 5-7 g.
- Dopo (49cac9f): N9 "1-2 g" (il `debug` tolto); N2 prima riga ancora 1,5-2 g, totale ancora 5-7 g, con scritto
  "comprende il comando `debug` (0,5 g dentro la prima riga)" (CONTROLLO r. 214 e r. 219). CSV: `N2,5b,7` e `N9,6,2`
  (alto), `N2,5b,5` e `N9,6,1` (basso): somma calata di 0,5 g in tutti e due i casi.
- N2 nel caso alto finisce al giorno 92,0, lo stesso giorno di F6.2: margine zero (`calendario_awk.sh`, riga
  `critici: ... N2 N7f`). Prova con N2 = 7,5 g (copia in una cartella temporanea): `fine_progetto_g,92.5` da tutti e
  due i programmi.
- Numeri giusti con il `debug` contato: somma 24,5-35,75 g (non 24-35,2), fine 89,5-92,5 (non 89,5-92), spostamento
  3-6 g (non 3-5,5). Correzione: N2 prima riga 2-2,5 g e totale 5,5-7,5 g (o rimettere 0,5 g in N9), CSV e uscite
  rifatti.

### B1 (BASSO). N2 sta sul cammino critico nel caso alto, ma il testo non lo dice

- CONTROLLO r. 47-48: "Sul cammino critico stanno N1, N6 parte b e N7". L'awk elenca fra i critici `N2` (oltre a `N1
  N6b N7f`). Di N7 è critica solo la parte `N7f`. Il calendario del piano non ha una fase 5b
  (`piano-v4/lavori.csv`: nessuna riga 5b), quindi N2 è il primo lavoro della 5b che entra nella data finale; se nella
  5b cocotb viene prima ("come cocotb", r. 222-223), la fine si sposta. Correzione: aggiungere N2 (caso alto) e scrivere
  N7f.

### B2 (BASSO). Riga 3 della tabella: "1,00 (STIMATO)" contro "1,0001 MISURATO" del resto del documento

- CONTROLLO r. 82: "con D vale 1,00 (STIMATO, stesso file r. 114, r. 132)"; r. 53-55, D1, D2 e r. 362-363: "MISURATO"
  1,0001 (`RISULTATO.md` r. 255). La correzione di eng 7 non ha toccato questa riga.

### B3 (BASSO). "35,2" è 35,25 arrotondato a pari

- `python3`: somma alta di `lavori.csv` = 35,25; `f"{35.25:.1f}"` = "35.2" (arrotondamento al pari). Somma dei titoli:
  4 + 7 + 2 + 1,5 + 11,5 + 1,5 + 3,75 + 1 + 2 + 1 = 35,25. Il testo (r. 44, PIANO 04) scrive 35,2. Con M3 diventa
  35,75.

### B4 (BASSO). "Picco di thread 3" conta come un thread solo tre lavori del thread `ctl` che corrono insieme

- `lavori.csv`: N4 (0-1,5), N6a (0-0,5), N10 (0-1,0), tutti `ctl` e senza dipendenze: tre lavori insieme nello stesso
  thread, contro "un thread fa un lavoro alla volta" (PIANO r. 76; la stessa regola usata da eng 2 per C7/C8). N10 è
  nuovo; prima erano due. In fila non cambia la fine (N4 serve a F3.1, giorno 18).

### B5 (BASSO). Citazione del memo r. 146 lasciata con un motivo falso

- `04-correzioni-giro1.md`: "lasciato: la r. 145-146 è lo stesso paragrafo". `sed -n 146p memo-debug-v4.md`: riga
  vuota; la frase è a r. 145. CONTROLLO r. 107 (riga 23) e r. 210 citano ancora r. 146.

### B6 (BASSO). Due nomi diversi per le stesse aggiunte

- CONTROLLO r. 40: "10 aggiunte, N1-N10, più ... N0"; r. 166-167: "raggruppate ... nelle aggiunte N0-N9". Manca N10.

## Parti della skill (HOLD SCOPE)

**Audit del sistema.** Ultimi commit `49cac9f` (bersaglio), `151a420`, `924dc4a`. Nessun TODOS.md toccato. Nessun
design doc (script assenti); offerta di office-hours saltata (sessione senza utente).

**0A Premessa.** Il problema vero: il piano v4 deve contenere ogni idea e decisione del repo, con numeri che escono dai
programmi. Le correzioni lo avvicinano; restano tre numeri o motivi sbagliati (M1-M3).
**0B Codice esistente.** Calendari, `somma.*`, `conta_stati.*` riusati; nessun programma nuovo.
**0C Stato ideale.** Oggi: tabella 60 righe, aggiunte N0-N10. Dopo questo giro: stessi contenuti con M1-M3 corretti.
A 12 mesi: piano che si aggiorna da solo a ogni decisione.
**0D** Nessuna scelta di strada nuova. **0E Modo:** HOLD SCOPE, chiesto dal coordinatore. **0G** Controllo di
complessità: 2 documenti + 4 file di dati, nessuna classe nuova; nessun taglio proposto. **0I** Ora 1: chi corregge deve
sapere che N2 è a margine zero (M3, B1). Ore 2-3: chi scrive il titolo "0 €" (M2). Ore 4+: rifare i due calendari e
`somma.*` dopo M3.

**Sezioni 1-10.** 1 Architettura: dipendenze corrette (eng 2, M2 del giro 1 chiusi); N2 a margine zero (B1, M3).
2 Errori e rimedi: piani B presenti per tutte le aggiunte; il piano B di N10 non risponde alla domanda (M1).
3 Sicurezza: nessun rilievo (N10 chiede il sì per minuti e cancellazioni). 4 Casi limite: `somma.awk` dipende
dall'ordine dei file (scritto sopra, nessun errore nei numeri salvati). 5 Qualità del testo: B2, B5, B6.
6 Prove: ogni conto rifatto in due modi e i due modi tornano; i due modi non possono trovare M3 (stesso CSV).
7 Prestazioni: n/a (documento). 8 Osservabilità: n/a. 9 Rilascio: titolo "0 €" della sezione 11 (M2).
10 Traiettoria: reversibilità 5/5 (testo); debito: §4 del piano non aggiornata per scelta di Mirco. 11 SKIPPED (no UI).

**Mappa errori e rimedi (capacità).** Calendario → durata persa (M3) → fine sbagliata di 0,5 g, nessun avviso → rifare
CSV. Spese → "0 €" in titolo (M2) → Mirco non vede 8,92 € → testo. Termine di confronto → motivo sbagliato (M1) →
misura che non risponde → riscrivere.

**Registro modi di guasto.** M3: RESCUED N, TEST N (i due programmi leggono lo stesso CSV), si vede solo leggendo il
testo di N9 vecchio: non silenzioso per chi legge il diff, ma silenzioso per Mirco. Nessun CRITICAL GAP.

**Diagramma (dove cade la fine, caso alto).**
```
F5.3 (78-85) --+--> F6.2 (85-92)  [cammino del piano]
               +--> N2   (85-92)  [5b, margine 0: +0,5 g di debug -> 92,5]
F4.3 (61-68) --> N7f (68-69) --> F4.4 (69-76) --> F4.5 --> F5.3
```

**REALITY (a mano; `gstack-plan-reality` assente).** premise-table pass (premesse controllate, unverified=0 sui
rilievi) CONTROLLO r. 13-35; already-done pass (riga 2 FATTO) PIANO r. 269; surface-check pass PIANO r. 641-650;
binding-decisions pass (D1-D5 a Mirco) CONTROLLO r. 365-376; numbers finding (M2, M3, B3) CONTROLLO r. 44, 219;
deferred-asks pass (nessuna issue); pr-count n/a (nessuna PR) → pass. PLAN_REALITY: non eseguito (script assente).

**NOT in scope:** cambiare i file del controllo; merito tecnico delle stime. **What already exists:** calendari,
`margine.py`, `somma.*`, `conta_stati.*`. **Dream state delta:** a 3 correzioni di testo dal piano completo.
**Stale Diagram Audit:** §4 del piano vecchia per scelta dichiarata.

## Voce esterna

Codex non installato; riserva nativa (agente Plan con timer) non disponibile in questa sessione di revisore. Nessuna
revisione esterna completata (OUTSIDE_VOICE_UNAVAILABLE). Questa revisione è essa stessa l'istanza indipendente chiesta
dal coordinatore.

## Completion summary

```
  +====================================================================+
  | Mode selected        | HOLD SCOPE                                  |
  | System Audit         | 49cac9f; programmi rifatti, uscite uguali   |
  | Step 0               | HOLD, nessuna scelta nuova                  |
  | Section 1  (Arch)    | 2 issues (M3, B1)                           |
  | Section 2  (Errors)  | 3 capacità mappate, 0 GAPS critici          |
  | Section 3  (Security)| 0 issues                                    |
  | Section 4  (Data/UX) | 1 caso limite (somma.awk), 0 non gestiti    |
  | Section 5  (Quality) | 3 issues (B2, B5, B6)                       |
  | Section 6  (Tests)   | 1 gap (i due modi non vedono M3)            |
  | Section 7  (Perf)    | n/a                                         |
  | Section 8  (Observ)  | n/a                                         |
  | Section 9  (Deploy)  | 1 rischio (M2)                              |
  | Section 10 (Future)  | Reversibilità 5/5, debito 1                 |
  | Section 11 (Design)  | SKIPPED (no UI scope)                       |
  | Outside voice        | unavailable                                 |
  | Lake Score           | N/A                                         |
  | Unresolved decisions | 0 di questa revisione                       |
  +====================================================================+
```

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 2 | CLEAR (0 CRITICO, 0 ALTO) | 3 MEDIO, 6 BASSO |
| Outside Review | nessuno | Independent 2nd opinion | 0 | unavailable | no completed external review |

- **OUTSIDE COVERAGE:** Codex assente, riserva nativa non disponibile.
- **VERDICT:** CEO CLEAR per la regola del progetto (zero CRITICO e zero ALTO); MEDIO e BASSO da correggere o scrivere
  con il motivo, e da far rileggere.

## Esito

**PULITO**: 0 CRITICO, 0 ALTO, 3 MEDIO (M1 motivo di N10 sbagliato; M2 "0 €" con N2 che spende fino a 8,92 €; M3
0,5 g del comando `debug` persi, fine alta 92,5 e non 92), 6 BASSO (B1-B6).

NO UNRESOLVED DECISIONS
