## Cosa ha verificato / cosa NON ha verificato
- **Verificato:** `PIANO.md` versione 4 (md5 `21c937b0`), il paragrafo 1 e il testo dell'incarico, i rapporti 01-06, il codice già scritto (copia in `/tmp/rev-gstack-v4/r`; `deposit_check.py`, `genera.py` e `list_binds.py` uguali a quelli del repo a fine prove).
- **Eseguito, Verilator 5.054, 1 FPGA:** dieci chip piccoli scritti da me dati a `genera.py --backdoor` (cinque con `--accetta-rapporto`), otto fatti girare con lo stesso banco su chip e guscio, con le funzioni vere di UVM sul chip; dodici forme di `bind`; `prova_rules.py` senza PicoRV32 (14 su 14, compreso il caso con 2 FPGA); `prova_binds.py` (0 sbagliati); `random_backdoor.py` su `dev` con un seme nuovo (2.000 cicli, 1.713 scritture, uguale).
- **Solo letto, non rifatto:** i numeri su PicoRV32 e Rocket (per il Rocket ho letto il resoconto già fatto: 634 registri, 35 memorie, 40.576 scritture, 0 registri in sola lettura) e i 49 messaggi d'errore (letto il registro della prova: 49 su 49).
- **NON verificato:** una libreria UVM intera, i guasti del paragrafo 5, il modello dei registri, le prove U5b (in corso, e il piano lo dice), P0, P1, `rifai_g12.sh`. Nessuna ricerca in rete.
- Skill `plan-eng-review` seguita a mano, senza preambolo, telemetria e domande; nessun altro agente lanciato. Scelte prese con la raccomandazione: **deciso da Claude, da rivedere**.

## Rilievi

### 1. ALTO, architettura (fiducia 9/10): c'è una terza causa conosciuta, e nessuna regola la copre
- **Piano, "Limiti già noti":** "le regole (a) e (b) coprono le due cause conosciute". Ma lo stesso `genera.py` ne scrive un'altra: "memoria m: scrittura con un indice Verilog più largo della memoria [...] può differire da Verilator (H6)". Un registro che fa da indice può essere portato dal banco fuori dalla memoria, dove il chip da solo non va mai.
- **Prova (`wide.v`):** `reg [7:0] m [0:3]; reg [3:0] wp;`, `wp` conta 0..3, `if (key == 32'hC0DE1234) m[wp] <= d;`. Le quattro parole valgono 11. Il banco scrive `wp = 5`, poi dà la chiave con `d = 77`:

| Tempo | Chip | Guscio | Messaggi |
| --- | --- | --- | --- |
| 60 | scrittura, `ok=1` | scrittura, `ok=1` | 0 |
| 70 | `m[1]=77 q=11` | `m[1]=11 q=11` | 0 |
| 80 | `m[1]=77 q=77` | `m[1]=11 q=11` | 0 |

- `genera.py`: 128 scritture, "0 registers that cannot be written; only to read: none". Con `key[0]` al posto della chiave di 32 bit la prova a caso ferma `wp` ("memory m word 2: chip e0, engine 94"): è la stessa situazione delle regole (a) e (b), la differenza c'è e la chiave la nasconde.
- **Perché ALTO e non CRITICO:** senza `--accetta-rapporto` `genera.py` si ferma e scrive l'avviso. Però chi accetta lo fa perché nel suo chip l'indice non esce mai, ed è vero; con `--backdoor` non lo è più, e nessuno lo dice. Il piano usa quell'opzione nelle sue prove (`dev`, Rocket). La prova 2 dell'incarico chiede "il valore giusto o un messaggio".
- **Contro il rilievo:** per lo standard una scrittura fuori misura si ignora, quindi qui ha ragione il guscio e non Verilator, che taglia l'indice. Ma le prove 1 e 2 dell'incarico si misurano contro il chip in Verilator, e il banco non riceve nessun messaggio.
- Il Rocket ha un avviso simile sul banco dei registri (`rf`, 5 bit su 31 parole). Non ho una prova che lì sbagli: 40.576 scritture senza differenze.
- **Correzione:** regola (c), nello stile della (b): se il convertitore avvisa che un indice può uscire, ogni registro che arriva a quell'indice, subito o dopo quanti cicli si vuole, si legge e basta. Più semplice: con `--backdoor` quell'avviso ferma sempre. `wide.v` va nelle prove delle regole e nei guasti del paragrafo 5, e la frase dei limiti va corretta.

### 2. MEDIO, asserzioni e codice (fiducia 10/10): un `bind` che usa uno stato di un `enum` del chip risulta ancora KEPT
- **Piano, §2:** "Un `bind` che usa una costante, un tipo o una funzione del chip [...] va nell'elenco". Il testo è giusto, il codice no.
- **Prova:** nel chip `typedef enum logic [1:0] {IDLE, RUN, STOP} st_t;`, nel banco `bind enc eq #(.V(3)) c1(.clk(clk), .s({7'd0, s == RUN}));`. `list_binds.py` scrive `KEPT ... bind enc eq__V3 c1`, senza motivo. Il banco con il chip gira; con il guscio: `%Error: lc/co.sv:2:51: Found definition of 'RUN' as a GENBLOCK but expected a variable`. Lo stesso KEPT con `#(.V(RUN))`.
- **Causa:** `constants_read` cerca `ENUMITEM` fra i figli del modulo; nell'albero stanno sotto `NETLIST > TYPETABLE > ENUMDTYPE`. `localparam`, `typedef` e funzioni invece sono presi (provati tutti e tre).
- Non è silenzioso, perché la costruzione si ferma: per questo MEDIO, come 05-3 e 06-2. È lo stesso rilievo, chiuso a metà.
- **Correzione:** rovesciare il controllo: resta solo il `bind` in cui ogni nome è una porta, un parametro o un package del chip; tutto il resto va nell'elenco. Aggiungere i valori di `enum` a `prova_binds.py`.

