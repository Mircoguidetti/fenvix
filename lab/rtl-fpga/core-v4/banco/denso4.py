"""Programmi ISA v4 a caso, validi e densi (V = 1), per il core RTL (PROGETTO-core-v4.md §3).

A differenza di `isa-v4/genera_v4.py` (che parte da un circuito e ha bisogno di molti NOP) qui il programma si costruisce
già valido ciclo per ciclo e core per core, quasi senza NOP, con L lunghe e tori grandi. Le regole da tenere sono quelle
di ISA §2.4 e §2.5: un temporaneo si legge solo nel Vcycle che l'ha scritto, una parola di stato si scrive una volta (con
le sue copie e i suoi XSEND, dallo stesso valore), le costanti non si scrivono, una LLD viene prima delle LST del suo
Vcycle. Il programma lo ricontrolla sempre il modello Python dell'ISA: `Programma` al caricamento e, in `prove_modello.py`,
anche le corse di `modello_v4.Macchina`.
"""
import collections
import os
import random
import sys

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(QUI, '..', 'modello'))
from carica4 import MV  # noqa: E402

ISA = MV.ISA
TAB = ISA.leggi_tabella(MV.TABELLA)
RETE = 1792
SORGENTI = {'ADD': 'ab', 'ADDC': 'abC', 'SUB': 'ab', 'SUBB': 'abC', 'GETC': 'A', 'MUL': 'ab', 'MULH': 'ab', 'AND': 'ab',
            'OR': 'ab', 'XOR': 'ab', 'SHL': 'a', 'SHR': 'a', 'SRA': 'a', 'FSHR': 'ab', 'SLICE': 'a', 'SEQ': 'ab', 'SLTU': 'ab',
            'SLTS': 'ab', 'MUX': 'abc', 'LUT': 'abcd', 'SET': ''}       # maiuscola: si legge il riporto
BORDI = [0, 1, 2, 0x7FFF, 0x8000, 0x8001, 0xFFFE, 0xFFFF]


