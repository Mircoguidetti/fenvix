"""Proof F: whoever does not know about images stops, and whoever loads one stops when the program does not say that it can receive it.

    python3 -I stops.py TREE BASE WORK        after prove_circuits.py, uvm.py (1 and 2) and lane.py on TREE WORK. BASE: the tree without the changes
    python3 -I stops.py TREE BASE WORK --graft N     TREE has only the changes 1..N of patches/, WORK is that of the whole tree, after stops.py (prefixes.py runs it)

1. the readers of BASE in front of circuits and programs with images (`fnxir` 100, 102; `isa` 101, 102, 104, 105; `.fnxm` 101, 102);
2. the readers of TREE, called as everybody calls them today, without saying that they know about images; circuits and programs handed over in memory;
3. the loaders of TREE, new and old, in front of programs compiled by BASE, of `fixed` memories, of wrong names, of memories taken away, of made-up states.
Each line of the answer is a case that did not stop, or that stopped for another reason. Every part runs on its own, because the trees have modules with
the same names. Prints one line of JSON."""
import json
import os
import random
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
TREE, BASE, WORK = (os.path.abspath(x) for x in sys.argv[1:4])
ERRORS, CASES = [], []
ROM = os.path.join(WORK, 'rom_reg')


def use(tree, *folders):
    sys.path[:0] = [os.path.join(tree, 'lab', 'rtl-fpga', x) for x in folders]


def read(path):
    with open(path, encoding='utf-8') as h:
        return h.read()


def program(path):
    """(document, words of each core), without any reader of the project"""
    import struct
    doc = json.loads(read(path + '.fnxp.json'))
    with open(path + '.fnxp.bin', 'rb') as h:
        w = struct.unpack(f'<{os.path.getsize(path + ".fnxp.bin") // 8}Q', h.read())
    return doc, {(c['fpga'], c['core']): list(w[c['inizio']:c['inizio'] + c['lunghezza']]) for c in doc['core']}


def stops(what, fn, *texts):
    """fn must raise, with one of the texts in the message"""
    CASES.append(what)
    try:
        fn()
    except Exception as e:                                       # any kind: what counts is that it stops and says why
        if not any(t in str(e) for t in texts):
            ERRORS.append(f'{what}: stopped, but it says "{type(e).__name__}: {str(e)[:200]}"')
    else:
        ERRORS.append(f'{what}: did not stop')


def equal(what, a, b):
    CASES.append(what)
    if a != b:
        ERRORS.append(f'{what}: {str(a)[:200]}, expected {str(b)[:200]}')


# ---- the readers of BASE and of TREE
IMAGE = 'immagin', 'image'


