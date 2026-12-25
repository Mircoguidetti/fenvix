"""Which instructions of an FPGA go to the lane, chosen by the native scheduler of `../corsia-lr10/corsia.cpp`: it moves there the instructions of its
critical chains, makes the schedule again, and repeats, about a hundred times faster than `search.py` of the lane compiler on a big chip.

Only its choice is used, and it is only advice: the schedule of the program is made and checked by the compiler, which leaves out a choice that does not
fit or that does not help. So the C++ needs to be near the truth, not exact. Its text is changed by CHANGES, each found exactly once: the stages of the core,
a word from outside is received with an `XRCV` (and sent to the lane), an arrival has its deadline, an `XSEND` for another FPGA has the exchange behind.
"""
import array
import hashlib
import json
import os
import subprocess
import tempfile
import typing

import numpy as np

import lane

SOURCE = os.path.join(lane.LAB, 'corsia-lr10', 'corsia.cpp')
FIELDS = ('a', 'b', 'c', 'd')                               # what an instruction reads, in the order of `prepara.py`
OTHER, CONSTANT, INPUT, STATE = range(4)                    # where a value comes from
OP = 0                                                      # kind of node
CHANGES = (
    ('const int L = 14, CICLI', 'const int L = STAGES, CICLI'),
    ('static vector<int> genere, uscita, next_di;', 'static vector<int> genere, uscita, next_di, behind, head;   // behind: deadline of an arrival, exchange left after a send'),
    ('static bool manda(', 'static int legge(int i, int *o);\nstatic int receive(int c) { return c == BASE ? 2 * L + SALTO + 1 : L; }   // XRCV, and SEND for the lane\nstatic bool manda('),
    ('{ return pipe_(z.core) + (manda(z) ? z.h + 1 : 0); }', '{ return z.tipo == XINVIO ? L + behind[z.x] : pipe_(z.core) + (manda(z) ? z.h + 1 : 0); }'),
    ('    extra.assign(N, 0);\n}', '    extra.assign(N, 0); head.assign(N, 0);\n    int o[4];\n    for (int i = 0; i < N; i++) for (int j = legge(i, o) - 1; j >= 0; j--)\n'
     '        if (genere[o[j]] == INGRESSO) head[i] = max(head[i], behind[o[j]] + receive(nodi[i].core));\n}'),
    ('prio(N), pronto(N, 0), manca(N);', 'prio(N), pronto(head), manca(N);'),
    ('attesa.push({0, -prio[i], i});', 'attesa.push({head[i], -prio[i], i});'),
    ('if (dato_host[x] && genere[x] == g) metti(x, NF);', 'if (dato_host[x] && genere[x] == g) metti(x, g == INGRESSO ? 0 : NF);   // it comes with a SEND'),
    ('            bool corsia = c == BASE;', '            bool corsia = c == BASE, sent = false;               // the lane sends one word to the network in a cycle'),
    ('                    if (corsia) {\n                        nl = legge(n, o);', '                    if (corsia && z.tipo == XINVIO && sent) return false;\n                    if (corsia) {\n                        nl = legge(n, o);'),
    ('                if (corsia) {\n                    posto[n] = s;', '                if (corsia) {\n                    sent |= z.tipo == XINVIO;\n                    posto[n] = s;'),
    ('v.push_back({z, T[z]});', 'v.push_back({z, T[z] - head[z]});'),
    ('    fclose(f);\n    for (Parola &s : stato) if (s.fuori)', '    behind.resize(nv);\n    for (int &x : behind) x = intero();\n    fclose(f);\n    for (Parola &s : stato) if (s.fuori)'))


class Options(typing.NamedTuple):
    first: int = 30                                         # priority corrections of the schedule without lane
    steps: int = 300                                        # times that critical chains move to the lane
    rounds: int = 3                                         # priority corrections of each step
    patience: int = 40                                      # steps without a better schedule before stopping
    chains: int = 8                                         # critical chains that move together


