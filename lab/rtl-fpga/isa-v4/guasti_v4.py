"""Guasti messi apposta: ognuno rompe UNA regola del contratto nel modello (o nel compilatore di prova) e almeno una
prova di `prove_v4.py` deve fallire. `python3 guasti_v4.py [--processi N]`. Un guasto non preso è un errore (uscita 1).

In fondo, un guasto automatico per ogni controllo `esige(...)` del modello tolto uno alla volta: i controlli che nessuna
prova usa vengono elencati, non nascosti."""
import multiprocessing
import os
import re
import signal
import sys
import types

QUI = os.path.dirname(os.path.abspath(__file__))
MODELLO, GENERA = (open(os.path.join(QUI, f), encoding='utf-8').read() for f in ('modello_v4.py', 'genera_v4.py'))
TEMPO = 60
GUASTI = [  # (nome, file, testo, testo rotto)
    ('la zona doppia non alterna', 'm', "return r ^ (j & 1) if", "return r if"),
    ('primo periodo: ultimo stadio non annullato', 'm', "if ultimo and self.j == self.j0:", "if False:"),
    ('primo periodo: LST non annullata', 'm', "ultimo = u or (nome == 'LST' and p.voli == 2)", "ultimo = u"),
    ('annulla anche il secondo periodo', 'm', "if ultimo and self.j == self.j0:", "if ultimo and self.j <= self.j0 + 1:"),
    ('corsa di un Vcycle in più', 'm', "fatto - self.j0 + 1 == self.m.N", "fatto - self.j0 == self.m.N"),
    ('fermata ignorata', 'm', "ferma = self.fermata and self.fermate[fatto] & self.m.maschera", "ferma = False"),
    ('fermata senza maschera', 'm', "self.fermate[fatto] & self.m.maschera", "self.fermate[fatto]"),
    ('fermata letta un Vcycle dopo', 'm', "self.fermate[fatto] & self.m.maschera",
     "self.fermate.get(fatto - 1, 0) & self.m.maschera"),
    ('la fine del periodo non aspetta la fermata', 'm', "if self.fermata and self.fatto[self.fermata[0]] < fatto:", "if False:"),
    ('la scadenza non aspetta', 'm', "if any(self._manca(i) for i in self.attese.get(self.t, ())) or self._pieno():",
     "if self._pieno():"),
    ('attesa del Vcycle sbagliato', 'm', "serve = self.j - 1 if self.m.p.lotti[i]['tipo'] == 'stato' else self.j",
     "serve = self.j - 2 if self.m.p.lotti[i]['tipo'] == 'stato' else self.j"),
    ('consegna nella copia sbagliata', 'm', "self.K[c][posto][serve & 1] = val", "self.K[c][posto][k & 1] = val"),
    ('stato consegnato prima dell\'apertura', 'm', "            return self.j >= k\n", "            return True\n"),
    ('ingressi consegnati prima dell\'apertura', 'm', "return self.j >= k - 1", "return True"),
    ('cassetta con una copia sola', 'm', "self.K[c][v['posto']][j & 1], 0)", "self.K[c][v['posto']][0], 0)"),
    ('lotti della corsa prima accettati', 'm', "if corsa != self.corsa_n: ", "if False: "),
    ('ripartenza dal periodo 0', 'm', "self.j0 = self.j\n", "self.j0 = self.j = self.j & ~1\n"),
    ('voli 1: fermo senza aspettare lo stato', 'm', "if p.voli == 1 and any(", "if False and any("),
    ('fermo con effetti in volo', 'm', "        if self.effetti:\n            return\n", ""),
    ('XSEND con il Vcycle del periodo', 'm', "nome, v, self.j - u)", "nome, v, self.j)"),
    ('uscite del Vcycle buttato tenute', 'm', "if k < fine}", "}"),
    ('un ingresso in meno', 'm', "prossimo <= j0 + N * (p.voli - 1)", "prossimo < j0 + N * (p.voli - 1)"),
    ('ingressi fermi in una copia sola', 'm', "K[c][posto][:] = [w, w]", "K[c][posto][0] = w"),
    ('stato letto nella copia sbagliata', 'm', "if copia is None else x['copie'][copia], self.j)",
     "if copia is None else x['copie'][copia], self.j + 1)"),
    ('uscita letta nella copia di j', 'm', "['parole'], self.j - 1)", "['parole'], self.j)"),
    ('deposito senza le copie', 'm', "for posti in [x['padrone']] + x['copie']:\n            for i, (f, c, r) in enumerate(posti):\n                q",
     "for posti in [x['padrone']]:\n            for i, (f, c, r) in enumerate(posti):\n                q"),
    ('deposito senza le cassette', 'm', "for i, f, c, posto in x['cassette']:", "for i, f, c, posto in []:"),
    ('ripristino senza il numero del Vcycle', 'm', "g.j = foto['j']", "pass"),
    ('registro fisico del SEND senza alternanza', 'm', "r = p.fisico(f, core, r, j)", "r = p.fisico(f, core, r, j) if core == c else r"),
    ('un effetto in volo non si vede', 'm', "esige(not da < T < a,", "esige(True,"),
    ('LST: il predicato non conta', 'm', "if cv & 1:", "if True:"),
    ('SEND un ciclo prima', 'm', "scrivi(v['core'], v['rd'], (a, 0), q + 1 - n)", "scrivi(v['core'], v['rd'], (a, 0), q - n)"),
    ('XRCV porta un riporto', 'm', "self.K[c][v['posto']][j & 1], 0)", "self.K[c][v['posto']][j & 1], 1)"),
    ('credito mai esaurito né controllato', 'm', "return any(self.t in cicli and", "return all(True or"),
    ('regola §2.5 tolta: stato singolo scritto nello stadio 0', 'mg', "esige(ultimo, f'{dove}: scrive il posto singolo",
     "esige(True, f'{dove}: scrive il posto singolo", "        w.ultimo = not d\n", "        w.ultimo = False\n"),
    ('regola §2.5 tolta: LST nello stadio 0', 'g', "            w.ultimo = True\n", "            w.ultimo = False\n"),
    ('compilatore: vite oltre II in registri singoli', 'g', "doppio = fine - s > self.II", "doppio = False"),
    ('compilatore: scadenza un ciclo dopo', 'g', "sc = min(b for _a, b in voci)", "sc = min(b for _a, b in voci) + 1"),
]


