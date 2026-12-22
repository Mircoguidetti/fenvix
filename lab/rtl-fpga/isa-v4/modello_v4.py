"""Modello Python di riferimento dell'ISA v4 (docs/rtl-fpga/isa-v4/ISA-v4.md): controlla che le regole del contratto
bastino, non la velocità. Ogni FPGA avanza per conto suo, un ciclo VERO alla volta; il tempo LOGICO (Vcycle j, ciclo t)
avanza solo quando i core emettono. Lo scambio ha ritardi a caso: chi non ha i dati si mette in pausa (§5).

Gli effetti già partiti arrivano nel tempo vero anche durante una pausa, come in una pipeline che continua a correre:
così la prova dice se la regola della pausa (§5.3) regge davvero, e non per costruzione.

Ogni regola stretta violata è un `ErroreV4`, mai un risultato sbagliato in silenzio.
"""
import os
import random
import sys
from collections import defaultdict

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(QUI, '..', 'fase2', 'motore'))
import isa as ISA                                                              # noqa: E402  (usato da fuori)

ISA.INTERVALLI.update({'u': (0, 1), 'posto': (0, 0x7FF)})
TABELLA = os.path.join(QUI, '..', '..', '..', 'docs', 'rtl-fpga', 'isa-v4', 'isa-v4.csv')
M16 = 0xFFFF
SENZA_RD = ('SEND', 'XSEND', 'LST', 'NOP')
SENZA_U = ('NOP', 'LST', 'LUT', 'XRCV')
FERMO, CORSA, SCOLO = 'fermo', 'corsa', 'scolo'


class ErroreV4(Exception):
    pass


def esige(cond, testo):
    if not cond:
        raise ErroreV4(testo)


def alu(nome, v, a, b, c, d, cc, ca, tab):
    """(valore, riporto) delle istruzioni che calcolano (ISA v2 §3, invariata)."""
    s16 = lambda x: x - 0x10000 if x & 0x8000 else x
    if nome == 'SET':
        return v['v'], 0
    if nome in ('ADD', 'ADDC'):
        s = a + b + (cc if nome == 'ADDC' else 0)
        return s & M16, s >> 16
    if nome in ('SUB', 'SUBB'):
        s = a - b - (cc if nome == 'SUBB' else 0)
        return s & M16, int(s < 0)
    if nome == 'LUT':
        t = tab[v['f']]
        return sum((t >> ((a >> i & 1) + 2 * (b >> i & 1) + 4 * (c >> i & 1) + 8 * (d >> i & 1)) & 1) << i
                   for i in range(16)), 0
    r = {'GETC': lambda: ca, 'MUL': lambda: a * b, 'MULH': lambda: a * b >> 16, 'AND': lambda: a & b,
         'OR': lambda: a | b, 'XOR': lambda: a ^ b, 'SHL': lambda: a << v['k'], 'SHR': lambda: a >> v['k'],
         'SRA': lambda: s16(a) >> v['k'], 'FSHR': lambda: (b << 16 | a) >> v['k'],
         'SLICE': lambda: a >> v['lo'] & (1 << v['w']) - 1, 'SEQ': lambda: int(a == b), 'SLTU': lambda: int(a < b),
         'SLTS': lambda: int(s16(a) < s16(b)), 'MUX': lambda: a if c & 1 else b}[nome]()
    return r & M16, 0