class Denso:
    def __init__(self, seme, F=2, NX=2, NY=2, L=14, W=64, vcpl=None, X=None, Q=None, CP=256, densita=0.95, fermata=True,
                 copie=None, registri=None, senza_mem=0):
        self.senza_mem = senza_mem                              # bit c = 1: niente memoria nel core c
        self.r = r = random.Random(f'denso {seme}')
        self.F, self.NX, self.NY, self.L, self.W, self.CP = F, NX, NY, L, W, CP
        self.NC = NC = NX * NY
        self.h = NX + NY - 2
        self.X = X or r.choice([1, 5, 40, 80])
        self.V = V = vcpl or (6 * L + 2 * self.h + self.X + r.randint(40, 160))
        self.Q = Q or r.choice([1, 2, 3, 4])
        self.densita = densita
        self.cont = collections.Counter()
        self.prog = {(f, c): {} for f in range(F) for c in range(NC)}
        self.Rd = {fc: r.choice([0, 2, 64, 1000, 1792]) for fc in self.prog}
        self.Rnd = r.choice([0, 2, 64, 128, 254, 256])
        self.volo = {}                                          # (f, c, nome) -> (emesso, visibile)
        self.vivi = {fc: {} for fc in self.prog}                # nome -> (visibile, massimo, ha un riporto vero): temporanei di questo Vcycle
        self.fermi = collections.Counter()                      # (f, c, nome) -> quante letture dovute: non si riscrive
        self.link, self.occupati = set(), {fc: set() for fc in self.prog}      # posti presi per sempre
        self.doveri = {fc: [] for fc in self.prog}              # istruzioni che il core deve ancora emettere
        self.init = {fc: {} for fc in self.prog}
        self.tab = {fc: [r.getrandbits(16) for _ in range(32)] for fc in self.prog}
        self.doc_reg, self.doc_usc, self.doc_mem, self.lettura_stato = {}, {}, {}, {fc: [] for fc in self.prog}
        self.xsend = {f: {} for f in range(F)}                  # casella -> ciclo
        self.posti = {fc: {} for fc in self.prog}               # posto -> ('ingresso' | 'stato', nome)
        self.xrcv = {}                                          # (f, c, posto) -> primo ciclo che lo legge
        self._fissi(registri or max(2, F * NC // 2), copie)
        self._schedula(fermata)
        self._documento(fermata)

    def doppio(self, f, c, x):
        return x < RETE + self.Rnd if x >= RETE else x < self.Rd[(f, c)]

    def _posto_fisso(self, f, c, rete, doppio=None):
        """un registro (pari, se doppio) tolto per sempre dai temporanei."""
        r = self.r
        for _ in range(2000):
            zona = (RETE, 2048) if rete else (0, RETE)
            x = r.choice([r.randrange(*zona), zona[0] + r.randrange(8), zona[1] - 1 - r.randrange(8)])
            d = self.doppio(f, c, x)
            if doppio is not None and d != doppio:
                continue
            if d:
                x &= ~1
            chi = {x, x | 1} if d else {x}
            if not chi & self.occupati[(f, c)]:
                self.occupati[(f, c)] |= chi
                return x, d
        return self._posto_fisso(f, c, rete)

    def _fissi(self, nreg, copie):
        r, F, NC = self.r, self.F, self.NC
        # costanti (mai scritte): valori veri, indici di memoria e predicati
        self.cost = {}
        for fc in self.prog:
            self.cost[fc] = []
            for v in [r.choice(BORDI), r.getrandbits(16), r.randrange(8), 1]:
                x, d = self._posto_fisso(*fc, r.random() < .2, False)
                if not d:
                    self.init[fc][x] = v
                    self.cost[fc].append((x, v))
        # stato: padrone, copie nella FPGA, cassette nelle altre
        self.stato = []
        for i in range(nreg):
            f, c = i % F, r.randrange(NC)
            v0 = r.choice(BORDI + [r.getrandbits(16)])
            x, d = self._posto_fisso(f, c, False)
            pad = [f, c, x]
            self.init[(f, c)][x] = v0
            vic = r.sample(range(NC), min(NC, copie if copie is not None else r.randrange(3)))
            cop = []
            for q in vic:
                if q != c:
                    y, _ = self._posto_fisso(f, q, True)
                    self.init[(f, q)][y] = v0
                    cop.append([f, q, y])
            lontani = []
            for g in range(F):
                if g != f and r.random() < .7:
                    for q in r.sample(range(NC), min(NC, r.randint(1, 3))):
                        lontani.append((g, q, self._cassetta(g, q, ('stato', i, v0))))
            self.stato.append(dict(padrone=pad, copie=cop, lontani=lontani, v0=v0, fatto=False))
            self.doc_reg[f'r{i}'] = dict(w=16, padrone=[pad], copie=[[p] for p in cop])
            for (g, q, y) in [pad] + cop:
                self.lettura_stato[(g, q)].append(y)
        # ingressi e uscite
        self.ingressi = {}
        for i in range(max(1, F * NC // 3)):
            self.ingressi[i] = [(g, q, self._cassetta(g, q, ('ingresso', i, None))) for g in range(F) if g == i % F or r.random() < .4
                                for q in r.sample(range(NC), min(NC, r.randint(1, 2)))]
        self.uscite = []
        for i in range(max(1, F * NC // 4)):
            f, c = i % F, r.randrange(NC)
            x, _ = self._posto_fisso(f, c, False)
            self.uscite.append(dict(posto=[f, c, x]))
            self.doc_usc[f'u{i}'] = dict(w=16, parole=[[f, c, x]])
        # memorie: una per core, a volte; le LLD prima di `cambio`, le LST dopo
        self.mem = {}
        for (f, c) in self.prog:
            if r.random() < .6 and not self.senza_mem >> c & 1:
                prof = r.choice([8, 16, 32])
                base = r.randrange(self.W - prof + 1)
                self.mem[(f, c)] = (base, prof, r.randrange(self.V // 4, 3 * self.V // 4))
                self.doc_mem[f'm{f}_{c}'] = dict(fpga=f, core=c, base=base, w=16, parole_per_voce=1, profondita=prof)
        # temporanei: pochi registri riusati spesso, sparsi, con i bordi delle zone
        self.temp_p, self.temp_n = {}, {}
        for fc in self.prog:
            d = self.Rd[fc]
            p = {r.randrange(RETE) for _ in range(20)} | {0, 1, RETE - 1, RETE - 2, max(0, d - 1), max(0, d - 2), min(d, RETE - 1), min(d + 1, RETE - 1)}
            n = {r.randrange(RETE, 2048) for _ in range(12)} | {RETE, RETE + 1, 2047, 2046, min(2047, RETE + self.Rnd), max(RETE, RETE + self.Rnd - 1)}
            self.temp_p[fc] = sorted(p - self.occupati[fc])
            self.temp_n[fc] = sorted(n - self.occupati[fc])
            if len(self.temp_p[fc]) < 12:                       # troppi posti fissi: bastano registri qualunque
                self.temp_p[fc] = sorted(set(range(RETE)) - self.occupati[fc])[:40]

    def _cassetta(self, f, c, cosa):
        liberi = [q for q in (self.r.randrange(self.CP), 0, self.CP - 1, self.r.randrange(self.CP)) if q not in self.posti[(f, c)]]
        q = liberi[0] if liberi else next(q for q in range(self.CP) if q not in self.posti[(f, c)])
        self.posti[(f, c)][q] = cosa
        return q

    # ------------------------------------------------------------------------------------------------ calendario
    def libero(self, f, c, x, t):
        """si può scrivere il registro x al ciclo t? Nessun effetto in volo e nessuna lettura dovuta."""
        return self.volo.get((f, c, x), (0, 0))[1] <= t and not self.fermi[(f, c, x)]

    def _schedula(self, fermata):
        r, V, L = self.r, self.V, self.L
        limite = V - L - self.X                                 # ultimo XSEND di un lotto di stato o di fermata (scadenza >= 0)
        # quando ogni gruppo (stato, uscita, fermata) prende il suo valore: sparsi, con margine per emettere i doveri
        ultimo = {}
        eventi = collections.defaultdict(list)
        margine = 12 + 3 * max(collections.Counter((s['padrone'][0], s['padrone'][1]) for s in self.stato).values(), default=1)
        for i, s in enumerate(self.stato):
            fin = (limite if s['lontani'] else V - L - self.h - 1) - margine
            eventi[(s['padrone'][0], s['padrone'][1])].append((r.randrange(min(3 * L, max(1, fin)), max(3 * L, fin) + 1), 's', i))
        for i, u in enumerate(self.uscite):
            eventi[(u['posto'][0], u['posto'][1])].append((r.randrange(3 * L, V - L - margine + 1), 'u', i))
        if fermata:
            self.fer = (r.randrange(self.F), r.randrange(self.NC))
            eventi[self.fer].append((r.randrange(3 * L, max(3 * L, limite - margine) + 1), 'f', 0))
        for fc in eventi:
            eventi[fc].sort()
        for t in range(V):
            ordine = list(self.prog)
            r.shuffle(ordine)
            for fc in ordine:
                while eventi[fc] and eventi[fc][0][0] <= t and self._valore(fc, t):
                    self._impegna(fc, t, *eventi[fc].pop(0)[1:])
                if self._dovere(fc, t) or r.random() > self.densita:
                    continue
                self._qualunque(fc, t)
        for fc in self.prog:
            if eventi[fc] or self.doveri[fc]:
                raise NonSta(f'core {fc}: doveri che non stanno nel periodo')

    def _valore(self, fc, t):
        """un temporaneo leggibile adesso, che non sta per essere riscritto."""
        ok = [x for x, (v, _m, _c) in self.vivi[fc].items() if v <= t]
        return self.r.choice(ok) if ok else None

    def _impegna(self, fc, t, che, i):
        """il valore scelto va nel padrone, nelle copie e negli XSEND: finché manca una lettura non si riscrive."""
        f, c = fc
        x, d = self._valore(fc, t), []
        if che == 's':
            s = self.stato[i]
            p = s['padrone'][2]
            d.append(('OR', dict(rd=p | 1 if self.doppio(f, c, p) else p, a=x, b=x)))
            for g, q, y in s['copie']:
                d.append(('SEND', dict(core=q, rd=y | 1 if self.doppio(g, q, y) else y, a=x)))
            if s['lontani']:
                s['casella'] = self._casella(f)
                d.append(('XSEND', dict(slot=s['casella'], a=x)))
        else:
            q = self.uscite[i] if che == 'u' else self.__dict__.setdefault('doc_fer', {})
            q['casella'] = self._casella(f)
            d.append(('XSEND', dict(slot=q['casella'], a=x)))
            if che == 'u':
                d.append(('OR', dict(rd=q['posto'][2], a=x, b=x)))
        self.r.shuffle(d)
        for nome, v in d:
            self.fermi[(f, c, x)] += 1
            self.doveri[fc].append((nome, v, x))

    def _casella(self, f):
        while True:
            q = self.r.randrange(65536)
            if q not in self.xsend[f]:
                self.xsend[f][q] = None
                return q

    def _dovere(self, fc, t):
        for k, (nome, v, x) in enumerate(self.doveri[fc]):
            if self._metti(fc, t, nome, v):
                self.doveri[fc].pop(k)
                self.fermi[(*fc, x)] -= 1
                return True
        return False

    def _metti(self, fc, t, nome, v, massimo=0xFFFF, riporto=False, temporaneo=False):
        """emette, se le regole lo permettono; tiene i conti di registri in volo e collegamenti."""
        f, c = fc
        lat, dest = self.L, None
        if nome == 'SEND':
            strada = [(f, chi, q) for chi, q in self.strada(c, v['core'], t + self.L)]
            if any(z in self.link for z in strada):
                return False
            lat, dest = strada[-1][2] + 1 - t, (f, v['core'], v['rd'])
        elif 'rd' in v:
            dest = (f, c, v['rd'])
        if t + lat > self.V or dest and not self.libero(*dest, t):
            return False
        if nome == 'SEND':
            self.link.update(strada)
        if dest:
            self.volo[dest] = (t, t + lat)
            self.vivi[dest[:2]].pop(dest[2], None)
            if temporaneo:
                self.vivi[dest[:2]][dest[2]] = (t + lat, massimo, riporto)
        if nome == 'XSEND':
            self.xsend[f][v['slot']] = t
        if nome == 'XRCV':
            self.xrcv.setdefault((f, c, v['posto']), t)
        self.prog[fc][t] = (nome, v)
        self.cont[nome] += 1
        return True

    def strada(self, a, b, q):
        x, y, out = a % self.NX, a // self.NX, []
        while x != b % self.NX:
            out.append((('x', y * self.NX + x), q))
            x, q = (x + 1) % self.NX, q + 1
        while y != b // self.NX:
            out.append((('y', y * self.NX + x), q))
            y, q = (y + 1) % self.NY, q + 1
        return out + [(('arrivo', b), q)]

    def _sorgente(self, fc, t, riporto=False, massimo=0xFFFF):
        """un registro leggibile al ciclo t: preferisce un valore che diventa visibile proprio adesso."""
        r = self.r
        v = [(x, q) for x, (q, m, _c) in self.vivi[fc].items() if q <= t and m <= massimo]
        adesso = [x for x, q in v if q == t]
        if adesso and r.random() < .7:
            self.cont['lettura appena visibile'] += 1
            return r.choice(adesso)
        s = [x for x, w in self.cost[fc] if w <= massimo]
        if not riporto and massimo == 0xFFFF:
            for y in self.lettura_stato[fc]:                    # S(k): mai mentre lo si riscrive; doppio: nome pari sempre
                if self.doppio(*fc, y) or self.volo.get((*fc, y), (-1, 0))[1] <= t or self.volo[(*fc, y)][0] >= t:
                    s.append(y)
                e, q = self.volo.get((*fc, y | 1), (0, 1 << 30))
                if self.doppio(*fc, y) and q <= t:              # S(k+1), già scritto da questo Vcycle
                    s.append(y | 1)
        tutti = [x for x, _q in v] * 2 + s
        return r.choice(tutti) if tutti else None

    def _qualunque(self, fc, t):
        r, (f, c) = self.r, fc
        for _ in range(12):
            nome = r.choice([*SORGENTI, 'SEND', 'SEND', 'SEND', 'SEND', 'XRCV', 'XRCV', 'LLD', 'LST', 'LUT', 'SLICE'])
            v, massimo, riporto = {}, 0xFFFF, nome in ('ADD', 'ADDC', 'SUB', 'SUBB')
            if nome == 'SEND':
                v = dict(core=r.randrange(self.NC), a=self._sorgente(fc, t))
                v['rd'] = r.choice(self.temp_n[(f, v['core'])] or [None])
            elif nome == 'XRCV':
                if not self.posti[fc]:
                    continue
                v = dict(posto=r.choice(sorted(self.posti[fc])), rd=r.choice(self.temp_p[fc]))
            elif nome in ('LLD', 'LST'):
                if fc not in self.mem:
                    continue
                base, prof, cambio = self.mem[fc]
                if (nome == 'LLD') != (t < cambio):
                    continue
                m = r.choice([0, 1, 3, 7])
                a = self._sorgente(fc, t, massimo=m)
                v = dict(base=base + r.randrange(prof - m), a=a)
                if nome == 'LLD':
                    v['rd'] = r.choice(self.temp_p[fc])
                else:
                    v.update(b=self._sorgente(fc, t), c=self._sorgente(fc, t))
            else:
                for campo in SORGENTI[nome]:
                    v[campo.lower()] = self._sorgente(fc, t, riporto=campo.isupper())
                v['rd'] = r.choice(self.temp_p[fc])
                if nome in ('SHL', 'SHR', 'SRA', 'FSHR'):
                    v['k'] = r.randrange(16)
                elif nome == 'SLICE':
                    v['lo'] = r.randrange(16)
                    v['w'] = r.randint(1, 16 - v['lo'])
                    massimo = (1 << v['w']) - 1
                elif nome == 'SET':
                    v['v'] = r.choice(BORDI + [r.getrandbits(16)] * 3)
                    massimo = v['v']
                elif nome == 'LUT':
                    v['f'] = r.randrange(32)
                elif nome in ('SEQ', 'SLTU', 'SLTS', 'GETC'):
                    massimo = 1
            if None in v.values():
                continue
            if self._metti(fc, t, nome, v, massimo, riporto, nome != 'LST'):
                return

    # ------------------------------------------------------------------------------------------------ documento
    def _documento(self, fermata):
        r = self.r
        self.istr = {}
        for fc, p in self.prog.items():
            w, t = [], 0
            for q in sorted(p):
                if q > t:
                    w.append(ISA.codifica(TAB, 'NOP', n=q - t))
                nome, v = p[q]
                v = dict(v)
                if nome not in MV.SENZA_U:
                    v['u'] = 0
                w.append(ISA.codifica(TAB, nome, **v))
                t = q + 1
            self.istr[fc] = w
        lotti = []

        def in_lotti(chi):
            """divide le voci fra le stesse due FPGA in lotti a caso."""
            r.shuffle(chi)
            n = r.choice([1, 1, 2, 3])
            return [x for x in (chi[k::n] for k in range(n)) if x]

        def scadenza(f, voci):
            t = [self.xrcv[(f, c, q)] for z in voci for c, q in z['posti'] if (f, c, q) in self.xrcv]
            return min(t + [self.V - 1])
        for g in range(self.F):
            for voci in in_lotti([dict(ingresso=[f'i{i}', 0], posti=[[c, q] for h, c, q in ps if h == g])
                                  for i, ps in self.ingressi.items() if any(h == g for h, _c, _q in ps)]):
                lotti.append(dict(tipo='ingresso', da='host', a=g, scadenza=scadenza(g, voci), voci=voci))
            for f in range(self.F):
                per = [(s, i) for i, s in enumerate(self.stato) if s['padrone'][0] == f and any(h == g for h, _c, _q in s['lontani'])]
                for voci in in_lotti([dict(casella=s['casella'], stato=[f'r{i}', 0], posti=[[c, q] for h, c, q in s['lontani'] if h == g])
                                      for s, i in per]):
                    lotti.append(dict(tipo='stato', da=f, a=g, scadenza=scadenza(g, voci), voci=voci))
        for f in range(self.F):
            for voci in in_lotti([dict(casella=u['casella'], uscita=[f'u{i}', 0]) for i, u in enumerate(self.uscite) if u['posto'][0] == f]):
                lotti.append(dict(tipo='uscita', da=f, a='host', voci=voci))
        if fermata:
            for g in [*range(self.F), 'host']:
                lotti.append(dict(tipo='fermata', da=self.fer[0], a=g, voci=[dict(casella=self.doc_fer['casella'])]))
        r.shuffle(lotti)
        core = [dict(fpga=f, core=c, Rd=self.Rd[(f, c)], init=[list(x) for x in self.init[(f, c)].items()], tabella=self.tab[(f, c)],
                     cassetta=[[q, x[2]] for q, x in self.posti[(f, c)].items() if x[0] == 'stato']) for f, c in self.prog]
        self.doc = dict(isa=4, voli=1, F=self.F, NX=self.NX, NY=self.NY, R=2048, Rn=256, Rnd=self.Rnd, W=self.W, P=4096, L=self.L,
                        Cp=self.CP, X=self.X, Q=self.Q, vcpl=self.V, core=core, lotti=lotti, registri=self.doc_reg,
                        uscite=self.doc_usc, memorie=self.doc_mem, loadable=list(self.doc_mem), ingressi={f'i{i}': dict(w=16) for i in self.ingressi},
                        condizioni=[f'b{i}' for i in range(16)] if fermata else [])


class NonSta(Exception):
    pass


def genera(seme, **par):
    """il primo programma che sta, provando semi vicini: (doc, istruzioni, conti)."""
    for k in range(50):
        try:
            d = Denso(f'{seme}/{k}', **par)
            return d.doc, d.istr, d.cont
        except NonSta:
            continue
    raise NonSta(f'{seme} {par}')
