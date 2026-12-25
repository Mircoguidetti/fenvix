"""Interprete di riferimento per i programmi con la corsia (`isa` = 5, docs/rtl-fpga/corsia-v4/CORSIA-v4.md).

Estende da fuori `isa-v4/modello_v4.py`: core normali, lotti, cassette, pause e host restano quelli. Il modulo della v4 si carica qui in una
copia privata (`MV`), così le classi nuove prendono il posto di quelle vecchie solo per chi passa da questo file.

La corsia sta nella mappa dei core con il numero NX * NY: 4.096 registri, niente memoria, niente cassetta. I 13 controlli si fanno prima di
partire (`corsia_isa.controlla` e `leggi_corsie`, errori `Errore` con il numero del controllo). Quelli da K4 a K12 l'interprete li rifà anche
mentre gira, scritti a parte (`regola`), guardando quello che succede davvero e non il programma.

    p = Programma.da_file('NOME')            # NOME.fnxp.json, NOME.fnxp.bin, NOME.fnxc.bin
    m = Macchina(p); m.scrivi_ingressi_fermi({...}); m.corsa(100); m.leggi_registro('pc')
"""
import hashlib
import importlib.util
import json
import os
import sys
import types
from collections import defaultdict

QUI = os.path.dirname(os.path.abspath(__file__))
LAB = os.path.join(QUI, '..')
PROVA = os.path.join(LAB, '..', '..', 'docs', 'rtl-fpga', 'corsia-v4', 'prova')


def copia_privata(percorso, nome):
    """il modulo in `percorso` caricato a parte: chi lo importa con il suo nome non vede i cambi fatti qui"""
    spec = importlib.util.spec_from_file_location(nome, percorso)
    m = sys.modules[nome] = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(m)
    return m


MV = copia_privata(os.path.join(LAB, 'isa-v4', 'modello_v4.py'), 'modello_v4_per_corsia')
K = copia_privata(os.path.join(PROVA, 'corsia_isa.py'), 'corsia_isa_v5')
RIF = copia_privata(os.path.join(LAB, 'fase3', 'modello', 'modello_rif.py'), 'modello_rif_per_corsia')      # solo per leggere i file v2/v4
ISA, ErroreV4, Errore, SOMME = MV.ISA, MV.ErroreV4, K.Errore, K.SOMME
TAB, TAB4 = K.leggi_tabella(), ISA.leggi_tabella(MV.TABELLA)


def regola(cond, num, testo):
    """un controllo fatto mentre il programma gira; P4 lo cambia per segnare tutte le violazioni invece di fermarsi alla prima"""
    if not cond:
        raise Errore(num, testo)


def solo_interi(x, dove='documento'):
    """K13: la v4 guarda solo gli intervalli, e 7.5 le andrebbe bene"""
    K.esige(type(x) not in (float, bool), 13, f'{dove}: {x} non è un numero intero')
    for k, y in x.items() if type(x) is dict else enumerate(x) if type(x) in (list, tuple) else ():
        solo_interi(y, f'{dove}, {k}')


