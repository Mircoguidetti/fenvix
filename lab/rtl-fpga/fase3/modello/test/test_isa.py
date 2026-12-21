"""Prove di `isa.py` e della tabella `isa.csv` (ISA.md §7).

Uso: python3 test/test_isa.py   (dalla cartella motore/). Esce con 1 al primo errore.
"""
import os
import random
import shutil
import sys
import tempfile

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
import isa as ISA  # noqa: E402

TAB = ISA.leggi_tabella()
rnd = random.Random(1)


def valori_casuali(nome):
    i = TAB[nome]
    v = {}
    for n in i.campi:
        if n in ISA.REGISTRI:
            v[n] = rnd.choice([0, 2047, rnd.randrange(2048)])
        else:
            lo, hi = ISA.INTERVALLI[n]
            v[n] = rnd.choice([lo, hi, rnd.randint(lo, hi)])
    if nome == 'SLICE':
        v['lo'] = rnd.randint(0, 15)
        v['w'] = rnd.randint(1, 16 - v['lo'])
    return v


def deve_fallire(f, *a, **k):
    try:
        f(*a, **k)
    except ISA.ErroreISA:
        return
    raise AssertionError(f'{f.__name__}{a} {k} doveva fallire')


def prova_tabella():
    # le istruzioni del contratto (ISA.md §3), né una in più né una in meno
    attese = {'NOP', 'SET', 'ADD', 'ADDC', 'SUB', 'SUBB', 'GETC', 'MUL', 'MULH', 'AND', 'OR', 'XOR', 'SHL', 'SHR',
              'SRA', 'FSHR', 'SLICE', 'SEQ', 'SLTU', 'SLTS', 'MUX', 'LLD', 'LST', 'SEND', 'XSEND', 'LUT'}
    assert set(TAB) == attese, set(TAB) ^ attese
    # posti fissi di §7
    for i in TAB.values():
        for n, pz in i.campi.items():
            atteso = {'rd': [(58, 48)], 'a': [(47, 37)], 'b': [(36, 26)], 'c': [(25, 15)], 'd': [(14, 4)]}.get(n)
            if atteso and not (i.nome == 'SEND' and n == 'rd'):
                assert pz == atteso, (i.nome, n, pz)
    assert TAB['LUT'].campi['f'] == [(59, 59), (3, 0)]
    assert TAB['LLD'].larghezza('base') == 15 and TAB['SET'].larghezza('v') == 16


def prova_andata_e_ritorno():
    for nome in TAB:
        for _ in range(300):
            v = valori_casuali(nome)
            w = ISA.codifica(TAB, nome, **v)
            assert 0 <= w < 1 << 64
            assert ISA.decodifica(TAB, w) == (nome, v), (nome, v, hex(w))


def prova_codici():
    # codici 25-29 liberi; LUT con f alto = codice 31
    for c in range(25, 30):
        deve_fallire(ISA.decodifica, TAB, c << 59)
    w = ISA.codifica(TAB, 'LUT', rd=1, a=2, b=3, c=4, d=5, f=17)
    assert w >> 59 == 31 and w & 0xF == 1
    w = ISA.codifica(TAB, 'LUT', rd=1, a=2, b=3, c=4, d=5, f=3)
    assert w >> 59 == 30 and w & 0xF == 3
    # ADD esatto bit per bit
    w = ISA.codifica(TAB, 'ADD', rd=0x7FF, a=1, b=2)
    assert w == (2 << 59) | (0x7FF << 48) | (1 << 37) | (2 << 26)


def prova_bit_fuori_campo():
    for nome in TAB:
        v = valori_casuali(nome)
        w = ISA.codifica(TAB, nome, **v)
        libero = ~TAB[nome].maschera_usata() & ((1 << 64) - 1)
        for b in range(64):
            if libero >> b & 1:
                deve_fallire(ISA.decodifica, TAB, w | (1 << b))


