#!/usr/bin/env python3
"""Runs programs with a field step in their instructions (`isa` = 6): the reference machine of the contract and the fast one.

    doc, words, data = read_files(NAME)            NAME.fnxp.json, .fnxr.bin (words of the cores, 16 bytes each) and, with the lane, .fnxc.bin
    p, loader = load(doc, words, data)             every check of the contract and of the core we build, with queues of 256 places; `Fast` trusts it
    m = machine(p)                                 the reference machine, `modello_v5` or `modello_v4`: every rule looked at while it runs
    m = Fast(doc, words, data)                     like `multi-fpga/fast_multi.Machine`, for a chip as big as lr10

    rich_model.py CHIP.fnx NAME [--cycles 30] [--seed 1] [--every 10] [--held FILE]     NAME against the chip it comes from, from random states: every output, register and memory of
                                                                          every cycle (it is `multi-fpga/run_chip.py`), after `load`
Outside this file `isa` = 6 is written with `isa_today` = 4, 5, 104 or 105: the program without its steps. A loader of today refuses 6, and does not find the file of the words."""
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
import esegui
import esegui_grande
import fast_multi
import fnx
import run_chip
from lane import compile_lane, modello_v5, paths

rich_isa.install()
RICH, QUEUE = 6, 256                                        # SPAZIO.md: 512 places in the queue of every core are 4 % of the LUTs, and the machines are close to 90 %
SHORTEST = 4                                                # stages of the lane: one before the ALU, one for the step
CORE = 5                                                    # stages of a core: with 3 and 4 the circuit has no step (`SPLIT` in fnx4_core.sv)
for limits in (modello_v5.CARICA.LIMITI, paths.LOADER4.LIMITI):
    limits['XF'] = QUEUE
CheckFailed, CompileError = compile_lane.CheckFailed, compile_lane.CompileError


def _long_enough(doc):
    if doc['L'] < CORE or doc.get('Lf', SHORTEST) < SHORTEST:
        raise CheckFailed(f'L {doc["L"]}, Lf {doc.get("Lf")}: a machine with steps has at least {CORE} stages in a core and {SHORTEST} in the lane')


def _luts_with_a_step(doc, words, data):
    """(what, table, entry) of every LUT with a step, from the bits of the words"""
    for k in doc['core']:
        for f in map(rich_isa.core_stepped_lut, words.get((k['fpga'], k['core']), ())):
            if f is not None:
                yield f'core {k["core"]} of FPGA {k["fpga"]}', k['tabella'], f
    for k in doc.get('corsie', ()):
        for first, n in k['posti']:
            for i in range(16 * first, 16 * (first + n), 16):
                f = rich_isa.lane_stepped_lut(int.from_bytes(data[i:i + 16], 'little'))
                if f is not None:
                    yield f'lane of FPGA {k["fpga"]}', k['tabella'], f


def load(doc, words, data):
    """-> (the program as the reference machine reads it, the loader of the built core; with first contents in the memories, which it does not have yet: of the
    same program without them)"""
    _long_enough(doc)
    if doc['isa'] > 100:
        loader = compile_lane.load(dict({k: x for k, x in doc.items() if k not in ('immagini', 'loadable', 'derivati')}, isa=doc['isa'] - 100), words, data)[1]
        try:
            p = (modello_v5.Programma(doc, words, data, images=True) if doc['isa'] == 105 else paths.MODEL4.Programma(doc, words, images=True))
        except (paths.MODEL4.ErroreV4, modello_v5.ErroreV4, modello_v5.Errore) as e:
            raise CheckFailed(f'the contract refuses the program: {e}') from None
        out = p, loader
    else:
        out = compile_lane.load(doc, words, data)
    for where, table, f in _luts_with_a_step(doc, words, data):
        if not rich_isa.rich.d_is_free(table[f]):
            raise CheckFailed(f'{where}: a LUT with a step has no source d, and function {f} looks at it')
    return out


def machine(p, seed=0, **how):
    return (modello_v5 if p.isa == 5 else paths.MODEL4).Macchina(p, seed, **how)


# -------------------------------------------------------------------------------------------------------------------------------------------- files
def contents(doc, words, data):
    """{end of the name: bytes}, the document last"""
    _long_enough(doc)
    doc, flat = json.loads(json.dumps(doc)), []
    for k in doc['core']:
        w = words[k['fpga'], k['core']]
        k['inizio'], k['lunghezza'] = len(flat), len(w)
        flat += w
    binary = b''.join(w.to_bytes(16, 'little') for w in flat)
    doc.update(isa=RICH, isa_today=doc['isa'], bin_sha256=hashlib.sha256(binary).hexdigest())
    return {'.fnxr.bin': binary, **({'.fnxc.bin': data} if doc['isa_today'] % 100 == 5 else {}), '.fnxp.json': json.dumps(doc).encode()}


