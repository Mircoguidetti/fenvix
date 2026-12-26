"""What the scripts of this folder read: the files of a program, the words that enter FnxTop, the states and the marks written by `run_v4`."""
import json

import numpy as np


def read_program(name, words=True):
    """-> the document, and the instructions of each core unless `words` is False"""
    with open(name + '.fnxp.json', encoding='utf-8') as f:
        doc = json.load(f)
    if not words:
        return doc
    flat = np.fromfile(name + '.fnxp.bin', '<u8')
    return doc, {(k['fpga'], k['core']): flat[k['inizio']:k['inizio'] + k['lunghezza']].tolist() for k in doc['core']}


def stimulus(file):
    """as stimulus.h -> the inputs of a cycle"""
    with open(file, encoding='ascii') as f:
        words = [(i, int(x, 16)) for i, x in enumerate(f.read().split()) if int(x, 16)]

    def inputs(k):
        a, d = words[k] if k < len(words) else (0, 0)
        return {'reset': int(k < max(5, len(words))), 'load_en': int(k < len(words)), 'load_addr': a, 'load_data': d}
    return inputs


def state_of(doc, file):
    data, at = np.fromfile(file, '<u2').tolist(), 0

    def take(w):
        nonlocal at
        k = (w + 15) // 16
        at += k
        return sum(v << 16 * j for j, v in enumerate(data[at - k:at]))
    registers = {n: take(x['w']) for n, x in doc['registri'].items()}
    for x in doc['uscite'].values():
        take(x['w'])
    memories = {n: [take(x['w']) for _i in range(x['profondita'])] for n, x in doc['memorie'].items()}
    assert at == len(data), 'the state is of another program'
    return registers, memories


def row_of(file, k):
    """the outputs of cycle k in a trace of `run_v4`: an iterator of (cycle, {name: value}) from there on"""
    with open(file, encoding='ascii') as f:
        names = next(f).split()[2:]
        for line in f:
            x = line.split()
            if int(x[0]) >= k:
                yield int(x[0]), dict(zip(names, (int(v, 16) for v in x[2:]), strict=True))


class Marks:
    """the fingerprints of `run_v4.cpp` (`key`, `watch`, `memories_mark`), from values by name"""

    def __init__(self, doc):
        self.registers = [(n, len(doc['registri'][n]['padrone'])) for n in sorted(doc['registri'])]
        self.memories = [(n, doc['memorie'][n]['parole_per_voce']) for n in sorted(doc['memorie'])]
        first = sum(k for _n, k in self.registers)
        total = first + sum(k * doc['memorie'][n]['profondita'] for n, k in self.memories)
        with np.errstate(over='ignore'):
            z = np.arange(1, total + 1, dtype=np.uint64) * np.uint64(0x9e3779b97f4a7c15)
            z = (z ^ z >> np.uint64(30)) * np.uint64(0xbf58476d1ce4e5b9)
            z = (z ^ z >> np.uint64(27)) * np.uint64(0x94d049bb133111eb)
            z = (z ^ z >> np.uint64(31)) | np.uint64(1)
        self.keys = z[:first], z[first:]

    def _mark(self, words, keys):
        with np.errstate(over='ignore'):
            return f'{int(((np.array(words, np.uint64) + np.uint64(1)) * keys).sum(dtype=np.uint64)):016x}'

    def of_registers(self, values):
        return self._mark([values[n] >> 16 * j & 0xFFFF for n, k in self.registers for j in range(k)], self.keys[0])

    def of_memories(self, values):
        return self._mark([v >> 16 * j & 0xFFFF for n, k in self.memories for v in values[n] for j in range(k)], self.keys[1])


def marks_from(file, k):
    """an iterator of (cycle, mark of the registers, mark of the memories or None) from cycle k on"""
    with open(file, encoding='ascii') as f:
        for line in f:
            x = line.split()
            if int(x[0]) >= k:
                yield int(x[0]), x[1], x[2] if len(x) > 2 else None
