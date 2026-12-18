# Revisore esterno, progetto N5, giro 4 (18/12/2026)

Revisore: istanza di Claude nuova, solo i file indicati e la domanda. Non ho letto gli altri file di `gstack/`.
Letti: `PROGETTO-n5.md`, `PROVA-DIVISORE.md`, `contratti/FNX-IR.md`, `fase1/banco/verilator.py`,
`fase1/banco/confronto.py`, inizio di `fase1/fnxir/interprete.py`; per il guscio anche le righe su "guscio" di
`PIANO-v4.md` (r. 72, 443-472) e `testbench-clienti/STIMA.md` (r. 152-165), per sapere chi lo userà.
Strumenti: Verilator 5.054, CIRCT 1.165 (`ambiente.sh`). Programmi solo in `/tmp/rev4/` (nessun file del repo cambiato
tranne questo rapporto). Niente commit.

Domanda: seguendo il piano si ottiene un simulatore uguale a Verilator e un banco che vede gli errori?

## Esito: **non pulito** (0 critici, 1 alto, 0 medi, 1 basso)

## Cosa ho provato e cosa regge (MISURATO)

**Schema D3 + D6 + D11 contro Verilator: 0 differenze.** Chip `/tmp/rev4/top.v`: due clock, registro su salita di
`clka` con reset attivo basso (V = 5), registro su `clkb` senza reset, registro su discesa di `clka` con reset
(V = 9), memoria scritta su `clka` e letta da un registro su `clkb`, registro su `clkb` con reset (V = 3).
Banco C++ `/tmp/rev4/tb.cpp` come D9: `--public-flat-rw --x-initial 0 --x-assign 0`, primo `eval` con tutto a 0,
un `eval` a ogni tick base (anche non attivo), ingressi e reset cambiati solo all'inizio di un tick attivo, uscite
lette prima dei fronti, stato dopo. Modello a mano `/tmp/rev4/modello.py` con le formule del piano (calendario D11,
`e_ora = R and (not Rp or e)`, lettura `mux(e_ora, V, q)`, `next = mux(e_ora, V, mux(en_D, mux(R, V, d), q))`).

```
cd /tmp/rev4 && python3 modello.py
corse 60 differenze totali 0
```
10 coppie di clock (1:1, 1:2, 2:1, 2:3, fasi da 0 a 4, primo tick attivo non 0), 3 semi, 2 frequenze di reset,
6.000 tick ciascuna, reset attivo basso partito a 0.

**Confronto stretto con la copia 0 (D9) vede il guasto del tick 0:** stesso modello senza la regola del tick 0
(`e_ora = R`): `python3 modello.py senza_tick0` → 331 differenze, **60 corse su 60** fermate (prima al tick 0).

**Fermate false per X nel confronto stretto:** due forme comuni (`case` con `default: t = 'x`; `t = 'x; if (s) t = a`
e `s ? a : 'x`) passate dal convertitore di oggi (`/tmp/rev4/x/`): CIRCT mette 0, come `--x-assign 0`. Su questi casi
nessuna fermata falsa. Non ho cercato altre forme.

## Rilievi

### ALTO 1 — D10: la regola "ingressi = valori nuovi dell'`eval` del fronte" sbaglia in silenzio con i banchi UVM/cocotb, e il banco D9 non lo può vedere

Il guscio serve ai banchi UVM e cocotb (`PIANO-v4.md` r. 72: "UVM gira sul guscio"; `STIMA.md` r. 152-153). In
questi banchi gli ingressi, e anche il reset, si cambiano di solito con `<=` sul fronte (driver UVM, clocking block),
cioè **nello stesso passo di tempo (lo stesso `eval`) del fronte, ma dopo**. Allora:
- un registro senza reset legge il valore **vecchio** dell'ingresso, non quello nuovo che D10 dà al motore;
- un reset attivo basso messo con `<=` sul fronte resetta **subito** in Verilator (il blocco riparte su `negedge
  rst_n` nello stesso passo), mentre con i valori vecchi il modello lo vede un tick dopo. Nessuna delle due letture
  è giusta, e il controllo di D10 ("il reset cambia solo in un `eval` con un fronte attivo") lo lascia passare.

