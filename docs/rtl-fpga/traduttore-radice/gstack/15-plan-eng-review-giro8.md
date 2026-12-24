# Giro 8: `plan-eng-review` completo sul piano "radice" e sulla sua sonda (23/12/2026)

Oggetto (fisso): `docs/rtl-fpga/traduttore-radice/PIANO.md` e il codice che descrive, in `lab/rtl-fpga/traduttore-radice/`.
Skill: gstack `plan-eng-review`, tutte le sezioni, fatta a mano (i suoi programmi di aiuto non sono installati).
Dove la skill fa una domanda ho preso la sua raccomandazione: è segnata **"deciso da Claude, da rivedere"**.

## Esito: NON pulito

**5 critici, 3 alti, 4 medi, 4 bassi.** I critici sono 5 cause diverse di valore sbagliato **senza nessun messaggio**. Ognuna è
provata con file piccoli. (La skill ha solo due etichette, `[CRITICAL]` e `[INFORMATIONAL]`: il voto del progetto è quello del titolo.) Quattro ci sono anche nel convertitore di oggi. La quinta (C1 qui sotto,
cartella `E_doppio_deseq`) **la crea la strada nuova**: oggi quei moduli si fermano.

## Cosa ha verificato / cosa NON ha verificato

Verificato (MISURATO, con `u.sh` = `sonda/prova.py`: 2 semi × modi v2 e v0 × 200 tick, contro Verilator 5.054 sul file originale):

