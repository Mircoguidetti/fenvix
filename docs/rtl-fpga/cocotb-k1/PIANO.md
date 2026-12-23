# K1: cocotb sul guscio generato da G1-G2, con PicoRV32 (23/12/2026)

Compito: `PIANO-v4.md`, fase 5b, riga K1-K2; solo K1. Costo 0 €. Base: `cocotb-k0/` (cocotb regge il guscio a mano) e
`CONTROLLO-WEEKEND.md` (K1 può partire a guscio fissato). Etichette: MISURATO, STIMATO, RIPORTATO, DICHIARATO.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato:** `genera.py`, `guscio_comune.cpp`, `prova_pico.sh` e `RISULTATI.md` di `g1-g2/` letti al commit 6db27969;
  `runner.py`, `Makefile.verilator` e `clock.py` di cocotb 2.0.1 letti nel pacchetto.
- **Visto dai revisori del giro 1 con codice loro:** il guscio generato regge cocotb in Q1-Q8, Q10 e Q13.
- **NON verificato, è il lavoro di K1:** le prove qui sotto con il codice che resta nel ramo.

## Domanda e quando la risposta è sì

**Un test cocotb normale gira sul guscio generato e dà gli stessi valori del chip, su tutte le uscite che il guscio
riproduce?** Sì se le prove Q1-Q10 e Q12-Q14 tornano tutte, e se tornano le controprove. Q11 conta per il sì solo per le uscite
che il guscio dice di dare; Q15 è un limite da mostrare. Uscite: 13 su 18, cioè 10 registri (`trap`, `mem_valid`, `mem_instr`,
`mem_addr`, `mem_wdata`, `mem_wstrb`, `pcpi_valid`, `pcpi_rs1`, `pcpi_rs2`, `trace_valid`) e 3 costanti (`pcpi_insn`,
`eoi`, `trace_data`). Le 5 `mem_la_*` sono G3.

Se è no: si scrive la causa con la prova più piccola. Se è nel guscio, il rilievo va al thread UVM, che ha quei file, e K1
si rilancia dopo la correzione. Se è in cocotb, piano B di `PIANO-v4.md` r. 786-788 (libreria VPI, 30-45 h STIMATO).

## Che cosa c'è già e non si rifà

- **Il costo di cocotb** è misurato in K0 (circa 36 µs per ciclo) e la velocità del guscio in G1-G2
  (`risultati/velocita.txt`): K1 non misura tempi.
- **Il guscio generato con banchi SystemVerilog e UVM** è provato in G1-G2: K1 usa quelle impronte come valori attesi.
- Cercato "cocotb" e "K1" in `lab/`, `docs/`, `git log`: nessuna prova di cocotb sul guscio generato.
- Il codice di K0 si riusa: `banco.py`, le funzioni di `test_pico.py` e `giudica` di `k0.py`. K0 non si cambia.

## File e commit

- **Scrive:** solo `lab/rtl-fpga/cocotb-k1/` e `docs/rtl-fpga/cocotb-k1/`.
- **Legge dal ramo di oggi:** `lab/rtl-fpga/cocotb-k0/` (di questo stesso thread, chiuso).
- **Legge al commit 6db27969** (copia con `git archive`): `lab/rtl-fpga/g1-g2/`, `fase1/`, `fase2/`,
  `docs/rtl-fpga/contratti/`; `installa.sh`. Non cambia nessuno di questi, né `converti.py`.
- **Si rilancia con un comando:** `bash rerun.sh CARTELLA_NUOVA [COMMIT]`. Con un altro commit rifà guscio, eseguibili e
  prove da zero con il codice di quel commit. Serve quando il thread UVM cambia il guscio, e in ogni caso dopo G4. I valori
  attesi non cambiano, perché il chip è lo stesso; fa eccezione il guscio rotto di Q8, che ha una regola valida a ogni commit.
  Le uscite da lasciare a X si danno con la variabile `OMIT`: dopo G3 sarà vuota. Se una prova non torna esce con 1 e la nomina.
- **I Vcycle sono i fronti visti dal guscio**, a ogni commit gli stessi. Se G3 mettesse in quel conto anche le sue anteprime,
  le prove dei Vcycle fallirebbero con un guscio sano: lo script allora dice "il conto dei Vcycle è cambiato: o il guscio perde
  fronti o il conto ora conta altro", e al thread UVM si chiede di tenere le anteprime in un conto a parte.
