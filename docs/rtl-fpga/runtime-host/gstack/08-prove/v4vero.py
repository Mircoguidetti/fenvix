"""La libreria sopra il MODELLO DI RIFERIMENTO dell'ISA v4 (isa-v4/modello_v4.py, V = 1): istruzioni vere, cassette, zone doppie, lotti,
credito, copie. Non usa la macchina finta. Riferimento: l'interprete del circuito di prima di anticipa (genera_v4.Interprete)."""
import sys, os, random, tempfile, struct, hashlib, json, copy, collections, ctypes as C, traceback
sys.path.insert(0, '/home/claude/fenvix/lab/rtl-fpga/isa-v4'); sys.path.insert(0, '/tmp/giroC1-gstack/rtl/runtime-host/prove')
import lib, genera_v4 as G, modello_v4 as MV
L = lib.L; M16 = 0xffff

def traduci(nodi, ind, tab):
    """cono in operazioni ISA (con il riporto) -> cono in operazioni FNX-IR. Di ogni nodo tiene valore e riporto (1 bit)"""
    fuori, dove = [], []
    def n(op, w, a, i=()): fuori.append([op, w, list(a), list(i)]); return ['n', len(fuori) - 1]
    cost = lambda w, v: n('const', w, [], [v])
    def arg(a): return (dove[a[1]] if a[0] == 'n' else ([a[0], a[1]], None))
    vero = lambda a: cost(16, a[1]) if a[0] == 'k' else a            # dove una costante non puo' stare come ["k"]
    c1 = lambda c: c if c else cost(1, 0)
    def su17(a): return n('concat', 17, [cost(1, 0), vero(a)])
    def su16(b): return n('concat', 16, [cost(15, 0), b])
    for op, v, args in nodi:
        x = [arg(y) for y in args]; a = [y[0] for y in x] + [['k', 0]] * 4; r = None
        if op in ('ADD', 'ADDC', 'SUB', 'SUBB'):
            f = 'add' if op[0] == 'A' else 'sub'; s = n(f, 17, [su17(a[0]), su17(a[1])])
            if op in ('ADDC', 'SUBB'): s = n(f, 17, [s, n('concat', 17, [cost(16, 0), c1(x[2][1])])])
            y, r = n('extract', 16, [s], [0]), n('extract', 1, [s], [16])
        elif op == 'GETC': y = su16(c1(x[0][1]))
        elif op == 'MUL': y = n('mul', 16, a[:2])
        elif op == 'MULH': y = n('extract', 16, [n('mul', 32, [n('concat', 32, [cost(16, 0), vero(a[0])]), n('concat', 32, [cost(16, 0), vero(a[1])])])], [16])
        elif op in ('AND', 'OR', 'XOR'): y = n(op.lower(), 16, a[:2])
        elif op in ('SHL', 'SHR', 'SRA'): y = n({'SHL': 'shl', 'SHR': 'shru', 'SRA': 'shrs'}[op], 16, [a[0], ['k', v['k']]])
        elif op == 'FSHR': y = n('extract', 16, [n('shru', 32, [n('concat', 32, [vero(a[1]), vero(a[0])]), ['k', v['k']]])], [0])
        elif op == 'SLICE': y = n('extract', v['w'], [a[0]], [v['lo']]); y = y if v['w'] == 16 else n('concat', 16, [cost(16 - v['w'], 0), y])
        elif op in ('SEQ', 'SLTU'): y = su16(n('eq' if op == 'SEQ' else 'ult', 1, a[:2]))
        elif op == 'SLTS': y = su16(n('slt', 1, [vero(a[0]), a[1]]))
        elif op == 'MUX': y = n('mux', 16, [n('extract', 1, [a[2]], [0]), a[0], a[1]])
        elif op == 'LUT':
            t = tab[v['f']]; y = cost(16, 0)
            for q in range(16):
                if t >> q & 1:
                    z = cost(16, M16)
                    for b in range(4): z = n('and', 16, [z, a[b] if q >> b & 1 else n('xor', 16, [a[b], ['k', M16]])])
                    y = n('or', 16, [y, z])
        elif op == 'LLD': raise KeyError('lettura non anticipata in un cono')
        elif op == 'SET': y = cost(16, v['v'])
        else: raise KeyError(op)
        dove.append((y, r))
    return fuori, arg(ind)[0]

