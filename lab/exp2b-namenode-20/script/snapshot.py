#!/usr/bin/env python3
"""Istantanea coerente della NameNode: istogramma, heap dump (con GC completo), poi SIGSTOP,
copia della memoria vera dell'heap (memfd java_heap) da /proc/pid/mem, poi SIGCONT.
Uso: snapshot.py <pid> <outdir>"""
import json, os, signal, subprocess, sys
pid, out = int(sys.argv[1]), sys.argv[2]
os.makedirs(out, exist_ok=True)
subprocess.run(["jcmd", str(pid), "GC.class_histogram"], stdout=open(out + "/histo.txt", "w"), check=True)
hp = out + "/heap.hprof"
if os.path.exists(hp): os.remove(hp)
subprocess.run(["jcmd", str(pid), "GC.heap_dump", hp], check=True, stdout=subprocess.DEVNULL)
os.kill(pid, signal.SIGSTOP)
try:
    ranges = []
    with open("/proc/%d/maps" % pid) as f:
        for l in f:
            if "java_heap" in l:
                a, b = [int(x, 16) for x in l.split()[0].split("-")]
                ranges.append([a, b])
    off = 0; meta = []
    with open("/proc/%d/mem" % pid, "rb", 0) as m, open(out + "/heap.mem", "wb") as w:
        for a, b in ranges:
            m.seek(a); n = b - a; done = 0
            while done < n:
                chunk = m.read(min(64 << 20, n - done)); w.write(chunk); done += len(chunk)
            meta.append([a, b, off]); off += n
    json.dump(meta, open(out + "/heap.mem.json", "w"))
finally:
    os.kill(pid, signal.SIGCONT)
print("ranges=%d bytes=%d" % (len(meta), off))
