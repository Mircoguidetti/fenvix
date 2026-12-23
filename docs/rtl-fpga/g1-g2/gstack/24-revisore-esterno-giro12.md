# G1-G2, revisore esterno, giro 12 (23/12/2026)

Ho rivisto la cartella `lab/rtl-fpga/g1-g2/` al commit bba572c7: `genera.py`, `confronto_casuale.py`, `programma.py`,
`guscio_comune.cpp`, `prova_vecchio.sh` e `RISULTATI.md`. Dopo bba572c7 non è cambiato nessun file di `g1-g2/`,
`fase1/` o `fase2/` (`git diff bba572c7 HEAD --stat` su quelle cartelle non dà niente). Le mie prove sono in
`/home/claude/agw/rev-g12-est12/`: i chip in `c/`, i banchi in `b/`, lo script `corri.sh` (chip in Verilator contro il
guscio, tutti e due con `--x-initial 0 --x-assign 0` come `prova_vecchio.sh`). Alla fine ho cancellato le cartelle
`obj-*`. Non ho cambiato nessun file del repository, tranne questo.

## Esito: NON PULITO (0 CRITICO, 1 ALTO, 1 MEDIO, 1 BASSO)

## Rilievi

### ALTO 1: i reset con i nomi AMBA (`aresetn`, `S_AXI_ARESETN`, `HRESETn`, `PRESETn`) non vengono riconosciuti; il confronto a ingressi a caso allora tiene il chip in reset metà dei cicli, e il guscio dà valori diversi dal chip senza fermarsi

`confronto_casuale.py` r. 31 riconosce un reset solo se `rst` o `reset` sta all'inizio del nome o subito dopo `_` o una
cifra: `RESET = re.compile(r'(^|[_\d])n?(rst|reset)', re.IGNORECASE)`. Ho provato la regola stessa su una lista di nomi:

```
rst_ni:True  wb_rst_i:True  sys_rst_n:True  aresetn:False  ARESETn:False  HRESETn:False  PRESETn:False
s_axi_aresetn:False  S_AXI_ARESETN:False  s00_axi_aresetn:False  axis_aresetn:False  areset:False  srst:False  sclr:False
```

