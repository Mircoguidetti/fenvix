"""Luce giro 5, piano A (codice dei tile scritto una volta): divisione del chip in tile uguali e parte fuori.

Legge il FNX-IR e la mappa delle istanze (converti_gemmini.py --mappa-istanze, file X.ist.json), e per ogni tile fa la
lista ordinata (ordine del file) di nodi, registri e memorie. La copia k di un tile corrisponde alla copia k del tile 0
(stessa posizione nella lista). `controlla` verifica che le copie siano davvero uguali: stessa operazione, larghezza,
interi, e argomenti che puntano alla stessa posizione dentro il tile (o fuori dal tile); registri con stessa larghezza,
valore iniziale e `next` corrispondente; memorie con stessa forma e scritture corrispondenti.
Uso da riga di comando: python3 -I tile_comuni.py CHIP.fnx CHIP.ist.json [ESPRESSIONE]
"""
import collections
import json
import os
import re
import sys

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(QUI, '..', '..', 'fase1', 'fnxir'))
import fnx as FNX  # noqa: E402

ESPRESSIONE = r'ldut/tile_prci_domain(_\d+)?/'


class Divisione:
    """tile[t] = dict(nodi=[...], regs=[...], mems=[...]) in ordine del file; dove[id] = (t, tipo, k) per i valori dei
    tile (tipo 'n' nodo, 'r' registro), mem_dove[mid] = (t, k); tutto il resto è fuori."""

    def __init__(self, f, ist, espressione=ESPRESSIONE):
        rx = re.compile(espressione)

        def copia(percorso):
            x = rx.search('/' + (percorso or '') + '/')
            return None if not x else int(x.group(1)[1:]) if x.group(1) else 0

        nodi_ist, reg_ist, mem_ist = ist['nodi'], ist['registri'], ist['memorie']
        per = collections.defaultdict(lambda: {'nodi': [], 'regs': [], 'mems': []})
        self.dove, self.mem_dove = {}, {}
        for i in f.regs:
            t = copia(reg_ist.get(f.regs[i]['nome']))
            if t is not None:
                self.dove[i] = (t, 'r', len(per[t]['regs']))
                per[t]['regs'].append(i)
        for i in f.nodi:
            t = copia(nodi_ist.get(str(i)))
            if t is not None:
                self.dove[i] = (t, 'n', len(per[t]['nodi']))
                per[t]['nodi'].append(i)
        for mid, md in f.mems.items():
            t = copia(mem_ist.get(md['nome']))
            if t is not None:
                self.mem_dove[mid] = (t, len(per[t]['mems']))
                per[t]['mems'].append(mid)
        self.nt = len(per)
        if self.nt < 1:
            raise SystemExit(f'nessun tile trovato con l\'espressione {espressione!r}')
        if sorted(per) != list(range(self.nt)):
            raise SystemExit(f'tile non numerati da 0: {sorted(per)}')
        self.tile = [per[t] for t in range(self.nt)]
        self.f = f

    def rel(self, x, t):
        """posizione di un valore rispetto al tile t: ('n'|'r', k) se è del tile t, ('fuori', x) se non è di un tile,
        ('altro', s) se è di un altro tile s"""
        d = self.dove.get(x)
        if d is None:
            return ('fuori', x)
        if d[0] != t:
            return ('altro', d[0])
        return (d[1], d[2])

    def controlla(self):
        """differenze fra il tile 0 e gli altri (lista vuota = tutti uguali), e quanti argomenti vengono da fuori"""
        f, diff = self.f, []
        t0 = self.tile[0]
        for t in range(1, self.nt):
            tt = self.tile[t]
            for chiave in ('nodi', 'regs', 'mems'):
                if len(tt[chiave]) != len(t0[chiave]):
                    diff.append((t, chiave, 'quanti', len(tt[chiave]), len(t0[chiave])))
            if diff:
                return diff

        def firma_arg(x, t):
            r = self.rel(x, t)
            if r[0] == 'fuori':
                n = f.nodi.get(x)
                if n is not None and n[0] == 'const':       # costante fuori: conta il valore
                    return ('const', n[1], tuple(n[3]))
                return ('fuori', f.larghezze[x])
            return r

        def firma_mem(x, t):
            d = self.mem_dove.get(x)
            return ('mem', 'fuori', x) if d is None else ('mem', 'altro tile', d[0]) if d[0] != t else ('mem', d[1])

        def firma(n, t):
            return (n[0], n[1], tuple(firma_mem(x, t) if n[0] == 'memr' and j == 0 else firma_arg(x, t)
                                      for j, x in enumerate(n[2])), tuple(n[3]))

        for k in range(len(t0['nodi'])):
            fa = firma(f.nodi[t0['nodi'][k]], 0)
            if any(x[0] == 'mem' and x[1] in ('fuori', 'altro tile') for x in fa[2]):
                diff.append((0, 'memr fuori dal tile', k, fa))
            for t in range(1, self.nt):
                fb = firma(f.nodi[self.tile[t]['nodi'][k]], t)
                if fa != fb:
                    diff.append((t, 'nodo', k, fa, fb))   # nessun tetto: si controllano sempre tutti i nodi, registri e memorie
        for k in range(len(t0['regs'])):
            a = f.regs[t0['regs'][k]]
            for t in range(1, self.nt):
                b = f.regs[self.tile[t]['regs'][k]]
                if (a['larghezza'], a['init'], firma_arg(a['next'], 0)) != (b['larghezza'], b['init'], firma_arg(b['next'], t)):
                    diff.append((t, 'reg', k, a['nome'], b['nome']))
        for k in range(len(t0['mems'])):
            a = f.mems[t0['mems'][k]]
            for t in range(1, self.nt):
                b = f.mems[self.tile[t]['mems'][k]]
                sa = [tuple(firma_arg(x, 0) for x in s) for s in a['scritture']]
                sb = [tuple(firma_arg(x, t) for x in s) for s in b['scritture']]
                if (a['larghezza'], a['profondita'], sa) != (b['larghezza'], b['profondita'], sb):
                    diff.append((t, 'mem', k, a['nome'], b['nome']))
        return diff

    def archi(self):
        """archi fra tile e fuori, e fra tile diversi: combinatori (argomenti dei nodi, costanti escluse), letture di
        memoria (memr), valori futuri dei registri (next) e operandi delle scritture di memoria (memw)"""
        f, c = self.f, collections.Counter()

        def conta(tipo, ti, x):
            tx = self.dove.get(x, (None,))[0]
            if ti is None and tx is not None:
                c[tipo + ' tile->fuori'] += 1
            elif ti is not None and tx is None:
                c[tipo + ' fuori->tile'] += 1
            elif ti is not None and tx != ti:
                c[tipo + ' tile->altro tile'] += 1
        for i, n in f.nodi.items():
            if n[0] == 'memr':
                tm = self.mem_dove.get(n[2][0], (None,))[0]
                ti = self.dove.get(i, (None,))[0]
                if tm != ti:
                    c['memr di un\'altra parte'] += 1
        for i, r in f.regs.items():
            conta('next', self.dove.get(i, (None,))[0], r['next'])
        for mid, md in f.mems.items():
            tm = self.mem_dove.get(mid, (None,))[0]
            for s in md['scritture']:
                for x in s:
                    conta('memw', tm, x)
        for _n, v in f.uscite:
            conta('uscita', None, v)
        for i, n in f.nodi.items():
            ti = self.dove.get(i, (None,))[0]
            for j, x in enumerate(n[2]):
                if n[0] == 'memr' and j == 0:
                    continue
                tx = self.dove.get(x, (None,))[0]
                if x in f.nodi and f.nodi[x][0] == 'const':
                    continue
                if ti is None and tx is not None:
                    c['tile->fuori'] += 1
                elif ti is not None and tx is None:
                    c['fuori->tile'] += 1
                elif ti is not None and tx != ti:
                    c['tile->altro tile'] += 1
        return c


def main():
    f = FNX.leggi_testo(open(sys.argv[1]).read())
    ist = json.load(open(sys.argv[2]))
    d = Divisione(f, ist, sys.argv[3] if len(sys.argv) > 3 else ESPRESSIONE)
    t0 = d.tile[0]
    fuori_n = len(f.nodi) - sum(len(x['nodi']) for x in d.tile)
    print(f'tile {d.nt}; per tile: nodi {len(t0["nodi"])}, registri {len(t0["regs"])}, memorie {len(t0["mems"])}; '
          f'fuori: nodi {fuori_n}, registri {len(f.regs) - sum(len(x["regs"]) for x in d.tile)}, '
          f'memorie {len(f.mems) - sum(len(x["mems"]) for x in d.tile)}')
    diff = d.controlla()
    print(f'differenze fra il tile 0 e gli altri (per posizione nell\'ordine del file): {len(diff)}')
    for x in diff[:10]:
        print('  ', x)
    print('archi combinatori:', dict(d.archi()))


if __name__ == '__main__':
    main()