def readers(tree, old):
    """circuits, programs of phase 3, `.fnxm`"""
    use(tree, 'compilatore-v4')
    import percorsi  # noqa: F401
    import fnx
    import modello_rif
    import veloce
    says = (lambda *t: (*t, *IMAGE)) if old else (lambda *_t: IMAGE)
    stops('fnx.leggi_testo 100', lambda: fnx.leggi_testo(read(f'{ROM}/v0.fnx')), *says('fnxir 0'))
    for n, isa in ('rom_reg/p2', 102), ('rom_reg/p1', 102), ('shell/uvm1/chip-shell', 101):
        doc, words = program(os.path.join(WORK, n))
        equal(f'isa of {n}', doc['isa'], isa)
        stops(f'phase 3 da_file {isa}', lambda: modello_rif.Programma.da_file(os.path.join(WORK, n)), *says(f'isa {isa}', 'isa diverso', 'isa'))    # noqa: B023
        stops(f'phase 3 Programma {isa}', lambda: modello_rif.Programma(doc, words), *says('isa'))      # noqa: B023
    so = veloce.libreria()
    for n, v in ('fnxm-102', '102'), ('fnxm-101', '101'):
        text = read(f'{WORK}/{n}')
        equal(f'version of {n}', text.split()[1], v)
        CASES.append(f'phase 3 fnxm_carica {v}')
        if so.fnxm_carica(text.encode()):
            ERRORS.append(f'phase 3 fnxm_carica {v}: did not stop')
        elif not old and v == '102' and not any(t in so.fnxm_errore_caricamento().decode() for t in IMAGE):
            ERRORS.append(f'phase 3 fnxm_carica {v}: {so.fnxm_errore_caricamento().decode()}')
    from importlib import util
    spec = util.spec_from_file_location('compila4', os.path.join(tree, 'lab', 'rtl-fpga', 'compilatore-v4', 'compila4.py'))
    C = util.module_from_spec(spec)
    sys.modules['compila4'] = C
    spec.loader.exec_module(C)
    if old:
        return
    # a circuit handed over in memory to a pass that does not know: it must not start from 0 in silence
    import anticipa
    import catene_mux
    import dividi_fpga
    import fronte
    import legalizza
    import morti
    f = fnx.leggi_testo(read(f'{ROM}/v0.fnx'), images=True)
    for what, fn in {'catene_mux': lambda: catene_mux.catene_mux(f), 'morti.togli': lambda: morti.togli(f), 'legalizza': lambda: legalizza.legalizza(f), 'anticipa': lambda: anticipa.anticipa(f),
                     'dividi_fpga': lambda: dividi_fpga.dividi_fpga(f, 2, a_caso=random.Random(0)), 'fronte.prepara': lambda: fronte.prepara(f, 1), 'mems': lambda: f.mems}.items():
        stops(f'Fnx with images to {what}', fn, *IMAGE)
    p = modello_rif.Programma.da_file(f'{ROM}/p2', images=True)
    stops('phase 3 p.memorie', lambda: p.memorie, *IMAGE)
    import esporta
    stops('phase 3 esporta.testo', lambda: esporta.testo(p), *IMAGE)
    stops('phase 3 scrivi_file', lambda: modello_rif.scrivi_file(f'{WORK}/never', *program(f'{ROM}/p2')), *IMAGE)


def readers2(tree, old):
    use(tree, 'n5-clock/fnxir2')
    import fnx2
    stops('fnx2.leggi_testo 102', lambda: fnx2.leggi_testo(read(f'{ROM}/v2.fnx')), *(('fnxir 2',) if old else ()), *IMAGE)
    stops('fnx2.leggi_testo 100', lambda: fnx2.leggi_testo(read(f'{ROM}/v0.fnx'), **({} if old else {'images': True})), 'fnxir 2')
    if not old:
        f = fnx2.leggi_testo(read(f'{ROM}/v2.fnx'), images=True)
        stops('Fnx2 mems', lambda: f.mems, *IMAGE)


def readers_uvm(tree, old):
    use(tree, 'g1-g2')
    import prova_nomi as N
    import modello_rif
    import veloce
    says = ('isa', *IMAGE) if old else IMAGE
    for n in 'rom_reg/p2', 'shell/uvm1/chip-shell':
        stops(f'phase 2 da_file {n}', lambda: modello_rif.Programma.da_file(os.path.join(WORK, n)), *says, 'isa')       # noqa: B023
        stops(f'phase 2 Programma {n}', lambda: modello_rif.Programma(*program(os.path.join(WORK, n))), *says, 'isa')   # noqa: B023
    so = veloce.libreria()
    for v in '101', '102':
        CASES.append(f'phase 2 fnxm_carica {v}')
        if so.fnxm_carica(read(f'{WORK}/fnxm-{v}').encode()):
            ERRORS.append(f'phase 2 fnxm_carica {v}: did not stop')
    folder = os.path.join(WORK, 'names-old' if old else 'names-new')
    os.makedirs(folder, exist_ok=True)
    lib = N.libreria_nomi(folder, False)
    CASES.append('nomi.cpp')
    if old and lib.fnxn_carica(read(f'{WORK}/fnxm-101').encode()) or lib.fnxn_carica(read(f'{WORK}/fnxm-102').encode()):
        ERRORS.append('nomi.cpp: did not stop')