class Programma(MV.Programma):
    """`dati`: i byte di NOME.fnxc.bin. `senza`: controlli K da non fare prima di partire, solo per le prove (None: tutti)."""

    VERSIONE = 5

    def __init__(self, doc, istruzioni, dati=b'', senza=(), images=False):
        self.dati, self.senza, self.istruzioni = dati, senza, istruzioni
        super().__init__(doc, istruzioni, images)

    def _come_questo(self, doc):
        return type(self)(doc, self.istruzioni, self.dati, self.senza, images=True)

    @classmethod
    def da_file(cls, nome, images=False):
        try:
            doc, istruzioni = RIF.Programma.da_file.__func__(lambda doc, ist, _tab: (doc, ist), nome)
            with open(nome + '.fnxc.bin', 'rb') as f:
                dati = f.read()
        except (RIF.ErroreModello, OSError) as e:
            raise ErroreV4(f'file del programma: {e}') from None
        return cls(doc, istruzioni, dati, images=images)

    def _leggi(self, doc, istruzioni):
        for n in ('isa', 'voli', 'F', 'NX', 'NY', 'L', 'Lf', 'Sc', 'Pc', 'vcpl', 'R', 'Rn', 'Rnd'):
            K.esige(type(doc.get(n)) is int, 1, f'parametro {n} mancante o non intero')
        self.base, self.Lf, self.Sc, self.Pc = doc['NX'] * doc['NY'], doc['Lf'], doc['Sc'], doc['Pc']
        solo_interi(doc)
        MV.esige(1 <= doc['F'] <= 8, 'F fuori dai limiti (ISA v4 §1)')
        MV.esige(set(istruzioni) <= {(k['fpga'], k['core']) for k in doc['core']}, 'istruzioni per un core che non c\'è')
        self.corsie = {c['fpga']: c for c in K.leggi_corsie(doc['corsie'], self.dati, doc['corsia_sha256'], doc['F'])}      # K13
        self._controlli(doc, istruzioni)                        # K1-K12
        self.veloci = {}                                        # f -> {ciclo: [(posto, nome, campi)]}
        for f, c in self.corsie.items():
            per_ciclo = self.veloci[f] = defaultdict(list)
            for s, parole in enumerate(c['posti']):
                for t, nome, v in K.srotola([K.decodifica(TAB, w) for w in parole])[0]:
                    per_ciclo[t].append((s, nome, v))
        super()._leggi({**doc, 'isa': 4}, istruzioni)           # tutti i controlli della v4, con la corsia nella mappa dei core
        self.isa, self.doc = 5, doc
        for f in self.corsie:
            self.core[(f, self.base)]['init'] = []              # serviva per le costanti; i valori li mette `Fpga`
            self.prog[(f, self.base)] = {t: (nome, v) for t, ii in self.veloci[f].items() for _s, nome, v in ii if nome == 'XSEND'}
        self.pausa_minima = {f: K.pausa_minima(self.NX, self.NY, self.L, self.Lf, self.Sc) if f in self.corsie else max(self.hmax, 1)
                             for f in range(self.F)}            # CORSIA §6

    def _controlli(self, doc, istruzioni):
        if self.senza is None:
            return
        stato = {tuple(p) for x in doc['registri'].values() for posti in (x['padrone'], *x['copie']) for p in posti}
        costanti = lambda f, c, init: {r for r, _v in init if (f, c, r) not in stato}
        for f in range(doc['F']):
            core = {}
            for k in (k for k in doc['core'] if k['fpga'] == f):
                try:
                    ist = [ISA.decodifica(TAB4, w) for w in istruzioni.get((f, k['core']), [])]
                except ISA.ErroreISA as e:
                    raise ErroreV4(str(e)) from None
                core[k['core']] = {'Rd': k['Rd'], 'costanti': costanti(f, k['core'], k['init']), 'istruzioni': ist}
            c = self.corsie.get(f)
            K.controlla(TAB, doc, c and {'costanti': costanti(f, self.base, c['init']), 'posti': c['posti']}, core, self.senza)

    def controlla_circuito(self, reg21):
        """K1, seconda parte: `reg21[f]` è il registro 21 letto dalla macchina f (CORSIA §8); conta solo dove c'è una corsia"""
        for f in self.corsie:
            K.controlla_circuito(self.doc, reg21[f])

    # ---- la corsia nei controlli della v4
    def _nome_posti(self, posti, n, w, insieme, occupati):
        MV.esige(len(posti) == MV.parole_di(w), f'{n}: {len(posti)} parole per {w} bit')
        for f, c, r in posti:
            if c != self.base:
                super()._nome_posti([(f, c, r)], n, 1, insieme, occupati)
                continue
            MV.esige(f in self.corsie and 0 <= r < K.RC, f'{n}: posto {(f, c, r)} inesistente')
            MV.esige((f, c, r) not in occupati, f'{n}: posto {(f, c, r)} già di un altro nome')
            insieme.add((f, c, r))

    def _derivati(self):
        """la v4 la chiama quando i nomi ci sono già e prima di guardare le istruzioni: qui entra la corsia"""
        super()._derivati()
        self.scritti_corsia, self.invii_corsia = set(), {}
        for f, c in self.corsie.items():
            self.core[(f, self.base)] = {'Rd': 0, 'init': [tuple(x) for x in c['init']], 'tabella': c['tabella'], 'cassetta': []}
            for t, ii in self.veloci[f].items():
                for s, nome, v in ii:
                    if nome == 'XSEND':
                        self.invii_corsia[(f, v['slot'])] = t
                    else:
                        self._scrive((f, v['core'] if nome == 'SEND' else self.base, v['rd']), self.scritti_corsia, f'corsia {f} posto {s} ciclo {t}')

    @property
    def scritti(self):
        return self._scritti

    @scritti.setter
    def scritti(self, vuoto):                                   # la v4 la azzera prima dei core normali: la corsia ha già scritto
        self._scritti = vuoto | self.scritti_corsia

    def _scrive(self, arr, scritti, dove):
        """ISA v4 §2.4: un posto di stato si scrive una volta sola per Vcycle, da chiunque"""
        MV.esige(arr not in scritti or arr not in self.posti_stato, f'{dove}: scrive {arr} due volte nello stesso Vcycle (§2.4)')
        if arr in self.posti_stato or arr in self.posti_uscita:
            scritti.add(arr)

    def _statico(self, fc, k, t, nome, v, invii):
        if nome == 'SEND' and v['core'] == self.base:           # non passa dal toro e va in un banco degli arrivi (K7, K8)
            dove = f'core {fc} ciclo {t} {nome}'
            MV.esige(v['a'] < self.R and v['u'] == 0, f'{dove}: registro fuori misura, o u = 1 con voli = 1')
            self._scrive((fc[0], self.base, v['rd']), self.scritti, dove)
        else:
            super()._statico(fc, k, t, nome, v, invii)

    def _lotti(self, lotti, invii):
        """un XSEND della corsia conta s + L come gli altri (CORSIA §5), e la corsia non ha cassetta"""
        MV.esige(all(c != self.base for x in lotti for z in x['voci'] for c, _q in z.get('posti', ())), 'posto di cassetta nella corsia')
        invii.update(self.invii_corsia)
        super()._lotti(lotti, invii)


