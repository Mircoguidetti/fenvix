"""Esperimento 3: lancia una configurazione e misura.

Uso: python3 -I run_exp3.py <nome> <rdd|df> <quota_calda> <tipo> [opzioni JVM in piu'] [--conf k=v ...]
  tipo = base : RSS dell'executor ogni 5 s per 80 campioni (ZGC normale)
         page : -XX:-ZProactive; istantanea, espulsione dell'heap (MADV_PAGEOUT), 10 minuti
                di carico, poi quali pagine sono tornate in RAM
Risultati in /opt/exp3/runs/<nome>/ (quelli piccoli poi copiati in results/).
"""
import os, sys, time, json, subprocess, signal, urllib.request, glob

HERE = os.path.dirname(os.path.abspath(__file__))
name, mode, hot, kind = sys.argv[1:5]
extra_jvm, confs = [], []
args = sys.argv[5:]
while args:
    x = args.pop(0)
    if x == "--conf": confs += ["--conf", args.pop(0)]
    else: extra_jvm.append(x)
RUN = f"/opt/exp3/runs/{name}"
os.makedirs(RUN, exist_ok=True)
ctl = f"{RUN}/ctl"
level = {"rdd": "MEMORY_ONLY", "df": "MEMORY_AND_DISK"}[mode]
kept = []
for i in range(0, len(confs), 2):
    if confs[i + 1].startswith("exp3.level="): level = confs[i + 1].split("=", 1)[1]
    else: kept += confs[i:i + 2]
confs = kept
jvm = ["-XX:+UseZGC", "-XX:+ZGenerational", "-Xms256m", "-XX:ZUncommitDelay=1",
       f"-Xlog:gc:file={RUN}/gc.log:time,uptime"] + extra_jvm
if kind == "page": jvm.append("-XX:-ZProactive")
mem = "6g"
for i, c in enumerate(confs):
    if c.startswith("spark.executor.memory="): mem = c.split("=")[1]
env = dict(os.environ); env.pop("_JAVA_OPTIONS", None); env.pop("JAVA_TOOL_OPTIONS", None)
SH = "/opt/dl/spark/spark-4.3.0-bin-hadoop3"
cmd = [f"{SH}/bin/spark-submit", "--master", "spark://127.0.0.1:7077", "--driver-memory", "2g",
       "--conf", f"spark.executor.memory={mem}", "--conf", "spark.executor.cores=3",
       "--conf", "spark.executor.extraJavaOptions=" + " ".join(jvm),
       "--conf", "spark.ui.showConsoleProgress=false"] + confs + \
      ["--class", "Exp3", "/opt/exp3/exp3.jar", "run", mode, f"/opt/exp3/data/{mode}", hot, ctl, level]
json.dump({"cmd": cmd, "jvm": jvm, "level": level}, open(f"{RUN}/config.json", "w"), indent=1)
drv = subprocess.Popen(cmd, stdout=open(f"{RUN}/driver.log", "w"), stderr=subprocess.STDOUT, env=env)

def log(*a):
    s = time.strftime("%H:%M:%S ") + " ".join(map(str, a)); print(s, flush=True)
    open(f"{RUN}/run.log", "a").write(s + "\n")

def executor_pid():
    out = subprocess.run(["pgrep", "-f", "CoarseGrainedExecutorBackend"], capture_output=True, text=True).stdout.split()
    return int(out[0]) if out else None

def status(pid):
    d = {}
    for l in open(f"/proc/{pid}/status"):
        k, v = l.split(":", 1)
        if k in ("VmRSS", "RssAnon", "RssFile", "RssShmem", "VmSwap"): d[k] = int(v.split()[0]) // 1024
    return d

def cpu(pid):
    # tempo CPU dell'executor (utente + sistema), in secondi
    f = open(f"/proc/{pid}/stat").read().rsplit(")", 1)[1].split()
    return (int(f[11]) + int(f[12])) / os.sysconf("SC_CLK_TCK")

def zram():
    dev = open("/tmp/zram.dev").read().strip()
    v = open(f"/sys/block/zram{dev}/mm_stat").read().split()
    return {"origMB": int(v[0]) >> 20, "comprMB": int(v[1]) >> 20, "usedMB": int(v[2]) >> 20}

