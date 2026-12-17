"""Voce C, prototipi: salva gli ingressi di `pianifica` (W, divisione, L, esporta) di alcune FPGA, per rifare il
calendario senza ricompilare (SPOSTA.md §3). Le FPGA sono contate nell'ordine delle chiamate a `pianifica`, che con
k fisso è l'ordine delle FPGA di `compila_fpga`; il VCPL salvato con ogni FPGA permette di controllarlo.

Uso (da fase2/): venv/python analisi/salva_fpga.py FILE.fnx F K USCITA_PREFISSO FPGA [FPGA ...]
"""
import os
import pickle
import sys

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [os.path.join(QUI, '..', 'compilatore'), os.path.join(QUI, '..', 'motore'),
                os.path.join(QUI, '..', '..', 'fase1', 'fnxir')]
import compila  # noqa: E402
import compila_fpga  # noqa: E402
import fnx  # noqa: E402


def main():
    nome, F, k, pref = sys.argv[1], int(sys.argv[2]), int(sys.argv[3]), sys.argv[4]
    voglio = {int(x) for x in sys.argv[5:]}
    originale = compila.pianifica
    conta = [0]

    def avvolta(W, div, L, esporta=None):
        P = originale(W, div, L, esporta)
        i = conta[0]
        conta[0] += 1
        if i in voglio:
            with open(f'{pref}{i}.pkl', 'wb') as fh:
                pickle.dump({'W': W, 'div': div, 'L': L, 'esporta': esporta, 'vcpl': P.vcpl, 'fpga': i}, fh,
                            protocol=pickle.HIGHEST_PROTOCOL)
            print(f'FPGA {i}: VCPL {P.vcpl}, salvata in {pref}{i}.pkl', flush=True)
        return P
    compila.pianifica = avvolta
    f = fnx.leggi_testo(open(nome).read())
    _d, _p, info = compila_fpga.compila_fpga(f, F, k=k, sposta=False)
    print('VCPL', info['vcpl'], 'per FPGA', info.get('vcpl_fpga'))


if __name__ == '__main__':
    main()
