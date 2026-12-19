# Corsia veloce con il calendario vero (19/12/2026)

Risultato e numeri: `docs/rtl-fpga/corsia-calendario/RISULTATO.md`. Strumenti: CIRCT, KaHyPar e Verilator di
`lab/rtl-fpga/installa.sh` (in `/home/claude/strumenti`). Nessun file del motore, del compilatore, dell'interprete o
del giro 4 è cambiato: tutto li usa da fuori.

- `calendario_corsia.py CHIP.fnx F K USCITA.json [--Lf --nf --salto --salto-ff --varianti --migliora --affina
  --registri]`: per ogni FPGA, calendario di oggi (compilatore vero), insieme di nodi veloci del giro 4
  (`luce-giro4/corsia/corsia.py`, non modificato), grafo rifatto con `calendario.pianifica` vero con quelle istruzioni
  nella corsia, calendario a lista con latenza per core, controllo indipendente (`verifica`), limite del grafo
  (`limite`), piani B (`migliora`: priorità corretta sulla catena critica; `affina`: nodi veloci scelti con il
  calendario vero). Controllo sempre acceso: con la corsia vuota il calendario ridà gli stessi tempi del compilatore.
- `prova_verifica.py CHIP.fnx`: il controllo `verifica` trova 4 rotture fatte apposta (arco, posti, collegamento del
  toro, VCPL) e dà zero errori sui calendari veri (`risultati/prova-verifica.txt`).
- `rifai.sh`: tutte le corse (`risultati/*.json`, `*.log`); `tabella.py`: tabella dai `.json`
  (`risultati/tabella.txt`).

Chip (in `/tmp`, rifatti come nel giro 4, sha256 uguali): PicoRV32 1 e 16 (`luce-giro3/lotti/multi_pico.py` + 
`fase1/fnxir/converti.py`), Rocket piccolo e grande a 1 core e grande a 6 core (`luce-giro4/rocket/prepara_rocket.sh`
con SmallRocket1CoreBusConfig, BigRocket1CoreBusConfig, BigRocket3x3CoreMeshConfig), Rocket a 64 core
(`n4-memoria/generati/rocket64.fir.xz` con `fase1/fnxir/converti.py firrtl --annotazioni ... 
--ignora-annotazioni-sconosciute`, sha `cc58e734…` come nel giro 4).
