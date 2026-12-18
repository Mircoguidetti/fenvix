# N5: più clock e reset asincrono (U6) — risultati del codice (18/12/2026)

Progetto: `PROGETTO-n5.md` (non pulito al giro 6; Mirco: "No, parto con il codice", 18/12 13:07 UTC, i punti aperti
si decidono con i test contro Verilator). Contratto: `docs/rtl-fpga/contratti/FNX-IR-v2.md`. Codice:
`lab/rtl-fpga/n5-clock/` (`fnxir2/`, `guscio/`, `q5/`). Strumenti: `bash lab/rtl-fpga/installa.sh` poi
`source /home/claude/strumenti/ambiente.sh` (circt-verilog e firtool 1.165, Verilator come in fase 1).

Etichette: MISURATO = rifatto da un programma salvato qui, con il file del risultato accanto; STIMATO = calcolo o
giudizio; RIPORTATO = detto da altri (revisori, fonti) e non rifatto qui.

## Cosa ha verificato / cosa NON ha verificato

Verificato (MISURATO, programmi e risultati in `lab/rtl-fpga/n5-clock/`):
- FNX-IR v2 (testo, lettore stretto, calendario), convertitore v2, abbassamento a v0, interprete v2: contro Verilator
  (copia 0, confronto stretto di tutti i registri e memorie a ogni tick attivo) nei due modi "v2" (Interprete2) e
  "v0" (interprete della fase 1 sul `.fnx` abbassato), su 4 chip: `due.v`, `tre.v`, `cg2.fir` (nostri),
  `dpretet/async_fifo` (pubblico, commit 606b27e), più 2×PicoRV32 su due clock con la maschera P1 (piano B di D9).
- Che il banco veda gli errori: 30 casi con guasti messi apposta, tutti visti (`risultato_test_guasti.txt`).
- Costo delle abilitazioni in istruzioni FNX-W (compilatore della fase 2 usato da fuori, non cambiato).
- Chip a un clock: stesso `.fnx` di prima (PicoRV32 sha256 identico) e test della fase 1 uguali prima e dopo.
- Correzione Q5 del convertitore v0 (D7): 10 controesempi su 10 fermati, 300 casi casuali senza risultati sbagliati.
- Guscio (T10): 11 forme di banco (8 SystemVerilog, 4 C++; una forma C++ coincide per nome con una SV) misurate
  contro Verilator.

NON verificato:
- Velocità e risorse sulla FPGA: N5 non tocca compilatore né motore; nessuna prova su FPGA o su AWS (0 €).
- Chip dei clienti: i chip provati sono 4 più 2×PicoRV32; altri stili (più di 3 clock, clock gate diversi dalla
  cella di rocket-chip, reset sincronizzati a mano) non sono provati.
- Il guscio vero della fase 5: T10 prova un guscio di prova (modulo SV che campiona) e la funzione
  `tick_da_fronti()`; tempi delle uscite verso il banco del cliente e percorsi combinatori fra ingressi e uscite
  restano alla fase 5.
- La forma (h) (ingresso cambiato con `=` sul fronte) è una corsa: il guscio la ferma, ma senza fermata Verilator
  ha dato 0 differenze su questi semi; non dice che sia giusta in generale.

## 1. Cosa fa la v1 (in breve)

- Clock che arrivano da fuori, con rapporto intero e fase fissa, si dichiarano con `--clock NOME=PERIODO[@FASE]`.
  Il convertitore scrive FNX-IR v2 (un dominio per registro e per scrittura di memoria); `abbassa.py` la porta a una
  v0 con un clock solo (`fnx_clock_base`), un contatore `fnx_tick` e un'abilitazione per dominio. Verso il
  compilatore esce sempre una v0: compilatore e motore non cambiano.
- Reset asincrono attivo alto da porta, e attivo basso solo nella forma `negedge porta` (letta nell'albero di
  Verilator sui file originali); discesa del clock solo nella forma `negedge porta`.
- Porte di clock con abilitazione: solo la cella `EICG_wrapper.v` di rocket-chip (commit 052ab7b, controllo sha256),
  strada FIRRTL (decisione di Mirco D12). Il file si scarica nei test, non è nel repo.
- Si fermano con un messaggio (MISURATO in `risultato_test_converti2.txt`, 19 casi su 19 come atteso): clock
  generati dentro il chip (divisore), clock usati come dati, `clock_mux`, discesa o reset attivo basso in altre
  forme, clock non dichiarati o dichiarati e non usati, periodo dispari, fase ≥ P/2, più di 65.536 tick attivi.

## 2. Prove contro Verilator (MISURATO)

