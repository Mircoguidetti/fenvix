"""The 64 KiB memory of the program at the end of a run of the model against the published chip: same fingerprint of the contents?

Usage: python3 -I check_memory.py PROGRAM STATE COUNT.log N WORDS.hex
PROGRAM: name given to compila4.py. STATE: written by run_model --state at the end. COUNT.log: output of count_cycles.sh, with the
fingerprint (FNV-1a of the 8,192 words) that n4-memoria/a4/SimRAMLoadHex.sv prints for mt-mm_N. WORDS.hex: the program loaded.
It also counts the words that are no longer those loaded. circt-verilog reverses the indexes of memories: word j is entry 8191 - j.
"""
import json
import re
import sys

program, state, log, n, words = sys.argv[1:]
with open(program + '.fnxp.json', encoding='utf-8') as h:
    doc = json.load(h)
with open(state, 'rb') as h:
    data = h.read()
size = {k: [2 * ((d['w'] + 15) // 16) * d.get('profondita', 1) for d in doc[k].values()] for k in ('registri', 'uscite', 'memorie')}
if sum(map(sum, size.values())) != len(data):
    sys.exit('the state file is not of this program')
name = 'harness/mem/srams/mem/storage'
i = list(doc['memorie']).index(name)
start = sum(size['registri']) + sum(size['uscite']) + sum(size['memorie'][:i])
found = [int.from_bytes(data[start + 8 * j:start + 8 * j + 8], 'little') for j in range(8192)][::-1]
hash_ = 0xcbf29ce484222325
for v in found:
    hash_ = ((hash_ ^ v) * 0x100000001b3) % 2 ** 64
text = open(log, encoding='utf-8').read()
part = re.search(rf'mt-mm_{n}\n(.*?)(?=\n==|\Z)', text, re.S)
expected = re.search(r'impronta_64KiB ([0-9a-f]{16})', part.group(1)).group(1)
loaded = [int(x, 16) for x in open(words, encoding='ascii').read().split()]
changed = sum(a != b for a, b in zip(found, loaded, strict=True))
if f'{hash_:016x}' != expected:
    sys.exit(f'DIFFERENT memory: model {hash_:016x}, published chip {expected}')
print(f'EQUAL memory: fingerprint {expected}, 8192 words, {changed} changed by the program')
