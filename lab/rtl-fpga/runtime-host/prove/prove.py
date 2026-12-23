"""Tutte le prove del nucleo (PROGETTO-runtime.md §7).

  python3 prove/prove.py [--asan] [--processi N] [--semi N] [nome ...]

Senza nomi le fa tutte, divise in pezzi indipendenti. Ogni pezzo ha i suoi semi fissi: il risultato non dipende dalla macchina.
Esce con 1 se una fallisce; si ferma alla prima."""
import argparse
import collections
import concurrent.futures as cf
import ctypes as C
import hashlib
import json
import os
import random
import struct
import subprocess
import sys
import tempfile
import time

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, QUI)


# ---------------------------------------------------------------------------------------------- JSON e sha256
def prova_json(da, a):
    import lib
    V = C.c_void_p

    class Nodo(C.Structure):
        _fields_ = [('v', C.c_int64), ('segue', C.c_uint32), ('n', C.c_uint32), ('chiave', C.c_size_t), ('tipo', C.c_uint8)]

    class Doc(C.Structure):
        _fields_ = [('t', V), ('x', C.POINTER(Nodo)), ('n', C.c_size_t), ('cap', C.c_size_t)]
    leggi = lib.L.fnx_json_leggi
    leggi.argtypes = [C.POINTER(Doc), V, C.c_size_t, C.c_char_p, C.c_size_t]

    def nostro(testo, dopo=b'"'):
        """`dopo`: il byte subito dopo il testo, che non si deve guardare"""
        t, d, err = C.create_string_buffer(testo + dopo, len(testo) + 1), Doc.from_buffer_copy(b'\xa5' * C.sizeof(Doc)), C.create_string_buffer(256)
        e = leggi(C.byref(d), t, len(testo), err, 256)
        assert (e == 1) == bool(err.value), 'errore senza testo'
        try:
            if e:
                return None

            def stringa(da):
                return C.string_at(C.addressof(t) + da).decode()

            def valore(i):
                x = d.x[i]
                if x.tipo < 3:
                    return [None, False, True][x.tipo]
                if x.tipo == 3:
                    return x.v
                if x.tipo in (4, 5):
                    s = C.string_at(C.addressof(t) + x.v, x.n).decode()
                    return int(s) if x.tipo == 4 else float(s)
                if x.tipo == 6:
                    assert len(stringa(x.v).encode()) == x.n
                    return stringa(x.v)
                figli, k = [], i + 1 if x.n else 0
                while k:
                    figli.append((stringa(d.x[k].chiave) if x.tipo == 8 else None, valore(k)))
                    k = d.x[k].segue
                assert len(figli) == x.n
                return dict(figli) if x.tipo == 8 else [v for _k, v in figli]
            return [valore(0)]
        finally:
            lib.L.fnx_json_libera(C.byref(d))
            assert not d.x and not d.n

    def no(*_a):
        raise ValueError

    def coppie(p):
        return dict(p) if len(dict(p)) == len(p) else no()

    def di_python(testo):
        try:
            s = testo.decode('utf-8')
            v = json.loads(s, object_pairs_hook=coppie, parse_constant=no)
        except (ValueError, RecursionError):
            return None

        def brutta(v):                          # Python li prende: mezzi caratteri e zeri dentro un testo
            if isinstance(v, str):
                return '\0' in v or any(0xd800 <= ord(c) < 0xe000 for c in v)
            return any(map(brutta, v)) if isinstance(v, list) else isinstance(v, dict) and any(brutta(k) or brutta(x) for k, x in v.items())
        return None if brutta(v) else [v]
    fissi = ['', ' ', '0', '-0', '01', '-', '1.', '.5', '1e5', '1E+5', '1e', '-1.5e-3', '9223372036854775807', '9223372036854775808',
             '-9223372036854775807', '-9223372036854775808', '-9223372036854775809', '1' * 400, 'NaN', 'Infinity', '-Infinity', 'nul', 'nulla', 'true', 'false', 'null', '[]', '{}',
             '[1,]', '[,1]', '[1 2]', '{"a":1,}', '{"a" 1}', '{a:1}', '{"a":1,"a":2}', '{"a":1,"\\u0061":2}', '{"a":{"b":1,"b":1}}', '[1]x', '"', '"\\"',
             '"\\x"', '"\\u12"', '"\\u12g4"', '"\\ud83d\\ude00"', '"\\ud83d"', '"\\ude00"', '"\\ud83d\\u0041"', '"\\u0000"', '"\\ud800\\udc00\\udbff\\udfff\\uffff\\u07ff\\u0800\\u007f\\u0080"', '"\\u00e9\\u20ac"', '"\t"', '"\\t\\n\\r\\b\\f\\/\\\\\\""',
             '"é€😀"', '{"":1}', '[[[[]]]]', '[' * 100 + ']' * 100, '\ufeff1', '1 ', '\t[ 1 , 2 ]\r\n', '{"a":[1,{"b":null}],"c":"d"}', '{"A9":1,"B9":2}',
             '"\u07ff\u0800\ud7ff\ue000\uffff\U00010000\U0010ffff"', '{ }', '[ ]', '{ "a" : 1 , "b" :[ ] }', '{"a" :1}', '{"a"\n:\t[\r{ } ]}']
    prove = [x.encode() for x in fissi] + [b'"\xff"', b'"\xc0\x80"', b'"\xed\xa0\x80"', b'"\xf4\x90\x80\x80"', b'"\xe2\x82"', b'"\xf0\x80\x80\x80"', b'"\xe0\x80\x80"', b'"\xc1\xbf"', b'"\xf4\x8f\xbf\xbf"']
    for t in prove:
        for dopo in b'"', b'5', b'e', b'+', b':', b']', b'}', b'\x80', b'\0':
            assert nostro(t, dopo) == di_python(t), f'JSON {t[:60]!r}: {nostro(t, dopo)} invece di {di_python(t)}'
    # testi rotti oltre i primi 16 byte, che Python tiene in un posto suo: qui AddressSanitizer vede chi legge o scrive fuori
    for t, dopo in (b'"' + b'a' * 40 + b'\xe2', b'\x80'), (b'"' + b'a' * 40, b'5'), (b'[' + b'0,' * 255 + b'x]', b'"'), (b'[' * 20 + b'"' + b'\\u12', b'5'):
        assert nostro(t, dopo) is None is di_python(t), t
    # la memoria che finisce alla richiesta n, dalla prima
    for t, sempre in [(t, s) for t in (b'5', b'"a"', b'null', b'[]', b'[[]]', b'{"a":[1,"b"],"c":0}', b'[' + b'0,' * 600 + b'0]') for s in (0, 1)]:
        n = 1
        while n:
            b, d, err = C.create_string_buffer(t, len(t) + 1), Doc(), C.create_string_buffer(256)
            lib.memoria.value, lib.finita.value = n, sempre
            e = leggi(C.byref(d), b, len(t), err, 256)
            preso, lib.memoria.value, lib.finita.value = lib.memoria.value == 0, 0, 0
            lib.L.fnx_json_libera(C.byref(d))
            assert e == (2 if preso else 0), f'{t[:20]}, richiesta {n}: {e}'
            n = n + 1 if preso else 0
    assert nostro(b'[' * 101 + b']' * 101) is None and nostro(b'[' * 100000) is None, 'troppi livelli'
    buoni = 0
    for seme in range(da, a):
        r = random.Random(seme)

        def caso(fondo):
            q = r.randint(0, 7 if fondo else 5)
            if q < 2:
                return r.choice([0, 1, -1, r.randint(-1000, 1000), r.getrandbits(64), -r.getrandbits(70), r.getrandbits(200)])
            if q == 2:
                return r.choice([None, True, False, r.random(), 1e300])
            if q < 6:
                return ''.join(r.choice(['a', 'b', '"', '\\', '\n', 'é', '€', '😀', '/', ' ', '\x1f', '\x7f']) for _ in range(r.randint(0, 6)))
            n = r.choice([0, 1, 2, 5, 30])
            return [caso(fondo - 1) for _ in range(n)] if q == 6 else {f'{caso(0)}{i % (n + 1)}': caso(fondo - 1) for i in range(n)}
        t = json.dumps(caso(3), ensure_ascii=r.random() < .5, indent=r.choice([None, 1])).encode()
        assert nostro(t) == di_python(t) is not None, t
        for _ in range(20):                     # rotto in un punto
            x = bytearray(t)
            q = r.randint(0, 3)
            i = r.randrange(len(x))
            if q == 0:
                x[i] = r.choice(b'"\\{}[],:0123456789-+.eEtfnu \n\xc3\x80') if r.random() < .8 else r.getrandbits(8)
            elif q == 1:
                del x[i]
            elif q == 2:
                x[i:i] = x[r.randrange(len(x)):][:r.randint(1, 5)]
            else:
                del x[i:]
            x = bytes(x)
            assert nostro(x, bytes([r.choice(b'"5e+:]}\x80\\,.')])) == di_python(x), f'JSON {x!r}: {nostro(x)} invece di {di_python(x)}'
            buoni += di_python(x) is not None
    return f'{(a - da) * 21} testi, {buoni} ancora giusti dopo la rottura'


def prova_sha256():
    import lib
    s = C.create_string_buffer(256)
    for n in list(range(0, 200)) + [1000, 4096, 100003]:
        d, fuori = random.Random(n).randbytes(n), C.create_string_buffer(32)
        r = random.Random(n + 1)
        lib.L.fnx_sha256_inizia(s)
        i = 0
        while i < n:                            # a pezzi
            m = r.choice([1, 3, 55, 56, 63, 64, 65, 130, n])
            lib.L.fnx_sha256_aggiungi(s, d[i:i + m], C.c_size_t(len(d[i:i + m])))
            i += m
        lib.L.fnx_sha256_finisci(s, fuori)
        assert fuori.raw == hashlib.sha256(d).digest(), f'sha256 di {n} byte'
    return '203 lunghezze'


