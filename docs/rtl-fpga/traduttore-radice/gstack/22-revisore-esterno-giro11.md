> **Rilievi ancora aperti (24/12/2026).** Rapporto salvato così come l'ha scritto il revisore. Critici e alto rifatti da chi scrive il codice su un circuito ciascuno: ci sono. Medi e bassi non ancora ricontrollati. Niente è ancora corretto in `front/`. I file citati in `/tmp/rev_g11_b/` sono in `lab/rtl-fpga/traduttore-radice/casi/round11/reviewer_b/`.

# Revisione esterna B, giro 11: il traduttore dà sempre gli stessi valori di Verilator 5.054?

## Esito: NON PULITO

**No.** Ho trovato 3 modi diversi di avere un valore sbagliato senza nessun avviso (critici) e 1 modo in cui il programma non finisce su un circuito normale (alto). Tutti provati.

Il resto regge bene: su 4.257 circuiti scritti a caso da me, 4.141 (97,3%) danno gli stessi valori del Verilator con le opzioni di serie. Le correzioni qui sotto sono piccole.

| Voto | Quanti | Quali |
| --- | --- | --- |
| **CRITICO** | 3 | C1 asserzioni con un'azione; C2 due processi con `iff` sullo stesso registro o memoria; C3 un clock che comanda solo latch sparisce |
| **ALTO** | 1 | A1 il traduttore non finisce quando un clock dipende da una logica profonda |
| **MEDIO** | 8 | M1-M8 |
| **BASSO** | 3 | B1-B3 |

I file sono in `/tmp/rev_g11_b/findings/`. L'uscita completa di ogni prova è in `findings/riprova.txt`; si rifà con `python3 -I findings/riprova.py DA A` (righe di `findings/elenco.tsv`).

**Il mio giudice** (`jd.py`): Verilator 5.054 usato solo dalle porte, valutazione del FNX-IR scritta da me, stessi ingressi ai due. "Quattro varianti" vuol dire Verilator senza opzioni, con `-O0`, con `-O3` e con `--public-flat-rw`. È critico solo quello che è diverso da **tutte e quattro**, quando le quattro sono d'accordo fra loro.

Per tutti i comandi: `. /root/amb.sh; export PYTHONDONTWRITEBYTECODE=1; cd /tmp/rev_g11_b`, e `CHECK=/home/claude/fenvix/lab/rtl-fpga/traduttore-radice/front/check.py`.

---

## CRITICI

### C1. Un'asserzione che scrive una variabile sparisce

- **File:** `findings/C1_a_assert.sv`, `C1_s_act.sv`, `C1_s_act2.sv`, `C1_s_pass.sv`, `C1_s_comb.sv`, `C1_f_pa5.sv`, `C1_g_pa4.sv`. Esempio (`C1_f_pa5`): `a1: assert property (p) else fail <= 1'b1;`, il modo comune di accendere un'uscita di errore.
- **Comando:** `python3 -I jd.py findings/C1_f_pa5.sv pa5 clk=2 300 1`
- **Risultato:** `DIFF: fail tick 9: nostro 0x0 Verilator 0x1`, uguale su tutte e quattro le varianti. Lo stesso per gli altri 6 file.
- **Il loro banco:** `python3 -I $CHECK findings/C1_f_pa5.sv pa5 - clk=2` risponde "0 differenze". Risponde "0 differenze" **anche con `FRONT_PLAIN=1`**: nessuna prova del progetto può vedere questo errore.
- **Causa:** `front/tree.py`, `OPTIONS`, contiene `--no-assert`; `front/bench.py` riga 38 chiama `c->assertOn(false)`. In Verilator 5.054 le asserzioni sono accese senza chiedere niente (manuale, `docs/guide/exe_verilator.rst`, righe 107-119). Il piano non parla mai di asserzioni.
- **Correzione:** leggere l'albero e fare il riferimento con le asserzioni accese; oppure, più semplice, fermarsi con un messaggio quando l'azione di un'asserzione scrive una variabile. Le asserzioni che stampano soltanto si possono continuare a togliere.

### C2. Due processi scrivono lo stesso registro o la stessa memoria, e almeno uno ha `iff`

