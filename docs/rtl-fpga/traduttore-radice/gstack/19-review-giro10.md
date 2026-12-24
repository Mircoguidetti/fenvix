# Giro 10, revisione A: traduttore Verilog → FNX-IR (`front/`) e il suo piano

Commit guardato: `4d632f3d`. Skill gstack: `review`, "full review" con `--all-specialists`, fatta a mano da un revisore solo (nessun altro agente lanciato).

## Esito: NON PULITO

| Voto | Quanti |
| --- | --- |
| CRITICO | 2 |
| ALTO | 2 |
| MEDIO | 4 |
| BASSO | 5 |

- Il traduttore dà un valore sbagliato **senza dirlo** in due casi: la condizione `iff` che passa da un anello di logica (C1), e `$sampled` / `$past` in un processo che parte a metà dell'istante (C2).
- Il traduttore **muore** su due forme di codice normale: una divisione dentro un indice (A1), e un blocco spento da un parametro in un circuito con due clock (A2).
- Fuori da queste forme non ho trovato altri valori sbagliati: vedi i conti sotto.
- **La corsa GitHub 51513467307, quella "con il codice corretto" che il piano aspetta, è finita ed è fallita** (era sul commit `3b92586d`; li ho rifatti a `4d632f3d`)**:** 6 circuiti diversi e 2 guasti su circa 84.000. Il criterio 5.1 (0 e 0) non è raggiunto.
  Le cause sono C1 (4 circuiti), A2 (2 guasti), un falso allarme del banco (B1) e un circuito a due risposte.

## Cosa ha verificato / cosa NON ha verificato

**Verificato (con i conti)**

| Cosa | Circuiti | Risultato |
| --- | --- | --- |
| Scritti a mano da me, una forma per volta | circa 185 | tutti uguali o fermati con messaggio, tranne quelli nei rilievi e nella sezione "A parte" |
| A caso, 5 generatori miei (clock interni, `iff`, anelli, `=` e `<=` mescolati, vettori larghi) | circa 2.886 | gli unici errori muti sono C1. Circa 230 sul codice originale, gli altri sulla copia con le mie correzioni |
| A caso, `fuzz.py` del progetto, semi mai usati (da 910000000) | 150 | 143 uguali, 4 fermati, 3 senza riferimento |
| Lo stesso, generatore dell'ordine, sulla copia corretta (da 930000000) | 110 | 96 uguali, 14 fermati |
| Codice di altri, preso dalla lista `prova-piccola-oggi.tsv`, con un banco **mio** | 384 | 298 uguali, 50 fermati, 9 senza riferimento, 25 saltati, 2 con due risposte |
| Casi noti, 6 parti su 40, sulla copia corretta | 502 | 501 come scritto; 1 passa da uguale a fermato (`order/case_3000151`) |
| Gli 8 circuiti non uguali della corsa 51507030077, rifatti a `4d632f3d` | 8 | 5 uguali, 1 fermato, 1 due risposte, **1 ancora sbagliato** (`6011560`) |
| Gli 8 della corsa 51513467307, rifatti a `4d632f3d` | 8 | 4 ancora diversi, 2 ancora guasti, 2 "uguali" per il banco, ma uno dei due è sbagliato (`7038215`) |

- Il mio banco è indipendente da quello del progetto: guarda solo le porte, usa le opzioni di Verilator di un cliente, e calcola il circuito finale con un programma mio.
- Ogni valore diverso è stato provato con **sei** modi di Verilator (`-O3`, senza opzioni, `-O0`, variabili pubbliche, pubbliche con `-O0`, senza `life-post`).
- Letti per intero, o quasi: tutti i file di `front/`, il piano, `LEGGIMI.md`, `github/corri.sh`, il workflow, `fnx2.py`, `interprete2.py`, `calendario.py`, `abbassa.py`, `ops.py`. Di `mutants.py` solo la prima parte.

**Numeri del piano rifatti**

