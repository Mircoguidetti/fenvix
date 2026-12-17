# Revisione gstack `plan-ceo-review` di REVISIONE.md (giro 2, 17/12/2026)

- **Skill:** gstack `plan-ceo-review`, gstack 1.112.1.0 (commit 37b3e49df), file non modificati. Letti per intero:
  `SKILL.md`, `sections/preamble.md`, `sections/review-sections.md`, `sections/checklist.md`.
- **Modo:** HOLD SCOPE (dato da chi ha lanciato la revisione). Nessun utente presente: a ogni punto di approvazione
  ho preso la raccomandazione, **deciso da Claude, da rivedere**.
- **Cosa ho letto:** `REVISIONE.md`; tutti i file di `dati/` e `calcoli/`; `gstack/01-plan-ceo-review.md` e
  `gstack/revisore-esterno.md` (giro 1); per il contesto `CLAUDE.md`, `../HANDOFF.md` (righe sul cliente),
  `../PIANO-v4.md` §2, `../aziende-ai/ANALISI.md` (§1 punto 3, §7 giri), `../aziende-ai/calcoli/*`,
  `../testbench-clienti/STIMA.md` (§1), `lab/rtl-fpga/dati/parendi_tab3.csv`,
  `lab/rtl-fpga/testbench-clienti/aziende.csv` riga 17. Una pagina web riletta: comunicati Tachyum 2025.
- **Cosa non ho fatto (vincoli di questo giro):** scritto solo questo file. Non ho lanciato `gstack-skill-start`,
  telemetria, `gstack-plan-reality`, `gstack-review-log`, `gstack-tasks`, learnings, brain cache: sono **non salvati**
  (stanno solo qui). Nessun TODOS.md. Il revisore esterno della skill (Codex o sottoagente Plan) non è disponibile in
  questa sessione (Codex non installato, nessuno strumento per lanciare agenti): va lanciato da chi coordina.
  Sezione 11 (UI) **saltata: nessuna interfaccia**.

## Rilievi per voto

| Voto | Quanti | Rilievi |
| --- | --- | --- |
| CRITICO | 0 | - |
| ALTO | 0 | - |
| MEDIO | 1 | G1 |
| BASSO | 5 | G2, G3, G4, G5, G6 |

**Verdetto:** nessun errore CRITICO o ALTO provato. Tutti i 5 programmi rigirano uguali, le conclusioni del
documento reggono. Restano 1 MEDIO (alcune correzioni del giro 1 date per "tutte fatte" non sono finite) e 5 BASSO
(numeri o frasi da sistemare, nessuno cambia una conclusione).

## Rilievi, con prova e correzione

### G1 (MEDIO): "tutte fatte" (§7) e "due modi ciascuno" (§6) non sono veri: tre correzioni del giro 1 a metà

**Dove:** REVISIONE.md riga 226 (§7, colonna Correzioni: "tutte fatte"); riga 207 (§6: "tutti i programmi
dell'analisi originale e i miei (due modi ciascuno)").

**Prova:**
1. **R2 (fasi) fatto solo in parte.** Il §3.1 dice: "La fase di finanziamento mancante è presa dal censimento dove
   c'era". Confronto per nome fra i CSV degli emulatori e `dati/censimento.csv` (comando awk con i nomi normalizzati,
   uscita nella revisione):
   - `Houmo AI` in `emulatore-resto-del-mondo.csv` ha fase `n`; nel censimento `HOUMO.AI;Cina;...;B;336;...`. Con la
     regola scritta Houmo (classe X) entra fra le seed/A/B: il gruppo è **24 aziende, X 9**, non 23 e X 8 (§3.2 riga
     99). La percentuale non cambia (10 su 15), perché le X non contano.
   - `emulatore-13.csv` ha ancora fase `n` per Etched, SambaNova, Tenstorrent, Positron, FuriosaAI, Taalas,
     Lightmatter (censimento: C, D+, D+, C, D, acquisita, D+). R2 chiedeva di riempirle tutte. Nessuna è seed/A/B,
     quindi i conti non cambiano, ma la regola del §3.1 non è applicata.
   - La regola per i casi tipo Velaura (R2: "decidere e scrivere la regola") non è scritta: la cella dice ancora
     "Series A 2026 (dopo Series C 153 come Auradine 2025)" e il programma la conta fra le seed/A/B (uscita di
     `conta_emu.py`: `Velaura AI (ex Auradine)=A` nella lista "presto").
