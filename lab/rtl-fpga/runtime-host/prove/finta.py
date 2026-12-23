"""La macchina finta (PROGETTO-runtime.md §6): circuiti FNX-IR a caso, la loro mappa di posti a caso nel formato di ISA v4 §8, una
strada che li fa girare con l'interprete della fase 1, e il riferimento: l'interprete sul circuito di prima, che di posti non sa niente."""
import collections
import ctypes as C
import hashlib
import json
import os
import struct
import sys
import traceback

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [os.path.join(QUI, '..', '..', x) for x in ('fase1/fnxir', 'fase2/compilatore')]
import anticipa  # noqa: E402
import fnx  # noqa: E402
from interprete import Interprete  # noqa: E402
import lib  # noqa: E402

LARGHEZZE = [1, 2, 5, 8, 15, 16, 17, 31, 32, 33, 48, 63, 64, 65, 100]
P16 = lambda w: (w + 15) // 16
SP_MEM, SP_FUORI = 1 << 18, 3 << 18


# ---------------------------------------------------------------------------------------------- circuiti
def circuito(rnd):
    """Un circuito a caso, con tutte le operazioni. Gli indirizzi delle letture non dipendono dagli ingressi, quindi `anticipa` li
    può anticipare quasi tutti, anche in catena."""
    f = fnx.Fnx()
    f.nome, f.clock = 'c', 'clk'
    ing = [f.ingresso(f'i{j}', rnd.choice(LARGHEZZE)) for j in range(rnd.randint(0, 3))]
    reg = [f.registro(f'r{j}', w := rnd.choice(LARGHEZZE), rnd.getrandbits(w)) for j in range(rnd.randint(2, 7))]
    mem = [f.memoria(f'm{j}', rnd.choice(LARGHEZZE), rnd.choice([1, 2, 3, 5, 8, 16, 40]), f'm{j}') for j in range(rnd.randint(0, 3))]
    valori, sporchi = ing + reg, set(ing)       # sporchi: dipendono da un ingresso

    def op(nome, w, a, i=()):
        y = f.op(nome, w, a, i)
        if any(z in sporchi for z in (a[1:] if nome == 'memr' else a)):
            sporchi.add(y)
        return y

    def largo(x, w):
        """x portato a w bit"""
        wx = f.larghezze[x]
        if wx == w:
            return x
        if wx > w:
            return op('extract', w, [x], [rnd.randint(0, wx - w)])
        return op('concat', w, [op('const', w - wx, [], [0]), x])

    prendi = lambda pulito=False: rnd.choice([v for v in valori if not (pulito and v in sporchi)])
    due = ['add', 'sub', 'mul', 'and', 'or', 'xor', 'divu', 'divs', 'modu', 'mods']
    confronti = ['eq', 'ne', 'ult', 'ule', 'ugt', 'uge', 'slt', 'sle', 'sgt', 'sge']
    for _ in range(rnd.randint(6, 30)):
        if mem and rnd.random() < .35:
            m = rnd.choice(mem)
            valori.append(op('memr', f.mems[m]['larghezza'], [m, largo(prendi(True), rnd.choice([1, 2, 3, 4, 5, 40]))]))
            continue
        nome = rnd.choice(due + ['shl', 'shru', 'shrs'] + confronti + ['mux', 'concat', 'extract', 'repl', 'const'])
        pulito = rnd.random() < .6              # così anche gli indirizzi hanno coni profondi
        a, b = prendi(pulito), prendi(pulito)
        w = f.larghezze[a]
        if rnd.random() < .2:
            b = op('const', w, [], [rnd.choice([0, 1, (1 << w) - 1, 1 << (w - 1), rnd.getrandbits(w)])])
        if nome in due:
            y = op(nome, w, [a, largo(b, w)])
        elif nome in ('shl', 'shru', 'shrs'):
            y = op(nome, w, [a, largo(b, rnd.choice([3, 7, w]))])
        elif nome in confronti:
            y = op(nome, 1, [a, largo(b, w)])
        elif nome == 'mux':
            y = op('mux', w, [largo(prendi(pulito), 1), a, largo(b, w)])
        elif nome == 'concat':
            x = [a, b] + [prendi(pulito) for _ in range(rnd.choice([0, 0, 0, 1, 1, 4, 4, 30]))]
            y = op('concat', sum(f.larghezze[z] for z in x), x)
        elif nome == 'const':
            y = op('const', w, [], [rnd.getrandbits(w)])
        elif nome == 'repl' and w < 40:
            y = op('repl', 3 * w, [a])
        else:
            lo = rnd.randrange(w)
            y = op('extract', rnd.randint(1, w - lo), [a], [lo])
        valori.append(y)
    for r in reg:
        f.prossimo(r, largo(prendi(), f.larghezze[r]))
    for m in mem:
        for _ in range(rnd.randint(1, 3)):
            f.scrivi(m, largo(prendi(), 1), largo(prendi(), rnd.choice([1, 2, 3, 4])), largo(prendi(), f.mems[m]['larghezza']))
    for j in range(rnd.randint(0, 4)):
        f.uscita(f'o{j}', prendi())
    return fnx.leggi_testo(f.testo())