- **File:** `findings/C2a_due_scrittori_iff.sv` (registro) e `C2b_ram_due_porte_iff.sv` (RAM a due porte, `always_ff @(posedge clk iff we_a) mem[aa] <= da;` e lo stesso per la porta b).
- **Comando:** `python3 -I jd.py findings/C2b_ram_due_porte_iff.sv l_a clk=2 300 1`
- **Risultato:** `DIFF: qa tick 11: nostro 0x1 Verilator 0x77`, uguale su tutte e quattro le varianti. Trovato in 12 circuiti a mano e in 4 a caso.
- **Il loro banco:** `check.py` **lo vede** ("DIFFERENZA tick 5: memory l_a.mem[0]...", 107 in tutto). Ma nessun loro generatore scrive questa forma, e il traduttore da solo non dice niente.
- **Causa:** è un difetto di Verilator. Copia il valore nuovo nel registro solo sotto il fronte del primo processo, quindi la seconda scrittura si perde (letto nel C++ che genera, funzione `___eval_nba`). Il traduttore dà invece il valore dello standard. Verilator dà solo l'avviso `MULTIDRIVEN`.
- **Correzione:** fermarsi con un messaggio quando un registro o una memoria ha più scrittori con `<=` e liste di eventi diverse, almeno una con `iff`. In alternativa copiare il comportamento di Verilator.

### C3. Un clock dato dal cliente, se comanda solo latch, diventa un ingresso qualunque

- **File:** `findings/C3a_latch_con_clock_suo.sv`, `C3b_due_latch_un_clock.sv` (un registro fatto con due latch, master e slave), `C3c_latch_scrittura_wck.sv`.
- **Comando:** `python3 -I findings/idle.py findings/C3b_due_latch_un_clock.sv u_msl clk=2`
- **Risultato:** nel FNX-IR non c'è più nessun `clock clk`: al suo posto c'è `fnx_every_tick`, e `clk` sta fra gli ingressi. Muovendo il clock con il periodo dato dal cliente:

| File | Clock dati | Valori diversi (livello prima del fronte) | Valori diversi (livello dopo) |
| --- | --- | --- | --- |
| C3a | clk=6, clk2=2 | 64 su 68 | 34 su 68 |
| C3b | clk=2 | 97 su 200 | 196 su 200 |
| C3c | clk=2, wck=4 | 141 su 200 | 163 su 200 |
| controllo (`findings/controllo/d_rstlo_icg.sv`) | clk=2 | 0 su 100 | 0 su 100 |

- **Il loro banco:** "0 differenze" su tutti e tre, perché da quel momento muove il clock a caso, come un dato (`check.py`, variabile `outside`). Il cambio non è scritto da nessuna parte.
- **Causa:** `front/netlist.py`, righe 748-749 e 946-947: i clock che non fanno partire nessun processo si tolgono dalla lista e si ricomincia, senza messaggio.
- **Correzione:** tenere quei clock nel calendario, con un tick su ognuno dei loro fronti; oppure fermarsi con un messaggio. In ogni caso il banco deve muovere un clock dato dal cliente con il suo periodo.
- **Limite della prova:** il valore sbagliato dipende da chi muove quell'ingresso. Ho provato le due scelte naturali (livello prima e dopo il fronte) e nessuna delle due va bene.

---

## ALTO

### A1. Il traduttore non finisce

- **File:** `findings/H1_icg_sommatore.sv` (porta di clock accesa dal riporto di una somma a 32 bit) e `H1b_icg_arbitro.sv` (porta di clock accesa da un arbitro con 32 richieste). Sono circuiti di poche righe.
- **Comando:** `timeout 85 python3 -I $CHECK findings/H1b_icg_arbitro.sv H1b_icg_arbitro - clk=2`
- **Risultato:** nessuna risposta, fermato da me dopo 85 s (uscita 124); per l'altro lo stesso dopo 88 s. Il tempo raddoppia a ogni bit, o peggio: con 16, 20, 22 e 24 bit la traduzione del primo dura 0,1, 1,8, 6,9 e 36,2 s; con 26 bit l'ho fermata dopo 60 s. Il secondo con 16 e 20 bit: 0,1 e 1,5 s.
- **Causa:** `front/netlist.py`, funzione `Netlist.signal` (circa riga 574): percorre la logica senza ricordare i nodi già visti, quindi un nodo usato da molti si rivisita un numero enorme di volte.
- **Correzione:** aggiungere un insieme dei nodi già visti (due righe). Provata nel mio giudice (`jd.py`, funzione `_signal`): i due circuiti si traducono subito e danno gli stessi valori di Verilator. Anche 6 miei circuiti a caso che non finivano ora si fermano con il loro messaggio.

