# G1-G2, revisore esterno, giro 1 (22/12/2026)

Revisore: un'altra istanza di Claude, indipendente (ha ricevuto solo i file e la domanda). Oggetto:
`lab/rtl-fpga/g1-g2/` al commit 28fe850f (ramo `claude/agenti`). Prove fatte solo in `/home/claude/agw/rev-g12-est1/`,
una alla volta; nessun file del repository cambiato tranne questo rapporto.

**Esito: PULITO** (0 CRITICO, 0 ALTO provati). Rilievi provati: 3 MEDIO, 4 BASSO.

## Cosa ho controllato

- Codice letto per intero: `nomi.cpp/.h`, `guscio_comune.cpp/.h`, `genera.py`, `programma.py`, i banchi, i chip di prova
  e tutti gli script. Confrontato con `motore.cpp` (lettore del `.fnxm`, `fine()`, `stato()`, `extern "C"`) ed
  `esporta.py`.
- Corsa completa in `/home/claude/agw/g12r2` letta (log e `risultato.txt`). Rifatti i conti della tabella G2 e delle
  impronte di PicoRV32.
- 6 prove mie nuove (sotto), fra cui il guscio di PicoRV32 sul programma diviso su 2 FPGA (89 scambi), che le prove
  del lavoro non fanno.

## Confermati (veri, con la prova)

1. **Il lettore dei nomi salta le sezioni come il motore.** `nomi.cpp` legge P (8 numeri), OPS, CORE (2 + 32 + 1 +
   2·ni numeri), E (16 numeri + testo), IN, REG, OUT, MEM, SCAMBI: stessi conteggi di `motore.cpp` `leggi()` r. 137-240
   e di `esporta.py`. Ordine della fotografia (registri, uscite, memorie) e offset uguali a `stato()` r. 588-600.
2. **Numeri della tabella G2.** Dal log della corsa: nomi 29 = 11+8+9+1, 10 = 4+2+2+2, 175 = 8+148+18+1; letture
   6.600 = 200·(8+9+16), 2.400 = 200·(2+2+8), 39.600 = 200·(148+18+32); copie 1/1/0/67/147, scambi 0/0/0/0/89,
   scritture 105/123/60/84/105; versione rotta presa ai cicli 8, 7, 47, 49 ("7-49" giusto). Tutto uguale a
   RISULTATI.md.
3. **La prova di scrittura dei registri è indipendente.** Il riferimento è l'interprete della fase 1 (`rif.R[...] = x`),
   non lo stesso codice C++; la lettura dei registri in C++ passa da `fnxm_leggi_v` (padrone), quella di veloce dalla
   fotografia: due strade diverse.
4. **PicoRV32 dietro il guscio generato.** `tutto 05a0b1b32028b015` uguale a `g0-u0/risultati/rifai.txt` r. 11;
   impronta UVM `68aff4b0567ced7e`, UVM_ERROR 0; 11 uscite riprodotte (6 in `tutto` + 5 in `altre`), 6 nel guscio a mano
   di G0 (`g0-u0/guscio/guscio_pico.sv` r. 29-42).
5. **G1 anche con scambi veri (prova mia).** `genera.py --F 2` su PicoRV32 (`SCAMBI 89`), poi `banco/tb_pico_porte.sv`
   con il guscio generato: `G0 base: OK`, `tutto 05a0b1b32028b015`, `altre d8761d28b06f77ad`, impronta
   `68aff4b0567ced7e`, 621.533 Vcycle (`rev-g12-est1/picoF2/run.log`). Stesse impronte del chip in Verilator.
6. **Solo `svdpi.h`.** Libreria fatta con `guscio_s.cpp + guscio_comune.cpp + nomi.cpp`: `nm -D --undefined-only` dà
   solo `fnxm_*` del motore e la libreria C++, nessun simbolo di Verilator.
7. **La scrittura delle memorie manca davvero nel motore.** L'`extern "C"` di `motore.cpp` (r. 610-652) scrive solo
   `V` e `C` dei core (`fnxm_scrivi_v`, `fnxm_scrivi_c`); `M` non ha una funzione C.
8. **Nessun generatore prima di questo.** `git grep -l DPI-C 3c2a8e0b -- lab/rtl-fpga` dà i 6 file citati.
9. **Velocità.** I numeri di `analisi_velocita.txt` corrispondono a `velocita.csv` (medie 66,86 e 67,67; differenza
   media +0,81, mediana −0,14, da −6,17 a +9,76). Libreria del motore costruita con `-O2` come G0 (`costruisci.sh` r. 20).
   `motore.cpp` e `g0-u0/guscio/` non hanno commit dopo il 21/12 16:34 (`git log`).
