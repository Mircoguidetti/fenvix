"""Proof 3: seen from outside a divided memory is one memory, with its name; and whoever does not know the pieces stops.

    python3 -I outside.py TREE WORK uvm F CIRCUIT      after `verilog.py TREE WORK all`: the generated shell inside a Verilator bench, and the names of nomi.cpp
    python3 -I outside.py TREE WORK host F CIRCUIT     the library runtime-host: load, read, deposit, photograph, second image; with FNXRT_LIB the build with the sanitizers
    python3 -I outside.py TREE WORK documents          runtime-host, the models and the model of the v4 in front of documents with wrong pieces
    python3 -I outside.py TREE WORK v4 CIRCUIT         the model of the v4 on the program of the lane compiler: deposit, photograph, the cycles after
    python3 -I outside.py TREE WORK readers BASE       the readers of BASE (the tree without patches/) and those of today that know nothing of the pieces: all stop
    python3 -I outside.py TREE WORK all BASE [--jobs 3]

Where a piece is, is worked out here from the document alone (`where`), not with the code under proof. Each step prints one line of JSON and exits with 1 if anything is wrong."""
import concurrent.futures
import copy
import hashlib
import json
import os
import random
import re
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import verilog as V  # noqa: E402

EDGES = [0, 1, 32766, 32767, 32768, 32769, 65535, 65536, 98303, 98304]


def where(x, entry, word):
    """(fpga, core, address) of a 16-bit word of an entry, as ISA.md says it in words"""
    if 'pezzi' not in x:
        return x['fpga'], x['core'], x['base'] + entry * x['parole_per_voce'] + word
    bank = entry // x['banco']
    y = x['pezzi'][bank * x['parole_per_voce'] + word]
    return y['fpga'], y['core'], y['base'] + entry - bank * x['banco']


def edges(x):
    return sorted({e for e in EDGES + [x['profondita'] - 2, x['profondita'] - 1] if 0 <= e < x['profondita']})


def program(path):
    """document and words of each core, without any reader of the project"""
    import struct
    doc = V.load(path + '.fnxp.json')
    with open(path + '.fnxp.bin', 'rb') as h:
        w = struct.unpack(f'<{os.path.getsize(path + ".fnxp.bin") // 8}Q', h.read())
    return doc, {(c['fpga'], c['core']): list(w[c['inizio']:c['inizio'] + c['lunghezza']]) for c in doc['core']}


# ---- UVM
def bench(c):
    """a bench for the ports of the circuit: the addresses come from the list of verilog.py, the rest from a shift register"""
    ports = re.findall(r'\b(input|output)( reg)? *(?:\[(\d+):0\])? *(\w+)', re.sub('//.*', '', c.text))
    ports = [(way, int(high or 0) + 1, name) for way, _r, high, name in ports if name != 'clk']
    ins, outs = [x for x in ports if x[0] == 'input'], [x for x in ports if x[0] == 'output']
    lines, at = [], 0
    for _way, w, n in ins:
        if re.fullmatch('a[0-9]', n):
            a = c.addresses(w)
            lines.append(f'case (s[{at} +: 16] % {len(a)}) ' + ' '.join(f'{i}: {n} <= {w}\'d{x};' for i, x in enumerate(a)) + ' endcase')
        else:
            lines.append(f'{n} <= s[{at} +: {w}];')
        at = (at + 17) % 100
    return ('module tb;\n  reg clk = 0; reg [255:0] s = 256\'h9E3779B97F4A7C15F39CC0605CEDC8341082276BF3A27251F86C6A11D0C18E95; integer k = 0;\n' +
            ''.join(f'  reg [{w - 1}:0] {n} = 0;\n' for _y, w, n in ins) + ''.join(f'  wire [{w - 1}:0] {n};\n' for _y, w, n in outs) +
            f'  {c.name} dut(.clk(clk), ' + ', '.join(f'.{n}({n})' for _y, _w, n in ports) + ');\n  always #5 clk = ~clk;\n  integer j;\n' +
            '  function [255:0] turn(input [255:0] x); begin turn = x; for (j = 0; j < 61; j = j + 1) turn = {turn[254:0], turn[255] ^ turn[253] ^ turn[250] ^ turn[245]}; end endfunction\n' +
            '  always @(posedge clk) begin s <= turn(s); k <= k + 1;\n    ' + '\n    '.join(lines) + '\n  end\n' +
            f'  always @(negedge clk) begin $display("%0d ' + '%h ' * len(outs) + '", k, ' + ', '.join(n for _y, _w, n in outs) + '); if (k == 400) $finish; end\nendmodule\n')


