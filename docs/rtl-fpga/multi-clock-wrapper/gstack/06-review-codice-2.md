# Revisione gstack `review`, giro 2 del codice: guscio per reset asincrono e più orologi

Commit ef9a3523, confronto con 1a7bc3d3 (`lab`, `docs`). Skill `review` di gstack, modalità "full review" con `--all-specialists`, sola lettura.

## Esito: **PULITO** (0 critici, 0 alti; 2 medi, 0 bassi)
Nessun valore diverso dal chip senza messaggio. I due medi sono due banchi giusti che non girano con il guscio: uno si ferma con un messaggio, l'altro non si costruisce.

## Come è stata fatta
- Nella copia installata c'è un solo specialista (`cross-cutting`). Non avevo lo strumento per lanciare altre istanze: la sua lista e il passaggio "avversario" li ho fatti io, uno dopo l'altro. **Quindi qui non c'è una seconda opinione indipendente.** Saltati: telemetria, aggiornamenti, registro di gstack.
- Verilator 5.054, al massimo due lavori alla volta, tutto in `/tmp/rev-gstack-2`. Repository non toccato.

## Rilievi

### 1. MEDIO: con un orologio solo si ferma un ingresso che nessun registro legge; il piano dice il contrario
`lab/rtl-fpga/g1-g2/multi_clock.py`, `body()`: `masks = {n: -1 if ... or not m.calendar ...`. Con un orologio e un solo fronte usato (il caso più comune) la maschera è sempre -1, cioè "lo legge ogni fronte". La correzione del giro 1 vale solo con il calendario, cioè con più orologi o con tutti e due i fronti.

`PIANO.md`, Limiti: "Un ingresso cambiato con `=` nell'istante di un fronte ferma il banco **solo se** un registro o una memoria di quel fronte lo legge". Per un orologio è falso.

Chip: `q` con reset asincrono, `s <= q`, `assign y = q ^ a ^ s` (`a` non entra in nessun registro). Banco: `always @(posedge clk) a = a+1;`. Il chip dà un valore solo.
```
python3 a1.py    (chip c1, --clock clk=2)
comb_only_eq: diff=None | instants 122/2 | stop=guscio c1: the input a changes with `=` at the same
              instant as an edge of a clock: the blocks of the chip would read some the old and some the new value ... at 5
python3 a6.py    (stessa forma, due orologi, --clock ca=2 --clock cb=4@1)
e_eq: diff=None | instants 183/183 | stop=None
```
Il messaggio dice anche una cosa non vera: nessun blocco del chip legge `a`. Le prove non lo vedono: `prova_forms.py` non ha questa forma, e `fuzz_multi.py` conta "ok" un chip anche se parte delle corse si ferma.
**Correzione:** usare `m.readers()` anche senza calendario (con un orologio: -1 se un registro o una memoria lo legge, 0 se no) e aggiungere la forma a `prova_forms.py`. Oppure correggere la frase nel piano.

### 2. MEDIO: un banco costruito con `-Wall` va con il chip e non con il guscio
Il guscio legge il reset anche come dato (`fnx_s_rst_n = rst_n` al fronte) e Verilator dà l'avviso `SYNCASYNCNET`. Con `-Wall` e senza `-Wno-fatal` un avviso ferma la costruzione. `testo_sv` in `genera.py` spegne apposta gli avvisi del guscio, ma questo manca. In più l'avviso indica una riga del banco, non del guscio.
```
python3 wall.py    (un registro con `posedge clk or negedge rst_n`, banco senza avvisi)
('-Wall',) c  q 118                                   <- chip: si costruisce e gira
('-Wall',) w  the bench does not build: Exiting due to 1 warning(s)
   %Warning-SYNCASYNCNET: tb.sv:2:12: Signal flopped as both synchronous and async: 'tb.rst_n'
()         c  q 118      () w  q 118                  <- senza -Wall sono uguali
```
Il guscio a un orologio con reset sincrono (generatore di base) non dà questo avviso.
Il piano dice "le prove costruiscono anche senza `-Wno-fatal` e con `-Wall`": in `multi-clock-wrapper/` la parola `Wall` non c'è (`grep -rn Wall`), e `common.build` usa di serie `-Wno-fatal -Wno-lint -Wno-style`.
**Correzione, provata:** aggiungere `SYNCASYNCNET` all'elenco `lint_off` quando c'è `multi`. Con `verilator --lint-only -Wall` su una copia del guscio l'avviso passa da 3 righe a 0. Serve anche una prova con `-Wall`.

