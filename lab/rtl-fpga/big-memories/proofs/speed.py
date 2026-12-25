"""Proof 5: how much a cut memory slows the chip down. PicoRV32 with its memory inside, from 64 KiB to 1 MiB, compiled for cores in a 12 x 8 grid, memories in one of 4.

    python3 -I speed.py TREE WORK [--jobs 3] [--out FILE.json]
    python3 -I speed.py --table FILE.json              the table of RISULTATI.md: medians, and how much more than 64 KiB

For every size: 1 FPGA; 2 FPGAs divided by the compiler, and 2 FPGAs with the memory on one and the processor on the other (the hardest case: every read goes through the
exchange, so it is moved ahead). With 2 FPGAs the memory is cut after the early reads, as the compiler does, and before them: there the circuit is cut first, each piece is
a memory of its own for the compiler and has an early read of its own. 64 KiB is not cut; `64 cut` is the same memory cut in two all the same, to see what the cut alone costs.
VCPL: cycles of the FPGA for one cycle of the chip, the best and the median of ten seeds,
because from one seed to the next it changes by 5-10%. Every program runs 400 cycles of a real firmware in the C++ model against the interpreter."""
import concurrent.futures
import itertools
import json
import os
import statistics
import subprocess
import sys
import types

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
IMAGES = os.path.join(HERE, '..', '..', 'memory-images')
SIZES = {'64': 14, '64 cut': 14, '128': 15, '256': 16, '1024': 18}         # KiB: bits of the address of a word
MEMORY = 'pico_memory.memory'


def translate(tree, work, size):
    """the circuit in FNX-IR 0, with the firmware of memory-images"""
    root = os.path.join(tree, 'lab', 'rtl-fpga')
    sys.path[:0] = [os.path.join(root, 'traduttore-radice', 'front'), os.path.join(IMAGES, 'proofs')]
    sys.setrecursionlimit(20000)
    import netlist
    import tree as TREE_OF
    import abbassa
    import firmware
    here, bits = os.path.join(work, size.replace(' ', '-')), SIZES[size]
    os.makedirs(here)
    with open(os.path.join(IMAGES, 'picorv32', 'pico_memory.sv'), encoding='utf-8') as h:
        text = h.read()
    for old, new, times in (('[0:16383]', f'[0:{(1 << bits) - 1}]', 1), ('address[15:2]', f'address[{bits + 1}:2]', 2), ("address[31:16] == 16'd0", f"address[31:{bits + 2}] == {30 - bits}'d0", 1)):
        if text.count(old) != times:
            raise SystemExit(f'{old}: {text.count(old)} times in pico_memory.sv')
        text = text.replace(old, new)
    source = os.path.join(here, 'pico_memory.sv')
    with open(source, 'w', encoding='utf-8') as h:
        h.write(text)
    built = firmware.build(os.path.join(root, 'fase1', 'banco', 'firmware'), os.path.join(here, 'firmware'))
    os.chdir(os.path.dirname(built['A']))
    files, model = [source, os.path.join(os.environ['FNX_STRUMENTI'], 'src-picorv32', 'picorv32.v')], os.path.join(here, 'model')
    os.makedirs(model)
    TREE_OF.verilator(files, 'pico_memory', model)
    f, _net = netlist.translate(TREE_OF.load(model, (files, 'pico_memory', ())), {'clk': (10, 0)}, lambda: TREE_OF.divisions(files, 'pico_memory', ()))
    with open(os.path.join(here, 'v0.fnx'), 'w', encoding='utf-8') as h:
        h.write(abbassa.abbassa(f)[0].testo())
    return {'size': size}