# ---------------------------------------------------------------------------------------------- mappa dei nomi
SEGNO, SENZA_COST = ('slt', 'sle', 'sgt', 'sge'), ('concat', 'repl')


def coni(f, nomi, rnd):
    """`derivati` di ISA v4 §8: il cono dell'indirizzo di ogni lettura anticipata, dal circuito PRIMA di anticipa."""
    fuori = []
    for i, D in nomi.items():
        nodi, dove = [], {}

        def arg(x, puo_k):
            if x in f.regs:
                return ['r', f.regs[x]['nome']]
            if x in nomi:
                return ['r', nomi[x]]
            op, w, args, interi = f.nodi[x]
            if op == 'const' and puo_k and rnd.random() < .5:
                return ['k', interi[0]]
            if x not in dove:
                e_k = [f.nodi.get(a, ' ')[0] == 'const' for a in args]
                uno = op in SEGNO and all(e_k)
                a = [arg(y, op not in SENZA_COST and not (uno and n)) for n, y in enumerate(args)]
                dove[x] = len(nodi)
                nodi.append([op, w, a, interi])
            return ['n', dove[x]]
        ind = arg(f.nodi[i][2][1], True)
        fuori.append(dict(registro=D, memoria=f.mems[f.nodi[i][2][0]]['nome'], nodi=nodi, indirizzo=ind))
    return fuori