---

## MEDI

**M1. Errore noto di Verilator sugli `int` (regola R4 del piano).** `findings/M1_int_verilator.sv`: `mask <= (32'd0 - (a == b)) >> 8`. Noi 0xffffff, Verilator 0xffffffff, su tutte e quattro le varianti. `check.py` dice "0 differenze (...468 values that the C++ of Verilator does not define, or gets wrong...)". È una scelta scritta nel piano, per questo non è critico. Ma chi usa solo il traduttore non lo sa, e la frase "sempre gli stessi valori" resta falsa. *Correzione:* un avviso del traduttore quando la forma compare.

**M2. Reset attivo alto già a 1 al primo istante: i valori possono restare diversi per sempre.** `findings/M2d_reset_alto_clock_diviso.sv` (un divisore e un contatore, tutti e due con `posedge rst`); comandi `python3 -I zf.py findings/controllo/rh1.sv` e `python3 -I findings/M2_durata.py findings/controllo/rh1.sv`. Verilator di serie, `-O0` e `-O3` non vedono il fronte del reset e il contatore parte da 0; noi (e `--public-flat-rw`) partiamo da 10. Con il reset tenuto 3 tick i valori sono diversi in **100 tick su 100**. Lo stesso con una porta di clock e un accumulatore (`M2c...`, 100 su 100). Con il clock diretto (`M2a...`) è diverso solo il primo tick, con due clock (`M2b...`) i primi 3. Il piano dichiara il limite, ma dice solo "il **primo valore** di quel registro può essere un altro" e solo con un clock diviso: è più largo di così, e il traduttore non avvisa. *Correzione:* un avviso quando c'è un reset attivo alto, e il limite riscritto con questi numeri.

**M3. Registri oltre 64 bit che si rimescolano da soli.** `findings/M3a...` (`for (i...) r[i] <= r[127-i] ^ d[i]`) e `M3b...` (72 bit). Verilator di serie, `-O3` e `--public-flat-rw` danno un valore; noi e `-O0` un altro. `check.py` dice "0 differenze". Lo nasconde l'opzione `-fno-life-post`, che un cliente non usa. Il commento in `tree.py` dice che l'errore c'è solo con le variabili pubbliche: succede anche senza. *Correzione:* avviso del traduttore su questa forma.

**M4. Ordine fra scrittori della stessa memoria.** `findings/M4_memoria_reset_e_seconda_porta.sv` (memoria con reset e seconda porta) e `M4b...`. Serie, `-O0` e `-O3` danno un valore; noi diamo quello di `--public-flat-rw`. `check.py` dice "0 differenze". Quando le due porte scrivono la stessa cella è una corsa vera, ma il cliente ha un valore solo e noi un altro. *Correzione:* leggere l'ordine da una corsa senza variabili pubbliche, o avvisare.

