"""converti.py di fase 1 (stessa riga di comando) con il passo nostro array_concat davanti, per Rocket + Gemmini.
Serve per avere il .fnx e la mappa delle istanze (--mappa-istanze) senza il banco. Nessun file di fase 1 cambia.
Uso: python3 -I converti_gemmini.py firrtl p.fir --annotazioni p.anno.json --ignora-annotazioni-sconosciute \
       --mappa-istanze X.ist.json -o X.fnx"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import prova_gemmini  # noqa: F401  (mette array_concat davanti a converti.mlir_da_firrtl)
import converti

if __name__ == "__main__":
    sys.exit(converti.main(sys.argv[1:]))
