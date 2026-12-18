# Revisore esterno, progetto N5, giro 6 (18/12/2026)

Revisore indipendente (altra istanza di Claude). Ho ricevuto solo i file e la domanda. Ho letto `PROGETTO-n5.md`,
`PROVA-DIVISORE.md`, `banco/verilator.py`, `banco/confronto.py` e le parti di `fnxir/converti.py` su clock, reset
asincrono e porte di lettura. Non ho letto gli altri file di `gstack/`. Nessun file del repo cambiato tranne questo.
Prove in `/tmp/rev6/` con Verilator 5.054 e CIRCT/firtool 1.165 (`source /home/claude/strumenti/ambiente.sh`).

## Esito: **non pulito** (0 critici, 1 alto, 1 medio, 2 bassi)

## Cosa regge (provato da me)

- **D3 + D6 (`Rp`) + D11, strada Verilog.** Chip `/tmp/rev6/x/x.v`: due clock, salita e discesa, reset attivo basso
  `negedge rst_n` su due domini (uno in discesa), reset attivo alto da porta, memoria scritta in un dominio e letta
  in un altro (combinatoria e con registro in discesa). Modello a mano dello schema abbassato (contatore `fnx_tick`,
  abilitazioni, `e_ora = R and not Rp`, `next = mux(e_ora, V, mux(en_D, mux(R, V, d), q))`), banco come D9 (primo
  `eval` a 0, ingressi in un `eval` a parte, tutti i tick base). 8 coppie di periodi/fasi (anche 1:1, fasi ≥ 1) × 5
  semi × 400 tick attivi: **0 differenze** con `--public-flat-rw` e **0 senza** (40 + 40 corse). Guasto "senza `Rp`"
  (`e_ora = R`): 176 tick diversi, il confronto lo vede. (`python3 prova.py`)
- **Frasi MISURATE/RIPORTATE di D2 e D6 rifatte** (`/tmp/rev6/y`): `wire rst = ~rst_n; posedge rst` con
  `--public-flat-rw` resetta al primo `eval` (q=5a), senza non resetta (q=0); un clock a 1 prima del primo `eval` dà
  una salita solo con `--public-flat-rw` (r=1 contro r=0). Vere.
- **D6, forme strane:** `negedge rst_n` con la condizione su un'altra porta (`if (!other_n)`) resta `llhd.process`
  (il convertitore si ferma); i rami rovesciati (`if (rst_n) q<=d; else q<=5`) danno lo stesso MLIR della forma
  normale, e la semantica è la stessa. Il FIFO `dpretet/async_fifo` (`606b27e`, copia in `/tmp/pub`) usa solo
  `negedge` (c'è anche `sync_w2r.v` r. 20, non citato, stessa forma).

## Rilievi

### ALTO 1 — Strada FIRRTL: `seq.clock_inv` è accettato come dominio `NOME~`, ma firtool lo scrive come filo negato e Verilator (opzioni del banco) fa un fronte in più al primo `eval`

D2 accetta ogni `seq.clock_inv` come dominio in discesa ("`NOME~` (discesa, da `seq.clock_inv`)") e nessuna fermata
di D5 o D6 riguarda la strada FIRRTL per i clock. Ma firtool 1.165 scrive `seq.clock_inv` come
`wire nclk = ~clock; always @(posedge nclk)`: è la stessa situazione del rilievo alto del giro 5 sul reset
(`posedge` di un filo negato), solo sul clock. Il piano l'ha chiusa per il reset (D6: sulla strada FIRRTL solo reset
attivo alto) ma non per il clock.

Prova (`/tmp/rev6/f/m.fir`, registro `q` su `intrinsic(circt_clock_inv : Clock, clock)`, `q <= q + d + 1`):

```
firtool m.fir --ir-hw   →  %0 = seq.clock_inv %clock {sv.namehint = "nclk"}
                           %q = seq.firreg %1 clock %0
firtool m.fir -o m.sv    →  wire nclk = ~clock;  always @(posedge nclk) q <= q + d + 8'h1;
```

Verilator su `m.sv`, primo `eval` con clock e ingressi a 0 (come D9), poi clock P=2 F=0; modello D3/D11 (`q` nel
dominio `clock~`, discese ai tick dispari):