**M5. Un processo combinatorio che legge una sua variabile e poi la riscrive** (tipico: una funzione non `automatic` che non assegna su ogni strada, chiamata due volte). `findings/M5a...`, `M5b...`: serie, `-O0` e `-O3` danno un valore, noi quello di `--public-flat-rw`; `check.py` dice "0 differenze". `findings/M5c...`: noi siamo diversi da **tutte e quattro** (serie, `-O0`, `-O3` d'accordo; pubblica diversa ancora) e `check.py` dice DIFFERENZA. Causa, vista nel C++: con le variabili pubbliche Verilator esegue quel processo anche a ogni valutazione degli ingressi, senza no. *Correzione:* fermarsi quando un latch si legge e poi si riscrive nello stesso processo.

**M6. Banchi di registri fatti di latch.** `findings/M6a_regfile_a_latch.sv`: `always_latch if (we[i] & ~clk) mem[i] = wq;`. Sempre fermati, e con un messaggio sbagliato: "a loop of logic without a register". Lo stesso circuito con il vettore impacchettato (`M6b...`) passa ed è uguale. Causa: `find_latches` in `netlist.py` guarda i registri e non gli array. *Correzione:* estenderlo agli array, o almeno dire "latch dentro un array".

**M7. Forme comuni che si fermano (con un messaggio).** Tabella `case` di 5.000 voci (`M7a`); RAM 4096x32 con un primo contenuto (`M7b`); memoria 4096x32 con ciclo di reset (`M7c`); clock che viene da una catena dentro un array o un vettore, preso per un anello (`M7d`, `M7e`); asserzioni con ripetizione, anche se spente (`M7f`); `clocking` (`M7g`). Nella tabella della sezione 3 del piano c'è solo qualcosa di simile a `M7c` ("memoria scritta a pezzi in troppi modi"). *Correzione:* metterle in tabella; `M7f` si risolve saltando le asserzioni che non scrivono niente.

**M8. Un clock derivato che vale già 1 all'inizio: contatore sfasato di uno per sempre.** Con M2 è il medio più importante, perché la forma è comune. `findings/M8a_divisore_che_parte_da_1.sv` (divisore con `output reg o = 1` in un modulo a parte) e `M8b_clock_diviso_rovesciato.sv` (`wire ck = ~div;`). Un contatore senza reset su quel clock parte da 1 da noi e da 0 con Verilator di serie; `check.py` con `FRONT_PLAIN=1` conta 300 differenze, cioè non si riallinea più. Per `M8a` sono d'accordo contro di noi serie, `-O0` e `-O3`. `check.py` normale dice "0 differenze". Con un reset asincrono sul contatore (`M8c...`) è uguale. *Correzione:* leggere il primo istante da una corsa con le opzioni del cliente, o avvisare quando un clock derivato vale 1 all'inizio.

## BASSI

**B1. Forme rare fermate con un messaggio:** `event` (`B1_event.sv`), `force` (`B2_force.sv`), `$countbits`, struct non impacchettata, `array.sum()`, `$strobe`, funzione ricorsiva, numeri `real`, `$time`, `$urandom`, `$test$plusargs`. Va bene fermarsi; basta scriverle nell'elenco.

**B2. Funzione con una variabile statica usata sia in un `assign` sia in un processo con clock** (`B3_funzione_statica_due_usi.sv`): fermata con "written both on a clock edge and by a combinational process". Il messaggio è chiaro, ma non dice che la variabile è dentro la funzione.

**B3. `check.py` senza clock muore con un errore di Python.** `python3 -I $CHECK FILE TOP -` dà `IndexError`, e con `-` al posto del clock `ValueError`. Su un circuito solo combinatorio bisogna scrivere un clock finto (`clk=2`), e allora funziona.

---

## A parte: Verilator cambia risposta da solo

Questi circuiti non hanno un risultato solo e non contano nei voti. Sono 112 dei 4.257 a caso:

| Chi è d'accordo con chi | Circuiti |
| --- | --- |
| serie = `-O0` = `-O3`; noi = `--public-flat-rw` | 70 |
| serie = `-O3`; noi = `-O0` = `--public-flat-rw` | 37 |
| serie = `-O0` = `-O3`; `--public-flat-rw` altro; noi diversi da tutti (g6: 97, 106, 109; g6n: 133) | 4 |
| serie = `-O3`; `-O0` altro; noi = `--public-flat-rw` | 1 |

**La lettura importante:** in 108 casi su 112 seguiamo `--public-flat-rw`, che serve al banco di prova. Il cliente usa le opzioni di serie. In 74 casi serie, `-O0` e `-O3` sono d'accordo fra loro e solo noi (con o senza la variante pubblica) siamo diversi. Quasi tutti hanno una corsa fra processi, e il traduttore non avvisa.

I 4 casi in cui siamo diversi da tutti: ne ho passati 3 dal loro `check.py` (g6_106, g6_109, g6n_133) e dice DIFFERENZA. Ho ridotto g6n_133 a tre processi che scrivono la stessa memoria su fronti diversi; la causa precisa nel codice non l'ho trovata.

Altri esempi a mano: `P1` (funzione senza valore di ritorno), `P2` (selezione oltre la fine di un vettore largo), `P3` (`int` fuori da un registro), `P4` (clock derivato già a 1).

---

## Cosa ho verificato

- `front/` nel repository è identico al commit `70f3ff82` (`git diff --quiet`, nessuna differenza). Non ho modificato niente nel repository.
- **4.257 circuiti a caso miei confrontati** (4.141 uguali, 112 a due risposte, 4 diversi, tutti e 4 del tipo C2), da 8 generatori miei. Altri 192 fermati con messaggio, 15 rifiutati da Verilator, 6 lenti (rilievo A1). Conti e semi in `findings/log/`:

| Generatore | Cosa scrive | Uguali | Due risposte | Diversi | Fermati |
| --- | --- | --- | --- | --- | --- |
| g2 | codice procedurale | 382 | 0 | 0 | 0 |
| g3 | porte di clock, fifo, spi, sincronizzatori | 545 | 5 | 0 | 13 |
| g4 | piccoli, pieni di fronti | 564 | 2 | 0 | 0 |
| g5 | come g4, più fitti | 930 | 38 | 1 | 125 |
| g6 | più scrittori con `iff` | 120 | 29 | 3 | 30 |
| g6n | più scrittori senza `iff` | 148 | 24 | 0 | 24 |
| g7 | liste di eventi composte | 541 | 5 | 0 | 0 |
| g8 | tre clock di periodi diversi, letti anche come dati | 911 | 9 | 0 | 0 |

- Circa 300 circuiti a mano (cartelle `h1`-`h19`).
- 358 file pubblici di Yosys, Icarus e VTR confrontati con il mio giudice: 358 uguali, 0 diversi, 77 fermati con messaggio (`findings/log_pub.tsv`). Un file (`escape2b.v`) ha fatto cadere il **mio** giudice per i nomi strani delle porte: con il loro `check.py` passa.

## Cosa NON ho verificato

- Chip interi (PicoRV32, rocket-chip) e velocità: non provati.
- `mutants.py` (il criterio del 95%): non l'ho rifatto.
- `abbassa.py` e la strada fino al motore: il mio giudice si ferma al FNX-IR.
- Non ho confrontato con un altro simulatore (Icarus non è installato qui): per C2 e M1 "valore dello standard" viene dalla lettura del codice generato e del piano.
- Le cartelle vietate (`chimera`, `/tmp/pub`, `gstack/`, `round10`, le altre revisioni, la sezione 9 del piano) non le ho aperte.

---

## Le prove e i criteri del piano bastano?

**No, per cinque motivi.** Un criterio "0 diversi e 0 guasti" si può raggiungere con tutti i rilievi di valore (C1-C3, M1-M5, M8) ancora aperti: il banco non li vede, oppure i generatori non scrivono quella forma.

1. **Il riferimento non è il Verilator del cliente.** Usa `--no-assert`, `-fno-life-post` e `--public-flat-rw`. Il confronto con le opzioni del cliente (`FRONT_PLAIN`) è chiesto solo su un quinto dei circuiti, e anche lì le asserzioni restano spente.
2. **"Verilator ha due risposte" non conta come errore e non avvisa nessuno.** Il cliente ha una risposta sola, quella di serie, e su 116 dei miei 4.257 circuiti (2,7%) la nostra è un'altra.
3. **I generatori non scrivono alcune forme:** asserzioni con azione, più scrittori con `iff`, clock che comandano solo latch, clock derivati che partono da 1, reset già attivo al primo istante.
4. **Nessuna prova guarda il tempo su circuiti piccoli ma profondi.** A1 si vede solo oltre i 20 bit: con 20 bit bastano 1,8 s, con 26 non ne bastano 60.
5. **Il banco cambia le regole insieme al traduttore.** Se il traduttore fa diventare ingresso un clock, il banco lo muove a caso, quindi non può accorgersene.

**Criteri che aggiungerei:**

- Ogni circuito "uguale" si confronta, sulle uscite, anche con Verilator **senza nessuna opzione**, con le asserzioni accese: tutti, non un quinto.
- Ogni circuito dove la risposta di serie è diversa dalla nostra deve avere un avviso **del traduttore**. "Due risposte senza avviso" deve essere 0.
- I clock dati dal cliente si muovono sempre con il loro periodo.
- Una prova di tempo: porte di clock accese da sommatori, arbitri e confronti da 8 a 64 bit, con un limite di secondi.
- Le forme dei rilievi C1-C3, A1, M5 e M8 entrano nei casi noti (`known.py`).

Con C1, C2, C3 e A1 corretti, gli avvisi per M1-M5 e M8 e questi criteri, la frase giusta sarebbe: "gli stessi valori di Verilator con le opzioni di serie, oppure un messaggio; fuori restano i casi scritti nell'elenco".
