# Giro 9, revisione gstack `review` completa (full review, `--all-specialists`) del codice N5

Revisore: istanza di Claude separata (revisore del giro 9), 20/12/2026. Ha ricevuto solo i file e la domanda.

## Cosa ha verificato / cosa NON ha verificato

Verificato (MISURATO, file di prova in `/tmp/r43/`, convertitore di oggi = `converti.py` di 01063dc8, convertitore
di prima = `converti.py` di 32209875):
- Letto tutto il diff del bersaglio (converti.py, fuzz, controesempi, test, documenti) e il codice intorno
  (`valori_iniziali_non_supportati`, `mlir_da_verilog`, `_bersagli`, `_tipo`, `_nodi`).
- 19 Verilog scritti apposta per cercare forme che il controllo non vede, provati con `prova2.py` contro Verilator
  (modi v2 e v0, semi 1 e 2, 200 tick attivi); i 5 che danno differenze rifatti anche col convertitore di 32209875
  (stesse differenze).
- Prova a caso con un seme nuovo: `fuzz_n5.py 400 4343 2`, 400 casi: 0 accettati diversi, 48 accettati uguali,
  352 fermati, 0 errori.
- `misura_giro9.sh` rifatto col convertitore di oggi: uscita uguale a `risultato_giro9.txt` (parte "oggi").
- PicoRV32 riconvertito: sha256 `72a19ad2…cbeb`, uguale al documento.
- `tre.v`, `due.v`, `due_pico.v` (con PicoRV32) e `async_fifo` (commit 606b27e) passano ancora dal convertitore
  di oggi (solo conversione, senza confronto con Verilator).
- Numeri dei documenti confrontati con i file: `risultato_test_converti2.txt` (43/43, 32 fermate, 11 accettate),
  `risultato_test_forme.txt` (352 corse), `risultato_fuzz_giro9.txt` (tabella e conteggi dei 423 accettati),
  `fermati_nuovi_seme1.txt` (39, 22, 17), `risultato_giro9.txt`; la divisione 15 + 2 dei 17 casi `pk` rifatta
  rigenerando i casi.
- La frase "con `initial` su un tipo packed circt-verilog fa un `llhd.sig`" rifatta con circt-verilog su `x_p7.v`.

NON verificato:
- Blocchi generate contro Verilator (`prova2.py` non li confronta, come dice già RISULTATI).
- Le corse lunghe del documento (4000 casi della prova a caso, `test_t6`, `due_pico` 3 semi): rifatti solo 400 casi
  con un seme nuovo e la sola conversione dei chip.
- Strada FIRRTL: non toccata dal diff, non provata.
- Strumenti gstack (`gstack-gate-diff`, `gstack-review-precision`, `gstack-review-log`, Codex): non installati
  qui; il loro lavoro l'ho fatto io a mano (vedi sotto).

## Esito

**Non pulito.** 0 critici, 2 alti, 0 medi, 1 basso (rilievi provati).

| Voto | Numero | Rilievi |
|---|---|---|
| CRITICO | 0 | |
| ALTO | 2 | R1 interface, R2 memorie |
| MEDIO | 0 | |
| BASSO | 1 | R3 PicoRV32 "9 registri spariti" |

Tutti e tre c'erano già prima (convertitore di 32209875: stesse differenze contro Verilator per R1 e R2).

## Bersaglio

`git diff 32209875 01063dc8 -- lab/rtl-fpga/fase1/fnxir/converti.py lab/rtl-fpga/n5-clock
docs/rtl-fpga/n5-clock/RISULTATI-n5.md docs/rtl-fpga/n5-clock/PROGETTO-n5.md docs/rtl-fpga/contratti/FNX-IR-v2.md`
(32 file, +998 −157). Domanda: il convertitore deve fermarsi con un messaggio e mai accettare in silenzio un chip
che si comporta diverso da Verilator (copia 0).

## Skill usata e file letti

