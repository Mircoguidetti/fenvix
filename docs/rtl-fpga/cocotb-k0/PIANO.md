# K0: un test cocotb su PicoRV32 dietro il guscio a mano, e quanto costa cocotb per ciclo (23/12/2026)

Compito: `PIANO-v4.md`, fase 5b, riga K0. Solo K0: K1 e K2 non partono. Costo 0 €.
Base: il controllo del 23/12 (`cocotb-controllo/CONTROLLO-COCOTB.md` nei file del progetto). Etichette: MISURATO,
STIMATO, RIPORTATO, DICHIARATO.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato:** il codice di cocotb 2.0.1 (`runner.py`, `verilator.cpp`, `clock.py`, `handle.py`) letto nel pacchetto
  installato; il guscio, il banco `tb_base.sv` e `costruisci.sh` letti al commit 7e39d9e0.
- **Visto dai due revisori del giro 1, da rifare qui con il codice di K0:** un loro banco cocotb passa sul chip e sul
  guscio, i gusci rotti falliscono, e subito dopo un `RisingEdge` si legge il valore vecchio.
- **NON verificato, è il lavoro di K0:** quanto costa cocotb a macchina libera, e l'esito con il codice che resta nel
  ramo.

## Domande e quando la risposta è sì

1. **cocotb regge il guscio?** Sì se lo stesso test, senza una riga diversa, passa sul chip in Verilator e sul guscio con
   621.533 cicli, 153.693 accessi, 11.075 scritture, testo `"ok\n"`, fine 3331305460 e impronta `68aff4b0567ced7e`, e se
   i gusci rotti falliscono per il motivo atteso (prove, sotto).
2. **Quanto costa cocotb per ciclo?** Un numero MISURATO in µs: il costo sul chip in Verilator ("modo 1", sotto), con le
   sue parti. Non c'è una soglia: è una misura.

