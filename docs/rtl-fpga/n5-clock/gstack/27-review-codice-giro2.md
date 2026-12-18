# N5 — review del codice e dei risultati, giro 2 (skill gstack `review`, full review, `--all-specialists`)

Data: 18/12/2026. Revisore: istanza di Claude separata, solo rapporto (nessun file del repo cambiato tranne questo;
niente pull, commit o push).

## Skill usata e file letti

- Skill: gstack `review` (commit c2a5f2a, in `/tmp/gstack/review/`, non installata in `~/.claude`), eseguita a mano.
  Letti: `SKILL.md`, `sections/preamble.md`, `sections/plan-completion.md`, `sections/full-workflow.md`,
  `sections/review-army.md`, `sections/edge-case-audit.md`, `sections/shared-code-reuse.md`, `checklist.md`,
  `references/blocker-gate.md`, `references/secondary-flows.md`, `references/specialist-dispatch.md`, tutti gli
  specialisti in `specialists/` (api-contract, cross-cutting, data-migration, maintainability, performance,
  reliability, security, simplification, state-machines, targeted, testing, testing-reliability).
- Passi della skill fatti a mano, e perché: i programmi `~/.claude/skills/gstack/bin/*` non ci sono
  (`gstack-skill-start`, `gstack-review-log`, `gstack-gate-diff`, `gstack-review-precision`, `gstack-codex-probe`,
  `gstack-outside-voice`): scansione dei "gate", controllo delle righe citate e deduplica fatti a mano. Non ho lo
  strumento per lanciare sotto-agenti: **gli specialisti li ho fatti io, uno per uno** (tabella in fondo). Codex non
  è installato: outside voice del passo 4.8 = `CODEX_MODE: not_installed` (il revisore esterno lo lancia chi mi ha
  chiamato).
- Approvazioni della skill (piano al passo 1.5, Fix-First al passo 5, domande sui gate): non chieste; scelta la
  raccomandazione, "deciso da Claude, da rivedere". Modalità solo rapporto: nessuna correzione applicata.
- Contesto letto: `CLAUDE.md`, `docs/rtl-fpga/n5-clock/PROGETTO-n5.md` (D1-D12, "Scelte prese scrivendo il codice"),
  `docs/rtl-fpga/contratti/FNX-IR-v2.md`, `docs/rtl-fpga/n5-clock/RISULTATI-n5.md`, i rapporti del giro 1
  `gstack/25-review-codice.md` e `gstack/26-revisore-esterno-codice.md` (nessun altro file di `gstack/`); codice
  della fase 1: `fase1/fnxir/converti.py` (Q5: `_conta_riferimenti`, `bloccanti_letti_da_altri_blocchi`, albero di
  Verilator). `n4-memoria` ignorato.

## Bersaglio

`git diff db4cba6b HEAD -- lab/rtl-fpga/n5-clock lab/rtl-fpga/fase1 docs/rtl-fpga/n5-clock/PROGETTO-n5.md
docs/rtl-fpga/n5-clock/RISULTATI-n5.md docs/rtl-fpga/contratti/FNX-IR-v2.md` (HEAD b2494300, ramo `claude/agenti`):
43 file, +4.142 / -25 righe. Attenzione particolare all'ultimo commit `b2494300` (correzioni del giro 1): letto per
intero (`converti.py` PIN, `converti2.py` memoria e `llhd`, `guscio.py` passi 5-6 e clock, `misura_t10.py`,
`test_converti2.py`, `test_guasti.py`, `casi_q5.py`, `po2.v`, `misura_q5.sh`, testi). PR type: application.

## Cosa ho rifatto (cartella `/tmp/g11r2`, `source /home/claude/strumenti/ambiente.sh`, Verilator 5.054)

| Programma | Mia corsa | Uguale al file salvato? |
|---|---|---|
| `fnxir2/test_fnx2.py` | 0 falliti | identico |
| `fnxir2/test_converti2.py` | 24 su 24 | identico |
| `fnxir2/test_guasti.py` | 36 su 36 | identico |
| `fnxir2/test_forme.py` | 224 corse, 0 fermate | identico |
| `fnxir2/test_cella.py` (scarica da github) | 9 su 9 | identico (cambia solo il percorso di `/tmp`) |
| `fnxir2/test_t6.py` (scarica da github) | 108 corse, 0 fermate | identico |
| `fnxir2/misura_t7.py` | tabella | identico |
| `prova2.py` 2×PicoRV32, comando di RISULTATI §2 | 6 corse, 0 differenze | identico |
| `guscio/misura_t10.py` | 15 forme SV + 5 C++ | identico |
| `q5/casi_q5.py 300 1` (oggi) | uguali 50, fermati Q5 250 | identico |
| idem con `converti.py` di 2f2a04f4 (D7 del giro 1) | DIVERSI 2, uguali 64, fermati 234 | identico (stessi 2 casi) |
| idem con `converti.py` di 88e5282e (prima di D7) | DIVERSI 11, uguali 145, fermati 144 | identico (stessi 11 casi) |
| `prova-divisore/controesempi/misura_q5.sh` | 12 su 12 fermati (Q5) | identico |
| PicoRV32 con `converti.py` di oggi | sha256 `72a19ad2…cbeb` | uguale a T8 |
| test della fase 1 `test_istanze`, `test_errori`, `test_lettore`, `test_banco` | tutto passato / 77 su 77 / 24 su 24 / 16 su 16 | uguali a T8 (ultima sezione) |