class Chip:
    """Un circuito, la sua mappa di posti, il file del programma."""

    def __init__(self, rnd, alternata, f=None):
        self.f = f = f or circuito(rnd)
        self.g, self.nomi = g, nomi = anticipa.anticipa(f)
        self.alternata = alternata
        F, NC = rnd.randint(1, 3), rnd.choice([1, 2, 4])
        self.core = [(p, c) for p in range(F) for c in range(NC)]
        libero = collections.defaultdict(int)   # nella forma alternata un posto prende due registri, e il primo è pari

        def posto():
            p = rnd.choice(self.core)
            r = libero[p]
            libero[p] += 2 if alternata else rnd.choice([1, 1, 1, 2])
            return [*p, r]
        self.registri, self.pacchi = {}, {}
        larghi = {d['nome']: d['larghezza'] for d in g.regs.values()}
        liberi = [n for n in larghi if n not in nomi.values()]
        rnd.shuffle(liberi)
        pacchi = []
        while len(liberi) >= 2 and rnd.random() < .5:
            nome, bit = f'pacco{len(pacchi)}', rnd.randint(0, 3)
            for _ in range(rnd.randint(1, min(3, len(liberi)))):
                n = liberi.pop()
                self.pacchi[n] = dict(registro=nome, bit=bit, w=larghi[n])
                bit += larghi[n] + rnd.choice([0, 0, 1, 17])
            larghi[nome] = bit
            pacchi.append(nome)
        ordine = [n for n in larghi if n not in self.pacchi]
        rnd.shuffle(ordine)
        self.di_fuori = {}                      # (registro, parola) -> [(fpga, numero)]: copie che conosce solo la strada
        for n in ordine:
            pad = [posto() for _ in range(P16(larghi[n]))]
            copie = [[p if rnd.random() < .2 else posto() for p in pad] for _ in range(rnd.choice([0, 0, 1, 2]))]
            self.registri[n] = dict(w=larghi[n], padrone=pad, copie=copie)
            if alternata:
                for q in range(len(pad)):
                    self.di_fuori[n, q] = [(rnd.randrange(F), 1000 * len(self.di_fuori) + z) for z in range(rnd.choice([0, 0, 1, 2]))]
        self.uscite, per_valore = {}, {}
        for n, v in g.uscite:                   # due uscite dello stesso valore possono stare nello stesso posto (ISA §8)
            if v not in per_valore or rnd.random() < .3:
                per_valore[v] = [posto() for _ in range(P16(g.larghezze[v]))]
            self.uscite[n] = dict(w=g.larghezze[v], parole=per_valore[v])
        self.arriva = [rnd.random() < .75 for _ in self.uscite] if rnd.random() < .6 else [True] * len(self.uscite)
        base = collections.defaultdict(lambda: rnd.randint(0, 3))
        self.memorie = {}
        for d in g.mems.values():
            p, n = rnd.choice(self.core), P16(d['larghezza'])
            self.memorie[d['nome']] = dict(fpga=p[0], core=p[1], base=base[p], w=d['larghezza'], parole_per_voce=n, profondita=d['profondita'])
            base[p] += n * d['profondita'] + rnd.choice([0, 0, 3])
        self.ingressi = {n: w for _i, n, w in f.ingressi}
        # condizioni: i primi bit di alcune uscite, anche di quelle che non arrivano
        self.condizioni = rnd.sample(list(self.uscite), rnd.randint(0, len(self.uscite)))
        self.derivati = coni(f, nomi, rnd)
        self.doc = dict(isa=4, voli=1, F=F, NX=NC, NY=1, R=2048, Rn=256, Rnd=0, W=16384, P=4096, L=14, Cp=256, X=900, Q=2, vcpl=2000,
                        core=[], registri=self.registri, uscite=self.uscite, ingressi={n: {'w': w} for n, w in self.ingressi.items()},
                        memorie=self.memorie, pacchi=self.pacchi, derivati=self.derivati, condizioni=self.condizioni, lotti=[], nota=1.5)
        self.istruzioni = []
        for p, c in self.core:
            n = rnd.randint(0, 5)
            self.doc['core'].append(dict(fpga=p, core=c, Rd=0, init=[], cassetta=[], tabella=[0] * 32, inizio=len(self.istruzioni), lunghezza=n))
            self.istruzioni += [rnd.getrandbits(64) for _ in range(n)]

    def scrivi(self, nome):
        scrivi_file(nome, self.doc, self.istruzioni)

    def parola(self, uscite):
        return sum((uscite[n] & 1) << i for i, n in enumerate(self.condizioni))


def scrivi_file(nome, doc, istruzioni=()):
    dati = struct.pack(f'<{len(istruzioni)}Q', *istruzioni)
    with open(nome + '.fnxp.bin', 'wb') as o:
        o.write(dati)
    with open(nome + '.fnxp.json', 'w', encoding='utf-8') as o:
        json.dump(dict(doc, bin_sha256=hashlib.sha256(dati).hexdigest()), o)


# ---------------------------------------------------------------------------------------------- la strada
class Guasto(Exception):
    """la strada deve tornare questo codice"""


