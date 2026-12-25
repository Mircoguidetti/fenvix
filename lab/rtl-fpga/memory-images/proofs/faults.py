"""Proof E: one line of the chain is broken at a time, and the proofs must notice, for the right reason.

    python3 -I faults.py TREE BASE WORK PICO [--jobs 3] [--part 1/1] [NAME ...]

WORK, PICO: the folders left by prove_circuits.py (and uvm.py, lane.py) and by pico_reference.py on the good TREE; they are only read. For every fault: a copy of
TREE with the line changed, the proofs that have to fail, and the text that must be in what they say. A fault that nobody sees, or that is seen for another
reason, is an error. Exits with 1 if there is one.
--graft N: TREE has only the changes 1..N, and 7 (build_tree.py --at GRAFTED --front --only 7): the faults in the files of those, with the proofs that work there."""
import argparse
import concurrent.futures
import os
import re
import shutil
import subprocess
import sys
import tempfile
import time

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..'))
import build_tree  # noqa: E402

IMAGES, DERIVED = 'fase1/fnxir/images.py', 'fase1/fnxir/derived.py'
PROGRAM, EARLY, MORTI, FRONT = 'fase2/compilatore/program_images.py', 'fase2/compilatore/anticipa.py', 'compilatore-v4/compila4.py', 'compilatore-v4/fronte.py'
MODEL3, MODEL2, V4, V5 = 'fase3/modello/modello_rif.py', 'fase2/motore/modello_rif.py', 'isa-v4/modello_v4.py', 'corsia-v4/modello_v5.py'
PHASE2, PHASE3 = 'fase2/compilatore/compila_fpga.py', 'fase3/programmi/compila_v2.py'
LANE, NETLIST, EXECUTE = 'lane-compiler/compile_lane.py', 'traduttore-radice/front/netlist.py', 'traduttore-radice/front/execute.py'
# the independent check at the end of the compiler sees these faults first: it is put out to see that the values are seen too
NO_CHECK = PROGRAM, "    alive = {n: x for n, x in images.items() if n in doc['memorie']}\n", '    return\n    alive = {}\n'
ZERO_START = EARLY, '    if images:\n        valori', '    if False:\n        valori'
LOST = PROGRAM, "    if not images:\n        return doc\n", '    return doc\n'
ATTACH = 'program_images.attach(doc, fr.images, fr.derivati)'
ATTACH_ON_DISK = '            doc = program_images.attach(doc, images, derivati)\n'
WITHOUT = "    doc = dict({k: x for k, x in doc.items() if k not in ('immagini', 'derivati', 'loadable')}, isa=doc['isa'] % 100)\n"
ALL_LOADABLE = "    doc = dict(doc, loadable=list(doc['immagini'])) if 'loadable' in doc else doc\n"
TAKE, FIRST = '    {0}, images = {0}.take_images()', '; images = dict(list(images.items())[:1])'
STALE = IMAGES, '    for n, v in new.items():\n', '    for n, v in ():\n'

