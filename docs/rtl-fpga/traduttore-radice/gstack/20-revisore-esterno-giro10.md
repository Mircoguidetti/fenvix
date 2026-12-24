# Giro 10, revisore esterno "b": traduttore Verilog → FNX-IR (commit `4d632f3d`)

## Esito: NON PULITO

| Voto | Quanti | In breve |
|---|---|---|
| CRITICO | 0 | nessun valore sbagliato senza avviso in cui tutte le opzioni di Verilator siano d'accordo contro di noi |
| ALTO | 2 | il traduttore muore su due forme comuni |
| MEDIO | 3 | due volte il banco dice "0 differenze" e il Verilator del cliente dà un altro numero; un crash su nomi di clock da netlist |
| BASSO | 6 | in fondo |

Sui valori il traduttore è solido: con un giudice mio 4.124 circuiti sono risultati uguali e 0 diversi. Restano aperti tre crash (il piano li conta come errore) e due buchi nel modo di contare "uguale".

Tutti i comandi qui sotto si lanciano da `/tmp/rev_g10_b`, dopo `. /root/amb.sh; export PYTHONDONTWRITEBYTECODE=1`. `CHECK` = `repo/lab/rtl-fpga/traduttore-radice/front/check.py`.

---

## Rilievi alti

### A1. Il traduttore muore quando si legge una tabella o una memoria con il risultato di una divisione
**File:** `findings/div_crash.v`, `div_crash2.v` ... `div_crash6.v`. La forma più comune è la cifra delle decine su un display a sette segmenti:

```verilog
tens <= seg((n / 10) % 10);      // seg = funzione con un case   (div_crash4.v)
tens <= seg[n / 10];             // seg = tabella                (div_crash5.v)
q    <= pal[x / 80];             // pal = registri, colonna / 80 (div_crash6.v)
```

**Comando:** `python3 -I $CHECK findings/div_crash4.v div_crash4 - clk=2`

**Risultato:** traceback di Python, non un messaggio:
```
    g = self.g; op, w, _, (at,) = g.nodes[i]
ValueError: not enough values to unpack (expected 1, got 0)
```
`check.apart` (quello che usano le campagne) risponde `broken` su tutti e 6 i file (`python3 -I judge.py findings/div_crash*.v`).

**Quanto è frequente:** nel mio generatore, 9 circuiti su 200 (semi 1000-1199) sono morti così.

**Causa:** `front/netlist.py`, `division()`. Ogni divisione porta con sé il posto dove sta nel file, `(at,)`. Quando `division()` la riscrive (`return g.op(op, w, args)`) quel posto si perde. Se la divisione
è l'indirizzo di una lettura, `moment.py` (`resolve`, riga 80) mette l'indirizzo già risolto dentro nodi nuovi e li risolve una seconda volta: la divisione arriva senza posto.

**Controllo:** `findings/mod_ok.v`, uguale ma con `%`, passa. Con una mia toppa provvisoria attorno al crash (`DIVFIX=1` in `mine.py`) gli stessi circuiti si traducono e sono uguali a Verilator.

**Correzione, provata in una copia** (`fix/`): in `division()` scrivere `g.op(op, w, args, (at,))` nei tre punti, e in `netlist.py` (`put`, riga 940) non passare quel posto a `f.op` per `divu` e `divs`, perché è un testo e non un numero.
Con queste due modifiche tutti e 6 i file danno `0 differenze`. Non ho rilanciato `known.py` e `regress.py` con la modifica.

### A2. Il traduttore muore quando un clock fa partire solo dei messaggi
**File:** `findings/clk_unused.v`
```verilog
always @(posedge clk)  q <= q + d;
always @(posedge clk2) if (err) $display("error at %d", d);
```
**Comando:** `python3 -I $CHECK findings/clk_unused.v clk_unused - clk=2,clk2=6@1`

**Risultato:** `fnx2.ErroreFnx2: clock dichiarati e mai usati: ['clk2']` (traceback; esito `broken`). Lo stesso con `$stop`, con una funzione che stampa, e con un reset asincrono.

**Causa:** `netlist.py`, riga 914: i clock di `self.period` si dichiarano tutti insieme se il circuito ha almeno un registro, senza guardare quali servono davvero; `fnx2.controlla()` (riga 121) rifiuta quelli non usati.
Il controllo della riga 721 toglie solo i clock che non fanno partire nessun processo, e qui un processo c'è.

**Perché alto:** il circuito è valido, il blocco di controllo che stampa è normale nei moduli veri, e il piano (sezione 5) conta "guasto" come errore: un caso solo fa fallire l'esame 5.3.
Non succede con `assert` e `cover property` (tolti prima), con `if (0)`, né con `q2 <= q2`.

**Correzione proposta (non provata):** non dichiarare i clock che nessun registro, memoria o dominio usa.

---

## Rilievi medi

