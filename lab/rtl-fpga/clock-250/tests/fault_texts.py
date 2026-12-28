#!/usr/bin/env python3
"""The text of every fault of the lists that look for exact lines of the circuit is in its file, as many times as the list says. Builds nothing.
   fault_texts.py TREE       TREE: a copy after graft.py, or the repository. A list whose texts are gone would say so only when somebody runs it, hours later."""
import os
import subprocess
import sys

LISTS = {
    'core-v4': """
import guasti4 as G, rtl4, os
for n, g in G.GUASTI.items(): look(n, os.path.join(rtl4.RTL, g[0]), g[1])""",
    'core-v4-shell': """
sys.path.insert(0, '../fase3/banco')
import prove_ponte as P
for n, g in {**{x: g[1:] for x, g in P.test_guasti_cl.GUASTI.items() if g[0] == 'fnx_cl.sv' and x not in P.RISCRITTI}, **P.NUOVI}.items(): look(n, P.PONTE, g[0], g[2] if len(g) > 2 else 1)""",
    'core-v4-shell/..': """
sys.path.insert(0, 'core-v4-shell')
import re, stima_yosys as S
look('stima_yosys LENTA', 'core-v4/rtl/' + S.LENTA[0], S.LENTA[1])
core = 'core-v4/rtl/fnx4_core.sv'
at = open('cl-v4-exchange/bench/mailbox_net.py', encoding='utf-8').read()
look('mailbox_net', core, re.search(r"change\\(new, \\[\\('([^']+)'", at)[1])
at = open('cl-v4-exchange/space.py', encoding='utf-8').read()
found = re.findall(r"PLAIN\\('(\\w+)'(?:, '(\\w+)')?(?:, (?:bits=)?'([^']+)')?\\)", at)
if len(found) != 4: bad.append(f'space.py: {len(found)} texts, not 4')
for name, style, bits in found: look('space.py ' + name, core, f'(* ram_style = "{style or "ultra"}" *) logic {bits or "[63:0]"} {name} [')""",
    'lane-circuit': """
import faults5 as F
for n, g in F.FAULTS.items():
    for a in g[1::2]: look(n, os.path.join(F.RTL5 if g[0].startswith('fnx5') else F.RTL4, g[0]), a)""",
    'cl-v4-exchange': """
import run_faults as F, make_rtl
for f in F.FAULTS: look(f[5], make_rtl.file(f[1]), f[3])
if hasattr(F, 'SLOW'): look(F.SLOW[0], make_rtl.file(F.SLOW[1]), F.SLOW[2])""",
    'f2-exchange-prep/tests': """
import circuit_faults as C, record_replay as R
for n, g in C.all_faults().items():
    for a in g[1::2]: look(n, g[0], a)
for n, g in R.BROKEN.items(): look(n, os.path.join('../..', g[0]), g[1])""",
    'fase3/banco': """
import test_guasti_rtl as T
for n, g in T.GUASTI.items(): look(n, next(p for p in ('../rtl/' + g[0], g[0], '../../n4-memoria/banco-diviso/' + g[0]) if os.path.exists(p)), g[1])""",
}
HEAD = """
import os, sys
sys.path.insert(0, '.')
seen, bad = 0, []
def look(name, path, text, times=1):
    global seen
    seen += 1
    n = open(path, encoding='utf-8').read().count(text)
    if n != times: bad.append(f'{name}: {os.path.basename(path)}: there {n} times, not {times}: {text}')
"""
TAIL = """
print(seen)
print('\\n'.join(bad))
sys.exit(bool(bad) or not seen)"""


def main(tree):
    good = True
    for folder, code in LISTS.items():
        r = subprocess.run([sys.executable, '-c', HEAD + code + TAIL], cwd=os.path.join(os.path.abspath(tree), 'lab', 'rtl-fpga', folder), capture_output=True, text=True, env=dict(os.environ, PYTHONDONTWRITEBYTECODE='1'))
        good &= r.returncode == 0
        n, _, bad = r.stdout.partition('\n')
        print('ok   ' if r.returncode == 0 else 'WRONG', folder, n, 'texts', bad.strip() or r.stderr[-600:])
    return not good


if __name__ == '__main__':
    sys.exit(main(sys.argv[1]) if len(sys.argv) == 2 else __doc__)
