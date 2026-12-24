"""expressions. python3 -I gene.py COUNT SEED"""
import sys, os, random, collections, time
from concurrent.futures import ThreadPoolExecutor
FRONT = os.environ.get("FRONT", "/home/claude/fenvix/lab/rtl-fpga/traduttore-radice/front")
sys.dont_write_bytecode = True
sys.path.insert(0, FRONT)
import check
OUT = "/tmp/rev_g9_a/genE"
W = [1, 2, 3, 5, 8, 15, 16, 17, 31, 32, 32, 32, 33, 40, 63, 64, 64, 65, 80, 96, 100, 128, 130]
class X:
    def __init__(s, r): s.r = r; s.v = [(f"i{k}", r.choice(W), r.random() < .4) for k in range(7)]
    def leaf(s):
        r = s.r; k = r.random(); n, w, _ = r.choice(s.v)
        if k < .6: return n
        if k < .7: return f"{n}[{r.randrange(w)}]" if w > 1 else n
        if k < .8 and w > 2: a = r.randrange(w); b = r.randrange(a + 1); return f"{n}[{a}:{b}]"
        if k < .88 and w > 4: q = r.randrange(1, min(w, 40)); m, _, _ = r.choice(s.v); return f"{n}[{m} {r.choice('+-')}: {q}]"
        if k < .94: cw = r.choice(W); return f"{cw}'{r.choice(['s', ''])}h{r.choice([0, 1, (1 << cw) - 1, 1 << cw - 1, r.getrandbits(cw)]):x}"
        return r.choice(["0", "1", "-1", "32'h80000000", "'1", "7", "31", "32", "64", "-32'sd5"])
    def e(s, d=0):
        r = s.r
        if d > 3 or r.random() < .12: return s.leaf()
        a = lambda: s.e(d + 1); k = r.randrange(24)
        if k < 5: return f"({a()} {r.choice(['+', '-', '*', '&', '|', '^', '~^'])} {a()})"
        if k == 5: return f"({a()} {r.choice(['/', '%'])} {a()})"
        if k < 8: return f"({a()} {r.choice(['<<', '>>', '>>>', '<<<', '>>'])} {r.choice([a(), s.leaf(), str(r.randrange(70))])})"
        if k < 11: return f"({a()} {r.choice(['<', '>', '<=', '>=', '==', '!=', '==='])} {a()})"
        if k == 11: return f"({r.choice(['~', '-', '!', '~', '-'])}{a()})"
        if k == 12: return f"({r.choice(['&', '|', '^', '~&', '~|', '~^'])}{a()})"
        if k == 13: return f"{{{s.cat(d)}, {s.cat(d)}}}"
        if k == 14: return f"{{{r.randrange(1, 5)}{{{s.cat(d)}}}}}"
        if k < 17: return f"({a()} ? {a()} : {a()})"
        if k == 17: return f"$signed({a()})"
        if k == 18: return f"$unsigned({a()})"
        if k == 19: return f"({a()} {r.choice(['&&', '||', '->', '<->'])} {a()})"
        if k == 20: return f"{r.choice(W)}'({a()})"
        if k == 21: return r.choice([f"$countones({a()})", f"$onehot({a()})", f"$onehot0({a()})"])
        if k == 22: return f"({s.leaf()} inside {{{r.randrange(9)}, [{r.randrange(5)}:{r.randrange(5, 99)}]}})"
        return r.choice([f"({a()} ** {r.choice(['2', '3', 'i0', s.leaf()])})", f"{{<<{r.choice(['', '4', '8', '3'])}{{{s.cat(d)}}}}}" if False else f"(({a()} ^ ~({a()} != {a()})) >> {s.leaf()})", f"((-({a()} < {a()})) {r.choice(['<', '>', '/', '%', '>>>', '>>', '*'])} {a()})", f"(int'({a()}) {r.choice(['/', '%', '>>>', '<', '*'])} int'({a()}))"])
    def cat(s, d):
        n, w, _ = s.r.choice(s.v); r = s.r
        return r.choice([n, n, f"{r.choice(W)}'({s.e(d+1)})", f"{n}[0]" if w > 1 else n])
def module(name, r):
    x = X(r); outs = [(f"o{k}", r.choice(W), r.random() < .4) for k in range(8)]
    decl = lambda l, d: ", ".join(f"{d} {'signed ' if s else ''}[{w-1}:0] {n}" for n, w, s in l)
    return f"module {name}({decl(x.v, 'input')}, {decl(outs, 'output')});\n" + "\n".join(f"  assign {n} = {x.e()};" for n, _, _ in outs) + "\nendmodule\n"
if __name__ == "__main__":
    count, seed = int(sys.argv[1]), int(sys.argv[2])
    def one(s):
        name = f"me{s}"; f = f"{OUT}/{name}.sv"; open(f, "w").write(module(name, random.Random(f"e{s}")))
        r = check.apart(90, [f], name, [], "clk=2")
        if r[0] == "same" or r[0] == "stop": os.remove(f)
        return s, *r
    t = time.time(); tot = collections.Counter(); why = collections.Counter(); und = 0
    with ThreadPoolExecutor(2) as pool:
        for s, o, x, sec in pool.map(one, range(seed, seed + count)):
            tot[o] += 1; und += "does not define" in x
            if o in ("stop", "no reference"): why[x.split(": ", 1)[-1][:110]] += 1
            if o not in ("same", "stop", "no reference"): print(s, o, x[:300], flush=True)
    print(dict(tot), "undefined", und, f"{time.time()-t:.0f}s"); print("\n".join(f"  {n} {x}" for x, n in why.most_common(12)))
