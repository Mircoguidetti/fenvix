"""P7 (PIANO §4): il Rocket a 64 core come nella compilazione a0 di A2: contatori impacchettati, divisione fra le FPGA fatta sul chip prima di
impacchettare (`../fase3a/a2/misura.py`, usato da fuori). Tutto lo stato resta (il chip ha la sola uscita costante `vivo`).

Uso: python misura_c64.py ROCKET.fnx DIVISIONE.pkl USCITA [--memorie-ogni 4] [--semi 1 2 3] [--passi 2] [--sposta] [--processi 2]
Scrive anche USCITA.fnx, il chip impacchettato, che è quello da eseguire (`esegui.py`).
"""
import argparse
import os
import sys

import percorsi
sys.path.insert(0, os.path.join(percorsi.LAB, 'fase3a', 'a2'))          # `misura` c'è anche in un'altra cartella
import dividi_fpga as DF
import fnx
import impacchetta as IP
import misura as MS
import compila4 as C
import processi as PR


def main():
    a = argparse.ArgumentParser()
    a.add_argument('fnx')
    a.add_argument('divisione')
    a.add_argument('uscita')
    a.add_argument('--toro', default='12x8')
    a.add_argument('--memorie-ogni', type=int, default=4)
    a.add_argument('--semi', type=int, nargs='+', default=[1, 2, 3])
    a.add_argument('--passi', type=int, default=2)
    a.add_argument('--sposta', action='store_true')
    a.add_argument('--processi', type=int, default=2)
    x = a.parse_args()
    detto = lambda *b: print(*b, flush=True)
    with open(x.fnx, encoding='utf-8') as h:
        f0 = fnx.leggi_testo(h.read())
    oggi = MS.divisione_oggi(f0, x.divisione, MS.impronta_file(x.fnx))
    f, mappa = IP.impacchetta(f0)
    del f0
    f = fnx.leggi_testo(f.testo())
    with open(x.uscita + '.fnx', 'w', encoding='utf-8') as h:
        h.write(f.testo())
    pacchi = MS.padroni_pacchi(mappa, oggi['fpga_nome'])
    detto(f'divisione di oggi: km1 {oggi["km1"]}; contatori impacchettati {len(mappa)} in {len(pacchi)} registri')
    NX, NY = (int(v) for v in x.toro.split('x'))
    o = C.Opzioni(NX, NY, x.memorie_ogni, x.semi, (x.passi,), sposta=x.sposta)
    try:
        C.compila_su_disco(None, x.uscita, 8, o, True, (), lambda g: DF.dividi_fpga(g, 8, fissa=MS.fissa_per(g, oggi, {}, pacchi)),
                           x.processi, detto, f)
    except (C.ErroreCompila4, PR.ErroreProcesso) as e:
        sys.exit(f'NON COMPILATO: {e}')


if __name__ == '__main__':
    main()
