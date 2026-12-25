> **Quindicesima lettura del giro 12 (25/12/2026): NON pulita.** Rapporto salvato così come l'ha scritto il revisore, sul codice `67ec78e0`. I rilievi alti sono corretti dopo questa lettura; gli altri sono corretti o scritti fra i limiti del piano. Circuiti e programmi: `lab/rtl-fpga/traduttore-radice/casi/round12/pass15/reviewer_c/`.

NON PULITO: 0 CRITICO, 2 ALTO, 2 MEDIO, 1 BASSO

Lettore C (specialista `cross-cutting` di gstack), quindicesima lettura, commit `67ec78e0`, 25/12/2026. Nessun valore **nostro** sbagliato rispetto allo standard, nessuna rottura del traduttore. Circuiti in `findings/`, programmi in `tools/`.

| N | Voto | Cosa | Dove | Nato con l'ultimo diff? |
| --- | --- | --- | --- | --- |
| F1 | ALTO | Un latch, o una variabile di `always_comb`, con un valore di partenza (`logic q = 1;`) che arriva **attraverso un filo** a un `negedge` (reset attivo basso, clock): il Verilator di un cliente fa partire il processo prima del primo fronte, `-O0` e noi no, **nessun avviso** | `netlist.py`, `beginnings` (`value` e `known`) | no: `c20d7f0d` fa uguale |
| F2 | ALTO | Una variabile con un `initial` e una logica che vale sempre lo stesso, ma non è scritta come un numero (`v = en && !en`, `if (en) v = 0; else v = en;`): con `--public-flat-rw` Verilator tiene per sempre il valore dell'`initial`, **nessun avviso** | `netlist.py`, `fixed` | no: `c20d7f0d` fa uguale |
| F3 | MEDIO | `q <= @(posedge clk) d` (aspetta il fronte dopo): Verilator con `--no-timing`, e noi, buttiamo via l'attesa di un ciclo intero; nessun avviso | `standard.py`, riga del `DELAY` | l'avviso per `#1` è nuovo, questa forma è rimasta fuori |
| F4 | MEDIO | Su GitHub una famiglia di `scale.py` non gira **mai** ("resets that never come") e un'altra gira due volte: `scale.py` conta le parti da 1, `corri.sh` le dà da 0 | `scale.py:82-83`, `github/corri.sh` | no |
| F5 | BASSO | Il piano dice `netlist.py` 1.888 righe: sono 1.900 | `PIANO.md`, tabella della sezione 2 | sì |

## F1 — ALTO: un valore di partenza dietro un filo, nessun avviso

`findings/c/s1.sv`, un reset attivo basso tenuto da un latch:
```
logic rl = 1; wire rst_n = rl; always_latch if (!clk) rl = en;
always_ff @(posedge clk or negedge rst_n) if (!rst_n) o <= 8'h5; else o <= o + a; initial o = 9;
```
Comando: `FRONT_PLAIN=all python3 -I check.py s1.sv t - clk=2` (`tools/run.sh`):
```
DUE RISPOSTE SENZA AVVISO: DIFFERENZA tick 0: output o: ours 0x9, Verilator 0x5 (2 in all)
```
Verilator da solo, senza il nostro banco (`tools/iv.sh`: ingressi a 0, `o` dopo la prima valutazione):

| | normale | `-O0` | `-O3` | `--public-flat-rw` | `-fno-dfg` | noi |
| --- | --- | --- | --- | --- | --- | --- |
| `c/s1` latch, reset | 05 | 09 | 05 | 09 | 05 | 09 |
| `b/n1` latch, `negedge` | 01 | 00 | 01 | 00 | 01 | 00 |
| `c/r5` porta di clock `~clk & l` | 01 | 00 | 01 | 00 | 00 | 00 |