# name: (changes, [(proof, text that it must say)])
FAULTS = {
    # early reads
    'early register from 0': ([ZERO_START], [('circuits rom_reg chain', 'at cycle 0 it is not the word that the memory has there')]),
    'early register from 0, no check': ([ZERO_START, NO_CHECK], [('values 2', r'source 2 0 51 34 17\nsource 2 0 51 34 17\nsecond 2 1 2 3 4'), ('values 1', 'source 1 68 51 34 17'),
                                                                 ('circuits rom_reg chain constant_address', '3 circuits, 3 wrong'), ("pico 2", r"\[0, .word., 0, 147\]")]),
    'contents lost in the compiler': ([LOST], [('circuits rom_reg', 'a program with images|images lost')]),
    'contents lost in the compiler, no check': ([LOST, NO_CHECK], [('values 2', 'source 2 68 0 0 0|source 2 0 0 0 0')]),
    'early register with the word of the image before': ([STALE], [('values 2', 'second 2 68 2 3 4'), ('circuits rom_reg constant_address chain', '3 circuits, 3 wrong'), ('pico 2', 'B: ')]),
    'a copy of the early register stays behind': ([(IMAGES, "for places in [doc['registri'][n]['padrone'], *doc['registri'][n].get('copie', [])]:", "for places in [doc['registri'][n]['padrone']]:")],
                                                  [('circuits chain rom_reg shell', '3 circuits, 3 wrong')]),
    'an early read in a chain takes the register of before': ([(DERIVED, "out[n] = known[n] = word(", "known.setdefault(n, 0)\n        out[n] = word(")],
                                                              [('circuits chain', 'at cycle 0 it is not the word')]),
    'an address in two words is read half': ([(IMAGES, "for j, (f, c, r) in enumerate(doc['registri'][n]['padrone']))", "for j, (f, c, r) in enumerate(doc['registri'][n]['padrone'][:1]))")],
                                             [('circuits wide_early', r"B, python: \[\(0, 'wide_early.q'")]),
    'an operation of an address with its two sides swapped': ([(DERIVED, '            got = [get(a) for a in args]\n', '            got = [get(a) for a in (args if op == "mux" else args[::-1])]\n')],
                                                              [('circuits wide_early', 'at cycle 0 it is not the word that the memory has there')]),
    'first address out of the memory': ([(DERIVED, "word(d['memoria'], get(d['indirizzo'])[0])", "word(d['memoria'], get(d['indirizzo'])[0] % 4)")], [('circuits outside', 'at cycle 0 it is not the word that the memory has there')]),
    'one early read is not in `derivati`': ([(DERIVED, '    return out\n\n\ndef check', '    return out[1:]\n\n\ndef check')], [('circuits chain', "KeyError: 'anticipa|not one for each early read")]),
    # what may change and what may not
    'a value worked out by the translator is forgotten': ([(NETLIST, '        if v in self.looked: return', '        if False: return')],
                                                          [('circuits same_initial', "B version 2: .*'first', 17, 161"), ('circuits later_initial', "B version 2: .*'first', 51, 83"), ('circuits latch_first', "'latch_first.mem': 'loadable'}, expected {'latch_first.mem': 'fixed'")]),
    'a `fixed` circuit takes another image': ([(IMAGES, '        if not self.loadable:\n', '        if False:\n')], [('circuits same_initial', 'and a new image was accepted'), ('stops', 'circuit: fixed memory: did not stop')]),
    'a `fixed` program takes another image': ([(IMAGES, '    if name not in p.loadable or name not in p.images:\n', '    if name not in p.images:\n'), (IMAGES, '        if not self.loadable:\n', '        if False:\n')],
                                              [('circuits later_initial', 'fixed, and a new image was accepted'), ('stops', 'fixed memory: did not stop')]),
    'a file mixed with other values counts as one file': ([(NETLIST, 'if files and v not in self.whole or', 'if files and False or')], [('circuits loop_first', r"B version 2: .*'loop_first.mem\[3\]', 0, 238")]),
    'a memory changes, and what the same file fills besides does not': ([(NETLIST, 'worked out from them" if tied else None', 'worked out from them" if False else None')], [('circuits same_file same_file_start same_file_twice', '3 circuits, 3 wrong')]),
    'a file with two names counts as two files': ([(EXECUTE, 'if os.path.samefile(x.path, path)', 'if False')], [('circuits same_file_link linked', '2 circuits, 2 wrong')]),
    'the working files of the compiler can be filled again': ([(FRONT, 'fisse = {n: x.fixed() for', 'fisse = {n: x for')], [('stops', 'image on chip.fnx: did not stop')]),
    'the new image is put over the old one': ([(IMAGES, '        return Image(words, True, form,', '        return Image({**self.words, **words}, True, form,')], [('circuits written read_only two', r"'written.mem\[4\]', 51, 0(.|\n)*3 circuits, 3 wrong")]),
    'a memory asked for is treated as the others': ([(NETLIST, 'self.imaged = {x.var for x in self.files} | self.asked', 'self.imaged = {x.var for x in self.files}')], [('circuits outside_rom', "images {}, expected {'outside_rom.mem': 'loadable'}")]),
    # a compiler carried to other files by hand
    'only the first image gets to the program': ([(MORTI, ATTACH, 'program_images.attach(doc, dict(list(fr.images.items())[:1]), fr.derivati)')], [('circuits two', 'images lost')]),
    'only the first image gets to the program, no check': ([(MORTI, ATTACH, 'program_images.attach(doc, dict(list(fr.images.items())[:1]), fr.derivati)'), NO_CHECK], [('circuits two', '1 circuits, 1 wrong')]),
    'the word of an early register is cut to 8 bits': ([(EARLY, "['init'] = valori[nomi[i]]", "['init'] = valori[nomi[i]] & 0xFF")], [('circuits second_partition', 'at cycle 0 it is not the word that the memory has there')]),
    'the compiler stops with words wider than 16 bits': ([(MORTI, '    if q.images:\n', "    if q.images and any(d['w'] > 16 for d in x['memorie'].values()):\n        raise ErroreCompila4('too wide')\n    if q.images:\n")], [('circuits wide', 'too wide')]),
    # the two compilers of before, that the change 2 opens too
    'compila_fpga.py with 1 FPGA loses the contents': ([(PHASE2, '        program_images.check(doc, f, images, {})\n', '    ' + WITHOUT)], [('values 1', 'phase2 source 1 0 0 0 0'), ('circuits two', 'compila_fpga.py, 1 FPGA, A, python')]),
    'compila_fpga.py with 2 FPGAs loses the contents': ([(PHASE2, '    program_images.check(doc, f, images, letture)\n', WITHOUT)], [('values 2', 'phase2 source 2 (68|0) 0 0 0'), ('circuits two', 'compila_fpga.py, 2 FPGAs, A, python')]),
    'compila_v2.py loses the contents': ([(PHASE3, '    compila_fpga.program_images.check(doc, fnx, images, {})\n', WITHOUT)], [('values 1', 'phase3 source 1 0 0 0 0'), ('circuits two', 'compila_v2.py, A, python')]),
    'compila_fpga.py takes only the first image': ([(PHASE2, TAKE.format('f'), TAKE.format('f') + FIRST)], [('circuits two', r'compila_fpga.py, 1 FPGA, A, python(.|\n)*compila_fpga.py, 2 FPGAs, A, python')]),
    'compila_v2.py takes only the first image': ([(PHASE3, TAKE.format('fnx'), TAKE.format('fnx') + FIRST)], [('circuits two', 'compila_v2.py, A, python')]),
    'compila_fpga.py moves no read ahead': ([(PHASE2, '    g, letture = ANT.anticipa(f, images=images)\n', '    g, letture = f, {}\n')], [('circuits rom_reg', 'compila_fpga.py, 2 FPGAs: less than 1 early reads')]),
    'the program of compila_fpga.py says that a fixed memory can change': ([(PHASE2, '        program_images.check(doc, f, images, {})\n', '    ' + ALL_LOADABLE), (PHASE2, '    program_images.check(doc, f, images, letture)\n', ALL_LOADABLE)],
                                                                           [('circuits later_initial', r'compila_fpga.py, 1 FPGA: .* fixed, and a new image was accepted(.|\n)*compila_fpga.py, 2 FPGAs: .* fixed, and a new image')]),
    'the program of compila_v2.py says that a fixed memory can change': ([(PHASE3, '    compila_fpga.program_images.check(doc, fnx, images, {})\n', ALL_LOADABLE)], [('circuits later_initial', 'compila_v2.py: .* fixed, and a new image was accepted')]),
    'the program of compila_v2.py has lost a name': ([(PHASE3, '    compila_fpga.program_images.check(doc, fnx, images, {})\n', "    doc = dict(doc, registri=dict(list(doc['registri'].items())[1:]))\n")], [('circuits two', 'compila_v2.py, A, coverage')]),
    # who does not know
    'the reader of version 0 lets images through': ([('fase1/fnxir/fnx.py', '    if con_immagini and not images:\n', '    if False:\n')], [('stops', 'fnx.leggi_testo 100: did not stop')]),
    'the reader of version 2 lets images through': ([('n5-clock/fnxir2/fnx2.py', '    if con_immagini and not images:\n', '    if False:\n')], [('stops', 'fnx2.leggi_testo 102: did not stop')]),
    'f.mems says nothing': ([('fase1/fnxir/fnx.py', '    def mems(self):\n', '    def mems(self):\n        return self._mems\n\n    def _unused(self):\n')], [('stops', 'Fnx with images to')]),
    'phase 3 opens a program with images for anybody': ([(MODEL3, "        if doc['isa'] > 100 and not images:\n", '        if False:\n')], [('stops', 'phase 3 da_file 102: did not stop')]),
    'phase 2 opens a program with images for anybody': ([(MODEL2, "        if doc['isa'] > 100 and not images:\n", '        if False:\n')], [('stops', 'phase 2 da_file .*: did not stop')]),
    'p.memorie of phase 3 says nothing': ([(MODEL3, '        if self.immagini.images:\n            raise', '        if False:\n            raise')], [('stops', 'phase 3 p.memorie: did not stop')]),
    'the v4 model opens a program with images for anybody': ([(V4, 'esige(isa != self.VERSIONE + 100 or images,', 'esige(True,')], [('stops', 'modello_v4 104: did not stop')]),
    'p.memorie of the v4 says nothing': ([(V4, "        esige(not self.con_immagini, 'memorie con", "        esige(True, 'memorie con")], [('stops', 'fast_run: did not stop')]),
    'the loader of the C++ v4 model says nothing': ([('core-v4/modello/carica4.py', "chiede(not p.con_immagini, 'memorie", "chiede(True, 'memorie", 2)], [('stops', 'carica4.blocco: did not stop')]),
    'the C++ model of phase 3 takes 102 from anybody': ([('fase3/modello/motore.cpp', '&& !images) throw', '&& false) throw')], [('stops', 'phase 3 fnxm_carica 102')]),
    'the C++ model of phase 2 takes 101 from anybody': ([('fase2/modello/motore.cpp', '&& !images) throw', '&& false) throw')], [('stops', 'phase 2 fnxm_carica 101')]),
    # loaders in front of a program that says nothing
    'phase 3 loads an image without asking the program': ([(MODEL3, "        if not self.immagini.images:\n            raise ErroreModello(f'immagine non", "        if not self.immagini.images:\n            return self\n            raise ErroreModello(f'immagine non")],
                                                           [('stops', 'phase 3: image on a program of BASE: did not stop')]),
    'the deposit of the v4 does not ask the program': ([(V4, '            esige(n in immagini.loadable,', '            esige(True,')], [('stops', 'v4 deposita, program as today: did not stop')]),
    'the v4 takes back a made-up state': ([(V4, "            esige(foto.get('impronta') == self._impronta(foto),", '            esige(True,')], [('stops', 'ripristina with another memory: did not stop')]),
    'the v4 takes back a state with a register missing': ([(V4, '        esige(not mancano,', '        esige(True,')], [('stops', "register missing: ")]),
    'fast_run takes a state with a register missing': ([('lane-compiler/fast_run.py', '        if missing:\n', '        if False:\n')], [('stops', 'fast_run.load with a register missing')]),
    # contents lost on the way
    'version 2 to 0 loses the contents': ([('n5-clock/fnxir2/abbassa.py', 'g = g.with_images(contenuti)', 'g = g.with_images({})')], [('circuits rom_reg', r"A version 0: .*'q', 0, 68")]),
    'the interpreter of version 0 starts from 0': ([('fase1/fnxir/interprete.py', 'if d["nome"] in contenuti else', 'if False else')], [('circuits rom_reg', 'version 0')]),
    'the interpreter of version 2 starts from 0': ([('n5-clock/fnxir2/interprete2.py', 'if d["nome"] in contenuti else', 'if False else')], [('circuits rom_reg', 'version 2')]),
    'the pass that takes away useless state loses the contents': ([(MORTI, 'return f.with_images({n: x for n, x in images.items() if n not in set(tolti)}), tolti', 'return f, tolti')], [('circuits rom_reg', 'useless state taken away')]),
    'the Python model of phase 3 starts from 0': ([(MODEL3, '            for i, v in x.words.items():\n', '            for i, v in ():\n')], [('circuits rom_reg', 'python')]),
    'the C++ model of phase 3 starts from 0': ([('fase3/modello/motore.cpp', 'M[x.first] = x.second;', '(void)x;')], [('circuits rom_reg', r'C\+\+')]),
    'the C++ model of phase 2 starts from 0': ([('fase2/modello/motore.cpp', 'M[x.first] = x.second;', '(void)x;')], [('uvm 1', 'names: ')]),
    'the file of the C++ model has a word less': ([('fase3/modello/esporta.py', '{len(x.words)}', '{len(x.words) - 1}'), ('fase3/modello/esporta.py', 'for i, v in x.words.items()]', 'for i, v in list(x.words.items())[1:]]')], [('circuits rom_reg', r'C\+\+')]),
    'the C++ model puts the second half of a wide word in the first': ([('fase3/modello/motore.cpp', 'm.contenuto.push_back({m.dove(p.W, e, k)', 'm.contenuto.push_back({m.dove(p.W, e, 0)')], [('circuits wide', r'C\+\+')]),
    'the document has a word less': ([(IMAGES, "[[i, f'{v:x}'] for i, v in image.words.items()]", "[[i, f'{v:x}'] for i, v in list(image.words.items())[1:]]")], [('circuits rom_reg', 'the contents are not those of the circuit')]),
    'the v4 model starts from 0': ([(V4, '            for i, v in x.words.items():\n', '            for i, v in ():\n')], [('lane rom_reg', 'A: ')]),
    'the compiler of the lane forgets the contents': ([(LANE, '    whole_memories(p, f, images, removed)\n', '    whole_memories(p, f, {}, removed)\n')], [('lane rom_reg', 'isa')]),
    'UVM: the compiled program has no contents': ([('g1-g2/programma.py', '        doc = compila_fpga.program_images.attach(doc, images, [])\n        compila_fpga.program_images.check(doc, g, images, {})\n', '')], [('uvm 1', 'IMAGES|names|images|isa')]),
    'UVM: a register is written although an early read hangs from it': ([('g1-g2/nomi.cpp', '    if (n->anticipate) {', '    if (false) {')], [('uvm 2', 'a register written from outside: refused False')]),
    # the call in the source
    'the range of the call is not in the image': ([(EXECUTE, 'self.files.append(File(var, form, lsb, start, end,', 'self.files.append(File(var, form, lsb, lsb, None,')], [('circuits with_range', "B version 2: .*'with_range.up'")]),
    'an `if` around the call is forgotten': ([(EXECUTE, 'g.value(st.path) == 1, before', 'True, before'), (EXECUTE, 'log.add(Write(st.path, g.const(k, bits)', 'log.add(Write(g.const(1, 1), g.const(k, bits)')], [('circuits if_input', 'translated, and it had to stop')]),
}