### 3. MEDIO, asserzioni (fiducia 10/10): le asserzioni scritte con una macro non sono nell'elenco, e nessuno lo dice
- **Incarico, prova 4:** quelle che non vanno "sono **tutte** nell'elenco che esce". Il piano parla solo di `bind` dentro una macro, non di asserzioni.
- **Prova:** un modulo con due asserzioni scritte `` `ASSERT(Small_A, ...) `` e `` `ASSERT(Odd_A, ...) ``, legato a un registro interno (`.x(a)`) e a una porta (`.x(q)`). Uscita: `REMOVED ... bind chip viamacro c1: it is connected to chip.a` e `KEPT ... c2`, **senza nessuna riga di asserzione** sotto. Chi legge crede di non perdere niente; ne perde due.
- **Causa:** `assertions()` cerca la parola `assert` nel testo del file. Nell'albero di Verilator i nomi `Small_A` e `Odd_A` ci sono.
- **Correzione:** contare le asserzioni dall'albero, oppure scrivere "asserzioni non trovate nel testo" quando i due numeri sono diversi. Una prova con una macro.

### 4. BASSO, testo (fiducia 10/10): "31 asserzioni sulle porte" sono 21
- **Piano, "Provato, asserzioni":** "15 `bind` [...], 6 restano, 31 asserzioni sulle porte danno le stesse righe su chip e guscio".
- **Prova:** contate in `binds.txt` di `prova_binds.py`: 21 sotto KEPT, 10 sotto REMOVED. Le 10 tolte non girano sul guscio. **Correzione:** "31 asserzioni nell'elenco, 21 sulle porte".

## I rilievi della versione 3
| Rilievo | Stato nella versione 4 |
| --- | --- |
| 05-1, 06-1: condizioni dei `mux` | **chiuso**, rifatto: `condition.v` e `arm.v` danno tutti i registri giusti in sola lettura |
| 05-2: etichette che sono registri | **chiuso**, rifatto: `labels.v` |
| 05-3, 06-2: costanti interne in un `bind` | **a metà**: `localparam`, tipi e funzioni sì, valori di `enum` no (rilievo 2) |

**Regola (b), l'eccezione:** ho provato a romperla e non ci sono riuscito. Con le sole costanti che hanno un ramo, un altro registro decide solo quando arrivano, non quali. Etichette con segno o con `z` e scelte fatte di un pezzo o di più registri non entrano nell'eccezione (letto nel codice, non eseguito).

## Le 9 prove di chiusura
| Prova | Dove nel piano | Giudizio |
| --- | --- | --- |
| 1 stessi valori, PicoRV32 e Rocket | §1, §4 | c'è |
| 2 copie, errori, X e Z, momenti, `force` | §1, §5 | c'è, manca la causa del rilievo 1 |
| 3 uscite che sono logica | §1.5, §4 | c'è |
| 4 `bind` | §2 | c'è, mancano i casi dei rilievi 2 e 3 |
| 5 un test per ogni caso di G3 e per i limiti | §3 | c'è (53 righe, ricontate) |
| 6 guasti | §5 | c'è, manca quello del rilievo 1 |
| 7 solo `svdpi.h`, P0 e P1 | §1.1, §7 | c'è |
| 8 `rifai_g12.sh` a pezzi | §7 | c'è |
| 9 revisioni | §7 | c'è |

## Sezioni della skill
- **Ambito:** va bene, non si riduce. **Fuori:** scrittura delle memorie, FPGA vera. **Già esistente e riusato:** `nomi.cpp`, `confronto_casuale.py`, il C di UVM.
- **Architettura:** 1. **Codice:** 2, 3. **Prove:** mancano tre casi (`wide.v`, `enum`, macro). **Velocità:** nessun rilievo provato.
- **Percorso:** `banco -> uvm_hdl_* -> nome -> si può scrivere? [1] -> momento -> motore e copie -> uscite`; `banco -> list_binds [2, 3] -> guscio`.
- **Guasti silenziosi senza prova né messaggio nel banco:** uno, il rilievo 1. **Lavoro in parallelo:** no, un solo gruppo di file.
- **Controllato e a posto, dietro la chiave di 32 bit:** due registri sempre uguali scritti diversi; due porte di scrittura sullo stesso indirizzo; `enum` con 3 stati su 4; `casez` e `case (1'b1)` con più rami veri o nessuno; `unique` e `priority` con `--accetta-rapporto` e il chip con `--no-assert`; memoria di 5 parole con indice 5, 6 e 7; bit scelto con un indice fuori. Stesse righe su chip e guscio.
- **Controllato e a posto, Rocket:** i registri con reset asincrono sono tre, si chiamano tutti `reg`, e quindi non si raggiungono per nome: c'è il messaggio.
- **Da fare:** T1 rilievo 1 (prima di chiudere); T2 rilievo 2, T3 rilievo 3; T4 rilievo 4. Prove in `/tmp/rev-gstack-v4` (`gen.sh`, `run.sh`, `wide.v`, `lc/`, `lb/`), cartella temporanea.

## Conto
CRITICO 0, ALTO 1, MEDIO 2, BASSO 1.

**NON PULITO**
