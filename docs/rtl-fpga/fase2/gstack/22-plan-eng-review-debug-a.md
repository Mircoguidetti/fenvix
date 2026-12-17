# 22. gstack `plan-eng-review` del piano T10 (debug, alternativa A) — 17/12/2026

Bersaglio fisso: `docs/rtl-fpga/fase2/DEBUG-A.md` (piano, 86 righe, commit `a9c8423`, ramo `claude/agenti`).
Skill: `plan-eng-review` v1.0.0 (gstack 1.111.7.0, aggiornamento disponibile e **non** fatto, come chiesto), letta per
intero (`SKILL.md`, `sections/preamble.md`, `sections/review-sections.md`, `sections/checklist.md`), modo non
interattivo: a ogni domanda della skill ho scelto la raccomandazione, scritta come "deciso da Claude, da rivedere".
Prove rapide fatte in `/tmp/rev_t10/` (nessun file del repo toccato tranne questo rapporto).

## Cosa ha verificato / cosa NON ha verificato
- **Verificato con prove (comandi sotto, risultati veri):**
  - istante del punto "prima del fronte": interprete (imposta → valuta, prima di fronte) e un `main` Verilator con
    `--trace` (dump dopo `eval` con clock basso e ingressi del ciclo) danno gli stessi valori: PicoRV32, 20 cicli,
    2.688 valori (142 registri, 32 voci di `cpuregs`, uscite), **0 diversi**; con la traccia spostata di 1 ciclo, 22
    diversi (`allinea.py`);
  - nomi della VCD di Verilator = nomi della `Mappa` (VPI): PicoRV32 142/142 registri, 32/32 voci; Rocket piccolo
    (`/tmp/pt7/rocket.sv`, `-DSYNTHESIS`, nomi da `nomi_firtool`) 702/702 registri non `interno` e 41/41 memorie con
    tutte le voci, larghezze uguali, **solo** con `--trace-max-width 0 --trace-underscore` in più (rilievo 2);
  - la ripartenza dell'interprete riempiendo `R` e `M` funziona: PicoRV32, fotografia al ciclo 1.976, 1.024 cicli
    rigiocati con gli ingressi registrati: uscite uguali a ogni ciclo e stato finale uguale (`guasto3.py`);
  - la fotografia del modello C++ ha tutto lo stato dell'interprete con F = 1: `legalizza.py` righe 444-446 crea
    `W.stato` per **ogni** registro di `f.regs` (anche `interno`), `compila.py` righe 117-122 li mette tutti in
    `doc['registri']`, `veloce.py` righe 198-203 li legge tutti a ogni Vcycle; i nomi di registri e memorie sono unici
    (`fnx.py` riga 70, `_nome_nuovo`). Le letture anticipate (`anticipa/...`, registri `interno` nuovi) esistono solo con
    F > 1 (`compila_fpga.py` righe 162 e 239: il FNX-IR compilato è `info['fnx']`, non `f`): con F = 1 del piano non ci
    sono;
  - prove dei guasti 1 e 5 prendono l'errore (fotografia del ciclo prima: prima uscita diversa al ciclo 1.976, il primo;
    traccia spostata: 22 diversi già in 20 cicli);
  - lo scrittore FST di Verilator **non** compila qui così com'è (rilievo 1).
- **NON verificato:** Rocket grande (non compilato con `--trace`); che `pywellen` legga le FST di `fstcpp` (esiste la
  ruota cp313, non l'ho scaricata); dimensione vera delle VCD su 1.024 cicli di corsa (misurato solo il Rocket piccolo
  in reset: 831 KB per 40 cicli con 14.817 segnali).

## Preambolo e avvio
- `gstack-skill-start`: `SKILL_START_PROTO: 1`, `SESSION_KIND: interactive`, `UPGRADE_AVAILABLE 1.111.7.0 1.112.0.0`
  (non fatto: regola del compito), `TELEMETRY: off`, `LEARNINGS: 4`.
- Scope gate: bersaglio nominato dall'utente (percorso) → eccezione 2, nessuna domanda.
- Brain context: nessun digest. Ricerca web: Aside non usato; una sola richiesta in sola lettura all'indice PyPI per
  il lettore FST (nessun dato del progetto nella richiesta).
