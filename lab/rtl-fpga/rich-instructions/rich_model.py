#!/usr/bin/env python3
"""Runs programs with a field step in their instructions (`isa` = 6): the reference machine of the contract and the fast one.

    doc, words, data = read_files(NAME)            NAME.fnxp.json, .fnxr.bin (words of the cores, 16 bytes each) and, with the lane, .fnxc.bin
    p, loader = load(doc, words, data)             every check of the contract and of the core we build, with queues of 256 places
    m = machine(p)                                 the reference machine, `modello_v5` or `modello_v4`: every rule looked at while it runs
    m = Fast(doc, words, data)                     like `multi-fpga/fast_multi.Machine`, for a chip as big as lr10

    rich_model.py CHIP.fnx NAME [--cycles 30] [--seed 1] [--every 10]     NAME against the chip it comes from, from random states: every output, register and memory of
                                                                          every cycle (it is `multi-fpga/run_chip.py`)
Outside this file `isa` = 6 is written with `isa_today` = 4 or 5: the program without its steps. A loader of today refuses 6, and does not find the file of the words."""
import argparse
import hashlib
import json
import multiprocessing
import os
import sys
import tempfile
import time
import types

import rich_isa
import compile_multi as CM
import esegui
import esegui_grande
import fast_multi
import fnx
import run_chip
from lane import compile_lane, modello_v5, paths

rich_isa.install()
RICH, QUEUE = 6, 256                                        # SPAZIO.md: with 512 places in the queue of a core the new cores do not fit
for limits in (modello_v5.CARICA.LIMITI, paths.LOADER4.LIMITI):
    limits['XF'] = QUEUE
CheckFailed = compile_lane.CheckFailed


def load(doc, words, data):
    return compile_lane.load(doc, words, data)


def machine(p, seed=0, **how):
    return (modello_v5 if p.isa == 5 else paths.MODEL4).Macchina(p, seed, **how)


# -------------------------------------------------------------------------------------------------------------------------------------------- files
def contents(doc, words, data):
    """{end of the name: bytes}, the document last"""
    if doc['isa'] not in (4, 5):
        raise CheckFailed(f'isa {doc["isa"]}: memories with first contents have no format here yet')
    doc, flat = json.loads(json.dumps(doc)), []
    for k in doc['core']:
        w = words[k['fpga'], k['core']]
        k['inizio'], k['lunghezza'] = len(flat), len(w)
        flat += w
    binary = b''.join(w.to_bytes(16, 'little') for w in flat)
    doc.update(isa=RICH, isa_today=doc['isa'], bin_sha256=hashlib.sha256(binary).hexdigest())
    return {'.fnxr.bin': binary, **({'.fnxc.bin': data} if doc['isa_today'] == 5 else {}), '.fnxp.json': json.dumps(doc).encode()}


def read_files(name):
    with open(name + '.fnxp.json', encoding='utf-8') as f:
        doc = json.load(f)
    if doc.get('isa') != RICH or doc.get('isa_today') not in (4, 5):
        raise CheckFailed(f'{name}: isa {doc.get("isa")}, not a program with steps')
    with open(name + '.fnxr.bin', 'rb') as f:
        binary = f.read()
    if len(binary) % 16 or hashlib.sha256(binary).hexdigest() != doc.pop('bin_sha256', None):
        raise CheckFailed(f'{name}.fnxr.bin is not the file of this program')
    data = b''
    if doc['isa_today'] == 5:
        with open(name + '.fnxc.bin', 'rb') as f:
            data = f.read()
    flat, words, at = [int.from_bytes(binary[i:i + 16], 'little') for i in range(0, len(binary), 16)], {}, 0
    for k in doc['core']:
        first, n = k.pop('inizio'), k.pop('lunghezza')
        if first != at or n < 0 or at + n > len(flat):
            raise CheckFailed(f'{name}: the words of core {k["core"]} of FPGA {k["fpga"]} are not after those before')
        words[k['fpga'], k['core']], at = flat[at:at + n], at + n
    if at != len(flat):
        raise CheckFailed(f'{name}: words of nobody')
    doc['isa'] = doc.pop('isa_today')
    return doc, words, data


