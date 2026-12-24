# Revisore esterno, pezzo 1, giro 1 (24/12/2026)

Commit letto: `2c761d25`. Ho ricevuto solo i file e la domanda; non ho letto gli altri rapporti di questa cartella.
Prove fatte in `/tmp/review-e`, con Verilator 5.054; nel repository ho scritto solo questo file.

**In breve:** nel circuito non ho trovato errori. Ho trovato 4 difetti nelle prove: 1 medio e 3 bassi. Il medio va corretto prima di fidarsi dei numeri "guasti visti".

| Voto | Quanti |
| --- | --- |
| CRITICO | 0 |
| ALTO | 0 |
| MEDIO | 1 |
| BASSO | 3 |

## Rilievi

### 1. MEDIO: un circuito che non compila conta come "guasto visto"
**Dove:** `lab/rtl-fpga/cl-v4-exchange/run_faults.py:97-102`, `run_tests.py` gruppo `no rst`, `exchange-shell/tests/cores.py` (funzione `one`, usata da `bench/cl_cores.py`).

`run_faults.py` promette: "A copy that no longer builds does not count as seen". Riconosce una compilazione fallita cercando `%Error`, `does not build` o `error:` nella prima riga `WRONG` e in stderr. Ma la libreria della CL si compila con `rtl4._esegui`, che dice `verilator fallito:` e va a capo: nella prima riga nessuna di quelle parole c'è, e stderr è vuoto.

**Prova A,** guasto con un errore di sintassi nel top (`logic [31:0] tx_k, rx_k; THIS IS NOT SYSTEMVERILOG`), prova `mirror:0`:
```
(True, 'mirror 0: RuntimeError: verilator fallito:')      <- True = "visto"
```
**Prova B,** cambia solo un commento del top, e i file di AWS mancano (`AWS_FPGA_CL` su una cartella vuota):
```
mirror:0 (True, 'mirror 0: RuntimeError: verilator fallito:')
sizes:0  (True, 'sizes 0: RuntimeError: verilator fallito:')
large:0  (True, 'large 0: RuntimeError: verilator fallito:')
```
**Prova C,** i comandi veri, con i file di AWS mancanti: non si costruisce niente e tutto risulta a posto.
```
$ AWS_FPGA_CL=/tmp/review-e/empty run_faults.py large
3 faults as they should be of 3, part 0/1, 8 s
$ AWS_FPGA_CL=/tmp/review-e/empty run_tests.py "no rst"
ok    fault, no rst: 8 times seen, 0 not
ALL PASSED, part 0/1: no rst, 4 s
```
**Quanto pesa oggi:** ho passato a `verilator --lint-only` tutti i 152 guasti della lista: il testo da cambiare c'è una volta sola in tutti, e nessuno dà errori. Quindi nessun guasto della lista è scritto male. Resta scoperto un problema della macchina che fa le prove (file mancanti, memoria finita, compilatore ucciso): diventa "visto".

**Correzione:** in `bench/cl_cores.py` dare agli errori di costruzione un tipo o un testo proprio (per esempio `does not build`) e rifiutarlo in tutti i posti dove una prova *deve* fallire: `run_faults.py`, `no rst`, `full no rst`. In più, `run_faults.py` lanci prima le stesse prove sulla copia **senza guasti**: devono passare.

### 2. BASSO: nessuna prova vede se 0x30 azzera anche registri del ponte
**Dove:** `docs/rtl-fpga/cl-v4-exchange/PIANO.md` §2 ("A 1 tiene in reset la macchina v4, non il ponte e non lo scambio"); `bench/reset_bench.cpp` (non rilegge mai 0x10-0x24 né 0x0C).

Il circuito è giusto. Però due guasti messi da me in `rtl/fnx4_cl.sv` passano:
```
M2: 0x30 clears the indirect registers of the bridge  -> (False, 'every test passes')
    prove: reset bridge mirror:0 commands:0 commands:1 full:0 full:8 full:10 crashes
M3: 0x30 clears the word counter (0x0C)               -> (False, 'every test passes')
    prove: reset mirror:0 full:0 full:8
```
0x0C conta: l'host lo usa per sapere se le scritture BAR4 sono arrivate (`CL.md`, regola 9). Lo stesso guasto sullo scambio (`.rst_n(rst_n_qq && !u_fnx.rst_core)`) invece si vede, con `full:0`.

**Correzione:** in `reset_bench.cpp` tenere una copia di 0x10, 0x14, 0x18 e 0x0C, e confrontarla quando si rileggono; aggiungere i due guasti alla lista.