- Design doc: nessuno nel formato gstack; il "design" è `PROGETTO-fase2.md` §T10 e `memo-debug-v4.md` §3-4, letti.
  Offerta di `/office-hours`: saltata (deciso da Claude, da rivedere: il piano ha già memo e progetto approvati).
- Prior learnings: 4 (due trappole su KaHyPar e A*, due schemi): nessuno tocca questo piano.
- Storia: `git log` su `lab/rtl-fpga/fase2/debug` e `DEBUG-A.md`: nessun commit (file futuri: `not available`).

## Step 0: Scope Challenge

### A. Cosa c'è già
| Sotto-problema | Cosa c'è già | Riuso |
| --- | --- | --- |
| fotografia | `veloce.Macchina._vcycle` dà registri (anche `interno`), uscite, memorie per nome | sì: usare `stato['registri']` del Vcycle, **non** `ModelloComeInterprete.stato()` che toglie gli `interno` (`confronto_verilator.py` righe 59 e 96) |
| ripartenza | `Interprete` con `R`/`M` per id; prova `guasto3.py`: basta riempirli | sì, codice nuovo minimo (nome → id) |
| ingressi | banchi `BancoPico`, `BancoReset`; `vl_misura.cpp` ha già il banco PicoRV32 in C++ | sì |
| nomi | `Mappa` + `nomi_firtool` | sì: provati uguali ai nomi VCD (con le opzioni del rilievo 2) |
| regola P1 | `verilator.py` (x-assign 0/1, `randReset`) | sì |
| FST | `include/fstcpp/` di Verilator 5.054 | serve `lz4.h` (rilievo 1) |
| lettore VCD | nessuno | nuovo (piccolo) |

Lavoro minimo: tutto quello del piano serve al traguardo di §T10; niente da tagliare.

**Conteggio (STIMATO):** file nuovi 7 (`ripartenza.py`, `onde.py`, `vl_traccia.cpp`, `confronta_onde.py`, libreria FST
in C++, `test/test_debug_a.py`, `risultati/debug-a.txt`); classi nuove circa 2 (scrittore di onde, lettore VCD).
**Search check:** nessun modello architetturale nuovo (VCD/FST sono formati noti); [Layer 1] usare lo scrittore FST di
Verilator e, se approvato, un lettore FST già fatto. **TODOS.md:** non esiste nel repo. **Distribuzione:** nessun
artefatto pubblicato (prova interna).

### Reality rows
| premessa | affermazione del piano | prova | esito |
| --- | --- | --- | --- |
| P1 | `_vcycle` dà tutti i registri anche `interno` (riga 8) | `veloce.py:198-203`, `legalizza.py:444-446`, `compila.py:117-122` | vero |
| P2 | basta riempire `R` e `M` (riga 12) | `interprete.py:30-31`, prova `guasto3.py` | vero |
| P3 | banchi con `ingressi(k)`/`osserva` (riga 14) | `banco_pico.py:38-42`, `prova_rocket.py:36-40` | vero |
| P4 | `Mappa` riusabile per i nomi VCD (riga 16) | prove `vcdnomi.py`, `chk_rocket.py` | vero con le opzioni del rilievo 2 |
| P5 | Verilator ha lo scrittore FST suo (riga 18) | `include/fstcpp/` c'è | **c'è ma non compila: manca `lz4.h`** (rilievo 1) |
| P6 | nessun lettore FST qui (riga 18) | `find`; nessun lettore in `include/` | vero sulla macchina; ma un lettore binario è installabile senza chiedere (rilievo 5) |
| P7 | `--trace-max-array` basta per le memorie (riga 49) | prova `mini/` e Rocket | **falso** (rilievo 2) |
| P8 | Rocket grande: memoria 8.192 × 64 (riga 71) | `risultati/verifiche-16-12.txt:6` | vero |
| P9 | PicoRV32 adatto alla prova 2 (riga 62, 67) | `nomi_pico.py`: 142 registri, 0 `interno` | **falso** (rilievo 4) |

