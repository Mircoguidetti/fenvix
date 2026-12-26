# Revisione gstack `review`, giro 4 del codice: guscio per reset asincrono e più orologi
Commit a151cbd5 contro `origin/claude/agenti`; guardato soprattutto a151cbd5.

## Esito: **NON PULITO** (0 critici, 1 alto, 1 medio, 0 bassi)
La correzione "reset dato e tolto nello stesso istante" copre solo una parte dei casi. Con `#0` dentro un `always` il guscio dà ancora valori sbagliati in silenzio.

## Come è stata fatta
- Skill `review` di gstack. C'è un solo specialista (`cross-cutting`). Non avevo lo strumento per lanciare altre istanze: la sua lista e il passaggio "avversario" li ho fatti io. **Non c'è quindi una seconda opinione indipendente.**
- Saltati: telemetria, aggiornamenti, `git fetch`, registro e cancello di gstack.
- Lavorato solo in `/tmp/rev-gstack-4`.

## 1. ALTO: reset dato e tolto nello stesso istante, con `#0` in un `always`: valori sbagliati senza messaggio
**Banco** (`z/tb_Mhigh.sv`, chip del repository `chips/mix.v`, un orologio):

    initial #42 rst=1;
    always @(posedge rst) #0 rst=0;

**Comando** (guscio generato da me, confronto acceso, 300 cicli):

    source /home/claude/strumenti/ambiente.sh; cd /tmp/rev-gstack-4/z
    /home/claude/strumenti/venv/bin/python -I -B g3.py 'tb_[MZ]*.sv'

**Uscita** (tempo clk rst rst_n d | q p s):

    Mhigh  rc 0 DIFF no message   chip 45 1 0 1 ac | f6 33 f4     guscio 45 1 0 1 ac | e9 e3 09
    Mlow   rc 0 DIFF no message   chip 65 1 0 1 d2 | f2 5c db     guscio 65 1 0 1 d2 | f2 2c dc
    Zpulse rc 0 DIFF no message   chip 45 1 1 ac 00 | f0 e9 19    guscio 45 1 1 ac 00 | ea e9 03

Succede con reset attivo alto e basso, con valore di reset uguale o diverso da quello iniziale. Con due orologi (`due.v`, guscio già pronto in /tmp/or2/due) il reset alto dà lo stesso errore (chip `64 07 0b`, guscio `64 03 07` a 50); il reset basso in quella corsa è uguale, ma non si ferma. Anche `always @(rst_n) if (!rst_n) begin #0; rst_n = 1; end` e `rst_n <= 0` seguito da `#0 rst_n = 1` in un `always`.

**Perché.** Il chip legge il reset attivo e si azzera. Il guscio mostra il valore giusto subito, ma il motore non ha visto niente e al tick dopo rimette i valori vecchi. Le due difese non scattano:
- il nuovo controllo `rst !== attivo` (`multi_clock.py`, `body()`) no, perché in quel momento il reset è ancora attivo;
- "changes twice" (`guscio_comune.cpp:278`) no, perché Verilator sveglia `always @(edge rst_n)` una volta sola. Stampato con una copia del guscio (`z/dbg.py`): a 42 c'è un solo `CHANGE rst_n=0`, il ritorno a 1 non arriva mai.

**La dichiarazione è falsa.** La riga nuova di PIANO.md dice: "Un reset dato e tolto nello stesso istante, senza tempo in mezzo, si ferma". Qui non si ferma.

**La prova nuova non lo vede.** `prova_orders.py` su `mix`, i tre banchi SystemVerilog, 300 corse ciascuno: "0 different" (`a/ord.py`). I suoi processi sono tutti `initial`; manca il cambio con `#0` dentro un `always`.

**Non è un buco aperto dall'ultima correzione:** il controllo nuovo aggiunge solo una fermata. È un caso che la correzione non copre (dedotto leggendo il diff; il codice di prima non l'ho rifatto girare).

**Correzione, provata su una copia del guscio** (`z/fix/`): il blocco del fronte del reset segna "reset visto". A ogni tick, dopo il primo, se il segno c'è e il reset non è più attivo, ci si ferma; poi il segno si toglie. Non dipende da quante volte Verilator sveglia il blocco.
- Il caso qui sopra si ferma a 45, prima del primo valore sbagliato.
- Un banco giusto, con il reset dato con `<=` sul fronte (`tb_Fgood2.sv`), resta uguale.
- Provata su un solo chip, a un orologio. Prima del primo tick valgono ancora le regole di oggi.
- Da aggiungere a `prova_orders.py`: `always @(reset) #0 reset = !reset`.