class Finta:
    """I posti di tutte le FPGA, e l'interprete che fa i cicli sul circuito dopo `anticipa`."""

    def __init__(self, chip, rnd, avviso=''):
        self.c, self.r = chip, rnd
        self.it = Interprete(chip.g)
        self.posti = {}                         # (fpga, indirizzo) -> valore. Un posto mai scritto non c'è: a chi lo legge va un numero a caso
        self.aperto = self.caricata = False
        self.j, self.fermi = 0, None
        self.chiamate, self.guasto_a, self.guasto = 0, 0, 0     # la chiamata numero guasto_a torna `guasto`
        self.quante = collections.Counter()     # chiamate per funzione
        self.cicli_chiesti = set()              # i k delle domande a `posto`
        self.testo_guasto = None                # al posto del solito testo
        self.errori = []                        # eccezioni nelle funzioni chiamate dal C: lì non fermano niente
        self.avviso = C.create_string_buffer(avviso.encode())
        self.anticipo = None                    # None: a caso
        self.lunghe = []                        # le N di ogni corsa
        self.corsa_rotta = None                 # una funzione al posto della corsa, che rompe le regole
        self.sporca = 0                         # accende questi bit nelle uscite date al banco
        self.parola_in_piu = 0
        self.reg = [(n, x, [chip.di_fuori.get((n, q), []) for q in range(len(x['padrone']))]) for n, x in chip.registri.items()]
        self.id_reg = {d['nome']: i for i, d in chip.g.regs.items()}
        self.id_mem = {d['nome']: i for i, d in chip.g.mems.items()}
        s = lib.Strada(x=None)
        for nome, tipo in lib.FUNZIONI.items():
            if nome in ('posto', 'fuori') and not chip.alternata or nome == 'arriva' and all(chip.arriva) or nome == 'avvisi' and not avviso:
                continue
            setattr(s, nome, tipo(self._sicura(nome)))
        self.strada = s

    def _sicura(self, nome):
        fa, torna_codice = getattr(self, '_' + nome), nome not in ('posto', 'fuori', 'arriva', 'avvisi')

        def f(_x, *a):
            try:
                if torna_codice:
                    self.chiamate += 1
                    self.quante[nome] += 1
                    if self.chiamate == self.guasto_a:
                        raise Guasto(self.guasto)
                return fa(*a) or 0
            except Guasto as e:
                testo = self.testo_guasto if self.testo_guasto is not None else f'guasto della strada in {nome}'.encode() + b'\0'
                C.memmove(a[-1], testo, len(testo))
                self.caricata = False           # dopo un errore lo stato non è noto: vale solo un caricamento
                return e.args[0]
            except BaseException:
                self.errori.append(traceback.format_exc())
                return lib.ESTRADA if torna_codice else 0
        return f

    def controlla(self):
        if self.errori:
            raise AssertionError('nella macchina finta:\n' + self.errori[0])

    # --- posti
    def _posto(self, f, c, r, k):
        assert (f, c) in self.c.core and r % 2 == 0, 'posto che non esiste'
        self.cicli_chiesti.add(k)
        return r | k & 1

    def fisico(self, p, k):
        return p[0], p[1] << 20 | (p[2] | k & 1 if self.c.alternata else p[2])

    @staticmethod
    def di_fuori(p, k):
        return p[0], SP_FUORI | 2 * p[1] + (k & 1)

    def _fuori(self, registro, q, k, out, quanti):
        x = self.reg[registro][2][q]
        for i, p in enumerate(x[:quanti]):
            out[i].fpga, out[i].indirizzo = self.di_fuori(p, k)
        return len(x)

    def _arriva(self, u):
        return self.c.arriva[u]

    def _avvisi(self):
        return C.addressof(self.avviso)

    # --- porta
    def _programma(self, doc, istr, n, err):
        assert doc and istr[:n] == self.c.istruzioni
        self.aperto = True

    def _carica(self, err):
        self.posti.clear()
        self.caricata, self.j, self.fermi = True, 0, None
        self.metti({n: d['init'] for d in self.c.g.regs.values() for n in [d['nome']]}, 0)
        for x in self.c.memorie.values():
            self.memoria(x, [0] * x['profondita'])

    def _leggi(self, f, a, d, n, err):
        assert self.caricata, 'lettura prima del caricamento'
        assert n > 0
        for i in range(n):
            assert (f, a + i) in self.posti, f'letto un posto che non ha un valore: {f} {a + i:#x}'
            d[i] = self.posti[f, a + i]

    def _scrivi(self, f, a, d, n, err):
        assert self.caricata, 'scrittura prima del caricamento'
        assert n > 0
        for i in range(n):
            assert (f, a + i) in self.posti, f'scritto un posto di nessuno: {f} {a + i:#x}'
            assert d[i] < 1 << 16, 'riporto o altro sopra i 16 bit'
            self.posti[f, a + i] = d[i]

    def _scrivi_ciclo(self, j, err):
        assert self.caricata, 'ciclo scritto prima del caricamento'
        self.j = j
        self.nomina()

    def _ingressi_fermi(self, val, err):
        assert self.caricata, 'ingressi scritti prima del caricamento'
        self.fermi = self.ingressi(val)

    # --- stato nei posti
    def riporto(self):
        return self.r.getrandbits(1) << 16

    def nomina(self):
        """dopo un cambio di ciclo ogni posto esiste, con un valore a caso"""
        for k in (self.j, self.j + 1):
            for _n, x, fuori in self.reg:
                for ps in [x['padrone'], *x['copie']]:
                    for p in ps:
                        self.posti[self.fisico(p, k)] = self.r.getrandbits(17)
                for ps in fuori:
                    for p in ps:
                        self.posti[self.di_fuori(p, k)] = self.r.getrandbits(16)
            for x in self.c.uscite.values():
                for p in x['parole']:
                    self.posti[self.fisico(p, k)] = self.r.getrandbits(17)

    def metti(self, regs, k, uscite=None):
        """i registri del ciclo k e le uscite di k - 1, in tutti i loro posti; il resto a caso"""
        self.j = k
        self.nomina()
        val = {n: v for n, v in regs.items() if n not in self.c.pacchi}
        for n, x in self.c.pacchi.items():
            val[x['registro']] = val.get(x['registro'], 0) | regs[n] << x['bit']
        for n, x, fuori in self.reg:
            for ps in [x['padrone'], *x['copie']]:
                for q, p in enumerate(ps):
                    self.posti[self.fisico(p, k)] = val[n] >> 16 * q & 0xffff
            for q, ps in enumerate(fuori):
                for p in ps:
                    self.posti[self.di_fuori(p, k)] = val[n] >> 16 * q & 0xffff
            for ps in [x['padrone'], *x['copie']]:                  # dopo: una copia può usare le parole del padrone
                for p in ps:
                    self.posti[self.fisico(p, k)] |= self.riporto()
        for n, v in (uscite or {}).items():
            for q, p in enumerate(self.c.uscite[n]['parole']):
                self.posti[self.fisico(p, k - 1)] = v >> 16 * q & 0xffff | self.riporto()

    def memoria(self, x, voci):
        a = x['core'] << 20 | SP_MEM | x['base']
        for i, v in enumerate(voci):
            for q in range(x['parole_per_voce']):
                self.posti[x['fpga'], a + i * x['parole_per_voce'] + q] = v >> 16 * q & 0xffff

    def prendi(self):
        """lo stato del chip, dai posti: ogni copia deve dire la stessa cosa"""
        val = {}
        for n, x, fuori in self.reg:
            v = 0
            for q, p in enumerate(x['padrone']):
                tutti = [self.posti[self.fisico(ps[q], self.j)] & 0xffff for ps in [x['padrone'], *x['copie']]]
                tutti += [self.posti[self.di_fuori(z, self.j)] for z in fuori[q]]
                assert len(set(tutti)) == 1, f'{n}: una copia della parola {q} non è aggiornata'
                v |= tutti[0] << 16 * q
            val[n] = v
        for n, x in self.c.pacchi.items():
            val[n] = val[x['registro']] >> x['bit'] & (1 << x['w']) - 1
        for n, i in self.id_reg.items():
            self.it.R[i] = val[n]
        for n, x in self.c.memorie.items():
            a, pv = x['core'] << 20 | SP_MEM | x['base'], x['parole_per_voce']
            self.it.M[self.id_mem[n]] = [sum(self.posti[x['fpga'], a + i * pv + q] << 16 * q for q in range(pv)) for i in range(x['profondita'])]

    # --- corsa
    def ingressi(self, val):
        o, p = {}, 0
        for n, w in self.c.ingressi.items():
            o[n] = lib.da_parole(val, lib.parole(w), p)
            assert o[n] >> w == 0
            p += lib.parole(w)
        return o

    def _corsa(self, corsa, fatti, err):
        assert self.caricata, 'corsa prima del caricamento'
        c, r = corsa.contents, self.r
        if self.corsa_rotta:
            return self.corsa_rotta(c, fatti)
        assert c.j0 == self.j and c.N >= 1
        self.lunghe.append(c.N)
        fine, nb = c.j0 + c.N, sum(lib.parole(w) for w in self.c.ingressi.values())
        self.prendi()
        coda, chiesti, da_dare = collections.deque(), c.j0, collections.deque()
        nu = sum(lib.parole(x['w']) for x, s in zip(self.c.uscite.values(), self.c.arriva) if s)

        def dai():
            k, u = da_dare.popleft()
            v, p = 0, 0
            for (n, x), s in zip(self.c.uscite.items(), self.c.arriva):
                if s:
                    v |= u[n] << 32 * p
                    p += lib.parole(x['w'])
            if c.uscite(c.n, k, lib.in_parole(v | self.sporca, nu), self.c.parola(u) | self.parola_in_piu):
                raise Guasto(lib.ESTRADA)
        k = c.j0
        while True:
            if not c.fermi:
                if c.reattivo:
                    while da_dare:
                        dai()
                avanti = 0 if c.reattivo else r.randint(0, 4) if self.anticipo is None else self.anticipo
                while chiesti <= min(k + avanti, fine - 1):
                    b = (lib.u32 * (nb + 1))(*[0xaaaaaaaa] * nb, 0xdeadbeef)
                    if c.gruppo(c.n, chiesti, b):
                        raise Guasto(lib.ESTRADA)
                    assert b[nb] == 0xdeadbeef
                    coda.append(self.ingressi(b))
                    chiesti += 1
                self.it.imposta(coda.popleft())
            else:
                assert self.fermi is not None or not self.c.ingressi, 'ingressi fermi mai scritti'
                self.it.imposta(self.fermi or {})
            u = self.it.valuta()
            self.it.fronte()
            da_dare.append((k, u))
            k += 1
            if k == fine or self.c.parola(u) & c.maschera:
                break
            while da_dare and r.random() < .5:
                dai()
        while da_dare:
            dai()
        self.metti({n: self.it.R[i] for n, i in self.id_reg.items()}, k, u)
        for n, x in self.c.memorie.items():
            self.memoria(x, self.it.M[self.id_mem[n]])
        if not c.fermi:
            self.fermi = None                   # una corsa a flusso usa lo stesso posto
        fatti[0] = k - c.j0


