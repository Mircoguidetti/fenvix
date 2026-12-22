# N5, piano C e correzione di `memorie_tolte`: revisione del codice con la skill gstack `review` (full review, `--all-specialists`)

## Cosa ha verificato / cosa NON ha verificato

Verificato (MISURATO, comandi e risultati sotto; programmi e file in `/tmp/r55`, i controesempi copiati per intero
in questo file):
- Tre design validi accettati dal convertitore di 47210950 (uguale a HEAD c4d21662 nelle cartelle del bersaglio) e
  diversi da Verilator al tick attivo 0 in tutte e 4 le corse (semi 13 e 17, modi v2 e v0):
  1. memoria piccola in un sotto-modulo con un parametro che cambia il numero di elementi (rilievo 1, regressione
     del commit 47210950: l'albero di d5f512aa lo ferma);
  2. memoria piccola con un elemento scritto a pezzi di bit e un elemento scritto solo con una costante (rilievo 2,
     c'era già: anche d5f512aa lo accetta sbagliato);
  3. reset attivo basso come `posedge` di un filo negato (D6) dichiarato uguale nei due rami di un
     `` `ifdef VERILATOR `` più un `` `line `` in un altro modulo (rilievo 3, c'era già: anche d5f512aa lo accetta).
- Lo stesso difetto del rilievo 1 dà anche una fermata di troppo (memoria tenuta tutta da circt-verilog, fermata):
  la correzione chiesta da Mirco per le memorie con 3 varianti di parametri non copre le memorie divise in registri.
- `test_converti2.py` rifatto: 68 su 68 come atteso (come `risultato_test_converti2.txt`).
- `misura_giro14c.sh` rifatto: i 4 `c14_x*` 0 differenze, i 3 `c14_d6*` fermati da D6 (come la sezione del piano C
  di `risultato_giro14c.txt`).
- Prova a caso con semi nuovi, 1 processo: `fuzz_n5.py 400 7777`: 0 accettati diversi (18 uguali, 382 fermati);
  `fuzz_nomi.py 300 7778`: 0 accettati diversi (35 uguali, 265 fermati).
- Verilator 5.054 applica un `` `line `` anche dentro un `` `ifndef VERILATOR `` (rami saltati): per `c14_d6a` dà
  a `b` e `k` la posizione 10:13 come circt-verilog (rilievo 4).
- Nomi dei blocchi generate senza nome: Verilator e circt-verilog li chiamano in modo diverso in due forme
  (`else if` e `if (1) if (P)`): `.genblk1.r` contro `genblk1.r`, `genblk3.genblk1.r` contro `genblk3.r`. Con queste
  forme il registro risulta "sparito" e la sonda lo ferma (non arriva): fermata di troppo, non un valore sbagliato;
  provato un caso costruito per far coincidere un nome con un altro registro (`g3.v`): Verilator lo rifiuta
  ("Duplicate declaration of generate block"). Non è un rilievo.

NON verificato:
- La sonda dei registri (registri_diversi_da_zero, zeri_arrivati) su forme diverse da quelle provate qui (blocchi
  generate senza nome, registri scritti a pezzi di bit, porte): letta, nessun controesempio trovato.
- `_elementi_per_nome` con `` `line `` (il nome si legge dal file vero alla riga logica): non provato; il rilievo 2
  mostra già che contare i registri senza nome per nome non basta.
- Le corse a caso dell'autore (`fuzz/esiti/*pianoC*`): non rifatte; solo lette le righe di `risultato_fuzz_giro14.txt`.
- I 74 controesempi dei giri 8-14 con il piano C: rifatti solo i 7 `c14_*` e le 3 `fpga_ram_varianti*` (sotto).
- PicoRV32 (`.fnx` 72a19ad2…cbeb, 621.533 cicli) e 2×PicoRV32: non rifatti.

## Chi, quando, cosa

- Revisore: istanza di Claude (Opus 5.5) lanciata come revisore del codice, con solo i file e la domanda.
- Data: 22/12/2026.
- Repo `/home/user/fenvix`, ramo `claude/agenti`, HEAD c4d21662 (nelle cartelle del bersaglio uguale a 47210950:
  `git diff 47210950 c4d21662 --stat -- lab/rtl-fpga/fase1 lab/rtl-fpga/n5-clock` vuoto).
- Bersaglio: `git diff d5f512aa 47210950 -- lab/rtl-fpga/fase1 lab/rtl-fpga/n5-clock docs/rtl-fpga/n5-clock
  docs/rtl-fpga/contratti/FNX-IR-v2.md` (40 file, 2.296 righe cambiate), e il codice risultante di `converti.py`
  (`mlir_da_verilog`, `valori_iniziali_non_supportati`, `stato_senza_iniziale`, `_scritture`,
  `registri_diversi_da_zero` e `sonda_con`, `zeri_arrivati`, `_valori_iniziali_llhd`, `_inserisci_iniziali`,
  `colonna_del_nome`, `memorie_tolte`, `_elementi_per_nome`), `converti2.py` (`_sorgente_negedge`),
  `forme_negedge.py`, `test_converti2.py`, i controesempi `c14_*` e i programmi di misura, `fuzz/`,
  `RISULTATI-n5.md`, `PROGETTO-n5.md`, `FNX-IR-v2.md`.
- Domanda: per ogni design accettato, stessi valori di Verilator (copia 0, `--x-initial 0`) a ogni tick, o fermata
  con un messaggio.

## Esito: **NON PULITO** — 2 CRITICI, 1 ALTO, 0 MEDI, 1 BASSO

| # | Voto | Dove | In breve |
|---|---|---|---|
| 1 | CRITICO | `converti.py:1426-1432` (`memorie_tolte`, voce unica per nome) | memoria divisa in registri in un modulo con parametri che cambiano il numero di elementi: si controlla ogni variante con il numero di elementi di una sola copia di Verilator; accettata con un elemento sostituito da una costante (0x50 contro 0x0), e fermata di troppo nell'altro ordine. Regressione di 47210950 |
| 2 | CRITICO | `converti.py:1451-1458` (`memorie_tolte` + `_elementi_per_nome`) | un elemento scritto a pezzi di bit diventa due registri senza nome e conta come due elementi: un altro elemento sostituito da una costante passa (0x5 contro 0x0). C'era dal giro 10 |
| 3 | ALTO | `converti2.py:237-239`, `forme_negedge.py:139-153` (D6) | stessa dichiarazione nei due rami di un `` `ifdef VERILATOR `` + `` `line `` in un altro modulo: D6 legge la forma buona dell'altra variabile con lo stesso nome; accettato, uscita 0x0 contro 0x5. C'era già con d5f512aa |
| 4 | BASSO | `RISULTATI-n5.md` (§8, giro 14), `FNX-IR-v2.md` (D2/D6), `misura_giro14c.sh` (intestazione) | "`` `line `` visto solo da circt-verilog" per `c14_d6a`: misurato falso, Verilator 5.054 lo applica anche nel ramo saltato |

Frasi dei documenti smentite dalle misure (dentro i rilievi): FNX-IR-v2.md "dentro una memoria che circt-verilog
tiene non si controlla che un elemento non sia sostituito con una costante (nelle prove non succede, non è
dimostrato)" e RISULTATI-n5.md, NON verificato, "nelle prove non è successo": il rilievo 2 è proprio questo caso,
accettato e sbagliato; per la regola di Mirco del 22/12 la forma deve fermarsi, non basta scriverla nei limiti.

Strumenti usati: `source /home/claude/strumenti/ambiente.sh` (circt-verilog e firtool 1.165, Verilator 5.054).
Banco: `/tmp/r55/prova.py` (stesso uso di `misura_memorie_varianti.sh`: `prova2.prepara` + `prova2.corsa`, confronto
stretto di registri, memorie e uscite a ogni tick attivo, copia 0 e copia con `--x-initial unique`; semi 13 e 17,
modi v2 e v0, 200 tick attivi) e `/tmp/r55/provaself.py` (lo stesso, con `@SELF@` sostituito dal percorso del file
come in `misura_giro14c.sh`). Albero di d5f512aa per il confronto: `git archive d5f512aa lab/rtl-fpga/fase1
lab/rtl-fpga/n5-clock/fnxir2 | tar -x -C /tmp/r55/old`, scelto con `R55_FNXIR2=/tmp/r55/old/lab/rtl-fpga/n5-clock/fnxir2`.

---

## Rilievo 1 — CRITICO: `memorie_tolte` controlla ogni variante con il numero di elementi di una sola copia (regressione di 47210950)

Codice (`lab/rtl-fpga/fase1/fnxir/converti.py`, 47210950):

```python
    for a in sonda["array"]:
        # Verilator fa una copia del modulo per ogni insieme di parametri: la stessa memoria arriva una volta per
        # copia; si conta una volta sola, e ogni hw.module la deve tenere (...)
        lista = per_modulo.setdefault(a["modulo"], [])
        if not any(b["nome"] == a["nome"] for b in lista):
            lista.append(a)
    ...
            mancano = [a for a in mancano if "." in a["nome"] or not a.get("elementi")
                       or elementi.get(h, {}).get(a["testo"], 0) < a["elementi"]]
```

Le voci di Verilator hanno lo stesso nome ma `elementi` diverso se un parametro cambia la grandezza dell'array: la
correzione tiene la prima voce e controlla **tutte** le varianti con il suo numero di elementi. Se la prima copia ha
meno elementi, una variante più grande in cui circt-verilog ha sostituito un elemento con una costante passa.

Controesempio (`/tmp/r55/controesempi/r55_mem_varianti_elementi.v`, file completo):

```verilog
module t(input clk, input a, input [7:0] x, output [7:0] y);
  wire [3:0] y0, y1;
  s #(.N(2)) u0(.clk(clk), .x(x[3:0]), .a(a), .y(y0));
  s #(.N(3)) u1(.clk(clk), .x(x[3:0]), .a(a), .y(y1));
  assign y = {y1, y0};
endmodule
module s #(parameter N = 3)(input clk, input [3:0] x, input a, output [3:0] y);
  reg [3:0] sm [0:N-1];
  always @(posedge clk) if (a) begin sm[0] <= x; sm[1] <= x + 4'd1; sm[N-1] <= (N > 2) ? 4'd5 : x; end
  assign y = sm[N-1] ^ sm[0];
endmodule
```

Con N=3, `sm[2]` è scritto solo con la costante 5: circt-verilog lo toglie e mette 5 dal tick 0, Verilator parte
da 0. Lettura del convertitore (`/tmp/r55/dbg.py`): voci `elementi: 2` (copia `s__N2`, la prima) e `elementi: 3`;
hw.module `s` e `s_0` con 2 registri senza nome ciascuno (`elementi: {'s': {'sm': 2}, 's_0': {'sm': 2}}`);
`tolte: []`.

```
$ R55_FNXIR2=/tmp/r55/new/lab/rtl-fpga/n5-clock/fnxir2 python3 -I prova.py m2.v t clk=2     # 47210950
  seme 13 modo v2: DIFFERENZA: tick attivo 0 (tick base 0): uscita y diversa: interprete 0x50, verilator 0x0
  seme 13 modo v0: DIFFERENZA: tick attivo 0 (tick base 0): uscita y diversa: interprete 0x50, verilator 0x0
  seme 17 modo v2: DIFFERENZA: tick attivo 0 (tick base 0): uscita y diversa: interprete 0x50, verilator 0x0
  seme 17 modo v0: DIFFERENZA: tick attivo 0 (tick base 0): uscita y diversa: interprete 0x50, verilator 0x0
$ R55_FNXIR2=/tmp/r55/old/lab/rtl-fpga/n5-clock/fnxir2 python3 -I prova.py m2.v t clk=2     # d5f512aa
FERMATO: costrutto che circt-verilog 1.165 traduce in modo diverso da Verilator e dallo standard (memoria senza
valore iniziale che circt-verilog non tiene come memoria: s.sm (e,8:13,8:15)): ...
```

Stesso difetto, altro ordine delle copie: fermata di troppo (`/tmp/r55/controesempi/r55_mem_varianti_fermata_di_troppo.v`,
file completo):

```verilog
module t(input clk, input a, input [7:0] x, output [7:0] y);
  wire [3:0] y0, y1;
  s #(.N(2)) u0(.clk(clk), .x(x[3:0]), .a(a), .y(y0));
  s #(.N(3)) u1(.clk(clk), .x(x[3:0]), .a(a), .y(y1));
  assign y = {y1, y0};
endmodule
module s #(parameter N = 2)(input clk, input [3:0] x, input a, output [3:0] y);
  reg [3:0] sm [0:N-1];
  always @(posedge clk) if (a) begin sm[0] <= x; sm[1] <= x ^ 4'd1; sm[N-1] <= x + 4'd1; end
  assign y = sm[N-1] ^ sm[0] ^ sm[1];
endmodule
```

Tutti gli elementi sono scritti con dati e circt-verilog li tiene tutti (`s`: 2 registri, `s_0`: 3), ma la prima
voce ha `elementi: 3` e la variante con N=2 si ferma: `tolte: ['s.sm (e,8:13,8:15)']`, messaggio "memoria ... che
circt-verilog non tiene come memoria". È la stessa classe di fermata per sbaglio che il commit voleva togliere
(richiesta di Mirco, `fpga_ram_varianti3.v`), rimasta per le memorie divise in registri.

Perché `test_converti2` non lo vede: i 3 casi nuovi hanno array di grandezza fissa (`[0:15]`, `[0:1]`), solo la
larghezza o una costante cambiano con il parametro.

Correzione proposta (non fatta: revisione in sola lettura): tenere tutte le voci e assegnare a ogni hw.module la
voce della sua copia (per esempio contando gli elementi attesi per variante dal `declRange` della copia giusta), o,
più semplice e prudente, togliere i doppioni solo se hanno lo stesso `elementi` e controllare ogni variante con il
**massimo** (il rilievo resta una fermata di troppo nell'altro ordine, mai un valore sbagliato). Test da aggiungere:
i due file sopra.

## Rilievo 2 — CRITICO: un elemento scritto a pezzi di bit conta come due elementi (c'era dal giro 10)

Codice (`converti.py`, `memorie_tolte` e `_elementi_per_nome`): per un array diviso in registri si contano i
`seq.firreg` senza nome la cui posizione cade sul nome dell'array e si accetta se sono almeno tanti quanti gli
elementi (`elementi.get(h, {}).get(a["testo"], 0) < a["elementi"]`). Se circt-verilog divide **un** elemento in più
registri (scritture di pezzi di bit), il conto sale e copre un elemento tolto.

Controesempio (`/tmp/r55/controesempi/r55_mem_elemento_diviso.v`, file completo):

```verilog
module t(input clk, input a, input [7:0] x, output [7:0] y);
  reg [3:0] sm [0:1];
  always @(posedge clk) if (a) begin sm[0] <= 4'd5; sm[1][1:0] <= x[1:0]; sm[1][3:2] <= x[3:2]; end
  assign y = {sm[1], sm[0]};
endmodule
```

circt-verilog 1.165 (hw.module `t`, `/tmp/r55/dbg.py`):

```
    %3 = seq.firreg %2 clock %clk : i2
    %5 = seq.firreg %4 clock %clk : i2
elementi: {'t': {'sm': 2}}
tolte: []
```

`sm[0]` (solo la costante 5) è tolto, `sm[1]` diventa due registri di 2 bit: 2 ≥ 2 elementi, accettato.

```
$ python3 -I prova.py e1.v t clk=2                       # 47210950 (HEAD)
  seme 13 modo v2: DIFFERENZA: tick attivo 0 (tick base 0): uscita y diversa: interprete 0x5, verilator 0x0
  seme 13 modo v0: DIFFERENZA: tick attivo 0 (tick base 0): uscita y diversa: interprete 0x5, verilator 0x0
  seme 17 modo v2: DIFFERENZA: tick attivo 0 (tick base 0): uscita y diversa: interprete 0x5, verilator 0x0
  seme 17 modo v0: DIFFERENZA: tick attivo 0 (tick base 0): uscita y diversa: interprete 0x5, verilator 0x0
$ R55_FNXIR2=/tmp/r55/old/... python3 -I prova.py e1.v t clk=2      # d5f512aa: stesse 4 differenze
```

Controllo: lo stesso con i pezzi di `sm[1]` scritti sotto condizioni diverse (`e2.v`) circt-verilog lo tiene come
`!hw.array<2xi4>` e il convertitore lo accetta con 0 differenze; quindi il buco è il conteggio, non la forma.

Questo smentisce le frasi "dentro una memoria che circt-verilog tiene non si controlla che un elemento non sia
sostituito con una costante (nelle prove non succede, non è dimostrato)" (`FNX-IR-v2.md`) e "nelle prove non è
successo" (`RISULTATI-n5.md`, NON verificato). Per la regola di Mirco la forma va fermata.

Correzione proposta: contare gli elementi per **posizione di scrittura dell'elemento** (indice costante nel lato
sinistro) invece che per nome, o fermare quando i registri senza nome sul nome dell'array non sono esattamente uno
per elemento e tutti della larghezza dell'elemento (`: iW` con W = larghezza dell'elemento). La seconda è una riga e
ferma anche `e1.v` (registri `i2` con elementi `i4`).

## Rilievo 3 — ALTO: D6 aggirato con la stessa dichiarazione nei due rami di un `` `ifdef VERILATOR `` (c'era già)

Codice: `forme_negedge.py` legge le liste di sensibilità nell'albero di Verilator sui file veri e le mette sotto la
posizione (file, riga logica, colonna) della dichiarazione; `converti2._sorgente_negedge` cerca il registro del MLIR
con la **sua** posizione (quella di circt-verilog) e tiene solo i blocchi delle variabili con lo stesso nome. Se le
due posizioni della stessa variabile sono diverse (Verilator la vede in un ramo di un `ifdef`, circt-verilog
nell'altro, con lo stesso testo) e un'altra variabile con lo stesso nome sta, per tutti e due gli strumenti, nella
posizione vista da circt-verilog, il registro con la forma vietata legge la forma dell'altra.

Controesempio (`/tmp/r55/controesempi/r55_d6_ifdef_line.v`, file completo; `@SELF@` è il percorso del file, messo
dal programma come in `misura_giro14c.sh`; top `q`, `--clock clk=2`, reset `rst_n`):

```verilog
module s(input clk, input rst_n, input [3:0] x, output [3:0] o);
`line 13 "@SELF@" 0
  reg [3:0] k = 4'd0;
`line 5 "@SELF@" 0
  always @(posedge clk or negedge rst_n) if (!rst_n) k <= 4'd0; else k <= x;
  assign o = k;
endmodule
module q(input clk, input rst_n, input [3:0] x, output [3:0] o0, output [3:0] o1);
  wire rst = ~rst_n;
`ifdef VERILATOR
  reg [3:0] k = 4'd0;
`else
  reg [3:0] k = 4'd0;
`endif
  always @(posedge clk or posedge rst) if (rst) k <= 4'd5; else k <= k + x;
  s u(.clk(clk), .rst_n(rst_n), .x(x), .o(o1));
  assign o0 = k;
endmodule
```

Il circuito è lo stesso per i due strumenti (le due righe dei rami sono identiche). `q.k` ha il reset attivo basso
scritto come `posedge` di un filo negato (vietato da D6). Posizioni: circt-verilog mette `q.k` a 13:13 (ramo
`else`), Verilator a 11:13; `s.k` è a 13:13 per tutti e due (`` `line 13 ``). La chiave 13:13 ha solo il blocco di
`s.k` (nome `k`, `negedge rst_n`): `q.k` passa.

```
$ python3 -I provaself.py d6y.v q clk=2 rst_n             # 47210950 (HEAD)
  seme 13 modo v2: DIFFERENZA: tick attivo 0 (tick base 0): uscita o0 diversa: interprete 0x0, verilator 0x5
  seme 13 modo v0: DIFFERENZA: tick attivo 0 (tick base 0): uscita o0 diversa: interprete 0x0, verilator 0x5
  seme 17 modo v2: DIFFERENZA: tick attivo 0 (tick base 0): uscita o0 diversa: interprete 0x0, verilator 0x5
  seme 17 modo v0: DIFFERENZA: tick attivo 0 (tick base 0): uscita o0 diversa: interprete 0x0, verilator 0x5
$ R55_FNXIR2=/tmp/r55/old/... python3 -I provaself.py d6y.v q clk=2 rst_n     # d5f512aa: stesse 4 differenze
```

Controllo con lo stesso circuito senza `ifdef` (`/tmp/r55/controesempi/r55_d6_controllo_senza_ifdef.v`: le righe
10-12 e 14 vuote, la dichiarazione di `q.k` a riga 13 per tutti e due): fermato, "registro u/k: reset attivo basso
non scritto come `negedge porta` nel sorgente: non supportato (D6 ...)".

Non è il limite scritto in `forme_negedge.py` e in RISULTATI ("due circuiti diversi con le stesse posizioni,
`ifdef VERILATOR` con la stessa variabile scritta in modo diverso"): qui il circuito è uguale e le posizioni sono
diverse. Voto ALTO e non CRITICO perché servono insieme `` `ifdef VERILATOR `` e `` `line ``, forma rara in un
design vero; resta un valore sbagliato in silenzio, quindi per la regola di Mirco deve fermarsi.

Correzione proposta: cercare le forme per (modulo, nome con il prefisso del blocco generate) invece che per
posizione (il nome del MLIR dopo il percorso dell'istanza dà già modulo e nome), o fermare quando per un nome di
registro le posizioni di Verilator e di circt-verilog non coincidono (per esempio una sola variabile con quel nome
nel modulo e la sua posizione uguale a quella del MLIR).

## Rilievo 4 — BASSO: "`` `line `` visto solo da circt-verilog" è falso per `c14_d6a`

`RISULTATI-n5.md` §8 (giro 14): "`c14_d6a` con il `` `line `` visto solo da circt-verilog"; `FNX-IR-v2.md` (D2/D6):
"con `` `line `` (anche visto solo da circt-verilog)"; intestazione di `misura_giro14c.sh`: "d6a con il `line visto
solo da circt-verilog". Misura (`c14_d6a_line_ifndef.v` con `@SELF@` sostituito, albero finale di Verilator 5.054 e
MLIR di circt-verilog 1.165):

```
Verilator:     b f,10:13,10:14      k f,10:13,10:14
circt-verilog: %k = seq.firreg ... loc(#loc7)   %b = seq.firreg ... loc(#loc7)   #loc7 = loc("d6a/q.v":10:13)
```

Verilator applica il `` `line `` anche dentro il ramo saltato di `` `ifndef VERILATOR `` (anche `/tmp/r55/dd/q.v`:
`q.k` a riga logica 3 per tutti e due, alla riga vera 11). Il controesempio resta valido (le due variabili hanno la
stessa chiave), è sbagliata solo la spiegazione. Correzione: scrivere che Verilator 5.054 applica il `` `line `` anche
nel ramo saltato, e che il caso di posizioni davvero diverse è quello del rilievo 3.

---

## Prova a caso (semi nuovi, 1 processo)

```
python3 -I lab/rtl-fpga/n5-clock/fuzz/fuzz_n5.py 400 7777 1 /tmp/r55/fz_n5_7777
400 casi su 400 (seme 7777, da 0, 200 tick attivi per modo): accettato_uguale 18, fermato 382
python3 -I lab/rtl-fpga/n5-clock/fuzz/fuzz_nomi.py 300 7778 1 /tmp/r55/fz_nomi_7778
300 casi su 300 (seme 7778, da 0, 200 tick attivi per modo): accettato_uguale 35, fermato 265
```

Nessun accettato diverso. La grammatica di `fuzz_n5.py` non ha memorie con grandezza che dipende da un parametro né
elementi scritti a pezzi di bit, e nessuna delle due prove ha `` `ifdef VERILATOR `` con lo stesso testo nei due
rami insieme a un `` `line `` in un altro modulo: non potevano vedere i rilievi 1-3.

---

## Passi della skill gstack `review` (eseguita a mano)

Il binario gstack non è installato (`~/.claude/skills/gstack/bin/` assente): ogni comando gstack è stato sostituito
dal passo a mano scritto qui. Codex non c'è e la domanda vieta altri revisori: niente sotto-agenti; gli specialisti
e l'audit dei casi limite sono stati fatti da me, in linea, leggendo le loro liste.

- Preambolo (`gstack-skill-start`, telemetria): non eseguibili; modo degradato, `SESSION_KIND` interattivo trattato
  come sola lettura (la domanda vieta modifiche al repo tranne questo rapporto).
- Step 0, base: data dalla domanda (`d5f512aa`), niente PR. Step 1: diff non vuoto; `BASE_REFRESH`: non fatto
  (nessun fetch: base fissa per commit). `gstack-contributor-mode`, `gstack-review-log`, `gstack-review-precision`,
  `gstack-gate-diff`: assenti, sostituiti dalla lettura del diff e dall'inventario a mano sotto.
- Step 1.5, scope drift e plan-completion: nessun piano legato al ramo (`docs/designs/` non c'è); fonti di intento:
  i commit `bd6b160a` (piano C) e `47210950` (memorie), `PROGETTO-n5.md` §giro 14, RISULTATI §8. Niente `TODOS.md`.
  - [DONE] niente 0 scritti nei file: `copie_con_zeri`, `posizioni_vere`, `_albero_dei_file`, `_colonna_vera`,
    `_CARTELLE_ZERI` tolti; `grep` senza resti in `lab/rtl-fpga` (solo testi non collegati in `isa-v4`, `core-v4`).
  - [DONE] ogni registro senza valore iniziale alla sonda (`stato_senza_iniziale`: solo "candidati", modo
    "dichiarazione" per `always_ff`).
  - [DONE] D2/D6 con il nome del registro (`converti2._sorgente_negedge`, `forme_negedge.leggi_albero`); buco
    residuo nel rilievo 3.
  - [PARTIAL] memorie con 3 varianti di parametri: le 3 `fpga_ram_varianti` passano (MISURATO dall'autore,
    `risultato_memorie_varianti.txt`), ma per le memorie divise in registri con grandezza dal parametro restano sia
    la fermata di troppo sia un valore sbagliato (rilievo 1). IMPACT: HIGH. In un'esecuzione non interattiva la
    skill dice di riportare "REQUIREMENTS MISSING" e continuare.
  - Scope Check: REQUIREMENTS MISSING. Intent: piano C + correzione delle memorie. Delivered: piano C e correzione
    parziale. Diff read: full per il codice (`converti.py`, `converti2.py`, `forme_negedge.py`,
    `test_converti2.py`, programmi di misura) e per i documenti del bersaglio; i file `.xz` degli esiti letti solo
    attraverso `risultato_fuzz_giro14.txt`. Undeclared behavior changes: nessuno oltre a quelli scritti in §8 (gli 8
    casi di `test_converti2` passati da accettati a fermati sono dichiarati).
- Step 2, checklist: letta tutta (`/tmp/gstack/review/checklist.md`); `references/blocker-gate.md`,
  `references/secondary-flows.md`, `greptile-triage.md` (Step 2.5): non presenti nella copia della skill, nessun bot.
  PR type: mixed (Python, shell, Markdown).
- Step 3 e full-workflow: diff letto; Step 3.4 (versioni): non applicabile, nessun VERSION. Step 3.5 gate scan a
  mano: hunk di test in `test_converti2.py` (8 attese passate da `None` a "registro senza valore iniziale tolto", 3
  casi nuovi), risultati rigenerati (`risultato_test_*.txt`, `risultato_due_pico.txt`, `risultato_misura_t7.txt`),
  nessun test tolto o saltato. Domanda Gate Integrity: le 8 attese cambiate seguono la decisione del piano C scritta
  nel diff (RISULTATI §8, PROGETTO §giro 14) e i casi restano fermati con messaggio: giustificate, non un rilievo.
  Banned terms, slop scan, learnings: strumenti assenti.
- Step 4, passo critico (checklist Pass 1 e Pass 2): SQL, corse, LLM, iniezione nella shell (i `subprocess` usano
  liste di argomenti, nessun `shell=True`), completezza dei valori: nessun rilievo oltre ai 4. Enum & Value
  Completeness: il formato di ritorno di `forme_negedge` è cambiato (coppie (nome, voci)): consumatori cercati con
  `grep` (`converti2.py`, `prova2.py`, `misura_t7.py`, `test_converti2.py`): passano il dizionario a `converti2`,
  che è l'unico a leggerlo; nessun consumatore rotto. Controlli prima di "clean": sentinelle (`elementi` None →
  fermata, giusto), effetti collaterali (nessuno globale dopo la tolta di `_CARTELLE_ZERI`), ordine delle chiamate
  (`memorie_tolte` prima di `registri_diversi_da_zero`, invariato), guardie allargate: la voce unica per nome
  (rilievo 1) è proprio una guardia allargata.
- Step 4.5, Review Army con `--all-specialists` (in linea, niente sotto-agenti; `Dispatching 0 specialists` come
  sotto-agenti per la regola della domanda): testing (rilievi 1-3 non coperti da `test_converti2`: test proposti
  nei rilievi), maintainability (nessun rilievo: codice tolto pulito), security (nessuno: file temporanei in
  `tempfile`, argomenti in lista), performance (la sonda rifà circt-verilog al più 2 volte: nessun rilievo),
  data-migration e api-contract (non applicabili: nessuno schema, nessuna API esterna; il formato interno di
  `forme_negedge` vedi sopra), simplification (nessun rilievo), state-machines (nessuna macchina a stati nel diff),
  cross-cutting (diff > 200 righe: confini fra Verilator e circt-verilog, cioè posizioni, nomi dei blocchi generate,
  copie dei moduli per parametri: da qui i rilievi 1 e 3 e la verifica dei nomi `genblk`).
- Step 4.8, audit dei casi limite (rubrica "defensive-security and chaos engineer", in linea): ingressi limite
  provati con file veri (array con grandezza da parametro, elementi a pezzi, `ifdef`/`line`, blocchi generate senza
  nome, firmem e `read_port`): rilievi 1-3. `CODEX_MODE: not_installed`; outside voice non disponibile (la domanda
  vieta altri revisori): copertura esterna mancante, scritta qui.
- Confidence: rilievi 1-3 10/10 (rifatti con il banco, 4 corse su 4), rilievo 4 10/10 (misura diretta).
  `gstack-review-precision gate` (richiesto con CRITICAL ≥ 1): assente; al suo posto ogni rilievo critico è stato
  rifatto con il banco su HEAD e sull'albero di d5f512aa.
- Step 5 Fix-First: sola lettura, nessuna correzione applicata (correzioni proposte nei rilievi). Step 5.0 (riuso
  delle scelte di salto): nessuna scelta precedente. Step 5.8: `gstack-review-log` assente; esito scritto qui.

Pre-Landing Review: 4 issues (2 critical, 2 informational per la scala gstack; nella scala del progetto 2 CRITICI,
1 ALTO, 1 BASSO)
- [CRITICAL] (10/10) lab/rtl-fpga/fase1/fnxir/converti.py:1426-1432 — voce unica per nome in `memorie_tolte`: valore
  sbagliato con memorie divise in registri di grandezza diversa per parametro; fermata di troppo nell'altro ordine.
- [CRITICAL] (10/10) lab/rtl-fpga/fase1/fnxir/converti.py:1451-1458 — elementi contati per nome: un elemento diviso
  in più registri copre un elemento tolto.
- [CRITICAL per gstack, ALTO per il progetto] (10/10) lab/rtl-fpga/n5-clock/fnxir2/converti2.py:237-239 — D6 per
  posizione: `ifdef VERILATOR` con lo stesso testo + `line` lo aggira.
- [INFORMATIONAL] (10/10) docs/rtl-fpga/n5-clock/RISULTATI-n5.md (§8 giro 14), FNX-IR-v2.md, misura_giro14c.sh —
  "`line visto solo da circt-verilog" falso.
Gate edits: 8 attese di `test_converti2.py` da accettato a fermato, giustificate dal piano C scritto nel diff;
nessuna rilassata.
