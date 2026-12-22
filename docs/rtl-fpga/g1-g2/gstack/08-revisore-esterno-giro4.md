# G1-G2, revisore esterno, giro 4 (22/12/2026)

Revisore: un'altra istanza di Claude, indipendente (ha ricevuto solo i file e la domanda; nessuna skill usata).
Oggetto: `lab/rtl-fpga/g1-g2/` al commit 2f214d97 (`genera.py`, `prova_vecchio.sh`, `RISULTATI.md` in particolare).
`lab/rtl-fpga/g1-g2/` è uguale fra 2f214d97 e il checkout (HEAD 6d1868f8, `git diff --stat` vuoto per la cartella).
Prove solo in `/home/claude/agw/rev-g12-est4/` (chip in `chip/`, banchi in `banco/`, script `script/prova.sh`:
genera il guscio, costruisce chip e guscio con lo stesso banco in Verilator 5.054 e confronta le tracce riga per
riga). Nessun file del repository cambiato tranne questo rapporto; nessun commit. Cartelle `obj-*` cancellate.

**Esito: NON PULITO** (0 CRITICO, **1 ALTO** provato). Rilievi provati: 1 ALTO, 1 MEDIO, 2 BASSO.

## Rifatto da zero

1. `bash lab/rtl-fpga/g1-g2/rifai_g12.sh /home/claude/agw/rev-g12-est4/rifai` sul checkout (HEAD): **8 passi su 8
   come attesi, uscita 0** (nomi 401 s, nomi-rotto 459 s, largo 85, largo-piu 126, segno 71, x 49, vecchio 175,
   pico 821). `prova_vecchio.txt` uguale a RISULTATI.md: `t0 5a 81`, `t1 5a 81 3c fd 11001`, `vecchio-gus` e
   `tipi-gus` uguali, `intervalli` diversa dal tempo 1, `senza-inizio` diversa (`t0 00 00`), `tipi-intervalli` non
   si costruisce ("Illegal bit or array select"), `scrivi-gus` fermato con il messaggio. Segno, X/Z, largo uguali.
   **Ma PicoRV32 sul checkout dà numeri diversi da RISULTATI.md**: `.fnxm` sha256 924658ef..., 10 uscite a registro e
   3 costanti (`pcpi_insn`, `eoi`, `trace_data`), 91 scambi su 2 FPGA, la corsa rotta cambia `tutto`
   (5ecfc5aeca77d195) e non `altre`. Causa: il convertitore della fase 1 è cambiato dopo 2f214d97
   (`git diff --stat 2f214d97 HEAD -- lab/rtl-fpga/fase1`: `converti.py` 227 righe; i commit bd6b160a e 47210950 non
   sono antenati di 2f214d97). Non è un errore di G1-G2; le impronte `tutto`/`altre` del guscio restano uguali al chip.
2. Per controllare i numeri del commit: `git archive 2f214d97 lab/rtl-fpga docs/rtl-fpga/contratti` in
   `a2f/` e `prova_pico.sh` da lì (`pico2f/`): **uguale a RISULTATI.md** in ogni numero: sha256 97eeb9e1..., 11
   registri + 2 costanti, 89 scambi, `tutto 05a0b1b32028b015`, `altre 232cf090af3908ad`, 621.533 Vcycle, rotto
   `altre ee8cbafef9e9b8f5`, ritardo fermato, UVM_ERROR 0 con impronta 68aff4b0567ced7e.

## Confermati (veri, con la prova)

- Le prove di `prova_vecchio.sh` prendono i guasti che dicono: il guscio `--nessun-segno` e quello senza valore
  iniziale danno tracce diverse; `tb_tipi.sv` legge un bit per ogni porta con tipo con nome (`dut.qa[8]`,
  `dut.qb[0]`, `dut.qe[0]`, `dut.qt[0]`, `dut.qs[2]`, `dut.q1[0]`), quindi un intervallo perso cambia la traccia.
- Porte con tipi nuovi miei, traccia uguale al chip: `enum` con base un `typedef logic [0:3]`, parametro di tipo
  `logic signed [2:7]`, `typedef logic signed [-1:-6]` con `dut.qn[-1]`, `dut.qn[-6]`, `dut.qs < 0` (`w-tp2/`, anche
  su 3 FPGA, 1 scambio); porte alla vecchia maniera con due uscite dallo stesso registro, `output integer` con
  `initial n = -5`, `output [3:3]` letto come `dut.k1[3]`, `enum` senza tipo di base (int con segno) (`w-mix/`,
  anche su 2 FPGA).
