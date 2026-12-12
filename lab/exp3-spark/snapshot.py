"""Istantanea coerente dell'heap dell'executor (come nell'esperimento 2).
1. heap dump con jcmd (solo oggetti vivi: prima fa un GC completo)
2. SIGSTOP: il processo si ferma, gli oggetti non si spostano
3. copia delle pagine presenti dell'heap (memfd java_heap) da /proc/pid/mem
4. SIGCONT
Uso: python3 -I snapshot.py <pid> <dir>
"""
import os, sys, signal, subprocess, time, struct
pid, d = int(sys.argv[1]), sys.argv[2]
os.makedirs(d, exist_ok=True)
t = time.time()
subprocess.run(["jcmd", str(pid), "GC.heap_dump", f"{d}/dump.hprof"], check=True, capture_output=True)
os.kill(pid, signal.SIGSTOP)
t1 = time.time()
try:
    regs = []
    for l in open(f"/proc/{pid}/maps"):
        if "memfd:java_heap" in l:
            lo, hi = (int(x, 16) for x in l.split()[0].split("-"))
            regs.append((lo, hi))
    pm = open(f"/proc/{pid}/pagemap", "rb", buffering=0)
    mem = open(f"/proc/{pid}/mem", "rb", buffering=0)
    out = open(f"{d}/heap.bin", "wb")
    present = bytearray()
    off = 0; copied = 0
    with open(f"{d}/regions.txt", "w") as rf:
        for lo, hi in regs:
            rf.write(f"{lo} {hi} {off}\n")
            npg = (hi - lo) >> 12
            pm.seek((lo >> 12) * 8); raw = pm.read(npg * 8)
            ent = struct.unpack(f"<{npg}Q", raw)
            for i, e in enumerate(ent):
                p = (e >> 63) & 1
                present.append(p)
                if p:
                    mem.seek(lo + i * 4096); out.seek(off + i * 4096); out.write(mem.read(4096)); copied += 1
            off += hi - lo
    out.truncate(off); out.close()
    open(f"{d}/present_before.bin", "wb").write(bytes(present))
finally:
    os.kill(pid, signal.SIGCONT)
print(f"SNAPSHOT regioni={len(regs)} MBmappati={off>>20} MBcopiati={copied*4096>>20} dump_s={t1-t:.1f} fermo_s={time.time()-t1:.1f}")
