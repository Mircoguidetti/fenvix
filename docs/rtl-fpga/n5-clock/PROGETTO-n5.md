# N5: più clock e reset asincrono (U6) — progetto (18/12/2026)

Richiesta: Mirco, 18/12 09:26 UTC ("si" al compito N5 di `controllo-piano/CONTROLLO.md` r. 265-301). Costo 0 €.
Questo file è il piano tecnico da passare da `plan-eng-review` e dal revisore esterno **prima del codice**.
Base: `PROVA-DIVISORE.md` (passo 1, giro 5 pulito) in questa cartella.

**Cosa vendiamo e a chi (riga di riferimento, `PIANO-v4.md` r. 36-38):** ore di simulazione RTL più veloci di
Verilator, dentro la CI, a startup di chip che usano Verilator. N5 serve perché il motore oggi accetta solo chip con un
clock (contratto FNX-IR §1), e 4 aziende IA su 13 hanno più clock (`aziende-ai/ANALISI.md` r. 469, RIPORTATO).

Etichette: MISURATO, STIMATO, RIPORTATO, DICHIARATO come nel resto del progetto.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (programma, oggi):** il convertitore di oggi ferma i clock generati, i due domini di clock e il reset
  asincrono attivo basso (`PROVA-DIVISORE.md`; MLIR di prova in `/tmp`: `comb.xor(rst_n, true)` per il reset attivo
  basso, `seq.clock_inv` per `negedge`); il FIFO a due clock pubblico `dpretet/async_fifo` (licenza MIT, commit
  `606b27e`) si scarica e il convertitore di oggi lo ferma al reset attivo basso (`sync_r2w/wq2_rptr`, MISURATO);
  il banco della fase 1 (`banco/confronto.py`, `banco/verilator.py`) si può usare da fuori: `confronta()` vuole un
  interprete con `imposta/valuta/fronte/stato` e due modelli Verilator con `imposta/valuta/fronte/stato_grezzo` e
  `cifre` (letto nel codice); `valuta()` e `fronte()` del modello Verilator toccano solo il primo clock e vanno
  riscritti nella sottoclasse (D9).
- **Verificato (lettura):** il compilatore della fase 2 legge solo FNX-IR v0 e copia `f.clock` (es.
  `fase2/compilatore/compila_fpga.py` r. 52); fra 23 e 26 file Python fuori dalla fase 1 (fase 2, gemmini e altri, secondo il comando di grep) importano
  `converti` o `interprete` (MISURATO): per questo il codice nuovo sta in una cartella sua e la v0 non cambia, tranne il controllo Q5 (D7).
- **NON verificato:** che `dpretet/async_fifo` passi tutti i controlli del convertitore dopo il reset; quanto costano
  in istruzioni le abilitazioni (si misura in T7); il comportamento al ciclo 0 del reset attivo basso (si misura in T5).

## Decisioni (da rivedere con plan-eng-review)

**D1. Dove sta il codice.** Cartella nuova `lab/rtl-fpga/n5-clock/fnxir2/`. I moduli usano la v0 da fuori: `Fnx2`
(sottoclasse di `fnx.Fnx`), `Convertitore2` (sottoclasse di `converti.Convertitore`), `Interprete2` (nuovo),
`abbassa.py` (v2 → v0), banco a più clock (usa `banco/verilator.py` e `banco/confronto.py` senza cambiarli).
Nessun file della v0 cambia, tranne D7. Motivo: la fase 2 e gemmini importano la v0; un chip a un clock deve dare un
`.fnx` v0 **identico byte per byte** a oggi (prova in T8).

**D2. FNX-IR v2 (solo dentro convertitore e interprete).** Testo `fnxir 2`, uguale alla v0 più:
- `clock NOME PERIODO FASE` una riga per clock (periodo e fase in tick base, periodo pari ≥ 2, **0 ≤ FASE < PERIODO/2**).
  **Calendario (D11):** livello del clock al tick `t` = 1 se `(t - FASE) mod PERIODO < PERIODO/2`, altrimenti 0;
  fronte di salita al tick `t` se il livello passa da 0 (a `t-1`) a 1 (a `t`), di discesa se passa da 1 a 0.
  **Prima del tick 0 ogni clock vale 0**, come le porte di Verilator all'avvio: in Verilator compilato come nel banco
  (`--public-flat-rw`) un clock messo a 1 prima del primo `eval` dà comunque una salita (MISURATO dai revisori del
  giro 2: 25 corse su 25 con fase ≥ PERIODO/2 diverse; senza quell'opzione la salita non c'è, giro 3). Con FASE < PERIODO/2 la formula dà già 0 a `t = -1`, quindi il calendario resta periodico dal tick 0 e il
  primo fronte di ogni clock è una salita, uguale a Verilator. FASE ≥ PERIODO/2 (clock che parte alto) → errore con
  messaggio;
- `reg ... dominio D` e `memw ... dominio D`, con `D = NOME` (salita) o `NOME~` (discesa, da `seq.clock_inv`).
  **La discesa si accetta solo nella forma `negedge porta` del sorgente**, letta nell'albero di Verilator come per
  il reset (D6): `wire nclk = ~clk; always @(posedge nclk)` dà lo stesso `seq.clock_inv`, ma con `--public-flat-rw`
  Verilator fa una salita in più al primo `eval` (2.000 tick diversi su 2.000; senza l'opzione 0; RIPORTATO,
  revisore esterno giro 6). Sulla strada FIRRTL firtool scrive la discesa proprio in quella forma e l'albero non c'è:
  lì `seq.clock_inv` **si ferma con un messaggio**;
- riga `areset %REG %R %V` (reset asincrono: R 1 bit attivo alto, V costante), in una sezione nuova **dopo** le
  `next` e prima delle `memw`, perché R e V sono operazioni definite dopo la riga `reg` (ordine del contratto,
  FNX-IR.md §2); oggi S8c-bis lo scrive solo come mux.
Lettore stretto come la v0 (ogni cosa fuori regola è un errore). Il compilatore non vede mai la v2.