| Prova | File | Corse | Esito |
|---|---|---|---|
| Testo v2, lettore stretto, calendario | `fnxir2/risultato_test_fnx2.txt` | 24 testi + 3 modelli sbagliati + 3 calendari | 0 falliti |
| Convertitore v2, fermate | `fnxir2/risultato_test_converti2.txt` | 19 casi | 19 come atteso |
| Guasti messi apposta (fronte perso, E=R, `Rp` sbagliato in 3 modi, fase sbagliata, abilitazione spostata) | `fnxir2/risultato_test_guasti.txt` | 30 | 30 come atteso (guasti visti, versioni giuste 0 differenze) |
| `negedge` clock e reset, con e senza `--public-flat-rw` | `fnxir2/risultato_test_forme.txt` | 192 × 400 tick attivi | 0 fermate; guasto E=R visto nei due |
| Cella di rocket-chip (`cg2.fir`) | `fnxir2/risultato_test_cella.txt` | 9 | 9 come atteso; con una porta AND Verilator dà differenze e il convertitore si ferma |
| `tre.v` (3 clock: 1:1:1, 1:2:3, 2:3:5 con fasi) e `async_fifo` (1:1, 1:1 sfasati, 1:2, 2:1, 2:3, 1:5) | `fnxir2/risultato_test_t6.txt` | 108 × 1000 tick attivi | 0 fermate; 322-952 stati diversi per corsa |
| 2×PicoRV32, clka=2, clkb=6@1, maschera P1 | `fnxir2/risultato_due_pico.txt` | 3 semi × 2 modi × 1000 tick attivi | 0 differenze, 284 registri e 2 memorie confrontati |

2×PicoRV32: senza maschera il confronto stretto si ferma al seme 1 su `A/alu_out_0_q`, un bit che in Verilator dipende
da X (`'bx` nel sorgente); per questo si usa il piano B P1 scritto in D9: la maschera libera ~2,5 milioni di
bit-tick su 286 nomi (registri e memorie senza reset asincrono e non in discesa). Limite: sui nomi mascherati un
errore che si vede solo nei bit dipendenti da X non si vede. Comando: `python3 -I fnxir2/prova2.py
fnxir2/chip/due_pico.v $FNX_STRUMENTI/src-picorv32/picorv32.v --top due_pico --clock clka=2 --clock clkb=6@1
--reset a_resetn --reset b_resetn --tick 1000 --maschera-p1` (porte di reset come nel file del chip).

## 3. Costo delle abilitazioni (T7, MISURATO, `fnxir2/risultato_misura_t7.txt`)

Istruzioni FNX-W del `.fnx` abbassato contro lo stesso senza abilitazioni (compilatore della fase 2, `legalizza.py`):

| Chip | Rapporto | Tick attivi L | In più (forma `eq`) |
|---|---|---|---|
| tre (41 istr.) | 1:1:1 / 1:2:3 / 2:3:5 | 2 / 12 / 36 | +13 (32%) / +41 (100%) / +120 (293%) |
| async_fifo (88) | 1:1 / 1:2 / 2:3 / 1:5 | 1 / 3 / 5 / 6 | +0 / +21 (24%) / +26 (30%) / +29 (33%) |
| 2×PicoRV32 (4620) | 1:1 / 1:3 / 2:3 / 3 clock | 1 / 4 / 5 / 7 | +0 / +355 (8%) / +357 (8%) / +361 (8%) |

Lettura: il costo cresce con L (numero di tick attivi nel periodo comune), non con la grandezza del chip; sui chip
piccoli pesa molto, su un chip vero (2×PicoRV32) è ~8% (MISURATO su un solo chip grande: per altri chip STIMATO).
Costo in più non in istruzioni: un ciclo della v0 per ogni tick attivo, anche quando lavora un dominio solo.
La forma "maschera" (bit di una costante) costa uguale (L ≤ 2) o di più in istruzioni in tutti i casi misurati:
resta `eq` (opzione `abbassa(..., abilitazioni="maschera")` tenuta per misura).
Come arrivare a meno (STIMATO, non fatto): con L grande, abilitazioni calcolate da un contatore per clock invece di
un OR di confronti.

## 4. Chip a un clock uguali a prima (T8, MISURATO, `q5/risultato_t8_test_fase1.txt`)

Test della fase 1 prima e dopo la correzione Q5: `test_lettore` 24/24, `test_errori` 77/77, `test_banco` 16/16,
`test_albero_c0` 3/3, `test_misura` 5/5, `test_istanze` passato, `test_memorie` e `test_operazioni` con le stesse
righe finali, `test_divisore` 28×3 uguali. PicoRV32: `.fnx` con sha256 identico prima e dopo (72a19ad2…cbeb).