2. **R7 (Fisher) fatto solo in parte.** `calcoli/fisher.py` c'è, ma la sua intestazione dice: "Secondo modo: scipy non
   installato; il conto e' rifatto dal revisore esterno a parte". In `calcoli/` non c'è un secondo programma
   (`ls calcoli/`: conta_emu.py/.awk, fisher.py, pareggio.py/.awk e i risultati). Quindi "due modi ciascuno" non vale
   per Fisher. Il numero è giusto: l'ho rifatto con awk (somma delle probabilità ipergeometriche ≤ a quella
   osservata, tabella 11/2 contro 34/14): **p = 0,4823**, uguale a `risultato_fisher.txt` (0,482).
3. **R6 (aziende in più) fatto solo in parte.** Il numero 18 è giusto (ricontato: Akeana, Baya Systems, Bitfury,
   Black Semiconductor, Black Sesame, Chain Reaction, Codasip, Eridu AI, femtoAI, Hygon, Kinara, Salience Labs,
   Sapeon, Snowcap, SpiNNcloud, TetraMem, Upscale AI, Ventana non sono nel censimento). Ma R6 chiedeva anche di dire
   che alcune non sono "chip per l'IA" secondo la definizione di `censimento-fonti.md` (Ventana, Codasip: core RISC-V;
   Bitfury, Chain Reaction: anche cripto). Il §1 punto 1 le somma in "circa 187 in tutto" senza dirlo.

**Perché MEDIO:** il §7 serve a dire a Mirco che il giro 1 è chiuso; per la regola di `CLAUDE.md` ("ogni calcolo
rifatto in un secondo modo"; correzioni sempre rilette) una dichiarazione di completezza non vera conta. Nessuna
conclusione cambia.

**Correzione:** (a) in `emulatore-resto-del-mondo.csv` Houmo AI → "B (dal censimento)"; in `emulatore-13.csv` riempire
la fase dal censimento per le 7 righe con `n`; scrivere nel §3.1 la regola per Velaura (raccomandata: fase più alta
raggiunta, quindi Velaura fuori dalle seed/A/B; deciso da Claude, da rivedere); rigirare `conta_emu.py` e `.awk` e
aggiornare §1 punto 5, §3.2 e C5 con i numeri nuovi. Se Velaura esce: 9 su 14 (64%) con dati. (b) Salvare
`calcoli/fisher.awk` (il conto awk qui sopra) e il suo risultato. (c) Nel §1 punto 1 aggiungere "(alcune delle 18 sono
core RISC-V o chip anche per cripto, fuori dalla definizione del censimento)". (d) Nel §7 scrivere cosa è stato fatto
davvero.

### G2 (BASSO): pareggio in minuti, "2 volte all'1,5×" è sbagliato: è 3 volte

**Dove:** riga 177: "1,5 volte la differenza di compilazione al 3× (46-58 min), 2 volte all'1,5× (91-117 min)".

**Prova:** in minuti di Verilator il pareggio è C / f_v = Δ × f_n / (f_n − f_v). Al 3×: 3/2 = 1,5. All'1,5×:
1,5 / 0,5 = **3**. Conto (python3): Δ = 2.202 − 377,45 = 1.824,55 s; × 2 = 60,8 min; × 3 = **91,2 min**. Con 2.711,4 s:
× 2 = 77,8 min, × 3 = **116,7 min**. I minuti scritti (91-117) sono giusti e vengono dal programma; il fattore "2 volte"
no.

**Correzione:** "3 volte all'1,5× (91-117 min)".

### G3 (BASSO): "nel campione largo 72%" in A4 e C1 è il numero vecchio: oggi è 74%

