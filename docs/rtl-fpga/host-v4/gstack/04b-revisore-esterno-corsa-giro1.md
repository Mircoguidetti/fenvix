**Esito: 0 critici, 0 alti, 3 medi, 1 bassi.** PULITO

Revisore esterno indipendente, 25/12/2026, commit 776e113a. Ho ricevuto solo i file e la domanda. Non ho letto i rapporti `04-*`. I sorgenti non sono stati toccati: prove e copie stanno in `/tmp/rev4-ext-work`.

Parole: **core vero** = `fnx4_macchina.sv` tradotto da Verilator; **modello** = la macchina di prova `machines/model.cpp`; **guasto** = una riga della libreria cambiata apposta in una copia.

## Risposta breve
- **Risultati giusti e corsa che finisce sempre?** Sì in tutto quello che ho provato, con due eccezioni che danno un errore chiaro e mai un valore sbagliato: M1 e M2.
- **Se ne accorge quando la macchina sbaglia?** Sì per gli 11 guai che il modello sa fare (lotto perso, doppio, di un'altra corsa, eccetera). Guai fra FPGA e FPGA non li ho provati.
- **Il modello è fedele al circuito?** Quasi. Nasconde due cose: un resto della corsa prima che il core vero non azzera (M1) e i crediti che partono solo con `flush` (M3).

## Che cosa ho verificato
- Letti per intero: `run.c`, `places.c`, `backend.c`, `common.c`, `internal.h`, `include/`, le modifiche al caricatore (2dfef172..e3dac028), `model.cpp`, `chip.py`, `runs.py`, `pico.py`, `faults.py`, `hooks.c`; ISA v4 §2.6, §5, §6; `SCAMBIO.md`; `PIANO.md`; `fnx_backend.h`; `fnx4_macchina`, `fnx4_passo`, `fnx4_consegna`, `fnx4_raccolta`; `motore4.cpp`.
- **Una macchina mia:** la libreria com'è, sopra 1-3 core veri in Verilator, con un trasporto scritto da me. A caso: ritardi fino a 2.000 cicli, una FPGA fino a 66 volte più lenta, anelli verso l'host e verso le FPGA quasi pieni (anche un lotto solo), porte che dicono di aspettare, righe di lotti diversi mescolate, una coda per mittente o una per lotto, host svelto o lento. Cinque misure di core. Le sequenze sono quelle di `chip.Scenario`: corse nei tre modi, fermate, depositi, fotografie, ripristini, caricamenti, cambi di programma, errori del banco, j oltre 2^32 e vicino a 2^64, numero di corsa che fa il giro, programmi senza ingressi e senza uscite. **740 sequenze giuste su 740** con almeno un ciclo in più per ogni accesso ai registri; senza, 102 su 103 (quella sbagliata è M1).
- Il conto a mano dei posti: un ciclo in arrivo è al più 16 + Q − 1 = 19 oltre l'ultimo consegnato, e i posti sono 32. Con 20 posti le prove passano, con 19 no: il conto torna.

## Che cosa NON ho verificato
- `cl.c`, `aws.c` e la F2 vera: fuori da questo giro. La CL intera del commit 081210cf l'ho usata solo per pesare M1.
- Il firmware intero di PicoRV32: ne ho rifatti 60.000 cicli su 621.533.
- `runtime-host/`: letto `run.c`, non cercati errori lì.
- `faults.py`: rifatti i 41 guasti della prova `runs`; non i 12 della prova `loader`.
- Lotti persi o doppi **fra due FPGA**: non provati. Un doppione lì l'host non può vederlo, lo deve fermare lo scambio (`SCAMBIO.md` §4).

## Rilievi

### M1 (MEDIO): dopo un programma che non manda lotti, il primo caricamento del programma nuovo parte sporco
**Dove:** `src/backend.c`, `program()`: `if (v->clean && v4_drain(v)) v->clean = 0;`. Se i conti sono a zero, la macchina è creduta pulita e non si fa `reset`. La causa è nel core, `core-v4/rtl/fnx4_raccolta.sv`: il conto `rel` (3 bit con segno) sale a ogni periodo e scende solo quando finisce un giro di passi. Con 0 passi di raccolta non scende mai, e si azzera solo con `rst` o all'avvio di una corsa (`prep_inizio`). ISA §5.6 per caricare chiede solo il trasporto vuoto, quindi il core non rispetta il contratto e la libreria si fida.

**Che cosa succede:** il programma A non manda lotti e la sua ultima corsa è di N cicli, con N mod 8 = 1, 2 o 3: `rel` resta maggiore di 0. Quando il caricatore di B scrive il registro 14 (passi della raccolta), la raccolta parte **a motore fermo**, toglie valori da code vuote (errore 0x40) e manda lotti falsi.

**Prova** (core vero, A = `counter`, B = `wide input and output` di `chip.small()`):
```
A runs 1, latency 0: B (7, 'run: FPGA 0, batch 1: it is of run 1, this is run 2'), resets 1
A runs 2, latency 0: B (7, ...)     A runs 3, latency 0: B (7, ...)
A runs 4 ... 8, latency 0: B (0, 'ok'), resets 1
A runs 9, latency 0: B (7, ...)
A runs 1, latency 1, 2, 3, 5, 10, 50: B (0, 'ok'), resets 2
```
Con più FPGA, i lotti falsi della FPGA 0 entrano in un'altra FPGA che non ha ancora le tabelle, e questa rende crediti a FPGA che non esistono (sequenza 30059):
```
!! FPGA 2 gives a credit to FPGA 60, batch 55557, state 0, time 252807
[errors 40 read at time 254524]   [reset]
```
Sulla **CL intera** (commit 081210cf, solo per pesare il rilievo): con N = 1, 2, 3, 9 il caricamento di B fa un `reset` in più, con N = 4 e 8 no; B è sempre giusto.

**Perché MEDIO e non ALTO:** l'errore è rumoroso, mai un valore sbagliato. Sulla CL ogni accesso ai registri dura più cicli, quindi `load_once` legge lo 0x40, fa `reset` e ricarica. La corsa fallisce solo con una porta che fa un accesso per ciclo. Però oggi funziona perché il secondo tentativo copre il primo, e nessuno lo sa.

**Correzione:** in `program()` fare sempre `reset` quando si cambia programma (`v->clean = 0;` al posto dello svuotamento). Provata su una copia: tutti i casi qui sopra tornano `ok`. A chi tiene il core va segnalato `rel`: deve restare fermo quando `n_passi` è 0. Il modello dovrebbe fare lo stesso scherzo, così la prova 2 lo vede.

### M2 (MEDIO): tempo massimo scattato per sbaglio se il processo dell'host resta fermo più di `wait_ns`
**Dove:** `src/run.c`, `look()`, r. 203-204, insieme all'ordine del giro in `all_of_it()`. Si guardano gli anelli, poi i registri. Se fra le due cose il sistema ferma il processo per più di 2 s (Ctrl-Z, macchina virtuale sospesa, debugger), al risveglio il tempo è scaduto e i registri sono uguali all'ultimo sguardo: la corsa muore **senza riguardare gli anelli**, dove il lotto intanto è arrivato. Il contratto (`fnx_v4.h`, `PIANO.md` §4.6) dice che il tempo scatta solo se non arriva nessun lotto.

**Prova** (core vero, tempi realistici: 1 µs per registro, 1-2 µs di viaggio; il processo si ferma **una volta** per 3 s in un momento a caso della corsa):
```
held:      92 corse giuste, 3 con ETIMEOUT      reactive: 98 giuste, 2 con ETIMEOUT      streamed: 94 giuste, 0
```
Con fermate frequenti falliscono 19 sequenze su 40; le stesse senza fermate: 40 giuste su 40. Un testo tipico: `nothing moves, no error; state/j/t: s/22/0`, cioè macchina ferma e corsa già finita.

**Conseguenza:** circa 2 corse su 100 fra quelle in cui il processo si ferma più di 2 s. La corsa si perde e serve un caricamento. Nessun valore sbagliato.

**Correzione:** quando il tempo scade, fare ancora un giro intero (anelli, crediti, registri) e dare l'errore solo se anche quello non muove niente. Provata su una copia (un contatore `late`, 4 righe): 0 errori su 293 corse fermate, e 40 sequenze giuste su 40.

### M3 (MEDIO): il modello non vede se la libreria dimentica `flush`
**Dove:** `machines/model.cpp`, `p_give_back` e `p_flush`. Il contratto (`include/fnx_port.h`) dice che `flush` fa partire i crediti che nessun lotto ha portato. Nel modello il credito parte da solo in `p_give_back`, e `p_flush` non fa niente.

**Prova:** tolte da una copia di `run.c` tutte e due le chiamate a `flush`:
```
runs.py, 1.000 sequenze sul modello:                       RIGHT
core vero, crediti fermi fino a flush o a un lotto:        DIFFERENT ... nothing moves, no error; state/j/t: r/1/66 r/1/0
core vero, stesso trasporto, libreria del commit:          20 sequenze, RIGHT
```
**Conseguenza:** la libreria è giusta. È la prova che non la difende: chi toglie `flush` domani vede tutto verde, e con un trasporto che segue il contratto la macchina si blocca.

**Correzione:** nel modello tenere i crediti da parte finché arriva `flush` o un lotto per quella FPGA, e aggiungere due guasti a `faults.py` (niente `flush` in corsa, niente `flush` nello svuotamento).

### B1 (BASSO): la regola della fine corsa non è fra i guasti, e la prova corta non la vede
**Dove:** `tests/faults.py`; regola in `run.c` r. 197, voluta da `PIANO.md` §4.4: guardare j **e** stato, perché "un avvio non ancora arrivato sembra una corsa finita".

**Prova:** cambiato `if (done != r->end || x[0] != V4_STOPPED)` in `if (x[0] != V4_STOPPED)`:
- le 160 sequenze che `faults.py` usa per ogni guasto: `RIGHT`, cioè non visto; 1.000 sequenze: visto da **una** (la 617);
- un programma fatto apposta (la FPGA 0 manda un'uscita, la FPGA 1 non manda niente a nessuno), corse da 1 ciclo: 98 macchine su 300 leggono uno **stato sbagliato senza errore**. La libreria del commit: 300 giuste su 300.

**Conseguenza:** il codice è giusto, la rete di sicurezza ha un buco proprio sulla regola che evita un errore silenzioso.

**Correzione:** aggiungere quel programma a `chip.small()` e il guasto alla lista.

## Provato e non è un rilievo
Questi guasti miei non cambiano il risultato, quindi è normale che nessuna prova li veda: 20 posti invece di 32; credito lontano reso un ciclo dopo; il tempo del banco non tolto in `deliver` (lo rimette il giro). Altri quattro non li ha visti `runs.py` e non li ho approfonditi: stato letto prima di j, la FPGA più avanti al posto della più indietro (programmi senza uscite), finestra dei cicli più larga di uno, errori non letti alla fine del caricamento.

## Che cosa ho fatto girare
| Prova | Risultato |
| --- | --- |
| `make` (con `-Werror`) | giusto |
| `make_isa_table.py --check`; `loader.py --only edges storms machine` | giusto (`RIGHT`) |
| `runs.py`, 100 sequenze dalla 50000 | `RIGHT` |
| `runs.py`, 1.000 sequenze dalla 0 | `RIGHT` |
| `runs.py` con AddressSanitizer e UBSan, 60 sequenze dalla 70000 | `RIGHT` |
| `pico.py --cycles 60000` | `RIGHT`: immagine, 169 nomi, uscite e stato uguali all'interprete |
| `faults.py --only runs` | 41 visti su 41 |
| 18 guasti miei con `runs.py`, 160 sequenze l'uno | 8 visti; dei 10 non visti, 3 stanno in M3 e B1, gli altri 7 sono qui sopra |
| Libreria sul core vero, accessi con almeno un ciclo in più, 5 misure | 740 sequenze giuste su 740 |
| Libreria sul core vero, un accesso per ciclo | 102 giuste su 103 (la sbagliata è M1) |
| Cambio di programma sul core vero (15 casi) | 4 corse fallite (M1); con la correzione 0 |
| Cambio di programma sulla CL intera (9 casi) | tutti giusti, 6 con un `reset` in più (M1) |
| Processo fermo una volta per 3 s | 5 errori falsi su 289 corse fermate (M2); con la correzione 0 su 293 |
| `runs.py`, 1.000 sequenze, libreria senza `flush` | `RIGHT`: il guasto non si vede (M3) |

Due prove lunghe sul core vero si sono interrotte: il mio banco non accettava i crediti a FPGA inesistenti di M1. Corretto il banco, le ho rifatte: giuste.
