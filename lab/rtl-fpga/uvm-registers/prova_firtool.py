"""The names of a chip from FIRRTL (g1-g2/firtool_names.py) on chips/firtool.fir, where firtool gives to a register the name that
another one had: the names are the ones of the Verilog, and the bench with random inputs of random_backdoor.py finds no difference.
Usage: venv/bin/python -I prova_firtool.py --work DIR"""
import argparse
import json
import os
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
RTL = os.path.join(HERE, '..')
FIR = os.path.join(HERE, 'chips', 'firtool.fir')
WANT = {'small/c': 'small_0.c', 'small_0/c': 'small_0_0.c', 'n': 'n', 'time': 'time_0', 'time_0': 'time_0_0', 'reg': 'reg_ext.Memory'}


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--work', required=True, type=os.path.abspath)
    w = ap.parse_args().work
    os.makedirs(w, exist_ok=True)

    def run(*command):
        r = subprocess.run([sys.executable, '-I', *command], capture_output=True, text=True)
        print((r.stdout + r.stderr).strip()[-3000:])
        if r.returncode:
            sys.exit(f'WRONG: {os.path.basename(command[0])} ends with {r.returncode}')
    with open(f'{w}/none.json', 'w') as fh:
        fh.write('[]')
    run(os.path.join(RTL, 'g4', 'fnx_da_firrtl.py'), FIR, f'{w}/none.json', f'{w}/src')
    # a register with an asynchronous reset has no name
    arst = os.path.join(HERE, 'chips', 'rules', 'arst.fir')
    run(os.path.join(RTL, 'g4', 'fnx_da_firrtl.py'), arst, f'{w}/none.json', f'{w}/arst')
    run(os.path.join(RTL, 'g1-g2', 'firtool_names.py'), '--top', 'arst', '--fir', arst, '--fnx', f'{w}/arst/chip.fnx', '-o', f'{w}/arst.json')
    late = json.load(open(f'{w}/arst.json'))
    if late['names'] or late['without'] != ['u/reg']:
        sys.exit(f'WRONG: arst: {late}')
    chip = [f'{w}/src/chip.sv', f'{w}/src/chip.fnx']
    run(os.path.join(RTL, 'g1-g2', 'firtool_names.py'), '--top', 'firtool', '--fir', FIR, '--fnx', chip[1], '-o', f'{w}/names.json')
    run(os.path.join(RTL, 'g1-g2', 'genera.py'), '--top', 'firtool', '--verilog', chip[0], '--fnx', chip[1], '--rapporto', f'{w}/src/rapporto.json',
        '--firtool-names', f'{w}/names.json', '--backdoor', '--accetta-rapporto', '-o', f'{w}/gen')
    got = {x['engine']: x['path'] for x in json.load(open(f'{w}/gen/names_firtool.json'))}
    if got != WANT:
        sys.exit(f'WRONG: the names are {got}')
    run(os.path.join(HERE, 'random_backdoor.py'), '--top', 'firtool', '--chip', chip[0], '--gen', f'{w}/gen', '--work', f'{w}/random')
    print('the names of firtool: 0 wrong')


if __name__ == '__main__':
    main()