def readers4(tree, old):
    use(tree, 'lane-compiler')
    import paths
    import modello_v5 as V5
    says = ('isa', *IMAGE) if old else IMAGE
    lane = f'{ROM}/lane'
    for v in '0', '1':
        doc, words = program(lane + v)
        equal(f'isa of lane{v}', doc['isa'], 104 + int(v))
        four = {'modello_v4': lambda: paths.MODEL4.Programma(doc, words), 'carica4': lambda: paths.LOADER4.Caricatore(doc, words)}       # noqa: B023
        for name, make in (four if v == '0' else {'modello_v5': lambda: V5.Programma(doc, words, open(f'{lane}1.fnxc.bin', 'rb').read())}).items():       # noqa: B023
            stops(f'{name} {doc["isa"]}', make, *says, 'isa')
    stops('modello_v5 da_file', lambda: V5.Programma.da_file(lane + '1'), *says)
    if old:
        return
    import fast_run
    p5 = V5.Programma.da_file(lane + '1', images=True)
    p4 = paths.MODEL4.Programma(*program(lane + '0'), images=True)
    for p in p4, p5:
        stops('v4 p.memorie', lambda: p.memorie, *IMAGE)                                             # noqa: B023
        stops('fast_run', lambda: fast_run.Machine(p), *IMAGE)                                       # noqa: B023
    stops('scrivi_file v5', lambda: V5.scrivi_file(f'{WORK}/never', *program(lane + '1'), b''), *IMAGE, 'scritto')
    # a program that somebody else opened, put into the loader of the C++ model
    doc, words = program(lane + '0')
    c = paths.LOADER4.Caricatore({k: x for k, x in dict(doc, isa=4).items() if k not in ('immagini', 'loadable')}, words)
    c.p = p4
    stops('carica4.blocco', c.blocco, *IMAGE)
    stops('carica4.scritture', lambda: c.scritture(0), *IMAGE)


# ---- the loaders
def compile_old(tree):
    """run by BASE: rom_reg without its file, 2 FPGAs, an early read; and a program of the v4 with derived registers"""
    use(tree, 'compilatore-v4')
    import percorsi  # noqa: F401
    import compila4 as C
    import dividi_fpga as DF
    import fnx
    import modello_rif
    text = '\n'.join(x for x in read(f'{ROM}/v0.fnx').replace('fnxir 100', 'fnxir 0').split('\n') if x.split(' ')[0] not in ('image', 'words'))
    f = fnx.leggi_testo(text)
    for s in range(40):
        doc, prog, _i = C.compila(f, 2, C.Opzioni(2, 2, 1, (1,), (1,)), divisione=lambda g: DF.dividi_fpga(g, 2, a_caso=random.Random(s)))      # noqa: B023
        if any(n.startswith('anticipa/') for n in doc['registri']):
            break
    else:
        raise SystemExit('no early read')
    modello_rif.scrivi_file(f'{WORK}/old2', doc, prog, C.ISA.leggi_tabella())