10. Le prove rotte (bit sbagliato, uscite in ritardo, `.fnxm` sbagliato, `NOMI_ROTTO`) fanno fallire le loro prove,
    come dice RISULTATI.md (log della corsa).

## Rilievi (provati)

### M1, MEDIO: una porta che si chiama `g` rompe il guscio generato

`testo_sv` chiama `g` l'argomento `chandle` di `fnxg_TOP_iniziali` e `fnxg_TOP_ciclo`, e poi mette fra gli argomenti
una formale per ogni porta, con il suo nome. Un chip con una porta `g` (per esempio `r`, `g`, `b` di un chip video) dà
due argomenti con lo stesso nome.
Prova (`rev-g12-est1/nomeg/`): `module rgb (input clk, input [7:0] r, input [7:0] g, input [7:0] b, output reg [7:0] q)`
→ `genera.py` scrive `fnxg_rgb_ciclo(input chandle g, input logic [7:0] r, input logic [7:0] g, ...)`; Verilator:
`%Error: gen/guscio_rgb.sv:16:102: Duplicate declaration of signal: 'g'`. Si ferma in modo visibile (non dà valori
sbagliati), ma è un nome di porta normale. Come si sistema: chiamare l'argomento con il prefisso riservato (`fnx_g`),
che `RISERVATI` già vieta alle porte.

### M2, MEDIO: il segno delle porte si perde, e i valori cambiano senza nessun messaggio

Il guscio dichiara tutte le porte senza segno (`_decl` scrive solo `[w-1:0]`). Una porta `signed` del chip diventa
senza segno, e il banco vede un valore diverso quando legge la porta con un riferimento gerarchico o la collega a un filo
più largo.
Prova (`rev-g12-est1/segno/`): `module s (input clk, input signed [3:0] a, output reg signed [3:0] q); always @(posedge
clk) q <= a;` con `a = -3`:
- banco `tb2.sv` (filo largo uguale, `$display(q, dut.q, dut.q < 0)`): chip `q=-3 dut.q=-3 dut.q<0:1`, guscio
  `q=-3 dut.q=13 dut.q<0:0`;
- banco `tb.sv` (filo `signed [7:0]`): chip `q=-3 (11111101)`, guscio `q=13 (00001101)`.
Nessun avviso, perché le prove usano `-Wno-fatal -Wno-lint`. RISULTATI.md non mette il segno fra i limiti
("un clock; connessione per nome; nessun parametro"). Il caso vuole porte `signed` più un riferimento gerarchico o un
filo di larghezza diversa: per questo MEDIO e non ALTO. Come si sistema: prendere il segno delle porte dal sorgente
(il FNX-IR non lo tiene) e scriverlo nel modulo; oppure fermarsi con un messaggio se il chip ha porte `signed`, e
scriverlo fra i limiti.

### M3, MEDIO: due delle 7 uscite "G3" di PicoRV32 sono costanti, non logica fra registri e porta

RISULTATI.md: "Le altre 7 non sono registri (logica fra registri e porta), sono G3 e restano a X". Nel FNX-IR generato
dalla corsa (`/home/claude/agw/g12r2/pico/gen/picorv32.fnx`): r. 2313 `out pcpi_insn %174`, r. 2316 `out eoi %174`,
r. 178 `%174 = const 32 #0`. Sono costanti 0: non dipendono da ingressi dello stesso ciclo, quindi non sono G3 nella
definizione del piano (r. 475, "uscite che dipendono da ingressi dello stesso ciclo"), e il guscio le potrebbe dare
esatte senza fatica. Oggi `genera.py` le tratta come G3 (`classifica`: si ferma o, con `--senza`, X). Effetto su `eoi`:
nel sorgente `eoi <= 0` al reset (`picorv32.v` r. 1476), quindi il chip in un simulatore a 4 stati dà 0 dopo il reset,
il guscio X per sempre. (`pcpi_insn` invece nel sorgente è `'bx` con `WITH_PCPI` = 0, r. 1038: lì X non è sbagliato.)
Come si sistema: riprodurre anche le uscite `const` (un valore fisso nel modulo), correggere la frase e il conto
("11 su 18" diventa 13 su 18, con 5 G3 veri: le `mem_la_*`). Lo stesso caso (uscite legate a una costante) è comune
nei chip dei clienti, dove oggi `genera.py` si ferma.

