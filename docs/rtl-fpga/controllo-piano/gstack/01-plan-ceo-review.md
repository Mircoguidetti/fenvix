# plan-ceo-review (HOLD SCOPE) su CONTROLLO.md e sezione 11 di PIANO-v4.md (18/12/2026)

Revisore: istanza di Claude con solo i file e la domanda. Skill gstack `plan-ceo-review` eseguita a mano (testo in
`/tmp/gstack/plan-ceo-review/SKILL.md` e `sections/`), modo HOLD SCOPE scelto da chi ha chiesto la revisione.
Bersaglio: `docs/rtl-fpga/controllo-piano/CONTROLLO.md`, sezione 11 di `docs/rtl-fpga/PIANO-v4.md` e le due modifiche
del commit `151a420` (r. 270 "fatta", sezione 9 voce 8). Nessun file toccato tranne questo.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (letto sui file, riga per riga):** le fonti citate dalle righe 1-22, 28, 32-36, 38-46, 48, 51-52,
  54-58 della tabella; le righe del piano citate (al commit `924dc4a`, salvato in `/tmp/p4.md`); `CAPACITA.md` §8;
  `RISULTATI-fase2.md` (limiti); `RISULTATI-GEMMINI.md` r. 120-167; `RISULTATI-RISVEGLIO.md` intestazione e r. 20-30,
  98-110; `PREZZI.md` r. 1-80; `verdetto-fable.md` intero; `CONFRONTO-PROVIDER-FPGA.md` r. 36-72; `ISA.md` §5-6;
  piano v4 r. 30-125, 255-540.
- **Verificato (comando):** somme delle durate (`lavori.csv`, `minimo/lavori.csv`); uscite dei due calendari
  (`risultato_calendario*.txt`, caso alto e basso) contro il calendario del piano (`lab/rtl-fpga/piano-v4/`);
  `ordine-uvm/risultato_margine.txt`; ordine dei commit `35211c7` → `9407c5b` (`git merge-base --is-ancestor`: sì);
  copie in `/mnt/project-files/` contro il repo (`diff`: 0 righe salvo `testbench-clienti/STIMA.md`, 6 righe);
  frase di Verilator "mostly a two-state simulator" alla r. 263 di `docs/guide/languages.rst` (ramo master, scaricato
  oggi): vera.
- **NON verificato:** le righe 23-27, 29-31, 37, 47, 49-50, 53 solo a campione (stato plausibile, citazioni non
  rilette tutte); le 18 immagini in `/mnt/project-files/uploads/hearth/` (aperta 1: una schermata di annunci di
  lavoro); le stime di lavoro C1-C9 nel merito tecnico (controllate solo somme, coerenza e piano B); che le URAM
  abbiano una porta libera (lo stesso NON VERIFICATO di C1).
- **Saltato (script gstack non installati: `~/.claude/skills/gstack/bin` non esiste):** `gstack-skill-start`,
  `gstack-skill-load`, `gstack-slug`, `gstack-design-doc-find`, `gstack-learnings-search`, `gstack-brain-cache`,
  `gstack-plan-reality` (righe REALITY fatte a mano sotto), `gstack-ceo-mode-handoff`, `gstack-review-log`,
  `gstack-review-read`, `gstack-decision-log`, `gstack-skill-end` (telemetria), Aside. Nessun AskUserQuestion: sono
  un revisore lanciato da un altro agente (SESSION_KIND trattato come `spawned`). Voce esterna: vedi in fondo.

## Esito in breve

**NON PULITO: 4 ALTO, 3 MEDIO, 5 BASSO.** La tabella è in gran parte giusta (le citazioni controllate tornano quasi
tutte, il conteggio 58 e le somme dei programmi tornano), ma lo spostamento della fine (2,5-4,5 g) è sottostimato,
la raccomandazione su D4 contraddice una regola del piano, due decisioni di Mirco sono sparite e un'idea strategica
del repo non è nella tabella.

## Rilievi