- **Il codice nuovo è in inglese** (file, funzioni, commenti, messaggi, nomi dei test). K0 resta com'è: i suoi nomi italiani
  si usano dove si riusa il suo codice.
- Il file `.fnxm` può cambiare con il compilatore: la sua impronta si scrive nei risultati e non è un controllo.

## Dove gira

Contenitore di Claude: gli strumenti ci sono già, la memoria è di pochi MB per corsa. Durata STIMATA: due generazioni del
guscio (con 1 e con 2 FPGA) 2-3 minuti l'una, insieme; costruzioni 2 minuti; prove 5-7 minuti, 4 insieme sui 4 core. Totale
circa 12 minuti. Su GitHub gli strumenti andrebbero installati ogni volta (5 minuti) e non si guadagna. Sono risultati "passa
o non passa": non dipendono dalla macchina.

## Le prove

Valori del firmware in tutte quelle che passano: 621.533 cicli, 153.693 accessi, 11.075 scritture, testo `"ok\n"`, fine
3331305460, impronta `68aff4b0567ced7e`. In più, a ogni ciclo e con il reset compreso: `tutto` (tutti i bit delle 6 uscite
del banco) = `05a0b1b32028b015` e `altre` (tutti i bit delle altre 7) = `232cf090af3908ad`. Sono i valori che il banco
SystemVerilog vede sul chip (`g1-g2/risultati/risultato-rifai.txt`).

| Prova | Che cosa fa | Atteso |
| --- | --- | --- |
| Q1 | `ports` sul chip in Verilator | tutti i valori |
| Q2 | `ports` sul guscio generato | tutti i valori |
| Q3 | `ports` sul guscio con il chip diviso su 2 FPGA | tutti i valori; scambi > 0 nel resoconto; nell'eseguibile c'è l'impronta del `.fnxm` di 2 FPGA e non quella di 1 |
| Q4 | `ports` sul guscio con `COCOTB_TRUST_INERTIAL_WRITES=0` (il valore di serie fuori da Verilator, GHDL e NVC) | tutti i valori |
| Q5 | `high_start`: clock avviato come fa cocotb di serie, `Clock(...).start()`, che parte da 1 al tempo 0; su chip e guscio | valori del firmware; `tutto` e `altre` uguali fra chip e guscio; **621.534 Vcycle**, uno in più: il fronte al tempo 0 |
| Q5b | lo stesso su un guscio rotto apposta, che ignora il fronte al tempo 0 (una riga cambiata nella copia generata) | deve dare **esattamente 621.533** Vcycle e tutti gli altri valori giusti: gli altri valori non lo vedono (provato dai revisori) |
| Q6 | `ports` partendo dal Makefile di cocotb invece che dal runner Python, sul guscio | tutti i valori |
| Q7 | guscio rotto `FNXG_RITARDO` (uscite in ritardo di un ciclo) | fallisce per il banco, "nessun trap in 1000000 cicli" con gli accessi, le scritture e l'impronta che K0 vede sullo stesso guasto (326.412, 683, `7b7be821e2cf026e`); 1.000.001 Vcycle |
| Q8 | guscio rotto `FNXG_ROTTO` (un bit sbagliato in un ciclo solo) | valori del firmware uguali, e almeno una fra `tutto` e `altre` diversa dal chip. A 6db27969 i valori sono esatti: `tutto` = `5ecfc5aeca77d195`, `altre` come il chip |
| Q9 | `write_output`: il chip sta dentro un modulo nostro (`on_top.sv`) e il test scrive `dut.u.mem_valid`, un'uscita del chip | il chip va avanti; il guscio si ferma, con "l'uscita mem_valid e' stata scritta da fuori" nella riga `%Fatal` del log, e senza riga dei Vcycle |
| Q10 | `internal`: il test legge un registro interno, `dut.reg_pc`, alla fine del firmware | sul chip si legge e vale 144. Sul guscio: un errore che nomina `reg_pc` (il limite di v1, "solo le porte"), oppure lo stesso valore del chip se un giorno il guscio lo darà. Mai un valore diverso |
| Q12 | un test con un nome che non esiste, sul chip | segnato come errore, "no test ran" |
| Q13 | `ports` e `ports_again`, due test in fila nella stessa simulazione, su chip e guscio | tutti e due passano, stessi valori fra chip e guscio, 1.243.066 Vcycle. Nel secondo test `tutto` è diverso da quello qui sopra, perché il chip parte dallo stato lasciato dal primo: conta che sia uguale fra chip e guscio |
| Q14 | i test `banco_discesa` e `sonda` di K0, senza cambiarli, sul guscio generato | valori del firmware; subito dopo il fronte 307.385 letture vecchie e 0 nuove, come sul chip |
| Q11 | in tutte le corse `ports` e `high_start`: per ognuna delle 5 `mem_la_*`, l'impronta di tutti i bit a ogni ciclo, letti con `ReadOnly` | se l'uscita **non** è in `OMIT`: uguale al chip. Se è in `OMIT` (oggi tutte e 5): sempre 0, e si scrive come limite |

