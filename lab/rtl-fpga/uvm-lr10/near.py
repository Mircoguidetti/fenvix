"""The chip of trim.py, changed so that the packet logic of each core can stay in the FPGA of that core.

    python near.py CHIP_DIR OUT_DIR        CHIP_DIR/chip.fnx -> OUT_DIR/chip.fnx, OUT_DIR/trim.fnx, OUT_DIR/trim.fnx.removed.txt       then: cycles.sh OUT_DIR ... trim

The partition keeps in one FPGA everything that one output needs in the same cycle, and everything that reads the same memory. Three things made that the whole packet logic:
- the outputs `hr_data` and `hr_head`, a read port over the rings of all agents. Nobody uses it: UVM and the shell read the rings by name (uvm-packets/tb/ports_test.sv, line 1).
  OUT_DIR/chip.fnx is the chip without the lines of these two outputs, and nothing else is different;
- `u_mmio/head`, that each core reads in the cycle in which its result is taken. In trim.fnx each core has its own copy, `u_logic/copy/tN/u_mmio/head`, with the writes of the first
  one, so always the same words. run_early.py wants every copy equal to the first after each cycle, and then leaves it out: the chip does not have it;
- `stop_next`, that needs the errors of every agent as they will be after this cycle. In trim.fnx there is one output for each agent instead, `stop_next_N`, one that says that it is
  still busy, `busy_next_N`, and `stop_next_rest`; stop_next is (one of stop_next_*) or (draining and none of busy_next_*). The engine puts them together (engine_v4.cpp), and
  run_early.py checks the result against stop_next of the chip. On the FPGAs each one says its own bits to the others, where before one had to say the result to all: one trip in both.
"""
import os
import re
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', 'multi-fpga'))
import lane  # noqa: E402, F401  (the folders of the compiler in the path)
import fnx  # noqa: E402

source, out = sys.argv[1:]
os.makedirs(out, exist_ok=True)
FIRST, PORT = 'u_logic/u_mmio/head', ('out hr_data ', 'out hr_head ')
with open(f'{source}/chip.fnx', encoding='utf-8') as h:
    lines = h.readlines()
left = [x for x in lines if not x.startswith(PORT)]
if len(lines) - len(left) != 2:
    sys.exit('the two outputs of the read port are not there')
with open(f'{out}/chip.fnx', 'w', encoding='utf-8') as h:
    h.writelines(left)
del lines, left
subprocess.run([sys.executable, '-B', f'{HERE}/trim.py', f'{out}/chip.fnx', f'{out}/trim.fnx'], check=True)

with open(f'{out}/trim.fnx', encoding='utf-8') as h:
    f = fnx.leggi_testo(h.read())
first, = (i for i, d in f.mems.items() if d['nome'] == FIRST)
late = set()                                                                     # the operations that need a word of FIRST
for i, (op, _w, args, _n) in f.nodi.items():
    if op == 'memr' and args[0] == first or any(a in late for a in args):
        late.add(i)
by_id = dict(f.uscite)
node = lambda i: f.nodi.get(i, ('', 0, [], []))                                  # noqa: E731
zero = lambda i: node(i)[0] == 'const' and list(node(i)[3]) == [0]                # noqa: E731
draining = next(i for i, n, _w in f.ingressi if n == 'draining')
leaves, todo = [], [by_id['stop_next']]
while todo:
    i = todo.pop()
    if node(i)[0] == 'or':
        todo += node(i)[2]
    else:
        leaves.append(i)


def bits(i, op):                                                                 # i is `op`(concat of one bit for each agent, 0): the bits, agent 0 first
    o, _w, a, _n = node(i)
    if o == op and node(a[0])[0] == 'concat' and zero(a[1]):
        return [a for a in reversed(node(a[0])[2])]


stops = [(i, bits(i, 'ne')) for i in leaves if bits(i, 'ne')]
drained = [(i, bits(a, 'eq')) for i in leaves if node(i)[0] == 'and' and draining in node(i)[2] for a in node(i)[2] if bits(a, 'eq')]
if len(stops) != 1 or len(drained) != 1 or len(stops[0][1]) != len(drained[0][1]) or {f.larghezze[i] for i in stops[0][1] + drained[0][1]} != {1}:
    sys.exit('stop_next is not made as this script knows')
