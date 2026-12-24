# Giro 9: gstack `plan-eng-review` sul piano della seconda strada e su `front/` (24/12/2026)

**Esito: NON PULITO.** Critici 5, alti 1, medi 6, bassi 4.

In breve: il lettore unico regge (circa 3.900 circuiti a caso miei, nessun errore nelle espressioni, nei reset, nei latch, nelle funzioni). Gli errori veri sono
in tre punti stretti del traduttore (clock fatto con `=`, memoria scritta da due clock che salgono insieme, uscite che sono array) e in tre punti del **banco**, che non li fa vedere.
Il numero "0 sbagliati in silenzio su 1.651" del piano **non è vero**: almeno 3 di quei file sono tradotti sbagliati (C2 e C3).

## Cosa ha verificato / cosa NON ha verificato

**Verificato, con prove eseguite qui** (Verilator 5.054, codice del commit `4f03d8af`, al massimo 2 processi):

| Prove | Circuiti | Uguali | Fermati | Diversi | Banco morto | Senza riferimento |
| --- | --- | --- | --- | --- | --- | --- |
| `gen_clocks` con clock che salgono insieme (`clk=2,clk2=2` e simili) | 720 | 615 | 105 | 0 | 0 | 0 |
| mio: memorie con molte porte e molti clock | 630 | 520 | 108 | 1 (C2) | 0 | 1 |
| mio: clock, reset, molti registri per processo, liste corte | 840 | 701 | 70 | 0 | 14 (M3) | 55 (miei errori di sintassi) |
| mio: espressioni, larghezze 1-130, segno, indici che cambiano | 620 | 491 | 47 | 5 (falsi allarmi, M5) | 0 | 77 |
| mio: `=` e `<=` mescolati, array a 1 e 2 dimensioni, cicli, funzioni | 610 | 473 | 136 (tutti con il messaggio di M1) | 0 | 0 | 1 |
| mio: moduli tenuti separati da Verilator (sul banco corretto, C4) | 280 | 267 | 11 | 0 | 2 (M3) | 0 |
| `fuzz.py` del repo, semi mai usati (5.000.000 e 7.000.000) | 200 | 189 | 11 | 0 | 0 | 0 |

- Di queste, 490 (300 della prima riga e 190 della seconda) girano su una **copia** di `front/` con le mie correzioni di prova. Altri 330 circuiti con memorie sono stati interrotti dal limite di tempo: nessun diverso stampato, ma senza
  totale, quindi non li conto.
- 174 file scritti a mano, più le varianti. File già visti: i 300 di ChiBench della prova piccola rifatti tutti, 72 + 17 file con nomi doppi (C4), 16 con uscite ad array (C3), 162 casi noti (0 esiti cambiati).
- `mutants.py` su 12 circuiti: 45 visti, 0 non visti, 3 che non cambiano niente.
- Numeri del piano rifatti: vedi la tabella "premesse" nel Passo 0.

**NON verificato:** i 22 chip interi; le corse su GitHub; i 40.000 circuiti; i conti 1.400/400 e 188 errori messi apposta; il tempo con 64 PicoRV32; i 19.041 file. Un secondo simulatore per C1 e C2: su questa macchina
c'è `arcilator`, non l'ho usato; il riferimento è solo Verilator (per C1 anche fuori dal banco, con le sue opzioni normali). Il testo dello standard non l'ho letto; ho cercato una pagina di Verilator sull'ordine dei processi e
la ricerca non ha dato niente di utile. Non ho letto gli altri rapporti di `gstack/`, non ho aperto `/tmp/pub` né file di ChiBench fuori dall'elenco già visto.

File delle prove: `/tmp/rev_g9_a/findings/`. Per rifarle tutte: `. /root/amb.sh; python3 -I /tmp/rev_g9_a/findings/run.py /tmp/rev_g9_a/findings`.

---

## CRITICI

