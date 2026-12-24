# cocotb: quale parte può partire adesso (23/12/2026, ramo `claude/agenti` al commit 7e39d9e0)

| Parte | Può partire adesso? | Perché |
| --- | --- | --- |
| **K0**: un test cocotb su PicoRV32 dietro il guscio a mano, e il costo di cocotb per ciclo | **Sì** | tutto quello che usa è sul ramo e oggi gira; scrive solo in cartelle nuove; non è già stato fatto |
| **K1**: cocotb sul guscio generato | **No** | usa il guscio generato (G1-G2), che il lavoro UVM sta ancora correggendo: ultimo commit alle 12:12 UTC di oggi, giro 20 di revisione in corso |
| **K2**: prove cocotb per ogni caso di G3 | **No** | G3 non esiste ancora |

È solo un controllo: nessun codice nuovo, nessuna prova di cocotb, niente sul ramo, 0 €.
Etichette: MISURATO, STIMATO, RIPORTATO, DICHIARATO (dai thread). "Piano" = `docs/rtl-fpga/PIANO-v4.md`.

## K0: per lui l'attesa era un ordine, non un blocco tecnico

- **Che cosa dice il piano.** R. 143 mette K0, K1 e K2 in una riga sola: aspettano il "guscio della fase 5 (G1-G4)" e, "per ordine", la fine di UVM e la prova finale. Il guscio è il motivo tecnico, "il resto è un ordine, non un fatto tecnico".
- **Per K0 da solo il guscio che serve c'è già.** K0 è "la parte cocotb della vecchia G0" (r. 778), e G0 chiede "lo stesso test con un guscio a mano davanti al modello C++" (`docs/rtl-fpga/testbench-clienti/STIMA.md` §3, riga G0). Quindi non gli serve il guscio generato. Quello a mano è chiuso dal 21/12 (giro 8, zero rilievi, `lab/rtl-fpga/g0-u0/RISULTATI.md`, "Revisioni"). Far partire K0 senza G1-G4 si scosta dalla lettera di r. 143: deciso da Claude, da rivedere.
- **La lista di stamattina** (`LAVORI-LANCIABILI-23-12.md` r. 143) mette tutta cocotb dopo la prova finale della fase 5. Ha seguito l'ordine del piano e non ha guardato K0 da solo. Per la sua stessa regola (r. 18: si aspetta solo se si usa il risultato) K0 non aspetta niente.
- **L'ordine "prima UVM, poi cocotb"** è di Mirco, del 17/12 (piano r. 613). Oggi (12:19 UTC) ha scritto di far partire il lavoro su cocotb se questo controllo dice sì. Vale come suo sì a K0 prima della fine di UVM. L'ordine resta per il resto.
- **Gli altri due "prima di cocotb" non fermano K0.** I pacchetti UVM vengono prima "se un thread deve scegliere" (r. 748-749): K0 ha un thread suo. P2 è scritto "prima di K0" (r. 780), ma prova il guscio in un altro simulatore e K0 non ne usa il risultato.

**Provato oggi, senza cocotb (MISURATO, `prova-guscio.txt`):** al commit 7e39d9e0 ho rifatto da zero PicoRV32 dietro il guscio a mano. Serviva perché il convertitore è cambiato il 22/12, dopo l'ultima prova di questo guscio.
Risultato: 621.533 cicli e impronta `68aff4b0567ced7e`, uguali al chip in Verilator; i due gusci rotti apposta vengono presi.

**cocotb e i nostri strumenti (letto nei pacchetti, non provato):** cocotb 2.0.1 e 2.1.0 chiedono Verilator 5.036 o più nuovo; `installa.sh` mette la 5.054. Per il nostro Python (3.13) i pacchetti sono già compilati, e la libreria di Python che serve a cocotb c'è.
Il revisore esterno ha anche compilato il guscio a mano come lo compila cocotb, con un suo piccolo programma al posto della libreria di cocotb: stessi cicli e stessa impronta del chip (MISURATO da lui; cartella cancellata).
Che cocotb vero regga il guscio **non si sa**: è proprio la domanda di K0. Se non lo regge, il piano B è a r. 786-788.

### File

