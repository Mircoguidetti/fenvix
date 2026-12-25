"""FERMA dal 24/12/2026: la CL non ha più l'anello, ha lo scambio fra FPGA. Le prove di oggi sono in lab/rtl-fpga/cl-v4-exchange/run_tests.py
(quale prova ha preso il posto di quale: docs/rtl-fpga/cl-v4-exchange/RISULTATI.md §2). Il testo resta per la storia della sintesi del 24/12.

Prove della CL con il core v4 e l'anello (docs/rtl-fpga/core-v4/PIANO-sintesi-v4.md §3.1).

  specchio   programmi a specchio: i lotti di stato girano nell'anello
  fermata    una FPGA con la fermata (verso sé stessa e l'host), uscite, maschera a zero e maschera che ferma
  fila       freno alto e fila corta: si riempie e ferma le uscite della macchina
  anello     l'anello da solo, righe e crediti a caso
  porta      la porta dell'host da sola: richieste a ogni ciclo, e un comando a ogni distanza dall'avvio
  incroci    molte righe e molti crediti insieme, verso l'host e no, con tempi un po' diversi
  comandi    scritture a motore in corsa, registri dell'anello, reset in mezzo a una corsa e nuovo caricamento, core senza memoria
  grande     8 x 8, L 14, W 16.384: le misure della sintesi

Uso: python3 prove_cl4.py [prova ...] [--processi 4]     (senza nomi: tutte)
"""
import sys
sys.exit('prove_cl4.py is no longer run: the CL has the exchange, not the test ring. Run lab/rtl-fpga/cl-v4-exchange/run_tests.py')

import argparse  # noqa: E402
import collections
import multiprocessing
import os
import random
import sys
import time
import traceback

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [os.path.join(QUI, 'banco')]
import cl4  # noqa: E402
import specchio  # noqa: E402
from cl4 import C4  # noqa: E402

CONF = [dict(NX=2, NY=2, L=4), dict(NX=3, NY=2, L=14)]
GRANDE = dict(NX=8, NY=8, L=14, W=16384)
SENZA = 0b0110


def esige(c, testo):
    if not c:
        raise cl4.DifferenzaCL(testo)


def corse(m, r, giri, N=(1, 1, 2, 5, 20)):
    """corse a ingressi fermi, con depositi in mezzo; lo stato intero si confronta dopo ogni corsa."""
    p, conti = m.p, collections.Counter()
    valori = {}
    for n, x in p.ingressi.items():                             # i gemelli prendono lo stesso valore
        valori[n] = valori.get(n.rstrip(specchio.GEMELLO), r.getrandbits(x['w']))
    m.scrivi_ingressi_fermi(valori)
    for _ in range(giri):
        mas = r.choice([0, 1 << r.randrange(16), 0xFFFF]) if p.ferma else 0
        n = r.choice(N)
        m.corsa(n, maschera=mas)
        conti['vcycle'] += m.fatti
        conti['fermate dalla maschera'] += m.fatti < n
        conti['parole confrontate'] += m.confronta()
        conti['corse'] += 1
        if r.random() < .4:
            m.svuota()
        if r.random() < .3 and p.registri:
            n = r.choice(sorted(p.registri)).rstrip(specchio.GEMELLO)
            v = r.getrandbits(p.registri[n]['w'])
            m.deposita({q: v for q in (n, n + specchio.GEMELLO) if q in p.registri}, {})
    m.svuota()
    return conti


def attese(m):
    """righe che l'anello deve aver visto: (verso la FPGA, verso l'host), per ogni Vcycle."""
    conta = lambda host: sum(x.righe for x in m.car.partenze[0] if (m.p.lotti[x.globale]['a'] == 'host') == host)
    return conta(False), conta(True)