class Programma:
    """Programma controllato (ISA-v4 §2, §4, §5, §8). `doc` è il JSON, `istruzioni[(f, c)]` le parole da 64 bit."""

    def __init__(self, doc, istruzioni):
        self.tab = ISA.leggi_tabella(TABELLA)
        self.doc = doc
        for n in ('isa', 'voli', 'F', 'NX', 'NY', 'R', 'Rn', 'Rnd', 'W', 'P', 'L', 'Cp', 'X', 'Q', 'vcpl'):
            esige(type(doc.get(n)) is int, f'parametro {n} mancante o non intero')
            setattr(self, n, doc[n])
        esige(self.isa == 4, 'isa diverso da 4')
        esige(self.voli in (1, 2), 'voli fuori 1-2')
        esige(self.X >= 1 and self.Q >= 1 and self.L >= 1 and self.vcpl >= 1, 'X, Q, L e vcpl almeno 1')
        self.rete = self.R - self.Rn
        esige(self.Rnd % 2 == 0 and 0 <= self.Rnd <= self.Rn, 'Rnd dispari o fuori 0-Rn')
        self.hmax = self.NX + self.NY - 2                       # §5.3: durata minima di una pausa
        self.core, voci = {}, doc['core']
        for k in voci:
            fc = (k['fpga'], k['core'])
            esige(0 <= fc[0] < self.F and 0 <= fc[1] < self.NX * self.NY and fc not in self.core, f'core {fc}')
            esige(k['Rd'] % 2 == 0 and 0 <= k['Rd'] <= self.rete, f'core {fc}: Rd dispari o fuori misura')
            self.core[fc] = {'Rd': k['Rd'], 'init': [tuple(x) for x in k['init']], 'tabella': list(k['tabella']),
                             'cassetta': [tuple(x) for x in k.get('cassetta', [])]}
        # --- mappa dei nomi: posti di architettura (§2.4)
        self.registri, self.uscite, self.memorie, self.ingressi = (doc[x] for x in
                                                                   ('registri', 'uscite', 'memorie', 'ingressi'))
        self.posti_stato, self.posti_uscita = set(), set()      # nomi (f, c, r) dei registri
        for n, x in self.registri.items():
            for posto in [x['padrone']] + x['copie']:
                for p in posto:
                    self._nome_posto(p, n)
                    self.posti_stato.add(tuple(p))
        for n, x in self.uscite.items():
            for p in x['parole']:
                self._nome_posto(p, n)
                self.posti_uscita.add(tuple(p))
        self.costanti = {(f, c, r) for (f, c), k in self.core.items() for r, _v in k['init']
                         if (f, c, r) not in self.posti_stato}
        # --- istruzioni
        self.prog = {}
        invii, self.letture_cassetta = {}, defaultdict(list)
        for fc, k in self.core.items():
            t, out = 0, []
            parole = istruzioni.get(fc, [])
            esige(len(parole) <= self.P, f'core {fc}: più di P istruzioni')
            for w in parole:
                try:
                    nome, v = ISA.decodifica(self.tab, w)
                except ISA.ErroreISA as e:
                    raise ErroreV4(str(e)) from None
                self._statico(fc, k, t, nome, v, invii)
                if nome != 'NOP':
                    out.append((t, nome, v))
                t += v['n'] if nome == 'NOP' else 1
            esige(t <= self.vcpl, f'core {fc}: programma più lungo di VCPL')
            self.prog[fc] = dict((t, (nome, v)) for t, nome, v in out)
        self._lotti(doc['lotti'], invii)

    def _nome_posto(self, p, n):
        f, c, r = p
        esige((f, c) in self.core and 0 <= r < self.R, f'{n}: posto {p} inesistente')
        esige(not self.doppio(f, c, r) or r % 2 == 0, f'{n}: posto doppio {p} dispari (§2.4)')

    def doppio(self, f, c, r):
        """r sta in una zona doppia (§2.3)?"""
        if r >= self.rete:
            return r < self.rete + self.Rnd
        return r < self.core[(f, c)]['Rd']

    def fisico(self, f, c, r, j):
        """registro fisico del nome r nel periodo j (§2.3)."""
        return r ^ (j & 1) if self.doppio(f, c, r) else r

    def _statico(self, fc, k, t, nome, v, invii):
        dove = f'core {fc} ciclo {t} {nome}'
        for n in ISA.REGISTRI:
            esige(n not in v or v[n] < self.R, f'{dove}: registro fuori misura')
        u = v.get('u', 0)
        esige(self.voli == 2 or u == 0, f'{dove}: u = 1 con voli = 1')
        ultimo = self.voli == 1 or u == 1 or nome == 'LST'      # stadio finale di sicuro (§2.2)
        h = 0
        if nome == 'SEND':
            esige((fc[0], v['core']) in self.core, f'{dove}: core di arrivo inesistente')
            esige(v['rd'] >= self.rete, f'{dove}: SEND fuori dalla parte della rete')
            h = self.salti(fc[1], v['core']) + 1
            arr = (fc[0], v['core'], v['rd'])
        elif nome not in SENZA_RD:
            esige(v['rd'] < self.rete, f'{dove}: la pipeline scrive nella parte della rete')
            arr = fc + (v['rd'],)
        else:
            arr = None
        if ultimo:
            esige(t + self.L + h <= self.vcpl, f'{dove}: effetto dell\'ultimo stadio dopo la fine del periodo (§2.2)')
        if arr:                                                 # §2.5: effetti che non si possono buttare
            esige(arr not in self.costanti, f'{dove}: scrive la costante {arr}')
            base = arr[:2] + (arr[2] & ~1,) if self.doppio(*arr) else arr
            if base in self.posti_stato or base in self.posti_uscita:
                if self.voli == 2 and self.doppio(*arr):
                    # nome con la copia del Vcycle dell'istruzione: S(k+1) per lo stato, O(k) per le uscite
                    fase = (1 - u) if base in self.posti_stato else u
                    esige(arr[2] & 1 == fase, f'{dove}: scrive la copia sbagliata di {base} (§2.4)')
                elif self.voli == 1 and self.doppio(*arr):
                    esige(arr[2] & 1 == (base in self.posti_stato), f'{dove}: scrive la copia sbagliata di {base}')
                else:
                    esige(ultimo, f'{dove}: scrive il posto singolo {base} fuori dall\'ultimo stadio (§2.5)')
        if nome == 'XSEND':
            esige((fc[0], v['slot']) not in invii, f'{dove}: casella scritta due volte')
            invii[(fc[0], v['slot'])] = t + u * self.vcpl
        if nome == 'XRCV':
            esige(v['posto'] < self.Cp, f'{dove}: posto della cassetta fuori misura')
            self.letture_cassetta[fc + (v['posto'],)].append(t)

    def salti(self, a, b):
        return (b % self.NX - a % self.NX) % self.NX + (b // self.NX - a // self.NX) % self.NY

    def _lotti(self, lotti, invii):
        """§5.1 e §5.2: tabella dei lotti; ogni lotto ha un numero, l'indice nella lista."""
        self.lotti, posti, usate = lotti, set(), set()
        self.lotti_di = defaultdict(list)                       # (f, casella) -> [lotto]
        for i, x in enumerate(lotti):
            tipo, fine = x['tipo'], -1
            esige(tipo in ('stato', 'ingresso', 'uscita', 'fermata') and x['voci'], f'lotto {i} malformato')
            esige((x['da'] == 'host') == (tipo == 'ingresso') and (x['a'] == 'host') == (tipo == 'uscita'),
                  f'lotto {i}: capi sbagliati per il tipo {tipo}')
            for z in x['voci']:
                if tipo != 'ingresso':
                    cas = (x['da'], z['casella'])
                    esige(cas in invii, f'lotto {i}: casella {cas} mai scritta')
                    fine = max(fine, invii[cas] + self.L)
                    usate.add(cas)
                    esige(i not in self.lotti_di[cas], f'lotto {i}: casella ripetuta')
                    self.lotti_di[cas].append(i)
                for c, posto in z.get('posti', []):
                    y = (x['a'], c, posto)
                    esige((x['a'], c) in self.core and 0 <= posto < self.Cp and y not in posti, f'lotto {i}: posto {y}')
                    posti.add(y)
                    for t in self.letture_cassetta.get(y, ()):
                        esige(x['scadenza'] <= t, f'lotto {i}: scadenza dopo l\'XRCV del ciclo {t} (§5.2)')
            x['fine_invio'] = fine
            if tipo in ('stato', 'ingresso'):
                esige(0 <= x['scadenza'] < self.vcpl, f'lotto {i}: scadenza fuori dal periodo')
            if tipo == 'stato':
                esige(x['da'] != x['a'], f'lotto {i}: stessa FPGA')
                esige(fine + self.X <= self.vcpl + x['scadenza'], f'lotto {i}: scadenza prima dell\'arrivo (§5.4)')
            if tipo == 'fermata':
                esige(len(x['voci']) == 1, f'lotto {i}: la fermata ha una parola sola')
                esige(fine + self.X <= self.voli * self.vcpl, f'lotto {i}: la fermata arriva dopo la fine del Vcycle')
        esige(set(invii) == usate, 'casella scritta ma in nessun lotto')
        esige(set(self.letture_cassetta) <= posti, 'XRCV di un posto che nessun lotto riempie')
        f = [x['a'] for x in lotti if x['tipo'] == 'fermata']
        esige(not f or sorted(f) == list(range(self.F)), 'la fermata va a ogni FPGA, una volta')
        usc = [x['fine_invio'] for x in lotti if x['tipo'] == 'uscita']
        ing = [x['scadenza'] for x in lotti if x['tipo'] == 'ingresso']
        # §5.5: un host che calcola gli ingressi di k+1 dalle uscite di k non blocca la macchina
        self.reattivo = not usc or not ing or max(usc) + self.X <= self.vcpl + min(ing)


class Fpga:
    def __init__(self, m, f):
        self.m, self.f, p = m, f, m.p
        self.nuclei = [c for (g, c) in p.core if g == f]
        self.V = {c: [0] * p.R for c in self.nuclei}
        self.C = {c: [0] * p.R for c in self.nuclei}
        self.M = {c: [0] * p.W for c in self.nuclei}
        self.K = {c: [[0, 0] for _ in range(p.Cp)] for c in self.nuclei}        # cassetta: due copie per posto
        for c in self.nuclei:
            for r, v in p.core[(f, c)]['init']:
                self.V[c][r] = v
            for posto, v in p.core[(f, c)]['cassetta']:
                self.K[c][posto][0] = v
        self.j = 0                                              # Vcycle nello stadio 0 (o il prossimo, da fermo)
        self.stato, self.pausa, self.pause = FERMO, 0, 0
        self.effetti = defaultdict(list)                        # ciclo vero -> effetti visibili da quel ciclo
        self.arrivi_lotti = [i for i, x in enumerate(p.lotti) if x['a'] == f]
        self.attese = defaultdict(list)                         # ciclo -> lotti da aspettare prima di emettere
        for i in self.arrivi_lotti:
            if p.lotti[i]['tipo'] != 'fermata':
                self.attese[p.lotti[i]['scadenza']].append(i)
        self.fermata = [i for i in self.arrivi_lotti if p.lotti[i]['tipo'] == 'fermata']
        self.primo_xsend = {}                                   # lotto -> cicli del periodo dei suoi XSEND
        for i, x in enumerate(p.lotti):
            if x['da'] == f:
                cas = {z['casella'] for z in x['voci']}
                self.primo_xsend[i] = {t for c in self.nuclei for t, (n, v) in p.prog[(f, c)].items()
                                       if n == 'XSEND' and v['slot'] in cas}

    def avvia(self):
        self.t, self.stato, self.pausa = 0, CORSA, 0
        self.j0 = self.j
        self.volo, self.mvolo = {}, {}                          # (c, fisico) -> (emesso, si vede da), cicli logici
        self.colleg, self.arrivi = {}, {}                       # tempo vero: (n, nodo, direzione); (n, core)
        self.fermate = {}                                       # Vcycle -> parola della fermata
        self.fatto = {i: (self.j0 - 1) for i in self.arrivi_lotti}   # ultimo Vcycle consegnato di ogni lotto
        for i in self.arrivi_lotti:
            if self.m.p.lotti[i]['tipo'] == 'ingresso' and self.m.fermi:
                self.fatto[i] = float('inf')

    # ---- consegne (§5.1, §5.2)
    def puo_accettare(self, i, k):
        """la copia che il lotto riempie non serve più a nessuno? (§5.2, apertura)"""
        tipo = self.m.p.lotti[i]['tipo']
        if tipo == 'stato':
            return self.j >= k
        if tipo == 'ingresso':
            return self.j >= k - 1
        return self.j >= k + self.m.p.voli - 2

    def consegna(self, i, k, valori):
        x = self.m.p.lotti[i]
        esige(k == self.fatto[i] + 1, f'lotto {i}: numero {k} fuori ordine')
        if x['tipo'] == 'fermata':
            self.fermate[k] = valori[0]
        else:
            serve = k + 1 if x['tipo'] == 'stato' else k        # Vcycle che legge questi valori
            for z, val in zip(x['voci'], valori):
                for c, posto in z['posti']:
                    self.K[c][posto][serve & 1] = val
        self.fatto[i] = k

    def _manca(self, i):
        """il lotto che serve al periodo j non c'è ancora?"""
        serve = self.j - 1 if self.m.p.lotti[i]['tipo'] == 'stato' else self.j
        return self.fatto[i] < serve

    # ---- un ciclo vero
    def passo(self, n):
        for e in self.effetti.pop(n, ()):
            self._applica(e)
        if self.stato == SCOLO:
            self._scolo()
        if self.stato != CORSA:
            return
        if self.pausa:
            self.pausa -= 1
            return
        p = self.m.p
        if self.t == p.vcpl:                                    # fine del periodo (§2.6)
            fatto = self.j - (p.voli - 1)                       # Vcycle che si chiude adesso
            if fatto >= self.j0:
                if self.fermata and self.fatto[self.fermata[0]] < fatto:
                    return self._pausa()
                ferma = self.fermata and self.fermate[fatto] & self.m.maschera
                if ferma or fatto - self.j0 + 1 == self.m.N:
                    if p.voli == 1:
                        self.j += 1
                    self.stato = SCOLO
                    return
            self.j += 1
            self.t = 0
        if any(self._manca(i) for i in self.attese.get(self.t, ())) or self._pieno():
            return self._pausa()
        if self.m.pause_a_caso and self.m.rnd.random() < self.m.pause_a_caso:
            return self._pausa()
        self._emetti(n)
        self.t += 1

    def _pausa(self):
        self.pausa = max(self.m.p.hmax, 1) - 1                  # questo ciclo vero è già il primo della pausa
        self.pause += 1

    def _pieno(self):
        """il trasporto ha già Q lotti non accettati di un lotto che sta per partire (§5.4)?"""
        return any(self.t in cicli and self.m.in_viaggio(i) >= self.m.p.Q for i, cicli in self.primo_xsend.items())

    def _scolo(self):
        p = self.m.p
        if self.effetti:
            return
        if p.voli == 1 and any(self.fatto[i] < self.j - 1 for i in self.arrivi_lotti if p.lotti[i]['tipo'] == 'stato'):
            return
        self.stato = FERMO

    def _applica(self, e):
        tipo, c, chi, val = e
        if tipo == 'r':
            self.V[c][chi], self.C[c][chi] = val
        elif tipo == 'm':
            self.M[c][chi] = val
        else:
            self.m.parte(self.f, chi, *val)

    def _emetti(self, n):
        p = self.m.p
        T = self.j * p.vcpl + self.t                            # tempo logico
        for c in self.nuclei:
            ist = p.prog[(self.f, c)].get(self.t)
            if ist is None:
                continue
            nome, v = ist
            u = v.get('u', 0)
            ultimo = u or (nome == 'LST' and p.voli == 2)
            if ultimo and self.j == self.j0:                    # §2.6: primo periodo della corsa
                continue
            self._esegui(n, T, c, nome, v, self.j - u)

    def _esegui(self, n, T, c, nome, v, k):
        p, f, L, j = self.m.p, self.f, self.m.p.L, self.j
        dove = f'FPGA {f} core {c} Vcycle {k} periodo {j} ciclo {self.t} {nome} {v}'

        def leggi(campo):
            if campo not in v:
                return 0, 0
            r = p.fisico(f, c, v[campo], j)
            da, a = self.volo.get((c, r), (-1, -1))             # al ciclo di emissione si legge ancora il vecchio
            esige(not da < T < a, f'{dove}: legge r{r} con una scrittura in volo')
            return self.V[c][r], self.C[c][r]

        def scrivi(core, r, val, dopo):
            r = p.fisico(f, core, r, j)
            esige(self.volo.get((core, r), (-1, -1))[1] <= T, f'{dove}: due effetti in volo su r{r} del core {core}')
            self.volo[(core, r)] = (T, T + dopo)
            self.effetti[n + dopo].append(('r', core, r, val))
        (a, ca), (b, _), (cv, cc), (d, _) = (leggi(x) for x in 'abcd')
        if nome == 'LLD':
            ind = v['base'] + a
            esige(ind < p.W, f'{dove}: indirizzo {ind} fuori dalla memoria')
            esige(self.mvolo.get((c, ind), -1) <= T, f'{dove}: LLD con una LST in volo')
            scrivi(c, v['rd'], (self.M[c][ind], 0), L)
        elif nome == 'LST':
            ind = v['base'] + a
            esige(ind < p.W, f'{dove}: indirizzo {ind} fuori dalla memoria')
            self.mvolo[(c, ind)] = T + L
            if cv & 1:
                self.effetti[n + L].append(('m', c, ind, b))
        elif nome == 'XSEND':
            self.effetti[n + L].append(('x', c, v['slot'], (k, a)))
        elif nome == 'XRCV':
            for i in self.arrivi_lotti:
                if any([c, v['posto']] == list(q) for z in p.lotti[i]['voci'] for q in z.get('posti', [])):
                    esige(not self._manca(i), f'{dove}: posto letto prima della consegna')
            scrivi(c, v['rd'], (self.K[c][v['posto']][j & 1], 0), L)
        elif nome == 'SEND':
            x, y, q = c % p.NX, c // p.NX, n + L
            for dire, passi, m in (('x', (v['core'] % p.NX - x) % p.NX, p.NX),
                                   ('y', (v['core'] // p.NX - y) % p.NY, p.NY)):
                for _ in range(passi):
                    esige(self.colleg.setdefault((q, y * p.NX + x, dire), dove) is dove, f'{dove}: scontro sulla rete')
                    x, y = ((x + 1) % m, y) if dire == 'x' else (x, (y + 1) % m)
                    q += 1
            esige(self.arrivi.setdefault((q, v['core']), dove) is dove, f'{dove}: due arrivi insieme')
            scrivi(v['core'], v['rd'], (a, 0), q + 1 - n)
        else:
            scrivi(c, v['rd'], alu(nome, v, a, b, cv, d, cc, ca, p.core[(f, c)]['tabella']), L)


class Macchina:
    """F FPGA, il trasporto e l'host. `corsa` fa N Vcycle (§2.6) e torna quando tutte le FPGA sono ferme."""

    def __init__(self, prog, seme=0, ritardo=(1, 1), pause_a_caso=0.0):
        self.p, self.rnd, self.ritardo, self.pause_a_caso = prog, random.Random(seme), ritardo, pause_a_caso
        self.fpga = [Fpga(self, f) for f in range(prog.F)]
        self.n, self.corsa_n, self.viaggio = 0, 0, defaultdict(list)      # lotto -> [(arrivo, corsa, k, valori)]

    @property
    def j(self):
        esige(len({x.j for x in self.fpga}) == 1 and all(x.stato == FERMO for x in self.fpga), 'FPGA non ferme insieme')
        return self.fpga[0].j

    # ---- trasporto (§5.1): un lotto parte quando ha tutte le parole del suo Vcycle; ordine tenuto lotto per lotto
    def parte(self, f, casella, k, val):
        for i in self.p.lotti_di[(f, casella)]:
            x = self.raccolta.setdefault((i, k), {})
            esige(casella not in x, f'casella {casella} scritta due volte nel Vcycle {k}')
            x[casella] = val
            if len(x) == len(self.p.lotti[i]['voci']):
                del self.raccolta[(i, k)]
                self.spedisci(i, k, [x[z['casella']] for z in self.p.lotti[i]['voci']])

    def spedisci(self, i, k, valori):
        coda = self.viaggio[i]
        quando = self.n + self.rnd.randint(*self.ritardo)
        coda.append((max(quando, coda[-1][0] if coda else 0), self.corsa_n, k, valori))

    def in_viaggio(self, i):
        return sum(x[1] == self.corsa_n for x in self.viaggio[i])

    def _trasporta(self):
        for i, coda in self.viaggio.items():
            x = self.p.lotti[i]
            while coda and coda[0][0] <= self.n:
                _q, corsa, k, valori = coda[0]
                if corsa != self.corsa_n:                       # §5.6: lotto di una corsa finita, si butta
                    coda.pop(0)
                    continue
                if x['a'] == 'host':
                    self.uscite.setdefault(k, {}).update((tuple(z['uscita']), v) for z, v in zip(x['voci'], valori))
                    self.mancano_uscite[k] = self.mancano_uscite.get(k, self.n_uscite) - 1
                else:
                    g = self.fpga[x['a']]
                    if g.stato == FERMO or not g.puo_accettare(i, k):
                        break
                    g.consegna(i, k, valori)
                coda.pop(0)

    # ---- corsa (§2.6)
    def corsa(self, N, ingressi=None, maschera=0, reattivo=None):
        """ingressi: funzione Vcycle -> {nome: valore} (a flusso) oppure None (restano fermi). reattivo: funzione
        (Vcycle, uscite del Vcycle prima) -> ingressi. Torna {Vcycle: {(uscita, parola): valore}} dei Vcycle fatti."""
        p, j0 = self.p, self.j
        esige(N >= 1, 'corsa di 0 Vcycle')
        esige(reattivo is None or p.reattivo or N == 1, 'host reattivo con un programma che non lo regge (§5.5)')
        self.N, self.maschera, self.fermi = N, maschera, ingressi is None and reattivo is None
        self.corsa_n += 1
        self.uscite, self.mancano_uscite, self.raccolta = {}, {}, {}
        self.n_uscite = sum(x['tipo'] == 'uscita' for x in p.lotti)
        for g in self.fpga:
            g.avvia()
        prossimo, fermo_da, prima = j0, 0, None
        while any(g.stato != FERMO for g in self.fpga):
            # l'host dà gli ingressi da j0 a j0 + N compreso: l'ultimo gruppo serve al Vcycle buttato (§2.6)
            while not self.fermi and prossimo <= j0 + N * (p.voli - 1) + (N - 1) * (2 - p.voli):
                if prossimo == j0 + N:                          # gruppo in più: qualunque valore (§5.5)
                    val = {q: self.rnd.getrandbits(x['w']) for q, x in p.ingressi.items()}
                elif reattivo and prossimo > j0:
                    if self.mancano_uscite.get(prossimo - 1, self.n_uscite):
                        break
                    val = reattivo(prossimo, self.uscite.get(prossimo - 1, {}))
                else:
                    val = (reattivo(prossimo, None) if reattivo else ingressi(prossimo))
                for i, x in enumerate(p.lotti):
                    if x['tipo'] == 'ingresso':
                        self.spedisci(i, prossimo, [val[z['ingresso'][0]] >> 16 * z['ingresso'][1] & M16
                                                    for z in x['voci']])
                prossimo += 1
            self._trasporta()
            for g in self.fpga:
                g.passo(self.n)
            self.n += 1
            ora = tuple((g.stato, g.j, g.t) for g in self.fpga)
            fermo_da = fermo_da + 1 if ora == prima else 0
            prima = ora
            esige(fermo_da < 50 * (self.ritardo[1] + p.L + p.hmax + p.vcpl + 10), f'macchina bloccata: {ora}')
        fine = self.j
        while any(self.in_viaggio(i) for i, x in enumerate(p.lotti) if x['tipo'] == 'uscita'):
            self._trasporta()
            self.n += 1
        return {k: v for k, v in self.uscite.items() if k < fine}          # §5.5: le altre sono del Vcycle buttato

    # ---- porta dell'host a motore fermo (§6)
    def _posto(self, f, c, r, fase):
        return r | (fase & 1) if self.p.doppio(f, c, r) else r

    def leggi_registro(self, nome, copia=None):
        x = self.p.registri[nome]
        return self._valore(x['padrone'] if copia is None else x['copie'][copia], self.j)

    def leggi_uscita(self, nome):
        return self._valore(self.p.uscite[nome]['parole'], self.j - 1)

    def _valore(self, posti, fase):
        return sum(self.fpga[f].V[c][self._posto(f, c, r, fase)] << 16 * i for i, (f, c, r) in enumerate(posti))

    def scrivi_registro(self, nome, val):
        """§6.3: padrone, copie e cassette, tutti nella copia di j."""
        x, j = self.p.registri[nome], self.j
        for posti in [x['padrone']] + x['copie']:
            for i, (f, c, r) in enumerate(posti):
                q = self._posto(f, c, r, j)
                self.fpga[f].V[c][q], self.fpga[f].C[c][q] = val >> 16 * i & M16, 0
        for i, f, c, posto in x['cassette']:
            self.fpga[f].K[c][posto][j & 1] = val >> 16 * i & M16

    def scrivi_ingressi_fermi(self, valori):
        """§5.5: per una corsa a ingressi fermi l'host scrive tutte e due le copie."""
        self.j
        for x in self.p.lotti:
            if x['tipo'] == 'ingresso':
                for z in x['voci']:
                    for c, posto in z['posti']:
                        w = valori[z['ingresso'][0]] >> 16 * z['ingresso'][1] & M16
                        self.fpga[x['a']].K[c][posto][:] = [w, w]

    def leggi_memoria(self, nome):
        x = self.p.memorie[nome]
        return self.fpga[x['fpga']].M[x['core']][x['base']:x['base'] + x['profondita']]

    def fotografia(self):
        """§6.4: il numero del prossimo Vcycle, i registri per nome e le memorie. Niente altro."""
        return {'j': self.j, 'registri': {n: self.leggi_registro(n) for n in self.p.registri},
                'memorie': {n: list(self.leggi_memoria(n)) for n in self.p.memorie}}

    def ripristina(self, foto):
        self.j
        for g in self.fpga:
            g.j = foto['j']
        for n, v in foto['registri'].items():
            self.scrivi_registro(n, v)
        for n, v in foto['memorie'].items():
            x = self.p.memorie[n]
            self.fpga[x['fpga']].M[x['core']][x['base']:x['base'] + x['profondita']] = v

    def avvelena(self):
        """prova della regola §2.5: da fermo ogni registro che non è una costante né un posto di stato nella copia di
        j si può riempire a caso, e ogni copia di cassetta di j + 1 anche, senza cambiare niente."""
        j, p = self.j, self.p
        salvi = {(f, c, self._posto(f, c, r, j)) for f, c, r in p.posti_stato} | p.costanti
        for g in self.fpga:
            for c in g.nuclei:
                for r in range(p.R):
                    if (g.f, c, r) not in salvi:
                        g.V[c][r], g.C[c][r] = self.rnd.getrandbits(16), self.rnd.getrandbits(1)
                for posto in g.K[c]:
                    posto[(j + 1) & 1] = self.rnd.getrandbits(16)
