"""two random modules (gend.py) used several times by a top module, not merged by Verilator. python3 -I genh.py COUNT SEED"""
import sys, os, random, collections, time, re
from concurrent.futures import ThreadPoolExecutor
sys.dont_write_bytecode = True
sys.path.insert(0, "/tmp/rev_g9_a"); A = sys.argv[:]; import gend, check
OUT = "/tmp/rev_g9_a/genH"; clocks = ["clk=2,clk2=6@1", "clk=2,clk2=2", "clk=2,clk2=4"]
def module(name, r):
    t = []; info = []
    for k in range(2):
        m = gend.module(f"{name}_c{k}", r, r.choice([2, 3, 4])); w = [int(x) + 1 for x in re.findall(r"output \[(\d+):0\]", m)[:2]]
        if r.random() < .7: m = m.replace(");\n", "); /*verilator no_inline_module*/\n", 1)
        t.append(m); info.append(w)
    L = []; sig = ["d", "{e, k}", "d ^ 6'd21"]; bits = ["en", "sel", "rst", "rst_n"]; ck = ["clk", "clk", "clk", "clk2", "~clk"]; outs = []
    for j in range(r.randrange(2, 5)):
        c = r.randrange(2); wo, wp = info[c]
        rs = r.choice(["rst", "rst", "rst | en", f"~{bits[-1]}"]); rn = r.choice(["rst_n", "rst_n", "rst_n & sel", bits[-1]])
        L.append(f"  wire [{wo-1}:0] o{j}; wire [{wp-1}:0] p{j}; {name}_c{c} u{j}(.clk({r.choice(ck)}), .clk2({r.choice(ck)}), .rst({rs}), .rst_n({rn}), .en({r.choice(bits)}), .sel({r.choice(bits)}), .d({r.choice(sig)}), .e({r.choice(sig)}), .k({r.choice(sig)}), .o(o{j}), .p(p{j}));")
        sig += [f"o{j}", f"o{j} >> 3"]; bits += [f"p{j}[{wp-1}]", f"o{j}[0]"]; outs += [f"o{j}", f"p{j}"]
        if r.random() < .25: ck.append(f"o{j}[{r.randrange(wo)}]")
    return "\n".join(t) + f"\nmodule {name}(input clk, input clk2, input rst, input rst_n, input en, input sel, input [5:0] d, input signed [3:0] e, input [2:0] k, output [{sum(sum(info[int(re.search(r'_c(.) u', l).group(1))]) for l in L)-1}:0] o);\n" + "\n".join(L) + f"\n  assign o = {{{', '.join(outs)}}};\nendmodule\n"
count, seed = int(A[1]), int(A[2])
def one(s):
    name = f"mh{s}"; f = f"{OUT}/{name}.sv"; open(f, "w").write(module(name, random.Random(f"h{s}"))); c = clocks[s % 3]
    r = check.apart(90, [f], name, ["rst_n", "rst"], c)
    if r[0] == "same" or r[0] == "stop": os.remove(f)
    return s, c, *r
t = time.time(); tot = collections.Counter(); why = collections.Counter()
with ThreadPoolExecutor(2) as pool:
    for s, c, o, x, sec in pool.map(one, range(seed, seed + count)):
        tot[o] += 1; tot["not compared"] += "NOT COMPARED" in x
        if o == "stop": why[x.split(": ", 1)[-1][:110]] += 1
        if o not in ("same", "stop"): print(s, c, o, x[:200], flush=True)
print(dict(tot), f"{time.time()-t:.0f}s"); print("\n".join(f"  {n} {x}" for x, n in why.most_common(12)))
