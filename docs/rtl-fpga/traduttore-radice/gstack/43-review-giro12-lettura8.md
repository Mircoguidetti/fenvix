> **Ottava lettura del giro 12 (25/12/2026): NON pulita.** Rapporto salvato così come l'ha scritto il revisore, sul codice `012eea47`. Ogni rilievo critico e alto è stato rifatto da chi scrive il codice, ed era vero. A1, A2, A3 e M1 corretti; M2 corretto (resta una fermata quando l'indice della riga può andare oltre la fine: sezione 3 del piano); B1 corretto con un tetto alla grandezza di un file e una cartella che il processo padre toglie; B2 corretto nei documenti. Per A1 il metodo è cambiato: `cxx.py`. I circuiti sono in `casi/round12/pass8/reviewer_a/`.

NON PULITO: 0 CRITICO, 3 ALTO, 2 MEDIO, 2 BASSO

# Lettura A, giro 12, ottava lettura (skill gstack `review`, "full review" con `--all-specialists`)

Codice letto: `012eea47`. Base del diff `4e21426c`, parte più nuova `db469845..HEAD`. In `front/` ho cambiato solo `fuzz.py` (i nomi dei miei due generatori, `xa` e `xb`).
Le correzioni sono provate in una copia (`frontfix/`); le differenze sono in `findings/correzioni_provate.diff`.

| N. | Voto | Cosa succede | Nato con l'ultimo diff? | Prova (`findings/`) |
| --- | --- | --- | --- | --- |
| A1 | **ALTO** | Un valore di 32 bit che per il C++ è un `int` negativo (differenza fra due registri piccoli di un array, o fra due confronti), di cui si prendono i **bit più alti** o che sta **a sinistra** in una concatenazione: Verilator riempie di uno i bit accanto. Succede con il **Verilator normale di un cliente**, su codice comune (`{op, diff[31]}`). Nessun avviso | no; l'ultimo diff ha chiuso solo l'allargamento e il pezzo di destra | `xe/` `xd/` `ua/` `ta/` `ib/` `pa/` |
| A2 | **ALTO** | Il giudice è diventato cieco: con `{a * b, 32'(m[i])}` dice "0 differenze" anche se al posto della moltiplicazione il traduttore fa una somma | **sì** | `ma/` `ya/ya1` |
| A3 | **ALTO** (al limite) | Matrice di 128 x 128 bit in un solo `always_comb`: la traduzione passa da 1,5 s a **98 s** | **sì** (65 volte) | `time3/one128` |
| M1 | MEDIO | Avvisi falsi: ogni banco di registri sopra 64 posti con il reset fatto da un `for`, e ogni array di struct larghe scritto a campi. L'avviso falso trasforma un errore rosso in "due risposte" | **sì** | `rf/` `wa/` |
| M2 | MEDIO | Tabella impacchettata con righe di 24 bit e un processo per ogni byte: fermata falsa. Con righe di 32 bit passa. Non è nella sezione 3 | no, corretto a metà | `time/bram3` `time/bram3c` `c/c4` `o/oa7` |
| B1 | BASSO | L'albero che si fa scrivere a Verilator cresce con il quadrato: 20.000 porte su un vettore solo fanno **24 GB** di file, senza limite. E un circuito fermato per tempo lascia la sua cartella sul disco | no | `dump/` `time2/gates` |
| B2 | BASSO | Due frasi dei documenti non vere sull'avviso dei 32 bit | sì | `sa/sa1` `ib/ib1` |

Comando per tutte, da `front/`: `python3 -I check.py FILE NOME - clk=2` (davanti `FRONT_PLAIN=all` dove è scritto).
La colonna "versioni" è fatta con `tools/vers.py`: 300 tick, ingressi a caso uguali per tutte, un `main` mio, nessun codice del progetto.

**Avviso su questa macchina.** Il circuito `time2/gates` (B1) ha riempito il disco verso le 23:39-23:41 UTC, per un paio di minuti. Ho fermato solo i miei processi e cancellato la mia cartella. Se un'altra prova ha detto "broken" o "Verilator dies" in quei minuti, va rifatta.

## A1 (ALTO): i bit accanto a un `int` negativo

