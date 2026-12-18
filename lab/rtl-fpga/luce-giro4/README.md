# Luce, giro 4: prototipi (18/12/2026)

Risultato e numeri: `docs/rtl-fpga/luce-giro4/RISULTATO.md`. Strumenti: `lab/rtl-fpga/installa.sh`. Tutto usa il
compilatore della fase 2, il convertitore e l'interprete della fase 1 e il generatore dei lotti del giro 3 da fuori.
- `latenza/sweep_L.py CHIP.fnx F USCITA.json --k ... --L ...`: E1, VCPL con latenza L diversa (python del venv).
- `corsia/corsia.py CHIP.fnx F K USCITA.json [--Lf --nf --salto --controllo]`: E2, corsia veloce (modello sul grafo
  vero, limite con cammino, carico, `core` e corsia). `corsia/rifai.sh` rifà tutte le corse dei risultati.
- `rocket/prepara_rocket.sh CONFIG CARTELLA`: Rocket dal Verilog di Parendi a FNX-IR senza Maven (`involucro.py`,
  `plusarg_stub.v`, `converti_leggero.py`; approssimazione sul reset asincrono scritta nello script).
- `lotti_grandi/`: idea 1 sui chip grandi. `genera_lotti_pezzi.py CHIP.fnx CARTELLA` (lotti spezzati, operazioni
  larghe), banchi `banco_lotti_rocket.cpp` e `banco_vl_rocket.cpp`, prove `prova_larghe.py`, `prova_giro3_con_pezzi.py`,
  `prova_interprete.py`, misure `misura.sh` e `misura_parallelo.sh`. Compilazione dei lotti: `g++ -O3 -march=native
  -std=c++17 -DBL=8 -I. -c` su ogni .cpp della cartella, poi link (`lotti_grandi/fai.sh B PROCESSI`, da lanciare nella cartella generata, con banco.cpp copiato lì).
- `tabelle.py`: tabelle di E1 ed E2 dai file di uscita (`risultati/tabelle.txt`).
