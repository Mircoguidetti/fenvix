> **Quarantatreesima lettura del giro 12 (30/12/2026): NON pulita.** Rapporto salvato così come l'ha scritto il lettore, sul codice `beb79f9c`. I rilievi sono corretti dopo questa lettura (`CONSEGNA.md`, cause 339-342).

NON PULITO — CRITICO 0, ALTO 1, MEDIO 1, BASSO 2, AVVISO 1

# Lettura 43, lettore A (skill `review` di gstack, giro completo): diff `2ae6b1f7..HEAD` (beb79f9c), poi tutto il traduttore

Nessun valore nostro diverso da Verilator, nessuno sbaglio messo apposta che il giudice abbia scusato. L'ALTO è solo di tempo.

| N. | Voto | Che cosa | Circuito | Dove | Nato con questo diff? |
| --- | --- | --- | --- | --- | --- |
| A1 | ALTO (tempo) | griglia in vettori impacchettati, stato prossimo in `always_comb`, dove ogni cella rilegge i suoi campi sotto la sua condizione: il tempo cresce più del numero delle celle; 128x128 prende minuti | `a1_pe_grid_*.sv`, `ow*.sv` | `execute.py`, `Values.own` (248-252), chiamata da `read_part` (731) | la riga che costa sì; prima era peggio |
| M1 | MEDIO (fermata falsa) | griglia da 40x40 in su in `always_comb` che chiama una funzione sotto tre condizioni: fermata con "a calculation too deep", ma ogni cella è un conto solo | `a1_next_state_function.sv`, `a1_min.sv` (m5) | `netlist.py`, `keeps` (1381) chiamata da `find_latches` (1289) | no |
| B1 | BASSO | avviso falso "an index with more bits than it needs" su `{n[i].v, n[i].tag} = ...` dopo un `continue` | `b1_false_note.sv` (c6) | `execute.py`, `wraps` | no |
| B2 | BASSO | un `break` in un ciclo su un vettore di 4.096 bit: `MemoryError` oltre 2,7 GB | `br4096.sv` (br) | `execute.py`, `leave` | no |
| V1 | AVVISO | il segno di una costante a due dimensioni si perde in `40'(C)` quando un suo elemento è letto da un `localparam`, senza avviso | `v1_constant_sign.sv` (k1) | `standard.py`, `unsigned_` (1923) | l'avviso nuovo (causa 336) non copre le costanti |

Circuiti in `/tmp/rev_g43_a/findings/`, strumenti in `/tmp/rev_g43_a/tools/`. Prima di ogni comando: `. /tmp/rev_g43_a/env.sh`.

## A1. ALTO: la griglia impacchettata che rilegge sé stessa cresce ancora con il quadrato
```
pe_t [63:0][63:0] q, n;   // v, h, u, s: 49 bit
always_comb begin n = q; for (int i...) for (int j...) if (ld) n[i][j].u = ...; else if (en[i]) begin
  n[i][j].v = ...; n[i][j].h = ...; if (n[i][j].v) n[i][j].s = ... + n[i][j].h * n[i][j].u; if (n[i][j].s[31] && clr[j]) n[i][j].s = '0; end end
```
Comando: `python3 tools/tm.py findings/a1_pe_grid_64.sv:pg` (traduzione e avvisi, senza giudice; tetto 3 GB). Secondi di processore, con altri lettori sulla macchina.

| Circuito | Lato | Traduzione + avvisi | Memoria | Con il codice di prima |
| --- | --- | --- | --- | --- |
| `a1_pe_grid` (cella con v, h, u, s) | 32 | 3,4 + 2,5 s | 113 MB | 3,1 + 2,3 s, 292 MB |
| | 64 | 23,0 + 0,1 s | 156 MB | 24,7 + 0,2 s, 1.780 MB |
| | **128** | **349,7 + 0,5 s** (quasi 6 minuti) | 557 MB | non provato |
| `ow*.sv:oa` (un numero per cella) | 32 | 0,8 + 0,5 s | 42 MB | non provato |
| | 64 | 5,6 + 4,4 s | 78 MB | 11,0 + 9,2 s, 1.966 MB |
| | 90 | 19,1 + 17,0 s | 146 MB | non provato |
| | **128** | **56,1 + 49,2 s** | 245 MB | non provato |

Le celle diventano 4 volte tante a ogni raddoppio del lato; il tempo diventa da 7 a 15 volte tanto. `CONSEGNA.md`, causa 333, dice 58 secondi per una griglia 128x128.