# only for a compiler with the batches (`--exchange`)
BATCHES = {
    'with --exchange the contents do not get to the file': ([(MORTI, ATTACH_ON_DISK, ATTACH_ON_DISK.replace('doc = ', 'doc = doc if o.exchange else ')), NO_CHECK], [('circuits rom_reg', 'another program on disk')]),
    'the second partition does not get the contents': ([(FRONT, 'solo=tagliate, images=r.images)', 'solo=tagliate, images=r.images if divisione else None)')], [('circuits second_partition', 'at cycle 0 it is not the word that the memory has there')]),
    'the second try loses the contents': ([(MORTI, ATTACH, "program_images.attach(doc, {} if any(r and r.get('level') for r in scelti) else fr.images, fr.derivati)")], [('circuits second_try', 'images lost')]),
}


def for_graft(n):
    """the faults in files that the changes 1..n and 7 touch, seen by proofs that need no more than those"""
    paths = [x for i, (_name, some) in enumerate(build_tree.PATCHES, 1) if i <= n or i == 7 for x in some]
    ready = {'circuits', 'values', 'stops', 'pico'} | ({'uvm'} if n >= 4 else set()) | ({'lane'} if n >= 5 else set())
    return [name for name, (changes, wanted) in FAULTS.items() if all(('lab/rtl-fpga/' + c[0]).startswith(tuple(paths)) for c in changes) and all(w.split()[0] in ready for w, _t in wanted)]