def heap_used():
    # ultima riga del log GC: "... 1234M(20%)->567M(9%)"
    try:
        for l in reversed(open(f"{RUN}/gc.log").read().splitlines()):
            if "->" in l and "M(" in l:
                return l.split("->")[1].split("M")[0].strip()
    except Exception: pass
    return ""

try:
    for i in range(900):
        if os.path.exists(f"{ctl}/READY") or drv.poll() is not None: break
        time.sleep(2)
    if drv.poll() is not None: raise SystemExit("driver uscito: vedi driver.log")
    ready = open(f"{ctl}/READY").read().strip(); log("READY", ready)
    pid = executor_pid(); log("executor pid", pid)
    app = ready.split("appId=")[1].split()[0]
    rdds = json.load(urllib.request.urlopen(f"http://127.0.0.1:4040/api/v1/applications/{app}/storage/rdd"))
    full = [json.load(urllib.request.urlopen(f"http://127.0.0.1:4040/api/v1/applications/{app}/storage/rdd/{r['id']}")) for r in rdds]
    json.dump(full, open(f"{RUN}/storage.json", "w"))
    for r in full: log("cache rdd", r["id"], r["name"][:40], "partizioni", r["numCachedPartitions"], "/", r["numPartitions"],
                      "memMB", r["memoryUsed"] >> 20, "offheapMB", r.get("offHeapMemoryUsed", 0) >> 20 if "offHeapMemoryUsed" in r else "")
    log("riscaldamento 60 s"); time.sleep(60)
    if kind == "base":
        with open(f"{RUN}/rss.csv", "w") as f:
            f.write("t,VmRSS,RssAnon,RssFile,RssShmem,heapAfterGC,cpu_s\n")
            for i in range(80):
                s = status(pid); f.write(f"{time.time():.0f},{s['VmRSS']},{s['RssAnon']},{s['RssFile']},{s['RssShmem']},{heap_used()},{cpu(pid):.2f}\n"); f.flush()
                time.sleep(5)
        log("RSS campionata")
    else:
        snap = f"{RUN}/snap"
        z0 = zram()
        r = subprocess.run([sys.executable, "-I", f"{HERE}/snapshot.py", str(pid), snap], capture_output=True, text=True); log(r.stdout.strip(), r.stderr[-500:])
        s0 = status(pid)
        r = subprocess.run(["/opt/exp3/pageout", str(pid)], capture_output=True, text=True); log(r.stdout.strip(), r.stderr.strip())
        time.sleep(3)
        s1, z1 = status(pid), zram(); log("dopo pageout", s1, z1)
        r = subprocess.run([sys.executable, "-I", f"{HERE}/pagemap.py", str(pid), snap, f"{RUN}/present_after_pageout.bin"], capture_output=True, text=True)
        log("subito dopo pageout:", r.stdout.strip(), r.stderr[-300:])
        with open(f"{RUN}/after_pageout.csv", "w") as f:
            f.write("t,VmRSS,RssShmem,zramOrigMB,zramUsedMB\n")
            t0 = time.time()
            while time.time() - t0 < 600:
                s, z = status(pid), zram()
                f.write(f"{time.time()-t0:.0f},{s['VmRSS']},{s['RssShmem']},{z['origMB']-z0['origMB']},{z['usedMB']-z0['usedMB']}\n"); f.flush()
                time.sleep(10)
        r = subprocess.run([sys.executable, "-I", f"{HERE}/pagemap.py", str(pid), snap, f"{RUN}/present_after.bin"], capture_output=True, text=True)
        log(r.stdout.strip(), r.stderr[-500:])
        json.dump({"before": s0, "after_pageout": s1, "zram0": z0, "zram1": z1, "end": status(pid), "zram_end": zram()}, open(f"{RUN}/page_summary.json", "w"))
finally:
    os.makedirs(ctl, exist_ok=True); open(f"{ctl}/stop", "w").close()
    try: drv.wait(120)
    except Exception: drv.kill()
    for p in glob.glob("/opt/exp3/work/app-*"): pass
    log("fine")
