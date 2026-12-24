# Quali lavori possono partire adesso

**Ora del controllo: 23/12/2026, dalle 23:33 UTC. Ramo `claude/agenti` al commit 5c461773.** Il giro prima (21:46 UTC) è in `GIRO-1-ore-2146.md`: **chi arriva qui da `exchange-shell/PIANO.md` ("punto 3"), da C2 o dalla traduzione di `runtime-host` legga quello**, i numeri dei punti qui sono cambiati.

**In breve: adesso può partire un lavoro solo, piccolo: tre correzioni ai testi che non cambiano nessuna decisione. Altri tre hanno i file liberi, o li avranno fra poco, ma vogliono un sì di Mirco: la traduzione dello scambio (quando chiude il collegamento fra FPGA), le soglie per 5,5x, Dhrystone e CoreMark. Il resto aspetta un lavoro in corso, la sintesi o Mirco.**

È solo un controllo: niente lanciato, misurato o messo sul ramo. Etichette: MISURATO, STIMATO, DICHIARATO (dai thread), RIPORTATO. "g" = giorni da senior del piano. Righe del piano = `docs/rtl-fpga/PIANO-v4.md`.

**Regola usata.** Un lavoro parte solo se: gli ingressi sono sul ramo; nessuno cambia i file che scrive; quelli che legge sono fermi o a un commit fissato; non è già fatto; non chiede spese o scelte aperte. Un lavoro nuovo, non scritto nel piano del weekend, vuole anche un sì chiaro di Mirco. Nel dubbio aspetta.

## Chi sta lavorando adesso (DICHIARATO dai thread, 23:33 UTC)

| Lavoro | File che cambia | A che punto è |
| --- | --- | --- |
| Compilatore v4, prima parte | `compilatore-v4/` | guasti a macchina, 1.750 su 3.162; poi un altro giro di revisione |
| Corsia C2, con C4 e C5a | cartelle sue, non ancora sul ramo | guasti a macchina, 500 su 1.141; poi giro 2 |
| Collegamento diretto fra FPGA | `exchange-shell/` e il suo workflow | sul ramo; guasti e revisione finale |
| UVM G1-G2 | `g1-g2/` | correzioni del giro 28 |
| Traduttore | `traduttore-radice/` | ultimo stato alle 21:17; al lavoro alle 23:31 |

Finiti dopo il giro prima: traduzione di `runtime-host`, `riscv-tests-pico`, `cocotb-k0`.

## SÌ

### 1. Tre correzioni ai testi che non cambiano decisioni: SÌ, adesso
- **Non è un lavoro nuovo:** le correzioni le chiedono già `RISULTATI-scambio.md` §6 ("Da aggiornare da chi li tiene"), `CONFRONTO-D4.md` r. 131 e `CONTROLLO-WEEKEND.md` r. 106.
- **Perché può partire:** nessuno dei lavori in corso cambia questi tre file, e gli ultimi thread che li scrivevano hanno chiuso. La riga di `CLAUDE.md` era già assegnata al coordinatore in `CONTROLLO-WEEKEND.md`, "I motivi".
- **Scrive:** `PIANO-v4.md`, `core-v4/CONFRONTO-D4.md`, `CLAUDE.md` (una frase). **Legge:** `scambio-pcim/RISULTATI-scambio.md`, `exchange-shell/PIANO.md`.
- **Attenzione:** `core-v4-shell/regola.py` (r. 307-311) controlla che una frase stia parola per parola in `PIANO-v4.md` e in `CONFRONTO-D4.md`: non si tocca.
- **Il piano lo cambia solo il coordinatore** (`CONTROLLO-WEEKEND.md` r. 47): quindi lo fa lui, o un thread su suo incarico, uno solo.
- **Dove gira:** contenitore di Claude. **Stima:** meno di 1 ora con la revisione (STIMATO). Non accorcia la fine: evita che qualcuno legga un numero vecchio.

## FILE LIBERI, MA SERVE UN SÌ DI MIRCO

