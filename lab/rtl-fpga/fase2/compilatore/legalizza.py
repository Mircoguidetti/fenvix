"""Legalizzazione: FNX-IR → FNX-W, operazioni su parole di 16 bit con i nomi delle istruzioni dell'ISA.

Piano: `docs/rtl-fpga/fase2/LEGALIZZAZIONE.md` (regole L1-L14, plan-eng-review in `fase2/gstack/04-...`).
Contratti: `docs/rtl-fpga/contratti/FNX-IR.md` (ingresso), `docs/rtl-fpga/contratti/ISA.md` (uscita).

FNX-W: `FnxW.istr` è la lista, in ordine topologico, delle istruzioni; ogni istruzione è un dizionario con `nome`
(un'istruzione dell'ISA), `rd` (il valore che produce, o None per `LST`), i campi registro (`a`, `b`, `c`, `d`) che
sono **valori** FNX-W (interi da 0), e i campi costanti dell'ISA. `LLD`/`LST` hanno `mem` e `i` (memoria FNX-IR e
parola della voce) al posto di `#base`, che sceglie la divisione. I legami di L14 si leggono dalla struttura:
riporto = campo `c` di `ADDC`/`SUBB` e `a` di `GETC`; memoria = `mem`; registri = `FnxW.stato[...]['next']`.
"""
import os
import sys

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(QUI, '..', '..', 'fase1', 'fnxir'))
from ops import OPS  # noqa: E402  (semantica di riferimento delle operazioni FNX-IR, una sola)

M16 = 0xFFFF
CAMPI_REG = ('a', 'b', 'c', 'd')
NON_SUPPORTATE = {'divu', 'divs', 'modu', 'mods'}     # DL2: errore in v1


class ErroreLegalizza(Exception):
    pass


def parole(w):
    return (w + 15) // 16


def bit_alti(w):
    """bit usati nella parola alta di un valore largo w (da 1 a 16)."""
    return w - 16 * (parole(w) - 1)


class FnxW:
    def __init__(self):
        self.istr = []          # istruzioni in ordine topologico
        self.origine = []       # valore -> ('istr', indice) | ('stato', reg, i) | ('ingresso', id, i)
        self.stato = {}         # id FNX-IR del registro -> {nome, w, init, interno, parole, next}
        self.ingressi = {}      # id FNX-IR -> {nome, w, parole}
        self.memorie = {}       # id FNX-IR -> {nome, w, P, n}
        self.uscite = []        # (nome, w, [valori])
        self.da_dove = []       # parallela a istr: chi ha fatto nascere l'istruzione (costo per operazione, costo.py):
                                # ('op', fid) | ('next', reg) | ('uscita', nome) | ('memw', mem) | ('cost', None)

    def valore(self, origine):
        self.origine.append(origine)
        return len(self.origine) - 1

    def testo(self):
        righe = []
        for k, d in enumerate(self.istr):
            campi = ' '.join(f'{c}={"%" if c in CAMPI_REG else ""}{v}' for c, v in d.items() if c not in ('nome', 'rd'))
            righe.append(f'{k}: ' + (f'%{d["rd"]} = ' if d['rd'] is not None else '') + f'{d["nome"]} {campi}')
        return '\n'.join(righe)


