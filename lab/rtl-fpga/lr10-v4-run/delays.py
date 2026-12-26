"""P5 of docs/rtl-fpga/lr10-v4-run/PIANO.md: some cycles of a run of `run_v4`, from the state that it had there, in the reference machine of the contract, which counts true
cycles, delays of the transport and pauses (`isa-v4/modello_v4.py`; with the lane `corsia-v4/modello_v5.py`).

    python delays.py NAME STATE TRACE END --at K --cycles N --transport longest|over|random [--seed 1]

STATE and END: written by `run_v4 --cycles K` and `--cycles K+N`. TRACE: of the whole run. After the reset the inputs of FnxTop stand still, at 0. Outputs at every cycle and the
state by name at the end have to be those of `run_v4`, whatever the transport. longest: every batch takes the longest exchange that the program tolerates
(`exchange_tolerated` of its report): no pause. over: one cycle more: at least a pause. random: every batch takes from 1 to 3 times the exchange of the program.
"""
import argparse
import json
import os
import sys
import time

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [os.path.join(HERE, '..', 'multi-fpga')]
import lane  # noqa: E402
import modello_v5 as V5  # noqa: E402

sys.path.insert(0, HERE)
from common import read_program, row_of, state_of  # noqa: E402


def main():
    a = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    for n in ('name', 'state', 'trace', 'end'):
        a.add_argument(n)
    a.add_argument('--at', type=int, required=True)
    a.add_argument('--cycles', type=int, required=True)
    a.add_argument('--transport', choices=('longest', 'over', 'random'), required=True)
    a.add_argument('--seed', type=int, default=1)
    x = a.parse_args()
    t0 = time.time()
    doc, words = read_program(x.name)
    with open(x.name + '.report.json', encoding='utf-8') as f:
        tolerated = json.load(f)['exchange_tolerated']
    if doc['isa'] == 5:
        with open(x.name + '.fnxc.bin', 'rb') as f:
            p = V5.Programma(doc, words, f.read())
    else:
        p = lane.MODEL4.Programma(doc, words)
    delay = {'longest': (tolerated, tolerated), 'over': (tolerated + 1, tolerated + 1), 'random': (1, 3 * doc['X'])}[x.transport]
    m = (V5 if doc['isa'] == 5 else lane.MODEL4).Macchina(p, x.seed, ritardo=delay)
    m.avvelena()                                                # every register that should not matter is random
    registers, memories = state_of(doc, x.state)
    m.ripristina(dict(j=x.at, registri=registers, uscite={}, memorie=memories))
    m.scrivi_ingressi_fermi(dict.fromkeys(doc['ingressi'], 0))
    ready = time.time()
    got = m.corsa(x.cycles)
    rows = row_of(x.trace, x.at)
    for k in range(x.at, x.at + x.cycles):
        (at, want), out = next(rows), dict.fromkeys(doc['uscite'], 0)
        for (n, q), v in got[k].items():
            out[n] |= v << 16 * q
        if at != k or out != want:
            sys.exit(f'DIFFERENT, cycle {k}: outputs {[n for n in want if out[n] != want[n]][:4]}')
    registers, memories = state_of(doc, x.end)
    if wrong := [n for n, v in registers.items() if m.leggi_registro(n) != v] + [n for n, v in memories.items() if list(m.leggi_memoria(n)) != v]:
        sys.exit(f'DIFFERENT after cycle {x.at + x.cycles - 1}: {len(wrong)} registers and memories, for example {wrong[:4]}')
    pauses = [g.pause for g in m.fpga]
    print(f'isa {doc["isa"]}, from cycle {x.at}, {x.cycles} cycles, transport {x.transport} {delay} with {doc["X"]} asked and {tolerated} tolerated: values EQUAL; pauses {pauses}; '
          f'{m.n} cycles of the engine, {x.cycles * doc["vcpl"]} without pauses, start and end apart; {ready - t0:.0f} + {time.time() - ready:.0f} s')
    if x.transport != 'random' and any(pauses) != (x.transport == 'over'):
        sys.exit('WRONG: the pauses are not those expected')


if __name__ == '__main__':
    main()
