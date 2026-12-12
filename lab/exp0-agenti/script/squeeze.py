"""Imitation of the product: compress an agent's memory while it waits for the model.

Version 2. Rules:
1. Reads every phase change of the agent in order, so short actions are never missed.
2. Compresses only when the agent is waiting AND its background programs have been
   quiet (CPU almost zero) for QUIET_S seconds.
3. Safety valve: if a background program starts working while memory is compressed,
   the limit is removed at once.
Usage: python3 -I squeeze.py <cgroup_dir> <phases.log> <out.tsv> <zram_dev_number>
"""
import os, sys, time

cg, phases, out, zdev = sys.argv[1:5]
MB = 1 << 20
FLOOR = 48 * MB        # never squeeze below this
STEP = 32 * MB
POLL = 0.01            # 10 ms
QUIET_S = 1.0          # background must be quiet this long before squeezing
QUIET_CPU = 0.05       # "quiet" = under 5% of one core
VALVE_CPU = 0.20       # while squeezed, over 20% of one core opens the valve
TICK = os.sysconf("SC_CLK_TCK")

def rd(name):
    with open(os.path.join(cg, name)) as f:
        return f.read()

def usage():
    return int(rd("memory.usage_in_bytes"))

def majfaults():
    for l in rd("memory.stat").splitlines():
        k, v = l.split()
        if k == "total_pgmajfault":
            return int(v)

def set_limit(v):
    with open(os.path.join(cg, "memory.limit_in_bytes"), "w") as f:
        f.write(str(v))

def zram_used():
    with open(f"/sys/block/zram{zdev}/mm_stat") as f:
        v = [int(x) for x in f.read().split()]
    return v[0], v[2]   # original size, memory used

def pswpin():
    with open("/proc/vmstat") as f:
        for l in f:
            k, v = l.split()
            if k == "pswpin":
                return int(v)

def cpu_ticks():
    total = 0
    for pid in rd("cgroup.procs").split():
        try:
            with open(f"/proc/{pid}/stat") as f:
                s = f.read().rsplit(")", 1)[1].split()
            total += int(s[11]) + int(s[12])   # utime + stime
        except (FileNotFoundError, ProcessLookupError):
            pass
    return total

phase_f = open(phases)
pending = ""
def new_events():
    global pending
    pending += phase_f.read()
    lines = pending.split("\n")
    pending = lines.pop()
    return [l.split() for l in lines if l.strip()]

with open(os.path.join(cg, "memory.swappiness"), "w") as f:
    f.write("100")

log = open(out, "w")
log.write("event turn ms before_mb after_mb freed_mb zram_orig_mb zram_used_mb swapins majfaults\n")
def L(*a):
    log.write(" ".join(str(x) for x in a) + "\n"); log.flush()

state = "start"        # start | work | wait
squeezed = False
turn = "-"
work_mark = None
wait_since = None
last_cpu, last_t = cpu_ticks(), time.time()
quiet_since = None

def unlimit(reason):
    global squeezed
    t0 = time.time(); set_limit(-1); squeezed = False
    L(reason, turn, int((time.time() - t0) * 1000), "- - - - - - -")

done = False
while not done:
    for ev in new_events():
        kind = ev[1]
        if kind == "work":
            turn = ev[2]
            state = "work"
            if squeezed:
                unlimit("wake")
            work_mark = (pswpin(), majfaults())
        elif kind == "wait":
            state = "wait"; wait_since = time.time(); quiet_since = None
            if work_mark:
                L("work_cost", turn, "- - - - - -", pswpin() - work_mark[0], majfaults() - work_mark[1])
        elif kind == "done":
            done = True
    # CPU of the agent's programs over the last window
    now = time.time()
    if now - last_t >= 0.2:
        c = cpu_ticks()
        load = (c - last_cpu) / TICK / (now - last_t)
        last_cpu, last_t = c, now
        if state == "wait" and not squeezed:
            if load < QUIET_CPU:
                quiet_since = quiet_since or now
            else:
                quiet_since = None
            if quiet_since and now - quiet_since >= QUIET_S:
                before = usage(); t0 = time.time(); target = before
                while target - STEP > FLOOR:
                    if os.path.getsize(phases) > phase_f.tell():
                        break                       # agent changed phase: stop squeezing
                    target -= STEP
                    try:
                        set_limit(target)
                    except OSError:                 # kernel cannot reclaim more
                        break
                squeezed = True
                after = usage(); zo, zu = zram_used()
                L("squeeze", turn, int((time.time() - t0) * 1000), before // MB, after // MB,
                  (before - after) // MB, zo // MB, zu // MB, "- -")
                L("quiet_wait_ms", turn, int((t0 - wait_since) * 1000), "- - - - - - -")
                last_cpu, last_t = cpu_ticks(), time.time()
        elif state == "wait" and squeezed and load > VALVE_CPU:
            unlimit("valve")
            quiet_since = None
    time.sleep(POLL)

set_limit(-1)
log.close()
