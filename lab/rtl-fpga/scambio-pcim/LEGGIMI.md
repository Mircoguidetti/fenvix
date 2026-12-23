# scambio-pcim: le FPGA si scambiano i lotti da sole, attraverso la memoria dell'host

Il contratto è `docs/rtl-fpga/scambio-pcim/SCAMBIO.md`, il progetto e le revisioni in `PROGETTO-scambio.md`, le misure in `RISULTATI-scambio.md`.

- `rtl/`: il modulo (`fnxs_scambio.sv`, con `fnxs_manda.sv` e `fnxs_ricevi.sv`). `fnxs_crc.svh` è scritto da `genera_crc.py`.
- `host/fnxs_host.h`: la parte dell'host, in C. Non sa niente di AWS: chi la usa le dà quattro funzioni (scrivi e leggi un registro, aspetta, barriera).
- `banco/`: la memoria dell'host finta (ritardi, risposte fuori ordine, righe rovinate, controlli del protocollo AXI) e le prove.
- `prove.py`: tutte le prove. `guasti.py`: un guasto alla volta, per vedere se le prove se ne accorgono. `stima_yosys.sh`: l'area.

```
bash lab/rtl-fpga/installa.sh          # Verilator 5.054, senza root; stampa la cartella di ambiente.sh
source <cartella>/ambiente.sh
python3 lab/rtl-fpga/scambio-pcim/prove.py --veloce     # qualche minuto
python3 lab/rtl-fpga/scambio-pcim/prove.py              # tutto
python3 lab/rtl-fpga/scambio-pcim/guasti.py
```

**Verilator non prova la shell vera di AWS, né il clock.** Le latenze della memoria finta sono quelle misurate in fase 3a.
