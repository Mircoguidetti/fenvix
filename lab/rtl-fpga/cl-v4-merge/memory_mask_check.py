#!/usr/bin/env python3
"""K1: which cores have a memory. The mask of `memory_mask.py` written a second time from its rule, and the URAMs counted in the circuit that Vivado would read.
   memory_mask_check.py [--save]       some minutes; needs FNX_KIT_BASE like core-v4-shell/aws/test_macchina.sh; rc 1 if something is wrong or if a fault is not seen
`memory_mask.py` is read at commit b1b6b9a1 (the one of the assignment), with the folders it needs. The circuit: `lancia.sh` gets 8 x 8 cores and that mask, the fake
machine leaves the folder of the design, and Yosys maps its memories without being given any parameter. Expected by hand: one URAM for the program of every
core, and one for every 16,384 words of the cores with a memory: 64 + 16 = 80 with 16,384 words, 64 + 32 = 96 with 32,768."""
import json
import os
import re
import shutil
import subprocess
import sys
import tempfile
from concurrent.futures import ThreadPoolExecutor

HERE = os.path.dirname(os.path.abspath(__file__))
sys.dont_write_bytecode = True
sys.path.insert(0, os.path.join(HERE, '..', 'core-v4-shell', 'aws'))
import prova_design as design  # noqa: E402

COMMIT, UNFINISHED = 'b1b6b9a1', 'lab/rtl-fpga/compilatore-v4/unfinished/part2/compilatore-v4'
NEEDS = [f'lab/rtl-fpga/{d}' for d in ('fase1', 'fase2', 'fase3', 'quota-scambio', 'o8-memorie')]
HAND = {16384: 80, 32768: 96}


def second(nx, ny, every):
    """the rule, row by row: in 1 core out of `every`, each row starts `step` cores before the row above. If the torus is not a multiple of `every`
    the places are too many or too few: the first ones are kept, or the first free cores are added"""
    step = {2: 1, 4: 2, 8: 3}.get(every, 1)
    many, chosen = nx * ny // every, []
    for y in range(ny):
        chosen += [y * nx + x for x in range((-step * y) % every, nx, every)]
    free = iter(sorted(set(range(nx * ny)) - set(chosen)))
    chosen += [next(free) for _ in range(many - len(chosen))]
    return sum(2 ** c for c in chosen[:many])


def its_folder(d):
    """`memory_mask.py` with its neighbours, as they were at that commit, in the empty folder `d`"""
    git = subprocess.run(['git', '-C', design.RADICE, 'archive', COMMIT, UNFINISHED, *NEEDS], stdout=subprocess.PIPE, check=True)
    subprocess.run(['tar', '-x', '-C', d], input=git.stdout, check=True)
    lab = os.path.join(d, 'lab/rtl-fpga')
    shutil.move(os.path.join(d, UNFINISHED), os.path.join(lab, 'compiler'))
    return os.path.join(lab, 'compiler')


def urams(folder):
    """{core: URAMs}: what Yosys makes of the memories of the design left by the fake machine"""
    with tempfile.TemporaryDirectory(prefix='mask-') as t:
        for f in os.listdir(folder):
            shutil.copy(os.path.join(folder, f), t)
        for f in ('hdk/common/shell_stable/design/sh_ddr/sh_ddr.stub.sv', 'hdk/common/shell_stable/design/interfaces/cl_ports.vh'):
            shutil.copy(os.path.join(design.AWS, f), t)
        shutil.copy(design.prova_rapporti.STUB_MMCM, t)        # the generator of the clock of the cores is a primitive of the chip
        files = ' '.join(sorted(f for f in os.listdir(t) if f.endswith(('.sv', '.v'))))
        # up to the memories and no further: no LUTs, which would take most of the time and say nothing here
        script = f'read_slang --threads 1 --keep-hierarchy --blackboxed-module MMCME4_ADV --blackboxed-module BUFG --top fnx_cl_f2 {files}; synth_xilinx -family xcup -run begin:map_ffram; tee -q -o a.json stat -json'
        r = subprocess.run([design.prova_rapporti.YOSYS, '-Q', '-T', '-p', script], cwd=t, capture_output=True, text=True)
        if r.returncode:
            raise RuntimeError(r.stdout[-1500:] + r.stderr[-1500:])
        with open(os.path.join(t, 'a.json'), encoding='utf-8') as f:
            modules = json.load(f)['modules']
    out = {}
    for m, x in modules.items():
        m, n = m.lstrip('\\'), sum(many for kind, many in x['num_cells_by_type'].items() if kind.startswith('URAM288'))
        if m.startswith('fnx4_core$'):
            out[int(re.search(r'g_core\[(\d+)\]', m)[1])] = n
        elif n:
            out[m] = n
    return out


