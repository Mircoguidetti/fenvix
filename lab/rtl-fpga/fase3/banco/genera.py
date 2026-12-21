"""Programmi ISA v2 a caso, validi e densi, per il core RTL (fase 3, P4; PROGETTO-fase3.md §3).

Il generatore costruisce il programma già valido, ciclo per ciclo e core per core, tenendo conto delle regole strette
di ISA §2 punto 5 e §4: registri in volo (letture e scritture), un effetto in volo per registro, collegamenti del
toro e arrivi per ciclo, finestre delle LST per indirizzo, effetti entro VCPL, caselle degli XSEND una volta per
Vcycle, parti del banco (pipeline 0-1.791, rete 1.792-2.047). Il modello v2 lo ricontrolla comunque a ogni Vcycle.

Gli indirizzi di LLD/LST sono base + V[a] con `a` un registro costante (valore iniziale, mai scritto): così il
generatore conosce l'indirizzo senza simulare i valori. Gli altri operandi sono valori veri, che cambiano a ogni
Vcycle (ingressi a caso, catene di somme, prodotti, LUT con tabelle a caso).

La copertura (quante volte succede ogni cosa che il piano chiede) si conta qui, sul programma, ed è vera per ogni
Vcycle che il banco ha confrontato senza differenze (il programma è lo stesso a ogni Vcycle).
"""
import collections
import os
import random
import sys

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(os.path.dirname(QUI), 'modello'))
import isa as ISA  # noqa: E402
import modello_rif  # noqa: E402

R, RN = 2048, 256
RETE = R - RN                       # 1.792
TAB = ISA.leggi_tabella()
ISTR = ['SET', 'ADD', 'ADDC', 'SUB', 'SUBB', 'GETC', 'MUL', 'MULH', 'AND', 'OR', 'XOR', 'SHL', 'SHR', 'SRA', 'FSHR',
        'SLICE', 'SEQ', 'SLTU', 'SLTS', 'MUX', 'LUT', 'LLD', 'LST', 'SEND', 'XSEND']      # più NOP: 26
SORGENTI = {'ADD': 'ab', 'ADDC': 'abc', 'SUB': 'ab', 'SUBB': 'abc', 'GETC': 'a', 'MUL': 'ab', 'MULH': 'ab',
            'AND': 'ab', 'OR': 'ab', 'XOR': 'ab', 'SHL': 'a', 'SHR': 'a', 'SRA': 'a', 'FSHR': 'ab', 'SLICE': 'a',
            'SEQ': 'ab', 'SLTU': 'ab', 'SLTS': 'ab', 'MUX': 'cab', 'LUT': 'abcd', 'SEND': 'a', 'XSEND': 'a',
            'LLD': '', 'LST': 'bc', 'SET': ''}
BORDI = [0, 1, 2, 0x7FFF, 0x8000, 0x8001, 0xFFFE, 0xFFFF]

# registri riservati di ogni core
COSTANTI = list(range(1700, 1716))          # valori iniziali, mai scritti: indirizzi di LLD/LST
HOST_P = list(range(1716, 1740))            # scritti solo dall'host (ingressi, scambi), parte della pipeline
HOST_N = list(range(2040, 2048))            # scritti solo dall'host, parte della rete
LAVORO_P = list(range(0, 48)) + [1791, 1790, 1500, 1024]   # destinazioni della pipeline
LAVORO_N = [RETE, RETE + 1] + list(range(RETE + 2, RETE + 40))   # destinazioni dei SEND (1.792 sempre fra i primi)


class Copertura(collections.Counter):
    SOGLIA = 1000
    VOCI = ['NOP'] + ISTR + ['lettura a t+L', 'lettura a t+L+h+1', 'L-1 in volo nello stesso core',
                             'LLD a t+L dopo LST stesso indirizzo', 'collegamento x', 'collegamento y',
                             'giro del toro', 'r1791 scritto', 'r1791 letto', 'r1792 scritto', 'r1792 letto']

    def mancano(self):
        return {v: self[v] for v in self.VOCI if self[v] < self.SOGLIA}