### C1. Clock (o reset) fatto con `=` in un processo con clock: valore sbagliato, accettato senza messaggio
`01_div_blocking.sv` (e `01b_cnt_blk.sv`, il classico contatore che divide il clock):
```verilog
reg div = 0;
always @(posedge clk) div = ~div;
always @(posedge clk) a <= d;
always @(posedge div) b <= a;
```
`check.py 01_div_blocking.sv div_blocking - clk=2` → `DIFFERENZA tick 0: register div_blocking.b: ours 0x8b, Verilator 0x0 (252 in all)`.
- **Non è una corsa.** Ho scritto i tre processi in 3 ordini diversi e compilato con Verilator da solo: `b` prende sempre `a` di **prima** del fronte (20 cambi su 20). Noi diamo sempre quella di dopo.
- **Causa:** `netlist.py:418-425` (`settle`) e `moment.py:144` (`step`): un giro esegue i processi, scrive subito anche i `<=`, e solo dopo guarda chi parte. Verilator, quando un segnale che fa partire
  processi è scritto con `=`, lo aggiorna prima e poi fa **insieme** i `<=` di tutti. Va bene solo se il divisore è scritto con `<=`. `check_race` (`netlist.py:380`) non lo ferma perché guarda solo i processi partiti sullo stesso fronte.
- Stessa causa con un reset (`w4/blk_rst2.sv`), un abilitatore (`w4/lat_blk.sv`) e tutto in un processo solo (`w4/blkproc.sv`).
- Nessuno dei sette generatori scrive un clock con `=` (`gen_clocks.py` usa solo `<=`): i 40.000 circuiti di 5.1 non lo possono trovare.
- **Rimedio minimo, provato nella copia:** in `study` (`netlist.py:412`) fermarsi se un segnale di partenza dipende da un registro scritto con `=` su un fronte. Rimedio giusto: fare prima i giri dei soli `=`, tenere da parte chi parte, e scrivere i
  `<=` tutti insieme. Serve, perché i divisori con `=` esistono nel codice vero.

### C2. Memoria scritta da due clock che salgono nello stesso istante: una scrittura si perde. E il banco non prova mai due clock che salgono insieme
`02_dp2auto.sv`: due clock scrivono **byte diversi** della stessa parola.
```verilog
always @(posedge clka) if (wea) mem[a][7:0]  <= da;
always @(posedge clkb) if (web) mem[a][15:8] <= db;
```
`clka=2,clkb=2` → `DIFFERENZA tick 0: memory mem[2]: ours 0xd600, Verilator 0xd69b`. Anche con `clka=2,clkb=4`. Con i periodi automatici → `0 differenze`.
- **Codice vero, già contato fra gli "uguali" del piano:** `chimera/database/46896_tsn-soc_riscv_tb_core_icarus_tcm_mem_ram.v`, top `tcm_mem_ram` (RAM da 128 KB a due porte). Con `clk0=2,clk1=2`:
  `DIFFERENZA tick 34: output data0_o: ours 0x72bff9a90041ac2d, Verilator 0x72bfcb290d41652d (18 in all)`.
- **Causa nel traduttore:** `netlist.py:622-630` (`many_clocks`): ogni clock parte dalla stessa memoria vecchia, quindi la scrittura a pezzi del secondo rimette i byte vecchi sopra quelli del primo. In più l'ordine è quello
  alfabetico dei clock e non quello del file, quindi anche con parole intere vince la scrittura sbagliata (`w1/dp2clk.sv`: `ours 0x8d, Verilator 0xd6`).
