"""every kind of expression in every kind of place"""
import sys, os, re, time, collections; sys.path.insert(0, "/tmp/rev_g10_b"); import mine
from multiprocessing import Pool
OPS = {"div": "(a / b)", "divs": "($signed(a) / $signed(b))", "mod": "(a % b)", "mods": "($signed(a) % $signed(b))", "mul": "(a * b)", "muls": "($signed(a) * $signed(b))", "pow": "(a ** b[2:0])", "pows": "($signed(a) ** $signed(b[2:0]))", "shl": "(a << b)", "shr": "(a >> b)", "sra": "($signed(a) >>> b)", "neg": "(-a)", "not": "(~a)",
       "lts": "($signed(a) < $signed(b))", "redx": "(^a)", "cnt": "$countones(a)", "oneh": "$onehot(a)", "oneh0": "$onehot0(b)", "clog": "$clog2(a)", "strl": "sl", "bsel": "a[b[2:0]]", "psel": "w[b[4:0] +: 5]", "pselm": "w[(b[4:0] | 5'd7) -: 5]", "memr": "ram[b[3:0]]", "tab": "tb[b[2:0]]", "arr": "rg[b[1:0]]", "fun": "f(a, b)", "ins": "(a inside {3, [10:20], 77})", "cond": "(a[0] ? b : a / b)", "cat": "{a[3:0], b[7:4]}", "rep": "{4{a[1:0]}}",
       "stat": "st", "statd": "(st / b)", "rec": "rf(b)", "lat": "la", "sel2": "p2[b[1:0]]", "sel2b": "p2[b[1:0]][a[2:0]]", "tern": "(b == 3 ? 8'd1 : b == 5 ? a : st)", "land": "(a && b || st)", "wide": "(w * w >> 40)", "divw": "({w, a} / {w, b})", "caser": "cs", "clkl": "(clk ? a : b)"}
CTX = {"out": "always @* q = X;", "reg": "always @(posedge clk) q <= X;", "tabidx": "always @* q = tb[X];", "tabidx1": "always @(posedge clk) q <= tb[X & 7];", "arridx": "always @* q = rg[X];", "arridx2": "always @(posedge clk) q <= rg[2'(X)];", "memidx": "always @(posedge clk) q <= ram[X];", "memidx2": "always @* q = ram[4'(X)];",
       "wridx": "reg [7:0] z [0:2]; always @(posedge clk) z[X] <= a; assign q = z[b[1:0]];", "wrmem": "reg [7:0] z [0:63]; always @(posedge clk) if (en) z[X] <= a; assign q = z[b[5:0]];", "wrdata": "reg [7:0] z [0:63]; always @(posedge clk) z[a[5:0]] <= X; assign q = z[b[5:0]];", "wrpart": "reg [7:0] z [0:63]; always @(posedge clk) z[a[5:0]][3:1] <= X; assign q = z[b[5:0]];",
       "wrpos": "reg [39:0] z; always @(posedge clk) z[X +: 8] <= a; assign q = z[b[5:0] +: 3];", "wrbit": "reg [7:0] z; always @(posedge clk) z[X] <= en; assign q = z;", "wrmempos": "reg [7:0] z [0:63]; always @(posedge clk) z[a[5:0]][X & 7] <= en; assign q = z[b[5:0]];",
       "ena": "always @(posedge clk) if (X) q <= a;", "enanb": "always @(posedge clk) if (en) begin if (X) q <= a; else q <= b; end", "arst": "wire r = X; always @(posedge clk or posedge r) if (r) q <= 5; else q <= a;", "arstn": "wire r = !(X); always @(posedge clk or negedge r) if (!r) q <= 5; else q <= a;", "gck": "wire c = clk & (X != 0); always @(posedge c) q <= a;", "icg": "reg l; always @* if (!clk) l = X != 0; wire c = clk & l; always @(posedge c) q <= a;",
       "dck": "reg c; always @(posedge clk) c <= X; always @(posedge c) q <= a;", "drst": "reg r; always @(posedge clk) r <= X; always @(posedge clk or posedge r) if (r) q <= 9; else q <= a;", "latg": "always @* if (X) q = a;", "latd": "always_latch if (en) q = X;", "csel": "always @* case (X) 0: q = 3; 1: q = a; 2: q = b; 3: q = 77; 5: q = 1; default: q = a + b; endcase", "csel2": "always @(posedge clk) case (4'(X)) 0, 7: q <= 3; 1: q <= a; 2: q <= b; 3: q <= 77; 5: q <= 1; endcase",
       "citem": "always @* case (a) X: q = 3; b: q = 1; default: q = 9; endcase", "cz": "always @* casez (8'(X)) 8'b1???_???1: q = 1; 8'b?1??_??1?: q = 2; 8'b0000_????: q = a; default: q = 4; endcase", "loopc": "integer i; always @* begin q = 0; for (i = 0; i < 8; i = i + 1) if (i < (X & 15)) q = q + a; end", "brk": "always_comb begin q = 0; for (int i = 0; i < 8; i++) begin if (i == (X & 7)) break; q[i] = a[i]; end end",
       "farg": "always @* q = f(X, a);", "psl": "always @* q = w[(X & 31) +: 4];", "acc": "always @(posedge clk) q <= q + X;", "bl": "reg [7:0] t; always @(posedge clk) begin t = X; if (en) t = t + 1; q <= t; end", "whole": "reg [7:0] z [0:3], y [0:3]; always_comb begin y = z; y[X & 3] = a; end always_ff @(posedge clk) z <= y; assign q = z[b[1:0]];", "shamt": "always @* q = a >> X;", "divr": "always @* q = 200 / X;", "divl": "always @* q = X / b;", "cmp": "always @* q = {X == a, X > b, X != 0, |X};", "sgn": "always @* q = $signed(X) >>> 1;",
       "ext": "wire [70:0] z = X; always @* q = z[70:63] ^ z[7:0];", "exts": "wire signed [70:0] z = $signed(X); always @* q = z[70:63] ^ z[9:2];", "neg": "always @(negedge clk) q <= X;", "gen": "genvar g; for (g = 0; g < 8; g = g + 1) begin : k assign q[g] = tb[(X + g) & 7][g]; end", "p2w": "reg [3:0][7:0] z; always @(posedge clk) z[X & 3] <= a; assign q = z[b[1:0]];", "inst": "wire [7:0] z; sub u(.c(clk), .x(X), .y(z)); assign q = z;", "cksel": "wire c = (X & 1) ? clk : ~clk; always @(posedge c) q <= a;"}