- Il convertitore si ferma con un messaggio (nessun guscio sbagliato) su `$display`, `$finish`, `assert ... $error`
  nel chip, `initial` con ritardi (`#3 r = ...`) e `initial r = $random` (`w-fin1..3/`, `w-ini1..3/`); due
  assegnamenti nello stesso `initial` danno il valore giusto (`w-ini4/`).
- Parametri: `#(.INC(5))`, `#(8, 5)` e `defparam` sul guscio non si costruiscono (`PINNOTFOUND`), niente valori sbagliati.
- Fronte del clock al tempo 0 da un `initial` (`clk = 1` prima o dopo l'istanza): tracce uguali (`w-t0/`, `w-t0b/`).
- Uscita costante letta al tempo 0 da un `initial` del banco prima dell'istanza: `77` come nel chip (`w-kf0/`).

## Rilievi (provati)

### A1, ALTO: un banco che collega le porte per posizione dà uscite sbagliate senza nessun messaggio

`testo_sv` scrive le porte nell'ordine clock, ingressi, uscite (`genera.py` r. 173-176), non nell'ordine del
sorgente. Collegare per posizione è Verilog legale e comune nei banchi. Con un chip che alterna ingressi e uscite il
banco collega i segnali alle porte sbagliate, e né Verilator né il guscio dicono niente.

Prova (`w-pos/`, `chip/pos.v`: `module pos(input clk, output reg [7:0] q, input [7:0] d, output reg [7:0] p, input [7:0] e)`,
banco `banco/tb_pos.sv`: `pos dut(clk, q, d, p, e);`):
- guscio generato: `module pos (input wire clk, input wire [7:0] d, input wire [7:0] e, output reg [7:0] q = 8'h0, output reg [7:0] p = 8'h0)`;
- chip: `1 q=01 p=10`, `2 q=05 p=07`, `3 q=0c p=19` ...; guscio: `1 q=00 p=00`, `2 q=00 p=00` ... in tutte le 6 righe;
- uscita 0 di tutti e due, nessun `%Warning` nella costruzione del guscio (`grep %Warning c-gus.log`: niente).

È scritto come limite (`genera.py` r. 21-22 "un'istanza con le porte per posizione non va"; commento nel modulo
generato; RISULTATI.md r. 117), ma "non va" fa pensare a un errore: in realtà va avanti con valori sbagliati, cioè
proprio quello che il guscio non deve fare mai. ALTO e non CRITICO perché è un limite scritto; ALTO e non MEDIO perché
sono sbagliati i valori delle porte stesse (non un bit letto con il nome gerarchico) con un banco legale e comune.
Come si sistema (costa poco): l'ordine del sorgente è già nell'albero di Verilator che `porte_da_verilog` legge (le
`VAR` con `isPrimaryIO` in `stmtsp` sono in ordine di sorgente: per `pos` danno `clk, q, d, p, e`), quindi basta
scrivere le porte in quell'ordine; con `--fnx --nessun-segno`, dove l'ordine non si conosce, scriverlo nel resoconto
o fermarsi.

### M1, MEDIO: `force`/`release` su un'uscita costante che nel chip è un registro: valore diverso per sempre, nessun messaggio

Un registro che non cambia (`reg [7:0] k = 8'h77; ... k <= k;`, come `eoi` in PicoRV32, che nel chip è un registro)
diventa nel guscio `output wire` con `assign k = 8'h77`. Il controllo "scritta da fuori" c'è solo per le uscite a
registro (`genera.py` r. 223-226). Dopo `force` e `release` il chip tiene il valore forzato (è una variabile), il
guscio torna alla costante.

Prova (`w-kf/`, `chip/kf.v`, banco `banco/tb_kf.sv`: `#12 force dut.k = 8'h05; #2 release dut.k;`):
- chip: `2 q=02 k=05`, `3 ... k=05`, `4 ... k=05`, `5 ... k=05`; guscio: `k=77` in tutte le righe; uscita 0 di tutti
  e due, nessun messaggio.

`dut.k = 5` (scrittura senza `force`) invece non si costruisce (k è un `wire`), quindi si vede. MEDIO come M2 del
giro 3 (stessa classe: scrittura da fuori persa in silenzio), ma serve `force` + `release` su un'uscita costante.
RISULTATI.md dice che il guscio si ferma su un'uscita scritta da fuori solo per le uscite a registro, ed è vero; il
caso costante non è scritto. Come si sistema: dichiarare le uscite costanti `output reg` con il valore nella
dichiarazione e controllarle al fronte come le altre (`if (k !== 8'h77) $fatal`), oppure scriverlo fra i limiti.

### B1, BASSO: `force`/`release` su un'uscita che nel chip è un filo (`assign q = r`): valore sbagliato fino al fronte, poi fermata dove il chip è normale

Nel guscio ogni uscita a registro è `output reg`. Nel chip `output [7:0] q; assign q = r;` è un filo: dopo `release`
torna subito al valore di `r`. Nel guscio resta il valore forzato fino al fronte, e al fronte il controllo si accende.

Prova (`w-frel/`, `chip/fin0.v`, banco `banco/tb_frel.sv`: `#12 force dut.q = 8'h40; #2 release dut.q; #1 $display`):
- chip: `dopo release q=01`, poi `2 q=02` ... `5 q=05`, uscita 0;
- guscio: `dopo release q=40`, poi `%Fatal ... l'uscita q e' stata scritta da fuori`, uscita 1.

BASSO: finisce con un messaggio, e `force` su una porta è raro nei banchi; ma per mezzo ciclo il banco vede un valore
diverso dal chip, e la fermata è dove il chip va avanti normale. Come si sistema: scriverlo fra i limiti (o leggere
dall'albero di Verilator se la porta del chip è un filo e, in quel caso, rimettere `fnx_t_q` dopo un `release`).

### B2, BASSO: `--nessun-segno` toglie anche gli intervalli, ma la documentazione dice solo il segno

`genera.py` r. 20: "`--nessun-segno` per dire che nessuna porta ha segno"; RISULTATI.md r. 86: "Con il solo `.fnx`
si ferma, a meno di `--nessun-segno`". Con `--fnx` e `--nessun-segno` il guscio scrive anche ogni intervallo come
`[w-1:0]` (`porte_v = {}`, `genera.py` r. 290 e `_decl`). Un chip senza porte `signed` ma con `[0:7]`, generato come
dice la documentazione, dà un bit letto con il nome gerarchico sbagliato in silenzio. La prova è nella corsa stessa:
`prova_vecchio.sh` usa proprio `--fnx ... --nessun-segno` per il guscio `intervalli`, e `tipi-intervalli senza
dut.q1[0]` dà "traccia diversa, prima riga diversa" (`rifai/vecchio/prova_vecchio.txt`). Come si sistema: scrivere
nell'aiuto e in RISULTATI.md che `--nessun-segno` vuol dire anche "tutte le porte `[w-1:0]`" (o chiamarlo così).

## Aperti (non provati come errori)

- Il convertitore della fase 1 al checkout di oggi cambia il FNX-IR di PicoRV32 (sopra, "Rifatto da zero" punto 1):
  i numeri di RISULTATI.md valgono per il convertitore di 2f214d97 (rifatti da me, uguali); con quello nuovo il guscio
  è ancora uguale al chip, ma `trace_data` diventa costante e la corsa rotta finisce in `tutto`. Se RISULTATI.md
  viene rifatto dopo un'altra corsa, i numeri vanno aggiornati.
- `genera.py` non passa definizioni (`-D`) al convertitore: un chip simulato dal cliente con un `define` che cambia
  la logica ma non le porte darebbe il guscio del chip senza `define`. Non l'ho provato con un caso.
- Simulatori a 4 stati, scrittura delle memorie, più clock: come RISULTATI.md, non provati.

## Riassunto per voto

| Voto | Quanti | Rilievi |
| --- | --- | --- |
| CRITICO | 0 | |
| ALTO | 1 | A1 banco con le porte per posizione: uscite sbagliate senza messaggio |
| MEDIO | 1 | M1 `force`/`release` su un'uscita costante (registro nel chip): valore diverso per sempre |
| BASSO | 2 | B1 `force`/`release` su un'uscita filo: mezzo ciclo sbagliato e fermata per sbaglio; B2 `--nessun-segno` toglie anche gli intervalli |

RISULTATI.md dice il vero sui numeri (rifatti, uguali al commit 2f214d97); le frasi da correggere sono quelle dei
rilievi A1 ("non va" invece di "valori sbagliati senza messaggio") e B2.