Questi nomi sono i segnali di reset standard di AXI, AHB e APB. Li usano tutti gli IP AXI di Xilinx/AMD e il loro
modello di slave AXI4-Lite, dove il reset è sincrono (`always @(posedge S_AXI_ACLK) if (S_AXI_ARESETN == 1'b0)`), quindi
`genera.py` non li ferma per il reset asincrono. Fonti: [xapp1168, axi_lite_slave.v](https://users.ece.utexas.edu/~mcdermot/arch/articles/Zynq/xapp1168/hdl/verilog/axi_lite_slave.v),
[AMD PG016, S_AXI_ARESETn](https://docs.amd.com/r/en-US/pg016_v_tc/S_AXI_ARESETn). Un reset che non viene riconosciuto
riceve bit a caso al 50%: il chip resta fuori dal reset per più di 10 cicli di fila circa una volta in 2000 cicli, e
per 15 o più cicli quasi mai.

**Controesempio.** `c/ax.v` è `chip/reset_ni.v` del repository con un solo cambio: il nome `rst_ni` diventa `aresetn`.
Il chip ha lo stesso `(* parallel_case, full_case *)`, usato dopo 15 cicli fuori dal reset.

- `genera.py --top ax --verilog c/ax.v -o gen-ax`: uscita 0, il guscio viene scritto. Resoconto: `reset riconosciuti
  nessuno; a caso: 2000 cicli uguali, 2 registri e 0 memorie a ogni fronte, ... stretto 100%`.
- Con `chip/reset_ni.v` (`rst_ni`) lo stesso `genera.py` si ferma (`prova_vecchio.sh`, rifatta da me: `corsa "reset
  attivi bassi", seme 9): ciclo 27`).
- Banco normale `b/tb_ax.sv` (reset per 3 cicli, poi `d` che sale di 1 a ogni fronte), `corri.sh ax tb_ax ax c/ax.v`:
  il chip e il guscio finiscono tutti e due con uscita 0 (`guscio ax: 24 Vcycle`), e le tracce sono diverse:

```
< ciclo 20 aresetn=1 d=14 q=00     (chip)
> ciclo 20 aresetn=1 d=14 q=22     (guscio)
```

`d = 0x14` ha `d[0] = d[1] = 0`: nessun caso è vero, e il chip tiene 00, il FNX-IR prende l'ultimo caso (22).

Perché è un rilievo anche se `RISULTATI.md` scrive "Un reset con un nome che non si riconosce riceve solo bit a caso":
il testo è vero, ma il caso è comune (i nomi standard dei bus AMBA e dei modelli di Vivado) e si tocca facilmente (con
un banco normale bastano 15 cicli dopo il reset). È lo stesso guasto che il giro 11 ha corretto per `rst_ni`, e
`RISULTATI.md` dice che la differenza di `reset_ni.v` è "presa". Con PicoRV32 con il reset chiamato `aresetn`
(`pico/picorv32.v`) `genera.py` non si ferma per sbaglio (`reset riconosciuti nessuno; a caso: 2000 cicli uguali`), ma
fa una sola corsa, con il reset al 50%. Lo stesso meccanismo vale per gli ingressi di azzeramento sincrono che non si
chiamano reset (`sclr`, `clr`, `flush`): `RISULTATI.md` lo copre in generale ("uno stato raro"), e per quelli non
faccio un rilievo a parte.

### MEDIO 1: con due reset riconosciuti di verso opposto nessuna delle tre corse porta il chip fuori dal reset, e il guscio dà valori diversi senza fermarsi

Le corse "reset attivi alti" e "reset attivi bassi" danno a **tutti** i reset riconosciuti lo stesso valore attivo
(`confronto_casuale.py` r. 176-177: `{n: 1 for n in rst}` e `{n: 0 for n in rst}`). Se il chip ha un reset attivo basso
e uno attivo alto, in ognuna delle due corse uno dei due resta attivo nel 98% dei cicli.

**Controesempio.** `c/due.v`: come `reset_ni.v`, ma il reset è `if (!rst_ni || sw_rst)`.

- `genera.py --top due --verilog c/due.v`: uscita 0. Resoconto: `reset riconosciuti ['rst_ni', 'sw_rst'] ...; a caso:
  2000 cicli uguali ...; reset attivi alti: 2000 cicli uguali ...; reset attivi bassi: 2000 cicli uguali`.
- `corri.sh due tb_due due c/due.v` (`sw_rst = 0`, `rst_ni` basso per 3 cicli): uscita 0 per tutti e due
  (`guscio due: 24 Vcycle`), e le tracce sono diverse al ciclo 20: chip `q=00`, guscio `q=22`.

`RISULTATI.md` dice "due corse in più con quei reset attivi nei primi 3 cicli e poi nel 2%, una con il verso alto e una
con il verso basso". Con due reset di verso opposto la frase è falsa, e il caso non è fra i limiti scritti. Lo voto
MEDIO e non ALTO perché non ho prove che due reset di verso opposto sullo stesso chip siano comuni come un reset solo.

### BASSO 1: `RISULTATI.md` dice che `cpuregs` di PicoRV32 non è mai confrontata in modo stretto, ma nella corsa da zero del giro lo è

`RISULTATI.md` (paragrafo del confronto a ingressi a caso) dice: "in PicoRV32 la memoria `cpuregs`, senza valore
iniziale, non è mai confrontata in modo stretto, e così 6 registri e 6 uscite". Nel resoconto della corsa da zero
(`/home/claude/agw/g12r14/pico/gen/guscio_picorv32.txt`), nella corsa "reset attivi bassi" (quella giusta per
`resetn`), la lista in ordine alfabetico comincia con `alu_out_0_q, dbg_rs1val, ...`. `cpuregs` non c'è, quindi in
quella corsa è stata confrontata in modo stretto. Nella corsa "a caso" i nomi sono 9 (`cpuregs`, 5 registri e almeno 3
uscite), non 6 + 6. La frase descrive com'era al giro 11, non la versione di oggi.

## Confermati (provati da me)

- `prova_vecchio.sh` del commit, rifatta da zero in `rev-g12-est12/vecchio`: `esito: 0`, 8 min 15 s. `reset_ni` si
  ferma nella corsa "reset attivi bassi" (ciclo 27), `generato` non si ferma e dice "SOLO SULLE USCITE", `tagliato`
  si ferma al ciclo 3, `caso_pieno` al ciclo 5. Le prove controllano il messaggio giusto, non solo un'uscita diversa
  da 0.
- I confronti fatti solo sulle uscite prendono davvero una differenza. `c/gnc.v` ha registri in un `generate` più il
  `full_case` di `caso_pieno.v` sull'uscita: `genera.py` si ferma (`corsa "a caso", seme 7: ciclo 6: uscita q
  diversa`).
- Gli 11 chip dei revisori del giro 10 sono ancora presi (rifatti con il codice di oggi): `a5` al ciclo 0, `o7` e `o8`
  al ciclo 1, `sgm` al 2, `o10` al 3, `o11` al 5, `a10` al 12 e `a9` al 16, tutti nella corsa "a caso". `sg2`, `sg3`
  e `sgw` li ferma già `controlla_albero` (indice con il segno). Con `--accetta-rapporto` li prende il confronto ai
  cicli 2, 6 e 4. Quindi la frase "fermati fra il ciclo 0 e il 16" è vera.
- Il chip con operazioni larghe `c/ops2.v` (`>>>` con il segno su 100 bit, `<<` di una quantità variabile, prodotto
  100x100, confronto con il segno, memoria da 130 bit, riduzioni, ripetizioni, sottrazione su 66 bit): il confronto
  passa (2000 cicli, 99% stretto). Poi ho messo il guscio contro il chip con un banco a LFSR per 3000 cicli: le tracce
  sono uguali (l'unica riga diversa è la stampa `guscio ops2: 3000 Vcycle` mescolata con la traccia).
- PicoRV32 nella corsa da zero (`g12r14`): tre corse da 2000 cicli uguali, 142 registri e 1 memoria, come scritto.

## Aperti

- Non ho rifatto tutto `rifai_g12.sh`, come chiesto (l'ho letto in `g12r14`: 8 passi su 8, uscita 0).
- Una possibile correzione, che non ho provato: cercare `rst` e `reset` in qualunque punto del nome; fare una corsa per
  ogni combinazione di versi dei reset, o almeno ognuno da solo; oppure ricavare il verso dal FNX-IR (quale valore
  porta i registri al loro valore di reset).
