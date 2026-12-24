"""minimizer: FILE TOP CLOCKS OUTCOME -> removes lines (then shrinks) while the outcome stays"""
import os, re, sys, time
from concurrent.futures import ThreadPoolExecutor
sys.dont_write_bytecode = True
sys.path.insert(0, "/home/claude/fenvix/lab/rtl-fpga/traduttore-radice/front")
import check
f, top, ck, want = sys.argv[1:5]; out = sys.argv[5]; t0 = time.time(); L = open(f).read().split("\n"); n = 0
rst = ["rst_n"] if "rst_n" in open(f).read() else []
def ok(lines, k=0):
    p = f"/tmp/rev_g9_b/mini_{os.getpid()}_{k}.sv"; open(p, "w").write("\n".join(lines)); o, t, _ = check.apart(30, [p], top, rst, None if ck == "auto" else ck); os.unlink(p); return o == want
assert ok(L), "does not reproduce"
def reduce(items, join):
    size = max(1, len(items) // 2)
    while size >= 1 and time.time() - t0 < 85:
        i = 0; changed = False
        while i < len(items) and time.time() - t0 < 85:
            c = items[:i] + items[i + size:]
            if ok(join(c)): items = c; changed = True
            else: i += size
        size = size // 2 if size > 1 or not changed else 1
        if size == 0: break
    return items
L = reduce(L, lambda x: x)
# inside each line: try to drop pieces between ';'
for k in range(len(L)):
    for sep in (";", " begin ", ", "):
        parts = L[k].split(sep)
        if len(parts) > 2 and time.time() - t0 < 85:
            parts = reduce(parts, lambda x: L[:k] + [sep.join(x)] + L[k + 1:]); L[k] = sep.join(parts)
# parenthesized expressions -> 1 operand
changed = True
while changed and time.time() - t0 < 88:
    changed = False
    for k in range(len(L)):
        for m in list(re.finditer(r"\(([^()]*)\)", L[k])):
            for new in re.split(r" (?:[-+&|^*?:<>=!~/%]+|inside) ", m.group(1)):
                if new == m.group(1) or not new.strip() or time.time() - t0 > 88: continue
                l = L[k][:m.start()] + new + L[k][m.end():]
                if ok(L[:k] + [l] + L[k + 1:]): L[k] = l; changed = True; break
            if changed: break
        if changed: break
open(out, "w").write("\n".join(L) + "\n"); print("\n".join(L)); o = check.apart(30, [out], top, rst, None if ck == "auto" else ck); print(o)