| Numero | Esito |
| --- | --- |
| PicoRV32: 0 differenze, 155 registri, 1 memoria, 1.104 operazioni | vero |
| PicoRV32: 1.620 istruzioni contro 2.362 | vero |
| Due PicoRV32: 0 differenze, 310 registri, 2 memorie | vero |
| Due PicoRV32: 3.526 contro 4.975 | con altri periodi di clock ho 3.539 contro 4.988: coerente |
| Casi noti 3.119 / 3.016 / 56 / 47 | vero (dai log di GitHub) |
| A caso 42.188 / 40.337 / 1.112 / 6 / 1 / 732 | vero **senza** la parte che non è finita; con quella i diversi sono 7 (M4) |
| Errori messi apposta 629 / 79 / 24; prove di N5 8.156 e 0 perse | vero |
| Righe di codice della tabella dei file | vero |
| 9 raccolte: 1.549 circuiti, 1.301 uguali | sono 1.548 e 1.300 (B5) |
| Raccolte intere: 16.856 / 8.150 / 252 | **non riprodotto**: dai 16 log con `exam.py` escono 8.500 uguali, 275 fermati, 1 due risposte. Lo **0 sbagliati** è confermato |

**NON verificato**

- Chip interi oltre a PicoRV32, il tempo su circuiti molto grandi, `tre.v` e `cg2.fir`.
- Il conto sui 187 e 117 file (-17,6% e -9,8%), e i 24 errori apposta non visti.
- L'esame mai visto: i file di ChiBench fuori dalla lista permessa non sono stati aperti, e i loro nomi sono stati tolti dai log prima di leggerli.
- Le correzioni proposte sono state provate sui controesempi e su 502 casi noti, non su tutti.

## Come rifare le prove

```
. /root/amb.sh; export PYTHONDONTWRITEBYTECODE=1; cd /tmp/rev_g10_a/findings
python3 -I <repo>/lab/rtl-fpga/traduttore-radice/front/check.py FILE.sv TOP RESET|- CLOCK=PERIODO
```

`strumenti/opts.py FILE` fa il confronto con i sei modi di Verilator (prima: `. strumenti/env.sh`). `correzioni-provate.diff` contiene le correzioni che ho provato nella mia copia.

## Rilievi

### C1. CRITICO: la condizione `iff` non passa dal controllo degli anelli

- **Cosa succede.** La regola R2b dice: se un filo di un anello di logica fa partire un processo, ci si ferma. Il controllo guarda il segnale del fronte ma **non la condizione `iff`**.
  Il circuito passa e il registro si carica quando in Verilator non si carica. Basta un vettore con i bit fatti uno dall'altro, che per Verilator è un anello: non serve un anello vero.
- **File minimo** (`w8.sv`): `k[1] = k[0] & ~sel; k[2] = k[1] ^ e[0]; always_ff @(posedge a5 iff k[2]) q10 <= e;`, con `a5` e `k[0]` scritti con `=`.
- **Comando:** `check.py w8.sv w8 - clk=2`
- **Risultato:** `DIFFERENZA tick 16: register w8.q10: ours 0x2c, Verilator 0x3f (57 in all)`
- **Controllo con i sei modi:** `w3`, `w5`, `w8` e `case_6011560` diversi in tutti e sei, quindi non è un circuito a due risposte. In `w8`: noi `0x3e`, Verilator `0x0`.
- **Altri file:** `w3.sv`, `w5.sv`, `case_6011560.sv` (prima corsa GitHub), `case_7040449.sv`, `case_7119606.sv`, `case_7205363.sv` (seconda corsa).
- **Il banco può non vederlo:** `case_7038215.sv` a `4d632f3d` dà "0 differenze" con `check.py`, ma il mio banco lo trova diverso al tick 104 con tutti e sei i modi. Su GitHub si era visto per una differenza sola.
- **Riga:** `netlist.py:584` (`wired = ...`) e `netlist.py:599` (`found = self.cone(x.node) & cuts`): manca `x.condition`.
- **Correzione provata:** guardare anche `x.condition` nei due punti. Tutti e otto i file diventano "fermato". Costo visto: 1 caso noto su 502 passa da uguale a fermato, come vuole R2b.

### C2. CRITICO: `$sampled`, `$past`, `$rose`, `$stable` sbagliati se il processo parte a metà dell'istante