def prova_intervalli():
    deve_fallire(ISA.codifica, TAB, 'SHL', rd=0, a=0, k=16)
    deve_fallire(ISA.codifica, TAB, 'SLICE', rd=0, a=0, lo=10, w=7)
    deve_fallire(ISA.codifica, TAB, 'SLICE', rd=0, a=0, lo=0, w=0)
    deve_fallire(ISA.codifica, TAB, 'NOP', n=0)
    deve_fallire(ISA.codifica, TAB, 'ADD', rd=2048, a=0, b=0)
    deve_fallire(ISA.codifica, TAB, 'ADD', rd=-1, a=0, b=0)
    deve_fallire(ISA.codifica, TAB, 'LLD', rd=0, a=0, base=32768)
    deve_fallire(ISA.codifica, TAB, 'ADD', rd=0, a=0)              # campo mancante
    deve_fallire(ISA.codifica, TAB, 'ADD', rd=0, a=0, b=0, c=0)    # campo in più
    deve_fallire(ISA.codifica, TAB, 'NOVITA', rd=0)
    deve_fallire(ISA.decodifica, TAB, 1 << 64)
    # costante fuori intervallo scritta a mano nei bit: il decodificatore la ferma
    deve_fallire(ISA.decodifica, TAB, (12 << 59) | (16 << 26))                 # SHL k = 16
    deve_fallire(ISA.decodifica, TAB, (16 << 59) | (10 << 26) | (7 << 15))     # SLICE lo 10 w 7
    deve_fallire(ISA.decodifica, TAB, 0)                                       # NOP n = 0


def prova_parola_non_intera():
    for x in (1.5, '1', True, None):
        try:
            ISA.decodifica(TAB, x)
        except ISA.ErroreISA:
            continue
        raise AssertionError(f'parola {x!r} accettata')


def prova_tabelle_rotte():
    with open(ISA.TABELLA) as f:
        testo = f.read()
    casi = {
        'sovrapposizione': testo.replace('ADD,63:59=2,rd:58:48 a:47:37 b:36:26', 'ADD,63:59=2,rd:58:48 a:47:37 b:37:27'),
        'codice doppio': testo.replace('SUB,63:59=4', 'SUB,63:59=3'),
        'registro corto': testo.replace('GETC,63:59=6,rd:58:48 a:47:37', 'GETC,63:59=6,rd:58:48 a:47:38'),
        'sintassi diversa': testo.replace('MUL,63:59=7,rd:58:48 a:47:37 b:36:26,rd a b', 'MUL,63:59=7,rd:58:48 a:47:37 b:36:26,rd a'),
        'campo stretto': testo.replace('base:14:0,rd a #base', 'base:13:0,rd a #base'),
        'LUT sul codice 15': testo.replace('LUT,63:60=15', 'LUT,63:60=7'),
        'colonna mancante': testo.replace('GETC,63:59=6,rd:58:48 a:47:37,rd a,L,', 'GETC,63:59=6,rd:58:48 a:47:37,rd a,L'),
        'codice senza =': testo.replace('SEQ,63:59=17', 'SEQ,63:59'),
        'campo senza :': testo.replace('MULH,63:59=8,rd:58:48', 'MULH,63:59=8,rd:58'),
        'codice negativo': testo.replace('SEQ,63:59=17', 'SEQ,63:59=-1'),
        'latenza': testo.replace('XSEND,63:59=24,slot:36:21 a:47:37,#slot a,L', 'XSEND,63:59=24,slot:36:21 a:47:37,#slot a,2'),
    }
    d = tempfile.mkdtemp()
    try:
        for nome, t in casi.items():
            assert t != testo, nome
            p = os.path.join(d, 'isa.csv')
            with open(p, 'w') as f:
                f.write(t)
            try:
                ISA.leggi_tabella(p)
            except ISA.ErroreISA:      # solo questo errore: un ValueError di Python farebbe fallire la prova
                continue
            raise AssertionError(f'tabella rotta accettata: {nome}')
    finally:
        shutil.rmtree(d)


if __name__ == '__main__':
    n = 0
    for nome, f in list(globals().items()):
        if nome.startswith('prova_'):
            f()
            n += 1
    print(f'test_isa: {n} prove passate')
