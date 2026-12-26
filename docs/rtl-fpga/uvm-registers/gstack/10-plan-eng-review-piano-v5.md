## Cosa ha verificato / cosa NON ha verificato
- **Verificato:** `PIANO.md` versione 5 (md5 `dcf3e711`), il paragrafo 1 e il testo dell'incarico, i rapporti 07 e 08, il codice (md5: `genera.py` `fe42199d`, `deposit_check.py` `8e226a51`, `list_binds.py` `dcb2e36a`, `guscio_comune.cpp` `0ebc276a`; uguali a fine lavoro) e gli script di prova.
- **Eseguito, Verilator 5.054, 1 FPGA:** quattro gusci piccoli fatti con `genera.py --backdoor`, tre girati con lo stesso banco su chip e guscio (sul chip con le funzioni vere di UVM 2020.3.2); quattordici chip dati al solo convertitore; `list_binds.py --wrapper` su due banchi; P0 e P1 sul guscio di `dev` già pronto; un guasto della lista rifatto a mano; tutti i 35 testi dei guasti cercati nel codice (ci sono, una volta sola).
- **Solo letto, corse fatte da altri sulla stessa macchina:** messaggi 52 su 52, `bind` 0 sbagliati, regole 0 sbagliate, `dev` a caso uguale, Rocket a caso uguale (634 registri, 944 scritture), modello dei registri uguale con UVM 2017 e 2020.
- **NON verificato:** la lista intera dei guasti con la versione di adesso (l'ultima corsa intera che ho trovato è più vecchia dello script e aveva 4 guasti non visti), le prove U5b intere (l'ultimo registro che ho trovato: 19 su 20 su una parte), `rifai_g12.sh`, PicoRV32 a caso. Nessuna ricerca in rete.
- Skill `plan-eng-review` seguita a mano, senza preambolo, telemetria e domande; nessun altro agente. Scelte prese con la raccomandazione: **deciso da Claude, da rivedere**.

## Rilievi

### 1. ALTO, architettura (fiducia 10/10): la regola (c) vale per le memorie e non per gli array; lì il valore è sbagliato e nessuno lo dice
- **Dove:** `PIANO.md` §1.3 (c) parla solo di "un indice può uscire dalla memoria (H6)". Il convertitore ha un secondo avviso, **H6-ter** (`converti.py`, righe 2073-2079): "array di N elementi letto con un indice [...] che può uscire: fuori misura qui vale un elemento scelto da CIRCT o dal convertitore, [...] può differire da Verilator (H6-ter)". `deposit_check.py`, `indexes()`, riga 185, cerca solo `memoria (.+?): .*\(H6\)`: l'altro testo si salta senza dire niente.
- **Prova (`pk.v`):** tabella di 3 valori `wire [2:0][7:0] t = {8'h33, 8'h22, 8'h11}`, `ix` conta 0, 1, 2, e `if (key == 32'hC0DE1234) q <= t[ix];`. `genera.py --backdoor --accetta-rapporto` scrive: "0 registers that cannot be written; only to read: none; with a warning at the first write, an index can go out of its memory: **0**". Il banco scrive `ix = 3` lontano dal fronte e dà la chiave:

| Tempo | Chip | Guscio | Messaggi |
| --- | --- | --- | --- |
| 100 | scrittura, `ok=1` | scrittura, `ok=1` | 0 |
| 110 | `q=00` | **`q=11`** | 0 |
| 130 | `q=00` | **`q=11`** | 0 |

- È la stessa situazione del rilievo 07-1 (stesso danno, stesso voto): chiuso per le memorie, aperto per gli array. La prova 2 dell'incarico chiede "il valore giusto o un messaggio".
- **Contro il rilievo:** serve `--accetta-rapporto`, e il resoconto riporta l'avviso. Ma chi scrive il banco non vede niente, e il conto dice 0. PicoRV32 e Rocket piccolo non hanno questo avviso (letto il rapporto del Rocket: uno solo, sulla memoria `rf`).
- **Correzione:** l'avviso H6-ter non dice quale array: il convertitore dovrebbe dare il nodo dell'indice, oppure, senza toccarlo, con un H6-ter nel rapporto l'avviso va su ogni registro. In più `indexes()` deve fermarsi su ogni avviso che non conosce, non solo su quelli con `(H6)`. `pk.v` va nelle prove delle regole, con un guasto suo.