def tree_with(changes, tree, folder):
    """a copy of the tree: links to the same files, but for the changed ones and for what the programs write"""
    shutil.copytree(os.path.join(tree, 'docs'), os.path.join(folder, 'docs'), copy_function=os.link)
    shutil.copytree(os.path.join(tree, 'lab'), os.path.join(folder, 'lab'), copy_function=os.link, ignore=shutil.ignore_patterns('__pycache__', 'luce-giro5-ia', 'n4-memoria', 'casi'))
    for path, old, new, *times in changes:
        path = os.path.join(folder, 'lab', 'rtl-fpga', path)
        with open(path, encoding='utf-8') as h:
            text = h.read()
        if text.count(old) != (times or [1])[0]:
            raise SystemExit(f'{path}: {text.count(old)} times {old!r}')
        os.remove(path)
        with open(path, 'w', encoding='utf-8') as h:
            h.write(text.replace(old, new))


def texts(names, tree):
    """the texts to change that are not in the tree: known before the first proof, not half way"""
    out = []
    for name in names:
        for path, old, _new, *times in FAULTS[name][0]:
            with open(os.path.join(tree, 'lab', 'rtl-fpga', path), encoding='utf-8') as h:
                n = h.read().count(old)
            if n != (times or [1])[0]:
                out.append(f'{name}: {path} has {n} times {old!r}')
    return out


