"""Which memories does the compiled program read one cycle early? A memory that the host writes while the chip is still must not be one of them,
or the chip would use the word it read before the write. Usage: python3 early_reads.py FNXIR_DIR WORK_DIR/chip.fnx        (WORK_DIR: prog.lavoro, left by the compiler)
Each early read is a register anticipa/N whose next value is a read of a memory, sometimes behind muxes. Exit 1 if one is not understood or its memory belongs to the packet logic."""
import collections
import sys

sys.path.insert(0, sys.argv[1])
import fnx  # noqa: E402

f = fnx.leggi_testo(open(sys.argv[2], encoding='utf-8').read())
found, bad = collections.Counter(), []
for r in f.regs.values():
    if not r['nome'].startswith('anticipa/'):
        continue
    todo, memories = [r['next']], set()
    while todo:
        i = todo.pop()
        if i not in f.nodi:                 # the other arm of a mux: a word being written, from a register or an input
            continue
        op, _w, args, _n = f.nodi[i]
        if op == 'mux':
            todo += args[1:]
        elif op == 'memr':
            memories.add(f.mems[args[0]]['nome'])
    if not memories:
        bad.append(r['nome'] + ' is not the read of a memory')
    found['early'] += 1
    found['logic'] += any('u_logic' in m for m in memories)
print(f"reads done one cycle early: {found['early']}, of the packet logic: {found['logic']}")
if not any('u_logic' in m['nome'] for m in f.mems.values()):
    bad.append('no memory of the packet logic in this program')
if not found['early']:
    bad.append('no early read: this is not the file that the compiler leaves in WORK_DIR')
print(*bad[:5], sep='\n', end='')
sys.exit(bool(bad or found['logic']))