### 2. MEDIO, prove (fiducia 10/10): la prova di chiusura 7 non guarda il codice nuovo, e sul guscio nuovo P1 si ferma
- **Dove:** `PIANO.md` §7, "P0 e P1". L'unico script che li lancia è `g4/prova_g4.sh`, che fa il guscio **senza** `--backdoor` (righe 50-51): passerebbe senza vedere niente di nuovo. `rifai_uvm.sh` non ha una parte per P0 e P1.
- **Prova, sul guscio di `dev` fatto con `--backdoor`:**
```
prova_slang.py dev guscio_dev.sv   -> dev: errors 0, unknown system functions 0 -> ok
prova_simboli.sh p1 dev1           -> f_guscio_dev: STOP, names that are not in the standard: fnxg_dev_moment fnxg_dev_refresh fnxg_dev_stop
                                      exit 1
```
- I tre nomi sono funzioni `export "DPI-C"` del guscio, quindi lo standard le ammette: è da aggiornare la prova, non il codice. Lo script non compila nemmeno `uvm_hdl_fnx.cpp`: l'ho fatto a mano con il solo `svdpi.h`, e va; da fuori chiede solo `fnxg_*`, `m__uvm_report_dpi` (la esporta UVM) e la libreria C.
- **Correzione:** una parte `p0p1` in `rifai_uvm.sh`, sui gusci con `--backdoor` e con `uvm_hdl_fnx.cpp`; P1 ammette i nomi che il guscio dichiara `export "DPI-C"`, letti dal `.sv`, e nessun altro. Scrivere nel piano che `uvm_dpi_fnx.cpp` include un file di UVM che usa VPI per la riga di comando (oggi è solo nel commento).

### 3. MEDIO, architettura (fiducia 10/10): con due memorie l'avviso nomina solo la prima; sulla seconda il valore sbagliato non ha un messaggio suo
- **Dove:** `PIANO.md` §1.3 (c): "la prima scrittura di uno di quei registri dà un avviso con il nome della memoria". `guscio_comune.cpp`: `if (d.note && !g->noted)`, uno per tutto il chip.
- **Prova (`w2.v`):** due memorie `m` e `n` di 4 parole, scritte dietro una chiave con gli indici `wp` e `np` a 4 bit. Il banco scrive `wp = 1` (**dentro** la memoria, tutto giusto), poi `np = 5` e la chiave:

| Che cosa | Chip | Guscio |
| --- | --- | --- |
| `wp = 1` | niente | avviso: "the index of the memory **m** [...] Said once, also for the other registers" |
| `np = 5` | niente | **niente** |
| memoria `n` dopo il fronte | `n[1]=65`, `n[0]=00` | **`n[0]=65`, `n[1]=00`** |

- Per questo MEDIO e non ALTO: un avviso c'è stato, e dice che vale anche per gli altri registri. Ma è uscito su una scrittura giusta e con il nome di un'altra memoria.
- **Correzione:** un avviso per ogni memoria (non per ogni registro: nel Rocket sono 599). Una riga in più in `prova_errors.py`.

### 4. BASSO, prove (fiducia 10/10): senza `SRC` il Rocket si salta e l'esito è buono
- **Prova:** `rifai_uvm.sh W gen random` con i programmi sostituiti da `true` e senza `SRC`: `exit 0`; in `result.txt` ci sono 10 `gen-` e 2 `random-`, nessuna riga sul Rocket. È metà della prova di chiusura 1. **Correzione:** senza `SRC` scrivere "rocket: not done" e uscire con 1.

