# Core sull'ISA v4, un Vcycle alla volta (V = 1)

Progetto: `docs/rtl-fpga/core-v4/PROGETTO-core-v4.md`. Risultati: `docs/rtl-fpga/core-v4/RISULTATI-core-v4.md`. Contratto:
`docs/rtl-fpga/isa-v4/ISA-v4.md`. È una copia di lavoro separata: `fase3/`, `fase2/` e `isa-v4/` si usano da fuori, senza cambiarli.

| Cartella o file | Cosa |
| --- | --- |
| `rtl/` | `fnx4_macchina` (una FPGA) = `fnx4_passo` (tempo, pause, crediti, fermata) + `fnx4_raccolta` (XSEND → lotti) + `fnx4_consegna` (lotti → cassette) + i core: `fnx4_core`, con `fnx4_alu` e, da fuori, il banco N4 e il nodo della rete |
| `modello/carica4.py` | caricatore: controlla il programma e fa le tabelle e le scritture dell'host |
| `modello/motore4.cpp`, `.py` | modello C++ veloce, stessa interfaccia di `isa-v4/modello_v4.py` |
| `banco/banco4.cpp`, `rtl4.py` | F macchine RTL con un trasporto a ritardi casuali, confronto col modello a ogni ciclo |
| `banco/denso4.py` | programmi a caso densi, validi per il contratto |
| `chip/chip4.py` | chip veri con una FPGA, da un programma v2 convertito |
| `prove_modello.py` | modello C++ contro modello Python |
| `prove4.py` | tutte le prove del core |
| `guasti4.py` | una riga dell'RTL rotta alla volta: le prove devono accorgersene |
| `scambio_a2.py` | quanto dura lo scambio dentro la macchina con le quantità vere di Rocket su 8 FPGA |
| `risultati/` | uscite delle ultime corse |

```
source /home/claude/strumenti/ambiente.sh        # Verilator 5.054, da lab/rtl-fpga/installa.sh
python3 prove_modello.py
python3 prove4.py                                # tutte; --veloce ne fa un decimo; oppure i nomi delle prove
python3 guasti4.py --solo consegna               # senza --solo li fa tutti
```

**Le memorie di un core.** Dal 24/12/2026 programma e dati stanno in due URAM (`ram_style = "ultra"`): i dati in righe da 64 bit, quattro parole per riga, con gli stessi tempi di prima. Il confronto
a ogni ciclo con il core di prima, e i guasti su queste righe, stanno in `../cl-v4-exchange/` (`bench/core_alone.py`, `run_faults.py`). Dopo un cambio qui si lanciano anche quelle prove, poi `python3 ../cl-v4-exchange/make_rtl.py`
rifà le impronte.

**Se la fase 3 cambia un pezzo comune.** Banco N4 e nodo arrivano da soli. L'ALU è una copia: `prove4.py alu` fallisce se il testo
della fase 3 è diverso, e basta ricopiare il blocco in `rtl/fnx4_alu.sv`.
