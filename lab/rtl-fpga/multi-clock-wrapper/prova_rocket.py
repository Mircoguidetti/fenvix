"""Test 5 on the small Rocket with its original asynchronous resets: uvm-registers/random_backdoor.py (writes and reads by name, random inputs,
the chip and the wrapper) with the wrapper that genera.py makes from the FNX-IR v2 (rocket_v2.py). random_backdoor.py takes the name of the
clock from TOP.fnx, which for version 2 is the engine's own: here it gets a copy of the folder with the port's name in that line.
Usage: python3 -I prova_rocket.py NEW_FOLDER CHIP.sv GEN [cycles]"""
import os
import re
import shutil
import subprocess
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import common as K  # noqa: E402

TOP = 'FnxRocketPorte'
ASYNCHRONOUS = 3


def main(folder, chip, gen, cycles='1000'):
    g = os.path.join(folder, 'gen')
    shutil.copytree(gen, g)
    p = os.path.join(g, TOP + '.fnx')
    text, n = re.subn(r'(?m)^clock fnx_clock_base$', 'clock clock', open(p).read())
    assert n == 1, 'the line of the clock'
    with open(p, 'w') as fh:
        fh.write(text)
    late = [d.split('"')[1] for d in re.findall(r'\{\d+, "[^"]+", \d+, RESET_\d+\}', open(os.path.join(g, f'guscio_{TOP}.cpp')).read())]
    names = open(os.path.join(g, f'names_{TOP}.json')).read()
    r = subprocess.run([K.PYTHON, '-I', os.path.join(K.HERE, '..', 'uvm-registers', 'random_backdoor.py'), '--top', TOP, '--chip', chip, '--gen', g,
                        '--work', os.path.join(folder, 'work'), '--cycles', cycles], capture_output=True, text=True)
    print((r.stdout + r.stderr)[-1500:])
    good = not r.returncode and len(late) == ASYNCHRONOUS and all(f'"{x}"' in names for x in late)
    print(f'{"ok" if good else "WRONG"}: exit {r.returncode}; registers with an asynchronous reset, by name: {late}')
    print('total: 1')
    return int(not good)


if __name__ == '__main__':
    K.main(main)