`unverified=0` (le premesse sono tutte provate in un senso o nell'altro).

REALITY: premise-table finding 9 premesse, 3 false (P5, P7, P9), unverified=0 DEBUG-A.md:18
REALITY: already-done pass nessun commit su fase2/debug né su DEBUG-A.md (git log vuoto) DEBUG-A.md:34
REALITY: surface-check finding opzioni di Verilator: --trace e --trace-max-array esistono, mancano --trace-max-width 0 e --trace-underscore (V3TraceDecl.cpp:260-266, 821-823) DEBUG-A.md:49
REALITY: binding-decisions pass §T10 chiede fstapi di GTKWave e confronto FST; il piano lo cambia in modo dichiarato (fstcpp, confronto VCD) perché fstapi non c'è; decisioni del ramo (gstack-decision-search) non toccate PROGETTO-fase2.md:201
REALITY: numbers pass N, W, 8.192×64 [measured: verifiche-16-12.txt:6]; stima 10 h [estimated]; "centinaia di MB" [estimated, non misurato] DEBUG-A.md:71
REALITY: deferred-asks pass nessuna issue collegata; §T10 nomi dei fili combinatori rimandati e scritti in §5 DEBUG-A.md:80
REALITY: pr-count pass nessuna PR (commit sul ramo claude/agenti), nessun ship-policy.json DEBUG-A.md:3

`gstack-plan-reality check`: non lanciato su un file del repo prima della scrittura; le 7 righe sopra coprono tutte le
righe di tier 1.

### B. Complessità
7 file (< 8) ma circa 2 classi nuove → la soglia scatta (2+ classi). Tagli proposti: nessuno.
Domanda di struttura `plan-eng-review-structure`: **A) Original arrangement** (7 file, 2 classi) contro una
disposizione più piccola (unire `confronta_onde.py` dentro `onde.py`: 6 file). Raccomandazione A: lo scrittore e il
confronto devono restare separati, perché il confronto deve leggere il file scritto e non le strutture in memoria
dello scrittore (altrimenti non prova lo scrittore). *Deciso da Claude, da rivedere.*
Scope record: feature answers: nessun taglio; structure: A (deciso da Claude); accepted scope: piano intero;
pending remedies: R1-R7 sotto.

### C. Rilievi del Scope Challenge
Nessuno in più di quelli delle sezioni sotto. Risultato: **scope accepted as-is** (MODE: FULL_REVIEW).

## Rilievi (numerati, con voto e prova)

### Rilievo 1 — ALTO — lo scrittore FST di Verilator non compila qui "così com'è"
`[CRITICAL] (confidence: 10/10) DEBUG-A.md:18 e :44-45` — il piano scrive come verificato «Verilator 5.054 qui ha lo
scrittore FST suo» e al passo 3 lo usa «compilato così com'è». Prova:
```
g++ -std=c++17 -c -I$I -I$I/fstcpp $I/fstcpp/fstcpp_writer.cpp
fstcpp_writer.cpp:18:10: fatal error: lz4.h: No such file or directory
verilator --cc --exe --build --trace-fst ... → rc 2, stesso errore
```
Sulla macchina c'è solo la libreria di esecuzione (`ldconfig -p`: `liblz4.so.1`; `dpkg -l`: `liblz4-1` 1.9.4), non
l'intestazione né `liblz4.so` (`find / -name lz4.h`: nessun risultato); `verilated.mk:224` vuole `-llz4 -lz`.
Il passo 3 (FST per il cliente) così non si fa, e la sezione "Verificato" dice una cosa non vera. La catena del §4
copre solo il lettore assente.
Correzione provata (gratis, niente da installare): un `lz4.h` nostro di 3 righe con le due funzioni usate
(`LZ4_compressBound`, `LZ4_compress_default`, `fstcpp_writer.cpp:360-362, 439-441`) e il collegamento diretto a
`/lib/x86_64-linux-gnu/liblz4.so.1`: compila, collega e gira (`/tmp/rev_t10/lz4stub/`). Alternativa: `liblz4-dev`
(pacchetto di sistema → serve il sì di Mirco, CLAUDE.md "Autorizzazione" punto 4). Va scritto anche che Verilator qui
non può fare la sua FST (`--trace-fst` fallisce allo stesso modo): il riferimento resta VCD.

