"""Imitation of the product: compress an agent's memory while it waits for the model.

Version 2. Rules:
1. Reads every phase change of the agent in order, so short actions are never missed.
2. Compresses only when the agent is waiting AND its background programs have been
   quiet (CPU almost zero) for QUIET_S seconds.
3. Safety valve: if a background program starts working while memory is compressed,
   the limit is removed at once.
4. Optional "pulizia" (env CLEAN=1): when a wait starts, signal every Node program that
   loaded gc_hook.cjs (SIGUSR2 -> full garbage collection) before any compression.
5. Optional "ricalcolo" (env RECOMPUTE=1): programs whose memory can be rebuilt from the files on
   disk (the language server and the test watcher) are stopped when the agent waits, instead of
   being compressed, and started again when the model announces a tool that needs them ("soon"
   event), or at the latest when that tool starts.
6. Optional early wake (env SOON_WAKE=1): the memory limit is removed at the "soon" event.
Usage: python3 -I squeeze.py <cgroup_dir> <phases.log> <out.tsv> <zram_dev_number>
"""
import os, sys, time, signal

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

CLEAN = os.environ.get("CLEAN") == "1"
import signal

def hooked_pids():
    out = []
    for pid in rd("cgroup.procs").split():
        try:
            if os.path.basename(os.readlink(f"/proc/{pid}/exe")) != "node":
                continue                      # only real Node programs: other programs would die on SIGUSR2
            with open(f"/proc/{pid}/environ", "rb") as f:
                if b"gc_hook.cjs" in f.read():
                    out.append(int(pid))
        except (FileNotFoundError, ProcessLookupError, PermissionError):
            pass
    return out

def rss_mb(pids):
    tot = 0
    for pid in pids:
        try:
            with open(f"/proc/{pid}/status") as f:
                for l in f:
                    if l.startswith("VmRSS:"):
                        tot += int(l.split()[1])
        except (FileNotFoundError, ProcessLookupError):
            pass
    return tot // 1024

def pid_ticks(pid):
    try:
        with open(f"/proc/{pid}/stat") as f:
            x = f.read().rsplit(")", 1)[1].split()
        return int(x[11]) + int(x[12])
    except (FileNotFoundError, ProcessLookupError):
        return None

CLEAN_MIN_TICKS = int(os.environ.get("CLEAN_MIN_TICKS", "20"))   # 0.2 s of CPU since last cleaning
last_ticks = {}
clean_mark = None
def clean():
    """Clean only the Node programs that worked since their last cleaning (they made new garbage).
    Programs that stayed idle are left alone: cleaning them would only read back compressed pages."""
    global clean_mark
    pids = []
    for pid in hooked_pids():
        t = pid_ticks(pid)
        if t is None:
            continue
        if pid not in last_ticks or t - last_ticks[pid] >= CLEAN_MIN_TICKS:
            pids.append(pid)
        last_ticks[pid] = t
    clean_mark = (usage(), rss_mb(pids), pids)
    for pid in pids:
        try:
            os.kill(pid, signal.SIGUSR2)
        except ProcessLookupError:
            pass

RECOMPUTE = os.environ.get("RECOMPUTE") == "1"
SOON_WAKE = os.environ.get("SOON_WAKE") == "1"
LSP_FIFO = os.environ.get("LSP_FIFO", "")
CORE = os.environ.get("CORE_DIR", "")
VITEST = os.environ.get("VITEST_BIN", "")
WATCH_OUT = os.environ.get("WATCH_OUT", "/dev/null")
NEEDS = {"lsp": {"lsp"}, "edit+test": {"watch"}}     # which rebuildable program each tool uses
import subprocess

def watch_pids():
    out = []
    for pid in rd("cgroup.procs").split():
        try:
            with open(f"/proc/{pid}/cmdline", "rb") as f:
                c = f.read()
            if b"vitest" in c and b"watch" in c:
                out.append(int(pid))
        except (FileNotFoundError, ProcessLookupError):
            pass
    return out

def join_cg():
    with open(os.path.join(cg, "cgroup.procs"), "w") as f:
        f.write(str(os.getpid()))
    ca = cg.replace("/memory/", "/cpuacct/")
    if os.path.isdir(ca):
        with open(os.path.join(ca, "cgroup.procs"), "w") as f:
            f.write(str(os.getpid()))

running = {"lsp": True, "watch": True}
def lsp_cmd(c):
    with open(LSP_FIFO, "w") as f:
        f.write(c + "\n")

def stop_all():
    stopped = []
    if running["lsp"]:
        lsp_cmd("stop"); running["lsp"] = False; stopped.append("lsp")
    if running["watch"]:
        # kill the watcher and its children (esbuild), never the whole process group:
        # the first watcher shares its group with run.sh
        kill = set(watch_pids())
        for _ in range(3):
            for pid in rd("cgroup.procs").split():
                try:
                    with open(f"/proc/{pid}/stat") as f:
                        ppid = int(f.read().rsplit(")", 1)[1].split()[1])
                    if ppid in kill:
                        kill.add(int(pid))
                except (FileNotFoundError, ProcessLookupError):
                    pass
        for pid in kill:
            try:
                os.kill(pid, signal.SIGKILL)
            except ProcessLookupError:
                pass
        running["watch"] = False; stopped.append("watch")
    return stopped

def start(names):
    started = []
    for n in sorted(names):
        if running[n]:
            continue
        if n == "lsp":
            lsp_cmd("start")
        else:
            subprocess.Popen([VITEST, "watch"] + (["--standalone"] if os.environ.get("WATCH_STANDALONE") == "1" else []), cwd=CORE, stdout=open(WATCH_OUT, "a"), stderr=subprocess.STDOUT,
                             stdin=subprocess.DEVNULL, preexec_fn=join_cg, start_new_session=True)
        running[n] = True; started.append(n)
    return started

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
        if kind == "soon":
            state = "soon"          # the next tool is announced: no more stopping or squeezing in this wait
            tool = ev[3].split("=")[1]
            if SOON_WAKE and squeezed:
                unlimit("wake_soon")
            if RECOMPUTE:
                st_ = start(NEEDS.get(tool, set()))
                if st_:
                    L("start_soon", turn, "-", "+".join(st_), tool, "- - - - -")
        elif kind == "work":
            turn = ev[2]
            state = "work"
            if squeezed:
                unlimit("wake")
            if RECOMPUTE:
                tool = ev[3].split("=")[1]
                st_ = start(NEEDS.get(tool, set()))
                if st_:
                    L("start_late", turn, "-", "+".join(st_), tool, "- - - - -")
            work_mark = (pswpin(), majfaults())
        elif kind == "wait":
            state = "wait"; wait_since = time.time(); quiet_since = None
            if CLEAN:
                clean()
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
                if RECOMPUTE:
                    u0 = usage(); sp = stop_all(); time.sleep(0.3)
                    if sp:
                        L("stop", turn, "-", u0 // MB, usage() // MB, (u0 - usage()) // MB, "+".join(sp), "- - -")
                before = usage(); t0 = time.time(); target = before
                if CLEAN and clean_mark:
                    u0, r0, pids = clean_mark
                    L("clean_effect", turn, "-", u0 // MB, before // MB, (u0 - before) // MB, r0, rss_mb(pids), len(pids), "-")
                    clean_mark = None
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
