"""P8, prove delle prove: ogni regola nuova di `modello_v5.py` tolta o sbagliata, una alla volta, in una copia in memoria. Almeno una prova di
`prove_v5.py` deve fallire. I cambi fatti in automatico su ogni riga stanno in `cambi_automatici.py`. `python3 -B guasti_v5.py [--processi 4] [--solo testo] [--parte k/n]`; esce 1 se un cambio sfugge."""
import multiprocessing
import os
import resource
import signal
import sys
import types

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, QUI)
with open(os.path.join(QUI, 'modello_v5.py'), encoding='utf-8') as _f:
    TESTO = _f.read()
TEMPO = 240                                                     # secondi; una corsa sana di prove veloci ne dura circa 30
# (nome, testo, testo rotto): il testo deve esserci una volta sola
GUASTI = [
    # --- caricamento
    ('isa non guardato', "for n in ('isa', 'voli',", "for n in ('voli',"),
    ('un parametro può non essere intero', "K.esige(type(doc.get(n)) is int, 1,", "K.esige(True, 1,"),
    ('istruzioni per un core che non c\'è', "MV.esige(set(istruzioni) <= {(k['fpga'], k['core']) for k in doc['core']}, 'istruzioni per un core che non c\\'è')", "pass"),
    ('Sc può non essere intero', "'Lf', 'Sc', 'Pc', 'vcpl'", "'Lf', 'Pc', 'vcpl'"),
    ('Pc può non essere intero', "'Lf', 'Sc', 'Pc', 'vcpl'", "'Lf', 'Sc', 'vcpl'"),
    ('F enorme', "MV.esige(1 <= doc['F'] <= 8, ", "MV.esige(1 <= doc['F'], "),
    ('numeri non interi accettati', "        solo_interi(doc)\n", ""),
    ('numeri non interi: solo nei dizionari', "else enumerate(x) if type(x) in (list, tuple) else ()", "else ()"),
    ('numeri non interi: solo negli elenchi', "x.items() if type(x) is dict else enumerate(x)", "() if type(x) is dict else enumerate(x)"),
    ('numeri non interi: vero e falso accettati', "type(x) not in (float, bool)", "type(x) not in (float,)"),
    ('la parte della rete comincia sempre a 1.792, dai core', "in p.core and p.rete <=", "in p.core and 1792 <="),
    ('la parte della rete comincia sempre a 1.792, dalla corsia', "d != b and p.rete <=", "d != b and 1792 <="),
    ('SEND alla corsia da un registro oltre R', "MV.esige(v['a'] < self.R and v['u'] == 0", "MV.esige(v['u'] == 0"),
    ('K1-K12 non fatti', "        self._controlli(doc, istruzioni)                        # K1-K12\n", ""),
    ('K1-K12 non fatti sulle FPGA senza corsia', "            c = self.corsie.get(f)\n", "            c = self.corsie.get(f)\n            if not c:\n                continue\n"),
    ('lo stato contato fra le costanti', "if (f, c, r) not in stato}", "}"),
    ('le copie contate fra le costanti', "for posti in (x['padrone'], *x['copie']) for p in posti}", "for posti in (x['padrone'],) for p in posti}"),
    ('costanti della corsia non passate', "{'costanti': costanti(f, self.base, c['init']), 'posti'", "{'costanti': set(), 'posti'"),
    ('costanti dei core non passate', "'costanti': costanti(f, k['core'], k['init']), 'ist", "'costanti': set(), 'ist"),
    ('controlli solo sulla prima FPGA', "for f in range(doc['F']):", "for f in range(1):"),
    ('registro 21 non guardato', "            K.controlla_circuito(self.doc, reg21[f])", "            pass"),
    ('file della corsia non letto', "with open(nome + '.fnxc.bin', 'rb') as f:\n                dati = f.read()", "dati = b''"),
    ('init della corsia lasciato nella mappa', "self.core[(f, self.base)]['init'] = []  ", "pass  "),
    # --- nomi
    ('nomi della corsia fino a 2.047', "0 <= r < K.RC", "0 <= r < 2048"),
    ('nomi della corsia senza tetto', "0 <= r < K.RC", "0 <= r"),
    ('nomi della corsia sotto zero', "0 <= r < K.RC", "r < K.RC"),
    ('nomi in una corsia che non c\'è', "MV.esige(f in self.corsie and 0 <= r", "MV.esige(0 <= r"),
    ('due nomi nello stesso posto', "MV.esige((f, c, r) not in occupati,", "MV.esige(True,"),
    ('parole di un nome non contate', "MV.esige(len(posti) == MV.parole_di(w), f'{n}: {len", "MV.esige(True, f'{n}: {len"),
    ('stato scritto due volte', "MV.esige(arr not in scritti or arr not in self.posti_stato,", "MV.esige(True,"),
    ('uscita scritta due volte rifiutata', "MV.esige(arr not in scritti or arr not in self.posti_stato,", "MV.esige(arr not in scritti,"),
    ('scritture della corsia dimenticate', "self._scritti = vuoto | self.scritti_corsia", "self._scritti = vuoto"),
    ('SEND della corsia: scritto nella corsia', "(f, v['core'] if nome == 'SEND' else self.base, v['rd'])", "(f, self.base, v['rd'])"),
    ('SEND verso la corsia non segnato', "            self._scrive((fc[0], self.base, v['rd']), self.scritti, dove)\n", ""),
    ('SEND verso la corsia con u = 1', "v['a'] < self.R and v['u'] == 0", "v['a'] < self.R"),
    ('cassetta nella corsia', "MV.esige(all(c != self.base for x in lotti for z in x['voci'] for c, _q in z.get('posti', ())), 'posto di cassetta nella corsia')", "pass"),
    ('XSEND della corsia fuori dai lotti', "        invii.update(self.invii_corsia)\n", ""),
    ('XSEND della corsia: s + Lf nelle scadenze', "invii.update(self.invii_corsia)", "invii.update({k: t - self.L + self.Lf for k, t in self.invii_corsia.items()})"),
    # --- esecuzione
    ('credito senza gli XSEND della corsia', "for _s, nome, v in ii if nome == 'XSEND'}", "for _s, nome, v in ii if False}"),
    ('init della corsia non caricato', "                self.V[b][r] = v\n", "                pass\n"),
    ('pausa a hmax', "self.pausa = self.m.p.pausa_minima[self.f] - 1", "self.pausa = max(self.m.p.hmax, 1) - 1"),
    ('pausa più corta di un ciclo', "self.pausa = self.m.p.pausa_minima[self.f] - 1", "self.pausa = self.m.p.pausa_minima[self.f] - 2"),
    ('pausa lunga anche senza corsia', "K.pausa_minima(self.NX, self.NY, self.L, self.Lf, self.Sc) if f in self.corsie else max(self.hmax, 1)", "K.pausa_minima(self.NX, self.NY, self.L, self.Lf, self.Sc)"),
    ('pausa di 0 cicli sul toro 1 x 1 senza corsia', "else max(self.hmax, 1)", "else self.hmax"),
    ('la corsia non esegue', "        if self.corsia:\n            for s, nome, v in self", "        if False:\n            for s, nome, v in self"),
    ('latenza della corsia L', "lat = p.L if s is None else p.Lf", "lat = p.L"),
    ('latenza dei core Lf verso la corsia', "lat = p.L if s is None else p.Lf", "lat = p.Lf"),
    ('SEND senza Sc', "n + lat + p.Sc, lat + p.Sc + 1, (x, 0)", "n + lat, lat + 1, (x, 0)"),
    ('SEND un ciclo prima', "n + lat + p.Sc, lat + p.Sc + 1, (x, 0)", "n + lat + p.Sc, lat + p.Sc, (x, 0)"),
    ('SEND un ciclo dopo', "n + lat + p.Sc, lat + p.Sc + 1, (x, 0)", "n + lat + p.Sc, lat + p.Sc + 2, (x, 0)"),
    ('SEND porta il riporto', "lat + p.Sc + 1, (x, 0)", "lat + p.Sc + 1, (x, cx)"),
    ('XSEND della corsia a s + Lf', "self.effetti[n + p.L].append(('x'", "self.effetti[n + p.Lf].append(('x'"),
    ('riporto di a e di c scambiati', "MV.alu(nome, v, x, y, z, w, cz, cx,", "MV.alu(nome, v, x, y, z, w, cx, cz,"),
    ('campi c e d scambiati', "MV.alu(nome, v, x, y, z, w, cz, cx,", "MV.alu(nome, v, x, y, w, z, cz, cx,"),
    ('tabella del core 0', "cz, cx, self.corsia['tabella'])", "cz, cx, [0] * 32)"),
    # --- controlli mentre gira
    ('in corsa: K4 tolto', "regola(v['rd'] // K.BANCO == K.PORTE + s, 4,", "regola(True, 4,"),
    ('in corsa: K5 tolto', "regola(self.letti.setdefault((T, r // K.BANCO, campo), r) == r, 5,", "regola(True, 5,"),
    ('in corsa: K5 senza il campo', "self.letti.setdefault((T, r // K.BANCO, campo), r)", "self.letti.setdefault((T, r // K.BANCO), r)"),
    ('in corsa: K6 tolto', "regola(fine <= (self.j + 1) * p.vcpl, 6,", "regola(True, 6,"),
    ('in corsa: K6 un ciclo prima', "regola(fine <= (self.j + 1) * p.vcpl, 6,", "regola(fine < (self.j + 1) * p.vcpl, 6,"),
    ('in corsa: K6 dell\'XSEND con L', "self._effetto(T, c, None, nome, T + lat, dove)", "self._effetto(T, c, None, nome, T + p.L, dove)"),
    ('in corsa: K7 dei core tolto', "if not ((self.f, v['core']) in p.core and p.rete <= v['rd'] < p.R):", "if not (self.f, v['core']) in p.core:"),
    ('in corsa: K7 verso una corsia che non c\'è', "giusto, porta = b in self.V, porta", "giusto, porta = True, porta"),
    ('in corsa: K7 dalla corsia tolto', "giusto = d in self.V and d != b and p.rete <= v['rd'] < p.R", "giusto = d in self.V"),
    ('in corsa: K8 tolto', "regola(self.colleg.setdefault((porta, arriva), dove) is dove, 8,", "regola(True, 8,"),
    ('in corsa: K8 senza la porta', "porta + (v['rd'] // K.BANCO,)", "porta"),
    ('in corsa: K9 letture tolto', "regola(not da < T < a, 9,", "regola(True, 9,"),
    ('in corsa: K9 letture un ciclo prima', "regola(not da < T < a, 9,", "regola(not da < T < a - 1, 9,"),
    ('in corsa: K9 letture un ciclo dopo', "regola(not da < T < a, 9,", "regola(not da < T <= a, 9,"),
    ('in corsa: K9 scritture tolto', "(-1, -1))[1] <= T, 9,", "(-1, -1))[1] <= T or True, 9,"),
    ('in corsa: K9 scritture un ciclo prima', "(-1, -1))[1] <= T, 9,", "(-1, -1))[1] <= T + 1, 9,"),
    ('in corsa: K10 tolto', "regola(prima and prima[-1][1] in SOMME, 10,", "regola(True, 10,"),
    ('in corsa: K10 anche nello stesso ciclo', "if x[0] < T]", "if x[0] <= T]"),
    ('in corsa: K10 e temporanei anche dalla corsa prima', "        self.autore = {}                      ", "        self.autore = getattr(self, 'autore', {})  "),
    ('in corsa: K10 solo nella corsia', "        self._riporto(T, c, nome, v, dove)\n        super()", "        super()"),
    ('in corsa: K11 tolto', "regola((self.f, c, r) not in p.costanti, 11,", "regola(True, 11,"),
    ('in corsa: K12 due nello stesso ciclo', "regola(T not in self.xsend, 12,", "regola(True, 12,"),
    ('in corsa: K12 casella ripetuta', "regola(slot not in self.caselle, 12,", "regola(True, 12,"),
    ('in corsa: K12 solo nella corsia', "        if nome == 'XSEND':\n            self._casella(v['slot'], dove)\n        if nome in", "        if nome in"),
    ('in corsa: temporaneo di un altro Vcycle', "MV.esige(any(x[0] < T for x in self.autore.get((c, r), ())), f'{dove}: legge", "MV.esige(True, f'{dove}: legge"),
    ('temporanei della corsia non detti ai core', "self.scritto[(d, v['rd'])] = (T, {self.j}, ", "self.scritto[(d, v['rd'])] = (T, set(), "),
    # --- veleno e limiti
    ('in corsa: si ricorda solo l\'ultima scrittura', "self.autore.get((c, r), [])[-1:] + [(T, nome)]", "[(T, nome)]"),
    ('in corsa: temporaneo letto nel ciclo in cui nasce', "any(x[0] < T for x in self.autore", "any(x[0] <= T for x in self.autore"),
    ('note dei collegamenti mai buttate', "            self.colleg = {k: x for k, x in self.colleg.items() if k[1] >= n}\n", ""),
    ('letture e caselle mai buttate', "            self.letti, self.xsend, self.caselle = {}, set(), set()\n        super()", "            self.letti, self.xsend, self.caselle = [getattr(self, x, y) for x, y in (('letti', {}), ('xsend', set()), ('caselle', set()))]\n        super()"),
    ('in corsa: K7 verso un core che non c\'è', "if not ((self.f, v['core']) in p.core and p.rete <= v['rd'] < p.R)", "if not (p.rete <= v['rd'] < p.R)"),
    ('in corsa: K7 dai core, registro oltre R', "in p.core and p.rete <= v['rd'] < p.R", "in p.core and p.rete <= v['rd'] <= p.R"),
    ('in corsa: K7 dalla corsia, registro oltre R', "d != b and p.rete <= v['rd'] < p.R", "d != b and p.rete <= v['rd'] <= p.R"),
    ('registri non a zero all\'accensione', "self.V[b], self.C[b] = [0] * K.RC", "self.V[b], self.C[b] = [1] * K.RC"),
    ('riporti non a zero all\'accensione', "[0] * K.RC, [0] * K.RC", "[0] * K.RC, [1] * K.RC"),
    ('derivati non controllati', "        super()._derivati()\n", ""),
    ('veleno solo nella corsia', "        super().avvelena()  ", "        pass  "),
    ('isa del programma', "self.isa, self.doc = 5, doc", "self.isa, self.doc = 6, doc"),
    ('F = 8 rifiutato', "1 <= doc['F'] <= 8", "1 <= doc['F'] < 8"),
    ('F = 9 accettato', "1 <= doc['F'] <= 8", "1 <= doc['F'] <= 9"),
    ('SEND alla corsia dal registro R', "MV.esige(v['a'] < self.R and", "MV.esige(v['a'] <= self.R and"),
    ('veleno solo negli arrivi', "            for r in range(K.RC):\n                if", "            for r in range(2048):\n                if"),
    ('veleno senza il riporto', "self.rnd.getrandbits(16), self.rnd.getrandbits(1)", "self.rnd.getrandbits(16), g.C[p.base][r]"),
    ('limiti: coda della corsia a s + L', "(t - (p.L - p.Lf if c == p.base else 0), c)", "(t, c)"),
    ('limiti: tutte le code a s + Lf', "(t - (p.L - p.Lf if c == p.base else 0), c)", "(t - (p.L - p.Lf), c)"),
    # --- scrittura
    ('scrivi_file non controlla', "    if controlla:\n        Programma(doc, istruzioni, dati, images=images)\n", ""),
]


