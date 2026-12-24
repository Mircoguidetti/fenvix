# K0: cocotb su PicoRV32 dietro il guscio a mano, e quanto costa per ciclo (23/12/2026)

Compito: `PIANO-v4.md`, fase 5b, riga K0. Piano e revisioni: `docs/rtl-fpga/cocotb-k0/`. Costo: 0 €.
Macchina: contenitore di Claude, 4 core Intel Xeon a 2,10 GHz. cocotb 2.0.1, Verilator 5.054, Python 3.13.18, nessuno
modificato. File del ramo usati al commit 7e39d9e0.

## Risposta in breve

1. **cocotb regge il guscio? Sì.** Lo stesso test cocotb, senza una riga diversa, dà gli stessi valori sul chip in Verilator
   e sul chip dietro il guscio: 621.533 cicli, testo `"ok\n"`, impronta `68aff4b0567ced7e`, e tutti i bit delle 6 uscite
   uguali a ogni ciclo. I gusci rotti vengono presi. Il piano B (30-45 h) non serve per quello che K0 prova.
2. **Quanto costa? Circa 36 µs per ciclo (MISURATO)** con un banco piccolo che tocca il chip a ogni ciclo: 36,6 e 36,3 µs
   di media in due serie. Le singole corse però vanno da 26 a 49 µs, e due revisori hanno avuto 31,8 e 30,2 µs di media a
   macchina condivisa: si legge "circa 36", non "36,3".

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (MISURATO):** le prove P1-P10 qui sotto, rifatte da zero con `rerun.sh`; il costo di cocotb per ciclo in due
  serie complete.
- **STIMATO:** la riga su lr10. Il costo è misurato su questa macchina e su un banco piccolo.
- **NON verificato:** uscite che dipendono da ingressi dello stesso ciclo e uscite del chip oltre le 6 del guscio (G3); il
  guscio generato (K1); valori X; più clock; altri simulatori; FPGA; banchi cocotb di altri, che possono costare di più.
- **Meccanismo non dimostrato:** perché cocotb costa di più quando nello stesso processo gira il nostro modello software.

## Prove (MISURATO, `results/tests.txt`)

| Prova | Esito |
| --- | --- |
| P1 `bench` e `bench_falling` sul chip in Verilator | passano, tutti i valori attesi |
| P2 gli stessi sul guscio, e `bench` con le scritture come sugli altri simulatori | passano, stessi valori |
| P3 guscio con le uscite in ritardo di un ciclo | fallisce: nessun trap in 1.000.000 di cicli, dopo gli stessi 326.412 accessi e la stessa impronta visti in G0 |
| P4 guscio con `mem_valid` sbagliato in alcuni cicli | fallisce solo per l'impronta, `cc24953d101cd4ef`, la stessa che vede il banco SystemVerilog di G0 |
| P5 tutti i bit delle 6 uscite, reset compreso | `05a0b1b32028b015` su chip e guscio, come in G0 |
| P6 guscio con `mem_instr` sbagliato | cambia in `b642092267ecad95`, come in G0: la traccia lo prende |
| P7 che cosa si legge subito dopo il fronte | sotto |
| P8 test che non esiste | segnato come errore |
| P9 senza il programma del motore | il guscio si ferma, il chip no, anche con il banco SystemVerilog: gli eseguibili sono quelli giusti |
| P10 cicli di `clock_only` | 621.533 fronti |

**Per G3: quando cocotb legge e scrive rispetto al fronte (MISURATO con Verilator, uguale su chip e guscio).**
- **Legge:** subito dopo `await RisingEdge(clk)` si vede ancora il valore **vecchio**: 307.385 volte su 307.385 in cui
  `mem_valid` cambia. Il valore nuovo si vede dopo `ReadOnly()`: 307.385 su 307.385.
- **Scrive:** un ingresso scritto subito dopo il fronte entra nel ciclo **dopo**, come con il banco SystemVerilog che
  scrive con `<= #1`. Se entrasse in quello stesso ciclo, cicli e impronta sarebbero diversi. Vale nei due modi di
  scrivere di cocotb (`COCOTB_TRUST_INERTIAL_WRITES` a 1 e a 0).

## Costo per ciclo (MISURATO)

Media di ogni serie; nell'ultima colonna minimo e massimo delle singole ripetizioni nelle due serie. µs per ciclo.

| Voce | Serie 1 | Serie 2 | Singole corse |
| --- | --- | --- | --- |
| **cocotb, banco normale (due risvegli per ciclo): il numero di K0** | **36,6** | **36,3** | 26,0-48,5 |
| cocotb, banco con un risveglio per ciclo (`bench_falling`) | 29,5 | 28,2 | 21,9-39,0 |
| cocotb dà solo il clock e il test dorme (tetto, vedi sotto) | 4,0 | 3,8 | 3,4-4,6 |
| banco normale con la variabile a 0 (3 corse per serie) | 83,0 | 101,2 | 77,5-117,8 |
| del numero di K0, il nostro Python da solo | 1,9 | 1,7 | 1,3-2,3 |
| le opzioni `--vpi --public-flat-rw`, già tolte dal numero di K0 | 0,6 | 0,7 | 0,5-1,0 |

- **Che cosa contano le prime due righe e quella con la variabile a 0:** il tempo in più rispetto al banco SystemVerilog di G0 compilato con le stesse opzioni, tolto l'avvio
  di cocotb. Quasi tutto è cocotb (risvegli, letture, scritture): il nostro Python è circa il 5%.