### 2. Traduzione in inglese di `scambio-pcim`, quando chiude il collegamento fra FPGA
- **Perché non adesso:** `exchange-shell/tests/patches.py` copia i banchi di `scambio-pcim` e li cambia cercando pezzi di testo precisi; la sua parte host usa i nomi di `fnxs_host.h`. Tradurre adesso rompe le prove che stanno girando.
- **Perché subito dopo:** poi non lo tocca nessuno fino all'innesto, che aspetta la sintesi. L'innesto nasce così sui nomi inglesi.
- **Scrive:** `scambio-pcim/`, `exchange-shell/` (nomi usati di `scambio-pcim`) e i riferimenti nei loro documenti. **Legge:** `core-v4/` e `core-v4-shell/rtl/`, senza cambiarli.
- **Grandezza:** circa 3.250 righe in 16 file. **Stima:** 2-3 ore (STIMATO; i tre pezzi di stasera, circa 6.500 righe, sono durati 1 ora e 50, dagli orari del thread). Prove da rifare: 11 minuti più 25 di guasti per lo scambio (MISURATI), più quelle di `exchange-shell`.
- **Dove gira:** contenitore di Claude; le pagine grandi vere su GitHub, con il workflow che c'è già.
- **Perché serve un sì:** la regola generale c'è (un pezzo alla volta, quando chiude: istruzioni del progetto e chat del 23/12, 16:33-16:35 UTC), ma un sì a questo pezzo non l'ho trovato, e il piano del weekend non lo nomina. Se il coordinatore ce l'ha, parte appena chiude il collegamento.
- **Il push fa partire la prova delle pagine grandi su GitHub** (`exchange-shell.yml`, sui file di `exchange-shell/host/`): macchine gratuite, permesso dalla regola "Dove gira il lavoro" e dal piano di `exchange-shell` §4.

### 3. Soglie di clock per 5,5x nel piano
- **Che cos'è:** `PIANO-v4.md` r. 46 e 474 e `CONFRONTO-D4.md` §5 dicono ancora 3 volte e 140 MHz. Il conto è già fatto: per 5,5x lr10 a 266 core, caso pesante e senza corsia, vuole 165-298 MHz con la v4 (309 con il programma più lungo del 7 %) e 170-292 con la B (STIMATO, stesse formule di `conti-d4/lr10_vero.py`).
- **Perché serve un sì:** alle 16:08 UTC di oggi è partito senza chiedere un thread quasi uguale ("Allineare il piano all'obiettivo 5x") e Mirco l'ha fatto cancellare. In più c'è una scelta vera: se le 30 sintesi partono con la soglia di 3x o con quella di 5,5x.
- **Da dire a Mirco insieme alla domanda:** nel caso peggiore 5,5x vuole più dei 250 MHz che possiamo avere. Con 266 core e senza corsia non è quindi garantito: contano gli invii anticipati, O8 a 331 core e la corsia, che sono già nel piano.
- **Fretta:** nessuna. La sintesi di prova si lancia uguale, e `PIANO-sintesi-v4.md` r. 151 dice già che per vendere serve 5,5.
- **Stima:** 1 ora (STIMATO). Va in fila dopo il lavoro 1, perché scrive gli stessi file.

### 4. Dhrystone e CoreMark su PicoRV32, sul modello
- **Che cos'è:** il pezzo dopo dei test RISC-V (r. 595). `$display` non serve: i programmi scrivono a 0x10000000, che il banco legge già. I sorgenti di Dhrystone stanno nel repository di PicoRV32 al commit che usiamo (controllato: `dhrystone/dhry_1.c`, `stdlib.c`, `testbench.v`). CoreMark va preso dal suo repository: non controllato.
- **Perché serve un sì:** `CONTROLLO-WEEKEND.md` lo mette dopo la seconda parte del programma host.
- **Il mio consiglio: non adesso.** Il chip è già uguale a Verilator per 621.533 cicli e su 45 programmi, e non aiuta il 5,5x.
- **Scrive:** solo una cartella nuova, `fase5/benchmarks-pico/`. **Legge:** `fase5/riscv-tests-pico/`, `fase1` e `fase2` al commit 83607f9c. **Dove gira:** contenitore. **Stima:** 2-3 ore (STIMATO).

## NO