def loaders(tree):
    """phase 3 and phase 2, in front of an old program and of the ones of today"""
    use(tree, 'compilatore-v4')
    import percorsi  # noqa: F401
    import compila4 as C
    import dividi_fpga as DF
    import fnx
    import fronte
    import images
    import modello_rif as M
    B = os.path.join(ROM, 'B', 'four_b.hex')
    NO = 'non dice che', 'does not say that'
    old = M.Programma.da_file(f'{WORK}/old2', images=True)
    stops('phase 3: image on a program of BASE', lambda: old.load_image('rom_reg.mem', B, 'hex'), *NO)
    stops('document of BASE', lambda: images.replace_in_document(program(f'{WORK}/old2')[0], 'rom_reg.mem', B, 'hex'), *NO)
    new = M.Programma.da_file(f'{ROM}/p2', images=True)
    stops('wrong name', lambda: new.load_image('rom_reg.men', B), 'wrong name', 'non c\'è')
    fixed = M.Programma.da_file(f'{WORK}/later_initial/p2k', images=True)
    stops('fixed memory', lambda: fixed.load_image('later_initial.mem', B), *NO)
    f = fnx.leggi_testo(read(f'{ROM}/v0.fnx'), images=True)
    stops('circuit: wrong name', lambda: f.load_image('rom_reg.men', B), 'non c\'è')
    bare = f.take_images()[0]
    stops('circuit without images', lambda: bare.load_image('rom_reg.mem', B, 'hex'), *NO)
    g = fnx.leggi_testo(read(f'{WORK}/later_initial/v0.fnx'), images=True)
    stops('circuit: fixed memory', lambda: g.load_image('later_initial.mem', B), 'is fixed')
    # a memory that no output needs: the compiler takes it away, and its name is not there any more
    useless = fnx.leggi_testo(read(f'{ROM}/v0.fnx').replace('out q %6', 'out q %2'), images=True)
    for F in 1, 2:
        doc, prog, _i = C.compila(useless, F, C.Opzioni(2, 2, 1, (1,), (1,)), divisione=lambda h: DF.dividi_fpga(h, F, a_caso=random.Random(0)))     # noqa: B023
        equal('memory taken away', (doc['memorie'], doc['isa']), ({}, 2))
        p = M.Programma(doc, prog, images=True)
        stops('image for a memory taken away', lambda: p.load_image('rom_reg.mem', B), *NO, 'wrong name')        # noqa: B023
    two = read(f'{WORK}/two/v0.fnx').replace('next %3 %9', 'next %3 %7').replace('out r %4\n', '')          # now only two.data gets to an output
    doc, prog, _i = C.compila(fnx.leggi_testo(two, images=True), 1, C.Opzioni(2, 2, 1, (1,), (1,)))
    equal('one of two memories taken away', (doc['isa'], set(doc['memorie']), set(doc['immagini'])), (102, {'two.data'}, {'two.data'}))
    p = M.Programma(doc, prog, images=True)
    stops('image for the memory taken away', lambda: p.load_image('two.code', B), 'wrong name')
    # the working files of the compiler: circuits that already hold registers worked out from the contents
    cut = fronte.prepara(f, 2, lambda h: DF.dividi_fpga(h, 2, a_caso=random.Random(0)), images=True)
    for what, h in ('chip.fnx', cut.chip), *((f'pezzo{i}.fnx', h) for i, h in enumerate(cut.pezzi) if h and h.take_images()[1]):
        stops(f'image on {what}', lambda: fnx.leggi_testo(h.testo(), images=True).load_image('rom_reg.mem', B), 'is fixed')      # noqa: B023


def loaders2(tree):
    use(tree, 'g1-g2')
    import programma  # noqa: F401
    import modello_rif as M
    B = os.path.join(ROM, 'B', 'four_b.hex')
    doc, words = program(f'{WORK}/shell/uvm2/chip-shell')
    for k in 'immagini', 'loadable', 'derivati':
        del doc[k]
    doc['isa'] = 1
    stops('phase 2: image on a program of BASE', lambda: M.Programma(doc, words, images=True).load_image('shell.mem', B, 'hex'), 'non dice che', 'does not say that')


def loaders4(tree):
    """the deposit of the v4 model on the programs of genera_v4, which have early reads"""
    use(tree, 'isa-v4')
    import genera_v4
    import modello_v4 as V4
    NO = 'non dice che', 'does not say that'
    deposits = 0
    for seed in range(60):
        c = genera_v4.Circuito(seed)
        if not c.nmem:
            continue
        c = genera_v4.anticipa(c)
        if not c.derivati:
            continue
        out = genera_v4.compila(c, seed, voli=1, F=2)
        if out is None:
            continue
        doc, words = out[:2]
        n = next(iter(doc['memorie']))
        for what, change in {'as today, without derivati': lambda d: (d.pop('loadable'), d.update(derivati=[])), 'as today': lambda d: d.pop('loadable'), 'another memory': lambda d: d.update(loadable=[])}.items():
            d = json.loads(json.dumps(doc))
            change(d)
            m = V4.Macchina(V4.Programma(d, words))
            stops(f'v4 deposita, program {what}', lambda: m.deposita({}, {(n, 0): 1}), *NO)          # noqa: B023
        m = V4.Macchina(V4.Programma(doc, words))
        m.deposita({}, {(n, 0): 1})                             # who says it, can
        photo = m.fotografia()
        del photo['registri'][next(iter(photo['registri']))]
        stops('v4 ripristina with a register missing', lambda: m.ripristina(photo), 'mancano')       # noqa: B023
        deposits += 1
        if deposits == 10:
            break
    equal('programs of genera_v4 with early reads', deposits, 10)


