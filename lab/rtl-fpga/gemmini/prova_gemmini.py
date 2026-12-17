"""Prova Rocket + Gemmini: lo stesso banco di fase1/prova_rocket.py (convertitore, interprete e Verilator ciclo per
ciclo), con un passo nostro in più fra firtool e il convertitore (array_concat.riscrivi). Nessun file di fase 1 è
modificato: la funzione del convertitore si avvolge da fuori.

Il controllo di fine (`--controllo`) usa il valore atteso di atteso.py al posto di quello del programma di Rocket.
Nel resoconto di `--controllo`, "minstret" non vale nulla: il programma di Gemmini scrive solo MMIO[0], MMIO[1] e
MMIO[4] (mcycle), e prova_rocket.py (non modificato) legge minstret da MMIO[5], che nessuno scrive.
Un array_concat di forma non attesa diventa converti.ErroreConversione: con converti_gemmini.py esce "ERRORE: ..." e
codice 2 (come converti); con questo script (prova_rocket.main non la cattura) si ferma con il traceback e codice 1.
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
    try:
        testo, n = array_concat.riscrivi(testo)
    except array_concat.ErroreConcat as e:
        raise converti.ErroreConversione(f"array_concat: {e}") from e
    info["array_concat_riscritti"] = n
    print(f"array_concat riscritti: {n}", flush=True)
    return testo, info


converti.mlir_da_firrtl = mlir_da_firrtl
import prova_rocket  # noqa: E402
from atteso import controllo_atteso  # noqa: E402

# il valore di controllo del programma di Gemmini (programma/main.c), non quello del programma di Rocket
prova_rocket.controllo_atteso = controllo_atteso

if __name__ == "__main__":
    prova_rocket.main()
