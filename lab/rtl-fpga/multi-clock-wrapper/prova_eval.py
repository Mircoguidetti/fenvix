"""C++ benches (verilator --exe) on chips/both.v, the chip against the wrapper: the lines are the same, or the wrapper stops and the lines up
to there are the same. `both`: the reset and the input change in an eval of their own, with and without time: equal up to the end. `stuck`:
the reset falls in the eval of an edge and the time never goes on (the reviews of the code, round 1): a stop, never another value.
Usage: python3 -I prova_eval.py NEW_FOLDER [both|stuck]"""
import os
import subprocess
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import common as K  # noqa: E402

BENCH = r'''#include "Vboth.h"
#include "verilated.h"
#include <cstdio>
#include <cstdlib>
int main(int argc, char **argv) {       // seed, 1: the time goes on, 1: the reset changes with the edge
    VerilatedContext c; c.commandArgs(argc, argv); Vboth t(&c);
    srand(atoi(argv[1])); int time = atoi(argv[2]), with_edge = atoi(argv[3]);
    t.clk = 0; t.rst_n = 0; t.d = 3; t.eval();
    for (int i = 0; i < 400; i++) {
        if (time) c.timeInc(5);
        t.d = rand(); if (!(rand() % 4) && !with_edge) t.rst_n = rand() % 4 != 0;
        t.eval();
        if (time) c.timeInc(5);
        t.clk = !t.clk; if (with_edge && i > 5 && !(rand() % 4)) t.rst_n = !t.rst_n;
        t.eval();
        printf("%d %d %d %d %d %d\n", i, t.clk, t.rst_n, t.q, t.s, t.n); fflush(stdout);
    }
    t.final();
}
'''


def main(folder, only=''):
    chip = os.path.join(K.HERE, 'chips', 'both.v')
    g = os.path.join(folder, 'g')
    rc, out = K.generate(g, 'both', [chip], ['clk=2'], ['--cicli-confronto', '1000'])
    if rc:
        print('WRONG: no wrapper: ' + out[-600:])
        return 1
    cpp = os.path.join(folder, 'main.cpp')
    with open(cpp, 'w') as fh:
        fh.write(BENCH)
    for x, files in ('c', [chip]), ('w', [os.path.join(g, 'guscio_both.sv'), os.path.join(g, 'guscio_both.cpp'), *K.objects(os.path.join(folder, 'common'))]):
        r = subprocess.run([K.VERILATOR, '--cc', '--exe', '--build', '-Wno-fatal', '--top-module', 'both', '-CFLAGS', f'-I{K.G12} -std=c++17 -O0', '-Mdir',
                            os.path.join(folder, x), *files, cpp], capture_output=True, text=True)
        if r.returncode:
            print('WRONG: does not build: ' + (r.stdout + r.stderr)[-600:])
            return 1
    bad = 0
    for name, with_edge in ('both', 0), ('stuck', 1):
        for time in (0, 1) if not only or only == name else ():
            for seed in range(1, 6):
                a, b = (subprocess.run([os.path.join(folder, x, 'Vboth'), str(seed), str(time), str(with_edge)], capture_output=True, text=True) for x in 'cw')
                rows, got = ([x for x in y.stdout.split('\n') if x[:1].isdigit()] for y in (a, b))
                stop = 'changes with `=` at the same instant' in b.stdout + b.stderr
                same = got == rows[:len(got)] and len(rows) == 400 and (stop if with_edge else len(got) == 400 and not b.returncode)
                bad += not same
                print(f'{"ok" if same else "WRONG"} {name} seed {seed}, time {"goes on" if time else "stands still"}: {len(got)} of {len(rows)} lines'
                      f'{", then a stop" if stop else ""}')
    return int(bad > 0)


if __name__ == '__main__':
    K.main(main)
