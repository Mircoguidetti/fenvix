#!/usr/bin/env python3
# Lancia un comando e stampa il tempo di orologio e la memoria massima (RSS) del figlio più grande, da getrusage.
# Uso: python3 -I memoria.py COMANDO ARG...   (il codice di uscita è quello del comando)
import resource, subprocess, sys, time
t0 = time.time()
rc = subprocess.call(sys.argv[1:])
r = resource.getrusage(resource.RUSAGE_CHILDREN)
print(f"MEMORIA: uscita {rc}, {time.time() - t0:.1f} s, massimo RSS {r.ru_maxrss / 1024:.0f} MiB", file=sys.stderr)
sys.exit(rc)