| | File | Chi lo sta cambiando adesso |
| --- | --- | --- |
| **Scrive** | `lab/rtl-fpga/cocotb-k0/` e `docs/rtl-fpga/cocotb-k0/`, tutte e due nuove | nessuno: non esistono |
| **Legge** | `lab/rtl-fpga/g0-u0/guscio/`, `g0-u0/costruisci.sh`, `g0-u0/uvm-pico/tb_base.sv` | nessuno. La cartella `g0-u0/` è del lavoro UVM, ma `guscio/` è ferma dal 21/12 |
| **Legge** | `lab/rtl-fpga/fase1/fnxir/`: `converti.py` e i moduli che usa (`fnx.py`, `istanze.py`, `leggi_mlir.py`, `ops.py`) | nessuno sul ramo (`converti.py`: ultimo commit 22/12, 14:42; gli altri fermi dal 16/12). "Togliere gli errori silenziosi del traduttore" lavora su una copia (`docs/rtl-fpga/traduttore-radice/PIANO.md` r. 6) e potrà cambiarlo dopo |
| **Legge** | `lab/rtl-fpga/fase2/` (compilatore, modello, motore), `docs/rtl-fpga/contratti/isa.csv`, `fase1/banco/firmware/`, `installa.sh` | nessuno: fermi dal 18/12 o prima |

**Sicurezza contro i cambi:** K0 usa tutti questi file al commit fissato 7e39d9e0, in una copia di lavoro a parte. Il controllo è l'impronta del programma `pico.fnxm`: deve essere `924658ef...` (oggi è questa, la stessa del guscio generato).
Gli altri rami del repository non c'entrano: l'ultimo commit fuori da `claude/agenti` è del 16/12.

### Dove gira: contenitore di Claude

- **Durata.** Strumenti: 5 min 9 s (MISURATO oggi). Preparazione di PicoRV32: 1 min 26 s (MISURATO oggi). Misura completa: 5-25 minuti (STIMATO). Sono 5 ripetizioni di 4 varianti da 621.533 cicli: chip e guscio, ognuno con cocotb e con il banco semplice. Senza cocotb una corsa dura 0,4 s con il chip e 26,7 s con il guscio (MISURATO oggi); cocotb aggiunge 4,7-200 µs per ciclo, cioè 3-124 s (`testbench-clienti/STIMA.md` §2).
- **Memoria:** pochi MB per la simulazione (MISURATO oggi).
- **GitHub non conviene:** gli strumenti andrebbero installati anche lì e la misura è corta. "Passa o non passa" non dipende dalla macchina.
- **I tempi sì:** cocotb e banco semplice si misurano sulla stessa macchina, a corse alternate, scrivendo la CPU. Non si confrontano con i µs di UVM già misurati su altre macchine: la CPU sposta quel costo del 29-66% (MISURATO, `g0-u0/agenti/RISULTATI.md`).

### È già misurato? No

Cercato "cocotb" in tutto il ramo, nel `git log` (messaggi e contenuto) e nei file del progetto. Ci sono solo numeri di altri, con cocotb 1.x (RIPORTATO, `STIMA.md` §2).
Le revisioni di N5 lo dicono aperto: "Non so come scrive le porte cocotb rispetto al fronte: non l'ho verificato" (`docs/rtl-fpga/n5-clock/gstack/21-plan-eng-review-progetto-giro5.md` r. 49).

### A cosa serve farlo adesso

- **Non accorcia la fine del progetto:** cocotb è fuori dal cammino critico (piano r. 773-774).
- **Toglie presto un rischio:** se cocotb non regge il guscio, il piano B costa 30-45 ore in più (STIMATO, r. 786-787), ed è meglio saperlo ora.
- **Può aiutare G3:** dice quando cocotb scrive gli ingressi rispetto al fronte, cioè il punto lasciato aperto da N5.

### Cosa deve chiedere il thread di K0

