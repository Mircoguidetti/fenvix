# N5: review del codice e dei risultati, giro 8 (skill gstack `review`, full review, `--all-specialists`)

Data: 19/12/2026. Revisore: istanza di Claude separata. Solo rapporto: nel repo ho scritto solo questo file;
niente pull, commit o push. Tutto il mio lavoro sta in `/tmp/g11r8` (TMPDIR lì).

## Skill usata e file letti

- Skill: gstack `review` (commit c2a5f2a, in `/tmp/gstack/review/`, non installata in `~/.claude`), fatta a mano.
  Letti: `SKILL.md`, `sections/preamble.md`, `sections/plan-completion.md`, `sections/full-workflow.md`,
  `sections/review-army.md`, `sections/edge-case-audit.md`, `sections/shared-code-reuse.md`, `checklist.md`,
  `references/blocker-gate.md`, `references/secondary-flows.md`, `references/specialist-dispatch.md`, tutti gli
  specialisti di `specialists/` (api-contract, cross-cutting, data-migration, maintainability, performance,
  reliability, security, simplification, state-machines, targeted, testing, testing-reliability); per il passo 4.7
  anche `qa/sections/exploratory.md`, `scope.md`, `system-functional.md`.
- Passi fatti a mano perché i programmi `~/.claude/skills/gstack/bin/*` non ci sono: `gstack-skill-start`
  (preambolo in modo ridotto), `gstack-review-log` (il registro è questo file), `gstack-gate-diff` (scansione dei
  gate letta a mano nel commit `28663af3`), `gstack-review-precision` (selezione degli specialisti e controllo di
  precisione: ogni riga citata riaperta sul disco), `gstack-specialist-stats` e `gstack-learnings-*` (nessun
  archivio), `gstack-codex-probe` / `gstack-outside-voice` (Codex non installato: `CODEX_MODE: not_installed`; il
  revisore esterno lo lancia chi mi ha chiamato), `gstack-next-version`, `gstack-banned-terms`,
  `gstack-approval-classes` (non pertinenti: nessuna versione, elenco di termini o classi nel repo). Non ho lo
  strumento per lanciare sotto-agenti: **gli specialisti li ho fatti io, uno per uno** (tabella in fondo).
- Punti di approvazione della skill (piano al passo 1.5, Fix-First al passo 5, domande sui gate): ho scelto la
  raccomandazione, **deciso da Claude, da rivedere**. Modalità solo rapporto: nessuna correzione applicata.
- Contesto letto: `CLAUDE.md`; `docs/rtl-fpga/n5-clock/PROGETTO-n5.md` (parti sui giri); `docs/rtl-fpga/contratti/FNX-IR-v2.md`
  (intero); `docs/rtl-fpga/n5-clock/RISULTATI-n5.md` (testa, §5, §8, §9); i rapporti del giro 7
  `gstack/37-review-codice-giro7.md` e `gstack/38-revisore-esterno-codice-giro7.md` (nessun altro file di `gstack/`).
  Codice: diff intero del commit di correzione `28663af3` (`converti.py`, `test_converti2.py`, `casi_q5.py`,
  `misura_q5_giro3.sh`, `mx.v`, `me.v`, contratto, PROGETTO, RISULTATI), `fuzz/fuzz_n5.py`, `fuzz/analisi.py`,
  `fuzz/risultato_fuzz.txt` per intero; `converti.py` righe 100-500 (Q2d-Q5 per intero) e 825-850; `converti2.py`
  per intero; `prova2.py` e `banco2.py` per intero; `prova_q.py`, `banco_q.cpp`.
  `n4-memoria`, `luce-giro4`, `vivado-licenza` e `mercato/` ignorati.

## Bersaglio

`git diff db4cba6b HEAD -- lab/rtl-fpga/n5-clock lab/rtl-fpga/fase1 docs/rtl-fpga/n5-clock
docs/rtl-fpga/contratti/FNX-IR-v2.md` (HEAD `e015fe7a`, ramo `claude/agenti`; l'ultimo commit di N5 è `28663af3`,
il merge `e015fe7a` non tocca questi percorsi): 92 file, +10.169 / -29 righe. PR type: application.

