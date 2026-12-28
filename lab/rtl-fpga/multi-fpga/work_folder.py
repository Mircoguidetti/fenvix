"""What takes long and does not depend on the exchange, kept in files: the FPGAs after the front end, and their splits between the cores.

`front.pkl` says from what it was made (the chip, the partition, the options, every source file that can be used, KaHyPar) and the hash of the file of every FPGA.
Every file is written whole or not at all, and has the hash of what it holds or of what it was made from in its name, so compilations that use the folder together,
or that are stopped, leave the others' files as they were; `front.pkl` is of the last one. A file that is not the one written is an error, not another chip.
Nothing is taken away: a folder used for many chips grows.
"""
import concurrent.futures as cf
import hashlib
import multiprocessing
import os
import pickle
import sys
import tempfile

import lane
import dividi
import dividi4
import dividi_fpga
import fnx
import fronte
import morti
from lane import compile_lane, paths
from legalizza import ErroreLegalizza
from placement import place

CompileError = compile_lane.CompileError
OURS = ('lane.py', 'lane_choice.py', 'multi_graph.py', 'placement.py', 'work_folder.py')           # the files of this folder that count for what is kept here


class Parts:
    """the FPGAs of a chip: for each one a `fronte.Fpga`, or (name of its file, hash), read when it is needed, or None when it is empty"""

    def __init__(self, parts):
        self.parts = parts

    def __getitem__(self, p):
        return read_part(self.parts[p])

    def __iter__(self):
        return (self[p] for p in range(len(self.parts)))

    def live(self):
        return [p for p, q in enumerate(self.parts) if q]


def read_part(part):
    if not isinstance(part, tuple):
        return part
    name, digest = part
    with open(name, 'rb') as f:
        data = f.read()
    if _digest(data) != digest:
        raise CompileError(f'{name} has changed: remove it')
    return pickle.loads(data)


def read(name):
    with open(name, 'rb') as f:
        return pickle.load(f)


def _digest(data):
    return hashlib.sha256(data).hexdigest()[:16]


def _write(name, x):
    """-> hash; whoever reads sees the old file or the whole new one"""
    data, new = pickle.dumps(x, protocol=4), f'{name}.{os.getpid()}.tmp'
    with open(new, 'wb') as f:
        f.write(data)
    os.replace(new, name)
    return _digest(data)


def source_files():
    """every file that the compiler can load: this folder's that count, all those of the other folders in the path, and KaHyPar with its options"""
    folders = {os.path.abspath(d) for d in sys.path if os.path.abspath(d).startswith(paths.LAB + os.sep)} - {lane.HERE}
    out = [os.path.join(lane.HERE, x) for x in OURS]
    out += [os.path.join(d, x) for d in sorted(folders) if os.path.isdir(d) for x in sorted(os.listdir(d)) if x.endswith(('.py', '.cpp', '.h', '.csv'))]
    import kahypar
    return out + [paths.LOADER4.__file__, kahypar.__file__, *sorted({dividi.INI, dividi_fpga.INI})]


def _sha(names):
    h = hashlib.sha256()
    for n in names:
        with open(n, 'rb') as f:
            h.update(os.path.basename(n).encode() + hashlib.file_digest(f, 'sha256').digest())
    return h.hexdigest()[:16]


class Front:
    """the chip after the front end: `parts`, `first` {register: first value}, `removed` (state that no output needs), and what the first contents of the memories want"""