def caso(tipo, seme, conf, giri=4, freno=0, fila=5, piena=None, senza_mem=0, **par):
    r = random.Random(f'{tipo} {seme}')
    doc, istr, cont = getattr(specchio, tipo)(f'{tipo} {seme}', densita=r.choice([1, .9, .5]), senza_mem=senza_mem, **conf, **par)
    m = cl4.macchina(doc, istr, seme, freno, senza_mem, fila)
    esige(m.cl.anello(cl4.AN_FRENO) == freno, 'freno riletto diverso')
    conti = corse(m, r, giri)
    f, h = attese(m)
    visto = m.cl.anello(cl4.AN_RIGHE), m.cl.anello(cl4.AN_HOST)
    esige(visto == (f * conti['vcycle'], h * conti['vcycle']), f'righe nell\'anello {visto}, attese {f} e {h} per Vcycle, {conti["vcycle"]} Vcycle')
    fermata = m.cl.anello(cl4.AN_PIENA)
    esige(piena is None or fermata == piena, f'fila piena: {fermata}, atteso {piena}')
    if fermata:
        m.cl.so.cl4_reset()
        esige(m.cl.anello(cl4.AN_PIENA) == 0, 'la fila piena si vede ancora dopo il reset')
    conti.update({'righe': visto[0], 'righe host': visto[1], 'fila piena': fermata, 'programmi': 1, 'XRCV': cont['XRCV']})
    return conti


def comandi(seme, conf):
    """quello che l'host non deve fare, e il reset."""
    r = random.Random(f'comandi {seme}')
    doc, istr, _ = specchio.a_specchio(f'comandi {seme}', **conf)
    m = cl4.macchina(doc, istr, seme, freno=300)                # corsa lunga: c'è il tempo di sbagliare
    cl = m.cl
    m.scrivi_ingressi_fermi({n: 0x5A5A for n in m.p.ingressi})
    m.corsa(3)
    m.confronta()
    for k in (cl4.AN_RIGHE, cl4.AN_HOST, cl4.AN_PIENA, 4, 1 << 20):
        cl.anello(k, 7)
        esige(cl.anello(cl4.AN_FRENO) == 300, f'il freno cambia scrivendo al registro {k} dell\'anello')
    # a motore in corsa: ogni scrittura e ogni accesso a un core non fa niente e accende il bit 0
    prima = cl.leggi(C4.a_core(0, C4.SP_REG, 5))
    for k, (cosa, fai) in enumerate({
            'registro della macchina': lambda: cl.scrivi_reg(C4.M_VCPL, 7),
            'registro di un core': lambda: cl.scrivi(C4.a_core(0, C4.SP_REG, 5), prima ^ 0x155),
            'lettura di un core': lambda: cl.leggi(C4.a_core(0, C4.SP_REG, 5)),
            'freno': lambda: cl.anello(cl4.AN_FRENO, 5)}.items()):
        for reg, v in ((C4.M_N, 1000), (C4.M_MASCHERA, 0), (C4.M_FERMI, 1), (C4.M_AVVIO, 100 + k)):
            cl.scrivi_reg(reg, v)
        esige(cl.reg(C4.M_STATO) != 0, 'la corsa non è partita')
        esige(cl.errori()[0] == 0, 'errore prima del comando')
        fai()
        esige(cl.anello(cl4.AN_FRENO) == (0 if k else 300), 'il freno è cambiato a motore in corsa')
        esige(cl.errori()[0] == 1, f'{cosa} a motore in corsa: errori {cl.errori()[0]:#x}, atteso il bit 0')
        cl.so.cl4_reset()                                       # reset in mezzo alla corsa: tutto fermo e pulito
        esige((cl.reg(C4.M_STATO), cl.errori(), cl.reg(C4.M_J), cl.anello(cl4.AN_RIGHE), cl.anello(cl4.AN_PIENA)) == (0, (0, 0), 0, 0, 0), 'dopo il reset la macchina non è pulita')
    # e un caricamento intero riporta tutto a posto
    m2 = cl4.Macchina.__new__(cl4.Macchina)
    m2.cl = None
    cl4.motore4.Macchina.__init__(m2, m.car, seme)
    m2.cl = cl
    cl.scrivi_tutto(cl4.scritture(m.car))
    conti = corse(m2, r, 3)
    return conti