Prova (`/tmp/rev4/nba/r.sv`, `m.py`): chip `q` (reset asincrono attivo basso, V = 5) e `p` (senza reset), un clock;
driver `always @(posedge clk) begin d <= $urandom; if ($urandom % 10 == 0) rst_n <= ~rst_n; end`;
`verilator --binary --timing`, 20.000 fronti; modello a mano con la regola D6 e un fronte per tick attivo.

```
cd /tmp/rev4/nba && ./objr/Vtb > r.txt && python3 m.py r.txt
ingressi = valori nuovi: tick 20000, q diverso 9457, p diverso 18672
ingressi = valori vecchi: tick 20000, q diverso 932, p diverso 0
```
Esempio corto (`t.sv`): al fronte di t = 35 il driver mette `rst_n <= 0` e `d <= 4`; Verilator dà `q = 5`
(resettato subito) e `p = 3` (valore vecchio di `d`). Con la regola D10 (valori nuovi) il modello dà `p = 4`; con i
valori vecchi dà `q = 3` per un tick.

Perché il banco non lo vede: D9 mette gli ingressi **prima** dei fronti (come un banco C++), dove vecchio = nuovo;
`tick_da_fronti()` provata solo lì passa sempre. La frase di D10 ("è quello che leggono i blocchi di Verilator in
quell'`eval`") vale per un banco C++ che scrive le porte prima di `eval`, non per un banco SystemVerilog o cocotb.

Cosa serve (proposta): nella regola del contratto distinguere i cambi prima del fronte (valori del tick) da quelli
dopo il fronte nello stesso passo (valori del tick dopo); un reset asincrono che cambia dopo il fronte nello stesso
passo → il guscio si ferma con un errore. Provare `tick_da_fronti()` anche con un banco SystemVerilog con driver
`<=` (come `r.sv`), non solo con il banco D9.

### BASSO 1 — D6: il registro `e` non serve, e il guasto "`e` aggiornato male" (T4) può non essere vedibile

Dopo un tick con `e_ora = 1` ogni registro del reset ha `next = V`; finché R resta 1, `mux(en_D, mux(R, V, d), q)` dà
V oppure q (= V). Quindi con `e` sempre 0 (`e_ora = R and not Rp`) il risultato è lo stesso. Prova:
`python3 modello.py e_male` (e sempre 0) → `corse 60 differenze totali 0`, uguale a Verilator. Inoltre il piano non
scrive il `next` di `e`. Effetti: un guasto T4 "`e` aggiornato male" del tipo "e fermo a 0" è un guasto equivalente
(nessun banco lo può vedere: non è un errore); `e` costa un registro e porte in più (T7). "e fermo a 1" invece si
vede (è il caso `senza_tick0` sopra). Proposta: togliere `e`, o scrivere quale guasto di `e` T4 deve vedere.

## Cosa NON ho verificato

- Il codice: non esiste ancora (piano). Ho provato lo schema con un modello a mano, non `abbassa.py`/`Interprete2`.
- cocotb: non è installato su questa macchina (`import cocotb` fallisce sia con `python3` sia con
  `/home/claude/strumenti/venv`); installarlo è fuori dal mio compito di revisore. Ho misurato solo il driver
  SystemVerilog con `<=`, che basta per il rilievo; per cocotb il rilievo resta da provare (T10).
- Memorie scritte da due domini (fermate oggi da S8i-bis sulla strada Verilog, letto nel contratto, non provato).
- `dpretet/async_fifo`, rapporti oltre quelli elencati, periodi grandi (L vicino a 65.536).