| Lavoro | Che cosa manca |
| --- | --- |
| Compilatore, seconda parte: lotti e ordine degli invii; poi resto di O8 | chiude la prima parte; stesso thread, stessi file. Parte da sé |
| Compilatore: `XRCV`, formato v4, prove sul circuito | il risultato della sintesi; con la B si buttano circa 2,5 g (STIMATO) |
| C4, C5a | già in corso dentro C2 |
| Corsia C5b, poi C6 e C7 | C1-C5a chiusi, scelta fra v4 e B, compilatore per 8 FPGA; per C7 il sì di Mirco |
| UVM G3 e G4 (con P0 e P1) | chiude G1-G2; stesso thread |
| U3, U4, U5b, U5 con il guscio, U5c parte 2, G5, pacchetti UVM, P2, P3, guscio con più clock | G4, stessi file di UVM; G5, P2 e P3 anche un sì; U5c parte 2 anche G5 e una correzione del convertitore |
| cocotb K2; nuova corsa di K1 | G3; G3 e G4 |
| Innesto del traduttore in `converti.py`; patch "Sì, push adesso" | il traduttore finito e il sì di Mirco; la patch serve solo se il traduttore non riesce |
| Collegamento dello scambio nella CL, memorie nelle URAM, clock più lento | il risultato della sintesi, poi uno alla volta: correzione, collegamento (anche con le URAM), clock |
| Lavori della sola strada B: registro sul filo lento e scambio veloce nel core di oggi, "corri da solo" | servono solo se la sintesi dice B |
| Programma host, seconda parte | il risultato della sintesi: quello che resta sono i pezzi solo v4 (`DOPO-parte-v4.md`) |
| Test RISC-V su Rocket, `$display`, `$finish` | la seconda parte del programma host. In più ogni test vuole un Rocket nuovo costruito con Maven, che stasera rispondeva 429 (DICHIARATO, `revisione-uvm/REVISIONE.md`) |
| Gemmini rimisurato (N6a), limiti su Gemmini (N6c) | il compilatore v4 finito, se no si rifà |
| Sintesi di prova della v4 | è pronta: la lancia Mirco, dal 24/12 sera. Non è un lavoro da thread |
| Sintesi di lr10, 30 sintesi, 8 FPGA, prove su FPGA, N2, N7, N8, fasi 4-6, N9 | scelta della strada, sintesi prima, o una spesa |
| Unire `CORSIA-v4.md` in `ISA-v4.md` | C2 la legge, e la v4 non è confermata |
| `ISA-v4.md` §8, larghezza delle costanti nei `derivati` | è una regola nuova in un contratto: vuole una revisione nuova (4.3) e l'avviso a chi lo usa (r. 204-207), e C2 e il compilatore ci stanno lavorando sopra. Si fa quando chiudono, prima che il compilatore scriva i `derivati` |
| Pagina Simulation del sito | Mirco deve guardare la bozza. Non è un lavoro da lanciare |

**Le altre traduzioni**

| Pezzi | Perché no |
| --- | --- |
| `corsia-v4`, `corsia-calendario`, `corsia-lr10` | C2 li usa; dopo, insieme al codice di C2 |
| `compilatore-v4`, `quota-scambio`, `o8-memorie`, `lr10-fnxir` | in lavoro, o usati dal compilatore (`percorsi.py` r. 19, `tempi.py` r. 14, `prove.py` r. 1269) |
| `core-v4`, `core-v4-shell`, `isa-v4` | li cambia la correzione dopo la sintesi, li leggono C2 e il collegamento |
| `fase1`, `fase2`, `fase3`, `fase3a`, `g0-u0`, `g1-g2`, `traduttore-radice`, `n4-memoria`, `n5-clock`, `luce-giro4` | in uso, anche dai comandi della sintesi (`core-v4-shell/aws/lancia.sh` r. 29) e dal traduttore; per ultimi |
| Tre studi chiusi: `riporti-corsia`, `divisione-urgenti`, `luce-giro5-ia` | nessun programma li legge, quindi i file sono liberi. Ma non sono codice del prodotto, e dopo la traduzione vanno rifatte misure già chiuse. Prima del lancio Mirco sceglie: tradurli o toglierli dal repository. Non serve deciderlo adesso |
| Le altre cartelle di `lab/rtl-fpga/` (`gemmini`, `mercato`, `idee-fable`, `script`, `testbench-clienti`, `verilator-veloce`...) | studi, misure e strumenti: chi li legge non l'ho controllato una per una. Stessa scelta degli studi chiusi, prima del lancio |