- **Perché, contato:** `own` guarda tutti i pezzi che aspettano ogni volta che non sa già la risposta. La risposta resta scritta (`sure`) solo nel ramo dell'`if` che ha letto; l'altro ramo non l'ha, quindi quando i due si uniscono si perde (`joined` la tiene solo se c'è in tutti e due). La cella dopo ricomincia da capo. `python3 tools/fix.py findings/ow32.sv:oa` → 1.024 chiamate, 524.800 pezzi guardati; `ow64` → 4.096 chiamate, 8.390.656 pezzi: è n²/2 giusto.
- **Che è quello:** `tools/fixown.py` ricorda per ogni lista (che non cambia mai) se c'è qualcosa del valore vecchio. `a1_pe_grid_64`: da 22,5 a 12,0 s, stesso numero di operazioni (74.134). Toglie metà del tempo; da dove viene il resto non l'ho cercato. La correzione è solo una prova: non l'ho provata sui casi noti.
- **I documenti:** il piano, sezione 3, dice che tempo e memoria "crescono con il numero dei pezzi ... anche se il processo li rilegge", e che resta lento solo chi legge il vettore intero o un posto che cambia. Per questa forma non è vero.
- **Che cosa è migliorato:** con il codice di prima `ow64` prendeva 11,0 + 9,2 s e 1.966 MB; adesso 5,6 + 4,4 s e 78 MB. La memoria è a posto.
- **Perché ALTO:** minuti su codice comune, come la griglia 128x128 della quarantesima lettura. A 64x64 sono 23 secondi: il voto dipende dal lato 128.
- **Per la prova di `scale.py`:** la famiglia "each cell reads again" ha condizioni uguali per tutte le celle e non lo vede. Serve una condizione per riga e per colonna.

## M1. MEDIO: fermata falsa su una griglia che chiama una funzione
```
always_comb for (int i...) for (int j...) begin ns[i][j] = s[i][j]; if (clr) ns[i][j] = 0;
  else if (en) begin if (ld) ns[i][j] = i==0 ? 0 : s[i-1][j]; else ns[i][j] = fx::mac(s[i][j], h[i][j], v[i][j]); end end
```
- `python3 -I check.py findings/ns48.sv nu -` → `FERMATO: a calculation too deep for this translator: thousands of steps, each one made from the one before`.
- Lato 32 passa (2,7 s); lato 40, 48 e 64 si fermano, con array normali. Con vettori impacchettati provati 48 e 64: si fermano. Il messaggio non è vero: ogni cella dipende solo dai registri.
- La stessa griglia 64x64 con il conto scritto per esteso al posto della funzione (`a1_next_state_no_function.sv`) passa in 6,6 s. Quella con un solo processo con clock (`a1_grid_function.sv`, `gu`) passa anche a 64.
- Vale anche per un vettore di 4.096 numeri: `a1_min.sv:m5`, un relu con una variabile locale e un `if` per elemento.
- **Causa, vista girare** (`tools/keepsfix.py`): si rompe mentre guarda la variabile `__Vfunc_mac__y_2`, cioè l'argomento della funzione. Verilator ne fa una variabile sola per tutte le chiamate; sulle strade che non chiamano tiene il valore del giro prima, e dopo 1.600 giri c'è una catena di 3.200 scelte. `keeps` la percorre chiamando sé stessa e Python si ferma dopo circa 3.300 passi (Python 3.13.18; alzare `setrecursionlimit` a 100.000 non cambia niente, provato).
- **Come correggere:** `keeps` con una lista sua al posto delle chiamate, come fa già `touches`; oppure non cercare un latch nelle variabili di una funzione che ogni chiamata scrive prima di leggerle.
- **Perché MEDIO:** è una fermata con un messaggio. La sezione 3 parla di "migliaia di passi uno dentro l'altro", ma chi ha questa griglia non può capire che parla di lui. Succede anche con il codice di prima (provato su `agp.sv` e `agu.sv`).

## B1. BASSO: avviso falso
- `for (int i=0;i<4;i++) begin n[i]=q[i]; if (a[i]) continue; {n[i].v, n[i].tag} = {b[i], q[i].tag}; end`: avviso "an index with more bits than it needs: a write past the end ...", ma `i` va da 0 a 3. `check.py findings/b1_false_note.sv c6 -`: 0 differenze, dimostrato. Senza il `continue` (b1), o con un `if`/`else` (c5), non esce. Il codice di prima fa lo stesso.

## B2. BASSO: un `break` su un vettore grande
- `v = '0; for (int i=0;i<4096;i++) begin if (e[i]) break; v[i] = d[i]; end`. 1.024 bit: 3,7 s; 2.048: 18 s; 4.096: `MemoryError` dopo 278 s con il tetto di 3 GB (prima: dopo 138 s). Con `continue` al posto di `break`: 2,4 s e 85 MB.
- Lo stesso `break` in una tabella impacchettata di struct (`ac3.sv`, 1.024 elementi): 31,5 s e 940 MB; con il codice di prima 13,1 s e 139 MB. A 256 elementi: 1,9 s.
- Penso che sia perché ogni elemento è un'uscita dal ciclo e unirle costa il quadrato, ma non l'ho misurato con un profilo. Voto basso perché un'uscita per ogni bit a quella misura è rara. Il piano non la mette fra le cose lente.

