#!/usr/bin/env python3
"""Esperimento 1: Linux riesce a comprimere (zram) la memoria di una JVM ZGC normale?
Quanta DRAM fisica netta si libera, zram compresa?

Per ogni combinazione dati x posizione:
  A  dopo il caricamento
  B  subito dopo MADV_PAGEOUT su tutto l'heap
  C  dopo 20 s di letture solo sui record caldi
  D  dopo un ciclo completo del garbage collector (jcmd GC.run)
DRAM netta = RSS della JVM (anon + heap condiviso) + memoria usata da zram (delta).
"""
import json, os, subprocess, sys, time

HERE = os.path.dirname(os.path.abspath(__file__))
ZRAM = os.environ.get("ZRAM", "/sys/block/zram1")
RECORDS = int(os.environ.get("RECORDS", "12000000"))
HOT = os.environ.get("HOT", "0.10")
HEAP = os.environ.get("HEAP", "6g")
HOT_SECS = os.environ.get("HOT_SECS", "20")


def zram():
    v = open(f"{ZRAM}/mm_stat").read().split()
    return {"orig": int(v[0]), "compr": int(v[1]), "used": int(v[2])}


def status(pid):
    d = {}
    for l in open(f"/proc/{pid}/status"):
        k, _, v = l.partition(":")
        if k in ("RssAnon", "RssShmem", "RssFile"):
            d[k] = int(v.split()[0]) * 1024
    for l in open(f"/proc/{pid}/smaps_rollup"):
        k, _, v = l.partition(":")
        if k == "Swap":
            d["Swap"] = int(v.split()[0]) * 1024
    d["majflt"] = int(open(f"/proc/{pid}/stat").read().rsplit(")", 1)[1].split()[9])
    return d


def meminfo():
    d = {}
    for l in open("/proc/meminfo"):
        k, _, v = l.partition(":")
        d[k] = int(v.split()[0]) * 1024
    return d


def snap(pid, z0, m0, label):
    s = status(pid)
    z = zram()
    m = meminfo()
    zused = z["used"] - z0["used"]
    net = s["RssAnon"] + s["RssShmem"] + zused
    sysused = (m["MemTotal"] - m["MemFree"]) - (m0["MemTotal"] - m0["MemFree"])
    r = {
        "phase": label,
        "heapResidentMB": s["RssShmem"] >> 20,
        "anonMB": s["RssAnon"] >> 20,
        "swappedMB": s.get("Swap", 0) >> 20,
        "zramOrigMB": (z["orig"] - z0["orig"]) >> 20,
        "zramComprMB": (z["compr"] - z0["compr"]) >> 20,
        "zramUsedMB": zused >> 20,
        "netDramMB": net >> 20,
        "systemDeltaMB": sysused >> 20,
        "majflt": s["majflt"],
    }
    print("  " + json.dumps(r), flush=True)
    return r


def run(kind, placement):
    subprocess.run("sync; echo 3 > /proc/sys/vm/drop_caches", shell=True)
    open(f"{ZRAM}/compact", "w").write("1")
    time.sleep(1)
    z0, m0 = zram(), meminfo()
    log = os.path.join(HERE, "results", f"gc-{kind}-{placement}.log")
    # -Xms piccolo + ZUncommitDelay=1: ZGC restituisce al sistema le pagine libere,
    # cosi' in zram finisce solo memoria davvero in uso (non spazio libero gia' toccato).
    cmd = ["java", "-XX:+UseZGC", "-XX:+ZGenerational", "-Xms256m", f"-Xmx{HEAP}",
           "-XX:ZUncommitDelay=1", f"-Xlog:gc*:file={log}", "-cp", HERE, "PageoutLab",
           kind, placement, str(RECORDS), HOT]
    p = subprocess.Popen(cmd, stdin=subprocess.PIPE, stdout=subprocess.PIPE, text=True)
    while True:
        l = p.stdout.readline()
        if l.startswith("READY"):
            break
        if not l:
            raise RuntimeError("JVM uscita prima di READY")
    print(f"== {kind} {placement}: {l.strip()}", flush=True)
    pid = p.pid
    time.sleep(15)  # tempo per restituire le pagine libere
    out = {"kind": kind, "placement": placement, "ready": l.strip(), "phases": []}
    out["phases"].append(snap(pid, z0, m0, "A_caricato"))
    t = time.time()
    po = subprocess.run([os.path.join(HERE, "pageout"), str(pid)], capture_output=True, text=True)
    out["pageout"] = (po.stdout + po.stderr).strip()
    out["pageoutSecs"] = round(time.time() - t, 2)
    print("  " + out["pageout"], f"({out['pageoutSecs']} s)", flush=True)
    time.sleep(3)
    out["phases"].append(snap(pid, z0, m0, "B_dopo_pageout"))
    p.stdin.write(f"hot {HOT_SECS}\n"); p.stdin.flush()
    out["hot"] = p.stdout.readline().strip()
    out["phases"].append(snap(pid, z0, m0, "C_dopo_letture_calde"))
    t = time.time()
    subprocess.run(["jcmd", str(pid), "GC.run"], capture_output=True)
    out["gcSecs"] = round(time.time() - t, 2)
    time.sleep(5)
    out["phases"].append(snap(pid, z0, m0, "D_dopo_gc_completo"))
    p.stdin.write("quit\n"); p.stdin.flush()
    p.wait(timeout=60)
    return out


def main():
    kinds = sys.argv[1].split(",") if len(sys.argv) > 1 else ["random", "text", "zeros"]
    places = sys.argv[2].split(",") if len(sys.argv) > 2 else ["mixed", "segregated"]
    os.makedirs(os.path.join(HERE, "results"), exist_ok=True)
    allr = []
    for k in kinds:
        for pl in places:
            allr.append(run(k, pl))
    tag = time.strftime("%Y%m%d-%H%M%S")
    with open(os.path.join(HERE, "results", f"exp1-{tag}.json"), "w") as f:
        json.dump({"records": RECORDS, "hot": HOT, "heap": HEAP, "zram": open(f"{ZRAM}/comp_algorithm").read().strip(),
                   "runs": allr}, f, indent=1)


if __name__ == "__main__":
    main()