class Tardi(BaseException):
    """non un `Exception`: nessuna prova la deve prendere al posto di `_corri`"""


def corri(testo):
    """le prove veloci sul modello scritto in `testo`: quella che se ne accorge, o None. Se il motivo è 'Tardi' o 'MemoryError' non l'ha preso una
    prova: il cambio non finisce, o riempie la memoria"""
    m = sys.modules['modello_v5'] = types.ModuleType('modello_v5')
    m.__file__ = os.path.join(QUI, 'modello_v5.py')

    def tardi(*_):
        raise Tardi
    signal.signal(signal.SIGALRM, tardi)
    signal.alarm(TEMPO)
    resource.setrlimit(resource.RLIMIT_AS, (3 << 30, 3 << 30))  # un cambio può far crescere la memoria senza fine
    dove = 'caricamento del modulo'
    try:
        exec(compile(testo, m.__file__, 'exec'), m.__dict__)
        import prove_v5 as P
        P.PROCESSI, P.VELOCE = 1, True
        for f in (P.p6, P.p3, P.p9, P.p1, P.p5, P.p4, P.p2):
            dove = f.__name__.upper()
            f()
    except BaseException as e:
        return f'{dove}: {type(e).__name__} {str(e)[:110]!r}'
    finally:
        signal.alarm(0)
    return None


def _corri(c):
    nome, a, b = c
    if TESTO.count(a) != 1:
        return nome, 'DA AGGIORNARE: il testo c\'è %d volte' % TESTO.count(a)
    return nome, corri(TESTO.replace(a, b))


def main():
    a = sys.argv[1:]
    val = lambda n, d: a[a.index(n) + 1] if n in a else d
    k, n = map(int, val('--parte', '0/1').split('/'))
    scelti = [c for c in GUASTI if val('--solo', '') in c[0]][k::n]
    if not scelti:
        sys.exit('nessun cambio con questo nome')
    male = 0
    with multiprocessing.get_context('fork').Pool(int(val('--processi', 4)), maxtasksperchild=1) as p:
        for nome, chi in p.imap(_corri, scelti, chunksize=1):
            storto = chi is None or chi.startswith('DA AGG')
            male += storto
            print('PRESO    ' if not storto else 'SFUGGITO ' if chi is None else chi, nome, '' if chi is None else f'[{chi}]', flush=True)
    print(f'{len(scelti) - male} cambi visti su {len(scelti)}')
    sys.exit(bool(male))


if __name__ == '__main__':
    main()