def main():
    bad, lines = [], []

    def say(ok, text):
        lines.append(('ok    ' if ok else 'WRONG ') + text)
        print(lines[-1], flush=True)
        if not ok:
            bad.append(text)
    with tempfile.TemporaryDirectory(prefix='mask-') as d:
        there = its_folder(d)
        code = ('import memory_mask, json; print(json.dumps([[x, y, n, hex(memory_mask.mask(x, y, n))] for x in range(1, 21) for y in range(1, 21) for n in range(1, min(x * y, 9) + 1)]))')
        env = {**os.environ, 'PYTHONDONTWRITEBYTECODE': '1'}
        all_of_them = json.loads(subprocess.run([sys.executable, '-c', code], cwd=there, env=env, capture_output=True, text=True, check=True).stdout)
        printed = subprocess.run([sys.executable, 'memory_mask.py', '--torus', '8x8', '--every', '4'], cwd=there, env=env, capture_output=True, text=True, check=True).stdout.strip()
    wrong = [t for t in all_of_them if int(t[3], 16) != second(*t[:3])]
    say(not wrong, f'{len(all_of_them)} masks, tori from 1 x 1 to 20 x 20, 1 core out of 1 to 9: the second way gives {"the same" if not wrong else wrong[:3]}')
    say(printed == f"2048'h{second(8, 8, 4):x}", f'8 x 8, 1 core out of 4: {printed}')
    straight = sum(1 << c for c in range(64) if c % 4 == 0)         # the fault: the memories one below the other, without the shift of the rows
    jobs = {'8 x 8, 16,384 words': (f'8 8 16384 {second(8, 8, 4):x} 256 lut 5', None), '8 x 8, 32,768 words': (f'8 8 32768 {second(8, 8, 4):x} 256 lut 5', None),
            'fault: the memories one below the other': (f'8 8 16384 {straight:x} 256 lut 5', None),
            'fault: the top does not use the mask': (f'8 8 16384 {second(8, 8, 4):x} 256 lut 5', (design.TOP, '= `FNX4_MEM_MASK', "= '1"))}

    def count(name):
        size, fault = jobs[name]
        folder, whole = design.prepara(size)
        try:
            if fault:
                design.cambia(folder, *fault)
            return urams(folder)
        finally:
            shutil.rmtree(whole, ignore_errors=True)               # made by this test
    with ThreadPoolExecutor(2) as ex:
        found = dict(zip(jobs, ex.map(count, jobs)))
    for name, (size, _f) in jobs.items():
        words, u = int(size.split()[2]), found[name]
        expected = {c: 1 + (words // 16384 if second(8, 8, 4) >> c & 1 else 0) for c in range(64)}
        assert sum(expected.values()) == HAND[words]
        text = f'{name}: {sum(u.values())} URAMs, by hand {HAND[words]}; cores with a memory {sum(v > 1 for v in u.values())}' + ('' if u == expected else ', not those asked')
        if name.startswith('fault'):
            say(u != expected, 'seen, ' + text)
        else:
            say(u == expected, text)
    lines.append('NOT PASSED: ' + '; '.join(bad) if bad else 'the mask is the same in two ways, and the URAMs in the circuit are those of the count by hand')
    print(lines[-1])
    if '--save' in sys.argv[1:]:
        with open(os.path.join(HERE, 'results', 'memory_mask.txt'), 'w', encoding='utf-8') as f:
            f.write('\n'.join(lines) + '\n')
    sys.exit(bool(bad))


if __name__ == '__main__':
    main()
