# Revisione gstack `plan-ceo-review`, GIRO 4: mercato di Fenvix (18/12/2026)

## Intestazione

- **Skill:** gstack `plan-ceo-review` (`~/.claude/skills/gstack/plan-ceo-review/SKILL.md`, 175 righe), letta per intero
  con `sections/preamble.md`, `sections/manifest.json` e `sections/review-sections.md` (1.933 righe, lette tutte).
  `checklist.md` è solo per le corse automatiche (`runner_only: true` nel manifest): non serve in una corsa interattiva.
- **Modo:** HOLD SCOPE (chiesto dal compito). Profondità: strategia (analisi di mercato, non piano di codice): righe per
  capacità, non per metodo.
- **Avvio della skill:** `gstack-skill-start` → `SKILL_START_PROTO: 1`, `SESSION_ID 505-1797616728-422717f2`,
  `TELEMETRY: off`, `QUESTION_TUNING: false`, `SESSION_KIND: interactive`. Blocchi di istruzioni: `upgrade-flow`,
  `feature-overlay`, `lake-intro`.
- **Punti di approvazione (deciso da Claude, da rivedere):** aggiornamento di gstack non fatto (cambia la macchina oltre
  al progetto: caso 4 di `CLAUDE.md`); `touch` in `~/.gstack` non fatto (stesso motivo); presentazione "Boil the Ocean"
  saltata (nessun utente in questa istanza); offerta di `/office-hours` saltata (revisione di un documento finito, lavoro
  già concordato); learnings fra progetti: `cross_project_learnings` già `false`, nessuna domanda; modo HOLD SCOPE dal
  compito; nessuna `AskUserQuestion` (revisione in sola lettura, nessuna modifica da approvare: i rilievi vanno
  all'autore).
- **Revisore esterno / Outside Voice:** non lanciato da questa istanza (il compito lo assegna a un'altra istanza).
  Codex: non installato. Telemetria: non lanciata (compito).
- **Scritto solo questo file.** Programmi rifatti su una copia in `/tmp/g4`; `/home/claude/uvmprova2` solo letto.

## Audit del sistema (prima dello Step 0)

- `git log`: HEAD `b249430` (N5 T11). `docs/rtl-fpga/mercato/` e `lab/rtl-fpga/mercato/` non tracciati (`git status`:
  `Untracked files`). Nessuno stash. Nessun `TODOS.md`.
- `gstack-design-doc-find`: nessun documento di progetto. `gstack-review-read`: `NO_REVIEWS` (i giri 1-3 non sono nel
  registro di gstack). `gstack-decision-search --scope branch`: nessuna decisione. `gstack-tasks prior`:
  `PRIOR_TASKS: none`. `gstack-learnings-search`: nessuna. `.gstack/ship-policy.json`: assente.
- Contesto letto: `CLAUDE.md`; `MERCATO.md` (369 righe, tutto); `gstack/01-06` (05 e 06 per esteso nelle parti dei
  rilievi) e `revisore-esterno.md`; `PIANO-v4.md` §2 (righe 34-46) e righe 443-505; `HANDOFF.md` (§2);
  `PREZZI.md` (righe 39-62, 113-114, 207-246, 302-316); `testbench-clienti/STIMA.md` (righe 30-40, 125-145, 200-214);
  `aziende-ai/ANALISI.md` (righe 50-94); `aziende-ai-revisione/REVISIONE.md` (righe 26-27); `n5-clock/RISULTATI-n5.md`
  (righe 16-29); `parendi_tab3.csv`; tutti i programmi e i dati di `lab/rtl-fpga/mercato/`; `uvm/` (script e `log/`);
  `guscio-slang/` (tutti i file).
- **Landscape check:** Aside non pronto (`NEEDS_ASIDE: Linux`); WebSearch (sola lettura, senza nomi del progetto):
  "Verilator specific system functions $c not standard" → manuale di Verilator, capitolo "Input Languages"
  (https://veripool.org/guide/latest/languages.html): `$c` è un'estensione di Verilator. Coerente con `guscio-slang/`.
  [Layer 1] confronto commerciale/Verilator da articoli; [Layer 2] nessun dato nuovo pubblico; [Layer 3] il punto debole
  resta G e q1 sui chip dei clienti, già scritto in §6 e §8.

## Rifatto girare (copia in `/tmp/g4`)

| Comando di §9 | Esito |
|---|---|
| `elenco_aziende.py`, `prove.py` | identici a `aziende-tutte.csv` e `prove.csv` (`diff -q`: nessuna differenza) |
| `gruppi.py --per-azienda`, `--senza-sponsor`, `gruppi.awk` | identici alle uscite salvate |
| `velocita.py`, `velocita.awk` | identici; OpenPiton8 q1 = 12,046 (3 righe: 15,30; 24,26; 4,71) |
| `costo.py`, `costo.awk` | identici; i due modi danno gli stessi S_c, prezzi massimi, L* (Piano B e strada Verilator), pareggi 1,58 e 2,43 |
| `piccoli.py`, `piccoli.awk` | identici |
| `guscio-slang/prova.py` con pyslang 9.1.0 | uscita identica a `uscita.txt` (`diff`: nessuna differenza) |
| prova UVM | non rifatta (rifatta nei giri 2 e 3 dai revisori); `uvm/log/obj_core.txt`, `obj_12a.txt`, `obj_12b.txt` dicono "Exiting due to 29 / 26 / 3 error(s)", e `uvmprova2/*.log` hanno 30, 27, 4 righe `%Error` (gli stessi errori più la riga "Exiting"); `obj_ex_run.txt`: `UVM_ERROR 0`, `UVM_FATAL 0`, uscita 0 |

Numeri del documento controllati contro le uscite: tabella dei gruppi, tabella degli strumenti (16/118 … 27/116),
pesi di D, 89 con UVM fuori dalla Cina di cui 10 in A e B (`awk` su `gruppi-per-azienda.csv`: A 3, B 7, C1 79), elenchi
A e B, 7 "sì" deboli su 16, tabella A-B, tabella C, righe della fase 2, L*, pareggi, incasso, 5,84-7,19, 9,1-15,8,
67 righe del 17/12 (13+35+19), 594 ricerche GitHub (420+174) su 175 aziende, 16 "sì". Coincidono.

## Correzioni del giro 3: giuste?

| Correzione | Esito | Prova |
|---|---|---|
| Licenza accesa nel Piano B (`costo.py`/`costo.awk`) | **Giusta** | `costo.py`: `v_b = v_c − L`, cioè V = S_c(core + L) + (S_c − 1)·w·ing − L; L* = (F2 + P − S_c·core)/(S_c − 1). `costo.awk` lo rifà in modo indipendente nell'aritmetica: `guadb(T,…) = T(CORE+lic) + T·w·ING − (T/s)(F2 + p + lic + w·ING)`, prezzo e L* per bisezione: stessi numeri (es. GEM media banco 50%: 108,78 e L* 3,65 / 9,10 in tutti e due). Testo §6 "(S_c − 1) × L, non S_c × L" coerente |
| q1 di OpenPiton8 | **Giusta** | `velocita.py` → "design OpenPiton8;3;4.709;12.046;24.259"; a mano: (4820/315 · 7666/316 · 1441/306)^(1/3) = 12,05 |
| Motore di fase 2 | **Giusta** | `T_NOI = T_VER / 1,94` o `/ 2,32` (`costo.py` `MOTORI`), in awk `FN = FMT·1,94`; numeri di §6 (4,62-9,82; 1,69-2,88; 1,07-1,42; prezzi 82,64-223,65, 2,85-35,23, −13,91 / −4,33) uguali alle uscite |
| Scostamento dalla riga del piano dichiarato | **Dichiarato, ma il conto sulla riga del piano è sbagliato** | vedi M1 |
| Controllo slang in `guscio-slang/` | **Rifatto: stessa uscita; ma il programma dice "errori 0" sul file con `$c`** | vedi M2 |
| Regola HAPS/Protium in `prove.py` | **Giusta** | `proto = any(x in (quale_emulatore + citazione).lower() for x in ('haps','protium'))`, `fpga = 1` se classe F o (P/A e proto). Classi nei tre file: solo P, A, F, N, X (nessuna vuota, quindi `cl in 'PA'` non scatta per errore). 11 righe con HAPS/Protium (Etched, Tenstorrent, CelestialAI, Rivos, Ventana, Neurophos, Google, Meta, Black Sesame, Chain Reaction, Openchip). Mobileye `fpga 1`; tabella strumenti 27/116; gruppi invariati |
| In breve 3 | **Giusto nei numeri**; due frasi imprecise | vedi B1 e B2 |
| §6 (licenza, OpenPiton8, fase 2, pareggio, L*) | **Giusto**: ogni numero ritrovato nelle uscite; "Al prezzo medio" limitato a G 20,6 e righe GEM (2,40 < 3,61) | `uscita_costo.txt` |
| N3 | **Giusto** (numeri 1,20-1,66; 1,07-1,42; 1,90-3,36; 1,58; 2,43 nelle uscite) | |
| §7 punto 1 | **Giusto** nella forma ("i banchi scritti per VCS come quello di OpenTitan non entrano senza il Piano B", riga 314); la frase su slang va precisata (M2) | |

## Step 0 (HOLD SCOPE)

- **0A Premessa:** il problema vero è la domanda di Mirco (quante aziende, quante con un motivo per passare). Il
  documento risponde direttamente (gruppi, costo orario, motivi per non passare). Costo del non fare: anticipare o no il
  Piano B senza numeri.
- **0B Codice esistente:** riusati `PREZZI.md` (formula V), `STIMA.md` (modello del banco), `parendi_tab3.csv`, il
  censimento del 17/12. Nessun rifacimento inutile.
- **0C Stato ideale:**
  ```
  OGGI                          QUESTO DOCUMENTO                       12 MESI
  piano per startup Verilator   280 aziende in gruppi, S_c per C,      S_c e G misurati su design veri,
  (riga di §2 del piano)  --->  Piano B da anticipare (decisione) ---> guscio provato in un simulatore a
                                                                       pagamento, D ridotto
  ```
- **0D:** nessuna scelta di approccio da fare (revisione in sola lettura). Nessuna nuova decisione di approccio.
- **0E Modo:** HOLD SCOPE (compito). "Mode: HOLD SCOPE; approved decisions: none. Si rivede il documento così com'è:
  errori, casi limite, prove; nessuna aggiunta." `gstack-ceo-mode-handoff` non lanciato (revisione di un documento in
  un'altra istanza; nessun utente a cui mostrare la riga; deciso da Claude, da rivedere).
- **0G HOLD:** complessità adeguata (un documento, 13 programmi piccoli, ognuno rifatto in un secondo modo). Nessun
  taglio da proporre.
- **0I Ore 1→6+ (per chi usa il documento):** ora 1: gruppi ed etichette (chiari); ore 2-3: decidere sul Piano B con §6
  (sorpresa: OpenPiton8 "a cavallo" vale solo con G di lr10 → B1); ore 4-5: fare il controllo a 0 € con slang (sorpresa:
  il programma dice "errori 0" anche sul file con `$c`, e taglia l'avviso → M2); confrontare con il piano (sorpresa: le
  "7 aziende sulla riga del piano" non sono startup → M1); 6+: misura con licenza (già sì di Mirco).

### Righe di realtà (`gstack-plan-reality rows --phase ceo`)

| premessa | affermazione | ricevuta | esito |
|---|---|---|---|
| P1 | 280 aziende, 217 + 63 | `uscita_gruppi.txt` "totale;217;63;280" | vera |
| P2 | A 7, B 12, C1 82, C2 17, D1 156, D2 6 | `uscita_gruppi.txt`; awk uguale | vera |
| P3 | sulla riga del piano restano 7 aziende, 4 fuori dalla Cina | `MERCATO.md:14`; `aziende-tutte.csv` righe 74, 260, 270, 273 | **falsa** (M1) |
| P4 | OpenTitan UART non compila su Verilator | log 29/26/3 | vera |
| P5 | S_c 5,2-11,5 e OpenPiton8 1,9-3,4 | `uscita_costo.txt` | vera con G di lr10 (B1) |
| P6 | slang segnala le funzioni proprie di Verilator | `guscio-slang/uscita.txt:1` | vera come avviso, ma il programma dice "errori 0" (M2) |
| P7 | guscio portabile su VCS/Xcelium/Questa | NON provato (dichiarato) | non verificata (dichiarata) |
| P8 | numero di aziende fuori dalla Cina | nessuna fonte (dichiarato) | non verificata (dichiarata) |

`unverified=2` (P7, P8, dichiarate nel documento).

```
REALITY: premise-table finding 8 premesse, unverified=2, P3 falsa MERCATO.md:14
REALITY: already-done pass file non tracciati, nessun lavoro uguale nel ramo (git log -- docs/rtl-fpga/mercato: vuoto) MERCATO.md:1
REALITY: surface-check finding i 13 comandi di §9 senza rete girano; prova.py dà "errori 0" sul file con $c guscio-slang/uscita.txt:1
REALITY: binding-decisions pass nessuna decisione registrata; riga del piano citata PIANO-v4.md:37
REALITY: numbers finding tutti i numeri rifatti; conto "sulla riga del piano" sbagliato MERCATO.md:14
REALITY: deferred-asks pass nessuna issue collegata; punti aperti in §8 MERCATO.md:332-340
REALITY: pr-count pass nessuna pull request (file non tracciati) MERCATO.md:1
```
`PLAN_REALITY`: `check` non eseguito sul file (righe complete qui sopra).

## Sezioni di revisione (1-11)

**Ambito attuale:** HOLD SCOPE; nessuna riga approvata o rinviata; tutto il documento è ambito accettato.

1. **Architettura (del ragionamento):**
   ```
   fonti (annunci, GitHub, sponsor, 17/12) -> prove.py -> prove.csv -> gruppi.py/.awk -> gruppi A..D2
   articoli (GEM, ESSENT, Snyder, BSG)     -> velocita.py/.awk -> q1, G8
   Parendi tab.3 (G lr10), PREZZI, STIMA   -> costo.py/.awk -> prezzo max A/B, S_c e L* per C
   OpenTitan UART + Verilator 5.054        -> uvm/esegui.sh -> "non compila" -> Piano B
   guscio (non esiste) -> slang (prova.py) -> controllo a 0 € -> licenza (sì di Mirco)
   ```
   Punto unico di guasto: il modello S_c dipende da G e q1 presi da design diversi (lr10 e GEM): scritto in §6. Rilievi:
   B1 (G implicito per OpenPiton8 nel riassunto).
2. **Errori e rimedi:** vedi mappa sotto. Rilievo: M2 (controllo slang che passa in silenzio).
3. **Sicurezza:** nessuna superficie nuova; ricerche sul web senza nomi del progetto; nessun segreto nei file letti
   (cercato a vista in `calcoli/` e `guscio-slang/`). No issues found.
4. **Flussi di dati e casi limite:** nome non in elenco → `prove.py` si ferma (`sys.exit`); file mancante → si ferma;
   classe vuota nel file vecchio → sarebbe contata come emulatore (`cl in 'PA'` vero per stringa vuota), ma oggi non ci
   sono classi vuote (contato): non un rilievo, solo un caso da ricordare. Diagnostiche lunghe in `prova.py` →
   tagliate a 300 caratteri (M2).
5. **Qualità:** programmi piccoli e leggibili; `costo.awk` indipendente nell'aritmetica, non nel modello (già scritto al
   giro 3). `prova.py` non ha un criterio di passaggio (M2).
6. **Prove:** ogni conto ha il secondo modo; `prova.py` non ha un caso di prova che fallisca (M2). Prova "da ostile":
   il file `misto.sv` qui sotto.
7. **Prestazioni:** non applicabile (conti piccoli; GitHub 45 min dichiarato). No issues found.
8. **Osservabilità:** ogni numero ha il file di uscita; `prova.py` non stampa tutte le diagnostiche (M2).
9. **Messa in uso:** documento non tracciato; nessun rilascio. No issues found.
10. **Traiettoria:** reversibilità 5/5 (documento). Debito: §10 e §11 "da completare" (atteso a fine giri).
11. **Design/UX:** SKIPPED (no UI scope).

### Mappa errori e rimedi (strategia)

```
  CAPACITÀ                    | COSA PUÒ ANDARE STORTO                         | CLASSE
  ----------------------------|------------------------------------------------|----------------
  gruppi (prove.py)           | nome non in elenco / file mancante            | sys.exit (rimediato)
  confronto con il piano      | filtro "startup (RISC-V, AI)" non applicato   | conto sbagliato (M1)
  S_c (costo.py)              | G di lr10 su design diversi                   | ipotesi non detta nel riassunto (B1)
  controllo slang (prova.py)  | costrutto di Verilator solo come avviso;      | falso "pulito" (M2)
                              | avviso tagliato a 300 caratteri               |

  CLASSE                      | RIMEDIATO? | AZIONE                          | CHI LO VEDE
  ----------------------------|------------|---------------------------------|----------------
  sys.exit                    | sì         | si ferma con il nome            | chi rifà i conti
  conto sbagliato (M1)        | NO ← GAP   | applicare il filtro             | Mirco, numero falso
  falso "pulito" (M2)         | NO ← GAP   | contare -Wunknown-sys-name,     | nessuno (silenzioso)
                              |            | stampare tutto, uscita ≠ 0      |
```

### Registro dei modi di guasto

```
  CAPACITÀ        | GUASTO                         | RIMEDIO? | PROVA? | CHI LO VEDE | REGISTRATO?
  ----------------|--------------------------------|----------|--------|-------------|------------
  riga del piano  | 7/4 invece di ≤3/≤3            | N        | N      | Mirco (falso)| N
  slang           | "errori 0" su file con $c      | N        | N      | silenzioso  | N   ← CRITICAL GAP (scala skill)
  S_c riassunto   | G di lr10 non detto            | parziale (tabella) | s | lettore | s
```

Nella scala della skill M2 è "CRITICAL GAP" (silenzioso); nella scala di `CLAUDE.md` è MEDIO (il guscio non esiste
ancora, la conclusione del documento non cambia, la correzione è piccola).

## Rilievi nuovi (giro 4)

| Voto | Quanti | Quali |
|---|---|---|
| CRITICO | 0 | — |
| ALTO | 0 | — |
| MEDIO | 2 | M1, M2 |
| BASSO | 2 | B1, B2 |

### M1 — MEDIO — "Con la riga del piano restano le 7 aziende del gruppo A, 4 fuori dalla Cina" è falso: 4 delle 7 non sono startup

- **Dove:** `MERCATO.md` righe 14-15 (introdotta dalla correzione MEDIO 2 del giro 3).
- **Prova:** la riga del piano (`PIANO-v4.md:36-37`, uguale in `HANDOFF.md` §2) è "a **startup** di chip (RISC-V, AI) che
  usano Verilator e non comprano emulatori". Il gruppo A applica solo gli ultimi due filtri. I dati del documento stesso
  (`dati/aziende-tutte.csv`, colonna `segmento`):
  - riga 260 `Western Digital;nuovo;USA;n;controllori di memoria, RISC-V;n` (azienda di memorie quotata, non startup);
  - riga 74 `Alibaba (T-Head);…;chip interno di big tech;s`;
  - riga 270 `Beijing Institute of Open Source Chip;…;RISC-V (XiangShan, istituto);n`;
  - riga 273 `Loongson Technology;…;CPU;n` (azienda quotata; CPU LoongArch, non RISC-V).
  Restano al massimo 3 (Fractile riga 4 `acceleratore datacenter;s`; Morphing Machines riga 202 `SoC many-core
  riconfigurabile;n`; Morse Micro riga 223 `IoT (Wi-Fi HaLow);n`), tutte fuori dalla Cina e 0 in Cina; leggendo stretto
  "(RISC-V, AI)", solo Fractile ha `ia = s`.
- **Effetto:** il numero sulla riga approvata del piano è 1-3 (0 in Cina), non 7 (4 fuori). La conclusione del documento
  ("con i soli test Verilator il mercato è troppo piccolo") non cambia: diventa più forte. Per questo MEDIO e non ALTO
  (stesso criterio dei giri 2 e 3: numero sbagliato, conclusione invariata).
- **Correzione proposta:** "Con la riga del piano (startup RISC-V o IA, Verilator, nessun emulatore) restano da 1 a 3
  aziende, tutte fuori dalla Cina: Fractile; Morphing Machines e Morse Micro se si conta ogni startup; Western Digital,
  T-Head, Loongson e BOSC sono nel gruppo A ma non sono startup." Meglio se contato da un programma (filtro sul campo
  `segmento`/`ia` più una colonna `startup` con fonte), come vuole `CLAUDE.md` per ogni conteggio.

### M2 — MEDIO — Il controllo slang dice "errori 0" anche sul file con `$c`, e taglia l'avviso che lo segnala

- **Dove:** `guscio-slang/prova.py` (stampa `errori len(err)` e solo i primi 300 caratteri delle diagnostiche);
  `guscio-slang/uscita.txt` riga 1; citato come controllo a 0 € in `MERCATO.md` riga 319-321 (§7 punto 1) e riga 336
  (§8), e in `LEGGIMI.md`.
- **Prova 1 (file del repo):** `uscita.txt` riga 1: `solo_verilator.sv errori 0 … warning: unknown system name '$c'
  [-Wunknown-sys-name]`. Il file con il costrutto proprio di Verilator ha 0 errori, come il file standard (riga 4:
  `standard.sv errori 0 … warning: … [-Wsign-conversion]`). Il "segnale" è solo un avviso, mescolato agli avvisi
  normali.
- **Prova 2 (controesempio):** file di 6 righe `/tmp/g4/slang2/misto.sv` con due chiamate DPI-C standard e una `$c`:
  ```
  $ /home/claude/venv-slang/bin/python -I guscio-slang/prova.py misto.sv
  misto.sv errori 0 misto.sv:3:33: warning: implicit conversion changes signedness ... [-Wsign-conversion]
  ...
  misto.sv:4:33: warning: implicit conversion changes signedness from 'logic signed[3
  ```
  Uscita 0, "errori 0", e l'avviso su `$c` (riga 5) **non compare**: è tagliato dai 300 caratteri. Con pyslang diretto:
  `totale diagnostiche 3 errori 0`, 1 "unknown system name". Un guscio generato (molte porte, molti avvisi di segno)
  passerebbe il controllo in silenzio.
- **Effetto:** la prima azione a 0 € della soluzione (§7 punto 1, §8) darebbe un "va" anche su un guscio con `$c`. La
  frase del documento ("slang segnala") è vera come avviso, ma lo strumento consegnato non lo fa vedere. MEDIO e non
  ALTO: il guscio non esiste ancora, la conclusione non cambia, la correzione è piccola.
- **Correzione proposta:** in `prova.py` contare le diagnostiche `unknown-sys-name` (e in generale trattarle come
  errori), stampare tutte le diagnostiche senza taglio, uscire con codice ≠ 0 se ce n'è almeno una; aggiungere
  `misto.sv` come caso che deve fallire; in `LEGGIMI.md` e §7 scrivere il criterio di passaggio ("nessun
  `-Wunknown-sys-name`", non "0 errori").

### B1 — BASSO — In breve 3: "Sui design grandi di GEM (OpenPiton8) … noi andremmo 1,9-3,4 volte lui" usa G di lr10 senza dirlo

- **Dove:** `MERCATO.md` righe 55-56 (anche N3, riga 293).
- **Prova:** in `uscita_costo.txt` 1,90 e 3,36 sono le righe `lr10 (coerente con S) 20.600;GEM OpenPiton8 12.046`. Ma
  GEM misura anche quanto scala OpenPiton8: Verilator 8 thread / 1 thread = 1078/315, 1080/316, 1004/306 → 3,42; 3,42;
  3,28 (media geometrica 3,37, da `dati/velocita-commerciale-verilator.csv`). Con quel G (unico misurato su quel
  design, a 8 thread) lo stesso modello di `costo.py` dà S_c 0,898 (banco 50%, viaggio 10 µs) e 0,908 (banco 20%) e
  prezzo massimo −18,53 / −18,24 $/h con w = 0,25: il cliente perde anche a prezzo 0. Comando (stessa formula di
  `s_c()` e `v_c()` di `costo.py`):
  ```
  $ python3 -I -c "import math; v=[(1078,315),(1080,316),(1004,306)]; g=math.exp(sum(math.log(a/b) for a,b in v)/3); T=1e6/9270
  sc=lambda G,q,s,rt,m=27800/9270:(T*G/q+s/(1-s)*T)/(T/m+s/(1-s)*T+rt)
  [print(s,rt,round(sc(g,12.046,s,rt),3),round(sc(g,12.046,s,rt)*2.856/32+(sc(g,12.046,s,rt)-1)*0.25*108.22-15.84,2)) for s,rt in [(0.5,10),(0.2,0)]]"
  0.5 10 0.898 -18.53
  0.2 0 0.908 -18.24
  ```
  (G 8 thread di OpenPiton8 = 3,373.) La riga del documento con G 2,30 e OpenPiton8
  (0,76-0,83) lo mostra in §6, ma il riassunto per Mirco dice "a cavallo del prezzo medio" senza la condizione.
- **Correzione proposta:** "se scala come lr10 (con gli 8 thread di GEM OpenPiton8 scala solo 3,4 volte, e allora S_c
  scende sotto 1)".

### B2 — BASSO — In breve 3: "a nostro favore solo se valgono due condizioni" è smentito dalla tabella di §6

- **Dove:** `MERCATO.md` riga 52-54 contro riga 245.
- **Prova:** riga 245: `| 2,30 (come GEM) | ESSENT e Snyder | 4,6-17,3 | 81-427 | 89-466 |`: la prima condizione (chip
  che scala come lr10) è falsa, la seconda (commerciale non molto più veloce di Verilator 1 thread) è vera, e il conto è
  a nostro favore. Quindi la prima condizione non è necessaria quando il commerciale è lento come in ESSENT/Snyder.
- **Correzione proposta:** "Con i numeri di GEM (le fonti più recenti) il conto è a nostro favore solo se…; con ESSENT e
  Snyder (commerciale più lento di Verilator) lo sarebbe anche su chip che scalano poco, ma quelle fonti non dicono i
  thread (§6)".

### Osservazioni che non sono rilievi (senza prova di errore)

- `prove.py`: `cl in 'PA'` sarebbe vero anche per una classe vuota; oggi nei tre file le classi sono solo P, A, F, N, X
  (contato), quindi nessun effetto.
- La regola HAPS/Protium è solo in `prove.py`; `gruppi.awk` legge `prove.csv` già fatto, quindi il secondo modo non la
  ricontrolla. Va bene (il secondo modo è sui conteggi), ma non è indipendente su quella regola.

## Cosa NON è nell'ambito

Nessuna aggiunta proposta (HOLD SCOPE). Nessun rinvio a `TODOS.md` (nessun `TODOS.md` nel repo; i rilievi vanno
all'autore). Prova UVM non rifatta (rifatta due volte nei giri 2 e 3).

## Cosa esiste già

Formula V di `PREZZI.md`, modello del banco di `STIMA.md`/`velocita.py`, `parendi_tab3.csv`, censimento del 17/12,
Piano B (`PIANO-v4.md:498`): tutti riusati dal documento.

## Delta rispetto allo stato ideale

Mancano G e q1 misurati su design veri e la prova del guscio in un simulatore a pagamento (già in §8). Questo giro
aggiunge: conto corretto sulla riga del piano (M1) e un controllo slang che fallisca davvero (M2).

## Compiti (da rilievi)

- [ ] **T1 (P2, umano ~30 min / CC ~5 min)** — MERCATO.md riga 14 — riscrivere il conto sulla riga del piano (1-3, 0 in
  Cina), meglio con un filtro in un programma.
  - Da: M1. Verifica: elenco delle aziende con `segmento`/`ia` e fonte "startup".
- [ ] **T2 (P2, umano ~1 h / CC ~10 min)** — `guscio-slang/prova.py` — criterio di passaggio su `-Wunknown-sys-name`,
  nessun taglio, uscita ≠ 0; caso `misto.sv`; LEGGIMI e §7 aggiornati.
  - Da: M2. Verifica: `prova.py misto.sv` esce ≠ 0 e stampa la riga 5.
- [ ] **T3 (P3, ~10 min / ~2 min)** — In breve 3 — condizione su G per OpenPiton8 (B1) e "solo se" con le fonti (B2).

## Riepilogo

```
  +====================================================================+
  |            MEGA PLAN REVIEW — COMPLETION SUMMARY                   |
  +====================================================================+
  | Mode selected        | HOLD SCOPE                                  |
  | System Audit         | file non tracciati; NO_REVIEWS; 13 comandi rifatti: identici |
  | Step 0               | HOLD; nessuna decisione nuova               |
  | Section 1  (Arch)    | 1 issue (B1)                                |
  | Section 2  (Errors)  | 4 capacità mappate, 2 GAPS (M1, M2)         |
  | Section 3  (Security)| 0 issues, 0 High                            |
  | Section 4  (Data/UX) | 3 casi limite mappati, 1 non gestito (M2)   |
  | Section 5  (Quality) | 1 issue (M2)                                |
  | Section 6  (Tests)   | Diagram produced, 1 gap (M2)                |
  | Section 7  (Perf)    | 0 issues                                    |
  | Section 8  (Observ)  | 1 gap (M2)                                  |
  | Section 9  (Deploy)  | 0 risks                                     |
  | Section 10 (Future)  | Reversibility: 5/5, debt items: 1 (§10-§11) |
  | Section 11 (Design)  | SKIPPED (no UI scope)                       |
  +--------------------------------------------------------------------+
  | NOT in scope         | written (0 items)                           |
  | What already exists  | written                                     |
  | Dream state delta    | written                                     |
  | Error/rescue registry| 4 rows, 2 GAPS                              |
  | Failure modes        | 3 total, 1 CRITICAL GAP (scala skill; MEDIO in CLAUDE.md) |
  | TODOS.md updates     | 0 items proposed                            |
  | Scope proposals      | 0 proposed, 0 accepted                      |
  | CEO plan             | skipped by mode                             |
  | Outside voice        | assegnato a un'altra istanza (non qui)      |
  | Lake Score           | N/A                                         |
  | Diagrams produced    | 3 (architettura, stato ideale, errori)      |
  | Stale diagrams found | 0                                           |
  | Unresolved decisions | 0                                           |
  | Reality rows         | 7/7 rows, 2 unverified                      |
  +====================================================================+
```

Nella scala di `CLAUDE.md`: **0 CRITICO, 0 ALTO, 2 MEDIO (M1, M2), 2 BASSO (B1, B2).** Correzioni del giro 3:
giuste nei conti (licenza nel Piano B, q1 OpenPiton8, motore di fase 2, regola HAPS/Protium, testi di In breve 3, §6,
N3, §7 punto 1); due correzioni hanno portato errori nuovi (M1 dallo scostamento dichiarato, M2 dal controllo slang).

## Esito

**PULITO** (zero CRITICO e zero ALTO provati). M1, M2, B1 e B2 vanno corretti o scritti con il motivo, e le correzioni
ripassano da un revisore nuovo. Registro di gstack (`gstack-review-log`) non scritto da questa istanza (deciso da
Claude, da rivedere: il compito chiede di scrivere solo questo file); campi non salvati:
`{"skill":"plan-ceo-review","status":"issues_open","unresolved":0,"critical_gaps":1,"mode":"HOLD_SCOPE",
"scope_proposed":0,"scope_accepted":0,"scope_deferred":0,"commit":"b249430"}` (nella scala della skill il
"CRITICAL GAP" M2 è MEDIO in quella di `CLAUDE.md`).

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 4 (giri 1-4; non registrati nel registro di gstack) | ISSUES OPEN (non registrato) | mode: HOLD_SCOPE, 1 critical gap (scala skill); giro 4: 0 CRITICO, 0 ALTO, 2 MEDIO, 2 BASSO |
| Outside Review | istanza Claude separata (Codex non installato) | Independent 2nd opinion | — | non in questa istanza | no completed external review in questa istanza |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 0 | — | — |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | — | — |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | — | — |

- **OUTSIDE COVERAGE:** revisore esterno assegnato a un'altra istanza di Claude; in questa istanza nessuna revisione
  esterna completata.
- **VERDICT:** per `CLAUDE.md` PULITO (0 CRITICO, 0 ALTO); per la skill ISSUES OPEN (M2 silenzioso); eng review required
  (per la skill; per `CLAUDE.md` il secondo controllo è la skill `review` e il revisore esterno).

NO UNRESOLVED DECISIONS