class Fpga(MV.Fpga):
    def __init__(self, m, f):
        super().__init__(m, f)
        p, self.corsia = m.p, m.p.corsie.get(f)
        if self.corsia:
            b = p.base
            self.nuclei.remove(b)                               # i core normali li fa la v4; memoria e cassetta la corsia non ce l'ha
            del self.M[b], self.K[b]
            self.V[b], self.C[b] = [0] * K.RC, [0] * K.RC
            for r, v in self.corsia['init']:
                self.V[b][r] = v

    def avvia(self):
        super().avvia()
        self.autore = {}                                        # (core, registro) -> [(T, istruzione che l'ha scritto)], le ultime due

    def _pausa(self):
        super()._pausa()
        self.pausa = self.m.p.pausa_minima[self.f] - 1          # questo ciclo vero è già il primo

    def _emetti(self, n):
        if self.t == 0:                                         # le note del Vcycle prima non servono più: senza questo la memoria cresce a ogni Vcycle
            self.colleg = {k: x for k, x in self.colleg.items() if k[1] >= n}
            self.letti, self.xsend, self.caselle = {}, set(), set()
        super()._emetti(n)
        if self.corsia:
            for s, nome, v in self.m.p.veloci[self.f].get(self.t, ()):
                self._veloce(n, self.m.p.base, s, nome, v)

    # ---- controlli mentre gira (scritti a parte da `corsia_isa.controlla`)
    def _riporto(self, T, c, nome, v, dove):
        """K10: chi ha scritto per ultimo, prima di adesso, il registro di cui si legge il riporto. Una lettura che viene prima della scrittura
        del suo Vcycle si vede nel primo della corsa, dove non c'è ancora nessuno (`avvia`)"""
        if nome in MV.RIPORTO:
            prima = [x for x in self.autore.get((c, v[MV.RIPORTO[nome]]), ()) if x[0] < T]
            regola(prima and prima[-1][1] in SOMME, 10, f'{dove}: riporto scritto da {prima[-1][1] if prima else None}')

    def _effetto(self, T, c, r, nome, fine, dove):
        """K6 e K11, e chi è l'autore; `r` None: niente registro"""
        p = self.m.p
        regola(fine <= (self.j + 1) * p.vcpl, 6, f'{dove}: finisce al ciclo {fine - self.j * p.vcpl}')
        if r is not None:
            regola((self.f, c, r) not in p.costanti, 11, f'{dove}: scrive la costante r{r} del core {c}')
            self.autore[(c, r)] = self.autore.get((c, r), [])[-1:] + [(T, nome)]

    def _casella(self, slot, dove):
        regola(slot not in self.caselle, 12, f'{dove}: casella scritta due volte')
        self.caselle.add(slot)

    def _esegui(self, n, T, c, nome, v, k):
        """core normale: la v4 fa il lavoro, tranne il SEND verso la corsia"""
        p, dove = self.m.p, f'FPGA {self.f} core {c} periodo {self.j} ciclo {self.t} {nome} {v}'
        if nome == 'SEND':
            if v['core'] == p.base:
                return self._veloce(n, c, None, nome, v)
            if not ((self.f, v['core']) in p.core and p.rete <= v['rd'] < p.R):
                return regola(False, 7, f'{dove}: arrivo sbagliato')
        self._riporto(T, c, nome, v, dove)
        super()._esegui(n, T, c, nome, v, k)
        if nome == 'XSEND':
            self._casella(v['slot'], dove)
        if nome in MV.SENZA_RD and nome != 'SEND':
            self._effetto(T, c, None, nome, T + p.L, dove)
        else:
            d = v['core'] if nome == 'SEND' else c
            self._effetto(T, d, v['rd'], nome, self.volo[(d, v['rd'])][1], dove)

    def _veloce(self, n, c, s, nome, v):
        """un'istruzione del posto `s` della corsia, o (s None) il SEND di un core normale verso la corsia"""
        p, f, b, T = self.m.p, self.f, self.m.p.base, self.j * self.m.p.vcpl + self.t
        dove = f'FPGA {f} {"core " + str(c) if s is None else "corsia posto " + str(s)} periodo {self.j} ciclo {self.t} {nome} {v}'
        self._riporto(T, c, nome, v, dove)

        def leggi(campo):
            if campo not in v:
                return 0, 0
            r = v[campo]
            if s is not None:                                   # K5: una copia del banco per campo, un indirizzo per ciclo
                regola(self.letti.setdefault((T, r // K.BANCO, campo), r) == r, 5, f'{dove}: due registri nello stesso banco, campo {campo}')
            da, a = self.volo.get((c, r), (-1, -1))
            regola(not da < T < a, 9, f'{dove}: legge r{r} con una scrittura in volo')
            q = (f, c, r)                                       # ISA v4 §2.5: un temporaneo vale solo nel Vcycle che l'ha scritto
            if q not in p.costanti and q not in p.posti_stato:
                MV.esige(any(x[0] < T for x in self.autore.get((c, r), ())), f'{dove}: legge r{r}, non scritto in questo Vcycle')
            return self.V[c][r], self.C[c][r]
        (x, cx), (y, _), (z, cz), (w, _) = (leggi(q) for q in 'abcd')
        lat = p.L if s is None else p.Lf
        if nome == 'XSEND':
            regola(T not in self.xsend, 12, f'{dove}: due XSEND nello stesso ciclo')
            self.xsend.add(T)
            self._casella(v['slot'], dove)
            self._effetto(T, c, None, nome, T + lat, dove)
            self.effetti[n + p.L].append(('x', c, v['slot'], (self.j, x)))      # la raccolta aspetta L cicli per tutti (§5)
            return
        if nome == 'SEND':
            d, porta = v['core'], ('arrivo', v['core'])
            if s is None:
                giusto, porta = b in self.V, porta + (v['rd'] // K.BANCO,)
            else:
                giusto = d in self.V and d != b and p.rete <= v['rd'] < p.R
            if not giusto:
                return regola(False, 7, f'{dove}: arrivo sbagliato')
            arriva, dopo, val = n + lat + p.Sc, lat + p.Sc + 1, (x, 0)
            regola(self.colleg.setdefault((porta, arriva), dove) is dove, 8, f'{dove}: due arrivi insieme su {porta}')      # nel tempo vero
        else:
            d, dopo, val = c, lat, MV.alu(nome, v, x, y, z, w, cz, cx, self.corsia['tabella'])
            regola(v['rd'] // K.BANCO == K.PORTE + s, 4, f'{dove}: scrive nel banco {v["rd"] // K.BANCO}')
        regola(self.volo.get((d, v['rd']), (-1, -1))[1] <= T, 9, f'{dove}: due effetti in volo su r{v["rd"]} del core {d}')
        self.volo[(d, v['rd'])] = (T, T + dopo)
        # per le letture dei core normali (`MV.Fpga._esegui`): ciclo e Vcycle di chi scrive. Chi aveva scritto prima (terzo posto) non serve: in ogni
        # ciclo la corsia viene dopo i core, che quindi leggono sempre prima di questa scrittura
        self.scritto[(d, v['rd'])] = (T, {self.j}, set())
        self._effetto(T, d, v['rd'], nome, T + dopo, dove)
        self.effetti[n + dopo].append(('r', d, v['rd'], val))


class Macchina(MV.Macchina):
    def avvelena(self):
        super().avvelena()                                      # core normali e cassette
        p, stato = self.p, self.p.posti_stato | self.p.costanti
        for f in p.corsie:
            g = self.fpga[f]
            for r in range(K.RC):
                if (f, p.base, r) not in stato:
                    g.V[p.base][r], g.C[p.base][r] = self.rnd.getrandbits(16), self.rnd.getrandbits(1)


MV.Fpga = Fpga                                                  # nella copia privata: `MV.Macchina` costruisce queste


def scrivi_file(nome, doc, istruzioni, dati, controlla=True, images=False):
    """NOME.fnxp.json, .fnxp.bin (parole da 64 bit, come in v4) e .fnxc.bin; prima controlla tutto come al caricamento (`controlla` False
    serve solo alle prove, per scrivere file sbagliati)"""
    if controlla:
        Programma(doc, istruzioni, dati, images=images)
    doc, parole = json.loads(json.dumps(doc)), []
    for k in doc['core']:
        w = istruzioni.get((k['fpga'], k['core']), [])
        k['inizio'], k['lunghezza'] = len(parole), len(w)
        parole += w
    b = b''.join(w.to_bytes(8, 'little') for w in parole)
    doc['bin_sha256'] = hashlib.sha256(b).hexdigest()
    for coda, x in (('.fnxp.bin', b), ('.fnxc.bin', dati), ('.fnxp.json', json.dumps(doc).encode())):
        with open(nome + coda + '.tmp', 'wb') as f:
            f.write(x)
        os.replace(nome + coda + '.tmp', nome + coda)


# ---------------------------------------------------------------------------------------------------------- limiti del core costruito
CARICA = copia_privata(os.path.join(LAB, 'core-v4', 'modello', 'carica4.py'), 'carica4_per_corsia')
NonAdatto = CARICA.NonAdatto


class Limiti(CARICA.Caricatore):
    """I limiti di `carica4.py` (parole per core, code, tabelle) su un programma con la corsia, che per la raccolta è un core in più.
    Le tabelle che ne escono, X e le scritture dell'host sono lavoro della C7: qui conta solo se il programma entra (`NonAdatto`)."""

    def __init__(self, p, limiti=None):
        CARICA.MV = types.SimpleNamespace(Programma=lambda _doc, _ist: p)       # già letto e controllato
        super().__init__(p.doc, p.istruzioni, limiti)

    def _riempimento(self, passi, arrivati):
        """nella coda un valore della corsia entra già a s + Lf, non a s + L (CORSIA §10, C7 (e))"""
        p = self.p
        return super()._riempimento(passi, [(t - (p.L - p.Lf if c == p.base else 0), c) for t, c in arrivati])