**Quanto è comune.** Non serve un latch. `findings/g/b2.sv` è `logic q = 1; always_comb q = en; wire w = q; always_ff @(negedge w or posedge clk) if (!w) ...`: normale `aa`, `-O0` `00`, nessun avviso. Lo stesso con la porta di clock in un modulo suo (`c/s5`), con `wire c = q & !clk` (`c/s3`), con un bit di un vettore o di un array (`m/a1`, `m/a2`), con `always @(w)` (`m/b1`).
**A caso.** Generatore nuovo `tools/gb.py`: 4 senza avviso su 60 (semi 866.000.000-59): tre sono questo, uno è F2.
**Perché è un errore.** Il piano (R5) dice che per i "processi che partono prima del primo fronte" esce un avviso. Qui il cliente vede un valore, noi un altro, e nessuno lo dice. Per lo standard è una corsa al tempo zero, quindi non dico quale valore è giusto: manca l'avviso. Un cliente con un registro che nessuno azzera dopo (`b/n1`) resta diverso per sempre (300 differenze).
**Causa.** `beginnings` prova i valori di partenza solo per le variabili che non sono logica. Per una variabile fatta da logica o da un latch (`v in self.by_variable`) usa quello che la logica le dà, mai `declared` / `init`. Senza filo l'avviso c'è, perché lì il segnale stesso parte da `value_before`, che il valore dichiarato lo guarda (`c/r1`). In più `known` (nuovo) prende un latch per 0 anche se è dichiarato a 1.
**Come si corregge.** Provare anche il caso "la variabile ha ancora il valore della dichiarazione o dell'`initial`", e in `known` non dare un valore unico a quelle variabili. Provato in una copia (`findings/f1_f2_fix.patch`): `n1`, `n5`, `r5`, `s1`, `s2`, `s3`, `s5`, `b2`, `m/b1` hanno l'avviso. 44 circuiti nuovi di `gb.py` con la copia corretta: nessuno senza avviso. La mia prova **non** copre gli array (`not s.dims`), quindi `m/a2` va fatto a parte. Può dare qualche avviso prudente in più (`b/n9`).

## F2 — ALTO: logica sempre uguale che non sappiamo riconoscere

`findings/k/x1.sv`:
```
logic v; initial v = 1; always @* if (en) v = 0; else v = en;
always_ff @(posedge clk) o <= {8{v}}; assign o2 = v;
```
`check.py`: `DUE RISPOSTE SENZA AVVISO: DIFFERENZA tick 0: output o2: ours 0x0, Verilator 0x1 / register t.o: ours 0x0, Verilator 0xff (900 in all)`.
Verilator da solo, `o` dopo la prima valutazione e poi quattro mezzi cicli:

| | normale | `-O0` | `-O3` | `--public-flat-rw` | `-fno-dfg` |
| --- | --- | --- | --- | --- | --- |
| x1 | 00 00 00 | 00 00 00 | 00 00 00 | **00 ff ff** | 00 00 00 |