```verilog
module xe3(input clk, input [2:0] ra, rb, wa, input we, input [15:0] d, input [6:0] op, output logic [7:0] flags);
 logic [15:0] rf[8]; always_ff @(posedge clk) if (we) rf[wa] <= d;
 int diff; always_comb diff = rf[ra] - rf[rb]; assign flags = {op, diff[31]};
endmodule
```
```
DUE RISPOSTE SENZA AVVISO: DIFFERENZA tick 4: output flags: ours 0x85, Verilator 0xff (116 in all)
```
È il segno di una sottrazione messo accanto a un altro campo. Verilator cancella `op`. Senza array: `xd1`, `wire [31:0] k = 32'(a > b) - 32'(b > a); wire [11:0] h = k[31:20]; assign y = {a, h};` -> `ours 0x10fff, Verilator 0xfffff`.

Gli altri modi, sempre senza avviso:

| Circuito | Forma | Con il Verilator normale | Con `-O0` |
| --- | --- | --- | --- |
| `xe3` `xe4` `xd1`-`xd6` | bit alti di una differenza, accanto ad altro | "senza avviso" | |
| `ua1` | `{32'(m[i] - m[j]), 8'd0} >> 10` | **"DIFFERENZA"**: nessuna versione provata dal giudice dà il nostro valore | |
| `ta1` `ta2` `ta6` | come `ua1`, con altri campi | **"DIFFERENZA"** | |
| `ua3` `ta4` `ta7` | lo stesso attraverso un filo, o con una fetta | "senza avviso" | |
| `ib1` `ib4` `ib5` `ja5`-`ja7` `pa1` `pa2` | `{{32{a < b}}, c}` allargato, confrontato o spostato | uguale | "senza avviso" |

| Versioni, tick diversi dal valore giusto su 300 | normale | `-O3` | `-O0` | `--public-flat-rw` | pubblico, `-fno-life-post` | `-fno-dfg` |
| --- | --- | --- | --- | --- | --- | --- |
| `xe3` | 130 | 130 | 0 | 0 | 0 | 130 |
| `ua3` | 133 | 133 | 0 | 0 | 0 | 0 |
| `ua1` | 133 | 133 | sbaglia in un altro modo | 133 | 133 | 0 |
| `ib1` | 0 | 0 | 161 | 0 | 0 | 0 |

**Perché il nostro valore è giusto.** In `{op, diff[31]}` ogni pezzo ha la sua larghezza (IEEE 1800, 11.4.12): un bit solo non può cambiare `op`. In `ua1` il numero ha 40 bit e si sposta a destra di 10: il risultato ha al massimo 30 bit, e Verilator ne dà 32 (`0xfffff11f`).
**Perché non è critico.** Il nostro valore è quello dello standard e di almeno una versione. Manca l'avviso.
**Quanto spesso.** Il mio generatore `xb` (catene di fili con differenze, fette e concatenazioni): **5 "senza avviso" su 160 con il Verilator normale**. Il generatore `xa` (concatenazioni e spostamenti, quasi senza fette): 0 su 150.
**Causa.** Un elemento di array fino a 16 bit, o un confronto, nel C++ è un `int`; la differenza è un `int` negativo. `diff[31:k]` diventa `diff >> k` senza maschera, perché Verilator crede che sopra non ci sia niente: ma lo spostamento di un `int` porta dentro gli uno.
- `execute.py` riga 217 (`EXTEND`) e 232 (`CONCAT`): l'avviso c'è solo per l'allargamento e per il pezzo di **destra**. Manca il pezzo di sinistra, e manca `select()` quando la fetta arriva al bit 31.
- `is_int` si ferma davanti a un filo (`VARREF`), ma il passo `dfg` di Verilator mette il filo dentro chi lo legge.

