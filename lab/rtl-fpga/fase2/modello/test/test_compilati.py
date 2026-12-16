"""Programmi compilati nei due modelli (MODELLO-CPP.md §3 punto 4): i 1.500 circuiti a caso e le prove dirette di
`compilatore/test/test_compila.py`, e i casi della fase 1 (`test_compila_fase1.py`, con `--fase1`), eseguiti in
modello_rif e nel modello C++ con lo stesso stato a ogni Vcycle (oltre che uguali all'interprete). Con `--fpga`
anche le prove del compilatore per F FPGA (`test_compila_fpga.py`, FRA-FPGA.md prova 2).

Uso: /home/claude/strumenti/venv/bin/python test/test_compilati.py [--fase1] [--fpga]   (dalla cartella modello/; KaHyPar
nel venv; con --fase1 anche CIRCT e Verilator nel PATH, come test_casi_fase1.py).
"""
import os
import sys

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(QUI, '..', '..', 'compilatore', 'test'))
import test_compila as TC  # noqa: E402


def main():
    fase1, fpga = '--fase1' in sys.argv, '--fpga' in sys.argv
    TC.DOPPIO = True
    n = 0
    for nome, f in list(vars(TC).items()):
        if nome.startswith('prova_'):
            f()
            n += 1
    print(f'test_compilati: {n} prove di test_compila con il modello C++ accanto, stato uguale a ogni Vcycle')
    if fase1:
        import test_compila_fase1 as TF
        sys.argv = [sys.argv[0], '--cicli', '100']          # il valore di serie di test_compila_fase1
        TF.main()
        print('test_compilati: casi della fase 1 (100 cicli) con il modello C++ accanto, stato uguale a ogni Vcycle')
    if fpga:
        import test_compila_fpga as TP
        TP.DOPPIO = True
        TP.main(['300'] + (['--fase1'] if fase1 else []))
        print('test_compilati: prove del compilatore per F FPGA con il modello C++ accanto, stato uguale a ogni Vcycle')


if __name__ == '__main__':
    main()