### Rilievo 2 — MEDIO — le opzioni di traccia del piano non danno tutti i registri e le memorie
`[INFORMATIONAL] (confidence: 10/10) DEBUG-A.md:48-49` — «compilato con `--trace` e `--trace-max-array` abbastanza
grande». Verilator 5.054 salta anche:
- le variabili con larghezza totale (voci × bit) oltre `--trace-max-width` (256 di base), memorie comprese
  (`V3TraceDecl.cpp:259-261`). Prova `mini/` (memoria 512 × 64): `--trace-max-array 100000` da solo → 0 voci nella
  VCD; con `--trace-max-width 0` → 512 voci. Rocket piccolo con `--trace-max-array 4096`: 5 memorie con 0 voci
  (`dcache data_arrays_0/1` 2.048, `icache data_arrays_0/1` 512, `mmio_mem/srams/mem` 512);
- i nomi che iniziano con `_` senza `--trace-underscore` (`V3TraceDecl.cpp:265-266`): Rocket piccolo, registro
  `...rockettile.core._r` assente.
Con `--trace --trace-max-array 4096 --trace-max-width 0 --trace-underscore`: 702/702 registri, 41/41 memorie con
tutte le voci, larghezze uguali, porte presenti (`chk_rocket.py rocket2.vcd`). Il controllo di copertura del piano
avrebbe fermato la corsa (niente passa in silenzio), ma il passo come scritto non arriva alla fine.
Correzione: scrivere le tre opzioni (per il Rocket grande `--trace-max-array` ≥ 8.192).

### Rilievo 3 — MEDIO — la prova 3 ("mem_rdata a metà finestra") di solito non prende l'errore
`[INFORMATIONAL] (confidence: 10/10) DEBUG-A.md:64` — il banco tiene `mem_rdata` fermo fra una risposta e l'altra
(`banco_pico.py:39`, `self.dato`) e il PicoRV32 lo legge solo con `mem_ready = 1`. Prova (`guasto3.py`, interprete,
finestra 1.976-2.999): cicli con `mem_ready = 1`: **153 su 1.024**; `mem_rdata` invertito al ciclo di metà 2.488
(`mem_ready = 0`), 2.489, 2.490: rigioco **uguale** in uscite e stato finale; al ciclo 2.491 (`mem_ready = 1`): prima
uscita diversa al 2.495. Scelto "a metà finestra", il guasto è innocuo circa 6 volte su 7 e la prova fallirebbe per
il motivo sbagliato.
Correzione: il guasto va su un ciclo con `mem_ready = 1` di una lettura (`mem_wstrb = 0` alla richiesta), scelto dal
registro degli ingressi.

### Rilievo 4 — MEDIO — la prova 2 ("registro `interno` messo a 0") non si può fare sul PicoRV32 ed è debole sul Rocket
`[INFORMATIONAL] (confidence: 10/10) DEBUG-A.md:62-63 e :67` — le prove 1-5 «girano sul PicoRV32». Prova:
`nomi_pico.py` → 142 registri, **0 `interno`**, 1 memoria. Sul Rocket piccolo (`rocket.fnx`) ci sono 17 `interno`, ma
al ciclo 8.976 (= 10.000 − 1.024, banco `BancoReset(20, 5000)`) **12 su 17 valgono già 0** (`interno_rocket.py`):
"metterlo a 0" non cambia niente. È la sola prova sulla parte più delicata della fotografia (gli `interno` non sono
mai confrontati con Verilator in T5).
Correzione: prova 2 sul Rocket piccolo (5 s di interprete per arrivare al ciclo 8.976), con i bit **invertiti** di un
`interno` diverso da 0 (per esempio uno fuori dai 12 elencati), controllando che cambi uscite o stato.

### Rilievo 5 — MEDIO — la FST (il formato per il cliente) resta mai riletta, ma un lettore si può avere senza chiedere
`[INFORMATIONAL] (confidence: 8/10) DEBUG-A.md:45-46 e :76-77` — il piano lascia la FST «scritta ma non letta» e mette
come D la libreria di GTKWave «va scaricata (pacchetto nuovo: chiede il sì prima)». CLAUDE.md permette da solo
«pacchetti Python o Go con versione fissata, in una cartella isolata del progetto (Python solo ... `--only-binary
:all:`)». Prova: PyPI `pywellen` 0.25.7 ha la ruota `pywellen-0.25.7-cp313-cp313-manylinux_2_17_x86_64...whl` (il
Python del progetto è 3.13.18). Senza rilettura, un errore dello scrittore FST (id dei segnali, ordine dei bit) arriva
al cliente senza che nessuna prova lo veda: è proprio il file che il §T10 vuole.
Correzione: rileggere la FST con un lettore binario a versione fissata e confrontarla con la nostra VCD (stessi
valori); se il lettore non va, restare al limite scritto. Non ho provato che `pywellen` legga le FST di `fstcpp`.

