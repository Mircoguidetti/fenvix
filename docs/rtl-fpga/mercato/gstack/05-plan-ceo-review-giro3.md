# Revisione gstack `plan-ceo-review`, GIRO 3: mercato di Fenvix (18/12/2026)

## Intestazione

- **Skill:** gstack `plan-ceo-review` (`~/.claude/skills/gstack/plan-ceo-review/SKILL.md`, 175 righe), letta per intero
  con `sections/preamble.md`, `sections/manifest.json` e `sections/review-sections.md` (1.933 righe, lette tutte).
  `checklist.md` è solo per le corse automatiche (`runner_only`): non serve in una corsa interattiva.
- **Modo:** HOLD SCOPE (chiesto dal compito). Profondità: strategia (il documento è un'analisi di mercato, non un piano
  di codice): righe per capacità, non per metodo.
- **Avvio della skill:** `gstack-skill-start` → `SKILL_START_PROTO: 1`, `SESSION_ID 505-1797615766-2ed47309`,
  `TELEMETRY: off`, `QUESTION_TUNING: false`, `UPGRADE_AVAILABLE 1.111.7.0 1.113.0.0`.
- **Punti di approvazione (deciso da Claude, da rivedere):** aggiornamento di gstack non fatto (cambierebbe la macchina
  oltre al progetto: caso 4 di `CLAUDE.md`); file-segnaposto di gstack (`touch` in `~/.gstack`) non scritti; offerta di
  `/office-hours` saltata (lavoro già concordato con Mirco, revisione di un documento finito); learnings fra progetti:
  domanda non fatta; modo HOLD SCOPE preso dal compito; nessuna domanda `AskUserQuestion` (revisione in sola lettura,
  nessuna modifica al piano da approvare: i rilievi vanno all'autore).
- **Revisore esterno:** non lanciato da questa istanza (il compito lo assegna a un'altra istanza). Codex: non installato.
- **Scritto solo questo file.** Programmi rifatti su copie in `/tmp/g3` e `/tmp/g3_uvm`; `/home/claude/uvmprova2` solo letto.

## Audit del sistema (prima dello Step 0)

- `git log`: HEAD `b249430` (N5 T11). `docs/rtl-fpga/mercato/` e `lab/rtl-fpga/mercato/` non tracciati (nessun commit
  del lavoro): `git status --short` → `??` sulle due cartelle. Nessuno stash. Nessun `TODOS.md` nel repo.
- Documento di progetto (`gstack-design-doc-find`): nessuno. Decisioni registrate (`gstack-decision-search`): nessuna.
  Registro revisioni (`gstack-review-read`): `NO_REVIEWS` (i giri 1-2 non sono stati registrati nel registro di gstack).
  Liste di compiti precedenti (`gstack-tasks prior`): nessuna.
- Contesto letto: `CLAUDE.md`; `MERCATO.md` (344 righe, tutto); `gstack/01-04` e `revisore-esterno.md`;
  `PIANO-v4.md` (§1, §4, righe 440-505); `PREZZI.md` (righe 37-62, 113, 184-238, 298-316); `testbench-clienti/velocita.py`;
  `aziende-ai/ANALISI.md` (righe 50-94); `aziende-ai-revisione/REVISIONE.md` (riga 26); `n5-clock/RISULTATI-n5.md` e
  `lab/rtl-fpga/n5-clock/guscio/guscio.py`; tutti i programmi e i dati di `lab/rtl-fpga/mercato/`; `uvm/RISULTATI-UVM.md`.
- Ricerca sul web (Aside non pronto; WebSearch): "UVM su Verilator" → Antmicro 2025, chipsalliance, PlanV DVCon 2025:
  coerente con §5. Citazione di Laeufer ("prohibited from reporting...") non trovata con una ricerca: non è un rilievo
  (nessuna prova contraria), ma è l'unica fonte di `velocita-fonti.txt` senza indirizzo.

## Rifatto girare (tutto sulla copia)

| Comando di §9 | Esito |
|---|---|
| `elenco_aziende.py`, `prove.py` | identici byte per byte a `aziende-tutte.csv` e `prove.csv` (`cmp`) |
| `gruppi.py --per-azienda`, `--senza-sponsor`, `gruppi.awk` | identici alle uscite salvate |
| `velocita.py`, `velocita.awk` | identici |
| `costo.py`, `costo.awk` | identici; i due modi danno gli stessi numeri (S_c, prezzi massimi, L*, pareggi 1,58 e 2,43) |
| `piccoli.py`, `piccoli.awk` | identici |
| `uvm/esegui.sh` con `LOG=/tmp/g3_uvmlog` su una copia di `uvmprova2` | 1 min 19 s; `obj_ex_run`, `obj_core`, `obj_12a`, `obj_12b`, `obj_v1` uguali a `uvm/log/` a meno dei percorsi e dei secondi; "Exiting due to 29 / 26 / 3 error(s)"; esempio Antmicro `UVM_ERROR 0`, `UVM_FATAL 0`, uscita 0 |

Ogni numero di §1-§7 di `MERCATO.md` controllato contro le uscite: coincidono (tabella A-B, tabella C, L*, pareggi,
incasso, 5,84-7,19, 9,1-15,8, pesi di D, elenchi A e B, 7 "sì" deboli su 16).

## Rilievi del giro 2: corretti davvero?

| Rilievo giro 2 | Esito | Prova |
|---|---|---|
| R1/N1 ALTO: Piano B di `PIANO-v4.md` non citato | **Corretto** | `grep -n -i "piano b" MERCATO.md` → righe 45, 46, 53, 55, 183, 185, 271, 287, 290, 293, 312; `RISULTATI-UVM.md` righe 108-111. `PIANO-v4.md` riga 498 è proprio "**Piano B (UVM):** se Verilator non regge i banchi UVM (G0, U0 o U5)..." (`sed -n 498p`). Citazioni del guscio (riga 446) e di U5 (riga 469) esatte |
| R2/N2 MEDIO: S_c con il banco moltiplicato per G | **Corretto** | `costo.py` `s_c()`: `(T_VER*g/q + b)/(T_NOI + b + rt)`, `b = s/(1-s)*T_VER`, stesso modello di `velocita.py`; `costo.awk` lo rifà con frequenze; S contro Verilator 1,40 e 2,14 come STIMA.md; S_c 5,22-11,46 (GEM media), uguale al controesempio del giro 2; sensibilità b/q1 9,14 e 15,83 stampata dai due programmi |
| R3/N3 BASSO: L* "sotto" falso a prezzo 0 | **Corretto** | riga 241-246: "**Al prezzo medio** i due riferimenti ... stanno sotto L*" (L* 3,30-7,36 > 2,40); "A prezzo 0, con DSim e il banco al 20%, ci guadagnerebbe (L* 1,29)": vero (2,40 > 1,29; e 2,40 < 2,95 col banco al 50%, quindi non lo dice per quel caso) |
| N4 BASSO "S misurata" | Corretto | riga 156: "La nostra S (traguardo o stima, non ancora misurata su FPGA)" |
| N5 BASSO §5 → §4 | Corretto | riga 11 "`PIANO-v4.md` §4"; `PIANO-v4.md` riga 102 (dentro §4, riga 85) ha 12/03/2027 |
| N6 BASSO citazione GEM | Corretto | `velocita-fonti.txt` riga 2: "is unstable and crashes during some simulations"; `grep crashed` → nulla |
| 04: fabless e sponsor fra le 94 | Corretto | riga 62-65: Realtek, OmniVision, Novatek (+6 già presenti, MPS esclusa = 10, come `trendforce-top10-2025.txt`); Western Digital (+4 sponsor già presenti, come `strumenti-altre-fonti.csv`) |
| 04: forum Altair, 45,6%, "92" in `prove.py`, origine di `obj_ex.txt`/`diag1_req.txt` | Corretti | indirizzo alla riga 303; `uscita_piccoli.txt` "D1 fuori dalla Cina: 99 su 217 = 45.6%"; `prove.py` riga 5 "98 righe, di cui 92 aziende cercate"; `RISULTATI-UVM.md` righe 93-95 |

## Step 0 (HOLD SCOPE)

- **0A Premessa.** Problema vero: "a chi serve Fenvix e chi ha un motivo per passare". Il documento risponde in modo
  diretto (gruppi contati, conto del valore per gruppo, motivi per non passare con fonte, catena di soluzioni). Costo di
  non farlo: vendere a un mercato di 4-19 aziende senza saperlo. Premesse con ricevuta: tabella "premesse" sotto.
- **0B Riuso.** Riusa `PREZZI.md` (formula del valore), `velocita.py` (modello del banco), `parendi_tab3.csv` (G),
  `REVISIONE.md` (censimento 169), `ANALISI.md` (emulatori, compilazione), Piano B di `PIANO-v4.md`. Nessuna
  ricostruzione inutile.
- **0C Stato ideale a 12 mesi.**
  ```
  OGGI                         QUESTO LAVORO                         12 MESI
  mercato "aziende IA"  --->   280 aziende, gruppi A-D, valore  ---> S misurata su FPGA, S_c misurata con un
  (169), S non misurata        per gruppo con S e S_c stimate        simulatore a pagamento, D1 ridotto, Piano B provato
  ```
  Il lavoro va nella direzione giusta; il punto debole è che S_c dipende da S non ancora misurata (rilievo N1).
- **0D** Nessuna scelta di approccio da fare: revisione di un documento finito. "No new approach decision was needed."
- **0E Modo:** `Mode: HOLD SCOPE; approved decisions: none. Rivedo il documento così com'è, cerco errori, casi limite e
  premesse senza prova; nessuna aggiunta di ambito.` (scelta esplicita del compito; nessuna domanda fatta).
- **0F/0H** saltati (solo modi di espansione).
- **0G HOLD:** complessità contenuta (11 programmi corti, ognuno rifatto in un secondo modo); nessun file da togliere.
  Requisiti del compito (punti 1-7, etichette, conti con programma e secondo modo): tutti presenti.
- **0I Ore 1→6+ (per chi usa il documento):** ora 1: capire i gruppi e le etichette (chiaro); ore 2-3: usare i numeri
  di §6 per decidere (ambiguità: S_c è al traguardo 3×, non detto → N1; L* vale solo se la licenza non serve con noi →
  N3); ore 4-5: fare la "prova a 0 €" del Piano B (sorpresa: compilare con Verilator non risponde alla domanda, e il
  guscio non esiste ancora → N2); 6+: misura vera con licenza (già scritta come sì di Mirco).

### Righe di realtà (`gstack-plan-reality rows --phase ceo`)

| premessa | affermazione | ricevuta | esito |
|---|---|---|---|
| P1 | 280 aziende, 217 + 63 | `uscita_gruppi.txt` "totale;217;63;280" | vera |
| P2 | A 7, B 12, C1 82, C2 17, D1 156, D2 6 | `uscita_gruppi.txt`; awk uguale | vera |
| P3 | Piano B già nel piano | `PIANO-v4.md:498` | vera |
| P4 | OpenTitan UART non compila su Verilator | rifatto: 29/26/3 errori | vera |
| P5 | S_c GEM media 5,2-11,5 | `uscita_costo.txt`; vale al traguardo 3× | vera con condizione non scritta (N1) |
| P6 | guscio portabile su VCS/Xcelium/Questa | NON provato (lo dice il documento) | non verificata (dichiarata) |
| P7 | numero di aziende fuori dalla Cina | nessuna fonte (dichiarato) | non verificata (dichiarata) |

`unverified=2` (P6, P7: tutte e due dichiarate come tali nel documento).

```
REALITY: premise-table finding 7 premesse, unverified=2, P5 con condizione non scritta MERCATO.md:49
REALITY: already-done pass nessun lavoro uguale già fatto; Piano B ora citato PIANO-v4.md:498
REALITY: surface-check pass i 13 comandi di §9 senza rete girano e danno le uscite salvate MERCATO.md:322-335
REALITY: binding-decisions pass nessuna decisione registrata; regole di CLAUDE.md rispettate (etichette, secondo modo) CLAUDE.md:76
REALITY: numbers finding tutti i numeri rifatti; S_c senza etichetta "al traguardo" MERCATO.md:212-246
REALITY: deferred-asks pass nessuna issue collegata; punti aperti in §8 MERCATO.md:308-315
REALITY: pr-count pass nessuna pull request (file non tracciati) MERCATO.md:1
```
`PLAN_REALITY`: non eseguito `check` su file (il controllo scrive solo a schermo; righe complete qui sopra).

## Sezioni di revisione (1-11)

1. **Architettura (del ragionamento).**
   ```
   fonti (annunci, GitHub, sponsor, 17/12) -> prove.py -> prove.csv -> gruppi.py/awk -> gruppi A-D
   PREZZI.md + velocita.py + Parendi + GEM/ESSENT/Snyder -> costo.py/awk -> valore A-B, S_c e valore C
   prova UVM (prepara.sh, esegui.sh) -> §5 -> Piano B -> §7 giudizio
   ```
   Punto unico di guasto: S (non misurata) entra in tutti i valori; per C entra senza essere nominata (N1).
   Rilievi: N1, N3.
2. **Errori e rimedi (capacità).** Tabella sotto; 6 righe, 2 lacune (N1, N2).
3. **Sicurezza.** Nessuna superficie nuova; ricerche web senza nomi del progetto; nessun segreto nei file letti
   (`grep -rniE "token|api[_-]?key|secret"` su `lab/rtl-fpga/mercato` → solo parole in prosa). Nessun rilievo.
4. **Flussi di dati e casi limite.** Casi vuoti: Cina con 3-6 fonti (dichiarato); D2 = 6; S_c < 1 (G 2,30 con GEM
   peggiore, 0,59-0,77) gestito (prezzo massimo negativo). Caso limite non trattato: nel Piano B la licenza resta in
   uso con noi (N3). Generalizzazione da un banco a 82 aziende (N4).
5. **Qualità.** Programmi corti, ingressi in testa con etichetta; costo.awk indipendente nell'aritmetica (bisezione),
   non nel modello. Nessun rilievo nuovo.
6. **Prove.** Ogni conto ha un secondo modo; la prova UVM si rifà da script (rifatta). Manca una prova del Piano B
   (dichiarata: serve licenza) e la "prova a 0 €" proposta non prova quello che dice (N2).
7. **Prestazioni.** `github_codice.py` 45 min di rete (non rifatto, come chiesto). Nessun rilievo.
8. **Osservabilità.** Le uscite `uscita_*.txt` sono il registro; i log UVM sono riassunti. Nessun rilievo.
9. **Rilascio.** Lavoro non ancora nel repo (non tracciato): il commit spetta all'autore dopo il giro pulito. Nessun rilievo.
10. **Traiettoria.** Reversibilità 5/5 (documento). Debito: S_c e L* da rifare quando S sarà misurata (N1).
11. **Design/UX:** SKIPPED (no UI scope).

### Mappa errori e rimedi (strategia)

| Capacità | Cosa può andare storto | Rimedio oggi | Chi lo vede | Chi deve verificare |
|---|---|---|---|---|
| Conteggio gruppi | nome non nell'elenco | `prove.py` si ferma | autore | fatto (rifatto) |
| Valore A-B | S più bassa del traguardo | tabella con fase 2 | Mirco | fatto |
| Valore C | S più bassa del traguardo | **nessuno (N1)** | nessuno ← LACUNA | autore |
| Valore C, Piano B | licenza in uso anche con noi | colonna L = 0 di riferimento; L > 0 e L* no (N3) | parziale | autore |
| Piano B | guscio usa qualcosa di solo Verilator | prova a 0 € proposta **non lo rileva (N2)** | nessuno ← LACUNA | autore |
| Prova UVM | un banco solo | dichiarato; CORE-V-VERIF in §8 | Mirco | autore |

### Registro dei modi di guasto

```
  CAPACITÀ   | GUASTO                               | RIMEDIO? | PROVA? | CHI LO VEDE | REGISTRATO?
  -----------|--------------------------------------|----------|--------|-------------|------------
  valore C   | S_c al traguardo letto come stima    | N        | N      | silenzioso  | N   <- N1
  Piano B    | prova a 0 € dà un falso "va"         | N        | N      | silenzioso  | N   <- N2
  valore C   | L* senza la licenza in uso con noi   | parziale | N      | parziale    | N   <- N3
  gruppo C   | "82 aziende fuori" da un banco solo  | parziale | N      | parziale    | N   <- N4
```
Per la scala della skill N1 e N2 sono "CRITICAL GAP" (silenziosi); nella scala di `CLAUDE.md` sono MEDIO perché non
cambiano la risposta principale a Mirco (motivi sotto).

## Rilievi nuovi (giro 3)

| Voto | Numero | Rilievi |
|---|---|---|
| CRITICO | 0 | — |
| ALTO | 0 | — |
| MEDIO | 2 | N1, N2 |
| BASSO | 2 | N3, N4 |

### N1 — MEDIO — S_c del gruppo C è calcolata al traguardo 3×, ma il documento non lo dice; con la stima della fase 2 scende fino a 1,31 volte e il caso "chip che scalano poco" passa da "intorno al pareggio" a "perde anche a prezzo 0"

- **Dove:** In breve 3 (righe 48-50: "andremmo 5,2-11,5 volte ... andremmo 1,2-1,7 volte, intorno al pareggio"); §6
  gruppo C (righe 212-246); N3 della tabella di §7.
- **Prova:**
  - `costo.py` riga 59: `T_VER, T_NOI = 1e6 / 9270, 1e6 / 27800` (27,8 kHz = 3 × 9,27, il traguardo); `costo.awk` usa
    `1/27800`. Nel testo del gruppo C la condizione non c'è: `sed -n 209,250p MERCATO.md | grep -c -E "traguardo|27,8|fase 2"`
    → 0; `sed -n 44,50p MERCATO.md | grep -c -E "traguardo|27,8|fase 2"` → 0. Per i gruppi A e B invece il documento
    dà tutti e due (In breve 2: "con S = 3 (traguardo) ... con la stima della fase 2 (S 1,94-2,32) il prezzo medio regge
    solo da S 2,2").
  - Stima della fase 2 su lr10, solo chip: 1,94-2,32 volte il miglior Verilator (18,0-21,5 kHz; `PREZZI.md` righe 300-303).
    Programma `/tmp/g3/prove/pianob.py` (stesso modello di `costo.py`, T_NOI = T_VER / 1,94 o / 2,32), uscita:
    ```
    G20.6 GEM media banco 50% RT 10: traguardo 5.22; fase2 1,94 4.62; 2,32 4.88
    G20.6 GEM media banco 20% RT 0: traguardo 11.46; fase2 1,94 8.74; 2,32 9.82
    G2.30 GEM media banco 50% RT 10: traguardo 1.20; fase2 1,94 1.07; 2,32 1.13
    G2.30 GEM media banco 20% RT 0: traguardo 1.66; fase2 1,94 1.26; 2,32 1.42
    pareggio S_c (L=0, w=0,25): prezzo 0 1.58; prezzo 23 2.43
    ```
  - Con la stima di oggi: 5,2-11,5 diventa 4,6-9,8; 1,2-1,7 diventa 1,07-1,42, tutto sotto il pareggio a prezzo 0
    (1,58): il cliente con chip che scalano poco perde anche se non gli facciamo pagare niente sopra la f2.
- **Perché MEDIO e non ALTO:** la conclusione principale resta (se il chip scala come lr10 il gruppo C ci guadagna
  molto: 4,6-9,8 è sempre ben sopra 2,43); cambia il caso sfavorevole e i numeri di testa fino a 1,31 volte. Stesso
  criterio del giro 2 (R2: numeri gonfiati fino a 1,7 volte, conclusione invariata = MEDIO).
- **Correzione proposta:** scrivere "al traguardo 3×" accanto a S_c in In breve 3, §6 e N3, e aggiungere in `costo.py`
  e `costo.awk` le righe con il motore alla stima della fase 2 (1,94 e 2,32), come per A e B; aggiornare la frase
  "intorno al pareggio" per il caso G 2,30.

### N2 — MEDIO — La "prova a 0 € possibile subito" del Piano B non può rispondere alla domanda, e il guscio non esiste ancora

- **Dove:** §7 punto 1, righe 296-297 ("Prova a 0 € possibile subito: lo stesso guscio compilato da Verilator con un
  banco SystemVerilog piccolo, per vedere che non usa niente di proprio di Verilator"); §8 riga 312 ("prima, a 0 €, il
  guscio con un banco SystemVerilog piccolo in Verilator"); In breve 4 riga 57 ("due prove a 0 € si possono fare subito");
  riga 293 ("Il guscio è già un modulo SystemVerilog che parla con il motore via DPI-C").
- **Prova 1 (la prova non rileva ciò che dice di rilevare):** Verilator accetta e fa girare senza errori un guscio che
  usa costrutti che esistono solo in Verilator. File `/tmp/g3/vs/g.sv`: un modulo con `import "DPI-C"` (standard), più
  `$c("...")` (compito di sistema solo di Verilator) e il commento `/*verilator public_flat_rw*/` sulla porta:
  ```
  $ verilator --binary --timing -Wno-fatal --top-module top g.sv m.cpp ; echo $?
  uscita verilator 0          (grep -c "%Error" → 0)
  $ ./obj_dir/Vtop
  y=2 ... uscita corsa 0
  ```
  Quindi "compila in Verilator" è vero sia per un guscio portabile sia per uno che non girerebbe in VCS, Xcelium o
  Questa: la prova proposta non distingue i due casi. Sulla macchina non c'è un altro simulatore
  (`command -v iverilog xsim vsim vcs xrun dsim` → assenti).
- **Prova 2 (non "subito"):** il guscio della fase 5 è ancora da scrivere: `PIANO-v4.md` riga 462 (G0, "guscio a mano su
  PicoRV32", 6-10 h) e riga 464 (G1-G2, "generatore del guscio dal FNX-IR, DPI-C sopra `libmotore.so`", 11-17 h).
  L'unico guscio nel repo (`lab/rtl-fpga/n5-clock/guscio/guscio.py`, docstring righe 1-6) è un guscio di prova che
  scrive in un file ciò che vede, non parla con il motore via DPI-C.
- **Perché MEDIO:** è la prima azione a 0 € della soluzione che il documento chiede a Mirco; darebbe un "va" che non
  prova la portabilità. Non cambia i conteggi né il giudizio (il documento dice già che il Piano B è NON provato).
- **Correzione proposta:** sostituire con una prova che può fallire: (a) a 0 €, un controllo statico sul guscio di G0
  (solo `import "DPI-C"` e SystemVerilog IEEE 1800; nessun `$c`, nessun commento `verilator`, nessuna opzione
  `--public*` né chiamata C++ alle classi generate da Verilator), con il guscio di G0 come prerequisito (6-10 h, già nel
  piano); (b) la prova vera in un secondo simulatore (anche gratuito con account, es. il simulatore di Vivado o Questa
  Starter: account = sì di Mirco) o con la licenza del punto 3. Scrivere "dopo G0", non "subito".

### N3 — BASSO — Nel Piano B la licenza del simulatore resta in uso anche con noi: le colonne L > 0 e gli L* contano un risparmio di S_c × L invece di (S_c − 1) × L

- **Dove:** §6 riga 220 (colonne L = 0,27-0,45 e 2,40), tabella C (colonna "L = 2,40 $/h"), righe 241-246 (L*);
  `costo.py` (`v_c`: `sc * (CORE + l)`; `Lstar = F2 / sc - CORE`) e `costo.awk` (`guad`: con noi solo `F2 + p`).
- **Prova:** il documento stesso dice che per banchi come OpenTitan il gruppo C ci arriva solo con il Piano B, e che nel
  Piano B "Il cliente C tiene il suo banco UVM, il suo simulatore e la sua licenza" (righe 294-295); `PIANO-v4.md` riga 498:
  "la stessa strada con il simulatore commerciale del cliente ... le licenze in un servizio cloud". Il banco gira nel
  simulatore a pagamento mentre gira il nostro motore: un'ora con noi usa un'ora di licenza. Con il conto di
  `costo.py` corretto (`/tmp/g3/prove/pianob.py`, L* = (F2 + P − S_c × core) / (S_c − 1)):
  ```
  G20.6 GEM media banco50 S_c 5.22 P 0: L* documento 2.95  L* Piano B 3.65
  G20.6 GEM media banco50 S_c 5.22 P 23: L* documento 7.36  L* Piano B 9.10
  G20.6 GEM media banco20 S_c 11.46 P 0: L* documento 1.29  L* Piano B 1.42
  G20.6 GEM media banco20 S_c 11.46 P 23: L* documento 3.30  L* Piano B 3.61
  G20.6 GEM peggiore banco50 S_c 1.30 P 0: L* documento 12.13  L* Piano B 53.01
  G20.6 GEM peggiore banco20 S_c 1.88 P 23: L* documento 20.53  L* Piano B 43.75
  G20.6 GEM media banco50 prezzo massimo w=0,25 L=2,40: documento 111.18  Piano B 108.78
  ```
- **Perché BASSO:** la colonna di riferimento è L = 0 ("il cliente non risparmia licenze", giusta anche nel Piano B) e
  le frasi conclusive restano vere (al prezzo medio i riferimenti 0,27-0,45 e 2,40 restano sotto L*; a prezzo 0 DSim
  2,40 resta sopra 1,42). Sbagliati i valori di L* (fino a 4 volte nel caso GEM peggiore) e, di poco, le colonne L > 0.
- **Correzione proposta:** scrivere che le colonne L > 0 valgono solo per la strada principale (banco su Verilator con
  noi) e aggiungere il caso Piano B (risparmio (S_c − 1) × L) in `costo.py` e `costo.awk`.

### N4 — BASSO — "Senza Piano B il gruppo C (82 aziende su 124 con fonte) resta fuori" generalizza da un banco solo

- **Dove:** §7 punto 1, riga 293.
- **Prova:** lo stesso documento, riga 180: PlanV ha provato 3 banchi UVM in Verilator e "1 passa"; riga 28: "La
  prova UVM l'ho fatta su un banco solo (OpenTitan)"; `RISULTATI-UVM.md` riga 115: "Questo è un dato su **un**
  banco". Altrove il documento usa la forma giusta ("per banchi UVM come quello di OpenTitan", righe 44-45 e 287).
- **Correzione proposta:** "senza Piano B resta fuori la parte del gruppo C con banchi come quello di OpenTitan (quanti
  sono: da misurare, §8)".

### Osservazioni che non sono rilievi (senza prova di errore)

- La frase di Laeufer (ASPLOS 2023) in `fonti/velocita-fonti.txt` riga 8 è l'unica fonte senza indirizzo; non l'ho
  ritrovata con una ricerca, ma non ho prove che sia sbagliata.
- `costo.awk` è indipendente nell'aritmetica (bisezione), non nel modello: per N1 e N3 un secondo modo non poteva
  accorgersene. Va bene così, ma i limiti del modello vanno scritti nel testo.
- OmniVision è classificata "Cina" (`aziende-tutte.csv`): scelta difendibile (proprietà di Will Semiconductor), non
  cambia i gruppi (è in D1).

## Cosa NON è nell'ambito

Nessuna aggiunta proposta (HOLD SCOPE). Nessun TODO nuovo: le correzioni di N1-N4 sono dentro il lavoro già concordato.

## Cosa esiste già

`PREZZI.md` (formula del valore), `velocita.py` (banco), `parendi_tab3.csv`, Piano B in `PIANO-v4.md`, guscio di prova
di N5: tutti riusati o citati.

## Delta rispetto allo stato ideale

Mancano S misurata, S_c misurata con un simulatore a pagamento, D1 ridotto, Piano B provato: tutti già nei punti aperti
di §8, tranne la condizione "al traguardo" su S_c (N1).

## Compiti (da rilievi)

- [ ] **T1 (P2, umano ~1h / CC ~10 min)** — §6, `costo.py`, `costo.awk` — S_c anche con la stima della fase 2; "al traguardo" nel testo
  - Da: N1. Verifica: le due uscite danno gli stessi numeri nuovi.
- [ ] **T2 (P2, umano ~30 min / CC ~5 min)** — §7 punto 1, §8, In breve 4 — prova del Piano B che può fallire, "dopo G0"
  - Da: N2. Verifica: rilettura del revisore.
- [ ] **T3 (P3, umano ~1h / CC ~10 min)** — §6, `costo.py`, `costo.awk` — caso Piano B per L e L*
  - Da: N3. Verifica: due modi uguali.
- [ ] **T4 (P3, umano ~5 min / CC ~2 min)** — §7 punto 1 — frase sul gruppo C limitata ai banchi come OpenTitan
  - Da: N4.

`_No new tasks from Sections 3, 5, 7, 8, 9._` JSONL dei compiti: non scritto (il compito permette solo questo file).

## Riepilogo

```
  +====================================================================+
  |            MEGA PLAN REVIEW — COMPLETION SUMMARY                   |
  +====================================================================+
  | Mode selected        | HOLD SCOPE                                  |
  | System Audit         | lavoro non tracciato; 13 comandi rifatti uguali; UVM rifatta uguale |
  | Step 0               | HOLD; nessuna decisione di approccio        |
  | Section 1  (Arch)    | 2 issues found (N1, N3)                     |
  | Section 2  (Errors)  | 6 capacità mappate, 2 GAPS (N1, N2)         |
  | Section 3  (Security)| 0 issues found, 0 High severity             |
  | Section 4  (Data/UX) | 4 casi limite, 2 non gestiti (N3, N4)       |
  | Section 5  (Quality) | 0 issues found                              |
  | Section 6  (Tests)   | diagramma fatto, 1 gap (N2)                 |
  | Section 7  (Perf)    | 0 issues found                              |
  | Section 8  (Observ)  | 0 gaps found                                |
  | Section 9  (Deploy)  | 0 risks flagged                             |
  | Section 10 (Future)  | Reversibility: 5/5, debt items: 1           |
  | Section 11 (Design)  | SKIPPED (no UI scope)                       |
  +--------------------------------------------------------------------+
  | NOT in scope         | written (0 items)                           |
  | What already exists  | written                                     |
  | Dream state delta    | written                                     |
  | Error/rescue registry| 6 rows, 2 CRITICAL GAPS (scala skill)       |
  | Failure modes        | 4 total, 2 CRITICAL GAPS (scala skill)      |
  | TODOS.md updates     | 0 items proposed                            |
  | Scope proposals      | 0 proposed, 0 accepted                      |
  | CEO plan             | skipped by mode                             |
  | Outside voice        | non lanciato qui (altra istanza, CLAUDE.md) |
  | Lake Score           | N/A                                         |
  | Diagrams produced    | 3 (flusso, stato 12 mesi, guasti)           |
  | Stale diagrams found | 0                                           |
  | Unresolved decisions | 0                                           |
  | Reality rows         | 7/7 rows, 2 unverified (dichiarate)         |
  +====================================================================+
```

Nella scala di `CLAUDE.md`: **0 CRITICO, 0 ALTO, 2 MEDIO (N1, N2), 2 BASSO (N3, N4).** Tutti i rilievi del giro 2
(03, 04, revisore esterno) sono corretti davvero.

## Esito

**PULITO** (zero CRITICO e zero ALTO provati). I due MEDIO e i due BASSO vanno corretti o scritti con il motivo, e le
correzioni ripassano da un revisore nuovo (regola di `CLAUDE.md`).

Registro di gstack (`gstack-review-log`, `gstack-decision-log`): non scritto (deciso da Claude, da rivedere: il compito
permette di scrivere solo questo file). Campi non registrati: `{"skill":"plan-ceo-review","status":"clean",
"unresolved":0,"critical_gaps":0,"mode":"HOLD_SCOPE","scope_proposed":0,"scope_accepted":0,"scope_deferred":0,
"commit":"b249430"}` (nella scala della skill i "CRITICAL GAP" N1-N2 sono MEDIO in quella di `CLAUDE.md`).

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 3 (giri 1-3; non registrati nel registro di gstack) | CLEAR (non registrato) | mode: HOLD_SCOPE; giro 3: 0 CRITICO, 0 ALTO, 2 MEDIO, 2 BASSO |
| Outside Review | istanza di Claude separata (Codex non installato) | Independent 2nd opinion | — | non eseguito in questa istanza | no completed external review here |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 0 | — | — |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | — | — |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | — | — |

- **OUTSIDE COVERAGE:** Codex `not_installed`; revisore esterno affidato a un'altra istanza di Claude (regola di
  `CLAUDE.md`); in questa istanza: no completed external review.
- **VERDICT:** CEO CLEARED (PULITO: 0 CRITICO, 0 ALTO); eng review required (per la skill; per `CLAUDE.md` il secondo
  giro di skill su questo lavoro è `review` full).

NO UNRESOLVED DECISIONS