**Dove:** riga 155 (A4, Soluzione: "Dire 'nel campione largo 72%'"); riga 161 (C1, Soluzione: "nel campione largo
72%").

**Prova:** `risultato_conta_emu.txt`: "tutte (non big tech): ... con dati sul flusso (senza X): 61; P+A 45 = 73.8%".
Il 72% (44 su 61) era del giro 1, prima che Normal Computing passasse da N ad A. Il §1 punto 3 dello stesso documento
dice già 74%.

**Correzione:** 74% (45 su 61) in A4 e C1.

### G4 (BASSO): Tachyum è serie B nel censimento e serie C nel file emulatori; la fonte dà C

**Dove:** `dati/censimento.csv` riga 47: `Tachyum;n;n;acceleratore datacenter;n;B;25;2021-07;...;25 e un minimo`;
`dati/emulatore-usa-canada.csv`: `Tachyum;USA;Series C;n (C 220M, totale non trovato)`. Il §2 conta Tachyum in
"serie B 17" e nelle "44" startup seed/A/B (riga 71).

**Prova:** pagina comunicati Tachyum 2025 (citata nel CSV emulatori, riletta oggi): comunicato del 14/10/2025 "Tachyum
Signs $220 Million Funding and $500 Million Purchase Order", con "binding agreement for its Series C funding". Il dato
del censimento è del 2021. Ricontato con Tachyum in C: serie B 16, serie C 17, seed/A/B **43**.

**Correzione:** censimento Tachyum → C (con la nota "accordo vincolante, non chiusura dichiarata"); §2 tabella e riga
71 con B 16, C 17, 43.

### G5 (BASSO): "5 giri di gstack e di revisore esterno, l'ultimo PULITO" omette che le correzioni del giro 5 non sono state rilette

**Dove:** riga 148 (§4.1).

**Prova:** `../aziende-ai/ANALISI.md` riga 501 (giro 5): gstack "0 CRITICO, 1 ALTO (nei dati di Parendi srN/lrN ha
N × N − 3 core ...) ... corretti tutti, **non ancora riletti da un revisore nuovo**". Il revisore esterno del giro 5 è
PULITO, ma l'ALTO di gstack dello stesso giro è stato corretto dopo, senza rilettura. `CLAUDE.md`: "le correzioni
tornano sempre a un revisore nuovo".

**Correzione:** "5 giri; l'ultimo revisore esterno è PULITO, ma le correzioni del giro 5 di gstack (1 ALTO, core di
Parendi) non sono ancora state rilette da un revisore nuovo. Io ho ricontrollato i rapporti Parendi con N × N − 3 e
sono giusti" (verificato anche qui: sr2 91,20/176,49 = 0,517, lr2 64,58/132,09 = 0,489; lr10 = 97 core, lr8 = 61 core).

### G6 (BASSO): C5 "fra le giovani solo Fractile nomina Verilator", ma Fractile è serie C con 955 M$

**Dove:** riga 165 (C5, colonna Verdetto).

**Prova:** la stessa cella misura le "startup ai primi anni" con le seed/A/B ("10 su 15 seed/A/B"). Fractile in
`emulatore-13.csv` ha fase `C`; nel censimento `Fractile;UK;...;C;955;...;Series C $720M nov 2026`. Fractile non è
nella lista "presto" del programma. Fra le 15 seed/A/B con dati **nessuna** nomina Verilator (colonna `verilator`:
0 in tutte, uscita di `conta_emu.py`).

**Correzione:** "fra le seed/A/B con dati nessuna nomina Verilator (0 su 15); Fractile (fondata nel 2022, oggi serie C,
955 M$) sì". Così il punto a favore di S1 ("la parte stretta è 'usa Verilator'") è anche più forte.

## Le correzioni del giro 1, una per una

