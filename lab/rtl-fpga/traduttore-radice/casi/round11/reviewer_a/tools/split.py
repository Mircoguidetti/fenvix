"""split a file with lines `//// name [clocks]` in circuits, and pass each through the bench of the project (with the customer's model) and through mine
 python3 -I split.py FILE [JOBS]"""
import sys, os, re, tempfile
from concurrent.futures import ThreadPoolExecutor
sys.path.insert(0, "/tmp/rev_g11_a"); os.environ.setdefault("FRONT_PLAIN", "1")
import mine
sys.path.insert(0, mine.R + "traduttore-radice/front")
import check
import multiprocessing as mp
def work(j):
    f, top, ck = j
    c = None if not ck else {x.split("=")[0]: (int(x.split("=")[1].split("@")[0]), int((x.split("@") + ["0"])[1])) for x in ck.split(",")}
    a = check.apart(90, [f], top, None if not ck else [], ck or None); b = mine.judge([f], top, c)
    return top, a, b
if __name__ == "__main__":
    text = open(sys.argv[1]).read(); d = sys.argv[1] + ".d"; os.makedirs(d, exist_ok=True); jobs = []
    only = set(sys.argv[3].split(",")) if len(sys.argv) > 3 else None
    for m in re.finditer(r"^//// *(\S+) *(\S*)\n(.*?)(?=^////|\Z)", text, re.M | re.S):
        n, ck, body = m.groups()
        if only and n not in only: continue
        f = f"{d}/{n}.sv"; open(f, "w").write(body); jobs.append((f, n, ck))
    with mp.Pool(int(sys.argv[2]) if len(sys.argv) > 2 else 2) as p:
        for top, a, b in p.imap(work, jobs):
            flag = "   " if a[0] in ("same",) and b[0] == "same" else "***"
            print(flag, top, "| BENCH", a[0], a[1][:170] if a[0] != "same" else re.sub(r"0 differenze ", "", a[1])[:110], "| MINE", b[0], b[1][:260 if b[0] != "same" else 40], flush=True)