### B1, BASSO: `programma.fnx_da_v2` non funziona

La funzione documentata in testa a `programma.py` ("per un `.fnx2` ... fnx_da_v2") si ferma subito:
`ImportError: cannot import name 'controlla_clock' from 'calendario' (.../fase2/compilatore/calendario.py)`
(prova: `programma.fnx_da_v2(open('adder.fnx2').read())` in `rev-g12-est1/`). Il `calendario` del compilatore della
fase 2, messo prima nel percorso, nasconde quello di N5 che `abbassa.py` vuole. Nessuno la usa (`grep fnx_da_v2`: solo
la sua definizione), quindi nessuna prova la prende.

### B2, BASSO: la frase sull'adder non si rifà con gli strumenti della cartella

RISULTATI.md, dipendenza 3: "il chip dell'adder ... le sue uscite passano da un `mux` sul reset, quindi `genera.py` le
dichiara G3". Con `genera.py --verilog .../adder/rtl/adder.sv` esce invece un traceback Python del convertitore v0
(`converti.ErroreConversione: registro valid_out: reset asincrono ... non supportato in v0`), non preso da `genera.py`.
La frase è vera solo per una strada fatta a mano: `converti2.py` di N5 → `abbassa.abbassa` → `.fnx` v0 →
`genera.py --fnx`, che dà `2 uscite non sono registri (G3 ...): valid_out, sum` (provato). La strada documentata per
farlo (`fnx_da_v2`) è quella rotta di B1. Come si sistema: scrivere la strada usata, prendere `ErroreConversione` in
`genera.py` con un messaggio.

### B3, BASSO: G1 "diviso su 2 FPGA" provato solo senza scambi

`prova_largo_piu.sh` prova il guscio sul programma di `largo` su 2 FPGA, che ha `SCAMBI 0` (core 0-1 sulla FPGA 0, core 2-3 sulla
FPGA 1, nessuno scambio fra le due: sezioni `CORE` e `SCAMBI` di `/home/claude/agw/g12r2/largo-piu/gen2/largo.fnxm`). La frase "anche ... il programma diviso su 2 FPGA" del riquadro
"Verificato" non dice che senza scambi il passaggio fra FPGA non è provato. Il risultato è comunque vero: l'ho provato io
su PicoRV32 con 89 scambi (confermato 5). Come si sistema: aggiungere quella prova (o scrivere "0 scambi").

### B4, BASSO: durata della corsa

"5 passi su 5 ... in 26 minuti (410 + 414 + 70 + 134 + 601 s)": la somma è 1.629 s = 27 min 9 s. Anche gli orari
dei file danno ~27 min (fine di `nomi.log` 07:53:10 meno 410 s = 07:46:20; `risultato.txt` 08:13:29).

## Aperti (non provati come errori, solo da sapere)

- Prima del primo fronte il guscio dà il valore iniziale del FNX-IR (0) per registri che nel chip a 4 stati sono X
  fino al reset; insieme al ramo X/Z, va visto nel simulatore a 4 stati (già fra i "NON verificato").
- Il guscio salva il `chandle` in un `initial`: se il banco dà un fronte di clock al tempo 0, in un simulatore che fa
  girare prima il blocco `always` del guscio `fnxg_ciclo` riceve un `chandle` nullo e non lo controlla. In Verilator
  l'ordine non lo fa vedere; non l'ho provato altrove.
- G2 non scrive le memorie: dipendenza vera e dichiarata (confermato 7), resta aperta fino alla funzione nel motore.

## Prove eseguite (cartella `/home/claude/agw/rev-g12-est1/`)

| Prova | Comando (in breve) | Risultato |
| --- | --- | --- |
| PicoRV32 su 2 FPGA | `genera.py --F 2` (4 min 17 s), Verilator con `tb_pico_porte.sv`, firmware della corsa | OK, impronte uguali al chip, 89 scambi |
| porta `g` | `nomeg/`: `genera.py` + Verilator | `Duplicate declaration of signal: 'g'` |
| porta `signed` | `segno/`: chip e guscio con `tb.sv` e `tb2.sv` | −3 contro 13 |
| simboli | `nm -D --undefined-only` sulla libreria del guscio | solo `fnxm_*` |
| adder | `genera.py --verilog`, poi strada v2 a mano con `--fnx` | traceback; poi G3 su `valid_out`, `sum` |
| `fnx_da_v2` | chiamata diretta | `ImportError` |
