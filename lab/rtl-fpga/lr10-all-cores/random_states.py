"""compilatore-v4/esegui_grande.py as it is, but the inputs named with --low stay 0 instead of random.

Usage: python random_states.py V4 --low reset [--low NAME] CHIP.fnx PROGRAM --tolti PROGRAM.tolti.txt --cicli N --a-caso SEED --ogni K
With a random reset lr10 is out of reset about one cycle in six (three low cycles in a row are needed); with it low, always.
"""
import os
import sys

v4, args = sys.argv[1], sys.argv[2:]
low = set()
while args[:1] == ['--low']:
    low.add(args[1])
    args = args[2:]
sys.path.insert(0, os.path.join(v4, 'compilatore-v4'))
import esegui_grande  # noqa: E402

random_value = esegui_grande.a_caso
esegui_grande.a_caso = lambda seed, cycle, name, w: 0 if name in low else random_value(seed, cycle, name, w)   # its workers are forks
sys.argv = [esegui_grande.__file__] + args
print(f'inputs kept low: {sorted(low)}', flush=True)
esegui_grande.main()