def proof(what, tree, base, work, pico, folder, graft=()):
    """what a proof says"""
    kind, *names = what.split()
    mine = os.path.join(folder, what.replace(' ', '_')[:60])
    if kind == 'circuits':
        none = [] if os.path.exists(os.path.join(tree, 'lab', 'rtl-fpga', 'compilatore-v4', 'batches.py')) else ['--no-batches']
        command = ['prove_circuits.py', tree, mine, '--jobs', '1', *none, *names]
    else:
        shutil.copytree(pico if kind == 'pico' else work, mine, symlinks=True)
        command = {'values': ['rom_values.py', tree, mine], 'stops': ['stops.py', tree, base, mine, *graft], 'lane': ['lane.py', tree, mine], 'uvm': ['uvm.py', tree, mine], 'pico': ['pico_compiled.py', tree, mine]}[kind] + names
    r = subprocess.run([sys.executable, '-I', os.path.join(HERE, command[0]), *command[1:]], capture_output=True, text=True, env=dict(os.environ, PYTHONDONTWRITEBYTECODE='1'))
    return r.stdout + r.stderr[-3000:]


def one(name, a):
    changes, wanted = FAULTS[name]
    began, wrong = time.time(), []
    with tempfile.TemporaryDirectory(dir=a.scratch) as folder:
        tree = os.path.join(folder, 'tree')
        tree_with(changes, a.tree, tree)
        for what, text in wanted:
            said = proof(what, tree, a.base, a.work, a.pico, folder, ('--graft', str(a.graft)) if a.graft else ())
            if not re.search(text, said):
                wrong.append(f'{what}: expected {text!r}, it says:\n{said[-1200:]}')
    return wrong, time.time() - began