Con `picorv32` come modulo principale, scrivere da cocotb una delle 13 uscite non ha effetto né sul chip né sul guscio
(provato dai revisori in tutti i modi di scrivere): per questo Q9 usa `on_top.sv`. Su una `mem_la_*` in `OMIT` invece il
valore scritto resta, sul chip no.

**Due limiti da scrivere chiari nei risultati:**
- **Q11 oggi:** un test che legge le `mem_la_*` vede 0 **in silenzio** (sul chip `mem_la_read` vale 1 in 142.618 cicli). È G3.
  La protezione che c'è: `genera.py` si ferma e le elenca, e va avanti solo con `--senza`.
- **Q15, `no_reset`:** `resetn` a 1 dal tempo 0, 24 cicli e 24 Vcycle. Il chip in Verilator resta fermo, il guscio parte.
  Vale come atteso la sequenza di oggi, oppure quella del chip se un giorno il convertitore la darà; ogni altra è un errore.
  La causa va cercata e detta al thread UVM con la prova. Un test normale dà il reset.

**Che davanti ci sia davvero il motore:** alla fine il guscio scrive nel log quanti Vcycle ha fatto. Ogni corsa sul guscio
che finisce deve avere quella riga con il numero esatto: 621.533 dove la tabella non ne dice un altro. Ogni corsa sul chip
non deve averla.

**Un errore che sembra un successo:** la regola di K0. In `results.xml` i `testcase` non saltati devono essere esattamente
quelli chiesti (uno, o due in Q13); un fallimento atteso vale solo con il suo messaggio.

## Le controprove (metodo cambiato dopo il giro 2, reso automatico dopo il giro 3)

In tutti e tre i giri i revisori hanno trovato lo stesso tipo di problema: qualcosa che dice "torna" quando non dovrebbe (Q5,
poi Q11 e Q14, poi le controprove scritte a mano). Quindi le controprove non si scrivono più una per una: le genera il programma.

- Ogni corsa lascia un **esito**, un dizionario: messaggio d'errore, riga `%Fatal` del log, nomi dei test, Vcycle (o "nessuna
  riga"), quale `.fnxm` c'è nell'eseguibile, se il programma ha scambi, e tutti i valori scritti dal test, test per test.
- Ogni prova ha un **esito atteso** completo. Il giudizio è uno solo: confronta i due campo per campo, e anche un campo che
  nessuno si aspettava è un errore. Così un valore non si può dimenticare.
- Dopo le prove vere, per ogni prova e per **ogni campo dell'esito** (non della tabella degli attesi: così anche un campo
  dimenticato dal giudizio viene fuori) il programma cambia solo quel campo e rifà il giudizio: deve rispondere "non torna".
  L'unico campo che non si giudica sono i secondi scritti dai test di K0. In Q8 a un altro commit le impronte si giudicano
  insieme ("almeno una diversa dal chip"): la controprova dà quelle del chip tutte insieme.
- Dove il risultato giusto è un fallimento (Q7, Q9 sul guscio, Q10, Q12) il messaggio si cambia in "un altro errore".

