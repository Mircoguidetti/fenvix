"""P3b of docs/rtl-fpga/lr10-v4-run/PIANO.md: some cycles of a run of `run_v4`, from the state that it had there, against the interpreter of the chip (FNX-IR), which
knows nothing of the compiler or of the engine.

    python chip_window.py CHIP.fnx NAME WORDS.hex STATE TRACE MARKS END --at K [--cycles 50]

STATE, END: written by `run_v4 --cycles K` and `--cycles K+cycles`. TRACE, MARKS: of a run that goes on for longer. At every cycle the outputs are compared with TRACE, and the marks of all the registers
with MARKS; those of the memories where MARKS has them (every 100 cycles): the window has to hold one. At the end every register and memory by name is compared with END. The registers that the compiler has removed start from 0: no output
and no other register depends on them. The early reads that the compiler has added (`anticipa/...`) are not in the chip: a program that has them, as the 6-core one, has
other marks, so its registers are compared by name at the end only. The programs of lr10 have none.
"""
import argparse
import os
import sys
import time

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [os.path.join(HERE, '..', 'multi-fpga')]
import lane  # noqa: E402, F401  (it puts every other folder in the path)
import fnx  # noqa: E402
import interprete  # noqa: E402

sys.path.insert(0, HERE)
from common import Marks, marks_from, read_program, row_of, state_of, stimulus  # noqa: E402


def main():
    a = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    for n in ('chip', 'name', 'words', 'state', 'trace', 'marks', 'end'):
        a.add_argument(n)
    a.add_argument('--at', type=int, required=True)
    a.add_argument('--cycles', type=int, default=50)
    x = a.parse_args()
    t0 = time.time()
    doc = read_program(x.name, words=False)
    registers, memories = state_of(doc, x.state)
    with open(x.chip, encoding='utf-8') as f:
        chip = fnx.leggi_testo(f.read())
    it, R, M = interprete.Interprete(chip, 'tabella'), {d['nome']: i for i, d in chip.regs.items()}, {d['nome']: i for i, d in chip.mems.items()}
    early = [n for n in registers if n.startswith('anticipa/')]
    for n in early:
        del registers[n]
    if unknown := [n for n in registers if n not in R] + [n for n in memories if n not in M]:
        sys.exit(f'the program has state that the chip does not have: {unknown[:4]}')
    for n, i in R.items():
        it.R[i] = registers.get(n, 0)
    for n, v in memories.items():
        it.M[M[n]][:] = v
    inputs, m, rows, marks, changed, looked = stimulus(x.words), Marks(doc), row_of(x.trace, x.at), marks_from(x.marks, x.at), set(), 0
    for k in range(x.at, x.at + x.cycles):
        it.imposta(inputs(k))
        out = dict(it.valuta())
        it.fronte()
        (at, want), (also, of_registers, of_memories) = next(rows), next(marks)
        if (at, also) != (k, k):
            sys.exit(f'no cycle {k} in the trace or in the marks')
        if wrong := [n for n in want if out[n] != want[n]]:
            sys.exit(f'DIFFERENT, cycle {k}: outputs {wrong[:4]}')
        now = {n: it.R[R[n]] for n in registers}
        if not early and m.of_registers(now) != of_registers:
            sys.exit(f'DIFFERENT, cycle {k}: registers')
        changed |= {n for n, v in now.items() if v != registers[n]}
        if of_memories:
            looked += 1
            if m.of_memories({n: it.M[M[n]] for n in memories}) != of_memories:
                sys.exit(f'DIFFERENT, cycle {k}: memories')
    last, of_end = state_of(doc, x.end)
    if wrong := [n for n, v in now.items() if last[n] != v] + [n for n, v in of_end.items() if list(it.M[M[n]]) != v]:
        sys.exit(f'DIFFERENT after cycle {x.at + x.cycles - 1}: {len(wrong)} registers and memories, for example {wrong[:4]}')
    if not looked or not changed:
        sys.exit('nothing changes in this window, or it holds no mark of the memories')
    print(f'EQUAL to the interpreter from cycle {x.at}, {x.cycles} cycles: outputs at each one, {len(registers)} registers '
          f'{f"by name at the end ({len(early)} early reads apart)" if early else "with their marks at each one and by name at the end"} ({len(changed)} change), marks of {len(memories)} memories '
          f'{looked} times and by name at the end ({sum(list(it.M[M[n]]) != v for n, v in memories.items())} change); {time.time() - t0:.0f} s')


if __name__ == '__main__':
    main()