**D3. Da v2 a v0 (`abbassa.py`).** Tick attivi = tick in cui c'è almeno un fronte usato da un registro o da una
memoria, nel periodo comune H = mcm dei periodi; L = numero di tick attivi in H. Un registro `interno` `fnx_tick` di
⌈log2 L⌉ bit conta 0..L-1 (parte da 0). Abilitazione del dominio D: `const 1` se D ha un fronte in ogni tick attivo,
altrimenti OR di `eq(fnx_tick, s)` per i tick `s` di D. Registro di D: `next = mux(en_D, d, q)`; con reset
asincrono `next = mux(R, V, mux(en_D, d, q))` (il reset vale anche fuori dai fronti); letture con `mux(R, V, q)` come
oggi. Memorie: abilitazione di ogni `memw` `and` en_D; i registri di ritardo delle porte di lettura stanno nel
dominio della porta. Clock della v0 in uscita: `fnx_clock_base`. Con un solo dominio e periodo 2 non si aggiunge
niente (uscita uguale alla v0). Con L = 1 non c'è contatore (tutti i domini hanno `const 1`); altrimenti
`max(1, ⌈log2 L⌉)` bit. L > 65.536 → errore. Il calendario dei tick è **una sola funzione** (`calendario.py`), usata
da `abbassa.py`, da `Interprete2`, dal banco D9 e dal guscio D10.

**D4. Dichiarazione dei clock.** Opzione `--clock NOME=PERIODO[@FASE]` (tick base). Senza opzioni e con un solo
clock: comportamento v0. Più clock senza `--clock` per ognuno → errore con il messaggio di cosa scrivere. Un clock
non dichiarato o non intero non si può scrivere: è la regola "solo rapporti interi" del piano.

**D5. Cosa si ferma nella v1 (messaggio, mai risultato sbagliato).** Clock generati da registri o logica (misura del
passo 1: il risultato dipende da `<=`/`=` e dal simulatore); reset asincrono che non viene da una porta (quattro
controesempi del passo 1); clock usati come dati; `seq.clock_mux`; porte di clock con abilitazione, sia scritte come logica (`assign gclk =
clk & en`: clock generati) sia come cella (`seq.clock_gate`): vedi D12.