W = int(os.environ.get("W", "8"))
def text(o, c, name):
    t = text8(o, c, name)
    if W == 8: return t
    for x in ("a", "b"): t = t.replace(f"input [7:0] {x}, " if x == "a" else "input [7:0] b, input [35:0] w", f"input [{W - 1}:0] {x}, " if x == "a" else f"input [{W - 1}:0] b, input [35:0] w", 1)
    return t.replace("input [7:0] x, input [7:0] y); f", f"input [{W - 1}:0] x, input [{W - 1}:0] y); f").replace("[7:0] f(", f"[{W - 1}:0] f(").replace("reg [7:0] st, la", f"reg [{W - 1}:0] st, la").replace("wire [7:0] sl", f"wire [{W - 1}:0] sl").replace("output reg [7:0] q", f"output reg [{W - 1}:0] q").replace("output wire [7:0] q", f"output wire [{W - 1}:0] q").replace("reg [7:0] cs", f"reg [{W - 1}:0] cs").replace("reg [7:0] t;", f"reg [{W - 1}:0] t;").replace("[7:0] rf(input [7:0] x)", f"[{W - 1}:0] rf(input [{W - 1}:0] x)").replace("x[7:4] == 0", f"x[{W - 1}:4] == 0").replace("rf(x >> 2)", f"rf(x >> {W // 4})")
def text8(o, c, name):
    body = CTX[c].replace("X", OPS[o]); reg = "reg" if re.search(r"(?<![\w.])q(\[i\])? *<?= ", body.split("assign q")[0] if "assign q" in body else body) else "wire"
    return f"""module sub(input c, input [7:0] x, output reg [7:0] y); /* verilator no_inline_module */ always @(posedge c) y <= x + 1; endmodule
module {name}(input clk, input en, input [7:0] a, input [7:0] b, input [35:0] w, output {reg} [7:0] q, output [15:0] dbg);
  reg [7:0] ram [0:15]; reg [7:0] rg [0:3]; reg [7:0] tb [0:7]; reg [7:0] st, la; reg [3:0][7:0] p2; initial begin tb[0] = 1; tb[1] = 200; tb[2] = 33; tb[3] = 4; tb[4] = 0; tb[5] = 6; tb[6] = 255; tb[7] = 17; end
  always @(posedge clk) begin if (en) ram[a[3:0]] <= b; if (w[0]) rg[a[1:0]] <= b; st <= st + a; if (w[1]) p2[a[1:0]] <= b; end always_latch if (w[2]) la = a ^ b;
  function automatic [7:0] f(input [7:0] x, input [7:0] y); f = x[0] ? x ^ y : x + 3; endfunction function automatic [7:0] rf(input [7:0] x); rf = x[7:4] == 0 ? x : rf(x >> 2) + 1; endfunction
  wire [7:0] sl = {{<<2{{a}}}}; reg [7:0] cs; always @* case (b[3:0]) 1: cs = 4; 2: cs = a; 9: cs = 1; default: cs = 0; endcase
  {body}
  assign dbg = st ^ cs ^ la;
endmodule
"""
def one(x):
    o, c = x; n = f"x_{o}_{c}_{W}"; f = f"/tmp/rev_g10_b/w/{n}.sv"; open(f, "w").write(text(o, c, n)); t = time.time()
    try: r = mine.run([f], n, {"clk": (2, 0)}, ticks=400, seeds=(1, 2, 3))
    except Exception as e: import traceback; r = "BROKEN", repr(e)[:150] + traceback.format_exc()[-250:].replace("\n", "/")
    if r[0] in ("same", "stop"): os.unlink(f)
    return o, c, r, time.time() - t
if __name__ == "__main__":
    part, parts, jobs = map(int, sys.argv[1:4]); lim = float(sys.argv[4]); L = [(o, c) for o in OPS for c in CTX]
    if len(sys.argv) > 5: L = [x for x in L if re.search(sys.argv[5], "_".join(x))]
    import random; random.Random(4).shuffle(L); L = L[part::parts]; T = collections.Counter(); t0 = time.time(); S = collections.Counter()
    with Pool(jobs, maxtasksperchild=30) as p:
        for o, c, r, dt in p.imap_unordered(one, L):
            T[r[0]] += 1
            if r[0] == "stop": S[re.sub(r"\S*\d\S*", "#", r[1])[:100] + f" [{c}]"] += 1
            elif r[0] != "same": print(o, c, r[0], r[1][:330], flush=True)
    print("TOTAL", dict(T), len(L), f"{time.time() - t0:.0f}s"); [print(" ", n, x) for x, n in S.most_common(30)]