Se la 1 è no: piano B di `PIANO-v4.md` r. 786-788 (libreria VPI nostra che carica quella di cocotb, 30-45 h STIMATO; poi
l'adattatore Python). In K0 non si costruisce: si scrive la causa, con la prova più piccola che la mostra.

## Non è già misurata

Cercato "cocotb" nel ramo (file e `git log`) e nei file del progetto: ci sono solo numeri di altri con cocotb 1.x
(RIPORTATO, `testbench-clienti/STIMA.md` §2: 4,7 µs solo clock, 114 µs banco attivo). Il costo di UVM è misurato
(`g0-u0/RISULTATI.md`) ma su un'altra CPU: non si confronta con questo.

## File

- **Scrive:** solo `lab/rtl-fpga/cocotb-k0/` e `docs/rtl-fpga/cocotb-k0/`.
- **Legge, tutto al commit fissato 7e39d9e0** (copia fatta con `git archive` nella cartella di lavoro, così un cambio sul
  ramo non entra): `g0-u0/guscio/`, `g0-u0/costruisci.sh`, `g0-u0/uvm-pico/tb_base.sv`, `fase1/`, `fase2/`,
  `docs/rtl-fpga/contratti/`, `installa.sh`; per i confronti `g0-u0/risultati/traccia.txt` e, in
  `testbench-clienti/` (di `lab/` e di `docs/`), `velocita.py` e `STIMA.md`. Controllo: l'impronta sha256 di `pico.fnxm` deve essere
  `924658ef9f2808830ca0c0b5378d15547c93b2cc52e7508752c1250b1c0f08d0`; se è diversa lo script si ferma.
- **Non tocca** `PIANO-v4.md`, `g0-u0/`, `g1-g2/`, `fase1/`, `fase2/`, `installa.sh`. Se serve cambiarli, mi fermo.
- cocotb non viene modificato. È la **2.0.1** (il piano dice "2.0"; la 2.1.0 esiste), `--only-binary :all:`, in un
  ambiente Python suo, diverso da quello di `installa.sh`.

## Dove gira

Nel contenitore di Claude. Motivo: servono gli strumenti già installati qui (circa 5 min, MISURATO dal controllo) e
2 minuti di preparazione; su GitHub andrebbero rifatti. Memoria: pochi MB di simulazione più Python (STIMATO sotto
500 MB). Il risultato "passa o non passa" non dipende dalla macchina; i tempi sì, quindi i due lati di ogni confronto
girano qui, uno alla volta, a corse alternate, con la CPU scritta nei risultati.
- **Prove:** una corsa del guscio dura 27 s senza cocotb (MISURATO dal controllo) più cocotb: 30-90 s (STIMATO). Sono
  indipendenti: 4 insieme sui 4 core, 3-5 minuti (STIMATO).
- **Misure:** una alla volta, a macchina libera, 10-20 minuti (STIMATO). Non si dividono: in parallelo si disturbano.
  Prima della serie `misura.py` aspetta che il carico della macchina scenda sotto 0,5, al massimo 5 minuti; se non scende
  si ferma e lo dice. Durante la serie il carico è vicino a 1 per la corsa stessa: lo scrive accanto a ogni corsa.

## Il test cocotb

Modulo principale per cocotb: `picorv32` stesso. Il chip e il guscio hanno lo stesso nome e le stesse porte, quindi cambia
solo il file da compilare e il test non sa quale dei due ha davanti. Legge solo le 6 uscite che il guscio a mano
riproduce (`trap`, `mem_valid`, `mem_instr`, `mem_addr`, `mem_wdata`, `mem_wstrb`).

- **`banco.py`:** la logica di `tb_base.sv` (memoria, tempi, impronta) in Python puro, senza cocotb: riceve le uscite del
  ciclo k, dà gli ingressi del ciclo k+1. Così si prova e si cronometra anche da sola.
- **`test_pico.py`:** i test cocotb. Il ciclo principale (`banco`) è quello che scriverebbe un cliente:
  `RisingEdge(clk)`, scrive gli ingressi, `ReadOnly()`, legge le uscite. Con `ReadOnly` le uscite si leggono quando sono
  ferme, quindi il test non dipende da cosa si vede subito dopo il fronte. Scrivere subito dopo il fronte invece è
  voluto: è il punto rischioso con il guscio, che legge gli ingressi al fronte.

| Test | Che cosa fa | A cosa serve |
| --- | --- | --- |
| `banco` | il ciclo qui sopra, con i controlli della domanda 1 | uguaglianza e costo principale |
| `banco_discesa` | un solo `FallingEdge` per ciclo: scrive gli ingressi calcolati dalle uscite lette alla discesa **prima**, poi legge le uscite nuove | costo con un risveglio per ciclo invece di due |
| `traccia` | come `banco`, più l'impronta `tutto` di tutti i bit delle 6 uscite, reset compreso | vede anche `mem_instr`; non si cronometra |
| `sonda` | come `banco`, e a ogni ciclo legge `mem_valid` anche subito dopo il fronte, prima di `ReadOnly` | dice se in Verilator lì si vede il valore vecchio o quello nuovo: serve a G3 |
| `sonda_tardi` | come `sonda`, ma con la lettura messa dopo `ReadOnly` | prova che P7 vede una sonda nel posto sbagliato |
| `solo_clock` | cocotb dà solo il clock per 621.533 cicli, con un `Timer` unico e `resetn` a 0 | quanto costa cocotb quando il test dorme |
| `conta_clock` | `solo_clock`, stesso codice e stesse costanti, contando i fronti; non si cronometra | prova che i cicli di `solo_clock` sono davvero 621.533 |
| `vuoto` | 10 cicli | il costo fisso di avvio, da togliere |

## Prove (tutte devono andare come scritto, se no lo script esce con 1)

| Prova | Atteso |
| --- | --- |
| P1 `banco`, `banco_discesa` sul chip in Verilator | tutti i valori della domanda 1 |
| P2 gli stessi due sul guscio; e `banco` con `COCOTB_TRUST_INERTIAL_WRITES=0`, cioè con le scritture fatte come cocotb le fa sugli altri simulatori (aggiunta mentre scrivevo il codice) | gli stessi |
| P3 `banco` sul guscio `GUSCIO_ROTTO` | fallisce con "nessun trap in 1000000 cicli", dopo gli stessi accessi, scritture e impronta visti in G0 (326.412, 683, `7b7be821e2cf026e`): così non passa un chip morto |
| P4 `banco` sul guscio `GUSCIO_SOTTILE` | fallisce **solo** per l'impronta, che è `cc24953d101cd4ef` (la stessa vista dal banco SystemVerilog) |
| P5 `traccia` su chip e guscio | `tutto` = `05a0b1b32028b015` (`g0-u0/risultati/traccia.txt`) |
| P6 `traccia` sul guscio `GUSCIO_ISTR` | `banco` va bene, `tutto` = `b642092267ecad95` |
| P7 `sonda` su chip e guscio | nei fronti in cui `mem_valid` cambia conta le letture del valore vecchio e del nuovo. `sonda`: 307.385 vecchi e 0 nuovi. `sonda_tardi`, la stessa lettura messa dopo `ReadOnly`: 0 vecchi e 307.385 nuovi. Se le due non si distinguono, la sonda è nel posto sbagliato |
| P8 un test con un nome che non esiste | lo script lo segna come errore, non come corsa buona |
| P9 il guscio senza `+FNXM` | fallisce con "guscio: manca +FNXM=programma.fnxm" nel log: prova che l'eseguibile "guscio" non è il chip. Il chip senza `+FNXM` invece passa: prova il contrario. Lo stesso per i due eseguibili con il banco SystemVerilog |
| P10 `conta_clock` sul chip | 621.533 fronti di salita |

**Un errore che sembra un successo:** fuori da pytest `runner.test()` non si ferma se un test cocotb fallisce, e
`get_results` conta anche i test esclusi dal filtro: con un nome sbagliato dà zero falliti e zero test eseguiti (provato
dai due revisori). Quindi lo script legge `results.xml` da solo e pretende **un solo** `testcase` senza `<skipped>`, con
il nome chiesto. Un fallimento atteso (P3, P4) vale solo se il messaggio è quello atteso. La stessa regola vale per ogni corsa
cronometrata: se il test non è passato, la misura si ferma.

## Misura del costo

Varianti cronometrate, ognuna in un processo suo, ordine rovesciato a ogni ripetizione pari. Il chip in Verilator, che dà
il numero principale, 5 ripetizioni; il guscio e `rtl-banco_ts0`, lenti e di contorno, 3:

| Variante | Chip | Banco |
| --- | --- | --- |
| `rtl-senza` | Verilator | `tb_base.sv`, opzioni di `costruisci.sh` |
| `rtl-base` / `gus-base` | Verilator / guscio | `tb_base.sv`, **più `--vpi --public-flat-rw`**, le opzioni che aggiunge cocotb |
| `rtl-banco` / `gus-banco` | Verilator / guscio | cocotb, `banco` |
| `rtl-discesa`, `rtl-solo_clock`, `rtl-vuoto`, `rtl-banco_ts0`, `gus-solo_clock` | Verilator / guscio | cocotb |

- **Costo di cocotb per ciclo (modo 1)** = (`rtl-banco` − `rtl-vuoto` − `rtl-base`) / 621.533. È il costo in più rispetto
  al banco semplice, come per UVM in G0. È **questo** il numero di K0 e quello della riga lr10. Stesso conto per
  `rtl-discesa`.
- **cocotb davanti al guscio (modo 2)** = (`gus-banco` − `rtl-vuoto` − `gus-base`) / 621.533. Non è il costo di cocotb:
  i revisori hanno visto da 14 a 30 µs in più del modo 1, secondo la serie, con lo stesso banco. La causa non è
  dimostrata: nella serie del giro 2 (circa 14 µs, corse da 100.000 cicli) quasi tutto il di più è fuori dal motore. "Modo 2
  − modo 1" si scrive a parte, con "causa non dimostrata".
- **`gus-solo_clock`:** la parte di quel di più che resta senza Python a ogni ciclo = [(`gus-solo_clock` − `gus-base`) −
  (`rtl-solo_clock` − `rtl-base`)] / 621.533. Limite: qui il chip sta in reset. Si pubblicano minimo e massimo per ripetizione; se il segno cambia si scrive
  "non si distingue dal rumore".
- **`solo_clock`** = (`rtl-solo_clock` − `rtl-vuoto`) / 621.533. Comprende il chip fermo in reset, quindi è un tetto. I
  4,7 µs RIPORTATI sono di cocotb 1.x, con il clock in Python e su un'altra macchina: si mettono accanto, non si dice
  "più veloce di".
- **Impostazioni che cambiano il costo:** con Verilator il runner di cocotb mette di serie
  `COCOTB_TRUST_INERTIAL_WRITES=1` e quindi il clock in C++. Il numero di K0 è quello. Lo script fissa la variabile e il
  test pretende il `Clock.impl` giusto. Con altri simulatori (Questa, VCS, Xcelium) di serie è 0, con il clock in Python:
  per dire quanto cambia si misura in Verilator anche `rtl-banco_ts0`, lo stesso `banco` con la variabile a 0. Quanto costa
  davvero su quei simulatori K0 non lo dice.
- **Secondo orologio:** il test cronometra da dentro il suo ciclo (`time.perf_counter`, dal primo fronte al trap). Deve
  tornare con il tempo del processo meno l'avvio entro il 5%. È la stessa corsa: prende un errore nei conti dell'avvio,
  non una macchina disturbata.
- **Corse sparse:** minimo e massimo si pubblicano sempre. Se fra la più lenta e la più veloce c'è più del 15% (varianti
  oltre 1 s), la serie si rifà una volta; se resta così lo si dice accanto al numero.
