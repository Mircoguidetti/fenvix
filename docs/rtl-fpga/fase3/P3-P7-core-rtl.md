# Fase 3, P3-P7: core RTL ISA v2 provato con Verilator, N1, guasti (21/12/2026)

## Cosa ha verificato / cosa NON ha verificato

- Verificato (MISURATO, Verilator 5.054 su questa macchina, 4 core): le prove della tabella sotto, con i comandi. Il
  core RTL dà gli stessi effetti della copia v2 del modello C++ a ogni ciclo e lo stesso stato intero a ogni Vcycle,
  su programmi a caso validi e densi (L 6, 8, 14), sulle prove dirette del modello, su PicoRV32 intero e su Rocket
  piccolo (24.000 Vcycle).
- NON verificato: sintesi, aree e frequenza (fuori da questo lavoro, PROGETTO-fase3.md §5: serve la fase 3 a
  pagamento); il tempo vero della porta dell'host dal PCIe; le forme O8 vere (W per core nell'ISA e nel compilatore:
  qui c'è il parametro e la prova del rifiuto); la revisione gstack e del revisore esterno di questo codice è il
  passo dopo (P8, file in `gstack/`).
- Stima e tempo vero: il piano dava P3-P7 = 11,5 g da senior (STIMATO, PROGETTO-fase3.md §3); il codice è stato
  scritto in circa 1 ora e un quarto (MISURATO dagli orari dei file: primo file RTL verso le 13:50 UTC, ultimo
  cambio alle 14:58). Per la regola del progetto il codice si rivede da capo
  con la `review` completa e il revisore esterno prima di chiuderlo (P8).

## Cosa c'è

| File | Cosa |
| --- | --- |
| `lab/rtl-fpga/fase3/rtl/fnx_core.sv` | core: coda del programma (4 parole, per `NOP #n`), decodifica, 26 istruzioni, memoria locale, buffer degli XSEND, porta dell'host; banco dei registri N4 (`rf_diviso_rete256_lutram.v`) usato così com'è dal suo posto |
| `lab/rtl-fpga/fase3/rtl/fnx_nodo.sv` | nodo del toro senza code né arbitri (prima x poi y), errori di scontro |
| `lab/rtl-fpga/fase3/rtl/fnx_macchina.sv` | NX × NY core e nodi, contatore del Vcycle (preparazione di 4 cicli, poi VCPL cicli), porta dell'host N1, registro degli errori |
| `lab/rtl-fpga/fase3/rtl/fnx.vlt` | configurazione di Verilator: gli array del banco N4 visibili al banco di prova senza cambiare il file |
| `lab/rtl-fpga/fase3/banco/banco.cpp` | banco di prova: include la copia v2 di `motore.cpp`; fa da host; traccia dai segnali veri di scrittura; i due confronti di PROGETTO-fase3.md §2 |
| `lab/rtl-fpga/fase3/banco/rtl.py` | `rtl.Macchina`: stessa interfaccia di `veloce.Macchina`, costruisce la libreria per configurazione |
| `lab/rtl-fpga/fase3/banco/genera.py` | programmi v2 a caso costruiti già validi e densi, con la copertura |
| `lab/rtl-fpga/fase3/banco/test_caso.py`, `test_dirette.py`, `test_n1.py`, `test_guasti_rtl.py` | prove |
| `lab/rtl-fpga/fase3/programmi/prova_v2.py --rtl` | chip veri sul core RTL, contro modello e interprete |
| `docs/rtl-fpga/fase3/CL-bozza.md` | bozza del contratto core ↔ host e testo della regola N1 per l'ISA |