**Perché il nostro è giusto.** `v` vale 0 con `en` = 0 e con `en` = 1. Dopo il primo cambio di un ingresso non può valere 1.
**Causa.** L'avviso esiste ("a variable with a value from an `initial` and another one from logic that never changes"), ma `fixed` lo dà solo se il nostro grafo ha già scritto un numero (`g.value(y)`). Verilator riconosce più forme di noi (`en ? 0 : en`, `en && !en`, `~(f | ~f)`): fa diventare la logica una costante e poi l'`initial` scrive per ultimo.
**Quanto è facile trovarlo.** `tools/gk.py`, scritto per questo: 25 senza avviso su 40 (semi 868.000.000-39). Di 9 di questi ho i valori di Verilator da solo: il cliente normale dà sempre il nostro valore, sbaglia solo `--public-flat-rw`. È questo il motivo per cui non è CRITICO.
**Come si corregge.** Quando i bit da cui la logica dipende sono pochi, provarli tutti con `g.table` (c'è già, `most` la usa). Provato nella stessa copia: `x1`, `x6`, `x8`, `x10`, `gb/g866000045` e 16 circuiti di `gk.py` su 16 hanno l'avviso. Esce anche dove Verilator non sbaglia (`x2`, `x9`): avviso prudente.

## F3 — MEDIO: l'attesa di un fronte dentro un assegnamento

`findings/e/d6.sv`: `always_ff @(posedge clk) o <= @(posedge clk) a;`. Per lo standard `a` si legge adesso e arriva in `o` al fronte dopo.
`check.py`: `0 differenze (1 registers, ... )`, **nessuna NOTE**. Verilator stesso, con il banco `findings/e/tb6.sv` (`a` = 11, 22, 33...):
```
--timing     tick 2 a=22 o=11   tick 3 a=33 o=22   tick 4 a=44 o=33
```
Il nostro circuito è un registro semplice, cioè `o` = `a` allo stesso fronte: un ciclo prima. Lo stesso per `o = @(negedge clk) a` (`e5`) e `@(posedge clk iff en)` (`e6`). La stessa prova con `--no-timing` non serve, perché lì il banco non fa passare tempo; che la traduzione segua Verilator `--no-timing` lo dice `check.py`.
**Causa.** `standard.against` guarda solo i nodi `DELAY`; questa attesa è un altro nodo, e nessuno la guarda.
**Voto.** Il valore è quello di Verilator con `--no-timing`, e la forma è rara nel codice che diventa un chip. Ma è una differenza di un ciclo intero e non è scritta né nel piano né in un avviso.
**Come si corregge.** Avviso per ogni `timingControlp` che non è un `DELAY`, sempre (anche con un clock solo: qui se ne accorgono tutti).

## F4 — MEDIO: una famiglia di `scale.py` che su GitHub non gira

`corri.sh` riceve `matrix.parte` da 0 a 23 (`list(range(24))`) e chiama `scale.py "$1/$2"`. Tutti gli altri programmi fanno `jobs[part::parts]`; `scale.py` fa `[part - 1::parts]`. `tools/parts.py` rifà quel conto sulle 26 famiglie:
```
26 families; never run: ['resets that never come'] ; run twice: ['functions']
```
Con `scale.py 0/1` gira solo l'ultima famiglia, e il programma dice "0 too slow". Quindi la riga `scale` della diciottesima corsa, e di quella intera, non può dire che tutte le 26 famiglie vanno bene; e quella saltata è proprio una che era stata trovata lenta (causa 54 di `CONSEGNA.md`).
**Come si corregge.** `part, parts` da 0 come gli altri (`"0/1"`, `[part::parts]`).

## F5 — BASSO

`wc -l front/netlist.py`: 1.900; il piano dice 1.888. Le altre righe della tabella che ho confrontato sono giuste (`execute` 738, `graph` 512, `standard` 180, `tree` 255, banco 709).

## Cosa ho verificato / cosa NON ho verificato

**Verificato.**
- Letto il diff `c20d7f0d..HEAD` di `execute`, `graph`, `netlist`, `scale`, `standard`, `tree`, e il codice intorno a `beginnings`, `remarks`, `reopened`, `undriven` e il giudice `check.py`.
- 165 circuiti scritti a mano e giudicati anche con `-O0` (cartelle `a`-`q`): valori di partenza, indici in scrittura, fili senza guida, ritardi, latch riaperti, `initial` con `<=`.
- 430 circuiti a caso giudicati: `p_ring` 150, `init` 60, `zero` 60, `p_begin` 60, `gb` 60, `gk` 40. Fuori da F1 e F2 nessun "diverso" e nessun "senza avviso" (1 `zero` senza riferimento).
- Traduttore di prima (`c20d7f0d`) contro quello di oggi, solo traduzione, 498 circuiti di 20 generatori (`tools/dump.py`, `cmp.py`): nessuno passa da tradotto a fermato o al contrario. 6 netlist hanno un testo diverso con lo stesso numero di operazioni: rigiudicate, tutte uguali a Verilator. Gli avvisi spariti sono tutti dello stesso tipo ("starts on a part of a signal"); nei due circuiti che ho aperto stavano in moduli che il circuito non usa, quindi è giusto.
- **Le parti nuove tengono:** `looked`, `held`, `most`, `fitting`, `reopened` (9 forme nuove in `q/` e 150 `p_ring`: dove ci sono due risposte l'avviso c'è sempre).
- Tempi: 22 famiglie che `scale.py` non ha (`tools/sc.py`, `sc2.py`): nessuna lenta. Una si ferma (più di 32 registri che si fanno partire a vicenda).

**NON verificato.**
- I casi noti e le corse lunghe (girano altrove). Le correzioni proposte sono provate solo sui circuiti scritti qui, non sui casi noti.
- F1: lo standard al tempo zero lascia una corsa, e non ho un secondo simulatore. Per questo il rilievo è "avviso che manca", non "valore sbagliato".
- F2: dei 25 circuiti senza avviso ho i valori di Verilator da solo per 9 (gli altri fermati a tempo).
- La corsa vera su GitHub di `scale` non l'ho letta: F4 è il conto fatto con il codice di `scale.py` e `corri.sh`.
- Non ho letto riga per riga `moment.py`, `cxx.py`, `early.py`, `schedule.py`, che questo diff non tocca.