## Testi di incarico pronti

### Lavoro 1
> Correggi tre testi sul ramo `claude/agenti`, senza cambiare nessuna decisione. Prima leggi `/mnt/project-files/lavori-lanciabili/sera-23-12/LAVORI-LANCIABILI-23-12-SERA.md`, lavoro 1.
> 1. Costo dello scambio, `docs/rtl-fpga/PIANO-v4.md` r. 472 (e r. 55, "da costruire") e `docs/rtl-fpga/core-v4/CONFRONTO-D4.md` r. 88 e 112. I 5 g sono il solo modulo, ed è fatto. L'innesto è di altri 2 g, di cui 1 è in `exchange-shell/` (`exchange-shell/PIANO.md`). Non cambiare i totali (28 / 31 / 35,5): sono la stima del giorno del confronto. Aggiungi accanto una nota che dice questo e che i 2 g sono uguali nelle tre strade, quindi il confronto non cambia. `CONFRONTO-D4-stime.md` resta com'è, è storia.
> 2. Costo del ritorno alla strada B, `PIANO-v4.md` r. 479-481. Con la correzione e con l'eccezione della porta dell'host le sintesi di prova possono essere tre, non due: fino a tre volte 9-20 €. Restano dentro le 5 approvate, ma il tetto è 75 € in tutto: se si supera, serve un altro sì di Mirco.
> 3. `CLAUDE.md` r. 56: togli "Se dopo 5 giri non è ancora pulito, mi fermo e lo dico a Mirco con i rilievi che restano" e metti la regola di Mirco del 23/12 con le parole delle istruzioni del progetto, voce "QUANTI GIRI DI REVISIONE". Se quella voce non la vedi, salta il punto e dillo.
> Non toccare: la soglia di 140 MHz e l'obiettivo di 3 volte (aspettano un sì di Mirco); la frase "Una sola eccezione…", che `core-v4-shell/regola.py` cerca parola per parola; `PIANO-sintesi-v4.md`; i contratti. Alla fine fai passare `documents_agree()` di `regola.py`. Revisione gstack `review` completa e revisore esterno. Prima del push `git pull`; se c'è un conflitto, fermati e avvisa il coordinatore. Niente spese, niente altri file.

### Lavoro 2, solo dopo un sì di Mirco e quando il collegamento fra FPGA ha chiuso
> Traduci in inglese `lab/rtl-fpga/scambio-pcim/`, con lo stesso metodo di `docs/rtl-fpga/runtime-host/PIANO-traduzione.md`: solo nomi, commenti e messaggi, comportamento identico. Prima controlla che il thread "Preparare il collegamento diretto fra FPGA" abbia chiuso e parti dal suo ultimo commit.
> Aggiorna insieme `lab/rtl-fpga/exchange-shell/`: `tests/patches.py` cerca pezzi di testo dentro i banchi di `scambio-pcim`, la parte host usa i nomi di `fnxs_host.h`, `run_tests.py`, `tests/cores.py` e `rtl/exchange_shell.sv` (porte legate per nome) usano nomi dello scambio, e il workflow `exchange-shell.yml` ne nomina la cartella. I nomi che vengono da `core-v4/` e `core-v4-shell/` restano com'erano: quelle cartelle non si toccano. La cartella `scambio-pcim` non cambia nome.
> `guasti.py` mette i guasti cercando testo: i guasti devono restare gli stessi, uno per uno. Prima e dopo, sulla stessa macchina: tutte le prove e i 137 guasti dello scambio, `run_tests.py` e `run_faults.py` di `exchange-shell`. In `SCAMBIO.md` §5, registro 3, bit 2, aggiungi la nota chiesta da `exchange-shell/RISULTATI.md` §4. Il push fa partire la prova delle pagine grandi su GitHub: deve passare, e si legge dalle righe stampate. Aggiorna i nomi citati in `SCAMBIO.md`, `PROGETTO-scambio.md`, `RISULTATI-scambio.md` e nei documenti di `exchange-shell`; i rapporti in `gstack/` restano com'erano. Codice in inglese, documenti per Mirco in italiano. Revisione gstack e revisore esterno. Niente spese.