### Rilievo 6 — MEDIO — manca il controllo dei nomi "mai stretti" nella finestra
`[INFORMATIONAL] (confidence: 9/10) DEBUG-A.md:54-57` — il confronto conta solo i totali («Si scrivono segnali,
bit-ciclo stretti, bit-ciclo X, differenze»). Un segnale con tutti i bit X nei due Verilator per tutta la finestra
passa senza essere confrontato. T5 lo vieta: `confronto_verilator.py:244-247` ferma la corsa se ci sono nomi mai
stretti non dichiarati in `fase1/rocket/mai-stretti-*.txt`; sul Rocket grande erano **558 nomi** su 26.000 cicli
(`risultati/confronto-verilator.txt:33`), e in 1.024 cicli possono solo crescere.
Correzione: per ogni nome, bit-ciclo stretti nella finestra; i nomi a 0 devono stare in un elenco dichiarato (quelli
di T5 più i nuovi, con il motivo), altrimenti la prova si ferma.

### Rilievo 7 — BASSO — istante della fotografia scritto in modo ambiguo
`[INFORMATIONAL] (confidence: 8/10) DEBUG-A.md:31-32` — «Al ciclo N − W (dopo il fronte)». Con `veloce.Macchina`, il
Vcycle di indice k rende lo stato S_{k+1} (`veloce.py:204-205`); le onde del ciclo N − W vogliono S_{N−W}, cioè lo
stato dopo il Vcycle N − W − 1. "Dopo il fronte del ciclo N − W" darebbe S_{N−W+1}. Un errore di un ciclo verrebbe
comunque fermato (prova: fotografia di un ciclo prima → prima uscita diversa al primo ciclo, `guasto3.py`), quindi
basso. Correzione: scrivere "stato all'ingresso del ciclo N − W (dopo il Vcycle N − W − 1)".

Conteggio: CRITICO 0, ALTO 1, MEDIO 5, BASSO 1.

## Decision ledger (modo non interattivo: ogni scelta "deciso da Claude, da rivedere")

### R1: scrittore FST senza `lz4.h`
Finding: 1, ALTO, 10/10, DEBUG-A.md:44, revisore gstack. Plan baseline: fstcpp «così com'è». Runtime evidence:
non compila (errore sopra); con `lz4.h` nostro + `liblz4.so.1` compila e gira.
| Scelta | Attuale | A | B |
| --- | --- | --- | --- |
| R1 FST | fstcpp così com'è (non compila) | `lz4.h` di 3 righe nostro + `liblz4.so.1` (0 €, niente installazioni) | `liblz4-dev` (sì di Mirco) |
Question D1: come si compila lo scrittore FST? Raccomandazione: A, perché è gratis, si annulla e non tocca la macchina.
Header: Scrittore FST. Options: A) Intestazione nostra — 3 righe, prova fatta. B) Pacchetto di sistema — serve il sì.
State: approved (deciso da Claude, da rivedere). Actual answer: A. Accepted scope: correggere §2.3, §4 e "Verificato".

### R2: opzioni di traccia
Finding: 2, MEDIO. Scelta: A) aggiungere `--trace-max-width 0 --trace-underscore` (provato) / B) nulla.
State: approved, A (deciso da Claude, da rivedere).

### R3: prova 3 su un ciclo con `mem_ready = 1`
Finding: 3, MEDIO. A) ciclo scelto fra quelli con `mem_ready = 1` di una lettura / B) come ora.
State: approved, A (deciso da Claude, da rivedere).

### R4: prova 2 sul Rocket piccolo con bit invertiti
Finding: 4, MEDIO. A) Rocket piccolo, `interno` ≠ 0, bit invertiti / B) come ora (non eseguibile sul PicoRV32).
State: approved, A (deciso da Claude, da rivedere).

