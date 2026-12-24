"""Builds traffic.hex: 64-bit words for $readmemh. Usage: python3 -I make_hex.py OUT.hex CORES LAPS
Needs clang with riscv64, ld.lld and llvm-objcopy."""
import os
import struct
import subprocess
import sys
import tempfile

here = os.path.dirname(os.path.abspath(__file__))
out, cores, laps = sys.argv[1], int(sys.argv[2]), int(sys.argv[3])
if not 1 <= cores <= 126 or laps < 2:
    sys.exit('cores must be 1-126 (results fit in the first KiB of mmio) and laps at least 2: private data is read back from the second lap on')
with tempfile.TemporaryDirectory() as d:
    subprocess.run(['clang', '--target=riscv64', '-march=rv64ima', '-mno-relax', '-c', f'{here}/traffic.S', '-o', f'{d}/t.o'], check=True)
    subprocess.run(['ld.lld', '-Ttext=0x80000000', '-e', '_start', f'{d}/t.o', '-o', f'{d}/t.elf'], check=True)
    subprocess.run(['llvm-objcopy', '-O', 'binary', '-j', '.text', f'{d}/t.elf', f'{d}/t.bin'], check=True)
    code = open(f'{d}/t.bin', 'rb').read()
if len(code) > 0xfc0:
    sys.exit(f'code is {len(code)} bytes, the limit is {0xfc0}')
image = code.ljust(0xfc0, b'\0') + struct.pack('<QQ', cores, laps)
image = image.ljust(8192 * 8, b'\0')   # 64 KiB, the size Parendi's own bench can also load; the rest starts at 0
with open(out, 'w') as f:
    f.writelines(f'{w:016x}\n' for (w,) in struct.iter_unpack('<Q', image))
print(f'{out}: code {len(code)} bytes, cores {cores}, laps {laps}')
