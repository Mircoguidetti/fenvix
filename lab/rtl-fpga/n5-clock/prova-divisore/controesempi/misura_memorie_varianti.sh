#!/bin/bash
# Giro 14 (dopo il piano C, richiesta di Mirco del 22/12): memorie_tolte fermava per sbaglio una memoria in un modulo
# usato con 3 insiemi di parametri (prova del lavoro U5: lab/rtl-fpga/g0-u0/u5/banchi/prove-d6/fpga_ram_varianti1-3.v,
# commit fc245f5e; file usati così come sono). Due errori di conteggio: la stessa memoria arrivava una volta per ogni
# copia del modulo fatta da Verilator ed era contata in ogni variante, e `seq.firmem.read_port` contava come memoria.
# Dopo la correzione le 3 forme devono passare e dare 0 differenze contro Verilator.
# Convertitore v2 + confronto con Verilator (prova2.py, modi v2 e v0, semi 3 e 5, 200 tick attivi).
# Uso (dalla radice del repo, dopo source $FNX_STRUMENTI/ambiente.sh): bash .../misura_memorie_varianti.sh
set -u
C=$(cd "$(dirname "$0")" && pwd)
U5=$C/../../../g0-u0/u5/banchi/prove-d6
for k in 1 2 3; do
  echo "== fpga_ram_varianti$k.v"
  python3 -I - "$C/../../fnxir2" "$U5/fpga_ram_varianti$k.v" <<'PY' 2>&1 | cut -c1-200
import os, sys, tempfile
sys.path.insert(0, sys.argv[1])
import prova2 as P, banco2 as B2
C = sys.modules["converti"]
with tempfile.TemporaryDirectory(prefix="n5_mem_") as lavoro:
    try:
        p = P.prepara([sys.argv[2]], "cima", ["clk=2"], lavoro)
    except C.ErroreConversione as e:
        print("ERRORE del convertitore:", str(e)[:180])
        sys.exit(0)
    for seme in (3, 5):
        for modo in ("v2", "v0"):
            try:
                P.corsa(p, modo, seme, 200, [])
                print(f"  seme {seme} modo {modo}: 0 differenze")
            except B2.Differenza as e:
                print(f"  seme {seme} modo {modo}: DIFFERENZA: {str(e)[:150]}")
PY
done