**Correzione provata:** avviso anche a sinistra e in `select()`, e `is_int` che guarda dentro un filo fatto da un solo assegnamento. `xd1`-`xd6`, `xe3`, `ua3`, `ta4`, `ta7`, `ib1`, `ib4`, `ib5`, `ja5`-`ja7`, `pa1`, `pa2` diventano "due risposte" con l'avviso, e anche i 5 circuiti di `xb` (rifatti gli stessi 160: 155 uguali, 5 "due risposte", nessuno senza avviso).
**Non chiude tutto:** `xe4` (la differenza fatta in un `always_comb` con più istruzioni) resta senza avviso; `ua1`, `ta1`, `ta2`, `ta6` hanno l'avviso ma restano "DIFFERENZA", perché nessuna versione provata dal giudice dà il valore giusto (servirebbe `-fno-dfg`). Fermarsi, lì, è una scelta possibile.

## A2 (ALTO): il giudice scusa un valore sbagliato

L'avviso nuovo dei 32 bit fa anche un'altra cosa: nella seconda traduzione (`junk`) mette **tutti i bit alti** a "valore che Verilator non definisce". Da lì ogni differenza in quei bit è scusata, anche quando tutte le versioni sono d'accordo.

Prova: in una copia (`frontbad/`) ho messo un errore apposta, la moltiplicazione tradotta come una somma.
```verilog
 assign rd = {a * b, 32'(m[i])};                       // ya/ya1.sv, m fatto di elementi di 8 bit
```
| Circuito, con l'errore dentro | `db469845` | oggi | con la correzione provata |
| --- | --- | --- | --- |
| `ya1` `{a * b, 32'(m[i])}` | DIFFERENZA (448) | `0 differenze ... 448 values that the C++ of Verilator does not define` | DIFFERENZA (448) |
| `ma1` `{p * q, 32'(m[i])}` | DIFFERENZA (439) | **0 differenze** | DIFFERENZA (439) |
| `ma2` `{p * q, 24'd0, m[i]}` | DIFFERENZA (439) | **0 differenze** | DIFFERENZA (439) |
| `ma3` `{p * q, 32'(p < q)}` | DIFFERENZA (293) | **0 differenze** | DIFFERENZA (293) |
| `mb2` `{p * q, {32{op == 2}}}` | DIFFERENZA (296) | **0 differenze** | DIFFERENZA (296) |

L'esito è "same": né la corsa né l'esame lo vedrebbero. In `ma1`, `ma2`, `ma3` il valore di 32 bit non è mai negativo, quindi anche l'avviso è falso: senza errore apposta tutte le versioni sono uguali. `mutants.py` non se ne accorge, perché con un errore apposta non usa questa scusa.
**Causa:** `execute.py` righe 217 e 232, `self.unknown(w - 32)` e `self.unknown(g.width(a))`.
**Correzione provata:** niente avviso se il bit 31 è sempre 0 o se il risultato ha più di 64 bit; altrimenti i bit alti diventano "il valore giusto, oppure tutti uno" (un bit sconosciuto solo), che è l'unico modo in cui Verilator sbaglia. Le forme vere (`case_998500018`, `ta8`) restano "due risposte".

## A3 (ALTO, al limite): 98 secondi su una matrice

```verilog
module one128(input clk, rst, input [6:0] i, j, input [127:0] we, output logic [127:0] q, rdy); logic [127:0][127:0] m, n;
 always_comb begin n = m; for (int g=0;g<128;g++) if (we[g]) n[i][g] = 1; for (int r=0;r<128;r++) n[r][j] = 0; end
 always_ff @(posedge clk) if (rst) m <= 0; else m <= n; assign q = m[j]; always_comb for (int r=0;r<128;r++) rdy[r] = ~|m[r]; endmodule
```
È una matrice di dipendenze: si accende una riga e si spegne una colonna. Tempo della sola traduzione (`tools/trans.py`):

| | `db469845` | oggi | con la correzione provata |
| --- | --- | --- | --- |
| 64 x 64 | 0,2 s | 5,0 s | 0,5 s |
| 128 x 128 | 1,5 s | **98,3 s** | 2,0 s |

**Causa:** `execute.py` riga 550. Per lasciare passare le tabelle divise per colonna si segna ogni bit della colonna da solo, anche quando la variabile ha **un solo** processo: 16.384 pezzi, che `find_latches` e `cuts` guardano uno per uno.
**Correzione provata:** farlo solo per le variabili scritte da più di un processo. I circuiti con le colonne (`c1`, `c2`, `d2`, `cols32`) passano ancora.
**Resta lento** il caso per cui la riga è nata, un `always_comb` per ogni colonna: 32 x 32 in 9,6 s, 64 x 64 in **185,6 s** (`time3/cols64`). Prima si fermava, quindi non è un passo indietro.
Al limite: sono 98 s su una matrice grande; un banco di 256 struct da 64 bit (`rob256`) resta sotto 1 s.