## Risposte alle domande
| Domanda | Risposta |
| --- | --- |
| Valore diverso senza messaggio? | Nessuno trovato |
| Ferma un banco giusto e comune? | Sì, i due medi. Le altre fermate viste sono nei limiti del piano, nel contratto §5, o corse del mio banco |
| Cambia il guscio di un chip a un orologio? | No, su 7 chip del repository; 2 di questi si fermano in tutti e due i generatori |
| Prove buone con codice sbagliato? | Sì, per i due medi. Per valori sbagliati non ho trovato casi |
| Rilettura veloce? | Giusta dove provata: stesso resoconto del confronto a caso prima e dopo sui 5 chip che arrivano in fondo |
| `-D`? | Giusto dove provato |

## Che cosa ho provato, senza differenze
- **Banchi SystemVerilog:** clock fatto con `<=` (uno e due orologi), clocking block (`#0` e `#2`), reset dentro un'espressione, reset legato a 0 o a 1, due istanze dello stesso chip con orologi diversi, fronti coincidenti, fronti e reset al tempo 0, `--threads 2`, `--public-flat-rw`, `--trace`, `-O0`. Con `--threads`, `--public-flat-rw`, `--trace` e `-O0` il mio banco a un orologio aveva una corsa a 235: lì il confronto vale fino a quel punto (50 istanti). Con `--threads 2` ho anche la corsa intera a due orologi (634 istanti).
- **Porte particolari:** 100 bit, con segno, intervallo `[0:7]`, enum di un package, uscite scritte con `=`.
- **Banco C++ con due orologi** (nel repository manca): 4 modi, 4 semi, con il tempo che avanza o fermo, 2.999 righe uguali su 2.999 in tutte le 16 corse.
- **Accesso per nome:** 9 banchi a caso con letture e scritture anche nello stesso istante del cambio di reset, e letture sul fronte (da 137 a 188 righe l'uno): porte e valori uguali. Poi 10 chip nuovi di `fuzz_multi.py` (semi 9100-9109, tutti per nome): 10 ok.
- **Forme non coperte:** orologio non dichiarato, nome sbagliato, orologio con abilitazione, orologio negato con un filo, reset interno, due reset sullo stesso registro, caricamento asincrono, `if (rst|ld)`: tutte fermate con un messaggio.
- **`-D`:** macro con `ifndef`/`define`, valore fra parentesi, `+define+`: guscio uguale al chip. Stringa, vuota e ripetuta: provato solo che il guscio si genera. Un banco senza la macro o con un altro valore non si costruisce.

## Non provato
Rocket piccolo, PicoRV32, `async_fifo`, banco UVM del sommatore, P0/P1, `rifai_g12.sh`, `rifai_uvm.sh`: sono prove lunghe, escluse dall'incarico. Non ho rilanciato nemmeno le prove del lavoro (`prova_*.py`): le ho lette, e ho usato le loro funzioni.

## Pre-Landing Review: 2 issues (0 critical, 2 informational)
- [INFORMATIONAL] (10/10) `lab/rtl-fpga/g1-g2/multi_clock.py`, `body()`, `masks`: rilievo 1
- [INFORMATIONAL] (9/10) `lab/rtl-fpga/g1-g2/genera.py`, `testo_sv()`, elenco `lint_off`: rilievo 2
- Lettori che non hanno risposto: nessuno lanciato (manca lo strumento).
- Gate edits: none: 19 righe segnalate, 13 `noqa: E402` (ordine degli import, come nel codice di prima) e 6 `[skip ci]` nei commit (il foglio dà zero macchine). Nessuna prova allentata.

Script e registrazioni: `/tmp/rev-gstack-2/*.py`, `/tmp/rev-gstack-2/*.log`, cartelle in `/tmp/rev-gstack-2/w/`.

**PULITO**