class Legalizza:
    def __init__(self, f):
        self.f = f
        self.w = FnxW()
        self.k_val = {}         # valore -> costante a 16 bit (solo per i valori fatti da SET)
        self._set = {}          # costante -> valore
        self._cse = {}          # chiave dell'istruzione -> valore
        self.par = {}           # id FNX-IR -> lista dei valori FNX-W delle sue parole
        self.costante = {}      # id FNX-IR -> intero (valori costanti noti, L13)
        self._chi = ('cost', None)  # origine delle istruzioni emesse ora (solo per W.da_dove, non cambia W.istr)
        self.Z = self.k(0)

    # -- istruzioni -------------------------------------------------------------------------------------------
    def emetti(self, nome, cse=True, **campi):
        chiave = (nome, tuple(sorted(campi.items())))
        if cse and chiave in self._cse:
            return self._cse[chiave]
        rd = None if nome == 'LST' else self.w.valore(('istr', len(self.w.istr)))
        self.w.istr.append(dict(nome=nome, rd=rd, **campi))
        self.w.da_dove.append(('cost', None) if nome == 'SET' else self._chi)
        if cse and rd is not None:
            self._cse[chiave] = rd
        return rd

    def k(self, v):
        """L2: una SET per costante a 16 bit."""
        v &= M16
        if v not in self._set:
            x = self.emetti('SET', v=v)
            self._set[v] = x
            self.k_val[x] = v
        return self._set[v]

    def cv(self, x):
        return self.k_val.get(x)

    def copia(self, x):
        """L12: una copia vera (non piegata, non riusata)."""
        return self.emetti('OR', cse=False, a=x, b=x)

    # -- operazioni su una parola, con le piegature esatte di L13 ----------------------------------------------
    def AND(self, a, b):
        ka, kb = self.cv(a), self.cv(b)
        if ka is not None and kb is not None:
            return self.k(ka & kb)
        if ka == 0 or kb == 0:
            return self.Z
        if ka == M16 or a == b:
            return b
        if kb == M16:
            return a
        return self.emetti('AND', **self._ord(a, b))

    def OR(self, a, b):
        ka, kb = self.cv(a), self.cv(b)
        if ka is not None and kb is not None:
            return self.k(ka | kb)
        if ka == 0 or a == b:
            return b
        if kb == 0:
            return a
        if ka == M16 or kb == M16:
            return self.k(M16)
        return self.emetti('OR', **self._ord(a, b))

    def XOR(self, a, b):
        ka, kb = self.cv(a), self.cv(b)
        if ka is not None and kb is not None:
            return self.k(ka ^ kb)
        if a == b:
            return self.Z
        if ka == 0:
            return b
        if kb == 0:
            return a
        return self.emetti('XOR', **self._ord(a, b))

    @staticmethod
    def _ord(a, b):                     # operazioni simmetriche: stessa chiave per (a, b) e (b, a)
        return dict(a=min(a, b), b=max(a, b))

    def SHL(self, a, k):
        if k == 0:
            return a
        ka = self.cv(a)
        if ka is not None:
            return self.k(ka << k)
        return self.emetti('SHL', a=a, k=k)

    def SHR(self, a, k):
        if k == 0:
            return a
        ka = self.cv(a)
        if ka is not None:
            return self.k(ka >> k)
        return self.emetti('SHR', a=a, k=k)

    def SRA(self, a, k):
        if k == 0:
            return a
        ka = self.cv(a)
        if ka is not None:
            s = ka - 0x10000 if ka & 0x8000 else ka
            return self.k(s >> k)
        return self.emetti('SRA', a=a, k=k)

    def FSHR(self, a, b, k):
        """((b·2^16 + a) >> k) mod 2^16, 1 <= k <= 15."""
        ka, kb = self.cv(a), self.cv(b)
        if ka is not None and kb is not None:
            return self.k(((kb << 16) | ka) >> k)
        if kb == 0:
            return self.SHR(a, k)
        if ka == 0:
            return self.SHL(b, 16 - k)
        return self.emetti('FSHR', a=a, b=b, k=k)

    def SLICE(self, a, lo, w):
        if lo == 0 and w == 16:
            return a
        ka = self.cv(a)
        if ka is not None:
            return self.k((ka >> lo) & ((1 << w) - 1))
        return self.emetti('SLICE', a=a, lo=lo, w=w)

    def maschera(self, a, w):
        """L1: la parola alta di un valore largo w (1-16 bit usati) con i bit sopra a 0."""
        return a if w == 16 else self.SLICE(a, 0, w)

    def MUX(self, c, a, b):
        """c ? a : b (bit 0 di c)."""
        kc = self.cv(c)
        if kc is not None:
            return a if kc & 1 else b
        if a == b:
            return a
        return self.emetti('MUX', c=c, a=a, b=b)

    def SEQ(self, a, b):
        ka, kb = self.cv(a), self.cv(b)
        if ka is not None and kb is not None:
            return self.k(1 if ka == kb else 0)
        if a == b:
            return self.k(1)
        return self.emetti('SEQ', **self._ord(a, b))

    def NOT1(self, a):                  # valore di 1 bit rovesciato
        return self.XOR(a, self.k(1))

    # -- valori su più parole ------------------------------------------------------------------------------------
    def costanti(self, v, w):
        v &= (1 << w) - 1
        return [self.k((v >> (16 * i)) & M16) for i in range(parole(w))]

    def sposta_sx(self, x, s, n):
        """le n parole di (x << s), s costante, senza maschera."""
        q, r = divmod(s, 16)

        def p(i):
            return x[i] if 0 <= i < len(x) else self.Z
        out = []
        for i in range(n):
            if r == 0:
                out.append(p(i - q))
            else:
                out.append(self.FSHR(p(i - q - 1), p(i - q), 16 - r))
        return out

    def sposta_dx(self, x, s, riempi):
        """le parole di (x >> s), s costante; sopra x ci sono parole `riempi` (0 o la parola di segno)."""
        q, r = divmod(s, 16)

        def p(i):
            return x[i] if i < len(x) else riempi
        out = []
        for i in range(len(x)):
            if r == 0:
                out.append(p(i + q))
            else:
                out.append(self.FSHR(p(i + q), p(i + q + 1), r))
        return out

    def somma(self, a, b, w):
        """L4: ADD sulla prima parola, ADDC sulle altre, maschera."""
        out, t = [], None
        for i in range(len(a)):
            t = self.emetti('ADD', a=a[i], b=b[i]) if t is None else self.emetti('ADDC', a=a[i], b=b[i], c=t)
            out.append(t)
        out[-1] = self.maschera(out[-1], bit_alti(w))
        return out

    def differenza(self, a, b, w):
        out, t = [], None
        for i in range(len(a)):
            t = self.emetti('SUB', a=a[i], b=b[i]) if t is None else self.emetti('SUBB', a=a[i], b=b[i], c=t)
            out.append(t)
        out[-1] = self.maschera(out[-1], bit_alti(w))
        return out

    def minore(self, a, b):
        """a < b senza segno, stesse parole: 1 bit."""
        if len(a) == 1:
            ka, kb = self.cv(a[0]), self.cv(b[0])
            if ka is not None and kb is not None:
                return self.k(1 if ka < kb else 0)
            return self.emetti('SLTU', a=a[0], b=b[0])
        t = None
        for i in range(len(a)):
            t = self.emetti('SUB', a=a[i], b=b[i]) if t is None else self.emetti('SUBB', a=a[i], b=b[i], c=t)
        return self.emetti('GETC', a=t)

    def prodotto(self, a, b, w):
        """L5: prodotto a scuola, solo le colonne sotto w."""
        n = len(a)
        if n == 1:
            return [self.maschera(self.emetti('MUL', **self._ord(a[0], b[0])), bit_alti(w))]
        acc = None
        for i in range(n):
            for j in range(n - i):
                if self.cv(a[i]) == 0 or self.cv(b[j]) == 0:
                    continue
                v = [self.Z] * n
                v[i + j] = self.emetti('MUL', **self._ord(a[i], b[j]))
                if i + j + 1 < n:
                    v[i + j + 1] = self.emetti('MULH', **self._ord(a[i], b[j]))
                if acc is None:
                    acc = v
                    continue
                primo = next((c for c in range(n) if v[c] != self.Z), None)
                if primo is None:
                    continue
                t = None
                for c in range(primo, n):
                    t = self.emetti('ADD', a=acc[c], b=v[c]) if t is None else \
                        self.emetti('ADDC', a=acc[c], b=v[c], c=t)
                    acc[c] = t
        if acc is None:
            return [self.Z] * n
        acc[-1] = self.maschera(acc[-1], bit_alti(w))
        return acc

    def spostamento(self, nome, x, s, w):
        """L7: spostatore a stadi; s variabile, qualsiasi larghezza."""
        n = len(x)
        x = list(x)
        riempi = self.Z
        if nome == 'shrs':
            wt = bit_alti(w)
            if wt < 16:
                x[-1] = self.SRA(self.SHL(x[-1], 16 - wt), 16 - wt)
            riempi = self.SRA(x[-1], 15)
        J = (w - 1).bit_length()            # stadi 2^j < w; oltre, s >= w
        cur = x
        for j in range(J):
            if j >= 16 * len(s):
                break
            cond = self.SHR(s[j // 16], j % 16)
            sh = self.sposta_sx(cur, 1 << j, n) if nome == 'shl' else self.sposta_dx(cur, 1 << j, riempi)
            cur = [self.MUX(cond, sh[i], cur[i]) for i in range(n)]
        pezzi = []                          # bit di s dalla posizione J in su
        for i, si in enumerate(s):
            if 16 * (i + 1) <= J:
                continue
            pezzi.append(si if 16 * i >= J else self.SHR(si, J - 16 * i))
        if pezzi:
            alto = pezzi[0]
            for p in pezzi[1:]:
                alto = self.OR(alto, p)
            dentro = self.SEQ(alto, self.Z)
            cur = [self.MUX(dentro, cur[i], riempi) for i in range(n)]
        if nome != 'shru':
            cur[-1] = self.maschera(cur[-1], bit_alti(w))
        return cur

    def pezzi_in(self, pezzi, w):
        """L10: un valore largo w fatto di pezzi (parole, larghezza, posizione dal bit 0)."""
        n = parole(w)
        out = [self.Z] * n
        for x, wx, pos in pezzi:
            sp = self.sposta_sx(x, pos, n)
            for i in range(n):
                out[i] = self.OR(out[i], sp[i])
        return out

    # -- un'operazione FNX-IR ----------------------------------------------------------------------------------
    def operazione(self, fid, nome, w, args, interi):
        f = self.f
        if nome in NON_SUPPORTATE:
            raise ErroreLegalizza(f'%{fid} = {nome}: divisione e resto non supportati in v1 '
                                  '(LEGALIZZAZIONE.md L6, piano B scritto)')
        ws = [f.larghezza(a) for a in args] if nome != 'memr' else []
        if nome != 'memr' and args and all(a in self.costante for a in args) or nome == 'const':
            v = OPS[nome][2](w, ws, [self.costante[a] for a in args], interi)      # L13: piega con ops.py
            self.costante[fid] = v
            return self.costanti(v, w)
        P = [self.par[a] for a in args] if nome != 'memr' else None
        if nome in ('and', 'or', 'xor'):
            op = {'and': self.AND, 'or': self.OR, 'xor': self.XOR}[nome]
            return [op(x, y) for x, y in zip(*P)]
        if nome == 'add':
            return self.somma(P[0], P[1], w)
        if nome == 'sub':
            return self.differenza(P[0], P[1], w)
        if nome == 'mul':
            return self.prodotto(P[0], P[1], w)
        if nome in ('shl', 'shru', 'shrs'):
            return self.spostamento(nome, P[0], P[1], w)
        if nome in ('eq', 'ne'):
            r = None
            for x, y in zip(*P):
                e = self.SEQ(x, y)
                r = e if r is None else self.AND(r, e)
            return [r if nome == 'eq' else self.NOT1(r)]
        if nome in ('ult', 'ule', 'ugt', 'uge', 'slt', 'sle', 'sgt', 'sge'):
            a, b = P
            if nome[0] == 's':
                if len(a) == 1 and ws[0] == 16:
                    lt = (lambda x, y: self.emetti('SLTS', a=x[0], b=y[0]))
                else:
                    seg = self.k(1 << ((ws[0] - 1) % 16))
                    a = a[:-1] + [self.XOR(a[-1], seg)]
                    b = b[:-1] + [self.XOR(b[-1], seg)]
                    lt = self.minore
            else:
                lt = self.minore
            t = nome[1:]
            if t == 'lt':
                return [lt(a, b)]
            if t == 'gt':
                return [lt(b, a)]
            if t == 'ge':
                return [self.NOT1(lt(a, b))]
            return [self.NOT1(lt(b, a))]                       # le
        if nome == 'mux':
            c, a, b = P
            return [self.MUX(c[0], x, y) for x, y in zip(a, b)]
        if nome == 'extract':
            x, lo = P[0], interi[0]
            out = []
            for i in range(parole(w)):
                q, r = divmod(lo + 16 * i, 16)
                out.append(x[q] if r == 0 else self.FSHR(x[q], x[q + 1], r) if q + 1 < len(x) else self.SHR(x[q], r))
            out[-1] = self.maschera(out[-1], bit_alti(w))
            return out
        if nome == 'concat':
            pezzi, pos = [], 0
            for a, wa in reversed(list(zip(P, ws))):          # il primo argomento è la parte alta
                pezzi.append((a, wa, pos))
                pos += wa
            return self.pezzi_in(pezzi, w)
        if nome == 'repl':
            return self.pezzi_in([(P[0], ws[0], i * ws[0]) for i in range(w // ws[0])], w)
        if nome == 'memr':
            m, A = args
            return self.leggi_memoria(m, self.par[A], f.larghezza(A))
        raise ErroreLegalizza(f'%{fid}: operazione {nome} sconosciuta')

    def indirizzo(self, m, A, wA):
        """L11: (indirizzo di parola, condizione 'dentro' o None)."""
        d = self.w.memorie[m]
        P, n = d['P'], d['n']
        dentro = None
        if P < (1 << wA):
            dentro = self.minore(A, self.costanti(P, wA))
        a0 = A[0] if dentro is None else self.MUX(dentro, A[0], self.Z)
        if n > 1:
            a0 = self.SHL(a0, n.bit_length() - 1) if n & (n - 1) == 0 else \
                self.emetti('MUL', **self._ord(a0, self.k(n)))
        return a0, dentro

    def leggi_memoria(self, m, A, wA):
        a0, dentro = self.indirizzo(m, A, wA)
        out = []
        for i in range(self.w.memorie[m]['n']):
            x = self.emetti('LLD', a=a0, mem=m, i=i)
            out.append(x if dentro is None else self.MUX(dentro, x, self.Z))
        return out

    # -- tutto il programma -------------------------------------------------------------------------------------
    def esegui(self):
        f, W = self.f, self.w
        for i, nome, w in f.ingressi:
            W.ingressi[i] = {'nome': nome, 'w': w, 'parole': [W.valore(('ingresso', i, j)) for j in range(parole(w))]}
            self.par[i] = W.ingressi[i]['parole']
        for i, d in f.regs.items():
            W.stato[i] = {'nome': d['nome'], 'w': d['larghezza'], 'init': d['init'], 'interno': d['interno'],
                          'parole': [W.valore(('stato', i, j)) for j in range(parole(d['larghezza']))], 'next': None}
            self.par[i] = W.stato[i]['parole']
        for i, d in f.mems.items():
            n = parole(d['larghezza'])
            if d['profondita'] * n > 32768:                    # L11-bis: deve stare nella memoria locale di un core
                raise ErroreLegalizza(f'memoria {d["nome"]}: {d["profondita"]} × {n} parole, più di 32.768')
            W.memorie[i] = {'nome': d['nome'], 'w': d['larghezza'], 'P': d['profondita'], 'n': n}
        for fid, (nome, w, args, interi) in f.nodi.items():
            self._chi = ('op', fid)
            self.par[fid] = self.operazione(fid, nome, w, args, interi)
            assert len(self.par[fid]) == parole(w), (fid, nome)
        statali = {x for d in W.stato.values() for x in d['parole']}
        copie = {}

        def senza_stato(x):                 # L12: una parola di stato si legge prima delle scritture dei next
            if x in statali:
                if x not in copie:
                    copie[x] = self.copia(x)
                return copie[x]
            return x
        for nome, v in f.uscite:
            self._chi = ('uscita', nome)
            W.uscite.append((nome, f.larghezza(v), [senza_stato(x) for x in self.par[v]]))
        for i, d in f.regs.items():
            self._chi = ('next', i)
            W.stato[i]['next'] = [senza_stato(x) for x in self.par[d['next']]]
        for m, d in f.mems.items():          # L11: LST nell'ordine del testo, dopo ogni LLD
            self._chi = ('memw', m)
            for en, ind, dato in d['scritture']:
                e = self.par[en][0]
                if self.cv(e) == 0:
                    continue
                a0, dentro = self.indirizzo(m, self.par[ind], f.larghezza(ind))
                pred = e if dentro is None else self.AND(e, dentro)
                for j, x in enumerate(self.par[dato]):
                    self.emetti('LST', cse=False, a=a0, b=x, c=pred, mem=m, i=j)
        self.togli_inutili()
        return W

    def togli_inutili(self):
        """Toglie le istruzioni il cui valore non serve (costanti piegate, SET rimaste); i valori non cambiano nome."""
        W = self.w
        vivi = set()
        for _n, _w, xs in W.uscite:
            vivi.update(xs)
        for d in W.stato.values():
            vivi.update(d['next'])
        tieni = [False] * len(W.istr)
        for k in range(len(W.istr) - 1, -1, -1):
            d = W.istr[k]
            if d['nome'] == 'LST' or d['rd'] in vivi:
                tieni[k] = True
                vivi.update(d[c] for c in CAMPI_REG if c in d)
        nuove = [d for k, d in enumerate(W.istr) if tieni[k]]
        W.da_dove = [o for k, o in enumerate(W.da_dove) if tieni[k]]
        for j, d in enumerate(nuove):
            if d['rd'] is not None:
                W.origine[d['rd']] = ('istr', j)
        for k, d in enumerate(W.istr):
            if not tieni[k] and d['rd'] is not None:
                W.origine[d['rd']] = None                       # valore tolto
        W.istr = nuove


def legalizza(f):
    return Legalizza(f).esegui()