def loaders5(tree):
    """what already writes a memory in the compiled programs of the v4 and of the lane: `deposita`, `ripristina`, `load` of fast_run"""
    use(tree, 'lane-compiler')
    NO = 'non dice che', 'does not say that'
    import paths
    import modello_v5 as V5
    import fast_run
    for p, model in (paths.MODEL4.Programma(*program(f'{ROM}/lane0'), images=True), paths.MODEL4), (V5.Programma.da_file(f'{ROM}/lane1', images=True), V5):
        m = model.Macchina(p)
        photo = m.fotografia()
        m.ripristina(photo)
        made = dict(photo, memorie={'rom_reg.mem': [1, 2, 3, 4]})
        stops('ripristina with another memory', lambda: m.ripristina(made), 'non è una fotografia')  # noqa: B023
        stops('ripristina without a fingerprint', lambda: m.ripristina({k: v for k, v in photo.items() if k != 'impronta'}), 'non è una fotografia')      # noqa: B023
        q = p.load_image('rom_reg.mem', os.path.join(ROM, 'B', 'four_b.hex'))
        stops('ripristina of the photograph of another image', lambda: model.Macchina(q).ripristina(photo), 'non è una fotografia')      # noqa: B023
        stops('wrong name v4', lambda: p.load_image('rom_reg.men', os.path.join(ROM, 'B', 'four_b.hex')), 'wrong name')                  # noqa: B023
        stops('deposit in a memory that is not there', lambda: m.deposita({}, {('rom_reg.men', 0): 1}), 'inesistente')                   # noqa: B023
    p = paths.MODEL4.Programma(*program(f'{WORK}/later_initial/lane0'), images=True)
    stops('v4 fixed memory', lambda: p.load_image('later_initial.mem', os.path.join(ROM, 'B', 'four_b.hex')), *NO)
    stops('v4 deposit in a fixed memory', lambda: paths.MODEL4.Macchina(p).deposita({}, {('later_initial.mem', 0): 1}), *NO)
    doc, words = program(f'{ROM}/lane0')
    for k in 'immagini', 'loadable':
        del doc[k]
    plain = paths.MODEL4.Programma(dict(doc, isa=4), words)
    stops('v4: image on a program of BASE', lambda: plain.load_image('rom_reg.mem', os.path.join(ROM, 'B', 'four_b.hex'), 'hex'), *NO)
    stops('v4: deposit on a program of BASE', lambda: paths.MODEL4.Macchina(plain).deposita({}, {('rom_reg.mem', 0): 1}), *NO)
    m = fast_run.Machine(plain, '-O0')
    stops('fast_run.load with a register missing', lambda: m.load({}, {}), 'missing')


def machines(tree):
    """who runs a program, or makes another one from it, with a check of its own: the RTL core of phase 3 and the converter of core-v4/chip"""
    use(tree, 'fase3/banco', 'core-v4/chip')
    import rtl
    import rtl_cl
    import modello_rif as M
    import chip4
    doc, words = program(f'{ROM}/p2')
    p = M.Programma(doc, words, images=True)
    for what, module in ('RTL core of phase 3', rtl), ('RTL core of phase 3 behind the shell', rtl_cl):
        stops(what, lambda: module.Macchina(p), 'programma isa 102')                                 # noqa: B023
    stops('chip4.converti', lambda: chip4.converti(doc, words), 'solo programmi v2')