1. Prima il suo piano, con gstack e revisore esterno; poi il codice. Stima di tutto K0 secondo `PIANO-v4.md` r. 778: 2-3 h, 0 € (STIMATO); le revisioni non sono nominate in quella stima.
2. cocotb a versione fissa, in un ambiente Python suo e non in quello di `installa.sh`. Il piano dice "2.0", quindi 2.0.1; la più nuova è la 2.1.0 (30/08/2026).
3. Lo stesso test sul chip in Verilator e sul guscio: stessi 621.533 cicli e stessa impronta. I gusci rotti di G0 (`GUSCIO_ROTTO`, `GUSCIO_SOTTILE`) devono fallire.
4. Il costo di cocotb contro il banco semplice **compilato con le stesse opzioni** che aggiunge cocotb (`--vpi --public-flat-rw`): se no si conta come costo di cocotb anche quello delle opzioni.
5. Per compilare: `guscio_pico.cpp` e le opzioni `-CFLAGS`/`-LDFLAGS` vanno in `build_args`, perché `sources` di cocotb rifiuta i `.cpp`; `+FNXM=...` va in `plusargs`. `costruisci.sh` ha le opzioni fisse, quindi serve uno script nuovo nella cartella di K0.
6. Solo le 6 uscite che il guscio a mano riproduce. Le altre valgono 0: un test che le legge sbaglia.
7. Non tocca `PIANO-v4.md`, `g0-u0/`, `g1-g2/`, `fase1/`, `fase2/`, `installa.sh`. Se serve cambiarli, si ferma e lo dice.

## K1 e K2: che cosa aspettano

- **K1** aspetta almeno la chiusura di G1-G2: `genera.py` e `programma.py` cambiano a ogni giro (oggi alle 9:48, 11:08 e 12:12 UTC), e la revisione è aperta. Fissare un commit, come per K0, qui non basta: si proverebbe cocotb su un guscio non ancora approvato.
  Il piano (r. 143) chiede di più, G1-G4. Partire dopo il solo G1-G2 sarebbe uno scostamento, da decidere allora con un controllo nuovo. Varrebbe comunque solo per le uscite che sono registri: le altre sono G3.
- **K2** aspetta G3, che nel piano viene dopo G1-G2 (r. 624-628) e non è iniziato.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato:** piano e lista letti riga per riga; ultimi cambi con `git log` su tutti i rami; stato dei thread letto alle 12:20 UTC; il guscio a mano fatto girare oggi; le richieste di cocotb lette nei suoi pacchetti.
- **NON verificato, perché è il lavoro di K0:** che cocotb regga il guscio, e quanto costa.
- **Quanti lavori insieme:** il piano ne prevedeva al massimo 3 (r. 190) e adesso sono di più. Ogni thread ha la sua macchina e K0 scrive solo nelle sue cartelle, quindi non è un blocco.
- **Vale adesso.** Dopo 7e39d9e0 sul ramo è arrivata solo la cartella `traduttore-radice/`: nessun file che K0 legge è cambiato. Se K0 non parte oggi, si riguardano solo le cartelle nuove: gli altri file sono fissati al commit.

## Revisione

Skill gstack `review` 1.113.3.0 (commit fd28bec8, non modificata). Questa versione della skill usa un solo lettore trasversale e vieta gli altri specialisti; il suo lettore esterno è Codex, che qui non c'è. Al suo posto, come dice `CLAUDE.md`, un'altra istanza di Claude con solo i file e la domanda.

| Giro | gstack (critici/alti/medi/bassi) | Revisore esterno | Esito |
| --- | --- | --- | --- |
| 1 | 0 / 0 / 2 / 3 | 0 / 0 / 0 / 2 | puliti tutti e due, K0 sì e K1-K2 no confermati. Corretti tutti: r. 143 citata a metà, il codice C del guscio generato è fermo dal 22/12, la formula della durata, le misure senza file, `isa.csv` mancante, G4 non nominato |
| 2 (revisori nuovi) | 0 / 0 / 0 / 2 | 0 / 0 / 0 / 0 | **puliti tutti e due**, K0 sì e K1-K2 no confermati. Corretti i due bassi (moduli del convertitore nella tabella, stima di K0 scritta in modo ambiguo) e aggiunte due note del revisore. Chiuso qui, per la regola del 22/12: restavano solo bassi |

Nel giro 2 il revisore esterno ha anche compilato il guscio a mano con cocotb 2.0.1 vero, senza lanciarlo: si compila (MISURATO da lui; cartella cancellata).
