"""Takes away from a chip the state that neither its outputs nor UVM need. UVM reads the packet logic (`u_logic/...`) by name, through no output of the chip.

    python trim.py CHIP.fnx OUT.fnx        -> OUT.fnx, OUT.fnx.removed.txt (one name for each line)

It is `morti.togli` of the compiler, with every register and memory of the packet logic watched: what decides their next value stays too, whatever part of the chip it is in.
The programs already measured on lr10 (2,064 and 2,228 cycles) are without that state; keeping all of it makes one FPGA receive the routers of the whole chip.
OUT.fnx is compiled with --keep-dead-state, so nothing else goes away, and the program is checked against CHIP.fnx, the whole chip (run_early.py --trimmed).
"""
import os
import sys

chip, out = sys.argv[1:]
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'multi-fpga'))
import lane  # noqa: E402, F401  (the folders of the compiler in the path)
import fnx  # noqa: E402
import morti  # noqa: E402

LOGIC = 'u_logic/'
with open(chip, encoding='utf-8') as h:
    f = fnx.leggi_testo(h.read())
names = [d['nome'] for part in (f.regs, f.mems) for d in part.values()]
g, removed = morti.togli(f, [n for n in names if n.startswith(LOGIC)])
if any(n.startswith(LOGIC) for n in removed) or len(set(names)) != len(names):
    sys.exit('state of the packet logic taken away, or a name twice')
with open(out + '.new', 'w', encoding='utf-8') as h:
    h.write(g.testo())
with open(out + '.removed.txt', 'w', encoding='utf-8') as h:
    h.write('\n'.join(removed))
os.replace(out + '.new', out)
print(f'{len(names)} registers and memories, {sum(n.startswith(LOGIC) for n in names)} of the packet logic; removed {len(removed)}; operations {len(f.nodi)} -> {len(g.nodi)}')