Skill gstack `review` (clonata in `/tmp/gstack`, commit c2a5f2a), modalità full review con `--all-specialists`,
eseguita a mano. File letti: `review/SKILL.md`, `sections/preamble.md`, `sections/plan-completion.md`,
`sections/full-workflow.md`, `sections/review-army.md`, `sections/edge-case-audit.md`,
`sections/shared-code-reuse.md`, `sections/manifest.json`, `checklist.md`, `gate-integrity.md`,
`references/blocker-gate.md`, `references/secondary-flows.md`, `references/specialist-dispatch.md`, e tutti gli
specialisti in `specialists/` (testing, maintainability, security, performance, data-migration, api-contract,
state-machines, cross-cutting, targeted, simplification, reliability, testing-reliability).

Passi e cosa è successo:
- Step 0-1 (base e ramo): base 32209875, candidato 01063dc8 (dato dal compito). Strumenti di avvio
  (`gstack-skill-start`, `gstack-review-log --start`) non installati: modo ridotto, nessun registro scritto.
- Step 1.5 (scope e piano): piano = `PROGETTO-n5.md` (punto "Rilettura del giro 8 ... correzioni prima del giro 9")
  e la voce di RISULTATI §8. Scope Check: CLEAN. Intento: controllo per modulo, packed/enum/`=`, sonda 1/0, memorie
  scritte con costanti, prova a caso allargata. Consegnato: tutto questo. Voci del piano: 6 fatte, 0 parziali, 0 non
  fatte. Diff letto: tutto (32 file). Comportamenti cambiati non dichiarati: nessuno (anche il messaggio di errore
  per i packed è dichiarato). Nessuna discrepanza ALTA del piano: nessuna domanda.
- Step 2 (checklist): PR type = application (Python + documenti). Pass 1: SQL, race, LLM, injection: non
  applicabili (nessuna base dati, nessun modello; `subprocess.run` con lista di argomenti, senza shell). Enum &
  Value Completeness: i nuovi tipi di registro (`_TIPI_REGISTRO`) e il nuovo "contenitore" delle variabili
  (`_contesto`) seguiti in tutti i consumatori: da qui R1. Gate Integrity: vedi sotto. Pass 2: Completeness Gaps:
  R2 (la regola delle memorie copre una sola forma).
- Step 2.5 (commenti di bot): nessuna PR, niente da leggere.
- Step 3.5 (gate scan): `gstack-gate-diff` non installato, fatto a mano. Hunk di test/gate: `test_converti2.py`
  (+4 casi, nessuno tolto), `risultato_test_converti2.txt` (39→43, tutti OK), `risultato_test_forme.txt`
  (320→352 corse, 0 fermate), `fuzz_n5.py` e `analisi.py` (grammatica e conteggi allargati, nessuna soglia
  allentata), file `esiti/*.xz` nuovi. Nessun RH-1, RH-3, RH-4, RH-12…RH-16. Gate edits: none detected
  (manuale; 8 listati, 0 letti con tag).
- Step 3.6 (learnings, ricerca web): strumenti non installati; ricerca web non serviva (la domanda è sul
  comportamento misurato di circt-verilog 1.165 qui).
- Step 4 (passo critico): fatto. La sezione QA (`../qa/sections/exploratory.md`) non c'è nel clone
  (`/tmp/gstack/qa` assente in `review/`): blocco di installazione della QA. Le prove di comportamento (Step 4.7)
  le ho fatte comunque con `prova2.py` e la prova a caso (sotto, "Misure rifatte").
