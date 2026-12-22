"""Firmware binario -> righe esadecimali da 32 bit little endian per $readmemh (come g0-u0/guscio/prepara_pico.py).
Uso: python3 -I esadecimale.py firmware.bin firmware.hex"""
import sys

fw = open(sys.argv[1], 'rb').read()
fw += b'\0' * (-len(fw) % 4)
with open(sys.argv[2], 'w') as f:
    for i in range(0, len(fw), 4):
        f.write(f'{int.from_bytes(fw[i:i + 4], "little"):08x}\n')