Scope Check: CLEAN. Intent: correggere l'alto del revisore esterno del giro 7 (`<=` e `=` sulla stessa variabile) e
il basso della review del giro 7 (forma `always @*` del generatore), e aggiungere la prova a caso chiesta da Mirco.
Delivered: fermata nuova in `bloccanti_letti_da_altri_blocchi`, 2 controesempi, 1 caso in `test_converti2`, 2 righe
del generatore `casi_q5.py`, tabelle rifatte, `fuzz/` con programma, analisi e risultati, testi. Diff read: commit
`28663af3` per intero; resto del diff letto nelle parti toccate dalle domande. Cambi di comportamento non scritti:
nessuno (la fermata nuova è scritta nel contratto §4 e in RISULTATI §5).

## Prove rifatte (`source /home/claude/strumenti/ambiente.sh`, Verilator 5.054)

| Programma | Mia corsa | Uguale al file salvato? |
|---|---|---|
| `fnxir2/test_converti2.py` | 35 su 35 come atteso | identico (`diff` vuoto) |
| `controesempi/misura_q5_giro3.sh` | 15 su 15 fermati con "(Q5)", `mx.v` e `me.v` con "circt-verilog perde il `<=`" | identico a `risultato_q5_giro3.txt` (tolte le posizioni `(e,…)`) |
| `q5/casi_q5.py 300 1 2` (oggi) | accettato_uguale 19, fermato_q5 281 | identico a `risultato_casi_q5.txt` |
| `q5/casi_q5.py 300 1 2` con `converti.py` di `9c59ec4f` (giro 7) | DIVERSI 3, uguali 20, fermati 277 | stessi numeri di `risultato_casi_q5_giro7.txt` |
| PicoRV32 con `converti.py` di oggi | sha256 `72a19ad2…cbeb`, 3,0 s | uguale a T8 |
| `fuzz/fuzz_n5.py 300 77 3` (**seme nuovo**, cartella mia) | accettato_uguale 50, fermato 250, **0 DIVERSI**, 0 errori | — (seme non nel repo) |
| `fuzz/analisi.py 77` sui miei 300 | fra gli accettati: `++`/`--` su 2-4 bit 4, `+=` 8, `always @*` 23, discesa 16, reset alto 8 e basso 9, due clock 16 | — |
| il mio driver `scelti.py` con `FNX_CONVERTI=` il `converti.py` di `9c59ec4f`, 20 casi del seme 77 fermati oggi da "perde il `<=`" | casi 9 e 28 **accettati e DIVERSI** (registro `l0_0` diverso al tick attivo 5 e 1, modi v2 e v0); gli altri 18 fermati da altre regole | — |
| `/tmp/g11r8/mf/mio_fuzz.py` (prova a caso **mia, grammatica diversa**: memorie, `case`, `?:`, `<<=`, `\|=`, `&=`, più `<=` sullo stesso registro, variabili di stato scritte solo con `=`, larghezze 1-8, due clock, discesa, reset alto e basso; stesso confronto `prova2.prepara`/`prova2.corsa`, modi v2 e v0, **2 semi del banco**, 200 tick attivi) | vedi la riga "prova a caso mia" sotto | — |

Prova a caso mia (seme 8, 400 casi lanciati, corsa fermata da me dopo 134 casi per il tempo): **111 accettati e
uguali a Verilator, 22 fermati, 1 accettato e DIVERSO** (caso 110, vedi sotto: è il limite già scritto nel
contratto §4, non un rilievo). Fra i 111 accettati e uguali: `++`/`--` 31, `+=`/`-=`/`|=`/`&=`/`^=`/`<<=` 52,
variabili di stato scritte con `=` 59, temporanee 41, `case` 55, più `<=` sullo stesso registro 73, memoria 16,
reset alto 43 e basso 44, discesa 53, due clock 55, `always @*` 43, registri senza valore iniziale 66.

Caso 110 (`/tmp/g11r8/mf/g8/casi/c110_accettato_DIVERSO.v`, `clka=4`, `clkb=4@1`): `reg [3:0] r2;` senza valore
iniziale, `always @(negedge clka or negedge rst_n) if (!rst_n) begin ... r2 <= 4'd13; end else begin ... r2 <= r2;
end`. Differenza al tick attivo 0, modi v2 e v0, semi 1 e 2: uscita `o0` interprete 0x3, Verilator 0xe (il modello
dà a r2 la costante 13 già prima del primo reset, Verilator copia 0 dà 0, cioè X). Con `reg [3:0] r2 = 4'd7;` lo
stesso modulo dà 0 differenze in 200 tick attivi nei modi v2 e v0 (`/tmp/g11r8/v2/c110i.v`). È il "Limite non
fermato" del contratto §4 (registro senza valore iniziale, con reset asincrono, che dopo il reset tiene sempre lo
stesso valore) e di RISULTATI "NON verificato": per le regole del giro non è un rilievo. Lo scrivo perché tocca la
condizione di Mirco (vedi la nota "Condizione di Mirco" sotto).

