# Revisione del pezzo 2 di E2, e delle correzioni al pezzo 1, con `review`, giro 1 (24/12/2026)

**Critici 0 / alti 0 / medi 1 / bassi 1. PULITO.**
Il core nuovo fa la stessa cosa di quello di prima: non ho trovato nessuna differenza. Il rilievo medio è sulle prove: se il circuito non si costruisce, un guasto del core può contare ancora come "visto".

Skill: gstack `review`, tutta, con tutti gli specialisti (`--all-specialists`), fatta a mano, senza altri agenti. Diff: `90876ba9..a7b7e45f`, letto in una copia in `/tmp/review-g3`. Percorsi sotto `lab/rtl-fpga/cl-v4-exchange/`.

## Cosa ha verificato / cosa NON ha verificato
**Verificato eseguendo** (Verilator 5.054, Yosys 0.72):
- un banco mio con i due core affiancati e ingressi a caso (dettagli sotto);
- `core_alone.py pair` sui gruppi `quarters`, `limiti`, `periodi corti`, `errori`, `rifiuti`, `senza memoria`: 111 programmi, 0 sbagliati, 1.207.457 cicli;
- `core_alone.py random quarters`: 20 programmi, 0 sbagliati, 240 coppie di quarti; `run_tests.py whole`: 20 sbagliati su 20;
- `space.py` intero: stessi numeri di `results/space.txt`;
- i guasti 105, 111, 142 e 163 della lista, tutti visti; 7 miei nel core; il 170 e il 172 con il banco mio; 2 copie rotte apposta e un `g++` finto che si uccide, per provare `run_faults.py`.

**Verificato leggendo:** tutto il diff, `core_alone.py`, `space.py`, `run_tests.py`, `run_faults.py`, `make_rtl.py`, il workflow; le pagine AMD UG901 (Inference Capabilities) e DS923 (UltraRAM Switching Characteristics), lette attraverso uno strumento che le riassume.

**NON verificato:**
- le serie intere (1.548 programmi per `model`, `pair` e `random`; i 271 programmi; tutti i guasti), che girano altrove;
- i guasti 106 e 107 (scambi di misure): solo letti. I guasti 164-169, 171 e 173 non li ho provati; 170 e 172 solo con il banco mio, non con `run_faults.py`;
- che cosa fa davvero Vivado con queste memorie: gratis non si può sapere.

## Sezioni e specialisti
- **Passi 1-3** (diff, chi chiama, casi limite, controlli allentati) e **passo 4, `specialists/cross-cutting.md`**: fatti da me. Danno che non si annulla: nessuno trovato.
- **`gate-integrity.md`:** PL-1 e PL-2 (verde senza aver provato niente) danno M1. **Gate edits:** none: il guasto "zeri della vecchia sezione PCIM" esce da `run_faults.py` ma sta in `space.py`, che lo vede; la prova 2 del piano è cambiata con il motivo scritto.
- **Non si applicano:** passo 5 (correzioni: qui si rivede soltanto), registro e script di gstack, secondo modello (è un lavoro a parte), dati di utenti, permessi, pagamenti, database, modelli di linguaggio.

## I rilievi del giro 2 del pezzo 1, uno per uno
| Rilievo | Risolto? | Prova |
| --- | --- | --- |
| M1 (04), senza il modello tutto è "visto" | **Sì** dove era; **torna nelle prove nuove del core** | con lo stesso `g++` finto, `large` e `sizes`: `UNSEEN ... does not build: the model`, 0 su 4. Per il gruppo `core` vedi M1 qui sotto. La prova sulla copia senza guasti, proposta allora, non c'è |
| B1 (04), impronte che mancano | **Sì** | cambiati `isa-v4.csv`, `banco_cl.cpp`, `motore.cpp` e il core di partenza: `--check` li nomina tutti, rc 1. Con `strace` su due programmi di `core_alone.py` (circuito già costruito) e sull'avvio di `space.py`, nessun file fuori elenco |
| B2 (04) e 1 (04b), 0x30 spegne gli errori 0-3 | **Sì** | guasto 142: `0x08 reads 0x10, the errors 0x1 are gone and nobody cleared them` |
| 2 (04b), misure uguali fra loro | **Sì** | guasto 105 visto da `sizes 1`. Per 106 e 107, letto: nessuna coppia di misure è uguale con tutti e due i semi |
| 3 (04b), `large` e la maschera delle memorie | **Sì** | guasto 111: `a core of the top as it is has no memory` |

## Rilievi nuovi
| # | Voto | Dove | In breve |
| --- | --- | --- | --- |
| M1 | **MEDIO** | `run_faults.py:121`; `bench/core_alone.py:175`; `run_tests.py:55` | un guasto del core "visto" anche se il circuito non è mai partito |
| B1 | BASSO | `space.py:93` | `space.py` non lancia `make_rtl.py --check` |

### M1. MEDIO: nel gruppo `core` un banco che non parte conta come guasto visto
`run_faults.py` scarta una copia che non si costruisce solo se nel testo trova `%Error`, `does not build` o `error:`. Le prove nuove non scrivono `does not build`. `core_alone.py` conta i programmi in cui il circuito è davvero diverso, ma `run_faults.py` non guarda quel numero. E quel numero non è sempre giusto: conta anche l'errore "il banco non trova un segnale".

