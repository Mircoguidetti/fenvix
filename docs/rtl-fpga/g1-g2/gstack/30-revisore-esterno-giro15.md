# G1-G2, revisore esterno del giro 15 (23/12/2026)

Sono un revisore indipendente: un'altra istanza di Claude, senza skill. Ho rivisto i file di `lab/rtl-fpga/g1-g2/` al
commit b9298e14. La domanda: il guscio generato è giusto, e `RISULTATI.md` dice il vero? Le mie prove sono in
`/home/claude/agw/rev-g14-est15/`: i chip in `c/`, i banchi in `tb_*.sv`, e `riproduci.sh` rifà i tre rilievi in circa
1 minuto. Non ho cambiato nessun file del repository tranne questo rapporto. Ho cancellato le cartelle `obj-*`. Non ho
rifatto `rifai_g12.sh` intero: ho letto la corsa in `/home/claude/agw/g14r1` (8 su 8, `risultato.txt`).

Strumenti: Verilator 5.054, `--binary` (quindi con `--timing`), le stesse opzioni dei banchi di `prova_vecchio.sh`
(`-Wno-fatal -Wno-lint -Wno-style --x-initial 0 --x-assign 0`). Il guscio è stato generato con `genera.py` di serie,
cioè con il confronto a ingressi a caso da 8000 cicli.

## Esito: NON PULITO (0 CRITICO, 1 ALTO, 1 MEDIO, 1 BASSO)

## Rilievi

### ALTO 1: un `timeunit` scritto fuori dal modulo nel file del chip si perde, e un banco compilato dopo va 1000 volte più veloce senza nessun messaggio

Questa è la stessa cosa dell'ALTO del giro 14, ma con la forma SystemVerilog al posto di `` `timescale ``. La correzione
del giro 14 legge solo le direttive con l'accento grave (`DIRETTIVA` in `genera.py`, r. 378). Con il preprocessore
`-E` cerca `` `timescale ``, `` `default_nettype ``, ecc. Ma le dichiarazioni `timeunit 1ns; timeprecision 1ps;`
scritte nel file del chip fuori da ogni modulo non sono direttive del preprocessore, e quindi non le vede.

Lo standard dice che valgono per i file compilati dopo. Nella stessa unità di compilazione, un modulo senza unità sua
prende quella dell'unità di compilazione (IEEE 1800-2017 §3.14.2.3, regola c). Verilator mette tutti i file in una sola
unità di compilazione, e lo fa davvero: lo mostra la prova qui sotto.

Prova (`c/tu.sv`: `timeunit 1ns; timeprecision 1ps;` in testa, poi un modulo `q <= d + 1`; `tb_tu.sv`: senza
`` `timescale `` suo, `always #5 clk = ~clk`, d cambia a ogni discesa del clock, lettura a `#120ns`; il chip o il guscio
è nell'elenco prima del banco):

| | Chip in Verilator | Guscio generato |
| --- | --- | --- |
| `genera.py` | - | uscita 0; resoconto "nessun `timescale, 0 righe dopo il modulo"; confronto "8000 cicli uguali" |
| corsa | `tb_tu: a 120ns d 41 q 42` (12 cicli) | `guscio tu: 12000 Vcycle`, `tb_tu: a 120ns d bd q be` |
| avvisi di Verilator, anche con tutti gli avvisi di serie (senza `-Wno-*`) | 0 | 0 |

Nel chip `#5` vale 5 ns, perché il banco prende `timeunit 1ns` dal file del chip. Con il guscio vale 5 ps, quindi il
guscio fa 12.000 cicli e dà q = `be` invece di `42`. Nessun messaggio. Il caso è legale (§3.14.2.3) ed è la forma che lo
standard consiglia al posto di `` `timescale ``. È meno comune di `` `timescale ``, ma l'effetto è lo stesso dell'ALTO
del giro 14. `RISULTATI.md` (r. 254-263) e il commento del modulo ("Il `timescale, le direttive e i `define del file del
chip sono ripetuti alla fine, così valgono per i file compilati dopo come con il chip") non scrivono questo limite.
`grep -rn timeunit lab/rtl-fpga/g1-g2` trova solo il rapporto del giro 14.

Due correzioni possibili:
- L'albero `--json-only` che `genera.py` legge già ha l'unità: `"timeunit":"1ns"` (`grep` su `Vtu.tree.json`, 4
  righe). Si possono ripetere nel guscio `timeunit` e `timeprecision` fuori dal modulo, dopo il modulo.
- Oppure si ferma `genera.py` se nei file del chip c'è un `timeunit` o un `timeprecision` fuori da un modulo.

### MEDIO 1: un registro dietro un indirizzo fisso non lo tocca mai il confronto a ingressi a caso, e una traduzione diversa che c'è lì passa con "100% stretto"

`RISULTATI.md` (r. 186-188) dice questo di `(* full_case, parallel_case *)`: "nell'albero di Verilator non ci sono,
quindi li prende il confronto a ingressi a caso (`chip/caso_pieno.v`)". In `chip/caso_pieno.v` la differenza si vede
a ogni ciclo, ma in un chip normale con i registri a un indirizzo no.

Prova (`c/regblk.v`): un blocco di registri, `if (we && addr == 32'h4000_0010) q <= w`, dove `w` esce da un mux
`(* parallel_case, full_case *)` come quello di `chip/timer.v`. Il banco `tb_rb.sv` scrive due volte il registro,
come fa ogni banco che lo usa:

| | Chip in Verilator | Guscio generato |
| --- | --- | --- |
| `genera.py` (8000 cicli, 5 corse) | - | uscita 0; "a caso: 8000 cicli uguali, 1 registri ... confrontati in modo stretto 100%" (lo stesso nelle 4 corse con il reset) |
| scrittura di `01` | q `11` | q `11` |
| scrittura di `04` | q `00` | q `22`, nessun messaggio |

Perché il confronto non lo vede: l'indirizzo a caso è uguale a `4000_0010` con probabilità 2^-32 a ciclo, e `we` vale 1
la metà delle volte. In 5 corse da 8000 cicli il numero di scritture atteso è 40.000 / 2^33 ≈ 5·10^-6. Quindi il
confronto non esegue mai il percorso della scrittura. Il resoconto dice lo stesso "100% stretto", perché conta i bit
dello stato confrontati, non la logica toccata.

`RISULTATI.md` scrive in generale "una differenza che gli ingressi a caso non toccano in 8000 cicli passa (per esempio
uno stato raro)", e il revisore esterno del giro 13 l'aveva lasciato aperto senza prova. Qui c'è la prova con un chip,
e il caso è comune e facile da toccare: ogni periferica ha registri a indirizzi fissi, e ogni banco li scrive. Vale per
tutto quello che solo il confronto prende (`full_case`, l'indice già tagliato da Verilator, e le traduzioni diverse non
ancora trovate), quando si trova dietro un confronto con una costante larga. Non lo conto ALTO perché serve una di
quelle traduzioni diverse proprio dietro il confronto con l'indirizzo.

Due correzioni possibili:
- Nel confronto, dare agli ingressi anche le costanti che il sorgente confronta con loro (`addr == K`). Le costanti si
  trovano nell'albero `--json-only` (nodi `EQ` con un `CONST`). È la tecnica dei fuzzer che prendono le costanti dal
  codice.
- Oppure scrivere il limite con questo esempio, e dire nel resoconto che "100% stretto" non dice quanta logica è stata
  toccata.

### BASSO 1: `` `unconnected_drive pull1 `` del file del chip non vale per le porte del guscio

`RISULTATI.md` (r. 258-260) dice che le direttive, `unconnected_drive` compresa, sono ripetute "dopo il modulo". Questo
è vero, ma la direttiva conta anche per il modulo stesso: dice quanto vale un suo ingresso lasciato scollegato. Il
guscio mette in testa solo il `` `timescale `` (`r.insert(0, scala)` in `testo_sv`), quindi il suo ingresso scollegato
vale 0.

Prova (`c/ud.v`: `` `unconnected_drive pull1 ``, poi `always @(posedge clk) if (en) q <= d`; `tb_ud.sv` lascia `en`
scollegato): chip `tb_ud: d 41 q 41`; guscio `guscio ud: 12 Vcycle`, `tb_ud: d 41 q 00`. Nessun messaggio: in Verilator
l'ingresso scollegato vale 0 e non Z, quindi il guscio non conta nessuna X. `genera.py` dà uscita 0 e scrive "2 righe
dopo il modulo".