def compile_(tree, work, size, F, apart, before, seed):
    root = os.path.join(tree, 'lab', 'rtl-fpga')
    sys.path.insert(0, os.path.join(root, 'compilatore-v4'))
    import percorsi  # noqa: F401
    import compila4 as C
    import dividi_fpga as DF
    import fnx
    import interprete
    import split_memories as S
    import veloce
    import modello_rif as M
    with open(os.path.join(work, size.replace(' ', '-'), 'v0.fnx'), encoding='utf-8') as h:
        f = fnx.leggi_testo(h.read(), images=True)
    if size == '64 cut':
        S.WORDS = S.BANK = 16384
    ours = f
    if before:                                                      # the contents go to the pieces too: the early reads of cycle 0 are worked out from them
        g, contents = f.take_images()
        import images
        pieces = {d['nome']: (d['larghezza'], d['profondita']) for d in S.split(g).mems.values()}
        x, words = contents[MEMORY], {}
        for i, v in x.words.items():
            for s in range(2):
                if v >> 16 * s & 0xFFFF:
                    words.setdefault(S.piece(MEMORY, i // S.BANK, s), {})[i % S.BANK] = v >> 16 * s & 0xFFFF
        ours = S.split(g).with_images({n: images.Image(y, False).check(n, *pieces[n]) for n, y in words.items()})

    def divide(g):
        count = itertools.count()
        alone = DF.dividi_fpga(g, len(g.regs) + len(g.mems) + len(g.uscite), a_caso=types.SimpleNamespace(randrange=lambda _F: next(count)))    # every group its own number
        groups = {b for (kind, name), b in alone.blocco_pozzo.items() if kind == 'm' and name.startswith(MEMORY)}
        return DF.dividi_fpga(g, 2, fissa={k: int(b in groups) for k, b in alone.blocco_pozzo.items()})
    doc, prog, info = C.compila(ours, F, C.Opzioni(12, 8, 4, (seed,), (2,)), tieni_stato=True, divisione=divide if apart else None)
    path = os.path.join(work, f'{size}-{F}-{apart}-{before}-{seed}'.replace(' ', '-'))
    M.scrivi_file(path, doc, prog, C.ISA.leggi_tabella(), images=True)
    p = M.Programma.da_file(path, images=True)
    m, i, wrong = veloce.Macchina(p), interprete.Interprete(f), 0
    for k in range(400):
        x = {'resetn': int(k >= 8)}
        i.imposta(x)
        o = i.valuta()
        i.fronte()
        m.scrivi_ingressi(x)
        m.scritti = set()
        m._passo()
        if k % 40 == 39:
            m.so.fnxm_stato(m.h, m.buf)
        got = {n: sum(m.V[(fp, c)][r] << 16 * j for j, (fp, c, r) in enumerate(d['parole'])) for n, d in p.uscite.items()} if F == 1 else {}
        wrong += any(got[n] != o[n] for n in got)
        regs = {n: sum(m.V[(fp, c)][r] << 16 * j for j, (fp, c, r) in enumerate(d['padrone'])) for n, d in p.registri.items()}
        wrong += any(regs[d['nome']] != i.R[q] for q, d in f.regs.items() if d['nome'] in regs)
    return {'size': size, 'F': F, 'apart': apart, 'before': before, 'seed': seed, 'vcpl': doc['vcpl'], 'pieces': sum(len(d.get('pezzi', [0])) for n, d in doc['memorie'].items() if n.startswith(MEMORY)),
            'early': len(info['fronte'].letture), 'exchanged words': sum(len({x[0] for x in s['destinazioni']}) for s in doc['scambi']), 'wrong': wrong}


def step(tree, work, *a):
    r = subprocess.run([sys.executable, '-I', os.path.abspath(__file__), tree, work, '--step', json.dumps(a)], capture_output=True, text=True)
    if r.returncode:
        return {'step': a, 'vcpl': None, 'wrong': 1, 'died': r.stderr.strip().split('\n')[-1][:300]}
    return json.loads(r.stdout.strip().split('\n')[-1])


def table(path):
    with open(path, encoding='utf-8') as h:
        rows = {(x['size'], x['F'], x['apart'], x['before']): statistics.median(x['vcpl']) for x in json.load(h)}
    kinds = [(1, False, False), (2, False, False), (2, False, True), (2, True, False), (2, True, True)]
    print('| Memoria | 1 FPGA | 2 FPGA, taglio dopo | 2 FPGA, taglio prima | memoria da sola su una FPGA, dopo | la stessa, prima |\n| --- | --- | --- | --- | --- | --- |')
    for s in SIZES:
        cells = []
        for k in kinds:
            v, first = rows.get((s, *k)), rows['64', k[0], k[1], False]
            cells.append('–' if v is None else f'{v:g}'.replace('.', ',') + ('' if s == '64' else f' ({100 * (v / first - 1):+.0f}%)'))
        print(f'| {s.replace("cut", "tagliata")} KiB | ' + ' | '.join(cells) + ' |')


def main():
    if sys.argv[1] == '--table':
        return table(sys.argv[2])
    tree, work = (os.path.abspath(x) for x in sys.argv[1:3])
    if '--step' in sys.argv:
        a = json.loads(sys.argv[4])
        print(json.dumps((translate if len(a) == 1 else compile_)(tree, work, *a)))
        return 0
    jobs = int(sys.argv[sys.argv.index('--jobs') + 1]) if '--jobs' in sys.argv else 3
    os.makedirs(work)
    rows, bad = {}, 0
    with concurrent.futures.ThreadPoolExecutor(jobs) as pool:
        for r in pool.map(lambda s: step(tree, work, s), SIZES):
            if 'died' in r:
                raise SystemExit(r)
        todo = [(s, F, apart, before, seed) for s in SIZES for F, apart in ((1, False), (2, False), (2, True)) for before in ((False, True) if F == 2 and s != '64' else (False,)) for seed in range(1, 11)]
        for a, r in zip(todo, pool.map(lambda a: step(tree, work, *a), todo)):
            print(json.dumps(r), flush=True)
            bad += bool(r['wrong'])
            if r['vcpl']:
                rows.setdefault(a[:4], []).append(r)
    if '--out' in sys.argv:
        with open(sys.argv[sys.argv.index('--out') + 1], 'w', encoding='utf-8') as h:
            json.dump([{**{k: v for k, v in x[0].items() if k not in ('seed', 'vcpl', 'wrong')}, 'vcpl': [r['vcpl'] for r in x]} for x in rows.values()], h)
            h.write('\n')
    for (s, F, apart, before), all_ in rows.items():
        v, r = sorted(x['vcpl'] for x in all_), all_[0]
        print(f'{s} KiB, {F} FPGA{", memory apart" if apart else ""}{", cut before the early reads" if before else ""}: VCPL best {v[0]}, median {statistics.median(v):g}, worst {v[-1]}; {r["pieces"]} pieces, {r["early"]} early reads, {r["exchanged words"]} words exchanged')
    print(f'{len(todo)} programs, {bad} wrong')
    return bool(bad)


if __name__ == '__main__':
    sys.exit(main())
