"""The one shape of the small circuit: shape.json, and nothing else. `check` compares it with the parameters of the top that is built (core-v4-shell/rtl/fnx_cl_f2.sv).
Usage: shape.py            prints it and checks it
       shape.py --exports  the variables that the synthesis commands want
       shape.py --header   host/shape.h, for the C program: the machine with the FPGA may have no Python"""
import json
import os
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
LAB = os.path.normpath(os.path.join(HERE, '..'))
with open(os.path.join(HERE, 'shape.json')) as _f:
    SHAPE = json.load(_f)
CONF = {k: SHAPE[k] for k in ('NX', 'NY', 'L', 'DP', 'DT')}                    # what the test benches of the core call `conf`
CORES = SHAPE['NX'] * SHAPE['NY']
MASK = int(SHAPE['MEM_MASK'], 16)
CHOSEN = ('NX', 'NY', 'L', 'W', 'MEM_MASK', 'XF', 'MHZ')                       # what the synthesis chooses; the rest are the defaults of the top


def line(conf, words):
    """how every process says which circuit it has built"""
    return f"SHAPE|{conf['NX']} x {conf['NY']} cores|{conf['L']} stages|DP {conf['DP']}|DT {conf.get('DT', '?')}|{words} words"


RIGHT = line(CONF, '').rsplit('|', 1)[0] + '|'


def differences(top=os.path.join(LAB, 'core-v4-shell', 'rtl', 'fnx_cl_f2.sv')):
    """what in the top is not as in shape.json"""
    text = open(top, encoding='utf-8').read()
    out = [f'{k} is {SHAPE[k]} in shape.json and is not a parameter `int {k} = {SHAPE[k]}` of the top' for k in SHAPE
           if k not in CHOSEN and not re.search(rf'\bparameter int {k} = {SHAPE[k]}\b', text)]
    if MASK >> CORES or not MASK:
        out.append('the mask of the memories names a core that is not there, or none')
    return out


def exports():
    return {'FNX_CORE_X': SHAPE['NX'], 'FNX_CORE_Y': SHAPE['NY'], 'FNX_PAROLE': SHAPE['W'], 'FNX_MASCHERA': f"2048'h{SHAPE['MEM_MASK']}", 'FNX_MHZ': SHAPE['MHZ'],
            'FNX_CODA': SHAPE['XF'], 'FNX_CASSETTA': 'bram',                       # where the mailbox is changes no cycle
            'FNX_STADI': SHAPE['L'], 'FNX_CORSIA': 0}                               # the small machine has no lane


def header():
    names = dict(nx='NX', ny='NY', l='L', dt='DT', cn='CN', w='W', cp='CP', nlot='NLOT', nag='NAG', xf='XF', nrighe='NRIGHE', nrac='NRAC', ncon='NCON', p='P')
    values = ', '.join(f".{k} = {SHAPE[v]}" for k, v in names.items())
    return ('/* Written by ../shape.py --header from shape.json: do not change it here. */\n#ifndef SMALL_CL_SHAPE_H\n#define SMALL_CL_SHAPE_H\n'
            f"#define THE_SHAPE {{{values}}}\nenum {{ THE_MHZ10 = {round(SHAPE['MHZ'] * 10)}, THE_DP = {SHAPE['DP']} }};\n#endif\n")


if __name__ == '__main__':
    if sys.argv[1:] == ['--header']:
        sys.stdout.write(header())
        sys.exit(0)
    if sys.argv[1:] == ['--exports']:
        print('export ' + ' '.join(f'{k}="{v}"' for k, v in exports().items()))
        sys.exit(0)
    bad = differences()
    print('\n'.join(bad) or line(CONF, SHAPE['W']))
    sys.exit(bool(bad))