```
--public-flat-rw (banco): dopo il primo eval q=1 r=0; tick diversi dal modello 2000 su 2000 (semi 1, 2, 3)
senza:                    dopo il primo eval q=0 r=0; tick diversi dal modello    0 su 2000 (semi 1, 2, 3)
```

Quindi con le opzioni del banco il simulatore sbaglierebbe da tick 0 in ogni tick, su una forma che il piano accetta.
Il banco D9 lo vedrebbe solo su un chip FIRRTL con `clock_inv`, ma T6 prova solo chip sulla strada Verilog. (Sulla
strada Verilog lo stesso filo negato dà `seq.to_clock(comb.xor ...)`, non `seq.clock_inv`, e il convertitore di oggi
lo ferma come clock generato: provato con `/tmp/rev6/z/z.v`.) Correzione proposta: sulla strada FIRRTL fermare
`seq.clock_inv` con un messaggio (come il reset attivo basso), oppure provarlo con le due compilazioni come T5.

### MEDIO 1 — Il banco non vede un errore del calendario, perché il calendario è una sola funzione per tutti

D3: "Il calendario dei tick è **una sola funzione** (`calendario.py`), usata da `abbassa.py`, da `Interprete2`, dal
banco D9 e dal guscio D10". Il banco dà a Verilator i livelli dei clock presi dalla stessa funzione che decide le
abilitazioni: un errore di fase nel calendario cambia insieme il modello e lo stimolo di Verilator, e il confronto
resta a 0. Eppure T4 mette "fase sbagliata" fra i guasti che il banco deve vedere, e D8 chiama `Interprete2` giudice
indipendente.

Prova (`/tmp/rev6/x/cal.py` e lo script accanto): calendario con la fase spostata di 1 (sempre con FASE < P/2):
- usato da modello **e** banco: **0 differenze su 12 corse**;
- stesso modello, Verilator guidato dalla formula D11 scritta a parte: **400 tick diversi su 400** in 9 corse su 12
  (le altre 3 sono il caso in cui lo spostamento non si può fare).

Il guscio della fase 5 confronterebbe il clock vero del cliente con il calendario e si fermerebbe, quindi non è un
risultato sbagliato in silenzio dal cliente; ma dentro N5 nessuna prova controlla il calendario contro D11.
Correzione: nel banco i livelli dei clock da una seconda funzione scritta a parte (o una tabella scritta a mano per
ogni caso di T6), e il guasto "fase sbagliata" di T4 messo nel calendario.

### BASSO 1 — D6: "la posizione nel sorgente (file e riga)" del blocco non c'è nel MLIR

Prova (`/tmp/rev6/loc.v`, `q` con `negedge rst_n`, `p` con `wire rst = ~rst_n; posedge rst`, MLIR con debuginfo):
```
%0 = comb.xor %rst_n, %true  loc("loc.v":4:14 to :20)   ← la riga del filo, condivisa da q e p (cse)
%q = seq.firreg ... reset async %0 ...  loc("loc.v":2:13) ← riga della dichiarazione, non del blocco
%p = seq.firreg ... reset async %0 ...  loc("loc.v":3:13)
```
Quindi il blocco va trovato dal nome del registro (o dalla dichiarazione) nell'albero di Verilator, non dalla
posizione del reset; con `reg q, p;` su una riga sola file e riga non bastano (q a 2:13, p a 2:16). Da scrivere nel
piano: ricerca per nome, e fermata se il blocco non è unico.

### BASSO 2 — D1 dice `confronto.py` senza cambi, D9 dice confronto senza maschera P1

`confronta()` applica sempre la maschera della copia 1 (`m = _maschera(o0[n], o1[n], ...)`, poi
`if (oi[n] ^ o0[n]) & m`, stesso schema per registri e memorie). Passando la copia 1 vera torna la maschera che al
giro 3 nascondeva un guasto; passando due volte la stessa copia, `imposta/valuta/fronte` girerebbero due volte sullo
stesso modello. Il piano non dice come si fa (per esempio una copia finta che ripete i valori della copia 0). I guasti
di T4 lo farebbero vedere, per questo è basso.

## Cosa non ho provato

Il caso FIRRTL con reset asincrono insieme a `clock_inv` (stesso filo negato, stessa causa); il guscio (T10, dichiarato
da misurare); `dpretet/async_fifo` intero contro lo schema.