# ------------------------------------------------------------------------------------------------------------------------------------------- fast run
STEP = '''            int s = q[1] == SLICE ? 0 : q[8];              /* source, lo, w - 1, pos, bit of c */
            if (s) {
                int from = s >> 16 & 3, lo = s >> 12 & 15, keep = (2 << (s >> 8 & 15)) - 1, pos = s >> 4 & 15;
                if (from == 1) a = (a >> lo & keep) << pos; else if (from == 2) b = (b >> lo & keep) << pos; else if (from == 3) c = (c >> lo & keep) << pos;
                c >>= s & 15;
            }
'''


def _source():
    before = '            switch (q[1]) {\n'
    if fast_multi.SOURCE.count(before) != 1:
        raise rich_isa.rich.Wrong('fast_multi.py has changed')
    return fast_multi.SOURCE.replace(before, STEP + before)


def _packed(read):
    """an instruction as `fast_multi` wants it: the step where the width of a SLICE is, and any register in the source that a LUT with a step does not have"""
    def decode(tab, w):
        name, v = read(tab, w)
        if 'fld' in v or 'bit' in v:
            c, (lo, n, pos) = v.get('fld', ('', (0, 1, 0)))
            v['w'] = (rich_isa.SOURCES.index(c) + 1 if c else 0) << 16 | lo << 12 | n - 1 << 8 | pos << 4 | v.get('bit', 0)
            if name == 'LUT':
                v['d'] = v['a']
        return name, v
    return decode


FAST = types.ModuleType('fast_multi_with_steps')
with open(fast_multi.__file__, encoding='utf-8') as f:
    exec(compile(f.read(), fast_multi.__file__, 'exec'), FAST.__dict__)
FAST.SOURCE = _source()
FAST.paths = types.SimpleNamespace(TABLE4=paths.TABLE4, LANE_TABLE=paths.LANE_TABLE, ISA=types.SimpleNamespace(decodifica=_packed(rich_isa.core_read)),
                                   LANE_ISA=types.SimpleNamespace(decodifica=_packed(rich_isa.lane_read)))


class Fast(FAST.Machine):
    @classmethod
    def from_files(cls, name):
        return cls(*read_files(name))


def run_program(name, out, cycles, seed, every):
    """`run_chip.program` with this machine; a function of this file, because the run is in a process of its own"""
    run_chip.fast_multi = types.SimpleNamespace(Machine=Fast)
    run_chip.program(name, out, cycles, seed, every, {})


def against_the_chip(chip, name, cycles, seed, every, removed):
    """raises `esegui.Diverso` at the first difference"""
    with tempfile.TemporaryDirectory(dir=os.path.dirname(os.path.abspath(name))) as d:
        files = [os.path.join(d, n) for n in ('program', 'chip')]
        for f, args in ((run_program, (name, files[0], cycles, seed, every)), (run_chip.chip, (chip, files[1], cycles, seed, every, {}))):
            t, run = time.time(), multiprocessing.get_context('spawn').Process(target=f, args=args)
            run.start()
            run.join()
            if run.exitcode:
                raise CheckFailed(f'{f.__name__}: exit code {run.exitcode}')
            print(f'  {time.time() - t:.0f} s', flush=True)
        return esegui_grande.confronta(*files, cycles, removed)


def main():
    a = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    a.add_argument('chip')
    a.add_argument('name')
    a.add_argument('--cycles', type=int, default=30)
    a.add_argument('--seed', type=int, default=1)
    a.add_argument('--every', type=int, default=10)
    x = a.parse_args()
    with open(x.chip, encoding='utf-8') as f:
        if fnx.leggi_testo(f.read(), images=True).images:
            sys.exit('memories with a first content: this comparison cannot be made')
    with open(x.name + '.removed.txt', encoding='utf-8') as f:
        removed = set(f.read().split('\n')) - {''}
    try:
        print('EQUAL to the interpreter at every cycle:', against_the_chip(x.chip, x.name, x.cycles, x.seed, x.every, removed))
    except (esegui.Diverso, CheckFailed) as e:
        sys.exit(f'DIFFERENT: {e}')


if __name__ == '__main__':
    main()