## La prova a caso fa quello che dice RISULTATI §9?

Sì. Controllato nel codice e con le corse:
- genera moduli con i costrutti dei giri 5-7 mescolati, due clock (6 calendari, anche in discesa) e reset alto e
  basso (`fuzz_n5.py:39-177`); ogni modulo passa da `prova2.prepara` (converti2 con tutti i controlli della v0, perché
  `prepara` chiama `C.mlir_da_verilog`, che chiama `valori_iniziali_non_supportati` e quindi Q5) e poi da
  `prova2.corsa` nei modi v2 e v0 contro la copia 0 di Verilator, a ogni tick attivo (uscite prima dei fronti,
  registri dopo, `banco2.confronta2`), 200 tick attivi, seme del banco 1, reset che cambiano con probabilità 0,05;
- "fermato" è solo un errore del convertitore (`ErroreConversione`, `ErroreFnx2`, `ErroreCalendario`); ogni altra
  eccezione è "errore" e si conta; nel mio seme 77 nessuna fermata viene da uno strumento che fallisce (196 Q5, 25
  `llhd.process`, 15 J2, 14 clock usato come dato);
- vede i buchi: con il convertitore del giro 7 trova casi accettati e sbagliati anche su un seme nuovo (77: casi 9 e
  28), e il convertitore di oggi li ferma con "circt-verilog perde il `<=`";
- i conteggi della tabella di §9 tornano con `risultato_fuzz.txt` (533 accettati = 267 + 266; 48, 86, 245, 177, 78,
  67, 165 = somme delle due colonne).
- Precisazione (non rilievo): "confronto stretto di tutti i registri" vale per i registri del `.fnx2`; un registro
  che c'è solo in Verilator (per esempio una variabile temporanea diventata logica) non si confronta
  (`banco2.py:200`, `mappa.solo_verilator`), ma le uscite sì: un errore che non arriva né a un registro del modello
  né a un'uscita non si vede, e non cambia il comportamento visibile.

## Esito

**Pulito.** Rilievi provati: **0 CRITICI, 0 ALTI, 0 MEDI, 1 BASSO.** Nessuna differenza silenziosa trovata: 300
casi nuovi di `fuzz_n5.py` (seme 77) e 133 casi della mia prova a caso con un'altra grammatica (il 134° è il limite
scritto nel contratto §4), più 29 forme scritte a mano.

## Rilievi del giro 7: sono corretti?

| Rilievo | Stato | Prova (rifatta da me) |
|---|---|---|
| 38-1 ALTO `<=` e poi `=` sulla stessa variabile nello stesso blocco con fronte | **corretto** | `mx.v`, `me.v` fermati (`misura_q5_giro3.sh`); `d2.v` del revisore esterno a due clock: `converti2.py verilog --top d2 d2.v --clock clka=2 --clock clkb=6@1` → "variabile r scritta con `<=` e anche con `=` nello stesso blocco con fronte … (Q5)". Forme vicine mie, tutte fermate: `=` prima del `<=` sotto `if` (p4), `<=` più task `inout` (p5), `{s, r} = …` (p3), `q.r = q.r + 1` (p2), `q.r <= …; r = r + 1` (h1). Forma giusta accettata: due `<=` sullo stesso registro con una locale `u` del blocco (h2): 0/0/0 differenze |
| 37-1 BASSO forma `always @*` del generatore che non poteva fallire | **corretto** | `casi_q5.py:106` ora `uw <= wc[0]`; con il convertitore del giro 7 i 300 casi danno 3 DIVERSI (rifatto), riga "giro 6" ora 5; RISULTATI §5 e riga 22 aggiornati |

## Rilievi nuovi

### 1. BASSO — la riga "43 su 43 fermati dal convertitore di oggi" non viene da un programma salvato

- File: `lab/rtl-fpga/n5-clock/fuzz/risultato_fuzz.txt:39`:
  ```
  casi DIVERSI con 9c59ec4f fermati dal convertitore di oggi: 43 su 43, tutti con "circt-verilog perde il `<=`" (<= e = sulla stessa variabile)
  ```
  ripresa in RISULTATI §9 ("tutti e 43 ora si fermano").