### A1 (ALTO). Lo spostamento della fine "2,5-4,5 giorni" non conta guscio e UVM, che stanno già nel margine della fase 5

- Il piano dice che guscio, UVM e parte 1 (71-115 h, 8,88-14,38 g) **usano il margine della fase 5** di 13,5 g, e
  che col rimedio restano solo 1,0-1,4 g (`PIANO-v4.md` r. 476-481; `lab/rtl-fpga/ordine-uvm/risultato_margine.txt`:
  "rimedio, caso alto ... margine 1.00 g / 1.42 g"; piano: `margine_S5_g,13.5` in
  `lab/rtl-fpga/piano-v4/risultato_calendario.txt` r. 84).
- Il calendario del controllo mette C2 (5-7 g) nello stesso thread della fase 5 e non contiene le ore di guscio e
  UVM (righe F5.1-F5.3 da 7 g in `lavori.csv`). Risultato: margine della fase 5 sceso a **7,0 g** (caso alto,
  `risultato_calendario.txt`: `margine_S5_g,7.0`) e **8,5 g** (caso basso, `minimo/risultato_calendario.txt`).
- Conto, caso alto: guscio e UVM col rimedio 12,08-12,50 g contro 7,0 g di margine → mancano 5,1-5,5 g. Anche col
  rimedio di CONTROLLO.md (C2 parte B, 1,5 g, in 5b; r. 205-206 del rapporto, che nel `lavori.csv` non è applicato:
  C2 resta 7 g) il margine sale a 8,5 g e mancano **3,6-4,0 g**. Fine nel caso alto: 91 + 3,6-4,0 = **94,6-95,0 g**,
  cioè +8,1-8,5 g sul piano (86,5), non +4,5. Caso basso: 8,88 g contro 8,5 g (−0,4 g; col rimedio di 1 g non manca
  niente): +2,5 resta giusto.
- CONTROLLO.md lo intuisce ("C2 lo supera", r. 205) ma non corregge il numero, che compare in "In breve" punto 2 e
  nella sezione 11 del piano ("spostano la fine di 2,5-4,5 giorni").
- Correzione: scrivere 2,5-8,5 g (STIMATO) con il conto sopra, oppure mettere C2 intero (o la parte A) fuori dal
  margine della fase 5 e dirlo.

### A2 (ALTO). La raccomandazione su D4 ("core scritto direttamente sull'ISA v2, nessun cambio del core da pagare") contraddice la regola del piano sull'attesa del generatore

- Regola del piano: il core in RTL parte solo quando il generatore ha compilato un chip vero con quell'ISA, "partire
  prima vuol dire rifare il core se l'insieme cambia" (`PIANO-v4.md` r. 63, tabella 3; ripetuta a r. 657-660,
  "Vale questo piano").
- Con l'ISA v2 il chip compilato esiste solo dopo installazione 0,5 g + ISA v2 2,5 g + schedule modulare nel
  generatore 5 g = **almeno 8 g**, e con doppia copia (2 g) e programma degli scambi (4 g) **14 g** (`PIANO-v4.md`
  tabella dello scambio sovrapposto, r. 291-298). CONTROLLO.md §3 D4 confronta con "+3 g" della strada 1 e dice che
  non c'è costo: con la regola del piano il core aspetta 8-14 g (F3.1 è sul cammino critico, margine del sì alla fase
  3: 0,0 g, `risultato_calendario.txt`), oppure si rompe la regola e si accetta il rischio di rifare il core.
- In più C1 e C2 sono stimati sull'ISA v1: C1 mette la regola "solo fra due Vcycle, a motore fermo" (CONTROLLO.md
  r. 180), ma con l'ISA v2 c'è sempre un ciclo in volo e lo stato è in doppia copia; il piano stesso dice che la
  fotografia va rifatta su quella forma, "da stimare con l'ISA v2" (`PIANO-v4.md` r. 505-506). Raccomandare D4 strada 1
  e insieme stimare C1-C2 sull'ISA v1 è incoerente.