- **"Solo clock" è un tetto:** qui si toglie solo l'avvio, quindi dentro c'è anche Verilator che simula il chip fermo in
  reset, circa 0,7 µs (MISURATO dai due revisori).
- **Le corse sono sparse.** `rtl-bench` va da 17,2 a 31,6 s. Il piano dice di rifare la serie una volta se lo scarto passa
  il 15%: fatto, resta sparsa. Le due medie quasi uguali (36,6 e 36,3) non vogliono dire precisione all'1%: i due revisori
  esterni hanno avuto 31,8 (5 corse) e 30,2 µs (3 corse). La causa della variazione non l'ho trovata.
- **Con la variabile a 0 costa 2-3 volte tanto.** È il modo di serie di cocotb sui simulatori diversi da Verilator, GHDL e
  NVC. Misurato solo in Verilator: quanto costi su quelli non lo dice.
- **Davanti al guscio** la stessa differenza è 46,6 e 56,3 µs. Confrontata con il chip nelle stesse 3 ripetizioni (35,0 e
  33,0 µs) fa 11,5 e 23,3 µs in più. Il tempo del motore è già tolto (è anche in `shell-base`). Prova del revisore esterno del
  giro 2 (3 ripetizioni): con una libreria finta che ridà le uscite registrate al posto del modello software, il di più
  scende in media da 25 a 4 µs. Quindi viene quasi tutto dal modello software nello stesso processo, che sulla FPGA non c'è:
  il numero da usare resta quello sul chip in Verilator. Il meccanismo non è dimostrato.
- I due orologi (dentro il test e fuori) tornano entro l'1% sulle medie, entro il 4% sulle singole corse. I conti rifatti in awk con le mediane danno 38,2 e 34,2 µs.
- **Non si confronta con i 9-12,6 µs di UVM** (`g0-u0/RISULTATI.md`): altra CPU.

## Che cosa vuol dire per lr10 (STIMATO)

Formula di `testbench-clienti/velocita.py`, viaggio host-FPGA 0 / 2 / 10 µs, contro il miglior Verilator multithread:

| Banco | Velocità |
| --- | --- |
| nessun banco (traguardo) | 3,00 |
| cocotb dorme, solo clock (circa 4 µs, chip in reset compreso) | 2,80 / 2,66 / 2,24 |
| un risveglio per ciclo (28-30 µs) | 2,10 / 2,04 / 1,82 |
| **banco normale a ogni ciclo (36 µs)** | **1,99 / 1,94 / 1,75** |
| banco normale, variabile a 0 (83-101 µs) | 1,52-1,60 / 1,50-1,58 / 1,42-1,48 |

Con la forchetta delle singole corse (26-49 µs) il banco normale dà 1,85-2,16 con viaggio 0. La stima di `STIMA.md` §2
usava 20, 114 e 200 µs: il nostro banco piccolo cade fra i primi due. I 114 µs erano di un banco vero di altri con cocotb
1.x, simulazione del core compresa: non è smentito, è un altro banco.

**Come si torna verso il 3:** lasciare correre il motore quando il test dorme (il comando "corri N cicli", C6 del piano). Un
test che dorme costa circa 4 µs per ciclo invece di 36, quasi tutti per il clock che dà cocotb. Se con quel comando si
può fare a meno anche di quello è da provare in C6.

## File

`bench.py` (logica del banco, senza cocotb), `test_pico.py` (test cocotb), `k0.py` (costruisce, prova, misura),
`analysis.py` e `analysis.awk` (conti nei due modi), `rerun.sh` (tutto da zero). `results/`: prove, due serie di misure,
conti, versioni. Le due serie le ho lanciate con `k0.py misura`, oggi `measure`; `rerun.sh` l'ho provato da zero fino alle prove
(`no-measure`).

**Dopo la chiusura, il 23/12 sera, il codice è stato tradotto in inglese:** prove P1-P10 e K1 rifatti da zero con gli stessi risultati; `results/tests.txt` è la corsa
nuova. I tempi non sono stati rimisurati: nelle due serie sono cambiati solo i nomi delle varianti. I nomi vecchi, che restano nel piano e nei rapporti, sono nella tabella di
`docs/rtl-fpga/cocotb-k0/PIANO-traduzione.md`.

## Revisioni

Piano: tre giri, in `docs/rtl-fpga/cocotb-k0/PIANO.md`. Codice e risultati: skill gstack `review` 1.113.3.0 (non
modificata; la sua voce esterna, Codex, qui non c'è) e revisore esterno, un'altra istanza di Claude con solo i file e la
domanda. Rapporti in `docs/rtl-fpga/cocotb-k0/gstack/`.

| Giro | gstack (critici/alti/medi/bassi) | Revisore esterno | Esito |
| --- | --- | --- | --- |
| 1 | 0 / 0 / 0 / 4 | 0 / 0 / 2 / 3 | puliti tutti e due, numero principale confermato. Corretti tutti: "solo clock" è un tetto, spiegazione del costo davanti al guscio, P3 e P9 più strette, medie fatte per ripetizione, serie incomplete rifiutate |
| 2 (revisori nuovi) | 0 / 0 / 0 / 5 | 0 / 0 / 0 / 7 | **puliti tutti e due.** Corretti tutti i bassi (testo, e `analysis.awk` che accettava una serie incompleta) e rifatte le prove da zero. Chiuso qui, per la regola del 22/12: restavano solo bassi |

## Che cosa resta

K1 (guscio generato) aspetta G1-G4 secondo il piano (r. 143); partire dopo il solo G1-G2 chiede un controllo nuovo. K2
aspetta G3. K0 non cambia queste attese.