### M1. Il banco dice "0 differenze" su un circuito dove il suo stesso riferimento dà un'altra uscita
**File:** `findings/dirty.v` (registro di 40 bit, `q[at +: 4] <= d` con `at` = 37, poi `busy = q != 0`). Verilator lascia acceso il bit 40, che non esiste, e `q != 0` lo vede.

| Chi | `busy` | contatore `n` |
|---|---|---|
| Verilator normale | 1 | 0, 1, 2, 3 |
| Verilator con le opzioni **del progetto** (`--public-flat-rw --x-initial 0 --x-assign 0 -fno-life-post`) | 1 | 0, 1, 2, 3 |
| Verilator `-O0`, oppure `-fno-expand` | 0 | 0, 0, 0, 0 |
| noi | 0 | 0, 0, 0, 0 |

(programma: `findings/dirty_tb.cpp`)

**Comandi e risultati:**
- `python3 -I $CHECK findings/dirty.v dirty '!rst_n' clk=2` → `0 differenze (... 32 times Verilator had left bits past the width of a register, 100% of the bits moved)`
- `FRONT_PLAIN=1 python3 -I $CHECK findings/dirty.v dirty - clk=2` → `VERILATOR HA DUE RISPOSTE: DIFFERENZA tick 2: output busy: ours 0x0, Verilator 0x1`

**Causa:** `bench.Reference.read_state` toglie dal riferimento i bit oltre la larghezza, prima che l'uscita li veda. La nota si stampa ma l'esito resta `same`, e la sezione 4 del piano non lo dice.

**Perché non critico:** Verilator stesso cambia risposta con le opzioni, quindi il circuito non ha un risultato solo. Ma deve stare fra le "due risposte", non fra gli uguali.

**Correzione proposta:** quando la pulizia ha tolto qualcosa, rifare il confronto con `FRONT_PLAIN` e contare a parte; scriverlo nella sezione 4.

### M2. I criteri del piano non chiedono il confronto con il Verilator che usa il cliente
La sezione 4 dice che il cliente vuole "lo stesso risultato di Verilator". Il confronto con le opzioni normali esiste (`FRONT_PLAIN`), ma nessuna prova da 5.1 a 5.6 lo richiede. Senza, questi due file risultano uguali **senza nessuna nota**:

| File | `check.py` | Verilator normale | noi (e `-O0`) |
|---|---|---|---|
| `findings/icg_first_edge.sv`: porta di clock classica, lista scritta a mano, abilitazione negata | `0 differenze` | q = 0 4 5 5 7 | q = 3 4 5 5 7 |
| `findings/divide_const.v`: 0x80000000 / -1 con costanti passate da una porta | `0 differenze` | 0x80000000 | 0 |
| `findings/divide_const.v`: x / x con x = 0, attraverso due fili | `0 differenze` | 1 | 0 |

**Comando:** `python3 -I $CHECK findings/icg_first_edge.sv icg_first_edge - clk=2` (programma per i valori: `findings/icg_tb.cpp`). Con `FRONT_PLAIN=1` il banco li vede tutti e due come "due risposte".

**Perché medio:** Verilator ha due risposte, quindi non è un errore del traduttore. Ma l'esame 5.3 può scrivere "uguale" dove un cliente vedrebbe un altro numero, e non saprebbe quante volte succede.

**Correzione proposta:** accendere `FRONT_PLAIN` in 5.1, 5.3 e 5.4 e riportare il conto dei circuiti con due risposte.

### M3. Il traduttore muore se il clock ha un nome con le parentesi
**File:** `findings/esc_clock.v`: `always @(posedge \clk[0] ) q <= d;`, un nome come quelli delle netlist di sintesi.

**Comando:** `python3 -I judge.py findings/esc_clock.v` → `broken ErroreFnx2("nome di clock 'clk[0]' non valido")`

**Causa:** `fnx2.aggiungi_clock` (riga 52) accetta solo lettere, cifre, `_`, `$` e `.`.

**Perché medio:** è un "guasto" come A1 e A2, ma la forma è più rara e il messaggio dice almeno il motivo.

**Correzione proposta (non provata):** dare al clock un nome interno valido, oppure fermarsi con `Stop`.

---

## Rilievi bassi

1. **Contatore ad onda scritto come vettore, da 5 bit in su:** fermato con un motivo non vero, `registers that start each other more than 32 times in the same tick`. `findings/rip4.v` (4 bit) passa, `rip5.v`, `rip6.v`, `rip8.v` no;
   lo stesso contatore a 6 stadi con registri separati (`findings/ripple_separate.v`) passa con 0 differenze. Lo stesso messaggio ferma due progetti veri di VTR, `raygentop.v` e `boundtop.v`. Per questi due non ho verificato se il motivo è vero.
