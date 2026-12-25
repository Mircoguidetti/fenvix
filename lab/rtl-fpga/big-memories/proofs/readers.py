"""Proof 3d: the programs that read a .fnxm with a reader of their own, and not with motore.cpp, stop on a memory in many cores and say why.

    python3 -I readers.py TREE WORK

They are found by looking for the word MEM of the file, so a new one that is not in the list below is an error. Two files are made with the compiler: a memory of 1041 bits
in one core (all of them must read it), and the same with twice the entries, cut in 66 pieces and the last thing in its section: a reader that takes five numbers for each memory
and does not look at what follows gives an answer about a memory that is not there. Exits with 1 if anything is wrong."""
import json
import os
import re
import subprocess
import sys

TREE, WORK = (os.path.abspath(x) for x in sys.argv[1:3])
ROOT = os.path.join(TREE, 'lab', 'rtl-fpga')
KNOW = {'fase2/modello/motore.cpp', 'fase3/modello/motore.cpp', 'g1-g2/nomi.cpp'}           # they know the pieces: verilog.py, outside.py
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


def main():
    os.makedirs(WORK, exist_ok=True)
    errors, said = [], {}
    found = subprocess.run(['git', '-C', ROOT, 'grep', '-lE', r"""['"]MEM['"]""", '--', '*.py', '*.c', '*.h', '*.cpp', '*.cc', '*.awk', '*.sh'], capture_output=True, text=True, check=True).stdout.split()
    found = {x for x in found if not x.startswith(('big-memories/', 'traduttore-radice/'))}
    if found != KNOW | set(STOP):
        errors.append(f'readers of the section MEM: {sorted(found ^ (KNOW | set(STOP)))}')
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
    print(json.dumps({'readers': len(found), 'said': said, 'errors': errors}))
    return bool(errors)


if __name__ == '__main__':
    sys.exit(main())
