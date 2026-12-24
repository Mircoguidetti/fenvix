import json, ast, sys, dis, types
c = json.load(open("/tmp/rev_g11_a/cov.json")); F = "/tmp/rev_g11_a/repo/lab/rtl-fpga/traduttore-radice/front/"
def lines(code, s):
    s |= {l for _, _, l in code.co_lines() if l}; [lines(k, s) for k in code.co_consts if isinstance(k, types.CodeType)]; return s
for f in c:
    src = open(F + f).read(); L = src.split("\n"); al = lines(compile(src, f, "exec"), set()); miss = sorted(al - set(c[f]))
    miss = [l for l in miss if L[l - 1].strip() and not L[l - 1].lstrip().startswith(("def ", "class ", '"""', "import", "from", "@"))]; print("==", f, len(al), "missed", len(miss), "of them only a stop", sum("raise Stop" in L[l - 1] or "raise NoRef" in L[l-1] for l in miss))
    for l in miss: print(f"{l}: {L[l - 1].strip()[:210]}")
