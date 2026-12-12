"""Legge da /proc/pid/pagemap quali pagine dell'heap sono in RAM (processo fermo).
Uso: python3 -I pagemap.py <pid> <snapshot_dir> <file_uscita>
Scrive un byte per pagina, nello stesso ordine di regions.txt: 1 = in RAM, 0 = no.
"""
import os, sys, signal, struct
pid, d, outp = int(sys.argv[1]), sys.argv[2], sys.argv[3]
regs = [tuple(map(int, l.split())) for l in open(f"{d}/regions.txt")]
os.kill(pid, signal.SIGSTOP)
try:
    cur = {}
    for l in open(f"/proc/{pid}/maps"):
        if "memfd:java_heap" in l:
            lo, hi = (int(x, 16) for x in l.split()[0].split("-")); cur[lo] = hi
    pm = open(f"/proc/{pid}/pagemap", "rb", buffering=0)
    res = bytearray(); changed = 0
    for lo, hi, off in regs:
        if cur.get(lo) != hi: changed += 1
        npg = (hi - lo) >> 12
        pm.seek((lo >> 12) * 8)
        ent = struct.unpack(f"<{npg}Q", pm.read(npg * 8))
        res += bytes((e >> 63) & 1 for e in ent)
finally:
    os.kill(pid, signal.SIGCONT)
open(outp, "wb").write(bytes(res))
print(f"PAGEMAP pagine={len(res)} in_RAM={sum(res)} regioni_cambiate={changed}")