Prove mie in più (programmi in `/tmp/g11r2`, non nel repo):
- Q5 con 6 forme nuove di sotto-modulo, tutte **fermate con "(Q5)"**: collegamento per posizione (`ch u(clk, r1, r2)`),
  `.*`, array di istanze `ch u[1:0]`, `generate for`, modulo con parametro (`#(.W(1))`), registro del sotto-modulo
  letto dal padre con nome gerarchico (`u.yr`).
- Limite del calendario: chip con `--clock clk=2 --clock clk2=131070` (65.535 tick attivi, contatore 16 bit) con
  `prova2.py --tick 131500` (due giri completi del contatore): **0 differenze** nei modi v2 e v0.
- Memoria in un sotto-modulo istanziato due volte su clock diversi: accettata (nomi `u1/m`, `u2/m`), nessuna
  fermata sbagliata dal controllo nuovo di `converti2`.
- Guscio: 4 forme di banco nuove con il metodo di `misura_t10.py` (rilievo 1 sotto).

## Esito

**Non pulito.** Rilievi provati: **0 CRITICI, 1 ALTO, 0 MEDI, 2 BASSI.**

Risposte brevi:
1. Il codice fa quello che dicono progetto, contratto e risultati? Sì per convertitore v2, abbassa, Interprete2,
   calendario, banco e Q5: ogni prova si rifà uguale. No in un punto del guscio: una forma che il contratto v2 §5
   dice fermata passa (rilievo 1).
2. Errori che danno un risultato sbagliato in silenzio: il rilievo 1 (guscio). Nella correzione Q5 non ne ho trovati
   (12 controesempi + 6 forme mie + 300 casi). Fermate con messaggio sbagliato: rilievo 2.
3. I numeri di RISULTATI-n5.md si rifanno dai programmi salvati: sì, tutti quelli che ho rifatto sono identici; un
   conteggio nel testo è sbagliato (rilievo 3).
4. Le prove vedono davvero un errore: sì per i guasti del repo (36/36) e per la Q5 (con il convertitore del giro 1
   `casi_q5.py` esce con 2 DIVERSI e uscita 1). Le forme del guscio di `misura_t10.py` non coprono il caso del
   rilievo 1.
5. Le correzioni del giro 1: giuste e senza danni altrove (PicoRV32 identico, test della fase 1 uguali, tutte le
   misure identiche), tranne la fermata del guscio, corretta solo in parte (rilievo 1).

## Rilievi del giro 1: sono corretti?

| Rilievo | Stato | Prova (rifatta da me) |
|---|---|---|
| 25-1 / 26-1 ALTO Q5, porta di uscita di un sotto-modulo | **corretto** | `po2.v` r2/r1 fermati (`misura_q5.sh`); `casi_q5.py` 0 DIVERSI (prima 2, stessi casi del file `_d7_giro1`); 6 forme mie di sotto-modulo fermate; PicoRV32 sha256 uguale; test fase 1 uguali |
| 25-2 ALTO guscio, reset a 1 prima del tick 0 | **corretto in parte** | (l) reset attivo alto a 1 dalla dichiarazione: fermato; (m) clock a 1: fermato; ma un reset attivo basso dichiarato a 1 che **scende** prima del tick 0 passa e il modello sbaglia: rilievo 1 nuovo |
| 25-3 BASSO guasto su `tre.v` registro `e` | corretto | `test_guasti.py` 36/36, guasto visto in 3 semi |
| 25-4 BASSO fermate "MISURATO" senza test | corretto | `clock_mux` (FIRRTL), 65.535 / 65.537 tick attivi nel test, 24/24; ma il conteggio scritto nel testo è sbagliato (rilievo 3) |
| 25-5 BASSO conteggi | corretto | 17 guasti + 19 corse giuste; 15 SV + 5 C++; 2:5 in T7 (file rifatti identici) |
| 26-2 BASSO messaggio "porta non usata" con `llhd.process` | corretto | caso nel test, messaggio nuovo |
| 26-3 BASSO memoria scritta da due clock, messaggio | corretto per due clock, ma il messaggio nuovo esce anche con un clock solo (rilievo 2) | vedi rilievo 2 |
| 26-4 BASSO numeri del guscio | corretto | §6: 15 SV (9 provate, 6 fermate), 5 C++ |
| 26-5 BASSO D8, `Rp` in Interprete2 | corretto | scostamento scritto in PROGETTO, "Scelte prese" |