| Controprova | Che cosa si fa |
| --- | --- |
| C1 un campo alla volta | quella qui sopra. Comprende un Vcycle in meno e uno in più, la riga dei Vcycle che manca o che c'è di troppo (chip e guscio scambiati), un test diverso, uno solo dei due di Q13, ognuna delle 5 `mem_la_*` |
| C2 guasto in lettura | una corsa corta (3.000 cicli) sul chip: un bit di una sola uscita cambiato in un solo ciclo, il primo e l'ultimo bit di ognuna delle 18 uscite, solo nella copia che va alle impronte (il chip e il banco non lo vedono): deve cambiare l'impronta che la contiene, e solo quella |
| C3 `mem_la_*` a 0 | a Q11 si danno, una alla volta, le impronte di "sempre 0" con `OMIT` vuota: deve fallire. E quelle del chip con l'uscita in `OMIT`: deve fallire. Non usa gli esiti di oggi, quindi vale a ogni commit |
| gusci rotti veri | Q5b, Q7, Q8, più la scrittura da fuori di Q9 |

Se una controprova risponde "torna", lo script esce con 1 e la nomina.

## Come si collega un guscio a cocotb (quello che resta a chi lo usa)

Una funzione, `shell_args(shell_dir, g1g2, work)`, dà le opzioni di Verilator per il guscio generato. La usano
sia il runner sia il Makefile (attraverso `COMPILE_ARGS`: `EXTRA_ARGS` cocotb lo passa anche al simulatore). Il file del
programma `.fnxm` lo trova il guscio da solo. `rerun.sh` installa cocotb 2.0.1 in un ambiente suo, come quello di K0. Se nella
copia generata non si trova più la riga da cambiare per Q5b, lo script si ferma dicendo quello.

## Passi e stima

Codice (`test_k1.py`, `fingerprints.py`, `k1.py`, `on_top.sv`, `Makefile`, `rerun.sh`) 30-60 minuti, prove 15 minuti, risultati 15 minuti: 1-1,5 h più le
revisioni (STIMATO; il controllo dice 3-5 h in tutto). Il piano passa da gstack `plan-eng-review` e revisore esterno prima
del codice; codice e risultati da gstack `review` e revisore esterno. Un giro con solo rilievi bassi chiude. Se due giri di
fila trovano lo stesso tipo di problema, si cambia metodo.

## Limiti che resteranno

Un chip, un clock, reset sincrono che il test deve dare, valori 0 e 1; niente `mem_la_*` né segnali interni; solo Verilator; modello C++ del
motore, non FPGA. K2 (attese di fronte, uscite dello stesso ciclo) resta fermo fino a G3.

## Revisione del piano

| Giro | gstack `plan-eng-review` (critici/alti/medi/bassi) | Revisore esterno | Esito |
| --- | --- | --- | --- |
| 1 | 0 / 1 / 3 / 4 | 0 / 2 / 1 / 3 | non puliti, corretti tutti. Q9 non poteva tornare neanche con un guscio sano; Q5 passava con un guscio che perde il fronte al tempo 0; i valori dei gusci rotti cambiano con il commit; mancavano due test in fila |
| 2 (revisori nuovi) | 0 / 0 / 1 / 1 | 0 / 0 / 1 / 6 | nessun alto. Il medio è lo stesso per tutti e due: dopo G3, Q11 avrebbe accettato le `mem_la_*` sbagliate. Stesso tipo di problema del giro 1, quindi cambiato metodo: controprove automatiche. Corretti tutti |
| 3 (revisori nuovi) | 0 / 0 / 1 / 2 | 0 / 0 / 3 / 1 | nessun alto, e nessuna prova Q1-Q14 sbagliata. I rilievi sono sulle controprove: non vedevano un giudizio che dimentica un valore, e due davano un falso errore dopo G3. Ora le genera il programma da tutti i campi degli esiti. Corretti tutti |
| 4 (revisori nuovi) | 0 / 0 / 0 / 3 | 0 / 0 / 2 / 2 | nessun alto, prove Q1-Q14 giuste per la seconda volta. I medi sono ancora sulle controprove, in senso opposto: falsi errori dove il piano non fissava un valore. È lo stesso tipo di problema di prima, quindi niente quinto giro sulla carta: il giudizio diventa un confronto unico di tutti i campi e le controprove si provano facendole girare. Corretti tutti; la revisione del codice riguarda anche questo |