| Rilievo giro 1 | Stato oggi | Prova |
| --- | --- | --- |
| R1 ALTO, strumenti delle aziende N | **Fatto** | §1.4, §3.3, S2 scritti sui conti del programma: N 14, commerciale 3 (Unconventional, DeepX, EdgeCortix), UVM 10, Verilator solo Fractile: uguali a `risultato_conta_emu.txt`; "STIMATO" su A2 e S2. In C5 "cliente = ... che simulano con strumenti commerciali" resta, ma come proposta di definizione, non come dato |
| R2 MEDIO, fasi | **A metà** (G1) | Lightelligence C e Olix B corretti; Houmo, le 7 delle 13 e la regola Velaura no |
| R3 MEDIO, pareggio 64 core contro lr10 | **Fatto** | lr8 aggiunto nei due programmi; 25-44 M e 51-88 M nel testo, uguali alle uscite |
| R4 MEDIO, N letto come "senza emulatore" | **Fatto** | §1.6 "non vuol dire che non l'abbiano"; S1 "controllando per ognuna"; §3.3 segna DeepX, Syntiant, Preferred Networks |
| R5 BASSO, SiMa.ai | **Fatto** | §1.5 "SiMa.ai l'ha noleggiato e poi comprato" |
| R6 BASSO, Biren e 18 | **A metà** (G1) | Biren tolto, 18 giusto; manca la nota sulle aziende fuori definizione |
| R7 BASSO, Fisher senza programma | **A metà** (G1) | `fisher.py` c'è e rigira; manca il secondo modo |
| R8 BASSO, percorso `/tmp` | **Fatto** | `censimento-fonti.md` riga 5: "`censimento.csv` (stessa cartella)" |
| Revisore giro 1: Normal Computing A | **Fatto** | CSV classe A con citazione; repo `aziende.csv` riga 17 `emulazione`=1 |
| Revisore giro 1: "più di 100 startup" | **Fatto** | la frase non c'è più (grep) |

## Cosa ho controllato ed è giusto

- **Programmi della REVISIONE rigirati, `diff` vuoto tutti e 5:** `conta_emu.py`, `conta_emu.awk`, `fisher.py`,
  `pareggio.py`, `pareggio.awk` contro i 5 file `risultato_*.txt`.
- **Programmi dell'analisi originale rigirati, `diff` vuoto tutti e 6:** `conta.py`, `conta.awk`, `ore.py`, `ore.awk`,
  `parendi.awk` (con `lab/rtl-fpga/dati/parendi_tab3.csv`), `piccoli.awk`.
- **Tabella §3.2:** 13 (P1 A10 F1 N1 X0, 11/13 = 84,6%); 79 (P8 A26 F1 N13 X31, 34/48 = 70,8%); 92 (P9 A36 F2 N14 X31,
  45/61 = 73,8%, N 14/61 = 23,0%); seed/A/B 23 (P1 A9 F1 N4 X8, 10/15 = 66,7%), salvo G1; big tech 6 A (Google, Meta,
  Microsoft, AWS, OpenAI, Tesla). File: 13 + 43 (37 + 6 big tech) + 42 righe.
- **Elenchi:** P (9) e N (14) uguali ai CSV; Verilator 2 su 92 (Fractile, Tenstorrent), cocotb 3 su 92 (+ Olix);
  EnCharge serie B, Unconventional AI seed 475 M$, DeepX e Syntiant D.
- **Censimento (§2):** 169 righe; tipi 44/41/25/18/15/11/6/9; fasi seed 11, A 16, B 17, C 16, D+D+ 14, quotate 29,
  comprate 7, n 59; paesi USA 73, Cina 42, UK 9, Corea 7, Israele 6, Giappone 5; seed/A/B 44 (salvo G4); righe da
  basicmi o LAICS 29 ("circa 30" giusto). 169 + 18 = 187; 13/187 = 7,0%.
- **Fisher:** p = 0,482 (programma) e 0,4823 (awk mio).
- **Pareggio:** 25,4 / 34,3 / 32,5 / 43,8 M al 3×, 50,8-87,7 M all'1,5×, 46-58 e 91-117 min: uguali alle uscite; la
  formula scritta (2.202 − 377)/(1/9.270 − 1/27.800) = 25,4 M; 377,45 = 754,9/2; 2.202 = 54 + 144 + 2.004 e 2.711,4 =
  54 + 298,4 + 2.359 (ingressi controllati al giro 1). Parendi 0,49-0,52 a 1 core e circa 1 a 6 core (sr3 1,08, lr3
  0,96): "sotto circa 6 core perde" giusto.