def main():
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    for x in 'tree', 'base', 'work', 'pico':
        p.add_argument(x, type=os.path.abspath)
    p.add_argument('names', nargs='*')
    p.add_argument('--jobs', type=int, default=3)
    p.add_argument('--part', default='1/1')
    p.add_argument('--scratch', default=None)
    p.add_argument('--graft', type=int)
    a = p.parse_args()
    batches = [os.path.exists(os.path.join(x, 'lab', 'rtl-fpga', 'compilatore-v4', 'batches.py')) for x in (a.tree, a.base)]
    if batches == [False, True]:
        raise SystemExit('BASE has the compiler with batches and TREE does not: the graft has lost them')
    if batches[0]:
        FAULTS.update(BATCHES)
    mine = for_graft(a.graft) if a.graft else list(FAULTS)
    k, n = map(int, a.part.split('/'))
    names = [x for x in mine if not a.names or any(y in x for y in a.names)][k - 1::n]
    a.scratch = a.scratch or os.path.dirname(a.tree)            # links only work inside the same disk
    lost = texts(names, a.tree)
    if lost:
        raise SystemExit('\n'.join(lost))
    missed = 0
    with concurrent.futures.ThreadPoolExecutor(a.jobs) as pool:
        for name, (wrong, seconds) in zip(names, pool.map(lambda x: one(x, a), names)):
            missed += bool(wrong)
            print('seen  ' if not wrong else 'MISSED', f'{seconds:4.0f} s', name, *(f'\n      {x}' for x in wrong), flush=True)
    print(f'{len(names)} faults, {missed} missed')
    return bool(missed)


if __name__ == '__main__':
    sys.exit(main())