- Prova: `grep -rn "43 su 43\|fermati dal convertitore di oggi" lab/rtl-fpga/n5-clock docs/rtl-fpga/n5-clock` trova
  solo questa riga; `fuzz_n5.py` scrive `esiti.jsonl` e `diversi/` in una cartella data da chi lo lancia e il repo
  non ne ha nessuna (`ls lab/rtl-fpga/n5-clock/fuzz/`: `analisi.py`, `fuzz_n5.py`, `risultato_fuzz.txt`);
  `analisi.py` conta i costrutti per esito ma non incrocia due corse. Quindi il confronto fra la corsa con
  `9c59ec4f` e quella di oggi non si può rifare dal repo senza rifare le due corse (circa un'ora) e un incrocio a mano.
  CLAUDE.md: "Ogni calcolo: … fatto da un programma salvato con i dati".
- Perché solo BASSO: il contenuto sembra vero. Sul seme 77 i 2 casi che il convertitore del giro 7 sbaglia (9 e 28)
  sono fermati oggi proprio con "circt-verilog perde il `<=`"; e i conteggi della tabella si rifanno con il programma.
- Correzione proposta: un'opzione di `analisi.py` (o un programma piccolo) che legge i due `esiti.jsonl` e scrive la
  riga; salvare accanto i due `esiti.jsonl` del seme 1 (sono testo, poche centinaia di KB) o almeno l'elenco dei 43
  casi.

## Note (non rilievi)

- **Condizione di Mirco ("0 differenze silenziose").** È vera per la grammatica di `fuzz_n5.py` (4000 casi del
  repo più i miei 300 del seme 77) e per le forme dei giri 5-7. Ma `fuzz_n5.py` dà sempre un valore iniziale a ogni
  registro e variabile locale (`fuzz_n5.py:49` e `:110`; le temporanee `t` no, ma sono scritte con `=` e non hanno reset), quindi non può mai incontrare il limite del contratto §4: la mia prova a caso,
  che lascia senza valore iniziale circa un registro su cinque, lo ha incontrato 1 volta su 134 (caso 110 sopra),
  accettato in silenzio. Proposta (decide Mirco): scriverlo nel "Limite" di RISULTATI §9 ("la grammatica dà sempre un
  valore iniziale; il limite del contratto §4 resta e dà differenze silenziose dipendenti da X"), oppure fermare la
  forma nel convertitore (registro con reset asincrono, senza valore iniziale, il cui `next` è il registro stesso).
- `fuzz_n5.py:118`: `k = r.random()` non è mai letto (consuma un numero a caso: toglierlo cambia i casi; lasciarlo
  com'è va bene).
- `analisi.py:19`: la regola "x = x + 1 (con =)" conta anche `kg = kg + 2'd1` dentro la definizione di `fk`, che c'è
  in ogni caso con l'ingrediente "func" anche se `fk` non è chiamata; quei casi sono tutti fermati, quindi la colonna
  degli accettati (la sola citata in RISULTATI) non cambia.
- Forme che ho provato e che si fermano (nessun buco): `<=`/`=` con ritardo (`r <= #1 …`, `#1 r <= …`, `r = #1 …`:
  J2 o Q5; `repeat(1) @` rifiutato da Verilator); `always @(clk) if (clk)` usato come registro con `=` letto da un
  altro blocco, con `<=` e `=`, con `k++` di 1 bit (J2 o Q5); assegnamento dentro una condizione `if ((k = …) != 0)`,
  `j = (k = …)`, `a ? k++ : k--` (Q5 EXPRSTMT); reset alto con `negedge rst` nella lista (S8c-bis).
- Forme che ho provato e che passano giuste: `initial r = 1` più `<=` in un blocco con fronte (0/0/0);
  `|=`, `&=`, `^=`, `<<=`, `>>=`, `+=`, `-=` su 1 bit (`reg`, `bit`, `logic`, `always_ff`) e su un bit di un
  vettore (0/0/0); variabile di stato di 2 bit scritta con `=` (`k = 1` nel ramo di reset, `k += x` o `k++` nel
  ramo else) in un blocco con reset asincrono alto (salita di clka) e basso (discesa di clka), a due clock:
  `prova2.py --semi 1,2 --tick 300`, 0 differenze nei modi v2 e v0.
- Il messaggio di ogni fermata Q5 finisce ancora con il testo fisso su Q2g e H6-bis (nota già dei giri 6-7).
- Gate integrity (a mano, commit `28663af3`): nessun test tolto o ammorbidito. Aggiunti 1 caso in
  `test_converti2.py` (35), 2 controesempi in `misura_q5_giro3.sh`, 1 forma nel generatore `casi_q5.py`; la forma
  `always @*` è più stretta di prima (`wc[0]` invece di `wc[0] ^ wc[1]`); le tabelle `risultato_casi_q5_*.txt` sono
  rifatte tutte con il generatore nuovo (inventario, con il loro programma). Prova nuova (`fuzz/`) con i risultati
  nello stesso commit: la soglia ("0 differenze silenziose") l'ha fissata Mirco prima, scritta in PROGETTO giro 7;
  non è un `prereg-with-results`.
- Plan completion (passo 1.5): piano = PROGETTO-n5.md (riga del giro 7) + rilievi del giro 7 + richiesta di Mirco;
  3 su 3 fatti. Scope Check: CLEAN.
- Shared-code (passo 5.0): nessuna proposta (`fuzz_n5.un_caso` e `casi_q5` usano banchi diversi, a più clock e a un
  clock: non è lo stesso contratto).
- Costo della fermata nuova: PicoRV32 si converte in 3,0 s con lo stesso sha256.

## Specialisti (fatti uno per uno da me, `--all-specialists`)

| Specialista | Esito |
|---|---|
| testing | rilievo 1 (riga senza programma); il caso nuovo di `test_converti2` e `mx.v`/`me.v` fermano il buco (con il convertitore del giro 7 `mx.v`/`me.v` sono accettati e sbagliati, `risultato_q5_giro7_prima.txt`; la prova a caso col convertitore del giro 7 trova casi DIVERSI anche al seme 77) |
| maintainability (consultivo) | NO FINDINGS (variabile non letta a `fuzz_n5.py:118`: nota) |
| security | NO FINDINGS (`subprocess` con liste, cartelle temporanee, nessun segreto) |
| performance | NO FINDINGS (la visita in più dei nodi `ASSIGNDLY`: PicoRV32 3,0 s come prima) |
| data-migration | NO FINDINGS (non pertinente) |
| api-contract | NO FINDINGS (la fermata nuova è nel contratto §4 con le stesse parole del codice) |
| design | non pertinente (nessuna interfaccia grafica) |
| simplification (consultivo) | NO FINDINGS |
| state-machines | NO FINDINGS (nessuna macchina a stati di proposte o approvazioni) |
| reliability / cross-cutting | NO FINDINGS oltre al rilievo 1 (cercati fratelli del buco del giro 7 e forme dei giri 5-7 a più clock: 29 forme a mano e due prove a caso, nessuna differenza senza fermata fuori dal limite già scritto nel contratto §4) |
| targeted | NO FINDINGS (nessuna spesa, segreto o accesso) |

Edge-case audit (inline, a mano, come "defensive-security and chaos engineer"): cercate strade per cui una scrittura
si perde o cambia ordine senza fermata: `<=`/`=` con nomi gerarchici, concatenazioni, task `inout`, `if`/`case`,
ritardi; blocchi `@(clk)` di livello usati come registri; assegnamenti dentro condizioni e `?:`; operatori composti su
1 bit; variabili di stato con `=` in blocchi con reset asincrono alto e basso a due clock; più `<=` sullo stesso
registro; memoria scritta da un blocco con un indice da un registro. Tutte fermate o con 0 differenze. Outside voice
(Codex): non installato, copertura esterna assente in questo giro (il revisore esterno lo lancia chi mi ha chiamato).

Pre-Landing Review: 1 issue (0 critici, 0 alti, 0 medi, 1 basso). Gate edits: none detected (letti a mano tutti i
pezzi di test e risultati del commit `28663af3`; nessun allentamento).

File delle mie prove (non nel repo): `/tmp/g11r8/q/` (`corri.sh`, chip `p*.v`, `b*.v`, `t*.v`, `e*.v`, `w*.v`, `h*.v`,
uscite in `out_*`), `/tmp/g11r8/v2/` (`d2.v`, `ar*.v`, `rs*.v`), `/tmp/g11r8/fz77/` (prova a caso del repo, seme 77),
`/tmp/g11r8/vecchio/` (convertitore del giro 7 e `scelti.py`, uscita `scelti77.txt`), `/tmp/g11r8/mf/` (`mio_fuzz.py`,
esiti in `g8/esiti.jsonl`, casi accettati in `g8/casi/`).