- Correzione: in D4 scrivere il costo vero della strada 1 (attesa del generatore v2, 8-14 g STIMATO, o rischio
  dichiarato) e dire che C1-C2 vanno ristimati se Mirco sceglie la strada 1.

### A3 (ALTO). Due decisioni di Mirco (O5, O8) diventano "si decidono con queste misure" e mancano dalle decisioni aperte

- Fonte: `capacita/CAPACITA.md` r. 279 (O5, programma condiviso nel core: costo "decisione di Mirco") e r. 281 (O8,
  memoria dati diversa per core: "decisione di Mirco per il cambio").
- CONTROLLO.md C4 (r. 233): "Le tre scelte si decidono con queste misure (regola del progetto: i punti aperti si
  decidono con una misura)". La §3 dice "3 decisioni aperte di Mirco, più una quarta" e non le elenca.
- Sono scelte della forma del core, prese prima delle 30 sintesi a pagamento (441,67 € stimati, `PIANO-v4.md` r. 368):
  il controllo esiste proprio per non perdere decisioni così. Anche la riga 58 (sette pagine del sito) è una domanda
  aperta a Mirco (`vendita/landing/PIANO-PAGINE.md` r. 107-109, "Decisione chiesta a Mirco") ma è segnata FUORI.
- Correzione: O5 e O8 in §3 come decisioni di Mirco dopo le misure di C4; riga 58 APERTO (e conteggio rifatto).

### A4 (ALTO). Manca un'idea strategica del repo che contraddice tre voci di catena del piano

- `studi/prezzi/PREZZI.md` r. 60-66 ("Non sono d'accordo con un'idea che gira nel progetto"): a 3 volte Verilator
  Fenvix non si vende come risparmio di calcolo; per le regressioni di notte il cliente perde anche a prezzo 0 sotto
  S = 5,55 e al prezzo medio serve S ≥ 13,60, e S ≥ 41,34 contro Verilator a 1 thread (r. 229-239, 314-316).
- Il piano ha tre ripieghi basati proprio sulla regressione: fase 2 voce E (r. 271), fase 3a voce B (r. 346), fase 4
  voce B (r. 419). La riga "cosa vendiamo" che CONTROLLO.md usa come riferimento dice "dentro la CI".
- CONTROLLO.md non ha nessuna riga su questo (`grep -i "regression\|nott\|13,6"` sul file: 0 risultati); la riga 51
  conta solo "tre prezzi".
- Correzione: riga nuova (stato APERTO o MANCA): i ripieghi "regressione" vanno pesati con le soglie di `PREZZI.md`
  prima di usarli come piano B, o dichiarati come ripieghi tecnici che non si vendono a 3×.

### M1 (MEDIO). Manca la leva "più cicli per ogni scambio" (BatchSim)

- `verifica-fable/verdetto-fable.md` r. 48: "Più cicli per ogni scambio | BatchSim | Solo se L misurato supera 15-20
  µs". È una leva condizionata proprio dalla misura della 3a, come la riserva R1-R7; non è in tabella né nella riserva
  (`grep -i batchsim CONTROLLO.md`: 0). La riga 15 copre solo P1-P4; la lista "Scartate perché già fatte" (6 voci) non
  è contata.
- Correzione: riga nuova FUORI/riserva con la condizione (t_x > 15-20 µs).

### M2 (MEDIO). Il calendario nuovo ha 4 thread insieme, il piano ne prevede al massimo 3, e non è detto

- `risultato_calendario.txt`: `picco_thread,4,g17.5-19.0`; piano: `picco_thread,3` e "al massimo 3 thread"
  (`PIANO-v4.md` r. 117), trattato come limite a r. 316-317 ("uno più del massimo di 3").
