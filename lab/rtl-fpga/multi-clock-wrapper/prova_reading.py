"""Test 7, the fast reading of the state: the random comparison of genera.py gives the same result with the confronto_casuale.py of another
folder (the one before this work) and with this one, also with every reading checked against a whole one (CHECK = 1); and a chip whose
FNX-IR has a fault stops at the same cycle with the same message. Usage: python3 -I prova_reading.py NEW_FOLDER BASE/lab/rtl-fpga/g1-g2 [cycles]"""
import concurrent.futures as cf
import json
import os
import subprocess
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import common as K  # noqa: E402

UVM = os.path.join(K.HERE, '..', 'uvm-registers', 'chips')
CHIPS = [('picorv32', os.path.join(K.TOOLS, 'src-picorv32', 'picorv32.v')), ('dev', os.path.join(UVM, 'dev.v')), ('c2', os.path.join(UVM, 'c2.sv')),
         ('c1', os.path.join(UVM, 'c1.v'))]
ONE = r'''
import json, os, sys, time
folder, check, fault, top, file, cycles = sys.argv[1:]
sys.path.insert(0, folder)
import genera as G
f, _r = G.PR.fnx_e_rapporto([file], top)
if int(check): G.CC.ModelloVerilator.CHECK = int(check)
if int(fault):      # a register that keeps its value: the comparison of the states has to see it
    q = max(f.regs, key=lambda q: (f.regs[q]['larghezza'] > 3, -q)); f.regs[q]['next'] = q
t = time.time()
try: got = str(G.CC.confronta([file], top, f, None, int(cycles)))
except G.CC.ErroreConfronto as e: got = 'stop: ' + str(e)
print('GOT ' + json.dumps([got, round(time.time() - t, 1)]))
'''


def main(folder, base, cycles='1500'):
    bad = 0
    jobs = [(top, file, fault) for top, file in CHIPS for fault in (0, 1)]

    def one(job):
        top, file, fault = job
        got = []
        for g, check in ((base, 0), (K.G12, 0), (K.G12, 1)):
            r = subprocess.run([K.PYTHON, '-I', '-c', ONE, os.path.abspath(g), str(check), str(fault), top, file, cycles], capture_output=True, text=True)
            row = [x for x in r.stdout.split('\n') if x.startswith('GOT ')]
            got.append(json.loads(row[0][4:]) if row else ['no result: ' + r.stderr[-400:], 0])
        same = got[0][0] == got[1][0] == got[2][0] and got[0][0].startswith('stop: ') == bool(fault) and 'no result' not in got[0][0]
        return f'{"ok" if same else "WRONG"} {top}{" with a fault" if fault else ""}: before {got[0][1]} s, now {got[1][1]} s; {got[0][0][:150]}' + \
            ('' if same else f' / {got[1][0][:300]} / {got[2][0][:300]}')
    with cf.ThreadPoolExecutor(2) as pool:
        for x in pool.map(one, jobs):
            print(x, flush=True)
            bad += x.startswith('WRONG')
    print(f'total: {len(jobs)}, {bad} wrong')
    return int(bad > 0)


if __name__ == '__main__':
    K.main(main)