def front_end(f, F, o, keep_dead_state=False, partition=None, folder=None, processes=1, tell=lambda *_: None):
    """`f`: the FNX-IR, or the name of its file. With a `folder` the FPGAs go there"""
    if isinstance(f, str):
        with open(f, encoding='utf-8') as h:
            f = fnx.leggi_testo(h.read(), images=True)
    if isinstance(partition, str):
        partition = read_partition(partition, F)
    f, images = f.take_images()
    out = Front()
    out.removed = []
    try:
        if not keep_dead_state:
            f, out.removed = morti.togli(f)
        images = {n: x for n, x in images.items() if n not in set(out.removed)}
        with tempfile.TemporaryDirectory(dir=folder) as own:            # its files are only for a moment, and always have the same names
            fr = fronte.prepara(f.with_images(images) if images else f, F, partition, cartella=own if folder else None, processi=processes, detto=tell, images=True,
                                fits=lambda words, limit=None: dividi4.memories_fit(words, o.NX * o.NY, o.every, limit))
    except morti.ErroreMorti:
        raise CompileError('no output depends on a register or a memory: use --keep-dead-state') from None
    except (ErroreLegalizza, fronte.ErroreFronte) as e:
        raise CompileError(str(e)) from None
    out.first, out.exchanged = {n: init for n, (_w, init, _p) in fr.stati.items()}, fr.info['lette']
    out.images, out.derived, out.reads, out.chip = fr.images, fr.derivati, fr.letture, fr.di if fr.images else None
    out.parts = Parts([q and _write_part(folder, q) for q in fr.fpga] if folder else fr.fpga)
    return out


def _write_part(folder, q):
    """-> (name, hash): the hash is in the name too, so two compilations in the same folder do not write one over the other"""
    new = os.path.join(folder, f'part{q.p}.{os.getpid()}.tmp')
    digest = _write(new, q)
    os.replace(new, os.path.join(folder, f'part{q.p}-{digest}.pkl'))
    return f'part{q.p}-{digest}.pkl', digest


def read_partition(name, F):
    try:
        return fronte.divisione_da_file(name, F)
    except (KeyError, TypeError, ValueError) as e:
        raise CompileError(f'{name}: not a partition between FPGAs ({type(e).__name__}: {e})') from None


def saved_front(chip, F, o, keep_dead_state, partition, folder, processes):
    """`front_end` in a process of its own, which gives its memory back; or what an earlier compilation of the same chip left in the folder"""
    own = [] if partition else [o.NX * o.NY, o.every]       # only the search of a partition looks at the cores
    key = [_sha([chip]), partition and _sha([partition]), _sha(source_files()), F, keep_dead_state, *own]
    name, front = os.path.join(folder, 'front.pkl'), None
    if os.path.exists(name):
        try:
            old, front = read(name)
        except Exception:                                   # cut short, or of another version of these classes
            old = None
        if old != key or not all(os.path.exists(os.path.join(folder, q[0])) for q in front.parts.parts if q):
            front = None
    if front is None:
        with cf.ProcessPoolExecutor(1, mp_context=multiprocessing.get_context('spawn')) as pool:
            front = pool.submit(front_end, chip, F, o, keep_dead_state, partition, folder, processes).result()
        _write(name, (key, front))
    front.parts = Parts([q and (os.path.join(os.path.abspath(folder), q[0]), q[1]) for q in front.parts.parts])      # the folder may have moved
    return front


def saved_place(part, o, seed, name, X):
    """`place`, or what it answered before (`name`: `place_name`); the exchange and the deadlines do not count there"""
    if not os.path.exists(name):
        _write(name, place(part, o, seed))
    try:
        out = read(name)
    except Exception as e:                                  # it is written whole or not at all: somebody else changed it
        raise CompileError(f'{name} is damaged ({type(e).__name__}): remove it') from None
    if not isinstance(out, str):
        out.behind.X = X
    return out


def place_name(folder, part, p, o, seed, sources):
    """`part`: what `Parts` has for FPGA `p`; `sources`: hash of `source_files`"""
    options = (o.NX, o.NY, o.every, o.L, o.Lf, o.Sc, o.rounds, o.depth, sorted(vars(o.search).items()), sources, part[1])
    return os.path.join(folder, f'placed{p}-{o.NX}x{o.NY}-{"lane" if o.lane else "none"}-{seed}-{_digest(repr(options).encode())}.pkl')


def place_jobs(parts, live, o, folder):
    """arguments of `saved_place` for every seed and FPGA"""
    sources = _sha(source_files())
    return [(p, (o, s, place_name(folder, parts.parts[p], p, o, s, sources), o.exchange)) for s in o.seeds for p in live]