# ---------------------------------------------------------------------------------------------- operazioni
def prova_operazioni(a, b):
    import finta  # noqa: F401  (mette ops.py nella strada di ricerca)
    import lib
    from ops import OPS
    L, u32 = lib.L, lib.u32
    L.fnx_op_lavoro.restype = C.c_size_t
    L.fnx_op_cerca.argtypes = [C.c_char_p]
    L.fnx_op.restype = None
    L.fnx_op.argtypes = [C.c_int, u32, C.POINTER(C.c_void_p), C.POINTER(u32), u32, C.c_void_p, C.c_void_p]
    assert L.fnx_op_cerca(b'memr') == -1 and L.fnx_op_cerca(b'ad') == -1
    nomi = [n for n in OPS if n not in ('memr', 'const', 'concat')]              # concat non passa di qui: è nei coni delle sequenze
    assert all(L.fnx_op_cerca(n.encode()) >= 0 for n in OPS if n != 'memr')
    casi = 0
    for seme in range(a, b):
        r = random.Random(seme)
        w = seme % 200 + 1

        def valore(w, come=None):
            x = r.choice([0, 1, 2, (1 << w) - 1, (1 << w) - 2, 1 << (w - 1), (1 << (w - 1)) - 1, r.getrandbits(w), r.getrandbits(w), r.getrandbits(r.randint(1, w))])
            return come if come is not None and r.random() < .15 else x & (1 << w) - 1
        for nome in nomi:
            for giro in range(8):
                wr, interi = w, []
                if nome in ('shl', 'shru', 'shrs'):
                    ws = [w, r.choice([1, 5, 8, w, 32, 33, 40, 70])]
                    v = [valore(w), r.choice([0, 1, w - 1, w, w + 1, 31, 32, 33, 1 << 31, (1 << 32) - 1, 1 << 32, (1 << 32) + 1, 1 << 64, r.randint(0, w)]) & (1 << ws[1]) - 1]
                elif nome == 'mux':
                    ws = [1, w, w]
                    v = [r.getrandbits(1), valore(w), valore(w)]
                elif nome == 'extract':         # anche più in là dell'argomento: succede con le costanti
                    ws, wr = [w], r.randint(1, 200)
                    interi = [r.choice([0, w - 1, w, w + 40, (1 << 32) - 1, r.randrange(w)])]
                    v = [valore(w)]
                elif nome == 'repl':
                    ws = [r.choice([1, 2, 7, 31, 32, 33, w])]
                    wr, v = ws[0] * r.randint(1, 6), [valore(ws[0])]
                else:
                    ws = [w, w]
                    v = [valore(w)]
                    v.append(valore(w, v[0]))
                    wr = 1 if nome in ('eq', 'ne') or nome[0] in 'us' and nome[1:] in ('lt', 'le', 'gt', 'ge') else w
                if giro < 2 and len(ws) == 2 and ws == [w, w]:      # minimo e -1, minimo e 1: a 32 e 64 bit la divisione ha una regola sua
                    v = [1 << (w - 1), [(1 << w) - 1, 1][giro]]
                if nome in ('eq', 'ne', 'ult', 'ule', 'ugt', 'uge') and r.random() < .5:       # due costanti: ognuna larga quanto le serve
                    v = [x & (1 << 32 * r.randint(1, 7)) - 1 for x in v]
                    ws = [max(1, x.bit_length()) for x in v]
                vuole = OPS[nome][2](wr, ws, v, interi)
                # dopo ogni argomento, le parole alte dell'altro: chi legge oltre la fine sbaglia il conto
                dati = []
                for x, y, z in zip(ws, v, reversed(v)):
                    q = 32 * lib.parole(x)
                    dati.append((u32 * (lib.parole(x) + 8)).from_buffer_copy((y | (z >> q & (1 << 256) - 1) << q).to_bytes(q // 8 + 32, 'little')))
                n = lib.parole(wr)
                d = (u32 * (n + 1))(*[0xdeadbeef] * (n + 1))
                m = L.fnx_op_lavoro(u32(wr))
                lavoro = (u32 * m)(*[0x55555555] * m)
                L.fnx_op(L.fnx_op_cerca(nome.encode()), wr, (C.c_void_p * len(ws))(*[C.addressof(x) for x in dati]), (u32 * len(ws))(*ws),
                         interi[0] if interi else 0, d, lavoro)
                avuto = int.from_bytes(bytes(d)[:4 * n], 'little')
                assert avuto == vuole, f'{nome} {wr} {ws} {v} {interi}: {avuto}, doveva essere {vuole}'
                assert d[n] == 0xdeadbeef, f'{nome}: scrive oltre la fine'
                casi += 1
    return f'{casi} casi, {len(nomi)} operazioni'


# ---------------------------------------------------------------------------------------------- sequenze
def prova_sequenze(a, b):
    import sequenze
    t, der = collections.Counter(), 0
    for seme in range(a, b):
        c, d = sequenze.sequenza(seme, 30, seme % 4 > 0)
        t.update(c)
        der += d > 0
    corse = sum(v for k, v in t.items() if k != 'foto con coda')
    if b - a >= 200:
        for modo in range(3):                   # ogni caso deve capitare davvero
            for esito in ((0, False), (8, True)) + ((8, False),) * (modo > 0):
                assert t['corsa', modo, *esito] >= 10, f'caso quasi mai provato: modo {modo}, {esito}'
        assert der > (b - a) // 2 and t['foto con coda'] > 50
    return f'{b - a} sequenze da 30 azioni, {corse} corse, {t["foto con coda"]} fotografie con la coda piena'


# ---------------------------------------------------------------------------------------------- un circuito scelto
def contatore():
    """r conta i cicli, s somma gli ingressi; `ecco` è vero quando r = soglia. m legge un indirizzo registrato"""
    import fnx
    f = fnx.Fnx()
    f.nome, f.clock = 'conta', 'clk'
    x, a = f.ingresso('x', 20), f.ingresso('a', 3)
    r, s, soglia, p = f.registro('r', 40, 0), f.registro('s', 45, 3), f.registro('soglia', 40, 0), f.registro('p', 3, 0)
    m = f.memoria('m', 37, 8, 'm')
    f.prossimo(r, f.op('add', 40, [r, f.op('const', 40, [], [1])]))
    f.prossimo(s, f.op('add', 45, [s, f.op('concat', 45, [f.op('const', 25, [], [0]), x])]))
    f.prossimo(soglia, soglia)
    f.prossimo(p, a)
    letto = f.op('memr', 37, [m, p])
    f.scrivi(m, f.op('extract', 1, [x], [0]), a, f.op('extract', 37, [s], [2]))
    f.uscita('ecco', f.op('eq', 1, [r, soglia]))
    f.uscita('s', s)
    f.uscita('letto', letto)
    return fnx.leggi_testo(f.testo())


def apri(seme, cartella, alternata=True, circuito=None):
    """una Prova del contatore"""
    import finta
    import sequenze
    vero = finta.circuito
    finta.circuito = lambda r: circuito or contatore()
    try:
        p = sequenze.Prova(seme, alternata, cartella)
    finally:
        finta.circuito = vero
    return p


def con_condizione(cartella, da=0):
    """la prima Prova del contatore che ha `ecco` fra le condizioni e tutte le uscite che arrivano"""
    for seme in range(da, da + 1000):
        p = apri(seme, cartella, seme % 2 == 0)
        if 'ecco' in p.c.condizioni:
            return p, 1 << p.c.condizioni.index('ecco')
        p.chiudi()


def al_ciclo(p, j):
    """porta la libreria, la macchina e il riferimento al ciclo j, con un file di fotografia scritto a mano"""
    import lib
    f = p.rt.fotografa()
    file = os.path.join(p.cartella, 'f')
    p.rt.salva(f, file)
    lib.L.fnxrt_foto_libera(f)
    with open(file, 'r+b') as o:
        d = bytearray(o.read())
        d[40:48] = struct.pack('<Q', j)
        d[-32:] = hashlib.sha256(d[:-32]).digest()
        o.seek(0)
        o.write(d)
    f = p.rt.foto_da(file)
    assert lib.L.fnxrt_foto_ciclo(f) == j
    p.rt.ripristina(f)
    lib.L.fnxrt_foto_libera(f)
    p.rif.j, p.rif.fermi = j, None
    if p.rif.uscite is None:
        p.rif.uscite = {n: 0 for n in p.c.uscite}
    p.rt.scarta()
    p.b.falliti.clear()
    p.b.prossimo = j


def prova_confini():
    import lib
    import sequenze
    corse = 0
    with tempfile.TemporaryDirectory() as t:
        for da in (0, 1, 50, 51):
            p, m = con_condizione(t, da)
            for modo in range(3):
                for pezzo in range(1, 6):
                    p.rt.imposta(pezzo)
                    p.pezzo = pezzo
                    for n in (0, 1, 2, 5, 10, 11):
                        for ferma in (0, 1, 3, 4, 5, 9, 10, 99):            # il ciclo, contato da qui, in cui `ecco` è vero
                            p.rt.deposita([('soglia', 0, [p.rif.registro('r') + ferma])])
                            p.rif.deposita([('soglia', 0, [p.rif.registro('r') + ferma])])
                            e = p.corri(n, modo, m)
                            assert e[:3] == (0, min(n, ferma + 1), int(ferma < n)), f'{e}'
                            p.uguale()
                            corse += 1
            # n oltre 2^32: la fermata dopo più di 5 cicli, e i pezzi di serie
            p.chiudi()
            p, m = con_condizione(t, da)
            for modo in range(3):
                for uscite in (False, True):
                    if modo == sequenze.FERMI:
                        p.rt.scarta()
                        p.b.falliti.clear()
                        p.ingressi_fermi()
                    p.b.usa_uscite = uscite
                    p.b.prossimo = max(p.b.prossimo, p.rif.j)
                    p.rt.deposita([('soglia', 0, [p.rif.registro('r') + 11])])
                    p.rif.deposita([('soglia', 0, [p.rif.registro('r') + 11])])
                    p.f.lunghe.clear()
                    s = p.b.struttura(modo) if modo or uscite else None
                    avuto = p.rt.corri((1 << 32) + 5, m, s)
                    p.pulita()
                    vuole = sequenze.attesa(p.rif, p.b, (1 << 32) + 5, m, 65536)
                    assert avuto == vuole[:4] and avuto[:3] == (0, 12, 1), avuto
                    assert p.f.lunghe == [65536 if modo or uscite else 0xffffffff], p.f.lunghe
                    p.uguale()
                    corse += 1
            # il ciclo a cavallo di 2^32: un file di fotografia con quel ciclo
            for j in ((1 << 32) - 3, (1 << 32) - 4, (1 << 64) - 30):
                al_ciclo(p, j)
                p.uguale()
                for modo in range(3):
                    p.rt.imposta(4)
                    p.pezzo = 4
                    p.corri(7, modo, 0)
                    p.uguale()
                    corse += 1
                stato, file = p.rif.foto(), os.path.join(t, 'oltre')
                f = p.rt.fotografa()
                assert lib.L.fnxrt_foto_ciclo(f) == p.rif.j
                p.rt.salva(f, file)
                p.corri(2, 1, 0)
                p.rt.ripristina(z := p.rt.foto_da(file))
                p.rif.rimetti(stato)
                p.uguale()
                lib.L.fnxrt_foto_libera(f)
                lib.L.fnxrt_foto_libera(z)
            assert p.rt.corri(20)[0] == lib.EARGOMENTI, 'il ciclo passa 2^64'
            al_ciclo(p, (1 << 64) - 6)          # fino all'ultimo ciclo che si può contare, e non uno di più
            assert p.rt.corri(6)[0] == lib.EARGOMENTI
            p.corri(5, 1, 0)
            p.uguale()
            assert p.rt.ciclo() == (1 << 64) - 1 and p.rt.corri(1)[0] == lib.EARGOMENTI and p.rt.corri(0)[0] == 0
            p.chiudi()
    return f'{corse} corse'


def prova_errori_banco():
    """un errore a ogni ciclo, sugli ingressi, sulle uscite e su tutti e due, con ogni anticipo; poi altre due corse"""
    import sequenze
    casi = 0
    with tempfile.TemporaryDirectory() as t:
        p, m = con_condizione(t)
        for modo in range(3):
            for anticipo in (0, 1, 3, 50):
                p.f.anticipo = anticipo
                for pezzo in (1, 3, 4, 100):
                    p.rt.imposta(pezzo)
                    p.pezzo = pezzo
                    for ferma in (4, 99):
                        for ei, eo in [(k, None) for k in range(9)] + [(None, k) for k in range(9)] + [(3, 3), (3, 2), (2, 3), (6, 1), (5, 5)]:
                            if modo == sequenze.FERMI and ei is not None:
                                continue
                            p.carica()
                            for x in (p.b.err_in, p.b.err_out, p.b.largo):
                                x.clear()
                            if ei is not None:
                                (p.b.largo if casi % 3 == 0 else p.b.err_in).add(ei)
                            if eo is not None:
                                p.b.err_out.add(eo)
                            p.rt.deposita([('soglia', 0, [ferma])])
                            p.rif.deposita([('soglia', 0, [ferma])])
                            foto = p.rt.fotografa(), p.rif.foto(), p.b.memoria(), 0
                            p.foto.append(foto)
                            for giro in range(3):
                                if p.rotta:
                                    p.ripristina()
                                p.r.seed(casi)                      # stesse scelte con ogni anticipo
                                p.b.r.seed(casi)
                                p.corri(7, modo if giro != 1 else casi % 3, m)
                                if not p.rotta:
                                    p.uguale()
                            sequenze.lib.L.fnxrt_foto_libera(p.foto.pop()[0])
                            p.rotta = False
                            casi += 1
        p.chiudi()
    return f'{casi} casi da 3 corse'


def prova_dal_banco():
    """dentro le sue funzioni il banco può solo cercare nomi: il resto torna errore e la corsa finisce uguale"""
    import lib
    from lib import ESTATO, L
    with tempfile.TemporaryDirectory() as t:
        p, _m = con_condizione(t)
        rt, n = p.rt, 0
        f = rt.fotografa()
        file = os.path.join(t, 'f')
        rt.salva(f, file)

        def dentro():
            nonlocal n
            h = L.fnxrt_cerca(rt.r, lib.STATO, b'r')
            i = lib.Info()
            assert h >= 0 and L.fnxrt_info(rt.r, h, C.byref(i)) == 0 and i.nome == b'r' and L.fnxrt_condizione(rt.r, b'ecco') >= 0
            for fa in (lambda: rt.leggi(lib.STATO, 'r'), lambda: rt.deposita([('r', 0, [5])]), lambda: rt.ingresso('x', 1), rt.scarta, rt.carica, rt.fotografa,
                       lambda: rt.ripristina(f), lambda: rt.salva(f, file), lambda: rt.foto_da(file), lambda: rt.imposta(3)):
                p.deve(ESTATO, fa)
            assert rt.corri(1)[0] == ESTATO
            L.fnxrt_chiudi(rt.r)
            n += 1
        p.b.dentro = dentro
        for modo in range(3):
            for _ in range(3):
                p.corri(6, modo, 0)
                p.uguale()
        L.fnxrt_foto_libera(f)
        p.chiudi()
        assert n > 30
    return f'{n} volte 11 funzioni'


def prova_condizioni():
    """ogni funzione prima del caricamento; una fotografia rimessa in una libreria aperta da capo"""
    import finta
    import lib
    from lib import ESTATO
    with tempfile.TemporaryDirectory() as t:
        for seme in range(6):
            p = apri(seme, t, seme % 2 == 0)
            for _ in range(4):
                p.corri(5)
            file = os.path.join(t, 'f')
            f = p.rt.fotografa()
            p.rt.salva(f, file)
            lib.L.fnxrt_foto_libera(f)
            stato, vecchia = p.rif.foto(), p.rt
            p.f = finta.Finta(p.c, random.Random(seme))
            p.rt = rt = lib.Rt(p.nome, p.f.strada)
            f = rt.foto_da(file)
            for fa in (lambda: rt.leggi(lib.STATO, 'r'), lambda: rt.deposita([('r', 0, [5])]), lambda: rt.deposita([]), lambda: rt.ingresso('x', 1), rt.scarta, rt.fotografa,
                       lambda: rt.ripristina(f)):
                p.deve(ESTATO, fa, 'prima serve fnxrt_carica')
            assert rt.corri(1)[0] == ESTATO and rt.corri(0)[0] == ESTATO
            p.pulita()
            p.carica()
            p.uguale()
            rt.ripristina(f)
            p.rif.rimetti(stato)
            p.b.prossimo, p.rif.fermi = p.rif.j, None
            rt.scarta()
            lib.L.fnxrt_foto_libera(f)
            for _ in range(4):
                p.uguale()
                p.corri(5)
            p.carica()                          # gli ingressi fermi si scrivono una volta, anche per più corse e più pezzi
            p.ingressi_fermi()
            rt.imposta(2)
            prima = p.f.quante['ingressi_fermi']
            assert rt.corri(5)[:2] == rt.corri(5)[:2] == (0, 5) and p.f.quante['ingressi_fermi'] == prima + 1
            assert lib.L.fnxrt_corri(rt.r, 2, 0, None, None) == 0 and rt.ciclo() == 12, 'esito può mancare'
            for che, quanto in (0, 0), (0, 1 << 32), (1, 5):
                assert lib.L.fnxrt_imposta(rt.r, che, quanto) == lib.EARGOMENTI
            vecchia.chiudi()
            p.chiudi()
    return '6 programmi'


def prova_file_foto():
    import lib
    from lib import EFILE
    n = 0
    with tempfile.TemporaryDirectory() as t:
        p, _m = con_condizione(t)
        p.f.anticipo = 9
        p.rt.deposita([('soglia', 0, [3])])
        p.rif.deposita([('soglia', 0, [3])])
        p.corri(9, 1, _m)
        assert p.rt.in_coda()
        f, file = p.rt.fotografa(), os.path.join(t, 'f')
        p.rt.salva(f, file)
        assert not os.path.exists(file + '.tmp')
        with open(file, 'rb') as o:
            d = o.read()

        def male(x):
            with open(file, 'wb') as o:
                o.write(x)
            p.deve(EFILE, lambda: p.rt.foto_da(file))
        r = random.Random(1)
        for i in range(len(d)):
            male(d[:i] + bytes([d[i] ^ 1 << r.randrange(8)]) + d[i + 1:])
            male(d[:i])
            n += 2
        testa, parole = 60, list(struct.unpack(f'<{(len(d) - 92) // 4}I', d[60:-32]))
        larghi = [x['w'] for x in p.c.registri.values()] + [x['w'] for x in p.c.uscite.values()] + [x['w'] for x in p.c.memorie.values() for _ in range(x['profondita'])]
        larghi += list(p.c.ingressi.values()) * p.rt.in_coda()
        i = 0
        for w in larghi:                        # un bit sopra la larghezza, con lo sha256 rifatto
            i += lib.parole(w)
            if w % 32:
                y = list(parole)
                y[i - 1] |= 1 << w % 32
                x = d[:testa] + struct.pack(f'<{len(y)}I', *y)
                male(x + hashlib.sha256(x).digest())
                n += 1
        assert i == len(parole) and p.rt.in_coda()
        male(d + b'\0')
        male(d + b'\0' * 4)
        p.deve(EFILE, lambda: p.rt.foto_da(os.path.join(t, 'non', 'c')))
        p.deve(EFILE, lambda: p.rt.salva(f, os.path.join(t, 'non', 'c')))
        p.rt.salva(f, file)
        os.symlink('/dev/full', file + '.tmp')  # il disco si riempie a metà: la fotografia di prima resta
        p.deve(EFILE, lambda: p.rt.salva(f, file))
        with open(file, 'rb') as o:
            assert o.read() == d and not os.path.lexists(file + '.tmp')
        n_scritture = 1                         # una scrittura che va male una volta sola, e quella dopo va
        while n_scritture:
            lib.scrive.value = n_scritture
            try:
                p.rt.salva(f, file)
                assert lib.scrive.value > 0, f'scrittura {n_scritture} andata male, fotografia salvata'
                n_scritture = 0
            except lib.Errore as e:
                assert e.codice == EFILE and not os.path.exists(file + '.tmp'), e
                n_scritture += 1
            lib.scrive.value = 0
            with open(file, 'rb') as o:
                assert o.read() == d
        os.mkdir(os.path.join(t, 'cartella'))
        p.deve(EFILE, lambda: p.rt.salva(f, os.path.join(t, 'cartella')))
        assert not os.path.exists(os.path.join(t, 'cartella.tmp')), 'un pezzo di file dimenticato'
        assert lib.L.fnxrt_foto_salva(p.rt.r, None, b'x') == lib.L.fnxrt_foto_salva(p.rt.r, f, None) == lib.EARGOMENTI
        assert lib.L.fnxrt_ripristina(p.rt.r, None) == lib.L.fnxrt_fotografa(p.rt.r, None) == lib.L.fnxrt_foto_leggi(p.rt.r, None, None) == lib.EARGOMENTI
        # di un altro programma: dal file e dall'oggetto
        os.mkdir(os.path.join(t, 'b'))
        q = apri(77, os.path.join(t, 'b'))
        with open(file, 'wb') as o:
            o.write(d)
        q.deve(EFILE, lambda: q.rt.foto_da(file))
        q.deve(lib.EARGOMENTI, lambda: q.rt.ripristina(f))
        # stesso file binario, altro JSON: è un altro programma
        import finta
        finta.scrivi_file(p.nome, dict(p.c.doc, nota=2.5), p.c.istruzioni)
        z = lib.Rt(p.nome, finta.Finta(p.c, r).strada)
        try:
            z.foto_da(file)
            assert False, 'fotografia di un altro programma accettata'
        except lib.Errore as e:
            assert e.codice == EFILE
        z.chiudi()
        lib.L.fnxrt_foto_libera(p.rt.foto_da(file))
        lib.L.fnxrt_foto_libera(f)
        q.chiudi()
        p.chiudi()
    return f'{n} file rovinati'


def prova_sporco():
    """bit accesi sopra la larghezza: in un registro, una memoria, un'uscita, la parola di un derivato, le uscite di una corsa"""
    import lib
    from lib import EMACCHINA, ESTATO
    n = 0
    with tempfile.TemporaryDirectory() as t:
        for da in (0, 1):
            p, _m = con_condizione(t, da)
            c, f, rt = p.c, p.f, p.rt

            def male(fa, chi='', che='bit accesi sopra la larghezza'):
                nonlocal n
                try:
                    e = fa()
                    e = e[0] if e else 0
                except lib.Errore as x:
                    e = x.codice
                p.pulita()
                testo = lib.L.fnxrt_errore(rt.r).decode()
                assert e == EMACCHINA and f'{chi}: ' in testo and che in testo, f'{e}: {testo}'
                p.deve(ESTATO, lambda: rt.leggi(lib.STATO, 'r'))    # serve un caricamento
                p.carica()
                p.uguale()
                n += 1

            def alza(nome):
                x = c.registri[nome]
                f.posti[f.fisico(x['padrone'][-1], f.j)] |= 1 << 15
            for nome in [x for x in c.registri if c.registri[x]['w'] % 16]:
                alza(nome)
                male(lambda: rt.leggi(lib.STATO, nome))
                alza(nome)
                male(rt.fotografa)
            for parte, x in c.pacchi.items():
                if c.registri[x['registro']]['w'] % 16:
                    alza(x['registro'])
                    male(lambda: rt.deposita([(parte, 0, [1])]))
            m = c.memorie['m']
            a = m['core'] << 20 | 1 << 18 | m['base']
            for voce in range(8):
                f.posti[m['fpga'], a + 3 * voce + 2] |= 1 << 5
                male(lambda: rt.leggi(lib.STATO, 'm', voce, 1))
                f.posti[m['fpga'], a + 3 * voce + 2] |= 1 << 5
                male(rt.fotografa)
            if c.nomi:                          # il derivato legge m[p]
                f.posti[m['fpga'], a + 3 * 5 + 2] |= 1 << 5
                male(lambda: rt.deposita([('p', 0, [5])]))
                if c.registri.get('p'):
                    alza('p')
                    male(lambda: rt.deposita([('soglia', 0, [1])]))
            for u in c.uscite:
                if c.uscite[u]['w'] % 16:
                    for fa in (lambda: rt.leggi(lib.USCITA, u), rt.fotografa):
                        p.corri(2, 1, 0)
                        f.posti[f.fisico(c.uscite[u]['parole'][-1], f.j - 1)] |= 1 << 15
                        male(fa, u)
            # nella corsa: il banco non riceve quel ciclo
            for h, i in enumerate(rt.info):
                if i['classe'] == lib.USCITA and i['posto'] != lib.NESSUN_POSTO:
                    f.sporca = 1 << 32 * (i['posto'] + lib.parole(i['w'])) - 1
                    male(lambda: rt.corri(3, 0, p.b.struttura(1)), 'uscita ' + i['nome'])
                    assert not p.b.consegne
                    f.sporca = 0
            f.parola_in_piu = 1 << len(c.condizioni)
            male(lambda: rt.corri(3, 0, p.b.struttura(1)), 'corsa', 'condizioni ne ha una che il programma non ha')
            f.parola_in_piu = 0
            p.chiudi()
    return f'{n} casi'


def prova_strada_rotta():
    """una strada che non rispetta le regole di fnx_strada.h"""
    import lib
    from lib import ESTATO, ESTRADA
    nomi = []
    with tempfile.TemporaryDirectory() as t:
        p, m = con_condizione(t)
        rt, f = p.rt, p.f
        G = lambda c, k: c.gruppo(c.n, k, (lib.u32 * 20)())
        U = lambda c, k, w=0: c.uscite(c.n, k, (lib.u32 * 20)(), w)

        def caso(nome, testo, modo, fa, fatti, n=5, maschera=0):
            """fa torna quello che ha risposto l'ultima chiamata sbagliata: la strada deve sapere che si deve fermare"""
            def corsa(c, quanti):
                risposte.append(fa(c, c.j0))
                if fatti is not None:
                    quanti[0] = fatti
            risposte = []
            f.corsa_rotta = corsa
            if modo == 0:
                p.ingressi_fermi()
            e = rt.corri(n, maschera, p.b.struttura(modo))
            f.corsa_rotta = None
            f.controlla()
            avuto = lib.L.fnxrt_errore(rt.r).decode()
            assert e[0] == ESTRADA and testo in avuto and risposte[0] != 0, f'{nome}: {e} {risposte} {avuto}'
            p.deve(ESTATO, rt.fotografa)
            p.b.errori.clear()
            p.carica()
            p.uguale()
            nomi.append(nome)

        def tutti(c, j, quali=range(5)):
            for i in quali:
                assert not G(c, j + i) and not U(c, j + i)
        ordine_g, ordine_u = 'chiede un gruppo fuori ordine o oltre la fine', 'dà uscite fuori ordine o oltre la fine'
        caso('gruppo due volte', ordine_g, 1, lambda c, j: (G(c, j), G(c, j))[-1], 0)
        caso('gruppo saltato', ordine_g, 1, lambda c, j: (G(c, j), G(c, j + 2))[-1], 0)
        caso('gruppo oltre la fine', ordine_g, 1, lambda c, j: (tutti(c, j), G(c, j + 5))[-1], 5)
        caso('gruppo a ingressi fermi', 'a ingressi fermi', 0, lambda c, j: G(c, j), 0)
        caso('gruppo troppo presto in reattivo', 'prima di dare le uscite', 2, lambda c, j: (G(c, j), G(c, j + 1))[-1], 0)
        caso('uscite senza gruppo', 'senza i suoi ingressi', 1, lambda c, j: U(c, j), 1)
        caso('uscite due volte', ordine_u, 1, lambda c, j: (G(c, j), G(c, j + 1), U(c, j), U(c, j))[-1], 1)
        caso('uscite saltate', ordine_u, 1, lambda c, j: (G(c, j), G(c, j + 1), U(c, j + 1))[-1], 0)
        caso('uscite saltate da fermo', ordine_u, 0, lambda c, j: (U(c, j), U(c, j + 2))[-1], 1)
        caso('uscite oltre la fine', ordine_u, 0, lambda c, j: [U(c, j + i) for i in range(6)][-1], 5)
        al_ciclo(p, (1 << 32) + 10)
        caso('gruppo oltre la fine, dopo 2^32', ordine_g, 1, lambda c, j: (tutti(c, j), G(c, j + 5))[-1], 5)
        caso('uscite dopo la fermata', 'dopo la fermata', 0, lambda c, j: [U(c, j + i, m) for i in range(2)][-1], 1, maschera=m)
        caso('cicli contati male', 'conta cicli diversi', 1, tutti, 4)
        caso('finita prima', 'finita prima', 1, lambda c, j: tutti(c, j, range(3)), 3)
        caso('niente', 'finita prima', 0, lambda c, j: None, 0)
        caso('non dice quanti cicli ha fatto', 'conta cicli diversi', 0, lambda c, j: U(c, j) or None, None, n=1)

        def insiste(c, j):
            """dopo un errore la strada va avanti: le regole restano rotte e il banco non si chiama più"""
            G(c, j), G(c, j + 3)
            return G(c, j + 1) and U(c, j)
        caso('insiste', f'{ordine_g} (ciclo 3)', 1, insiste, 1)
        p.chiudi()
    return f'{len(nomi)} regole'


def scena(p):
    """azioni fisse che passano da tutte le funzioni, una alla volta"""
    import lib
    r, file = p.r, os.path.join(p.cartella, 'scena')
    tieni = {}

    def foto():
        tieni['f'] = p.rt.fotografa(), p.rif.foto(), p.b.memoria()

    def rimetti():
        if 'f' not in tieni:                    # la fotografia era fallita
            foto()
        f, stato, banco = tieni['f']
        p.rt.ripristina(f)
        p.rif.rimetti(stato)
        p.b.rimetti(banco)
        p.rif.fermi, p.rotta = None, False

    def su_file():
        if 'f' not in tieni:
            foto()
        p.rt.salva(tieni['f'][0], file)
        f = p.rt.foto_da(file)
        lib.L.fnxrt_foto_libera(f)

    def via():
        if 'f' in tieni:
            lib.L.fnxrt_foto_libera(tieni.pop('f')[0])
    corsa = lambda n, modo: lambda: ('corsa', n, modo)
    r.seed(5)
    return [p.carica, p.ingressi_se, corsa(3, 0), corsa(7, 1), p.deposita, p.deposita, corsa(40, 1), foto, su_file, corsa(5, 2), rimetti, p.deposita, corsa(4, 1), corsa(3, 0)], via


def corsa_scena(p, n, modo, codici):
    """una corsa che può finire con uno di `codici`; allinea il riferimento. Torna (codice, cicli che restano)"""
    import lib
    import sequenze
    if modo == 0:
        p.rt.scarta()
        p.b.falliti.clear()
        p.ingressi_fermi()
        p.b.prossimo = max(p.b.prossimo, p.rif.j)
    p.b.usa_uscite = True
    e = p.rt.corri(n, 0, p.b.struttura(modo))
    p.pulita()
    if e[0]:
        testo = lib.L.fnxrt_errore(p.rt.r).decode()
        assert e[0] in codici and ("memoria dell'host finita" in testo or 'guasto della strada in' in testo or testo.endswith('x' * 256)), f'{e} {testo}'
        return e
    vuole = sequenze.attesa(p.rif, p.b, n, 0, p.pezzo)
    assert e == vuole[:4] and p.b.consegne == vuole[4]
    if modo:
        p.rif.fermi = None
    else:
        p.b.prossimo = p.rif.j
    return e


def prova_guasti_strada():
    """la strada fallisce alla n-esima chiamata, per ogni n: il codice giusto, e dopo un caricamento tutto torna"""
    import lib
    from lib import EMACCHINA, EMEMORIA, ENONADATTO, ESTATO, ESTRADA, ETEMPO
    quali, casi = [ESTRADA, ENONADATTO, ETEMPO, EMACCHINA, EMEMORIA, 99, -3], 0
    with tempfile.TemporaryDirectory() as t:
        for seme in (3, 4):
            n = 1
            while n:
                try:
                    p = apri_con_guasto(seme, t, n, quali[n % 7])
                except lib.Errore as e:
                    assert n <= 2 and e.codice == (quali[n % 7] if quali[n % 7] in range(2, 11) else ESTRADA), e
                    n += 1
                    continue
                if seme == 4:                   # un testo lungo quanto tutto lo spazio, senza zero finale
                    p.f.testo_guasto = b'x' * 256
                azioni, via = scena(p)
                vuole = quali[n % 7] if quali[n % 7] in range(2, 11) else ESTRADA
                preso = False
                for a in azioni:
                    p.r.seed(n)
                    codice = 0
                    try:
                        x = a()
                        if isinstance(x, tuple) and x and x[0] == 'corsa':
                            codice = corsa_scena(p, x[1], x[2], [vuole])[0]
                    except lib.Errore as e:
                        codice = e.codice
                        assert 'guasto della strada in' in e.testo or p.f.testo_guasto and e.testo.endswith('x' * 256), e.testo
                    if codice:
                        assert codice == vuole and not preso, f'chiamata {n}: {codice}'
                        preso = True
                        p.deve(ESTATO, p.rt.fotografa)
                        p.deve(ESTATO, lambda: p.rt.leggi(lib.STATO, 'r'))
                        p.b.errori.clear()
                        p.carica()
                    if preso:                   # prima, il confronto sposterebbe la chiamata che fallisce
                        p.uguale()
                via()
                p.chiudi()
                casi += 1
                n = n + 1 if preso else 0
        p = apri(3, t)
        p.f.testo_guasto, p.f.guasto, p.f.guasto_a = b'\0', ETEMPO, p.f.chiamate + 1
        try:
            p.rt.carica()
            assert False
        except lib.Errore as e:
            assert e.codice == ETEMPO and e.testo == 'caricamento: errore senza testo', e
        p.f.guasto_a = 0
        p.carica()
        p.uguale()
        p.chiudi()
    return f'{casi} guasti'


def apri_con_guasto(seme, cartella, n, codice):
    """come `apri`, ma la strada fallisce alla chiamata n: la 1 è `programma`, la 2 il primo caricamento"""
    import finta
    vera = finta.Finta.__init__

    def init(self, *a, **k):
        vera(self, *a, **k)
        self.guasto_a, self.guasto = n, codice
    finta.Finta.__init__ = init
    try:
        return apri(seme, cartella, seme % 2 == 0)
    finally:
        finta.Finta.__init__ = vera


def prova_memoria():
    """la richiesta di memoria n-esima fallisce, per ogni n: niente cambia, e riprovando va"""
    import finta
    import lib
    import sequenze
    from lib import EMEMORIA
    casi = 0
    with tempfile.TemporaryDirectory() as t:
        for seme in (3, 4):
            # apertura
            c = finta.Chip(random.Random(seme), seme % 2 == 0)
            nome = os.path.join(t, 'a')
            c.scrivi(nome)
            n = 1
            while n:
                f = finta.Finta(c, random.Random(1), 'avviso')
                lib.memoria.value = n
                try:
                    lib.Rt(nome, f.strada).chiudi()
                    assert lib.memoria.value > 0
                    n = 0
                except lib.Errore as e:
                    assert e.codice == EMEMORIA and e.testo == "memoria dell'host finita", e
                    assert e.avvisi in ('', 'avviso'), f'avvisi mai scritti: {e.avvisi!r}'
                    n += 1
                    casi += 1
                lib.memoria.value = 0
                f.controlla()
            # ogni azione della scena
            p = apri(seme, t, seme % 2 == 0)
            p.f.anticipo = 30                   # la coda cresce a corsa partita
            azioni, via = scena(p)
            for a in azioni:
                n, resta = 1, None
                while n:
                    p.r.seed(n)
                    lib.memoria.value = n
                    codice, x = 0, None
                    try:
                        x = a() if resta is None else resta
                        if isinstance(x, tuple) and x and x[0] == 'corsa':
                            prima = p.rif.j
                            e = corsa_scena(p, x[1], x[2], [EMEMORIA])
                            codice = e[0]
                    except lib.Errore as e:
                        codice = e.codice
                    preso, lib.memoria.value = lib.memoria.value == 0, 0
                    p.pulita()
                    assert codice == (EMEMORIA if preso else 0), f'{a}, richiesta {n}: codice {codice}'
                    if not preso:
                        n = 0
                    else:
                        n += 1
                        casi += 1
                        if isinstance(x, tuple) and x and x[0] == 'corsa' and codice:
                            for k in range(e[1]):                   # i cicli buoni
                                p.rif.ciclo(p.b.dati[prima + k] if x[2] else p.rif.fermi or {})
                            try:
                                p.rt.leggi(lib.STATO, 'r')
                            except lib.Errore:                      # a metà: serve un caricamento
                                p.carica()
                                continue
                            resta = ('corsa', max(1, x[1] - e[1]), x[2])
                    p.uguale()
            via()
            p.chiudi()
        # finisce mentre la coda cresce, ma la corsa si ferma prima: quel ciclo non è stato chiesto al banco, e l'errore non va nella fotografia
        n, visti = 1, 0
        while n:
            p, m = con_condizione(t)
            p.f.anticipo = 30
            p.rt.deposita([('soglia', 0, [3])])
            p.rif.deposita([('soglia', 0, [3])])
            lib.memoria.value = n
            e = p.rt.corri(50, m, p.b.struttura(1))
            preso, lib.memoria.value = lib.memoria.value == 0, 0
            p.pulita()
            if e[0]:
                assert preso and e[:2] == (EMEMORIA, 0), e
            else:
                assert e == sequenze.attesa(p.rif, p.b, 50, m, p.pezzo)[:4] and p.rt.in_coda() == p.b.prossimo - p.rif.j + preso
                f = p.rt.fotografa()
                p.rt.ripristina(f)
                lib.L.fnxrt_foto_libera(f)
                assert p.rt.in_coda() == p.b.prossimo - p.rif.j, 'la memoria finita è entrata nella fotografia'
                visti += preso
            p.uguale()
            p.corri(40, 1, 0)
            p.uguale()
            p.chiudi()
            n = n + 1 if preso else 0
        assert visti
    return f'{casi} richieste fallite'


# ---------------------------------------------------------------------------------------------- programmi rotti
def prova_programmi():
    import finta
    import lib
    from lib import EARGOMENTI, EFILE, ENONADATTO, EPROGRAMMA
    buono = lambda: dict(
        isa=4, voli=1, F=2, NX=2, NY=3, R=2048, W=4096,
        core=[dict(fpga=0, core=0, inizio=0, lunghezza=2), dict(fpga=1, core=3, inizio=2, lunghezza=1)],
        registri={'a': dict(w=20, padrone=[[0, 0, 0], [0, 0, 1]], copie=[[[0, 0, 0], [1, 3, 5]]]), 'b': dict(w=1, padrone=[[0, 0, 2]], copie=[]),
                  'd': dict(w=8, padrone=[[0, 0, 3]], copie=[]), 'e': dict(w=8, padrone=[[0, 0, 4]], copie=[])},
        uscite={'a': dict(w=16, parole=[[0, 0, 9]]), 'u': dict(w=16, parole=[[0, 0, 9]])}, ingressi={'a': dict(w=3)},
        memorie={'m': dict(fpga=0, core=0, base=0, w=8, parole_per_voce=1, profondita=16), 'n': dict(fpga=0, core=0, base=16, w=20, parole_per_voce=2, profondita=4)},
        pacchi={'p': dict(registro='a', bit=2, w=3), 'q': dict(registro='a', bit=5, w=15), 'pd': dict(registro='d', bit=1, w=4), 'pe': dict(registro='e', bit=0, w=8)}, condizioni=['a', 'zz'],
        derivati=[dict(registro='d', memoria='m', nodi=[['add', 3, [['r', 'p'], ['k', 7]], []]], indirizzo=['n', 0]),
                  dict(registro='e', memoria='m', nodi=[['const', 8, [], [255]], ['and', 8, [['r', 'd'], ['n', 0]], []]], indirizzo=['n', 1])])
    casi = 0
    with tempfile.TemporaryDirectory() as t:
        nome = os.path.join(t, 'p')

        class Muta(finta.Finta):                # una strada che prende tutto
            def __init__(self):
                self.c = type('', (), dict(alternata=False, arriva=[], registri={}, uscite={}, memorie={}, pacchi={}, ingressi={}, g=contatore()))
                self.r, self.reg, self.guasto_a, self.chiamate, self.errori = None, [], 0, 0, []
                s = self.strada = lib.Strada(x=None)
                for n in ('programma', 'carica', 'leggi', 'scrivi', 'scrivi_ciclo', 'ingressi_fermi', 'corsa'):
                    setattr(s, n, lib.FUNZIONI[n](lambda *_a: 0))
                s.leggi = lib.FUNZIONI['leggi'](lambda _x, _f, _a, d, n, _e: C.memset(d, 0, 4 * n) and 0)

        def prova(doc, codice, testo, istr=(1, 2, 3)):
            nonlocal casi
            finta.scrivi_file(nome, doc, istr) if isinstance(doc, dict) else None
            try:
                rt = lib.Rt(nome, Muta().strada)
                rt.carica()
                rt.ripristina(f := rt.fotografa())
                lib.L.fnxrt_foto_libera(f)
                rt.chiudi()
                e, cosa = 0, ''
            except lib.Errore as x:
                e, cosa = x.codice, x.testo
            assert e == codice and testo in cosa, f'doveva dare {codice} "{testo}", ha dato {e} "{cosa}"'
            casi += 1
        prova(buono(), 0, '')
        n = 1                                   # la memoria che finisce, anche dove si tengono le costanti dei coni
        while n:
            lib.memoria.value = n
            try:
                lib.Rt(nome, Muta().strada).chiudi()
                assert lib.memoria.value > 0, f'richiesta {n} fallita, apertura riuscita'
                n = 0
            except lib.Errore as e:
                assert e.codice == lib.EMEMORIA, e
                n += 1
                casi += 1
            lib.memoria.value = 0

        def cambia(testo, *dove, codice=EPROGRAMMA):
            """dove: coppie (strada nel documento, valore nuovo); un valore `...` toglie la chiave"""
            d = json.loads(json.dumps(buono()))
            for strada, v in dove:
                x = d
                for k in strada[:-1]:
                    x = x[k]
                if v is ...:
                    del x[strada[-1]]
                else:
                    x[strada[-1]] = v
            prova(d, codice, testo)
        for k in ('isa', 'voli', 'F', 'NX', 'NY', 'R', 'W', 'core', 'registri', 'uscite', 'ingressi', 'memorie'):
            cambia('manca', ([k], ...))
            cambia('', ([k], 'x'))
        for k in ('pacchi', 'condizioni', 'derivati'):      # queste possono mancare; `derivati` usa un pacco
            cambia('', ([k], ...), (['derivati'], []), codice=0) if k != 'derivati' else cambia('', ([k], ...), codice=0)
        cambia('isa 2', (['isa'], 2))
        cambia('voli = 2', (['voli'], 2), codice=ENONADATTO)
        for k, massimo in ('F', 8), ('NX', 2048), ('NY', 2048), ('R', 2048), ('W', 32768):
            cambia(f'{k}: 0 fuori da 1-{massimo}', ([k], 0))
            cambia(f'{k}: {massimo + 1} fuori da', ([k], massimo + 1))
        cambia('', (['F'], 8), (['R'], 10), (['W'], 32768), codice=0)
        cambia('fuori da 0-9', (['R'], 10), (['registri', 'b', 'padrone'], [[0, 0, 10]]))
        cambia('', (['core', 1, 'core'], 5), (['registri', 'a', 'copie'], [[[0, 0, 0], [1, 5, 5]]]), codice=0)
        cambia('fuori da 0-1', (['core', 1, 'fpga'], 2))
        cambia('serve un intero', (['W'], 4096.0))
        cambia('serve un intero', (['W'], True))
        cambia('più di 2048', (['NX'], 683))
        cambia('ripetuto', (['core', 1, 'fpga'], 0), (['core', 1, 'core'], 0))
        cambia('fuori da', (['core', 1, 'core'], 6))
        cambia('non segue', (['core', 1, 'inizio'], 1))
        cambia('non segue', (['core', 1, 'lunghezza'], 2))
        cambia('in più', (['core', 1, 'lunghezza'], 0))
        # posti
        cambia('servono 2 posti', (['registri', 'a', 'padrone'], [[0, 0, 0]]))
        cambia('servono 2 posti', (['registri', 'a', 'copie'], [[[0, 0, 0]]]))
        cambia('servono 2 posti', (['registri', 'a', 'copie'], [7]))
        cambia('un posto è', (['registri', 'b', 'padrone'], [[0, 0]]))
        cambia('un posto è', (['registri', 'b', 'padrone'], [7]))
        cambia('non c\'è', (['registri', 'b', 'padrone'], [[0, 1, 2]]))
        cambia('fuori da', (['registri', 'b', 'padrone'], [[2, 0, 2]]))
        cambia('fuori da', (['registri', 'b', 'padrone'], [[0, 0, 2048]]))
        cambia('fuori da', (['registri', 'b', 'padrone'], [[0, 0, -1]]))
        cambia('il posto [0, 0, 1] è già di un registro', (['registri', 'b', 'padrone'], [[0, 0, 1]]))
        cambia('è già di un registro', (['registri', 'a', 'copie'], [[[0, 0, 1], [0, 0, 20]]]))
        cambia('il posto [1, 0, 30] è già di un registro', (['registri', 'a', 'padrone'], [[1, 0, 30], [0, 0, 1]]), (['core', 1, 'core'], 0), (['registri', 'a', 'copie'], []),
               (['registri', 'z'], dict(w=1, padrone=[[0, 0, 30]], copie=[[[1, 0, 30]]])))         # stesso posto del padrone, ma in un'altra FPGA
        cambia('è già di un registro', (['registri', 'a', 'copie'], [[[0, 0, 0], [1, 3, 5]], [[0, 0, 0], [1, 3, 5]]]))
        cambia('è di un registro', (['uscite', 'u', 'parole'], [[1, 3, 5]]))
        cambia('è di un registro', (['uscite', 'u'], dict(w=32, parole=[[0, 0, 9], [1, 3, 5]])))
        cambia('servono 1 posti', (['uscite', 'u', 'parole'], []))
        cambia('w', (['registri', 'b', 'w'], 0))
        cambia('w', (['ingressi', 'a', 'w'], 0))
        cambia('w', (['uscite', 'u', 'w'], (1 << 24) + 1))
        cambia('padrone manca', (['registri', 'b', 'padrone'], ...))
        cambia('copie manca', (['registri', 'b', 'copie'], ...))
        # nomi
        cambia('due nomi uguali: a', (['memorie', 'a'], dict(fpga=0, core=0, base=100, w=8, parole_per_voce=1, profondita=1)))
        cambia('due nomi uguali: b', (['pacchi', 'b'], dict(registro='a', bit=0, w=1)))
        cambia('due nomi uguali: p', (['memorie', 'p'], dict(fpga=0, core=0, base=100, w=8, parole_per_voce=1, profondita=1)))
        cambia('a ripetuta', (['condizioni'], ['a', 'a']))
        cambia('zz ripetuta', (['condizioni'], ['a', 'zz', 'zz']))
        cambia('16 nomi', (['condizioni'], [f'c{i}' for i in range(17)]))
        cambia('serve un nome', (['condizioni'], [1]))
        # memorie
        cambia('ne vogliono 2', (['memorie', 'm', 'w'], 17))
        cambia('le memorie m e n si sovrappongono', (['memorie', 'n', 'base'], 15))
        for k, v in ('fpga', 2), ('core', 6), ('base', 4096), ('w', 0), ('parole_per_voce', 0), ('profondita', 0), ('profondita', 4097):
            cambia(f'm, {k}: {v} fuori da', (['memorie', 'm', k], v))
        cambia('', (['memorie', 'm'], dict(fpga=0, core=0, base=4095, w=8, parole_per_voce=1, profondita=1)), codice=0)
        cambia('si sovrappongono', (['memorie', 'm', 'base'], 23))
        cambia('esce dalla memoria', (['memorie', 'n', 'base'], 4089))
        cambia('non c\'è', (['memorie', 'n', 'core'], 1))
        # pacchi
        cambia('non è un registro', (['pacchi', 'p', 'registro'], 'x'))
        cambia('non è un registro', (['pacchi', 'p', 'registro'], 'm'))
        cambia('non è un registro', (['pacchi', 'p', 'registro'], 'q'))
        cambia('p e q si sovrappongono', (['pacchi', 'p', 'w'], 4))
        cambia('q, w', (['pacchi', 'q', 'w'], 16))
        tre = lambda **bit: {n: dict(registro='a', bit=b, w=w) for n, (b, w) in bit.items()}
        cambia('', (['pacchi'], tre(z=(12, 8), y=(4, 8), x=(0, 4))), (['derivati'], []), codice=0)
        cambia('x e z si sovrappongono', (['pacchi'], tre(z=(4, 8), y=(12, 8), x=(0, 5))), (['derivati'], []))
        cambia('q, w: 0 fuori da 1-15', (['pacchi', 'q', 'w'], 0))
        cambia('q, bit', (['pacchi', 'q', 'bit'], 20))
        cambia('pacchi', (['pacchi'], []))
        # derivati
        D0, D1 = ['derivati', 0], ['derivati', 1]
        cambia('ripetuto', (D1 + ['registro'], 'd'))
        cambia('non è un registro', (D1 + ['registro'], 'x'))
        cambia('non è un registro', (D1 + ['registro'], 'p'))
        cambia('non è una memoria', (D1 + ['memoria'], 'b'))
        cambia('ha 8 bit e la memoria 20', (D1 + ['memoria'], 'n'))
        cambia('viene dopo', (D0 + ['indirizzo'], ['r', 'e']))
        cambia('viene dopo', (D0 + ['indirizzo'], ['r', 'd']))
        cambia('viene dopo', (D0 + ['indirizzo'], ['r', 'pe']))
        cambia('viene dopo', (D0 + ['indirizzo'], ['r', 'pd']))
        cambia('', (D1 + ['indirizzo'], ['r', 'pd']), codice=0)
        cambia('non è un registro', (D0 + ['indirizzo'], ['r', 'm']))
        cambia('fuori da', (D0 + ['indirizzo'], ['n', 1]))
        cambia('fuori da', (D0 + ['nodi', 0, 2, 0], ['n', 0]))
        cambia('sconosciuto', (D0 + ['indirizzo'], ['z', 1]))
        cambia('coppia', (D0 + ['indirizzo'], ['k']))
        cambia('coppia', (D0 + ['indirizzo'], ...))
        cambia('negativa', (D0 + ['indirizzo'], ['k', -1]))
        cambia('negativa', (D0 + ['indirizzo'], ['k', -(1 << 70)]))
        cambia('serve un intero', (D0 + ['indirizzo'], ['k', 1.5]))
        cambia('nodi manca', (D0 + ['nodi'], ...))

        def nodo(testo, n, codice=EPROGRAMMA):
            cambia(testo, (D0 + ['nodi', 0], n), (D0 + ['indirizzo'], ['n', 0]), codice=codice)
        p, q, k = ['r', 'p'], ['r', 'q'], lambda v: ['k', v]        # 3 e 15 bit
        nodo('serve [', ['add', 3, [p, p]])
        nodo('sconosciuta', ['memr', 3, [p, p], []])
        nodo('argomenti di add', ['add', 3, [p], []])
        nodo('argomenti di add', ['add', 3, [p, p], [1]])
        nodo('argomenti di extract', ['extract', 1, [p], []])
        nodo('argomenti di concat', ['concat', 1, [], []])
        nodo('15 bit invece di 3', ['add', 3, [p, q], []])
        nodo('3 bit invece di 4', ['add', 4, [p, p], []])
        nodo('da 4 bit dove ne servono 3', ['add', 3, [p, k(8)], []])
        nodo('da 100 bit dove ne servono 3', ['add', 3, [p, k(1 << 99)], []])
        nodo('', ['shl', 3, [p, q], []], 0)
        nodo('', ['shl', 3, [p, k(1 << 99)], []], 0)
        nodo('', ['shl', 3, [k(7), p], []], 0)
        nodo('dove ne servono 3', ['shl', 3, [k(8), p], []])
        nodo('un confronto ha 1 bit', ['eq', 3, [p, p], []])
        nodo('15 bit invece di 3', ['eq', 1, [p, q], []])
        nodo('', ['eq', 1, [k(1), k(1 << 80)], []], 0)
        nodo('', ['slt', 1, [k(7), p], []], 0)
        nodo('dove ne servono 3', ['slt', 1, [k(8), p], []])
        nodo('due costanti', ['slt', 1, [k(1), k(2)], []])
        nodo('3 bit invece di 1', ['mux', 3, [p, p, p], []])
        nodo('', ['mux', 3, [k(1), p, k(5)], []], 0)
        nodo('fuori dal valore', ['extract', 2, [p], [2]])
        nodo('', ['extract', 1, [p], [2]], 0)
        nodo('', ['extract', 9, [k(5)], [77]], 0)
        nodo('fuori da', ['extract', 1, [p], [1 << 32]])
        nodo('concat di una costante', ['concat', 4, [p, k(1)], []])
        nodo('più largo', ['concat', 17, [p, q], []])
        nodo('18 bit invece di 19', ['concat', 19, [p, q], []])
        nodo('repl di una costante', ['repl', 4, [k(1)], []])
        nodo('non multipla', ['repl', 4, [p], []])
        nodo('dove ne servono 3', ['const', 3, [], [8]])
        nodo('negativa', ['const', 3, [], [-1]])
        nodo('fuori da', ['add', 0, [p, p], []])
        nodo('', ['repl', 3 << 14, [p], []], 0)
        nodo('ne regge 65536', ['repl', 3 << 15, [p], []], ENONADATTO)
        # i file
        prova(buono(), EPROGRAMMA, 'non segue', (1, 2))
        prova(buono(), EPROGRAMMA, 'in più', (1, 2, 3, 4))
        for testo, codice, che in (('{"isa": 4, "isa": 4}', EPROGRAMMA, 'chiave ripetuta "isa"'), ('[]', EPROGRAMMA, 'bin_sha256'), ('{', EPROGRAMMA, 'JSON'), ('{"bin_sha256": 3}', EPROGRAMMA, 'bin_sha256')):
            with open(nome + '.fnxp.json', 'w') as o:
                o.write(testo)
            prova(None, codice, che)
        finta.scrivi_file(nome, buono(), (1, 2, 3))
        with open(nome + '.fnxp.bin', 'ab') as o:
            o.write(b'x')
        prova(None, EPROGRAMMA, 'bin_sha256')
        with open(nome + '.fnxp.bin', 'wb') as o:
            o.write(struct.pack('<3Q', 1, 2, 4))
        prova(None, EPROGRAMMA, 'bin_sha256')
        with open(nome + '.fnxp.bin', 'wb') as o:       # sha256 giusto, ma non multiplo di 8
            o.write(b'x' * 25)
        with open(nome + '.fnxp.json', 'w') as o:
            json.dump(dict(buono(), bin_sha256=hashlib.sha256(b'x' * 25).hexdigest()), o)
        prova(None, EPROGRAMMA, 'bin_sha256')
        os.remove(nome + '.fnxp.bin')
        prova(None, EFILE, 'fnxp.bin')
        os.remove(nome + '.fnxp.json')
        prova(None, EFILE, 'fnxp.json')
        # la strada incompleta
        finta.scrivi_file(nome, buono(), (1, 2, 3))
        for manca in ('programma', 'carica', 'leggi', 'scrivi', 'scrivi_ciclo', 'ingressi_fermi', 'corsa', None):
            s = Muta().strada
            if manca:
                setattr(s, manca, lib.FUNZIONI[manca]())
            else:
                s = None
            try:
                lib.Rt(nome, s)
                assert False
            except lib.Errore as e:
                assert e.codice == EARGOMENTI
            casi += 1
        # quello che dice dei nomi
        rt = lib.Rt(nome, Muta().strada)
        vede = {(x['classe'], x['nome']): (x['tipo'], x['w'], x['voci'], x['posto'], x['derivato']) for x in rt.info}
        no = lib.NESSUN_POSTO
        assert vede == {(0, 'a'): (0, 20, 1, no, 0), (0, 'b'): (0, 1, 1, no, 0), (0, 'd'): (0, 8, 1, no, 1), (0, 'e'): (0, 8, 1, no, 1), (0, 'p'): (1, 3, 1, no, 0), (0, 'q'): (1, 15, 1, no, 0),
                        (0, 'pd'): (1, 4, 1, no, 1), (0, 'pe'): (1, 8, 1, no, 1),
                        (0, 'm'): (2, 8, 16, no, 0), (0, 'n'): (2, 20, 4, no, 0), (1, 'a'): (3, 3, 1, 0, 0), (2, 'a'): (4, 16, 1, 0, 0), (2, 'u'): (4, 16, 1, 1, 0)}, vede
        for (classe, n), h in rt.h.items():
            assert lib.L.fnxrt_cerca(rt.r, classe, n.encode()) == h
        assert lib.L.fnxrt_cerca(rt.r, 0, b'zz') == -1 == lib.L.fnxrt_cerca(rt.r, 1, b'b') == lib.L.fnxrt_condizione(rt.r, b'b') and lib.L.fnxrt_condizione(rt.r, b'zz') == 1 and lib.L.fnxrt_condizione(rt.r, b'a') == 0
        assert lib.L.fnxrt_info(rt.r, 13, C.byref(lib.Info())) == lib.L.fnxrt_info(rt.r, -1, C.byref(lib.Info())) == EARGOMENTI
        assert lib.L.fnxrt_parole_ingressi(rt.r) == 1 and lib.L.fnxrt_parole_uscite(rt.r) == 2
        rt.carica()
        for n in 'd', 'pd', 'pe':
            try:
                rt.deposita([(n, 0, [0])])
                assert False, f'deposito nel derivato {n}'
            except lib.Errore as e:
                assert e.codice == EARGOMENTI and 'derivato' in e.testo
        rt.chiudi()
        # nomi lunghi: i testi li dicono interi
        lungo = 'modulo/' * 40
        cambia(f'{lungo}x: sta in {lungo}y, che', (['pacchi', lungo + 'x'], dict(registro=lungo + 'y', bit=0, w=1)))
        cambia('n' * 300, (['registri', 'n' * 5000], dict(w=0, padrone=[], copie=[])))
        # un file che dà meno byte di quanti ne dichiara
        corto = '/sys/kernel/mm/transparent_hugepage/enabled'
        if os.path.exists(corto):
            finta.scrivi_file(nome, buono(), (1, 2, 3))
            os.remove(nome + '.fnxp.bin')
            os.symlink(corto, nome + '.fnxp.bin')
            prova(None, EFILE, 'non si legge fino in fondo')
            os.remove(nome + '.fnxp.bin')
        # una cartella al posto di un file
        os.remove(nome + '.fnxp.json')
        os.mkdir(nome + '.fnxp.json')
        prova(None, EFILE, 'non si legge')
        os.rmdir(nome + '.fnxp.json')
        # dopo un'apertura andata male ogni funzione dà errore, e la strada non si tocca più
        finta.scrivi_file(nome, buono(), (1, 2, 3))
        for dalla_strada, codice in (None, EPROGRAMMA), (EPROGRAMMA, EPROGRAMMA), (ENONADATTO, ENONADATTO), (99, lib.ESTRADA):
            m, chiamate, r = Muta(), [], C.c_void_p()
            for n in 'programma', 'carica', 'leggi', 'scrivi', 'scrivi_ciclo', 'ingressi_fermi', 'corsa':
                setattr(m.strada, n, lib.FUNZIONI[n](lambda *_a, n=n: chiamate.append(n) or (dalla_strada if n == 'programma' else 0)))
            if dalla_strada is None:
                finta.scrivi_file(nome, dict(buono(), F=0), (1, 2, 3))
            else:
                finta.scrivi_file(nome, buono(), (1, 2, 3))
            if dalla_strada == 99:              # il testo può riempire tutto lo spazio, senza zero finale
                m.strada.programma = lib.FUNZIONI['programma'](lambda *a: chiamate.append('programma') or C.memmove(a[-1], b'x' * 256, 256) and 99)
            L, v, f = lib.L, (lib.u32 * 9)(), C.c_void_p()
            assert L.fnxrt_apri(C.byref(r), nome.encode(), C.byref(m.strada)) == codice and L.fnxrt_errore(r)
            assert dalla_strada != 99 or L.fnxrt_errore(r).endswith(b': ' + b'x' * 256)
            assert {L.fnxrt_carica(r), L.fnxrt_leggi(r, 0, 0, 1, v), L.fnxrt_deposita(r, None, 0), L.fnxrt_ingresso(r, 0, v), L.fnxrt_corri(r, 1, 0, None, None), L.fnxrt_scarta_gruppi(r),
                    L.fnxrt_fotografa(r, C.byref(f)), L.fnxrt_ripristina(r, None), L.fnxrt_foto_leggi(r, b'x', C.byref(f))} == {lib.ESTATO}
            assert L.fnxrt_errore(r).decode() == 'il programma non è stato aperto'
            assert L.fnxrt_quanti(r) == 0 and L.fnxrt_cerca(r, 0, b'a') == L.fnxrt_condizione(r, b'a') == -1 and L.fnxrt_info(r, 0, C.byref(lib.Info())) == EARGOMENTI
            assert L.fnxrt_avvisi(r) == b'' and L.fnxrt_ciclo(r) == L.fnxrt_gruppi_in_coda(r) == 0
            assert chiamate == ([] if dalla_strada is None else ['programma']), chiamate
            L.fnxrt_chiudi(r)
            casi += 1
    return f'{casi} programmi'


def prova_accessi():
    """parole di fila in una chiamata sola, e mai più di 32768 per volta: registri, memorie, copie di fuori"""
    import finta
    import fnx
    import lib
    import sequenze
    N = 33000                                   # parole del registro largo, su 20 core
    f = fnx.Fnx()
    f.nome, f.clock = 'grande', 'clk'
    g, h, x = f.registro('g', 16 * N, 0), f.registro('h', 5, 3), f.ingresso('x', 5)
    m = f.memoria('m', 40, 10922, 'm')          # 3 parole per voce: 32766 in tutto, quante ne stanno in una chiamata
    f.prossimo(g, g)
    f.prossimo(h, x)
    f.scrivi(m, f.op('extract', 1, [x], [0]), f.op('concat', 14, [f.op('const', 9, [], [0]), x]), f.op('extract', 40, [g], [3]))
    f.uscita('h', h)
    f = fnx.leggi_testo(f.testo())

    class Chip(finta.Chip):
        def __init__(self, rnd, alternata, _f=None):
            super().__init__(rnd, alternata, f)
            passo = 2 if alternata else 1       # nella forma alternata i posti sono uno sì e uno no
            nel = 2000 // passo
            self.core[:] = [(p, c) for p in range(2) for c in range(20)]
            self.registri.clear()
            self.registri.update(g=dict(w=16 * N, padrone=[[i // nel // 20, i // nel % 20, i % nel * passo] for i in range(N)], copie=[]), h=dict(w=5, padrone=[[1, 19, 2010]], copie=[]))
            self.di_fuori = {('g', i): [(0, i)] for i in range(N)} if alternata else {}
            self.uscite.update(h=dict(w=5, parole=[[1, 19, 2020]]))
            self.memorie.update(m=dict(fpga=1, core=2, base=0, w=40, parole_per_voce=3, profondita=10922))
            self.pacchi.clear()
            self.doc.update(F=2, NX=20, W=32768, core=[dict(fpga=p, core=c, inizio=0, lunghezza=0) for p, c in self.core])
            self.istruzioni, self.arriva = [], [True]

    class Finta(finta.Finta):
        @staticmethod
        def di_fuori(p, k):
            return p[0], finta.SP_FUORI | p[1] + 40000 * (k & 1)
    veri = finta.Chip, finta.Finta
    finta.Chip, finta.Finta = Chip, Finta
    try:
        with tempfile.TemporaryDirectory() as t:
            for alternata in (False, True):
                p = sequenze.Prova(5, alternata, t)
                pezzi_g = N if alternata else 17                # 16 core pieni e uno a metà
                conta = lambda che, fa: (p.f.quante.clear(), fa(), p.f.quante[che])[2]
                v = random.Random(1).getrandbits(16 * N)
                assert conta('scrivi', lambda: p.rt.deposita([('g', 0, [v])])) == pezzi_g + 2 * alternata, 'scritture di g'
                p.rif.deposita([('g', 0, [v])])
                assert conta('leggi', lambda: p.rt.leggi(lib.STATO, 'g')) == pezzi_g, 'letture di g'
                assert conta('leggi', lambda: p.rt.leggi(lib.STATO, 'm', 0, 10922)) == 1, 'letture di m'
                assert conta('leggi', lambda: p.rt.leggi(lib.STATO, 'm', 5, 0)) == 0, 'letture di nessuna voce'
                p.corri(3, 1, 0)
                p.f.cicli_chiesti.clear()
                p.rt.leggi(lib.USCITA, 'h')
                assert p.f.cicli_chiesti == ({2} if alternata else set()), "l'uscita sta nel posto del ciclo prima"
                p.uguale()
                foto, stato = [], p.rif.foto()
                assert conta('leggi', lambda: foto.append(p.rt.fotografa())) == pezzi_g + 3, 'fotografia'       # g, h, l'uscita, m
                assert conta('scrivi', lambda: p.rt.ripristina(foto[0])) == pezzi_g + 2 * alternata + 3, 'ripristino'
                p.uguale()
                p.rt.salva(foto[0], os.path.join(t, 'f'))       # più lunga di un blocco di lettura
                p.corri(1, 1, 0)
                p.rt.ripristina(z := p.rt.foto_da(os.path.join(t, 'f')))
                p.rif.rimetti(stato)
                p.uguale()
                lib.L.fnxrt_foto_libera(z)
                lib.L.fnxrt_foto_libera(foto[0])
                p.chiudi()
    finally:
        finta.Chip, finta.Finta = veri
    return f'{N} parole di fila'


def prova_limiti():
    """derivati che leggono la memoria più grande che ci sia, nell'ultimo core dell'ultima FPGA, con indirizzi dentro e fuori;
    un file di fotografia che dichiara 2^60 gruppi in un programma senza ingressi"""
    import finta
    import lib
    casi, r = 0, random.Random(1)
    with tempfile.TemporaryDirectory() as t:
        nome, file = os.path.join(t, 'p'), os.path.join(t, 'f')
        for w, voci, base in (16, 32768, 0), (16, 32767, 1), (48, 10922, 2), (32000, 16, 768):
            for wi in 16, 100:
                np, ni, posti = -(-w // 16), -(-wi // 16), collections.defaultdict(int)

                def leggi(_x, f, a, d, n, _e):
                    for i in range(n):
                        d[i] = posti[f, a + i]
                    return a >> 20 != 2047      # gli altri core non ci sono

                def scrivi(_x, f, a, d, n, _e):
                    for i in range(n):
                        posti[f, a + i] = d[i]
                    return a >> 20 != 2047
                s = lib.Strada(x=None)
                for n in ('programma', 'carica', 'leggi', 'scrivi', 'scrivi_ciclo', 'ingressi_fermi', 'corsa'):
                    setattr(s, n, lib.FUNZIONI[n](dict(leggi=leggi, scrivi=scrivi).get(n, lambda *_a: 0)))
                finta.scrivi_file(nome, dict(
                    isa=4, voli=1, F=8, NX=1, NY=2048, R=2048, W=32768, core=[dict(fpga=f, core=2047, inizio=0, lunghezza=0) for f in (0, 7)],
                    registri={'i': dict(w=wi, padrone=[[7, 2047, 2047 - q] for q in range(ni)], copie=[]),
                              'd': dict(w=w, padrone=[[0, 2047, q] for q in range(2000)][:np], copie=[[[7, 2047, q] for q in range(np)]])},
                    uscite={}, ingressi={}, memorie={'m': dict(fpga=7, core=2047, base=base, w=w, parole_per_voce=np, profondita=voci)},
                    derivati=[dict(registro='d', memoria='m', nodi=[], indirizzo=['r', 'i'])]))
                rt = lib.Rt(nome, s)
                rt.carica()
                v = [r.getrandbits(w) for _ in range(voci)]
                rt.deposita([('m', 0, v)])
                assert rt.leggi(lib.STATO, 'm', 0, voci) == v
                for i in {x & (1 << wi) - 1 for x in (0, 1, 1023, 1024, 4095, 4096, voci - 1, voci, 65535, 65536, (1 << 32) + 5, (1 << 100) - 1, r.randrange(voci), r.randrange(voci))}:
                    rt.deposita([('i', 0, [i])])
                    vuole = v[i] if i < voci else 0
                    assert rt.leggi(lib.STATO, 'd') == vuole, f'{voci} voci da {w} bit, indirizzo {i}'
                    for q in range(np):         # la copia dell'altra FPGA
                        assert posti[7, 2047 << 20 | q] == vuole >> 16 * q & 0xffff
                    casi += 1
                f = rt.fotografa()
                rt.salva(f, file)
                lib.L.fnxrt_foto_libera(f)
                with open(file, 'rb') as o:
                    x = bytearray(o.read()[:-32])
                x[48:56] = struct.pack('<Q', 1 << 60)
                with open(file, 'wb') as o:
                    o.write(x + hashlib.sha256(x).digest())
                lib.L.fnxrt_foto_libera(rt.foto_da(file))
                rt.chiudi()
    return f'{casi} derivati'


def prova_forma():
    """niente variabili globali, niente stampe, uscite o rete; le intestazioni vanno anche in C++ e in C stretto"""
    casa = os.path.join(QUI, '..')
    lib = os.path.join(casa, 'build', 'libfnxrt.a')
    chiedi = lambda *a: subprocess.run([*a, lib], capture_output=True, text=True, check=True).stdout.split('\n')
    dati = [r.split() for r in chiedi('size', '-A') if r.split() and r.split()[0] in ('.data', '.bss', '.tdata', '.tbss')]
    assert len(dati) >= 12 and all(int(n) == 0 for _s, n, _a in dati), f'variabili globali: {dati}'
    x = chiedi('nm')
    definiti = {r.split()[2] for r in x if len(r.split()) == 3}
    chiede = {r.split()[1] for r in x if len(r.split()) == 2 and r.split()[0] == 'U'} - definiti
    noti = set('malloc calloc realloc free memcpy memmove memset memcmp memchr strlen strcmp strchr strcpy strcat qsort snprintf vsnprintf fopen fclose fread fwrite fseek ftell fgetc getc '
               'rename remove __stack_chk_fail __snprintf_chk __vsnprintf_chk __memcpy_chk __strcpy_chk __strcat_chk _GLOBAL_OFFSET_TABLE_'.split())
    assert all(n.startswith('fnx') for n in definiti if n in {r.split()[2] for r in x if ' T ' in r}), 'nomi senza prefisso: si scontrano con quelli di chi collega la libreria'
    assert chiede <= noti, f'chiamate che non ci devono essere: {chiede - noti}'
    for cmd in (['gcc', '-std=c99', '-pedantic', '-xc'], ['g++', '-std=c++11', '-xc++']):
        subprocess.run(cmd + ['-Wall', '-Wextra', '-Werror', '-fsyntax-only', '-'], input='#include "fnx_rt.h"\nint main(void) { return FNXRT_OK; }\n', text=True, check=True, cwd=os.path.join(casa, 'include'))
    return f'{len(chiede)} funzioni della libreria C'


# ---------------------------------------------------------------------------------------------- tutte
def lavori(semi):
    """(nome, funzione, argomenti), pezzi indipendenti"""
    a_pezzi = lambda nome, f, tutti, quanti: [(nome, f, (a, min(a + quanti, tutti))) for a in range(0, tutti, quanti)]
    una = [(n[6:], f, ()) for n, f in globals().items() if n.startswith('prova_') and n not in ('prova_json', 'prova_operazioni', 'prova_sequenze')]
    return una + a_pezzi('json', prova_json, semi, 500) + a_pezzi('operazioni', prova_operazioni, semi, 250) + a_pezzi('sequenze', prova_sequenze, semi, 200)


def esegui(f, a):
    """una prova; alla fine la libreria deve aver reso tutta la memoria"""
    import lib
    prima = lib.vive.value
    testo = f(*a)
    assert lib.vive.value == prima, f'{lib.vive.value - prima} pezzi di memoria mai resi'
    return testo


def fai(n, semi):
    nome, f, a = lavori(semi)[n]
    t = time.time()
    return nome, a, esegui(f, a), time.time() - t


def main():
    p = argparse.ArgumentParser()
    p.add_argument('--asan', action='store_true')
    p.add_argument('--processi', type=int, default=os.cpu_count())
    p.add_argument('--semi', type=int, default=4000)
    p.add_argument('nomi', nargs='*')
    o = p.parse_args()
    if sconosciuti := set(o.nomi) - {n for n, _f, _a in lavori(1)}:
        p.error(f'prove che non esistono: {sconosciuti}')
    if 'FNXRT_LIB' not in os.environ:           # mai provare una libreria più vecchia dei sorgenti
        subprocess.run(['make', '-s', '-C', os.path.join(QUI, '..')], check=True)
    if o.asan and 'FNXRT_LIB' not in os.environ:        # Python riparte con AddressSanitizer caricato per primo, che vede anche la memoria di Python
        asan = subprocess.run(['gcc', '-print-file-name=libasan.so'], capture_output=True, text=True, check=True).stdout.strip()
        os.environ.update(FNXRT_LIB=os.path.join(QUI, '..', 'build', 'prove-asan.so'), LD_PRELOAD=asan, PYTHONMALLOC='malloc', ASAN_OPTIONS='detect_leaks=0:abort_on_error=0', UBSAN_OPTIONS='print_stacktrace=1')
        os.execv(sys.executable, [sys.executable, *sys.argv])
    tutti = [i for i, (n, _f, _a) in enumerate(lavori(o.semi)) if not o.nomi or n in o.nomi]
    t = time.time()
    somme = collections.defaultdict(list)
    with cf.ProcessPoolExecutor(o.processi) as e:
        futuri = [e.submit(fai, i, o.semi) for i in tutti]
        for f in cf.as_completed(futuri):
            try:
                nome, _a, testo, s = f.result()
            except BaseException as x:
                for g in futuri:
                    g.cancel()
                print(f'FALLITA: {type(x).__name__}: {x}', flush=True)
                e.shutdown(wait=False, cancel_futures=True)
                sys.exit(1)
            somme[nome].append((s, testo))
    for nome, x in somme.items():
        print(f'{nome}: {len(x)} pezzi, {sum(s for s, _t in x):.1f} s; {x[0][1]}')
    print(f'TUTTE GIUSTE: {len(tutti)} pezzi in {time.time() - t:.0f} s con {o.processi} processi' + (' (AddressSanitizer e UBSan)' if o.asan else ''))


if __name__ == '__main__':
    main()
