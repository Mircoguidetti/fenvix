"""memories and shared arrays written by many processes with different senses. python3 -I gena.py COUNT SEED [CLOCKS;..]"""
import sys, os, random, collections, time
from concurrent.futures import ThreadPoolExecutor
FRONT = os.environ.get("FRONT", "/home/claude/fenvix/lab/rtl-fpga/traduttore-radice/front")
sys.dont_write_bytecode = True
sys.path.insert(0, FRONT)
import check
OUT = "/tmp/rev_g9_a/genA"
def module(name, r):
    n = r.choice([2, 3, 4, 4, 5]); aw = r.choice([1, 2, 2, 3]); two = r.random() < .3
    L = [f"  reg [7:0] m [0:{n-1}]; reg [7:0] x0, x1; reg [{aw-1}:0] p;"]
    if r.random() < .2: L.append(f"  integer j; initial for (j = 0; j < {n}; j = j + 1) m[j] = {r.choice(['0', 'j * 3', '8 - j'])};")
    L.append("  wire g = clk & l; reg l; always @* if (!clk) l = en; wire nc = ~clk; wire cc = clk; reg dv; always @(posedge clk or negedge rst_n) if (!rst_n) dv <= 0; else dv <= ~dv;")
    regs = [f"  always @(posedge clk) x0 <= {r.choice(['d', 'm[a0]', 'x1 + d', 'm[p]'])};", f"  always @({r.choice(['posedge clk', 'posedge g', 'posedge dv', 'negedge clk'])}) x1 <= {r.choice(['e', 'm[a1]', 'x0 ^ d', 'm[p] + 1'])};",
            f"  always @(posedge clk) p <= {r.choice(['a0', 'p + 1', 'd[3:0]', 'x0'])};"]
    clk = ["posedge clk"] * 5 + ["posedge g", "negedge nc", "posedge cc", "posedge dv", "negedge clk"] + (["posedge clk2"] * 3 if two else [])
    procs = []
    for k in range(r.randrange(1, 5)):
        s = r.choice(clk); idx = r.choice(["a0", "a0", "a1", "p", "a0 ^ a1", "a0 + 1", "x0"]); dat = r.choice(["d", "e", "x0", "x1 + 1", "m[a1]", "~d", "m[a0] + 1"]); part = r.choice([""] * 4 + ["[3:0]", "[7:4]", "[5]"] + (["[a0[0] +: 2]"] if r.random() < .1 else []))
        en = r.choice([f"we[{k}]", f"we[{k}]", f"we[{k}] & we[0]", "1"])
        body = f"if ({en}) m[{idx}]{part} <= {dat};"
        if r.random() < .3: body += f" if (we[{r.randrange(4)}]) m[{r.choice(['a0', 'a1', 'p', '1', '0'])}]{r.choice(['', '[7:4]', '[2:1]'])} <= {r.choice(['e', 'x1', 'd - 1'])};"
        if r.random() < .25: s += " or negedge rst_n"; body = f"if (!rst_n) begin end else begin {body} end" if r.random() < .7 or n > 4 else "if (!rst_n) begin " + " ".join(f"m[{j}] <= {j*5};" for j in range(n)) + f" end else begin {body} end"
        else: body = f"begin {body} end"
        procs.append(f"  always @({s}) {body}")
    allp = regs + procs; r.shuffle(allp)
    if r.random() < .3:   # one of them in a module of its own
        pass
    return (f"module {name}(input clk, input clk2, input rst_n, input en, input [3:0] we, input [{aw-1}:0] a0, input [{aw-1}:0] a1, input [7:0] d, input [7:0] e, output [7:0] o0, output [7:0] o1, output [15:0] o2);\n" + "\n".join(L + allp)
            + "\n  assign o0 = m[a0]; assign o1 = m[a1] ^ m[p]; assign o2 = {x0, x1};\nendmodule\n")
if __name__ == "__main__":
    count, seed = int(sys.argv[1]), int(sys.argv[2]); clocks = sys.argv[3].split(";") if len(sys.argv) > 3 else ["clk=2,clk2=6@1", "clk=2,clk2=2", "clk=2,clk2=4"]
    def one(s):
        name = f"ma{s}"; f = f"{OUT}/{name}.sv"; open(f, "w").write(module(name, random.Random(f"a{s}"))); c = clocks[s % len(clocks)]
        r = check.apart(90, [f], name, ["rst_n"], c)
        if r[0] == "same" or r[0] == "stop": os.remove(f)
        return s, c, *r
    t = time.time(); tot = collections.Counter(); why = collections.Counter()
    with ThreadPoolExecutor(2) as pool:
        for s, c, o, x, sec in pool.map(one, range(seed, seed + count)):
            tot[o] += 1
            if o == "stop": why[x.split(": ", 1)[-1][:110]] += 1
            if o not in ("same", "stop"): print(s, c, o, x[:200], flush=True)
    print(dict(tot), f"{time.time()-t:.0f}s"); print("\n".join(f"  {n} {x}" for x, n in why.most_common(12)))