rest = [i for i in leaves if i not in (stops[0][0], drained[0][0])]
parts = [(f'{kind}_next_{agent}', i) for kind, x in (('stop', stops), ('busy', drained)) for agent, i in enumerate(x[0][1])]      # agents: mem, mmio, then core 0, 1...
sinks = {}                                                                       # core -> the values that its state takes
for part in (f.regs, f.mems):
    for i, d in part.items():
        m = re.match(r'u_logic/t(\d+)/', d['nome'])
        if m:
            sinks.setdefault(int(m[1]), []).append((d, i))
for name, i in parts:
    agent = int(name.rsplit('_', 1)[1])
    if agent > 1:
        sinks[agent - 2].append(({'nome': name, 'next': i}, name))
new = max([*f.larghezze, *f.nodi]) + 1
extra, memories, swap_next, swap_write = {}, [], {}, {}                          # operation -> its copies, to be written just after it
for core in sorted(sinks):
    wanted = [d['next'] for d, _i in sinks[core] if 'next' in d] + [v for d, _i in sinks[core] for w in d.get('scritture', ()) for v in w]
    cone, todo = set(), [v for v in wanted if v in late]
    while todo:
        i = todo.pop()
        if i not in cone:
            cone.add(i)
            todo += [a for a in f.nodi[i][2] if a in late]
    if not cone:
        continue
    to = {first: new}
    memories.append((new, f'u_logic/copy/t{core}/u_mmio/head'))
    new += 1
    for i in cone:
        to[i], new = new, new + 1
    for i in cone:
        op, w, args, numbers = f.nodi[i]
        extra.setdefault(i, []).append(f'%{to[i]} = {op} {w}' + ''.join(f' %{to.get(a, a)}' for a in args) + ''.join(f' #{n}' for n in numbers) + '\n')
    for d, i in sinks[core]:
        (swap_next if 'next' in d else swap_write)[i] = to
print(f'{len(memories)} copies of {FIRST}, {sum(map(len, extra.values()))} operations more')

tail, joined = [], rest[0]
for i in rest[1:]:
    tail.append(f'%{new} = or 1 %{joined} %{i}\n')
    joined, new = new, new + 1
done = [0, 0]
with open(f'{out}/trim.fnx', encoding='utf-8') as h, open(f'{out}/trim.fnx.new', 'w', encoding='utf-8') as g:
    for line in h:
        x = line.split()
        if x[0] == 'mem' and x[1] == f'%{first}':
            g.write(line)
            for i, name in memories:
                g.write(f'mem %{i} {name} {x[3]} {x[4]} {name}\n')
        elif x[0] == 'next' and int(x[1][1:]) in swap_next:
            i, v = (int(y[1:]) for y in x[1:])
            done[0] += v in swap_next[i]
            g.write(f'next %{i} %{swap_next[i].get(v, v)}\n')
        elif x[0] == 'memw':
            i, *v = (int(y[1:]) for y in x[1:])
            to = swap_write.get(i, {})
            done[1] += any(a in to for a in v)
            g.write('memw ' + ' '.join(f'%{a}' for a in [i, *(to.get(a, a) for a in v)]) + '\n')
            if i == first:
                for j, _name in memories:
                    g.write('memw ' + ' '.join(f'%{a}' for a in [j, *v]) + '\n')
        elif x[:2] == ['out', 'stop_next']:
            g.writelines(f'out {name} %{swap_next.get(name, {}).get(i, i)}\n' for name, i in parts)
            g.write(f'out stop_next_rest %{joined}\n')
        else:
            g.write(line)
            if x[0][0] == '%':
                i = int(x[0][1:])
                g.writelines(extra.get(i, ()))
                if i == by_id['stop_next']:                                      # every leaf is before it
                    g.writelines(tail)
with open(f'{out}/trim.fnx.new', encoding='utf-8') as h:
    fnx.leggi_testo(h.read())                                                    # still a good circuit
os.replace(f'{out}/trim.fnx.new', f'{out}/trim.fnx')
print(f'{done[0]} registers and {done[1]} memory writes of the cores read their own copy; stop_next in {len(parts) + 1} outputs, {len(rest)} other reasons in the last one')