- Step 4.5 (Review Army, `--all-specialists`): DIFF_LINES ≈ 1155 > 200. "Dispatching 10 specialists: testing,
  maintainability, security, performance, data-migration, api-contract, design, simplification, state-machines,
  cross-cutting." Non posso lanciare sotto-agenti: ogni specialista l'ho fatto io, uno dopo l'altro, con la sua
  lista. Esiti: testing → R2 (la prova a caso genera solo memorie scritte con costanti in tutti i punti o con dati;
  nessun caso con interface) e nessun test che mostra la regola delle memorie su un sotto-modulo con parametri;
  maintainability → R3 (numero vecchio nel documento); security, performance, data-migration, api-contract, design,
  state-machines → NO FINDINGS (niente di quel tipo nel diff; `_hw_per_moduli` rifà circt-opt una volta, le sonde
  rifanno circt-verilog al più due volte: costo non grave); simplification → nessun rilievo bloccante; cross-cutting
  → R1 (le variabili fuori da un modulo non sono mai candidate). Punteggio specialisti (formula della skill, 2 alti
  contati come critici della skill + 1 informativo): 10 − (2×2 + 0,5) = 5,5/10.
- Step 4.8 (edge-case audit): fatto in linea da me come "defensive-security and chaos engineer": EDGE-CASE AUDIT
  (inline): R1, R2 (stessi rilievi, confermati con le prove). `CODEX_MODE: not_installed` (Codex non c'è): passo
  esterno non disponibile, copertura esterna mancante. Il revisore esterno separato lo lancia chi coordina il giro.
- Confidence: R1 9/10, R2 9/10, R3 9/10 (tutti con prova eseguita).
- Step 5 (Fix-First): revisione di sola lettura, nessuna correzione (il compito lo vieta). Ai punti di approvazione:
  raccomandazione "correggere" per R1 e R2, "aggiornare il numero" per R3 — deciso dal revisore.
- Step 5.8: registro non scritto (strumento assente). Stato: issues_found, completed: false per gli strumenti
  mancanti (QA, Codex, gate-diff), converged: true (nessuna modifica).

## Rilievi

### R1 — ALTO — Registro senza valore iniziale in una interface: accettato in silenzio e diverso da Verilator (c'era già prima)

Dove: `lab/rtl-fpga/fase1/fnxir/converti.py:887-893` (`_contesto`): il modulo si prende solo da un nodo `MODULE`
e le variabili valgono solo se il genitore è `MODULE` o `GENBLOCK`:

```python
        if t == "MODULE":
            modulo, prefisso = n.get("origName", n.get("name")), ""
        ...
        elif t in ("ALWAYS", "INITIAL") and modulo is not None:
        ...
        elif t == "VAR" and genitore in ("MODULE", "GENBLOCK") and modulo is not None:
```

Una variabile di `interface` ha genitore `IFACE`: non entra in `variabili`, quindi `registri_senza_iniziale` la
salta (`var.get("addr") not in variabili` → `continue`), sia se la scrive il modulo (`b.r <= ...`) sia se la scrive
un blocco dentro l'interface (lì `modulo` resta `None`). Il convertitore accetta le interface (Q2d ferma solo il
valore iniziale su una variabile di interface), quindi la forma arriva al confronto.

Prova 1 (`/tmp/r43/v/t_if2.sv`):

```verilog
interface bus_if;
  logic [3:0] r;
endinterface
module q(input clk, input c, output [3:0] o0, output [3:0] o9);
  bus_if b();
  always @(posedge clk) if (c) b.r <= 4'd4;
  assign o0 = b.r;
  reg [3:0] k = 4'd0; always @(posedge clk) k <= k + 4'd1;
  assign o9 = k;
endmodule
```

Comando (da `lab/rtl-fpga/n5-clock/fnxir2`): `python3 -I prova2.py /tmp/r43/v/t_if2.sv --top q --clock clk=2
--semi 1,2 --tick 200`. Risultato, convertitore di oggi e di 32209875 uguali:

```
seme 1 modo v2: DIFFERENZA: tick attivo 0 (tick base 0): uscita o0 diversa: interprete 0x4, verilator 0x0
seme 1 modo v0: DIFFERENZA: tick attivo 0 (tick base 0): uscita o0 diversa: interprete 0x4, verilator 0x0
seme 2 modo v2: DIFFERENZA: tick attivo 0 (tick base 0): uscita o0 diversa: interprete 0x4, verilator 0x0
seme 2 modo v0: DIFFERENZA: tick attivo 0 (tick base 0): uscita o0 diversa: interprete 0x4, verilator 0x0
```