**Prova 1:** un `g++` finto che si uccide quando compila `banco4.cpp` (come se finisse la memoria).
```
$ run_faults.py --processes 1 --part 0/6 core
seen   162 core, ... 1 programs, 1 wrong (0 because the circuit differs), 0 cycles ... RuntimeError: g++ fallito
seen   168 core, ... 1 programs, 1 wrong (0 because the circuit differs), 0 cycles ... RuntimeError: g++ fallito
2 faults as they should be of 2
```
**Prova 2:** nessun guasto nel circuito, tolto solo il commento `verilator public_flat_rw` da `mem`: il banco non trova più la memoria.
```
run_faults.one -> (True, '... 1 wrong (1 because the circuit differs), 0 cycles ... DifferenzaRTL: banco: ...')
$ XCL_RTL=<quella copia> run_tests.py whole
ok    fault, a row at random ...: 20 programs, 20 wrong (20 because the circuit differs), 0 cycles ... u_core.mem non trovato
ALL PASSED
```
Il controllo `whole` resta verde con 0 cicli simulati.

- **Quanto pesa:** oggi niente. Gli strumenti funzionano, e il motivo vero di `whole` è giusto (`effetti diversi dal modello`). Un errore di Verilator (nome sbagliato nel circuito) viene scartato bene: provato. Ma la frase "A copy that no longer builds does not count as seen" non è vera per il core.
- **Rimedio:** in `core_alone.py` non contare i messaggi che cominciano con `banco:`, e scrivere `does not build` quando l'errore non è una `DifferenzaRTL`. Così bastano i controlli che ci sono già in `run_faults.py` e in `run_tests.py`. In più, le stesse prove una volta sulla copia senza guasti: devono passare.

### B1. BASSO: `space.py` parte anche con i file cambiati
`PIANO.md` §1: "`make_rtl.py --check` si ferma se uno cambia, e tutte le prove lo lanciano per primo". `space.py` è la prova 6 e non lo fa.

**Prova:** copia con `core-v4/rtl/fnx4_core.sv` cambiato; `make_rtl.py --check` dice rc 1, `space.py` lancia Yosys lo stesso (4 avvii contati con un Yosys finto).
**Quanto pesa:** i numeri di oggi sono giusti (rifatti sul commit pulito). Conta se un altro cambia il core di partenza: il confronto "di oggi" cambierebbe in silenzio.
**Rimedio:** la stessa chiamata all'inizio di `main()`.

## Controllato e giusto
**Il core nuovo è uguale a quello di prima.** Ho preso il testo che fa `core_alone.pair()` e l'ho pilotato con ingressi a caso: porta dell'host in moto e da fermo, indirizzi oltre `W`, letture e scritture insieme, programmi a caso. Due semi per ogni riga:

| W | MEM | L | Cicli per seme | Esito |
| --- | --- | --- | --- | --- |
| 1, 2, 3, 4 | 1 | 3 | 200.000 | uguali |
| 5 | 1 | 3 | 400.000 | uguali |
| 6, 7 | 1 | 4 | 200.000 | uguali |
| 8 | 1 | 5 | 200.000 | uguali |
| 13 | 1 | 14 | 200.000 | uguali |
| 64 | 1 | 4 | 400.000 | uguali |
| 67 | 1 | 4 | 200.000 | uguali |
| 64 e 5 | 0 | 4 e 3 | 200.000 | uguali |

**Il confronto fianco a fianco vede davvero le differenze.** Guasti miei, più il 170 e il 172 della lista (ultime due righe), tutti visti:

| Guasto | Dove si vede |
| --- | --- |
| un bit di `x_r` in un caso solo | `different: x_r` |
| `plen` sbagliato per un valore solo | registro |
| un bit di una riga di `mem` che nessuno sta scrivendo | contenuto della memoria |
| un bit di una riga di `im` | contenuto della memoria |
| `t_mwa` sbagliato per un indirizzo solo | uscita |
| `e_secca` spento in un caso solo | uscita |
| tabella dell'ALU scritta quando non si deve (banco vero, `pair`) | `different: q_ctl`, `h_rd` |
| primo indirizzo oltre `W` che non legge 0 | `different: mem_q`, `h_rd` |
| ultima riga che manca con W = 7 | `different: mem_q`, `h_rd` |

Una prima versione del guasto su `x_r` non si vedeva: la condizione che avevo scelto non capitava. Con una condizione che capita, si vede.

**La memoria "a caso" fa quello che dice.** Cambia solo il quarto scritto, solo quando riga letta e riga scritta sono la stessa. Con quella il core passa 240 coppie su 240; con tutta la riga a caso sbagliano 20 programmi su 20, per un valore diverso dal modello.

**La forma va bene per una URAM, per quello che dice AMD.** UG901: due porte con lo stesso clock, una legge e una scrive, permessi di scrittura a byte, porta A sempre prima della B. Il core usa una lettura, una scrittura e un clock. I tre quarti non scritti sono giusti in tutti e due gli ordini.

**I numeri di Yosys sono onesti.** Rifatti: 5 Block RAM e 2 URAM per core, contro 21 e 0. Senza `ram_style` su una memoria: 13 e 1, quindi i controlli falliscono per il motivo giusto. I 500 MHz usati per il ritardo della URAM (2,0 ns) si trovano in DS923 per la velocità -2. Il file dice da solo che per Vivado è una stima.

**`run_faults.py` è lento sul core:** il guasto 163 ha chiesto fra 4 e 12 minuti su questa macchina, divisa con altri. È visto solo da `pair`, per il motivo giusto (`different: mem_q`).

Pre-Landing Review: 2 issues (0 critical, 2 informational). Gate edits: none.

PULITO
