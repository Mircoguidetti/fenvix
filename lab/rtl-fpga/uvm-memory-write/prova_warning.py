"""The warning of a `full_case` whose selector can come to a value without a branch (deposit_check.py, without_a_branch) when the simulation runs:
chips/timeout.v for 200 cycles, before it gets there, with random writes by name: the values are the ones of the chip, and the wrapper says it
once, on stderr. With chips/chain.v, that has no `full_case`, it says nothing. Usage: venv/bin/python -I prova_warning.py WORK       about 1 minute"""
import os
import re
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
work, wrong = os.path.abspath(sys.argv[1]), 0
os.makedirs(work, exist_ok=True)
for top, times in (('timeout', 1), ('chain', 0)):
    chip, gen, run = os.path.join(HERE, 'chips', f'{top}.v'), os.path.join(work, top), os.path.join(work, f'{top}-run')
    for c in ([os.path.join(HERE, '..', 'g1-g2', 'genera.py'), '--top', top, '--verilog', chip, '--backdoor', '--accetta-rapporto', '--senza-confronto', '-o', gen],
              [os.path.join(HERE, 'random_memory.py'), '--top', top, '--chip', chip, '--gen', gen, '--work', run, '--cycles', '200']):
        r = subprocess.run([sys.executable, '-I', *c], capture_output=True, text=True)
        if r.returncode:
            sys.exit(f'WRONG: {top}: {(r.stdout + r.stderr)[-500:]}')
    said = re.findall(r'^guscio \w+: WARNING, first write from outside \(tb\.\S+\): whole chip: .*full_case.*$', open(os.path.join(run, 'wrapper.err')).read(), re.M)
    wrong += len(said) != times
    print(f'{"ok" if len(said) == times else "WRONG"}: {top}: the values of the chip; warnings {len(said)}, expected {times}: {(said or [""])[0][:200]}')
sys.exit(bool(wrong))
