#!/usr/bin/env python3
"""The two forms of the core with 5 stages that are waiting for a synthesis. It prints them and checks them: no command here calls AWS.
   forms.py            the lines `export` for lancia.sh, without the commit and the frequency, which are decided with the launch
   forms.py --check    also the folder that Vivado would read, with the real kit and Yosys (core-v4-shell/aws/prova_design.py): rc 1 if it is not that form. About 3 minutes
324 cores: without the lane. 306 cores: grid, mask and parameters only. It is the one with the lane, 18 columns and 17 rows like the programs of multi-fpga, and `lancia.sh` cannot ask for the lane yet: FNX4_LANE in fnx4_sizes.vh stays 0.
Both have 18 columns: with the node of the torus of today the slowest path would be there (6.71 ns estimated, the core 5.42), so a line is `ready` only when fase3/rtl/fnx_nodo.sv is the new one (graft.py)."""
import os
import subprocess
import sys
from concurrent.futures import ThreadPoolExecutor

HERE = os.path.dirname(os.path.abspath(__file__))
LAB = os.path.normpath(os.path.join(HERE, '..'))
sys.dont_write_bytecode = True
sys.path[:0] = [os.path.join(LAB, 'compilatore-v4')]
import memory_mask  # noqa: E402

STAGES, WORDS, EVERY, QUEUE, MAILBOX = 5, 32768, 4, 256, 'lut'
FORMS = {'324 cores': (18, 18), '306 cores (grid, mask and parameters only)': (18, 17)}


def waits_for(nx, name):
    """why this form must not be synthesized yet"""
    with open(os.path.join(HERE, 'rtl', 'fnx_nodo.sv'), 'rb') as f, open(os.path.join(LAB, 'fase3', 'rtl', 'fnx_nodo.sv'), 'rb') as g:
        old_node = nx & (nx - 1) != 0 and f.read() != g.read()
    return ['the new node of the torus is not in the circuit yet (clock-250/graft.py)'] * old_node + ['the launch commands do not switch the lane on yet (FNX4_LANE stays 0): it would be built without it'] * ('306' in name)


def main():
    ask, bad = [], False
    for name, (nx, ny) in FORMS.items():
        mask = memory_mask.mask(nx, ny, EVERY)
        assert mask.bit_count() == nx * ny // EVERY and mask >> (nx * ny) == 0, name
        wait = waits_for(nx, name)
        print(f'{name}, {"NOT READY, do not launch it: " + "; ".join(wait) if wait else "ready"}: {mask.bit_count()} with their memory of {WORDS} words, {nx * ny + mask.bit_count() * WORDS // 16384} URAMs\n'
              f'  export FNX_CORE_X={nx} FNX_CORE_Y={ny} FNX_PAROLE={WORDS} FNX_MASCHERA="2048\'h{mask:x}" FNX_CODA={QUEUE} FNX_CASSETTA={MAILBOX} FNX_STADI={STAGES}')
        ask.append(f'{nx} {ny} {WORDS} {mask:x} {QUEUE} {MAILBOX} {STAGES}')
    if sys.argv[1:] == ['--check']:
        run = lambda size: subprocess.run([sys.executable, os.path.join(LAB, 'core-v4-shell', 'aws', 'prova_design.py'), '--taglia', size], capture_output=True, text=True)
        with ThreadPoolExecutor(2) as ex:
            for size, r in zip(ask, ex.map(run, ask)):
                bad |= r.returncode != 0
                print('ok   ' if r.returncode == 0 else 'WRONG', (r.stdout.strip() or r.stderr[-800:]))
    elif sys.argv[1:]:
        sys.exit(__doc__)
    return bad


if __name__ == '__main__':
    sys.exit(main())
