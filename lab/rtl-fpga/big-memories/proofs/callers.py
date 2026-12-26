"""Proof 2c: who does not ask for the cut stops, and so does who asks for it and does not put the pieces back together.

    python3 -I callers.py TREE WORK          after `verilog.py TREE WORK reference opening` and `no_image`

1. every call of `prepara`, and every file that uses split_memories, found with `git grep`: who asks for the cut is in the list ASK, and calls `join`; nobody else asks;
2. the two `prepara`, and the passes under them, without `split=True`, in front of a big memory with and without an image;
3. the pieces left loose: `attach` and `check` of the images, `da_sola`, a `join` with a piece missing, moved, or of another size;
4. not enough cores with a memory; a memory whose name looks like a piece. Prints one line of JSON; exits with 1 if anything is wrong."""
import copy
import json
import os
import re
import subprocess
import sys

TREE, WORK = (os.path.abspath(x) for x in sys.argv[1:3])
ROOT = os.path.join(TREE, 'lab', 'rtl-fpga')
sys.path.insert(0, os.path.join(ROOT, 'compilatore-v4'))
import percorsi  # noqa: E402,F401
import compila4 as C  # noqa: E402
import compila_fpga  # noqa: E402
import dividi_fpga as DF  # noqa: E402
import documento  # noqa: E402
import fnx  # noqa: E402
import fronte  # noqa: E402
import legalizza  # noqa: E402
import program_images  # noqa: E402
import split_memories as S  # noqa: E402
import random  # noqa: E402

ASK = {'fase2/compilatore/compila_fpga.py', 'fase3/programmi/compila_v2.py', 'g1-g2/programma.py', 'compilatore-v4/compila4.py', 'lane-compiler/compile_lane.py'}
ERRORS, SAID = [], []


def stops(what, fn, text):
    try:
        fn()
    except Exception as e:                                          # noqa: BLE001
        SAID.append(f'{what}: {type(e).__name__}: {str(e)[:160]}')
        if not re.search(text, str(e)):
            ERRORS.append(f'{what}: stopped, but it says {type(e).__name__}: {str(e)[:200]}')
    else:
        ERRORS.append(f'{what}: did not stop')


def grep(pattern):
    out = subprocess.run(['git', '-C', ROOT, 'grep', '-nE', pattern, '--', '*.py'], capture_output=True, text=True, check=True).stdout
    return [x.split(':', 2) for x in out.strip().split('\n') if '/unfinished/' not in x]