### 3. BASSO: "senza `rst` deve fallire per il motivo giusto" è più largo del piano
**Dove:** `bench/cl_cores.py`, funzione `one`, ramo `full no rst`; `PIANO.md` §4, prova 4: "vale solo se all'host arriva davvero un lotto o un credito vecchio, non se la macchina è solo rimasta ferma".

Il codice accetta anche `the transport does not empty`, `machine stuck`, `errors` e simili quando la macchina non era ferma. **Prova,** tutti i 16 casi:
```
0, 1, 2, 3, 6, 7:  the transport does not empty         <- contati come "visti"
4, 5, 8-15:        OLD TRAFFIC: 1-42 messages after the turn-on
```
Cioè 10 casi su 16 provano quello che il piano chiede, 6 no. I 10 bastano per la regola 7 (8 sono a macchina ferma), e il programma stampa i due conti separati. Ma "16 visti" non è la frase del piano.

**Correzione:** contare come prova solo i casi con traffico vecchio e dire a parte gli altri 6, oppure cambiare la frase del piano.

### 4. BASSO: `make_rtl.py --check` non parte per primo in tutte le prove
**Dove:** `PIANO.md` §1 ("tutte le prove lo lanciano per primo"); `run_tests.py` lo fa solo se si chiede il gruppo `check`, o dentro `lint`.

**Prova,** in una copia con `core-v4/rtl/fnx4_macchina.sv` cambiato:
```
$ make_rtl.py --check      core-v4/rtl/fnx4_macchina.sv has changed since these tests
$ run_tests.py port        ok    the host port of the machine: ...
                           ALL PASSED, part 0/1: port, 11 s
```
Su GitHub il controllo gira in una macchina su 12 (`github/run.txt`, riga `check lint ...`), quindi nell'insieme un cambio si vede. Un gruppo lanciato da solo invece non avvisa.

**Correzione:** chiamare `make_rtl.check()` all'inizio di `main()`, o cambiare la frase.

## Che cosa ho provato senza trovare errori
**Con prove eseguite**
- Scambio pieno e regola 7 con il `rst`: semi 0, 1, 8, 9 e 10: 5 giusti su 5.
- Reset con 0x30 in mezzo a una corsa su **8 × 8 core, L 14** (le prove del lavoro lo fanno solo su macchine piccole): 12 volte con una FPGA e 6 con due, in momenti a caso; poi ricarica, 2 Vcycle e confronto dello stato intero con il modello. Tutte giuste.
- Maschera delle memorie fermata al top o al ponte (non è nella lista dei guasti): `sizes:0` la vede in tutti e due i casi.
- Reset dello scambio legato per sbaglio a 0x30: visto da `full:0`.
- `no rst`, 8 semi a file presenti: falliscono tutti per il trasporto o la macchina (`one credit too many`, `machine stuck`, `does not empty`), non per la compilazione.

**Leggendo il codice, ciclo per ciclo**
- Gara fra 0x30 e le richieste in viaggio: con 0x30 scritto al ciclo c, la macchina vede il reset a c + 2 e può perdere solo le richieste degli ultimi cicli; il bit 4 copre da c − 7 a c, quindi avvisa sempre, al più una volta di troppo. All'uscita dal reset la prima richiesta dopo lo 0 passa.
- I due guasti dichiarati "non cambiano niente" (`SAME`): il motivo scritto è giusto. Per la richiesta dello stesso ciclo vale anche per l'ultima parola di una battuta, perché quelle prima sono ancora in `h_in_viaggio`.
- Letture e scritture PCIS aperte durante il reset: il ponte aspetta un numero fisso di cicli, non `h_ack`, quindi finiscono sempre. Lo stesso per l'OCL verso i registri dei core.
- Traffico dello scambio durante il reset dei core: a scambio spento `rx_v`, `cred_v`, `tx_pronto` e `cr_pronto` sono 0 (contratto, regola 7). Con lo scambio acceso si perderebbero lotti senza avviso: il piano lo dice, ed è una regola per l'host.
- Collegamenti del top: quelli della tabella di `exchange-shell/RISULTATI.md` §4.
- Workflow: parte solo da un push su due rami del repository, non da pull request di estranei; permessi di sola lettura, nessun segreto, nessun artefatto. Il comando preso da `run.txt` lo può cambiare solo chi può già fare push. Al massimo 6 macchine insieme.

## Che cosa non ho fatto
- Non ho rifatto le serie intere (271 programmi, 152 guasti simulati, `prove_ponte.py` completo): girano altrove. Il loro esito qui non è verificato.
- Non ho controllato la tabella gruppo per gruppo di `prove_cl4.py` (prova di chiusura 3) né l'elenco dei cambi da riportare (prova 7): in questo commit non ci sono ancora, e vanno in `RISULTATI.md`.
- Clock, spazio e shell vera: non verificabili qui.

PULITO
