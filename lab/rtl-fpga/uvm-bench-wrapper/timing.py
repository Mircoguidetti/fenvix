"""Time per cycle of the same bench on the chip in Verilator and on the wrapper. Usage: python3 -I timing.py CHIP_BUILD WRAPPER_BUILD HEX [SHORT LONG]
For 1 and 8 agents, 3 rounds: chip and wrapper one after the other, nothing else on the machine; each stopped by the bench at
SHORT and at LONG cycles (2000 and 12000). Time per cycle = difference of the two processor times / difference of the cycles, so
the start of the program does not count. It is the cost of the wrapper with the engine simulated in C++, never the speed of the engine."""
import os
import re
import resource
import statistics
import subprocess
import sys

chip, wrapper, hexfile = sys.argv[1:4]
lengths = [int(x) for x in sys.argv[4:6]] or [2000, 12000]


def seconds(build, agents, cycles):
    before = resource.getrusage(resource.RUSAGE_CHILDREN)
    r = subprocess.run([f'{build}/obj/Vtb', f'+PROGRAM={hexfile}', f'+AGENTS={agents}', '+verilator+seed+1', f'+MAX_CYCLES={cycles}'],
                       capture_output=True, text=True)
    after = resource.getrusage(resource.RUSAGE_CHILDREN)
    end = re.search(r'\[END\] +stopped at cycle (\d+)', r.stdout)
    if r.returncode or not end or int(end.group(1)) != cycles + 1:
        sys.exit(f'{build}, {agents} agents: did not stop at cycle {cycles + 1}')
    return after.ru_utime + after.ru_stime - before.ru_utime - before.ru_stime


print(f'load before: {os.getloadavg()[0]:.2f}; cycles {lengths[0]} and {lengths[1]}; microseconds of processor per cycle')
for side, file in ((chip, 'chip.txt'), (wrapper, 'wrapper.txt')):
    print(open(f'{side}/{file}').read().strip())
for agents in (1, 8):
    cost = {'chip': [], 'wrapper': []}
    for _round in range(3):
        for name, build in (('chip', chip), ('wrapper', wrapper)):
            a, b = (seconds(build, agents, n) for n in lengths)
            cost[name].append((b - a) / (lengths[1] - lengths[0]) * 1e6)
    m = {k: statistics.median(v) for k, v in cost.items()}
    print(f'agents {agents} | chip {", ".join(f"{x:.0f}" for x in cost["chip"])} median {m["chip"]:.0f} | wrapper '
          f'{", ".join(f"{x:.0f}" for x in cost["wrapper"])} median {m["wrapper"]:.0f} | wrapper / chip {m["wrapper"] / m["chip"]:.1f}', flush=True)
