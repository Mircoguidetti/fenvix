"""U0: reg_dut.v nel motore (stessa strada di ../guscio/prepara_pico.py) e la sua mappa delle porte (mappa_reg.h).
Uso: venv/bin/python -I prepara_reg.py CARTELLA_LAVORO"""
import os
import sys

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(QUI, '..', 'guscio'))
import prepara_pico as PP  # noqa: E402


def main():
    lav = sys.argv[1]
    os.makedirs(lav, exist_ok=True)
    info, p = PP.mappa(PP.converti.mlir_da_verilog([os.path.join(QUI, 'reg_dut.v')], 'reg_dut'), lav, 'reg',
                       ['reset', 'sig_in'], ['sig_out'], 'mappa_reg.h')
    print(f'k = {info["k"]}, VCPL {info["vcpl"]}, core {len(p.core)}; scritti in {lav}')


if __name__ == '__main__':
    main()