- **C2:** 21,6 / 50,4 / 71,9 uguali a `../aziende-ai/calcoli/risultato_conta.txt` righe 18-20.
- **A1:** le 5 di `STIMA.md` sono oggi d-Matrix A, Axelera A, Tenstorrent A, Fractile N, Codasip X.
- **Riga "cosa vendiamo e a chi":** uguale a `../PIANO-v4.md` §2 e a `../HANDOFF.md` righe 28-29.
- **`../fase2/NUMERI.md`** (citato in C3) esiste.
- **§7 giro 1:** conteggi (gstack 0/1/3/4, revisore 0/1/2/3) uguali ai due rapporti del giro 1.
- **Nessun file fuori dalla cartella toccato:** `git status --short` mostra solo `docs/rtl-fpga/aziende-ai-revisione/`.

## Parti della skill (HOLD SCOPE, documento di analisi)

**Audit iniziale.** Ramo `claude/agenti`, ultimo commit `561ad72`; la cartella della revisione non è in git. Nessun
design doc di `/office-hours` (sessione lanciata da un agente: offerta saltata). Learnings, brain context, ricerca
Aside: non lanciati (scriverebbero fuori da questo file). Ricerca web: una sola pagina, per G4.

**0A Premessa.** Il problema vero resta: esiste il cliente del piano ("usa Verilator e non compra emulatori")? La
REVISIONE risponde al problema giusto; la scoperta principale (Verilator 2 su 92; nessuna seed/A/B lo nomina, G6) è
sostenuta dai dati. Costo del non fare: costruire per un cliente che nei dati quasi non si vede.

**0B Righe di realtà** (`gstack-plan-reality` non lanciato: righe compilate a mano, PLAN_REALITY non salvato).

```
REALITY: premise-table pass nessuna frase-dato senza sostegno nuova; unverified=0 sui numeri ricontati REVISIONE.md:29-40
REALITY: already-done pass questo è il giro 2; il giro 1 è in gstack/01-plan-ceo-review.md gstack/01-plan-ceo-review.md:1
REALITY: surface-check pass i comandi d'uso scritti nei 5 programmi girano come scritti calcoli/conta_emu.py:2, calcoli/pareggio.awk:1
REALITY: binding-decisions pass riga "cosa vendiamo e a chi" uguale a PIANO-v4 §2 REVISIONE.md:9, ../PIANO-v4.md:36
REALITY: numbers finding sbagliati: "2 volte" (G2), 72% (G3), Tachyum B (G4), seed/A/B 23 con la regola scritta (G1) REVISIONE.md:177, :155, :161, :71, :99
REALITY: deferred-asks pass la richiesta di Mirco (altre aziende oltre le 13) è soddisfatta: 169 + 18 REVISIONE.md:3-6
REALITY: pr-count n/a nessuna pull request (documento di ricerca)
```

**0C Stato ideale.**

```
  OGGI                         QUESTA REVISIONE (giro 2)          TRA 12 MESI
  169+18 aziende, 92 con  ---> 0 C / 0 A; 1 M + 5 B da      ---> lista di clienti veri, con flusso di verifica
  classe emulatore             sistemare; conclusioni ferme       provato (2 fonti ciascuno), prezzo del noleggio
```

**0D / 0E.** Nessuna scelta di approccio nuova ("No new approach decision was needed"). Modo HOLD SCOPE dato da chi ha
lanciato la revisione. Mode: HOLD SCOPE; approved decisions: none. Si correggono solo errori nel perimetro esistente.

**0G HOLD SCOPE.** Lavoro minimo: G1-G6 nei file esistenti (REVISIONE.md, 2 CSV emulatori, censimento.csv, un
`fisher.awk` nuovo). Circa 1 ora. Nessun rinvio: deciso da Claude, da rivedere.

**0I Ordine.** Ora 1: G1(a) e G4 nei CSV, rigiro `conta_emu.*`; G1(b) `fisher.awk`. Poi testo: G1(c,d), G2, G3, G5,
G6. Poi revisore nuovo.

**Sezioni 1-10.**
1. *Architettura:* catena fonti → CSV → programmi → testo (diagramma sotto). Punto debole uguale al giro 1: fasi
   copiate a mano dal censimento, senza controllo. Rilievi: G1, G4.