### R5: rilettura della FST
Finding: 5, MEDIO. Menu del revisore esterno: A) applicare (lettore binario fissato, cartella isolata, confronto FST
contro VCD nostra); B) tenere il limite scritto; C) indagare prima (1 prova: il lettore apre una FST di `fstcpp`);
D) rimandare. Raccomandazione C poi A: prima una prova di 15 minuti, poi il confronto se va.
State: approved, C→A (deciso da Claude, da rivedere).

### R6: nomi mai stretti dichiarati
Finding: 6, MEDIO. A) controllo per nome con elenco dichiarato come T5 / B) solo totali.
State: approved, A (deciso da Claude, da rivedere).

### R7: istante della fotografia
Finding: 7, BASSO. Correzione di testo, nessun comportamento cambia: niente domanda (regola della skill per le
correzioni di fatto). State: approved.

Approval readiness: PASS (R1-R7, tutte "deciso da Claude, da rivedere"; nessuna rientra nei casi 1-5 di
"Autorizzazione": R1 sceglie apposta la strada senza installazioni; R5 usa un pacchetto Python fissato, permesso).

## Sezione 1. Architettura
```
 banco fase 1 ──ingressi(k)──► veloce.Macchina (F=1) ──Vcycle──► stato S_{k+1}, uscite O_k
                                   │  al Vcycle N−W−1: fotografia (tutti i registri, anche interno; memorie)
                                   │  cicli N−W..N−1: registra I_k, O_k; stato finale S_N
                                   ▼
               ripartenza.py: Interprete nuovo, R/M per nome→id (copertura H5, larghezze)
                                   │ rigioca I_k → controlla O_k e S_N
                                   ▼
               onde.py: punto per ciclo (I_k, O_k, S_k non interno, memorie) ─► VCD nostra ─┐
                                                                         └─► FST (fstcpp)  │
 vl_traccia.cpp (x-assign 0) ─► VCD Verilator 0 ─┐                                          │
 vl_traccia.cpp (x-assign 1, randReset 1) ─► VCD 1 ┴─► confronta_onde.py ◄──────────────────┘
                                                        bit stretti, copertura, (mai stretti: R6)
```
- Confini: il modello non vede l'interprete; Verilator non si tocca; la fase 1 non si tocca. Buono.
- Guasto realistico per strada nuova: opzioni di traccia (rilievo 2), compilazione FST (rilievo 1).
- **Due forme (design-twice).** Forma 1 (piano): VCD nostra scritta e riletta, confronto file contro file. Forma 2:
  `onde.valori(fnx, foto, ingressi) -> {nome: [valore per ciclo]}` confrontato direttamente con la VCD di Verilator,
  e gli scrittori VCD/FST come due uscite della stessa tabella. Scelta: forma 1 con la tabella unica della forma 2
  dentro `onde.py`, perché rileggere il file prova lo scrittore; la tabella unica evita che VCD e FST abbiano due
  elenchi di segnali (bandiera 8, "elenco tenuto a mano in due posti"). *Deciso da Claude, da rivedere.*
- Bandiere: 8 (VCD e FST da due elenchi) evitata con la tabella unica; nessun'altra.
Rilievi: 1 (ALTO). Dispositions: R1 accepted (deciso da Claude).

## Sezione 2. Qualità del codice
- `ModelloComeInterprete.stato()` toglie gli `interno` (`confronto_verilator.py:59, 96`): la fotografia deve venire da
  `m.ultimo['registri']` (`veloce.py:188-199`), come il piano dice citando `p.registri`. Nota per chi scrive il codice,
  non un errore del piano.
- Per F > 1 (fase 4) l'interprete va costruito su `info['fnx']` (registri `anticipa/...`), non su `f`: fuori da
  questo passo (F = 1), da ricordare nel piano B.
- Gestione errori: copertura in tutte e due le direzioni e larghezze già nel piano. Manca il controllo "mai stretti"
  (rilievo 6).
Rilievi: 2, 6, 7. Dispositions: R2, R6, R7 accepted (deciso da Claude).