def host(tree, old):
    """the library in C, in front of isa 104, 105 and of a `loadable` that is not there. Since it knows the lane it loads isa 105 too, on a backend with the lane"""
    use(tree, 'runtime-host/tests')
    import lib
    s = lib.Backend(x=None)
    for n in ('program', 'load', 'read', 'write', 'write_cycle', 'held_inputs', 'run'):
        setattr(s, n, lib.FUNCTIONS[n](lambda *_a: 0))
    if old:
        stops('host 104', lambda: lib.Rt(f'{ROM}/lane0', s), 'isa 104')
        stops('host 105', lambda: lib.Rt(f'{ROM}/lane1', s), 'isa 105')
        return
    if 'lane' not in lib.FUNCTIONS:                                 # the tree made from patches/: its library is older than the lane
        stops('host 105', lambda: lib.Rt(f'{ROM}/lane1', s), 'isa 105')
    else:
        stops('host 105 without a lane', lambda: lib.Rt(f'{ROM}/lane1', s), 'does not take a program with the lane')
        written = {}
        s.lane = lib.FUNCTIONS['lane'](lambda *_a: 0)
        s.write = lib.FUNCTIONS['write'](lambda _x, f, a, v, n, _e: written.update({(f, a + i): v[i] for i in range(n)}) or 0)
        rt = lib.Rt(f'{ROM}/lane1', s)
        rt.load()
        rt.close()
        doc, _words = program(f'{ROM}/lane1')
        first, m = min(written), doc['memorie']['rom_reg.mem']
        equal('host 105: the words of its image', written, {(m['fpga'], first[1] + i): int(v, 16) for i, v in doc['immagini']['rom_reg.mem']['words']})
    import fake
    doc, words = program(f'{ROM}/lane0')
    for k in 'immagini', 'loadable':
        del doc[k]
    fake.write_files(f'{WORK}/host-old', dict(doc, isa=4), [w for c in doc['core'] for w in words[c['fpga'], c['core']]])
    rt = lib.Rt(f'{WORK}/host-old', s)
    rt.load()
    for what, fn in {'deposit': lambda: rt.deposit([('rom_reg.mem', 0, [1])]), 'image': lambda: rt.image('rom_reg.mem', [1])}.items():
        stops(f'host: {what} on a program of BASE', fn, 'does not say that')
    rt.close()


def write_fnxm(tree):
    use(tree, 'compilatore-v4')
    import percorsi  # noqa: F401
    import esporta
    import modello_rif
    for v, n in ('102', 'rom_reg/p2'), ('101', 'shell/uvm1/chip-shell'):
        if v == '102':
            text = esporta.testo(modello_rif.Programma.da_file(os.path.join(WORK, n), images=True), images=True)
        else:
            text = read(f'{WORK}/shell/uvm1/shell.fnxm')
        with open(f'{WORK}/fnxm-{v}', 'w', encoding='utf-8') as h:
            h.write(text)


PARTS = {'write_fnxm': (write_fnxm, TREE), 'compile_old': (compile_old, BASE), **{f'{name}{" old" if old else ""}': (fn, BASE if old else TREE, old) for name, fn in {
    'readers': readers, 'readers2': readers2, 'readers_uvm': readers_uvm, 'readers4': readers4, 'host': host}.items() for old in (True, False)},
    'loaders': (loaders, TREE), 'loaders2': (loaders2, TREE), 'loaders4': (loaders4, TREE), 'loaders5': (loaders5, TREE), 'machines': (machines, TREE)}


def grafted(n):
    """the parts for a tree with only the first n changes: the readers that nobody has opened yet are like those of BASE"""
    opened = {'readers': 3, 'readers2': 1, 'readers_uvm': 4, 'readers4': 5, 'host': 6}
    loads = {'loaders': 3, 'loaders2': 3, 'machines': 3, 'loaders4': 5, 'loaders5': 5}
    return [x if n >= k else x + ' old' for x, k in opened.items()] + [x for x, k in loads.items() if n >= k]


def main():
    graft = int(sys.argv[5]) if sys.argv[4:5] == ['--graft'] else None
    if len(sys.argv) > 4 and graft is None:
        fn, *arguments = PARTS[sys.argv[4]]
        if len(sys.argv) > 5:                                        # --graft: the readers of BASE that are still in TREE
            arguments[0] = TREE
        fn(*arguments)
        import common
        common.loaded_from(arguments[0])
        print(json.dumps([len(CASES), ERRORS]))
        return
    count, errors = 0, []
    for part in PARTS if graft is None else grafted(graft):
        r = subprocess.run([sys.executable, '-I', os.path.abspath(__file__), TREE, BASE, WORK, part, *(['grafted'] if graft else [])], capture_output=True, text=True)
        try:
            n, wrong = json.loads(r.stdout.strip().split('\n')[-1])
        except ValueError:
            n, wrong = 0, ['died: ' + ' | '.join(r.stderr.strip().split('\n')[-3:])]
        count, errors = count + n, errors + [f'{part}: {x}' for x in wrong]
    print(json.dumps({'stops': count, 'errors': errors}))
    return bool(errors)


if __name__ == '__main__':
    sys.exit(main())
