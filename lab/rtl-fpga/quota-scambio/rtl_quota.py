"""Gli scambi del calendario vero sul core v4: caricatore (`carica4`, limite alto dello scambio) e RTL (`rtl4`, Verilator), usati da fuori.

Il programma ha solo gli XSEND e gli XRCV del calendario di Rocket, ai loro cicli e nei loro core, con i lotti veri; il resto delle
istruzioni non tocca lo scambio e diventa NOP. Ogni parola è una parola di stato che non cambia. Le `voci` di un lotto sono
nell'ordine degli XSEND (PROGETTO-core-v4 §2.1).
"""
import collections
import os
import sys

QUI = os.path.dirname(os.path.abspath(__file__))
C4 = os.path.join(QUI, '..', 'core-v4')
sys.path[:0] = [C4, os.path.join(C4, 'modello'), os.path.join(C4, 'banco')]
sys.path.append(os.path.join(QUI, '..', 'fase2', 'compilatore'))        # le divisioni salvate da insieme.py
import carica4  # noqa: E402
import prove4  # noqa: E402

CONF = dict(NX=10, NY=10, L=14, DP=3)       # il toro che `dividi` dà a k 96: 100 posti, 96 core con lavoro
F, L = 8, 14


def programma(sc, t, P, X, Q=4):
    """sc: Scambio; t: tempi delle 8 FPGA; P: periodo; X: cicli di scambio scritti nel file, con cui il caricatore controlla le scadenze (con le fasi 1: le fasi il
    contratto non le sa, e chi controlla i lotti in tempo è l'RTL). Torna (doc, istruzioni)."""
    istr, regs, init = collections.defaultdict(list), {}, collections.defaultdict(list)
    quando, usati = {}, collections.Counter()
    valore = lambda o, s: (s * 7 + o * 131 + 1) & 0xFFFF
    usate = {(o, s) for o, s, _g in sc.lotto}
    for o, g in enumerate(sc.g):
        for n, s in zip(g.xs.tolist(), g.casella.tolist()):
            if (o, s) in usate:
                c = int(g.core[n])
                r = 100 + usati[o, c]
                usati[o, c] += 1
                assert r < 1792, 'troppi XSEND in un core per i registri di prova'
                init[o, c].append([r, valore(o, s)])
                istr[o, c].append((int(t[o][n]), 'XSEND', dict(slot=s, a=r)))
                regs[f'r{o}_{s}'] = dict(w=16, padrone=[[o, c, r]], copie=[])
                quando[o, s] = int(t[o][n]), c
    posti, cassetta, primo = collections.defaultdict(list), collections.defaultdict(list), {}
    for q, g in enumerate(sc.g):
        for n, (o, s) in zip(g.xr.tolist(), g.xr_parola):
            c, ciclo, i = int(g.core[n]), int(t[q][n]), sc.lotto[o, s, q]
            posto = len(cassetta[q, c])
            cassetta[q, c].append([posto, valore(o, s)])
            istr[q, c].append((ciclo, 'XRCV', dict(rd=20 + ciclo % 64, posto=posto)))
            posti[o, s, q].append([c, posto])
            primo[i] = min(primo.get(i, P), ciclo)
    voci = collections.defaultdict(list)
    for (o, s, q), i in sc.lotto.items():
        voci[i].append((quando[o, s], dict(casella=s, stato=[f'r{o}_{s}', 0], posti=posti[o, s, q])))
    lotti = [dict(tipo='stato', da=int(sc.da[i]), a=int(sc.a[i]), scadenza=primo.get(i, P - 1), voci=[v for _q, v in sorted(voci[i], key=lambda x: x[0])])
             for i in range(sc.n)]
    doc, parole = prove4.a_mano(CONF, istr, lotti, X=X, Q=Q, F=F, vcpl=P, registri=regs, cassetta=cassetta)
    for k in doc['core']:
        k['init'] = init[k['fpga'], k['core']]
    return doc, parole


def caricatore(sc, t, P, X=1, Q=4):
    return carica4.Caricatore(*programma(sc, t, P, X, Q), prove4.limiti(CONF))


def rtl(car, trasporto, N=(6, 12)):
    """corse di N[0] e N[1] Vcycle: (cicli veri per Vcycle a regime, scambio più lungo misurato, pause)."""
    import rtl4
    m = rtl4.Macchina(car, 1, DP=CONF['DP'], ritardo=(trasporto, trasporto))
    prima, conti = 0, []
    for n in N:
        m.corsa(n)
        conti.append((m.conti['cicli'] - prima, m.conti['pause']))
        prima = m.conti['cicli']
    return (conti[1][0] - conti[0][0]) / (N[1] - N[0]), m.conti['scambio_max'], conti


class Salvato:
    """lo Scambio salvato da insieme.py, quanto basta a `programma`."""

    def __init__(self, d):
        import types
        self.lotto, self.da, self.a, self.n = d['lotto'], d['da'], d['a'], d['n']
        self.g = [types.SimpleNamespace(**x) for x in d['g']]


def main():
    """python3 rtl_quota.py FILE.pkl TRASPORTO [P]: caricatore e RTL su un risultato di insieme.py."""
    import pickle
    import time
    d = pickle.load(open(sys.argv[1], 'rb'))
    T, P = int(sys.argv[2]), int(sys.argv[3]) if len(sys.argv) > 3 else int(d['m']['P'])
    t0 = time.time()
    sfasate = bool(d['m']['fase'].any())
    car = caricatore(Salvato(d), d['t'], P, 1 if sfasate else d['X'])
    print(f'P {P}, trasporto {T}, X usato nel calendario {d["X"]}; caricatore: scambio al più {car.scambio_massimo(T, CONF["DP"])} '
          f'(senza trasporto {car.scambio_massimo(0, CONF["DP"])}), passi di raccolta {max(map(len, car.raccolta.values()))}, '
          f'di consegna {max(map(len, car.consegna.values()))}, coda degli XSEND {max(car.picco.values())}; {time.time() - t0:.0f} s', flush=True)
    per, scambio, conti = rtl(car, T)
    print(f'RTL: {per:.1f} cicli veri per Vcycle a regime, scambio più lungo {scambio}, corse {conti}; {time.time() - t0:.0f} s')
    if scambio > d['X']:            # non è un errore: conta solo se allunga il periodo, cioè se il lotto lungo non aveva margine
        print(f'uno scambio è durato più dei {d["X"]} cicli del calendario')
    if per != P:
        print(f'NON TORNA: il calendario dice {P} cicli')
        sys.exit(1)


if __name__ == '__main__':
    main()
