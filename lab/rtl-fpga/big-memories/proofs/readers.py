"""Proof 3d: the programs that read a .fnxm with a reader of their own, and not with motore.cpp, stop on a memory in many cores and say why; those in C++ that take the memories
from motore.cpp compile with the `Memoria` of today.

    python3 -I readers.py TREE WORK          with Verilator in the PATH (ambiente.sh)

1. Every file of the repository that is not a document, data or Verilog, also if git does not have it yet, but for those of this folder and of traduttore-radice, is looked at for the word MEM, the name of the section: one that is not in
the lists below is an error. It is a help for who writes a new reader, not a guarantee: it does not find who takes the section without that word, or puts the word together from pieces.
Who reads the .fnxp.json finds no `core` and no `base` in a cut memory: Python stops by itself, C has the tests of its folder.
Two files are made with the compiler: a memory of 1041 bits in one core (all of them must read it), and the same with a few more entries, cut in 66 pieces and the last thing in
its section: a reader that takes five numbers for each memory and does not look at what follows gives an answer about a memory that is not there.
2. Who includes motore.cpp, directly or not, is compiled (syntax only): `Memoria` has no `core` and no `base` any more. Not the two benches of fase3/banco, which need a model made
by Verilator: there the words `memorie` and `Memoria` of motore.cpp must not be in the code. Exits with 1 if anything is wrong."""
import json
import os
import re
import subprocess
import sys

TREE, WORK = (os.path.abspath(x) for x in sys.argv[1:3])
ROOT = os.path.join(TREE, 'lab', 'rtl-fpga')
NOT = {'fase2/modello/esporta.py', 'fase3/modello/esporta.py',                              # they write it
       'fase2/modello/test/test_corri.py', 'fase3/modello/test/test_corri.py',                # they break one on purpose
       'core-v4/guasti4.py', 'cl-v4-exchange/bench/core_alone.py', 'cl-v4-exchange/bench/mailbox_net.py',      # a parameter of the Verilog
       'fase1/fnxir/fnx.py', 'n5-clock/fnxir2/fnx2.py', 'fase1/test/test_errori.py',          # memories of a circuit, not of a program
       'g1-g2/deposit_check.py', 'g1-g2/deposit_check.cpp'}                                # a line of a list of theirs; the memory is read with nomi.cpp: by_name.sh
KNOW = {'fase2/modello/motore.cpp', 'fase3/modello/motore.cpp', 'g1-g2/nomi.cpp'}           # they know the pieces: verilog.py, outside.py
BENCHES = {'fase3/banco/banco.cpp', 'fase3/banco/banco_cl.cpp'}
STOP = {'unseen-faults/fault_effect.py': ('Program', '^READ$'), 'unseen-faults/fault_effect_2.py': ('File', '^READ$'),       # who reads, and what is said when it has read
        'lavori-lanciabili/faults_probe.py': ('Program', '^UNKNOWN: 0 instructions changed')}
ONE = """
import importlib.util, sys, types
try:
    import pysat.solvers
except ImportError:                                     # the solver is not needed to read a file
    sys.modules['pysat'], sys.modules['pysat.solvers'] = types.ModuleType('pysat'), types.ModuleType('pysat.solvers')
    sys.modules['pysat.solvers'].Solver = None
path, name, file = sys.argv[1:]
sys.argv = [path, file, file]                           # one of them reads its command line as soon as it is opened
spec = importlib.util.spec_from_file_location('reader', path)
module = importlib.util.module_from_spec(spec)
spec.loader.exec_module(module)
getattr(module, name)(file)
print('READ')
"""


