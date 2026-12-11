#!/usr/bin/env python3
# Keeps a free-memory reserve inside a cgroup v1 so page-ins don't trigger direct reclaim
# in the application threads. When free headroom (limit - usage) drops below LOW, it briefly
# lowers the limit by RESERVE: the kernel reclaims (compresses) in THIS process's context,
# then the limit is restored, leaving RESERVE free for the app.
import sys, time, os
cg, limit_mb = sys.argv[1], int(sys.argv[2])
LOW = int(os.environ.get("HR_LOW_MB", "32")) << 20
RESERVE = int(os.environ.get("HR_RESERVE_MB", "128")) << 20
L = limit_mb << 20
log = open(sys.argv[3], "w")
n = 0
while os.path.isdir(cg):
    try:
        u = int(open(f"{cg}/memory.usage_in_bytes").read())
    except Exception:
        break
    if L - u < LOW:
        t = time.time()
        try:
            open(f"{cg}/memory.limit_in_bytes", "w").write(str(L - RESERVE))
        except OSError:
            pass
        try:
            open(f"{cg}/memory.limit_in_bytes", "w").write(str(L))
        except OSError:
            pass
        n += 1
        if n % 50 == 0:
            log.write(f"{time.time():.0f} squeezes={n} last_ms={(time.time()-t)*1000:.1f}\n"); log.flush()
    time.sleep(0.02)
log.write(f"END squeezes={n}\n")