## M1 (MEDIO): una scrittura contata come lettura

```verilog
 logic [31:0] m[128]; always_ff @(posedge clk or negedge rst_n) if (!rst_n) for (int i=0;i<128;i++) m[i] <= '0; else if (we) m[wa] <= d;      // rf/rf128.sv
```
`NOTE a register written with <= and read again in a loop that Verilator leaves as a loop ...: rf128.m`. Il ciclo non legge niente. Succede da 65 posti in su (sotto, Verilator apre il ciclo). Su `db469845` l'avviso non c'era.
Lo stesso con `st p[2]` (struct di 128 bit) scritto a campi: `wa/wa3`, "registers of more than 64 bits written in pieces that depend on themselves", e non dipende da sé stesso.

**L'avviso falso nasconde una differenza vera.** `rf/hide128.sv` ha la forma di A1 dentro un banco di 128 posti: con `db469845` è "senza avviso" (rosso), oggi è "due risposte" (non rosso), con il solo avviso sbagliato sul ciclo. Lo stesso con 32 posti (`hide32`) resta rosso.
**Causa:** `execute.py`, `array()`: serve sia per leggere sia per scrivere, e segna sempre la variabile come letta (`turning`, `reads`). `netlist.py` riga 166: `wide` ora guarda anche gli array.
**Correzione provata:** `array(..., writing=True)` da `assign`, e un insieme a parte per gli elementi letti davvero. `rf65`, `rf128`, `rf256`, `wa3`, `wa6` non hanno più l'avviso; i circuiti di `reviewer_a/b_ciclo_*` e `largo_*` lo hanno ancora.

## M2 (MEDIO): righe di 24 bit

```verilog
 logic [15:0][2:0][7:0] m; for (genvar g=0; g<3; g++) always_ff @(posedge clk) if (we[g]) m[a][g] <= d[g*8 +: 8];       // time/bram3.sv
```
`FERMATO: bram3.m: written by more than one process on the same edge (the order is not defined)`. Nessun bit ha due scrittori. Con quattro byte passa. Anche in logica: `o/oa7`, "bits 8 to 15 are driven by 2 processes".
**Causa:** `steady()` conosce solo le posizioni che si ripetono ogni 2^k bit: `a * 24 + 8` per lei può essere ovunque.
**Correzione (non provata):** ricordare il passo vero (24) e non solo la potenza di due; oppure scriverlo nella sezione 3.

## B1 e B2 (BASSI)

- **B1.** `tree.py`, opzione `--dumpi-V3Sched 3`: su porte sparse su un vettore solo i due file fanno 0,016 GB con 500 porte, 0,06 con 1.000, 0,24 con 2.000, 1,3 con 5.000 (lì il mio limite di 1 GB per file ha fermato Verilator), 24 con 20.000. Anche il Verilator di un cliente, su 5.000, non aveva finito dopo 74 s: per questo è basso.
  Con le porte su fili separati (`gates2`, 8.000) non succede. In più `once()` ferma con `SIGKILL`, quindi `shutil.rmtree` non parte: `tools/late.py` mostra la cartella `front_*` rimasta dopo un "slow". Basta un limite alla grandezza dei file (`RLIMIT_FSIZE`) e togliere la cartella dal processo padre.
- **B2.** CONSEGNA, punto 16: "Ora c'è l'avviso in ogni punto dove si allarga": non è vero (A1). PIANO, R5: "una condizione, o un elemento di array, che fa un valore di 32 bit portato a più di 32 ... sbaglia solo `-O0`": `sa1`, `{12'(e), 32'(-32'(m[i]))} >> 11`, sbaglia anche con il Verilator normale, `-O3` e pubblico (296 tick su 300); solo `-fno-dfg` dà il valore giusto.

## La skill, passo per passo