2. *Mappa errori e rimedi:* registro sotto. Rilievi: G1, G4.
3. *Sicurezza:* solo aziende e URL pubblici, nessun dato personale o segreto. Nessun problema trovato.
4. *Flusso dati e casi limite:* celle composte ("Series A 2026 (dopo Series C ...)") e fasi divergenti fra file
   (Houmo, Tachyum) non gestite. Rilievi: G1, G4.
5. *Qualità dei programmi:* semplici; i due modi di `conta_emu` usano la stessa regola per il gruppo N (regex uguale),
   accettabile. Rilievi: G1 (Fisher).
6. *Test:* manca un controllo automatico "fase del CSV emulatori = fase del censimento"; il confronto per nome fatto
   qui lo sostituirebbe. Rilievi: G1.
7. *Prestazioni:* non pertinente. Nessun problema trovato.
8. *Osservabilità:* ogni riga ha citazione e URL. Rilievi: G5 (stato dei giri dell'analisi originale non detto).
9. *Uscita:* documento non in git; §7 da aggiornare col giro 2. Rilievi: G1(d).
10. *Traiettoria:* reversibilità 5 su 5 (testo). Rilievi: G2, G3, G6 (numeri e frasi da allineare).
11. *Design e UX:* SKIPPED (no UI scope).

**Registro errori e rimedi.**

| Capacità | Cosa può andare storto | Rimedio oggi | Chi lo controlla |
| --- | --- | --- | --- |
| Fasi di finanziamento | copiate a mano, divergono dal censimento | nessuno (G1, G4) | confronto per nome nel programma |
| Secondo modo dei conti | manca per Fisher | rifatto dal revisore, non salvato | `fisher.awk` (G1) |
| Numeri ripetuti nel testo | restano vecchi dopo una correzione | nessuno (G3) | grep dei numeri dopo ogni rigiro |
| Stato delle revisioni citate | "PULITO" senza le correzioni non rilette | nessuno (G5) | citare la riga del registro dei giri |

**Registro dei modi di guasto.**

```
  PARTE             | GUASTO                         | CORRETTO? | TEST? | SI VEDE?          | SCRITTO?
  ------------------|--------------------------------|-----------|-------|-------------------|---------
  fasi CSV          | Houmo n invece di B; 13 con n  | N         | N     | no                | N  <- G1
  fisher            | un solo modo                   | N         | N     | sì (intestazione) | sì <- G1
  §1.1 somma 187    | aziende fuori definizione      | N         | N     | no                | N  <- G1
  pareggio testo    | "2 volte" invece di 3          | N         | N     | sì (minuti giusti)| N  <- G2
  A4, C1            | 72% vecchio                    | N         | N     | sì (§1.3 dice 74) | N  <- G3
  censimento        | Tachyum B (2021)               | N         | N     | no                | N  <- G4
  §4.1              | "ultimo PULITO"                | N         | N     | no                | N  <- G5
  C5                | Fractile fra le "giovani"      | N         | N     | no                | N  <- G6
```

Nessuna riga è silenziosa e grave: CRITICAL GAP 0.

**Diagramma del flusso dei dati.**

```
  fonti web ──> 3 lavoratori Claude ──> dati/emulatore-*.csv ──┐
                                          ^ fase "dal          ├─> conta_emu.py / .awk ─> risultati ─> §1, §3, C5
  liste/aggregatori ──> censimento.csv ───┘ censimento" a mano (G1: Houmo, 13; G4: Tachyum)
                              └──> awk ─> §2 tabella
  repo (64 core) + parendi_tab3 (lr10, lr8) ──> pareggio.py / .awk ──> C6, conto (G2 nel testo)
  conta_emu ──> fisher.py (un solo modo, G1) ──> §1.3, A4
  ombra: cella "n" -> fuori dalle seed/A/B (Houmo); cella composta -> dentro (Velaura)
```

Diagrammi di stato, deploy e rollback: non pertinenti. Diagrammi vecchi nei file toccati: nessuno.

**NON in questo giro:** S3, S4, S5 (ricerche nuove proposte dalla REVISIONE, da approvare da Mirco); prezzo degli
emulatori (C8). Motivo: HOLD SCOPE.

**Compiti (non salvati in JSONL).**
- [ ] T1 (P2, ~20 min) — G1(a), G4: fasi nei CSV, regola Velaura, rigiro `conta_emu.*`. Verifica: confronto per nome
  con il censimento senza differenze non spiegate.
- [ ] T2 (P2, ~10 min) — G1(b): `calcoli/fisher.awk` + risultato. Verifica: p = 0,482.
- [ ] T3 (P3, ~15 min) — G1(c,d), G2, G3, G5, G6 nel testo. Verifica: grep di "72%", "2 volte", "solo Fractile".

**Outside voice.** Non disponibile: Codex non installato, nessun sottoagente Plan in questa sessione. Copertura
esterna mancante (OUTSIDE_VOICE_UNAVAILABLE): la dà il revisore esterno lanciato da chi coordina.

**Approval readiness:** PASS per G1-G6 come proposte; ogni correzione: deciso da Claude, da rivedere.

```
  +====================================================================+
  |            MEGA PLAN REVIEW — COMPLETION SUMMARY                   |
  +====================================================================+
  | Mode selected        | HOLD SCOPE                                  |
  | System Audit         | cartella non in git; 11 programmi rigirati  |
  | Step 0               | HOLD SCOPE, nessuna scelta di approccio     |
  | Section 1  (Arch)    | 2 issues found (G1, G4)                     |
  | Section 2  (Errors)  | 4 error paths mapped, 0 GAPS critici        |
  | Section 3  (Security)| 0 issues found, 0 High severity             |
  | Section 4  (Data/UX) | 3 edge cases mapped, 3 unhandled (G1, G4)   |
  | Section 5  (Quality) | 1 issue found (G1)                          |
  | Section 6  (Tests)   | Diagram produced, 1 gap (G1)                |
  | Section 7  (Perf)    | 0 issues found                              |
  | Section 8  (Observ)  | 1 gap found (G5)                            |
  | Section 9  (Deploy)  | 1 risk flagged (§7 da aggiornare)           |
  | Section 10 (Future)  | Reversibility: 5/5, debt items: 3           |
  | Section 11 (Design)  | SKIPPED (no UI scope)                       |
  +--------------------------------------------------------------------+
  | NOT in scope         | written (2 items)                           |
  | What already exists  | written (programmi e CSV del giro 1)        |
  | Dream state delta    | written                                     |
  | Error/rescue registry| 4 rows, 0 CRITICAL GAPS                     |
  | Failure modes        | 8 total, 0 CRITICAL GAPS                    |
  | TODOS.md updates     | 0 items proposed (scrittura vietata)        |
  | Scope proposals      | 0 proposed, 0 accepted (HOLD)               |
  | CEO plan             | skipped by mode                             |
  | Outside voice        | codex: unavailable                          |
  | Lake Score           | N/A                                         |
  | Diagrams produced    | 2 (flusso dati, stato ideale)               |
  | Stale diagrams found | 0                                           |
  | Unresolved decisions | 2 (listed below)                            |
  | Reality rows         | 7/7 rows (PLAN_REALITY non salvato), 0 unverified |
  +====================================================================+
```

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 2 | ISSUES OPEN (non salvato nel registro gstack) | mode: HOLD_SCOPE, 0 critical gaps; 0 C, 0 A, 1 M, 5 B |
| Outside Review | Codex / sottoagente Plan | Independent 2nd opinion | 0 | unavailable | Codex non installato, nessun sottoagente: no completed external review |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 0 | non lanciata | - |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | non pertinente | - |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | non pertinente | - |

- **OUTSIDE COVERAGE:** codex, plan-review, unavailable (non installato; sottoagente Plan non offerto). Va lanciato un
  revisore esterno nuovo da chi coordina, come chiede `CLAUDE.md`.
- **VERDICT:** nessuna revisione CLEAR per gstack (1 MEDIO e 5 BASSO aperti); per la regola di `CLAUDE.md` nessun
  CRITICO o ALTO provato in questo giro; eng review required.

**UNRESOLVED DECISIONS:**
- G1: regola per la fase nei casi tipo Velaura (raccomandata: fase più alta raggiunta; deciso da Claude, da rivedere)
- Revisore esterno di questo giro: mancante in questa sessione