def rompi(testo, prima, dopo):
    if testo.count(prima) != 1:
        raise SystemExit(f'guasto scritto male, {testo.count(prima)} posti: {prima!r}')
    return testo.replace(prima, dopo)


def sorgenti(g):
    m, c = MODELLO, GENERA
    if g[1] == 'mg':
        return rompi(m, g[2], g[3]), rompi(c, g[4], g[5])
    return (rompi(m, g[2], g[3]), c) if g[1] == 'm' else (m, rompi(c, g[2], g[3]))


def carica(nome, testo):
    x = types.ModuleType(nome)
    x.__file__ = os.path.join(QUI, nome + '.py')
    sys.modules[nome] = x
    exec(compile(testo, x.__file__, 'exec'), x.__dict__)


def prova(lavoro):
    """(nome, None) se nessuna prova se ne accorge, altrimenti (nome, prova ed errore)."""
    nome, m, c, prog, solo_caso = lavoro
    sys.path.insert(0, QUI)
    carica('modello_v4', m)
    carica('genera_v4', c)
    sys.modules.pop('prove_v4', None)
    import prove_v4

    def tempo(*_a):
        raise TimeoutError(f'non finisce in {TEMPO} s')
    signal.signal(signal.SIGALRM, tempo)
    signal.alarm(TEMPO)                                         # le prove sane finiscono in molto meno
    for f in prove_v4.PROVE[-1:] if solo_caso else prove_v4.PROVE:      # solo_caso: la regola serve davvero?
        try:
            f(prog) if f is prove_v4.prova_caso else f()
        except Exception as e:                                  # noqa: BLE001  (qualunque errore è un guasto preso)
            return nome, f'{f.__name__}: {type(e).__name__} {str(e)[:90]}'
    return nome, None


def main():
    a = sys.argv[1:]
    n = int(a[a.index('--processi') + 1]) if '--processi' in a else os.cpu_count()
    lavori = [(g[0], *sorgenti(g), 120, 'regola §2.5 tolta: stato' in g[0]) for g in GUASTI]
    posti = [x.start() for x in re.finditer(r'(?m)^ +esige\(', MODELLO)]
    for p in posti:
        q = MODELLO.index('esige(', p)
        riga = MODELLO.count('\n', 0, q) + 1
        lavori.append((f'controllo tolto, r. {riga}', MODELLO[:q] + '(lambda *_a: None)(' + MODELLO[q + 6:], GENERA, 45, False))
    with multiprocessing.get_context('spawn').Pool(n, maxtasksperchild=1) as pool:
        esiti = list(pool.imap(prova, lavori, chunksize=1))
    presi = [x for x in esiti[:len(GUASTI)] if x[1]]
    for nome, e in esiti[:len(GUASTI)]:
        print(('PRESO     ' if e else 'NON PRESO ') + nome + (f'  [{e}]' if e else ''))
    print(f'guasti delle regole: {len(presi)} presi su {len(GUASTI)}')
    resto = esiti[len(GUASTI):]
    liberi = [x[0] for x in resto if not x[1]]
    print(f'controlli tolti uno alla volta: {len(resto) - len(liberi)} visti da una prova su {len(resto)}')
    righe = MODELLO.split('\n')
    for x in liberi:
        k = int(x.split()[-1])
        print(f'  non visto, r. {k}: {righe[k - 1].strip()[:110]}')
    sys.exit(len(presi) != len(GUASTI))


if __name__ == '__main__':
    main()
