"""compilatore-v4/esegui_grande.py as it is, or, with --reset-low, with the chip always out of reset.

Usage: python random_states.py V4 [--reset-low] CHIP.fnx PROGRAM --tolti PROGRAM.tolti.txt --cicli N --a-caso SEED --ogni K
With a random reset the chip is out of reset about one cycle in six: three low cycles in a row are needed. --reset-low keeps the input at 0
and sets to 1, whenever the registers become random, the ones that count those three cycles (names with _catcher/).
"""
import json
import os
import sys

v4, args = sys.argv[1], sys.argv[2:]
low = args[:1] == ['--reset-low']
args = args[low:]
sys.path.insert(0, os.path.join(v4, 'compilatore-v4'))
import esegui_grande  # noqa: E402

random_value = esegui_grande.a_caso
if low:
    with open(args[1] + '.fnxp.json', encoding='utf-8') as h:
        held = {n: 1 for n in json.load(h)['registri'] if '_catcher/' in n}
    if not held:
        sys.exit('the registers of the reset are not there under the expected name')
    print(f'reset low, {len(held)} registers of the reset at 1', flush=True)
    held['reset'] = 0
    esegui_grande.a_caso = lambda seed, cycle, name, w: held[name] if name in held else random_value(seed, cycle, name, w)   # its workers are forks
sys.argv = [esegui_grande.__file__] + args
esegui_grande.main()