2. **Tre clock sempre provati con il secondo e il terzo insieme:** `check.periods()` dà lo stesso periodo e la stessa fase a tutti i clock dopo il primo. I criteri quindi non provano mai tre clock indipendenti. Li ho provati io: circa 490 circuiti, 0 differenze.
3. **5.3 non ha un tetto ai fermati.** 0 errori si ottiene anche fermandosi molto; solo 5.4 ha un obiettivo (15 su 22). Conviene riportare e fissare una quota.
4. **`exam.py` riga 27:** un modulo con 0 registri, 0 memorie e 0 operazioni conta come "confrontato" anche se si muove meno di metà dei bit. Il piano dice il contrario, e questi moduli possono gonfiare i 3.000 (letto nel codice; quanti siano non l'ho misurato).
5. **Il registro nascosto che ricorda il livello del reset è provato poco:** due errori messi da me apposta (in `h1/srff.sv` e `h1/busy.sv`) risultano "uguali" con i 150 tick di serie e "diversi" con 1.000 (ai tick 210 e 176).
6. **Prima valutazione con un reset già a 1:** traduttore e banco partono con tutti gli ingressi a 0. Se il cliente parte con il reset attivo alto già a 1 e c'è un registro dietro un clock diviso, Verilator dà `00 00 00 00 01 01 02 02` invece di
   `80 80 80 80 81 81 82 82`, e la differenza resta per sempre (`findings/first_eval_reset.sv`, `first_eval_reset_tb.cpp`). Il contratto del FNX-IR lo dice, il piano no: va scritto fra i limiti.

## A parte: circuiti dove Verilator non ha un risultato solo
Non sono rilievi contro il traduttore. Nei primi tre punti il nostro valore è quello di `-O0`.
- `findings/dirty.v`, `icg_first_edge.sv`, `divide_const.v` (sopra).
- `findings/power_signed.v`: potenza con esponente negativo; `check.py` lo dice già da solo.
- 11 circuiti a caso: corse fra processi con scritture `=`, e x / x.
- Lettura oltre la fine di un vettore di 1.024 bit (`h4/widereg`): valori non definiti, già dichiarati dalla regola R4.

---

## Cosa ho verificato
Giudice mio (`findings/programmi/mine.py`): Verilator con le opzioni normali, solo porte, programma C++ mio, FNX-IR eseguito da un mio traduttore in Python e non dall'interprete del progetto, ingressi miei.

| Prova | Circuiti | Uguali | Fermati | Due risposte | Morti | Diversi |
|---|---|---|---|---|---|---|
| Scritti a mano (clock divisi, porte di clock, reset, latch, FIFO, memorie, bus, macchine a stati...) | 153 | 135 | 10 | 1 | 1 | 0 |
| A caso, forme da chip vero, 1-3 clock con periodi e fasi a caso | 1.378 | 1.330 | 28 | 11 | 9 (A1) | 0 |
| 43 operazioni in circa 48 posti, 8 bit | 1.034 | 1.029 | 2 | 3 | 0 | 0 |
| Le stesse a 33, 64 e 100 bit | 1.290 | 1.280 | 10 | 0 | 0 | 0 |
| File pubblici (Yosys, VTR, Icarus, Verilator, sv-tests): 1.922 file guardati dei primi 2.000 (di 12.765) in ordine a caso | 367 | 341 | 19 | 0 | 0 | 0 |
| Progetti più grandi (or1200, sha1, sv_chip0 con 2.155 registri...) | 11 | 9 | 2 | 0 | 0 | 0 |

- Scritti a mano: gli altri 6 sono 5 rifiutati da Verilator (errori miei di scrittura) e 1 con valori non definiti (R4).
- File pubblici: i 367 comprendono 7 senza riferimento; altri 1.555 file sono saltati (nessun modulo con clock e uscite adatto al mio giudice). Gli ultimi 78 dei 2.000 non sono stati provati: era finito il tempo del lotto.
- Dal crash A1 in poi le campagne girano con la mia toppa provvisoria, solo per vedere oltre: senza, quei circuiti morirebbero.
- **Il banco del repo vede gli errori?** 284 errori messi da me apposta nei circuiti: 259 visti dal banco, 2 visti solo dal mio giudice (basso 5), 23 da nessuno dei due. Circa il 99% di quelli visibili.

## Cosa NON ho verificato
- ChiBench e `chimera/database` (vietati), la sezione 9 del piano e i rapporti in `gstack/` (non letti).
- PicoRV32 e i 22 chip di 5.4: non li ho lanciati.
- `mutants.py`, `regress.py`, `known.py`: non li ho rilanciati.
- Quello che viene dopo il FNX-IR (compilatore e motore). La strada di `abbassa.py` l'ho provata con il mio giudice su un circuito solo, a tre clock: uguale.
- Gli errori di lettura di Verilator stesso: per scelta del piano il riferimento è Verilator.

## I criteri bastano?
**Non ancora.** Sono buoni per "0 valori sbagliati" contro il Verilator del progetto. Per sostenere "lo stesso risultato di Verilator" di un cliente mancano il confronto con le opzioni normali (M2), il conto a parte dei bit sporchi (M1)
e una quota massima di fermati (basso 3).

I programmi e i circuiti sono in `/tmp/rev_g10_b/` (`findings/programmi/`, `h1/` ... `h9/`).
