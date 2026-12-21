"""Prove del modello di riferimento (`modello_rif.py`) contro il contratto ISA.md v1, copiate per la fase 3.

Fase 3: con FNX_ISA=2 ogni programma di queste prove è scritto con `isa` = 2 e Rn = R / 8 (256 con R = 2.048): le
prove che mandano un `SEND` sotto R − Rn si fermano con l'errore della v2 e hanno una versione v2 scritta a mano in
`test_v2.py` (elenco in V1_SOLO).

Le semantiche attese sono scritte qui con gli interi di Python, senza usare il codice del modello. Ogni prova è una
funzione `prova_*`; `test_guasti.py` le riesegue su copie del modello con un guasto messo apposta.

Uso: python3 test/test_modello.py   (dalla cartella motore/). Esce con 1 al primo errore.
"""
import hashlib
import json
import os
import random
import shutil
import sys
import tempfile

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
import isa as ISA  # noqa: E402
import modello_rif  # noqa: E402

MOD = modello_rif          # test_guasti.py lo sostituisce con un modello guasto
TAB = ISA.leggi_tabella()
VERSIONE = int(os.environ.get('FNX_ISA', '1'))       # fase 3: 1 = prove v1 come in fase 2, 2 = stessi programmi in v2


def asm(nome, **v):
    return ISA.codifica(TAB, nome, **v)