## V1. AVVISO: il segno di una costante
- `localparam logic signed [3:0][3:0] C = 16'hf123; localparam [3:0] D = C[1]; assign y = 40'(C) + 40'(D);`
- Per lo standard `C` ha il segno, quindi `40'(C)` è `fffffff123` e `y` è `fffffff125`. Noi e tutti i Verilator diamo `f125`, senza avviso. Senza `D` (k2) il valore è `fffffff123`: basta leggere un elemento per cambiarlo. Icarus non legge questa forma: il valore giusto viene dallo standard e da k2.
- Sulle variabili l'avviso nuovo c'è: 12 forme su 12 dove Icarus dà un altro valore.
- **Come correggere:** `unsigned_` guarda solo ciò che nell'albero è ancora una variabile; la costante lì è già un numero. Il tipo si può prendere dall'albero del passo `cells`.

## La skill: passi e lettori
- Passi fatti: cerca del diff, controllo delle prove allentate (`gstack-gate-diff`), lettura del diff e di chi lo chiama, passo 4 (il solo specialista che la skill ha, `cross-cutting`, fatto da me senza altri agenti; `second-look.md` letto, non si applica: nessuna pull request, e una modifica che si annulla), sezione 4.8 (seconda opinione).
- Peggior danno che non si annulla: nessuno, è un programma che legge e scrive file suoi.
- Seconda opinione: non lanciata (il compito vieta altri agenti e Codex non è installato, secondo `CLAUDE.md`). Copertura che manca.
- Passo 5 (correggere): saltato, si riferisce soltanto. Passo 5.8 e telemetria: saltati, scrivono fuori dalla cartella.
- Gate edits: none. In `known.tsv` 21 esiti cambiati (20 fermate che ora passano, `u_mem`): ne ho rigiudicati 8, tutti come scritto.
- Il controllo automatico dei CRITICAL della skill non è stato lanciato: per la skill un tempo troppo lungo non ha un comando suo; le prove sono qui sopra.

## Cosa ho verificato
**Le parti nuove del diff**
- `Values` e `Row`: letti tutti. `test_values.py` 60 secondi con due semi nuovi, 413.761 scritture: tutto giusto. 840 circuiti a caso di 48 generatori (774 tradotti, gli altri fermati, o che Verilator non accetta) con `FRONT_WIDE=4` e senza: stessi valori su 150 tick e stessi avvisi. Gli stessi con il codice di prima: nessun valore diverso, 6 avvisi in più, tutti sul segno (causa 336).
- 9 generatori con `FRONT_WIDE=4` contro tutti i Verilator (162 circuiti): uguali, tranne una fermata per un latch vero e 2 che Verilator non accetta.
- `Runner.joined` e `grown`: letti; circa 20 circuiti a mano con campi, `if` annidati, `continue`, indirizzi che cambiano: uguali e dimostrati.
- `turns`: 156 circuiti a caso (`tools/ha.py`, copie di un processo che scrivono la stessa memoria): 87 uguali, 20 con due risposte e l'avviso, 49 fermati (ne ho guardati 6: processi che scrivono gli stessi posti e si mescolano, regola R2). 19 a mano: 18 uguali, 1 con due risposte e l'avviso. Nessun ordine sbagliato. Le memorie a più porte con byte enable, anche con interfacce, reset e due clock, passano.
- `steady` con `|`: 4 circuiti, e dove i processi si incontrano davvero l'avviso c'è. `test_bounds.py` 400 grafi: 0 sbagliati.
- `given_there`: 5 forme (funzione in un'altra funzione, in un `package`, nel parametro di un'istanza, in un `enum`, in un `generate`): l'avviso c'è sempre. `standard_check.py cast` ed `early`, 400 circuiti: nessuno manca.
- `unfolded` e `passing`: 7 circuiti; i 5 di `unfolded` confrontati con il codice di prima: avvisi uguali.

**Tutto il traduttore**
- Circa 45 pezzi di chip scritti a mano (MAC con saturazione, prodotto fp32, compattatore, arbitro, crossbar, clock spento, due banchi, FIFO con due clock, divisore, scan, scelta fra due clock): nessun valore diverso da Verilator; dove Icarus li legge, uguali anche lì. Su uno (`x9`) Icarus dava un altro valore: rifatto a mano, il nostro è giusto (0 sbagli su 195).
- Tempi di circa 40 circuiti grandi: solo A1, M1 e B2 sono fuori posto.
- Il giudice: `misread.py` su 9 circuiti, 25 sbagli che cambiano le uscite, tutti visti. `unseen.py` su 2, 27 visti su 27.
- Documenti: righe dei file, 4.700 righe di prove e numero dei casi noti: giusti.

## Cosa NON ho verificato
- Il giudizio intero delle griglie grandi (solo traduzione e avvisi; `pg` 8x8 giudicata: uguale e dimostrata).
- Le parti di `proof.py` e `solver.py` non toccate da questo diff: usate, non rilette riga per riga.
- I numeri di `CONSEGNA.md` sulle prove fatte prima della lettura; le corse su GitHub; ChiBench.
- I clock solo in parte: 56 circuiti di `ya_ck`, `m_cdc`, `idle` e `given` (52 uguali, 1 con due risposte e l'avviso, 3 fermati) e 4 a mano.