## Sezione 3. Prove
Framework: nessuna sezione `## Testing` in CLAUDE.md; il progetto usa file `test_*.py` con il Python del venv.
```
CODE PATHS (proposti)                                   ESITI
[+] ripartenza.py
  ├── fotografia completa (nomi, larghezze)             [★★ PROPOSTO] prova 1, copertura H5
  ├── registri interno ripristinati                     [GAP] prova 2 non eseguibile sul PicoRV32 (R4)
  └── rigioco con ingressi registrati                   [GAP] prova 3 innocua 6 volte su 7 (R3)
[+] onde.py
  ├── VCD nostra                                        [★★ PROPOSTO] confronto + prova 4
  └── FST                                               [GAP] mai riletta (R5)
[+] vl_traccia.cpp
  ├── nomi e voci in traccia                            [GAP→corretto] opzioni (R2)
  └── tempi allineati                                   [★★★ PROVATO qui] 0 diversi / 22 spostato (prova 5)
[+] confronta_onde.py
  ├── bit stretti P1                                    [★★ PROPOSTO]
  └── nomi mai stretti                                  [GAP] (R6)
COVERAGE: 4/9 percorsi con una prova valida nel piano (44%)  |  GAPS: 5
```
Prove da aggiungere o cambiare (con la carta del valore, nel file del piano di prova gstack):
- prova 2 → Rocket piccolo, bit invertiti di un `interno` ≠ 0. Value: protects=ripristino degli interno;
  fails_when=la ripartenza salta o azzera gli interno; why_new=PicoRV32 ha 0 interno; seam=none;
  no_claim=interno che non toccano le uscite nella finestra.
- prova 3 → ciclo con `mem_ready = 1` di una lettura. Value: protects=rigioco con gli ingressi registrati;
  fails_when=il rigioco usa ingressi sbagliati; why_new=con mem_ready=0 il guasto è innocuo; seam=none;
  no_claim=altri ingressi.
- prova 6 nuova → un nome sempre X non dichiarato ferma il confronto. Value: protects=confronto non vuoto;
  fails_when=un nome mai stretto passa; why_new=oggi solo totali; seam=none; no_claim=valore dei bit X.
- prova 7 nuova (se R5 va) → FST riletta uguale alla VCD nostra; guasto: un id scambiato nello scrittore FST.
Regression rule: la fase 1 e T5 non si toccano (codice nuovo in `fase2/debug/`): nessun comportamento esistente a
rischio.
Piano di prova gstack: `/root/.gstack/projects/Mircoguidetti-fenvix/root-claude-agenti-eng-review-test-plan-20261217-005800.md`.
Rilievi: 3, 4, 5. Dispositions: R3, R4, R5 accepted (deciso da Claude).

## Sezione 4. Prestazioni
- Interprete: Rocket piccolo fino al ciclo 8.976 in 5 s (MISURATO); PicoRV32 3.000 cicli più 5 rigiochi in 4,4 s.
- Modello: legge tutto lo stato a ogni Vcycle (`veloce.py:186-203`); T5 sul grande ha fatto 13 cicli/s insieme ai due
  Verilator (`confronto-verilator.txt:31`): 10.000 cicli stanno nella stima di 1,5 h.
- VCD: il rischio «centinaia di MB» del §4 non è misurato e probabilmente è troppo alto (la VCD scrive solo i cambi;
  Rocket piccolo, 14.817 segnali, 40 cicli = 831 KB). Non è un rilievo: il piano lo tratta già come rischio con
  catena.
Rilievi: nessuno.

## Voce esterna
`CODEX_MODE`: Codex non installato. Il compito vieta di lanciare altri agenti: **voce esterna non disponibile in
questo giro** (OUTSIDE_VOICE_UNAVAILABLE: lancio di agenti escluso dal compito). Il revisore esterno indipendente lo
lancia chi ha chiesto questa revisione, come da CLAUDE.md. Nessun credito di "pulito" dalla voce esterna.

## NOT in scope
- Nomi dei fili combinatori (contratto FNX-IR nuovo): rimandati dal piano §5, come §T10.
- Alternativa B (fotografie periodiche) e F > 1: piani a parte.
- Apertura in GTKWave: GTKWave non c'è.

## What already exists
`veloce.Macchina`, `Interprete`, `BancoPico`/`BancoReset`, banco PicoRV32 in C++ di `vl_misura.cpp`, `Mappa` e
`nomi_firtool`, `verilator.py` (P1), `fstcpp` di Verilator: tutti riusati; nuovi solo lettore VCD, scrittore, confronto.