Prova 2 (`/tmp/r43/v/t_ifin.sv`, blocco dentro l'interface: `interface bus_if(input clk, input c); logic [3:0] r;
always @(posedge clk) if (c) r <= 4'd4; endinterface`, il modulo legge `b.r`): stessa differenza (0x4 contro 0x0)
nei 4 casi, anche col convertitore di 32209875.

Candidati calcolati dal convertitore di oggi (`valori_iniziali_non_supportati`): `candidati: []`,
`array_costanti: []` per tutti e due i file.

Documenti: FNX-IR-v2 §4 dice "variabile del modulo, anche in un blocco generate" e non scrive che le variabili di
interface non sono controllate; RISULTATI non lo mette fra i "NON verificato".

Correzione proposta: prendere come contenitore anche `IFACE` (con il nome che circt-verilog dà alla variabile
dell'interface nel modulo), oppure fermare con un messaggio ogni variabile di interface senza valore iniziale
scritta in un blocco con fronte.

### R2 — ALTO — Memoria senza valore iniziale che circt-verilog sostituisce con costanti: la regola nuova ne vede una sola forma (c'era già prima)

Dove: `converti.py:936-942`. La regola guarda la sintassi del lato destro nell'albero di Verilator (`CONST` in ogni
scrittura) e unisce le copie dei parametri sotto una sola chiave `(modulo origName, nome, loc)`:

```python
                elif tipo == "UNPACKARRAYDTYPE":
                    ...
                    a = array.setdefault((modulo, prefisso + nome, var.get("loc", "?")), [])
                    a.append(isinstance(destra, dict) and destra.get("type") == "CONST")
    return (..., [f"{m}.{n} ({loc})" for (m, n, loc), c in sorted(array.items()) if all(c)])
```

circt-verilog però toglie la memoria anche in tre forme comuni che questa regola non vede. Tutte e tre: comando
`python3 -I prova2.py FILE --top q --clock clk=2 --semi 1,2 --tick 200`, risultati uguali col convertitore di oggi e
con quello di 32209875.

(a) tenuta scritta esplicita (`else m[0] <= m[0];`, la stessa forma `q <= q` che la regola dei registri semplici
copre), `/tmp/r43/v/t_aif.sv`:

```verilog
module q(input clk, input e, input [3:0] d, output [3:0] o9, output [3:0] o0, output [3:0] o1);
  reg [3:0] m [0:1];
  always @(posedge clk) if (e) begin m[0] <= 4'd5; m[1] <= 4'd6; end else begin m[0] <= m[0]; m[1] <= m[1]; end
  assign o0 = m[0]; assign o1 = m[1];
  reg [3:0] k = 4'd0; always @(posedge clk) k <= k + 4'd1;
  assign o9 = k;
endmodule
```
```
seme 1 modo v2: DIFFERENZA: tick attivo 0 (tick base 0): uscita o0 diversa: interprete 0x5, verilator 0x0
(uguale per seme 1 v0, seme 2 v2, seme 2 v0)
```

(b) sotto-modulo usato con due parametri (la forma di `x_g1.v`, ma con una memoria), `/tmp/r43/v/t_ag2.v`:

```verilog
module sub #(parameter K = 0) (input clk, input e, input [3:0] d, output [3:0] o, output [3:0] p);
  reg [3:0] m [0:1];
  always @(posedge clk) if (e) begin m[0] <= K ? d : 4'd5; m[1] <= K ? d : 4'd6; end
  assign o = m[0]; assign p = m[1];
endmodule
module q(input clk, input e, input [3:0] d, output [3:0] o0, output [3:0] o1, output [3:0] p0, output [3:0] p1, output [3:0] o9);
  sub #(1) u1(clk, e, d, o0, p0);
  sub #(0) u2(clk, e, d, o1, p1);
  reg [3:0] k = 4'd0; always @(posedge clk) k <= k + 4'd1;
  assign o9 = k;
endmodule
```
```
seme 1 modo v2: DIFFERENZA: tick attivo 0 (tick base 0): uscita o1 diversa: interprete 0x5, verilator 0x0
(uguale negli altri 3)
```
Causa misurata: nell'albero di Verilator le scritture sono `VARREF d, VARREF d` (copia K=1) e `CONST 4'h6,
CONST 4'h5` (copia K=0), tutte sotto la chiave `sub.m`; `all(...)` è falso e la memoria non si ferma.

(c) scrittura di tutta la memoria con un letterale, `/tmp/r43/v/t_aw.sv` (`if (e) m <= '{4'd5, 4'd6};`):

```
seme 1 modo v2: DIFFERENZA: tick attivo 0 (tick base 0): uscita o0 diversa: interprete 0x5, verilator 0x0
(uguale negli altri 3)
```

Documenti: FNX-IR-v2 §4 (righe 114-115 e 120) dice che si ferma la memoria "scritta ... solo con costanti" e che
resta fuori solo la memoria "scritta con dati che diventano costanti solo sotto una condizione"; RISULTATI §1 dice
"si ferma solo quella scritta in ogni punto con una costante ... (dato costante solo sotto una condizione) non è
controllata". Le forme (a), (b), (c) non sono quella condizione e non sono dichiarate. La prova a caso non le può
vedere: genera solo `mm[0] <= costante; mm[1] <= costante;` o `mm[x[1:0]] <= x;`.

Correzione proposta: decidere sulla memoria dal testo hw di circt (come per i registri: la memoria del modulo c'è
in ogni hw.module che ne viene?), o almeno contare per copia di parametri e trattare `m[i] <= m[i]` e i letterali
`'{...}` come costanti/tenute; se non si può, fermare ogni memoria senza valore iniziale che sparisce dal testo hw.

### R3 — BASSO — RISULTATI §5: "PicoRV32 ha 9 registri spariti", col convertitore di oggi sono 11

Dove: `docs/rtl-fpga/n5-clock/RISULTATI-n5.md:161` ("PicoRV32 ha 9 registri spariti, tutti accettati così, e il
suo `.fnx` non cambia"), nel paragrafo che descrive il controllo del giro 9.

Prova: convertitore di oggi su `$FNX_STRUMENTI/src-picorv32/picorv32.v --top picorv32`, contando i candidati che
mancano in almeno un hw.module con le stesse funzioni del convertitore (`_moduli_hw`, `_hw_per_moduli`,
`_varianti`, `_registri_hw`):

```
candidati 153 spariti 11 [('current_pc', '='), ('eoi', '<='), ('irq_pending', '<='), ('irq_state', '<='),
('mem_16bit_buffer', '<='), ('mem_la_secondword', '<='), ('next_irq_pending', '='), ('pcpi_insn', '<='),
('pcpi_timeout_counter', '<='), ('timer', '<='), ('trace_data', '<=')]
```

I 9 erano quelli scritti con `<=` (controllo del giro 8); dal giro 9 contano anche le due variabili scritte con `=`.
La conclusione resta vera (tutti accettati, sha256 del `.fnx` uguale, rifatto: `72a19ad2…cbeb`); solo il numero
va aggiornato.

## Controlli senza rilievo (fatti e passati)

Col convertitore di oggi, `prova2.py` come sopra:
- `t_part.v` (`r <= {2'b10, d}`, bit costanti in un registro): accettato, 0 differenze (4 corse).
- `t_arr2.v` (memoria con un solo elemento scritto, `else m[0] <= m[0]`): accettato, 0 differenze.
- `t_sh.v` (variabile locale di un blocco con lo stesso nome `r` del registro del modulo): fermato (Q5).
- `t_port5.v` (`output reg` con reset a 5 che tiene se stesso): fermato (Q5).
- `t_v0.v` (modulo `s_0` non usato con lo stesso nome della seconda variante di `s`): fermato (Verilator non tiene
  il modulo non usato, `moduli = {'s', 'q'}`).
- `t_ax.v`, `t_ad.v` (memoria scritta con `(d ^ d) | 5`), `t_alp.v` (con `localparam`): fermati (Verilator piega
  a `CONST`).
- `t_pkg.sv` (variabile di package), `t_arr.v`, `t_ag.v`: fermati da altri controlli (J2, S3).
- `t_pinit.sv` (packed con `initial` in un blocco), `t_sinit.v` (registro con `initial r = 13`): fermati.
- `t_if.sv` (R1 senza un altro registro sul clock): fermato solo perché `clk` resta senza uso; con un contatore in
  più (`t_if2.sv`) passa ed è diverso.

## Misure rifatte

| Misura | Documento | Rifatta | Uguale? |
|---|---|---|---|
| `misura_giro9.sh`, convertitore di oggi | 10 fermati, `x_p4z`/`x_p6b` 0 differenze | stessa uscita (diff: solo una riga vuota finale) | sì |
| PicoRV32 sha256 | `72a19ad2…cbeb` | `72a19ad213ebf11c2f5f1dc89de0a24598c0d59440350ece59e41b719d49cbeb` | sì |
| PicoRV32 registri spariti | 9 | 11 | no (R3) |
| `risultato_test_converti2.txt` | 43/43, 32 fermate, 11 accettate | contate nel file: 11 "accettato", 32 fermate | sì |
| `risultato_test_forme.txt` | 352 × 400 | 11 forme × 32 = 352 | sì |
| Tabella giro 9 e 423 accettati (124/54/84/89/73/135/94/228/145/129/63) | RISULTATI §9 | somme dei due semi in `risultato_fuzz_giro9.txt` | sì |
| 39 / 22 / 17, di cui 15 con costante 0 e 2 con reset basso a 5 e 3 | RISULTATI §9 | `fermati_nuovi_seme1.txt` e casi rigenerati (260: `pk <= 4'd5`, 1100: `pk <= 4'd3`, gli altri 15 a 0 o `pk <= pk`) | sì |
| `initial` su un packed dà `llhd.sig` | FNX-IR-v2 §4 | `%pa = llhd.sig : <!hw.array<2xi4>>` su `x_p7.v` con la sonda | sì |
| Prova a caso, seme nuovo 4343 | — | 400 casi: 0 diversi, 48 uguali, 352 fermati, 0 errori | — |
| `tre.v`, `due.v`, `due_pico`, `async_fifo` | accettati | accettati (solo conversione) | sì |

Prova a caso, seme 4343 (`python3 -I fuzz_n5.py 400 4343 2 /tmp/r43/fuzz4343`, da `fuzz/`), costrutti fra gli
accettati: sotto-modulo 15 (7 usato due volte, 9 col registro senza valore iniziale), variabile di stato con `=` 7,
memoria con dati 14, registro senza valore iniziale 12, tipo packed 0, memoria con costanti 0. Non vede R1 e R2
perché la grammatica non ha interface né le tre forme di memoria di R2.

## Risposta alla domanda

(a) Sì, ci sono chip accettati in silenzio e diversi da Verilator: R1 (interface) e R2 (memorie in tre forme).
Le forme del giro 8 e della rilettura (nomi uguali, varianti, packed, enum, `=`) sono coperte: i 12 controesempi
danno l'esito scritto e le 13 forme vicine che ho provato si fermano o sono uguali.
(b) Un numero non torna: R3. Gli altri numeri controllati corrispondono ai file o alle misure rifatte.
(c) Nessun altro errore serio trovato nel diff.

Esito: **non pulito** (0 critici, 2 alti, 0 medi, 1 basso).