- **Quanto è cocotb e quanto è il nostro Python:** le uscite registrate in una corsa si ridanno a `banco.py` senza
  simulatore, nello stesso Python. Il resto è cocotb (risvegli, letture, scritture). Il nostro Python in opera costa un
  po' di più che da solo (il revisore ha visto 1-2 µs): quel poco finisce nella parte "cocotb".
- `rtl-base` − `rtl-senza` dice quanto pesano le opzioni.
- Conti in `analisi.py` (medie: sono i numeri ufficiali, come in G0) e rifatti in `analisi.awk` (mediane) dallo stesso
  `misure.csv`.
- **Riga su lr10 (STIMATO):** formula di `testbench-clienti/velocita.py` con il costo misurato, accanto alle righe
  4,7 / 20 / 114 / 200 µs di `STIMA.md` §2. Vale per un banco piccolo come questo, e lo scrivo.

## Passi e stima

| Passo | Stima (STIMATO) |
| --- | --- |
| strumenti e preparazione di PicoRV32 | 7 min |
| codice: `banco.py`, `test_pico.py`, `costruisci.py`, `prove.py`, `misura.py`, `analisi.py`/`.awk`, `rifai.sh` | 30-60 min |
| prove e misure | 15-30 min |
| `RISULTATI.md` | 15 min |
| **Totale senza revisioni** | **1-2 h** (piano: 2-3 h) |