def write(depth):
    sys.path.insert(0, os.path.join(ROOT, 'compilatore-v4'))
    import percorsi  # noqa: F401
    import compila4
    import esporta
    import fnx
    import modello_rif
    f = fnx.Fnx()
    f.nome, f.clock = 'wide', 'clk'
    write_it, a, ra, d = f.ingresso('we', 1), f.ingresso('a', 9), f.ingresso('ra', 9), f.ingresso('d', 1041)
    m = f.memoria('m', 1041, depth, 'm')
    f.scrivi(m, write_it, a, d)
    q = f.registro('q', 1041, 0)
    f.prossimo(q, f.op('memr', 1041, [m, ra]))
    f.uscita('o', q)
    doc, program, _info = compila4.compila(fnx.leggi_testo(f.testo()), 1, compila4.Opzioni(9, 9, 1, (1,), (1,)), tieni_stato=True)
    name, table = os.path.join(WORK, f'wide{depth}'), compila4.ISA.leggi_tabella()
    modello_rif.scrivi_file(name, doc, program, table)
    with open(name + '.fnxm', 'w', encoding='ascii') as h:
        h.write(esporta.testo(modello_rif.Programma.da_file(name, table)))
    return name + '.fnxm', len(doc['memorie']['m'].get('pezzi', []))


def compile_users(errors):
    """every C++ program that includes motore.cpp -> how many"""
    lines = subprocess.run(['git', '-C', ROOT, 'grep', '--untracked', '-E', '^ *# *include *"', '--', '*.c', '*.cpp', '*.cc', '*.h', '*.hpp'], capture_output=True, text=True, check=True).stdout.split('\n')
    pairs = [(x.split(':', 1)[0], os.path.basename(x.split('"')[1])) for x in lines if x and not x.startswith('traduttore-radice/')]
    users, new = {'motore.cpp'}, True
    while new:
        new = {os.path.basename(f) for f, i in pairs if i in users} - users
        users |= new
    files = sorted({f for f, i in pairs if i in users} | {'g1-g2/nomi.cpp'})
    include = os.path.join(subprocess.run(['verilator', '--getenv', 'VERILATOR_ROOT'], capture_output=True, text=True, check=True).stdout.strip(), 'include')
    done = 0
    for f in files:
        path = os.path.join(ROOT, f)
        with open(path, encoding='utf-8') as h:
            text = re.sub(r'//[^\n]*', '', h.read())
        if f in BENCHES:
            if re.search(r'\b(memorie|Memoria)\b', text):
                errors.append(f'{f} looks at the memories of the program, and is not compiled here')
            continue
        r = subprocess.run(['g++', '-std=c++20', '-fsyntax-only', '-w', '-I' + include, '-I' + os.path.join(include, 'vltstd'), path], capture_output=True, text=True)
        done += 1
        if r.returncode:
            errors.append(f'{f} does not compile: ' + next((x for x in r.stderr.split('\n') if 'error' in x), '')[:200])
    if done < 8:
        errors.append(f'only {done} users of motore.cpp found: {files}')
    return done


def main():
    os.makedirs(WORK, exist_ok=True)
    errors, said = [], {}
    top = subprocess.run(['git', '-C', TREE, 'grep', '--untracked', '-lIE', r'(^|[^A-Za-z0-9_]|\\[nrtfv])MEM($|[^A-Za-z0-9_])'], capture_output=True, text=True, check=True).stdout.split('\n')
    found = {x.removeprefix('lab/rtl-fpga/') for x in top if x and not re.search(r'\.(md|txt|patch|s?vh?|csv|json|fir|mlir|xdc|html|fnx)$', x)}
    found = {x for x in found if not x.startswith(('big-memories/', 'traduttore-radice/'))}
    if found != NOT | KNOW | set(STOP):
        errors.append(f'readers of the section MEM: {sorted(found ^ (NOT | KNOW | set(STOP)))}')
    (whole, none), (cut, pieces) = write(496), write(512)
    if none or pieces != 66:
        errors.append(f'the two programs have {none} and {pieces} pieces')
    for path, (name, read) in STOP.items():
        for file, wanted in (whole, read), (cut, 'a memory in many cores, not handled here$'):
            r = subprocess.run([sys.executable, '-I', '-c', ONE, os.path.join(ROOT, path), name, file], capture_output=True, text=True)
            last = (r.stdout + r.stderr).strip().split('\n')[-1]
            said[f'{path} {os.path.basename(file)}'] = last[:120]
            if not re.search(wanted, last):
                errors.append(f'{path} on {os.path.basename(file)}: {last[:200]}')
    compiled = compile_users(errors)
    print(json.dumps({'readers': len(found - NOT), 'compiled': compiled, 'said': said, 'errors': errors}))
    return bool(errors)


if __name__ == '__main__':
    sys.exit(main())