- **Causa nel banco:** `check.py:43` dà sempre periodo 2 al primo clock e periodo 6 fase 1 agli altri. Ho contato: in 600 tick `clk` e `clk2` non salgono **mai** insieme. `public.py`, `fuzz.py`, `sample.py` (quindi l'esame 5.3) usano solo quelli, e in `known.tsv`
  nessun caso ha due clock scritti a mano.
- **Rimedio provato nella copia:** se una memoria è scritta da più di un clock si passa al modo generale, che è giusto (190 circuiti con clock coincidenti, 0 diversi). E ogni circuito con più clock va provato anche con clock uguali e con clock 2 e 4.

### C3. Uscita del modulo che è un array: esce solo il primo elemento, il banco dice "0 differenze"
`03_outarrc.sv`: `output logic [7:0] o [0:3]`, quattro `assign` diversi. Il FNX-IR ha una sola uscita `o` di 8 bit, che è `o[0]`; le altre tre non ci sono. Banco: `0 differenze (... 100% of the bits moved)`.
- **Causa:** `netlist.py:60` controlla che gli **ingressi** siano vettori, le uscite no; `netlist.py:542` prende solo l'elemento 0; `bench.py:167` legge solo `v[0]`, quindi il banco sbaglia allo stesso modo.
- **Due dei 1.383 "uguali" del piano sono così:** `iverilog/ivtest/ivltests/sv_unpacked_port2.v` (1 elemento su 4) e `verilator/test_regress/t/t_depth_flop.v` (1 su 29).
- **Rimedio:** fermarsi come per gli ingressi, poi un'uscita per elemento.

### C4. Il banco non confronta i registri dei moduli che Verilator tiene separati (e delle `interface`)
Se un modulo è grande e usato più volte, o è una `interface`, o ha una variabile `/*verilator public*/`, il traduttore ne scrive il nome due volte (`due_pico.A.due_pico.A.alu_out_q`). Il banco non lo trova nel C++, non lo confronta e non gli dà
stati a caso, ma l'esito resta "uguale".
- `04_ifreg.sv` è l'errore C1 dentro una `interface` → `0 differenze ... NOT COMPARED: ifreg.b.ifreg.b.a, ...`. Lo stesso circuito senza interface (`04b_ifreg2.sv`) → `DIFFERENZA ... (252 in all)`.
- `due_pico.v` con PicoRV32: `0 differenze (310 registers, 2 memories, ..., 1% of the bits moved)`. Ci ho messo 24 errori apposta (`04c_mutpico.py`): il banco ne vede **3**; con il nome corretto ne vede 13.
- **Causa:** `tree.py:81`, `inside + v["name"]`: il nome nell'albero è già intero. Rimedio provato: togliere `inside +`; il confronto torna (`due_pico`: 99% dei bit mossi, 0 differenze).
- Quanto pesa: 11 dei 1.651 file e 7 dei casi noti dati "uguali" hanno registri non confrontati per questo. Rifatti con il nome giusto restano uguali. **Per i chip interi di 5.4 pesa di più**, perché lì i moduli separati sono la regola.
- Il piano (sezione 4) dice che i non confrontati sono "registri che Verilator toglie dal suo C++": qui non è così. Un esito con registri non confrontati non deve valere "uguale".

### C5. Un solo bit "non definito" nasconde una parola tutta sbagliata
`05_hide1.sv` è C1 con `b <= {a, v[i +: 8]}`, dove `v[i +: 8]` esce dalla fine di un vettore di 100 bit. Gli 8 bit alti sono sbagliati (241 volte nelle tre corse), eppure il banco dice
`0 differenze (...; 241 values that the C++ of Verilator does not define ...)`. Con `v[7:0]` al suo posto (`05b_show1.sv`): `DIFFERENZA ... (241 in all)`.
- **Causa:** `bench.py:303` (registri e memorie) e `bench.py:284` (uscite): se le nostre due traduzioni sono diverse in **un bit qualsiasi** della parola, tutta la differenza con Verilator diventa "undefined".
- **Rimedio provato:** contare come non definiti solo i bit in cui le due traduzioni sono diverse, `(x ^ a) & ~(a ^ b)`: `05_hide1` diventa `DIFFERENZA`. Da solo però aumenta i falsi allarmi di M5: le due cose si correggono insieme (sotto, M5).

---

## ALTO

### A1. Il circuito giudicato non è quello che si consegna: con clock o reset fatti dentro, i registri a fine tick sono in ritardo di un tick
Il banco traduce con `watch=True`, che aggiunge uscite nascoste con il valore "vero" dei registri a fine tick (`netlist.py:664` e `:714`) e confronta quelle. Il circuito per il motore si fa con `watch=False` (`cost.py`), senza quelle uscite.
`06_nowatch.py 06_clkdiv.v clkdiv rst_n clk=2` (un normale divisore con `<=`) → `DIFFERENZA tick 30: register clkdiv.q: ours 0x0, Verilator 0x1b (125 in all)`. Con il banco del repo: `0 differenze`. Stessa cosa con un reset passato in un registro (`w14/rstsync.v`: 86).
- Le **uscite** sono giuste. È sbagliato per chi legge un registro per nome a fine tick (debug, cocotb, i banchi di N5 usati in 5.5). La nota sta solo in un commento del codice, non nel piano.
- **Rimedio:** scriverlo nel piano come contratto, e o consegnare anche quelle uscite, o segnare quei registri come "in ritardo". Aggiungere una corsa del banco sul circuito senza `watch`.

---

## MEDI

### M1. Si ferma su una forma normalissima: `_d = _q; if (x) _d[id] = _d[id] + 1` con array non impaccati
`07_cntd.sv` → `FERMATO: cntd.cnt_d: a loop of logic without a register`. Non c'è nessun anello. Anche `cnt_d = cnt_q` intero (`w12/cntd2.sv`) e lo scambio di due elementi (`w12/swap.sv`). Con l'array impaccato passa (`cntd3`).
**Causa:** `execute.py:82` (`element`): il valore di partenza è "l'elemento vecchio a quell'indirizzo" anche quando tutti gli elementi sono già stati scritti. Tutti e 136 i fermati del mio generatore di istruzioni hanno questo messaggio (ne ho guardato uno solo a mano). **Rimedio:** se tutti gli elementi
sono già scritti senza condizione, partire dai valori scritti.

### M2. Memorie: contenuto iniziale e scritture a corsie di byte
- `08_ram_init1.sv` (4.096 x 32, azzerata e con una parola diversa da zero) e `w9/rom.sv` → fermati. Il messaggio è sbagliato: "too many ways to write it" con una sola scrittura.
- `08b_tdp_beg8.sv` (8 corsie di byte con `generate`, 4.096 x 64) → fermato. È un modello comune di RAM. Le 8 corsie hanno lo stesso indirizzo ma contano come 8 porte (`netlist.py:362-365`, `MAX_PORTS = 4`).
- Sotto 65.536 bit non si ferma ma esplode: `08c_lanes.v` (512 x 64) diventa 513 registri e **35.891 istruzioni FNX-W**, venti volte PicoRV32. Il criterio di 5.5 non lo vede, perché il convertitore di oggi quel file lo ferma.
- FNX-IR non ha un posto per il contenuto iniziale di una memoria (`f.memoria` prende solo larghezza e parole): `$readmemh` di 5.4 non è solo lavoro del traduttore. Nel piano manca chi carica la memoria nel motore.

### M3. Il banco muore su una porta di clock normale con un registro sul fronte di discesa
`09_icgneg.sv` (`if (!clk) l = en; g = clk & l; always @(negedge g)`) → `broken TypeError ... leaf:739 < align:263`. **Causa:** `netlist.py:736` e `bench.py:252`: lo stato chiesto è il latch, che il circuito non ha tenuto, e torna `None`. È successo in 16 dei miei 1.120
circuiti con clock. Il traduttore va bene, ma il piano conta "guasto" come errore: così 5.1 e 5.3 non possono finire a 0.

### M4. L'esito di un circuito dipende da quello che gira accanto
`check.py:72-84` (`apart`): con più processi insieme, il figlio di un circuito lento tiene aperto il tubo del vicino. Il vicino ha già risposto ma viene segnato `slow`, e la sua risposta si butta, anche se era "diverso". `10_fdleak.py`: 3 volte su 19 giri. Mi è successo davvero: un modulo di 3 righe
segnato "more than 90 s" accanto a uno lento, da solo ci mette mezzo secondo.
`slow` non fa fallire né `public.py:35` né `exam.py:35` (`13_exam.log`: `wrong without a message 0`, uscita 0). Quindi "il risultato non dipende dalla macchina" (sezione 6) non è vero. **Rimedio provato:** un lucchetto intorno a `pipe` + `fork` + chiusura: 0 su 25. E `slow` deve far fallire la corsa.

### M5. Falsi allarmi: valori che il C++ di Verilator lascia indefiniti, contati come errori nostri
- `11_x4.sv`: `a % (v[i -: 8] % c)` con `v` di 128 bit → `DIFFERENZA (14 in all)`. Ho controllato: allungando `v` con zeri, così nessuna lettura esce dalla fine, viene `0 differenze`. Lo stesso per gli altri 4 casi di questo tipo. La seconda traduzione mette lì tutti uno (`execute.py:218`), e a volte
  il risultato finale è per caso uguale al nostro.
- `11b_sr1.sv`: `a[i -: 19] >>> 1` → Verilator scrive `a >> (1 + (x & 31))`, cioè uno spostamento di 32 su 32 bit, indefinito in C++. `Runner.other` non lo prevede (`execute.py:116`).
- Perché conta: in 5.3 "anche un solo errore" fa rifare tutto. R4 dice che questi valori si riconoscono "per costruzione": non sempre. Miei circuiti di espressioni: 5 su 496 confrontati. **Rimedio, insieme a C5:** seguire bit per bit che cosa dipende da un valore indefinito, invece di
  indovinarlo da una sola prova.

### M6. Un'uscita fatta con il livello del clock diventa la costante 0, senza messaggio
`12_sck.v`: `assign sclk = clk & (n != 0);` (il clock di una SPI). Nel FNX-IR `sclk` è `const 0`. Verilator, letto dopo il fronte: alto in 36 tick su 40. Il banco guarda le uscite solo prima del fronte e dice `0 differenze`. Con più clock il traduttore si ferma ("clock read as data"), con uno solo no.
**Rimedio:** fermarsi, o trattare quel circuito a due fronti.

---

## BASSI
- **B1.** `$clog2` di un segnale si ferma sempre (`14_clog.sv`: `CLOG2 with a type that is not a vector`). In `tree.py:12` manca il tipo `integer2state`. Il codice che lo traduce c'è, ma non viene mai raggiunto.
- **B2.** Un `initial` che azzera una memoria costa in modo quadratico (`execute.py:415`, la lista si ricopia a ogni scrittura): 16.384 parole 0,9 s, 32.768 5,3 s, 65.536 22,6 s, 131.072 più di 65 s, 262.144 più di 90 s.
- **B3.** `exam.py` conta come "confrontato" anche un modulo già visto nel lotto di lavoro (toglie i doppioni solo dentro i registri che gli si danno) e un modulo con registri `NOT COMPARED` (`13_exam.log`). Servono le impronte già viste e l'esclusione dei non confrontati.
- **B4.** Numeri del piano: righe dei file (netlist 796, non 782; banco 423, non 409; prove 507, non 640). Dei 278 "uguali" di ChiBench, 25 hanno meno di metà dei bit mossi: con la regola della sezione 5 sono "poco provati" e la tabella non lo dice.

---

## Sezioni della skill, in breve

**Come è stata applicata.** I programmi di aiuto di gstack non ci sono: modo ridotto, passi fatti a mano. Bersaglio nominato nel compito, quindi nessuna domanda iniziale. Decisioni, registro e telemetria: non salvati. Tutte le scelte qui sotto sono **"deciso da Claude, da rivedere"**.

### Passo 0. Quanto è grande il lavoro
- 17 file di `front/`, circa 2.800 righe: supera la soglia di 8 file. **Scelta: disposizione com'è** (deciso da Claude, da rivedere). Ogni file ha un compito chiaro; accorparli non toglie rischio.
- Cambiare strada è stato giusto: con un lettore solo, tutte le differenze di lettura dei giri 1-8 sono sparite. Quello che resta è **ordine dei clock**, che il piano sa già essere il punto debole (sezione 6).

| Premessa del piano | Controllo |
| --- | --- |
| 0 sbagliati in silenzio su 1.651 | **Falsa**: almeno 3 (C2, C3) |
| ChiBench 278 uguali, 12 fermati, 10 altro | Vera (rifatti i 300) |
| PicoRV32: 155 registri, 1.165 operazioni, 0 differenze; 1.753 istruzioni contro 2.362 | Vera |
| Due PicoRV32: 3.792 contro 4.975 | Vera; ma il confronto con Verilator lì guardava l'1% dei bit (C4) |
| `tre.v` 76 contro 82 | Non rifatta uguale: il piano non dice i periodi. Con i miei: 111/117, 68/74, 47/54, 49/55 |
| Convertitore di oggi: 424, 8, 879 | Vera (registro della prova piccola) |
| 0 errori su 3.000 vuol dire meno di 1 su 1.000; secondo esame 1,23 | Conto giusto |
| 42.866 file di ChiBench diversi | Coerente: 43.157 impronte senza ivtest, prima di togliere i già visti |
| I non confrontati sono tolti da Verilator | **Falsa** (C4) |

`REALITY`: premise-table finding; already-done pass; surface-check pass (opzioni di Verilator usate davvero); binding-decisions pass (0 €, `converti.py` non toccato); numbers finding (B4); deferred-asks pass; pr-count pass.

### 1. Architettura
```
 file .sv --> Verilator (non modificato) --+--> albero dopo `active` --> tree -> execute -> netlist/moment --> FNX-IR v2 --> motore
                                           |        [C4 nome doppio]     [M1]     [C1 C2 C3 M6]    |             [A1: senza `watch`]
                                           +--> C++ --> bench: confronto a ogni tick <-------------+
                                                         [C4 C5 M3 M5]   check: periodi e processi [C2 M4]   exam: conti [B3]
```
- **Due forme.** Oggi quattro strade per i clock (`one_edge`, `two_edges`, `many_clocks`, `any_clocks`). L'altra forma: una strada sola (`any_clocks`, giusta in tutte le mie prove) e le altre come riduzioni **provate** contro quella. Scelta: tenere le quattro, ma
  confrontarle fra loro nel banco; C2 sarebbe uscito subito (deciso da Claude, da rivedere).
- **Segnali d'allarme:** stessa decisione in due posti (il nome di una variabile in `tree.py` e in `bench.Members`: C4); traduttore e banco che condividono la stessa svista (`net.shape` per le uscite: C3); due modi dello stesso circuito (`watch`: A1).

### 2. Codice
Chiaro e corto, messaggi di fermata quasi sempre buoni. Da correggere: i messaggi di M1 e M2 dicono una causa che non c'è. Codice condiviso da estrarre: niente.

### 3. Prove
```
[★★★] espressioni, larghezze, segno        [★★★] reset asincroni, divisori con `<=`, porte di clock
[★★★] latch, liste corte                   [GAP]  clock o reset scritti con `=`                     C1
[★★ ] memorie a un clock                   [GAP]  due clock che salgono insieme                     C2
[GAP] uscite ad array                 C3   [GAP]  moduli non fusi e interface, stati compresi       C4
[GAP] circuito senza `watch`          A1   [GAP]  corsie di byte, memorie con contenuto iniziale    M2
```
Prove da aggiungere, ognuna con lo scopo: (1) `gen_clocks` con divisori, reset e abilitatori scritti con `=`; (2) ogni circuito a più clock anche con `2,2` e `2,4`; (3) un ottavo generatore con moduli `no_inline_module` e interface; (4) `mutants.py` anche su `due_pico`, con la soglia
del 95%; (5) i file di `findings/` in `casi/giro9/`; (6) il banco si rifiuta di dire "uguale" se un registro visibile non è confrontato.

### 4. Velocità
B2 (quadratico) e M2 (memorie sciolte in registri) sono i due posti in cui un chip grande si blocca. Correggere C2 con il modo generale costa più istruzioni sui chip con RAM a due clock: va misurato in 5.5.

### Voce esterna
Non lanciata: non ho il mezzo per avviare un'altra istanza. Il giro ha un altro revisore per conto suo.

### Fuori da questo giro
Correggere il codice; aprire l'esame; chip interi; GitHub.

### Cosa c'è già e si riusa
Il modo `any_clocks` (è già la correzione di C2); la fermata degli ingressi ad array (per C3); `mutants.py` (per C4).

### Guasti possibili senza prova e senza messaggio
C1, C2, C3, C4, C5, A1, M6: **7 buchi**, tutti silenziosi.

### Lavori in parallelo
Corsia A, traduttore (`netlist`, `moment`, `execute`): C1, C2, C3, M1, M2, M6. Corsia B, banco (`tree` nome, `bench`, `check`, `exam`): C4, C5, A1, M3, M4, M5, B3. Prima B, perché A si misura con B.

### Lavori da fare
- [ ] **T1 (P1)** `tree.py:81` nome intero; un registro visibile non confrontato non è "uguale" (C4). Prova: `04_ifreg.sv` diventa diverso.
- [ ] **T2 (P1)** Differenze per bit e valori indefiniti seguiti bit per bit (C5, M5). Prova: `05_hide1.sv` diverso, `11_x4.sv` uguale.
- [ ] **T3 (P1)** Periodi coincidenti in `check.py` e memorie a più clock (C2). Prova: `02_dp2auto.sv`, `tcm_mem_ram`.
- [ ] **T4 (P1)** Clock e reset scritti con `=` (C1). Prova: `01*.sv`.
- [ ] **T5 (P1)** Uscite ad array (C3). Prova: `03*.sv`.
- [ ] **T6 (P1)** Contratto dei registri a fine tick e corsa senza `watch` (A1).
- [ ] **T7 (P1)** Dopo T1-T6 rifare 1.651, casi noti e circuiti a caso, e riscrivere la tabella in cima al piano.
- [ ] **T8 (P2)** M1, M2, M3, M4, M6. **T9 (P3)** B1-B4.

**L'esame (5.3) non va aperto prima di T1-T7:** con il banco di oggi direbbe "uguale" anche dove non lo è, e si apre una volta sola.

### Decisioni aperte
1. C1: fermarsi o tradurre giusto? Raccomando fermarsi subito e tradurre giusto prima dell'esame (deciso da Claude, da rivedere). 2. A1: consegnare le uscite in più o dichiarare il ritardo? Raccomando di dichiararlo adesso e misurare quanto costa consegnarle (deciso da Claude, da rivedere).

### Riassunto finale
Passo 0: ambito accettato com'è. Architettura 6 rilievi (C1, C2, C3, A1, M2, M6). Codice 1 (M1). Prove e banco 7 (C4, C5, M3, M4, M5, B3, B4). Velocità 1 (B2), più B1. TODOS: nessun file nel repo. Buchi silenziosi: 7. Decisioni aperte: 2. Voce esterna: non disponibile. Corsie: 2.

## GSTACK REVIEW REPORT
| Revisione | Esito | Rilievi |
| --- | --- | --- |
| `plan-eng-review`, giro 9 | **NON PULITO** | 5 critici, 1 alto, 6 medi, 4 bassi |