La direttiva è rara e serve un ingresso lasciato scollegato, per questo è BASSO. Due correzioni possibili: ripetere in
testa al guscio anche le direttive che valgono al punto del modulo del chip, oppure scrivere il limite.

## Confermati (provati, nessun rilievo)

- I `` `define `` con argomenti, con valori di serie (`DEF(a=8'd5)`), su più righe con `\`, con `` `" `` e con
  ` `` `: `--dump-defines` li dà interi e il raggruppamento di `macro()` in `direttive_da_verilog` li tiene interi. Il
  commento dopo una macro viene tolto, ma non cambia il valore.
- `unique case` con `default` e rami fatti di nomi di un `enum` (`c/fsm_enum.sv`) o di `localparam` (`c/fsm_par.v`):
  non fermano `genera.py`, perché i nomi sono già costanti nell'albero. Il confronto passa.
- Clock che vale 1 al tempo 0 con tre forme di banco (`bit c = 1; wire clk = c;`, `assign clk = c`, `initial clk = 1`,
  `c/cnt.v`, `tb_t0_*.sv`): il chip e il guscio danno le stesse righe a `t1` e `t101`, e lo stesso numero di fronti.
- `prova_vecchio.sh` prende davvero il guasto del giro 14. La riga `scala` vuole "a 120ns d 61 q 62" e "12 Vcycle":
  senza il `` `timescale `` il guscio farebbe 12.000 Vcycle, e senza il `` `define `` d partirebbe da 20 e non da 40
  (lo stesso banco con `c/tu.sv`, senza `SC_PIU`, dà `d 41`). Le altre righe nuove (`reset_quattro`, `timer`,
  `trappola`) controllano l'uscita diversa da 0 e il nome della corsa.
- `risultati/semi.txt` torna con `RISULTATI.md`: con 2000 cicli 14/20 e 15/20; con 8000 cicli 10/10 e 10/10;
  `reset_lungo` 20/20.
- `guscio_comune.cpp`, riletto: X/Z (aval e bval per `svLogic` §H.7.2), maschera dell'ultima parola, uscite a pezzi da
  32 bit, sha256. Non ho trovato errori.

## Aperti (non contati)

- Nei simulatori commerciali non ho verificato l'ALTO 1. Lì dipende da come mettono i file nelle unità di compilazione:
  per esempio, Questa di serie fa un'unità per file. In Verilator l'effetto c'è.
- Non ho provato altre cose che il file del chip mette nell'unità di compilazione (`$unit`): `localparam`, `typedef`,
  `import` fuori dal modulo. Se il banco le usa, con il guscio di solito non si costruisce, quindi si ferma. Un caso con
  una rete implicita è possibile in teoria, ma non l'ho provato.
