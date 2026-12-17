"""Prova Rocket + Gemmini: lo stesso banco di fase1/prova_rocket.py (convertitore, interprete e Verilator ciclo per
ciclo), con un passo nostro in più fra firtool e il convertitore (array_concat.riscrivi). Nessun file di fase 1 è
modificato: la funzione del convertitore si avvolge da fuori.

Uso: come prova_rocket.py, con il FIRRTL e le annotazioni già passati da prepara_fir.py.
"""
import os
import sys

QUI = os.path.dirname(os.path.abspath(__file__))
FASE1 = os.path.join(QUI, "..", "fase1")
sys.path.insert(0, QUI)
sys.path.insert(0, os.path.join(FASE1, "fnxir"))
sys.path.insert(0, FASE1)
import array_concat  # noqa: E402
import converti  # noqa: E402

_originale = converti.mlir_da_firrtl


def mlir_da_firrtl(*a, **k):
    testo, info = _originale(*a, **k)
    testo, n = array_concat.riscrivi(testo)
    info["array_concat_riscritti"] = n
    print(f"array_concat riscritti: {n}", flush=True)
    return testo, info


converti.mlir_da_firrtl = mlir_da_firrtl
import prova_rocket  # noqa: E402

if __name__ == "__main__":
    prova_rocket.main()
