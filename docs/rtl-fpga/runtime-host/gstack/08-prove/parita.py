"""un controllore scritto da capo dal contratto (ISA §8, ISA v2 §1 e §8, regole di larghezza FNX-IR, §5 del progetto) contro la libreria, su documenti rotti a caso"""
import sys, random, tempfile, os, ctypes as C, collections
sys.path.insert(0, '/tmp/giroC1-gstack/miei')
import fuzz_doc as F, lib, finta
from fuzz_doc import L
class No(Exception): pass
def si(x, che=''):
    if not x: raise No(che)
def I(x, a, b): si(type(x) is int and a <= x <= b, f'intero {x!r}'); return x
def ogg(d, k): si(isinstance(d, dict) and k in d, k); return d[k]
def D(x): si(isinstance(x, dict), 'oggetto'); return x
def Li(x): si(isinstance(x, list), 'lista'); return x
P16 = lambda w: (w + 15) // 16
MW = 1 << 24
DUE = 'and or xor add sub mul divu divs modu mods'.split(); SP = ['shl', 'shru', 'shrs']; CU = 'eq ne ult ule ugt uge'.split(); CS = 'slt sle sgt sge'.split()
def controlla(d, nistr):
    si(isinstance(d, dict)); I(ogg(d, 'isa'), 4, 4); v = I(ogg(d, 'voli'), 1, 2)
    if v == 2: return 3
    nf, nx, ny, R, W = I(ogg(d, 'F'), 1, 8), I(ogg(d, 'NX'), 1, 2048), I(ogg(d, 'NY'), 1, 2048), I(ogg(d, 'R'), 1, 2048), I(ogg(d, 'W'), 1, 32768)
    si(nx * ny <= 2048); core, tot = set(), 0
    for k in Li(ogg(d, 'core')):
        q = I(ogg(k, 'fpga'), 0, nf - 1), I(ogg(k, 'core'), 0, nx * ny - 1); si(q not in core); core.add(q)
        si(I(ogg(k, 'inizio'), 0, 2**32 - 1) == tot); tot += I(ogg(k, 'lunghezza'), 0, 2**32 - 1)
    si(tot == nistr)
    def posto(p): Li(p); si(len(p) == 3); q = I(p[0], 0, nf - 1), I(p[1], 0, nx * ny - 1), I(p[2], 0, R - 1); si(q[:2] in core); return q
    def posti(x, w): Li(x); si(len(x) == P16(w)); return [posto(p) for p in x]
    stato, reg = set(), {}
    for n, x in D(ogg(d, 'registri')).items():
        w = I(ogg(x, 'w'), 1, MW); pad = posti(ogg(x, 'padrone'), w)
        for p in pad: si(p not in stato, 'posto in comune'); stato.add(p)
        for c in Li(ogg(x, 'copie')):
            for p, q in zip(posti(c, w), pad):
                if p != q: si(p not in stato, 'posto in comune'); stato.add(p)
        reg[n] = w
    pac, occ = {}, collections.defaultdict(list)
    for n, x in D(d.get('pacchi', {})).items():
        r = ogg(x, 'registro'); si(isinstance(r, str) and r in reg); b = I(ogg(x, 'bit'), 0, reg[r] - 1); w = I(ogg(x, 'w'), 1, reg[r] - b)
        for a, z in occ[r]: si(b + w <= a or a + z <= b)
        occ[r].append((b, w)); si(n not in reg); pac[n] = r, w
    for n, x in D(ogg(d, 'uscite')).items():
        for p in posti(ogg(x, 'parole'), I(ogg(x, 'w'), 1, MW)): si(p not in stato)
    mem, occ = {}, collections.defaultdict(list)
    for n, x in D(ogg(d, 'memorie')).items():
        q = I(ogg(x, 'fpga'), 0, nf - 1), I(ogg(x, 'core'), 0, nx * ny - 1); si(q in core)
        w, b, pv, v = I(ogg(x, 'w'), 1, 16 * W), I(ogg(x, 'base'), 0, W - 1), I(ogg(x, 'parole_per_voce'), 1, W), I(ogg(x, 'profondita'), 1, W)
        si(pv == P16(w) and b + pv * v <= W)
        for a, z in occ[q]: si(b + pv * v <= a or z <= b)
        occ[q].append((b, b + pv * v)); si(n not in reg and n not in pac); mem[n] = w
    for n, x in D(ogg(d, 'ingressi')).items(): I(ogg(x, 'w'), 1, MW)
    c = Li(d.get('condizioni', [])); si(len(c) <= 16 and all(isinstance(x, str) for x in c) and len(set(c)) == len(c))
    der = Li(d.get('derivati', [])); dopo = [ogg(x, 'registro') for x in der]
    si(all(isinstance(x, str) and x in reg for x in dopo) and len(set(dopo)) == len(dopo)); dopo = set(dopo)
    for x in der:
        m = ogg(x, 'memoria'); si(isinstance(m, str) and m in mem and mem[m] == reg[x['registro']]); nodi = []
        def arg(a):
            """(larghezza, None) oppure (None, costante)"""
            Li(a); si(len(a) == 2 and isinstance(a[0], str))
            if a[0] == 'k': si(type(a[1]) is int and a[1] >= 0); return None, a[1]
            if a[0] == 'n': return nodi[I(a[1], 0, len(nodi) - 1)], None
            si(a[0] == 'r' and isinstance(a[1], str)); n = a[1]; si(n in reg or n in pac); r = pac[n][0] if n in pac else n; si(r not in dopo)
            return (pac[n][1] if n in pac else reg[n]), None
        def vuole(a, w): si(a[0] == w if a[0] else a[1] >> w == 0, 'larghezza')
        for z in Li(ogg(x, 'nodi')):
            Li(z); si(len(z) == 4); op, w, a, i = z; si(isinstance(op, str)); I(w, 1, MW); Li(a); Li(i)
            quanti = 2 if op in DUE + SP + CU + CS else {'mux': 3, 'extract': 1, 'repl': 1, 'const': 0, 'concat': len(a) or -1}.get(op, -1)
            si(len(a) == quanti and len(i) == (op in ('const', 'extract')))
            if op == 'const': si(type(i[0]) is int and i[0] >= 0 and i[0] >> w == 0)
            if op == 'extract': I(i[0], 0, 2**32 - 1)
            a = [arg(y) for y in a]
            if op in DUE: [vuole(y, w) for y in a]
            elif op in SP: vuole(a[0], w)
            elif op in CU + CS:
                si(w == 1); l = a[0][0] or a[1][0]; si(l or op in CU)
                if l: [vuole(y, l) for y in a]
            elif op == 'mux': vuole(a[0], 1); vuole(a[1], w); vuole(a[2], w)
            elif op == 'extract': si(a[0][0] is None or i[0] + w <= a[0][0])
            elif op == 'concat': si(all(y[0] for y in a) and sum(y[0] for y in a) == w)
            elif op == 'repl': si(a[0][0] and w % a[0][0] == 0)
            nodi.append(w)
        arg(ogg(x, 'indirizzo')); dopo.discard(x['registro'])
    return 0
if __name__ == '__main__':
    a, b = int(sys.argv[1]), int(sys.argv[2]); conta = collections.Counter()
    with tempfile.TemporaryDirectory() as t:
        nome = t + '/p'
        for s in range(a, b):
            r = random.Random(s)
            if s % 25 == 0 or s == a: c = finta.Chip(random.Random(s // 25 + 7), s // 25 % 2 == 1)
            d = F.rompi(r, c.doc); finta.scrivi_file(nome, d, c.istruzioni); f = F.Finta2(r); h = C.c_void_p()
            e = L.fnxrt_apri(C.byref(h), nome.encode(), C.byref(f.strada)); testo = L.fnxrt_errore(h).decode(); L.fnxrt_chiudi(h)
            try: m, che = controlla(d, len(c.istruzioni)), ''
            except No as x: m, che = 2, str(x)
            conta[m, e] += 1
            if m != e and conta['detti'] < 5: conta['detti'] += 1; print('DIVERSO', s, 'mio', m, che, 'libreria', e, testo)
    print(dict(conta))
