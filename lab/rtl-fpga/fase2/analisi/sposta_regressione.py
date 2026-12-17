"""Regressione di `compilatore/sposta.py` sulle FPGA salvate da `salva_fpga.py` (SPOSTA.md §4, prova 3): il codice
vero deve dare lo stesso VCPL del prototipo (f64_3: 2.927, g8_2: 2.083). I pickle non sono nel repo (/tmp/sposta/):
se mancano la prova si salta con un messaggio.

Uso: sposta_regressione.py [FPGA.pkl:VCPL atteso ...]
"""
import os
import pickle
import sys
import time

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [os.path.join(QUI, '..', 'compilatore'), os.path.join(QUI, '..', 'motore'),
                os.path.join(QUI, '..', '..', 'fase1', 'fnxir')]
import compila  # noqa: E402
import isa as ISA  # noqa: E402

ATTESI = ['/tmp/sposta/g8_2.pkl:2083', '/tmp/sposta/f64_3.pkl:2927']


def main():
    tab = ISA.leggi_tabella()
    fatte = 0
    for voce in sys.argv[1:] or ATTESI:
        nome, atteso = voce.rsplit(':', 1)
        if not os.path.exists(nome):
            print(f'{nome}: manca, prova saltata')
            continue
        if os.stat(nome).st_uid != os.getuid():          # /tmp è di tutti: si legge solo un pickle nostro
            raise SystemExit(f'{nome}: non è di questo utente, non lo leggo')
        d = pickle.load(open(nome, 'rb'))
        fatte += 1
        t0 = time.time()
        core0 = dict(d['div'].core)
        doc, _prog, info = compila.compila_spostando(d['W'], d['div'], d['L'], tab, d['esporta'])
        s = info['sposta']
        assert d['div'].core == core0, 'la divisione di partenza è cambiata'
        print(f'{nome}: VCPL {s["vcpl_prima"]} -> {s["vcpl_dopo"]} (atteso {atteso}), passi tenuti {s["passi_tenuti"]}, '
              f'buttati {s["passi_buttati"]}, sottoalberi {s["sottoalberi"]}, istruzioni {s["istruzioni"]}, '
              f'fine: {s["fine"]}, {time.time() - t0:.0f} s; programma più lungo {max(info["istruzioni"].values())}, '
              f'registri max {max(info["registri"].values())}', flush=True)
        assert doc['vcpl'] == s['vcpl_dopo'] == int(atteso), (doc['vcpl'], s['vcpl_dopo'], atteso)
    if not fatte:
        raise SystemExit('regressione: saltata, nessun pickle (non è un via libera)')
    print(f'regressione: ok ({fatte} FPGA)')


if __name__ == '__main__':
    main()
