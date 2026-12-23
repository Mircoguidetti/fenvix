# G1-G2, revisore esterno, giro 11 (23/12/2026)

File rivisti: `lab/rtl-fpga/g1-g2/` al commit bb31a52e (`genera.py`, `confronto_casuale.py`, `programma.py`,
`guscio_comune.cpp`, `prova_vecchio.sh`, `RISULTATI.md`). Dopo bb31a52e nessun file di `g1-g2/`, `fase1/`, `fase2/` o
`g0-u0/` è cambiato (`git diff bb31a52e HEAD --stat`). Le mie prove sono in `/home/claude/agw/rev-g12-est11/` (chip in
`c/`, banchi in `b/`, cartelle `obj-*` cancellate alla fine). Nessun file del repository è cambiato, tranne questo.

## Esito: NON PULITO (0 CRITICO, 1 ALTO, 0 MEDIO, 0 BASSO)

## Rilievo

### ALTO 1: il confronto a ingressi a caso tiene il chip quasi sempre in reset quando il reset attivo basso si chiama `rst_ni` (o `rst_l`, `nrst`, `rstb`), quindi non vede le differenze che deve prendere, e il guscio dà valori diversi dal chip senza fermarsi

`confronto_casuale.py` r. 29-34 sceglie il valore attivo del reset dal nome:

```python
return 0 if b.endswith(('n', '_n', '_b')) and not b.endswith('reset') else 1
```

Un nome che finisce in `_ni` (lo stile di lowRISC: Ibex, OpenTitan, e la stessa guida di stile citata in
`RISULTATI.md` per `unique case`), `_l`, oppure comincia con `n`, viene preso come reset attivo alto. Risultato del
comando sulla funzione vera:

```
rst_n 0 | resetn 0 | rst_ni 1 | rst_l 1 | reset_l 1 | nrst 1 | n_rst 1 | rstb 1
```

`BancoCasuale` manda allora `rst_ni = 1` (fuori reset) nei primi 3 cicli e `rst_ni = 0` (in reset) nel 98% degli altri.
Con il seme 7: **46 cicli su 2000 fuori reset, mai più di 3 di fila** (calcolato rifacendo la stessa sequenza di
`random.Random(7)`). Ogni stato a cui il chip arriva solo dopo 4 o più cicli fuori reset (una macchina a stati, un
contatore, una pipeline) non viene mai provato.

**Controesempio.** `c/rn_rst_ni.v` e `c/rn_rst_n.v`: lo stesso chip, cambia solo il nome del reset. Il chip ha la
`(* parallel_case, full_case *)` di `chip/caso_pieno.v` (la differenza che `RISULTATI.md` dice presa solo dal confronto
a ingressi a caso), usata solo dopo 7 cicli fuori reset:

```verilog
always @(posedge clk) begin
  if (!rst_ni) begin st <= 3'd0; q <= 8'h00; end
  else begin if (st != 3'd7) st <= st + 3'd1; else q <= w; end
end
```

`genera.py --top rn --verilog c/rn_rst_n.v` (nome `rst_n`):

```
genera.py: confronto con Verilator a ingressi a caso: ... ciclo 12: registro q diverso su bit stretti: interprete 0x22, verilator 0x0
```

`genera.py --top rn --verilog c/rn_rst_ni.v` (nome `rst_ni`): uscita 0, il guscio viene scritto:

```
confronto con Verilator a ingressi a caso: 2000 cicli uguali con ingressi a caso (seme 7), 2 registri e 0 memorie confrontati a ogni fronte
```

Banco normale `b/tb_rn.sv` (reset per 3 cicli, poi `d` che sale di 1 a ogni fronte), chip in Verilator contro il
guscio generato, tutti e due con `--x-initial 0 --x-assign 0` come `prova_vecchio.sh`. Il guscio arriva alla fine
senza fermarsi ("guscio rn: 20 Vcycle", uscita 0):

```
ciclo  chip       guscio
13     d=0d q=00  d=0d q=22
17     d=11 q=00  d=11 q=22
```