def programma(core, L=3, vcpl=None, F=1, NX=1, NY=1, R=2048, W=64, P=4096, **resto):
    """core: {(f, c): {'prog': [(nome, {campi})], 'init': [(r, v)], 'tabella': [...]}}."""
    doc = {'isa': VERSIONE, 'F': F, 'NX': NX, 'NY': NY, 'R': R, 'W': W, 'P': P, 'L': L, 'core': []}
    if VERSIONE == 2:
        doc['Rn'] = max(1, R // 8)
    istr = {}
    durata = 0
    for (f, c), k in core.items():
        voce = {'fpga': f, 'core': c, 'init': [list(x) for x in k.get('init', [])],
                'tabella': k.get('tabella', [0] * 32)}
        doc['core'].append(voce)
        istr[(f, c)] = [asm(n, **v) for n, v in k.get('prog', [])]
        durata = max(durata, sum(v['n'] if n == 'NOP' else 1 for n, v in k.get('prog', [])))
    doc['vcpl'] = vcpl if vcpl is not None else durata + L + 2 * (NX + NY) + 2
    doc.update(resto)
    return MOD.Programma(doc, istr, TAB)


def un_core(prog, init=(), L=3, uscite=None, **resto):
    """un core, le uscite sono registri: {'nome': (w, [r0, r1, ...])}."""
    u = {n: {'w': w, 'parole': [[0, 0, r] for r in rs]} for n, (w, rs) in (uscite or {}).items()}
    return programma({(0, 0): {'prog': prog, 'init': list(init), **resto.pop('core_extra', {})}}, L=L,
                     uscite=u, **resto)


def esegui(p, ingressi=None):
    m = MOD.Macchina(p)
    if ingressi:
        m.scrivi_ingressi(ingressi)
    return m, m.vcycle()


def errore(fn, testo):
    try:
        fn()
    except MOD.ErroreModello as e:
        assert testo in str(e), f'errore diverso: {e}'
        return
    raise AssertionError(f'doveva fermarsi con "{testo}"')


S16 = lambda x: x - 0x10000 if x & 0x8000 else x       # noqa: E731
BORDI = [0, 1, 2, 0x7FFF, 0x8000, 0x8001, 0xFFFE, 0xFFFF]
rnd = random.Random(2)


def coppie(n=60):
    out = [(a, b) for a in BORDI for b in BORDI]
    out += [(rnd.randrange(1 << 16), rnd.randrange(1 << 16)) for _ in range(n)]
    return out


# ---------------------------------------------------------------------------------------------------------------
# semantica di ogni istruzione

ATTESE = {
    'ADD': lambda a, b: (a + b) & 0xFFFF,
    'SUB': lambda a, b: (a - b) & 0xFFFF,
    'MUL': lambda a, b: (a * b) & 0xFFFF,
    'MULH': lambda a, b: (a * b) >> 16,
    'AND': lambda a, b: a & b,
    'OR': lambda a, b: a | b,
    'XOR': lambda a, b: a ^ b,
    'SEQ': lambda a, b: int(a == b),
    'SLTU': lambda a, b: int(a < b),
    'SLTS': lambda a, b: int(S16(a) < S16(b)),
}


def prova_due_operandi():
    """ogni operazione a due registri, e il riporto che lascia (GETC)."""
    for nome, f in ATTESE.items():
        for a, b in coppie(20):
            p = un_core([(nome, dict(rd=3, a=1, b=2)), ('NOP', dict(n=3)), ('GETC', dict(rd=4, a=3))],
                        init=[(1, a), (2, b)], uscite={'r': (16, [3]), 'c': (1, [4])})
            _, s = esegui(p)
            riporto = {'ADD': (a + b) >> 16, 'SUB': int(a < b)}.get(nome, 0)
            assert s['uscite'] == {'r': f(a, b), 'c': riporto}, (nome, a, b, s['uscite'])


def prova_costanti_e_spostamenti():
    for a, b in coppie(30):
        for k in (0, 1, 7, 15):
            p = un_core([('SHL', dict(rd=3, a=1, k=k)), ('SHR', dict(rd=4, a=1, k=k)), ('SRA', dict(rd=5, a=1, k=k)),
                         ('FSHR', dict(rd=6, a=1, b=2, k=k)), ('SET', dict(rd=7, v=b))],
                        init=[(1, a), (2, b)],
                        uscite={'shl': (16, [3]), 'shr': (16, [4]), 'sra': (16, [5]), 'fshr': (16, [6]), 'set': (16, [7])})
            _, s = esegui(p)
            assert s['uscite'] == {'shl': (a << k) & 0xFFFF, 'shr': a >> k, 'sra': (S16(a) >> k) & 0xFFFF,
                                   'fshr': ((b << 16 | a) >> k) & 0xFFFF, 'set': b}, (a, b, k, s['uscite'])


def prova_slice_mux_lut():
    for a, b in coppie(20):
        lo = rnd.randint(0, 15)
        w = rnd.randint(1, 16 - lo)
        c = rnd.randrange(1 << 16)
        d = rnd.randrange(1 << 16)
        t = rnd.randrange(1 << 16)
        p = un_core([('SLICE', dict(rd=5, a=1, lo=lo, w=w)), ('MUX', dict(rd=6, c=3, a=1, b=2)),
                     ('LUT', dict(rd=7, a=1, b=2, c=3, d=4, f=31))],
                    init=[(1, a), (2, b), (3, c), (4, d)], core_extra={'tabella': [0] * 31 + [t]},
                    uscite={'s': (16, [5]), 'm': (16, [6]), 'l': (16, [7])})
        _, s = esegui(p)
        attesa_lut = sum(((t >> ((a >> i & 1) | (b >> i & 1) << 1 | (c >> i & 1) << 2 | (d >> i & 1) << 3)) & 1) << i
                         for i in range(16))
        assert s['uscite'] == {'s': (a >> lo) & ((1 << w) - 1), 'm': a if c & 1 else b, 'l': attesa_lut}


def prova_catene_larghe():
    """somma, differenza, minore senza segno e prodotto a 64 bit fatti a parole di 16 bit (come farà il compilatore)."""
    for _ in range(40):
        x, y = rnd.randrange(1 << 64), rnd.choice([rnd.randrange(1 << 64), 0, (1 << 64) - 1])
        if rnd.random() < 0.2:
            y = x
        init = [(i, (x >> 16 * i) & 0xFFFF) for i in range(4)] + [(4 + i, (y >> 16 * i) & 0xFFFF) for i in range(4)]
        prog = [('ADD', dict(rd=10, a=0, b=4)), ('SUB', dict(rd=20, a=0, b=4)), ('NOP', dict(n=3))]
        for i in range(1, 4):
            prog += [('ADDC', dict(rd=10 + i, a=i, b=4 + i, c=10 + i - 1)),
                     ('SUBB', dict(rd=20 + i, a=i, b=4 + i, c=20 + i - 1)), ('NOP', dict(n=3))]
        prog += [('GETC', dict(rd=30, a=23))]
        # prodotto basso a 32 bit: x0*y0 + ((x0*y1 + x1*y0) << 16)
        prog += [('MUL', dict(rd=40, a=0, b=4)), ('MULH', dict(rd=41, a=0, b=4)), ('MUL', dict(rd=42, a=0, b=5)),
                 ('MUL', dict(rd=43, a=1, b=4)), ('NOP', dict(n=3)), ('ADD', dict(rd=44, a=41, b=42)),
                 ('NOP', dict(n=3)), ('ADD', dict(rd=45, a=44, b=43))]
        p = un_core(prog, init=init, uscite={'s': (64, [10, 11, 12, 13]), 'd': (64, [20, 21, 22, 23]),
                                              'ult': (1, [30]), 'm': (32, [40, 45])})
        _, s = esegui(p)
        assert s['uscite'] == {'s': (x + y) % (1 << 64), 'd': (x - y) % (1 << 64), 'ult': int(x < y),
                               'm': (x * y) % (1 << 32)}, (x, y, s['uscite'])


# ---------------------------------------------------------------------------------------------------------------
# tempi (ISA.md §2)

def prova_latenza():
    for L in (1, 2, 5, 14):
        # il valore nuovo si legge esattamente da t + L
        attesa = [('NOP', dict(n=L - 1))] if L > 1 else []       # SET al ciclo 0, OR al ciclo L
        p = un_core([('SET', dict(rd=1, v=7))] + attesa + [('OR', dict(rd=2, a=1, b=1))], L=L, uscite={'r': (16, [2])})
        _, s = esegui(p)
        assert s['uscite']['r'] == 7, L
        if L > 1:
            p = un_core([('SET', dict(rd=1, v=7))] + ([('NOP', dict(n=L - 2))] if L > 2 else []) +
                        [('OR', dict(rd=2, a=1, b=1))], L=L)
            errore(lambda: esegui(p), 'scrittura in volo')
    # al ciclo di emissione l'istruzione legge il valore vecchio: ADD r1, r1, r1 è permessa
    p = un_core([('ADD', dict(rd=1, a=1, b=1))], init=[(1, 5)], L=4, uscite={'r': (16, [1])})
    assert esegui(p)[1]['uscite']['r'] == 10
    # il riporto ha la stessa regola del valore
    p = un_core([('ADD', dict(rd=1, a=2, b=2)), ('GETC', dict(rd=3, a=1))], init=[(2, 0x8000)], L=3)
    errore(lambda: esegui(p), 'scrittura in volo')


def prova_un_effetto_in_volo():
    p = un_core([('SET', dict(rd=1, v=1)), ('SET', dict(rd=1, v=2))], L=3)
    errore(lambda: esegui(p), 'altro effetto in volo')
    # dopo t + L la scrittura nuova è permessa e vince
    p = un_core([('SET', dict(rd=1, v=1)), ('NOP', dict(n=2)), ('SET', dict(rd=1, v=2))], L=3, uscite={'r': (16, [1])})
    assert esegui(p)[1]['uscite']['r'] == 2
    # invio a sé stesso e scrittura della pipeline: il controesempio del revisore esterno (giro 1)
    p = un_core([('SEND', dict(core=0, rd=5, a=1)), ('ADD', dict(rd=5, a=1, b=1))], L=14, vcpl=40)
    errore(lambda: esegui(p), 'altro effetto in volo')


def prova_vcpl():
    errore(lambda: un_core([('NOP', dict(n=5))], vcpl=4), 'più di VCPL')
    p = un_core([('SET', dict(rd=1, v=1))], L=3, vcpl=2)
    errore(lambda: esegui(p), 'effetto visibile al ciclo 3, dopo VCPL = 2')
    p = un_core([('LST', dict(a=0, base=0, b=0, c=0))], L=3, vcpl=2)
    errore(lambda: esegui(p), 'effetto visibile al ciclo 3, dopo VCPL = 2')
    p = due_fpga([('XSEND', dict(slot=0, a=1))], vcpl=1)
    errore(lambda: esegui(p), 'effetto visibile al ciclo 2, dopo VCPL = 1')
    # invio che arriva all'ultimo ciclo: visibile a VCPL + 1
    p = programma({(0, 0): {'prog': [('SEND', dict(core=1, rd=1, a=1))]}, (0, 1): {}}, L=2, NX=2, vcpl=3)
    errore(lambda: esegui(p), 'effetto visibile al ciclo 4, dopo VCPL = 3')
    p = programma({(0, 0): {'prog': [('SEND', dict(core=1, rd=1, a=1))]}, (0, 1): {}}, L=2, NX=2, vcpl=4)
    esegui(p)
    p = un_core([('SET', dict(rd=1, v=1))], L=3, vcpl=3, uscite={'r': (16, [1])})
    assert esegui(p)[1]['uscite']['r'] == 1                       # t + L = VCPL è permesso
    errore(lambda: un_core([('NOP', dict(n=1))] * 5, P=4), 'più di P')


def prova_nop_conta_i_cicli():
    # SET a 0, poi NOP 4 (cicli 1-4), OR al ciclo 5: con L = 5 legge il valore nuovo; con NOP 3 no
    p = un_core([('SET', dict(rd=1, v=9)), ('NOP', dict(n=4)), ('OR', dict(rd=2, a=1, b=1))], L=5, uscite={'r': (16, [2])})
    assert esegui(p)[1]['uscite']['r'] == 9
    p = un_core([('SET', dict(rd=1, v=9)), ('NOP', dict(n=3)), ('OR', dict(rd=2, a=1, b=1))], L=5)
    errore(lambda: esegui(p), 'scrittura in volo')


# ---------------------------------------------------------------------------------------------------------------
# rete (ISA.md §4)

def prova_rete_tempi():
    NX, NY, L = 4, 3, 2
    for src in range(NX * NY):
        for dst in range(NX * NY):
            h = (dst % NX - src % NX) % NX + (dst // NX - src // NX) % NY
            arrivo = L + h                               # SEND al ciclo 0
            core = {(0, c): {} for c in range(NX * NY)}
            core[(0, src)] = {'prog': [('SEND', dict(core=dst, rd=9, a=1))], 'init': [(1, 0x1234)]}
            lettura = [('NOP', dict(n=arrivo + 1)), ('OR', dict(rd=10, a=9, b=9))]  # OR al ciclo arrivo + 1
            if dst == src:
                core[(0, dst)]['prog'] = [('SEND', dict(core=dst, rd=9, a=1))] + [('NOP', dict(n=arrivo))] + \
                    [('OR', dict(rd=10, a=9, b=9))]
            else:
                core[(0, dst)] = dict(core[(0, dst)], prog=lettura)
            p = programma(core, L=L, NX=NX, NY=NY, uscite={'r': {'w': 16, 'parole': [[0, dst, 10]]}})
            assert esegui(p)[1]['uscite']['r'] == 0x1234, (src, dst)
            # al ciclo dell'arrivo (un ciclo prima che sia visibile): lettura con l'invio in volo
            if dst != src:
                core[(0, dst)] = dict(core[(0, dst)], prog=[('NOP', dict(n=arrivo)), ('OR', dict(rd=10, a=9, b=9))])
                p = programma(core, L=L, NX=NX, NY=NY)
                errore(lambda: esegui(p), 'scrittura in volo')


def prova_rete_collisioni():
    # 1 x 4: core 0 manda a 2 e core 1 manda a 3, tutti e due al ciclo 0: il messaggio di 0 passa da 1 al ciclo L+1,
    # quello di 1 parte da 1 al ciclo L -> nessuna collisione; core 1 al ciclo 1 sì
    base = {(0, c): {} for c in range(4)}
    ok = dict(base)
    ok[(0, 0)] = {'prog': [('SEND', dict(core=2, rd=1, a=1))]}
    ok[(0, 1)] = {'prog': [('SEND', dict(core=3, rd=1, a=1))]}
    esegui(programma(ok, L=2, NX=4))
    ko = dict(ok)
    ko[(0, 1)] = {'prog': [('NOP', dict(n=1)), ('SEND', dict(core=3, rd=1, a=1))]}
    errore(lambda: esegui(programma(ko, L=2, NX=4)), 'collisione')
    # due arrivi nello stesso core nello stesso ciclo (da x e da y)
    due = {(0, c): {} for c in range(4)}
    due[(0, 0)] = {'prog': [('SEND', dict(core=3, rd=1, a=1))]}      # (0,0) -> (1,1): x poi y, 2 salti
    due[(0, 2)] = {'prog': [('NOP', dict(n=1)), ('SEND', dict(core=3, rd=2, a=1))]}   # (0,1) -> (1,1): 1 salto
    errore(lambda: esegui(programma(due, L=2, NX=2, NY=2)), 'due arrivi')
    errore(lambda: programma({(0, 0): {'prog': [('SEND', dict(core=4, rd=1, a=1))]}}, NX=2, NY=2), 'non è nel programma')
    errore(lambda: programma({(0, 0): {'prog': [('SEND', dict(core=1, rd=1, a=1))]}}, NX=2, NY=2), 'non è nel programma')


# ---------------------------------------------------------------------------------------------------------------
# memoria (ISA.md §2, §6)

def prova_memoria():
    # LST con predicato 1 e 0, poi LLD; voce da 2 parole letta per nome
    prog = [('LST', dict(a=1, base=10, b=2, c=3)), ('LST', dict(a=1, base=11, b=4, c=5)),
            ('LST', dict(a=0, base=20, b=4, c=3)), ('NOP', dict(n=3)),
            ('LLD', dict(rd=6, a=1, base=10)), ('LLD', dict(rd=7, a=1, base=11))]
    p = un_core(prog, init=[(1, 2), (2, 0xBEEF), (3, 1), (4, 0x00AA), (5, 0xFFFE)], L=3,
                uscite={'x': (16, [6]), 'y': (16, [7])},
                memorie={'m': {'fpga': 0, 'core': 0, 'base': 10, 'parole_per_voce': 2, 'profondita': 3, 'w': 24}})
    _, s = esegui(p)
    assert s['uscite'] == {'x': 0xBEEF, 'y': 0}
    assert s['memorie']['m'] == [0, 0xBEEF, 0], s['memorie']      # voce 1 = parole 12, 13 -> M[12]=BEEF, M[13]=0
    # bit sopra la larghezza nella memoria: errore
    prog = [('LST', dict(a=0, base=13, b=2, c=3))]
    p = un_core(prog, init=[(2, 0x100), (3, 1)], L=1,
                memorie={'m': {'fpga': 0, 'core': 0, 'base': 10, 'parole_per_voce': 2, 'profondita': 3, 'w': 24}})
    errore(lambda: esegui(p), 'sopra la larghezza')
    # LLD nella finestra di un LST allo stesso indirizzo; a un altro indirizzo va bene
    p = un_core([('LST', dict(a=0, base=5, b=1, c=1)), ('LLD', dict(rd=2, a=0, base=5))], L=3)
    errore(lambda: esegui(p), 'LST in volo')
    p = un_core([('LST', dict(a=0, base=5, b=1, c=1)), ('LLD', dict(rd=2, a=0, base=6))], L=3)
    esegui(p)
    # anche con predicato 0 l'LST è in volo (ISA.md §2: il compilatore evita la finestra)
    p = un_core([('LST', dict(a=0, base=5, b=1, c=0)), ('LLD', dict(rd=2, a=0, base=5))], L=3)
    errore(lambda: esegui(p), 'LST in volo')
    # fuori dalla memoria locale
    p = un_core([('LLD', dict(rd=2, a=1, base=63))], init=[(1, 1)], W=64)
    errore(lambda: esegui(p), 'fuori dalla memoria locale')
    p = un_core([('LST', dict(a=1, base=63, b=1, c=0))], init=[(1, 1)], W=64)
    errore(lambda: esegui(p), 'fuori dalla memoria locale')
    errore(lambda: un_core([], memorie={'m': {'fpga': 0, 'core': 0, 'base': 60, 'parole_per_voce': 1,
                                               'profondita': 5, 'w': 16}}, W=64), 'fuori dalla memoria locale')
    errore(lambda: un_core([], memorie={'m': {'fpga': 0, 'core': 0, 'base': 0, 'parole_per_voce': 1, 'profondita': 5, 'w': 16},
                                        'n': {'fpga': 0, 'core': 0, 'base': 4, 'parole_per_voce': 1, 'profondita': 2, 'w': 8}}),
           'si sovrappongono')
    # la memoria resta da un Vcycle all'altro
    p = un_core([('LLD', dict(rd=2, a=0, base=0)), ('NOP', dict(n=3)), ('ADD', dict(rd=3, a=2, b=1)), ('NOP', dict(n=3)),
                 ('LST', dict(a=0, base=0, b=3, c=1))], init=[(1, 1)], L=3,
                memorie={'m': {'fpga': 0, 'core': 0, 'base': 0, 'parole_per_voce': 1, 'profondita': 1, 'w': 16}})
    m = MOD.Macchina(p)
    assert [m.vcycle()['memorie']['m'][0] for _ in range(4)] == [1, 2, 3, 4]


# ---------------------------------------------------------------------------------------------------------------
# scambio fra FPGA, ingressi, nomi (ISA.md §5, §6)

def due_fpga(prog0, prog1=(), copie=True, scambi=None, **resto):
    core = {(0, 0): {'prog': list(prog0), 'init': [(1, 0)]}, (1, 0): {'prog': list(prog1), 'init': [(1, 0)]}}
    reg = {'cnt': {'w': 16, 'padrone': [[0, 0, 1]], 'copie': [[[1, 0, 1]]] if copie else []}}
    return programma(core, L=2, F=2, registri=reg,
                     scambi=scambi if scambi is not None else [{'fpga': 0, 'casella': 0, 'destinazioni': [[1, 0, 1]]}],
                     **resto)


def prova_scambio():
    # contatore calcolato in FPGA 0 e copiato in FPGA 1: il controesempio del revisore esterno (giro 1)
    p = due_fpga([('ADD', dict(rd=1, a=1, b=2)), ('NOP', dict(n=2)), ('XSEND', dict(slot=0, a=1))], copie=True)
    p.core[(0, 0)]['init'].append((2, 1))
    m = MOD.Macchina(p)
    m.V[(0, 0)][2] = 1
    assert [m.vcycle()['registri']['cnt'] for _ in range(5)] == [1, 2, 3, 4, 5]
    assert m.V[(1, 0)][1] == 5
    # casella non scritta, scritta due volte, fuori tabella
    p = due_fpga([('NOP', dict(n=1))])
    errore(lambda: esegui(p), 'non scritte')
    p = due_fpga([('XSEND', dict(slot=0, a=1)), ('XSEND', dict(slot=0, a=1))])
    errore(lambda: esegui(p), 'due volte')
    p = due_fpga([('XSEND', dict(slot=0, a=1)), ('XSEND', dict(slot=1, a=1))])
    errore(lambda: esegui(p), 'non è nella tabella')
    # una copia non riempita dallo scambio: diversa dal padrone dopo lo scambio
    p = due_fpga([('SET', dict(rd=1, v=3)), ('XSEND', dict(slot=0, a=2))])
    errore(lambda: esegui(p), 'copia dopo lo scambio')


def prova_ingressi_e_nomi():
    ing = {'x': {'w': 20, 'parole': [[[0, 0, 1]], [[0, 0, 2]]]}}
    p = un_core([('ADD', dict(rd=3, a=1, b=1)), ('OR', dict(rd=4, a=2, b=2))], uscite={'y': (20, [3, 4])},
                ingressi=ing)
    m = MOD.Macchina(p)
    m.scrivi_ingressi({'x': 0x5_1234})
    assert m.vcycle()['uscite']['y'] == 0x5_2468
    m.scrivi_ingressi({'x': 0x7_8000})                     # 0x8000 + 0x8000: la parola bassa trabocca, nessun riporto
    assert m.vcycle()['uscite']['y'] == 0x7_0000
    errore(lambda: MOD.Macchina(p).scrivi_ingressi({'x': 1 << 20}), 'non sta')
    errore(lambda: MOD.Macchina(p).scrivi_ingressi({'z': 1}), 'sconosciuto')
    errore(lambda: MOD.Macchina(p).scrivi_ingressi({'x': 1.0}), 'non è un intero')
    errore(lambda: MOD.Macchina(p).vcycle(), 'ingressi non scritti')        # ISA.md §6: ogni ciclo tutti
    # dopo un errore la macchina non riparte
    m = MOD.Macchina(p)
    errore(lambda: m.vcycle(), 'ingressi non scritti')
    errore(lambda: m.scrivi_ingressi({'x': 1}), 'va ricreata')
    # una maschera dimenticata: ADD della parola alta lascia il bit 4 acceso in un nome largo 20 bit
    p = un_core([('ADD', dict(rd=3, a=1, b=1))], init=[(1, 0x8)], uscite={'y': (20, [4, 3])})
    errore(lambda: esegui(p), 'sopra la larghezza')
    errore(lambda: un_core([], uscite={'y': (20, [3])}), 'parole per 20 bit')


def nuovo_sha(base):
    with open(base + '.fnxp.bin', 'rb') as f:
        dati = f.read()
    with open(base + '.fnxp.json') as f:
        j = json.load(f)
    j['bin_sha256'] = hashlib.sha256(dati).hexdigest()
    with open(base + '.fnxp.json', 'w') as f:
        json.dump(j, f)


def prova_programma_su_file():
    d = tempfile.mkdtemp()
    try:
        prog = [('SET', dict(rd=1, v=0xABCD)), ('NOP', dict(n=3)), ('XOR', dict(rd=2, a=1, b=1))]
        p0 = un_core(prog, uscite={'r': (16, [1])})
        doc = {'isa': 1, 'F': 1, 'NX': 1, 'NY': 1, 'R': 2048, 'W': 64, 'P': 4096, 'L': 3, 'vcpl': p0.vcpl,
               'core': [{'fpga': 0, 'core': 0, 'init': [], 'tabella': [0] * 32}],
               'uscite': {'r': {'w': 16, 'parole': [[0, 0, 1]]}}}
        MOD.scrivi_file(os.path.join(d, 'x'), doc, {(0, 0): [asm(n, **v) for n, v in prog]})
        assert os.path.getsize(os.path.join(d, 'x.fnxp.bin')) == 24
        p = MOD.Programma.da_file(os.path.join(d, 'x'), TAB)
        assert esegui(p)[1]['uscite']['r'] == 0xABCD
        with open(os.path.join(d, 'x.fnxp.bin'), 'ab') as f:
            f.write(b'\0' * 3)
        errore(lambda: MOD.Programma.da_file(os.path.join(d, 'x'), TAB), 'bin_sha256 diverso')
        nuovo_sha(os.path.join(d, 'x'))                  # stesso sha: ora si vede il controllo sulla lunghezza
        errore(lambda: MOD.Programma.da_file(os.path.join(d, 'x'), TAB), 'multiplo di 8')
    finally:
        shutil.rmtree(d)
    errore(lambda: MOD.Programma({'isa': 3}, {}, TAB), 'versioni 1 e 2')
    errore(lambda: un_core([], R=4096), 'parametro R: 4096 fuori 1-2048')
    errore(lambda: un_core([], F=9), 'parametro F: 9 fuori 1-8')
    errore(lambda: un_core([], NX=64, NY=64), 'tetto della codifica')
    errore(lambda: un_core([('ADD', dict(rd=100, a=0, b=0))], R=64), 'fuori 0-63')


def prova_send_al_ciclo_di_emissione():
    """ISA.md §2: l'invio è in volo dal ciclo dopo l'emissione; allo stesso ciclo il core di arrivo legge il vecchio."""
    p = programma({(0, 0): {'prog': [('SEND', dict(core=1, rd=1, a=2))], 'init': [(2, 7)]},
                   (0, 1): {'prog': [('OR', dict(rd=3, a=1, b=1))], 'init': [(1, 5)]}},
                  L=2, NX=2, uscite={'r': {'w': 16, 'parole': [[0, 1, 3]]}})
    assert esegui(p)[1]['uscite']['r'] == 5
    p = programma({(0, 0): {'prog': [('SEND', dict(core=1, rd=1, a=2))], 'init': [(2, 7)]},
                   (0, 1): {'prog': [('NOP', dict(n=1)), ('OR', dict(rd=3, a=1, b=1))], 'init': [(1, 5)]}}, L=2, NX=2)
    errore(lambda: esegui(p), 'scrittura in volo')


def prova_riporto_azzerato_dall_host():
    """ISA.md §5 e §6: ingressi e scambi scrivono C = 0."""
    ing = {'x': {'w': 16, 'parole': [[[0, 0, 1]]]}}
    p = un_core([('GETC', dict(rd=2, a=1))], uscite={'c': (1, [2])}, ingressi=ing)
    m = MOD.Macchina(p)
    m.C[(0, 0)][1] = 1
    m.scrivi_ingressi({'x': 3})
    assert m.vcycle()['uscite']['c'] == 0
    p = due_fpga([('XSEND', dict(slot=0, a=1))], [('GETC', dict(rd=2, a=1))], copie=False,
                 uscite={'c': {'w': 1, 'parole': [[1, 0, 2]]}})
    m = MOD.Macchina(p)
    m.C[(1, 0)][1] = 1
    m.vcycle()
    assert m.C[(1, 0)][1] == 0 and m.vcycle()['uscite']['c'] == 0


def prova_programma_malformato():
    def doc(**cambia):
        d = {'isa': 1, 'F': 1, 'NX': 2, 'NY': 1, 'R': 64, 'W': 64, 'P': 16, 'L': 2, 'vcpl': 10,
             'core': [{'fpga': 0, 'core': 0, 'init': [], 'tabella': [0] * 32},
                      {'fpga': 0, 'core': 1, 'init': [], 'tabella': [0] * 32}]}
        d.update(cambia)
        return d
    P = lambda d, istr=None: MOD.Programma(d, istr or {}, TAB)        # noqa: E731
    P(doc())
    c0 = {'fpga': 0, 'core': 0, 'init': [], 'tabella': [0] * 32}
    errore(lambda: P(doc(core=[c0, dict(c0)])), 'ripetuto')
    errore(lambda: P(doc(core=[dict(c0, init=[[1, 0x10000]])])), 'valore iniziale')
    errore(lambda: P(doc(core=[dict(c0, init=[[1, 1.5]])])), 'non è un intero')
    errore(lambda: P(doc(core=[dict(c0, init=[[1, 2], [1, 3]])])), 'ripetuto')
    errore(lambda: P(doc(core=[dict(c0, tabella=[0] * 31)])), '32 voci')
    errore(lambda: P(doc(core=[dict(c0, tabella=[0] * 31 + [True])])), 'non è un intero')
    errore(lambda: P(doc(core=[{'fpga': 0, 'core': 0}])), 'malformato')
    errore(lambda: P(doc(), {(0, 5): []}), 'non è nel programma')
    d = doc()
    del d['vcpl']
    errore(lambda: P(d), 'vcpl mancante')
    errore(lambda: P(doc(vcpl=-1)), 'vcpl')
    errore(lambda: P(doc(F=True)), 'non è un intero')
    errore(lambda: P(doc(core=[dict(c0, core=2)])), 'core')
    sc = {'fpga': 0, 'casella': 0, 'destinazioni': [[0, 1, 1]]}
    errore(lambda: P(doc(scambi=[sc, dict(sc)])), 'ripetuta')
    errore(lambda: P(doc(scambi=[dict(sc, fpga=1)])), 'fpga')
    errore(lambda: P(doc(scambi=[dict(sc, casella=0x10000)])), 'casella')
    errore(lambda: P(doc(scambi=[{'fpga': 0, 'destinazioni': []}])), 'malformato')
    # un core del toro che non è nel programma: errore al caricamento, non KeyError durante la corsa
    d1 = doc(core=[c0])
    errore(lambda: P(dict(d1, uscite={'y': {'w': 16, 'parole': [[0, 1, 3]]}})), 'non nel programma')
    errore(lambda: P(dict(d1, memorie={'m': {'fpga': 0, 'core': 1, 'base': 0, 'parole_per_voce': 1,
                                            'profondita': 1, 'w': 16}})), 'non nel programma')
    errore(lambda: P(dict(d1, uscite={'y': {'w': 0, 'parole': []}})), 'larghezza')
    errore(lambda: P(dict(d1, registri={'q': {'w': 16, 'padrone': [[0, 0, 1]], 'copie': [[[0, 0, 2], [0, 0, 3]]]}})),
           'copia con 2 parole')
    # posti scritti dall'host: una volta sola, mai un padrone
    ing = {'a': {'w': 8, 'parole': [[[0, 0, 1]]]}, 'b': {'w': 8, 'parole': [[[0, 0, 1]]]}}
    errore(lambda: P(dict(d1, ingressi=ing)), 'già scritto dall')
    errore(lambda: P(dict(d1, ingressi={'a': ing['a']}, scambi=[{'fpga': 0, 'casella': 0, 'destinazioni': [[0, 0, 1]]}])),
           'già scritto dall')
    errore(lambda: P(dict(d1, ingressi={'a': ing['a']}, registri={'q': {'w': 8, 'padrone': [[0, 0, 1]]}})),
           'scritto dall\'host')


def prova_file_binario_coerente():
    d = tempfile.mkdtemp()
    try:
        base = os.path.join(d, 'x')
        doc = {'isa': 1, 'F': 1, 'NX': 2, 'NY': 1, 'R': 64, 'W': 64, 'P': 16, 'L': 2, 'vcpl': 10,
               'core': [{'fpga': 0, 'core': 0, 'init': [], 'tabella': [0] * 32},
                        {'fpga': 0, 'core': 1, 'init': [], 'tabella': [0] * 32}]}
        copia = json.dumps(doc)
        istr = {(0, 0): [asm('SET', rd=1, v=1)], (0, 1): [asm('SET', rd=1, v=2), asm('SET', rd=2, v=3)]}
        MOD.scrivi_file(base, doc, istr)
        assert json.dumps(doc) == copia                       # il documento del chiamante non cambia
        assert not [f for f in os.listdir(d) if f.endswith('.tmp')]
        p = MOD.Programma.da_file(base, TAB)
        assert [len(p.core[k]['prog']) for k in ((0, 0), (0, 1))] == [1, 2]

        def rovina(fn):
            with open(base + '.fnxp.json') as f:
                j = json.load(f)
            fn(j)
            with open(base + '.fnxp.json', 'w') as f:
                json.dump(j, f)
        rovina(lambda j: j['core'][1].update(inizio=0))      # programmi sovrapposti
        errore(lambda: MOD.Programma.da_file(base, TAB), 'non seguono')
        rovina(lambda j: j['core'][1].update(inizio=1, lunghezza=1))   # una istruzione avanza nel file
        errore(lambda: MOD.Programma.da_file(base, TAB), 'in più')
        rovina(lambda j: j['core'][1].update(lunghezza=5))
        errore(lambda: MOD.Programma.da_file(base, TAB), 'escono dal file')
    finally:
        shutil.rmtree(d)


def prova_macchina_ferma_dopo_errore():
    # una casella mai scritta: l'errore arriva a fine Vcycle, dopo gli effetti; la macchina non riparte
    p = due_fpga([('ADD', dict(rd=1, a=1, b=1))], copie=False)
    m = MOD.Macchina(p)
    errore(lambda: m.vcycle(), 'Vcycle 0')
    errore(lambda: m.vcycle(), 'va ricreata')


def prova_file_e_tipi_controllati():
    d = tempfile.mkdtemp()
    try:
        base = os.path.join(d, 'x')
        doc = {'isa': 1, 'F': 1, 'NX': 1, 'NY': 1, 'R': 64, 'W': 64, 'P': 16, 'L': 2, 'vcpl': 10,
               'core': [{'fpga': 0, 'core': 0, 'init': [], 'tabella': [0] * 32}]}
        # istruzioni per un core che il JSON non elenca: non si scrive niente
        istr = {(0, 0): [asm('SET', rd=1, v=1)], (0, 1): [asm('SET', rd=1, v=2)]}
        errore(lambda: MOD.scrivi_file(base, doc, istr, TAB), '(0, 1)')
        assert not os.listdir(d)
        MOD.scrivi_file(base, doc, {(0, 0): [asm('SET', rd=1, v=1)]}, TAB)
        with open(base + '.fnxp.json') as f:
            testo = f.read()
        # chiave ripetuta, JSON rotto, file mancante: sempre ErroreModello
        with open(base + '.fnxp.json', 'w') as f:
            f.write(testo[:-1] + ', "L": 3}')
        errore(lambda: MOD.Programma.da_file(base, TAB), "'L' ripetuta")
        with open(base + '.fnxp.json', 'w') as f:
            f.write(testo[:-1])
        errore(lambda: MOD.Programma.da_file(base, TAB), 'illeggibile')
        errore(lambda: MOD.Programma.da_file(os.path.join(d, 'nessuno'), TAB), 'illeggibile')
        # inizio booleano (True == 0 non deve passare)
        j = json.loads(testo)
        j['core'][0]['inizio'] = False
        with open(base + '.fnxp.json', 'w') as f:
            json.dump(j, f)
        errore(lambda: MOD.Programma.da_file(base, TAB), 'non è un intero')
    finally:
        shutil.rmtree(d)
    # coordinate di un posto: bool e float rifiutati
    errore(lambda: un_core([], uscite=None, registri={'q': {'w': 16, 'padrone': [[False, 0, 1]]}}), 'non è un intero')
    errore(lambda: un_core([], uscite=None, registri={'q': {'w': 16, 'padrone': [[0, 0.0, 1]]}}), 'non è un intero')


def prova_ingresso_sbagliato_non_ferma():
    p = un_core([('ADD', dict(rd=2, a=1, b=1))], uscite={'y': (16, [2])},
                ingressi={'a': {'w': 16, 'parole': [[[0, 0, 1]]]}})
    m = MOD.Macchina(p)
    errore(lambda: m.scrivi_ingressi({'a': 3, 'zz': 1}), 'sconosciuto')
    errore(lambda: m.scrivi_ingressi({'a': 1 << 16}), 'non sta')
    m.scrivi_ingressi({'a': 5})
    assert m.vcycle()['uscite']['y'] == 10


def prova_interruzione_ferma_la_macchina():
    p = un_core([('SET', dict(rd=1, v=1))])
    m = MOD.Macchina(p)

    def interrotto():
        raise KeyboardInterrupt
    m._vcycle = interrotto
    try:
        m.vcycle()
    except KeyboardInterrupt:
        pass
    else:
        raise AssertionError('KeyboardInterrupt perso')
    try:
        errore(lambda: m.vcycle(), 'va ricreata')
    except KeyboardInterrupt:              # la macchina è ripartita: è un errore della prova, non un'interruzione
        raise AssertionError('la macchina è ripartita dopo un\'interruzione') from None


def prova_bordi_della_finestra_lst():
    # LST al ciclo 0 (L = 3): in volo nei cicli 1-2, il valore nuovo si legge dal ciclo 3
    for nop, atteso in ((1, None), (2, 7)):
        prog = [('LST', dict(a=0, base=5, b=1, c=3)), ('NOP', dict(n=nop)), ('LLD', dict(rd=2, a=0, base=5))]
        p = un_core(prog, init=[(1, 7), (3, 1)], L=3, uscite={'y': (16, [2])})
        if atteso is None:
            errore(lambda: esegui(p), 'LST in volo')         # ciclo 2 = t + L - 1
        else:
            assert esegui(p)[1]['uscite']['y'] == atteso    # ciclo 3 = t + L


def prova_riporto_zero_per_le_altre():
    # ISA.md §3: C[rd] = 0 per ogni istruzione che non è ADD, ADDC, SUB, SUBB; si vede con un ADDC che legge C[5]
    valori = {'k': 1, 'lo': 0, 'w': 1, 'n': 1, 'v': 1, 'base': 0, 'core': 0, 'f': 0}
    provate = []
    for nome, i in TAB.items():
        if 'rd' not in i.campi or nome in ('ADD', 'ADDC', 'SUB', 'SUBB'):
            continue
        campi = {c: (5 if c == 'rd' else valori.get(c, 1)) for c in i.campi}
        if nome == 'LLD':
            campi['a'] = 0                                 # indirizzo 0, non 0xFFFF
        prog = [(nome, campi), ('NOP', dict(n=5)), ('ADDC', dict(rd=6, a=0, b=0, c=5))]
        p = un_core(prog, init=[(1, 0xFFFF)], L=3, uscite={'c': (16, [6])})
        assert esegui(p)[1]['uscite']['c'] == 0, nome
        provate.append(nome)
    assert len(provate) == 19, provate                     # tutte le istruzioni che scrivono rd senza riporto


def prova_controlli_del_documento():
    errore(lambda: programma({(1, 0): {}}, F=1), 'fpga: 1 fuori 0-0')
    errore(lambda: un_core([], memorie={'m': {'fpga': 0, 'core': 0, 'base': 0, 'parole_per_voce': 1,
                                               'profondita': 1, 'w': 24}}), 'parole per voce 1 per 24 bit')
    errore(lambda: un_core([], W=65536), 'parametro W: 65536 fuori 1-32768')
    errore(lambda: un_core([], init=[(-1, 5)]), 'registro: -1 fuori')
    errore(lambda: un_core([], isa=True), 'versioni 1 e 2')
    errore(lambda: un_core([], isa=1.0), 'versioni 1 e 2')
    errore(lambda: un_core([], ingressi={1: {'w': 8, 'parole': [[[0, 0, 1]]]}}), 'non è un testo')
    # la tabella delle funzioni è copiata: cambiare il documento dopo il caricamento non cambia il programma
    doc = {'isa': 1, 'F': 1, 'NX': 1, 'NY': 1, 'R': 64, 'W': 64, 'P': 16, 'L': 1, 'vcpl': 4,
           'core': [{'fpga': 0, 'core': 0, 'init': [[1, 0xFFFF]], 'tabella': [0xFFFF] * 32}],
           'uscite': {'y': {'w': 16, 'parole': [[0, 0, 2]]}}}
    p = MOD.Programma(doc, {(0, 0): [asm('LUT', rd=2, a=1, b=1, c=1, d=1, f=0)]}, TAB)
    doc['core'][0]['tabella'][0] = 0
    assert esegui(p)[1]['uscite']['y'] == 0xFFFF
    m = MOD.Macchina(p)
    errore(lambda: m.scrivi_ingressi([('x', 1)]), 'dizionario')
    d = tempfile.mkdtemp()
    try:
        with open(os.path.join(d, 'x.fnxp.json'), 'w') as f:
            f.write('[' * 200000 + ']' * 200000)
        with open(os.path.join(d, 'x.fnxp.bin'), 'wb') as f:
            pass
        errore(lambda: MOD.Programma.da_file(os.path.join(d, 'x'), TAB), 'illeggibile')
    finally:
        shutil.rmtree(d)


def prova_invii_su_due_fpga_nello_stesso_ciclo():
    # stesso collegamento e stesso arrivo, ma in due FPGA diverse: nessuna collisione
    core = {(f, c): {} for f in (0, 1) for c in (0, 1)}
    for f in (0, 1):
        core[(f, 0)] = {'prog': [('SEND', dict(core=1, rd=9, a=1))], 'init': [(1, 0x100 + f)]}
    reg = {'a': {'w': 16, 'padrone': [[0, 1, 9]]}, 'b': {'w': 16, 'padrone': [[1, 1, 9]]}}
    p = programma(core, L=2, F=2, NX=2, registri=reg, scambi=[])
    assert esegui(p)[1]['registri'] == {'a': 0x100, 'b': 0x101}


def prova_scambio_a_16_bit():
    p = due_fpga([('SET', dict(rd=1, v=0xABCD)), ('NOP', dict(n=1)), ('XSEND', dict(slot=0, a=1))])
    m = MOD.Macchina(p)
    assert m.vcycle()['registri']['cnt'] == 0xABCD
    assert m.V[(1, 0)][1] == 0xABCD


# fase 3: prove con un SEND sotto R − Rn; con FNX_ISA=2 le salta qui e le fa test_v2.py, riscritte con i registri
# della rete
V1_SOLO = ('prova_un_effetto_in_volo', 'prova_vcpl', 'prova_rete_tempi', 'prova_rete_collisioni',
           'prova_send_al_ciclo_di_emissione', 'prova_riporto_zero_per_le_altre',
           'prova_invii_su_due_fpga_nello_stesso_ciclo')

if __name__ == '__main__':
    n = 0
    for nome, f in list(globals().items()):
        if nome.startswith('prova_') and not (VERSIONE == 2 and nome in V1_SOLO):
            f()
            n += 1
    print(f'test_modello (isa {VERSIONE}): {n} prove passate')