Tempi del core (deciso da Claude, da rivedere; PROGETTO-fase3.md §4): lettura dei registri al ciclo t (dato a t+1),
ALU a t+1, memoria letta alla fine di t+1 per `LLD`, scrittura alla fine di t+L−1 (visibile da t+L), `SEND` nella rete
al ciclo t+L, un salto per ciclo, arrivo scritto alla fine del ciclo t+L+h (visibile da t+L+h+1). Il core vuole
**L ≥ 3** (lettura del banco 1 ciclo, memoria 1 ciclo dopo l'ALU), non L ≥ 6 come scriveva il piano: il piano contava
già gli stadi veri del prodotto e della URAM, che qui in simulazione non ci sono. Le prove a caso girano a L 6, 8 e
14 come da piano.

## Risultati (MISURATO, 21/12/2026)

Python: `/home/claude/strumenti/venv/bin/python`, dopo `source /home/claude/strumenti/ambiente.sh`.

| Prova | Comando (da `lab/rtl-fpga/fase3/banco`) | Esito |
| --- | --- | --- |
| A caso, L 6 | `python test_caso.py --L 6` | 258 programmi, 774 Vcycle, 9 tori (1-16 core, anche 2 FPGA), tutti uguali; ogni voce di copertura ≥ 1.000 (la più bassa: "LLD a t+L dopo LST stesso indirizzo" 1.001), 99 s |
| A caso, L 8 | `python test_caso.py --L 8` | 263 programmi, 789 Vcycle, tutti uguali, copertura ≥ 1.000, 108 s |
| A caso, L 14 | `python test_caso.py --L 14` | 212 programmi, 636 Vcycle, tutti uguali, copertura ≥ 1.000 |
| Prove dirette | `python test_dirette.py` | 25 prove di test_modello (v2), test_v2 e test_doppio uguali sul core RTL; 19 saltate perché il loro programma non è per questo core (15 con L 1-2, 4 con isa 1 o R ≠ 2.048), elencate dalla prova |
| N1 | `python test_n1.py` | 5 prove: lettura completa a ogni Vcycle uguale al modello; scrittura e rilettura di ogni spazio; fotografia ripristinata in una macchina nuova e corsa uguale; comando a motore in corsa senza effetto e con l'errore acceso (in preparazione e in corsa); core senza memoria (O8) rifiutato con LLD/LST e accettato senza |
| Guasti | `python test_guasti_rtl.py` | 55 guasti (le 26 istruzioni, tempi, rete, banco dei registri, porta dell'host, banco di prova): 55 presi. Al primo giro uno sfuggiva ("buffer XSEND non azzerato": l'host leggeva tutto e il risultato tornava uguale); il banco ora controlla che il buffer abbia a ogni Vcycle tante voci quante XSEND emette il programma, e il guasto è preso |

Chip veri, da `lab/rtl-fpga/fase3` (`python programmi/prova_v2.py FNX --rtl ...`): a ogni ciclo gli effetti del
core RTL uguali al modello, a ogni Vcycle lo stato intero uguale al modello e lo stato per nome uguale all'interprete
della fase 1.

| Chip | FNX-IR (sha256) | k, toro, VCPL | Vcycle | Esito |
| --- | --- | --- | --- | --- |
| PicoRV32, firmware intero (`--pico`) | 42c73f1085104117 | 8, 3 × 3, 587 | 621.533 | tutto uguale; firmware "ok", fine 3331305460, come la fase 1; 400.827.186 cicli RTL in 13 min 25 s (1.049 Vcycle/s con il modello); 126 letture complete con N1 (ogni 5.000 Vcycle e dopo l'ultimo), 0,1 s l'una: circa l'1,6% della corsa |
| Rocket piccolo (`--cicli-rif 24000 --ogni-n1 12000`, reset nei primi 20 cicli; FNX-IR da `fase1/prova_rocket.py` con il FIRRTL di `installa-rocket.sh`) | 4041872d83d8be5f | 64, 8 × 8, 1.232 | 24.000 | tutto uguale; 35.436.627 cicli RTL in 8 min 7 s (74 Vcycle/s con modello e interprete); 3 letture complete con N1 (Vcycle 0, 12.000 e dopo l'ultimo), 7,4 s l'una: circa il 4,6% della corsa |

Le corse dei chip sono girate con il banco di prima del controllo nuovo del buffer degli XSEND (questi programmi non
hanno XSEND: F = 1). Le prove a caso, dirette e di N1 si rifanno con il codice finale dopo la revisione.

## Scelte e scarti dal piano (deciso da Claude, da rivedere)

- La copertura la conta il generatore sul programma, non il banco sui segnali: il programma è lo stesso a ogni
  Vcycle e il banco confronta ogni Vcycle, quindi ogni cosa contata è successa e il core l'ha fatta uguale al modello.
  Le letture "proprio a t+L" si contano per difetto (un registro letto e riscritto nello stesso ciclo non si conta).
- Le prove dirette non sono nuove: sono quelle del modello (test_modello v2, test_v2, test_doppio), che hanno già i
  valori limite di ogni istruzione, fatte girare sul core.
- N1 si legge a ogni Vcycle nelle prove a caso e dirette; sui chip ogni N Vcycle (PicoRV32 5.000, Rocket 12.000) e
  dopo l'ultimo, come da piano (costo ≤ 10%).
- XSEND fra FPGA: il banco simula F macchine (F = 2 nelle prove a caso) e fa da host fra loro.
