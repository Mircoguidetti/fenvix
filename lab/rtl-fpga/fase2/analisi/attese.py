"""T6: cosa ferma la FPGA più lenta (analisi, MISURATO sul calendario vero del compilatore).

Compila come `fpga_lenta.py` (compila_fpga, F FPGA, k per FPGA) e, per ogni FPGA, prende il calendario (`calendario`
`Piano.nodi` con i tempi t). Dal nodo che finisce per ultimo (t + la sua durata: L, o L + salti + 1 per un invio)
risale la catena che ha deciso i tempi: per ogni nodo, il
predecessore con t + contributo più grande. Ogni passo è
- `dipendenza`: il nodo parte appena il predecessore lo permette (t = t_pred + contributo, o t_pred + 1 nello stesso
  core quando il contributo è 0);
- `attesa`: parte dopo (core occupato da altri nodi o rete occupata per gli invii); si contano i cicli persi e il tipo
  del nodo.
Stampa per la FPGA più lenta e per la più veloce: VCPL, lunghezza della catena, cicli di dipendenza e di attesa per tipo
di nodo, core toccati, i core più carichi sulla catena, e i primi passi con attesa.

Uso (da fase2/): venv/python analisi/attese.py FILE.fnx [F] [--k K] [--L L] [--senza-catene]
"""
import argparse
import collections
import hashlib
import os
import sys
import time

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [os.path.join(QUI, '..', 'compilatore'), os.path.join(QUI, '..', 'motore'),
                os.path.join(QUI, '..', '..', 'fase1', 'fnxir')]
import calendario  # noqa: E402
import compila_fpga  # noqa: E402
import fnx  # noqa: E402

PIANI = []


def catena(P, L_):
    nodi = P.nodi
    pred = collections.defaultdict(list)
    for z in nodi:
        for s, contributo in z.succ:
            pred[s.n].append((z, contributo))
    per_core = collections.Counter(z.core for z in nodi)
    ultimo = max(nodi, key=lambda z: z.t + (L_ + z.h + 1 if z.tipo in ('invio', 'copia') else L_))
    passi = []
    z = ultimo
    while True:
        ps = pred.get(z.n)
        if not ps:                                   # il primo nodo può partire tardi: anche quello è attesa
            passi.append((z, None, z.t, 'attesa' if z.t > 0 else 'inizio'))
            break

        def pronto(p, c):
            return max(p.t + c, p.t + 1 if p.core == z.core else p.t)
        p, c = max(ps, key=lambda pc: pronto(*pc))
        persi = z.t - pronto(p, c)
        passi.append((z, p, persi, 'attesa' if persi > 0 else 'dipendenza'))
        z = p
    return ultimo, passi, per_core


def riassunto(nome, P, L):
    ultimo, passi, per_core = catena(P, L)
    persi = collections.Counter()
    quanti = collections.Counter()
    for z, _p, d, tipo in passi:
        quanti[(tipo, z.tipo)] += 1
        if tipo == 'attesa':
            persi[z.tipo] += d
    core = collections.Counter(z.core for z, *_ in passi)
    print(f'{nome}: VCPL {P.vcpl}, ultimo nodo {ultimo.tipo} nel core {ultimo.core} al ciclo {ultimo.t}; catena di '
          f'{len(passi)} nodi; cicli persi in attesa {sum(persi.values())} per tipo {dict(persi)}; passi '
          f'{dict(sorted(quanti.items()))}; core toccati {len(core)}, i più presenti '
          f'{[(c, n, per_core[c]) for c, n in core.most_common(5)]} (core, nodi sulla catena, nodi del core)')
    grandi = sorted((x for x in passi if x[3] == 'attesa'), key=lambda x: -x[2])[:8]
    for z, p, d, _t in grandi:
        da = f'predecessore {p.tipo} nel core {p.core} al ciclo {p.t}' if p is not None else 'primo nodo'
        print(f'    attesa {d} cicli: {z.tipo} nel core {z.core} al ciclo {z.t} ({da}'
              f'{", destinazione " + str(z.dest) if z.dest is not None else ""})')


def main():
    a = argparse.ArgumentParser()
    a.add_argument('fnx')
    a.add_argument('F', type=int, nargs='?', default=8)
    a.add_argument('--k', type=int, default=256)
    a.add_argument('--senza-catene', action='store_true')
    a.add_argument('--L', type=int, default=14)
    x = a.parse_args()
    testo = open(x.fnx).read()
    print(f'# {x.fnx} (sha {hashlib.sha256(testo.encode()).hexdigest()[:16]}), F {x.F}, k {x.k} per FPGA, catene '
          f'{"no" if x.senza_catene else "sì"}')
    f = fnx.leggi_testo(testo)
    del testo
    originale = calendario._registri

    def avvolta(P, W):
        r = originale(P, W)
        PIANI.append((P.vcpl, len(PIANI), P))
        P_ = PIANI
        if len(P_) > 2:                       # tiene solo la FPGA più lenta e la più veloce (memoria)
            P_.sort(key=lambda v: v[0])
            del P_[1:-1]
        return r
    calendario._registri = avvolta
    t0 = time.time()
    _d, _p, info = compila_fpga.compila_fpga(f, x.F, k=x.k, L=x.L, catene=not x.senza_catene, sposta=False)
    print(f'VCPL {info["vcpl"]}, per FPGA {info.get("vcpl_fpga", [info["vcpl"]])}; {time.time() - t0:.0f} s')
    PIANI.sort(key=lambda v: v[0])
    riassunto('FPGA più lenta', PIANI[-1][2], x.L)
    riassunto('FPGA più veloce', PIANI[0][2], x.L)


if __name__ == '__main__':
    main()