class Generatore:
    def __init__(self, seme, NX, NY, L, W=64, vcpl=None, F=1, densita=0.9, xsend=True):
        self.rnd = random.Random(seme)
        self.NX, self.NY, self.L, self.W, self.F = NX, NY, L, W, F
        self.vcpl = vcpl or self.rnd.randint(4 * L, 6 * L + 120)
        self.densita = densita
        self.xsend = xsend
        self.cop = Copertura()
        self.scelta = [i for i in ISTR if xsend or i != 'XSEND'] + ['SEND'] * 3     # più SEND: rete e arrivi

    # ------------------------------------------------------------------------------------------------ programma
    def programma(self):
        rnd, L, V = self.rnd, self.L, self.vcpl
        NX, NY, F = self.NX, self.NY, self.F
        nc = NX * NY
        cores = [(f, c) for f in range(F) for c in range(nc)]
        # stato delle regole: per (fc, r): (primo ciclo in volo, ciclo da cui è visibile) dell'ultimo effetto
        volo = {}
        vis_esatto = {}                       # (fc, r) -> (ciclo visibile, 'p' o 'n') dell'ultimo effetto
        mem_lst = {}                          # (fc, indirizzo) -> ciclo di emissione dell'ultima LST
        link = set()                          # (ciclo, f, nodo, 'x'/'y')
        arrivi = set()                        # (ciclo, f, core)
        in_volo = collections.defaultdict(int)   # (fc, ciclo) -> effetti in volo in quel ciclo
        caselle = {}                          # (f, casella) -> fc che la scrive
        prog = {fc: [] for fc in cores}
        libero = {fc: 0 for fc in cores}      # primo ciclo in cui il core può emettere
        init = {}
        for fc in cores:
            vals = [rnd.choice([0, 1, 2, 3, 5, 8, 13, 21, 30, self.W - 1, self.W // 2]) for _ in COSTANTI]
            init[fc] = list(zip(COSTANTI, [v % self.W for v in vals]))
            init[fc] += [(r, rnd.choice(BORDI + [rnd.randrange(1 << 16)])) for r in rnd.sample(LAVORO_P, 12)]
        costante = {fc: dict(init[fc][:len(COSTANTI)]) for fc in cores}
        cop = collections.Counter()
        letture = []

        def leggibile(fc, r, t):
            x = volo.get((fc, r))
            return not (x and x[0] <= t < x[1])

        def scrivibile(fc, r, t):
            x = volo.get((fc, r))
            return not (x and x[1] > t)

        def scegli_sorgente(fc, t):
            # preferisce un valore che diventa visibile proprio adesso (lettura a t+L o a t+L+h+1)
            esatti = [(r, k) for (g, r), (v, k) in vis_esatto.items() if g == fc and v == t and leggibile(fc, r, t)]
            rete = [r for r, k in esatti if k == 'n']
            if rete and rnd.random() < 0.8:
                r = rnd.choice(rete)
            elif esatti and rnd.random() < 0.5:
                r = rnd.choice(esatti)[0]
            else:
                pool = LAVORO_P + LAVORO_N[:12] + HOST_P[:6] + HOST_N[:3] + COSTANTI[:4]
                for _ in range(20):
                    r = rnd.choice(pool)
                    if leggibile(fc, r, t):
                        break
                else:
                    return None
            letture.append(r)
            return r

        def conta_letture(fc, t):
            for r in letture:
                v = vis_esatto.get((fc, r))
                if v and v[0] == t:
                    cop['lettura a t+L' if v[1] == 'p' else 'lettura a t+L+h+1'] += 1
                if r == 1791:
                    cop['r1791 letto'] += 1
                if r == RETE:
                    cop['r1792 letto'] += 1

        def segna(fc, r, primo, visibile, tipo):
            volo[(fc, r)] = (primo, visibile)
            vis_esatto[(fc, r)] = (visibile, tipo)
            for c in range(primo, visibile):
                in_volo[(fc, c)] += 1
            if r == 1791:
                cop['r1791 scritto'] += 1
            if r == RETE:
                cop['r1792 scritto'] += 1

        def percorso(f, sorg, dest, t0):
            """collegamenti (ciclo, f, nodo, dir) e ciclo d'arrivo di un SEND che parte a t0 (ISA §4)."""
            x, y = sorg % NX, sorg // NX
            xd, yd = dest % NX, dest // NX
            c, usati, giro = t0, [], False
            for d, passi in (('x', (xd - x) % NX), ('y', (yd - y) % NY)):
                for _ in range(passi):
                    usati.append((c, f, y * NX + x, d))
                    if d == 'x':
                        giro |= x == NX - 1
                        x = (x + 1) % NX
                    else:
                        giro |= y == NY - 1
                        y = (y + 1) % NY
                    c += 1
            return usati, c, giro

        for t in range(V):
            for fc in cores:
                if libero[fc] > t:
                    continue
                if t + L > V or rnd.random() > self.densita:      # attesa (anche lunga)
                    n = 1 if rnd.random() < 0.7 else rnd.randint(2, 9)
                    n = min(n, V - t) if t < V else 1
                    prog[fc].append(('NOP', {'n': n}))
                    libero[fc] = t + n
                    cop['NOP'] += 1
                    continue
                fatto = False
                for _tentativo in range(6):
                    letture = []
                    pronta = any(g == fc and t0 + L == t for (g, _i), t0 in mem_lst.items())
                    if pronta and _tentativo == 0 and rnd.random() < 0.7:
                        nome = 'LLD'                  # LLD proprio a t+L dopo una LST
                    else:
                        nome = rnd.choice(self.scelta)
                    val = self._istruzione(fc, t, nome, scegli_sorgente, scrivibile, costante, mem_lst, segna,
                                           percorso, link, arrivi, caselle, cop, V)
                    if val is not None:
                        conta_letture(fc, t)          # dopo segna: un registro letto e riscritto ora non conta (per difetto)
                        prog[fc].append((nome, val))
                        cop[nome] += 1
                        fatto = True
                        break
                if not fatto:
                    prog[fc].append(('NOP', {'n': 1}))
                    cop['NOP'] += 1
                libero[fc] = t + 1
                if in_volo[(fc, t)] >= L - 1:
                    cop['L-1 in volo nello stesso core'] += 1
        # documento
        doc = {'isa': 2, 'F': F, 'NX': NX, 'NY': NY, 'R': R, 'Rn': RN, 'W': self.W, 'P': 4096, 'L': L, 'vcpl': V,
               'core': [], 'scambi': [], 'ingressi': {}}
        for fc in cores:
            doc['core'].append({'fpga': fc[0], 'core': fc[1], 'init': [list(x) for x in init[fc]],
                                'tabella': [rnd.randrange(1 << 16) for _ in range(32)]})
        # scambi: ogni casella scritta va a 1-2 registri dell'host di un core qualsiasi (stessa FPGA o un'altra)
        usati_host = set()
        for (f, cas), _fc in sorted(caselle.items()):
            dest = []
            for _ in range(rnd.randint(1, 2)):
                for _t in range(20):
                    g = rnd.choice(cores)
                    r = rnd.choice(HOST_P + HOST_N)
                    if (g, r) not in usati_host:
                        usati_host.add((g, r))
                        dest.append([g[0], g[1], r])
                        break
            doc['scambi'].append({'fpga': f, 'casella': cas, 'destinazioni': dest})
        # ingressi: 3 nomi da 16-40 bit su registri dell'host liberi
        self.ingressi = {}
        for i in range(3):
            w = rnd.choice([1, 16, 17, 32, 40])
            parole = []
            for _p in range((w + 15) // 16):
                posti = []
                for _t in range(20):
                    g = rnd.choice(cores)
                    r = rnd.choice(HOST_P + HOST_N)
                    if (g, r) not in usati_host:
                        usati_host.add((g, r))
                        posti.append([g[0], g[1], r])
                        break
                parole.append(posti)
            if all(parole):
                doc['ingressi'][f'in{i}'] = {'w': w, 'parole': parole}
                self.ingressi[f'in{i}'] = w
        istr = {fc: [ISA.codifica(TAB, n, **v) for n, v in prog[fc]] for fc in cores}
        p = modello_rif.Programma(doc, istr, TAB)
        self.ultima = cop
        return p

    def valori_ingressi(self):
        return {n: self.rnd.choice([0, (1 << w) - 1, self.rnd.randrange(1 << w)]) for n, w in self.ingressi.items()}

    # ------------------------------------------------------------------------------------------------ istruzione
    def _istruzione(self, fc, t, nome, sorg, scrivibile, costante, mem_lst, segna, percorso, link, arrivi, caselle,
                    cop, V):
        rnd, L = self.rnd, self.L
        f, c = fc
        val = {}
        for k in SORGENTI[nome]:
            r = sorg(fc, t)
            if r is None:
                return None
            val[k] = r
        if nome in ('SEND',):
            dests = list(range(self.NX * self.NY))
            rnd.shuffle(dests)
            for d in dests[:4]:
                usati, arr, giro = percorso(f, c, d, t + L)
                if arr + 1 > V or any(u in link for u in usati) or (arr, f, d) in arrivi:
                    continue
                cand = [r for r in LAVORO_N if scrivibile((f, d), r, t)]
                if not cand:
                    continue
                rd = RETE if (RETE in cand and rnd.random() < 0.25) else rnd.choice(cand)
                link.update(usati)
                arrivi.add((arr, f, d))
                segna((f, d), rd, t + 1, arr + 1, 'n')
                for u in usati:
                    cop['collegamento ' + u[3]] += 1
                if giro:
                    cop['giro del toro'] += 1
                val.update(core=d, rd=rd)
                return val
            return None
        if nome == 'XSEND':
            libere = [s for s in range(64) if (f, s) not in caselle]
            if not libere or t + L > V:
                return None
            s = rnd.choice(libere)
            caselle[(f, s)] = fc
            val['slot'] = s
            return val
        if nome in ('LLD', 'LST'):
            a = rnd.choice(COSTANTI)
            base_max = self.W - 1 - costante[fc][a]
            if base_max < 0:
                return None
            # LLD proprio a t+L dopo una LST dello stesso indirizzo, quando c'è
            if nome == 'LLD':
                pronte = [ind for (g, ind), t0 in mem_lst.items() if g == fc and t0 + L == t]
                pronte = [ind for ind in pronte if ind >= costante[fc][a]]
                if pronte and rnd.random() < 0.7:
                    ind = rnd.choice(pronte)
                    cop['LLD a t+L dopo LST stesso indirizzo'] += 1
                else:
                    ind = costante[fc][a] + rnd.randint(0, min(base_max, 7))
                t0 = mem_lst.get((fc, ind))
                if t0 is not None and t0 + 1 <= t < t0 + L:
                    return None
                base = ind - costante[fc][a]
            else:
                base = rnd.randint(0, min(base_max, 7))
                mem_lst[(fc, costante[fc][a] + base)] = t
            val['a'] = a
            val['base'] = base
            if nome == 'LST':
                return val
        if nome == 'SET':
            val['v'] = rnd.choice(BORDI + [rnd.randrange(1 << 16)])
        if nome in ('SHL', 'SHR', 'SRA', 'FSHR'):
            val['k'] = rnd.choice([0, 1, 15, rnd.randint(0, 15)])
        if nome == 'SLICE':
            w = rnd.randint(1, 16)
            val['lo'] = rnd.randint(0, 16 - w)
            val['w'] = w
        if nome == 'LUT':
            val['f'] = rnd.randrange(32)
        cand = [r for r in LAVORO_P if scrivibile(fc, r, t)]
        if not cand:
            return None
        rd = 1791 if (1791 in cand and rnd.random() < 0.08) else rnd.choice(cand)
        segna(fc, rd, t + 1, t + L, 'p')
        val['rd'] = rd
        return val