### 5. BASSO, asserzioni (fiducia 10/10): una costante del chip dopo `:` senza spazio risulta ancora KEPT
- **Prova:** `bind bc chk c1(.clk(clk), .q(q), .top(rst ?8'h01:TOP));` con `TOP` costante del chip. `list_binds.py --wrapper` scrive `KEPT ... c1` e poi `DOES NOT BUILD with the wrapper: ... 'TOP'`, uscita 1. Con uno spazio (`: TOP`) scrive `REMOVED ... it names bc.TOP`.
- **Causa:** `constants_read` esclude ogni nome che ha `:` subito prima (`(?<![\w$.:`'])`), per saltare `pkg::X`. **Correzione:** escludere solo `::`. Il metodo nuovo funziona, perché l'errore è nell'elenco: per questo BASSO.

### 6. BASSO, testo (fiducia 10/10): "15 controlli su 15" non è più il numero
- **Prova:** contati in `prova_rules.py` di adesso: 19 (PicoRV32, 9 chip della regola (b), 3 della (a), 3 della (c), `--fnx`, 2 senza la regola). **Correzione:** rileggere il numero dal risultato della corsa finale. Lo stesso per l'elenco "NON verificato", dove Rocket a caso e modello dei registri intanto sono stati provati.

## I rilievi della versione 4
| Rilievo | Stato nella versione 5 |
| --- | --- |
| 07-1: indice che esce | **chiuso a metà**: memorie sì (`wide.v`), array no (rilievo 1) |
| 07-2, 08-3: etichette di `enum` | **chiuso** (`a_label` in `prova_binds.py`); resta il caso del rilievo 5, che ora esce come errore |
| 07-3: asserzioni in una macro | **chiuso** (`by_macro`) |
| 07-4: 31 o 21 asserzioni | **chiuso**: 34 in tutto, contate |
| 08-1: `--fnx` e `--backdoor` | **chiuso**: quattro modi si fermano (`prova_rules.py`, `from_file`) |
| 08-2: reset asincrono del Rocket | **chiuso**: quei registri non hanno un nome, e il limite è scritto |

## Le 9 prove di chiusura
| Prova | Test | Lo prova davvero? |
| --- | --- | --- |
| 1 stessi valori, PicoRV32 e Rocket | `random_backdoor.py`, parte `random` | sì, se si dà `SRC` (rilievo 4) |
| 2 copie, errori, X e Z, momenti, `force` | `prova_errors.py`, `prova_rules.py`, `deposit_check.py` | manca il caso del rilievo 1; il 3 è a metà |
| 3 uscite che sono logica | `random_backdoor.py` su `dev` e `c2`, più il guasto "copies not computed again" | sì |
| 4 `bind` | `prova_binds.py` | sì |
| 5 un test UVM per ogni caso di G3 e limite | `g3/prova_g3_uvm.py`: 53 righe lette da `cases.txt` e i limiti da `RISULTATI-g3.md`, una mancante è un errore | sì; esito intero non ancora visto |
| 6 guasti | `prova_faults.py`, 35 guasti | sì; manca quello del rilievo 1; corsa intera da rifare |
| 7 solo `svdpi.h`, P0 e P1 | nessuno sul guscio nuovo | **no** (rilievo 2) |
| 8 prove di G1-G3 | `rifai_g12.sh`, che accetta i nomi delle parti | sì; da rifare alla fine |
| 9 revisioni | §7 | sì |

## Sezioni della skill
- **Ambito:** va bene, non si riduce. Più di 8 file, ma ognuno serve a una prova dell'incarico: struttura confermata (deciso da Claude, da rivedere). **Fuori:** scrittura delle memorie, FPGA vera, reset asincrono. **Già esistente e riusato:** `nomi.cpp`, `confronto_casuale.py`, il C di UVM, `prova_slang.py` e `prova_simboli.sh`.
- **Architettura:** 1, 3. **Codice:** 5. **Prove:** 2, 4. **Testo:** 6. **Velocità:** nessun rilievo provato.
- **Percorso:** `banco -> uvm_hdl_* -> nome -> si può scrivere? [1, 3] -> momento -> motore e copie -> uscite`; `banco -> list_binds [5] -> guscio`; `chiusura -> rifai_uvm.sh [2, 4]`.
- **Guasti silenziosi senza prova né messaggio:** uno, il rilievo 1. **Lavoro in parallelo:** no, un solo gruppo di file.
- **Controllato e a posto, dietro la chiave di 32 bit (`mm.v`, 6 giri di scritture fuori misura):** pezzo di 8 bit con indice 3 su 24 bit; bit 5, 6 e 7 di un vettore di 5; pezzo a partire da 33-58 su 40 bit; `case` con `default`. Stesse righe su chip e guscio. Qui `genera.py` avvisa ("Verilator taglia l'indice [...] il FNX-IR fa un'altra cosa") e l'avviso non arriva al banco, ma non ho trovato un valore diverso.
- **Controllato e a posto:** divisione e resto per un registro: il compilatore si ferma con un messaggio. Scrittura di un bit con indice fuori misura (H6-bis): il convertitore si ferma. Il guasto "what the bench wrote lost", che nell'ultima corsa intera non era visto: rifatto, ora è visto (`cycle 21 edge: chip 5, wrapper 91`).
- **Da fare:** T1 rilievo 1 e T2 rilievo 2, prima di chiudere; T3 rilievo 3; T4 rilievi 4, 5 e 6. Prove in `/tmp/rev-gstack-v5` (`pk.v`, `w2.v`, `mm.v`, `tb_*.sv`, `sim.sh`, `lb/`, `p1/`, `nosrc.sh`), cartella temporanea.

## Conto
CRITICO 0, ALTO 1, MEDIO 2, BASSO 3.

**NON PULITO**