**D6. Reset asincrono da porta, anche attivo basso.** Si accetta `comb.xor(porta, 1)` come reset attivo basso
(oggi fermato da S8c-bis), **solo nella forma `negedge porta`** nel sorgente. Lo stesso MLIR viene anche da
`wire rst = ~rst_n; always @(posedge clk or posedge rst)`, e lì Verilator compilato con `--public-flat-rw` resetta
già al primo `eval`, senza fronte di `rst_n`, mentre senza quell'opzione non resetta (2.500 tick diversi su 2.500
con lo schema qui sotto, RIPORTATO, revisore esterno giro 5): la risposta di Verilator dipende da un'opzione, quindi
non c'è un risultato unico da copiare. Regola (sesto giro): sulla strada Verilog il convertitore legge nell'albero
`--json-only` di Verilator (che legge già per Q2d-Q2g) la lista di sensibilità del blocco del registro, trovata
con (riga, colonna) nel testo unico preprocessato, come fa Q2g (l'albero numera le righe di quel testo: per esempio
`wptr_full.v` r. 27 diventa la riga 162, e su una riga possono stare registri con forme diverse; RIPORTATO,
plan-eng-review giro 6); la porta si riconosce da `direction INPUT` (nel FIFO le porte `input wire` hanno
`varType WIRE`); con 0 blocchi o più di uno la conversione si ferma; accetta il reset attivo basso solo se è `negedge` di una
porta di ingresso, e **ferma con un messaggio** ogni altra forma (`posedge` di un filo negato, logica). Sulla strada
FIRRTL l'albero di Verilator non c'è e Chisel scrive il reset attivo basso come filo negato: lì resta solo il reset
attivo alto da porta, come oggi. Il FIFO pubblico di T6 usa la forma `negedge` (`sync_r2w.v` r. 20, `sync_w2r.v` r. 20,
`wptr_full.v` r. 27 e 52, `rptr_empty.v` r. 29 e 50, MISURATO con grep). Valore V costante come oggi. Limite scritto: un ingresso di reset asincrono cambia solo all'inizio di un tick **attivo**;
un impulso fra due tick attivi non esiste nel modello (in Verilator resetta: 374 cicli diversi su 400, RIPORTATO,
plan-eng-review giro 1). Il guscio (D10) e il banco controllano questo limite e si **fermano con un errore** se un
reset asincrono cambia fuori da un tick attivo.
**Tick 0 (corretto dopo il giro 1):** in Verilator le porte partono da 0, quindi `rst_n = 0` all'avvio è un reset
già attivo **senza fronte**, e Verilator non resetta finché non arriva un fronte di clock; lo schema di oggi resetta
subito (20.000 tick diversi su 20.000, RIPORTATO, revisore esterno giro 1). Correzione (provata con 0 differenze dal revisore esterno
del giro 1 con un registro "R del tick prima", e nella forma qui sotto dalla plan-eng-review del giro 2: 85 corse
contro Verilator, reset attivo basso partito a 0, impulsi a caso ai tick attivi, due clock con salita e discesa,
RIPORTATO): per ogni reset R che può partire attivo senza fronte (attivo basso, valore di R prima del tick 0 = 1)
un registro `interno` `Rp` con `next = R` (R del tick prima, iniziale = 1): `e_ora = R and not Rp` (il reset
arriva con un fronte in questo tick); lettura `mux(e_ora, V, q)`; `next = mux(e_ora, V, mux(en_D, mux(R, V, d), q))`.
Dopo il tick del fronte `q` vale già V e resta V finché R è alto (ai fronti di clock `mux(R, V, d)`), quindi non
serve un secondo registro: il revisore esterno del giro 4 ha misurato 0 differenze in 60 corse con il registro `e`
tolto (prima c'era `e_ora = R and (not Rp or e)`). Per un reset attivo alto da porta (valore prima del tick 0 = 0) `e_ora = R` sempre, quindi lo schema resta
quello di oggi e l'uscita v0 non cambia. **Condizione:** clock e porte di reset valgono 0 prima del tick 0 (come in
Verilator). Limite scritto: la regola del tick 0 copia Verilator con le opzioni del banco; per la forma `negedge`
T5 la prova anche senza `--public-flat-rw` (una seconda compilazione solo per questo confronto; senza l'opzione
VPI non vede lo stato, quindi lì si confrontano solo le uscite; il giro 6 ha misurato 0 differenze in 72 + 72 corse
con e senza l'opzione) e, se le due
compilazioni non danno lo stesso risultato, anche questa forma si ferma quando il reset può essere attivo prima del
primo fronte. Se un banco o il guscio mettono un reset a 1 prima del tick 0, lo schema sbaglia (6.000 differenze,
RIPORTATO, giro 2): il guscio (D10) lo controlla e si ferma con un errore.

**D7. Correzione del controllo Q5 nella v0** (buco trovato al passo 1: 5 design accettati e sbagliati in silenzio).
Controllo rovesciato: una variabile scritta con `=` in un blocco con fronte, direttamente o in una funzione o task
chiamati da lì, si accetta solo se nessun'altra parte del design la nomina. Si cambia `converti.py`
(`bloccanti_letti_da_altri_blocchi`), con test sui 5 file × 2 varianti di `controesempi/` più un generatore di casi
a caso; prova che i test della fase 1 passano e che il `.fnx` di PicoRV32 è uguale prima e dopo. Piano B: fermare
ogni `=` su una variabile che sopravvive al blocco (più severo).

**D8. Interprete2 (giudice indipendente).** Simula la v2 direttamente, senza passare da `abbassa.py`: a ogni tick
attivo calcola tutto dai valori di inizio tick, poi aggiorna solo registri e memorie dei domini con un fronte; reset
asincrono con priorità e con la regola del tick 0 di D6 (stato `Rp` per ogni reset attivo basso), scritta a
parte da quella di `abbassa.py` (non la stessa funzione: è il secondo modo). Tre modi che devono dare lo stesso risultato: Verilator; Interprete2 sulla v2; interprete
v0 (non cambiato) sul `.fnx` abbassato.

**D9. Banco a più clock con Verilator.** Sottoclasse di `ModelloVerilator`: i clock oltre al primo passano come
ingressi di 1 bit (così `compila()` non cambia); `__init__` (che fa già un `eval`, `verilator.py` r. 110-111),
`valuta()` e `fronte()` riscritti. Copia 0 (porte a 0 all'avvio, come il modello): primo `eval` con tutti i clock e
gli ingressi a 0. Copia 1 della regola P1 (`rand_reset` 1, porte a 1 all'avvio): portare clock e reset a 0 dà fronti
falsi (discese e reset attivi bassi al primo `eval`, MISURATO dai revisori del giro 2), e la sua maschera può
nascondere un errore nella finestra in cui lavora il tick 0 di D6 (giro 3: un guasto messo apposta non si vede).
Quindi **nel banco di N5 il confronto è stretto con la copia 0 a ogni tick** (nessuna maschera P1): FNX-IR e la copia
0 partono tutti e due con registri e memorie a 0 (`--x-initial 0`), quindi un bit diverso è un errore. Sui chip di
prova di N5 il confronto stretto con la copia 0 non dà fermate false (90 corse, RIPORTATO, plan-eng-review giro 3).
Il banco di N5 ha un suo ciclo di confronto in `fnxir2/` (usa `Mappa` e `hash_stato` di `confronto.py` senza
cambiarli; `confronta()` della fase 1 applica sempre la maschera della copia 1 e quindi non si usa qui). Il banco
mette i livelli dei clock con un **suo** calcolo del calendario scritto a parte dalla formula D11 (non
`calendario.py`), così un errore di fase nel calendario si vede (giro 6: con una funzione sola, 0 differenze su 12
corse con la fase sbagliata; scritto a parte, 400 tick diversi su 400). La copia 1 resta solo come **informazione**: il banco stampa i nomi in cui la copia 1 è diversa dalla copia 0,
contati dal secondo tick attivo: sono bit che dipendono da X **oppure** registri toccati dai fronti falsi della
copia 1 al primo `eval` (giro 4: compaiono anche `q`, `ra`, `rb` per il reset falso); l'elenco non distingue i due
casi e non entra nel confronto. Se un design vero ha bit che dipendono da X e si ferma per questo, piano B: maschera P1 solo sui nomi
senza reset asincrono, con il limite scritto. I guasti messi apposta del banco (T4) comprendono: fronte perso al
primo tick attivo, reset senza fronte (anche quando il primo tick attivo non è il tick 0, con fasi ≥ 1), `Rp`
aggiornato male in D6 (con stimoli in cui il reset è attivo al primo tick attivo: con il reset già tolto al primo
tick i guasti di `Rp` non si vedono, 0 su 18 contro 18 su 18, giro 6), fase sbagliata nel calendario, e il registro con valore iniziale e reset attivo basso del revisore esterno
del giro 3 (con il confronto stretto il giro 4 ha visto i guasti di allora, 132 corse senza fermate false; il giro 5
ha visto i 4 guasti di `Rp`, 330 corse senza fermate false; RIPORTATO). A ogni
tick base **reale** (anche quelli non attivi, perché una discesa non usata non deve sparire) si
mettono i livelli dei clock e si chiama `eval`; gli ingressi cambiano solo all'inizio di un tick attivo, prima dei
fronti, in un `eval` a parte; i fronti di tutti i clock dello stesso tick cambiano nello stesso `eval`; le uscite si
leggono prima dei fronti, come oggi.

**D10. Guscio della fase 5 con più clock (regole decise da una misura, cambiato dopo il giro 4).** Il guscio non
esiste ancora (grep in `lab/`: solo le stime di `ordine-uvm/margine.py`, nessun codice). Le regole scritte nei giri
2-3 ("valori dell'`eval` del fronte", "il reset cambia solo con un fronte") sono risultate sbagliate quando il banco
del cliente cambia ingressi o reset con `<=` sul fronte, nello stesso `eval` (giro 4, RIPORTATO: fino a 18.672 tick
diversi su 20.000, e un reset attivato insieme a un fronte dà differenze in 66 corse su 66). Quindi in N5 le regole
del guscio non si scrivono a tavolino: **T10 le misura** con il banco D9 contro Verilator, una per ogni forma di
banco: (a) ingressi cambiati in un `eval` prima del fronte (la forma del banco D9: 0 differenze, giro 4);
(b) ingressi cambiati con `<=` sul fronte, nello stesso `eval` (in Verilator i blocchi del chip leggono ancora i
valori vecchi: si prova se valgono come ingressi del tick dopo); (c) reset attivato o tolto insieme a un fronte usato;
(d) reset cambiato fra due tick attivi, una o più volte; (e) fronti di due clock dello stesso tick in due `eval`
diversi; (f) ingressi cambiati dal banco C++ nello stesso `eval` del fronte; (g) clock fatto dentro il banco (per
esempio diviso con `<=`). **Ogni forma si misura con due banchi:** quello C++ di D9 e un banco SystemVerilog che
istanzia il chip e lo guida con `<=` (come sarà il guscio, `PIANO-v4.md` r. 444): con le stesse porte nello stesso
`eval`, un ingresso cambiato dal C++ e uno cambiato con `<=` da un banco SystemVerilog non danno lo stesso valore
(RIPORTATO, plan-eng-review giro 5), quindi una regola vale solo se torna nei due. Ogni forma diventa una regola provata (0 differenze su più semi) oppure una **fermata con errore** del
guscio. Forma del guscio da provare in T10 (giro 6, RIPORTATO): un modulo SystemVerilog che **campiona gli ingressi
nel suo `always @(posedge ...)`** del clock del tick e scrive le uscite con `<=`; è risultato giusto nelle tre
forme provate (ingressi cambiati dal C++, con `<=` e con `=` dal banco SV), mentre un guscio che guarda gli `eval`
o scrive le uscite con `=` sbaglia (un ingresso cambiato con `=` dà il contrario della forma (b); un monitor dopo
`#0` legge un valore sbagliato). T10 misura anche (h) ingressi cambiati con `=` sul fronte e (i) un monitor del
banco che legge le uscite dopo `#0`. Il guscio controlla anche il calendario di `--clock` e che clock e reset
valgano 0 prima del tick 0. **Le forme di banco che T10 non prova non si possono riconoscere tutte dal guscio:**
la tabella delle forme provate va nel contratto v2 e nella documentazione per il cliente come limite. Uscita di T10: tabella delle forme con il risultato misurato, regole nel contratto v2, funzione
`tick_da_fronti()` provata nel banco. Il guscio vero si costruisce nella fase 5.

**D12. Porte di clock con abilitazione: solo la cella a latch di rocket-chip (decisione di Mirco, 18/12 12:46
UTC).** firtool 1.165 non scrive il Verilog della cella: lascia un'istanza `EICG_wrapper` che il cliente deve dare
(MISURATO dai revisori del giro 2: `grep -c "module EICG_wrapper"` = 0). Con una cella a latch (come quella di
rocket-chip) lo schema "abilitazione letta a inizio tick" dà 0 differenze; con una porta AND 409-4.497 tick diversi;
con un flip-flop 1.268-1.328 (RIPORTATO, giro 2). Quindi: strada FIRRTL, opzione `--cella-clock-gate FILE`; il
convertitore accetta `seq.clock_gate(clk, en[, test_en])` solo se `FILE` è byte per byte il `EICG_wrapper.v` di
rocket-chip a un commit fissato (controllo con sha256), e lo stesso file va a Verilator; altrimenti si ferma con un
messaggio. Dominio del registro: quello di `clk` con abilitazione in più `en or test_en` letta a inizio tick
(in `abbassa.py`: `en_D and (en or test_en)`; in Interprete2 scritto a parte). Sulla strada Verilog la cella
scritta a mano è logica o latch sul clock: si ferma, come oggi. Prova in T5b contro Verilator con il banco D9.

## Lavori, stime e motivi (stime da senior, STIMATO)

| # | Lavoro | Stima | Motivo |
|---|---|---|---|
| T1 | `Fnx2`, testo v2, lettore stretto, contratto `contratti/FNX-IR-v2.md` | 1 g | come la v0, più 3 righe nuove |
| T2 | `Convertitore2`: domini per registro, porta di memoria e ritardi; `--clock`; negedge; fermate D5 | 1,5-2 g | il convertitore v0 chiama `_usa_clock` in 5 punti; domini anche nei registri di ritardo |
| T3 | `abbassa.py` (D3) | 0,5-1 g | logica semplice, ma tick attivi e memorie vanno provati |
| T4 | `Interprete2`, `calendario.py` e banco Verilator a più clock (D8, D9, D11), confronto stretto con la copia 0 e i guasti messi apposta di D9 | 1,5-2 g | il banco della fase 1 si usa da fuori; +0,5 g per il tick 0 (revisioni giri 1 e 2) |
| T5 | Reset attivo basso e discesa (D6, D2): registro `Rp`, controllo degli impulsi fuori tick, lettura della forma `negedge` nell'albero di Verilator per reset e clock, prova con e senza `--public-flat-rw` | 0,75-1 g | piano 0,5 g, più tick 0 e forma trovati in revisione |
| T5b | Porte di clock con abilitazione con la cella di rocket-chip (D12): controllo del file, dominio con abilitazione, prova contro Verilator (strada FIRRTL) | 0,5 g | decisione di Mirco; stima della card |
| T6 | Prove contro Verilator: chip nostro (2-3 clock, negedge, memoria fra domini, reset attivo basso) e `dpretet/async_fifo` (2 clock, reset attivi bassi), 3 modi (D8), rapporti diversi (1:1, 1:2, 2:3) | 1,5-2 g | come da piano (3-4 g per T4+T6) |
| T7 | Misura del costo: istruzioni in più per le abilitazioni sul chip nostro e sul FIFO (compilatore della fase 2 usato da fuori) | 0,25 g | "costo nascosto da misurare" in CONTROLLO.md |
| T8 | Uguaglianza v0: chip a un clock danno lo stesso `.fnx` (test della fase 1, PicoRV32) | 0,25 g | D1 |
| T9 | Correzione Q5 (D7) | 0,5-1 g | nuovo, nato al passo 1 |
| T10 | Guscio con più clock (D10): misura delle 9 forme con banco C++ e banco SystemVerilog, guscio che campiona nel suo `always`, tabella dei limiti | 1-1,5 g | il guscio non esiste; le regole si misurano (giri 4-5); piano 0,5-1,5 g |
| T11 | gstack e revisore (questo piano, codice, risultati) | 1,5 g | come da piano |
| | **Totale** | **10,75-14 g, 0 €** | piano: 8,5-11,5 g (con T10 a 0,5-1,5 g); in più: T9 +0,5-1 (nuovo), T4 +0,5, T5 +0,25-0,5, T10 +0,5 / +0 (revisioni), T5b +0,5 (porte di clock con abilitazione, che nel piano non avevano una riga a parte) |

Ordine: T1 → T2 → T3 → T4 → T5 → T5b → T6 → T7, T8; T9 in mezzo (non dipende dagli altri); T10 dopo T6.
T6 prova anche fasi diverse da 0 (fino a PERIODO/2 - 1; FASE ≥ PERIODO/2 deve dare l'errore), L = 1 (rapporto 1:1)
e reset attivo basso partito a 0.

## Piani B

- **T2/T3 non tornano esatti su un rapporto:** si restringe la v1 ai rapporti provati (es. solo 1:N) e il resto si
  ferma con un messaggio.
- **`dpretet/async_fifo` si ferma per un'altra forma non supportata:** secondo design pubblico a due clock
  (FIFO asincrono di `alexforencich/verilog-axis` o di ZipCPU, da scegliere guardando licenza e forme), poi un
  terzo; se nessuno passa, lo si scrive come fallimento di T6 con le forme che mancano.
- **Il costo delle abilitazioni (T7) è alto:** si misura quanto e si propone a Mirco un'abilitazione nel motore
  (cambia ISA e compilatore, quindi fuori da N5).
- **D7 ferma design veri:** piano B di D7.
- **Ultima opzione:** spedire la v1 con un clock base più reset attivo basso e i limiti scritti.

## Rischi da guardare nella revisione

1. Ordine dei fronti nello stesso tick (salita di A e discesa di B insieme): nel modello tutti leggono i valori di
   inizio tick; in Verilator i due clock cambiano nella stessa `eval` (stessa cosa se nessun clock è generato).
2. Memorie lette in un dominio e scritte in un altro: la lettura `memr` vede lo stato di inizio tick; le porte con
   latenza ≥ 1 hanno ritardi nel dominio della porta.
3. La duplicazione di `_scrivi_porte`/`_porta_lettura` va evitata: domini assegnati con una pila dentro i metodi
   sovrascritti, perché `val()` è ricorsivo e una porta può convertirne un'altra a metà.

## Revisioni del progetto

- Giro 1: skill gstack `plan-eng-review` (completa, a mano, `gstack/13-plan-eng-review-progetto.md`): **non pulito**,
  1 alto (banco: la seconda copia di Verilator perde il primo fronte), 3 medi (`areset` contro l'ordine del testo;
  porte di clock con abilitazione uscite senza dirlo; impulso di reset fra due tick attivi), 4 bassi (L = 1; somma
  delle stime; 5 punti di `_usa_clock`; numero di file). Revisore esterno (`gstack/14-revisore-esterno-progetto.md`):
  **non pulito**, 2 alti (reset attivo basso già attivo al tick 0; fase ≥ PERIODO/2 al tick 0), 2 bassi (L = 1;
  frasi su `confronta()`, 5 punti, numero di file); `misura_q5.sh` pulito con 1 medio (uno strumento rotto che esce con
  0 dava "FERMATO", corretto: "FERMATO" solo con il messaggio del controllo Q5). Tutti e due hanno provato a mano la
  trasformazione D3 contro Verilator: **0 differenze** (15 e 18 corse; rapporti 1:1, 1:2, 2:3; salita e discesa;
  memoria fra domini; reset). Correzioni: D2 calendario (D11), `areset` in una sezione dopo le `next`, D6 tick 0 e
  impulsi fuori tick, D9 livelli prima del primo `eval` e guasti al tick 0, D12 porte di clock con abilitazione, L = 1,
  stime rifatte.
- Giro 2: `plan-eng-review` (`gstack/15-plan-eng-review-progetto-giro2.md`): **non pulito**, 2 alti (un clock a 1
  prima del primo `eval` dà una salita in Verilator; la copia P1 parte con le porte a 1 e ha fronti falsi), 2 medi
  (reset a 1 prima del tick 0; cella del clock gate non scritta da firtool), 3 bassi (somma; regola del tick 0 non
  data a Interprete2 e citazione; `__init__` fa già un `eval`). Revisore esterno
  (`gstack/16-revisore-esterno-progetto-giro2.md`): **non pulito**, 2 alti (gli stessi due: fronti falsi al primo
  `eval`; cella del clock gate), 1 medio (reset a 1 prima del tick 0), 1 basso (`__init__`); `misura_q5.sh` pulito.
  Tutti e due: lo schema D3/D6/D11 dà 0 differenze contro Verilator (24 e 85 corse) quando Verilator parte davvero
  dai livelli del modello. Correzioni: FASE < PERIODO/2 e clock a 0 prima del tick 0; tick 0 confrontato solo con
  la copia 0; il guscio si ferma se un reset non è 0 prima del tick 0; porte di clock con abilitazione fuori dalla
  v1 (D12); regola del tick 0 in Interprete2; somma rifatta.
- Giro 3: `plan-eng-review` (`gstack/17-plan-eng-review-progetto-giro3.md`): **pulito**, 2 medi ("tick 0" invece
  di "primo tick attivo"; la maschera P1 nasconde un guasto nella finestra del reset), 2 bassi (frase su
  `--public-flat-rw`; D12 senza il sì di Mirco). Revisore esterno (`gstack/18-revisore-esterno-progetto-giro3.md`):
  **non pulito**, 1 alto (con il tick 0 tutto stretto `mai_stretti` è sempre vuoto e un guasto di 597 cicli non si
  vede), 1 medio (guscio: valori dell'`eval` del fronte e impulsi di reset fra due `eval`). Correzioni: confronto
  stretto con la copia 0 a ogni tick, copia 1 solo come informazione, guasti nuovi in T4, D10 riscritto, frase di
  D2, domanda a Mirco su D12.
- Giro 4: `plan-eng-review` (`gstack/19-plan-eng-review-progetto-giro4.md`): **non pulito**, 1 alto (la regola D10
  "reset solo con un fronte" è rovesciata: 66 corse su 66), 1 medio (clock dello stesso tick in `eval` diversi), 2
  bassi (elenco della copia 1 non solo X; testo vecchio sul "tick 0" in D9 e T4). D9 regge: 132 corse senza fermate
  false, tutti i guasti messi apposta visti, l'alto del giro 3 chiuso. Revisore esterno
  (`gstack/20-revisore-esterno-progetto-giro4.md`): **non pulito**, 1 alto (D10: banco UVM con `<=` sul fronte, fino a
  18.672 tick su 20.000), 1 basso (il registro `e` di D6 non serve: 0 differenze senza). Lo schema D3+D6+D11 regge:
  0 differenze in 60 corse. Correzioni: D10 riscritto come misura (T10) delle 5 forme di banco, con regola provata o
  fermata per ognuna; `e` tolto da D6; clock dello stesso tick nello stesso `eval` in D9; testi sistemati; stime.
- Giro 5: `plan-eng-review` (`gstack/21-plan-eng-review-progetto-giro5.md`): **non pulito**, 1 alto (T10 misura solo
  con il banco C++, ma il guscio è un modulo SystemVerilog: un ingresso cambiato con `<=` da un banco SV e un clock
  diviso nel banco danno risultati che le forme (a)-(e) non coprono), 1 basso (citazione del giro 4 sui guasti di
  `Rp`; il fatto è vero, misurato al giro 5). D6 senza `e`: 0 differenze in 330 corse; D9: 0 fermate false in 330.
  Revisore esterno (`gstack/22-revisore-esterno-progetto-giro5.md`): **non pulito**, 1 alto (reset attivo basso
  scritto come `wire rst = ~rst_n; posedge rst`: stesso MLIR di `negedge rst_n`, ma Verilator con
  `--public-flat-rw` resetta già al primo `eval`: 2.500 tick diversi su 2.500; senza quell'opzione non resetta).

## Stato dopo 5 giri (non pulito: fermo e chiedo a Mirco, regola di CLAUDE.md; Mirco ha scelto il sesto giro, 18/12 12:45 UTC)

Restavano 2 alti, ognuno con la correzione proposta; **applicate per il sesto giro in una forma diversa da
quella scritta qui sotto** (D6 attuale: solo la forma `negedge porta`, le altre si fermano; T10: forme (a)-(i)):
1. **T10 (guscio):** aggiungere le forme (f) ingressi cambiati dal C++ nello stesso `eval` del fronte e (g) clock
   fatto dentro il banco, e misurare ogni forma anche con un banco SystemVerilog (come sarà il guscio), non solo con
   il banco C++. Costo +0,25-0,5 g (STIMATO, rapporto 21).
2. **D6 (tick 0 del reset attivo basso):** Verilator stesso dà due risposte diverse per lo stesso MLIR, secondo
   come è scritto il reset e secondo l'opzione `--public-flat-rw`. Correzione: il convertitore legge la forma
   nell'albero `--json-only` di Verilator (lo legge già per altri controlli) e sceglie `Rp` iniziale 1 per
   `negedge rst_n` e 0 per `posedge (~rst_n)`; la forma di firtool (Chisel) si prova a parte; ogni forma non provata
   si ferma con un messaggio. In più il limite si scrive: prima del primo fronte del dominio, un registro con reset
   attivo basso già attivo all'avvio può differire da un Verilator compilato con altre opzioni. Costo +0,25 g
   (STIMATO).
Il cuore del piano (D3, D6 con `Rp`, D9, D11) ha dato 0 differenze contro Verilator in tutti i giri (fino a 330
corse per giro, RIPORTATO dai revisori).
- Correzioni per il sesto giro (sì di Mirco, 18/12 12:45 UTC): D6 accetta il reset attivo basso solo nella forma
  `negedge porta` letta nell'albero di Verilator, ferma le altre, prova con e senza `--public-flat-rw`; T10 con le
  forme (f) e (g) e con un banco SystemVerilog accanto a quello C++; citazione dei guasti di `Rp` sistemata; stime.
- Giro 6: `plan-eng-review` (`gstack/23-plan-eng-review-progetto-giro6.md`): **non pulito**, 1 alto (T10: un guscio
  che guarda gli `eval` o scrive con `=` sbaglia; manca una regola per le forme fuori tabella), 1 medio (D6: il blocco
  non si trova con file e riga), 3 bassi (stimolo dei guasti di `Rp`; sezione "Stato" vecchia; senza
  `--public-flat-rw` VPI non vede lo stato). D6 `negedge` con `Rp`: 0 differenze in 72 + 72 corse con e senza
  l'opzione; la forma `posedge` di un filo negato giustamente fermata. Revisore esterno
  (`gstack/24-revisore-esterno-progetto-giro6.md`): **non pulito**, 1 alto (`seq.clock_inv` sulla strada FIRRTL:
  firtool scrive `~clock`, 2.000 tick diversi su 2.000 con `--public-flat-rw`), 1 medio (calendario unico: il banco
  non vede un errore di fase), 2 bassi (blocco per nome/posizione; `confronta()` applica sempre la maschera).
  Correzioni: discesa solo `negedge porta` e fermata sulla strada FIRRTL; blocco per (riga, colonna) del testo
  preprocessato; calendario del banco scritto a parte; ciclo di confronto proprio di N5; guscio che campiona nel suo
  `always` e forme (h)-(i); stimoli dei guasti; D12 con la cella di rocket-chip (decisione di Mirco); stime.
- Dopo il giro 6 (non pulito, correzioni applicate) Mirco ha scelto "No, parto con il codice" (18/12 13:07 UTC): il
  progetto resta **non pulito** al giro 6; i punti aperti si decidono con i test contro Verilator di T4-T10 (regola
  del progetto: "i punti aperti non si decidono con un'altra revisione ma con un test o una misura").

## Scelte prese scrivendo il codice (deciso da Claude, da rivedere)

- T1: il dominio sta in una riga `dom %REG DOMINIO [%PORTA]` dopo le `next`, non nella riga `reg` (D2): la riga
  `reg` viene prima delle operazioni e la porta di clock (D12) è un'operazione. `areset %REG %R %V %E` ha anche E
  ("reset arrivato con un fronte", D6). Il registro `Rp` di D6 è scritto **nel testo v2** come registro `interno`
  di dominio nuovo `*` (ogni tick attivo), non tenuto a parte dentro Interprete2 (D8): così abbassa.py e
  Interprete2 non hanno una regola del tick 0 nascosta; il giudice indipendente della regola resta Verilator
  (copia 0). Contratto: `docs/rtl-fpga/contratti/FNX-IR-v2.md`.
- T4/T7: 2×PicoRV32 si ferma nel confronto stretto su un bit che dipende da X (`A/alu_out_0_q`): usato il piano B
  P1 di D9 (opzione `--maschera-p1` di `prova2.py`, solo per quel chip; gli altri chip senza maschera).
- T5b: il file `EICG_wrapper.v` di rocket-chip non entra nel repo: i test lo scaricano al commit fissato e
  controllano lo sha256 (è un file di terzi; il convertitore lo vuole byte per byte).
- T7: la forma "maschera" delle abilitazioni costa uguale o più istruzioni della forma `eq` di D3: resta `eq`.
- T10: il guscio di prova campiona un tick dopo il tempo 0 (`t_zero` = un tick base) perché al tempo 0 il suo
  `always` non aspetta ancora (corsa del tempo 0 in Verilator `--timing`); la regola "valore, non ordine delle
  righe" per la forma (h). Risultati in `RISULTATI-n5.md`.
- T4 (scostamento da D8, scritto dopo il giro 1 dei revisori del codice): Interprete2 non ha un suo stato `Rp` né
  una regola del tick 0 scritta a parte: usa la E e il registro `Rp` che il convertitore scrive nel testo v2, come
  `abbassa.py`. Quindi Interprete2 e `abbassa.py` non sono due modi indipendenti per la regola del tick 0: il
  giudice indipendente di quella regola è solo Verilator (copia 0, con e senza `--public-flat-rw` in T5), e i guasti
  di `Rp` ed E messi apposta (T4) mostrano che il banco li vede.
- Giro 1 dei revisori del codice: memoria scritta da due clock e blocchi lasciati come `llhd.process` ora si fermano
  con un messaggio che dice il motivo (prima "nome ripetuto" e "porta non usata").
- T5 (scostamento da D6, scritto dopo il giro 2 dei revisori del codice): D6 dice "con 0 blocchi o più di uno la
  conversione si ferma"; `converti2` accetta più blocchi alla stessa posizione (per esempio lo stesso modulo
  istanziato più volte) se hanno tutti la stessa forma (`negedge porta` o `posedge`, sulle porte di ingresso, con lo
  stesso numero di discese), e si ferma se sono diversi o se non ce n'è nessuno. Prova del revisore del giro 1
  (`gstack/25-review-codice.md`): modulo con discesa e reset attivo basso istanziato due volte, 6 corse, 0
  differenze.
- Giro 2 dei revisori del codice: Q5 conta come "scritta con `=`" ogni riferimento in scrittura che non sta a
  sinistra di un `<=` (anche argomenti `output` di funzioni); il guscio di prova scrive un contatore aggiornato con
  `<=` in ogni riga F per vedere i fronti arrivati dopo le `<=`.
- Giro 3 dei revisori del codice: in Q5 sono blocchi con fronte anche quelli con il fronte nel corpo (`always begin
  @(posedge clk); ... end`, `initial forever @(posedge clk)`); una scrittura dentro il lato sinistro di un
  assegnamento in un blocco con fronte (`mm[k++] <= ...`) si ferma sempre (c'era già prima di N5: 6.320 differenze
  su 10.000 cicli anche con k usata solo nel suo blocco); il guscio ricava il valore iniziale di ogni reset dalla
  prima riga R (ogni riga è un cambio) e conta un valore iniziale 1 come un cambio prima del primo tick attivo.
- Giro 4 dei revisori del codice: in Q5 si ferma anche una scrittura dentro un argomento di una funzione o task in un
  blocco con fronte (`setv(mm[k++], v)`, c'era già prima di N5: 6.258 differenze su 10.000 cicli al seme 7); il
  guscio scrive in righe `V` i valori iniziali degli ingressi che non sono reset (prima li supponeva 0); un reset
  attivo alto a 1 dalla dichiarazione si ferma solo se vale ancora 1 al primo campionamento senza un cambio visto
  (prima si fermava anche quando tornava a 0 in tempo, con il modello giusto); il controllo del registro scritto da
  più blocchi usa insiemi (prima il tempo cresceva col quadrato dei registri).
- Giro 5 dei revisori del codice (correzioni dopo il sì di Mirco del 19/12, "Sì, correggo e sesto giro"): in Q5 si
  ferma ogni `++`/`--` che scrive 1 bit (circt-verilog 1.165 toglie la scrittura; riconosciuto dall'albero di
  Verilator dopo V3LinkJump) e ogni assegnamento usato come espressione in un blocco con fronte; i limiti di tick
  attivi e periodo comune sono scritti come fermate di `abbassa.py`; il registro tolto da circt-verilog (senza valore
  iniziale, costante dopo il reset) è scritto come limite nel contratto.
- Giro 6 dei revisori del codice (correzioni dopo il sì di Mirco del 19/12, "Sì, correggo e settimo giro"): in Q5
  gli assegnamenti usati come espressione si fermano in tutto il design (non solo nei blocchi con fronte) e si ferma
  ogni funzione o task che scrive una variabile non sua.
- Giro 7 dei revisori del codice (dopo il sì di Mirco del 19/12, con la prova a caso prima del giro 8): in Q5 si
  ferma una variabile scritta con `<=` e anche con `=` nello stesso blocco con fronte; prova a caso
  `lab/rtl-fpga/n5-clock/fuzz/fuzz_n5.py` (migliaia di moduli con i costrutti dei giri 5-7, due clock, reset alto e
  basso, contro Verilator nei modi v2 e v0): ogni differenza silenziosa diventa una fermata.
- Giro 8 dei revisori del codice (19/12; i due revisori puliti): la prova a caso della revisione gstack ha trovato
  una differenza silenziosa, il registro senza valore iniziale con reset asincrono che circt-verilog toglie (era un
  limite scritto nel contratto). Per la condizione di Mirco ("0 differenze silenziose") ora si ferma; la prova a caso
  ha questi registri nella grammatica, e con loro ha trovato lo stesso buco anche senza reset (`if (c) r <= 4;`):
  si ferma ogni registro senza valore iniziale che circt-verilog sostituisce con una costante diversa da 0 (deciso da
  Claude, da rivedere; i registri sostituiti con 0, come in PicoRV32, sono giusti e passano).
- Rilettura del giro 8 (non pulita, 2 alti) e correzioni prima del giro 9 (Mirco 20/12: "Sì, correggo e giro 9"): il
  registro sparito si cerca nel suo modulo (e in ogni hw.module che ne viene per i parametri) con il nome di
  circt-verilog, non nel testo intero; il controllo vale anche per tipi packed, enum e variabili di stato scritte con
  `=`; la sonda usa il valore iniziale 1 (e 0 se serve) con una conversione di tipo; si ferma anche la memoria senza
  valore iniziale scritta solo con costanti; la prova a caso ha sotto-moduli con nomi uguali, tipi packed, variabili
  di stato con `=` e memorie.
- Giro 9 non pulito (2 alti per revisore, già presenti prima: interface, funzione con argomento `output`, memorie in
  altre forme). Decisione di Mirco del 20/12 (card): "Cambio metodo e giro 10". Il convertitore scrive 0 in ogni
  registro semplice senza valore iniziale (come la copia 0 di Verilator), in copie dei file con le stesse righe;
  memorie senza valore iniziale che circt-verilog non tiene come memoria e registri di interface senza valore
  iniziale si fermano. Effetto su PicoRV32: 8 registri in più che valgono sempre 0 (prima circt-verilog li toglieva),
  uguale a Verilator per tutto il firmware. Lo stop di classe per le memorie è più stretto di "ferma tutte le memorie
  senza valore iniziale" (che fermerebbe ogni memoria, anche quella di PicoRV32, perché il valore iniziale di un array
  è già vietato da Q2d): si ferma la memoria che circt-verilog non tiene (deciso da Claude, da rivedere).
- Giro 10 non pulito (1 critico e 2 alti, nuovi, dalle copie: `;` dentro un commento, colonne spostate sulla stessa
  riga). Decisione di Mirco del 20/12 (card): "Sì, correggo e giro 11". La fine della dichiarazione si cerca saltando
  commenti e stringhe, con una direttiva in mezzo lo 0 non si scrive (resta la sonda), le posizioni del MLIR tornano
  ai file veri. Effetto su PicoRV32: `eoi` e `pcpi_insn` (porte prima di un `ifdef` nell'intestazione) tornano alla
  sonda e circt-verilog li sostituisce con 0, come prima del giro 10: 6 registri in più invece di 8.
- Giro 11 non pulito (1 critico per gstack, 1 alto per l'esterno, lo stesso: Verilator conta un commento `/* */`
  come una colonna, e con il nome dentro il commento lo 0 finiva nel commento). Decisione di Mirco del 21/12 (card):
  "Sì, correggo e giro 12". Il nome e la fine della dichiarazione si cercano in una copia senza commenti (stesse
  colonne), i nomi con escape si riconoscono, se circt-verilog rifiuta le copie si riprova senza 0 (resta la sonda),
  e D2/D6 legge la forma alla colonna giusta.
- Giro 12 non pulito (1 alto per gstack, 1 critico per l'esterno, lo stesso e nuovo: con un nome con escape o dato da
  una macro la ricerca del nome sulla riga pulita metteva lo 0 su un'altra variabile). Decisione di Mirco del 21/12
  (card): "Torno al ripiego del giro 11". La ricerca sulla riga è tolta: se la colonna di Verilator non si può usare,
  lo 0 non si scrive e decide la sonda (più fermate, meno forme accettate).
- Giro 13 non pulito (3 critici, già presenti dal giro 10: `ifdef VERILATOR`, `line, macro su due righe; la posizione
  data da Verilator non è quella del testo che legge circt-verilog). Decisione di Mirco del 22/12 (card): "Correggo
  alla radice e giro 14", con la regola "Il giro 14 è l'ultimo. Se non è pulito, passa a C" (C: niente zeri, si torna
  alla sonda con gli stop di classe di memorie e interface). Correzione: controllo nel testo di circt-verilog che ogni
  0 sia arrivato al suo registro, se no sonda.
- Giro 14 non pulito (gstack 1 critico: D6 aggirato con due `line, dal giro 12; revisore esterno 1 critico: con tipi
  a 2 stati e `line o macro lo 0 finiva dentro un blocco e il controllo del giro 14 non lo vedeva). Per la regola di
  Mirco: piano C, deciso da Claude senza nuova domanda. Niente 0 scritti nei file, tutti i registri senza valore
  iniziale alla sonda del giro 9 (con il controllo che il valore della sonda arrivi), stop di classe di memorie e
  interface tenuti; D2/D6 usano solo i blocchi della variabile con il nome del registro.