def uvm(tree, work, F, c):
    root, here = os.path.join(tree, 'lab', 'rtl-fpga'), os.path.join(work, c.name)
    G, out, errors = os.path.join(root, 'g1-g2'), os.path.join(here, f'uvm{F}'), []
    sys.path.insert(0, G)
    import prova_nomi as N
    import programma as PR
    import veloce
    with open(os.path.join(here, 'v0.fnx'), encoding='utf-8') as h, open(out + '.fnx', 'w', encoding='utf-8') as o:
        o.write(re.sub('^clock .*', 'clock clk', h.read(), count=1, flags=re.M))
    run = lambda *a: subprocess.run(a, capture_output=True, text=True, cwd=os.path.join(here, 'A'))
    r = run(sys.executable, '-I', os.path.join(G, 'genera.py'), '--top', c.name, '--verilog', c.path, '--fnx', out + '.fnx', '--F', str(F), '-o', out, '--senza-confronto', '--accetta-rapporto')
    if r.returncode:
        return {'errors': ['genera.py: ' + (r.stdout + r.stderr)[-600:]]}
    p = PR.modello_rif.Programma.da_file(os.path.join(out, f'chip-{c.name}'), PR.ISA.leggi_tabella(), images=True)
    fnxm = os.path.join(out, c.name + '.fnxm')
    with open(fnxm, encoding='utf-8') as h:
        text = h.read()
    # the names, on the trace of Verilator: at the two cycles in which it has the memories, the entries around the boundaries; and no memory can be written
    nn, m, tr = N.Nomi(N.libreria_nomi(out, False), text), veloce.Macchina(p), V.load(os.path.join(here, 'A.trace.json'))
    memories, seen = p.memories_with_images()[0], 0
    for n, (w, depth, _i) in c.full.items():
        kind = nn.descrivi(nn.trova(n))
        if kind[1:] != (n, w, -(-w // 16), depth):
            errors.append(f'{n}: described as {kind}')
        errors += [f'{n}: is not cut'] if n in c.cut and 'pezzi' not in memories[n] else []
        if any('#' in x for x in memories):
            errors.append(f'the names of the pieces are seen: {list(memories)}')
    for k, x in enumerate(tr['inputs']):
        m.scrivi_ingressi({n: v for n, v in x.items() if n in p.ingressi})
        m.vcycle()
        for n, v in tr['registers'][k].items():
            got = nn.leggi(m, nn.trova(n), len(p.registri[n]['padrone']))
            if got != v and len(errors) < 5:
                errors.append(f'names: cycle {k}: {n} {got}, Verilator {v}')
        for n, v in tr['memories'].get(str(k), {}).items():
            for e in edges(memories[n]):
                got, seen = nn.leggi(m, nn.trova(n), memories[n]['parole_per_voce'], e), seen + 1
                if got != v[e] and len(errors) < 5:
                    errors.append(f'names: after cycle {k}: {n}[{e}] {got}, Verilator {v[e]}')
    for n in c.full:
        errors += [] if nn.scrivi(m, nn.trova(n), 1, 1) else [f'{n}: written from outside']
    # the shell and the source, each one behind the same bench
    engine, lib = os.path.join(root, 'fase2', 'modello', 'motore.cpp'), os.path.join(out, 'libmotore.so')
    with open(engine, 'rb') as h:
        sha = hashlib.sha256(h.read()).hexdigest()
    with open(os.path.join(out, 'tb.sv'), 'w', encoding='utf-8') as h:
        h.write(bench(c))
    r = run('g++', '-std=c++17', '-O2', '-shared', '-fPIC', f'-DSORGENTE_SHA="{sha}"', engine, '-o', lib)
    trace = {}
    for name, sources in ('source', [c.path]), ('shell', [*(os.path.join(out, f'guscio_{c.name}.{x}') for x in ('sv', 'cpp')), os.path.join(G, 'guscio_comune.cpp'), os.path.join(G, 'nomi.cpp'),
                                                          '-CFLAGS', f'-I{G}', '-CFLAGS', '-std=c++17', '-LDFLAGS', f'-L{out}', '-LDFLAGS', '-lmotore', '-LDFLAGS', f'-Wl,-rpath,{out}']):
        r = run(os.path.join(N.STRUMENTI, 'inst', 'bin', 'verilator'), '-Wno-fatal', '-Wno-lint', '-Wno-style', '--binary', '--x-initial', '0', '--x-assign', '0', '--top-module', 'tb',
                '-Mdir', os.path.join(out, name), os.path.join(out, 'tb.sv'), *sources)
        if r.returncode:
            return {'errors': [*errors, f'{name}: {r.stderr[-800:]}']}
        trace[name] = [x.strip() for x in run(os.path.join(out, name, 'Vtb')).stdout.split('\n') if re.match('[0-9]+ [0-9a-f]+', x)]
    if len(trace['source']) < 400 or trace['source'] != trace['shell'] or len({x.split(' ', 1)[1] for x in trace['source']}) < 50:
        errors.append(f'shell: {len(trace["source"])} and {len(trace["shell"])} lines, first different {next((x for x in zip(*trace.values()) if x[0] != x[1]), None)}')
    # another image given to the shell from outside is refused
    with_image = [n for n, x in c.full.items() if x[2]]
    if with_image:
        q = p.load_image(with_image[0], os.path.join(here, 'B', with_image[0].split('.')[1] + '.hex'))
        with open(fnxm, 'w', encoding='utf-8') as h:
            h.write(PR.esporta.testo(q, images=True))
        r = run(os.path.join(out, 'shell', 'Vtb'))
        if 'non è il file .fnxm' not in r.stdout + r.stderr:
            errors.append('a .fnxm with another image was accepted')
        with open(fnxm, 'w', encoding='utf-8') as h:
            h.write(text)
    return {'cycles of the shell': len(trace['shell']), 'entries read by name': seen, 'derived': len(p.memories_with_images()[1].derived), 'errors': errors}


# ---- host
def library(tree):
    root = os.path.join(tree, 'lab', 'rtl-fpga')
    sys.path[:0] = [os.path.join(root, 'runtime-host', 'tests'), os.path.join(root, 'fase1', 'fnxir')]
    import fake
    import lib

    class Words:
        """a machine that holds words and does nothing else; at the load it gives every derived register a wrong value"""
        def __init__(self, doc):
            self.doc, self.at, self.calls = doc, {}, []
            self.backend = lib.Backend(x=None)
            for n in ('program', 'load', 'read', 'write', 'write_cycle', 'held_inputs', 'run'):
                setattr(self.backend, n, lib.FUNCTIONS[n](getattr(self, n, lambda *_a: 0)))

        def load(self, _x, _err):
            self.at = {(c['fpga'], c['core'] << 20 | r): v for c in self.doc['core'] for r, v in c['init']}
            for d in self.doc.get('derivati', []):
                for places in [self.doc['registri'][d['registro']]['padrone'], *self.doc['registri'][d['registro']]['copie']]:
                    self.at.update({(f, c << 20 | r): 1 for f, c, r in places})
            return 0

        def read(self, _x, f, a, d, n, _err):
            for i in range(n):
                d[i] = self.at.get((f, a + i), 0)
            return 0

        def write(self, _x, f, a, d, n, _err):
            self.at.update({(f, a + i): d[i] for i in range(n)})
            return 0
    return fake, lib, Words


MEMORY = 1 << 18                                                    # address of the host: core << 20 | 1 << 18 | word of the memory


def register(doc, at, n, copy=None):
    d = doc['registri'][n]
    return sum((at.get((f, c << 20 | r), 0) & 0xFFFF) << 16 * i for i, (f, c, r) in enumerate(d['padrone'] if copy is None else d['copie'][copy]))


def host(tree, work, F, c):
    fake, lib, Words = library(tree)
    import images
    here, errors, rnd = os.path.join(work, c.name), [], random.Random(c.name)
    doc, words = program(os.path.join(here, f'v4-{F}'))
    if 'loadable' not in doc:                                       # without images: phase 3 does not list the derived registers, so there are none to look at here
        doc.update(loadable=sorted(doc['memorie']), derivati=[])
    doc.update(isa=104 if 'immagini' in doc else 4, voli=1, uscite={})                          # the library never looks at the instructions; outputs and registers share no place in the v4
    name = os.path.join(here, f'host-{F}-{os.getpid()}')
    fake.write_files(name, doc, [w for x in doc['core'] for w in words[x['fpga'], x['core']]])
    machine = Words(doc)
    rt = lib.Rt(name, machine.backend)
    S, checked = lib.STATE, 0

    def look(what, want, doc):
        """`want`: the whole memories. By name, and word by word where the document says; then the derived registers with all their copies"""
        nonlocal checked
        for n, v in want.items():
            x = doc['memorie'][n]
            got = rt.read(S, n, 0, len(v))
            errors.extend(f'{what}: {n}[{e}] {a:x}, expected {b:x}' for e, (a, b) in enumerate(zip(got, v)) if a != b and len(errors) < 6)
            for e in {*edges(x), *(rnd.randrange(len(v)) for _ in range(500))}:
                for w in range(x['parole_per_voce']):
                    f, core, a = where(x, e, w)
                    checked += 1
                    if machine.at.get((f, core << 20 | MEMORY | a), 0) != v[e] >> 16 * w & 0xFFFF and len(errors) < 6:
                        errors.append(f'{what}: {n}[{e}], word {w}: it is not in its place')
        for d in doc['derivati']:                                    # worked out by hand: only those whose address is a register, or a constant
            kind, a = d['indirizzo'][0], d['indirizzo'][1]
            if kind == 'r' and a in doc['registri'] or kind == 'c':
                a = register(doc, machine.at, a) if kind == 'r' else a
                v = want[d['memoria']]
                right = v[a] if a < len(v) else 0
                for copy_ in (None, *range(len(doc['registri'][d['registro']]['copie']))):
                    checked += 1
                    if register(doc, machine.at, d['registro'], copy_) != right:
                        errors.append(f'{what}: derived {d["registro"]}, copy {copy_}: it is not {right:x}')

    start = lambda doc: {n: [int(z, 16) for z in dense(doc, n)] for n in doc['memorie']}

    def dense(doc, n):
        out = ['0'] * doc['memorie'][n]['profondita']
        for i, v in doc.get('immagini', {}).get(n, {}).get('words', []):
            out[i] = v
        return out
    rt.load()
    want = start(doc)
    given = [n for n, x in c.full.items() if x[2]]
    if given:
        for n in given:
            with open(os.path.join(here, 'A', n.split('.')[1] + '.hex'), encoding='utf-8') as h:
                if want[n] != [int(z, 16) for z in h.read().split()]:
                    errors.append(f'{n}: the image of the document is not the file')
    look('load', want, doc)
    photo, before = rt.snapshot(), copy.deepcopy(want)
    for n in doc['loadable']:                                       # deposits across the boundaries, and all in one go
        x, w = doc['memorie'][n], c.full[n][0]
        items = []
        for at in sorted({max(0, b - 3) for b in range(x.get('banco', 1 << 40), x['profondita'], x.get('banco', 1 << 40))} | {0, x['profondita'] - 7}):
            v = [rnd.getrandbits(w) for _ in range(7)]
            want[n][at:at + 7] = v
            items.append((n, at, v))
        rt.deposit(items)
    look('deposit', want, doc)
    for n in doc['loadable']:                                       # a deposit longer than a bank
        x, w = doc['memorie'][n], c.full[n][0]
        many, at = min(x['profondita'] - 5, 40000), 5
        v = [rnd.getrandbits(w) for _ in range(many)]
        want[n][at:at + many] = v
        rt.deposit([(n, at, v)])
        got = rt.read(S, n, 3, many)
        errors += [f'{n}: a read longer than a bank'] if got != want[n][3:3 + many] else []
        for wrong in (x['profondita'], [0]), (x['profondita'] - 1, [0, 0]), (0, [1 << w]):
            try:
                rt.deposit([(n, *wrong)])
                errors.append(f'{n}: a deposit out of measure was accepted')
            except (lib.LibError, OverflowError):
                pass
    look('long deposit', want, doc)
    rt.save(photo, name + '.snap')
    rt.restore(rt.snap_from(name + '.snap'))
    look('restore', before, doc)
    if given:                                                       # the second image, handed over as values
        for n in given:
            path = os.path.join(here, 'B', n.split('.')[1] + '.hex')
            with open(path, encoding='utf-8') as h:
                rt.image(n, [int(z, 16) for z in h.read().split()])
            doc = images.replace_in_document(doc, n, path, 'hex')
        rt.load()
        look('second image', start(doc), doc)
    lib.L.fnxrt_snap_free(photo)
    rt.close()
    for x in '.snap', '.fnxp.json', '.fnxp.bin':
        os.remove(name + x)
    return {'words looked at in their place': checked, 'derived': len(doc['derivati']), 'errors': errors}


# ---- documents with wrong pieces
def wrong_documents(doc, n):
    """(what, document): each one with something of the pieces of memory n that cannot be"""
    def change(fn):
        d = copy.deepcopy(doc)
        fn(d['memorie'][n], d)
        return d
    at = doc['memorie'][n]
    yield 'a piece missing', change(lambda x, _d: x['pezzi'].pop())
    yield 'a piece too many', change(lambda x, _d: x['pezzi'].append(dict(x['pezzi'][0])))
    yield 'no pieces', change(lambda x, _d: x.update(pezzi=[]))
    yield 'the pieces are not a list', change(lambda x, _d: x.update(pezzi={'0': 1}))
    yield 'two pieces in the same place', change(lambda x, _d: x['pezzi'][1].update(x['pezzi'][0]))
    yield 'a bank that is not a power of 2', change(lambda x, _d: x.update(banco=x['banco'] - 1))
    yield 'a bank of 0', change(lambda x, _d: x.update(banco=0))
    yield 'a bank twice as large', change(lambda x, _d: x.update(banco=2 * x['banco']))
    yield 'a bank half as large', change(lambda x, _d: x.update(banco=x['banco'] // 2))
    yield 'no bank', change(lambda x, _d: x.pop('banco'))
    yield 'a piece past the end of its core', change(lambda x, d: x['pezzi'][0].update(base=d['W'] - 1))
    yield 'a piece with a negative base', change(lambda x, _d: x['pezzi'][0].update(base=-1))
    yield 'a piece in a core that is not there', change(lambda x, d: x['pezzi'][0].update(core=d['NX'] * d['NY']))
    yield 'a piece on an FPGA that is not there', change(lambda x, d: x['pezzi'][0].update(fpga=d['F']))
    yield 'a piece without a core', change(lambda x, _d: x['pezzi'][0].pop('core'))
    yield 'a place of its own as well', change(lambda x, _d: x.update(fpga=0, core=0, base=0))
    yield 'one word less per entry', change(lambda x, _d: x.update(parole_per_voce=at['parole_per_voce'] - 1 or 9))
    yield 'one entry more than the banks hold', change(lambda x, _d: x.update(profondita=len(x['pezzi']) // x['parole_per_voce'] * x['banco'] + 1))


def documents(tree, work, reader):
    root, errors, count = os.path.join(tree, 'lab', 'rtl-fpga'), [], 0
    said = []
    if reader == 'host':
        fake, lib, Words = library(tree)
    elif reader == 'v4':
        sys.path.insert(0, os.path.join(root, 'lane-compiler'))
        import paths
        import compile_lane as L
        import fnx
    else:
        sys.path.insert(0, os.path.join(root, 'compilatore-v4') if reader == 'phase3' else os.path.join(root, 'fase2', 'motore'))
        if reader == 'phase3':
            import percorsi  # noqa: F401
        import modello_rif as M
    path = os.path.join(work, 'opening', 'v4-2' if reader in ('host', 'phase3') else 'p2-1')
    doc, words = program(path)
    if reader == 'v4':
        with open(os.path.join(work, 'opening', 'v0.fnx'), encoding='utf-8') as h:
            q = L.compile_chip(fnx.leggi_testo(h.read(), images=True), 6, 6, 1, (1,), lane=False, keep_dead_state=True).machine
        doc, words = q.origine
    n = 'opening.mem'
    if reader == 'host':
        doc.update(isa=104, voli=1, uscite={})
        doc['immagini'] = {n: dict(doc['immagini'][n], words=[])}

    def open_(d):
        if reader == 'host':
            name = os.path.join(work, f'wrong-{os.getpid()}')
            fake.write_files(name, d, [w for x in d['core'] for w in words[x['fpga'], x['core']]])
            try:
                lib.Rt(name, Words(d).backend).close()
            finally:
                os.remove(name + '.fnxp.json')
                os.remove(name + '.fnxp.bin')
        elif reader == 'v4':
            paths.MODEL4.Programma(d, words, images=True)
        else:
            M.Programma(d, words, images=True)
    open_(copy.deepcopy(doc))                                       # the right one is accepted
    for what, d in wrong_documents(doc, n):
        count += 1
        try:
            open_(d)
            errors.append(f'{reader}: {what}: accepted')
        except Exception as e:                                      # noqa: BLE001: what counts is that it stops by itself, and not in the middle of something else
            said.append(f'{what}: {type(e).__name__}: {str(e)[:110]}')
            if isinstance(e, (IndexError, TypeError, AttributeError, UnboundLocalError)):
                errors.append(f'{reader}: {what}: {type(e).__name__}: {str(e)[:150]}')
    if reader == 'host' and lib.live.value:
        errors.append(f'{lib.live.value} pieces of memory not given back')
    return {'reader': reader, 'documents': count, 'errors': errors, 'said': said}


# ---- the model of the v4
def v4(tree, work, c):
    sys.path.insert(0, os.path.join(tree, 'lab', 'rtl-fpga', 'lane-compiler'))
    import compile_lane as L
    import fnx
    import interprete
    import modello_v5 as V5
    import paths
    here, errors, rnd, steps = os.path.join(work, c.name), [], random.Random(c.name), 0
    with open(os.path.join(here, 'v0.fnx'), encoding='utf-8') as h:
        f = fnx.leggi_testo(h.read(), images=True)
    inputs = V.load(os.path.join(here, 'A.trace.json'))['inputs']
    for lane in (True, False):
        p = L.compile_chip(f, 6, 6, 1, (1,), lane=lane, keep_dead_state=True)
        q, model = p.machine, V5 if p.doc['isa'] in (5, 105) else paths.MODEL4
        m, i = model.Macchina(q), interprete.Interprete(f, 'tabella')
        g = f.take_images()[0]
        ids = {d['nome']: k for k, d in g.mems.items()}

        def together(y, what):
            nonlocal steps
            m.corsa(1, ingressi=lambda _k: {n: v for n, v in y.items() if n in q.ingressi})             # noqa: B023
            i.imposta({n: v for n, v in y.items() if n in {n for _i, n, _w in g.ingressi}})             # noqa: B023
            want = i.valuta()                                                                          # noqa: B023
            i.fronte()                                                                                 # noqa: B023
            got = {n: m.leggi_uscita(n) for n in q.uscite}                                             # noqa: B023
            errors.extend([] if got == want else [f'{what}: outputs {got}, expected {want}'])
            same(what)
            steps += 1

        def same(what):
            for n, k in ids.items():                                                                   # noqa: B023
                got = m.leggi_memoria(n)                                                               # noqa: B023
                errors.extend(f'{what}: {n}[{e}] {a:x}, expected {b:x}' for e, (a, b) in enumerate(zip(got, i.M[k])) if a != b and len(errors) < 6)      # noqa: B023
        can = [n for n in c.full if n in q.memories_with_images()[1].loadable] if q.con_immagini else []
        for y in inputs[:2]:
            together(y, 'before')
        photo, still = m.fotografia(), ({k: list(v) for k, v in i.M.items()}, dict(i.R) if isinstance(i.R, dict) else list(i.R))
        new = {(n, e): rnd.getrandbits(c.full[n][0]) for n in can for e in edges(q.memories_with_images()[0][n])}
        if can:
            m.deposita({}, new)
            for (n, e), v in new.items():
                i.M[ids[n]][e] = v
                x = q.memories_with_images()[0][n]
                for w in range(x['parole_per_voce']):
                    fp, core, a = where(x, e, w)
                    if m.fpga[fp].M[core][a] != v >> 16 * w & 0xFFFF:
                        errors.append(f'{n}[{e}], word {w}: it is not in its place')
            same('deposit')
        for y in inputs[2:5]:
            together(y, 'after the deposit')
        m.ripristina(photo)
        i.M.update(still[0]) if isinstance(i.M, dict) else i.M.__setitem__(slice(None), still[0])
        i.R.update(still[1]) if isinstance(i.R, dict) else i.R.__setitem__(slice(None), still[1])
        same('restore')
        for y in inputs[2:4]:
            together(y, 'after the restore')
    return {'cycles': steps, 'deposits': len(new), 'errors': errors}


# ---- who does not know the pieces
def readers(tree, work, base, group):
    """`group`: a process for each family of modules with the same names"""
    errors, said = [], []

    def stops(what, fn):
        try:
            r = fn()
        except Exception as e:                                      # noqa: BLE001
            said.append(f'{what}: {type(e).__name__}: {str(e)[:140]}')
        else:
            if r is not False:
                errors.append(f'{what}: did not stop')
            else:
                said.append(what + ': refused')
    root = lambda t: os.path.join(t, 'lab', 'rtl-fpga')
    images = os.path.join(work, 'opening')
    plain = os.path.join(work, 'no_image')
    if group == 'phase2':
        sys.path[:0] = [os.path.join(root(base), 'fase2', x) for x in ('modello', 'motore', 'compilatore')]
        import modello_rif as M
        import veloce
        stops('phase 2 of yesterday, image', lambda: M.Programma.da_file(os.path.join(images, 'p2-1'), images=True))
        stops('phase 2 of yesterday', lambda: M.Programma.da_file(os.path.join(plain, 'p2-1')))
        so = veloce.libreria()
        for n in 'shell', 'shell_plain':
            with open(os.path.join(work, n, 'uvm1', n + '.fnxm'), encoding='utf-8') as h:
                text = h.read().encode()
            stops(f'motore.cpp of yesterday, phase 2, {n}', lambda: bool(so.fnxm_carica(text)))         # noqa: B023
    elif group == 'phase3':
        sys.path.insert(0, os.path.join(root(base), 'compilatore-v4'))
        import percorsi  # noqa: F401
        import modello_rif as M
        import veloce
        stops('phase 3 of yesterday, image', lambda: M.Programma.da_file(os.path.join(images, 'v4-1'), images=True))
        stops('phase 3 of yesterday', lambda: M.Programma.da_file(os.path.join(plain, 'v4-1')))
        r = subprocess.run([sys.executable, '-I', '-c', 'import sys; sys.path.insert(0, sys.argv[1]); import percorsi, esporta, modello_rif as M; '
                            '[print(esporta.testo(M.Programma.da_file(x, images=True), images=True), end="\\0") for x in sys.argv[2:]]', os.path.join(root(tree), 'compilatore-v4'),
                            os.path.join(images, 'v4-1'), os.path.join(plain, 'v4-1')], capture_output=True, check=True)
        so = veloce.libreria()
        for n, text in zip(('image', 'no image'), r.stdout.split(b'\0')):
            stops(f'motore.cpp of yesterday, phase 3, {n}', lambda: bool(so.fnxm_carica(text)))         # noqa: B023
    elif group == 'names':
        sys.path.insert(0, os.path.join(root(base), 'g1-g2'))
        import prova_nomi as N
        folder = os.path.join(work, 'names-of-yesterday')
        os.makedirs(folder, exist_ok=True)
        nn = N.libreria_nomi(folder, False)
        for n in 'shell', 'shell_plain':
            with open(os.path.join(work, n, 'uvm1', n + '.fnxm'), encoding='utf-8') as h:
                text = h.read().encode()
            stops(f'nomi.cpp of yesterday, {n}', lambda: bool(nn.fnxn_carica(text)))                    # noqa: B023
    elif group == 'host':
        fake, lib, Words = library(base)
        for n, folder in ('image', images), ('no image', plain):
            doc, words = program(os.path.join(folder, 'v4-1'))
            doc.update(isa=104 if n == 'image' else 4, voli=1, uscite={})
            name = os.path.join(work, f'old-{os.getpid()}')
            fake.write_files(name, doc, [w for x in doc['core'] for w in words[x['fpga'], x['core']]])
            stops(f'runtime-host of yesterday, {n}', lambda: lib.Rt(name, Words(doc).backend))          # noqa: B023
            os.remove(name + '.fnxp.json')
            os.remove(name + '.fnxp.bin')
    elif group == 'make':                                            # programs for the group `lane`, made by the compiler of today
        sys.path.insert(0, os.path.join(root(tree), 'lane-compiler'))
        import pickle
        import compile_lane as L
        import fnx
        for n in 'opening', 'no_image':
            with open(os.path.join(work, n, 'v0.fnx'), encoding='utf-8') as h:
                f = fnx.leggi_testo(h.read(), images=True)
            for lane in (True, False):
                p = L.compile_chip(f, 6, 6, 1, (1,), lane=lane, keep_dead_state=True)
                q = p.machine
                with open(os.path.join(work, n, f'lane-{int(lane)}.pickle'), 'wb') as h:
                    pickle.dump((*(q.origine or (p.doc, p.words)), getattr(q, 'dati', b'')), h)
    elif group in ('lane-old', 'lane-new'):
        import pickle
        sys.path[:0] = [os.path.join(root(base if group == 'lane-old' else tree), x) for x in ('lane-compiler', 'core-v4/chip')]
        import fast_run
        import modello_v5 as V5
        import paths
        import chip4
        for n in 'opening', 'no_image':
            kw = {'images': True} if n == 'opening' else {}
            for lane in (True, False):
                with open(os.path.join(work, n, f'lane-{int(lane)}.pickle'), 'rb') as h:                 # made by the group `make`, a line above
                    doc, words, data = pickle.load(h)
                make = (lambda: V5.Programma(doc, words, data, **kw)) if lane else (lambda: paths.MODEL4.Programma(doc, words, **kw))     # noqa: B023
                what = f'{n}, isa {doc["isa"]}'
                if group == 'lane-old':
                    stops(f'model of the {"v5" if lane else "v4"} of yesterday, {what}', make)
                    continue
                p = make()
                stops(f'fast_run of today, {what}', lambda: fast_run.Machine(p, '-O0'))                  # noqa: B023
                if not lane:
                    stops(f'carica4 of today, {what}', lambda: scritture(paths.LOADER4, doc, words))     # noqa: B023
            doc, words = program(os.path.join(work, n, 'v4-1'))
            stops(f'chip4.converti of today, {n}', lambda: chip4.converti(doc, words))                   # noqa: B023
            bare = {k: v for k, v in dict(doc, isa=2).items() if k not in ('immagini', 'loadable', 'derivati')}
            stops(f'chip4.converti of today, {n}, without the image', lambda: chip4.converti(bare, words))      # noqa: B023
    elif group == 'phase3-rtl':
        sys.path.insert(0, os.path.join(root(tree), 'fase3', 'banco'))
        import rtl
        import modello_rif as M
        stops('RTL core of phase 3, image', lambda: rtl.Macchina(M.Programma.da_file(os.path.join(images, 'v4-1'), images=True)))
        p = M.Programma.da_file(os.path.join(plain, 'v4-1'))        # without an image it runs: it goes through the C++ model, which knows the pieces
        m = rtl.Macchina(p)

        def run(y, _look):
            m.scrivi_ingressi({n: v for n, v in y.items() if n in p.ingressi})
            s = m.vcycle()
            return s['uscite'], s['registri'], s['memorie']
        errors += V.compare(dict(V.load(os.path.join(plain, 'A.trace.json')), memories={}), run, 'RTL core of phase 3', 40)
    return {'group': group, 'stopped': len(said), 'errors': errors, 'said': said}


def scritture(loader, doc, words):
    x = loader.Caricatore(doc, words)
    return x.blocco(), [x.scritture(f) for f in range(doc['F'])]


GROUPS = 'phase2', 'phase3', 'names', 'host', 'lane-old', 'lane-new', 'phase3-rtl'


def step(tree, work, *a, env=None):
    r = subprocess.run([sys.executable, '-I', os.path.abspath(__file__), tree, work, *a], capture_output=True, text=True, env={**os.environ, **(env or {})})
    try:
        return json.loads(r.stdout.strip().split('\n')[-1])
    except ValueError:
        return {'errors': ['died: ' + (r.stderr.strip() or f'no message, code {r.returncode}').splitlines()[-1][:400]]}


def main():
    args, jobs = sys.argv[1:], 3
    if '--jobs' in args:
        jobs = int(args.pop(args.index('--jobs') + 1))
        args.remove('--jobs')
    tree, work, what, *more = args
    tree, work = os.path.abspath(tree), os.path.abspath(work)
    if what != 'all':
        r = {'uvm': lambda: uvm(tree, work, int(more[0]), V.Circuit(more[1])), 'host': lambda: host(tree, work, int(more[0]), V.Circuit(more[1])),
             'documents': lambda: documents(tree, work, more[0]), 'v4': lambda: v4(tree, work, V.Circuit(more[0])),
             'readers': lambda: readers(tree, work, os.path.abspath(more[0]), more[1])}[what]()
        print(json.dumps(r))
        return bool(r['errors'])
    names, bad, total = sorted(x[:-3] for x in os.listdir(V.CIRCUITS) if x.endswith('.sv')), 0, 0
    asan = {'FNXRT_LIB': os.path.join(tree, 'lab', 'rtl-fpga', 'runtime-host', 'build', 'tests-asan.so'), 'ASAN_OPTIONS': 'detect_leaks=0',
            'LD_PRELOAD': subprocess.run(['gcc', '-print-file-name=libasan.so'], capture_output=True, text=True, check=True).stdout.strip()}
    todo = [(('uvm', F, n), None) for n in ('shell', 'shell_plain') for F in '12'] + [(('host', F, n), None) for n in names for F in '12']
    todo += [(('host', '2', 'opening'), asan), (('documents', 'host'), asan)] + [(('documents', x), None) for x in ('host', 'phase2', 'phase3', 'v4')] + [(('v4', n), None) for n in names]
    with concurrent.futures.ThreadPoolExecutor(jobs) as pool:
        made = pool.submit(step, tree, work, 'readers', more[0], 'make')
        jobs_ = [(a, bool(env), pool.submit(step, tree, work, *a, env=env)) for a, env in todo]
        for turn in range(2):
            for a, sanitized, x in jobs_:
                r = x.result()
                bad, total = bad + bool(r['errors']), total + 1
                print('BAD' if r['errors'] else 'OK ', *a, 'sanitizers' if sanitized else '', json.dumps(r), flush=True)
            if not turn:                                            # the readers want the .fnxm files of the shells
                errors = made.result()['errors']
                bad += bool(errors)
                print('BAD' if errors else 'OK ', 'programs for the readers', errors)
                jobs_ = [(('readers', g), False, pool.submit(step, tree, work, 'readers', more[0], g)) for g in GROUPS]
    print(f'{total} steps, {bad} wrong')
    return bool(bad)


if __name__ == '__main__':
    sys.exit(main())