class Mac(MV.Macchina):
    def uscite_buone(self, k): return super().uscite_buone(k) and (not self.p.ferma or k in self.parole)     # fnx_strada.h: uscite(k) vuole anche la parola di k
class Strada:
    def __init__(self, p, mac):
        self.p, self.m, self.errori, self.nuova = p, None, [], mac
        self.nomi = list(p.registri); s = self.strada = lib.Strada(x=None)
        self.parole_ing = [(n, x['w']) for n, x in p.ingressi.items()]
        for n in ('programma', 'carica', 'leggi', 'scrivi', 'scrivi_ciclo', 'ingressi_fermi', 'corsa', 'posto', 'fuori'): setattr(s, n, lib.FUNZIONI[n](self.sicura(n)))
    def sicura(self, n):
        fa = getattr(self, '_' + n)
        def f(_x, *a):
            try: return fa(*a) or 0
            except BaseException: self.errori.append(traceback.format_exc()); return 5
        return f
    def _programma(self, *a): pass
    def _carica(self, e): self.m = self.nuova()
    def _posto(self, f, c, r, k): return self.p.fisico(f, c, r, k)
    def _fuori(self, reg, q, k, out, quanti):
        x = [(f, c << 20 | 2 << 18 | 2 * po + (k & 1)) for i, f, c, po in self.p.cassette[self.nomi[reg]] if i == q]
        for i, z in enumerate(x[:quanti]): out[i].fpga, out[i].indirizzo = z
        return len(x)
    def _leggi(self, f, a, d, n, e):
        self.m.j; g = self.m.fpga[f]
        for i in range(n):
            c, s, r = a + i >> 20, a + i >> 18 & 3, a + i & 0x3ffff
            d[i] = g.V[c][r] | g.C[c][r] << 16 if s == 0 else g.M[c][r] if s == 1 else g.K[c][r >> 1][r & 1]
    def _scrivi(self, f, a, d, n, e):
        self.m.j; g = self.m.fpga[f]
        for i in range(n):
            c, s, r = a + i >> 20, a + i >> 18 & 3, a + i & 0x3ffff
            if s == 0: g.V[c][r], g.C[c][r] = d[i] & M16, d[i] >> 16
            elif s == 1: g.M[c][r] = d[i]
            else: g.K[c][r >> 1][r & 1] = d[i]
    def _scrivi_ciclo(self, j, e):
        for g in self.m.fpga: g.j = j
        self.m._numero_di_corsa(); self.m.pronti = self.m.senza_ingressi
    def val(self, v):
        o, p = {}, 0
        for n, w in self.parole_ing: o[n] = lib.da_parole(v, lib.parole(w), p); p += lib.parole(w)
        return o
    def _ingressi_fermi(self, v, e): self.m.scrivi_ingressi_fermi(self.val(v))
    def _corsa(self, corsa, fatti, e):
        c, m, p = corsa.contents, self.m, self.p; assert c.j0 == m.j
        ni, date = sum(lib.parole(w) for _n, w in self.parole_ing), [c.j0]
        def gruppo(k):
            b = (lib.u32 * (ni + 1))(); assert not c.gruppo(c.n, k, b); return self.val(b)
        def dai(k, u):
            v, z = 0, 0
            for n, x in p.uscite.items():
                for q in range(MV.parole_di(x['w'])): v |= u[n, q] << 32 * z + 16 * q
                z += lib.parole(x['w'])
            assert k == date[0]; date[0] += 1
            assert not c.uscite(c.n, k, lib.in_parole(v, z), m.parole.get(k, 0))
        def reatt(k, u):
            if u is not None: dai(k - 1, u)
            return gruppo(k)
        u = m.corsa(c.N, None if c.fermi or c.reattivo else gruppo, c.maschera, reatt if c.reattivo else None)
        for k in range(date[0], m.j): dai(k, u.get(k, {}))
        fatti[0] = m.j - c.j0; usc = [(f, q, g_, p.fisico(f, q, g_, m.j - 1)) for x in p.uscite.values() for f, q, g_ in x['parole']]; tieni = [(f, q, z, m.fpga[f].V[q][z]) for f, q, _r, z in usc]; self.m.avvelena()
        for f, q, z, v in tieni: m.fpga[f].V[q][z] = v      # avvelena rovina anche le uscite, che non servono a ripartire
        m.pronti = c.fermi or m.senza_ingressi
        if c.fermi: m.scrivi_ingressi_fermi(self.fermi_ora)
    fermi_ora = None