## Failure modes
| Strada | Guasto realistico | Preso da | Silenzioso? |
| --- | --- | --- | --- |
| traccia Verilator | memorie/nomi `_` non tracciati | copertura | no (rilievo 2) |
| FST | non compila | errore di compilazione | no (rilievo 1) |
| FST | id o bit sbagliati | niente nel piano | **sì** → R5 |
| confronto | nome sempre X | niente nel piano | **sì** → R6 |
| ripartenza | `interno` sbagliato | stato finale | no; ma la prova 2 non lo esercita (R4) |
Critical gaps (nessuna prova, nessun errore, silenzioso): 2 prima delle correzioni (FST, mai stretti); 0 con R5 e R6.

## Worktree parallelization strategy
Sequential implementation, no parallelization opportunity (un modulo, `fase2/debug/`).

## Implementation Tasks
- [ ] **T1 (P1, human: ~1h / CC: ~10min)** — FST — `lz4.h` nostro e collegamento a `liblz4.so.1`; correggere "Verificato"
  - Surfaced by: Architettura — rilievo 1. Files: `DEBUG-A.md`, libreria FST. Verify: compila e scrive una FST.
- [ ] **T2 (P2, human: ~15min / CC: ~2min)** — vl_traccia — opzioni `--trace-max-width 0 --trace-underscore`
  - Surfaced by: Qualità — rilievo 2. Verify: copertura 100% sul Rocket piccolo.
- [ ] **T3 (P2, human: ~30min / CC: ~5min)** — prove — guasto 3 su ciclo con `mem_ready = 1`
  - Surfaced by: Prove — rilievo 3. Verify: la prova si ferma.
- [ ] **T4 (P2, human: ~1h / CC: ~10min)** — prove — guasto 2 sul Rocket piccolo, bit invertiti
  - Surfaced by: Prove — rilievo 4. Verify: la prova si ferma.
- [ ] **T5 (P2, human: ~2h / CC: ~20min)** — FST — lettore binario fissato e confronto FST contro VCD
  - Surfaced by: Prove — rilievo 5. Verify: guasto "id scambiato" si ferma.
- [ ] **T6 (P2, human: ~1h / CC: ~10min)** — confronto — nomi mai stretti dichiarati
  - Surfaced by: Qualità — rilievo 6. Verify: un nome sempre X non dichiarato ferma.
- [ ] **T7 (P3, human: ~5min / CC: ~1min)** — piano — istante della fotografia scritto esatto
  - Surfaced by: Qualità — rilievo 7.

## Unresolved decisions
Nessuna senza risposta; tutte le 7 sono "deciso da Claude, da rivedere" (Mirko può cambiarle).

## Completion summary
- Step 0: Scope Challenge — scope accepted as-is
- Reality rows: 7/7 righe di tier 1 scritte, 0 premesse non verificate (3 false)
- Architecture Review: 1 issue found
- Code Quality Review: 3 issues found
- Test Review: diagram produced, 5 gaps identified (3 rilievi)
- Performance Review: 0 issues found
- NOT in scope: written
- What already exists: written
- TODOS.md updates: 0 items (TODOS.md non esiste; i compiti sono nel piano)
- Failure modes: 2 critical gaps flagged (chiusi da R5 e R6)
- Unresolved decisions: 0 in this review
- Outside voice: non disponibile (Codex non installato, agenti esclusi dal compito)
- Parallelization: 1 lane, 0 parallel / 1 sequential
- Lake Score: 6/6 (ogni scelta prende l'opzione completa)

## Esito
Rilievi: CRITICO 0, **ALTO 1** (rilievo 1), MEDIO 5, BASSO 1. **Esito: NON PULITO** (un ALTO provato). Dopo le
correzioni il piano va a un revisore nuovo.

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 0 | — | — |
| Outside Review | codex (non installato) | Independent 2nd opinion | 0 | unavailable | — |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 1 | ISSUES OPEN | 7 issues (1 alto), 2 critical gaps |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | — | — |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | — | — |

- **OUTSIDE COVERAGE:** codex, plan-review, unavailable (non installato; agenti esclusi dal compito), nessun rilievo.
- **VERDICT:** nessuna revisione CLEAR — eng review required (dopo le correzioni R1-R7).

NO UNRESOLVED DECISIONS