- **Base coverage:** nessun `fetch` (vietato uscire dalla cartella); base data nel compito.
- **Specialisti:** la skill installata ha solo `specialists/cross-cutting.md`. L'ho fatto io, dopo la lettura principale: quindi **non è un lettore indipendente**. "Può danneggiare dati?" ha portato a B1 (riempie il disco). Le altre domande sul danno che non si annulla: "no".
- **Voce esterna (Codex):** non lanciata.
- **Pre-Landing Review: 7 issues (3 critical, 4 informational)** nella scala della skill.
  - `[CRITICAL] (10/10) front/execute.py:217,232 e select() - manca l'avviso sui bit alti e sul pezzo di sinistra`
  - `[CRITICAL] (10/10) front/execute.py:217,232 - tutti i bit alti diventano "non definiti" e il giudice li scusa`
  - `[CRITICAL] (10/10) front/execute.py:550 - una colonna di un solo processo segnata bit per bit`
  - `[INFORMATIONAL] (10/10) front/execute.py array(); (10/10) front/execute.py steady(); (9/10) front/tree.py verilator(), check.py once(); (10/10) CONSEGNA.md, PIANO.md`
- **Gate edits:** guardati a mano. `known.tsv`: 34 esiti cambiati su 4.505 (22 ora si fermano, come dice la consegna), 252 righe nuove, nessuna tolta. L'allentamento non giustificato è A2.
- **Non fatti:** avvio e fine della skill, telemetria, `gstack-review-log`, `gstack-review-precision`, `gstack-gate-diff` (scrivono fuori dalla mia cartella), `fetch`, commenti su GitHub, domande a una persona, installazioni, correzioni nel codice vero.

## Cosa ho verificato / cosa NON ho verificato

**Verificato: circa 1.100 circuiti sul codice di oggi (276 a mano, 540 e 310 a caso), più 713 prove sulla copia corretta.**
- 276 circuiti in `findings/` (alcuni solo per il tempo o per la grandezza dei file): concatenazioni, spostamenti, fette, array, banchi di registri, struct, latch, matrici, code, arbitri, memorie con i byte, funzioni senza risultato, `$stop`. Senza una differenza nuova fuori da quelle della tabella.
- 540 a caso, semi nuovi sopra 998.000.000, 60 per ciascuno di 9 generatori del progetto (`gz` `rb_c` `vc` `w_str` `va` `z_arr` `rb_a` `w_fx` `n_half`), con in più `-O0` e `-O3`: 433 uguali, 88 fermati, 15 due risposte con avviso, 2 a metà, 2 senza riferimento. **0 differenze, 0 senza avviso.**
- 310 dei miei due generatori sul codice di oggi, con le impostazioni normali: `xa` 150 uguali; `xb` 155 uguali e 5 senza avviso.
- 350 sulla copia corretta: `xa` 190 (95 uguali, 94 due risposte, 1 senza avviso, chiuso dopo) e `xb` 160.
- 363 righe della lista nota (`round12/pass6`, `pass7`, `run10`) sulla copia corretta: 0 esiti cambiati. **Ma con una versione della correzione di prima delle ultime due parti** (`select()` e i fili).
- Numeri dei documenti rifatti e giusti: 4.757 righe note, 73 generatori, le righe di codice dei file, "22 ora si fermano".
- `-O0`, `-O3`, `--public-flat-rw`, `-fno-life-post` e `-fno-dfg` provati senza il codice del progetto per `xe3`, `ua1`, `ua3`, `ib1`, `pa1`, `ta6`, `sa1`.

**NON verificato.**
- La lista nota intera, le corse lunghe, `mutants.py`, i chip interi e ChiBench (vietati o fuori dal tempo). I totali delle corse scritti nei documenti non li ho rifatti.
- L'ultima versione della correzione sulla lista nota. È una prova che la strada funziona, non una modifica pronta.
- I generatori `gy2` (visti almeno 4 "due risposte" con avviso, il totale no), `rb_e` e `q_h`: fermati prima della fine.
- Una correzione per M2, per `cols64` e per `xe4`.
- Quanto spesso A1 compare in chip veri: il 5 su 160 viene da un generatore fatto apposta per quella zona.
- Per qualche minuto ho avuto 3 processi insieme invece di 2.