## Rilievi nuovi

### 1. ALTO — Guscio: un reset attivo basso dichiarato a 1 che scende prima del tick 0 non ferma il guscio, e il modello sbaglia al tick 0

- File: `lab/rtl-fpga/n5-clock/guscio/guscio.py:195-200` (passo 5):
  ```
  for p in resets:
      v = 0
      for riga in righe:
          if riga[0] == "R" and riga[2] == p and riga[1] < t_zero and riga[3] != v:
  ```
  Il passo 5 suppone che ogni reset valga 0 prima della prima riga `R`. Se il banco dichiara `rst_n = 1` e lo mette
  a 0 prima del tick 0, la riga registrata è `R 5 rst_n 0`: `riga[3] != v` è falso (0 contro 0), quindi
  `_reset_prima_del_tick0` non è chiamata. Il passo 6 (r. 211-218) non lo vede: il valore campionato (0) è uguale
  all'ultimo cambio registrato. Il passo 7 parte da `precedente = iniziale[p] = 0` e salta la riga.
- Cosa dicono contratto e risultati: `FNX-IR-v2.md:102` mette fra le forme supportate "un reset attivo basso che
  parte da 1 (valore iniziale della dichiarazione)", e `FNX-IR-v2.md:111-113` fra le fermate "un reset attivo basso
  che scende prima del tick 0". La forma "parte da 1 e scende" doveva fermarsi; passa.
- Prova (eseguita, `/tmp/g11r2/forme_extra.py` e `forme_extra2.py`, che usano `misura_t10.misura_sv` senza
  cambiarlo; chip `due.v`, `--clock clka=2 --clock clkb=6@1`, `t_zero = T`):
  - (n1) `reg ... rst_n = 1;` più `initial begin #(T/2); rst_n = 0; #(3*T); rst_n = 1; end`:
    registro `R 5 rst_n 0`, `R 35 rst_n 1`; risultato in 3 semi su 3:
    `0 tick attivi, DIFFERENZA tick attivo 0 (tempo 10, fronti ['clka']): uscita yc: modello 0x0, chip 0x3`
    (nessuna `ErroreGuscio`: il guscio accetta e il rigioco sbaglia);
  - (n4) `reg ... rst_n = 1;` più `initial begin rst_n = 0; #(3*T + T/2); rst_n = 1; end` (reset attivato al tempo
    0, forma comune): registro `R 0 rst_n 0`; stessa differenza in 3 semi su 3;
  - controllo: (n2) la stessa sequenza con la dichiarazione a 0 e `rst_n = 1` al tempo 0 → guscio FERMATO ("reset
    attivo basso rst_n scende prima del tick 0"): la fermata c'è solo quando la salita a 1 è registrata.
  Causa nel chip: la discesa di `rst_n` prima del tick 0 resetta `d` a 3 (`always @(posedge clka or negedge
  rst_n)`), il modello no.
- Correzione proposta: nel passo 5 non supporre 0 prima della prima riga: una riga `R` registrata è sempre un
  cambio, quindi prima di `t_zero` fermarsi su ogni riga con valore 0 di una porta in `bassi` e su ogni riga con
  valore 1 di una porta in `alti`. Aggiungere (n1) e (n4) a `misura_t10.py` (fermata provata) e rifare il file del
  risultato e §6 di RISULTATI.

### 2. BASSO — Memoria scritta da due blocchi con lo **stesso** clock: messaggio "clock diversi" sbagliato, e limite scritto troppo stretto

- File: `lab/rtl-fpga/n5-clock/fnxir2/converti2.py:79-85` (controllo nuovo in `_Fnx2Conv.memoria`); testi:
  `FNX-IR-v2.md:90` e `RISULTATI-n5.md:49` ("memoria scritta da blocchi con clock diversi").
- Prova (eseguita, `/tmp/g11r2/mem/`): `s2.v` con `always @(posedge clka) m[x[1:0]] <= x;` e `always @(posedge clka)
  m[x[3:2]] <= ~x;` (stesso clock), più un registro su `clkb`:
  `converti2.py verilog s2.v --top top --clock clka=2 --clock clkb=6@1` →
  `ERRORE: memoria m: scritta da blocchi con clock diversi (...): non supportato (D5)`. Con un solo clock
  (`s1.v`, `--clock clka=2`) stesso messaggio. Il convertitore v0 della fase 1 su `s1.v` dà "memoria: nome m
  ripetuto", e anche `converti2.py` di 2f2a04f4 su `s2.v`: il limite c'era già, cambia solo il messaggio.
- Danno: nessun risultato sbagliato (la conversione si ferma); il messaggio dà al cliente una causa falsa e il
  contratto §4 descrive il limite più stretto di quello vero (ogni memoria scritta da più di un blocco, anche con un
  clock solo).
- Correzione proposta: messaggio "memoria scritta da più di un blocco (circt-verilog la divide in più
  registri-array con lo stesso nome): non supportato"; stessa frase in contratto §4 e RISULTATI §1; un caso con lo
  stesso clock in `test_converti2.py`.

