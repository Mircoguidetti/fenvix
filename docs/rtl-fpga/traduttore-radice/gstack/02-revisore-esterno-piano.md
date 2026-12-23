# Revisore esterno, piano "traduttore-radice", giro 1 (23/12/2026)

Revisore esterno indipendente (un'altra istanza di Claude: solo i file e la domanda). Piano letto:
`docs/rtl-fpga/traduttore-radice/PIANO.md`, sha256 `f31f6f349e9114e8…`, 231 righe.

**Verdetto: NON PULITO.** 1 CRITICO, 4 ALTI, 6 MEDI, 1 BASSO, tutti provati. La strada tecnica è buona (sui registri
interi non sono riuscito a farla sbagliare), ma: la sonda sbaglia in silenzio su 4 file che sono già nella lista 5.2 del
piano; il criterio 5.1 non si può raggiungere con il banco indicato; il criterio 5.3 può dire "sbagliato" a un chip
giusto e "riesce" a una prova in cui nessun chip passa. La scelta di dove gira il lavoro è giusta.

## Cosa ha verificato / cosa NON ha verificato

Verificato (MISURATO, dopo `. /root/amb.sh`):
- circa 100 file Verilog scritti da me, 145 casi a caso di un mio generatore, i 137 controesempi N5 a file singolo
  (136 con un esito, 1 fa cadere il banco), 260 casi dei generatori del repo, PicoRV32; quasi tutti anche con il
  convertitore di oggi;
- ogni confronto è `prova2.prepara` + `prova2.corsa` del repo, contro Verilator sul file originale, modi v2 e v0.
  Per fare prima, il runtime di Verilator è compilato una volta e la copia 1 è uguale alla copia 0 (nel banco è solo
  informazione), tranne dove scrivo "maschera".

NON verificato:
- nessuno dei 22 chip è stato convertito né simulato. Ho solo letto il testo dei sorgenti (`grep`): porte, commit, celle
  di clock. La scelta resta alla cieca;
- la correzione completa del rilievo 1 (manca `hw.bitcast` nel convertitore);
- la velocità dei chip convertiti: ho solo la grandezza del `.fnx` di PicoRV32.

Comando per rifare: `python3 -I -B /tmp/rev_est_piano/corri.py [--oggi] [--sonda CARTELLA] [--p1] --clock clk=2
[--reset r] FILE`. File in `/tmp/rev_est_piano/c/`. `/tmp` non dura: i controesempi principali sono anche qui sotto.

## Punti confermati

- **Le 26 forme.** Oggi: 23 diverse e 2 fermate sui 25 file rifatti (`pm_cr_include_D` provato solo con la sonda).
  Sonda: 24 passano, 2 si fermano per il nome doppio. Come dice il piano.
- **Registri interi.** 145 casi a caso su 145 uguali: valori iniziali nella dichiarazione o in `initial`, pezzi scritti
  da più blocchi, indici al contrario, reset `posedge`/`negedge` diretti e negati, discesa, due clock, sotto-moduli.
- **Casi del repo** (primi 45 `mem`, 45 `vicine`, 45 `bersaglio2`, 35 `firmem`, 90 `fuzz_n5`), confrontati con gli
  esiti salvati: 85 passa → passa, 46 fermato → passa, 0 passa → fermato, 0 passa → diverso.
- **PicoRV32** con la sonda, confrontato per la prima volta: 0 differenze, 3 semi × 1000 tick, 150 registri e 1 memoria
  (maschera solo sugli X, rilievo 4). 150 registri contro 142 di oggi: "8 in più" è giusto. Il `.fnx` passa da 2444 a
  2480 righe.
- **Passi di circt.** Con `--mlir-print-ir-before-all`, i passi stampati da `circt-verilog --ir-hw` dopo
  `convert-moore-to-core` sono gli stessi, nello stesso ordine, di P1 + `convert-scf-to-cf` + P2 + P3.
- **`initial`** che cambia un valore dato anche nella dichiarazione: giusto (file `h01`, `h20`-`h24`).
- **Tabella 5.3.** Commit e nomi delle porte di clock corrispondono ai sorgenti scaricati.
- **Dove gira.** Vedi l'ultima sezione.

## Rilievi provati

### 1. CRITICO: registri di tipo composto, valore sbagliato in silenzio
La sonda dà il valore iniziale solo ai registri di tipo `iN`. Per `struct packed`, array packed e array scritti tutti
insieme non mette niente **e non avvisa** (`/tmp/p/radice2.py`, `dopo_deseq`: `if re.fullmatch(r"i\d+", ty) … elif v:
raise`; con v = 0 prosegue). circt poi sostituisce il registro con la costante: è M1, la causa che il piano vuole togliere.

```verilog
module q(input clk, input we, input [3:0] a, output [7:0] o, output reg [3:0] z);
  typedef struct packed { logic [3:0] a; logic [3:0] b; } t;
  t s;
  always @(posedge clk) begin if (we) s <= 8'h63; z <= a; end
  assign o = s;
endmodule
```
Tick 0, uscita `o`: sonda 0x63, Verilator 0x00. Il convertitore di oggi si ferma con un messaggio.

- Stesso errore in **4 file che il piano mette già in 5.2**: `x_p7.v`, `x_p7b.v` (0x5a contro 0), `y_aif.sv`, `y_aw.sv`
  (5 contro 0); e nei casi 44 e 65 di `fuzz_n5` seme 1. Oggi si fermano tutti: è "qualunque cosa → diverso", non ammesso.
- Altri file miei: `b02` (array packed), `b04` (`m <= '{…}`), `b05` (reset asincrono), `b11` (reset sincrono).
- **Il passo 7 ("resto del convertitore uguale a oggi") non basta.** Con il valore iniziale messo su ogni tipo (circt-opt
  accetta `preset 5 : !hw.struct<…>`) il convertitore si ferma: "registro di tipo !hw.struct non supportato",
  "registro-array con valore iniziale: non supportato". Si ferma anche una memoria normale con due letture che oggi
  passa (`k07`).

Correzione: (a) nessun registro senza valore iniziale esce da `dopo_deseq`: si dà o ci si ferma; (b) i registri composti
si riscrivono come interi della stessa larghezza. Provato in `/tmp/rev_est_piano/corr`: `x_p7`, `x_p7b` e `b05` passano
con 0 differenze; gli altri vogliono `hw.bitcast` nel convertitore; (c) il convertitore accetta un array con valore
iniziale 0; (d) questa forma entra in 5.1 come 16ª, con i 4 file del repo; (e) il lavoro entra nella stima.

### 2. ALTO: il banco non vede i registri dentro un `generate`, quindi "26 su 26" non è raggiungibile
`fase1/banco/vlib.cpp`, `scorri`, visita solo `vpiModule`. Registri e istanze dentro un blocco generate non compaiono, e
per il piano "nome non trovato" vale *diverso*.
- `pm_gen_f0_e_blocco_f_0` con i nomi **giusti** messi a mano: "mancano in Verilator ['f[0].k', 'f_0.k']".
- `pm_nome_escape_punto`: il banco cade con `ValueError` in `stato_grezzo` (il nome VPI contiene uno spazio).
- `k01`, `k02`, `k03`, `k04` (generate normali, anche con un'istanza dentro): *diverso* oggi e con la sonda. In 5.3
  succederebbe a ogni chip con un registro in un generate.

Correzione provata: in una copia di `vlib.cpp`, `vpiInternalScope` al posto di `vpiModule` nella seconda visita. Con i nomi
giusti, `pm_gen_f0_e_blocco_f_0`, `k01`, `k02`, `k04` danno 0 differenze con i registri confrontati. Va corretta anche la
lettura dei nomi con escape. Il piano deve dire che il banco è una copia modificata, e metterlo nella stima.

### 3. ALTO: "0 differenze" non confronta i registri scritti a pezzi
Un registro diviso in pezzi diventa "interno" e `confronta2` non lo guarda. In **7 dei 24 file che passano** i registri
confrontati sono **zero**: `x_init_pezzi` (la 15ª forma), `pm_nome_V_array`, `pm_nome_V_c56_3`,
`pm_nome_V_r55_varianti`, `pm_gen_registro_prestato`, `pm_pezzo_costante_line_da_argomento`, `r65_conta_line`. La frase
del piano "stato e uscite a ogni tick" lì è falsa: contano solo le uscite.

```verilog
module q(input clk, input we, input [15:0] a, output reg [3:0] o);
  reg [3:0] h = 4'd6;
  always @(posedge clk) if (we & a[15:8] == 8'hC3) h[1:0] <= a[1:0];
  always @(posedge clk) if (we & a[15:8] == 8'hC3) h[3:2] <= a[3:2];
  always @(posedge clk) o <= (a == 16'hBEEF) ? h : 4'd0;
endmodule
```
Con il convertitore di **oggi**, che qui parte da 0 invece di 6 (nel `.fnx`: `reg %2 _anonimo_9 2 0 interno`), il banco
dice "0 differenze" su 3 semi × 2000 tick. L'errore c'è e la prova non lo vede.

Correzione: ricomporre il registro dai pezzi (la sonda sa già segnale e posizione di ogni pezzo) e confrontarlo; scrivere
per ogni caso quanti registri sono confrontati e quali no; *passa* solo se ogni registro del chip è confrontato o è
nell'elenco con il motivo.

### 4. ALTO: l'uguaglianza stretta boccia un chip giusto se usa `'bx`
PicoRV32, seme 1, regola del piano (copia 0, stretta): *diverso* al tick 65, `alu_out_q` 0x4a2 contro 0x0, **uguale con la
sonda e con il convertitore di oggi**. Con la maschera del banco (`--maschera-p1`): 0 differenze. Sono bit che dipendono
da X. N5 usava già quella maschera per i due PicoRV32; il piano non la nomina e dice che un errore di circt "conta comunque
come *diverso*". Fra i 22 chip, SERV ha letterali con X nel circuito (`serv_csr.v:72`, `serv_rf_ram.v:25`).

Attenzione: la maschera di oggi (copia 1 con `--x-initial unique`) sui registri copre anche gli errori di valore
iniziale, cioè quello che questa prova cerca. Correzione provata: copia 1 con `--x-assign 1 --x-initial 0`. PicoRV32: 0
differenze su 3 semi × 1000 tick, e il file del rilievo 1 resta *diverso*. Da fissare ora, con il numero di bit
mascherati nel risultato.

### 5. ALTO: il criterio 5.3 è vero anche se nessun chip passa
"0 chip diversi" e "nessuno che oggi passa si ferma" sono veri con 22 chip fermati su 22, e 5.4 direbbe **Riesce**. Non è
un caso di scuola:
- `ibex_top` e `cv32e40p_top` si fermano di sicuro per la sezione 4: il clock del core passa da `prim_clock_gating` e
  `cv32e40p_clock_gate`, che sono latch (`ibex_top.sv:399`, `cv32e40p_sleep_unit.sv:154`). Per il SystemVerilog restano
  solo i chip 21 e 22;
- si fermano anche forme molto comuni (rilievo 9).

Correzione: fissare ora un minimo di chip che passano perché 5.3 dica qualcosa. Sotto quel numero l'esito è "non
misurato sui chip", non "riesce". Il numero lo sceglie Mirco o chi scrive il piano, prima di partire.

### 6. MEDIO: con questi ingressi i chip si muovono poco, e il piano non lo misura
`BancoCasuale` cambia il reset con probabilità 5% a tick. Con le porte di AES e SHA-256 (semi 1, 2, 3, 1000 tick): fuori
dal reset 481-575 tick, corsa più lunga senza reset 50, 121 e 52 tick, e la scrittura che avvia il calcolo (indirizzo 8)
arriva **0, 1 e 1 volte**. Inoltre la tabella 5.3 non dice qual è la porta di reset: una porta non dichiarata cambia a
caso a ogni tick.
Correzione: nella tabella, porta di reset e verso; reset più raro dopo l'avvio; nel risultato, `stati_diversi` e la
quota di registri cambiati almeno una volta, con un minimo sotto il quale il chip è "non provato".

### 7. MEDIO: il guasto "tolta la Modifica 1" non fa fallire nessun file
Tolta la Modifica 1 dalla sonda, i 26 file danno gli stessi esiti (24 passano, 2 nomi doppi), perché la Modifica 2 mette 0
da sola. Il criterio "ogni guasto deve far fallire almeno un file" sarebbe falso. Gli altri due guasti provati si vedono:
senza Modifica 2, 12 file diversi; verso invertito, 7.
Correzione: aggiungere un file con una variabile letta e mai scritta. Provato (`r02_struct_mai.v`: `logic [1:0][3:0] k;
always @(posedge clk) o <= k ^ a;`): passa con la sonda, si ferma senza la Modifica 1.

### 8. MEDIO: 7 file su 26 sono giusti solo contro Verilator con `--public-flat-rw`
I 7 file con reset negato al tick 0 danno 5; Verilator senza quella opzione dà 0 (misurati tutti e 7). È il motivo per cui
oggi il convertitore si ferma (D6). Il piano lo dice, ma lo lascia fuori dal criterio e non prevede un avviso: un cliente
con il suo Verilator normale vedrebbe un valore diverso senza messaggio.
Correzione: scrivere ora quale dei due è il riferimento e perché; un avviso del convertitore su ogni registro di questa
forma; nel criterio, uguaglianza anche senza l'opzione dal primo reset in poi.

### 9. MEDIO: la sezione 4 non elenca molte forme comuni che restano ferme
Misurate con la sonda; si fermano anche oggi:

| Forma | File |
| --- | --- |
| filo assegnato a pezzi: `assign w[3:0] = …; assign w[7:4] = …` | `k05` |
| uscite di istanze su pezzi di un filo: `s u0(…, o[3:0])` | `k06`, `g02` |
| ogni registro `struct packed`, anche con soli dati | `g05`, `g06` |
| `logic rst; assign rst = ~rst_n;` con `posedge rst` (con `wire` passa) | `d01`, `d12` |
| registro a pezzi con reset asincrono | `p02` |
| `initial` che scrive un registro poi scritto a pezzi | `a02`, `h16` |
| pezzo di un array packed: `p[0] <= a` | `g03` |

La quarta sta dentro la classe che il piano dice di risolvere (sezione 3, passo 5). Correzione: elencarle, e decidere
almeno per reset con `logic`, registri a pezzi con reset e tipi composti se entrano nel lavoro.

### 10. MEDIO: `verilator -E -P` senza `-Wno-fatal` ferma chip che oggi passano
`e12`: due `` `define K `` con valori diversi. Oggi 0 differenze; con la sonda "FERMATO: %Warning-REDEFMACRO". È un passa →
fermato, non ammesso. Con `-Wno-fatal` il preprocessore esce con 0. Correzione: le stesse opzioni `-Wno-*` del
riferimento.

### 11. MEDIO: una forma in silenzio che "radice" non toglie, z in un registro
`reg [3:0] h = 4'b1z01;` con `if (we) h <= a;` (`f06`): registro 0x2, Verilator 0xb. Lo stesso con `4'b1xz0` scritto in un
blocco (`e11`). Uguale oggi e con la sonda. È rara e non è M1, M2 o M3. Correzione: fermarsi su un letterale con z
assegnato a un registro, e scriverlo nella sezione 4.

### 12. BASSO: "diverso → fermato" non è classificato in 5.2
Non è fra gli ammessi né fra i non ammessi. Correzione: dirlo (per la regola di Mirco: non basta).

## Domande aperte (sospetti, con il test che li decide)

1. **Variabili di una interface.** Tolto il controllo di oggi, la sonda le accetta e il confronto si ferma sul nome (`bi_r`,
   `b_r`; file `y_if2`, `y_ifin`, casi 12, 76, 80). I valori sono giusti? Test: sistemare il nome e rifare questi 5.
2. **X sulle uscite.** La maschera copre i registri, le uscite restano strette. Un'uscita che vale `'bx` quando non è valida
   può dare *diverso*. Test: un chip con `assign o = v ? d : 'bx` dentro un `case` senza default, con e senza maschera.
3. **Velocità.** Lo scopo dice "a velocità piena", ma nessuna misura la guarda. Test: operazioni e registri del `.fnx`, oggi
   e con radice, sui chip che passano in tutti e due i modi.

## Dove gira il lavoro: scelta giusta

- Un caso piccolo con il runtime di Verilator già compilato: 2,3 s con un modello; 4,8 s con due modelli, 3 semi × 2000
  tick × 2 modi. La stima di 3-4 s regge. 2.200 casi × 3,5 s / 4 processori = 32 minuti, come dice il piano.
- Installazione qui: 5 minuti (09:15:33 → 09:20:28, date dei file in `strumenti`). Su 8 macchine GitHub la prova a caso
  scende a circa 4 minuti più 5-10 di installazione: circa 20 minuti in meno per corsa, persi alla prima correzione che
  vuole un push. Per 5.1 e i controesempi non c'è guadagno.
- Divisibilità, memoria e stesso risultato sono scritti e corretti. Per compilare il runtime una volta sola basta la
  variabile `OBJCACHE` del Makefile di Verilator con un piccolo script (`/tmp/rev_est_piano/oc.sh`), senza toccare
  Verilator.
- La stima di 15 ore non conta i lavori dei rilievi 1-4 (convertitore per i tipi composti, copia del banco, registri
  ricomposti, maschera X): va rifatta.

## Nota sulla macchina

La sonda lascia una cartella `/tmp/radice_*` a ogni conversione. A fine lavoro ne ho tolte 1152, scelte per nome e data
(dopo il piano, più vecchie di un minuto, con dentro solo `unico.sv`). Subito dopo ho visto che un'altra revisione
(`/tmp/rev_gstack_piano`) usava la stessa sonda: alcune potevano essere sue. Contenevano solo la copia del testo
preprocessato, che la sonda non rilegge a conversione finita.

## Esito

NON PULITO: 1 CRITICO (1), 4 ALTI (2, 3, 4, 5), 6 MEDI (6-11), 1 BASSO (12). Nessuno dice di abbandonare la strada
"radice". Prima di partire vanno cambiati il piano (criterio, banco, maschera X, tipi composti, stima) e la lista 5.1.