## 5. Correzione Q5 del convertitore v0 (T9, D7, MISURATO)

File cambiato: `lab/rtl-fpga/fase1/fnxir/converti.py` (`_conta_riferimenti`, `bloccanti_letti_da_altri_blocchi`).
Regola nuova (rovesciata): una variabile scritta con `=` in un blocco con fronte (o in una funzione o task chiamata
da lì) si accetta solo se nessun altro la nomina (filo, altro blocco, `always @*`, funzione, porta, uscita); si
ferma anche se una funzione che la nomina è chiamata da fuori.
- Controesempi del passo 1 (`prova-divisore/controesempi/`): prima 10 su 10 accettati con ~5.000 differenze
  (`risultato_q5.txt`), dopo 10 su 10 fermati con "(Q5)" (`risultato_q5_dopo_D7.txt`).
- 300 casi casuali (`q5/casi_q5.py`, seme 1): convertitore vecchio 4 accettati con risultato DIVERSO da Verilator,
  145 accettati uguali, 151 fermati; nuovo 0 diversi, 68 accettati uguali, 232 fermati.
- Costo: la regola nuova ferma 77 casi che il vecchio traduceva giusti (più stretta, scelta di D7: meglio fermarsi
  che sbagliare in silenzio). Il messaggio di errore porta in coda i consigli generici già presenti nella v0 (Q2g,
  H6-bis), che qui non servono: non cambiato perché è codice comune della fase 1.

## 6. Guscio con più clock (T10, D10, MISURATO, `guscio/risultato_misura_t10.txt`)

Chip `due.v` (clka=2, clkb=6@1; due reset, uno attivo basso), 3 semi per forma, 3000 tick base per corsa. Banco SV:
Verilator `--binary --timing`, guscio di prova (`guscio/guscio.py`: modulo SV che campiona clock, reset e ingressi
nel suo `always` e scrive un registro, poi `tick_da_fronti()` ricava i tick attivi e Interprete2 li rigioca).

| Forma del banco | Banco | Esito | Regola |
|---|---|---|---|
| (a) ingressi e reset cambiati con `=` in un istante senza fronti | SV | 0 differenze | provata |
| (b) ingressi cambiati con `<=` sul fronte | SV | 0 differenze | provata: valgono dal tick dopo |
| (c) reset cambiati con `<=` sul fronte di clka | SV | 0 differenze | provata |
| (c2) reset cambiati con `<=` sul fronte di clkb | SV | 0 differenze | provata |
| (d) impulso di reset fra due tick attivi | SV | guscio FERMATO; senza fermata il modello sbaglia | fermata |
| (e) fronti dello stesso istante in due passi (`#0`) | SV | 0 differenze | provata |
| (g) clock diviso nel banco con `<=` | SV | guscio FERMATO; senza fermata il modello sbaglia | fermata |
| (g2) clock diviso nel banco con `=` | SV | 0 differenze | provata |
| (h) ingressi cambiati con `=` sul fronte | SV | guscio FERMATO (corsa) | fermata |
| (k) `--clock` diverso dal banco | SV | guscio FERMATO | fermata |
| (i) monitor del banco che legge le uscite dopo `#0` | SV | 0 differenze; il monitor legge le uscite di prima del fronte (1500/1500) | provata, con il limite scritto |
| (a) ingressi in un `eval` prima dei fronti (D9) | C++ | 0 differenze | provata |
| (f) ingressi (non reset) nello stesso `eval` dei fronti | C++ | 0 differenze | provata |
| (e) fronti dello stesso tick in `eval` diversi | C++ | differenze | non supportata (non riconoscibile dal guscio SV: la fase 5 usa il banco SV) |
| (c) reset nello stesso `eval` dei fronti | C++ | differenze | non supportata (idem) |
| (d) impulso di reset a un tick non attivo | C++ | differenze | non supportata (idem) |

Totale: 11 forme SV (7 provate, 4 fermate dal guscio). Le 3 forme C++ con differenze non passano dal guscio SV: un
banco C++ che guida il chip direttamente non ha un guscio che le veda, quindi vanno nel contratto come limite.
Regole del guscio nel contratto v2 §5.

## 7. Stime contro tempo usato

Stima del progetto: 10,75-14 giorni (STIMATO). Il codice T1-T10 è stato scritto in questo thread il 18/12; i
giorni-persona della stima non si confrontano con il tempo di Claude.

## 8. Revisioni del codice

(Da riempire con T11: gstack `review` completo con `--all-specialists` e revisore esterno.)
