"""Which memories does the compiled program read one cycle early? A memory that the host writes while the chip is still must not be one of them,
or the chip would use the word it read before the write. Usage: python3 -I early_reads.py CHIP.fnx PROGRAM.fnxp.json
Registers that are in the program and not in the chip hold those reads. Exit 1 if one belongs to the packet logic."""
import json
import re
import sys

chip = {m.group(1) for m in re.finditer(r'^reg %\d+ (\S+) ', open(sys.argv[1]).read(), re.M)}
program = json.load(open(sys.argv[2]))['registri']
extra = [n for n in program if n not in chip]
logic = [n for n in extra if 'u_logic' in n]
print(f'reads done one cycle early: {len(extra)}, of the packet logic: {len(logic)}')
if extra:
    print('  names like', re.sub(r'\d+', 'N', extra[0]).split('/')[-1])
sys.exit(bool(logic))