| Gruppo | File | Passano | Si fermano | Valore sbagliato | Altro |
| --- | --- | --- | --- | --- | --- |
| Scritti a mano per attaccare | 434 | 259 | 137 | **25** | 2 sbagliati ma scusati dal banco, 6 "diverso" solo per il nome, 5 senza riferimento |
| A caso, con 4 miei generatori (espressioni fino a 140 bit, memorie, istruzioni annidate, reset asincrono con variabile d'appoggio) | 300 | 269 | 29 | **2** | |
| Varianti per ridurre l'errore C1 al minimo | 61 | 36 | 0 | 25 | stessa causa, non contate come errori nuovi |
| File dei revisori dei giri 1-5 (`casi/revisori/`, uno ogni 4) | 162 | 95 | 65 | 0 | 1 programma morto, 1 oltre 150 s |

- Per ogni valore sbagliato: la causa nel codice, con file e riga, e quali file hanno la stessa causa.
- Con il convertitore di oggi ho rifatto almeno un file per ogni causa critica e tutti quelli di A1-A3, per separare gli errori nuovi da quelli vecchi.
- Conti del piano rifatti a mano e giusti: totali della prova piccola (433, 424, 8, 879, 1.651); righe delle corse 1-5 (4.000 l'una);
  602 casi attesi (430 + 170 + 2); 21 guasti; 38 ore; 3.000 / 0,34 = circa 8.800; regola del 3; 1,23 su 1.000 con due tentativi.
- Ho letto tutta la sonda, due generatori (`gen_structure.py`, `gen_constants.py`), `corri.py`, `github/` e i programmi principali di `raccolte/`; `attesi.tsv` solo in parte.

NON verificato:
- i chip interi e i file di ChiBench mai aperti: vietati, sono l'esame;
- quanto spesso le 5 cause escono nel codice vero: non lo so, lo misura la sezione 5.4 del piano;
- il codice di `llhd-deseq`: il sorgente non è su questa macchina. La causa di C1 è provata sul testo prima e dopo il passo, non leggendo il codice;
- gli altri 3 quarti dei file di `casi/revisori/`;
- gli altri quattro generatori riga per riga: ne ho solo contato le forme nei moduli che scrivono (M4);
- 40 miei file a caso con un errore di scrittura, buttati e riscritti: non sono nei conti;
- le corse su GitHub: ho riletto i numeri scritti nel piano, non i registri delle corse;
- il rapporto dell'altro revisore di questo giro: non l'ho aperto. La sezione 9 del piano l'ho letta solo dopo aver finito i rilievi.

I file sono in `/tmp/rev_g8_a/findings/`, una cartella per causa. Comando: `bash /tmp/cr/q1/u.sh FILE radice` (o `oggi`).

---

## Rilievi CRITICI: valore sbagliato in silenzio

### C1 (causa E). Ripetere `llhd-deseq` fa sparire scritture di registri. Codice normale, errore creato dalla strada nuova
[CRITICAL] (confidence: 10/10) `sonda/radice2.py:280` e `297-305`; regola R4 del piano, `PIANO.md:242`

Un blocco con reset asincrono, una variabile d'appoggio e due `if`. È il modo normale di scrivere una UART
(`E_doppio_deseq/ah2_uart_like.sv`, ridotto):

```verilog
always @(posedge clk or posedge rst)
  if (rst) begin sh <= 8'hFF; n <= 0; busy <= 0; end
  else begin
    last = (n == 4'd9);
    if (tick) sh <= {1'b1, sh[7:1]};
    if (start && !busy) begin sh <= d; busy <= 1; n <= 0; end
    if (tick && busy) begin n <= n + 1; if (last) busy <= 0; end
  end
```

```
ah2_uart_like radice | DIFFERENZA tick attivo 9: registro sh diverso: interprete 0xff, verilator 0xde
ah2_uart_like oggi   FERMATO: --clock clk: per CIRCT è un ingresso di dati, non di clock ...
```

`sh` non cambia **mai più**: alla fine la strada scrive `%22 = "seq.firreg"(%22, ...)`, un registro che riceve sé stesso.

Causa, passo per passo (file `in7.mlir`, `in7b.mlir`, `trace.py` nella cartella):
1. il primo `llhd-deseq` non riesce a trasformare il blocco, per via della variabile d'appoggio;
2. le riduzioni fra un giro e l'altro (`RIDUCI`, con `canonicalize`) trasformano un `if` in
   `%32 = "arith.select"(%arg3, true, %30)`, cioè "scrivi se `u`, oppure se si scriveva già";
3. il secondo `llhd-deseq` legge quella scelta come **falso** e toglie la scrittura: nel testo dopo, al posto di `%32`, c'è una costante `false`.

Prova che la causa è quella: nello stesso testo ho cambiato a mano solo quella riga in `"comb.or"(%arg3, %30)`, che vuol dire la stessa cosa.
Con il solo `circt-opt` il registro torna giusto (`%s1 = seq.firreg %7` invece di `%s1 = seq.firreg %s1`). `comb.mux` ha lo stesso problema di `arith.select`.

Stessa causa: `af4.sv` (il più piccolo), `ag8_integer.sv` (`k = a[2:0]; if (en) q[k] <= a[7]; if (clr) q <= 0;`), e due usciti
dai casi a caso: `s_1009.sv` e `ea_9.sv` (1 su 40 moduli normali con reset asincrono e variabile d'appoggio).
È *fermato → diverso*, che la sezione 5.2 vieta sempre.

Rimedio proposto: prima di ogni giro dopo il primo, `map-arith-to-comb` e `canonicalize` (sul testo di `af4` basta: provato). In più un
controllo che non dipende dal rimedio: se in un blocco ancora da trasformare resta una scelta (`arith.select` o `comb.mux`) da 1 bit che
decide una scrittura, ci si ferma.

### C2 (causa A). Confronto con `z`: `=== 1'bz` e `!== 1'bz`
[CRITICAL] (confidence: 10/10) `sonda/four_state.py:120`, `sonda/tabella.py:826`; contro `PIANO.md:263-265` ("le altre forme con `z` sono giuste e passano")

```
h14_eqz_tri       wire w = o ? a[0] : 1'bz; q <= (w === 1'bz) ? 7 : w;     noi 0x0, Verilator 0x7
h20_tri_child_out uscita a tre stati di un modulo figlio, (p === 4'bz)      noi 0x2, Verilator 0x1
q11_eqz_ff        bus <= oe ? a : 4'bz; if (bus === 4'bz) ...              noi 0x0, Verilator 0x1
h09_neq_z_if      if (v !== 1'bz) q <= a;                                   noi 0x9, Verilator 0x0
```

In `h14`, `h20` e `q11` Verilator dà anche il valore dello standard. In `h09` e simili Verilator tratta uno 0 come `z` e si allontana dallo
standard, ma il criterio del piano è l'uguaglianza con Verilator.
Causa: circt trasforma il confronto con una costante `z` in "mai uguale" (`MooreToCore.cpp:2068`, `lowerMaskedCaseCompare`), Verilator lo fa
con i segnali di abilitazione (`V3Tristate.cpp`, `visitCaseEq`). La sonda si ferma sui conti che mescolano X e variabili, ma `case_eq` e
`case_ne` non sono nell'elenco `MIXED`. Stesso errore oggi (`b01`, `b02`).
Stessa causa: `a15`, `b01`, `b02`, `e19`, `h08`, `h09`, `h14`, `h20`, `q11`, `q13`.
Rimedio: aggiungere `case_eq`, `case_ne` (e `casez`/`casex` con costante e variabile invertite, da provare) all'elenco e fermarsi; poi leggere il risultato
dall'albero di Verilator dopo il passo `tristate`.

### C3 (causa B). Funzione chiamata con argomenti costanti nel codice normale
[CRITICAL] (confidence: 10/10) `sonda/tabella.py:837`; circt `Expressions.cpp:1850`; contro `PIANO.md:201-204` ("tutta l'elaborazione")

```
e11_fn_const_flag  q <= a + first(8'h06);   (`found` mai azzerata)      noi 0x3c, Verilator 0x3e
f12_const_reset    if (rst) q <= first(8'h06);                           noi 0x1,  Verilator 0x3
h05_pkg_const_fn   q <= a + p::f(3);        (funzione di un package)     noi 0x4,  Verilator 0x5
```

Causa: circt calcola **ogni** chiamata con argomenti costanti mentre legge il testo, a quattro valori. Verilator la esegue a due valori,
partendo da 0. Se la X finisce in un confronto, il risultato non contiene cifre X e la riga 837 guarda solo quelle.
È la famiglia della 27ª forma, ma fuori dai parametri: `elaboration.py` confronta parametri e `generate`, non le espressioni. Dove anche
Verilator vuole una costante (parametri, larghezze, ripetizioni, `enum`: `f01`-`f03`, `f06`-`f10`) i due sono d'accordo.
Stesso errore oggi (`d01`, `h05`). Stessa causa: `d01`, `e11`, `e12`, `f04`, `f11`, `f12`, `f13`, `f14`, `f15`, `h05`.
Rimedio: una costante di circt che nasce da una chiamata si ricalcola dalla funzione di Verilator a due valori, oppure ci si ferma se la
funzione ha una variabile letta prima di essere scritta, una divisione, un indice fuori misura o un argomento con X.

### C4 (causa C). `case` con una cifra `x` in una voce, prima della voce 0
[CRITICAL] (confidence: 10/10) `sonda/case_items.py:35-37`; contro `PIANO.md:208-210`

```
c01_case_x_dup  case (a) 2'b0x: 2'b00: 2'b01: 2'b11: default:      noi 0x4, Verilator 0x5
n18_case_real_z case (a) 2'bx0: 2'd0: 2'd1: 2'd2: default:         noi 0x4, Verilator 0x5
```

`believed_complete` rifà il controllo sbagliato di circt, ma lo rifà male: mette le X come 1 (`x.replace("X", "1")`), mentre circt ordina
per valore grezzo, dove X vale 0 (`Statements.cpp:594-634`, `getRawValue().ult`). Quindi non riconosce il caso e non si ferma. Stesso errore oggi.
Rimedio: non imitare l'errore di circt. Se le voci costanti sono 2^larghezza e ce n'è una ripetuta o con X, si passa a `casez` o ci si ferma.

### C5 (causa D). `<=` e `=` sullo stesso registro dentro `initial`
[CRITICAL] (confidence: 10/10) `fase1/fnxir/converti.py:432-441`

`i02_initial_both`: `initial begin q <= 4'd5; q = 4'd2; end` → noi 0x2, Verilator (e lo standard) 0x5. Stesso errore oggi.
Causa: circt perde il `<=`. Il controllo Q5 lo sa, ma guarda solo i blocchi "con fronte". È raro nel codice vero; resta critico perché è silenzioso.
Rimedio: lo stesso controllo anche sui blocchi `initial`.

---

## Rilievi ALTI: moduli che oggi passano e con "radice" si fermano

La sezione 5.2 vieta *passa → fermato*, tranne casi elencati. Questi tre non sono elencati, quindi così il criterio fallisce.

### A1. Costanti con il nome completo: `p::K`, `$unit::K`, `u.K`
[CRITICAL] (confidence: 10/10) `sonda/tabella.py:516` (`Posti.inizio`)

`q <= a + p::K;` con `K` di 5 bit: oggi 0 differenze, con "radice" *"estensione da 5 bit con il segno alla riga 2 colonna 106: non trovata nell'albero
di Verilator"*. Verilator mette il punto sull'ultimo nome (`K`), circt sul primo (`p`); `inizio` non salta il `::`.
8 file su 8: `d30`, `e14`, `h01`, `h02`, `h03`, `j13`, `j14`, `j15`. I package sono normali nel SystemVerilog vero. Quanti dei chip di 5.3 ne
sono toccati non l'ho controllato: quei file erano vietati.

### A2. Indice valido solo nel ramo vivo di un `generate`
[CRITICAL] (confidence: 9/10) `sonda/tabella.py:967`

`j02_gen_last_if`: `for (i…) if (i == 3) r <= d; else r <= x[i + 1];`. È il modo normale di scrivere una catena. Oggi passa; "radice":
*"conto ricostruito diverso da quello di Verilator: con [] da' 0, Verilator 1"*. circt scrive l'accesso con indice solo per alcune copie, e il codice le abbina per numero
d'ordine (`g[i]`). Stesso messaggio in `i06` e `d31`, che oggi si fermano per altri motivi.

### A3. `interface` con `modport` passata a un figlio che la legge
[CRITICAL] (confidence: 10/10) `sonda/elaboration.py:198`

`i15_iface`, `o05_iface_in_only`, `o08_iface_param`: oggi 0 differenze; "radice": *"module cs, line 3: p declared 0 times by circt-verilog and 1 by
Verilator"*. La porta di tipo interfaccia conta come una variabile solo per Verilator.

---

## Rilievi MEDI

### M1. Il banco scusa un registro intero, non il singolo tick
[INFORMATIONAL] (confidence: 10/10) `sonda/prova.py:96` e `:99` (`bad -= loose`, `bad -= undefined`); contro `PIANO.md:278-281`

`g01_mask_excuse`: `q <= s ? 4'd2 ** {1'b1, x} : {39'd0, b === 1'bz};`. Il ramo `s = 1` ha un riferimento non definito, il ramo `s = 0` ha
l'errore C2. Esito: `0 differenze … RIFERIMENTO INDEFINITO: q`. `g02` è uguale con "instabile". È il difetto di `mask.sv` del giro 7, ma dentro **un** registro.
Rimedio: scusare solo i tick in cui il secondo riferimento cambia davvero (per "indefinito", solo i tick in cui gcc segnala).

### M2. Il banco dice "diverso" a moduli giusti
[INFORMATIONAL] (confidence: 9/10) banco (`bench_all.py`, `Mappa` in `fase1/banco/confronto.py`)

`logic [3:0][7:0] r; r[i] <= a;` → `DIFFERENZA copertura dei nomi sotto il 100% (H5): mancano in Verilator ['r (memoria …)']`. File `o12`, `p01`, `p06`,
`p07`, `p08`, `p09`. Oggi si fermano. Confrontando solo le uscite (`findings/prova_out.py`) i 5 file `p` danno 0 differenze: il valore è giusto,
manca l'abbinamento del nome. Per il piano "nome non trovato" vale *diverso*: un file così nel lotto di esame **brucia uno dei due lotti disponibili**.
Rimedio: ricomporre i registri impaccati diventati memoria, prima di aprire l'esame.

### M3. Forme comuni che si fermano e non sono scritte nella sezione 4
[INFORMATIONAL] (confidence: 9/10) `PIANO.md:297-312`

La prima è la più comune: una `function` senza `automatic` con un `case` completo di `default` (`o01`, `o02`, `o03`, `n12`), perché
`converti.py:648` non sa leggere il `case`. Le altre (si fermano oggi e con "radice"):
memoria scritta con indici costanti (`c35`, `g25`); memoria con una parola iniziale (`r05`); due `always` in due rami di `generate` (`e03`, `e04`);
`always @(i) case … default` che scrive un `reg` (`r08`); `if (rst || clr)` in un blocco asincrono (`b27`); reset sincronizzato o girato alla porta del figlio
(`l11`, `l12`, `b25`); lettura di fili e ingressi `struct` (`a31`, `d26`, `d27`, `g12`, `o09`, `o10`, `o11`); `task` in `always @*` (`c16`); `x ** y` con
segno (`i11`, `i12`); ingresso scollegato con `` `unconnected_drive `` (`r01`); valore iniziale letto da un altro registro (`b15`, `i26`).
Rimedio: scriverle nella sezione 4 e metterle nel conto ordinato di 5.3 e 5.4. Non cambiano il criterio.

### M4. "0 su 4.000" non copre le forme di questo giro, e 699 file dei revisori non li rifà nessuno
[INFORMATIONAL] (confidence: 10/10) `PIANO.md:368-382`, `411-412`; `casi/a-caso/*.py`

Ho rigenerato (senza convertirli) i 4.000 casi della corsa 6, semi 600000-603999, e ho contato le forme di questo giro:

| Forma | Casi su 4.000 |
| --- | --- |
| `package`, `interface`, `modport`, `::` (A1, A3) | 0 |
| variabile scritta con `=` in un blocco con reset asincrono (C1) | 0 (su 859 blocchi con reset asincrono) |
| `<=` in un `initial` (C5) | 0 |
| voce con `x` in un `case` dentro un blocco (C4) | 0 (3 sono `generate case`, che Verilator rifiuta) |
| funzione chiamata con sole costanti fuori dai parametri (C3) | 3 |
| `===` o `!==` con cifre `z` (C2) | 8, tutti del generatore di costanti |

Quindi uno 0 della corsa 6 non dice niente su questi errori. Il piano ha già la regola giusta ("ogni errore trovato a mano diventa prima un generatore e poi una
correzione", riga 402): va applicata a queste righe.
In più `casi/revisori/` ha 699 file Verilog e `attesi.tsv` non ne contiene nemmeno uno: il comando unico `rifai.py` non li rifà. Ne ho provati 162: 0 valori sbagliati.

## Rilievi BASSI

- **B1.** `PIANO.md:289` dice "nessun nome e nessuna posizione decide un valore", ma il passo 2 abbina per posizione nel testo (e per nome gli argomenti delle
  funzioni, riga 220). A1 e A2 nascono lì. Da riscrivere com'è davvero: "la posizione può solo fermare, mai scegliere un valore".
- **B2.** Un testo con un byte non UTF-8 (`casi/revisori/g1-gstack/i5/b.v`, `S = "è"` in Latin-1) fa morire la sonda con `UnicodeDecodeError`, senza messaggio:
  per il piano è un *guasto*, che conta come *diverso*. Nei commenti invece va bene (provato). Causa: `esegui` in `sonda/radice.py` legge l'uscita come UTF-8 stretto.
- **B3.** Una memoria da 262.144 parole in un modulo di 4 righe (`casi/revisori/g2-gstack/n/mem_18_31.v`) non finisce in 100 s: il banco rilegge tutto lo
  stato in Python dopo ogni fronte (`bench_generate.py:48`). Con 200 tick; la 5.3 A ne vuole 2.000 per 3 semi.
- **B4.** Il caso 600527 della corsa 6 (`P1 !== 16'b000x001xxx0z0010`) si ferma con un errore interno: *"use of value '%30' expects different type than prior uses: '!moore.i1' vs
  '!moore.l1'"*. La sonda scrive un testo che circt non sa rileggere quando piega un `!==` con X. È una fermata, ma il messaggio non dice al cliente né riga né motivo.

---

## Sezioni della skill

### Preparazione
- Contesto salvato e lezioni di sessioni passate: programmi non installati, niente da leggere. Ricerca sul web: vietata in questo incarico; solo sorgenti locali.
- Documento di progetto: è il `PIANO.md`. L'offerta di `/office-hours` è saltata: **deciso da Claude, da rivedere**.
- Storia (`git log`): 11 commit su piano e codice; gli ultimi chiudono ognuno le forme di un giro.

### Scope Challenge
**Cosa risolve già ogni pezzo.** Lettura: circt-verilog. Riferimento: Verilator. Traduzione finale: `converti.py`. Nuovo: la tabella dall'albero e i passi di circt a pezzi.
**Cambiamento minimo.** È già quello: una copia, niente nel convertitore vero.
**Complessità.** 5 file di codice nuovi (`tree_table.py`, `lowering.py`, `patch.py`, `names.py`, `compare.py`) più i programmi di elenchi e lotti: sotto gli 8 file, nessuna
domanda sulla struttura. Ambito **accettato com'è**.
**Completezza.** Mancano i rimedi C1-C5 e A1-A3 e i loro generatori.
**Distribuzione.** Niente da pubblicare: l'innesto è un passo dopo, con il sì di Mirco. Giusto.
**TODOS.md:** non esiste.

Righe di realtà (programma non installato, fatte a mano):
- REALITY: premise-table **finding**: "le altre forme con `z` sono giuste e passano" è falso (C2) `PIANO.md:263`
- REALITY: already-done **pass**: nessuna strada "radice" già nel ramo; `front/` non esiste ancora `PIANO.md:285`
- REALITY: surface-check **finding**: `llhd-deseq` ripetuto non è affidabile dopo `canonicalize` (C1) `radice2.py:297`
- REALITY: binding-decisions **pass**: uguaglianza stretta, niente maschera, raccolte: rispettate `PIANO.md:324`
- REALITY: numbers **pass** per i conti, **finding** per la stima (sotto) `PIANO.md:634`
- REALITY: deferred-asks **pass**: le forme che si fermano restano da far passare `PIANO.md:309`
- REALITY: pr-count **pass**: un solo innesto, dopo `PIANO.md:7`
- REALITY: contract-assumptions **pass**: versioni fissate e controllate `github/corri.sh`

**Stima.** Il piano mette 9 ore per "3 forme da 3 ore" e scrive che se sono di più "la stima cresce, e si dice subito". Le cause nuove sono già 5: con la stessa
regola 15 ore, cioè **circa 44 ore in tutto invece di 38** (STIMATO). Le 3 regressioni sono abbinamenti da correggere, dentro quelle ore.

### 1. Architettura
```
file .v ─► verilator -E -P ─► testo unico ─► circt --import-only ─► tabella ─► llhd ─► [deseq ─► RIDUCI] x N ─► converti ─► .fnx
                                   │                                  ▲                      ▲
                                   └► verilator --json (albero) ──────┘                      │
                                                                       C1: dal 2° giro deseq legge un testo che circt da solo non gli dà mai
```
- **Punto debole principale:** ogni passo di circt usato fuori dal suo ordine è un passo non provato da nessun altro. C1 è questo. La 16ª forma era già questo. Regola da aggiungere al
  piano: *dopo ogni giro di `llhd-deseq`, un registro che riceve sé stesso, o una scrittura diventata costante falsa, ferma il traduttore, tranne quando era già così prima.*
- **Due forme prima di una.** Forma scelta: circt corretto da una tabella. Seconda forma: B3, leggere l'albero di Verilator e basta. B3 toglie alla radice C2, C3, C4 e C5 (sono tutte "circt
  legge in un altro modo"), ma obbliga a tradurre noi gli `always`. Scelta: **si resta su "radice"**, perché le 5 cause hanno un rimedio locale e B3 costa 12-20 giorni
  (**deciso da Claude, da rivedere**). Segnale per cambiare, già nel piano: i lotti di esame che non scendono.
- **Segnali rossi.** *Elenco tenuto a mano in due posti*: sì, `MIXED` in `four_state.py` e i casi di `tabella.py` (C2 nasce lì); rimedio: ogni operazione `moore.*` non elencata con un operando X o Z ferma.
  *Conoscenza sparsa*: sì, le regole di posizione stanno in `Posti`, `elaboration.py` e `divisions.py` (A1, A3). Gli altri sei: niente di provato.
- Sicurezza: file di sconosciuti con tetti di tempo e memoria e permessi di sola lettura. Nessun rilievo.

Disposizione: C1, C2, C3, C5 e A1-A3 **accettati** (deciso da Claude, da rivedere).

### 2. Qualità del codice
- `believed_complete` (C4) copia un errore di un altro programma: ogni imitazione va provata contro il programma vero, su tutte le combinazioni piccole (2 bit, voci `0 1 x z`: si fa in un ciclo).
- La sonda ha righe da 200-300 caratteri con più condizioni insieme (`tabella.py:837`, `840`). Il piano la riscrive già: giusto, e C3 mostra perché.
- Codice da condividere: niente di nuovo; il banco è già una copia dichiarata.

Disposizione: C4 e B1 **accettati**; B2 **accettato** (una riga).

### 3. Test
Programma di prova del progetto: nessuno standard; si usano `casi/rifai.py`, `corri.py`, `elenco.py`.
```
STRADA DEL CODICE                                              PROVE DI OGGI
[+] testo unico e riscritture
  ├── `line, \r, macro, attributi                              [★★★] casi/forme, aperte
  └── byte non UTF-8 in un testo                               [GAP] B2
[+] tabella dall'albero
  ├── indici, estensioni, potenza                              [★★★] casi/indice, giro6, genera1-3
  ├── nome completo p::K                                       [GAP] A1
  ├── indice nel ramo morto di un generate                     [GAP] A2
  ├── costanti con X                                           [★★ ] gen_constants
  ├── confronto con z                                          [GAP] C2
  ├── funzione con argomenti costanti                          [GAP] C3
  └── case creduto completo, voci con x                        [GAP] C4
[+] elaborazione
  ├── parametri, larghezze, generate                           [★★★] giro7, gen_parameters
  └── porta di tipo interface letta dal figlio                 [GAP] A3
[+] passi di circt
  ├── un giro di deseq                                         [★★★]
  ├── due o più giri con variabile d'appoggio                  [GAP] C1
  └── initial con <= e =                                       [GAP] C5
[+] banco
  ├── tutti i registri a ogni fronte                           [★★★]
  ├── scusa per tick                                           [GAP] M1
  └── registro impaccato diventato memoria                     [GAP] M2

COPERTURA: 6/17 strade  |  BUCHI: 11
```
Prove da aggiungere (ogni riga è un gruppo di `attesi.tsv` **e** un pezzo di generatore):

| Prova | Valore |
| --- | --- |
| Blocco con reset asincrono, 1-2 variabili con `=`, 2-4 registri, `if` in fila e annidati | protects=scritture dei registri dopo più giri di deseq; fails_when=una scrittura diventa falsa; why_new=nessun generatore scrive la variabile d'appoggio; seam=none; no_claim=altri passi di circt |
| `===`, `!==`, `==` con `z` su filo, registro, uscita di figlio | protects=confronto con z; fails_when=circt lo piega a falso; why_new=8 casi su 4.000, nessuno su un filo a tre stati; seam=none; no_claim=bus veri a più sorgenti |
| Funzione con argomenti costanti in istruzione, reset, valore iniziale, package | protects=valore a due stati; fails_when=il conto lo fa circt; why_new=3 casi su 4.000; seam=none; no_claim=codice C |
| `case` da 1-3 bit con tutte le voci fra `0 1 x z`, ripetute, in ogni ordine | protects=ramo default; fails_when=circt lo crede completo; why_new=attesi ha solo ripetizioni senza x; seam=none; no_claim=selettori larghi |
| `initial` con `<=` e `=` mescolati | protects=valore iniziale; fails_when=si perde il <=; why_new=Q5 guarda solo i fronti; seam=none; no_claim=initial con memorie |
| package, `$unit`, nome gerarchico, interface con modport, generate con ramo morto | protects=moduli che oggi passano; fails_when=si fermano; why_new=nessun generatore li scrive; seam=none; no_claim=interface con variabili dentro |
| `casi/revisori/` (699 file) dentro `attesi.tsv` | protects=forme già viste; fails_when=una correzione le riapre; why_new=oggi nessuno li rifà; seam=none; no_claim=niente oltre i file |

**Regressioni (obbligatorie):** A1, A2, A3. Comportamento da conservare: i 14 file di `R1`, `R2`, `R3` tranne `i06` e `d31` danno "0 differenze" come oggi.
Prove da ritirare: nessuna. Prove con modelli di linguaggio: non servono.
File del piano di prova in `$GSTACK_STATE_ROOT`: **non salvato** (programmi assenti e scrittura non permessa); il contenuto è la tabella qui sopra.

Metodo: è giusto. I lotti chiusi, la prima corsa che conta e l'uguaglianza stretta sono la parte migliore del piano. Mancano però prima dell'esame M1 e M2,
perché sbagliano nei due versi: uno nasconde errori, l'altro ne inventa.

### 4. Prestazioni
- B3: rilettura di tutto lo stato a ogni fronte, 262.144 parole × 200 tick × 4 corse, oltre 100 s. Rimedio: leggere una memoria intera solo alla fine e, a ogni fronte, solo le parole scritte.
- La strada nuova fa almeno 2 giri di `llhd-deseq` e 7 passaggi di `circt-opt`: su moduli piccoli non pesa (il tempo è compilare Verilator). Sui 22 chip non l'ho misurato.

### Voce esterna
**Saltata.** Questo incarico vieta altri agenti; il secondo revisore del giro lavora a parte (`gstack/16`). Il suo rapporto non l'ho aperto.

### Registro delle decisioni
| N. | Scelta | Presa | Stato |
| --- | --- | --- | --- |
| R1 | C1: rimedio e controllo, o solo fermata | tutti e due | deciso da Claude, da rivedere |
| R2 | C2: fermarsi subito, poi far passare | fermarsi prima, il resto è "forma in più" | deciso da Claude, da rivedere |
| R3 | C3: ricalcolare a due valori o fermarsi | fermarsi se la funzione può vedere una X, se no va bene com'è | deciso da Claude, da rivedere |
| R4 | C4, C5 | correggere | deciso da Claude, da rivedere |
| R5 | A1-A3: correggere o aggiungere alle eccezioni di 5.2 | correggere | deciso da Claude, da rivedere |
| R6 | Aprire l'esame prima di M1 e M2 | no | deciso da Claude, da rivedere |

Approvazione: nessuna di queste è un sì di Mirco. Fermarsi invece di passare lascia la forma "da far passare", come vuole la sezione 5.2.

### NON in questo lavoro
- Far passare le forme di M3: il piano le mette dopo, nel conto ordinato.
- B3 (un lettore solo): resta il piano B.
- Innesto nel convertitore vero: serve il sì di Mirco.

### Cosa esiste già
Il controllo Q5 (basta allargarlo a `initial`), `MIXED` (basta aggiungere due operazioni), `rifai.py` (basta aggiungere righe), `map-arith-to-comb` di circt (già usato nel passo finale P3).

### Modi di guastarsi
| Strada | Guasto realistico | Prova? | Gestito? | Si vede? |
| --- | --- | --- | --- | --- |
| deseq ripetuto | una UART non carica più il registro di uscita | no | no | **no: buco critico** (C1) |
| confronto con z | un bus a tre stati risulta sempre occupato | no | no | **no: buco critico** (C2) |
| funzione costante | valore di reset sbagliato | no | no | **no: buco critico** (C3) |
| case con x | si perde il `default` | no | no | **no: buco critico** (C4) |
| initial misto | valore iniziale sbagliato | no | no | **no: buco critico** (C5) |
| nome completo, generate, interface | il modulo si ferma | no | sì | sì, con messaggio |
| scusa del banco | errore vero contato come "indefinito" | no | no | solo in una nota |

### Lavoro in parallelo
| Passo | Moduli | Dipende da |
| --- | --- | --- |
| rimedi C1 | passi di circt | — |
| rimedi C2, C3, C4, A1, A2, A3 | tabella, elaborazione | — |
| C5 | controlli del convertitore (copia) | — |
| M1, M2, B3 | banco | — |
| generatori e `attesi.tsv` | casi | — |
| corsa intera | tutto | i precedenti |

Corsia A: C1. Corsia B: tabella, in fila. Corsia C: banco. Corsia D: generatori. Poi una corsa sola. Nessun file in comune fra le corsie, tranne `attesi.tsv` (una mano sola).

## Implementation Tasks
- [ ] **T1 (P1)** — passi di circt — togliere le scelte da 1 bit prima di ogni giro di `llhd-deseq`, e fermarsi se ne resta una. Da: C1. File: `radice2.py` (poi `lowering.py`). Verifica: i 5 file di `E_doppio_deseq/`.
- [ ] **T2 (P1)** — tabella — fermarsi su `case_eq`/`case_ne` con x o z e una variabile. Da: C2. Verifica: 10 file di `A_uguale_z/`.
- [ ] **T3 (P1)** — tabella — chiamate con argomenti costanti. Da: C3. Verifica: 10 file di `B_funzione_costante/`.
- [ ] **T4 (P1)** — `case_items.py` — non imitare l'ordine di circt. Da: C4. Verifica: `C_case_x/` e tutte le combinazioni a 2 bit.
- [ ] **T5 (P1)** — controllo Q5 anche in `initial`. Da: C5. Verifica: `D_initial/`.
- [ ] **T6 (P1)** — abbinamenti: `::` e nomi gerarchici, copie morte dei `generate`, porte `interface`. Da: A1-A3. Verifica: `R1`, `R2`, `R3`.
- [ ] **T7 (P1)** — generatori per le 6 righe di M4, poi 4.000 semi nuovi. Verifica: `corri.py radice 4000`.
- [ ] **T8 (P1, prima dell'esame)** — banco: scusa per tick, registri impaccati ricomposti. Da: M1, M2.
- [ ] **T9 (P2)** — `casi/revisori/` in `attesi.tsv`; sezione 4 aggiornata; B1, B2, B3, B4.

Elenco JSONL: non salvato (scrittura non permessa).

### Decisioni non risolte
Nessuna aperta qui; le 6 del registro vanno riviste.

### Riassunto finale
- Scope Challenge: ambito accettato com'è
- Righe di realtà: 8 scritte a mano, 3 con rilievo, 1 premessa falsa
- Architettura: 7 rilievi; Qualità: 3; Test: diagramma fatto, 11 buchi; Prestazioni: 1
- NON in questo lavoro, cosa esiste già: scritti; TODOS.md: nessuno
- Modi di guastarsi: 5 buchi critici
- Voce esterna: saltata, incarico separato
- Parallelo: 4 corsie, poi 1 corsa

Rilievi con poca fiducia tolti dal testo: nessuno.
Registro della revisione e lezioni di gstack: programmi assenti, non salvati. Prossimo passo secondo la skill: correggere e rifare `plan-eng-review` con un revisore nuovo.

## Zone provate e trovate solide (0 valori sbagliati)
Conti fino a 140 bit con e senza segno, `INT_MIN / -1`, resti negativi; memorie con profondità dispari, `[N:0]` e `[0:N]`, scrittura a byte; istruzioni annidate e scritture a pezzi (tranne C1);
`casez` e `casex`; `unique` e `priority`; `generate` e moduli ricorsivi; `defparam`, `bind`, parametri testo e con la virgola; macro, tab, parole chiave del 2001; due clock (FIFO asincrona,
sincronizzatore, memoria a due porte); FIFO, CRC, ALU, macchine a stati, contatori Gray, LFSR.

## GSTACK REVIEW REPORT
| Revisione | Esito | Critici | Alti | Medi | Bassi |
| --- | --- | --- | --- | --- | --- |
| `plan-eng-review`, giro 8 | **NON pulito** | 5 | 3 | 4 | 4 |

VERDETTO: il metodo del piano regge, ma il codice vero non si comincia prima di aver corretto C1-C5 e A1-A3 e di aver fatto rileggere le correzioni.