def program(L):
    """the executable for cores of L stages, built once"""
    with open(SOURCE, encoding='utf-8') as f:
        text = f.read()
    for old, new in CHANGES:
        if text.count(old) != 1:
            raise RuntimeError(f'corsia.cpp has changed: {old!r}')
        text = text.replace(old, new)
    folder = lane.built_folder()
    name = os.path.join(folder, f'choice-{L}-{hashlib.sha256(text.encode()).hexdigest()[:16]}')
    if not os.path.exists(name):
        part = f'{name}.{os.getpid()}'
        with open(part + '.cpp', 'w', encoding='utf-8') as f:
            f.write(text)
        try:
            subprocess.run([os.environ.get('CXX', 'g++'), '-O3', '-std=c++17', f'-DSTAGES={L}', '-o', part, part + '.cpp'], check=True)
        finally:
            os.remove(part + '.cpp')
        os.replace(part, name)
    return name


def numbers(part, W, div, X, deadline):
    """the FPGA as `corsia.cpp` reads it (`intero` of corsia-lr10/prepara.py), then the exchange behind each value"""
    state = [(x, n) for s in W.stato.values() for x, n in zip(s['parole'], s['next'], strict=True)]
    size, out = len(W.origine), {x for _name, _w, words in W.uscite for x in words}
    source, behind = [OTHER] * size, [0] * size
    for d in W.istr:
        if d['nome'] == 'SET':
            source[d['rd']] = CONSTANT
    for d in W.ingressi.values():
        for x in d['parole']:
            source[x] = INPUT
    for x, _n in state:
        source[x] = STATE
    memory = {m: i for i, m in enumerate(W.memorie)}
    a = array.array('i', [div.NX, div.NY, size, *source, *(int(x in out) for x in range(size))])
    ops = [(k, d) for k, d in enumerate(W.istr) if d['nome'] != 'SET']
    a.extend([len(memory), len(ops)])
    for k, d in ops:
        reads = [d[f] for f in FIELDS if f in d]
        carry = d[lane.one_fpga.CARRY_FIELD[d['nome']]] if d['nome'] in lane.one_fpga.CARRY_FIELD else -1
        a.extend([div.core[k], -1 if d['rd'] is None else d['rd'], {'LLD': 1, 'LST': 2}.get(d['nome'], 0), memory[d['mem']] if 'mem' in d else -1, carry,
                  len(reads), *reads, *[-1] * (4 - len(reads))])
    a.append(len(state))
    name = {x: (s['nome'], j) for s in W.stato.values() for j, x in enumerate(s['parole'])}
    for x, n in state:
        a.extend([x, n, int(x in part.esporta)])
        if x in part.esporta:
            behind[x] = max(0, X - deadline.get(name[x], 0))
    for x, w in part.arrivi.items():
        behind[x] = deadline.get(w, 0)
    a.extend(behind)
    return a, [k for k, _d in ops]


def choose(part, W, div, o, native, X=0, deadline=None):
    """-> (instructions for the lane, cycles of its own schedule, seconds). `o`: L, Lf, Sc, depth"""
    a, ks = numbers(part, W, div, X, deadline or {})
    if not ks:                                              # nothing to compute, only words to send or not even those: the C++ wants a node
        return set(), 0, 0
    with tempfile.TemporaryDirectory() as d:
        name, out = os.path.join(d, 'fpga.bin'), os.path.join(d, 'fpga.cal')
        with open(name, 'wb') as f:
            a.tofile(f)
        run = subprocess.run([program(o.L), name, out, '--giri', str(native.first), '--passi', str(native.steps), '--giri-passo', str(native.rounds), '--pazienza', str(native.patience),
                              '--catene', str(native.chains), '--Lf', str(o.Lf), '--salto', str(o.Sc), '--registri', str(o.depth)], capture_output=True, text=True)
        if run.returncode:                                  # with less memory than it needs, for example; another choice would be a longer program, and nobody would know why
            raise OSError(f'the native scheduler stopped with {run.returncode}: {run.stderr[-200:]}')
        said = json.loads(run.stdout)
        r = np.fromfile(out, dtype=np.int32)
    nodes = r[6:6 + 8 * r[0]].reshape(-1, 8)                # kind, core, destination, instruction, value, cycle, slot, port
    fast = nodes[(nodes[:, 0] == OP) & (nodes[:, 1] == div.NX * div.NY), 3]
    return {ks[i] for i in fast.tolist()}, said['vcpl'], said['secondi']
