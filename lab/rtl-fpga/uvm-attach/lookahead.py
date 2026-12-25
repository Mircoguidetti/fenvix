"""Adds the output stop_next to a converted chip: 'stop' as it will be after this cycle, if limit and draining stay the same.

Why: the engine gives the outputs of a cycle as they are before the edge, so it would see 'stop' one cycle late and the register with the
errors, which lasts one cycle, would be lost. stop_next is the logic of 'stop' written again, with every register replaced by the value it is about to take.
Usage: python3 lookahead.py FNXIR_DIR IN.fnx OUT.fnx        (FNXIR_DIR: lab/rtl-fpga/fase1/fnxir at the commit of the converter)
Stops with a message if 'stop' depends on a memory, whose next value would need the writes of this cycle.
"""
import sys

sys.path.insert(0, sys.argv[1])
import fnx  # noqa: E402

with open(sys.argv[2], encoding='utf-8') as h:
    f = fnx.leggi_testo(h.read())
root = dict(f.uscite)['stop']
inputs = {i: n for i, n, _w in f.ingressi}
cone, todo, registers = set(), [root], set()
while todo:
    i = todo.pop()
    if i in cone:
        continue
    cone.add(i)
    if i in f.regs:
        registers.add(i)
    elif i in inputs:
        if inputs[i] not in ('limit', 'draining'):
            sys.exit(f'stop depends on the input {inputs[i]}')
    elif f.nodi[i][0] == 'memr':
        sys.exit("stop depends on a memory: stop_next cannot be written")
    else:
        todo += f.nodi[i][2]
new, copied = {}, 0
for i in list(f.nodi):                      # already in topological order
    if i in cone:
        op, w, args, numbers = f.nodi[i]
        new[i] = f.op(op, w, [f.regs[a]['next'] if a in f.regs else new.get(a, a) for a in args], numbers)
        copied += 1
f.uscita('stop_next', f.regs[root]['next'] if root in f.regs else new[root])
with open(sys.argv[3], 'w', encoding='utf-8') as h:
    h.write(f.testo())
print(f'stop_next: {copied} operations more, {len(registers)} registers seen one cycle ahead, no memory')
