# G1-G2, revisore esterno del giro 14 (23/12/2026)

Revisore indipendente (un'altra istanza di Claude, senza skill), sui file di `lab/rtl-fpga/g1-g2/` al commit 44ebef1d.
Domanda: il guscio generato è giusto, e `RISULTATI.md` dice il vero? Prove mie in `/home/claude/agw/rev-g13-est14/`
(chip in `c/`, banchi `tb_*.sv`, riproduzione del rilievo: `riproduci_timescale.sh`). Nessun file del repository
cambiato tranne questo rapporto. Cartelle `obj-*` cancellate.

## Esito: NON PULITO (0 CRITICO, 1 ALTO, 0 MEDIO, 0 BASSO)

## Rilievi

### ALTO 1: il guscio non porta il `` `timescale `` e i `` `define `` del file del chip: con un banco legale, valori diversi senza un messaggio

`genera.py` (`testo_sv`) scrive `guscio_TOP.sv` senza `` `timescale `` e senza le macro definite nel file del chip.
Il `` `timescale `` e i `` `define `` restano attivi per i file compilati dopo (IEEE 1800 §22.7 per `` `timescale ``,
§22.5.1 per `` `define ``). Quindi, quando il guscio prende il posto del file del chip nello stesso elenco di file, il
banco compilato dopo cambia senza che nessuno lo dica. `RISULTATI.md` non lo scrive fra i limiti: `grep -i timescale`
non trova niente nella cartella. Il solo limite sui `define` (r. 91) parla dei `-D` dati al convertitore, che è un'altra cosa.

Prova (`bash /home/claude/agw/rev-g13-est14/riproduci_timescale.sh`, Verilator 5.054 `--binary` con gli avvisi di
serie; il chip e il guscio stanno nello stesso punto dell'elenco, prima del banco):

| Caso | Chip in Verilator | Guscio generato |
| --- | --- | --- |
| `c/ts.v` (`` `timescale 1ns/1ps ``, `q <= d + 1`) con `tb_ts_mix.sv` (banco senza `` `timescale ``, `always #5 clk = ~clk`, d cambia a ogni ciclo, lettura a `#120ns`) | costruzione 0, avvisi 0; `a 120ns: d 21 q 22` | costruzione 0, avvisi 0; `a 120ns: d 9d q 9e` (`guscio ts: 12000 Vcycle` invece di 12) |
| `c/mac.v` (`` `define MAC_PIU 8'd1 `` nel file del chip) con `tb_mac2.sv` (`` `ifdef MAC_PIU d = 8'h40; `endif ``) | costruzione 0, avvisi 0; `q 41` | costruzione 0, avvisi 0; `q 21` |
| `c/ts.v` con `tb_ts.sv` (banco con `` `timescale 1ns/1ps ``) | costruzione 0; `t 10000 ciclo 0 q 01` | non si costruisce: `%Warning-TIMESCALEMOD: guscio_ts.sv: Timescale missing on this module as other modules have it` |
| `c/mac.v` con `tb_mac.sv` (il banco usa `` `MAC_PIU ``) | costruzione 0; `ok q 21` | non si costruisce: `Define or directive not defined: '`MAC_PIU'` |

Nel primo caso il banco senza `` `timescale `` eredita quello del chip, cosa legale (§22.7, e Verilator non dà avvisi).
Con il guscio prende l'unità di serie (in Verilator 1 ps): `#5` passa da 5 ns a 5 ps, mentre `#120ns` resta 120 ns. Al
tempo 120 ns il chip ha fatto 12 cicli e il guscio 12.000, quindi q è diversa (22 contro 9e) e la corsa non dà nessun
messaggio. Anche con un banco che usa solo ritardi senza unità, i tempi scritti con `$time` o `%t` cambiano di 1000
volte (`t 10000` contro `t 10`, `tb_ts_nots.sv`). Il chip di prova è normale: il `` `timescale `` in testa a ogni file
RTL è la norma in quasi tutti i flussi. Il secondo caso è la stessa cosa con una macro del file del chip. Gli ultimi
due casi sono fermate (in Verilator con `-Wno-fatal` TIMESCALEMOD non ferma più e il guscio va).

Correzione possibile: scrivere in testa al guscio il `` `timescale `` del chip. Verilator lo dà nell'albero `--json-only`
che `genera.py` legge già (`MODULE` → `"timeunit": "1ns"`, provato su `c/ts.v`); la precisione va cercata nello stesso
albero (non l'ho cercata). Poi o ripetere nel guscio i `` `define `` del file del chip, o scrivere fra i limiti che
i `` `define `` del file del chip non ci sono più per il banco. Nei simulatori commerciali non l'ho verificato.

## Confermati (provati, nessun rilievo)

- Clock: `negedge`, due clock in due blocchi, clock con una porta logica (`clk & en`), `@(edge clk)`,
  `@(posedge clk or negedge clk)`, `@(clk)` e `@(posedge clk iff en)`: li ferma tutti il convertitore con un messaggio
  (`clock generato`, `due domini di clock`, `llhd.prb`).
- `q <= #1 d` e `assign #1 q = r`: fermati dal convertitore (J2).
- Un parametro cambiato nell'istanza (`par #(.K(5)) dut`) con il guscio: Verilator non lo costruisce (PINNOTFOUND è un
  errore anche con `-Wno-fatal`), come dice `RISULTATI.md`.
- `$readmemh` e un ciclo `for` in un `initial`: fermati dal convertitore.
- Valori iniziali `-8'sd3`, `4'sb1000`, `{2{4'hA}}`, `8'h10 >> 2`: nel guscio `fd`, `f8`, `aa`, `4`, giusti.
- `=` attraverso un sotto-modulo, `assign q = r` e `assign q = {b, a}`: il convertitore li ferma (Q5), come dice
  `RISULTATI.md` ("oggi il convertitore ferma prima...").
- Chip con operazioni larghe (`<<` e `>>>` variabili su 70 bit, `*` su 64 bit, confronti con segno su 40 bit, `^` e `|`
  di riduzione, `?:`, concatenazioni; `c/op.v`): il guscio e il chip danno la stessa traccia per 3.000 cicli a caso.
- Memoria con due porte di scrittura (anche allo stesso indirizzo nello stesso ciclo, `c/mem2.v`): stessa traccia per
  4.000 cicli.
- Fronte al tempo 0 (`initial clk = 1` e `reg clk = 1`) in Verilator: il guscio dà la stessa traccia del chip.
- Le prove prendono il guasto che dicono: in una copia di `confronto_casuale.py` (in `mut/`, mai il file vero) con i
  reset rari in tutta la corsa, `chip/reset_lungo.v` fa il guscio senza fermarsi. Quindi la riga
  `[ "$rc_rl" -ne 0 ] ...` di `prova_vecchio.sh` prende proprio il guasto del giro 13. I numeri di PicoRV32 in
  `RISULTATI.md` (10 registri e 3 costanti, 39%/22%/39%, 9/72/15 nomi mai stretti, impronte, UVM 68aff4b0567ced7e)
  sono quelli di `/home/claude/agw/g13r1`.

## Aperti (non contati: fuori dai file rivisti, o non provati fino in fondo)

- Il convertitore della fase 1 (non G1) ferma due forme comuni nel Verilog per FPGA: un valore iniziale sulla porta
  ANSI (`output reg [7:0] q = 8'h00`, Q2) e il ritardo nella scrittura `q <= #1 d` (con un messaggio poco chiaro,
  "operazione sconosciuta llhd.prb"). Sono fermate con un messaggio: secondo la domanda contano al massimo MEDIO, e
  sono regole scritte del convertitore, non di G1.
- Nei simulatori commerciali (VCS, Xcelium, Questa) l'effetto del `` `timescale `` mancante non l'ho verificato: non
  ci sono qui.