Quindi valori diversi dal chip, senza fermarsi, su un chip legale scritto in uno stile comune, con una differenza che
`RISULTATI.md` dice presa dal confronto.

Cosa dice `RISULTATI.md`: "un reset attivo nei primi 3 cicli e poi nel 2%" e "il nome del reset si riconosce da
`rst`/`reset` (attivo basso se finisce in `n`): un reset con un altro nome riceve valori a caso". Per `rst_ni`,
`rst_l`, `nrst`, `rstb` la prima frase è falsa: il reset è attivo nel 98% dei cicli, cioè molto peggio di un nome non
riconosciuto (valori a caso, 50%). Questo caso non è fra i limiti scritti. Lo stesso vale per un ingresso di 1 bit che
contiene `rst` nel nome ma non è un reset (`first`, `burst`: `_reset` dà 1, quindi vale 1 solo nel 2% dei cicli); qui
non ho cercato un chip che lo sfrutti.

Perché ALTO e non un limite scritto: il nome è comune, la differenza si vede con un banco normale al ciclo 13 e il
confronto la prende con il nome `rst_n`. Una correzione possibile (non provata da me): riconoscere anche `_ni`, `_l`,
`_b`, `n` all'inizio; oppure provare tutte e due le polarità di ogni ingresso che sembra un reset (due corse del
confronto), o scegliere la polarità che lascia il chip fuori reset (guardando nel FNX-IR quale valore del reset porta i
registri al valore di reset).

## Confermati (provati da me)

- `prova_vecchio.sh` del commit, rifatta da zero in `/home/claude/agw/rev-g12-est11/vecchio`: `esito: 0`, uscita 0.
  Righe nuove come in `RISULTATI.md`: `tagliato` fermato al ciclo 3, `caso_pieno` al ciclo 5, `mem_fuori` con
  `--accetta-rapporto` al ciclo 9 (`mem[6]`), con anche `--senza-confronto` fa il guscio con l'avviso, `bl_corpo` con
  il confronto si ferma ("Verilator del confronto non si costruisce"). Le prove prendono davvero questi casi (cercano
  il messaggio del confronto, non solo l'uscita diversa da 0).
- Chip con molti operatori (`c/op.v`: somme e differenze, `$signed` in confronti e `>>>`, prodotto e spostamenti su
  70 bit, ROM letta con un indice di 4 bit, `?:`): confronto 2000 cicli uguali, poi guscio contro chip con un banco a
  LFSR per 3000 cicli: tracce uguali. Divisione e resto: il confronto passa, poi il compilatore del motore si ferma con
  un messaggio ("divisione e resto non supportati in v1"): fermata con messaggio, non un rilievo.
- Fermate con messaggio del convertitore (non errori del guscio): `always @(negedge clk)` ("clock generato"),
  `@(posedge clk or negedge clk)` e `@(edge clk)`, `q <= #1 d` ("llhd.prb"), valore iniziale su una porta `output reg`,
  ciclo `for` in un `initial`, `**`.
- `reg q = 8'h11; initial q = 8'h22;`: guscio uguale al chip (anche al tempo 1: `22`).
- `default: q <= 8'hxx`: il confronto non lo vede (bit liberi fra x-assign 0 e 1); il guscio dà 00 come il chip con
  Verilator di serie e con `--x-assign 0`; con `--x-assign 1` il chip dà ff. È una X dello standard, non lo conto.
- `RISULTATI.md` sulla corsa da zero: dice il vero che il passo `vecchio` della corsa intera è uscito con 1 ed è stato
  rifatto a parte (`g12r12/vecchio-2`, scritto alle 23:44, dopo l'ultima modifica di `prova_vecchio.sh` alle 23:25);
  PicoRV32 "2000 cicli uguali, 142 registri e 1 memoria" è nei resoconti di `g12r12/pico`.

## Aperti

- Non ho rifatto tutto `rifai_g12.sh` (disco con 2,4 GB liberi; la cartella `pico` di una corsa occupa 622 MB): rifatta
  solo `prova_vecchio.sh`, che ha le prove nuove di questo giro.
- Gli 11 chip del revisore del giro 10 non li ho rifatti.