def main():
    calls = grep(r'(fronte|compila_fpga|CF|FR)\.prepara\(')
    asking = {f for f, _n, _t in grep(r'\bsplit=True\b') if f != 'compilatore-v4/fronte.py' and not f.startswith('big-memories/')}      # a line of documentation, and this file
    if asking != ASK or len(calls) < 15:
        ERRORS.append(f'who asks for the cut: {sorted(asking ^ ASK)}, {len(calls)} calls')
    for f in ASK:
        with open(os.path.join(ROOT, f), encoding='utf-8') as h:
            text = h.read()
        if len(re.findall(r'split_memories\.join\(', text)) < 1:
            ERRORS.append(f'{f}: asks for the cut, and does not join')
    others = sorted({f for f, _n, t in calls if f not in ASK and 'split' not in t})
    text = r'32\.?768|non stanno|non sta '
    for name in 'opening', 'no_image':
        with open(os.path.join(WORK, name, 'v0.fnx'), encoding='utf-8') as h:
            f = fnx.leggi_testo(h.read(), images=True)
        bare, images = f.take_images()
        divide = lambda g: DF.dividi_fpga(g, 2, a_caso=random.Random(1))
        stops(f'{name}: compila_fpga.prepara', lambda: compila_fpga.prepara(bare), text)                 # noqa: B023
        stops(f'{name}: legalizza', lambda: legalizza.legalizza(bare), text)                             # noqa: B023
        for F in 1, 2:
            stops(f'{name}: fronte.prepara, {F}', lambda: fronte.prepara(f, F, divide if F > 1 else None, images=True), text)        # noqa: B023
        if images:                                                  # who does not ask for the images either stops before
            stops(f'{name}: fronte.prepara, images not asked for', lambda: fronte.prepara(f, 1, split=True), 'immagin|image')        # noqa: B023
        doc, prog, info = C.compila(f, 1, C.Opzioni(6, 6, 1, (1,), (1,)))
        loose = dict(doc, memorie=S.flat(doc['memorie']))
        for k in 'immagini', 'loadable':
            loose.pop(k, None)
        if images:
            stops(f'{name}: images put on loose pieces', lambda: program_images.attach(dict(loose, isa=2), images, []), 'still in pieces')      # noqa: B023
            stops(f'{name}: images checked on loose pieces', lambda: program_images.check(loose, bare, images, {}), 'still in pieces|pieces')  # noqa: B023
        big = S.big(bare)
        if S.join(loose['memorie'], big) != doc['memorie']:
            ERRORS.append(f'{name}: join does not give back the memories of the program')
        m = next(iter(big))
        first = S.piece(m, 0, 0)
        for what, change in {'a piece missing': lambda x: x.pop(first), 'a piece less deep': lambda x: x[first].update(profondita=5), 'a piece less wide': lambda x: x[first].update(w=3),
                             'a piece with two words': lambda x: x[first].update(parole_per_voce=2), 'whole as well': lambda x: x.update({m: dict(x[first])}),
                             'a piece too many': lambda x: x.update({S.piece(m, 99, 0): dict(x[first])})}.items():       # noqa: B023
            x = copy.deepcopy(loose['memorie'])
            change(x)
            if what == 'a piece too many':                          # it stays a memory with a name of its own: whoever looks at the program sees it
                if S.piece(m, 99, 0) not in S.join(x, big):
                    ERRORS.append(f'{name}: {what}: lost')
                continue
            stops(f'{name}: join, {what}', lambda: S.join(x, big), 'memory .*pieces|the pieces are not')  # noqa: B023
        for F, o, what in (1, C.Opzioni(2, 1, 1, (1,), (1,)), '2 cores'), (1, C.Opzioni(6, 6, 8, (1,), (1,)), '36 cores, a memory in one of 8'), (2, C.Opzioni(6, 6, 16, (1,), (1,)), '2 FPGAs, a memory in one core of 16'):
            stops(f'{name}: {what}', lambda: C.compila(f, F, o, divisione=divide if F > 1 else None), text)     # noqa: B023
    with open(os.path.join(WORK, 'opening', 'v0.fnx'), encoding='utf-8') as h:
        f = fnx.leggi_testo(h.read(), images=True)
    parts = []
    keep = documento.unisci
    documento.unisci = lambda *a, **k: parts.append(a) or keep(*a, **k)
    try:
        _d, _p, info = C.compila(f, 2, C.Opzioni(6, 6, 1, (1,), (1,)), divisione=lambda g: DF.dividi_fpga(g, 2, a_caso=random.Random(1)))
    finally:
        documento.unisci = keep
    part = [x for a in parts for y in a if isinstance(y, (list, tuple)) for x in y if isinstance(x, dict) and any('#' in n for n in x.get('memorie', {}))]
    if not part:
        ERRORS.append('no part of a program with loose pieces was found')
    for x in part[:1]:
        stops('one FPGA alone, with pieces and an image', lambda: documento.da_sola(x, info['fronte'].stati), 'non porta il contenuto|piece')     # noqa: B023
    # a circuit that already has a memory with the name of a piece
    g = fnx.Fnx()
    g.nome, g.clock = 'clash', 'clk'
    a, d, we = g.ingresso('a', 17), g.ingresso('d', 16), g.ingresso('we', 1)
    for i, (n, depth) in enumerate((('m', 40000), ('m#0.0', 8))):
        k = g.memoria(n, 16, depth, n)
        g.scrivi(k, we, a, d)
        g.uscita(f'q{i}', g.op('memr', 16, [k, a]))
    stops('a memory with the name of a piece', lambda: C.compila(g, 1, C.Opzioni(2, 2, 1, (1,), (1,))), 'name|nome|m#0.0|due volte')
    print(json.dumps({'calls of prepara': len(calls), 'files that do not ask': others, 'stopped': len(SAID), 'errors': ERRORS, 'said': SAID}))
    return bool(ERRORS)


if __name__ == '__main__':
    sys.exit(main())