- **Cosa succede.** Verilator prende questi valori **all'inizio** dell'istante. Noi li prendiamo quando il processo parte. Se il clock o il reset del processo è fatto da un registro, il valore è già cambiato.
- **File minimo** (`samp1.sv`): `always @(posedge clk) begin div <= ~div; cnt <= cnt + d; end` e poi `always @(posedge div) y <= $sampled(cnt);`
- **Comando:** `check.py samp1.sv samp1 - clk=2`
- **Risultato:** 428 differenze. `samp2.sv` (`$past`, `$rose`, `$stable`): 51. `samp4.sv` (reset fatto da un registro): 101.
- **Controllo con i sei modi:** diversi in tutti e sei. In `samp1`, tick 3: noi `0xfe`, Verilator `0xff`.
- **Riga:** `execute.py:231`, `State(g.const(1, 1))`.
- **Correzione:** leggere i valori di prima dell'istante, oppure fermarsi quando il processo può partire dopo il primo giro. Ho provato solo la fermata, e troppo larga: fermerebbe anche i 4 casi noti giusti (`constructs/sampled_*.sv`), che usano il clock esterno.
- **Quanto pesa:** queste funzioni si usano soprattutto nelle verifiche, poco nei circuiti veri. Il voto resta CRITICO perché il traduttore le accetta e il valore è sbagliato senza avviso.

### A1. ALTO: il traduttore muore con una divisione dentro un indice

- **File:** `div_index_rom.sv` (tabella costante, `y <= rom[x / 10];`), `div_index_comb.sv` (vettore di fili), `div_index_regs.sv` (vettore di registri con reset). Codice normale: `wdiv.sv`, un numero su tre cifre a 7 segmenti, `s7(a/10)`; `wdiv2.sv`, `T[a/20]`.
- **Comando:** `check.py wdiv.sv wdiv - clk=2`
- **Risultato:** `ValueError: not enough values to unpack (expected 1, got 0)`. Funzionano invece `x % 10`, un indice con `/` in una memoria vera e nella scelta di un bit.
- **Riga:** `netlist.py:232`, `op, w, _, (at,) = g.nodes[i]`. L'indice viene risolto due volte, e la seconda volta la divisione non ha più il suo posto nel file.
- **Correzione provata:** se il posto manca, lasciare la divisione com'è. Tutti e cinque i file danno 0 differenze.

### A2. ALTO: il traduttore muore se un clock resta senza registri che cambiano