- Causa: in `lavori.csv` C5 dipende da `F1.10` e corre dal giorno 12,5 al 22,5, in mezzo alla fase 2, mentre il testo
  dice "un thread suo, dopo la fase 2" (CONTROLLO.md r. 250). Con C5 dopo F2.7 (giorno 33) il picco tornerebbe a 3
  (thread 3, 4, U6), STIMATO a mano dalle date del calendario, non rifatto col programma.
- Correzione: dipendenza di C5 da F2.7 (o dire che servono 4 thread) e rifare i due calendari.

### M3 (MEDIO). "C6" nel piano vuol già dire un'altra cosa

- Nel piano C6 è il lavoro della fase 5 "su FPGA, il guscio usa il giro corri da solo" (`PIANO-v4.md` r. 471, 475, 483)
  e r. 404 e r. 562 dicono "le ore in più di C6" in una frase su spese fuori dal tetto. La sezione 11 aggiunge "C6 |
  ora e fase 3 | Gemmini..." (r. 645). Chi legge "ore in più di C6" non sa più se sono ore di FPGA del guscio o di
  Gemmini; le spese chiedono il sì di Mirco.
- Correzione: rinominare le aggiunte (per esempio K1-K9 o CTL1-CTL9).

### B1 (BASSO). C6: "0,5-1,5 g" non torna con le sue righe

- Righe di C6: a 0,5 g + b 0,5-1 g = 1-1,5 g; `minimo/lavori.csv`: C6a 0,5 + C6b 0,5 = 1,0. Titolo di C6 e sezione 11
  del piano: "0,5-1,5 g". Somma dei titoli C1-C9 nel caso basso: 23 g, non 23,5 (il programma dà 23,5 perché legge il
  CSV, che è giusto).

### B2 (BASSO). Aggiunte senza piano B

