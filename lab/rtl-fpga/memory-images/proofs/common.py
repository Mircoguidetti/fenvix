"""What the proofs share. Nothing here is imported from the work tree: the comparison does not depend on the code under test.

A circuit says in its first lines what is expected:
  // about: ...
  // image: MEMORY loadable|fixed|any[, ...]      the memories that must have an image, and if the file may be changed
  // second: FILE OTHER                           the second image: OTHER takes the place of FILE (`-`: no file in the source, the image only comes from outside)
  // loadable: MEMORY                             the option --loadable of the translator
  // early: N                                     at least N reads moved ahead with two FPGAs
  // outside: 1                                   the first address of the early read is out of the memory
  // stop: TEXT                                   it must not be translated, and the message holds TEXT
  // cycles: N                                    no more cycles than these: with big memories the trace is large
  // road: again|moved NAME=N ...                 only for a compiler with --exchange: with these options it must take its second try, or its second partition"""
import json
import os
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
CIRCUITS = os.path.join(HERE, '..', 'circuits')


class Circuit:
    def __init__(self, path):
        self.path, self.name = path, os.path.splitext(os.path.basename(path))[0]
        with open(path, encoding='utf-8') as h:
            head = dict(re.findall(r'^// (\w+): (.*)$', h.read(), re.M))
        unknown = set(head) - {'about', 'image', 'second', 'loadable', 'early', 'outside', 'stop', 'cycles', 'road'}
        if unknown or 'about' not in head:
            raise ValueError(f'{path}: header {sorted(unknown)}')
        full = lambda n: f'{self.name}.{n}'
        self.images = {full(m): k for m, k in (x.split() for x in head.get('image', '').split(',') if x.strip())}
        self.second = head['second'].split() if 'second' in head else None
        self.loadable = [full(m) for m in head.get('loadable', '').split()]
        self.early, self.outside, self.stop = int(head.get('early', 0)), 'outside' in head, head.get('stop')
        self.cycles, self.road = int(head.get('cycles', 1 << 30)), head['road'].split() if 'road' in head else None


def circuits(names=()):
    out = [Circuit(os.path.join(CIRCUITS, f)) for f in sorted(os.listdir(CIRCUITS)) if f.endswith('.sv')]
    return [c for c in out if not names or c.name in names]


def filled_by(images, file):
    """the memories that a new image has to be given to, in the place of `file`; also those that mix a file with something else, which must refuse it"""
    return [n for n, x in images.items() if (os.path.basename(x.path) == file if x.path else not x.loadable)]


def differences(trace, run, limit=5):
    """run(inputs) -> (outputs, registers, memories) after one cycle; every cycle from cycle 0 is compared with the trace of Verilator, by name.
    A name that only one side has does not count here: `coverage` does."""
    out = []
    for k, (inputs, outputs, state) in enumerate(zip(trace['inputs'], trace['outputs'], trace['states'][1:])):
        o, r, m = run(inputs)
        out += [(k, n, o.get(n), v) for n, v in outputs.items() if o.get(n) != v]
        out += [(k, n, r[n], v) for n, v in state['registers'].items() if n in r and r[n] != v]
        out += [(k, f'{n}[{i}]', a, b) for n, v in state['memories'].items() if n in m and list(m[n]) != v for i, (a, b) in enumerate(zip(m[n], v)) if a != b]
        if len(out) >= limit:
            break
    return out[:limit]


def coverage(trace, registers, memories):
    """what Verilator shows and the other side does not have"""
    s = trace['states'][0]
    return sorted((set(s['registers']) - set(registers)) | (set(s['memories']) - set(memories)))


def loaded_from(tree):
    """every module of the project must come from the work tree: with two paths for the same file a proof could look at the wrong one"""
    tree = os.path.realpath(tree) + os.sep
    wrong = [m.__file__ for m in list(sys.modules.values()) if getattr(m, '__file__', None) and '/rtl-fpga/' in os.path.realpath(m.__file__)
             and not os.path.realpath(m.__file__).startswith(tree) and '/memory-images/proofs/' not in os.path.realpath(m.__file__)]
    if wrong:
        raise SystemExit(f'modules from outside the work tree: {wrong}')


def save(path, value):
    with open(path + '.part', 'w', encoding='utf-8') as h:
        json.dump(value, h)
    os.replace(path + '.part', path)


def load(path):
    with open(path, encoding='utf-8') as h:
        return json.load(h)