- **Cosa succede.** Due clock, e la parte sotto uno dei due non può mai caricarsi: per esempio un blocco spento da un parametro. Il clock viene dichiarato lo stesso e il controllo finale fallisce.
- **File:** `u2.sv` (`iff (EN && en)` con `EN = 0`), `u10.sv` (cella di clock con l'abilitazione spenta da un parametro), `u11.sv` (memoria con la porta di scrittura spenta), `u1.sv`, `u5.sv`.
- **Comando:** `check.py u10.sv u10 - clk=2,clk2=6@1`
- **Risultato:** `fnx2.ErroreFnx2: clock dichiarati e mai usati: ['clk2']`
- **Anche su GitHub:** semi 7004673 e 7004411 della corsa 51513467307, ancora guasti a `4d632f3d`.
- **Riga:** `netlist.py`, in `emit`: `for n, (period, phase) in self.period.items(): if chosen or extra or self.memory_writes: f.aggiungi_clock(...)`.
- **Correzione provata:** dichiarare solo i clock che un registro o una memoria usa davvero. Tutti e sette danno 0 differenze.

### M1. MEDIO: il traduttore muore su nomi permessi dal Verilog

- **File:** `clkbr.sv` (clock `\clk[0] `), `clkesc.sv` (clock `\clk-a `), `inesc.sv`, `outesc.sv`, `memesc.sv` (nomi con `//`), `inesc2.sv` (`\#5 `), `memclash.sv` (due memorie con lo stesso nome completo), `portclash_in.sv`.
- **Comando:** `check.py inesc.sv inesc - clk=2`
- **Risultato:** `fnx.ErroreFnx: riga 4: 'in %0 d': numero di campi 3 sbagliato`
- **Riga:** `netlist.py`, `emit`: solo i registri passano da `name()`; clock, ingressi, uscite e memorie usano il nome com'è. `check.py` non trasforma `ErroreFnx` in una fermata.
- **Correzione:** passare tutti i nomi da `name()`, tenendo una tabella con il nome originale. I nomi come `\clk[0] ` sono normali nei file usciti da un sintetizzatore.

### M2. MEDIO: un'uscita persa in silenzio, e il banco dice "uguale"

- **File:** `portclash_out.sv`: uscita vettoriale `o[0:1]` insieme a un'altra uscita che si chiama `\o[0] `.
- **Comando:** `check.py portclash_out.sv portclash_out - clk=2`
- **Risultato:** `0 differenze (3 registers ...)`, ma nel circuito una delle due uscite non c'è più.
- **Riga:** `netlist.py`, `self.outs` è un dizionario con il nome come chiave: la seconda uscita copre la prima.
- **Correzione:** fermarsi se il nome c'è già.
- **Sul voto:** per la lettera della regola ("banco che non lo vede") sarebbe CRITICO. L'ho messo MEDIO perché servono due porte con lo stesso testo nello stesso modulo, cosa che non ho mai visto in codice vero. Decide chi ha chiesto la revisione.

### M3. MEDIO: la promessa di R2 di segnalare l'ordine non è sempre mantenuta

- **File:** `order_c5028.sv`. Un registro scritto con `=` entra, passando da fili, nella scrittura di una memoria sullo stesso fronte.
- **Comando:** `check.py order_c5028.sv c5028 rst_n clk=2`
- **Risultato:** `0 differenze`, senza la nota "values that depend on the order". Ma Verilator `-O3` dà un altro valore: è un circuito a due risposte. Con `race_plain.sv` la nota c'è.
- **Regola:** R2, "Quanti valori dipendono da quest'ordine è scritto accanto al risultato".
- **Correzione:** contare come corsa anche le letture che passano dai fili e l'ordine che viene dalla regione `act`.

### M4. MEDIO: il piano non dice del settimo circuito sbagliato

- **Dove:** `PIANO.md`, tabella in cima e riga 22: "6, corretti".
- **Prova:** nel log della parte che non è finita (lavoro 159181595981) c'è `CASE 6011560 order | different`. Non è fra i casi noti (`grep -c 6011560 casi/known.tsv` dà 0), non è nominato nel piano, e a `4d632f3d` è **ancora sbagliato** (è C1).
- Il piano dice che una parte non è finita, ma non che quella parte aveva già trovato un errore.
- **Correzione:** scriverlo, metterlo fra i casi noti, e riportare i numeri della corsa 51513467307.

### BASSI

- **B1. Falso allarme del banco con `2 ** n`** (`k3.sv`, `case_7024454.sv`; `k5.sv` è lo stesso circuito con il clock esterno e viene scusato). Con risultati oltre 32 bit e `n` da 32 in su Verilator sbaglia (`33'd2 ** 63` deve dare 0, lui dà `0x80000000`) e noi diamo il valore giusto, come dice R4.
  Di solito il banco lo scusa, ma se il valore passa da un registro con clock interno dice "diverso": `check.py k3.sv k3 - clk=2` → 3 differenze. Riscrivendo la potenza come spostamento, il seme 7024454 diventa uguale.
- **B2. Falso allarme del banco con scritture a pezzi** (`p2.sv`, `p3.sv`). Due processi scrivono pezzi diversi dello stesso registro, uno con `iff`. Verilator con le opzioni del progetto perde una scrittura (visto nel suo C++); con quelle di un cliente dà i nostri valori. `check.py p3.sv p3 - clk=2` → 195 differenze.
- **B3. Un'uscita che è solo il clock** (`clkcat.sv`) diventa una costante e l'esito è "uguale", senza `NOT COMPARED`. Il limite è dichiarato, ma la sezione 4 dice anche che i nomi non confrontati si stampano.
- **B4. Variabili temporanee di Verilator** (`__Vconcswap_*`) trattate come registri: danno "in parte" o fermate con un messaggio che non aiuta.
- **B5. Numeri del piano:** sezione 6 "2.900 righe", la sua stessa tabella ne somma 3.807 (2.965 senza le prove). Casi noti: 3.341, non 3.340. Riga "9 raccolte": 1.548 e 1.300, perché una riga di nota è stata contata come un circuito.

## A parte: circuiti senza un risultato solo (non sono rilievi)

- `iff_vecloop.sv`: `check.py` dice "diverso", ma Verilator `-O3` dà i nostri valori e `-O0` altri. La forma è quella di C1, e la correzione di C1 la ferma.
- `race_act.sv`: corsa senza nota, ma tutti e sei i modi sono d'accordo.
- Seme 7000100: `-O3` e `-O0` danno valori diversi fra loro. A `4d632f3d` il banco lo dà uguale.
- `partsel_00947` e `partsel_00895` (VlogHammer): `-O0` dà i nostri valori.
- Miei circuiti a caso con posizioni oltre la fine del vettore: Verilator legge o rovina la memoria vicina. Con le posizioni sempre dentro: 141 uguali, 1 con due risposte, 0 diversi.

## Il codice rispetta le regole del piano?

| Regola | Esito |
| --- | --- |
| R1, mai indovinare: ciò che non si conosce ferma con riga e motivo | nessun caso di nodo indovinato; ma A1, A2 e M1 muoiono invece di fermarsi |
| R2, ordine letto e non indovinato | l'ordine sì; la nota accanto al risultato no (M3) |
| R2b, valori di passaggio | **no** per la condizione `iff` (C1) |
| R3, più clock solo se dimostrato | sì, nessun controesempio |
| R4, valori che il C++ non definisce | sì nel traduttore; il banco a volte non li scusa (B1) |

**Un'osservazione sul metodo.** C1, C2 e gli errori già corretti nella prima corsa sono quasi tutti dello stesso tipo: *quale valore si vede a metà dell'istante*. Il piano B1 (eseguire direttamente le funzioni `_eval*` di Verilator) è scritto proprio per questo.
Se si resta sulla strada di adesso, serve almeno una prova automatica che metta ogni lettura (fronte, `iff`, reset, `$sampled`, latch, indirizzo di memoria) davanti a ogni valore di passaggio.

## Cosa dice ogni specialista della skill

- **Testing.** Nessun generatore usa `$past` o `$sampled`: per questo C2 non è uscito. `genera2.py` mette `/` negli indici, ma di memorie e di scelte di bit, che funzionano; non di tabelle costanti, di vettori di fili o di registri con reset (A1). `iff` è scritto in un punto solo, `gen_clocks.py:45`. I 4 casi noti con `$sampled` usano tutti il clock esterno. Da aggiungere ai casi noti: `w8`, `samp1`, `samp4`, `wdiv`, `u10`, `u11`, `clkbr`, `k3`.
- **Testing-reliability.** I circuiti a caso hanno il seme fisso: bene. Però lo stesso circuito sbagliato può passare o no secondo i valori estratti (`case_7038215`): 150 tick per 3 corse sono pochi per errori rari. I casi noti andrebbero provati con più tick.
- **Reliability.** Limiti di tempo e memoria presenti. Manca la rete finale: `ErroreFnx` e `ValueError` escono come traccia di Python invece che come fermata.
- **Security.** Nessun rilievo. Il workflow ha solo `contents: read`. Le azioni sono fissate a `@v4` e non a un codice preciso: consiglio, non difetto. `check.py` da solo non salta i file che chiamano il sistema; lo fanno `public.py` e `sample.py`.
- **Performance.** Un `case` da 4.096 voci dà 24.592 operazioni e 12 secondi: accettabile, da tenere d'occhio sui chip interi. PicoRV32 confermato a -31% di istruzioni.
- **Maintainability.** `netlist.py` ha righe molto lunghe (oltre 300 caratteri) con più istruzioni insieme. La condizione `iff` si gestisce in un punto e si dimentica in un altro: è la causa di C1.
- **Simplification (solo consigli).** Una funzione sola che dà "tutto quello da cui dipende la partenza di un processo" (fronte più condizione), usata ovunque, toglierebbe la classe di C1.
- **API contract.** Il contratto è il testo FNX-IR: i nomi non passano tutti dalla stessa regola (M1, M2). Riga di comando ed esiti coerenti con la documentazione.
- **Cross-cutting.** Ho cercato altri punti che guardano `x.node` senza `x.condition`: `find_early` (riga 408) lo fa. Non ho trovato un circuito che lo mostri, quindi non è un rilievo.
- **Targeted.** Classe "gate" (il banco è il cancello): M2, B1, B2. Nessun codice su soldi, accessi o segreti.
- **Data migration, state machines, design.** Non si applicano.

**Gate edits:** controllo automatico parziale (13 di 36 letti dallo strumento, su tutto il ramo). Lo strumento segna tutti e 15 i file di `front/` che ha elencato, quasi sempre per i `noqa` sugli import: nessun segno che ho letto spegne una prova.
**Scope check:** le modifiche corrispondono al piano. Piano completato in parte: 5.1 non raggiunto (6 diversi, 2 guasti), 5.2: 0 sbagliati nei file di altri nelle due corse, 5.3 e 5.4 non ancora fatti, 5.5 confermato a campione.
**Voce esterna (Codex):** non installato; e per istruzione non ho lanciato altri agenti. Questa copertura manca.
