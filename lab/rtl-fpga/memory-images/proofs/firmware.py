"""The two images of the PicoRV32 proof, made from the firmware of phase 1 (../../fase1/banco/firmware, not changed).

A is that program. B is the same with another number to start from, so it writes another result, and another first instruction, so the word read at
cycle 0 is another one: two firmwares with the same start would not show a register that keeps the value of the image before."""
import os
import shutil
import subprocess


def build(source, folder):
    """{'A': path, 'B': path}: files for $readmemh, one word of 32 bits a line"""
    out = {}
    for x, changes in (('A', ()), ('B', (('start.S', '    li x1, 0\n', '    li x1, 1\n'), ('main.c', 'unsigned int x = 12345;', 'unsigned int x = 54321;')))):
        here = os.path.join(folder, x)
        shutil.copytree(source, here)
        for name, old, new in changes:
            with open(os.path.join(here, name), encoding='utf-8') as h:
                text = h.read()
            assert text.count(old) == 1, (name, old)
            with open(os.path.join(here, name), 'w', encoding='utf-8') as h:
                h.write(text.replace(old, new))
        subprocess.run(['bash', os.path.join(here, 'compila.sh'), os.path.join(here, 'build')], check=True, capture_output=True)
        with open(os.path.join(here, 'build', 'firmware.bin'), 'rb') as h:
            data = h.read()
        data += bytes(-len(data) % 4)
        out[x] = os.path.join(here, 'firmware.hex')
        with open(out[x], 'w', encoding='utf-8') as h:
            h.write(''.join(f'{int.from_bytes(data[i:i + 4], "little"):08x}\n' for i in range(0, len(data), 4)))
    return out