# ---------------------------------------------------------------------------------------------- il riferimento
class Riferimento:
    """L'interprete sul circuito di prima, e le stesse azioni per nome."""

    def __init__(self, chip):
        self.c = chip
        self.it = Interprete(chip.f)
        self.id_reg = {d['nome']: i for i, d in chip.f.regs.items()}
        self.id_mem = {d['nome']: i for i, d in chip.f.mems.items()}
        self.carica()

    def carica(self):
        self.j, self.uscite = 0, None
        for i, d in self.c.f.regs.items():
            self.it.R[i] = d['init']
        for i, d in self.c.f.mems.items():
            self.it.M[i] = [0] * d['profondita']

    def foto(self):
        return self.j, self.uscite, dict(self.it.R), {i: list(m) for i, m in self.it.M.items()}

    def rimetti(self, foto):
        self.j, self.uscite = foto[:2]
        self.it.R.update(foto[2])
        self.it.M.update({i: list(m) for i, m in foto[3].items()})

    def ciclo(self, ingressi):
        self.it.imposta(ingressi)
        self.uscite = self.it.valuta()
        self.it.fronte()
        self.j += 1
        return self.c.parola(self.uscite)

    def registro(self, n):
        """per nome: un registro del chip, un pacco, un derivato"""
        if n in self.id_reg:
            return self.it.R[self.id_reg[n]]
        dentro = [(m, x) for m, x in self.c.pacchi.items() if x['registro'] == n]
        if dentro:
            return sum(self.registro(m) << x['bit'] for m, x in dentro)
        return self.valore({v: k for k, v in self.c.nomi.items()}[n], {})

    def valore(self, i, fatti):
        """un nodo del circuito di prima, sullo stato di adesso (senza ingressi)"""
        f = self.c.f
        if i in f.regs:
            return self.it.R[i]
        if i not in fatti:
            op, w, a, interi = f.nodi[i]
            if op == 'memr':
                m, x = self.it.M[a[0]], self.valore(a[1], fatti)
                fatti[i] = m[x] if x < len(m) else 0
            else:
                fatti[i] = fnx.OPS[op][2](w, [f.larghezze[x] for x in a], [self.valore(x, fatti) for x in a], interi)
        return fatti[i]

    def deposita(self, cose):
        for n, voce, valori in cose:
            if n in self.id_mem:
                self.it.M[self.id_mem[n]][voce:voce + len(valori)] = valori
            elif n in self.id_reg:
                self.it.R[self.id_reg[n]] = valori[0]
            else:
                for m, x in self.c.pacchi.items():
                    if x['registro'] == n:
                        self.it.R[self.id_reg[m]] = valori[0] >> x['bit'] & (1 << x['w']) - 1