- C8 non ha una riga "Piano B" (CONTROLLO.md r. 280-289). C6 ha il piano B solo per b, non per a; C4 solo per O7, non
  per O5 e O8 (che in `CAPACITA.md` r. 279 e 281 ce l'hanno: "restare a una memoria per core / uguale per tutti").

### B3 (BASSO). "1,095 con programmi veri" dice più della fonte

- CONTROLLO.md "In breve" punto 4 e riga 8: "MISURATO 1,095 con programmi veri". Fonte: i carichi C0-C8 sono
  programmi scritti per la prova, "dalla RAM, come uno vero", e "NON verificato: una suite di test vera"
  (`idee-fable/RISULTATI-RISVEGLIO.md` r. 19, r. 26). Il numero è MISURATO; "veri" va tolto o scritto come nella
  fonte. Anche "la strada per arrivarci è scritta (circa 3 ore)": la fonte dice "da misurare (circa 3 ore)" ed "È
  difficile" (r. 103-107).

### B4 (BASSO). Le 18 immagini di `/mnt/project-files/uploads/hearth/` non sono citate

- CONTROLLO.md "Verificato (programma)" parla di `/mnt/project-files/` come copie del repo, ma la cartella `uploads/`
  (18 PNG, `ls | wc -l` = 18) non è né verificata né dichiarata non verificata.

### B5 (BASSO). C7: la strada (b) è esclusa con un numero che non è suo

- CONTROLLO.md r. 277-278: (b) resta fuori perché "lr10 chiede 256 GiB (r. 412)". Quel numero è per il nostro
  compilatore su r7i (`PIANO-v4.md` r. 412); la fonte propone (b) "sulla nostra macchina, gratis, per vedere se ci
  riesce" (`CONCORRENTI-16-12.md` r. 19-20). La memoria del compilatore di Lotus su lr10 non è misurata: va scritto
  STIMATO (o NON VERIFICATO).

## Cosa è giusto (controllato, nessun rilievo)

Conteggio per stato (58, due programmi uguali); somme 23,5-33 g (dal CSV); calendario alto 91 e basso 89, cammino
critico con C1 e C6b; riga 3 e D1 (selettiva su D 1,00, `esecuzione-selettiva/RISULTATO.md` r. 114 e 132); righe 2 e
la modifica a r. 270 (`fase2/FRA-FPGA.md` r. 85, "come RepCut"); righe 6, 18-20, 22 (`RISULTATI-fase2.md` r. 28, 38,
40, 42; `NUMERI.md` §3); riga 21 (memo r. 63; ISA §6 non dà all'host una via di lettura); righe 12-15 (`VERIFICA.md`
r. 87, 97, 109, 121-124); riga 28 (`CONCORRENTI-16-12.md` r. 17-21); righe 32-34 (Verilator a due stati verificato);
righe 35-36 e C6a (git: misura Gemmini prima del riparto); righe 38-42 (`CAPACITA.md` §8); righe 44-46, 48, 51-52,
54-55, 57-58 (citazioni giuste; per 58 vedi A3); etichette RIPORTATO di C3 (Paderborn, `CONFRONTO-PROVIDER-FPGA.md`
r. 67-71) e R6 (Manticore). Le stime per riga di C1, C2, C3, C4, C5, C7, C8, C9 sommano ai loro totali.

## Parti della skill (HOLD SCOPE)

**Audit del sistema.** Ramo `claude/agenti`, albero pulito; ultimi commit `151a420` (questo controllo), `924dc4a`
(fine fase 2). Base: non rilevata (`gh` non usato, script mancanti). Nessun TODOS.md nel progetto; nessun documento
di office-hours per questo passo. Nessuna UI: Sezione 11 saltata (no UI scope).

**0A Premessa.** Problema vero: il piano v4 deve contenere tutto quello che il repo ha deciso o proposto, prima che
partano fase 3 e 3a. Il controllo risolve il problema diretto (tabella, aggiunte), non un sostituto. Costo del non
fare: lavori come C1 scoperti dopo le 30 sintesi (1-2 sintesi in più, 14,50-29 €). **0B** Riuso: calendario e CSV
del piano riusati (bene); manca il riuso di `ordine-uvm/margine.py` (causa di A1). **0C** Stato: oggi piano senza
C1-C9 → con il controllo piano quasi completo → tra 12 mesi un piano con un registro idee/decisioni tenuto a ogni
fase. **0D** Nessuna scelta di approccio necessaria. **0E** Modo: HOLD SCOPE, scelto da chi ha chiesto la revisione;
"No new approach decision was needed". Handoff `gstack-ceo-mode-handoff` saltato (script mancante): Mode: HOLD SCOPE;
approved decisions: none. **0G** HOLD: nessuna espansione proposta; la modifica minima è correggere i 12 rilievi.
**0I** Ora 1: chi corregge deve sapere che il margine della fase 5 è già usato (A1). Ore 2-3: ambiguità su chi
decide O5/O8 (A3) e su ISA v1/v2 per C1-C2 (A2). Ore 4-5: sorpresa dei 4 thread (M2) e del nome C6 (M3). Ora 6+:
rifare i due calendari e il conteggio dopo le righe nuove (A4, M1, riga 58).

**Sezioni 1-10 (in breve, documento di piano, non codice).**
1. Architettura: dipendenze delle aggiunte corrette salvo C5 (M2) e C1/C2 rispetto all'ISA v2 (A2).
2. Errori e rimedi: ogni aggiunta deve avere un piano B; mancano in C8, C6a, C4 (O5/O8) (B2).
3. Sicurezza: nessun rilievo (C9 "nessuna chiamata a noi" va nella direzione giusta).
4. Flussi e casi limite: il caso "ISA v2 scelta" non è trattato in C1-C2 (A2).
5. Qualità del testo: nome C6 doppio (M3); C6 0,5-1,5 (B1).
6. Prove: ogni conto è rifatto in due modi (bene); il secondo modo non può trovare A1 perché usa gli stessi dati.
7. Prestazioni: nessun rilievo nuovo oltre a M1 (leva mancante).
8. Osservabilità: n/a (documento).
9. Rilascio: il piano non aggiorna §4 per scelta di Mirco; il numero della sezione 11 deve però essere giusto (A1).
10. Traiettoria: reversibilità 5/5 (testo); debito: §4 non aggiornata, due calendari da rifare.
11. SKIPPED (no UI scope).

**Mappa errori e rimedi (livello capacità).**

```
  AGGIUNTA | COSA PUÒ ANDARE STORTO                  | RIMEDIO SCRITTO?
  C1       | porta URAM non libera                    | sì (programma di scarico)
  C1/C2    | Mirco sceglie ISA v2 (D4 strada 1)       | NO  <- A2
  C2       | margine fase 5 già usato da UVM          | parziale (parte B in 5b) <- A1
  C4       | O5/O8 cambiano il core                   | NO (decisione di Mirco persa) <- A3
  C6a      | Gemmini non compila col compilatore nuovo| NO  <- B2
  C8       | tempi pubblicati non confrontabili       | NO  <- B2
```

**Registro modi di guasto.** A1 (data finale sbagliata di 3,6-4,0 g nel caso alto), A2 (8-14 g sul cammino critico
non detti), A3 (forma del core decisa senza Mirco), A4 (ripieghi che non si vendono): 4 CRITICAL GAP del documento;
M1-M3, B1-B5 non bloccanti.

**Diagramma (dipendenze toccate dai rilievi).**

```
  F2 chiusa ──> [ISA v2: 0,5+2,5+5 (+2+4) g] ──> generatore v2 ──> F3.1 core (regola r. 61)  <- A2
                                                                    └─> C1 (regola ISA v1?) ─> C2  <- A2
  F1.10 ──> C5 (g 12,5-22,5)  ==> 4 thread g 17,5-19   <- M2   (testo: "dopo la fase 2")
  F5: [F5.1 7][F5.2 7][C2 5-7][guscio+UVM 8,9-12,5 g, non nel CSV] ──> F5.3   <- A1
```

**Righe REALITY (a mano; `gstack-plan-reality` non installato).**
- REALITY: premise-table finding unverified=2 (porta URAM; sorgenti Lotus) `CONTROLLO.md:29`
- REALITY: already-done pass righe FATTO controllate (2, 22, 35, 45, 46) `fase2/RISULTATI-fase2.md:28`
- REALITY: surface-check pass il piano non ha via host per leggere lo stato `contratti/ISA.md:138-157`
- REALITY: binding-decisions finding O5/O8 di Mirco persi `capacita/CAPACITA.md:279`
- REALITY: numbers finding fine 2,5-4,5 g sottostimata `ordine-uvm/risultato_margine.txt:3`
- REALITY: deferred-asks pass nessuna issue collegata `CONTROLLO.md:1`
- REALITY: pr-count n/a nessuna PR (commit su ramo) `git log 151a420`
- PLAN_REALITY: non eseguito (script mancante).

**NOT in scope.** Cambiare il piano o CONTROLLO.md (solo rapporto); merito tecnico delle stime C1-C9.
**What already exists.** Calendari del piano e del controllo, `margine.py`, `conta_stati.*`, `somma.*`.
**Dream state delta.** Dopo le correzioni il piano è completo rispetto al repo di oggi; resta un registro da tenere.
**Stale Diagram Audit.** Il calendario della §4 del piano è vecchio per scelta dichiarata (Mirco: conta l'ordine).

## Voce esterna

Non disponibile: Codex non installato; la riserva nativa della skill chiede l'agente "Plan", TaskStop e un timer in
sottofondo, che questa istanza non ha (non ha lo strumento Agent). OUTSIDE_VOICE_UNAVAILABLE. Per la regola del
progetto il revisore esterno lo lancia chi ha chiesto questa revisione: questo rapporto non lo sostituisce.

## Completion summary

```
  +====================================================================+
  |            MEGA PLAN REVIEW — COMPLETION SUMMARY                   |
  +====================================================================+
  | Mode selected        | HOLD SCOPE                                  |
  | System Audit         | ramo claude/agenti pulito; script assenti   |
  | Step 0               | HOLD SCOPE, nessuna decisione di approccio  |
  | Section 1  (Arch)    | 2 issues found (A2, M2)                     |
  | Section 2  (Errors)  | 6 paths mapped, 5 GAPS                      |
  | Section 3  (Security)| 0 issues found, 0 High severity             |
  | Section 4  (Data/UX) | 1 edge case mapped, 1 unhandled (A2)        |
  | Section 5  (Quality) | 2 issues found (M3, B1)                     |
  | Section 6  (Tests)   | Diagram produced, 1 gap (A1)                |
  | Section 7  (Perf)    | 1 issue found (M1)                          |
  | Section 8  (Observ)  | 0 gaps found (n/a)                          |
  | Section 9  (Deploy)  | 1 risk flagged (A1)                         |
  | Section 10 (Future)  | Reversibility: 5/5, debt items: 2           |
  | Section 11 (Design)  | SKIPPED (no UI scope)                       |
  +--------------------------------------------------------------------+
  | NOT in scope         | written (2 items)                           |
  | What already exists  | written                                     |
  | Dream state delta    | written                                     |
  | Error/rescue registry| 6 rows, 4 CRITICAL GAPS                     |
  | Failure modes        | 12 total, 4 CRITICAL GAPS                   |
  | TODOS.md updates     | 0 items proposed                            |
  | Scope proposals      | 0 proposed, 0 accepted                      |
  | CEO plan             | skipped by mode                             |
  | Outside voice        | unavailable (no Codex, no Plan agent)       |
  | Lake Score           | N/A                                         |
  | Diagrams produced    | 2 (dipendenze, mappa errori)                |
  | Stale diagrams found | 1 (calendario §4, dichiarato)               |
  | Unresolved decisions | 12 (rilievi da correggere)                  |
  | Reality rows         | 7/7 rows (a mano), 2 unverified             |
  +====================================================================+
```

Review Log e dashboard: non salvati (script `gstack-review-log` / `gstack-review-read` assenti). Campi non salvati:
`{"skill":"plan-ceo-review","status":"issues_open","unresolved":12,"critical_gaps":4,"mode":"HOLD_SCOPE","scope_proposed":0,"scope_accepted":0,"scope_deferred":0,"commit":"151a420"}`.
Prossimo passo suggerito: correzioni, poi `plan-eng-review` sui calendari rifatti e un revisore esterno nuovo.

## Esito

**NON PULITO**: 0 CRITICO, 4 ALTO (A1-A4), 3 MEDIO (M1-M3), 5 BASSO (B1-B5).

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 1 (non salvato nel log) | ISSUES OPEN | mode: HOLD_SCOPE, 4 critical gaps |
| Outside Review | nessuno | Independent 2nd opinion | 0 | unavailable | no completed external review |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 0 | — | — |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | — | — |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | — | — |

- **OUTSIDE COVERAGE:** Codex non installato; riserva nativa non disponibile (manca l'agente Plan); nessuna revisione
  esterna completata.
- **VERDICT:** nessuna revisione CLEAR; eng review required.

**UNRESOLVED DECISIONS:**
- A1: correggere lo spostamento della fine (2,5-8,5 g) o togliere C2 dal margine della fase 5
- A2: costo vero di D4 strada 1 (attesa generatore ISA v2, 8-14 g) e C1-C2 da ristimare con l'ISA v2
- A3: O5 e O8 come decisioni di Mirco in §3; riga 58 APERTO
- A4: riga nuova sui ripieghi "regressione" contro le soglie di PREZZI.md
- M1: riga nuova per la leva BatchSim (t_x > 15-20 µs)
- M2: dipendenza di C5 da F2.7 o 4 thread dichiarati; calendari rifatti
- M3: rinominare C1-C9 per non scontrarsi con C6 della fase 5
- B1-B5: correzioni di testo (C6 1-1,5 g; piani B di C8, C6a, C4; "programmi veri"; uploads; C7 (b) STIMATO)