### Lavoro 3, solo dopo un sì di Mirco e dopo il lavoro 1
> Metti l'obiettivo di 5,5x in `docs/rtl-fpga/PIANO-v4.md` (r. 46 e 474) e in `docs/rtl-fpga/core-v4/CONFRONTO-D4.md` §5: 3x = il motore funziona, 5,5x = si va live, 10x = si vende a tanti. Accanto ai 140 MHz, che valgono per 3x, scrivi i clock per 5,5x rifacendo il conto di `conti-d4/lr10_vero.py` con 5,5 al posto di 3, in Python e in awk, in file nuovi. Cambia anche la formula: (VCPL + 707) / 29,6 vale per 3x; per 5,5x il divisore è 13,2 (19,61 µs meno 6,38). Rileggi anche le righe 49, 57 e 471 del piano, che parlano di 3 volte. Scrivi che nel caso peggiore servono più di 250 MHz e che cosa lo abbassa. Usa la soglia delle 30 sintesi che ha scelto Mirco. Non toccare la frase che `core-v4-shell/regola.py` controlla, né `regola.py`, né `PIANO-sintesi-v4.md`. Revisione gstack e revisore esterno.

### Lavoro 4, solo dopo un sì di Mirco
> Fai girare Dhrystone e CoreMark su PicoRV32 sul modello del motore, contro Verilator ciclo per ciclo e poi senza Verilator, come in `lab/rtl-fpga/fase5/riscv-tests-pico/`. Cartella nuova `lab/rtl-fpga/fase5/benchmarks-pico/`, codice in inglese. Usa il chip `muldiv` di quel lavoro, perché i programmi vogliono moltiplicazioni e divisioni. `fase1`, `fase2` e PicoRV32 agli stessi commit di `riscv-tests-pico`, senza cambiarli. I programmi vanno collegati e avviati da 0: Dhrystone di suo parte da 0x10000, fuori dai 64 KiB del banco. Il numero di giri si fissa nel piano, perché decide la durata. È una prova di correttezza, non di velocità: i punteggi non si pubblicano come velocità del motore. Piano rivisto prima del codice, poi revisione gstack e revisore esterno. Niente spese.

## Dove ho cercato
`git log` da 86e3ac6a a 5c461773; chi legge ogni cartella di `lab/rtl-fpga/`, con grep su programmi e workflow; stato dei thread; `PIANO-v4.md` §3 e fasi; `CONTROLLO-WEEKEND.md`; `LAVORI-LANCIABILI-23-12.md` di stamattina; `controllo-piano/CONTROLLO.md`; `DOPO-parte-v4.md`; `revisione-uvm/REVISIONE.md`. Per il lavoro 4: "dhrystone" e "coremark" in `lab/` e `docs/`: solo righe di piano e dati di altri. L'area dello scambio con Yosys è già misurata (`RISULTATI-scambio.md` §4): non si rifà.

## Controlli fatti
| Giro | gstack `review` (critici/alti/medi/bassi) | Revisore esterno nuovo | Dopo |
| --- | --- | --- | --- |
| 1 | 0 / 1 / 4 / 6 | 0 / 0 / 3 / 4 | corretti tutti: la traduzione passa fra i lavori che vogliono un sì; la riga del contratto ISA esce dal lavoro 1 |
| 2 | 0 / 0 / 0 / 7 | 0 / 0 / 0 / 4 | **puliti tutti e due**; bassi corretti e chiuso (regola del 22/12) |

Il revisore esterno è un'altra istanza di Claude con solo i file e la domanda (Codex non è installato). gstack 1.114.0.0, senza i suoi programmi.

## Non verificato
- Il codice di C2 non è sul ramo: che usi le cartelle della corsia viene dal suo incarico.
- L'ora in cui chiude il collegamento fra FPGA.
- Non ho rilanciato le prove di nessun pezzo.
- Le stime sono mie, non del piano.