def read_files(name):
    with open(name + '.fnxp.json', encoding='utf-8') as f:
        doc = json.load(f)
    if doc.get('isa') != RICH or doc.get('isa_today') not in (4, 5, 104, 105):
        raise CheckFailed(f'{name}: isa {doc.get("isa")}, not a program with steps')
    with open(name + '.fnxr.bin', 'rb') as f:
        binary = f.read()
    if len(binary) % 16 or hashlib.sha256(binary).hexdigest() != doc.pop('bin_sha256', None):
        raise CheckFailed(f'{name}.fnxr.bin is not the file of this program')
    data = b''
    if doc['isa_today'] % 100 == 5:
        with open(name + '.fnxc.bin', 'rb') as f:
            data = f.read()
    flat, words, at = [int.from_bytes(binary[i:i + 16], 'little') for i in range(0, len(binary), 16)], {}, 0
    try:
        _long_enough(doc)
        for k in doc['core']:
            first, n = k.pop('inizio'), k.pop('lunghezza')
            if first != at or n < 0 or at + n > len(flat):
                raise CheckFailed(f'{name}: the words of core {k["core"]} of FPGA {k["fpga"]} are not after those before')
            words[k['fpga'], k['core']], at = flat[at:at + n], at + n
    except (KeyError, TypeError) as e:
        raise CheckFailed(f'{name}.fnxp.json: {type(e).__name__} {e}') from None
    if at != len(flat):
        raise CheckFailed(f'{name}: words of nobody')
    doc['isa'] = doc.pop('isa_today')
    return doc, words, data


# ------------------------------------------------------------------------------------------------------------------------------------------- fast run
def _source():
    text = fast_multi.SOURCE
    for old, new in ('static u lut(', rich_isa.IN_C + 'static u lut('), ('            switch (q[1]) {\n', '            if (q[1] != SLICE) field_step(q[8], &a, &b, &c);\n            switch (q[1]) {\n'):
        if text.count(old) != 1:
            raise rich_isa.rich.Wrong('fast_multi.py has changed')
        text = text.replace(old, new)
    return text


def _packed(read):
    """an instruction as `fast_multi` wants it: the step where the width of a SLICE is, and any register in the source that a LUT with a step does not have"""
    def decode(tab, w):
        name, v = read(tab, w)
        if 'fld' in v or 'bit' in v:
            v['w'] = rich_isa.packed(v)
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


def checked(name):
    try:
        load(*read_files(name))
    except (CheckFailed, CompileError) as e:
        sys.exit(f'{name}: {e}')


def run_program(name, out, cycles, seed, every, held):
    """`run_chip.program` with this machine; a function of this file, because the run is in a process of its own"""
    run_chip.fast_multi = types.SimpleNamespace(Machine=Fast)
    run_chip.program(name, out, cycles, seed, every, held)


def against_the_chip(chip, name, cycles, seed, every, removed, held={}):
    """raises `esegui.Diverso` at the first difference"""
    with tempfile.TemporaryDirectory(dir=os.path.dirname(os.path.abspath(name))) as d:
        files = [os.path.join(d, n) for n in ('program', 'chip')]
        for f, args in ((checked, (name,)), (run_program, (name, files[0], cycles, seed, every, held)), (run_chip.chip, (chip, files[1], cycles, seed, every, held))):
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
    a.add_argument('--held', help='{name: value} of the inputs and registers that keep that value, as in run_chip.py')
    x = a.parse_args()
    held = json.load(open(x.held, encoding='utf-8')) if x.held else {}
    with open(x.chip, encoding='utf-8') as f:
        if fnx.leggi_testo(f.read(), images=True).images:
            sys.exit('memories with a first content: this comparison cannot be made')
    with open(x.name + '.removed.txt', encoding='utf-8') as f:
        removed = set(f.read().split('\n')) - {''}
    try:
        print('EQUAL to the interpreter at every cycle:', against_the_chip(x.chip, x.name, x.cycles, x.seed, x.every, removed, held))
    except (esegui.Diverso, CheckFailed) as e:
        sys.exit(f'DIFFERENT: {e}')


if __name__ == '__main__':
    main()