def prova(seme, t, conta):
    cir = G.Circuito(seme); r = random.Random(seme * 7 + 1); fatto = G.anticipa(cir) if r.random() < .8 else cir
    try: doc, ist = G.compila(fatto, seme, 1)
    except G.NonSta: conta['non entra'] += 1; return
    p = MV.Programma(doc, ist); d2 = json.loads(json.dumps(doc)); der = {x['registro'] for x in doc['derivati']}
    for x, y in zip(d2['derivati'], doc['derivati']): x['nodi'], x['indirizzo'] = traduci(y['nodi'], y['indirizzo'], cir.tab); del x['tabella']
    d2['pacchi'] = {f'pezzo{i}': dict(registro=f'r{i}', bit=b, w=r.randint(1, 16 - b)) for i in range(cir.nreg) if r.random() < .4 for b in [r.randrange(16)]}
    if d2['pacchi']:                                           # un cono puo' leggere anche un pezzo: qui solo depositi e letture
        conta['con pezzi'] += 1
    par = []
    for x in d2['core']: q = ist.get((x['fpga'], x['core']), []); x['inizio'], x['lunghezza'] = len(par), len(q); par += q
    b = struct.pack(f'<{len(par)}Q', *par); d2['bin_sha256'] = hashlib.sha256(b).hexdigest(); nome = t + '/p'
    open(nome + '.fnxp.bin', 'wb').write(b); json.dump(d2, open(nome + '.fnxp.json', 'w'))
    dur = r.choice([1, 5, 60])
    s = Strada(p, lambda: Mac(p, r.random(), (1, dur), r.choice([0, 0, .1]), r.choice(['lotto', 'coppia', 'mittente']), r.choice([0, 3])))
    rt = lib.Rt(nome, s.strada); rt.carica(); it = G.Interprete(cir); j, ult = 0, None; conta['programmi'] += 1; conta['derivati'] += bool(der); conta['fpga>1'] += p.F > 1
    gen = random.Random(seme); dati, pross, cons, foto = {}, 0, [], []
    def ingr(_x, k, v):
        nonlocal pross
        assert k == pross; pross += 1; dati[k] = [gen.getrandbits(16) for _ in range(cir.ninp)]
        for i, z in enumerate(dati[k]): v[i] = z
        return 0
    def usc(_x, k, v): cons.append((k, [v[i] for i in range(len(cir.usc))])); return 0
    FI, FU = lib.F_GRUPPO(ingr), lib.F_BUSCITE(usc)
    fermi = None
    def ricalcola():                                            # R di prima di anticipa: niente da fare; i derivati si guardano sotto
        pass
    for passo in range(14):
        a = r.choice(['corri'] * 5 + ['dep', 'dep', 'foto', 'rip', 'carica'] if passo else ['corri'])
        if a == 'corri':
            modo = r.choice([0, 1, 1, 2] if p.reattivo else [0, 1, 1]); n = r.choice([1, 2, 3, 7, 12]); mk = r.choice([0, 1]); rt.imposta(r.choice([1, 2, 5, 65536]))
            if modo == 0:
                if rt.in_coda(): rt.scarta(); 
                fermi = [r.getrandbits(16) for _ in range(cir.ninp)]; s.fermi_ora = {f'i{i}': v for i, v in enumerate(fermi)}
                for i, v in enumerate(fermi): rt.ingresso(f'i{i}', v)
            bb = lib.Banco(x=None, reattivo=modo == 2); bb.uscite = FU
            if modo: bb.ingressi = FI
            cons.clear(); e = rt.corri(n, mk, bb); assert not s.errori, s.errori[0]; assert e[0] == 0, L.fnxrt_errore(rt.r)
            fatti, att, ferma = 0, [], 0
            while fatti < n:
                out, ferma = it.ciclo(fermi if modo == 0 else dati[j]); att.append((j, out)); ult = out; j += 1; fatti += 1
                if ferma & mk: break
            assert e == (0, fatti, int(ferma & mk != 0), ferma), (e, fatti, ferma); assert cons == att, (cons, att); conta['corse', modo] += 1; conta['fermate'] += bool(ferma & mk)
            if modo == 0: pross = j
            else: assert rt.in_coda() == pross - j
        elif a == 'dep':
            cose = []
            for _ in range(r.randint(1, 5)):
                q = r.random()
                if q < .4 or not cir.nmem and q < .7: i = r.randrange(cir.nreg); v = r.getrandbits(16); cose.append((f'r{i}', 0, [v])); it.R[i] = v
                elif q < .7: m_, i = r.randrange(cir.nmem), r.randrange(8); v = [r.getrandbits(16) for _ in range(r.randint(1, 8 - i))]; cose.append((f'm{m_}', i, v)); it.M[m_][i:i + len(v)] = v
                elif d2['pacchi']:
                    z = r.choice(list(d2['pacchi'])); x = d2['pacchi'][z]; v = r.getrandbits(x['w']); i = int(x['registro'][1:]); cose.append((z, 0, [v])); it.R[i] = it.R[i] & ~((1 << x['w']) - 1 << x['bit']) | v << x['bit']
            rt.deposita(cose); conta['depositi'] += 1
        elif a == 'foto': foto.append((rt.fotografa(), j, ult, list(it.R), copy.deepcopy(it.M), gen.getstate(), pross, dict(dati)))
        elif a == 'rip' and foto:
            f, j, ult, R, M, g, pross, da = r.choice(foto); rt.ripristina(f); it.R, it.M, fermi = list(R), copy.deepcopy(M), None; gen.setstate(g); dati.clear(); dati.update(da); conta['ripristini'] += 1
        elif a == 'carica': rt.carica(); it, j, ult, pross = G.Interprete(cir), 0, None, 0
        assert not s.errori, s.errori[0]
        assert rt.ciclo() == j == s.m.j
        for i in range(cir.nreg):
            assert rt.leggi(0, f'r{i}') == it.R[i] == s.m.leggi_registro(f'r{i}'), (a, f'r{i}')
        for x in doc['derivati']:                                # contro il modello: il suo calcolo del derivato, con le SUE operazioni
            y = p.memorie[x['memoria']]; i = s.m._valuta(x); w = it.M[int(x['memoria'][1:])][i] if i < 8 else 0
            assert rt.leggi(0, x['registro']) == w == s.m.leggi_registro(x['registro']), (a, x['registro'])
        for z, x in d2['pacchi'].items(): assert rt.leggi(0, z) == it.R[int(x['registro'][1:])] >> x['bit'] & (1 << x['w']) - 1
        for i in range(cir.nmem): assert rt.leggi(0, f'm{i}', 0, 8) == it.M[i]
        if j:
            for i, v in enumerate(ult): assert rt.leggi(2, f'u{i}') == v
    for f in foto: L.fnxrt_foto_libera(f[0])
    rt.chiudi()
if __name__ == '__main__':
    conta = collections.Counter()
    import time; fine = time.time() + int(sys.argv[2]); s = int(sys.argv[1])
    with tempfile.TemporaryDirectory() as t:
        while time.time() < fine:
            try: prova(s, t, conta)
            except BaseException as e: print('seme', s, traceback.format_exc()[-1500:]); break
            s += 1
    print(dict(conta))