**Voto:** valore sbagliato in silenzio, con una forma di banco stretta. Stesso voto del caso vicino di `gstack/09`.

## 2. MEDIO: uscita scritta con `=` in un blocco con reset asincrono, letta dal banco sul fronte del reset
**Chip:** `always @(posedge clk or negedge rst_n) if (!rst_n) q = -3; else q = q + d;`
**Banco:** `always @(negedge rst_n) got = q;`
**Comando:** `cd /tmp/rev-gstack-4/b; python -I -B gb.py k6_posclk k1_posclk q_eq_negrst w_nb_negrst`

    k6_posclk   SAME          (chip a un orologio, guscio di base2, lettura al fronte del clock)
    k1_posclk   SAME          (stessa lettura, al fronte del clock)
    q_eq_negrst DIFF, rc 0, no message    a 51: chip got=e3, guscio got=fd
    w_nb_negrst SAME          (uscita scritta con `<=`)

Il chip dà al banco il valore di prima del reset, il guscio quello di dopo. Le porte restano uguali; sbaglia quello che il banco ha letto. Per lo standard è una corsa, ma Verilator dà sempre lo stesso esito, e `genera.py` (`uscite_bloccanti`) promette che chi legge al fronte "vede il valore nello stesso punto del passo". Al fronte del clock è vero, a quello del reset no. Basta fermare questa forma, o dichiararla.
**Voto MEDIO:** serve una corsa sia nel chip sia nel banco. Con `<=` nel banco o nel chip è uguale.

## Risposte alle domande
| Domanda | Risposta |
| --- | --- |
| Valore diverso senza messaggio? | **Sì**: rilievi 1 e 2 |
| Ferma un banco giusto e comune? | Non trovato |
| Cambia il guscio di un chip a un orologio? | No sul chip provato: 9 file uguali a base2, con `--backdoor` |
| Prove buone con codice sbagliato? | **Sì**: `prova_orders.py` (rilievo 1) |
| Buco nuovo dalle ultime correzioni? | Non trovato. La prima è incompleta (rilievo 1) |

## Provato senza trovare altri errori
- **Cinque chip nello stesso banco** (`a/`, sei istanze, confronto acceso con 300 cicli): 70 bit con intervallo al contrario, segno, memoria, due fronti, una porta che è reset alto e basso, due orologi, un reset che esce da un altro guscio. 120 corse: 60 uguali fino in fondo, 60 uguali fino a una fermata per impulso di reset, 0 diverse. Il rilievo 2 è venuto da qui: per queste 120 corse ho tolto dal banco quella lettura. `--backdoor` era acceso su due chip, ma non ho letto né scritto per nome in simulazione.
- **Banchi C++** (`z/x.py`): 32 stili, con e senza tempo, 8 semi, 512 corse: 336 uguali, 176 ferme per un vero impulso, 0 diverse. Il tempo fermo è a posto.
- **Reset nello stesso istante, altre 9 forme** (`wait(q==0)`, `@(q)`, `<=`, `#0` in un `initial`, contatore che si azzera da solo): tutte ferme con il messaggio giusto.
- **Reset cambiato una volta sola dopo un `#0`** in `always @(negedge clk)`: uguale.
- **Tempo 0**, 14 banchi con ingressi cambiati al primo fronte: nessuna differenza, ma quei banchi stampavano solo il tempo 0. Dopo non ho confrontato.

## Non provato
Rocket, PicoRV32, `async_fifo`, UVM, `rifai_*.sh`, `fuzz_multi.py`, `prova_faults.py`, `prova_forms.py`, `prova_same.py` intera; accesso per nome in simulazione; `-D` e rilettura veloce (solo letti); `--fnx` con un testo v2.

## Pre-Landing Review: 2 issues (1 critical per gstack, 1 informational)
- [CRITICAL] (10/10) `lab/rtl-fpga/g1-g2/multi_clock.py`, `body()`, blocco del fronte del reset: impulso di reset con `#0` in un `always` perso in silenzio
- [INFORMATIONAL] (9/10) stesso blocco: uscita con `=` letta dal banco sul fronte del reset
- Lettori che non hanno risposto: nessuno lanciato.
- Gate edits: none: lo strumento di gstack non l'ho lanciato; a mano, i cambi a `prova_faults.py` e `prova_forms.py` aggiungono casi e non ne tolgono.

**NON PULITO**