Revisioni: questo piano con gstack `plan-eng-review` e revisore esterno prima del codice; codice e risultati con gstack
`review` e revisore esterno. Si chiude quando un giro è pulito e restano solo rilievi bassi.

## Limiti che resteranno

Solo le 6 uscite che sono registri; niente uscite che dipendono da ingressi dello stesso ciclo (G3); un clock; valori 0 e
1, non X; modello C++ del motore, non FPGA; un banco piccolo, con un solo processo; solo Verilator.

## Revisione del piano

| Giro | gstack `plan-eng-review` 1.113.3.0 (critici/alti/medi/bassi) | Revisore esterno | Esito |
| --- | --- | --- | --- |
| 1 | 0 / 1 / 3 / 3 | 0 / 0 / 3 / 5 | gstack non pulito. L'alto: il modo 2 non è il costo di cocotb. Corretti tutti |
| 2 (revisori nuovi) | 0 / 0 / 2 / 4 | 0 / 0 / 1 / 3 | puliti tutti e due. Corretti tutti: valori attesi della sonda, causa del modo 2, impostazioni degli altri simulatori, formula di `gus-solo_clock`, attesa a macchina libera, motivo di P9, file letti |
| 3 (revisori nuovi) | 0 / 0 / 0 / 1 | 0 / 0 / 1 / 3 | puliti tutti e due. Corretti tutti; il medio (niente contava i cicli di `solo_clock`) è diventato la prova P10. Queste correzioni si rileggono nel giro sul codice, che riceve anche il piano |