def anello(seme, cicli):
    n = cl4.anello(seme, cicli)
    esige(min(n) > 100, f'prova dell\'anello troppo vuota: {n}')
    return collections.Counter(dict(zip(('righe', 'righe host', 'crediti', 'cicli con la fila piena', 'cicli con i crediti fermi'), n)))


def porta(seme, cicli):
    return collections.Counter(dict(zip(('letture', 'avvii', 'comandi rifiutati', 'comandi presi', 'reset'), cl4.porta(seme, cicli))))


def prove():
    a, b = CONF
    return {
        'specchio': [(caso, ('a_specchio', s, c), dict(piena=0)) for s in range(12) for c in CONF],
        'fermata': [(caso, ('con_fermata', s, c)) for s in range(12) for c in CONF],
        'fila': [(caso, ('a_specchio', s, c), dict(freno=700, fila=2, piena=1, registri=320, uscite=130, copie=0, vcpl=2200, Q=4)) for s in range(3) for c in CONF],
        'anello': [(anello, (s, 200000)) for s in range(8)],
        'porta': [(porta, (s, 5000000)) for s in range(4)],
        'incroci': [(caso, ('a_specchio', 0, c), dict(freno=k, registri=100, uscite=130, copie=0, vcpl=1500, giri=6)) for k in range(6) for c in CONF],
        'comandi': [(comandi, (s, c)) for s in range(3) for c in CONF]
        + [(caso, (t, 99, a), dict(senza_mem=SENZA)) for t in ('a_specchio', 'con_fermata')],
        'grande': [(caso, ('a_specchio', 1, GRANDE), dict(giri=2)), (caso, ('con_fermata', 2, GRANDE), dict(giri=2))],
    }


def _uno(x):
    nome, f, arg, kw = x
    try:
        return nome, arg, f(*arg, **kw), None
    except Exception as e:
        return nome, arg, None, f'{type(e).__name__}: {e}\n{traceback.format_exc()[-700:]}'


def corri(quali=None, processi=4, primo_errore=False, rapide=False):
    """({prova: conti}, [errori]); `rapide`: solo le misure piccole e i primi semi, per guasti_cl4.py."""
    lavori = [(n, x[0], x[1], x[2] if len(x) > 2 else {}) for n, casi in prove().items() if not quali or n in quali for x in casi]
    if rapide:
        lavori = [x for x in lavori if x[0] in ('anello', 'porta') and x[2][0] == 0 or CONF[0] in x[2] and not {*range(1, 12)} & {y for y in x[2] if isinstance(y, int)}]
    lavori.sort(key=lambda x: x[0] != 'grande')                 # le più lunghe per prime
    conti, errori = {n: collections.Counter() for n, *_ in lavori}, []
    with multiprocessing.get_context('fork').Pool(processi) as pool:
        for nome, arg, r, e in pool.imap_unordered(_uno, lavori):
            conti[nome]['casi'] += 1
            if e:
                errori.append((nome, arg, e))
                if primo_errore:
                    pool.terminate()
                    break
            else:
                conti[nome].update(r)
    return conti, errori


if __name__ == '__main__':
    a = argparse.ArgumentParser()
    a.add_argument('prove', nargs='*')
    a.add_argument('--processi', type=int, default=4)
    a.add_argument('--rapide', action='store_true', help='solo le misure piccole e i primi semi; si ferma al primo errore')
    a = a.parse_args()
    t0 = time.time()
    conti, errori = corri(a.prove, a.processi, a.rapide, a.rapide)
    for n, c in conti.items():
        print(f'{n}: ' + ', '.join(f'{k} {v}' for k, v in c.items()))
    for n, arg, e in errori[:6]:
        print(f'ERRORE in {n} {arg}: {e}')
    print(f'{sum(c["casi"] for c in conti.values())} casi, {len(errori)} errori, {time.time() - t0:.0f} s')
    sys.exit(bool(errori))