### 3. BASSO — "18 fermate e 6 forme accettate": nel file sono 17 e 7

- File: `docs/rtl-fpga/n5-clock/RISULTATI-n5.md:46-47`.
- Prova: `grep -c "accettato:" fnxir2/risultato_test_converti2.txt` → 7 (i 6 di prima più "65535 tick attivi, al
  limite"); righe OK 24 → 17 fermate. Coerente con `risultato_test_forme.txt`, che prova 7 forme (224 = 7 × 32).
- Correzione proposta: "17 fermate e 7 forme accettate".

## Note (non rilievi: nessun danno provato)

- `calendario.py:64-65` si ferma anche con un periodo comune H > 4.194.304 ("periodo comune troppo grande"), anche
  con pochi tick attivi (per esempio `clk=4000`, `clk2=4002`: H = 8.002.000, ~8.000 tick attivi): è una fermata, ma
  il contratto §4 cita solo "più di 65.536 tick attivi in H". C'era già prima del giro 1.
- Nota del giro 1 su D6 ("con 0 blocchi o più di uno la conversione si ferma", `PROGETTO-n5.md:87`, mentre
  `converti2` accetta più blocchi della forma giusta): non ancora scritta fra le "Scelte prese".
- `misura_q5.sh` esce con 0 anche se un controesempio è accettato (solo anomalie danno 1): come prova automatica vale
  `casi_q5.py`, che esce con 1 se c'è un DIVERSO (provato con il convertitore del giro 1: 2 DIVERSI).
- Gate integrity (a mano): nessun rilassamento nuovo nell'ultimo commit (test aggiunti, nessun test tolto o
  ammorbidito); `--maschera-p1` resta come al giro 1, giustificata e rifatta. Disposizione: "tenuto — giustificato
  (verificato)", deciso da Claude, da rivedere.

## Specialisti (fatti uno per uno da me, `--all-specialists`)

| Specialista | Esito |
|---|---|
| testing | le forme di `misura_t10.py` non coprono "attivo basso dichiarato a 1 che scende" (causa del rilievo 1); nessun caso di memoria con due blocchi dello stesso clock (rilievo 2) |
| maintainability (consultivo) | commento di `converti2.py:80-82` ("clock diversi") più stretto del caso vero (rilievo 2); conteggio (rilievo 3) |
| security | NO FINDINGS (nessun segreto; `subprocess` con liste; download a commit e sha256 fissati) |
| performance | NO FINDINGS (65.535 tick attivi × 2 giri provati) |
| data-migration | NO FINDINGS (non pertinente) |
| api-contract | contratto v2 §5 promette una fermata che manca (rilievo 1); §4 limite della memoria scritto stretto (rilievo 2) |
| design | non pertinente (nessuna interfaccia grafica) |
| simplification (consultivo) | NO FINDINGS |
| state-machines | NO FINDINGS (nessuna macchina a stati di proposte o approvazioni) |
| reliability / cross-cutting | rilievo 1 (valore iniziale del banco non visto dal guscio) |
| targeted | NO FINDINGS (nessuna spesa, segreto o accesso) |

Edge-case audit (a mano, come "defensive-security and chaos engineer"): ha trovato il rilievo 1; provati e scartati:
reset attivo alto dichiarato a 1 che scende prima del tick 0 (n3: 0 differenze, giusto non fermarlo), Q5 con
collegamenti per posizione, `.*`, array di istanze, `generate`, parametri e nome gerarchico (tutti fermati),
contatore a 16 bit oltre il giro, memorie con lo stesso nome in due istanze.
Outside voice (Codex): non installato, copertura esterna assente in questo giro.

Pre-Landing Review: 3 issues (1 alto, 2 bassi). Gate edits: 0 nuovi; 1 tenuto dal giro 1 (giustificato, verificato).
